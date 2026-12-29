(* The end of an attempt, said until it is answered (WORKER-CONTRACT L5, L6).
   What is said is kept here, so that a worker's next client says it on from
   there. *)

module B = Bus_registry
module R = Records

type answer = (R.Job_reply.t, Request_failure.t) result

(* An attempt, as what is said of it names it. *)
type attempt = { job_id : string; number : R.Job_attempt.t }

type t = {
  attempt : attempt;
  completes : bool;  (** Whether the attempt was ended as done. *)
  trace : R.Trace_carrier.t;
  span : Opentelemetry.Span.t option;
      (** The span of the job's trace it was called in, which every sending of
          it is made under. *)
  mutable command : R.Job_settle_command.t;
  mutable refused : Request_failure.t option;
      (** Why what was said first is not said any more: the queue refused it. *)
}

let longest_error =
  (Schema_codec.resolve (Schema_shape.reference (Models.name Models.job_error)))
    .max_length

(* A job's error, cut to the longest its schema allows, in code points. *)
let error text =
  let rec cut at left =
    if at >= String.length text then text
    else if left = 0 then String.sub text 0 at
    else
      cut
        (at + Uchar.utf_decode_length (String.get_utf_8_uchar text at))
        (left - 1)
  in
  R.Job_error.Job_error
    (match longest_error with None -> text | Some longest -> cut 0 longest)

let payload command =
  Links.held
    (B.request B.Operations.job_settle)
    (R.Job_settle_command.to_json command)

(* Raises [Invalid_argument] for a command its schema refuses. *)
let make ~trace command =
  ignore (payload command);
  let attempt, completes =
    match command with
    | R.Job_settle_command.CompletedJobSettleCommand { job_id; attempt; _ } ->
        ({ job_id; number = attempt }, true)
    | FailedJobSettleCommand { job_id; attempt; _ }
    | ReleasedJobSettleCommand { job_id; attempt; _ } ->
        ({ job_id; number = attempt }, false)
  in
  {
    attempt;
    completes;
    trace;
    span = Traced.span_in trace;
    command;
    refused = None;
  }

let cursors =
  Option.map
    (List.map (fun (unit, cursor) -> (unit, R.Unit_cursor.of_model cursor)))

let completed ?instrument { job_id; number } result =
  R.Job_settle_command.CompletedJobSettleCommand
    {
      field_user_id = None;
      instrument;
      job_id;
      attempt = number;
      outcome = Completed;
      result;
    }

let released ?instrument ?(reached : R.Job_reached.t option) { job_id; number }
    =
  let completed_units, unit_cursors =
    match reached with
    | None -> (None, None)
    | Some { completed_units; unit_cursors } ->
        (completed_units, cursors unit_cursors)
  in
  R.Job_settle_command.ReleasedJobSettleCommand
    {
      field_user_id = None;
      instrument;
      job_id;
      attempt = number;
      outcome = Released;
      completed_units;
      unit_cursors;
    }

let failed ?instrument ?(failure : R.Job_failure.t option) { job_id; number }
    error =
  let failure_class, completed_units, unit_cursors =
    match failure with
    | None -> (None, None, None)
    | Some { failure_class; completed_units; unit_cursors } ->
        (failure_class, completed_units, cursors unit_cursors)
  in
  R.Job_settle_command.FailedJobSettleCommand
    {
      field_user_id = None;
      instrument;
      job_id;
      attempt = number;
      outcome = Failed;
      error;
      failure_class;
      completed_units;
      unit_cursors;
    }

let shown (held : R.Job_held.t) =
  { job_id = held.job_id; number = held.attempt }

let say_once t links ~timeout_ms =
  Result.bind
    (Traced.under t.span (fun () ->
         Links.request links ~timeout_ms ~trace:(Http_wire.Held t.trace)
           B.Operations.job_settle (payload t.command)))
    (fun (reply, _) ->
      Links.read Models.job_settle_result
        (fun model -> (R.Job_settle_result.of_model model).response)
        reply)

(* What the end comes to where the queue refused what was said of it: the first
   refusal, where that was the second or the queue has no such job. Otherwise
   none, and the attempt is said once more, as failed with an error alone: its
   own where it had one, and otherwise the refusal's words. *)
let refused_as t (failure : Request_failure.t) =
  let once_more error =
    t.command <- failed t.attempt error;
    t.refused <- Some failure;
    None
  in
  match (t.refused, failure.code, t.command, failure.message) with
  | Some first, _, _, _ -> Some first
  | None, `Bus_request Error_codes.Bus_request.Not_found, _, _ -> Some failure
  | None, _, FailedJobSettleCommand { error; _ }, _ -> once_more error
  (* A job's error is never empty: one refused in no words has none to give. *)
  | None, _, _, "" -> Some failure
  | None, _, _, words -> once_more (error words)

(* Says it by [links] until it is answered, waiting [timeout_ms] for each
   answer. None when it was not answered and is said here no more: the client
   closed, or its worker is [stopping], which has each thing said once more and
   no longer. *)
let rec say t (links : Links.t) ~timeout_ms ~stopping : answer option =
  match say_once t links ~timeout_ms with
  | Ok reply ->
      Some (match t.refused with None -> Ok reply | Some first -> Error first)
  | Error { code = `Bus_request Error_codes.Bus_request.Closed; _ } -> None
  | Error { code; _ } when Retry.retryable Follow ~code () ->
      if Eio.Promise.is_resolved stopping then None
      else
        let again =
          State_task.deadline links.clock links.timing.job_ask_again_ms
        in
        Eio.Fiber.first
          (fun () -> Eio.Promise.await stopping)
          (fun () -> Clock.sleep_until links.clock again);
        say t links ~timeout_ms ~stopping
  | Error failure -> (
      match refused_as t failure with
      | Some refusal -> Some (Error refusal)
      | None -> say t links ~timeout_ms ~stopping)
