(* Generated from protocol/specs/src/dispatcher/messages.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type command_error_code =
  | Peer_unavailable
  | Not_found
  | Not_registered
  | None_pending

let command_error_code_value = function
  | (Peer_unavailable : command_error_code) -> "peer-unavailable"
  | (Not_found : command_error_code) -> "not-found"
  | (Not_registered : command_error_code) -> "not-registered"
  | (None_pending : command_error_code) -> "none-pending"

let command_error_code_json v = `String (command_error_code_value v)

let command_error_code_of_value = function
  | "peer-unavailable" -> Some (Peer_unavailable : command_error_code)
  | "not-found" -> Some (Not_found : command_error_code)
  | "not-registered" -> Some (Not_registered : command_error_code)
  | "none-pending" -> Some (None_pending : command_error_code)
  | _ -> None

type refusals_item = {
  name : string;
  operations : string list;
  code : command_error_code option;
  situation : string;
  message : string;
}

let refusals_item_json (r : refusals_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some
           ( "operations",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.operations );
         Option.map (fun v -> ("code", command_error_code_json v)) r.code;
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("message", (fun s -> `String s) r.message);
       ])

let refusals_item_of_json :
    Yojson.Safe.t -> (refusals_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only [ "name"; "operations"; "code"; "situation"; "message" ] members
      in
      let* v_name = required string "name" members in
      let* v_operations = required (list string) "operations" members in
      let* v_code =
        optional (enum command_error_code_of_value) "code" members
      in
      let* v_situation = required string "situation" members in
      let* v_message = required string "message" members in
      Ok
        ({
           name = v_name;
           operations = v_operations;
           code = v_code;
           situation = v_situation;
           message = v_message;
         }
          : refusals_item)
  | _ -> malformed ""

type failure_class = Transient | Deterministic | Withheld

let failure_class_value = function
  | (Transient : failure_class) -> "transient"
  | (Deterministic : failure_class) -> "deterministic"
  | (Withheld : failure_class) -> "withheld"

let failure_class_json v = `String (failure_class_value v)

let failure_class_of_value = function
  | "transient" -> Some (Transient : failure_class)
  | "deterministic" -> Some (Deterministic : failure_class)
  | "withheld" -> Some (Withheld : failure_class)
  | _ -> None

type errors_item = {
  name : string;
  situation : string;
  error : string;
  failure_class : failure_class;
}

let errors_item_json (r : errors_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("error", (fun s -> `String s) r.error);
         Option.Some ("failureClass", failure_class_json r.failure_class);
       ])

let errors_item_of_json : Yojson.Safe.t -> (errors_item, Fault.t) Stdlib.result
    =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "error"; "failureClass" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_error = required string "error" members in
      let* v_failure_class =
        required (enum failure_class_of_value) "failureClass" members
      in
      Ok
        ({
           name = v_name;
           situation = v_situation;
           error = v_error;
           failure_class = v_failure_class;
         }
          : errors_item)
  | _ -> malformed ""

