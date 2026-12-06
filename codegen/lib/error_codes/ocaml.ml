(* Every vocabulary of codes errors/codes.json states, as the OCaml SDK says
   it (ocaml/sdk/lib/error_codes.ml): a module per vocabulary, named by its
   member of the table ([signIn] is [Sign_in]); in it [t], a constructor per
   code named by the code's last segment ([bus.not-found] is
   [Bus_request.Not_found]), with [code], the code each is, and [of_code], the
   constructor a code is, if any. A code of several vocabularies, which a
   schema of Protocol names, is a module named after the schema
   ([RequestFailureCode] is [Request_failure_code]): its [t] a closed
   polymorphic variant with a tag per vocabulary, named as its module and
   carrying that vocabulary's [t], so one of fewer vocabularies is one of it
   by coercion; and [code] and [of_code], as a vocabulary's. Beside them,
   each vocabulary's codes by the name a schema's x-xynolog-codes names it by
   ([Table.codes_by_member]). Its test
   (ocaml/sdk/test/error_codes_cases.ml) holds each value to the code
   Protocol states for it. *)

(* The module of the vocabulary [member] names, as a schema's
   [x-xynolog-codes] names it. *)
let module_of member = String.capitalize_ascii (Text.snake member)
let module_name (v : Table.vocabulary) = module_of v.member

