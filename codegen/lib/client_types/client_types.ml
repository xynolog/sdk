(* The client types group: the form a service account posts with a client
   secret (session/ClientSecretForm.json), as the Haskell SDK's secret proof
   (generated/.../ServiceProof.hs). The client types themselves are the
   haskell-sdk group's models, as every other SDK's. *)

module Model = Model
module H = Haskell_syntax
open Model

let generated = "haskell/sdk/generated/Xynolog/Internal/Generated/"
let ( let* ) = Result.bind

(* The client secret form, as the account's id and secret make it: its grant
   the client assertion's, by the constant ClientAssertion states. *)
let service_proof ~grant_type (form : member list) =
  let refused message =
    Error [ { Decode.file = Model.form; pointer = ""; message } ]
  in
  let* pairs =
    Spec.all
      (List.map
         (fun (m : member) ->
           match (m.name, m.held) with
           | "grant_type", Word [ word ] when word = grant_type ->
               Ok (H.Tuple [ Str m.name; Name "Policy.grantType" ])
           | "grant_type", _ ->
               refused "grant_type is not the client assertion's grant"
           | "client_id", Scalar String ->
               Ok (H.Tuple [ Str m.name; Name "identity" ])
           | "client_secret", Scalar String ->
               Ok (H.Tuple [ Str m.name; Name "secret" ])
           | name, _ ->
               refused (name ^ " is no member a secret proof is made of"))
         form)
  in
  Ok
    {
      Output.path = generated ^ "ServiceProof.hs";
      text =
        H.text
          {
            banner =
              Banner.lines ~from_:("protocol/specs/src/" ^ Model.form) __FILE__;
            extensions = [ "OverloadedStrings" ];
            name = "Xynolog.Internal.Generated.ServiceProof";
            imports =
              [
                H.import "Data.Text" ~items:[ Plain "Text" ];
                H.import "Xynolog.Internal.Generated.ClientAssertion"
                  ~qualified:"Policy";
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
                              T_list (T_tuple [ T_name "Text"; T_name "Text" ])
                            ) );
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
    }

let files ~root:_ (spec : Spec.t) =
  Result.bind (Model.derive spec) (fun t ->
      Result.map
        (fun file -> [ file ])
        (service_proof ~grant_type:t.grant_type t.form))
