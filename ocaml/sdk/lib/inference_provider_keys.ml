(* Generated from protocol/specs/src/inference/provider-keys.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type key = Always | Where_set | Never

let key_value = function
  | (Always : key) -> "always"
  | (Where_set : key) -> "where-set"
  | (Never : key) -> "never"

let key_json v = `String (key_value v)

let key_of_value = function
  | "always" -> Some (Always : key)
  | "where-set" -> Some (Where_set : key)
  | "never" -> Some (Never : key)
  | _ -> None

type providers_value = { key : key; called : string }

let providers_value_json (r : providers_value) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("key", key_json r.key);
         Option.Some ("called", (fun s -> `String s) r.called);
       ])

let providers_value_of_json :
    Yojson.Safe.t -> (providers_value, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "key"; "called" ] members in
      let* v_key = required (enum key_of_value) "key" members in
      let* v_called = required string "called" members in
      Ok ({ key = v_key; called = v_called } : providers_value)
  | _ -> malformed ""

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
        required (assoc (record providers_value_of_json)) "providers" members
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
        take one where whoever runs it set one. An Ollama takes none. `called` \
        is what a service's words call a provider, `key-required`'s `{called}` \
        among them.";
     providers =
       [
         ( "anthropic",
           ({ key = (Always : key); called = "Anthropic" } : providers_value) );
         ( "google",
           ({ key = (Always : key); called = "Google" } : providers_value) );
         ( "llamacpp",
           ({ key = (Where_set : key); called = "llama.cpp" } : providers_value)
         );
         ( "ollama",
           ({ key = (Never : key); called = "Ollama" } : providers_value) );
         ( "openai",
           ({ key = (Always : key); called = "OpenAI" } : providers_value) );
         ( "together",
           ({ key = (Always : key); called = "Together" } : providers_value) );
         ( "vllm",
           ({ key = (Where_set : key); called = "vLLM" } : providers_value) );
       ];
   }
    : t)
