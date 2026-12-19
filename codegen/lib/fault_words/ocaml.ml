(* OCaml: ocaml/sdk/lib/fault_said.ml, which Refusals includes, and
   ocaml/sdk/test/fault_said_rows.ml, which surface_behavior.ml reads. *)

module O = Ocaml_syntax

let path = "ocaml/sdk/lib/fault_said.ml"
let rows_path = "ocaml/sdk/test/fault_said_rows.ml"
let banner = Banner.ocaml ~from_:Table.from_ __FILE__
let enum = "Enums.Frame_refusal_reason."
let reason s = Ocaml_sdk.Enums.constructor s
let member = O.field (O.ident "fault") Table.member

let file (t : Table.t) =
  let said (s : Table.said) =
    let of_member =
      O.call "String.concat"
        [
          O.string "";
          O.list (Table.pieces ~text:O.string ~hole:member s.of_member);
        ]
    in
    match s.of_value with
    | None -> of_member
    | Some text ->
        O.if_
          (O.call "String.equal" [ member; O.string "" ])
          (O.string text) of_member
  in
  O.implementation ~path ~banner
    [
      O.let_ ~about:Table.about
        ~type_:(O.arrow (O.type_ "Fault.t") (O.type_ "string"))
        "said"
        (O.fun_
           [ O.Pattern.var "fault" ]
           (O.match_
              (O.field (O.ident "fault") "reason")
              (List.map
                 (fun (s : Table.said) ->
                   O.case
                     (O.Pattern.construct (enum ^ reason s.reason))
                     (said s))
                 t.said)));
    ]

let rows_file (t : Table.t) =
  O.implementation ~path:rows_path ~banner
    [
      O.let_ ~about:Table.rows_about
        ~type_:
          (O.type_
             ~args:
               [ O.type_tuple [ O.type_ "Xynolog.Fault.t"; O.type_ "string" ] ]
             "list")
        "rows"
        (O.list
           (List.map
              (fun (r : Table.row) ->
                O.tuple
                  [
                    O.record
                      [
                        ("Xynolog.Fault.member", O.string r.row_member);
                        ( "reason",
                          O.construct ("Xynolog." ^ enum ^ reason r.row_reason)
                        );
                      ];
                    O.string r.row_said;
                  ])
              t.rows));
    ]
