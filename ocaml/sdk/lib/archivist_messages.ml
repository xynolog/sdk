(* Generated from protocol/specs/src/archivist/messages.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type boot_item = { name : string; situation : string; refusal : string }

let boot_item_json (r : boot_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("refusal", (fun s -> `String s) r.refusal);
       ])

let boot_item_of_json : Yojson.Safe.t -> (boot_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "refusal" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_refusal = required string "refusal" members in
      Ok
        ({ name = v_name; situation = v_situation; refusal = v_refusal }
          : boot_item)
  | _ -> malformed ""

type unsent_item = { name : string; situation : string; message : string }

let unsent_item_json (r : unsent_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("message", (fun s -> `String s) r.message);
       ])

let unsent_item_of_json : Yojson.Safe.t -> (unsent_item, Fault.t) Stdlib.result
    =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "situation"; "message" ] members in
      let* v_name = required string "name" members in
      let* v_situation = required string "situation" members in
      let* v_message = required string "message" members in
      Ok
        ({ name = v_name; situation = v_situation; message = v_message }
          : unsent_item)
  | _ -> malformed ""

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

type unauthorized = {
  status : int;
  error : string;
  presented : string;
  absent : string;
}

let unauthorized_json (r : unauthorized) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("status", (fun n -> `Int n) r.status);
         Option.Some ("error", (fun s -> `String s) r.error);
         Option.Some ("presented", (fun s -> `String s) r.presented);
         Option.Some ("absent", (fun s -> `String s) r.absent);
       ])

let unauthorized_of_json :
    Yojson.Safe.t -> (unauthorized, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "status"; "error"; "presented"; "absent" ] members in
      let* v_status = required int "status" members in
      let* v_error = required string "error" members in
      let* v_presented = required string "presented" members in
      let* v_absent = required string "absent" members in
      Ok
        ({
           status = v_status;
           error = v_error;
           presented = v_presented;
           absent = v_absent;
         }
          : unauthorized)
  | _ -> malformed ""

type method_ = Get | Put | Post

let method__value = function
  | (Get : method_) -> "GET"
  | (Put : method_) -> "PUT"
  | (Post : method_) -> "POST"

let method__json v = `String (method__value v)

let method__of_value = function
  | "GET" -> Some (Get : method_)
  | "PUT" -> Some (Put : method_)
  | "POST" -> Some (Post : method_)
  | _ -> None

type http_item = {
  name : string;
  method_ : method_;
  route : string;
  status : int;
  code : string option;
  situation : string;
  error : string;
}

let http_item_json (r : http_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("method", method__json r.method_);
         Option.Some ("route", (fun s -> `String s) r.route);
         Option.Some ("status", (fun n -> `Int n) r.status);
         Option.map (fun v -> ("code", (fun s -> `String s) v)) r.code;
         Option.Some ("situation", (fun s -> `String s) r.situation);
         Option.Some ("error", (fun s -> `String s) r.error);
       ])

let http_item_of_json : Yojson.Safe.t -> (http_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [ "name"; "method"; "route"; "status"; "code"; "situation"; "error" ]
          members
      in
      let* v_name = required string "name" members in
      let* v_method_ = required (enum method__of_value) "method" members in
      let* v_route = required string "route" members in
      let* v_status = required int "status" members in
      let* v_code = optional string "code" members in
      let* v_situation = required string "situation" members in
      let* v_error = required string "error" members in
      Ok
        ({
           name = v_name;
           method_ = v_method_;
           route = v_route;
           status = v_status;
           code = v_code;
           situation = v_situation;
           error = v_error;
         }
          : http_item)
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

type logged_item = {
  name : string;
  level : log_level;
  situation : string;
  message : string;
  fields : (string * string) list;
}

let logged_item_json (r : logged_item) =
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
       ])

let logged_item_of_json : Yojson.Safe.t -> (logged_item, Fault.t) Stdlib.result
    =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only [ "name"; "level"; "situation"; "message"; "fields" ] members
      in
      let* v_name = required string "name" members in
      let* v_level = required (enum log_level_of_value) "level" members in
      let* v_situation = required string "situation" members in
      let* v_message = required string "message" members in
      let* v_fields = required (assoc string) "fields" members in
      Ok
        ({
           name = v_name;
           level = v_level;
           situation = v_situation;
           message = v_message;
           fields = v_fields;
         }
          : logged_item)
  | _ -> malformed ""

