(* Kotlin: xynolog.bus, in FaultSaid.kt, [Fault.said], and
   kotlin/sdk/src/test/kotlin/xynolog/bus/FaultSaidRows.kt, which
   FaultSaidTest.kt reads. *)

module K = Kotlin_syntax

let package = "xynolog.bus"
let rows_path = "kotlin/sdk/src/test/kotlin/xynolog/bus/FaultSaidRows.kt"

let reason s =
  K.Member (K.Name "FrameRefusalReason", Kotlin_sdk.Names.variant_of s)

let imports =
  List.map
    (fun name -> Kotlin_sdk.Types.types_package ^ "." ^ name)
    [ "Fault"; "FrameRefusalReason" ]

let said (s : Table.said) =
  let of_member =
    match
      Table.pieces
        ~text:(fun t -> K.Str t)
        ~hole:(K.Name Table.member) s.of_member
    with
    | first :: rest ->
        List.fold_left (fun sum e -> K.Binary (sum, K.Plus, e)) first rest
    | [] -> K.Str ""
  in
  match s.of_value with
  | None -> of_member
  | Some text ->
      K.If
        ( K.call (K.Member (K.Name Table.member, "isEmpty")) [],
          K.Str text,
          of_member )

let file (t : Table.t) =
  Kotlin_sdk.table ~from_:Table.file __FILE__ ~package ~name:"FaultSaid"
    ~imports
    [
      K.function_ ~about:(K.Doc Table.about) ~visibility:K.Internal
        ~receiver:(K.Type "Fault") ~returns:(K.Type "String") "said"
        (K.Same_line
           (K.When
              {
                subject = Some (K.Name "reason");
                branches =
                  List.map
                    (fun (s : Table.said) ->
                      {
                        K.conditions = [ K.Equal (reason s.reason) ];
                        result = said s;
                      })
                    t.said;
              }));
    ]

let rows_file (t : Table.t) =
  {
    Output.path = rows_path;
    text =
      K.text
        {
          banner = Banner.lines ~from_:Table.from_ __FILE__;
          file_annotations = [];
          package;
          imports;
          decls =
            [
              K.property ~about:(K.Doc Table.rows_about) ~visibility:K.Internal
                ~type_:
                  (K.Generic
                     ( "List",
                       [
                         K.Generic ("Pair", [ K.Type "Fault"; K.Type "String" ]);
                       ] ))
                ~value:
                  (K.Same_line
                     (K.call ~layout:K.Lines (K.Name "listOf")
                        (List.map
                           (fun (r : Table.row) ->
                             K.Binary
                               ( K.call (K.Name "Fault")
                                   [ K.Str r.row_member; reason r.row_reason ],
                                 K.To,
                                 K.Str r.row_said ))
                           t.rows)))
                "FAULT_SAID_ROWS";
            ];
        };
  }
