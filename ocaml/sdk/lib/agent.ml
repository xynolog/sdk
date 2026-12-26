type error =
  | Account of Service_token.failure
  | Gateway of Http_wire.failure
  | Invalid_identity

type t = { did : Identifiers.User_id.t; session : Session.t }

let did t = t.did
let session t = t.session
let close t = Session.close t.session

let sign_in ~sw ~clock ~timing ~service ~key ~gateway ~call () =
  match Service_token.token service with
  | Error failure -> Error (Account failure)
  | Ok initial ->
      let renew ~holding =
        match
          match holding with
          | Some refused -> Service_token.renew service ~refused
          | None -> Service_token.token service
        with
        | Ok token -> Session.Renewed token
        | Error _ -> Session.Unavailable
      in
      let session =
        Session.start ~keep_on_unavailable:true ~sw ~clock ~timing
          ~initial_token:(Some initial) ~renew ()
      in
      let http =
        Http_wire.make ~timing ~clock ~session ~key ~on_error:ignore ~gateway
          ~call ()
      in
      (* One request, as the grant is one: starting a sign-in again is the
         service's (WORKER-SERVICE R3). *)
      let identify () =
        match Http_wire.check_user_once http initial with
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
