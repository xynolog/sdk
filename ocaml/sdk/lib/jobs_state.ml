module B = Bus_registry
module R = Records

(* How many jobs each page is asked for (protocol/contract/JOBS.md, Following
   every job). *)
let jobs_per_page = 200

type job = { model : [ `Job ] Models.t; metadata : R.Job_metadata.t }

type t = {
  client : Client.t;
  resource : string option;
  state : R.Jobs_state.t State_value.t;
  writer : R.Jobs_state.t State_value.writer;
  held : (string, job) Hashtbl.t;
  mutable heard_of : (string, unit) Hashtbl.t option;
      (** While a listing is under way, each job it has given, or that was
          announced since it began. *)
  listing : State_task.t;
      (** The listing under way, or the wait to begin one. *)
  openings : State_task.t;
  mutable release : unit -> unit;
}

let state t = t.state

(* The queue's own order, which compares both as text. *)
let in_order a b =
  match String.compare a.metadata.created b.metadata.created with
  | 0 -> String.compare a.metadata.id b.metadata.id
  | order -> order

(* Each state shown is a change, and is not compared with the last: a failure's
   cause is an exception, which may hold what does not compare. *)
let show t ~is_listed ~failure =
  let jobs =
    Hashtbl.to_seq_values t.held
    |> List.of_seq |> List.sort in_order
    |> List.map (fun job -> job.model)
  in
  State_value.set ~repeat:true t.writer
    { R.Jobs_state.jobs; is_listed; failure }

let show_jobs t =
  let { R.Jobs_state.is_listed; failure; _ } = State_value.get t.state in
  show t ~is_listed ~failure

let model job =
  match R.Job.to_model job with
  | Ok model -> model
  | Error _ -> invalid_arg "a job that was read does not write as its schema"

(* Holds a job unless the copy held is as late, and says whether it did. *)
let take t job =
  let metadata = Queued_job.metadata job in
  let is_later =
    match Hashtbl.find_opt t.held metadata.id with
    | Some held -> held.metadata.revision < metadata.revision
    | None -> true
  in
  if is_later then
    Hashtbl.replace t.held metadata.id { model = model job; metadata };
  is_later

let let_go t id =
  let was_held = Hashtbl.mem t.held id in
  Hashtbl.remove t.held id;
  was_held

let is_of_another_resource t job =
  match t.resource with
  | Some resource -> (Queued_job.params job).resource_id <> resource
  | None -> false

let hear t ({ job_id; job; _ } : R.Job_announcement.t) =
  if not (Option.exists (is_of_another_resource t) job) then (
    Option.iter (fun heard_of -> Hashtbl.replace heard_of job_id ()) t.heard_of;
    let changed =
      match job with Some job -> take t job | None -> let_go t job_id
    in
    if changed then show_jobs t)

let take_listed t heard_of job =
  let id = (Queued_job.metadata job).id in
  (* The queue has let go of one heard of and not held since the page was
     read. *)
  if Hashtbl.mem t.held id || not (Hashtbl.mem heard_of id) then (
    Hashtbl.replace heard_of id ();
    ignore (take t job))

let finish t heard_of =
  t.heard_of <- None;
  Hashtbl.filter_map_inplace
    (fun id job -> if Hashtbl.mem heard_of id then Some job else None)
    t.held;
  show t ~is_listed:true ~failure:None

(* A listing, for as long as it is [current]: one given up reads no answer and
   asks for nothing. *)
let rec list t current =
  let heard_of = Hashtbl.create 16 in
  t.heard_of <- Some heard_of;
  ask t current heard_of None

and ask t current heard_of after =
  let answer =
    Client.Job.list t.client
      { resource_id = t.resource; after; limit = jobs_per_page }
  in
  if current () then
    match answer with
    | Error failure -> fail t current failure
    | Ok { jobs; next; _ } ->
        List.iter (take_listed t heard_of) jobs;
        if Option.is_none next then finish t heard_of
        else (
          show_jobs t;
          if current () then ask t current heard_of next)

and fail t current failure =
  t.heard_of <- None;
  show t ~is_listed:(State_value.get t.state).is_listed ~failure:(Some failure);
  if Retry.retryable Follow ~code:failure.code () then (
    let clock = Client.clock t.client in
    Clock.sleep_until clock
      (State_task.deadline clock t.client.links.timing.job_ask_again_ms);
    if current () then list t current)

(* Begins a listing, in place of the one under way or the wait for one. *)
let begin_listing t =
  State_task.replace t.listing ~sw:(Client.switch t.client) (list t)

(* What was announced before the stream opened, or while it was down, was not
   heard, so each opening is one to list at, the first among them. *)
let rec list_at_openings t from =
  match
    Subscription.await_state_change (Client.subscription t.client) ~from
  with
  | Enums.Connection_state.Closed -> ()
  | Enums.Connection_state.Open as opened ->
      begin_listing t;
      list_at_openings t opened
  | state -> list_at_openings t state

let make client ?resource () =
  let state, writer =
    State_value.make
      { R.Jobs_state.jobs = []; is_listed = false; failure = None }
  in
  let t =
    {
      client;
      resource = Option.map Identifiers.Resource_id.to_string resource;
      state;
      writer;
      held = Hashtbl.create 16;
      heard_of = None;
      listing = State_task.make ();
      openings = State_task.make ();
      release = ignore;
    }
  in
  let unlisten = Client.Job.announce client (hear t) in
  (* An announcement that cannot be read may be of any job. *)
  let unwatch =
    Client.on_frame client (fun frame ->
        match Wire_stream.normalized frame with
        | Error (Wire_stream.Refused { channel; _ })
          when channel = B.name B.Channels.job_announce ->
            begin_listing t
        | _ -> ())
  in
  t.release <-
    (fun () ->
      unlisten ();
      unwatch ());
  State_task.replace t.openings ~sw:(Client.switch client) (fun _ ->
      list_at_openings t Enums.Connection_state.Initial);
  t

let dispose t =
  t.release ();
  State_task.dispose t.openings;
  State_task.dispose t.listing;
  State_value.close t.writer
