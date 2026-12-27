(* Generated from protocol/specs/src/smelter/messages.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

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
  carries : string list;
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
         Option.Some
           ( "carries",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.carries );
       ])

let logged_item_of_json : Yojson.Safe.t -> (logged_item, Fault.t) Stdlib.result
    =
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
          : logged_item)
  | _ -> malformed ""

type t = { comment : string; logged : logged_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("logged", (fun l -> `List (List.map logged_item_json l)) r.logged);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "logged" ] members in
      let* v_comment = required string "$comment" members in
      let* v_logged =
        required (list (record logged_item_of_json)) "logged" members
      in
      Ok ({ comment = v_comment; logged = v_logged } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The words of the messages the Smelter logs that a reader of its output \
        relies on (SMELTER.md), word for word. A text's `{name}` is filled as \
        the row's `situation` says, and nothing else in it varies. `logged` is \
        each message the Smelter logs, at its `level`, with the facts named in \
        `fields`, each of the form given, and the facts named in `carries` \
        beside them.";
     logged =
       [
         ({
            name = "not-indexed";
            level = (Warn : log_level);
            situation =
              "A resource the Smelter decided not to index (SMELTER.md \
               \194\167 What it decides): `{resourceId}` is the resource, \
               `{reason}` the `reason` its `smelt:settled` carries, \
               `{mediaType}` the media type its bytes were read as, and \
               `{checksum}` the checksum of those bytes.";
            message = "Smelter did not index resource";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("reason", "{reason}");
                ("contentType", "{mediaType}");
                ("contentChecksum", "{checksum}");
              ];
            carries = [];
          }
           : logged_item);
         ({
            name = "content-unread";
            level = (Warn : log_level);
            situation =
              "A resource whose bytes the Smelter could not read (SMELTER.md \
               \194\167 What it decides): `{resourceId}` is the resource. \
               `error` says why.";
            message = "Smelter could not read resource content";
            fields = [ ("resourceId", "{resourceId}") ];
            carries = [ "error" ];
          }
           : logged_item);
         ({
            name = "event-failed";
            level = (Error : log_level);
            situation =
              "An event the Smelter could not apply because its embedding \
               provider failed a request (SMELTER.md \194\167 The embedding \
               provider): `{resourceId}` is the event's resource, `{provider}` \
               the provider's `type` (EmbeddingConfig), `{model}` the model it \
               was asked for, and `{status}` the status it answered with. \
               `slice` is which request of the batch it was, and `error` says \
               why.";
            message = "Smelter failed to process event";
            fields =
              [
                ("resourceId", "{resourceId}");
                ("provider", "{provider}");
                ("model", "{model}");
                ("status", "{status}");
              ];
            carries = [ "slice"; "error" ];
          }
           : logged_item);
       ];
   }
    : t)
