(* Generated from protocol/specs/src/worker/messages.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type own_boot_refusal = { name : string; situation : string; refusal : string }

let own_boot_refusal_json (r : own_boot_refusal) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("refusal", (fun s -> `String s) r.refusal);
       ])

let own_boot_refusal_of_json :
    Yojson.Safe.t -> (own_boot_refusal, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "refusal" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_refusal = required string "refusal" members in
      Ok
        ({ name = v_name; situation = v_situation; refusal = v_refusal }
          : own_boot_refusal)
  | _ -> malformed ""

type shared_boot_refusal = {
  name : string;
  situation : string;
  boot_refusal : string;
}

let shared_boot_refusal_json (r : shared_boot_refusal) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("bootRefusal", (fun s -> `String s) r.boot_refusal);
       ])

let shared_boot_refusal_of_json :
    Yojson.Safe.t -> (shared_boot_refusal, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "bootRefusal" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_boot_refusal = required string "bootRefusal" members in
      Ok
        ({
           name = v_name;
           situation = v_situation;
           boot_refusal = v_boot_refusal;
         }
          : shared_boot_refusal)
  | _ -> malformed ""

type boot_item =
  | Own_boot_refusal of own_boot_refusal
  | Shared_boot_refusal of shared_boot_refusal

let boot_item_json = function
  | (Own_boot_refusal v : boot_item) -> own_boot_refusal_json v
  | (Shared_boot_refusal v : boot_item) -> shared_boot_refusal_json v

let boot_item_of_json : Yojson.Safe.t -> (boot_item, Fault.t) Stdlib.result =
  let open Table_codec in
  one_of
    [
      Members
        {
          required = [ "name"; "situation"; "refusal" ];
          stated = [ "name"; "situation"; "refusal" ];
          fixed = [];
          read =
            (fun json ->
              Result.map
                (fun v -> (Own_boot_refusal v : boot_item))
                ((record own_boot_refusal_of_json) "" json));
        };
      Members
        {
          required = [ "name"; "situation"; "bootRefusal" ];
          stated = [ "name"; "situation"; "bootRefusal" ];
          fixed = [];
          read =
            (fun json ->
              Result.map
                (fun v -> (Shared_boot_refusal v : boot_item))
                ((record shared_boot_refusal_of_json) "" json));
        };
    ]
    ""

type reasons_item = { name : string; situation : string; line : string }

let reasons_item_json (r : reasons_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("line", (fun s -> `String s) r.line);
       ])

let reasons_item_of_json :
    Yojson.Safe.t -> (reasons_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "line" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_line = required string "line" members in
      Ok
        ({ name = v_name; situation = v_situation; line = v_line }
          : reasons_item)
  | _ -> malformed ""

type job = { mark : string; yield : string }

let job_json (r : job) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("mark", (fun s -> `String s) r.mark);
         Option.Some ("yield", (fun s -> `String s) r.yield);
       ])

let job_of_json : Yojson.Safe.t -> (job, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "mark"; "yield" ] members in
      let* v_mark = required string "mark" members in
      let* v_yield = required string "yield" members in
      Ok ({ mark = v_mark; yield = v_yield } : job)
  | _ -> malformed ""

type errors_item = { name : string; situation : string; error : string }

let errors_item_json (r : errors_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("error", (fun s -> `String s) r.error);
       ])

let errors_item_of_json : Yojson.Safe.t -> (errors_item, Fault.t) Stdlib.result
    =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "error" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_error = required string "error" members in
      Ok
        ({ name = v_name; situation = v_situation; error = v_error }
          : errors_item)
  | _ -> malformed ""

type factory_item = { name : string; situation : string; refused : string }

let factory_item_json (r : factory_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("refused", (fun s -> `String s) r.refused);
       ])

let factory_item_of_json :
    Yojson.Safe.t -> (factory_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "refused" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_refused = required string "refused" members in
      Ok
        ({ name = v_name; situation = v_situation; refused = v_refused }
          : factory_item)
  | _ -> malformed ""

type details_item = { name : string; situation : string; detail : string }

let details_item_json (r : details_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("detail", (fun s -> `String s) r.detail);
       ])

let details_item_of_json :
    Yojson.Safe.t -> (details_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "detail" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_detail = required string "detail" members in
      Ok
        ({ name = v_name; situation = v_situation; detail = v_detail }
          : details_item)
  | _ -> malformed ""

type waits_item = { name : string; situation : string; said : string }

let waits_item_json (r : waits_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("said", (fun s -> `String s) r.said);
       ])

let waits_item_of_json : Yojson.Safe.t -> (waits_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "said" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_said = required string "said" members in
      Ok
        ({ name = v_name; situation = v_situation; said = v_said } : waits_item)
  | _ -> malformed ""

type said_item = { name : string; situation : string; said : string }

let said_item_json (r : said_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("said", (fun s -> `String s) r.said);
       ])

