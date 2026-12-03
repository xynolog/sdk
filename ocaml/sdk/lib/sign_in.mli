(* Generated from sign-in-store/SignIn.json; do not edit.
   Regenerate: make generate (codegen/lib/sign_in/sign_in.ml) *)

type t = {
  token : string;
  refresh_token : string option;
  email : string option;
  obtained_at : string;
  expires_at : string option;
  issuer : string;
  token_endpoint : string;
  revocation_endpoint : string option;
}

val of_json : Yojson.Safe.t -> (t, Fault.t) result
val to_json : t -> Yojson.Safe.t
