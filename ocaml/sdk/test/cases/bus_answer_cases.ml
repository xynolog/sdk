(* Generated from protocol/specs/src/bus/answer-cases.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type operation_name =
  | Bind_update_body
  | Browse_resource_requested
  | Browse_resources_requested
  | Browse_annotation_requested
  | Browse_annotation_history_requested
  | Browse_events_requested
  | Browse_entity_types_requested
  | Browse_tag_schemas_requested
  | Browse_engines_requested
  | Browse_profiles_requested
  | Browse_kb_requested
  | Browse_directory_requested
  | Frame_add_entity_type
  | Frame_add_tag_schema
  | Gather_requested
  | Gather_resource_requested
  | Gather_summary_requested
  | Gather_referenced_by_requested
  | Gather_limits_requested
  | Job_create
  | Job_status_requested
  | Job_limits_requested
  | Job_cancel_requested
  | Job_claim
  | Mark_create_request
  | Mark_commit
  | Mark_delete
  | Mark_archive
  | Mark_unarchive
  | Mark_update_entity_types
  | Match_search_requested
  | Match_resources_requested
  | Match_limits_requested
  | Weave_rebuild
  | Smelt_rebuild_anchors
  | Yield_create
  | Yield_clone_persist
  | Yield_update
  | Yield_clone_create
  | Yield_clone_resource_requested
  | Yield_clone_token_requested

let operation_name_value = function
  | (Bind_update_body : operation_name) -> "bind:update-body"
  | (Browse_resource_requested : operation_name) -> "browse:resource-requested"
  | (Browse_resources_requested : operation_name) ->
      "browse:resources-requested"
  | (Browse_annotation_requested : operation_name) ->
      "browse:annotation-requested"
  | (Browse_annotation_history_requested : operation_name) ->
      "browse:annotation-history-requested"
  | (Browse_events_requested : operation_name) -> "browse:events-requested"
  | (Browse_entity_types_requested : operation_name) ->
      "browse:entity-types-requested"
  | (Browse_tag_schemas_requested : operation_name) ->
      "browse:tag-schemas-requested"
  | (Browse_engines_requested : operation_name) -> "browse:engines-requested"
  | (Browse_profiles_requested : operation_name) -> "browse:profiles-requested"
  | (Browse_kb_requested : operation_name) -> "browse:kb-requested"
  | (Browse_directory_requested : operation_name) ->
      "browse:directory-requested"
  | (Frame_add_entity_type : operation_name) -> "frame:add-entity-type"
  | (Frame_add_tag_schema : operation_name) -> "frame:add-tag-schema"
  | (Gather_requested : operation_name) -> "gather:requested"
  | (Gather_resource_requested : operation_name) -> "gather:resource-requested"
  | (Gather_summary_requested : operation_name) -> "gather:summary-requested"
  | (Gather_referenced_by_requested : operation_name) ->
      "gather:referenced-by-requested"
  | (Gather_limits_requested : operation_name) -> "gather:limits-requested"
  | (Job_create : operation_name) -> "job:create"
  | (Job_status_requested : operation_name) -> "job:status-requested"
  | (Job_limits_requested : operation_name) -> "job:limits-requested"
  | (Job_cancel_requested : operation_name) -> "job:cancel-requested"
  | (Job_claim : operation_name) -> "job:claim"
  | (Mark_create_request : operation_name) -> "mark:create-request"
  | (Mark_commit : operation_name) -> "mark:commit"
  | (Mark_delete : operation_name) -> "mark:delete"
  | (Mark_archive : operation_name) -> "mark:archive"
  | (Mark_unarchive : operation_name) -> "mark:unarchive"
  | (Mark_update_entity_types : operation_name) -> "mark:update-entity-types"
  | (Match_search_requested : operation_name) -> "match:search-requested"
  | (Match_resources_requested : operation_name) -> "match:resources-requested"
  | (Match_limits_requested : operation_name) -> "match:limits-requested"
  | (Weave_rebuild : operation_name) -> "weave:rebuild"
  | (Smelt_rebuild_anchors : operation_name) -> "smelt:rebuild-anchors"
  | (Yield_create : operation_name) -> "yield:create"
  | (Yield_clone_persist : operation_name) -> "yield:clone-persist"
  | (Yield_update : operation_name) -> "yield:update"
  | (Yield_clone_create : operation_name) -> "yield:clone-create"
  | (Yield_clone_resource_requested : operation_name) ->
      "yield:clone-resource-requested"
  | (Yield_clone_token_requested : operation_name) ->
      "yield:clone-token-requested"

let operation_name_json v = `String (operation_name_value v)

type bus_frame = {
  channel : string;
  correlation_id : string option;
  payload : Yojson.Safe.t;
  scope : string option;
}

let bus_frame_json (r : bus_frame) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("channel", (fun s -> `String s) r.channel);
         Option.map
           (fun v -> ("correlationId", (fun s -> `String s) v))
           r.correlation_id;
         Option.Some ("payload", Fun.id r.payload);
         Option.map (fun v -> ("scope", (fun s -> `String s) v)) r.scope;
       ])

