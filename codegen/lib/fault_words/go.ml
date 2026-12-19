(* Go: go/api/faultsaid_gen.go, [Fault]'s String, and
   go/api/faultsaid_rows_gen_test.go, which faultsaid_test.go reads. *)

module G = Go_syntax

let path = "go/api/faultsaid_gen.go"
let rows_path = "go/api/faultsaid_rows_gen_test.go"

let header =
  G.verbatim
    ("Code generated from " ^ Table.from_
   ^ "; DO NOT EDIT.\n\nRegenerate: make generate (" ^ Banner.writer __FILE__
   ^ ")")

let reason s = "FrameRefusalReason" ^ Naming.variant s

let joined = function
  | first :: rest ->
      List.fold_left (fun sum e -> G.Binary (sum, G.Add, e)) first rest
  | [] -> G.Quoted ""

let returned (s : Table.said) =
  let of_member =
    G.Return
      [
        joined
          (Table.pieces
             ~text:(fun t -> G.Quoted t)
             ~hole:(G.Name "f.Member") s.of_member);
      ]
  in
  match s.of_value with
  | None -> [ of_member ]
  | Some text ->
      [
        G.If
          ( G.Binary (G.Name "f.Member", G.Eq, G.Quoted ""),
            [ G.Return [ G.Quoted text ] ] );
        of_member;
      ]

let file (t : Table.t) =
  let others, last = Table.last t in
  {
    Output.path;
    text =
      G.text
        {
          header;
          package = "api";
          imports = [];
          decls =
            [
              G.func
                ~doc:
                  (G.prose
                     ("String is what every SDK says of the fault, in the \
                       words of " ^ Table.from_ ^ "."))
                ~receiver:("f", G.Named "Fault")
                ~results:(G.Unnamed [ G.Named "string" ]) "String"
                (G.Block
                   [
                     G.Switch
                       {
                         tag = Some (G.Name "f.Reason");
                         cases =
                           List.map
                             (fun (s : Table.said) ->
                               ([ G.Name (reason s.reason) ], returned s))
                             others;
                         default = Some (returned last);
                       };
                   ]);
            ];
        };
  }

let rows_file (t : Table.t) =
  let field name type_ = { G.doc = []; names = [ name ]; type_; tag = None } in
  {
    Output.path = rows_path;
    text =
      G.text
        {
          header;
          package = "api_test";
          imports = [ [ "github.com/xynolog/sdk/go/api" ] ];
          decls =
            [
              G.Type
                {
                  doc =
                    G.prose
                      "faultSaid is a fault, and what the table says of it.";
                  name = "faultSaid";
                  params = [];
                  def =
                    Struct
                      {
                        fields =
                          [
                            field "fault" (G.Named "api.Fault");
                            field "said" (G.Named "string");
                          ];
                        spacing = Packed;
                      };
                };
              G.Var
                (G.spec
                   ~doc:
                     (G.prose
                        ("faultSaidRows is "
                        ^ String.uncapitalize_ascii Table.rows_about))
                   "faultSaidRows"
                   (G.lines ~of_:(G.Slice (G.Named "faultSaid"))
                      (List.map
                         (fun (r : Table.row) ->
                           G.item
                             (G.inline
                                [
                                  G.keyed "fault"
                                    (G.inline ~of_:(G.Named "api.Fault")
                                       [
                                         G.keyed "Member"
                                           (G.Quoted r.row_member);
                                         G.keyed "Reason"
                                           (G.Name ("api." ^ reason r.row_reason));
                                       ]);
                                  G.keyed "said" (G.Quoted r.row_said);
                                ]))
                         t.rows)));
            ];
        };
  }
