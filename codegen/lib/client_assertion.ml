(* The client assertion's type and lifetime, from
   session/client-assertion-cases.json, for the Go, Python, TypeScript, Rust,
   Kotlin and Swift SDKs, each under the name its assertion module reads. The
   OCaml (ocaml_sdk/facts.ml), Haskell (haskell_sdk/constants.ml) and C#
   (csharp_sdk.ml's ProtocolTables) SDKs derive theirs in their own groups. *)

module T = Tables.Session_client_assertion_cases

let file = "session/client-assertion-cases.json"
let from_ = "protocol/specs/src/" ^ file

let type_about =
  "The grant's client_assertion_type for an assertion that is a JWT."

let lifetime_about =
  "How long after it is made an assertion is good for, in seconds."

let go (t : T.t) =
  let module G = Go_syntax in
  let constant name about value =
    G.Const
      (G.spec
         ~doc:(G.prose (name ^ " is " ^ String.uncapitalize_ascii about))
         name value)
  in
  {
    Output.path = "go/clientassertion_gen.go";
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
              constant "JWTBearer" type_about (G.Quoted t.assertion_type);
              constant "AssertionLifetimeSeconds" lifetime_about
                (G.Int t.lifetime_seconds);
            ];
        };
  }

let python (t : T.t) =
  let module P = Python_syntax in
  {
    Output.path = "python/sdk/src/xynolog/http/_client_assertion_facts.py";
    text =
      P.text
        {
          header = Banner.python_lines ~from_ __FILE__;
          doc = As_is "The client assertion's type and lifetime.";
          imports = [ [ P.From ("typing", [ "Final" ]) ] ];
          body =
            [
              P.assign "__all__"
                ~value:
                  (P.List
                     (P.items
                        [
                          P.item (P.Str "JWT_BEARER");
                          P.item (P.Str "LIFETIME_SECONDS");
                        ]));
              P.assign ~about:[ Prose type_about ] ~annotation:(P.Name "Final")
                ~value:(P.Str t.assertion_type) "JWT_BEARER";
              P.assign ~about:[ Prose lifetime_about ]
                ~annotation:(P.Name "Final") ~value:(P.Int t.lifetime_seconds)
                "LIFETIME_SECONDS";
            ];
        };
  }

let typescript (t : T.t) =
  let module S = Typescript_syntax in
  {
    Output.path = "typescript/core/src/client-assertion-facts.ts";
    text =
      S.text
        {
          banner = Banner.typescript_lines ~authority:[ from_ ] __FILE__;
          body =
            [
              S.const "JWT_BEARER" ~about:[ Doc type_about ]
                (S.Str t.assertion_type);
              S.const "LIFETIME_SECONDS" ~about:[ Doc lifetime_about ]
                (S.Int t.lifetime_seconds);
            ];
        };
  }

let rust (t : T.t) =
  let module R = Rust_syntax in
  let constant name about ty value =
    R.Const { doc = [ about ]; attrs = []; vis = Pub; name; ty; value }
  in
  {
    Output.path = "rust/http-transport/src/generated/client_assertion.rs";
    text =
      R.text
        ~header:(Banner.lines ~from_ __FILE__)
        [
          constant "JWT_BEARER" type_about R.str_ty (R.Str t.assertion_type);
          constant "LIFETIME_SECONDS" lifetime_about (R.named "u64")
            (R.Int t.lifetime_seconds);
        ];
  }

let kotlin (t : T.t) =
  let module K = Kotlin_syntax in
  let constant name about type_ value =
    K.property ~about:(K.Block about) ~visibility:K.Internal ~const:true
      ~type_:(K.Type type_) ~value:(K.Same_line value) name
  in
  Kotlin_sdk.table ~from_:file __FILE__ ~package:"xynolog.http"
    ~name:"ClientAssertionFacts" ~imports:[]
    [
      constant "JWT_BEARER" type_about "String" (K.Str t.assertion_type);
      constant "ASSERTION_LIFETIME_SECONDS" lifetime_about "Long"
        (K.Int t.lifetime_seconds);
    ]

let swift (t : T.t) =
  let module S = Swift_syntax in
  let constant name about value =
    ( S.Blank,
      {
        S.doc = Text.wrapped ~lead:"/// " ~width:100 about;
        modifiers = [];
        body =
          S.Property { var = false; name; type_ = None; value = Some value };
      } )
  in
  {
    Output.path = "swift/sdk/Sources/Xynolog/Generated/ClientAssertion.swift";
    text =
      S.print
        {
          S.banner = Banner.lines ~from_ __FILE__;
          imports = [ { S.module_ = "Foundation"; testable = false } ];
          decls =
            [
              constant "clientAssertionType" type_about
                (S.String t.assertion_type);
              constant "clientAssertionLifetimeSeconds" lifetime_about
                (S.Int t.lifetime_seconds);
            ];
        };
  }

let files ~root:_ (spec : Spec.t) =
  let t = spec.tables.session_client_assertion_cases in
  Ok [ go t; python t; typescript t; rust t; kotlin t; swift t ]
