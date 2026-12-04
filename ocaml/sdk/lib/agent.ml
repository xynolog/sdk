type proof = Service_token.proof = Secret of string | Key of Oauth.rsa_key

type error =
  | Issuer of Oauth.error
  | Gateway of Http_wire.failure
  | Invalid_identity

type t = { did : Identifiers.User_id.t; session : Session.t }

let did t = t.did
let session t = t.session
let close t = Session.close t.session

let sign_in ~sw ~clock ~timing ~issuer ~http ~client_id ~proof ~key ~call () =
  let grant () =
    Service_token.grant ~clock ~timing ~http ~issuer ~client_id ~proof ~jti:key
  in
  match grant () with
  | Error error -> Error (Issuer error)
  | Ok initial ->
      let renew ~holding:_ =
        match grant () with
        | Ok tokens -> Session.Renewed tokens.access_token
        | Error _ -> Session.Unavailable
      in
      let session =
        Session.start ~keep_on_unavailable:true ~sw ~clock ~timing
          ~initial_token:(Some initial.access_token) ~renew ()
      in
      let http =
        Http_wire.make ~timing ~clock ~session ~key ~on_error:ignore ~call ()
      in
      (* One request, as the grant is one: starting a sign-in again is the
         service's (WORKER-SERVICE R3). *)
      let identify () =
        match Http_wire.check_user_once http initial.access_token with
        | Error failure -> Error (Gateway failure)
        | Ok body -> (
            match
              Client_core.gateway Models.user_response
                Records.User_response.of_model (fun () -> body)
            with
            | Error _ -> Error Invalid_identity
            | Ok (user : Records.User_response.t) -> (
                match Identifiers.User_id.of_string user.did with
                | Ok did -> Ok { did; session }
                | Error _ -> Error Invalid_identity))
      in
      let success = ref false in
      Fun.protect
        ~finally:(fun () -> if not !success then Session.close session)
        (fun () ->
          let result = identify () in
          success := Result.is_ok result;
          result)