type t = {
  comment : string;
  refusals : refusals_item list;
  errors : errors_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "refusals",
             (fun l -> `List (List.map refusals_item_json l)) r.refusals );
         Option.Some
           ("errors", (fun l -> `List (List.map errors_item_json l)) r.errors);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "refusals"; "errors" ] members in
      let* v_comment = required string "$comment" members in
      let* v_refusals =
        required (list (record refusals_item_of_json)) "refusals" members
      in
      let* v_errors =
        required (list (record errors_item_of_json)) "errors" members
      in
      Ok ({ comment = v_comment; refusals = v_refusals; errors = v_errors } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The words of the dispatcher's own refusals (JOBS.md \194\167 \
        Channels): for each situation it refuses an operation in itself, the \
        operations, the `message` of the CommandError it replies with on the \
        operation's failure channel, and its `code` where it carries one, word \
        for word. A refusal the dispatcher relays carries the relayed words, \
        not these: a vocabulary read's failure (for an Archivist that is not \
        connected, definitions/tables/gateway/messages.ml's failure \
        `peer-unavailable`), and the store's error. A text's `{name}` is \
        filled as the row's `situation` says. `errors` is each error the \
        dispatcher writes into a job's record on its own, with its failure \
        class.";
     refusals =
       [
         ({
            name = "without-user";
            operations =
              [
                "job:create";
                "job:take";
                "job:claim";
                "job:settle";
                "job:cancel-requested";
                "job:register-workers";
              ];
            code = None;
            situation =
              "A request with no `_userId`, refused before anything else is \
               looked at: each of these says who asks. The gateway stamps \
               `_userId` on every frame it accepts, so only a frame that \
               reached the bus around it is refused so. `{operation}` is the \
               request's channel.";
            message = "{operation} missing _userId (gateway injection)";
          }
           : refusals_item);
         ({
            name = "entity-type-not-registered";
            operations = [ "job:create"; "job:ask" ];
            code = None;
            situation =
              "A `mark` linking job, or a `yield` job, naming entity types \
               that are not registered (checks 2 and 5): `{types}` is each \
               that is not, in the order the job names them, joined by `, `.";
            message = "Entity type not registered: {types}";
          }
           : refusals_item);
         ({
            name = "tag-schema-not-registered";
            operations = [ "job:create"; "job:ask" ];
            code = None;
            situation =
              "A `mark` tagging job whose `schemaId` names no registered tag \
               schema (check 3): `{schemaId}` is the `schemaId`.";
            message = "Tag schema not registered: {schemaId}";
          }
           : refusals_item);
         ({
            name = "yield-parameter";
            operations = [ "job:create"; "job:ask" ];
            code = None;
            situation =
              "A `yield` job that yields a resource, given parameters \
               GenerationJobParams does not name (check 4): `{params}` is \
               each, in the order the job gives them, joined by `, `.";
            message = "a yield job takes no parameter {params}";
          }
           : refusals_item);
         ({
            name = "job-too-large";
            operations = [ "job:create"; "job:ask"; "job:settle" ];
            code = None;
            situation =
              "A job that no message could carry to its holder, with its \
               `context` and with all it can gain by its end (check 6). And a \
               `job:settle` that says a job is completed, with a result that \
               the job has no room for.";
            message = "The job is too large to be told of";
          }
           : refusals_item);
         ({
            name = "none-pending";
            operations = [ "job:claim" ];
            code = Some (None_pending : command_error_code);
            situation =
              "A `job:claim` for a worker that takes none of the jobs that \
               wait: a decline, not an error.";
            message = "No pending job matches the claim";
          }
           : refusals_item);
         ({
            name = "not-registered";
            operations = [ "job:claim" ];
            code = Some (Not_registered : command_error_code);
            situation =
              "A `job:claim` for a worker that its account has not registered, \
               or no longer.";
            message = "The worker is not registered";
          }
           : refusals_item);
         ({
            name = "job-not-found";
            operations =
              [
                "job:status-requested";
                "job:take";
                "job:settle";
                "job:cancel-requested";
              ];
            code = Some (Not_found : command_error_code);
            situation =
              "A request naming a job the queue holds no record of, never \
               created or let go of, or one it keeps no longer and has yet to \
               delete.";
            message = "Job not found";
          }
           : refusals_item);
         ({
            name = "result-of-another";
            operations = [ "job:settle" ];
            code = None;
            situation =
              "A `job:settle` that says a job is completed, with the result of \
               another kind of job than it is.";
            message = "The result is another kind of job's";
          }
           : refusals_item);
         ({
            name = "no-answer-in-time";
            operations =
              [ "job:take"; "job:claim"; "job:settle"; "job:cancel-requested" ];
            code = Some (Peer_unavailable : command_error_code);
            situation =
              "The Archivist did not answer in time, or the queue's own store \
               did not: `{who}` is `Archivist` or `queue's store`. Where the \
               Archivist answers that it cannot write, the refusal has this \
               code and the Archivist's words.";
            message = "The {who} did not answer in time";
          }
           : refusals_item);
         ({
            name = "list-not-sent";
            operations = [ "job:list-requested" ];
            code = None;
            situation =
              "A page of a `job:list-requested` that could not be sent, once \
               the transport gives up: `{why}` is why.";
            message = "The page could not be sent: {why}";
          }
           : refusals_item);
       ];
     errors =
       [
         ({
            name = "given-back-once-made";
            situation =
              "Whoever held a job that makes a resource gave it back, with no \
               stop asked for, once its resource was made. Nobody else could \
               make it again, or finish it.";
            error = "The job was given back after its resource was made";
            failure_class = (Deterministic : failure_class);
          }
           : errors_item);
       ];
   }
    : t)
