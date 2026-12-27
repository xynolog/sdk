module B = Bus_registry
module J = Yojson.Safe.Util

type t = {
  client : Client.t;
  resource : Identifiers.Resource_id.t;
  pending :
    Records.Pending_annotation.t option State_value.t
    * Records.Pending_annotation.t option State_value.writer;
  delegated : Enums.Motivation.t option Delegated.t;
  submission : State_task.t;
  mutable unlisten : unit -> unit;
  mutable disposed : bool;
}

let set state value = State_value.set (snd state) value
let pending_annotation t = fst t.pending
let delegating_motivation t = Delegated.under_way t.delegated
let job t = Delegated.job t.delegated
let failure t = Delegated.failure t.delegated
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
      delegated = Delegated.make None;
      submission = State_task.make ();
      unlisten = ignore;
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
               (Models.read Models.mark_submit_event (B.json value)))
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
                            instrument = None;
                            job_id = None;
                            attempt = None;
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

let dismiss_job t = if not t.disposed then Delegated.dismiss t.delegated

let motivation : Records.Mark_job_params.t -> Enums.Motivation.t = function
  | HighlightingJobParams _ -> Highlighting
  | CommentingJobParams _ -> Commenting
  | AssessingJobParams _ -> Assessing
  | LinkingJobParams _ -> Linking
  | TaggingJobParams _ -> Tagging

let request_delegate t ?asked_of params =
  if not t.disposed then
    Delegated.show t.delegated
      (Some (motivation params))
      (Client.Mark.delegate t.client ?asked_of t.resource params)

let dispose t =
  if not t.disposed then (
    t.disposed <- true;
    t.unlisten ();
    State_task.dispose t.submission;
    State_value.close (snd t.pending);
    Delegated.dispose t.delegated)
