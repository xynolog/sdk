(* C#: csharp/sdk/src/Xynolog/Generated/FaultSaid.g.cs, [Said] of the
   Required that Serialization/Required.cs writes the rest of, and
   csharp/sdk/tests/Xynolog.Tests/Generated/FaultSaidRows.g.cs, which
   RequiredTests.cs reads. *)

module C = Csharp_syntax

let path = "csharp/sdk/src/Xynolog/Generated/FaultSaid.g.cs"
let rows_path = "csharp/sdk/tests/Xynolog.Tests/Generated/FaultSaidRows.g.cs"
let header = Banner.lines ~from_:Table.from_ __FILE__
let reason s = C.Name ("FrameRefusalReason." ^ Csharp_sdk.Models.enum_constant s)
let member = C.Name "fault.Member"

let returned (s : Table.said) =
  let of_member =
    C.Return
      (C.Call
         ( C.Name "global::System.String.Concat",
           [],
           List.map
             (fun e -> C.Arg e)
             (Table.pieces ~text:(fun t -> C.Str t) ~hole:member s.of_member) ))
  in
  match s.of_value with
  | None -> [ of_member ]
  | Some text ->
      [
        C.If
          ( C.Binary (C.Member (member, "Length"), C.Eq, C.Int 0),
            [ C.Return (C.Str text) ] );
        of_member;
      ]

let file (t : Table.t) =
  let others, last = Table.last t in
  {
    Output.path;
    text =
      C.text
        {
          header;
          nullable = false;
          usings = [ "Xynolog.Types" ];
          namespace = "Xynolog.Serialization";
          decls =
            [
              C.Type
                {
                  attributes = [];
                  modifiers = [ Internal; Static; Partial ];
                  kind = Class;
                  name = "Required";
                  generics = [];
                  params = None;
                  base = None;
                  body =
                    Some
                      ( Spaced,
                        [
                          C.Documented
                            ( Table.about,
                              C.Method
                                {
                                  modifiers = [ Internal; Static ];
                                  returns = T "string";
                                  name = "Said";
                                  params =
                                    [
                                      {
                                        by = `This;
                                        type_ = T "Fault";
                                        name = "fault";
                                      };
                                    ];
                                  body =
                                    Block
                                      (List.map
                                         (fun (s : Table.said) ->
                                           C.If
                                             ( C.Binary
                                                 ( C.Name "fault.Reason",
                                                   C.Eq,
                                                   reason s.reason ),
                                               returned s ))
                                         others
                                      @ returned last);
                                } );
                        ] );
                };
            ];
        };
  }

let rows_file (t : Table.t) =
  let param type_ name = { C.by = `Value; type_ = C.T type_; name } in
  {
    Output.path = rows_path;
    text =
      C.text
        {
          header;
          nullable = false;
          usings =
            [
              "System.Collections.Generic";
              "Xynolog.Serialization";
              "Xynolog.Types";
            ];
          namespace = "Xynolog.Tests";
          decls =
            [
              C.Type
                {
                  attributes = [];
                  modifiers = [ Internal; Static ];
                  kind = Class;
                  name = "FaultSaidRows";
                  generics = [];
                  params = None;
                  base = None;
                  body =
                    Some
                      ( Spaced,
                        [
                          C.Documented
                            ( Table.rows_about,
                              C.Property
                                {
                                  attributes = [];
                                  modifiers = [ Internal; Static ];
                                  type_ =
                                    C.Generic
                                      ("IReadOnlyList", [ C.T "FaultSaidRow" ]);
                                  name = "Rows";
                                  accessors = [ Get ];
                                  value =
                                    Some
                                      (C.Collection
                                         (List.map
                                            (fun (r : Table.row) ->
                                              C.New
                                                {
                                                  type_ = None;
                                                  args =
                                                    Some
                                                      [
                                                        C.Arg
                                                          (C.Call
                                                             ( C.Name
                                                                 "Required.At",
                                                               [],
                                                               [
                                                                 C.Arg
                                                                   (C.Str
                                                                      r
                                                                        .row_member);
                                                                 C.Arg
                                                                   (reason
                                                                      r
                                                                        .row_reason);
                                                               ] ));
                                                        C.Arg (C.Str r.row_said);
                                                      ];
                                                  init = None;
                                                })
                                            t.rows));
                                } );
                        ] );
                };
              C.Type
                {
                  attributes = [];
                  modifiers = [ Internal; Sealed ];
                  kind = Record;
                  name = "FaultSaidRow";
                  generics = [];
                  params = Some [ param "Fault" "Fault"; param "string" "Said" ];
                  base = None;
                  body = None;
                };
            ];
        };
  }
