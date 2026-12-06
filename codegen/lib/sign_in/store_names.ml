(* The names of the sign-in store's files, and the byte a Windows writer
   locks ([Names.file]), as each SDK that writes the store reads them: only what that SDK names, so a writer that takes the
   store's path from its caller, or locks the whole file, states nothing it
   does not read. *)

let from_ = "protocol/specs/src/" ^ Names.file

let go (names : Names.T.t) =
  let module G = Go_syntax in
  let constant doc name value =
    G.Const (G.spec ~doc:(G.prose doc) name value)
  in
  {
    Output.path = "go/signinstore_gen.go";
    text =
      G.text
        {
          header =
            G.verbatim
              ("Code generated from " ^ from_
             ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
             ^ Banner.writer __FILE__ ^ ")");
          package = "xynolog";
          imports = [];
          decls =
            [
              constant
                ("SignInFile: " ^ names.document.docs)
                "SignInFile" (G.Quoted names.document.value);
              constant
                ("signInLock: " ^ names.lock.docs)
                "signInLock" (G.Quoted names.lock.value);
              constant
                ("signInLockOffsetHigh: " ^ names.windows_lock_offset_high.docs)
                "signInLockOffsetHigh"
                (G.Hex names.windows_lock_offset_high.value);
            ];
        };
  }

let python (names : Names.T.t) =
  let module P = Python_syntax in
  let constant about name value =
    P.assign ~about:[ Prose about ] ~annotation:(P.Name "Final") ~value name
  in
  {
    Output.path = "python/sdk/src/xynolog/_sign_in_store_names.py";
    text =
      P.text
        {
          header = Banner.python_lines ~from_ __FILE__;
          doc =
            As_is
              "The names of the sign-in store's files, and the byte a Windows \
               writer\n\
               locks.";
          imports = [ [ P.From ("typing", [ "Final" ]) ] ];
          body =
            [
              P.assign "__all__"
                ~value:
                  (P.List
                     (P.items
                        (List.map
                           (fun n -> P.item (P.Str n))
                           [ "FILE_NAME"; "LOCK_NAME"; "LOCK_OFFSET_HIGH" ])));
              constant names.document.docs "FILE_NAME"
                (P.Str names.document.value);
              constant names.lock.docs "LOCK_NAME" (P.Str names.lock.value);
              constant names.windows_lock_offset_high.docs "LOCK_OFFSET_HIGH"
                (P.Hex (Names.offset_high_hex names));
            ];
        };
  }

let kotlin (names : Names.T.t) =
  let module K = Kotlin_syntax in
  let constant ~visibility about name type_ value =
    K.property ~about:(K.Block about) ~visibility ~const:true
      ~type_:(K.Type type_) ~value:(K.Same_line value) name
  in
  Kotlin_sdk.data_file
    ~banner:(Banner.lines ~from_ __FILE__)
    ~package:"xynolog.signin" ~name:"SignInStoreNames" ~imports:[]
    [
      constant ~visibility:K.Public names.document.docs "FILE_NAME" "String"
        (K.Str names.document.value);
      constant ~visibility:K.Internal names.lock.docs "LOCK_NAME" "String"
        (K.Str names.lock.value);
      constant ~visibility:K.Internal names.windows_lock_offset_high.docs
        "LOCK_OFFSET_HIGH" "Long"
        (K.Hex (Names.offset_high_hex names));
    ]

(* The Rust SDK's writer locks the whole lock file, which holds the byte a
   Windows writer locks, so it names the two files and no offset. *)
let rust (names : Names.T.t) =
  let module R = Rust_syntax in
  let name docs name value =
    R.Const
      {
        doc = [ docs ];
        attrs = [];
        vis = Pub;
        name;
        ty = R.str_ty;
        value = R.Str value;
      }
  in
  {
    Output.path = "rust/sdk/src/generated/sign_in_store_names.rs";
    text =
      R.text
        ~header:(Banner.lines ~from_ __FILE__)
        [
          name names.document.docs "FILE_NAME" names.document.value;
          name names.lock.docs "LOCK_NAME" names.lock.value;
        ];
  }

(* The Swift SDK's writer takes the store's path from its caller and keeps no
   Windows lock, so it names only the lock. *)
let swift (names : Names.T.t) =
  let module S = Swift_syntax in
  {
    Output.path = "swift/sdk/Sources/Xynolog/Generated/SignInStoreNames.swift";
    text =
      S.print
        {
          S.banner = Banner.lines ~from_ __FILE__;
          imports = [ { S.module_ = "Foundation"; testable = false } ];
          decls =
            [
              ( S.Blank,
                {
                  S.doc = Text.wrapped ~lead:"/// " ~width:100 names.lock.docs;
                  modifiers = [ "public" ];
                  body =
                    S.Property
                      {
                        var = false;
                        name = "signInLockName";
                        type_ = None;
                        value = Some (S.String names.lock.value);
                      };
                } );
            ];
        };
  }

(* The OCaml SDK's writer locks with flock alone, so it names the two
   files. *)
let ocaml (names : Names.T.t) =
  let module O = Ocaml_syntax in
  O.implementation ~path:"ocaml/sdk/lib/sign_in_store_names.ml"
    ~banner:(Banner.ocaml ~from_:Names.file __FILE__)
    [
      O.let_ "document" (O.string names.document.value);
      O.let_ "lock" (O.string names.lock.value);
    ]

let files names =
  [ go names; python names; kotlin names; rust names; swift names; ocaml names ]
