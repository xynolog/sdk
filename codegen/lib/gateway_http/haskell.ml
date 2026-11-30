(* The client secret form as the Haskell SDK posts it
   (generated/.../ServiceProof.hs): [secretProof], of the account's id and
   secret, the form's members in order, its fixed members as they are. *)

module H = Haskell_syntax

let path = "haskell/sdk/generated/Xynolog/Internal/Generated/ServiceProof.hs"

(* The argument a member the account fills is made of. *)
let filled = function
  | "client_id" -> Ok "identity"
  | "client_secret" -> Ok "secret"
  | name ->
      Error
        [
          Model.refusal Model.secret_form
            ("/properties/" ^ Decode.escape name)
            "is no member a secret proof is made of";
        ]

let file (m : Model.t) =
  Result.map
    (fun pairs ->
      {
        Output.path;
        text =
          H.text
            {
              banner =
                Banner.lines
                  ~from_:("protocol/specs/src/" ^ Model.secret_form)
                  __FILE__;
              extensions = [ "OverloadedStrings" ];
              name = "Xynolog.Internal.Generated.ServiceProof";
              imports = [ H.import "Data.Text" ~items:[ Plain "Text" ] ];
              body =
                [
                  H.Value
                    {
                      about = [];
                      name = "secretProof";
                      type_ =
                        T_fun
                          ( T_name "Text",
                            T_fun
                              ( T_name "Text",
                                T_list
                                  (T_tuple [ T_name "Text"; T_name "Text" ]) )
                          );
                      clauses =
                        [
                          {
                            patterns = [ Var "identity"; Var "secret" ];
                            body = List pairs;
                          };
                        ];
                    };
                ];
            };
      })
    (Model.each
       (function
         | Model.Fixed { name; value } -> Ok (H.Tuple [ Str name; Str value ])
         | Filled name ->
             Result.map
               (fun argument -> H.Tuple [ Str name; Name argument ])
               (filled name))
       m.client_secret_form)
