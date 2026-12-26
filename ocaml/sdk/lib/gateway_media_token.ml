(* Generated from protocol/specs/src/gateway/media-token.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type header = { alg : string; typ : string }

let header_json (r : header) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("alg", (fun s -> `String s) r.alg);
         Option.Some ("typ", (fun s -> `String s) r.typ);
       ])

let header_of_json : Yojson.Safe.t -> (header, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "alg"; "typ" ] members in
      let* v_alg = required (constant (`String "HS256") string) "alg" members in
      let* v_typ = required (constant (`String "JWT") string) "typ" members in
      Ok ({ alg = v_alg; typ = v_typ } : header)
  | _ -> malformed ""

type claims = {
  purpose : string;
  iss : string;
  sub : string;
  checksum : string;
}

let claims_json (r : claims) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("purpose", (fun s -> `String s) r.purpose);
         Option.Some ("iss", (fun s -> `String s) r.iss);
         Option.Some ("sub", (fun s -> `String s) r.sub);
         Option.Some ("checksum", (fun s -> `String s) r.checksum);
       ])

let claims_of_json : Yojson.Safe.t -> (claims, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "purpose"; "iss"; "sub"; "checksum" ] members in
      let* v_purpose =
        required (constant (`String "media") string) "purpose" members
      in
      let* v_iss =
        required (constant (`String "{domain}") string) "iss" members
      in
      let* v_sub =
        required (constant (`String "{resourceId}") string) "sub" members
      in
      let* v_checksum =
        required (constant (`String "{checksum}") string) "checksum" members
      in
      Ok
        ({
           purpose = v_purpose;
           iss = v_iss;
           sub = v_sub;
           checksum = v_checksum;
         }
          : claims)
  | _ -> malformed ""

type t = {
  comment : string;
  header : header;
  claims : claims;
  lifetime_seconds : int;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some ("header", header_json r.header);
         Option.Some ("claims", claims_json r.claims);
         Option.Some ("lifetimeSeconds", (fun n -> `Int n) r.lifetime_seconds);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only [ "$comment"; "header"; "claims"; "lifetimeSeconds" ] members
      in
      let* v_comment = required string "$comment" members in
      let* v_header = required (record header_of_json) "header" members in
      let* v_claims = required (record claims_of_json) "claims" members in
      let* v_lifetime_seconds = required int "lifetimeSeconds" members in
      Ok
        ({
           comment = v_comment;
           header = v_header;
           claims = v_claims;
           lifetime_seconds = v_lifetime_seconds;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The media token (the `mediaToken` scheme of the gateway's document): \
        what `POST /api/tokens/media` answers, and the one credential `GET \
        /api/resources/{id}` takes in its `token` query parameter. It is a \
        JSON Web Token with `header`, signed by HS256 with the first key of \
        the gateway's `JWT_SECRET` ring, which signs nothing else; it is \
        accepted under any key of the ring. Its claims are `claims`, with \
        `{domain}` the domain the gateway's document names, `{resourceId}` the \
        resource it was asked for and `{checksum}` the checksum of the one \
        file of it that it was asked for, and `iat`, the second it was minted, \
        and `exp`, `lifetimeSeconds` later. The gateway accepts one with no \
        leeway on `exp`, whose `purpose`, `iss`, `sub` and `checksum` are \
        these, `sub` the resource the path names and `checksum` the one the \
        query names; anything else is refused \
        (definitions/tables/gateway/messages.ml, `refused-media-token`), and \
        anywhere else a media token is no credential.";
     header = ({ alg = "HS256"; typ = "JWT" } : header);
     claims =
       ({
          purpose = "media";
          iss = "{domain}";
          sub = "{resourceId}";
          checksum = "{checksum}";
        }
         : claims);
     lifetime_seconds = 3600;
   }
    : t)
