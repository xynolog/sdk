type t = {
  directory : string;
  clock : Clock.t;
  timing : Client_timing.transport;
}

type entry = Sign_in.t

exception Invalid_store

external try_lock : Unix.file_descr -> bool = "xynolog_store_try_flock"

let state_directory ~system ~home ~xdg_state_home ~local_app_data =
  let nonempty = function
    | Some value when value <> "" -> Some value
    | _ -> None
  in
  Option.map
    (fun home ->
      match (system : Enums.System.t) with
      | Macos -> Filename.concat home "Library/Application Support/xynolog"
      | Windows ->
          Option.value (nonempty local_app_data)
            ~default:(home ^ "\\AppData\\Local")
          ^ "\\xynolog"
      | Other ->
          Filename.concat
            (Option.value (nonempty xdg_state_home)
               ~default:(Filename.concat home ".local/state"))
            "xynolog")
    (nonempty home)

let make ~clock ~timing ~directory = { directory; clock; timing }
let file t name = Filename.concat t.directory name
let access_token entry = entry.Sign_in.token
let issuer entry = entry.Sign_in.issuer
let nonempty = function Some value when value <> "" -> Some value | _ -> None

let field key fields =
  nonempty
    (match List.assoc_opt key fields with
    | Some (`String value) -> Some value
    | _ -> None)

let parse_time value =
  match Ptime.of_rfc3339 value with
  | Ok (time, _, _) -> Some (Ptime.to_float_s time)
  | Error _ -> None

let format_time value = Ptime.to_rfc3339 (Option.get (Ptime.of_float_s value))
let ( let* ) = Option.bind

(* A member of the document as a sign-in: none for one with a fault as the
   table holds a sign-in to (an empty token, a member it lacks), or obtained
   at no time. *)
let decode json =
  match Models.decode Models.sign_in (Yojson.Safe.to_string json) with
  | Error _ -> None
  | Ok _ -> (
      match Sign_in.of_json json with
      | Ok entry when Option.is_some (parse_time entry.obtained_at) ->
          Some entry
      | Ok _ | Error _ -> None)

let refresh_token entry = nonempty entry.Sign_in.refresh_token

let expires_at entry =
  Option.bind (nonempty entry.Sign_in.expires_at) parse_time

let every_number_a_double document =
  match Record_reader.json_numbers Record_reader.json_number document with
  | _ -> true
  | exception Invalid_argument _ -> false

let document t =
  try
    let path = file t Sign_in_store_names.document in
    let stat = Unix.lstat path in
    if
      stat.st_kind <> Unix.S_REG
      || stat.st_uid <> Unix.geteuid ()
      || stat.st_perm land 0o077 <> 0
    then raise Invalid_store;
    let body = In_channel.with_open_bin path In_channel.input_all in
    match Strict_json.parse body with
    | Ok (`Assoc _ as document) when every_number_a_double document -> (
        match Yojson.Safe.from_string body with
        | `Assoc entries -> entries
        | _ -> raise Invalid_store)
    | _ -> raise Invalid_store
  with Unix.Unix_error (Unix.ENOENT, _, _) -> []

let lookup entries key = Option.bind (List.assoc_opt key entries) decode
let find t ~key = lookup (document t) key

let rec make_parent path =
  try if not (Sys.is_directory path) then raise Invalid_store
  with Sys_error _ -> (
    let parent = Filename.dirname path in
    if parent = path then raise Invalid_store;
    make_parent parent;
    try Unix.mkdir path Store_policy.directory_mode
    with Unix.Unix_error (Unix.EEXIST, _, _) -> ())

let owned_directory t =
  make_parent (Filename.dirname t.directory);
  (try Unix.mkdir t.directory Store_policy.directory_mode
   with Unix.Unix_error (Unix.EEXIST, _, _) -> ());
  let status = Unix.lstat t.directory in
  if status.st_kind <> Unix.S_DIR || status.st_uid <> Unix.geteuid () then
    raise Invalid_store

let with_lock t f =
  owned_directory t;
  let path = file t Sign_in_store_names.lock in
  let open_fd () =
    try
      Unix.openfile path
        [ Unix.O_RDWR; Unix.O_CREAT; Unix.O_EXCL; Unix.O_CLOEXEC ]
        Store_policy.file_mode
    with Unix.Unix_error (Unix.EEXIST, _, _) ->
      if (Unix.lstat path).st_kind <> Unix.S_REG then raise Invalid_store;
      Unix.openfile path [ Unix.O_RDWR; Unix.O_CLOEXEC; Unix.O_NONBLOCK ] 0
  in
  let fd = open_fd () in
  Fun.protect
    ~finally:(fun () -> Unix.close fd)
    (fun () ->
      let opened = Unix.fstat fd in
      let named = Unix.lstat path in
      if
        opened.st_kind <> Unix.S_REG
        || opened.st_uid <> Unix.geteuid ()
        || opened.st_nlink <> 1
        || named.st_kind <> Unix.S_REG
        || opened.st_ino <> named.st_ino
        || opened.st_dev <> named.st_dev
      then raise Invalid_store;
      let rec acquire () =
        if not (try_lock fd) then (
          let tick =
            Mtime.add_span (Clock.monotonic_now t.clock) Mtime.Span.(20 * ms)
          in
          Clock.sleep_until t.clock (Option.value tick ~default:Mtime.max_stamp);
          acquire ())
      in
      acquire ();
      Unix.chmod t.directory Store_policy.directory_mode;
      Unix.fchmod fd Store_policy.file_mode;
      f (document t))

(* [text] as JSON.stringify writes a string: only the quotation mark, the
   backslash and the control characters escaped, each by its short escape
   where JSON has one and otherwise in lower-case hex; DEL, U+2028 and every
   other character written raw. *)
let add_json_string buffer text =
  Buffer.add_char buffer '"';
  String.iter
    (function
      | '"' -> Buffer.add_string buffer {|\"|}
      | '\\' -> Buffer.add_string buffer {|\\|}
      | '\b' -> Buffer.add_string buffer {|\b|}
      | '\012' -> Buffer.add_string buffer {|\f|}
      | '\n' -> Buffer.add_string buffer {|\n|}
      | '\r' -> Buffer.add_string buffer {|\r|}
      | '\t' -> Buffer.add_string buffer {|\t|}
      | '\000' .. '\031' as control ->
          Buffer.add_string buffer
            (Printf.sprintf "\\u%04x" (Char.code control))
      | character -> Buffer.add_char buffer character)
    text;
  Buffer.add_char buffer '"'

(* [text] as UTF-16BE bytes, whose byte order is UTF-16 code unit order. *)
let utf_16be text =
  let buffer = Buffer.create (2 * String.length text) in
  let rec encode index =
    if index < String.length text then (
      let decoded = String.get_utf_8_uchar text index in
      Buffer.add_utf_16be_uchar buffer (Uchar.utf_decode_uchar decoded);
      encode (index + Uchar.utf_decode_length decoded))
  in
  encode 0;
  Buffer.contents buffer

(* The store's text, as every Xynolog SDK writes it and as JavaScript's
   JSON.stringify(value, null, 2) lays it out: numbers as Strict_json.write
   writes them, strings as add_json_string writes them, each object's members
   sorted by key at every depth by UTF-16 code unit as RFC 8785 sorts them,
   each member and item on its own line indented two spaces a level, and one
   newline at the end. *)
let store_text value =
  let buffer = Buffer.create 256 in
  let newline depth =
    Buffer.add_char buffer '\n';
    Buffer.add_string buffer (String.make (2 * depth) ' ')
  in
  let block depth opening closing write_entry entries =
    Buffer.add_char buffer opening;
    List.iteri
      (fun index entry ->
        if index > 0 then Buffer.add_char buffer ',';
        newline (depth + 1);
        write_entry entry)
      entries;
    newline depth;
    Buffer.add_char buffer closing
  in
  let rec indented depth : Yojson.Safe.t -> unit = function
    | `Assoc (_ :: _ as members) ->
        block depth '{' '}'
          (fun (name, member) ->
            add_json_string buffer name;
            Buffer.add_string buffer ": ";
            indented (depth + 1) member)
          (List.stable_sort
             (fun (left, _) (right, _) ->
               String.compare (utf_16be left) (utf_16be right))
             members)
    | `List (_ :: _ as items) ->
        block depth '[' ']' (indented (depth + 1)) items
    | `String text -> add_json_string buffer text
    | scalar -> Buffer.add_string buffer (Strict_json.write scalar)
  in
  indented 0 value;
  Buffer.add_char buffer '\n';
  Buffer.contents buffer

let write t entries =
  let path, stream =
    Filename.open_temp_file ~perms:Store_policy.file_mode ~temp_dir:t.directory
      "tokens-" ".tmp"
  in
  let renamed = ref false in
  Fun.protect
    ~finally:(fun () ->
      close_out_noerr stream;
      if not !renamed then Unix.unlink path)
    (fun () ->
      output_string stream (store_text (`Assoc entries));
      flush stream;
      Unix.fsync (Unix.descr_of_out_channel stream);
      close_out stream;
      Unix.rename path (file t Sign_in_store_names.document);
      renamed := true)

let replace entries key entry =
  (key, Sign_in.to_json entry) :: List.remove_assoc key entries

(* The sign-in [tokens] are, obtained now: its refresh token theirs, else
   [refresh], and the rest as given. *)
let signed_in t (tokens : Oauth.script Oauth.tokens) ~refresh ~email ~issuer
    ~token_endpoint ~revocation_endpoint : Sign_in.t =
  let now = Clock.wall_now t.clock in
  {
    token = tokens.access_token;
    refresh_token =
      (match tokens.refresh_token with
      | Some _ as current -> current
      | None -> refresh);
    email;
    obtained_at = format_time now;
    expires_at =
      Option.map
        (fun seconds -> format_time (now +. float seconds))
        tokens.expires_in;
    issuer;
    token_endpoint;
    revocation_endpoint;
  }

let jwt_claims token =
  match String.split_on_char '.' token with
  | [ _; payload; _ ] -> (
      match
        Base64.decode ~pad:false ~alphabet:Base64.uri_safe_alphabet payload
      with
      | Ok text -> (
          try
            match Yojson.Safe.from_string text with
            | `Assoc fields -> fields
            | _ -> []
          with Yojson.Json_error _ -> [])
      | Error _ -> [])
  | _ -> []

let save_device t ~key ~(issuer : Records.Pending_authorization_issuer.t) tokens
    =
  let claims = jwt_claims tokens.Oauth.access_token in
  if field "iss" claims <> Some issuer.issuer then
    Error { Oauth.code = Error_codes.Sign_in.Exchange; status = None }
  else
    let entry =
      signed_in t tokens ~refresh:None ~email:(field "email" claims)
        ~issuer:issuer.issuer ~token_endpoint:issuer.token
        ~revocation_endpoint:issuer.revocation
    in
    with_lock t (fun entries -> write t (replace entries key entry));
    Ok ()

let remove t ~key =
  with_lock t (fun entries ->
      if List.mem_assoc key entries then write t (List.remove_assoc key entries))

let expiry entry =
  match expires_at entry with
  | Some _ as expiry -> expiry
  | None -> Session.token_expiry entry.Sign_in.token

let fresh t entry =
  Option.fold ~none:true
    ~some:(fun expiry -> expiry > Clock.wall_now t.clock)
    (expiry entry)

let renew t ~key ~http ~holding =
  match find t ~key with
  | None -> Session.Refused
  | Some prior
    when Kept_renewal.renewed_elsewhere ~now:(Clock.wall_now t.clock) ~holding
           ~expiry:(expiry prior) prior.Sign_in.token ->
      Session.Renewed prior.token
  | Some prior -> (
      match refresh_token prior with
      | None -> Session.Refused
      | Some refresh ->
          (* An issuer that rotates refresh tokens spends the old one when it
             answers: the exchange and the write of what it brought run to
             their end, whoever stops waiting. *)
          Eio.Cancel.protect (fun () ->
              let result =
                Oauth.refresh_script ~clock:t.clock ~timing:t.timing http
                  ~token_endpoint:prior.token_endpoint ~refresh_token:refresh
              in
              with_lock t (fun entries ->
                  match lookup entries key with
                  | None -> Session.Refused
                  | Some current
                    when current.Sign_in.token <> prior.token
                         || refresh_token current <> refresh_token prior ->
                      Session.Renewed current.token
                  | Some current -> (
                      match result with
                      | Error failure when Oauth.refresh_refused failure ->
                          Session.Refused
                      | Error _ -> Session.Unavailable
                      | Ok tokens ->
                          write t
                            (replace entries key
                               (signed_in t tokens
                                  ~refresh:(refresh_token current)
                                  ~email:current.email ~issuer:current.issuer
                                  ~token_endpoint:current.token_endpoint
                                  ~revocation_endpoint:
                                    current.revocation_endpoint));
                          Session.Renewed tokens.access_token))))

let session t ~sw ~key ~http =
  let found = find t ~key in
  let session =
    Session.start ~sw ~clock:t.clock ~timing:t.timing
      ~initial_token:(Option.map access_token found)
      ~renew:(renew t ~key ~http) ()
  in
  if Option.exists (fun entry -> not (fresh t entry)) found then
    ignore (Session.refresh_outcome session);
  session

let sign_out t ~key ~http =
  let held =
    with_lock t (fun entries ->
        let held = lookup entries key in
        if List.mem_assoc key entries then
          write t (List.remove_assoc key entries);
        held)
  in
  match held with
  | Some entry -> (
      match
        (nonempty entry.Sign_in.revocation_endpoint, refresh_token entry)
      with
      | Some revocation_endpoint, Some refresh_token ->
          Result.map
            (fun () -> true)
            (Oauth.revoke ~clock:t.clock ~timing:t.timing http
               ~revocation_endpoint ~client_id:Oauth_facts.script ~refresh_token)
      | _ -> Ok false)
  | None -> Ok false
