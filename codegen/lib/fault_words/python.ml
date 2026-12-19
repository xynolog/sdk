(* Python: python/sdk/src/xynolog/_fault_said.py, whose [said]
   xynolog.required has among its own, and
   python/sdk/tests/fault_said_rows.py, which test_required.py reads. *)

module P = Python_syntax

let path = "python/sdk/src/xynolog/_fault_said.py"
let rows_path = "python/sdk/tests/fault_said_rows.py"
let header = Banner.python_lines ~from_:Table.from_ __FILE__
let member = P.Name ("fault." ^ Table.member)

let joined = function
  | first :: rest ->
      List.fold_left (fun sum e -> P.Binary (sum, P.Add, e)) first rest
  | [] -> P.Str ""

let returned (s : Table.said) =
  let of_member =
    P.Return
      (joined (Table.pieces ~text:(fun t -> P.Str t) ~hole:member s.of_member))
  in
  match s.of_value with
  | None -> [ of_member ]
  | Some text -> [ P.If (member, [ of_member ]); P.Return (P.Str text) ]

let file (t : Table.t) =
  {
    Output.path;
    text =
      P.text
        {
          header;
          doc = As_is "What every SDK says of a fault.";
          imports = [ [ P.From ("xynolog.types", [ "Fault" ]) ] ];
          body =
            [
              P.assign "__all__"
                ~value:(P.List (P.items [ P.item (P.Str "said") ]));
              P.Def
                {
                  is_async = false;
                  name = "said";
                  self = false;
                  params =
                    [
                      {
                        P.param = "fault";
                        type_ = P.Name "Fault";
                        default = None;
                      };
                    ];
                  keyword_only = [];
                  returns = P.Name "str";
                  doc = Some (Wrapped Table.about);
                  body =
                    [
                      P.Match
                        ( P.Name "fault.reason",
                          List.map
                            (fun (s : Table.said) ->
                              (P.Str s.reason, returned s))
                            t.said );
                    ];
                };
            ];
        };
  }

let rows_file (t : Table.t) =
  let tuple items = P.tuple (List.map P.item items) in
  {
    Output.path = rows_path;
    text =
      P.text
        {
          header;
          doc = Wrapped (Table.rows_about ^ " A test holds what is said to it.");
          imports =
            [
              [ P.From ("typing", [ "Final" ]) ];
              [ P.From ("xynolog.types", [ "Fault" ]) ];
            ];
          body =
            [
              P.assign "__all__"
                ~value:(P.List (P.items [ P.item (P.Str "FAULT_SAID_ROWS") ]));
              P.assign "FAULT_SAID_ROWS" ~annotation:(P.Name "Final")
                ~value:
                  (P.tuple ~magic:true
                     (List.map
                        (fun (r : Table.row) ->
                          P.item
                            (tuple
                               [
                                 P.call "Fault"
                                   [
                                     P.keyword "member" (P.Str r.row_member);
                                     P.keyword "reason" (P.Str r.row_reason);
                                   ];
                                 P.Str r.row_said;
                               ]))
                        t.rows));
            ];
        };
  }