type t = {
  comment : string;
  boot : boot_item list;
  unsent : unsent_item list;
  refusals : refusals_item list;
  unauthorized : unauthorized;
  http : http_item list;
  logged : logged_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("boot", (fun l -> `List (List.map boot_item_json l)) r.boot);
         Option.Some
           ("unsent", (fun l -> `List (List.map unsent_item_json l)) r.unsent);
         Option.Some
           ( "refusals",
             (fun l -> `List (List.map refusals_item_json l)) r.refusals );
         Option.Some ("unauthorized", unauthorized_json r.unauthorized);
         Option.Some
           ("http", (fun l -> `List (List.map http_item_json l)) r.http);
         Option.Some
           ("logged", (fun l -> `List (List.map logged_item_json l)) r.logged);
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
            "unsent";
            "refusals";
            "unauthorized";
            "http";
            "logged";
          ]
          members
      in
      let* v_comment = required string "$comment" members in
      let* v_boot = required (list (record boot_item_of_json)) "boot" members in
      let* v_unsent =
        required (list (record unsent_item_of_json)) "unsent" members
      in
      let* v_refusals =
        required (list (record refusals_item_of_json)) "refusals" members
      in
      let* v_unauthorized =
        required (record unauthorized_of_json) "unauthorized" members
      in
      let* v_http = required (list (record http_item_of_json)) "http" members in
      let* v_logged =
        required (list (record logged_item_of_json)) "logged" members
      in
      Ok
        ({
           comment = v_comment;
           boot = v_boot;
           unsent = v_unsent;
           refusals = v_refusals;
           unauthorized = v_unauthorized;
           http = v_http;
           logged = v_logged;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The words of the Archivist's own refusals and of the messages it logs \
        that a reader of its output relies on (ARCHIVIST.md), word for word. A \
        text's `{name}` is filled as the row's `situation` says, and nothing \
        else in it varies. `boot` is each refusal to start of the Archivist's \
        own, beside the document and account refusals of \
        definitions/tables/service_environment/boot_refusals.ml: written in \
        that table's `line`, once, to stderr, before it exits with that \
        table's `exitCode`; unlike those, these name what the Archivist was \
        pointed at, the gateway and the working tree. `unsent` is the failure \
        a reply that cannot be sent is answered with instead, on the \
        operation's failure channel. `refusals` is each refusal of an \
        operation, the `message` of its failure, and its `code` where it \
        carries one; `{channel}` is the operation's request channel. \
        `unauthorized` is the refusal of every route of the HTTP surface but \
        `/health`. `http` is each other error a route answers with: its status \
        and the body's `error`, and its `code` where the body carries one. \
        `logged` is each message the Archivist logs, at its `level`, with the \
        fields named in `fields`, each of the form given.";
     boot =
       [
         ({
            name = "no-project-file";
            situation =
              "The working tree commits no project file, so it declares no \
               `site.domain` (step 3).";
            refusal =
              "The knowledge base commits no .xyno/config.yaml, so declares no \
               site.domain: it is the identity this knowledge base acts under, \
               and the audience it accepts tokens for";
          }
           : boot_item);
         ({
            name = "misplaced-events";
            situation =
              "The tree holds an event file, one named as `eventFile` in \
               definitions/tables/archivist/layout.ml says, somewhere in the \
               knowledge base's folder where no stream is (step 3): `{root}` \
               is the document's `root`, and `{file}` the file's path from it, \
               `/`-separated. Of several, any one is named.";
            refusal =
              "The knowledge base at {root} holds events where no log is kept, \
               in {file}. Nothing was changed. Move that log to its place, or \
               delete it, and start again.";
          }
           : boot_item);
         ({
            name = "not-a-checkout";
            situation =
              "The project file says `git.sync` is true, and git cannot be run \
               in the root or says it is not inside a work tree (step 6): \
               `{root}` is the document's `root`, and `{why}` git's or the \
               system's reason, which varies.";
            refusal =
              "The knowledge base's project file says git.sync is true, and \
               {root} is not a git checkout ({why}). Make it one (git init), \
               or set git.sync to false.";
          }
           : boot_item);
         ({
            name = "gateway-silent";
            situation =
              "The gateway does not answer its protected-resource metadata \
               (step 5): `{gateway}` is the document's `gatewayUrl`, and \
               `{reason}` why, which varies.";
            refusal =
              "The gateway at {gateway} did not say which knowledge base it \
               serves (/.well-known/oauth-protected-resource): {reason}";
          }
           : boot_item);
         ({
            name = "gateway-elsewhere";
            situation =
              "The gateway serves another knowledge base than the tree (step \
               5): `{gateway}` is the document's `gatewayUrl`, `{served}` the \
               `resource` its metadata names, `{root}` the document's `root`, \
               `{tree}` the tree's audience (`https://<domain>`, each `:` \
               written `/`), and `{did}` the tree's DID.";
            refusal =
              "The gateway at {gateway} serves {served}, and the tree at \
               {root} is {tree} ({did})";
          }
           : boot_item);
       ];
     unsent =
       [
         ({
            name = "too-large";
            situation =
              "A reply whose JSON is larger than a bus message may be: \
               `{bytes}` is its size in bytes, and `{maxBodyBytes}` `POST \
               /bus/emit`'s `x-xynolog-limits.maxBodyBytes` in the gateway's \
               API.";
            message =
              "The answer could not be sent: it is {bytes} bytes, and a bus \
               message may be {maxBodyBytes}";
          }
           : unsent_item);
         ({
            name = "not-sent";
            situation =
              "Any other reply that cannot be sent, once the transport gives \
               up, but a `mark:commit-ok`, which is logged and not answered \
               (ARCHIVIST.md \194\167 Commands): `{why}` is why, which varies.";
            message = "The answer could not be sent: {why}";
          }
           : unsent_item);
       ];
     refusals =
       [
         ({
            name = "job-half-cited";
            operations =
              [ "yield:create"; "mark:commit"; "mark:create-request" ];
            code = None;
            situation =
              "A command that has one of `jobId` and `attempt` and not the \
               other.";
            message =
              "{channel} refused: a write for a job names both `jobId` and \
               `attempt`";
          }
           : refusals_item);
         ({
            name = "unassigned-job";
            operations =
              [ "yield:create"; "mark:commit"; "mark:create-request" ];
            code = None;
            situation =
              "A command citing a job that the log of the resource it is \
               checked against holds no `job:assigned` of, and that did not \
               make the resource: `{jobId}` is the cited job, and \
               `{resourceId}` that resource.";
            message =
              "{channel} refused: cites job {jobId}, but the log of \
               {resourceId} holds no assignment of it, and the job did not \
               make it";
          }
           : refusals_item);
         ({
            name = "not-the-holder";
            operations =
              [ "yield:create"; "mark:commit"; "mark:create-request" ];
            code = None;
            situation =
              "A command citing a job that its sender was not the last to \
               take: `{jobId}` is the cited job, `{holder}` the `holder` of \
               its last `job:assigned`, and `{writer}` the command's sender.";
            message =
              "{channel} refused: job {jobId}'s recorded holder is {holder}, \
               not the writer {writer}";
          }
           : refusals_item);
         ({
            name = "attempt-not-open";
            operations =
              [ "yield:create"; "mark:commit"; "mark:create-request" ];
            code = None;
            situation =
              "A command citing an attempt of its sender's that is not the \
               job's last, or is over: `{attempt}` is the attempt, and \
               `{jobId}` the cited job.";
            message =
              "{channel} refused: attempt {attempt} of job {jobId} is not open";
          }
           : refusals_item);
         ({
            name = "job-not-for-this";
            operations =
              [ "yield:create"; "mark:commit"; "mark:create-request" ];
            code = None;
            situation =
              "A command that writes what the cited job is not for \
               (ARCHIVIST.md \194\167 What a job is for): `{jobId}` is the \
               cited job, and `{resourceId}` the resource the command writes \
               on, or, for `yield:create`, names in `generatedFrom`.";
            message =
              "{channel} refused: job {jobId} does not ask for this of \
               {resourceId}";
          }
           : refusals_item);
         ({
            name = "job-made-another";
            operations = [ "yield:create" ];
            code = None;
            situation =
              "A command citing a job that has made its resource, and that \
               would record another than the one there: `{jobId}` is the cited \
               job, and `{resourceId}` the resource it made.";
            message =
              "{channel} refused: job {jobId} has made {resourceId}, from \
               other fields or other content";
          }
           : refusals_item);
         ({
            name = "annotation-elsewhere";
            operations = [ "mark:commit"; "mark:create-request" ];
            code = None;
            situation =
              "An annotation whose target is not the resource the command \
               names: `{source}` is the target's, and `{resourceId}` the \
               command's.";
            message =
              "{channel} refused: an annotation is recorded on the resource it \
               targets, {source}, and not on {resourceId}";
          }
           : refusals_item);
         ({
            name = "sourceless-create";
            operations = [ "yield:create" ];
            code = None;
            situation =
              "A `yield:create` that cites a job and names no \
               `generatedFrom.resourceId`.";
            message =
              "yield:create refused: a create citing a job must name the \
               source resource its job was assigned on \
               (generatedFrom.resourceId)";
          }
           : refusals_item);
         ({
            name = "annotation-with-provenance";
            operations = [ "mark:commit" ];
            code = None;
            situation =
              "An annotation that arrives with a member the knowledge base \
               sets: `{member}` is the first it has of `creator`, `generator`, \
               `wasAttributedTo`, `instrument`, in that order, and \
               `{annotationId}` is its `id`. What it was made with is said \
               beside it, in the command's own `instrument`.";
            message =
              "{channel} refused: `{member}` on annotation {annotationId} is \
               set by the knowledge base, never sent on an annotation";
          }
           : refusals_item);
         ({
            name = "not-annotatable";
            operations = [ "mark:create-request" ];
            code = None;
            situation =
              "A target whose resource's content cannot be annotated: \
               `{mediaType}` is its media type.";
            message = "\"{mediaType}\" cannot be annotated";
          }
           : refusals_item);
         ({
            name = "update-not-the-display";
            operations = [ "yield:update" ];
            code = None;
            situation =
              "New content at a place the resource's display is not at, or for \
               a resource the record holds no display of: `{uri}` is the URI.";
            message = "The resource's display is not at this storage URI: {uri}";
          }
           : refusals_item);
         ({
            name = "storage-uri-scheme";
            operations =
              [
                "yield:create";
                "yield:clone-persist";
                "yield:clone-create";
                "yield:update";
              ];
            code = None;
            situation =
              "A storage URI that does not begin `file://`: `{uri}` is the URI.";
            message = "Invalid storage URI (must start with file://): {uri}";
          }
           : refusals_item);
         ({
            name = "storage-uri-outside";
            operations =
              [
                "yield:create";
                "yield:clone-persist";
                "yield:clone-create";
                "yield:update";
              ];
            code = None;
            situation =
              "A storage URI that begins `file://` and either names the \
               working tree's root or has a `..` part: `{uri}` is the URI.";
            message =
              "Invalid storage URI (must name a file inside the working tree): \
               {uri}";
          }
           : refusals_item);
         ({
            name = "storage-uri-hidden";
            operations =
              [
                "yield:create";
                "yield:clone-persist";
                "yield:clone-create";
                "yield:update";
              ];
            code = None;
            situation =
              "A storage URI that is neither `storage-uri-scheme`'s nor \
               `storage-uri-outside`'s and has a part that begins `.`, what \
               prints nothing passed over, and is not `.` alone: the event \
               log, the project file and git's own files are in such places. \
               `{uri}` is the URI.";
            message =
              "Invalid storage URI (must not name a hidden file or directory): \
               {uri}";
          }
           : refusals_item);
         ({
            name = "storage-uri-taken";
            operations =
              [ "yield:create"; "yield:clone-persist"; "yield:clone-create" ];
            code = None;
            situation =
              "A new resource at a place a resource holds, by whatever name of \
               the place, though that resource be archived or its file be \
               gone: `{uri}` is the URI the command names.";
            message = "Another resource is at this storage URI: {uri}";
          }
           : refusals_item);
         ({
            name = "checksum-mismatch";
            operations =
              [
                "yield:create";
                "yield:clone-persist";
                "yield:clone-create";
                "yield:update";
              ];
            code = None;
            situation =
              "Content registered whose file is not the checksum expected: \
               `{uri}` is the URI, `{expected}` the first 8 characters of the \
               checksum expected, and `{actual}` the first 8 of the file's.";
            message =
              "Checksum mismatch for {uri}: expected {expected}... but got \
               {actual}...\n\
               The file on disk differs from the recorded checksum. Has it \
               been modified since staging?";
          }
           : refusals_item);
         ({
            name = "entity-type-not-registered";
            operations = [ "mark:update-entity-types" ];
            code = None;
            situation =
              "Types to add that are not in the vocabulary: `{types}` is each \
               that is not, in the order the command names them, joined by `, \
               `.";
            message = "Entity type not registered: {types}";
          }
           : refusals_item);
         ({
            name = "resource-not-found";
            operations =
              [
                "browse:resource-requested";
                "browse:events-requested";
                "mark:create-request";
                "mark:commit";
                "mark:delete";
                "mark:archive";
                "mark:unarchive";
                "mark:update-entity-types";
                "bind:update-body";
                "job:append";
                "yield:create";
              ];
            code = Some (Not_found : command_error_code);
            situation =
              "A resource with no events; for `mark:create-request`, also one \
               whose view holds no display, so names no media type to \
               annotate; and for `yield:create`, one whose annotation \
               `generatedFrom` names, which the new resource would be linked \
               from.";
            message = "Resource not found";
          }
           : refusals_item);
         ({
            name = "annotated-resource-not-found";
            operations =
              [
                "browse:annotation-requested";
                "browse:annotation-history-requested";
              ];
            code = Some (Not_found : command_error_code);
            situation =
              "An annotation asked for on a resource the Archivist holds no \
               view of: `{resourceId}` is the resource's id.";
            message = "Resource {resourceId} not found in view storage";
          }
           : refusals_item);
         ({
            name = "annotation-not-found";
            operations =
              [
                "browse:annotation-requested";
                "browse:annotation-history-requested";
              ];
            code = Some (Not_found : command_error_code);
            situation = "An annotation the resource's view does not hold.";
            message = "Annotation not found";
          }
           : refusals_item);
         ({
            name = "path-escapes";
            operations = [ "browse:directory-requested" ];
            code = None;
            situation = "A path outside the working tree.";
            message = "path escapes project root";
          }
           : refusals_item);
         ({
            name = "path-not-found";
            operations = [ "browse:directory-requested" ];
            code = None;
            situation = "A path of the working tree that is not there.";
            message = "path not found";
          }
           : refusals_item);
         ({
            name = "clone-source-not-found";
            operations = [ "yield:clone-token-requested" ];
            code = None;
            situation = "A token asked for a resource with no view.";
            message = "Resource not found";
          }
           : refusals_item);
         ({
            name = "clone-content-not-found";
            operations = [ "yield:clone-token-requested" ];
            code = None;
            situation =
              "A token asked for a resource whose content is not in the \
               working tree.";
            message = "Resource content not found";
          }
           : refusals_item);
         ({
            name = "invalid-token";
            operations =
              [ "yield:clone-resource-requested"; "yield:clone-create" ];
            code = None;
            situation =
              "A token the Archivist did not issue, or has forgotten or spent.";
            message = "Invalid or expired token";
          }
           : refusals_item);
         ({
            name = "token-expired";
            operations =
              [ "yield:clone-resource-requested"; "yield:clone-create" ];
            code = None;
            situation = "A token issued more than fifteen minutes before.";
            message = "Token expired";
          }
           : refusals_item);
         ({
            name = "token-source-not-found";
            operations =
              [ "yield:clone-resource-requested"; "yield:clone-create" ];
            code = None;
            situation = "A token whose resource is no longer held.";
            message = "Source resource not found";
          }
           : refusals_item);
         ({
            name = "conversation-not-found";
            operations =
              [
                "mark:name-conversation";
                "conversation:start-run";
                "conversation:call-tools";
                "conversation:return-tool";
                "conversation:end-run";
              ];
            code = Some (Not_found : command_error_code);
            situation =
              "A conversation that has no turn: only a turn begins one.";
            message = "Conversation not found";
          }
           : refusals_item);
         ({
            name = "run-not-found";
            operations =
              [
                "yield:add-turn";
                "conversation:call-tools";
                "conversation:return-tool";
                "conversation:end-run";
              ];
            code = Some (Not_found : command_error_code);
            situation =
              "A run the conversation does not have: `{runId}` is the run.";
            message = "Run {runId} is not in the conversation";
          }
           : refusals_item);
         ({
            name = "turn-not-found";
            operations = [ "yield:add-turn"; "conversation:start-run" ];
            code = Some (Not_found : command_error_code);
            situation =
              "A turn to come after, to answer or to show from that the \
               conversation does not have: `{turnId}` is the turn. A \
               conversation that has no turn yet has none to come after.";
            message = "Turn {turnId} is not in the conversation";
          }
           : refusals_item);
         ({
            name = "message-not-found";
            operations = [ "yield:add-turn" ];
            code = Some (Not_found : command_error_code);
            situation =
              "A turn whose message is a resource with no view, or with no \
               display.";
            message = "Resource not found";
          }
           : refusals_item);
         ({
            name = "id-taken";
            operations =
              [
                "yield:add-turn";
                "conversation:start-run";
                "conversation:call-tools";
                "conversation:return-tool";
              ];
            code = None;
            situation =
              "An id the conversation has for something else, or for what \
               another principal sent: `{kind}` is `turn`, `run` or `call`, \
               and `{id}` the id. For `conversation:return-tool` it is a call \
               that has another result. For `conversation:call-tools` it is \
               the first call, in the command's order, whose id its run has, \
               where the command is not the very one recorded; or whose id the \
               command has twice.";
            message = "Another {kind} is recorded under this id: {id}";
          }
           : refusals_item);
         ({
            name = "run-over";
            operations =
              [
                "yield:add-turn";
                "conversation:call-tools";
                "conversation:return-tool";
                "conversation:end-run";
              ];
            code = None;
            situation =
              "A run that is over, by its turn or by its end, and whose ending \
               is not this command: `{runId}` is the run.";
            message = "Run {runId} is over";
          }
           : refusals_item);
         ({
            name = "answer-elsewhere";
            operations = [ "yield:add-turn" ];
            code = None;
            situation =
              "A turn made by a run that does not come after the turn the run \
               answers, next or further on: `{turnId}` is the turn the run \
               answers, and `{runId}` the run.";
            message =
              "The turn does not come after turn {turnId}, which run {runId} \
               answers";
          }
           : refusals_item);
         ({
            name = "shown-elsewhere";
            operations = [ "conversation:start-run" ];
            code = None;
            situation =
              "A turn to show from that is not the turn the run answers, nor \
               on the way back from it: `{turnId}` is the turn to show from, \
               and `{answersTurnId}` the one the run answers.";
            message =
              "Turn {turnId} is not on the way back from turn {answersTurnId}";
          }
           : refusals_item);
         ({
            name = "not-a-given-text";
            operations = [ "conversation:start-run" ];
            code = None;
            situation =
              "A text the model is given by a resource that is not there, or \
               was made as neither instructions nor tool definitions: \
               `{resourceId}` is the resource.";
            message = "Resource {resourceId} holds no text given to a model";
          }
           : refusals_item);
         ({
            name = "call-not-found";
            operations = [ "conversation:return-tool" ];
            code = Some (Not_found : command_error_code);
            situation =
              "A result of a call the run did not make: `{callId}` is the \
               call, and `{runId}` the run.";
            message = "Run {runId} made no call {callId}";
          }
           : refusals_item);
         ({
            name = "content-fixed";
            operations = [ "yield:update" ];
            code = None;
            situation =
              "New content for a resource made for a conversation: \
               `{resourceId}` is the resource, and `{madeAs}` what it was made \
               as.";
            message =
              "The content of resource {resourceId} does not change: it was \
               made as {madeAs}";
          }
           : refusals_item);
       ];
     unauthorized =
       ({
          status = 401;
          error = "unauthorized";
          presented = "Bearer error=\"invalid_token\"";
          absent = "Bearer";
        }
         : unauthorized);
     http =
       [
         ({
            name = "stream-listing-failed";
            method_ = (Get : method_);
            route = "/events";
            status = 500;
            code = None;
            situation = "A listing of the log's streams that failed.";
            error = "stream listing failed";
          }
           : http_item);
         ({
            name = "resource-events-bad-request";
            method_ = (Get : method_);
            route = "/events/resources/{resourceId}";
            status = 400;
            code = None;
            situation =
              "A `fromSequence` that is not an integer of at least 1 in \
               decimal digits, or an id that is not one.";
            error =
              "resourceId path segment and integer fromSequence >= 1 are \
               required";
          }
           : http_item);
         ({
            name = "resource-events-read-failed";
            method_ = (Get : method_);
            route = "/events/resources/{resourceId}";
            status = 500;
            code = None;
            situation = "A read of the stream that failed.";
            error = "event read failed";
          }
           : http_item);
         ({
            name = "vocabulary-events-bad-request";
            method_ = (Get : method_);
            route = "/events/vocabulary";
            status = 400;
            code = None;
            situation =
              "A `fromSequence` that is not an integer of at least 1 in \
               decimal digits.";
            error = "integer fromSequence >= 1 is required";
          }
           : http_item);
         ({
            name = "vocabulary-events-read-failed";
            method_ = (Get : method_);
            route = "/events/vocabulary";
            status = 500;
            code = None;
            situation = "A read of the stream that failed.";
            error = "event read failed";
          }
           : http_item);
         ({
            name = "principal-events-bad-request";
            method_ = (Get : method_);
            route = "/events/principals/{principalDid}";
            status = 400;
            code = None;
            situation =
              "A `fromSequence` that is not an integer of at least 1 in \
               decimal digits, or an id that is not one.";
            error =
              "principalDid path segment and integer fromSequence >= 1 are \
               required";
          }
           : http_item);
         ({
            name = "principal-events-read-failed";
            method_ = (Get : method_);
            route = "/events/principals/{principalDid}";
            status = 500;
            code = None;
            situation = "A read of the stream that failed.";
            error = "event read failed";
          }
           : http_item);
         ({
            name = "conversation-events-bad-request";
            method_ = (Get : method_);
            route = "/events/conversations/{conversationId}";
            status = 400;
            code = None;
            situation =
              "A `fromSequence` that is not an integer of at least 1 in \
               decimal digits, or an id that is not one.";
            error =
              "conversationId path segment and integer fromSequence >= 1 are \
               required";
          }
           : http_item);
         ({
            name = "conversation-events-read-failed";
            method_ = (Get : method_);
            route = "/events/conversations/{conversationId}";
            status = 500;
            code = None;
            situation = "A read of the stream that failed.";
            error = "event read failed";
          }
           : http_item);
         ({
            name = "content-read-failed";
            method_ = (Get : method_);
            route = "/resources/{id}/content";
            status = 500;
            code = None;
            situation = "A file missing from the working tree.";
            error = "content read failed";
          }
           : http_item);
         ({
            name = "content-no-resource";
            method_ = (Get : method_);
            route = "/resources/{id}/content";
            status = 404;
            code = Some "resource";
            situation = "No view of the resource: `{id}` is the path's id.";
            error = "Resource not found: {id}";
          }
           : http_item);
         ({
            name = "content-no-representation";
            method_ = (Get : method_);
            route = "/resources/{id}/content";
            status = 404;
            code = Some "representation";
            situation =
              "A view with no display, or one with no storage URI, and a read \
               whose `Accept` does not name `application/ld+json`: `{id}` is \
               the path's id.";
            error = "Resource representation not found: no storageUri for {id}";
          }
           : http_item);
         ({
            name = "content-no-checksum";
            method_ = (Get : method_);
            route = "/resources/{id}/content";
            status = 404;
            code = Some "representation";
            situation =
              "A `checksum` that none of the resource's representations has: \
               `{id}` is the path's id, and `{checksum}` the checksum as it \
               was asked.";
            error =
              "Resource representation not found: {id} holds none with \
               checksum {checksum}";
          }
           : http_item);
         ({
            name = "content-text-not-yet";
            method_ = (Get : method_);
            route = "/resources/{id}/content";
            status = 406;
            code = Some "not-yet";
            situation =
              "A read with no `checksum` whose `Accept` allows an anchored \
               text and nothing the resource has, where the text of its \
               display's type is derived and none has been read from its \
               present bytes: `{id}` is the path's id.";
            error =
              "Not acceptable: no anchored text of {id} has been read from its \
               present content";
          }
           : http_item);
         ({
            name = "content-no-such-type";
            method_ = (Get : method_);
            route = "/resources/{id}/content";
            status = 406;
            code = Some "no-such-type";
            situation =
              "Any other read with no `checksum` whose `Accept` allows nothing \
               the resource has: `{id}` is the path's id.";
            error =
              "Not acceptable: {id} holds no representation of a media type \
               that Accept allows";
          }
           : http_item);
         ({
            name = "content-range-not-satisfiable";
            method_ = (Get : method_);
            route = "/resources/{id}/content";
            status = 416;
            code = None;
            situation =
              "A `Range` that is answered 416 by contract/TRANSPORT-HTTP.md \
               \194\167 A range of a resource's bytes: `{length}` is how many \
               bytes the representation holds.";
            error =
              "Range not satisfiable: the representation holds {length} bytes";
          }
           : http_item);
         ({
            name = "annotations-not-found";
            method_ = (Get : method_);
            route = "/resources/{id}/annotations";
            status = 404;
            code = None;
            situation = "No view of the resource, or an id that is not one.";
            error = "Resource not found";
          }
           : http_item);
         ({
            name = "upload-unattributed";
            method_ = (Post : method_);
            route = "/resources";
            status = 400;
            code = None;
            situation = "An upload without `Xynolog-Principal`.";
            error =
              "Xynolog-Principal is required: the record attributes every \
               resource to someone";
          }
           : http_item);
         ({
            name = "upload-not-multipart";
            method_ = (Post : method_);
            route = "/resources";
            status = 400;
            code = None;
            situation = "A body that is not `multipart/form-data`.";
            error = "The body is not multipart/form-data";
          }
           : http_item);
         ({
            name = "upload-unsupported-media";
            method_ = (Post : method_);
            route = "/resources";
            status = 400;
            code = None;
            situation =
              "A `format`, the display's or a further file's, whose media type \
               is not one Xynolog knows: `{type}` is the media type.";
            error = "Unsupported media type: {type}";
          }
           : http_item);
         ({
            name = "upload-key-reused";
            method_ = (Post : method_);
            route = "/resources";
            status = 422;
            code = None;
            situation =
              "An `Idempotency-Key` whose resource was recorded from other \
               fields or other bytes of the display, a copy's key sent with no \
               clone token, or a new resource's sent with one.";
            error =
              "This Idempotency-Key names a resource recorded from other \
               fields or other bytes";
          }
           : http_item);
         ({
            name = "upload-source-not-found";
            method_ = (Post : method_);
            route = "/resources";
            status = 404;
            code = None;
            situation =
              "An upload that names an annotation it was made for, on a \
               resource with no events.";
            error = "Resource not found";
          }
           : http_item);
         ({
            name = "upload-job-not-held";
            method_ = (Post : method_);
            route = "/resources";
            status = 412;
            code = None;
            situation =
              "An upload for a job in an attempt that its sender does not hold \
               or that is over: `{refusal}` is the refusal's message, as \
               `refusals` states it of `yield:create` for `unassigned-job`, \
               `not-the-holder` or `attempt-not-open`.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "upload-job-not-for-this";
            method_ = (Post : method_);
            route = "/resources";
            status = 400;
            code = None;
            situation =
              "An upload that cites a job by one of `jobId` and `attempt`, \
               cites one and names no resource it was made from, or is not \
               what the job is for: `{refusal}` is the refusal's message, as \
               `refusals` states it of `yield:create` for `job-half-cited`, \
               `sourceless-create` or `job-not-for-this`.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "upload-job-made-another";
            method_ = (Post : method_);
            route = "/resources";
            status = 422;
            code = None;
            situation =
              "An upload for a job that has made its resource, from other \
               fields or other bytes of the display: `{refusal}` is the \
               refusal's message, as `refusals` states it of `yield:create` \
               for `job-made-another`.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "upload-refused";
            method_ = (Post : method_);
            route = "/resources";
            status = 500;
            code = None;
            situation =
              "Bytes that could not be stored, the display's or a further \
               file's, or a record that could not be written or is refused, a \
               further file's or a link's among them: `{refusal}` says why. \
               For a file that could not be stored it has the file's \
               `storageUri`, and for a refused copy it is as `refusals` states \
               it for `yield:clone-create`.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "representation-unattributed";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation = "A file added without `Xynolog-Principal`.";
            error =
              "Xynolog-Principal is required: the record attributes every \
               resource to someone";
          }
           : http_item);
         ({
            name = "representation-not-multipart";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation = "A body that is not `multipart/form-data`.";
            error = "The body is not multipart/form-data";
          }
           : http_item);
         ({
            name = "representation-unsupported-media";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation =
              "A `format` whose media type is not one Xynolog knows: `{type}` \
               is the media type.";
            error = "Unsupported media type: {type}";
          }
           : http_item);
         ({
            name = "representation-not-an-anchored-text";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation =
              "An anchored text whose bytes do not unpack, as \
               definitions/tables/text/unpack_cases.ml says: `{why}` is why, \
               which varies.";
            error = "The file is not an anchored text: {why}";
          }
           : http_item);
         ({
            name = "representation-text-half-cited";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation =
              "An anchored text whose upload has one of `jobId` and `attempt` \
               and not the other.";
            error = "A text for a job names both `jobId` and `attempt`";
          }
           : http_item);
         ({
            name = "representation-text-unassigned";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 412;
            code = None;
            situation =
              "An anchored text citing a job that the resource's log holds no \
               `job:assigned` of, and that did not make the resource: \
               `{jobId}` is the cited job, and `{resourceId}` the resource.";
            error =
              "The log of {resourceId} holds no assignment of job {jobId}, and \
               the job did not make it";
          }
           : http_item);
         ({
            name = "representation-text-not-the-holder";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 412;
            code = None;
            situation =
              "An anchored text citing a job that its sender was not the last \
               to take: `{jobId}` is the cited job, `{holder}` the `holder` of \
               its last `job:assigned`, and `{writer}` the upload's sender.";
            error = "Job {jobId}'s recorded holder is {holder}, not {writer}";
          }
           : http_item);
         ({
            name = "representation-text-attempt-not-open";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 412;
            code = None;
            situation =
              "An anchored text citing an attempt of its sender's that is not \
               the job's last, or is over: `{attempt}` is the attempt, and \
               `{jobId}` the cited job.";
            error = "Attempt {attempt} of job {jobId} is not open";
          }
           : http_item);
         ({
            name = "representation-text-of-another-job";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation =
              "An anchored text citing a job that is not for the text of this \
               resource (ARCHIVIST.md \194\167 What a job is for): `{jobId}` \
               is the cited job, and `{resourceId}` the resource.";
            error = "Job {jobId} does not ask for the text of {resourceId}";
          }
           : http_item);
         ({
            name = "representation-text-not-derived";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation =
              "An anchored text for a resource whose display has none: \
               `{type}` is the display's media type, or `no display`.";
            error = "This resource's text is not derived: {type}";
          }
           : http_item);
         ({
            name = "representation-text-of-other-content";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation =
              "An anchored text whose `contentChecksum` is that of no content \
               the resource's log has given its display.";
            error = "This text was read from content the resource never had";
          }
           : http_item);
         ({
            name = "representation-text-replaced";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 409;
            code = None;
            situation =
              "An anchored text whose `replaces` is not the checksum of the \
               one its content has, or that has none where its content has \
               one: `{checksum}` is the checksum of the one that content has, \
               or `none`.";
            error = "This content has another anchored text: {checksum}";
          }
           : http_item);
         ({
            name = "representation-no-resource";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 404;
            code = None;
            situation = "No view of the resource, or an id that is not one.";
            error = "Resource not found";
          }
           : http_item);
         ({
            name = "representation-refused";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 500;
            code = None;
            situation =
              "Bytes that could not be stored, or a record that is refused: \
               `{refusal}` says why, and has the `storageUri` of a file that \
               could not be stored.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "message-unattributed";
            method_ = (Put : method_);
            route = "/conversations/{conversationId}/turns/{turnId}";
            status = 400;
            code = None;
            situation = "A message without `Xynolog-Principal`.";
            error =
              "Xynolog-Principal is required: the record attributes every \
               resource to someone";
          }
           : http_item);
         ({
            name = "message-not-an-id";
            method_ = (Put : method_);
            route = "/conversations/{conversationId}/turns/{turnId}";
            status = 400;
            code = None;
            situation =
              "An id of the path that is not one: `{name}` is the path's \
               parameter, `conversationId` or `turnId`.";
            error = "{name} is not an id";
          }
           : http_item);
         ({
            name = "message-not-multipart";
            method_ = (Put : method_);
            route = "/conversations/{conversationId}/turns/{turnId}";
            status = 400;
            code = None;
            situation = "A body that is not `multipart/form-data`.";
            error = "The body is not multipart/form-data";
          }
           : http_item);
         ({
            name = "message-unsupported-media";
            method_ = (Put : method_);
            route = "/conversations/{conversationId}/turns/{turnId}";
            status = 400;
            code = None;
            situation =
              "A `format` whose media type is not one Xynolog knows: `{type}` \
               is the media type.";
            error = "Unsupported media type: {type}";
          }
           : http_item);
         ({
            name = "message-misplaced";
            method_ = (Put : method_);
            route = "/conversations/{conversationId}/turns/{turnId}";
            status = 409;
            code = None;
            situation =
              "A turn the conversation cannot take: `{refusal}` is as \
               `refusals` states it for `yield:add-turn`, where that is \
               `turn-not-found`, `run-not-found`, `run-over` or \
               `answer-elsewhere`.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "message-another";
            method_ = (Put : method_);
            route = "/conversations/{conversationId}/turns/{turnId}";
            status = 422;
            code = None;
            situation =
              "A turn the conversation has, sent by another principal, with \
               other fields or with other bytes: `{turnId}` is the turn. What \
               was sent with the same two ids and recorded without its turn is \
               held to the same.";
            error = "Another turn is recorded under this id: {turnId}";
          }
           : http_item);
         ({
            name = "message-refused";
            method_ = (Put : method_);
            route = "/conversations/{conversationId}/turns/{turnId}";
            status = 500;
            code = None;
            situation =
              "Bytes that could not be stored, or a record that is refused: \
               `{refusal}` says why.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "given-unattributed";
            method_ = (Post : method_);
            route = "/given-texts";
            status = 400;
            code = None;
            situation = "A text without `Xynolog-Principal`.";
            error =
              "Xynolog-Principal is required: the record attributes every \
               resource to someone";
          }
           : http_item);
         ({
            name = "given-not-multipart";
            method_ = (Post : method_);
            route = "/given-texts";
            status = 400;
            code = None;
            situation = "A body that is not `multipart/form-data`.";
            error = "The body is not multipart/form-data";
          }
           : http_item);
         ({
            name = "given-no-text";
            method_ = (Post : method_);
            route = "/given-texts";
            status = 400;
            code = None;
            situation = "A text that is empty or not UTF-8.";
            error = "The text is empty, or is not UTF-8";
          }
           : http_item);
         ({
            name = "given-not-json";
            method_ = (Post : method_);
            route = "/given-texts";
            status = 400;
            code = None;
            situation = "Tool definitions that are not JSON.";
            error = "The tool definitions are not JSON";
          }
           : http_item);
         ({
            name = "given-made-otherwise";
            method_ = (Post : method_);
            route = "/given-texts";
            status = 422;
            code = None;
            situation =
              "A text the record holds as the other kind: `{madeAs}` is what \
               it was made as.";
            error = "This text is recorded as another kind: {madeAs}";
          }
           : http_item);
         ({
            name = "given-refused";
            method_ = (Post : method_);
            route = "/given-texts";
            status = 500;
            code = None;
            situation =
              "A text that could not be stored, or a record that is refused: \
               `{refusal}` says why.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "conversation-read-not-found";
            method_ = (Get : method_);
            route = "/conversations/{conversationId}";
            status = 404;
            code = None;
            situation =
              "A conversation that has no turn, or an id that is not one.";
            error = "Conversation not found";
          }
           : http_item);
         ({
            name = "run-read-no-conversation";
            method_ = (Get : method_);
            route = "/conversations/{conversationId}/runs/{runId}";
            status = 404;
            code = None;
            situation =
              "A conversation that has no turn, or an id that is not one.";
            error = "Conversation not found";
          }
           : http_item);
         ({
            name = "run-read-not-found";
            method_ = (Get : method_);
            route = "/conversations/{conversationId}/runs/{runId}";
            status = 404;
            code = None;
            situation =
              "A run the conversation does not have, or an id that is not one.";
            error = "Run not found";
          }
           : http_item);
         ({
            name = "upload-anchored-text-type";
            method_ = (Post : method_);
            route = "/resources";
            status = 400;
            code = None;
            situation =
              "The display, or a further, file whose `format` is the media \
               type of an anchored text, and which is not added as one: \
               `{type}` is the media type.";
            error = "This media type is an anchored text's: {type}";
          }
           : http_item);
         ({
            name = "upload-place-invalid";
            method_ = (Post : method_);
            route = "/resources";
            status = 400;
            code = None;
            situation =
              "The display's, or a `representation` part's, `storageUri` that \
               names no place an upload may: `{refusal}` is the refusal's \
               message, as `refusals` states it for `storage-uri-scheme`, \
               `storage-uri-outside` or `storage-uri-hidden`.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "upload-place-taken";
            method_ = (Post : method_);
            route = "/resources";
            status = 409;
            code = None;
            situation =
              "The display's, or a `representation` part's, `storageUri` where \
               another file is, by whatever name of the place: the storage-uri \
               index has an entry for it, or the working tree has something \
               there that is neither a file of these bytes nor an empty one, \
               or a file or a link to nothing where one of its directories \
               would be. Another file of the same upload that is to be there, \
               inside it or around it, is such a file too. `{uri}` is the URI.";
            error = "Another file is at this storage URI: {uri}";
          }
           : http_item);
         ({
            name = "upload-place-empty";
            method_ = (Post : method_);
            route = "/resources";
            status = 409;
            code = None;
            situation =
              "The display's, or a `representation` part's, `storageUri` where \
               an empty file is that no resource holds, and the bytes sent are \
               not empty. `{uri}` is the URI.";
            error = "An empty file is at this storage URI: {uri}";
          }
           : http_item);
         ({
            name = "representation-anchored-text-type";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation =
              "A file whose `format` is the media type of an anchored text, \
               and which is not added as one: `{type}` is the media type.";
            error = "This media type is an anchored text's: {type}";
          }
           : http_item);
         ({
            name = "message-anchored-text-type";
            method_ = (Put : method_);
            route = "/conversations/{conversationId}/turns/{turnId}";
            status = 400;
            code = None;
            situation =
              "A message's file whose `format` is the media type of an \
               anchored text, and which is not added as one: `{type}` is the \
               media type.";
            error = "This media type is an anchored text's: {type}";
          }
           : http_item);
         ({
            name = "representation-place-invalid";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 400;
            code = None;
            situation =
              "A `storageUri` that names no place an upload may: `{refusal}` \
               is the refusal's message, as `refusals` states it for \
               `storage-uri-scheme`, `storage-uri-outside` or \
               `storage-uri-hidden`.";
            error = "{refusal}";
          }
           : http_item);
         ({
            name = "representation-place-taken";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 409;
            code = None;
            situation =
              "A `storageUri` where another file is, by whatever name of the \
               place: the storage-uri index has an entry for it, or the \
               working tree has something there that is neither a file of \
               these bytes nor an empty one, or a file or a link to nothing \
               where one of its directories would be. `{uri}` is the URI.";
            error = "Another file is at this storage URI: {uri}";
          }
           : http_item);
         ({
            name = "representation-place-empty";
            method_ = (Post : method_);
            route = "/resources/{id}/representations";
            status = 409;
            code = None;
            situation =
              "A `storageUri` where an empty file is that no resource holds, \
               and the bytes sent are not empty. `{uri}` is the URI.";
            error = "An empty file is at this storage URI: {uri}";
          }
           : http_item);
       ];
     logged =
       [
         ({
            name = "not-an-event";
            level = (Warn : log_level);
            situation =
              "A line of the log that is not an event, found when the views \
               are rebuilt: `{path}` is its event file's path, and `{line}` \
               its line number, counted from 1.";
            message = "The event log holds something that is not an event";
            fields = [ ("what", "{path} line {line} is not an event") ];
          }
           : logged_item);
         ({
            name = "directory-not-flushed";
            level = (Warn : log_level);
            situation =
              "The first directory in the life of the process that the storage \
               under it cannot flush, as the system says with `EINVAL`: \
               `{directory}` is its path. The Archivist flushes the root when \
               it starts, so each start on such storage logs this.";
            message =
              "This storage cannot flush a directory: a power cut may take \
               files made shortly before it, new resources and their history \
               among them";
            fields = [ ("directory", "{directory}") ];
          }
           : logged_item);
       ];
   }
    : t)
