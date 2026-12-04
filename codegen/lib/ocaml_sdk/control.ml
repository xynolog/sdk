(* The launcher's control API as the OCaml SDK states it
   (ocaml/sdk/lib/control.ml, from protocol/specs/src/control/methods.json):
   a value per method and per
   notification, named for its name in snake case ([identity.users.list] is
   [identity_users_list], [notifications/userAction] is
   [notifications_user_action]), a [Method.t] or a [Notification.t] that
   holds the descriptors in [Models] of what it carries, so a method's params
   and result, and a notification's params, are typed by their schemas, and
   the [$id] of each schema it is read against; and [error_data_schema], the
   [$id] of the schema a failed request's error data is read against. *)

module C = Tables.Control_methods
module O = Ocaml_syntax

let table = "control/methods.json"
let refuse message = Error [ { Decode.file = table; pointer = ""; message } ]

(* The schema a row names by its [$id], by its file's stem. *)
let component id = Filename.remove_extension (Filename.basename id)
let descriptor id = O.ident ("Models." ^ Text.snake (component id))
let kind id = O.tags [ component id ]

let value_name name =
  String.map
    (function ('a' .. 'z' | '0' .. '9' | '_') as c -> c | _ -> '_')
    (Text.snake name)

(* Who sends a notification, as the enum of ControlSender. *)
let sender_enum = "Enums." ^ Enums.module_name "ControlSender"

let sender from =
  sender_enum ^ "." ^ Enums.constructor (C.control_sender_value from)

(* A field of a row, with [about] as its doc attribute. *)
let field ?about name type_ =
  Ast_helper.Type.field
    ~attrs:(Option.to_list (Option.map O.doc about))
    (O.named name) type_

let record name params fields =
  O.module_ name
    [
      O.type_item
        (Ast_helper.Type.mk (O.named "t")
           ~params:
             (List.map
                (fun p ->
                  (O.type_var p, (Asttypes.NoVariance, Asttypes.NoInjectivity)))
                params)
           ~kind:(Parsetree.Ptype_record fields));
    ]

let params_schema =
  field "params_schema" (O.type_ "string")
    ~about:
      "The $id of the schema its params are read against: a key of \
       Schema_texts.control_schemas."

let types =
  [
    record "Method" [ "params"; "result" ]
      [
        field "name" (O.type_ "string");
        field "exclusive" (O.type_ "bool");
        field "sends" (O.type_ "list" ~args:[ O.type_ "string" ]);
        field "params"
          (O.type_ "Models.descriptor" ~args:[ O.type_var "params" ]);
        field "result"
          (O.type_ "Models.descriptor" ~args:[ O.type_var "result" ]);
        params_schema;
        field "result_schema" (O.type_ "string")
          ~about:"The $id of the schema its result is read against.";
      ];
    record "Notification" [ "params" ]
      [
        field "name" (O.type_ "string");
        field "from" (O.type_ (sender_enum ^ ".t"));
        field "params"
          (O.type_ "Models.descriptor" ~args:[ O.type_var "params" ]);
        params_schema;
      ];
  ]

let method_ (m : C.methods_item) =
  O.let_ (value_name m.name)
    ~type_:(O.type_ "Method.t" ~args:[ kind m.params; kind m.result ])
    (O.record
       [
         ("Method.name", O.string m.name);
         ("exclusive", O.bool m.exclusive);
         ("sends", O.list (List.map O.string m.sends));
         ("params", descriptor m.params);
         ("result", descriptor m.result);
         ("params_schema", O.string m.params);
         ("result_schema", O.string m.result);
       ])

let notification (n : C.notifications_item) =
  O.let_ (value_name n.name)
    ~type_:(O.type_ "Notification.t" ~args:[ kind n.params ])
    (O.record
       [
         ("Notification.name", O.string n.name);
         ("from", O.construct (sender n.from));
         ("params", descriptor n.params);
         ("params_schema", O.string n.params);
       ])

let error_data_schema = "error_data_schema"

let file (spec : Spec.t) =
  let t : C.t = spec.tables.control_methods in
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
  | Some n -> refuse (Printf.sprintf "two of its names are both %s in OCaml" n)
  | None ->
      Ok
        (O.implementation ~path:"ocaml/sdk/lib/control.ml"
           ~banner:
             (Banner.ocaml ~from_:("protocol/specs/src/" ^ table) __FILE__)
           (types @ List.map method_ t.methods
           @ List.map notification t.notifications
           @ [
               O.let_ error_data_schema (O.string t.error_data)
                 ~about:
                   "The $id of the schema a failed request's error data is \
                    read against.";
             ]))