type answers = { answers : Yojson.Safe.t }

let answers_json (r : answers) =
  `Assoc (List.filter_map Fun.id [ Option.Some ("answers", Fun.id r.answers) ])

type fails = { fails : Yojson.Safe.t }

let fails_json (r : fails) =
  `Assoc (List.filter_map Fun.id [ Option.Some ("fails", Fun.id r.fails) ])

type raises = { raises : string }

let raises_json (r : raises) =
  `Assoc
    (List.filter_map Fun.id
       [ Option.Some ("raises", (fun s -> `String s) r.raises) ])

type handled = Answers of answers | Fails of fails | Raises of raises

let handled_json = function
  | (Answers v : handled) -> answers_json v
  | (Fails v : handled) -> fails_json v
  | (Raises v : handled) -> raises_json v

type cases_item = {
  why : string;
  operation : operation_name;
  frame : bus_frame;
  handled : handled option;
  sends : bus_frame option;
}

let cases_item_json (r : cases_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("operation", operation_name_json r.operation);
         Option.Some ("frame", bus_frame_json r.frame);
         Option.map (fun v -> ("handled", handled_json v)) r.handled;
         Option.Some
           ( "sends",
             (function
               | Option.None -> `Null | Option.Some v -> bus_frame_json v)
               r.sends );
       ])

type t = { comment : string; cases : cases_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("cases", (fun l -> `List (List.map cases_item_json l)) r.cases);
       ])

