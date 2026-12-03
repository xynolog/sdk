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

let of_json : Yojson.Safe.t -> (t, Fault.t) result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* token = required string "token" members in
      let* refresh_token = optional string "refreshToken" members in
      let* email = optional string "email" members in
      let* obtained_at = required string "obtainedAt" members in
      let* expires_at = optional string "expiresAt" members in
      let* issuer = required string "issuer" members in
      let* token_endpoint = required string "tokenEndpoint" members in
      let* revocation_endpoint = optional string "revocationEndpoint" members in
      Ok
        {
          token;
          refresh_token;
          email;
          obtained_at;
          expires_at;
          issuer;
          token_endpoint;
          revocation_endpoint;
        }
  | _ -> malformed ""

let to_json : t -> Yojson.Safe.t =
  let open Table_codec in
  fun value ->
    write
      [
        ("token", Some (json_string value.token));
        ("refreshToken", Option.map json_string value.refresh_token);
        ("email", Option.map json_string value.email);
        ("obtainedAt", Some (json_string value.obtained_at));
        ("expiresAt", Option.map json_string value.expires_at);
        ("issuer", Some (json_string value.issuer));
        ("tokenEndpoint", Some (json_string value.token_endpoint));
        ("revocationEndpoint", Option.map json_string value.revocation_endpoint);
      ]
