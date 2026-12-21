(* Haskell: module Xynolog.Internal.Generated.FaultSaid, whose [said]
   Xynolog.Refusals exports, and
   under test/ Xynolog.Internal.Generated.FaultSaidRows, which Main.hs
   reads. *)

module H = Haskell_syntax

let generated = "Xynolog.Internal.Generated."
let banner = Banner.lines ~from_:Table.from_ __FILE__

let reason s =
  Haskell_sdk.Models.constructor "FrameRefusalReason" (Schema.String_literal s)

let file (t : Table.t) =
  let fault member s =
    H.Constructor ("Fault", [ member; Constructor (reason s, []) ])
  in
  let clauses (s : Table.said) =
    Option.to_list
      (Option.map
         (fun text ->
           { H.patterns = [ fault (Literal "") s.reason ]; body = H.Str text })
         s.of_value)
    @ [
        {
          H.patterns = [ fault (Var "way") s.reason ];
          body =
            (match
               Table.pieces
                 ~text:(fun t -> H.Str t)
                 ~hole:(H.Name "way") s.of_member
             with
            | first :: rest ->
                H.Infix (first, List.map (fun e -> ("<>", e)) rest)
            | [] -> H.Str "");
        };
      ]
  in
  H.file ~under:"generated"
    {
      H.banner;
      extensions = [ "OverloadedStrings" ];
      name = generated ^ "FaultSaid";
      imports =
        [
          H.import "Data.Text" ~items:[ Plain "Text" ];
          H.import (generated ^ "Models.Fault") ~items:[ All "Fault" ];
          H.import
            (generated ^ "Models.FrameRefusalReason")
            ~items:[ All "FrameRefusalReason" ];
        ];
      body =
        [
          H.Value
            {
              about = [ Table.about ];
              name = "said";
              type_ = T_fun (T_name "Fault", T_name "Text");
              clauses = List.concat_map clauses t.said;
            };
        ];
    }

let rows_file (t : Table.t) =
  H.file ~under:"test"
    {
      H.banner;
      extensions = [ "OverloadedStrings" ];
      name = generated ^ "FaultSaidRows";
      imports =
        [
          H.import "Data.Text" ~items:[ Plain "Text" ];
          H.import "Xynolog.Types"
            ~items:[ All "Fault"; All "FrameRefusalReason" ];
        ];
      body =
        [
          H.value ~about:[ Table.rows_about ] "faultSaidRows"
            (H.T_list (H.T_tuple [ T_name "Fault"; T_name "Text" ]))
            (H.List
               (List.map
                  (fun (r : Table.row) ->
                    H.Tuple
                      [
                        H.Apply
                          ( H.Name "Fault",
                            [ H.Str r.row_member; H.Name (reason r.row_reason) ]
                          );
                        H.Str r.row_said;
                      ])
                  t.rows));
        ];
    }
