(* Generated from protocol/specs/src/jobs/budgets.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type job_type = Mark | Yield

let job_type_value = function
  | (Mark : job_type) -> "mark"
  | (Yield : job_type) -> "yield"

let job_type_json v = `String (job_type_value v)

let job_type_of_value = function
  | "mark" -> Some (Mark : job_type)
  | "yield" -> Some (Yield : job_type)
  | _ -> None

type job_yield = Resource | Anchored_text

let job_yield_value = function
  | (Resource : job_yield) -> "resource"
  | (Anchored_text : job_yield) -> "anchored-text"

let job_yield_json v = `String (job_yield_value v)

let job_yield_of_value = function
  | "resource" -> Some (Resource : job_yield)
  | "anchored-text" -> Some (Anchored_text : job_yield)
  | _ -> None

type budgets_item = {
  job_type : job_type;
  yields : job_yield option;
  max_retries : int;
}

let budgets_item_json (r : budgets_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("jobType", job_type_json r.job_type);
         Option.map (fun v -> ("yields", job_yield_json v)) r.yields;
         Option.Some ("maxRetries", (fun n -> `Int n) r.max_retries);
       ])

let budgets_item_of_json :
    Yojson.Safe.t -> (budgets_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "jobType"; "yields"; "maxRetries" ] members in
      let* v_job_type = required (enum job_type_of_value) "jobType" members in
      let* v_yields = optional (enum job_yield_of_value) "yields" members in
      let* v_max_retries = required int "maxRetries" members in
      Ok
        ({
           job_type = v_job_type;
           yields = v_yields;
           max_retries = v_max_retries;
         }
          : budgets_item)
  | _ -> malformed ""

type t = { comment : string; budgets : budgets_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("budgets", (fun l -> `List (List.map budgets_item_json l)) r.budgets);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "budgets" ] members in
      let* v_comment = required string "$comment" members in
      let* v_budgets =
        required (list (record budgets_item_of_json)) "budgets" members
      in
      Ok ({ comment = v_comment; budgets = v_budgets } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The retry budget of each kind of job (JOBS.md \194\167 The record): \
        the `maxRetries` the dispatcher writes into a new job's record. One \
        row for `mark` jobs, and one for each thing a `yield` job yields \
        (JobYield). Whether a failed attempt is retried within the budget is \
        definitions/tables/jobs/retry_cases.ml's.";
     budgets =
       [
         ({ job_type = (Mark : job_type); yields = None; max_retries = 1 }
           : budgets_item);
         ({
            job_type = (Yield : job_type);
            yields = Some (Resource : job_yield);
            max_retries = 0;
          }
           : budgets_item);
         ({
            job_type = (Yield : job_type);
            yields = Some (Anchored_text : job_yield);
            max_retries = 1;
          }
           : budgets_item);
       ];
   }
    : t)
