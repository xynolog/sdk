(* Generated from protocol/specs/src/inference/provider-keys.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type providers_value = Always | Where_set | Never

let providers_value_value = function
  | (Always : providers_value) -> "always"
  | (Where_set : providers_value) -> "where-set"
  | (Never : providers_value) -> "never"

let providers_value_json v = `String (providers_value_value v)

let providers_value_of_value = function
  | "always" -> Some (Always : providers_value)
  | "where-set" -> Some (Where_set : providers_value)
  | "never" -> Some (Never : providers_value)
  | _ -> None

type t = { comment : string; providers : (string * providers_value) list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "providers",
             (fun l ->
               `Assoc (List.map (fun (k, v) -> (k, providers_value_json v)) l))
               r.providers );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "providers" ] members in
      let* v_comment = required string "$comment" members in
      let* v_providers =
        required (assoc (enum providers_value_of_value)) "providers" members
      in
      Ok ({ comment = v_comment; providers = v_providers } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "Which inference providers take a key (WORKER-SERVICE.md B4, \
        LIBRARIAN.md \194\167 Settings), as each factory that makes an \
        engine's client decides it: a key is the value of the variable an \
        engine's `apiKeyEnv` names. A client of a provider that `always` takes \
        one is refused where none is given \
        (definitions/tables/worker/messages.ml's `key-required`). The \
        companies' APIs always take one. A llama.cpp server and a vLLM server \
        take one where whoever runs it set one. An Ollama takes none.";
     providers =
       [
         ("anthropic", (Always : providers_value));
         ("google", (Always : providers_value));
         ("llamacpp", (Where_set : providers_value));
         ("ollama", (Never : providers_value));
         ("openai", (Always : providers_value));
         ("together", (Always : providers_value));
         ("vllm", (Where_set : providers_value));
       ];
   }
    : t)
