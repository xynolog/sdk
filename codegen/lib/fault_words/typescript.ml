(* TypeScript: typescript/core/src/fault-said.ts, [said], and
   typescript/core/src/__tests__/fault-said-rows.ts, which fault-said.test.ts
   reads. *)

module S = Typescript_syntax

let path = "typescript/core/src/fault-said.ts"
let rows_path = "typescript/core/src/__tests__/fault-said-rows.ts"
let banner = Banner.lines ~from_:Table.from_ __FILE__
let of_fault member = S.Member (S.Name "fault", member)

let member_said (s : Table.said) =
  S.Return
    (S.Template
       (Table.pieces
          ~text:(fun t -> S.Text t)
          ~hole:(S.Hole (of_fault Table.member))
          s.of_member))

let is member text = S.Binary (of_fault member, S.Strict_eq, S.Str text)

let file (t : Table.t) =
  let others, last = Table.last t in
  let own condition (s : Table.said) =
    Option.to_list
      (Option.map
         (fun text -> S.If (condition, S.Return (S.Str text)))
         s.of_value)
  in
  let of_value = is Table.member "" in
  {
    Output.path;
    text =
      S.text
        {
          banner;
          body =
            [
              S.import ~type_only:true [ "Fault" ] "./types";
              S.Function
                {
                  about = [ Doc Table.about ];
                  export = true;
                  name = "said";
                  params = [ { S.name = "fault"; type_ = T_name "Fault" } ];
                  returns = T_name "string";
                  body =
                    List.concat_map
                      (fun (s : Table.said) ->
                        let its = is "reason" s.reason in
                        own (S.Binary (its, S.And, of_value)) s
                        @ [ S.If (its, member_said s) ])
                      others
                    @ own of_value last
                    @ [ member_said last ];
                };
            ];
        };
  }

let rows_file (t : Table.t) =
  {
    Output.path = rows_path;
    text =
      S.text
        {
          banner;
          body =
            [
              S.import ~type_only:true [ "Fault" ] "../types";
              S.const ~about:[ Doc Table.rows_about ]
                ~annotation:
                  (S.T_readonly
                     (S.T_array
                        (S.T_object
                           ( Inline,
                             [
                               S.member (S.Ident "fault") (S.T_name "Fault");
                               S.member (S.Ident "words") (S.T_name "string");
                             ] ))))
                "FAULT_SAID_ROWS"
                (S.Array
                   (List.map
                      (fun (r : Table.row) ->
                        S.element
                          (S.Object
                             {
                               layout = Rows;
                               entries =
                                 [
                                   S.entry (S.Ident "fault")
                                     (S.Object
                                        {
                                          layout = Inline;
                                          entries =
                                            [
                                              S.entry (S.Ident "member")
                                                (S.Str r.row_member);
                                              S.entry (S.Ident "reason")
                                                (S.Str r.row_reason);
                                            ];
                                        });
                                   S.entry (S.Ident "words") (S.Str r.row_said);
                                 ];
                             }))
                      t.rows));
            ];
        };
  }
