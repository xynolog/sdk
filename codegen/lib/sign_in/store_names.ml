(* The names the sign-in store's contract (sign-in-store/README.md) gives its
   files, and the byte a Windows writer locks: the store's file, which each
   SDK gives its callers, since a caller that opens the launcher's store finds
   it by that name in the state home; and of the lock and its byte only what
   the SDK's own writer reads, so a writer that locks the whole file states
   neither. TypeScript's and Haskell's names are sign_in.ml's, and C#'s lock
   and byte its ProtocolTables' (csharp_sdk.ml). *)

let from_ = "protocol/specs/src/" ^ Contract.file
let offset (names : Contract.t) = int_of_string ("0x" ^ names.offset_high)

let document_about =
  "The store's file in the launcher's state home, beside its lock."

let lock_about = "The file every writer of the store locks, beside the store."

let offset_about =
  "The high word of the offset of the one byte of the lock a Windows writer \
   locks, far past anything a lock file holds; a writer that locks the whole \
   file holds it too."

let go (names : Contract.t) =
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
                ("SignInFile: " ^ document_about)
                "SignInFile" (G.Quoted names.document);
              constant
                ("signInLock: " ^ lock_about)
                "signInLock" (G.Quoted names.lock);
              constant
                ("signInLockOffsetHigh: " ^ offset_about)
                "signInLockOffsetHigh"
                (G.Hex (offset names));
            ];
        };
  }

let python (names : Contract.t) =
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
              "The names the sign-in store's contract gives its files, and the \
               byte a Windows\n\
               writer locks.";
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
              constant document_about "FILE_NAME" (P.Str names.document);
              constant lock_about "LOCK_NAME" (P.Str names.lock);
              constant offset_about "LOCK_OFFSET_HIGH" (P.Hex names.offset_high);
            ];
        };
  }

let kotlin (names : Contract.t) =
  let module K = Kotlin_syntax in
  let constant ~visibility about name type_ value =
    K.property ~about:(K.Block about) ~visibility ~const:true
      ~type_:(K.Type type_) ~value:(K.Same_line value) name
  in
  Kotlin_sdk.table ~from_:Contract.file __FILE__ ~package:"xynolog.signin"
    ~name:"SignInStoreNames" ~imports:[]
    [
      constant ~visibility:K.Public document_about "FILE_NAME" "String"
        (K.Str names.document);
      constant ~visibility:K.Internal lock_about "LOCK_NAME" "String"
        (K.Str names.lock);
      constant ~visibility:K.Internal offset_about "LOCK_OFFSET_HIGH" "Long"
        (K.Hex names.offset_high);
    ]

(* The Rust SDK's writer locks the whole lock file, named for the store's
   own path, so it names only the store's file. *)
let rust (names : Contract.t) =
  let module R = Rust_syntax in
  {
    Output.path = "rust/sdk/src/generated/sign_in_store_names.rs";
    text =
      R.text
        ~header:(Banner.lines ~from_ __FILE__)
        [
          R.Const
            {
              doc = [ document_about ];
              attrs = [];
              vis = Pub;
              name = "FILE_NAME";
              ty = R.str_ty;
              value = R.Str names.document;
            };
        ];
  }

(* The Swift SDK's store is made at a path its caller gives, which a caller
   that opens the launcher's store makes of stateDir and the store's file;
   its writer keeps no Windows lock, so it names the two files. *)
let swift (names : Contract.t) =
  let module S = Swift_syntax in
  let constant about name value =
    ( S.Blank,
      {
        S.doc = Text.wrapped ~lead:"/// " ~width:100 about;
        modifiers = [ "public" ];
        body =
          S.Property
            { var = false; name; type_ = None; value = Some (S.String value) };
      } )
  in
  {
    Output.path = "swift/sdk/Sources/Xynolog/Generated/SignInStoreNames.swift";
    text =
      S.print
        {
          S.banner = Banner.lines ~from_ __FILE__;
          imports = [ { S.module_ = "Foundation"; testable = false } ];
          decls =
            [
              constant document_about "signInFileName" names.document;
              constant lock_about "signInLockName" names.lock;
            ];
        };
  }

(* The C# SDK's store names its file in the directory its caller gives, and
   gives its callers that name on SignInStore. *)
let csharp (names : Contract.t) =
  let module C = Csharp_syntax in
  {
    Output.path = "csharp/sdk/src/Xynolog/Generated/SignInStoreNames.g.cs";
    text =
      C.text
        {
          header = Banner.lines ~from_ __FILE__;
          nullable = false;
          usings = [];
          namespace = "Xynolog.SignIn";
          decls =
            [
              C.Type
                {
                  attributes = [];
                  modifiers = [ Public; Sealed; Partial ];
                  kind = Class;
                  name = "SignInStore";
                  generics = [];
                  params = None;
                  base = None;
                  body =
                    Some
                      ( Spaced,
                        [
                          C.Documented
                            ( document_about,
                              C.Field
                                {
                                  modifiers = [ Public; Const ];
                                  type_ = T "string";
                                  name = "FileName";
                                  value = Some (Str names.document);
                                } );
                        ] );
                };
            ];
        };
  }

(* The OCaml SDK's writer locks with flock alone, so it names the two files;
   Sign_in_store gives its callers the store's. *)
let ocaml (names : Contract.t) =
  let module O = Ocaml_syntax in
  O.implementation ~path:"ocaml/sdk/lib/sign_in_store_names.ml"
    ~banner:(Banner.ocaml ~from_:Contract.file __FILE__)
    [
      O.let_ "document" (O.string names.document);
      O.let_ "lock" (O.string names.lock);
    ]

let files names =
  [
    go names;
    python names;
    kotlin names;
    rust names;
    swift names;
    csharp names;
    ocaml names;
  ]