(* The constructor of [code] in its vocabulary's [t]. *)
let constructor code =
  let last = List.hd (List.rev (String.split_on_char '.' code)) in
  String.capitalize_ascii (String.map (function '-' -> '_' | c -> c) last)

let is_constructor name =
  name <> ""
  && (match name.[0] with 'A' .. 'Z' -> true | _ -> false)
  && String.for_all
       (function 'a' .. 'z' | '0' .. '9' | '_' -> true | _ -> false)
       (String.sub name 1 (String.length name - 1))

(* Each of a module's values is the code Protocol states, and the code reads
   as it; a text that is no code reads as none; with [rest] after. Each value
   is written as [value] writes it. *)
let test (module_, values) rest =
  Ocaml_syntax.let_module "Model"
    ("Xynolog.Error_codes." ^ module_)
    (Ocaml_syntax.sequence
       (List.concat_map
          (fun (value, code) ->
            [
              Ocaml_syntax.apply
                (Ocaml_syntax.ident "Alcotest.check")
                [
                  Ocaml_syntax.ident "Alcotest.string";
                  Ocaml_syntax.string (module_ ^ " code");
                  Ocaml_syntax.string code;
                  Ocaml_syntax.apply (Ocaml_syntax.ident "Model.code") [ value ];
                ];
              Ocaml_syntax.apply
                (Ocaml_syntax.ident "Alcotest.check")
                [
                  Ocaml_syntax.ident "Alcotest.bool";
                  Ocaml_syntax.string (module_ ^ " of_code");
                  Ocaml_syntax.construct "true";
                  Ocaml_syntax.infix "="
                    (Ocaml_syntax.apply
                       (Ocaml_syntax.ident "Model.of_code")
                       [ Ocaml_syntax.string code ])
                    (Ocaml_syntax.some value);
                ];
            ])
          values
       @ [
           Ocaml_syntax.apply
             (Ocaml_syntax.ident "Alcotest.check")
             [
               Ocaml_syntax.ident "Alcotest.bool";
               Ocaml_syntax.string (module_ ^ " of_code of no code");
               Ocaml_syntax.construct "true";
               Ocaml_syntax.infix "="
                 (Ocaml_syntax.apply
                    (Ocaml_syntax.ident "Model.of_code")
                    [ Ocaml_syntax.string "" ])
                 (Ocaml_syntax.construct "None");
             ];
           rest;
         ]))

(* A code of several vocabularies: its schema's name, and the members of
   errors/codes.json its codes are of, in order. *)
type several = { name : string; vocabularies : string list }

(* Each schema [typing] names that states a code of several vocabularies. *)
let several_of (typing : Typing.t) =
  List.filter_map
    (fun name ->
      Option.map
        (fun vocabularies -> { name; vocabularies })
        (Typing.several_vocabularies (typing.find name).form))
    typing.names

(* [several]'s module: [t], a tag per vocabulary carrying its [t]; [code];
   and [of_code], which asks each vocabulary in turn (they share no code:
   Protocol's compiler refuses vocabularies that do). *)
let several_module { name; vocabularies } =
  let module O = Ocaml_syntax in
  let tags = List.map module_of vocabularies in
  let row =
    Ast_helper.Typ.variant
      (List.map
         (fun tag ->
           Ast_helper.Rf.tag (Location.mknoloc tag) false
             [ O.type_ (tag ^ ".t") ])
         tags)
      Asttypes.Closed None
  in
  let rec reading = function
    | [] -> O.none
    | tag :: rest ->
        O.match_
          (O.call (tag ^ ".of_code") [ O.ident "text" ])
          [
            O.case
              (O.Pattern.construct "Some" ~arg:(O.Pattern.var "code"))
              (O.some (O.variant tag ~arg:(O.ident "code")));
            O.case (O.Pattern.construct "None") (reading rest);
          ]
  in
  O.module_ (module_of name)
    [
      O.type_item (O.type_declaration "t" O.Abstract ~manifest:row);
      O.let_
        ~type_:(O.arrow (O.type_ "t") (O.type_ "string"))
        "code"
        (O.function_
           (List.map
              (fun tag ->
                O.case
                  (O.Pattern.variant tag ~arg:(O.Pattern.var "code"))
                  (O.call (tag ^ ".code") [ O.ident "code" ]))
              tags));
      O.let_
        ~type_:
          (O.arrow (O.type_ "string") (O.type_ "option" ~args:[ O.type_ "t" ]))
        "of_code"
        (O.fun_ [ O.Pattern.var "text" ] (reading tags));
    ]

(* The JSON-RPC codes the control API answers with, a value each of
   [Control_rpc] named by its name, and the one each control code is answered
   under ([control_rpc]), with whether it is retryable ([control_retryable]). *)
let control_answers (t : Table.t) =
  let module O = Ocaml_syntax in
  let rpc_value r = Text.snake (Table.rpc_pascal r) in
  let control = module_name t.control in
  let answering name value =
    O.let_ name
      (O.function_
         (List.map
            (fun (a : Table.answered) ->
              O.case
                (O.Pattern.construct
                   (control ^ "." ^ constructor a.control_code.code))
                (value a))
            t.answered))
  in
  [
    O.module_ "Control_rpc"
      (List.map
         (fun (r : Tables.Control_rpc_codes.codes_item) ->
           O.let_ (rpc_value r) (O.int r.number))
         t.rpc_codes);
    answering "control_rpc" (fun a ->
        O.ident ("Control_rpc." ^ rpc_value a.rpc));
    answering "control_retryable" (fun a ->
        O.construct (string_of_bool a.retryable));
  ]

(* The OCaml SDK's error codes of [t], and the codes of several of its
   vocabularies [several] states. *)
let written ~several (t : Table.t) =
  let refusals = ref [] in
  let refuse message =
    refusals := { Decode.file = Table.file; pointer = ""; message } :: !refusals
  in
  let vocabularies =
    List.map
      (fun (v : Table.vocabulary) ->
        let module_ = module_name v and named = Hashtbl.create 16 in
        let values =
          List.map
            (fun (c : Table.code) ->
              let n = constructor c.code in
              if not (is_constructor n) then
                refuse (Printf.sprintf "%s names no OCaml constructor" c.code);
              if Hashtbl.mem named n then
                refuse
                  (Printf.sprintf "two of %s's constructors are both named %s"
                     module_ n);
              Hashtbl.replace named n ();
              (n, c.code))
            v.codes
        in
        (module_, values))
      (Table.vocabularies t)
  in
  List.iter
    (fun { name; vocabularies = members } ->
      List.iter
        (fun member ->
          if not (List.mem_assoc (module_of member) vocabularies) then
            refuse
              (Printf.sprintf
                 "%s is a code of %s, which errors/codes.json states no \
                  vocabulary of"
                 name member))
        members;
      if List.mem_assoc (module_of name) vocabularies then
        refuse
          (Printf.sprintf "%s would be named as the vocabulary %s is" name
             (module_of name)))
    several;
  let modules =
    List.map
      (fun (module_, values) ->
        Ocaml_syntax.module_ module_
          [
            Ocaml_syntax.type_item
              (Ocaml_syntax.type_declaration "t"
                 (Variant
                    (List.map (fun (n, _) -> Ocaml_syntax.constructor n) values)));
            Ocaml_syntax.let_ "code"
              (Ocaml_syntax.function_
                 (List.map
                    (fun (n, code) ->
                      Ocaml_syntax.case
                        (Ocaml_syntax.Pattern.construct n)
                        (Ocaml_syntax.string code))
                    values));
            Ocaml_syntax.let_ "of_code"
              (Ocaml_syntax.function_
                 (List.map
                    (fun (n, code) ->
                      Ocaml_syntax.case
                        (Ocaml_syntax.Pattern.string code)
                        (Ocaml_syntax.some (Ocaml_syntax.construct n)))
                    values
                 @ [
                     Ocaml_syntax.case Ocaml_syntax.Pattern.any
                       (Ocaml_syntax.construct "None");
                   ]));
          ])
      vocabularies
  in
  let banner =
    Banner.ocaml ~from_:("protocol/specs/src/" ^ Table.file) __FILE__
  in
  match List.rev !refusals with
  | [] ->
      Ok
        [
          Ocaml_syntax.implementation ~path:"ocaml/sdk/lib/error_codes.ml"
            ~banner
            (modules
            @ List.map several_module several
            @ [
                (* Each gateway refusal of a limit that is a transport code
                   too: its status, its LimitRefusal code, and the transport
                   code it is. *)
                Ocaml_syntax.let_ "limit_refusal_transport_codes"
                  (Ocaml_syntax.list
                     (List.map
                        (fun (status, limit, (c : Table.code)) ->
                          Ocaml_syntax.tuple
                            [
                              Ocaml_syntax.int status;
                              Ocaml_syntax.string limit;
                              Ocaml_syntax.construct
                                (module_name t.transport ^ "."
                               ^ constructor c.code);
                            ])
                        t.limit_refusals));
              ]
            @ control_answers t
            @ [
                (* Each vocabulary's codes, by the name x-xynolog-codes names
                   it by (Table.codes_by_member). *)
                Ocaml_syntax.let_ "code_vocabularies"
                  ~type_:
                    (Ocaml_syntax.type_ "list"
                       ~args:
                         [
                           Ocaml_syntax.type_tuple
                             [
                               Ocaml_syntax.type_ "string";
                               Ocaml_syntax.type_ "list"
                                 ~args:[ Ocaml_syntax.type_ "string" ];
                             ];
                         ])
                  (Ocaml_syntax.list
                     (List.map
                        (fun (member, codes) ->
                          Ocaml_syntax.tuple
                            [
                              Ocaml_syntax.string member;
                              Ocaml_syntax.list
                                (List.map Ocaml_syntax.string codes);
                            ])
                        (Table.codes_by_member t)));
              ]);
          Ocaml_syntax.implementation
            ~path:"ocaml/sdk/test/error_codes_cases.ml" ~banner
            [
              Ocaml_syntax.let_unit
                (List.fold_right test
                   (List.map
                      (fun (module_, values) ->
                        ( module_,
                          List.map
                            (fun (n, code) ->
                              (Ocaml_syntax.construct ("Model." ^ n), code))
                            values ))
                      vocabularies
                   @ List.map
                       (fun { name; vocabularies = members } ->
                         ( module_of name,
                           List.concat_map
                             (fun member ->
                               let tag = module_of member in
                               List.map
                                 (fun (n, code) ->
                                   ( Ocaml_syntax.variant tag
                                       ~arg:
                                         (Ocaml_syntax.construct
                                            ("Xynolog.Error_codes." ^ tag ^ "."
                                           ^ n)),
                                     code ))
                                 (List.assoc tag vocabularies))
                             members ))
                       several)
                   Ocaml_syntax.unit);
            ];
        ]
  | errors -> Error errors

(* The OCaml SDK's error codes, and the codes of several vocabularies the
   schemas of [spec] state. *)
let files (spec : Spec.t) (t : Table.t) =
  match Typing.of_spec spec ~tables:(Roots.service_tables spec) with
  | typing -> written ~several:(several_of typing) t
  | exception Definitions.Refused message ->
      Error [ { Decode.file = "protocol/specs/src"; pointer = ""; message } ]
