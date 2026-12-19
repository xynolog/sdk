(* What every SDK says of a value's first fault
   (protocol/specs/src/client/fault-words.json): of each reason of
   client/types/FrameRefusalReason.json, in its order, what is said of a
   member's fault, and what of the value's own where one has it for that
   reason. Protocol's compiler holds the table to that, so an SDK says a fault
   by its reason alone, and by whether its [member] is empty only where the
   value has one of its own. *)

module Words = Tables.Client_fault_words

let file = "client/fault-words.json"
let from_ = "protocol/specs/src/" ^ file

(* The one placeholder of a member's fault: its [member], the way to it. *)
let member = "member"

type said = {
  reason : string;  (** As FrameRefusalReason names it. *)
  of_member : Placeholders.piece list;
  of_value : string option;  (** It holds no placeholder. *)
}

(* A row of the table as a test of what an SDK says is given it: a fault whose
   [member], where it has one, is its own placeholder ([{member}]), so what is
   said of it is the row's text as the table writes it. *)
type row = { row_member : string; row_reason : string; row_said : string }
type t = { said : said list; rows : row list }

let derive (spec : Spec.t) =
  let read (i, said) (row : Words.faults_item) =
    let refuse why =
      Error
        [
          {
            Decode.file;
            pointer = Printf.sprintf "/faults/%d/said" i;
            message = why;
          };
        ]
    in
    let reason = Words.frame_refusal_reason_value row.reason in
    match (Placeholders.pieces row.said, row.of_member, said) with
    | Error why, _, _ -> refuse why
    | Ok pieces, true, _
      when Placeholders.holes pieces = [ member ]
           && not (List.exists (fun s -> s.reason = reason) said) ->
        Ok (i + 1, { reason; of_member = pieces; of_value = None } :: said)
    | Ok [ Literal text ], false, ({ of_value = None; _ } as last) :: before
      when last.reason = reason ->
        Ok (i + 1, { last with of_value = Some text } :: before)
    | Ok _, _, _ ->
        refuse
          "is neither a reason's one text of a member's fault, which names \
           {member}, nor its one text of the value's own after it, which names \
           nothing"
  in
  let faults = spec.tables.client_fault_words.faults in
  Result.map
    (fun (_, said) ->
      {
        said = List.rev said;
        rows =
          List.map
            (fun (row : Words.faults_item) ->
              {
                row_member = (if row.of_member then "{" ^ member ^ "}" else "");
                row_reason = Words.frame_refusal_reason_value row.reason;
                row_said = row.said;
              })
            faults;
      })
    (List.fold_left
       (fun read_so_far row -> Result.bind read_so_far (fun at -> read at row))
       (Ok (0, []))
       faults)

(* What the SDK's own doc comment says of the function. *)
let about = "What every SDK says of the fault, in the words of " ^ from_ ^ "."

(* What its test's rows are. *)
let rows_about =
  "Each kind of fault, its member the placeholder the table writes for one, \
   with what the table says of it."

(* [pieces] as [text] writes a literal and [hole] the member's way. *)
let pieces ~text ~hole =
  List.map (function
    | Placeholders.Literal literal -> text literal
    | Hole _ -> hole)

(* [said] but the last, and the last: what a fault is said as whose reason is
   none of the others, in a language that asks of each reason in turn. *)
let last t =
  match List.rev t.said with
  | last :: before -> (List.rev before, last)
  | [] -> invalid_arg (from_ ^ " says no fault")
