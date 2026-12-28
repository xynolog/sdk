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
        any other row is the worker's own. `job` is how an error names the \
        job, by its type, as `{job}`. `errors` is each error a job is failed \
        with whose words a clause of WORKER-SERVICE.md names; an error no \
        clause names is the implementation's to word; an error that repeats \
        what another said (the record's refusal of a resource or of a commit, \
        the claim's of a job the worker stopped holding) is that one's words, \
        not these. `factory` is each refusal of the factory that makes an \
        engine's client, carried as the `{refused}` of a refusal to start, of \
        this table's `boot` and of definitions/tables/librarian/messages.ml's. \
        `details`, `waits`, `said` and `stopDetails` are the words a hole of \
        an error is made of: `unreadable`'s `{detail}`, `wait-stated`'s \
        `{said}`, the `{source}` of `limits-refused`, `limits-unanswered` and \
        `limits-unstated` and the `{said}` of `pdf-cut-off` and \
        `pdf-uncompiled`, and the `{why}` of `withheld` and \
        `generation-failed`. `logged` is each message a Worker service logs \
        that no other service logs, at its `level`, with the facts named in \
        `fields`, each of the form given, and the facts named in `carries` \
        beside them. A message other services log too, such as `confirmed`, is \
        definitions/tables/service_telemetry/messages.ml's, but for what an \
        engine's driver logs of its generations and what a limits answer logs \
        of the engines it leaves out: a Librarian asks its models through the \
        same drivers and answers its limits requests the same way, and logs \
        these rows as they are, as an error a driver fails with is one of \
        `errors` in a Librarian too.";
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
         (Shared_boot_refusal
            ({
               name = "invalid";
               situation = "The document is not a WorkerConfig.";
               boot_refusal = "invalid";
             }
              : shared_boot_refusal)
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
                  cannot be read, states nothing of the model, or names a \
                  least reasoning effort the provider has no level for: \
                  `{catalogue}` is `modelCatalogue`, `{knowledgeBase}` the \
                  index of the engine's knowledge base in `knowledgeBases`, \
                  and `{engine}` its index in that one's `engines`, each in \
                  decimal digits, and `{refused}` `factory`'s \
                  `catalogue-unreadable`, `catalogue-lacks-model` or \
                  `effort-unsendable`.";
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
                  of, or can make none of: `{knowledgeBase}` is the index of \
                  its knowledge base in `knowledgeBases`, and `{engine}` its \
                  index in that one's `engines`, each in decimal digits, \
                  `{provider}` its provider, and `{refused}` `factory`'s \
                  `not-made` or `unready`.";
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
               name = "text-by-a-model";
               situation =
                 "An engine with a model whose `jobs` name one that yields an \
                  anchored text: `{knowledgeBase}` is the index of its \
                  knowledge base in `knowledgeBases`, `{engine}` its index in \
                  that one's `engines`, and `{filter}` that of the first such \
                  filter in its `jobs`, each in decimal digits.";
               refusal =
                 "knowledgeBases[{knowledgeBase}].engines[{engine}].jobs[{filter}] \
                  is for an anchored text, which is read from a file and not \
                  asked of a model: an engine that `reads` that type of file \
                  gives it";
             }
              : own_boot_refusal)
           : boot_item);
         (Own_boot_refusal
            ({
               name = "reader-unready";
               situation =
                 "An engine that reads files, where a process the service \
                  opens them in cannot be started, or its program does not say \
                  its version: `{knowledgeBase}` is the index of its knowledge \
                  base in `knowledgeBases`, and `{engine}` its index in that \
                  one's `engines`, each in decimal digits, `{program}` the \
                  program's name, and `{why}` the system's reason, which \
                  varies.";
               refusal =
                 "knowledgeBases[{knowledgeBase}].engines[{engine}] reads \
                  files with {program}, which cannot be run: {why}";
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
     job = ({ mark = "mark ({motivation})"; yield = "yield ({yields})" } : job);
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
            name = "text-not-yet";
            situation =
              "A mark job on a resource whose text is derived, and that has no \
               text read from its display's bytes: `{resourceId}` is the \
               resource.";
            error =
              "Cannot run {job} on resource {resourceId}: it has no anchored \
               text yet";
          }
           : errors_item);
         ({
            name = "text-not-made";
            situation =
              "Such a job, where the job for that text that ended last has \
               failed (WORKER-SERVICE.md N4): `{resourceId}` is the resource, \
               and `{why}` that job's `error`.";
            error =
              "Cannot run {job} on resource {resourceId}: its text could not \
               be made: {why}";
          }
           : errors_item);
         ({
            name = "job-stalled";
            situation =
              "A job a worker held that showed no activity for \
               `heldJobStallMs` of definitions/tables/client/timing.ml \
               (WORKER-SERVICE.md R3): `{minutes}` is that, in minutes, in \
               decimal digits.";
            error =
              "The job stalled: nothing was heard of it for {minutes} minutes";
          }
           : errors_item);
         ({
            name = "base-in-trouble";
            situation =
              "A job a worker held when its work at the knowledge base ended \
               for any other trouble (WORKER-SERVICE.md R3): `{why}` is what \
               the trouble was.";
            error = "The worker had to start again while it did the job: {why}";
          }
           : errors_item);
         ({
            name = "display-changed";
            situation =
              "A mark job on a resource whose text is derived by the \
               description the job read, and that has no derived text \
               (`no-map`) by the time the job asks for it: `{resourceId}` is \
               the resource.";
            error =
              "Cannot run {job} on resource {resourceId}: its content was \
               replaced while the job was reading it";
          }
           : errors_item);
         ({
            name = "reader-unstarted";
            situation =
              "A job for a resource's anchored text, where a process that \
               reads the file cannot be started (WORKER-SERVICE.md W6): \
               `{resourceId}` is the resource, `{program}` the program's name, \
               and `{why}` the system's reason, which varies.";
            error =
              "Cannot run {job} on resource {resourceId}: {program} could not \
               be started: {why}";
          }
           : errors_item);
         ({
            name = "reader-ended-again";
            situation =
              "A job for a resource's anchored text, where a process that \
               reads the file ended before its answer was whole, or was ended, \
               and so did the one started after it (WORKER-SERVICE.md W6): \
               `{resourceId}` is the resource, `{program}` the program's name, \
               and `{why}` how the second ended, which varies.";
            error =
              "Cannot run {job} on resource {resourceId}: {program} ended \
               twice before its answer was whole: {why}";
          }
           : errors_item);
         ({
            name = "document-overdue";
            situation =
              "A job for a resource's anchored text, where the document was \
               not read to its end in the time it has, which goes by its pages \
               and by the size of its images (WORKER-SERVICE.md W6): \
               `{resourceId}` is the resource, and `{pages}` how many pages it \
               has, in decimal digits.";
            error =
              "Cannot run {job} on resource {resourceId}: it was not read to \
               its end in the time that its {pages} pages have";
          }
           : errors_item);
         ({
            name = "not-served";
            situation =
              "A job the filters of the engine that took it do not take.";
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
            name = "refused";
            situation =
              "A generation the provider refused: `{called}` is the provider's \
               `called` in definitions/tables/inference/provider_keys.ml, \
               `{status}` the refusal's status, in decimal digits, and \
               `{message}` the words of its body's `error.message`, or the \
               body as it was sent where it is not JSON whose `error` has a \
               `message` that is a text.";
            error = "{called} API error ({status}): {message}";
          }
           : errors_item);
         ({
            name = "generation-unanswered";
            situation =
              "A generation that ended with no status and no whole answer, on \
               every asking it was given (WORKER-SERVICE.md F10): its \
               connection was not made, or ended first, as one that ends part \
               of the way through a stream does, or with no message in it, or \
               it held an event that is not JSON. `{model}` is the model, and \
               `{called}` is the provider's `called` in \
               definitions/tables/inference/provider_keys.ml.";
            error =
              "Failed to generate with '{model}' from {called}: no whole \
               answer came";
          }
           : errors_item);
         ({
            name = "generation-failed";
            situation =
              "A generation the provider says failed, for a reason that \
               withholds nothing (WORKER-SERVICE.md F15): an OpenAI answer \
               with a `status` of `failed`, or an `error` event in the stream \
               an Anthropic answer is. `{called}` is the provider's `called` \
               in definitions/tables/inference/provider_keys.ml, `{code}` the \
               OpenAI answer's `error.code` or the Anthropic event's \
               `error.type`, or `unknown` where it states none, and `{why}` \
               `stopDetails`' `explanation`, where its situation holds.";
            error = "{called} reported that the generation failed: {code}{why}";
          }
           : errors_item);
         ({
            name = "unreadable";
            situation =
              "An answer that cannot be read: `{detail}` is one of `details`, \
               and `{stopReason}` why the model stopped: `end_turn` where it \
               finished, `max_tokens` where it was cut off, the provider's own \
               word for any other reason, and `unknown` where the provider \
               states none.";
            error =
              "Structured response could not be read: {detail} (stop_reason: \
               {stopReason})";
          }
           : errors_item);
         ({
            name = "wait-stated";
            situation =
              "A refusal whose stated wait is over 120 seconds: `{failure}` is \
               the refusal's error, `refused` or `limits-refused`, and \
               `{said}` one of `waits`.";
            error =
              "{failure}; the provider said to wait ({said}), which is longer \
               than the 120 seconds this driver waits";
          }
           : errors_item);
         ({
            name = "withheld";
            situation =
              "An answer the provider withheld (WORKER-SERVICE.md F12): \
               `{reason}` is the provider's word for why, and `{why}` is made \
               of `stopDetails`' parts, each where its situation holds. The \
               word is `refusal` of an Anthropic answer whose `stop_reason` is \
               that, and of an OpenAI answer that holds a part of `type` \
               `refusal`; `content_filter` of an OpenAI answer that is \
               incomplete for that reason, and the `error.code` of one that \
               failed for what was asked; and of a Google answer its \
               `promptFeedback.blockReason`, or its candidate's \
               `finishReason`. A streamed Anthropic answer states its \
               `stop_details` on its `message_delta` event, beside its \
               `stop_reason`.";
            error = "The provider withheld its answer: {reason}{why}";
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
            name = "catalogue-no-structured-outputs";
            situation =
              "A generation of an array of objects on a Google, an OpenAI or a \
               Together engine whose model the model catalogue does not say \
               holds a reply to a schema, whether it says that it does not or \
               says nothing of it: `{model}` is the model.";
            error =
              "Model '{model}' is not known to hold a reply to a JSON Schema: \
               the model catalogue does not say that it does. It is refused: a \
               generation the provider does not hold to the schema can come \
               back unreadable. Give the agent that does this work a model the \
               catalogue says holds a reply to a schema.";
          }
           : errors_item);
         ({
            name = "limits-refused";
            situation =
              "A request that learns a model's limits refused: `{model}` is \
               the model, `{source}` what was asked, `said`'s row for the \
               provider, `{status}` the status, in decimal digits, and \
               `{message}` what `refused` fills its `{message}` with.";
            error =
              "Failed to discover model limits for '{model}' from {source}: \
               refused with status {status}: {message}";
          }
           : errors_item);
         ({
            name = "limits-unanswered";
            situation =
              "A request that learns a model's limits that ended with no \
               status and no whole answer, on every asking it was given: \
               `{model}` is the model, and `{source}` what was asked, `said`'s \
               row for the provider.";
            error =
              "Failed to discover model limits for '{model}' from {source}: no \
               whole answer came";
          }
           : errors_item);
         ({
            name = "limits-unstated";
            situation =
              "A request that learns a model's limits answered without them: \
               `{model}` is the model, and `{source}` what was asked, `said`'s \
               row for the provider. An Ollama's `/api/show` states no context \
               length (WORKER-SERVICE.md M2). Anthropic's Models API states no \
               `max_input_tokens` or no `max_tokens`, or either as null (M5). \
               Google's `models.get` states no `inputTokenLimit` or no \
               `outputTokenLimit` (M6). Together's model list is no array, or \
               has no entry for the model (M8).";
            error =
              "Failed to discover model limits for '{model}' from {source}: \
               its answer states none";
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
               varies, or `said`'s `compile-timed-out` or `compile-outgrew`.";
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
               said of the last, which varies, or `said`'s `compile-timed-out` \
               or `compile-outgrew`.";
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
            name = "effort-unsendable";
            situation =
              "A provider whose client is made with what the model catalogue \
               says of its model, where the least reasoning effort the \
               catalogue names is one the provider's API has no level for: \
               `{effort}` is the effort, `{model}` the model, and `{called}` \
               is the provider's `called` in \
               definitions/tables/inference/provider_keys.ml.";
            refused =
              "the model catalogue names {effort} as the least reasoning \
               effort of the model {model}, which {called}'s API has no level \
               for";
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
         ({
            name = "unready";
            situation =
              "A process that can make no client to send the provider's \
               requests with, as one on a machine with no certificates to \
               trust: `{called}` is the provider's `called` in \
               definitions/tables/inference/provider_keys.ml, and `{why}` is \
               the reason, which varies.";
            refused = "no client can be made to ask {called} with: {why}";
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
              "An answer given whole, and not as a stream, whose body is not a \
               JSON object, so that it states no text and no reason the model \
               stopped, which is then `unknown`.";
            detail = "the provider's answer is not a JSON object";
          }
           : details_item);
         ({
            name = "several";
            situation =
              "An answer that holds more than the one asked for, none of which \
               is chosen: `{count}` is how many, in decimal digits: a Google \
               answer's candidates, an OpenAI answer's final texts, or a \
               Together answer's choices.";
            detail = "the reply holds {count} answers, not one";
          }
           : details_item);
         ({
            name = "no-elements";
            situation =
              "An OpenAI engine's answer that is JSON, and is not an object \
               whose `elements` is an array (WORKER-SERVICE.md D24).";
            detail = "the reply is no object whose `elements` is an array";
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
         ({
            name = "delay";
            situation =
              "A `retryDelay` of `{delay}`, as it was sent, in the \
               `google.rpc.RetryInfo` of a Google refusal's body.";
            said = "retryDelay: {delay}";
          }
           : waits_item);
       ];
     said =
       [
         ({
            name = "limits-from-ollama";
            situation =
              "What is asked of an Ollama model's limits (WORKER-SERVICE.md \
               M2): the `{source}` of each error of learning them.";
            said = "Ollama's /api/show";
          }
           : said_item);
         ({
            name = "limits-from-anthropic";
            situation =
              "What is asked of an Anthropic model's limits (WORKER-SERVICE.md \
               M5): the `{source}` of each error of learning them.";
            said = "the Models API";
          }
           : said_item);
         ({
            name = "limits-from-google";
            situation =
              "What is asked of a Google model's limits (WORKER-SERVICE.md \
               M6): the `{source}` of each error of learning them.";
            said = "Google's models.get";
          }
           : said_item);
         ({
            name = "limits-from-together";
            situation =
              "What is asked of a Together model's limits (WORKER-SERVICE.md \
               M8): the `{source}` of each error of learning them.";
            said = "Together's model list";
          }
           : said_item);
         ({
            name = "compile-timed-out";
            situation =
              "A PDF's source whose compile was ended for its time (Y19), in \
               the place of what the compiler says of one it refuses, wherever \
               that is said: `{seconds}` is `pdfCompileTimeoutMs` in \
               definitions/tables/client/timing.ml, in seconds, in decimal \
               digits.";
            said =
              "error: the source was still compiling after {seconds} seconds \
               and was stopped. Look for a loop that runs too long";
          }
           : said_item);
         ({
            name = "compile-outgrew";
            situation =
              "A PDF's source whose compile was ended for the memory it took \
               or for how much it wrote, or that ended by itself before it had \
               said whether the source compiles (Y19), in the place of what \
               the compiler says of one it refuses, wherever that is said.";
            said =
              "error: compiling the source took more memory, or wrote more, \
               than a compile may, and it was stopped. Look for a loop that \
               builds too much";
          }
           : said_item);
       ];
     stop_details =
       [
         ({
            name = "category";
            situation =
              "The withheld answer's `stop_details.category` is a text that is \
               not empty, as an Anthropic one's can be: `{category}` is that \
               text. It is null or absent where the refusal maps to no \
               category the provider names.";
            said = " ({category})";
          }
           : stop_details_item);
         ({
            name = "prompt-blocked";
            situation =
              "What a Google engine's provider withheld it withheld for its \
               prompt: the answer's `promptFeedback` states a `blockReason`.";
            said = " (the prompt was blocked)";
          }
           : stop_details_item);
         ({
            name = "explanation";
            situation =
              "The provider explains why in a text that is not empty: \
               `{explanation}` is that text. It is an Anthropic answer's \
               `stop_details.explanation`, a Google candidate's \
               `finishMessage`, the `refusal` of an OpenAI answer's part of \
               that `type`, or the `error.message` of an OpenAI answer that \
               failed or of an `error` event in an Anthropic stream.";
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
            name = "asked";
            level = (Debug : log_level);
            situation =
              "A generation of text on an engine of any provider but Ollama, \
               before it is asked (WORKER-SERVICE.md D20, D23, Y9): `{model}` \
               is the model, `{promptLength}` the prompt's length in code \
               points, and `{maxTokens}` the tokens asked for, each number in \
               decimal digits. `temperature` is the temperature the caller \
               asked for, whether or not it is sent.";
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
            name = "asked-structured";
            level = (Debug : log_level);
            situation =
              "A generation of an array of objects on an engine of any \
               provider but Ollama, once its model is known to hold a reply to \
               a schema (F13) and before it is asked (D20, D23): `{model}` is \
               the model, `{promptLength}` the prompt's length in code points, \
               and `{maxTokens}` the tokens asked for, each number in decimal \
               digits. `temperature` is the temperature the caller asked for, \
               whether or not it is sent.";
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
            name = "answered";
            level = (Info : log_level);
            situation =
              "A generation of text answered, whether asked for as a stream or \
               not, on an engine of any provider but Ollama: `{model}` is the \
               model, `{textLength}` the text's length in code points, in \
               decimal digits, and `{stopReason}` why the model stopped, as \
               `unreadable` says it. `providerRequestId` is what the provider \
               names the answer by: an Anthropic answer's `request-id` header, \
               an OpenAI answer's `x-request-id` header, a Google answer's \
               `responseId`, or a Together answer's `id`; or null where it has \
               none.";
            message = "Text generation completed";
            fields =
              [
                ("model", "{model}");
                ("textLength", "{textLength}");
                ("stopReason", "{stopReason}");
              ];
            carries = [ "providerRequestId" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "answered-structured";
            level = (Info : log_level);
            situation =
              "A generation of an array of objects answered with one, on an \
               engine of any provider but Ollama: `{model}` is the model, \
               `{items}` how many objects it holds, in decimal digits, and \
               `{stopReason}` why the model stopped, as `unreadable` says it. \
               `providerRequestId` is what the provider names the answer by: \
               an Anthropic answer's `request-id` header, an OpenAI answer's \
               `x-request-id` header, a Google answer's `responseId`, or a \
               Together answer's `id`; or null where it has none.";
            message = "Structured generation completed";
            fields =
              [
                ("model", "{model}");
                ("items", "{items}");
                ("stopReason", "{stopReason}");
              ];
            carries = [ "providerRequestId" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "anthropic-empty";
            level = (Error : log_level);
            situation =
              "An Anthropic engine's answer with no text block, or an empty \
               one (`details`' `empty`): `{model}` is the model, and \
               `{stopReason}` why the model stopped, as `unreadable` says it. \
               `contentTypes` is the `type` of each block of its `content`, in \
               order.";
            message = "Empty response from Anthropic";
            fields = [ ("model", "{model}"); ("stopReason", "{stopReason}") ];
            carries = [ "contentTypes" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "google-empty";
            level = (Error : log_level);
            situation =
              "A Google engine's answer with no text but the model's thoughts, \
               or none (`details`' `empty`): `{model}` is the model, and \
               `{stopReason}` why the model stopped, as `unreadable` says it. \
               `thoughtsTokens` is the answer's `thoughtsTokenCount`, or null \
               where it states none.";
            message = "Empty response from Google";
            fields = [ ("model", "{model}"); ("stopReason", "{stopReason}") ];
            carries = [ "thoughtsTokens" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "openai-empty";
            level = (Error : log_level);
            situation =
              "An OpenAI engine's answer with no final text, or an empty one \
               (`details`' `empty`): `{model}` is the model, and \
               `{stopReason}` why the model stopped, as `unreadable` says it. \
               `outputTypes` is the `type` of each item of its `output`, in \
               order.";
            message = "Empty response from OpenAI";
            fields = [ ("model", "{model}"); ("stopReason", "{stopReason}") ];
            carries = [ "outputTypes" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "together-empty";
            level = (Error : log_level);
            situation =
              "A Together engine's answer with no `content`, or an empty one \
               (`details`' `empty`): `{model}` is the model, and \
               `{stopReason}` why the model stopped, as `unreadable` says it. \
               `thinkingChars` is the length of its `reasoning`, or of its \
               `reasoning_content`, in code points, or null where it carries \
               neither.";
            message = "Empty response from Together";
            fields = [ ("model", "{model}"); ("stopReason", "{stopReason}") ];
            carries = [ "thinkingChars" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "together-thinking";
            level = (Warn : log_level);
            situation =
              "A Together engine's answer that carries a `reasoning` or a \
               `reasoning_content` although it was asked with \
               `reasoning.enabled` false, said once for the answer: `{model}` \
               is the model, and `{thinkingChars}` its length in code points, \
               in decimal digits.";
            message =
              "Model produced hidden thinking despite reasoning.enabled:false";
            fields =
              [ ("model", "{model}"); ("thinkingChars", "{thinkingChars}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "together-window";
            level = (Warn : log_level);
            situation =
              "A Together model whose entry in the model list states no \
               context length, so that its window is the model catalogue's \
               (WORKER-SERVICE.md M8): `{model}` is the model, and \
               `{contextTokens}` that window, in decimal digits.";
            message =
              "Together's model list states no context length for the model: \
               its window is the model catalogue's word";
            fields =
              [ ("model", "{model}"); ("contextTokens", "{contextTokens}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "generation-refused";
            level = (Error : log_level);
            situation =
              "A generation the provider refused, once it is not to be asked \
               again (`refused`): `{provider}` is the provider, `{model}` the \
               model, `{status}` the status, in decimal digits, and \
               `{message}` what `refused` fills its `{message}` with.";
            message = "The provider refused a generation";
            fields =
              [
                ("provider", "{provider}");
                ("model", "{model}");
                ("status", "{status}");
                ("said", "{message}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "generation-unanswered";
            level = (Error : log_level);
            situation =
              "A generation that ended with no status and no whole answer, \
               once it is not to be asked again (`generation-unanswered`): \
               `{provider}` is the provider, and `{model}` the model. `reason` \
               is the failure's words and those of what caused it.";
            message = "The provider left a generation unanswered";
            fields = [ ("provider", "{provider}"); ("model", "{model}") ];
            carries = [ "reason" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "generation-failed";
            level = (Error : log_level);
            situation =
              "A generation the provider answered as failed \
               (`generation-failed`): `{provider}` is the provider, `{model}` \
               the model, and `{code}` the code it states, or `unknown` where \
               it states none.";
            message = "The provider reported that a generation failed";
            fields =
              [
                ("provider", "{provider}");
                ("model", "{model}");
                ("code", "{code}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "not-an-object";
            level = (Error : log_level);
            situation =
              "An answer given whole, and not as a stream, whose body is not a \
               JSON object (`details`' `not-an-object`): `{provider}` is the \
               provider, and `{model}` the model.";
            message = "The provider's answer is not a JSON object";
            fields = [ ("provider", "{provider}"); ("model", "{model}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "several";
            level = (Error : log_level);
            situation =
              "An answer that holds more than the one asked for (`details`' \
               `several`): `{provider}` is the provider, `{model}` the model, \
               `{stopReason}` why the model stopped, as `unreadable` says it, \
               and `{count}` how many it holds, in decimal digits.";
            message =
              "The provider answered with more than the one answer asked for";
            fields =
              [
                ("provider", "{provider}");
                ("model", "{model}");
                ("stopReason", "{stopReason}");
                ("answers", "{count}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "withheld";
            level = (Error : log_level);
            situation =
              "An answer the provider withheld (`withheld`): `{model}` is the \
               model, and `{reason}` the provider's word for why, as \
               `withheld` fills it. `category` is an Anthropic answer's \
               `stop_details.category`, or null where it states none or is \
               another provider's.";
            message = "The provider withheld its answer";
            fields = [ ("model", "{model}"); ("stopReason", "{reason}") ];
            carries = [ "category" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "unreadable";
            level = (Error : log_level);
            situation =
              "An answer asked for as an array of objects that has a text and \
               cannot be read as one (`unreadable`): `{model}` is the model, \
               `{textLength}` the length of its text in code points, in \
               decimal digits, and `{stopReason}` why the model stopped, as \
               `unreadable` says it. `reason` is the failure's words.";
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
              "An engine whose limits could not be learned, and are not stated \
               (WORKER-SERVICE.md M3, LIBRARIAN.md \194\167 Limits): \
               `{provider}` is its provider and `{model}` its model. `reason` \
               is the failure's words.";
            message =
              "Limits could not be learned \226\128\148 the engine is without \
               them";
            fields = [ ("engine", "{provider} {model}") ];
            carries = [ "reason" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "limits-late";
            level = (Debug : log_level);
            situation =
              "An engine left out of a limits answer because its limits were \
               not learned in time (LIBRARIAN.md \194\167 Limits): \
               `{provider}` is its provider and `{model}` its model, and \
               `{budgetMs}` is `inferenceLimitsTimeoutMs` of \
               definitions/tables/client/timing.ml, in decimal digits.";
            message =
              "Limits report: consult exceeded budget \226\128\148 engine left \
               out";
            fields =
              [ ("engine", "{provider} {model}"); ("budgetMs", "{budgetMs}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "limits-missed";
            level = (Warn : log_level);
            situation =
              "Requests a service never read, because it fell behind the \
               stream that carries them, where it answers limits (LIBRARIAN.md \
               \194\167 Limits): `{missed}` is how many, in decimal digits. \
               Which they were is not known, so none is answered, and each \
               asker's own wait ends its request.";
            message = "Limits report fell behind the requests for limits";
            fields = [ ("missed", "{missed}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "limits-unsent";
            level = (Error : log_level);
            situation =
              "A limits answer the bus did not take, after which the service \
               goes on answering: `{operation}` is the request's channel, \
               `match:limits-requested` or `gather:limits-requested`. `error` \
               is the failure's words.";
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
               there were, in decimal digits. `reason` says why: the \
               decline's, or `other-content`, or the failure's words where the \
               text could not be made, added or read.";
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
            name = "reader-ended";
            level = (Warn : log_level);
            situation =
              "A process that reads a file for its text ended before its \
               answer was whole, or was ended, and is started again \
               (WORKER-SERVICE.md W6): `{program}` is its program's name, \
               `{jobId}` the job, and `{resourceId}` the resource. `error` is \
               how it ended.";
            message = "The process reading a file ended: it is started again";
            fields =
              [
                ("program", "{program}");
                ("jobId", "{jobId}");
                ("resourceId", "{resourceId}");
              ];
            carries = [ "error" ];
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
         ({
            name = "claim-declined";
            level = (Warn : log_level);
            situation =
              "A claim, or a list of the workers, refused for any reason but \
               `none-pending` (P3): `{domain}` is the knowledge base's domain. \
               `code` is the refusal's code as the SDK says it, or null where \
               the refusal was the worker's own, and `refusal` what it said.";
            message = "Claim declined";
            fields = [ ("domain", "{domain}") ];
            carries = [ "code"; "refusal" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "cancel-requested";
            level = (Info : log_level);
            situation =
              "A stop asked for of the job an engine holds, as the engine \
               hears of it (Q4): `{jobId}` is the job.";
            message =
              "Stop asked for of the active job \226\128\148 stopping at its \
               next stopping place";
            fields = [ ("jobId", "{jobId}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "job-failed";
            level = (Error : log_level);
            situation =
              "What stopped a job's work, or the settling of it (F1): \
               `{jobId}` is the job. `error` is the failure's words, and \
               `failureClass` its class, or null where it has none.";
            message = "Job failed";
            fields = [ ("jobId", "{jobId}") ];
            carries = [ "error"; "failureClass" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "failure-unsent";
            level = (Error : log_level);
            situation =
              "An end of a job that the dispatcher did not take, or that \
               nobody answered while the client was open (F1): `{jobId}` is \
               the job. `error` is why, in words.";
            message = "The end of a job could not be reported";
            fields = [ ("jobId", "{jobId}") ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "generation-out-of-time";
            level = (Warn : log_level);
            situation =
              "A generation ended because it was not answered in its time \
               (F9): `{provider}` is the engine's provider, `{model}` its \
               model, and `{boundMs}` `inferenceTimeoutMs` in \
               definitions/tables/client/timing.ml, in decimal digits.";
            message = "Aborting in-flight inference call at the timeout bound";
            fields =
              [
                ("provider", "{provider}");
                ("model", "{model}");
                ("label", "{provider}:{model}");
                ("boundMs", "{boundMs}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "piece-halved";
            level = (Warn : log_level);
            situation =
              "A piece that is asked about again in halves (F6, F7): `{depth}` \
               is how many halvings make a half, `1` for a half of a piece of \
               the text, `{pieceChars}` the piece's length in code points, and \
               `{size}` the size its halves are cut at, in tokens, each in \
               decimal digits. `error` is why, in words.";
            message =
              "Chunk call failed at a size-shaped bound \226\128\148 \
               subdividing and retrying smaller";
            fields =
              [
                ("depth", "{depth}");
                ("pieceChars", "{pieceChars}");
                ("nextChunkSizeTokens", "{size}");
              ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "piece-asked-again";
            level = (Warn : log_level);
            situation =
              "A piece that cannot be cut smaller, whose answer was cut off \
               and which is asked about once more (F5): `{pieceChars}` is its \
               length in code points, and `{pieceTokens}` its tokens (D3), \
               each in decimal digits. `error` is why, in words.";
            message =
              "Floor-size piece truncated \226\128\148 re-rolling once before \
               giving up";
            fields =
              [
                ("pieceChars", "{pieceChars}"); ("pieceTokens", "{pieceTokens}");
              ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "piece-kept";
            level = (Warn : log_level);
            situation =
              "A piece that cannot be cut smaller, whose extraction is taken \
               to have missed mentions and is kept all the same (K5): \
               `{pieceChars}` is its length in code points, `{pieceTokens}` \
               its tokens (D3), and `{mentions}` how many mentions it found, \
               each in decimal digits. `error` says what was found and what \
               was counted.";
            message =
              "Floor-size piece still flagged as collapsed \226\128\148 \
               accepting its under-reported salvage and continuing";
            fields =
              [
                ("pieceChars", "{pieceChars}");
                ("pieceTokens", "{pieceTokens}");
                ("salvaged", "{mentions}");
              ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "extraction-asked";
            level = (Debug : log_level);
            situation =
              "An entity type of a linking job, before its first piece is \
               asked about (K4): `{entityType}` is the type, `{textLength}` \
               the text's length in code points, `{size}` the size its pieces \
               open at, `{ceiling}` the most that size may become (D7), and \
               `{output}` the tokens an answer is given (D3, D21), each number \
               in decimal digits.";
            message = "Sending entity extraction request";
            fields =
              [
                ("entityTypes", "{entityType}");
                ("chars", "{textLength}");
                ("openingChunkSizeTokens", "{size}");
                ("ceilingChunkSizeTokens", "{ceiling}");
                ("outputBudget", "{output}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "extraction-answered";
            level = (Debug : log_level);
            situation =
              "An extraction's answer, whatever is then made of it (K4): \
               `{at}` is where its piece of the text starts, `{textLength}` \
               the text's length, `{size}` the size the piece was cut at, in \
               tokens, `{pieceChars}` the length of what was asked about, the \
               piece or a half of it, and `{items}` how many elements the \
               answer holds, each in decimal digits, and each length and place \
               in code points.";
            message = "Got entity extraction response";
            fields =
              [
                ("at", "{at}");
                ("totalChars", "{textLength}");
                ("chunkSizeTokens", "{size}");
                ("pieceChars", "{pieceChars}");
                ("items", "{items}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "count-failed";
            level = (Warn : log_level);
            situation =
              "A count that failed, and so checked nothing (K6): \
               `{pieceChars}` is the length of its piece in code points, in \
               decimal digits. `error` is why, in words.";
            message =
              "Count-verifier call failed \226\128\148 yield check skipped for \
               this chunk";
            fields = [ ("pieceChars", "{pieceChars}") ];
            carries = [ "error" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "count-unanswered";
            level = (Warn : log_level);
            situation =
              "A count whose answer answers no count, and so checked nothing \
               (K6): `{pieceChars}` is the length of its piece in code points, \
               and `{elements}` how many elements the answer holds, each in \
               decimal digits, and `{stopReason}` why the model stopped, as \
               `unreadable` says it.";
            message =
              "Count-verifier answer carried no count \226\128\148 yield check \
               skipped for this chunk";
            fields =
              [
                ("pieceChars", "{pieceChars}");
                ("stopReason", "{stopReason}");
                ("elements", "{elements}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "proposals-read";
            level = (Debug : log_level);
            situation =
              "A commenting or a tagging job's answer, read (D8): \
               `{motivation}` is the job's motivation, `{proposals}` how many \
               of the answer's elements are proposals, and `{elements}` how \
               many it holds, each number in decimal digits.";
            message = "Read the proposals of a reply";
            fields =
              [
                ("motivation", "{motivation}");
                ("proposals", "{proposals}");
                ("elements", "{elements}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "mention-malformed";
            level = (Debug : log_level);
            situation =
              "An element of an extraction's answer that is no proposal (D8). \
               `entity` is the element, as the model answered it.";
            message = "Dropped malformed LLM entity";
            fields = [];
            carries = [ "entity" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "mention-of-another-type";
            level = (Warn : log_level);
            situation =
              "A mention of another entity type than the one asked for (K4): \
               `{exact}` is its text as the model quoted it, and \
               `{entityType}` the type the model gave it.";
            message =
              "Mention dropped \226\128\148 not of an entity type that was \
               asked for";
            fields = [ ("text", "{exact}"); ("entityType", "{entityType}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "mention-unfound";
            level = (Error : log_level);
            situation =
              "A mention whose text is nowhere in the resource (D8): `{exact}` \
               is its text as the model quoted it, and `{entityType}` its \
               type.";
            message = "Entity dropped \226\128\148 text not found in source";
            fields = [ ("text", "{exact}"); ("entityType", "{entityType}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "proposal-unfound";
            level = (Warn : log_level);
            situation =
              "A proposal of a highlighting, a commenting or an assessing job \
               whose text is nowhere in the resource (D8): `{motivation}` is \
               the job's motivation, and `{exact}` the text as the model \
               quoted it.";
            message = "Proposal dropped \226\128\148 text not found in source";
            fields = [ ("motivation", "{motivation}"); ("text", "{exact}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "tag-unfound";
            level = (Warn : log_level);
            situation =
              "A proposal of a tagging job whose text is nowhere in the \
               resource (D8): `{category}` is the category asked for, and \
               `{exact}` the text as the model quoted it.";
            message = "Proposal dropped \226\128\148 text not found in source";
            fields =
              [
                ("motivation", "tagging");
                ("category", "{category}");
                ("text", "{exact}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "anchored-in-doubt";
            level = (Warn : log_level);
            situation =
              "A span whose place may not be the one the model meant (D8): \
               `{label}` is what it is, as `xynolog.detection.anchors` counts \
               it under `detection.label` \
               (definitions/tables/service_telemetry/telemetry.ml), `{exact}` \
               its text as the model quoted it, and `{anchorMethod}` how its \
               place was found, `first-of-many` or `fuzzy-match` \
               (definitions/tables/annotations/reconcile_cases.ml).";
            message = "Annotation anchored via degraded method";
            fields =
              [
                ("label", "{label}");
                ("text", "{exact}");
                ("anchorMethod", "{anchorMethod}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "task-unknown";
            level = (Warn : log_level);
            situation =
              "A yield job whose `task` is none of the `tasks` of \
               definitions/tables/worker/generation_choices.ml, and is the \
               instruction its prompt gives, as it is written (Y2): `{task}` \
               is the task.";
            message =
              "Unknown task \226\128\148 using it verbatim as the framing \
               instruction";
            fields = [ ("task", "{task}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "structure-unknown";
            level = (Warn : log_level);
            situation =
              "A yield job whose `structure` is not empty and none of the \
               `structures` of \
               definitions/tables/worker/generation_choices.ml, and is what \
               its prompt asks the document to be organized as, as it is \
               written (Y2): `{structure}` is the structure.";
            message =
              "Unknown structure \226\128\148 passing it through as freeform \
               organization guidance";
            fields = [ ("structure", "{structure}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "citation-unshown";
            level = (Warn : log_level);
            situation =
              "A citation of a resource the context did not show (Y4): \
               `{resourceId}` is the id the model wrote.";
            message =
              "Citation token references an id absent from the provided \
               context \226\128\148 dropped";
            fields = [ ("resourceId", "{resourceId}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "citation-annotation-unshown";
            level = (Warn : log_level);
            situation =
              "A citation of a resource the context showed, by an annotation \
               it did not (Y4): `{resourceId}` is the resource, and \
               `{annotationId}` the annotation's id as the model wrote it.";
            message =
              "Citation token references an annotation absent from the \
               provided context \226\128\148 dropped";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("annotationId", "{annotationId}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "citation-unnamed";
            level = (Warn : log_level);
            situation =
              "A mark without a claim whose source the context named only by \
               its id (Y4): `{resourceId}` is the source.";
            message =
              "Citation token names a source the context gave no name but its \
               id \226\128\148 dropped";
            fields = [ ("resourceId", "{resourceId}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "citation-repeated";
            level = (Warn : log_level);
            situation =
              "A citation that comes to the annotation another of the \
               document's citations made, as where a claim names one source \
               twice (Y7): `{resourceId}` is the resource it cites.";
            message =
              "Citation token repeats a citation its claim already makes \
               \226\128\148 dropped";
            fields = [ ("resourceId", "{resourceId}") ];
            carries = [];
          }
           : smelter_messages_logged_item);
         ({
            name = "citation-passage-unread";
            level = (Warn : log_level);
            situation =
              "A citation of an annotation that was not to be read when the \
               citations were made, so that its body names the cited resource \
               alone (Y7): `{resourceId}` is the resource, and \
               `{annotationId}` the annotation. `reason` is the failure's \
               words.";
            message =
              "Citation names its resource and no passage \226\128\148 the \
               annotation it cites was not to be read";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("annotationId", "{annotationId}");
              ];
            carries = [ "reason" ];
          }
           : smelter_messages_logged_item);
         ({
            name = "extension-of-another-format";
            level = (Warn : log_level);
            situation =
              "A document whose `storageUri` does not end in its media type's \
               `extension` (definitions/tables/media_types/registry.ml), in \
               capital letters or small (Y5): `{jobId}` is the job, \
               `{storageUri}` its `storageUri`, `{mediaType}` the document's \
               media type, and `{extension}` that extension.";
            message =
              "Storage URI extension does not match the generated format \
               \226\128\148 writing it as requested";
            fields =
              [
                ("jobId", "{jobId}");
                ("storageUri", "{storageUri}");
                ("format", "{mediaType}");
                ("expectedExtension", "{extension}");
              ];
            carries = [];
          }
           : smelter_messages_logged_item);
       ];
   }
    : t)