let table : t =
  ({
     comment =
       "What a service's answer to one request of an operation sends, as every \
        SDK's `answer` (definitions/tables/client/surface.ml `wire`) must send \
        it. A service reads the requests of an operation on its request \
        channel, each as that channel's (`frames`, or `heard` for a stream of \
        several channels), and hands each to `answer` with the operation and a \
        handler. THE RULE. A request delivered as its channel's is handed to \
        the handler, in the trace it was delivered in \
        (definitions/schemas/client/types/delivered.ml `trace`). What the \
        handler answers with is sent on the operation's result channel. A \
        CommandError it fails with is sent on the operation's failure channel \
        as it is. An error of its language's own that it fails with, which is \
        no CommandError, is sent there as a CommandError whose `message` is \
        that error's message, and nothing else of it. A failure states again, \
        beside the error, each member the failure's schema requires beyond \
        CommandError's, as the request states it: `browse:directory-failed` \
        the request's `path`, `match:search-failed` its `referenceId`. A \
        REFUSAL, given in place of a request whose payload is not its \
        channel's, is never handed to the handler. It is answered on the \
        operation's failure channel, as a CommandError whose `message` says `a \
        frame on `, the channel, ` is not that channel's: ` and then its first \
        fault in the words every SDK says one in \
        (definitions/tables/bus/frame_cases.ml), beside each member the \
        failure names as the refused payload states it, when it can be: when \
        the refusal carries a correlation id, and the refused payload states \
        each member the failure names as the failure's schema allows it. \
        Otherwise nobody can be told, and it is not answered. WHAT IS SENT \
        carries the request's correlation id on its envelope, and none when \
        the request carried none. When the send fails, `answer` fails with its \
        error, a refusal's answer included. A CASE is the `operation`, the \
        `frame` its transport carried on the operation's request channel, what \
        the handler does when it is handed the request (`handled`: it \
        `answers` with a result, `fails` with a CommandError, or `raises` an \
        error of its language's own with that message; left out, it is never \
        handed one), and what the answer `sends`, the channel, the payload and \
        the correlation id, or null when it sends nothing.";
     cases =
       [
         ({
            why =
              "a request the handler answers is answered on the result \
               channel, under its correlation id";
            operation = (Gather_limits_requested : operation_name);
            frame =
              ({
                 channel = "gather:limits-requested";
                 correlation_id = Some "c-1";
                 payload = `Assoc [];
                 scope = None;
               }
                : bus_frame);
            handled =
              Some
                (Answers
                   ({
                      answers =
                        `Assoc [ ("response", `Assoc [ ("limits", `List []) ]) ];
                    }
                     : answers)
                  : handled);
            sends =
              Some
                ({
                   channel = "gather:limits-result";
                   correlation_id = Some "c-1";
                   payload =
                     `Assoc [ ("response", `Assoc [ ("limits", `List []) ]) ];
                   scope = None;
                 }
                  : bus_frame);
          }
           : cases_item);
         ({
            why =
              "a request that carried no correlation id is handed to the \
               handler, and its answer carries none";
            operation = (Gather_limits_requested : operation_name);
            frame =
              ({
                 channel = "gather:limits-requested";
                 correlation_id = None;
                 payload = `Assoc [];
                 scope = None;
               }
                : bus_frame);
            handled =
              Some
                (Answers
                   ({
                      answers =
                        `Assoc [ ("response", `Assoc [ ("limits", `List []) ]) ];
                    }
                     : answers)
                  : handled);
            sends =
              Some
                ({
                   channel = "gather:limits-result";
                   correlation_id = None;
                   payload =
                     `Assoc [ ("response", `Assoc [ ("limits", `List []) ]) ];
                   scope = None;
                 }
                  : bus_frame);
          }
           : cases_item);
         ({
            why =
              "a CommandError the handler fails with is sent on the failure \
               channel as it is, its code kept";
            operation = (Gather_limits_requested : operation_name);
            frame =
              ({
                 channel = "gather:limits-requested";
                 correlation_id = Some "c-1";
                 payload = `Assoc [];
                 scope = None;
               }
                : bus_frame);
            handled =
              Some
                (Fails
                   ({
                      fails =
                        `Assoc
                          [
                            ("code", `String "peer-unavailable");
                            ("message", `String "the engine has not connected");
                            ("details", `String "inference");
                          ];
                    }
                     : fails)
                  : handled);
            sends =
              Some
                ({
                   channel = "gather:limits-failed";
                   correlation_id = Some "c-1";
                   payload =
                     `Assoc
                       [
                         ("code", `String "peer-unavailable");
                         ("message", `String "the engine has not connected");
                         ("details", `String "inference");
                       ];
                   scope = None;
                 }
                  : bus_frame);
          }
           : cases_item);
         ({
            why =
              "an error of the handler's language's own is sent on the failure \
               channel as a CommandError with its message";
            operation = (Gather_limits_requested : operation_name);
            frame =
              ({
                 channel = "gather:limits-requested";
                 correlation_id = Some "c-1";
                 payload = `Assoc [];
                 scope = None;
               }
                : bus_frame);
            handled =
              Some
                (Raises ({ raises = "the engine is unreachable" } : raises)
                  : handled);
            sends =
              Some
                ({
                   channel = "gather:limits-failed";
                   correlation_id = Some "c-1";
                   payload =
                     `Assoc [ ("message", `String "the engine is unreachable") ];
                   scope = None;
                 }
                  : bus_frame);
          }
           : cases_item);
         ({
            why =
              "a failure states again what its schema requires beyond \
               CommandError's, as the request states it";
            operation = (Browse_directory_requested : operation_name);
            frame =
              ({
                 channel = "browse:directory-requested";
                 correlation_id = Some "c-1";
                 payload =
                   `Assoc [ ("path", `String "docs"); ("sort", `String "name") ];
                 scope = None;
               }
                : bus_frame);
            handled =
              Some
                (Fails
                   ({
                      fails =
                        `Assoc
                          [
                            ("code", `String "not-found");
                            ("message", `String "no such directory");
                          ];
                    }
                     : fails)
                  : handled);
            sends =
              Some
                ({
                   channel = "browse:directory-failed";
                   correlation_id = Some "c-1";
                   payload =
                     `Assoc
                       [
                         ("code", `String "not-found");
                         ("message", `String "no such directory");
                         ("path", `String "docs");
                       ];
                   scope = None;
                 }
                  : bus_frame);
          }
           : cases_item);
         ({
            why =
              "an error of the handler's language's own states again what the \
               failure requires beyond CommandError's";
            operation = (Browse_directory_requested : operation_name);
            frame =
              ({
                 channel = "browse:directory-requested";
                 correlation_id = Some "c-1";
                 payload = `Assoc [ ("path", `String "docs") ];
                 scope = None;
               }
                : bus_frame);
            handled =
              Some
                (Raises
                   ({ raises = "the directory could not be read" } : raises)
                  : handled);
            sends =
              Some
                ({
                   channel = "browse:directory-failed";
                   correlation_id = Some "c-1";
                   payload =
                     `Assoc
                       [
                         ("message", `String "the directory could not be read");
                         ("path", `String "docs");
                       ];
                   scope = None;
                 }
                  : bus_frame);
          }
           : cases_item);
         ({
            why =
              "a refused request is answered on the failure channel with its \
               first fault, and is never handed to the handler";
            operation = (Browse_resource_requested : operation_name);
            frame =
              ({
                 channel = "browse:resource-requested";
                 correlation_id = Some "c-1";
                 payload = `Assoc [];
                 scope = None;
               }
                : bus_frame);
            handled = None;
            sends =
              Some
                ({
                   channel = "browse:resource-failed";
                   correlation_id = Some "c-1";
                   payload =
                     `Assoc
                       [
                         ( "message",
                           `String
                             "a frame on browse:resource-requested is not that \
                              channel's: it has no `payload.resourceId`" );
                       ];
                   scope = None;
                 }
                  : bus_frame);
          }
           : cases_item);
         ({
            why =
              "a refused request's failure states again what the failure \
               names, as the refused payload states it, and nothing else of it";
            operation = (Browse_directory_requested : operation_name);
            frame =
              ({
                 channel = "browse:directory-requested";
                 correlation_id = Some "c-1";
                 payload = `Assoc [ ("path", `String "docs"); ("sort", `Int 7) ];
                 scope = None;
               }
                : bus_frame);
            handled = None;
            sends =
              Some
                ({
                   channel = "browse:directory-failed";
                   correlation_id = Some "c-1";
                   payload =
                     `Assoc
                       [
                         ( "message",
                           `String
                             "a frame on browse:directory-requested is not \
                              that channel's: its `payload.sort` is malformed"
                         );
                         ("path", `String "docs");
                       ];
                   scope = None;
                 }
                  : bus_frame);
          }
           : cases_item);
         ({
            why =
              "a refused request that carried no correlation id is not answered";
            operation = (Browse_resource_requested : operation_name);
            frame =
              ({
                 channel = "browse:resource-requested";
                 correlation_id = None;
                 payload = `Assoc [];
                 scope = None;
               }
                : bus_frame);
            handled = None;
            sends = None;
          }
           : cases_item);
         ({
            why =
              "a refused request that states no member the failure names is \
               not answered";
            operation = (Browse_directory_requested : operation_name);
            frame =
              ({
                 channel = "browse:directory-requested";
                 correlation_id = Some "c-1";
                 payload = `Assoc [ ("sort", `String "name") ];
                 scope = None;
               }
                : bus_frame);
            handled = None;
            sends = None;
          }
           : cases_item);
         ({
            why =
              "a refused request whose member the failure names is not what \
               the failure allows is not answered";
            operation = (Browse_directory_requested : operation_name);
            frame =
              ({
                 channel = "browse:directory-requested";
                 correlation_id = Some "c-1";
                 payload = `Assoc [ ("path", `Int 7) ];
                 scope = None;
               }
                : bus_frame);
            handled = None;
            sends = None;
          }
           : cases_item);
       ];
   }
    : t)
