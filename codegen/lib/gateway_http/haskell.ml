(* What the Haskell SDK's transport says that its generated API does not. The
   client secret form as the SDK posts it
   (generated/.../ServiceProof.hs): [secretProof], of the account's id and
   secret, the form's members in order, each fixed member the word of its
   generated constructor. And the media type of each text a model is given
   (generated/.../GivenTextFormat.hs). *)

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
              imports =
                [
                  H.import "Data.Text" ~items:[ Plain "Text" ];
                  H.import "Xynolog.Types"
                    ~items:
                      (List.concat_map
                         (function
                           | Model.Fixed { type_; _ } ->
                               [
                                 H.All type_;
                                 H.Plain (Haskell_sdk.Models.words_of type_);
                               ]
                           | Filled _ -> [])
                         m.client_secret_form);
                ];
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
         | Model.Fixed { name; value; type_ } ->
             Ok
               (H.Tuple
                  [
                    Str name;
                    Apply
                      ( Name (Haskell_sdk.Models.words_of type_),
                        [
                          Name
                            (Haskell_sdk.Models.constructor type_
                               (String_literal value));
                        ] );
                  ])
         | Filled name ->
             Result.map
               (fun argument -> H.Tuple [ Str name; Name argument ])
               (filled name))
       m.client_secret_form)

let given_text_format (m : Model.t) =
  let kind = Model.given_text_kind in
  {
    Output.path =
      "haskell/sdk/generated/Xynolog/Internal/Generated/GivenTextFormat.hs";
    text =
      H.text
        {
          banner =
            Banner.lines
              ~from_:"protocol/specs/src/archivist/conversation-file-cases.json"
              __FILE__;
          extensions = [ "OverloadedStrings" ];
          name = "Xynolog.Internal.Generated.GivenTextFormat";
          imports =
            [
              H.import "Data.Text" ~items:[ Plain "Text" ];
              H.import "Xynolog.Types" ~items:[ H.All kind ];
            ];
          body =
            [
              H.Value
                {
                  about =
                    [
                      "The media type a text a model is given is sent as, by \
                       which text it is: what the knowledge base keeps it as.";
                    ];
                  name = "givenTextFormat";
                  type_ = T_fun (T_name kind, T_name "Text");
                  clauses =
                    List.map
                      (fun (value, format) ->
                        {
                          H.patterns =
                            [
                              Constructor
                                ( Haskell_sdk.Models.constructor kind
                                    (String_literal value),
                                  [] );
                            ];
                          body = Str format;
                        })
                      m.given_text_formats;
                };
            ];
        };
  }
