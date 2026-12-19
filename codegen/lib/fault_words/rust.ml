(* Rust: rust/sdk/src/generated/fault_said.rs, [Fault]'s Display, which
   required.rs includes ([fmt] in scope), and
   rust/sdk/tests/generated/fault_said_rows.rs, which tests/fault_said.rs
   takes as its module [rows]. *)

module R = Rust_syntax

let path = "rust/sdk/src/generated/fault_said.rs"
let rows_path = "rust/sdk/tests/generated/fault_said_rows.rs"
let header = Banner.lines ~from_:Table.from_ __FILE__
let reason s = R.Path [ "FrameRefusalReason"; Naming.variant s ]
let member = R.Field (R.p "self", Table.member)

let written (s : Table.said) =
  let format =
    String.concat "" (Table.pieces ~text:(fun t -> t) ~hole:"{}" s.of_member)
  in
  let of_member = R.Macro ("write", [ R.p "f"; R.Str format; member ]) in
  match s.of_value with
  | None -> of_member
  | Some text ->
      R.If
        ( R.Method (member, "is_empty", []),
          [ R.Tail (R.Method (R.p "f", "write_str", [ R.Str text ])) ],
          [ R.Tail of_member ] )

let file (t : Table.t) =
  {
    Output.path;
    text =
      R.text ~header
        [
          R.Line_comment Table.about;
          R.Impl
            {
              generics = [];
              trait_ = Some (R.named "fmt::Display");
              for_ = R.named "Fault";
              items =
                [
                  R.I_fn
                    (R.fn_ "fmt"
                       ~params:
                         [
                           R.Self_ref;
                           R.Param
                             ( "f",
                               R.Mut_ref
                                 (R.named "fmt::Formatter"
                                    ~args:[ R.Lifetime "'_" ]) );
                         ]
                       ~ret:(R.named "fmt::Result")
                       [
                         R.Tail
                           (R.Match
                              ( R.Field (R.p "self", "reason"),
                                List.map
                                  (fun (s : Table.said) ->
                                    (reason s.reason, written s))
                                  t.said ));
                       ]);
                ];
            };
        ];
  }

let rows_file (t : Table.t) =
  {
    Output.path = rows_path;
    text =
      R.text ~header
        [
          R.Use [ "xynolog"; "types"; "Fault" ];
          R.Use [ "xynolog"; "types"; "FrameRefusalReason" ];
          R.Blank;
          R.Fn
            (R.fn_ ~doc:[ Table.rows_about ] ~vis:Pub
               ~ret:
                 (R.Array_of
                    ( R.Tuple_of [ R.named "Fault"; R.static_str ],
                      List.length t.rows ))
               "rows"
               [
                 R.Tail
                   (R.Array
                      (List.map
                         (fun (r : Table.row) ->
                           R.Tuple
                             [
                               R.Struct
                                 ( [ "Fault" ],
                                   [
                                     ( "member",
                                       R.Method
                                         (R.Str r.row_member, "to_owned", []) );
                                     ("reason", reason r.row_reason);
                                   ],
                                   None );
                               R.Str r.row_said;
                             ])
                         t.rows));
               ]);
        ];
  }