let said_item_of_json : Yojson.Safe.t -> (said_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "said" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_said = required string "said" members in
      Ok ({ name = v_name; situation = v_situation; said = v_said } : said_item)
  | _ -> malformed ""

type stop_details_item = { name : string; situation : string; said : string }

let stop_details_item_json (r : stop_details_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("said", (fun s -> `String s) r.said);
       ])

let stop_details_item_of_json :
    Yojson.Safe.t -> (stop_details_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "said" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_said = required string "said" members in
      Ok
        ({ name = v_name; situation = v_situation; said = v_said }
          : stop_details_item)
  | _ -> malformed ""

type log_level = Error | Warn | Info | Http | Debug

let log_level_value = function
  | (Error : log_level) -> "error"
  | (Warn : log_level) -> "warn"
  | (Info : log_level) -> "info"
  | (Http : log_level) -> "http"
  | (Debug : log_level) -> "debug"

let log_level_json v = `String (log_level_value v)

let log_level_of_value = function
  | "error" -> Some (Error : log_level)
  | "warn" -> Some (Warn : log_level)
  | "info" -> Some (Info : log_level)
  | "http" -> Some (Http : log_level)
  | "debug" -> Some (Debug : log_level)
  | _ -> None

type smelter_messages_logged_item = {
  name : string;
  level : log_level;
  situation : string;
  message : string;
  fields : (string * string) list;
  carries : string list;
}

let smelter_messages_logged_item_json (r : smelter_messages_logged_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("level", log_level_json r.level);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("message", (fun s -> `String s) r.message);
         Option.Some
           ( "fields",
             (fun l ->
               `Assoc (List.map (fun (k, v) -> (k, (fun s -> `String s) v)) l))
               r.fields );
         Option.Some
           ( "carries",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.carries );
       ])

let smelter_messages_logged_item_of_json :
    Yojson.Safe.t -> (smelter_messages_logged_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [ "name"; "level"; "situation"; "message"; "fields"; "carries" ]
          members
      in
      let* v_name = required string "name" members in
      let* v_level = required (enum log_level_of_value) "level" members in
      let* v_situation = required string "situation" members in
      let* v_message = required string "message" members in
      let* v_fields = required (assoc string) "fields" members in
      let* v_carries = required (list string) "carries" members in
      Ok
        ({
           name = v_name;
           level = v_level;
           situation = v_situation;
           message = v_message;
           fields = v_fields;
           carries = v_carries;
         }
          : smelter_messages_logged_item)
  | _ -> malformed ""

type t = {
  comment : string;
  boot : boot_item list;
  reasons : reasons_item list;
  job : job;
  errors : errors_item list;
  factory : factory_item list;
  details : details_item list;
  waits : waits_item list;
  said : said_item list;
  stop_details : stop_details_item list;
  logged : smelter_messages_logged_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("boot", (fun l -> `List (List.map boot_item_json l)) r.boot);
         Option.Some
           ("reasons", (fun l -> `List (List.map reasons_item_json l)) r.reasons);
         Option.Some ("job", job_json r.job);
         Option.Some
           ("errors", (fun l -> `List (List.map errors_item_json l)) r.errors);
         Option.Some
           ("factory", (fun l -> `List (List.map factory_item_json l)) r.factory);
         Option.Some
           ("details", (fun l -> `List (List.map details_item_json l)) r.details);
         Option.Some
           ("waits", (fun l -> `List (List.map waits_item_json l)) r.waits);
         Option.Some
           ("said", (fun l -> `List (List.map said_item_json l)) r.said);
         Option.Some
           ( "stopDetails",
             (fun l -> `List (List.map stop_details_item_json l)) r.stop_details
           );
         Option.Some
           ( "logged",
             (fun l -> `List (List.map smelter_messages_logged_item_json l))
               r.logged );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [
            "$comment";
            "boot";
            "reasons";
            "job";
            "errors";
            "factory";
            "details";
            "waits";
            "said";
            "stopDetails";
            "logged";
          ]
          members
      in
      let* v_comment = required string "$comment" members in
      let* v_boot = required (list (record boot_item_of_json)) "boot" members in
      let* v_reasons =
        required (list (record reasons_item_of_json)) "reasons" members
      in
      let* v_job = required (record job_of_json) "job" members in
      let* v_errors =
        required (list (record errors_item_of_json)) "errors" members
      in
      let* v_factory =
        required (list (record factory_item_of_json)) "factory" members
      in
      let* v_details =
        required (list (record details_item_of_json)) "details" members
      in
      let* v_waits =
        required (list (record waits_item_of_json)) "waits" members
      in
      let* v_said = required (list (record said_item_of_json)) "said" members in
      let* v_stop_details =
        required (list (record stop_details_item_of_json)) "stopDetails" members
      in
      let* v_logged =
        required
          (list (record smelter_messages_logged_item_of_json))
          "logged" members
      in
      Ok
        ({
           comment = v_comment;
           boot = v_boot;
           reasons = v_reasons;
           job = v_job;
           errors = v_errors;
           factory = v_factory;
           details = v_details;
           waits = v_waits;
           said = v_said;
           stop_details = v_stop_details;
           logged = v_logged;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The words of a Worker service's refusals to start, of the errors it \
        fails a job with, and of the messages it logs that a reader of its \
        output relies on (WORKER-SERVICE.md), word for word. A text's `{name}` \
        is filled as the row's `situation` says, and nothing else in it \
        varies; a hole whose words the situation says vary is some text on one \
        line. `boot` is each refusal to start, written in \
        definitions/tables/service_environment/boot_refusals.ml's `line`, \
        once, to stderr, before the service exits with that table's \
        `exitCode`: a row that names `bootRefusal` is that table's refusal of \
        that name, its `{service}` `worker` and its `{schema}` `WorkerConfig`; \
        any other row is the worker's own. `reasons` is each line of the \
        `{reasons}` of `invalid`. `job` is how an error names the job, by its \
        type, as `{job}`. `errors` is each error a job is failed with whose \
        words a clause of WORKER-SERVICE.md names; an error no clause names is \
        the implementation's to word; an error that repeats what another said \
        (the record's refusal of a resource or of a commit, the claim's of a \
        job the worker stopped holding) is that one's words, not these. \
        `factory` is each refusal of the factory that makes an engine's \
        client, carried as the `{refused}` of a refusal to start, of this \
        table's `boot` and of definitions/tables/librarian/messages.ml's. \
        `details`, `waits`, `said` and `stopDetails` are the words a hole of \
        an error is made of: `unreadable`'s `{detail}`, `wait-stated`'s \
        `{said}`, the `{said}` of `anthropic-refused`, of `pdf-cut-off` and of \
        `pdf-uncompiled`, and `withheld`'s `{why}`. `logged` is each message a \
        Worker service logs that no other service logs, at its `level`, with \
        the facts named in `fields`, each of the form given, and the facts \
        named in `carries` beside them. A message other services log too, such \
        as `confirmed`, is definitions/tables/service_telemetry/messages.ml's, \
        but for what an engine's driver logs of its generations and what a \
        limits answer logs of the engines it leaves out: a Librarian asks its \
        models through the same drivers and answers its limits requests the \
        same way, and logs these rows as they are, as an error a driver fails \
        with is one of `errors` in a Librarian too.";
     boot =
       [
         (Shared_boot_refusal
            ({
               name = "unnamed";
               situation =
                 "Started without `--config <path>` or `--config=<path>` \
                  naming a path.";
               boot_refusal = "unnamed";
             }
              : shared_boot_refusal)
           : boot_item);
         (Shared_boot_refusal
            ({
               name = "unreadable";
               situation = "The path names no file the service can read.";
               boot_refusal = "unreadable";
             }
              : shared_boot_refusal)
           : boot_item);
         (Shared_boot_refusal
            ({
               name = "not-json";
               situation = "The file is not JSON.";
               boot_refusal = "not-json";
             }
              : shared_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "invalid";
               situation =
                 "The document is not a WorkerConfig: `{path}` is the path as \
                  it was given, and `{reasons}` one line of `reasons`, for the \
                  first way it is not.";
               refusal =
                 "{path} is not a worker configuration document (WorkerConfig):\n\
                  {reasons}";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "key-unset";
               situation = "`XYNOLOG_OIDC_CLIENT_KEY` is unset or empty.";
               refusal =
                 "XYNOLOG_OIDC_CLIENT_KEY is not set in the worker's \
                  environment: a worker signs in as a service account";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "key-unreadable";
               situation =
                 "`XYNOLOG_OIDC_CLIENT_KEY` is not a PEM private key the \
                  service can read without a passphrase.";
               refusal =
                 "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not \
                  an unencrypted PEM private key";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "key-not-rsa";
               situation =
                 "`XYNOLOG_OIDC_CLIENT_KEY` is a private key that is not RSA.";
               refusal =
                 "XYNOLOG_OIDC_CLIENT_KEY in the worker's environment is not \
                  an RSA key: a worker signs its assertions with RS256";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "api-key-unset";
               situation =
                 "An engine names, by its `apiKeyEnv`, a variable that is \
                  unset or empty: `{knowledgeBase}` is the index of its \
                  knowledge base in `knowledgeBases`, and `{engine}` its index \
                  in that one's `engines`, each in decimal digits.";
               refusal =
                 "knowledgeBases[{knowledgeBase}].engines[{engine}].apiKeyEnv \
                  names a variable that is not set in the worker's environment";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "api-key-unnamed";
               situation =
                 "An engine whose provider always takes a key \
                  (definitions/tables/inference/provider_keys.ml) names no \
                  variable for one by its `apiKeyEnv`: `{knowledgeBase}` is \
                  the index of its knowledge base in `knowledgeBases`, and \
                  `{engine}` its index in that one's `engines`, each in \
                  decimal digits, `{provider}` its provider, and `{refused}` \
                  `factory`'s `key-required`.";
               refusal =
                 "knowledgeBases[{knowledgeBase}].engines[{engine}].apiKeyEnv \
                  is not stated, and \
                  knowledgeBases[{knowledgeBase}].engines[{engine}].engine.provider \
                  is {provider}: {refused}";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "catalogue-refused";
               situation =
                 "An engine whose client is made with what the model catalogue \
                  says of its model, where the file `modelCatalogue` names \
                  cannot be read or states nothing of the model: `{catalogue}` \
                  is `modelCatalogue`, `{knowledgeBase}` the index of the \
                  engine's knowledge base in `knowledgeBases`, and `{engine}` \
                  its index in that one's `engines`, each in decimal digits, \
                  and `{refused}` `factory`'s `catalogue-unreadable` or \
                  `catalogue-lacks-model`.";
               refusal =
                 "modelCatalogue names {catalogue}, which does not serve \
                  knowledgeBases[{knowledgeBase}].engines[{engine}]: {refused}";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "provider-unmade";
               situation =
                 "An engine of a provider the implementation makes no client \
                  of: `{knowledgeBase}` is the index of its knowledge base in \
                  `knowledgeBases`, and `{engine}` its index in that one's \
                  `engines`, each in decimal digits, `{provider}` its \
                  provider, and `{refused}` `factory`'s `not-made`.";
               refusal =
                 "knowledgeBases[{knowledgeBase}].engines[{engine}].engine.provider \
                  is {provider}: {refused}";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "domain-twice";
               situation =
                 "Two of `knowledgeBases` name one `domain`: `{later}` is the \
                  index of the later, and `{earlier}` of the earlier, each in \
                  decimal digits.";
               refusal =
                 "knowledgeBases[{later}].domain is the domain of \
                  knowledgeBases[{earlier}]: a worker serves a knowledge base \
                  once";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "none-admits";
               situation =
                 "Every knowledge base refused the service before any was \
                  confirmed.";
               refusal =
                 "No knowledge base admits this worker: each of its \
                  knowledgeBases refused it";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "cannot-listen";
               situation =
                 "The service cannot listen on its `port`: `{port}` is the \
                  port, in decimal digits, and `{why}` the system's reason, \
                  which varies.";
               refusal = "Cannot listen on port {port}: {why}";
             }
              : own_boot_refusal)
           : boot_item);
       ];
     reasons =
       [
         ({
            name = "missing";
            situation =
              "An object without a member its schema requires: `{member}` is \
               the member's name.";
            line = "  Missing required property: {member}";
          }
           : reasons_item);
         ({
            name = "other";
            situation =
              "Any other way the document is not its schema's: `{member}` is \
               the names on the way from the document to the member, joined by \
               `.`, with no index of an array.";
            line = "  {member}: is not what the schema states";
          }
           : reasons_item);
       ];
     job = ({ mark = "mark ({motivation})"; yield = "yield" } : job);
     errors =
       [
         ({
            name = "unextractable";
            situation =
              "A job on a resource whose media type has no text the worker can \
               read: `{resourceId}` is the resource, and `{mediaType}` its \
               media type.";
            error =
              "Cannot run {job} on resource {resourceId}: media type \
               '{mediaType}' has no extractable text to analyze";
          }
           : errors_item);
         ({
            name = "not-settled";
            situation =
              "A job on a resource whose anchored text the Smelter has not yet \
               settled: `{resourceId}` is the resource.";
            error =
              "Anchored text not yet derived for resource {resourceId} \
               \226\128\148 Smelter has not settled; retrying";
          }
           : errors_item);
         ({
            name = "anchored-declined";
            situation =
              "A job on a resource the anchored-text consult declines: \
               `{resourceId}` is the resource, and `{declined}` what the \
               consult answered, `no-map` or `unknown`.";
            error =
              "Cannot run {job} on resource {resourceId}: anchored-text \
               consult returned '{declined}'";
          }
           : errors_item);
         ({
            name = "not-served";
            situation =
              "A job of a motivation the engine that took it does not serve.";
            error = "Worker not configured for job: {job}";
          }
           : errors_item);
         ({
            name = "no-processor";
            situation = "A tagging job handed over without the schema it names.";
            error = "No processor for job: {job}";
          }
           : errors_item);
         ({
            name = "window-too-small";
            situation =
              "A model whose window leaves a piece 64 tokens or fewer: \
               `{contextTokens}` is the window, `{scaffoldTokens}` the tokens \
               of the prompt without its piece, and `{inputBudget}` what is \
               left, each in decimal digits.";
            error =
              "Inference window too small for detection: context \
               {contextTokens} tokens minus scaffold {scaffoldTokens} leaves \
               an input budget of {inputBudget} (need > 64). Use a model with \
               a larger context window or reduce the prompt scaffold.";
          }
           : errors_item);
         ({
            name = "ollama-refused";
            situation =
              "An Ollama engine's generation refused: `{status}` is the \
               status, and `{body}` the body, as it was sent.";
            error = "Ollama API error ({status}): {body}";
          }
           : errors_item);
         ({
            name = "anthropic-refused";
            situation =
              "An Anthropic engine's request refused: `{said}` is `said`'s \
               `anthropic`.";
            error = "{said}";
          }
           : errors_item);
         ({
            name = "unreadable";
            situation =
              "An answer that cannot be read: `{detail}` is one of `details`, \
               and `{stopReason}` why the model stopped, `end_turn` where an \
               Ollama engine's says `stop`.";
            error =
              "Structured response could not be read: {detail} (stop_reason: \
               {stopReason})";
          }
           : errors_item);
         ({
            name = "wait-stated";
            situation =
              "A refusal whose stated wait is over 120 seconds: `{failure}` is \
               the refusal's error, `anthropic-refused` or \
               `anthropic-limits-refused`, and `{said}` one of `waits`.";
            error =
              "{failure}; the provider said to wait ({said}), which is longer \
               than the 120 seconds this driver waits";
          }
           : errors_item);
         ({
            name = "withheld";
            situation =
              "An answer the provider withheld, an Anthropic `stop_reason` of \
               `refusal`: `{why}` is made of `stopDetails`' parts, each where \
               its situation holds. A streamed answer states its \
               `stop_details` on its `message_delta` event, beside its \
               `stop_reason`.";
            error = "The provider withheld its answer: refusal{why}";
          }
           : errors_item);
         ({
            name = "no-structured-outputs";
            situation =
              "A mark job on an Anthropic model the Models API does not report \
               strict structured outputs for: `{model}` is the model.";
            error =
              "Model '{model}' does not report support for strict structured \
               outputs (Models API capabilities.structured_outputs). It is \
               refused: a generation the provider does not hold to the schema \
               can come back unreadable. Give the agent that does this work a \
               model that reports supported: true.";
          }
           : errors_item);
         ({
            name = "ollama-limits-refused";
            situation =
              "`/api/show` refused: `{model}` is the model, `{status}` the \
               status, and `{said}` the body, as it was sent.";
            error =
              "Failed to discover model limits for '{model}' from Ollama's \
               /api/show: refused with status {status}: {said}";
          }
           : errors_item);
         ({
            name = "anthropic-limits-refused";
            situation =
              "The Models API refused: `{model}` is the model, `{status}` the \
               status, and `{said}` what `anthropic-refused` says of the \
               refusal.";
            error =
              "Failed to discover model limits for '{model}' from the Models \
               API: refused with status {status}: {said}";
          }
           : errors_item);
         ({
            name = "no-context-length";
            situation =
              "`/api/show` answered with no context length: `{model}` is the \
               model.";
            error = "/api/show reports no context length for '{model}'";
          }
           : errors_item);
         ({
            name = "no-ceilings";
            situation =
              "The Models API answered without a `max_input_tokens` or without \
               a `max_tokens`, or with either null: `{model}` is the model.";
            error =
              "Models API reports no context/output ceilings for '{model}'";
          }
           : errors_item);
         ({
            name = "anthropic-limits-unanswered";
            situation =
              "A request that learns an Anthropic model's limits that ended \
               with no answer and no status on every asking, as a connection \
               that ends unanswered does: `{model}` is the model.";
            error =
              "Failed to discover model limits for '{model}' from the Models \
               API";
          }
           : errors_item);
         ({
            name = "unsupported-output";
            situation =
              "A yield job for a media type the worker does not generate: \
               `{mediaType}` is the job's `outputMediaType`, and \
               `{generatable}` each media type \
               definitions/tables/media_types/registry.ml says is generatable, \
               in its order, joined by ` or `.";
            error =
              "Unsupported outputMediaType for generation: {mediaType}. \
               Generation produces {generatable}.";
          }
           : errors_item);
         ({
            name = "over-window";
            situation =
              "A generation on an Ollama engine whose prompt and length are \
               together over its model's window, in tokens as \
               WORKER-SERVICE.md D3 counts them, refused before it is asked: a \
               yield job's (Y2), and any other the engine's driver is asked \
               for, a Librarian's among them. `{promptTokens}` is the tokens \
               of the prompt, `{maxTokens}` the tokens asked for, a yield \
               job's `maxTokens`, `{model}` the model, and `{contextTokens}` \
               its window, each number in decimal digits.";
            error =
              "The prompt (~{promptTokens} tokens) and the {maxTokens} tokens \
               asked for are together over the context window of '{model}' \
               ({contextTokens} tokens)";
          }
           : errors_item);
         ({
            name = "pdf-cut-off";
            situation =
              "A yield job to PDF whose model was cut off in a source that \
               does not compile (Y12): `{maxTokens}` is the tokens asked for, \
               in decimal digits, and `{said}` what the compiler said, which \
               varies, or `said`'s `compile-timed-out`.";
            error =
              "Generation stopped at the maxTokens ceiling ({maxTokens} \
               tokens) and the cut-off Typst source does not compile \
               \226\128\148 repair cannot help; raise maxTokens. Compile \
               error: {said}";
          }
           : errors_item);
         ({
            name = "pdf-uncompiled";
            situation =
              "A yield job to PDF whose source did not compile, and neither \
               did either repair of it (Y12): `{said}` is what the compiler \
               said of the last, which varies, or `said`'s \
               `compile-timed-out`.";
            error = "Typst compilation failed after 2 repair attempts: {said}";
          }
           : errors_item);
         ({
            name = "output-too-large";
            situation =
              "A yield job that made a document of more than 209715200 bytes \
               (Y14): `{bytes}` is how many it is, in decimal digits.";
            error =
              "Generated artifact exceeds the output byte budget: {bytes} \
               bytes > 209715200. Refusing a runaway generation.";
          }
           : errors_item);
       ];
     factory =
       [
         ({
            name = "key-required";
            situation =
              "A provider that always takes a key, given none: `{called}` is \
               the provider's `called` in \
               definitions/tables/inference/provider_keys.ml.";
            refused = "api_key is required for the {called} inference client";
          }
           : factory_item);
         ({
            name = "catalogue-unreadable";
            situation =
              "A provider whose client is made with what the model catalogue \
               says of its model, where the catalogue's file cannot be read as \
               one: `{why}` is the reader's reason, which varies.";
            refused = "the model catalogue cannot be read: {why}";
          }
           : factory_item);
         ({
            name = "catalogue-lacks-model";
            situation =
              "A provider whose client is made with what the model catalogue \
               says of its model, where the catalogue states nothing of that \
               model: `{generatedAt}` is when the catalogue says it was made, \
               as it says it, `{model}` the model, and `{provider}` the \
               provider.";
            refused =
              "the model catalogue (models.dev, {generatedAt}) states nothing \
               of the model {model} of the provider {provider}";
          }
           : factory_item);
         ({
            name = "not-made";
            situation =
              "A provider the implementation makes no client of: `{provider}` \
               is the provider.";
            refused =
              "this implementation makes no client of the provider {provider}";
          }
           : factory_item);
       ];
     details =
       [
         ({
            name = "not-json";
            situation = "An answer that is not JSON.";
            detail = "response is not valid JSON";
          }
           : details_item);
         ({
            name = "not-array";
            situation =
              "An answer that is JSON and not an array: `{kind}` is what it \
               is, `object`, `string`, `number`, `boolean` or `null`.";
            detail = "parsed to {kind}, not an array";
          }
           : details_item);
         ({
            name = "empty";
            situation = "An answer with no text.";
            detail = "response is empty";
          }
           : details_item);
         ({
            name = "not-an-object";
            situation =
              "An Ollama engine's answer whose body is not a JSON object, so \
               that it states no text and no reason the model stopped, which \
               is then `unknown`.";
            detail = "the provider's answer is not a JSON object";
          }
           : details_item);
       ];
     waits =
       [
         ({
            name = "seconds";
            situation = "A `retry-after` of `{seconds}`, as it was sent.";
            said = "retry-after: {seconds}";
          }
           : waits_item);
         ({
            name = "milliseconds";
            situation =
              "A `retry-after-ms` of `{milliseconds}`, as it was sent.";
            said = "retry-after-ms: {milliseconds}";
          }
           : waits_item);
       ];
     said =
       [
         ({
            name = "anthropic";
            situation =
              "An Anthropic engine's request refused: `{status}` is the \
               refusal's status, in decimal digits, and `{message}` the words \
               of its body's `error.message`, or the body as it was sent where \
               it is not JSON whose `error` has a `message` that is a text.";
            said = "Anthropic API error ({status}): {message}";
          }
           : said_item);
         ({
            name = "compile-timed-out";
            situation =
              "A PDF's source whose compile was ended (Y19), in the place of \
               what the compiler says of one it refuses, wherever that is \
               said: `{seconds}` is `pdfCompileTimeoutMs` in \
               definitions/tables/client/timing.ml, in seconds, in decimal \
               digits.";
            said =
              "error: the source was still compiling after {seconds} seconds \
               and was stopped. Look for a loop that runs too long";
          }
           : said_item);
       ];
     stop_details =
       [
         ({
            name = "category";
            situation =
              "The withheld answer's `stop_details.category` is a text that is \
               not empty: `{category}` is that text. It is null or absent \
               where the refusal maps to no category the provider names.";
            said = " ({category})";
          }
           : stop_details_item);
         ({
            name = "explanation";
            situation =
              "The withheld answer's `stop_details.explanation` is a text that \
               is not empty: `{explanation}` is that text. It is null or \
               absent where the refusal maps to no category the provider \
               names.";
            said = ": {explanation}";
          }
           : stop_details_item);
       ];
     logged =
       [
         ({
            name = "refused";
            level = (Error : log_level);
            situation =
              "A knowledge base that refused the worker: `{domain}` is its \
               domain. `reason` says why.";
            message = "Knowledge base refused the worker";
            fields = [ ("domain", "{domain}") ];
            carries = [ "reason" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "trouble";
            level = (Warn : log_level);
            situation =
              "A knowledge base in trouble, which the worker starts again: \
               `{domain}` is its domain. `error` says what the trouble was, \
               and `waitMs` how long it waits, in milliseconds.";
            message = "Knowledge base in trouble \226\128\148 starting it again";
            fields = [ ("domain", "{domain}") ];
            carries = [ "error"; "waitMs" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "ollama-asked";
            level = (Debug : log_level);
            situation =
              "An Ollama engine's generation, before it is asked \
               (WORKER-SERVICE.md D1): `{model}` is the model, \
               `{promptLength}` the prompt's length in code points, and \
               `{maxTokens}` the tokens asked for, each number in decimal \
               digits. `temperature` is the temperature asked for, and \
               `structured` whether the answer is to be an array of objects.";
            message = "Generating text with Ollama";
            fields =
              [
                ("model", "{model}");
                ("promptLength", "{promptLength}");
                ("maxTokens", "{maxTokens}");
              ];
            carries = [ "temperature"; "structured" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "ollama-thinking";
            level = (Warn : log_level);
            situation =
              "An Ollama engine's answer that carries a `thinking` although it \
               was asked with `think: false`, said once for the answer: \
               `{model}` is the model, and `{thinkingChars}` the length of its \
               `thinking` in code points, in decimal digits.";
            message = "Model produced hidden thinking despite think:false";
            fields =
              [ ("model", "{model}"); ("thinkingChars", "{thinkingChars}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "ollama-refused";
            level = (Error : log_level);
            situation =
              "An Ollama engine's generation refused (`ollama-refused`): \
               `{model}` is the model, `{status}` the status, in decimal \
               digits, and `{body}` the body, as it was sent.";
            message = "Ollama API error";
            fields =
              [
                ("model", "{model}"); ("status", "{status}"); ("body", "{body}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "ollama-empty";
            level = (Error : log_level);
            situation =
              "An Ollama engine's answer with no text (`details`' `empty`): \
               `{model}` is the model, and `{stopReason}` why the model \
               stopped, as `unreadable` says it. `thinkingChars` is the length \
               of its `thinking` in code points, or null where it carries \
               none.";
            message = "Empty response from Ollama";
            fields = [ ("model", "{model}"); ("stopReason", "{stopReason}") ];
            carries = [ "thinkingChars" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "ollama-answered";
            level = (Info : log_level);
            situation =
              "An Ollama engine's generation answered with text: `{model}` is \
               the model, `{textLength}` the text's length in code points, in \
               decimal digits, and `{stopReason}` why the model stopped, as \
               `unreadable` says it.";
            message = "Text generation completed";
            fields =
              [
                ("model", "{model}");
                ("textLength", "{textLength}");
                ("stopReason", "{stopReason}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "anthropic-asked";
            level = (Debug : log_level);
            situation =
              "An Anthropic engine's generation of text, before it is asked \
               (WORKER-SERVICE.md D20, Y9): `{model}` is the model, \
               `{promptLength}` the prompt's length in code points, and \
               `{maxTokens}` the tokens asked for, each number in decimal \
               digits. `temperature` is the temperature the caller asked for, \
               which is not sent.";
            message = "Generating text with inference client";
            fields =
              [
                ("model", "{model}");
                ("promptLength", "{promptLength}");
                ("maxTokens", "{maxTokens}");
              ];
            carries = [ "temperature" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "anthropic-asked-structured";
            level = (Debug : log_level);
            situation =
              "An Anthropic engine's generation of an array of objects, once \
               its model is known to hold a reply to a schema (F13) and before \
               it is asked (D20): `{model}` is the model, `{promptLength}` the \
               prompt's length in code points, and `{maxTokens}` the tokens \
               asked for, each number in decimal digits. `temperature` is the \
               temperature the caller asked for, which is not sent.";
            message = "Generating structured output with inference client";
            fields =
              [
                ("model", "{model}");
                ("promptLength", "{promptLength}");
                ("maxTokens", "{maxTokens}");
              ];
            carries = [ "temperature" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "anthropic-answered";
            level = (Info : log_level);
            situation =
              "An Anthropic engine's generation of text answered, whether \
               asked with `stream` or not: `{model}` is the model, \
               `{textLength}` the text's length in code points, in decimal \
               digits, and `{stopReason}` its `stop_reason`. `requestId` is \
               the answer's `request-id` header, or null where it has none.";
            message = "Text generation completed";
            fields =
              [
                ("model", "{model}");
                ("textLength", "{textLength}");
                ("stopReason", "{stopReason}");
              ];
            carries = [ "requestId" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "anthropic-answered-structured";
            level = (Info : log_level);
            situation =
              "An Anthropic engine's generation of an array of objects \
               answered with one: `{model}` is the model, `{items}` how many \
               objects it holds, in decimal digits, and `{stopReason}` its \
               `stop_reason`. `requestId` is the answer's `request-id` header, \
               or null where it has none.";
            message = "Structured generation completed";
            fields =
              [
                ("model", "{model}");
                ("items", "{items}");
                ("stopReason", "{stopReason}");
              ];
            carries = [ "requestId" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "anthropic-empty";
            level = (Error : log_level);
            situation =
              "An Anthropic engine's answer with no text block, or an empty \
               one (`details`' `empty`): `{model}` is the model, and \
               `{stopReason}` its `stop_reason`. `contentTypes` is the `type` \
               of each block of its `content`, in order.";
            message = "Empty response from Anthropic";
            fields = [ ("model", "{model}"); ("stopReason", "{stopReason}") ];
            carries = [ "contentTypes" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "withheld";
            level = (Error : log_level);
            situation =
              "An answer the provider withheld (`withheld`): `{model}` is the \
               model. `category` is its `stop_details.category`, or null where \
               it states none.";
            message = "The provider withheld its answer";
            fields = [ ("model", "{model}"); ("stopReason", "refusal") ];
            carries = [ "category" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "unreadable";
            level = (Error : log_level);
            situation =
              "An answer an Ollama or an Anthropic engine was asked for as an \
               array of objects that cannot be read as one (`unreadable`): \
               `{model}` is the model, `{textLength}` the length of its text \
               in code points, in decimal digits, and `{stopReason}` why the \
               model stopped, as `unreadable` says it. `reason` is the \
               failure's words.";
            message = "Structured response could not be read";
            fields =
              [
                ("model", "{model}");
                ("textLength", "{textLength}");
                ("stopReason", "{stopReason}");
              ];
            carries = [ "reason" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "limits-unlearned";
            level = (Debug : log_level);
            situation =
              "An engine left out of a limits answer because its limits could \
               not be learned (WORKER-SERVICE.md M3, LIBRARIAN.md \194\167 \
               Limits): `{provider}` is its provider and `{model}` its model. \
               `reason` is the failure's words.";
            message =
              "Limits report: consult failed \226\128\148 engine left out";
            fields = [ ("engine", "{provider} {model}") ];
            carries = [ "reason" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "limits-late";
            level = (Debug : log_level);
            situation =
              "An engine left out of a limits answer because its limits were \
               not learned within 1.5 seconds (WORKER-SERVICE.md M4, \
               LIBRARIAN.md \194\167 Limits): `{provider}` is its provider and \
               `{model}` its model.";
            message =
              "Limits report: consult exceeded budget \226\128\148 engine left \
               out";
            fields = [ ("engine", "{provider} {model}"); ("budgetMs", "1500") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "limits-unsent";
            level = (Error : log_level);
            situation =
              "A limits answer the bus did not take, after which the service \
               goes on answering: `{operation}` is the request's channel, \
               `job:limits-requested`, `match:limits-requested` or \
               `gather:limits-requested`. `error` is the failure's words.";
            message = "Limits report could not be sent";
            fields = [ ("operation", "{operation}") ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "pdf-repaired";
            level = (Warn : log_level);
            situation =
              "A PDF's source the compiler refused, handed back to the model \
               (Y12): `{attempt}` is which repair it is, `1` or `2`. `error` \
               is what the compiler said, or its first 500 code points.";
            message =
              "Typst compile failed \226\128\148 feeding the error back for \
               repair";
            fields = [ ("attempt", "{attempt}") ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "citations-unmarked";
            level = (Warn : log_level);
            situation =
              "A PDF whose source compiles, and does not with each claim's end \
               marked, so that it is uploaded without its citations (Y13): \
               `{citations}` is how many there were, in decimal digits. \
               `error` is what the compiler said, or its first 500 code \
               points.";
            message =
              "PDF citations dropped \226\128\148 the source does not compile \
               with each claim's end marked";
            fields = [ ("citations", "{citations}") ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "citation-unlanded";
            level = (Warn : log_level);
            situation =
              "A citation of a PDF the compiler gives no point for (Y13): \
               `{citedResourceId}` is the resource it cites. `exactPreview` is \
               its claim, or the claim's first 80 code points.";
            message =
              "PDF citation dropped \226\128\148 the compiler gave no point on \
               its page for where the claim ended";
            fields = [ ("citedResourceId", "{citedResourceId}") ];
            carries = [ "exactPreview" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "pdf-text-absent";
            level = (Warn : log_level);
            situation =
              "A PDF the job made whose text is not to be had, so that none of \
               its citations is made (Y15): `{jobId}` is the job, \
               `{resourceId}` the PDF's resource, and `{citations}` how many \
               there were, in decimal digits. `reason` says why: the answer's \
               `declined`, or its `kind` where it states none, or the \
               failure's words where the asking failed.";
            message =
              "PDF citations dropped \226\128\148 the generated artifact's \
               text is not to be had";
            fields =
              [
                ("jobId", "{jobId}");
                ("resourceId", "{resourceId}");
                ("citations", "{citations}");
              ];
            carries = [ "reason" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "citation-unfound";
            level = (Warn : log_level);
            situation =
              "A citation whose claim is not in the PDF's text where the \
               compiler says it ended (Y16): `{jobId}` is the job, \
               `{resourceId}` the PDF's resource, `{citedResourceId}` the \
               resource it cites, and `{landedPage}` the page the compiler \
               says, in decimal digits. `exactPreview` is the claim, or its \
               first 80 code points.";
            message =
              "PDF citation dropped \226\128\148 the claim is not in the \
               rendered text where the compiler says it ended";
            fields =
              [
                ("jobId", "{jobId}");
                ("resourceId", "{resourceId}");
                ("citedResourceId", "{citedResourceId}");
                ("landedPage", "{landedPage}");
              ];
            carries = [ "exactPreview" ];
          }
           : smelter_messages_logged_item);
       ];
   }
    : t)
