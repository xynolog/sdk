(* How a [$ref] names its schema: a whole file, a table's record, or a member
   inside a file, written in place. *)

open Xynolog_codegen

let case name test = Alcotest.test_case name `Quick test
let request = "components/schemas/Request.json"

let schemas =
  let t = Hashtbl.create 4 in
  Hashtbl.replace t request
    (Fixture.written request
       (Author.schema ~type_:[ Object ]
          ~properties:
            [
              ("limit", Author.schema ~type_:[ Integer ] ~minimum:1. ());
              ("a/b", Author.schema ~type_:[ Boolean ] ());
              ( "names",
                Author.schema ~type_:[ Array ]
                  ~items:(Author.schema ~type_:[ String ] ())
                  () );
              ( "either",
                Author.schema
                  ~one_of:
                    [
                      Author.schema ~type_:[ String ] ();
                      Author.schema ~type_:[ Number ] ();
                    ]
                  () );
            ]
          ()));
  Hashtbl.replace t "components/schemas/Loop.json"
    (Fixture.written "components/schemas/Loop.json"
       (Author.schema ~type_:[ Object ]
          ~properties:
            [ ("self", Author.schema ~ref_:(Fixture.r "#/properties/self") ()) ]
          ()));
  Hashtbl.replace t "client/registry.json#/properties/types/0"
    (Fixture.written "client/registry.json"
       (Author.schema ~title:"Entry" ~type_:[ Object ] ()));
  t

let from_client target =
  { Decode.target; file = "client/types/Options.json"; pointer = "" }

let type_of = function
  | Some (Schema.Schema { type_ = Some [ t ]; _ }) -> Some t
  | _ -> None

let type_name =
  Alcotest.testable
    (fun f t ->
      Format.pp_print_string f
        (match t with
        | Schema.String -> "string"
        | Integer -> "integer"
        | Number -> "number"
        | Boolean -> "boolean"
        | Array -> "array"
        | Object -> "object"
        | Null -> "null"))
    ( = )

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])

let at target =
  type_of (Definitions.schema_at ~ids ~schemas (from_client target))

let refused target =
  match Definitions.schema_at ~ids ~schemas (from_client target) with
  | exception Definitions.Refused _ -> ()
  | _ -> Alcotest.failf "%s names a schema" target

let cases =
  [
    case "a member is the schema the pointer names in its file" (fun () ->
        Alcotest.(check (option type_name))
          "limit" (Some Integer)
          (at "../../components/schemas/Request.json#/properties/limit"));
    case "an escaped member name is unescaped" (fun () ->
        Alcotest.(check (option type_name))
          "a/b" (Some Boolean)
          (at "../../components/schemas/Request.json#/properties/a~1b"));
    case "a pointer walks through items and a branch" (fun () ->
        Alcotest.(check (option type_name))
          "names' items" (Some String)
          (at "../../components/schemas/Request.json#/properties/names/items");
        Alcotest.(check (option type_name))
          "either's second" (Some Number)
          (at "../../components/schemas/Request.json#/properties/either/oneOf/1"));
    case "a whole file is its schema" (fun () ->
        Alcotest.(check (option type_name))
          "Request" (Some Object)
          (at "../../components/schemas/Request.json"));
    case "a pointer at no member is refused" (fun () ->
        refused "../../components/schemas/Request.json#/properties/offset");
    case "a pointer past the schema is refused" (fun () ->
        refused "../../components/schemas/Request.json#/properties/limit/items");
    case "a pointer into a file there is none of is refused" (fun () ->
        refused "../../components/schemas/Missing.json#/properties/limit");
    case "a table's record is named by its title, not walked" (fun () ->
        let named key =
          if key = "client/registry.json#/properties/types/0" then Some "Entry"
          else None
        in
        match
          Definitions.referent ~ids ~named ~schemas
            (from_client "../registry.json#/properties/types/0")
        with
        | Some (Definitions.Named "Entry") -> ()
        | _ -> Alcotest.fail "the record is not named Entry");
    case "a member no table names is written in place" (fun () ->
        match
          Definitions.referent ~ids
            ~named:(fun _ -> None)
            ~schemas
            (from_client
               "../../components/schemas/Request.json#/properties/limit")
        with
        | Some (Definitions.In_place (key, s)) ->
            Alcotest.(check string)
              "its key" "components/schemas/Request.json#/properties/limit" key;
            Alcotest.(check (option type_name))
              "its schema" (Some Integer) (type_of (Some s))
        | _ -> Alcotest.fail "the member is not written in place");
  ]

let did = "KbDid.json"

let in_place_schemas =
  let t = Hashtbl.create 4 in
  Hashtbl.replace t did
    (Fixture.written did
       (Author.schema ~description:"A DID." ~type_:[ String ]
          ~pattern:"^did:web:\\S+$" ()));
  Hashtbl.replace t "Loop.json"
    (Fixture.written "Loop.json"
       (Author.schema ~type_:[ Array ]
          ~items:(Author.schema ~ref_:(Fixture.r "Loop.json") ())
          ()));
  t

let named key = if key = request then Some "Request" else None

let written schema =
  Schema_names.files_in_place ~ids ~schemas:in_place_schemas ~named ~places:true
    (Fixture.written "Health.json" schema)

let property name = function
  | Ok (Schema.Schema { properties = Some properties; _ }) ->
      List.assoc name properties
  | Ok _ -> Alcotest.fail "no properties"
  | Error message -> Alcotest.fail message

let description = function
  | Schema.Schema { description; _ } -> description
  | Schema.Boolean_schema _ -> None

let in_place_cases =
  [
    case "a file nothing names is written in place, described as said beside"
      (fun () ->
        let kb =
          property "kb"
            (written
               (Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "kb",
                        Author.schema ~ref_:(Fixture.r "KbDid.json")
                          ~description:"Its DID." () );
                    ]
                  ()))
        in
        Alcotest.(check (option type_name))
          "type" (Some Schema.String) (type_of (Some kb));
        Alcotest.(check (option string))
          "description" (Some "Its DID.") (description kb));
    case "a file written in place keeps its own description when none is said"
      (fun () ->
        Alcotest.(check (option string))
          "description" (Some "A DID.")
          (description
             (property "kb"
                (written
                   (Author.schema ~type_:[ Object ]
                      ~properties:
                        [
                          ("kb", Author.schema ~ref_:(Fixture.r "KbDid.json") ());
                        ]
                      ())))));
    case "a file a generation names stays a reference" (fun () ->
        match
          property "r"
            (written
               (Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "r",
                        Author.schema
                          ~ref_:(Fixture.r "components/schemas/Request.json")
                          () );
                    ]
                  ()))
        with
        | Schema.Schema { ref_ = Some _; _ } -> ()
        | _ -> Alcotest.fail "written in place");
    case "a constraint beside a reference is refused" (fun () ->
        match
          written
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ( "kb",
                     Author.schema ~ref_:(Fixture.r "KbDid.json") ~min_length:1
                       () );
                 ]
               ())
        with
        | Error _ -> ()
        | Ok _ -> Alcotest.fail "accepted");
    case "a file that reaches itself is refused" (fun () ->
        match written (Author.schema ~ref_:(Fixture.r "Loop.json") ()) with
        | Error _ -> ()
        | Ok _ -> Alcotest.fail "accepted");
  ]

(* A schema of the client's whose one member [m] is [member], each [$ref]
   written in Options.json, with each member of another schema written in its
   place, [recorded] naming records a table states. *)
let in_place ?(recorded = []) member =
  let s =
    Fixture.written "client/types/Options.json"
      (Author.schema ~type_:[ Object ] ~properties:[ ("m", member) ] ())
  in
  Definitions.members_in_place ~ids ~schemas ~recorded s

let member_of = function
  | Schema.Schema { properties = Some ps; _ } -> List.assoc_opt "m" ps
  | Schema.Boolean_schema _ | Schema.Schema _ -> None

let still_a_reference = function
  | Some (Schema.Schema { ref_ = Some _; _ }) -> ()
  | _ -> Alcotest.fail "the reference was written in its place"

let limit =
  Author.schema
    ~ref_:(Fixture.r "../../components/schemas/Request.json#/properties/limit")
    ()

let whole =
  [
    case "a member of another schema is written in its place" (fun () ->
        match member_of (in_place limit) with
        | Some
            (Schema.Schema { type_ = Some [ Integer ]; minimum = Some 1.; _ })
          ->
            ()
        | _ -> Alcotest.fail "m is not the integer limit is");
    case "a whole file stays a reference" (fun () ->
        still_a_reference
          (member_of
             (in_place
                (Author.schema
                   ~ref_:(Fixture.r "../../components/schemas/Request.json")
                   ()))));
    case "a reference to what the file defines stays a reference" (fun () ->
        still_a_reference
          (member_of
             (in_place
                (Author.schema
                   ~ref_:
                     (Fixture.r
                        "../../components/schemas/Request.json#/$defs/Members")
                   ()))));
    case "a record a table states stays a reference" (fun () ->
        still_a_reference
          (member_of
             (in_place
                ~recorded:
                  [ "components/schemas/Request.json#/properties/limit" ]
                limit)));
    case "a description beside a member written in place is what is said of it"
      (fun () ->
        match
          member_of
            (in_place
               (Author.schema
                  ~ref_:
                    (Fixture.r
                       "../../components/schemas/Request.json#/properties/limit")
                  ~description:"d" ()))
        with
        | Some
            (Schema.Schema
               { type_ = Some [ Integer ]; description = Some "d"; _ }) ->
            ()
        | _ -> Alcotest.fail "m is not the limit, described as d");
    case "a member that reaches itself in its place is refused" (fun () ->
        match
          in_place
            (Author.schema
               ~ref_:
                 (Fixture.r
                    "../../components/schemas/Loop.json#/properties/self")
               ())
        with
        | exception Definitions.Refused _ -> ()
        | _ -> Alcotest.fail "the member was written in place without end");
  ]

let () =
  Alcotest.run "definitions"
    [
      ("a $ref's schema", cases);
      ("files written in place", in_place_cases);
      ("members written in place", whole);
    ]
