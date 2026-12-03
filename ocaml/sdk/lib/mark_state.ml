module B = Bus_registry
module J = Yojson.Safe.Util

type t = {
  client : Client.t;
  resource : Identifiers.Resource_id.t;
  pending :
    Records.Pending_annotation.t option State_value.t
    * Records.Pending_annotation.t option State_value.writer;
  delegating : string option State_value.t * string option State_value.writer;
  progress :
    Yojson.Safe.t option State_value.t * Yojson.Safe.t option State_value.writer;
  motivation : string option State_value.t * string option State_value.writer;
  failure :
    Delegation.failure option State_value.t
    * Delegation.failure option State_value.writer;
  job_id : string option State_value.t * string option State_value.writer;
  submission : State_task.t;
  quiet : State_task.t;
  mutable unlisten : unit -> unit;
  mutable release : unit -> unit;
  mutable disposed : bool;
}

let set state value = State_value.set (snd state) value
let pending_annotation t = fst t.pending
let delegating_motivation t = fst t.delegating
let progress t = fst t.progress
let progress_motivation t = fst t.motivation
let failure t = fst t.failure
let job_id t = fst t.job_id
let source t = Identifiers.Resource_id.to_string t.resource

let publish t channel payload =
  match B.decode channel (Yojson.Raw.to_string payload) with
  | Ok value -> Client.publish t.client channel value
  | Error _ -> ()

let create_error t message =
  publish t B.Channels.mark_create_error
    (Records.Resource_error_event.to_json { resource_id = source t; message })

let make client ~resource =
  let t =
    {
      client;
      resource;
      pending = State_value.make None;
      delegating = State_value.make None;
      progress = State_value.make None;
      motivation = State_value.make None;
      failure = State_value.make None;
      job_id = State_value.make None;
      submission = State_task.make ();
      quiet = State_task.make ();
      unlisten = ignore;
      release = ignore;
      disposed = false;
    }
  in
  let listen channel accept =
    Client.on_channel client channel (fun value ->
        let body = Yojson.Safe.from_string (B.encode value) in
        if J.member "source" body = `String (source t) then accept value)
  in
  let request =
    listen B.Channels.mark_requested (fun value ->
        set t.pending
          (Some
             (Result.get_ok
                (Records.Pending_annotation.of_json
                   (Yojson.Safe.from_string (B.encode value))))))
  in
  let submit =
    listen B.Channels.mark_submit (fun value ->
        let submitted =
          Records.Mark_submit_event.of_model
            (Result.get_ok
               (Models.decode Models.mark_submit_event (B.encode value)))
        in
        let pending = State_value.get (fst t.pending) in
        State_task.replace t.submission ~sw:(Client.switch client)
          (fun current ->
            let result =
              try
                let operation = B.Operations.mark_create_request in
                match
                  B.decode (B.request operation)
                    (Yojson.Raw.to_string
                       (Records.Mark_create_request.to_json
                          {
                            resource_id = source t;
                            request =
                              {
                                motivation = submitted.motivation;
                                target =
                                  {
                                    type_ = None;
                                    source = source t;
                                    selector = Some submitted.selector;
                                  };
                                body = submitted.body;
                              };
                          }))
                with
                | Error _ -> Error "Annotation submission failed"
                | Ok payload ->
                    Client.request client operation payload
                    |> Result.map_error (fun _ ->
                        "Annotation submission failed")
              with Http_wire.Failed failure -> Error failure.message
            in
            if current () then
              match result with
              | Ok (Subscription.Result _) ->
                  if State_value.get (fst t.pending) == pending then
                    set t.pending None
              | Ok (Subscription.Failure payload) ->
                  create_error t (snd (Request_outcome.read_failure payload))
              | Error message -> create_error t message))
  in
  t.unlisten <-
    (fun () ->
      request ();
      submit ());
  t

let cancel_pending t = if not t.disposed then set t.pending None

let dismiss_progress t =
  if not t.disposed then (
    set t.progress None;
    set t.motivation None;
    set t.failure None)

let request_delegate t params =
  if not t.disposed then (
    t.release ();
    dismiss_progress t;
    let body = Yojson.Safe.from_string (Models.encode params) in
    let motivation = J.member "motivation" body |> J.to_string_option in
    set t.delegating motivation;
    set t.motivation motivation;
    let arm () =
      let clock = Client.clock t.client in
      let deadline =
        State_task.deadline clock Client_timing.delegate_silence_ms
      in
      State_task.replace t.quiet ~sw:(Client.switch t.client) (fun current ->
          Clock.sleep_until clock deadline;
          if current () then (
            if State_value.get (fst t.progress) = None then
              set t.progress
                (Some
                   (Yojson.Safe.from_string
                      (Yojson.Raw.to_string
                         (Records.Job_progress.to_json
                            {
                              percentage = 0.;
                              message = None;
                              annotation_id = None;
                              current = None;
                              processed = None;
                              total = None;
                              entities_found = None;
                              entities_expected = None;
                              entities_emitted = None;
                              completed_items = None;
                              request_params = None;
                            }))));
            Option.iter
              (fun motivation ->
                publish t B.Channels.mark_delegate_timeout
                  (Records.Mark_delegate_timeout_event.to_json
                     { resource_id = source t; motivation }))
              (Option.bind motivation Enums.Motivation.of_string)))
    in
    arm ();
    t.release <-
      Client.Mark.delegate t.client t.resource
        (Records.Mark_job_params.of_model params)
        ~on_report:(function
          | Records.Job_event.Created { data } ->
              set t.job_id
                (Some (Records.Job_created_result_response.of_model data).job_id);
              arm ()
          | Progress { data } ->
              set t.progress
                (Some (Yojson.Safe.from_string (Models.encode data)));
              arm ()
          | Failed _ -> arm ()
          | Complete _ | Refused _ -> ())
        ~on_failure:(fun failure ->
          set t.failure (Some failure);
          if failure.code <> `Job Error_codes.Job.Cancelled then (
            set t.progress None;
            set t.motivation None))
        ~on_close:(fun () ->
          State_task.cancel t.quiet;
          set t.delegating None;
          set t.job_id None)
        ())

let dispose t =
  if not t.disposed then (
    t.disposed <- true;
    t.unlisten ();
    t.release ();
    State_task.dispose t.submission;
    State_task.dispose t.quiet;
    State_value.close (snd t.pending);
    State_value.close (snd t.delegating);
    State_value.close (snd t.progress);
    State_value.close (snd t.motivation);
    State_value.close (snd t.failure);
    State_value.close (snd t.job_id))
