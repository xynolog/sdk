(* The launcher's control API as the Haskell SDK states it (Xynolog.Control,
   from protocol/specs/src/control/methods.json): a value per method and per
   notification, named for its name in camel case ([identity.users.list] is
   [identityUsersList]). A method is a [ControlMethod params result] and a
   notification a [ControlNotification params], whose type arguments are the
   types of Xynolog.Types its schemas are, and which states the [$id] of each
   schema it is read against; and the [$id] of the schema a failed request's
   error data is read against. *)

module H = Haskell_syntax
module C = Tables.Control_methods

(* The type a row names by its [$id], by its file's stem. *)
let component id = Filename.remove_extension (Filename.basename id)
let value_name name = String.uncapitalize_ascii (Text.pascal name)

(* Who sends a notification, as Xynolog.Types's constructor of
   ControlSender. *)
let sender from = "ControlSender" ^ Naming.variant (C.control_sender_value from)
let text = H.T_name "Text"
let error_data_schema = "controlErrorDataSchema"

let module_ ~banner (t : C.t) =
  let names =
    error_data_schema
    :: List.map (fun (m : C.methods_item) -> value_name m.name) t.methods
    @ List.map
        (fun (n : C.notifications_item) -> value_name n.name)
        t.notifications
  in
  match
    List.find_opt
      (fun n -> List.length (List.filter (String.equal n) names) > 1)
      names
  with
  | Some n -> Error (Printf.sprintf "two of its names are both %s in Haskell" n)
  | None ->
      let carried =
        List.sort_uniq String.compare
          (List.concat_map
             (fun (m : C.methods_item) ->
               [ component m.params; component m.result ])
             t.methods
          @ List.map
              (fun (n : C.notifications_item) -> component n.params)
              t.notifications)
      in
      let method_ (m : C.methods_item) =
        H.value ~about:[ m.docs ] (value_name m.name)
          (H.T_apply
             ( "ControlMethod",
               [ H.T_name (component m.params); H.T_name (component m.result) ]
             ))
          (H.Construct
             ( "ControlMethod",
               [
                 ("controlMethodName", H.Str m.name);
                 ( "controlMethodExclusive",
                   H.Name (if m.exclusive then "True" else "False") );
                 ( "controlMethodSends",
                   H.List (List.map (fun s -> H.Str s) m.sends) );
                 ("controlMethodParamsSchema", H.Str m.params);
                 ("controlMethodResultSchema", H.Str m.result);
               ] ))
      and notification (n : C.notifications_item) =
        H.value ~about:[ n.docs ] (value_name n.name)
          (H.T_apply ("ControlNotification", [ H.T_name (component n.params) ]))
          (H.Construct
             ( "ControlNotification",
               [
                 ("controlNotificationName", H.Str n.name);
                 ("controlNotificationFrom", H.Name (sender n.from));
                 ("controlNotificationParamsSchema", H.Str n.params);
               ] ))
      in
      Ok
        {
          H.banner;
          extensions = [ "OverloadedStrings" ];
          name = "Xynolog.Control";
          imports =
            [
              H.import "Data.Text" ~items:[ Plain "Text" ];
              H.import "Xynolog.Types"
                ~items:
                  (H.All "ControlSender"
                  :: List.map (fun name -> H.Plain name) carried);
            ];
          body =
            [
              H.record
                ~about:
                  [
                    "A method of the control API: a request whose params are \
                     its type variable params, answered with its type variable \
                     result. Its params schema is the $id of the schema a \
                     request's params are read against, a key of \
                     Xynolog.SchemaTexts.controlSchemas, and its result schema \
                     the $id of the schema its result is read against.";
                  ]
                ~params:[ "params"; "result" ] ~deriving:[ "Eq"; "Show" ]
                ~constructor:"ControlMethod" "ControlMethod"
                [
                  ("controlMethodName", text);
                  ("controlMethodExclusive", H.T_name "Bool");
                  ("controlMethodSends", H.T_list text);
                  ("controlMethodParamsSchema", text);
                  ("controlMethodResultSchema", text);
                ];
              H.record
                ~about:
                  [
                    "A notification of the control API, whose params are its \
                     type variable params. Its params schema is the $id of the \
                     schema its params are read against, a key of \
                     Xynolog.SchemaTexts.controlSchemas.";
                  ]
                ~params:[ "params" ] ~deriving:[ "Eq"; "Show" ]
                ~constructor:"ControlNotification" "ControlNotification"
                [
                  ("controlNotificationName", text);
                  ("controlNotificationFrom", H.T_name "ControlSender");
                  ("controlNotificationParamsSchema", text);
                ];
              H.value
                ~about:
                  [
                    "The $id of the schema a failed request's error data is \
                     read against.";
                  ]
                error_data_schema text (H.Str t.error_data);
            ]
            @ List.map method_ t.methods
            @ List.map notification t.notifications;
        }
