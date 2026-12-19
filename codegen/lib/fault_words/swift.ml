(* Swift: swift/sdk/Sources/Xynolog/Generated/FaultSaid.swift, [Fault.said],
   and swift/sdk/Tests/XynologTests/Generated/FaultSaidRows.swift, which
   FaultSaidTests.swift reads. *)

module S = Swift_syntax

let path = "swift/sdk/Sources/Xynolog/Generated/FaultSaid.swift"
let rows_path = "swift/sdk/Tests/XynologTests/Generated/FaultSaidRows.swift"
let banner = Banner.lines ~from_:Table.from_ __FILE__
let reason s = S.Implicit_member (Swift_sdk.Models.enum_case s)
let member = S.Name Table.member

let returned (s : Table.said) =
  let of_member =
    S.Call
      ( S.Member
          ( S.Array
              ( S.Inline,
                Table.pieces
                  ~text:(fun t -> S.String t)
                  ~hole:member s.of_member ),
            "joined" ),
        [] )
  in
  S.Return
    (Some
       (match s.of_value with
       | None -> of_member
       | Some text ->
           S.Ternary (S.Member (member, "isEmpty"), S.String text, of_member)))

let file (t : Table.t) =
  {
    Output.path;
    text =
      S.print
        {
          banner;
          imports = [ { S.module_ = "Foundation"; testable = false } ];
          decls =
            [
              ( S.Blank,
                {
                  S.doc = [];
                  modifiers = [];
                  body =
                    S.Extension
                      {
                        name = "Fault";
                        inherits = [];
                        where_ = [];
                        layout = S.Lines;
                        members =
                          [
                            {
                              S.doc =
                                Text.wrapped ~lead:"  /// " ~width:100
                                  Table.about;
                              modifiers = [ "public" ];
                              body =
                                S.Computed
                                  {
                                    name = "said";
                                    type_ = S.Named "String";
                                    body =
                                      {
                                        layout = S.Lines;
                                        stmts =
                                          [
                                            S.Switch
                                              {
                                                subject = S.Name "reason";
                                                layout = S.Lines;
                                                cases =
                                                  List.map
                                                    (fun (s : Table.said) ->
                                                      {
                                                        S.patterns =
                                                          [ reason s.reason ];
                                                        body = [ returned s ];
                                                      })
                                                    t.said;
                                              };
                                          ];
                                      };
                                  };
                            };
                          ];
                      };
                } );
            ];
        };
  }

let rows_file (t : Table.t) =
  let arg label value = { S.label; value } in
  {
    Output.path = rows_path;
    text =
      S.print
        {
          banner;
          imports = [ { S.module_ = "Xynolog"; testable = false } ];
          decls =
            [
              ( S.Blank,
                {
                  S.doc = Text.wrapped ~lead:"/// " ~width:100 Table.rows_about;
                  modifiers = [];
                  body =
                    S.Property
                      {
                        var = false;
                        name = "faultSaidRows";
                        type_ =
                          Some
                            (S.Array_of
                               (S.Tuple_of [ S.Named "Fault"; S.Named "String" ]));
                        value =
                          Some
                            (S.Array
                               ( S.Lines,
                                 List.map
                                   (fun (r : Table.row) ->
                                     S.Tuple
                                       [
                                         S.Call
                                           ( S.Name "Fault",
                                             [
                                               arg (Some "member")
                                                 (S.String r.row_member);
                                               arg (Some "reason")
                                                 (reason r.row_reason);
                                             ] );
                                         S.String r.row_said;
                                       ])
                                   t.rows ));
                      };
                } );
            ];
        };
  }
