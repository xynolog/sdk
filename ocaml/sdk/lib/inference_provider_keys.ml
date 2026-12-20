(* Generated from protocol/specs/src/inference/provider-keys.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type inference_provider =
  | Anthropic
  | Google
  | Llamacpp
  | Ollama
  | Openai
  | Together
  | Vllm

let inference_provider_value = function
  | (Anthropic : inference_provider) -> "anthropic"
  | (Google : inference_provider) -> "google"
  | (Llamacpp : inference_provider) -> "llamacpp"
  | (Ollama : inference_provider) -> "ollama"
  | (Openai : inference_provider) -> "openai"
  | (Together : inference_provider) -> "together"
  | (Vllm : inference_provider) -> "vllm"

let inference_provider_json v = `String (inference_provider_value v)

let inference_provider_of_value = function
  | "anthropic" -> Some (Anthropic : inference_provider)
  | "google" -> Some (Google : inference_provider)
  | "llamacpp" -> Some (Llamacpp : inference_provider)
  | "ollama" -> Some (Ollama : inference_provider)
  | "openai" -> Some (Openai : inference_provider)
  | "together" -> Some (Together : inference_provider)
  | "vllm" -> Some (Vllm : inference_provider)
  | _ -> None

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

type t = {
  comment : string;
  providers : (inference_provider * providers_value) list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "providers",
             (fun l ->
               `Assoc
                 (List.map
                    (fun (k, v) ->
                      (inference_provider_value k, providers_value_json v))
                    l))
               r.providers );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "providers" ] members in
      let* v_comment = required string "$comment" members in
      let* v_providers =
        required
          (enum_assoc inference_provider_of_value
             (record providers_value_of_json))
          "providers" members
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
         ( (Anthropic : inference_provider),
           ({ key = (Always : key); called = "Anthropic" } : providers_value) );
         ( (Google : inference_provider),
           ({ key = (Always : key); called = "Google" } : providers_value) );
         ( (Llamacpp : inference_provider),
           ({ key = (Where_set : key); called = "llama.cpp" } : providers_value)
         );
         ( (Ollama : inference_provider),
           ({ key = (Never : key); called = "Ollama" } : providers_value) );
         ( (Openai : inference_provider),
           ({ key = (Always : key); called = "OpenAI" } : providers_value) );
         ( (Together : inference_provider),
           ({ key = (Always : key); called = "Together" } : providers_value) );
         ( (Vllm : inference_provider),
           ({ key = (Where_set : key); called = "vLLM" } : providers_value) );
       ];
   }
    : t)
