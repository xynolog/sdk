(* The surface test's calls: what [Surface.Methods] makes of each parameter a
   method takes, and what the Python writer writes of each method. *)

open Xynolog_codegen
module D = Definitions
module M = Surface.Methods
module S = Tables.Client_surface

let case name test = Alcotest.test_case name `Quick test

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])
let file name = "components/schemas/" ^ name ^ ".json"

let decoded =
  let t = Hashtbl.create 4 in
  List.iter
    (fun (name, schema) ->
      Hashtbl.replace t (file name) (Fixture.written (file name) schema))
    [
      ( "Filters",
        Author.schema ~type_:[ Object ]
          ~properties:
            [
              ("limit", Author.schema ~type_:[ Integer ] ());
              ("entityType", Author.schema ~type_:[ String ] ());
            ]
          () );
      ( "Command",
        Author.schema ~type_:[ Object ]
          ~properties:[ ("tag", Author.schema ~type_:[ String ] ()) ]
          ~required:[ "tag" ] () );
      ( "Listing",
        Author.schema ~type_:[ Object ]
          ~properties:
            [
              ( "response",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("tags", Author.schema ~type_:[ String ] ());
                      ("next", Author.schema ~type_:[ String ] ());
                    ]
                  ~required:[ "tags" ] () );
              ("command", Author.schema ~ref_:(Fixture.r "./Command.json") ());
            ]
          ~required:[ "response" ] () );
      ("JobComplete", Author.schema ~type_:[ Object ] ());
    ];
  t

let named f = if Hashtbl.mem decoded f then Some (D.stem f) else None
let view = D.view ~ids ~named ~schemas:decoded ~referred:(fun _ -> false)
let schema name = view ~at:None (Hashtbl.find decoded (file name))

let definitions =
  { D.names = [ "Filters"; "Command"; "Listing"; "JobComplete" ]; schema }

let reference target : S.schema =
  Reference
    {
      ref = { Decode.target; file = "client/surface.json"; pointer = "" };
      type_arguments = None;
    }

let value ?(required = true) parameter schema : S.parameters_item =
  Value
    { parameter; schema = Some schema; required; absent = None; refused = None }

let handed parameter handed : S.parameters_item =
  Handed
    {
      parameter;
      handed;
      schema = reference "../components/schemas/Command.json";
    }

let callback ?(required = false) parameter : S.parameters_item =
  Callback
    {
      parameter;
      calls = reference "../components/schemas/Command.json";
      returns = None;
      required;
    }

let row ?(shape = S.Promise) ?returns method_ parameters : S.methods_item =
  {
    method_;
    shape;
    via = Request { request = "a:b" };
    parameters;
    returns;
    cases = [];
  }

let methods rows =
  M.methods ~ids ~view:(view ~at:None)
    ~schemas:
      {
        M.named = schema;
        defined = (fun name -> List.mem name definitions.names);
      }
    [ { namespace = "frame"; docs = "d"; methods = rows } ]

let taken rows =
  match methods rows with
  | [ { parameters = [ p ]; _ } ] -> p.taken
  | _ -> Alcotest.fail "not one method of one parameter"

let refused f =
  match f () with
  | exception D.Refused _ -> ()
  | _ -> Alcotest.fail "wrote what it should refuse"

let derived =
  [
    case "an object none of whose members is required is spread" (fun () ->
        match
          taken
            [
              row "list"
                [
                  value ~required:false "filters"
                    (reference "../components/schemas/Filters.json");
                ];
            ]
        with
        | M.Spread { owner = "Filters"; members } ->
            Alcotest.(check (list string))
              "its members" [ "limit"; "entityType" ] (List.map fst members)
        | _ -> Alcotest.fail "filters is not spread");
    case "an object a member of which is required is one value" (fun () ->
        match
          taken
            [
              row "add"
                [
                  value "command"
                    (reference "../components/schemas/Command.json");
                ];
            ]
        with
        | M.Value
            { view = D.Ref { name = "Command"; _ }; at = None; always = true }
          ->
            ()
        | _ -> Alcotest.fail "command is not the one value Command");
    case "a member of a schema is stated where it is" (fun () ->
        match
          taken
            [
              row "add"
                [
                  value "type"
                    (reference
                       "../components/schemas/Command.json#/properties/tag");
                ];
            ]
        with
        | M.Value { at = Some ("Command", "tag"); always = true; _ } -> ()
        | _ -> Alcotest.fail "type is not Command's tag");
    case "a member of an object stated in place is that object's" (fun () ->
        let at member =
          match
            taken
              [
                row "add"
                  [
                    value member
                      (reference
                         ("../components/schemas/Listing.json#/properties/response/properties/"
                        ^ member));
                  ];
              ]
          with
          | M.Value { at; always; _ } -> (at, always)
          | _ -> Alcotest.failf "%s is not one value" member
        in
        Alcotest.(check (pair (option (pair string string)) bool))
          "one it always has"
          (Some ("ListingResponse", "tags"), true)
          (at "tags");
        Alcotest.(check (pair (option (pair string string)) bool))
          "one it may lack"
          (Some ("ListingResponse", "next"), false)
          (at "next"));
    case "a scalar the table states is a value stated nowhere else" (fun () ->
        match
          taken
            [
              row "wait"
                [
                  value ~required:false "ms"
                    (Scalar
                       {
                         type_ = Integer;
                         minimum = Some 0;
                         maximum = Some 9007199254740991;
                         format = None;
                         description = "d";
                       });
                ];
            ]
        with
        | M.Value
            {
              view = D.Node { type_ = Some (D.One Integer); _ };
              at = None;
              always = true;
            } ->
            ()
        | _ -> Alcotest.fail "ms is not an integer stated alone");
    case "a thing the caller made is handed, as the component it is made of"
      (fun () ->
        match methods [ row "claim" [ handed "worker" "worker" ] ] with
        | [
         {
           parameters =
             [
               {
                 name = "worker";
                 required = true;
                 taken =
                   M.Handed
                     {
                       handed = "worker";
                       made_of =
                         { view = D.Ref { name = "Command"; _ }; at = None; _ };
                     };
               };
             ];
           _;
         };
        ] ->
            ()
        | _ -> Alcotest.fail "worker is not handed");
    case "a callback is no argument" (fun () ->
        match taken [ row "poll" [ callback "onStatus" ] ] with
        | M.Callback _ -> ()
        | _ -> Alcotest.fail "onStatus is an argument");
    case "a callback a caller must give is refused" (fun () ->
        refused (fun () ->
            methods [ row "poll" [ callback ~required:true "onStatus" ] ]));
    case "a delegation that ends with anything but the job is refused"
      (fun () ->
        let delegates returns =
          methods [ row ~shape:Delegation ?returns "delegate" [] ]
        in
        ignore
          (delegates
             (Some (reference "../components/schemas/JobComplete.json")));
        refused (fun () -> delegates None);
        refused (fun () ->
            delegates (Some (reference "../components/schemas/Command.json"))));
    case "a reference into a schema at no member of it is refused" (fun () ->
        List.iter
          (fun pointer ->
            refused (fun () ->
                methods
                  [
                    row "add"
                      [
                        value "tag"
                          (reference ("../components/schemas/" ^ pointer));
                      ];
                  ]))
          [
            "Command.json#/properties/tag/enum";
            "Command.json#/properties/colour";
            "Command.json#/properties/tag/properties/colour";
            "Listing.json#/properties/response/properties/colour";
            "Listing.json#/properties/command/properties/tag";
          ]);
  ]

let contains ~sub text =
  let n = String.length sub and m = String.length text in
  let rec go i = i + n <= m && (String.sub text i n = sub || go (i + 1)) in
  go 0

let python rows =
  (Surface.Python.file ~kinds:[]
     (Typing.make definitions ~roots:definitions.names ~identifiers:[])
     (methods rows))
    .Output.text

let has code sub =
  if not (contains ~sub code) then Alcotest.failf "no %S in:\n%s" sub code

let tag = reference "../components/schemas/Command.json#/properties/tag"
let filters = reference "../components/schemas/Filters.json"

let written =
  [
    case "each argument is given by its keyword, read as its type" (fun () ->
        let code = python [ row "addEntityType" [ value "type" tag ] ] in
        has code "STR: Final = TypeAdapter[str](str)";
        has code
          {|return client.frame.add_entity_type(type=given(args, "type", STR))|});
    case "a keyword takes an underscore after it" (fun () ->
        has
          (python [ row "copy" [ value "from" tag ] ])
          {|client.frame.copy(from_=given(args, "from", STR))|});
    case "an optional argument a case may leave out is maybe given" (fun () ->
        has
          (python [ row "files" [ value ~required:false "dirPath" tag ] ])
          {|dir_path=maybe(args, "dirPath", STR)|});
    case "a spread argument is given member by member" (fun () ->
        let code =
          python
            [
              row ~shape:Cache "resources"
                [ value ~required:false "filters" filters ];
            ]
        in
        has code {|limit=member(args, "filters", "limit", INT)|};
        has code {|entity_type=member(args, "filters", "entityType", STR)|});
    case "a thing the caller made is made by the helper of its name" (fun () ->
        let code = python [ row "claim" [ handed "with" "worker" ] ] in
        has code "COMMAND: Final = TypeAdapter[Command](Command)";
        has code {|client.frame.claim(with_=worker(args, "with", COMMAND))|};
        has code ", maybe, member, worker\n");
    case "two arguments Python names alike are refused" (fun () ->
        refused (fun () ->
            python [ row "add" [ value "aB" tag; value "a_b" tag ] ]));
    case "a query is read fresh" (fun () ->
        has
          (python [ row ~shape:Cache "resource" [ value "type" tag ] ])
          "return fresh(client.frame.resource(");
    case "a worker's claims are read for their first" (fun () ->
        has
          (python [ row ~shape:Claims "claim" [] ])
          "return anext(client.frame.claim())");
    case "a signal returns nothing" (fun () ->
        let code = python [ row ~shape:Signal "click" [] ] in
        has code "    client.frame.click()\n    return None");
    case "a channel's events are its first payload's, in EVENTS" (fun () ->
        let code = python [ row ~shape:Events "queued" [] ] in
        has code "return first_payload(client.frame.queued())";
        has code {|("frame", "queued"): frame_queued,|});
    case "a promise is awaited as it is" (fun () ->
        has (python [ row "status" [] ]) "return client.frame.status()");
  ]

let () =
  Alcotest.run "surface"
    [ ("the methods' parameters", derived); ("python's calls", written) ]
