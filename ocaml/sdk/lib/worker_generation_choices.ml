(* Generated from protocol/specs/src/worker/generation-choices.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type tasks_item = { value : string; label : string; asks : string }

let tasks_item_json (r : tasks_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("value", (fun s -> `String s) r.value);
         Option.Some ("label", (fun s -> `String s) r.label);
         Option.Some ("asks", (fun s -> `String s) r.asks);
       ])

let tasks_item_of_json : Yojson.Safe.t -> (tasks_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "value"; "label"; "asks" ] members in
      let* v_value = required string "value" members in
      let* v_label = required string "label" members in
      let* v_asks = required string "asks" members in
      Ok ({ value = v_value; label = v_label; asks = v_asks } : tasks_item)
  | _ -> malformed ""

type structures_item = { value : string; label : string; asks : string }

let structures_item_json (r : structures_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("value", (fun s -> `String s) r.value);
         Option.Some ("label", (fun s -> `String s) r.label);
         Option.Some ("asks", (fun s -> `String s) r.asks);
       ])

let structures_item_of_json :
    Yojson.Safe.t -> (structures_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "value"; "label"; "asks" ] members in
      let* v_value = required string "value" members in
      let* v_label = required string "label" members in
      let* v_asks = required string "asks" members in
      Ok ({ value = v_value; label = v_label; asks = v_asks } : structures_item)
  | _ -> malformed ""

type t = {
  comment : string;
  tasks : tasks_item list;
  unset_task : string;
  structures : structures_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("tasks", (fun l -> `List (List.map tasks_item_json l)) r.tasks);
         Option.Some ("unsetTask", (fun s -> `String s) r.unset_task);
         Option.Some
           ( "structures",
             (fun l -> `List (List.map structures_item_json l)) r.structures );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only [ "$comment"; "tasks"; "unsetTask"; "structures" ] members
      in
      let* v_comment = required string "$comment" members in
      let* v_tasks =
        required (list (record tasks_item_of_json)) "tasks" members
      in
      let* v_unset_task = required string "unsetTask" members in
      let* v_structures =
        required (list (record structures_item_of_json)) "structures" members
      in
      Ok
        ({
           comment = v_comment;
           tasks = v_tasks;
           unset_task = v_unset_task;
           structures = v_structures;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "What a generation can be asked to make, and how it can be organized: \
        the values of GenerationJobRequest's `task` and `structure` a worker \
        has words of its own for (WORKER-SERVICE.md Y2), each with the label a \
        client offers it by. A client that offers them derives its choices \
        from here, in this order. Both stay strings: any other value goes to \
        the model as it is written. The words each value puts in the prompt \
        are definitions/tables/worker/prompt_cases.ml's, which has a yield \
        case stating each.";
     tasks =
       [
         ({
            value = "resource";
            label = "Article";
            asks = "A concise, informative resource about the job's title.";
          }
           : tasks_item);
         ({
            value = "answer";
            label = "Answer";
            asks =
              "A direct, concise answer to the question the job's title is, \
               from the context.";
          }
           : tasks_item);
         ({
            value = "summary";
            label = "Summary";
            asks = "A concise summary of what the job's title names.";
          }
           : tasks_item);
       ];
     unset_task = "resource";
     structures =
       [
         ({
            value = "prose";
            label = "Prose";
            asks = "Flowing paragraphs, with no section headings.";
          }
           : structures_item);
         ({
            value = "sections";
            label = "Sections";
            asks = "Titled sections of paragraphs.";
          }
           : structures_item);
         ({
            value = "chat";
            label = "Chat transcript";
            asks = "Alternating turns, each labeled with its speaker.";
          }
           : structures_item);
       ];
   }
    : t)
