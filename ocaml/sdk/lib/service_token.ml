type proof = Secret of string | Key of Oauth.rsa_key
type failure = Issuer of Oauth.error | Closed

(* [run]'s exchange with the issuer, failing as [code] when it brings no
   answer. *)
let request ~code http run =
  try Result.map_error (fun error -> Issuer error) (run http)
  with Eio.Io _ | End_of_file -> Error (Issuer { Oauth.code; status = None })

type service_token = {
  clock : Clock.t;
  timing : Client_timing.transport;
  http : Oauth.http;
  authority : string;
  client_id : string;
  proof : proof;
  jti : unit -> string;
  lock : Eio.Mutex.t;
  mutable issuer : Records.Pending_authorization_issuer.t option;
  mutable cached : (string * Mtime.t) option;
  mutable closed : bool;
}

let make ~clock ~timing ~http ~authority ~client_id ~proof ~jti () =
  {
    clock;
    timing;
    http;
    authority;
    client_id;
    proof;
    jti;
    lock = Eio.Mutex.create ();
    issuer = None;
    cached = None;
    closed = false;
  }

let grant ~clock ~timing ~http ~issuer ~client_id ~proof ~jti =
  match proof with
  | Secret client_secret ->
      Oauth.service_secret ~clock ~timing http issuer ~client_id ~client_secret
  | Key key -> Oauth.service_key ~clock ~timing http issuer ~jti ~client_id ~key

let acquire t refused =
  Lock.exclusively ~protect:false t.lock (fun () ->
      let now = Clock.monotonic_now t.clock in
      match t.cached with
      | _ when t.closed -> Error Closed
      | Some (token, due)
        when Mtime.compare now due < 0 && Some token <> refused ->
          Ok token
      | _ ->
          t.cached <- None;
          let ( let* ) = Result.bind in
          let* issuer =
            match t.issuer with
            | Some issuer -> Ok issuer
            | None ->
                Result.map
                  (fun issuer ->
                    t.issuer <- Some issuer;
                    issuer)
                  (request ~code:Error_codes.Sign_in.Discovery t.http
                     (fun http ->
                       Oauth.discover ~clock:t.clock ~timing:t.timing http
                         ~issuer:t.authority))
          in
          let* tokens =
            request ~code:Error_codes.Sign_in.Exchange t.http (fun http ->
                grant ~clock:t.clock ~timing:t.timing ~http ~issuer
                  ~client_id:t.client_id ~proof:t.proof ~jti:t.jti)
          in
          let instant = Clock.monotonic_now t.clock in
          t.cached <-
            Option.bind tokens.expires_in (fun lifetime ->
                let lifetime = float lifetime in
                let reuse =
                  min lifetime
                    (Tokens.renewal_delay ~lifetime ~remaining:lifetime)
                in
                let nanos =
                  Int64.of_float (min 9.22e18 (ceil (reuse *. 1e9)))
                in
                Option.map
                  (fun due -> (tokens.access_token, due))
                  (Mtime.add_span instant (Mtime.Span.of_uint64_ns nanos)));
          Ok tokens.access_token)

let token t = acquire t None
let renew t ~refused = acquire t (Some refused)
let authorization t = Result.map (fun token -> "Bearer " ^ token) (token t)

let dispose t =
  Lock.exclusively ~protect:false t.lock (fun () ->
      t.closed <- true;
      t.cached <- None)
