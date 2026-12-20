(* Whether an SDK declares a member of the client surface's [modules]
   (specs/src/client/surface.json), by the name its language gives it, as
   the surface's $comment states: a [function] spelled by the language's
   convention, a [reader] as a function but [get] and its name in
   TypeScript, a [type] as the table spells it, a [constant] in capitals with
   underscores but as a function in Go and C#, as the table spells it in
   Swift and Haskell and in lowercase with underscores in OCaml, and a
   member's [named] in place of the rule for the SDK it names. A member counts as declared where a public
   declaration in the SDK's own sources names it, wherever the SDK keeps it;
   a test's, an example's or a conformance driver's never counts. *)

open Xynolog_codegen
module Sdk = Coverage_sdk
module Surface = Tables.Client_surface

type kind = Reader | Function | Type | Constant

(* ---- What each SDK calls a member ---- *)

let pascal = String.capitalize_ascii

let spelled sdk kind member =
  match (kind, sdk) with
  | Reader, Sdk.Typescript -> "get" ^ pascal member
  | (Reader | Function), (Sdk.Typescript | Kotlin | Swift | Haskell) -> member
  | (Reader | Function), (Python | Rust | Ocaml) -> Text.snake member
  | (Reader | Function), (Go | Csharp) -> pascal member
  | Type, Ocaml -> Text.snake member
  | Type, _ -> member
  | Constant, (Go | Csharp) -> pascal member
  | Constant, (Swift | Haskell) -> member
  | Constant, Ocaml -> Text.snake member
  | Constant, (Typescript | Python | Rust | Kotlin) -> Text.upper_snake member

(* The names a declaration may give the member: C# names a function that
   is awaited with [Async] after it. *)
let names sdk kind member named =
  let name =
    match List.assoc_opt (Sdk.name sdk) named with
    | Some name -> name
    | None -> spelled sdk kind member
  in
  match (sdk, kind) with
  | Sdk.Csharp, (Function | Reader) -> [ name; name ^ "Async" ]
  | _ -> [ name ]

(* ---- Where each SDK keeps its own sources ---- *)

let sources = function
  | Sdk.Typescript ->
      ( List.map
          (fun p -> "typescript/" ^ p ^ "/src")
          [ "core"; "sdk"; "http-transport"; "observability"; "react-ui" ],
        [ ".ts"; ".tsx" ] )
  | Python -> ([ "python/sdk/src/xynolog" ], [ ".py" ])
  | Go -> ([ "go" ], [ ".go" ])
  | Rust -> ([ "rust/sdk/src"; "rust/http-transport/src" ], [ ".rs" ])
  | Kotlin ->
      ( [ "kotlin/sdk/src/main/kotlin"; "kotlin/sdk/src/generated/kotlin" ],
        [ ".kt" ] )
  | Swift -> ([ "swift/sdk/Sources" ], [ ".swift" ])
  | Csharp -> ([ "csharp/sdk/src" ], [ ".cs" ])
  | Haskell ->
      (* What src re-exports may be declared under internal. *)
      ( [ "haskell/sdk/src"; "haskell/sdk/internal"; "haskell/sdk/generated" ],
        [ ".hs" ] )
  | Ocaml -> ([ "ocaml/sdk/lib" ], [ ".mli"; ".ml" ])

(* A directory or file of no SDK's public surface: a test's, a fixture's, an
   example's or a conformance driver's. *)
let excluded name =
  List.mem name
    [
      "__tests__";
      "tests";
      "test";
      "Tests";
      "testdata";
      "conformance";
      "examples";
      "node_modules";
      "dist";
      "_build";
    ]
  || String.ends_with ~suffix:"_test.go" name
  || String.ends_with ~suffix:".test.ts" name
  || String.ends_with ~suffix:".test.tsx" name

let rec files root dir extensions =
  let full = Filename.concat root dir in
  if not (Sys.file_exists full) then
    failwith ("module declarations: the checkout has no " ^ dir);
  Sys.readdir full |> Array.to_list |> List.sort compare
  |> List.concat_map (fun name ->
      let path = Filename.concat dir name in
      if excluded name then []
      else if Sys.is_directory (Filename.concat root path) then
        files root path extensions
      else if
        List.exists (fun suffix -> String.ends_with ~suffix name) extensions
      then [ path ]
      else [])

(* OCaml exports what a module's interface states, and every top-level value
   of a module without one. *)
let ocaml_exported root paths =
  List.filter
    (fun path ->
      Filename.check_suffix path ".mli"
      || not
           (Sys.file_exists
              (Filename.concat root (Filename.chop_suffix path ".ml" ^ ".mli"))))
    paths

let read root path =
  In_channel.with_open_bin (Filename.concat root path) In_channel.input_all

let text root sdk =
  let dirs, extensions = sources sdk in
  let paths = List.concat_map (fun dir -> files root dir extensions) dirs in
  let paths = if sdk = Sdk.Ocaml then ocaml_exported root paths else paths in
  String.concat "\n" (List.map (fun p -> "\n" ^ read root p) paths)

(* ---- What a public declaration is ---- *)

(* A declaration on a line that opens with [keyword] once its indent is
   gone, naming [name] after one of [befores]. *)
let on_lines ~keyword ~befores text name =
  List.exists
    (fun line ->
      let line = String.trim line in
      String.starts_with ~prefix:keyword line
      && Contracts.any (" " ^ line) (Contracts.plain befores) name)
    (String.split_on_char '\n' text)

let declares sdk text name =
  match sdk with
  | Sdk.Typescript ->
      Contracts.any text
        (Contracts.plain
           [
             "export function ";
             "export async function ";
             "export function* ";
             "export const ";
             "export let ";
             "export class ";
             "export abstract class ";
             "export interface ";
             "export type ";
             "export enum ";
           ])
        name
  | Python ->
      Contracts.any text
        ([ ("\ndef ", "("); ("\ndef ", "["); ("\nasync def ", "(") ]
        @ [ ("\nasync def ", "["); ("\ntype ", " ") ]
        @ [ ("\nclass ", "("); ("\nclass ", ":"); ("\nclass ", "[") ]
        @ [ ("\n", " ="); ("\n", ": ") ])
        name
  | Go ->
      Contracts.any text
        [
          ("\nfunc ", "(");
          ("\nfunc ", "[");
          ("\ntype ", " ");
          ("\ntype ", "[");
          ("\nvar ", " ");
          ("\nconst ", " ");
          ("\n\t", " =");
          ("\n\t", " Type =");
        ]
        name
  | Rust ->
      on_lines ~keyword:"pub"
        ~befores:
          [
            " fn ";
            " struct ";
            " enum ";
            " type ";
            " trait ";
            " const ";
            " static ";
          ]
        text name
  | Kotlin ->
      on_lines ~keyword:"public"
        ~befores:
          [
            " fun ";
            "> ";
            ".";
            " val ";
            " class ";
            " interface ";
            " object ";
            " typealias ";
          ]
        text name
  | Swift ->
      on_lines ~keyword:"public"
        ~befores:
          [
            " func ";
            " var ";
            " let ";
            " struct ";
            " enum ";
            " class ";
            " protocol ";
            " actor ";
            " typealias ";
          ]
        text name
  | Csharp ->
      on_lines ~keyword:"public"
        ~befores:
          [
            " class ";
            " record ";
            " interface ";
            " struct ";
            " enum ";
            " delegate ";
          ]
        text name
      || List.exists
           (fun line ->
             let line = String.trim line in
             String.starts_with ~prefix:"public" line
             && Contracts.any line
                  [ (" ", "("); (" ", "<"); (" ", " ="); (" ", " {") ]
                  name)
           (String.split_on_char '\n' text)
  | Haskell ->
      Contracts.any text
        (* One signature may name several: [isTag, isComment :: ...]. *)
        ([ ("\n", " ::"); ("\n", ","); (", ", ","); (", ", " ::") ]
        @ [ ("\npattern ", " ") ]
        @ Contracts.plain [ "\ndata "; "\nnewtype "; "\ntype "; "\nclass " ])
        name
  | Ocaml ->
      Contracts.any text
        [
          ("\nval ", " :");
          ("\nlet ", " ");
          ("\ntype ", " ");
          ("\ntype ", "\n");
          ("\nmodule ", " ");
        ]
        name
      ||
      (* A type a module of its own name holds, as OCaml names one. *)
      Contracts.any text [ ("\nmodule ", " ") ] (String.capitalize_ascii name)

(* ---- What is said of a fault ---- *)

(* The file that makes public what an SDK says of a fault, and the texts by
   which it does. A name alone does not hold it: the generated types of C#,
   Kotlin and Swift have a public member of the same name, and an internal
   module's signature reads as an exported one's in Haskell. *)
let says_a_fault = function
  | Sdk.Typescript ->
      ( "typescript/core/src/index.ts",
        [ "export { said } from './fault-said';" ] )
  | Python -> ("python/sdk/src/xynolog/required.py", [ {|"said"|} ])
  | Go -> ("go/api/faultsaid_gen.go", [ "\nfunc (f Fault) String() string {" ])
  | Rust ->
      ( "rust/sdk/src/generated/fault_said.rs",
        [ "\nimpl fmt::Display for Fault {" ] )
  | Kotlin ->
      ( "kotlin/sdk/src/generated/kotlin/xynolog/bus/FaultSaid.kt",
        [ "\npublic fun Fault.said(): String" ] )
  | Swift ->
      ( "swift/sdk/Sources/Xynolog/Generated/FaultSaid.swift",
        [ "\nextension Fault {"; "\n  public var said: String {" ] )
  | Csharp ->
      ( "csharp/sdk/src/Xynolog/Generated/FaultSaid.g.cs",
        [
          "\npublic static class Refusals";
          "\n    public static string Said(this Fault fault)";
        ] )
  | Haskell ->
      ( "haskell/sdk/public-api.json",
        [
          {|"Xynolog.Refusals": {
      "types": {},
      "values": {
        "said": |};
        ] )
  | Ocaml ->
      ("ocaml/sdk/public-api.json", [ {|"path": "Xynolog.Refusals.said"|} ])

(* Each SDK that does not make public what it says of a fault: the SDK, the
   file that would, and the text it lacks. *)
let unsaid ~root =
  List.concat_map
    (fun sdk ->
      let path, texts = says_a_fault sdk in
      let file = read root path in
      List.filter_map
        (fun text ->
          if Contracts.find file 0 text <> None then None
          else Some (sdk, path, text))
        texts)
    Sdk.all

(* ---- The members ---- *)

let member :
    Surface.modules_item_members_item -> kind * string * (string * string) list
    = function
  | Reader m -> (Reader, m.member, [])
  | Function m -> (Function, m.member, Option.value m.named ~default:[])
  | Type m -> (Type, m.member, Option.value m.named ~default:[])
  | Constant m -> (Constant, m.member, Option.value m.named ~default:[])

(* Each member of each module an SDK is not recorded as lacking, and that it
   does not declare: the SDK, the module, the member and the names looked
   for. *)
let absences ~root ~(lacks : Sdk.t -> string -> string option -> bool)
    (surface : Surface.t) =
  List.concat_map
    (fun sdk ->
      let text = text root sdk in
      List.concat_map
        (fun (m : Surface.modules_item) ->
          if lacks sdk m.module_ None then []
          else
            List.filter_map
              (fun item ->
                let kind, name, named = member item in
                let looked = names sdk kind name named in
                if
                  lacks sdk m.module_ (Some name)
                  || List.exists (declares sdk text) looked
                then None
                else Some (sdk, m.module_, name, looked))
              m.members)
        surface.modules)
    Sdk.all
