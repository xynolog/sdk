open Xynolog_codegen
module Shape = Required.Shape
module Table = Cache_refresh.Table

let case name test = Alcotest.test_case name `Quick test
let file = "client/refresh.json"

(* ── The context: components, shapes, channels, operations and GETs ───── *)

let schema name schema =
  let file = "components/schemas/" ^ name ^ ".json" in
  (name, file, Fixture.written file schema)

let components =
  [
    schema "Thing"
      (Author.schema ~type_:[ Object ]
         ~properties:
           [
             ( "items",
               Author.schema ~type_:[ Array ]
                 ~items:(Author.schema ~ref_:(Fixture.r "./Item.json") ())
                 () );
             ("inner", Author.schema ~ref_:(Fixture.r "./Inner.json") ());
             ("label", Author.schema ~type_:[ String ] ());
             ("count", Author.schema ~type_:[ Integer ] ());
             ( "loose",
               Author.schema ~type_:[ Object ]
                 ~properties:[ ("deep", Author.schema ~type_:[ String ] ()) ]
                 () );
           ]
         ~required:[ "items" ] ());
    schema "Inner"
      (Author.schema ~type_:[ Object ]
         ~properties:
           [
             ( "names",
               Author.schema ~type_:[ Array ]
                 ~items:(Author.schema ~type_:[ String ] ())
                 () );
           ]
         ~required:[ "names" ] ());
    schema "Item" (Author.schema ~type_:[ Object ] ());
    schema "Both"
      (Author.schema ~type_:[ Object ]
         ~properties:
           [
             ("a", Author.schema ~type_:[ String ] ());
             ("b", Author.schema ~type_:[ String ] ());
           ]
         ~required:[ "a"; "b" ] ());
  ]

let object_of members = Shape.Shape { Shape.empty with members }

let shapes =
  [
    ( "Event",
      object_of
        [
          ("resourceId", Shape.Ref "ResourceId");
          ("annotationId", Shape.Ref "AnnotationId");
          ("annotation", Shape.Ref "Annotation");
          ("conversationId", Shape.Ref "ConversationId");
          ("runId", Shape.Ref "RunId");
          ("payload", object_of []);
          ("plain", object_of []);
        ] );
    ("Annotation", object_of [ ("id", Shape.Ref "AnnotationId") ]);
    ("Payload", object_of [ ("annotationId", Shape.Ref "AnnotationId") ]);
    ( "Told",
      object_of
        [
          ("conversationId", Shape.Ref "ConversationId");
          ("runId", Shape.Ref "RunId");
        ] );
    ("Wrapped", Shape.Shape { Shape.empty with all_of = [ Shape.Ref "Event" ] });
    ( "Restated",
      Shape.Shape
        {
          Shape.empty with
          all_of =
            [
              Shape.Ref "Event";
              object_of [ ("resourceId", Shape.Ref "AnnotationId") ];
            ];
        } );
  ]

let channel ?payload ?(enriched = false) ?stream ?(scoped = false)
    ?(passing = false) ?(event = "Event") () =
  { Table.event = Shape.Ref event; payload; enriched; stream; scoped; passing }

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])

let context =
  {
    Table.requests = [ "demo:get-requested" ];
    reads = [ "GET /things" ];
    channels =
      [
        ( "demo:changed",
          channel ~payload:"Payload" ~enriched:true ~stream:Resource
            ~scoped:true () );
        ("demo:said", channel ~passing:true ());
        ( "demo:added",
          channel ~payload:"Payload" ~stream:Vocabulary ~scoped:true () );
        ("demo:named", channel ~payload:"Payload" ~stream:Principal ());
        ("demo:told", channel ~payload:"Told" ~stream:Conversation ());
        ("demo:wrapped", channel ~event:"Wrapped" ());
        ("demo:restated", channel ~event:"Restated" ());
        ("bus:resume-gap", channel ~passing:true ());
      ];
    shapes;
    components;
    ids;
  }

(* ── The table ─────────────────────────────────────────────────────────── *)

let thing = "../components/schemas/Thing.json"

module R = Tables.Client_refresh

let query ?per ?asks ?reads ?(persisted = false) ?(docs = "Docs.") ~value name :
    R.queries_item =
  let persisted = if persisted then Some () else None
  and value = Fixture.r value in
  match (asks, reads) with
  | Some asks, None ->
      Asks { R.name; per; asks; persisted; value = { ref = value }; docs }
  | None, Some reads ->
      Reads { R.name; per; reads; persisted; value = { ref = value }; docs }
  | Some _, Some _ | None, None -> invalid_arg "a query asks or reads"

let names ?resource ?annotation ?conversation ?run () =
  { R.resource; annotation; conversation; run }

(* A row on the channel [on]. *)
let row ?when_ ?reach ?names ?carries ?refetches ?writes ?removes
    ?(docs = "Docs.") on : R.refresh_item =
  On { R.on; when_; reach; names; carries; refetches; writes; removes; docs }

(* The row of the stream's [stream]. *)
let stream ?reach ?refetches ?(docs = "Docs.") stream : R.refresh_item =
  Stream { R.stream; reach; refetches; docs }

let queries =
  [
    query "thing" ~per:R.Resource ~asks:"demo:get-requested" ~persisted:true
      ~value:thing ~docs:"A thing.";
    query "items" ~per:R.Resource ~reads:"GET /things"
      ~value:(thing ^ "#/properties/items")
      ~docs:"Its items.";
    query "names" ~asks:"demo:get-requested"
      ~value:(thing ^ "#/properties/inner/properties/names")
      ~docs:"Names.";
  ]

let reopened = stream R.Reopened ~reach:R.Held ~refetches:[ "thing"; "names" ]

let unreadable =
  stream R.Unreadable ~reach:R.Held ~refetches:[ "thing"; "items"; "names" ]

let enriched =
  row "demo:changed" ~when_:R.Enriched
    ~names:(names ~resource:"resourceId" ~annotation:"annotation.id" ())
    ~carries:"annotation" ~writes:[ "items" ] ~refetches:[ "thing" ]
    ~docs:"It changed, and says how."

let unenriched =
  row "demo:changed" ~when_:R.Unenriched
    ~names:(names ~resource:"resourceId" ~annotation:"payload.annotationId" ())
    ~refetches:[ "items"; "thing" ] ~docs:"It changed."

let said = row "demo:said" ~refetches:[ "names" ] ~docs:"Something was said."
let rows = [ reopened; unreadable; enriched; unenriched; said ]
let table ?(queries = queries) refresh = { R.comment = "c"; queries; refresh }

(* [t] as client/refresh.json holds it. *)
let derive t = Table.derive context (R.stamp Fixture.stamping file "" t)

let derived t =
  match derive t with
  | Ok t -> t
  | Error errors ->
      Alcotest.fail
        (String.concat "\n" (List.map Decode.error_to_string errors))

let refuses t expected () =
  match derive t with
  | Ok _ ->
      Alcotest.failf "expected the refusals\n  %s\nand none came"
        (String.concat "\n  " expected)
  | Error errors ->
      Alcotest.(check (list string))
        "refusals"
        (List.map (fun e -> file ^ ": " ^ e) expected)
        (List.map Decode.error_to_string errors)

(* ── What the table derives ────────────────────────────────────────────── *)

let rec value_type : Table.value_type -> string = function
  | Component name -> name
  | List t -> "[" ^ value_type t ^ "]"
  | Text -> "text"

let per = Option.fold ~none:"whole" ~some:R.per_value
let way = function None -> "-" | Some names -> String.concat "." names

let row_summary (r : Table.row) =
  String.concat " "
    [
      (match r.when_ with
      | Some Enriched -> "enriched"
      | Some Unenriched -> "unenriched"
      | None -> "-");
      (match r.reach with Subject -> "subject" | Held -> "held");
      String.concat " " (List.map (fun (_, w) -> way w) r.names);
      way r.carries;
      String.concat "," r.refetches;
      String.concat "," r.writes;
      String.concat "," r.removes;
    ]

let trigger_summary (t : Table.trigger) =
  ( t.name,
    (match t.kind with
    | Reopened -> "reopened"
    | Unreadable -> "unreadable"
    | Channel { scoped = true } -> "scoped channel"
    | Channel { scoped = false } -> "channel"),
    t.docs,
    List.map row_summary t.rows )

(* The rows of a table whose one query is [thing]. *)
let alone =
  [
    stream R.Reopened ~reach:R.Held ~refetches:[ "thing" ];
    stream R.Unreadable ~reach:R.Held ~refetches:[ "thing" ];
  ]

let query_value ?per:(p = R.Resource) ?(persisted = false) member =
  table
    ~queries:
      [
        query "thing" ~per:p ~asks:"demo:get-requested" ~persisted
          ~value:(thing ^ member);
      ]
    alone

let values_of member =
  match (derived (query_value member)).queries with
  | [ q ] -> (q.value.component, q.value.members, value_type q.value.type_)
  | _ -> Alcotest.fail "one query"

let values =
  [
    case "each query, its key, whether it is kept, and its value" (fun () ->
        Alcotest.(check (list (pair string (pair string (pair bool string)))))
          "queries"
          [
            ("thing", ("resource", (true, "Thing  Thing")));
            ("items", ("resource", (false, "Thing items [Item]")));
            ("names", ("whole", (false, "Thing inner.names [text]")));
          ]
          (List.map
             (fun (q : Table.query) ->
               ( q.name,
                 ( per q.per,
                   ( q.persisted,
                     String.concat " "
                       [
                         q.value.component;
                         String.concat "." q.value.members;
                         value_type q.value.type_;
                       ] ) ) ))
             (derived (table rows)).queries));
    case "a value within an inline member" (fun () ->
        Alcotest.(check (triple string (list string) string))
          "value"
          ("Thing", [ "loose"; "deep" ], "text")
          (values_of "#/properties/loose/properties/deep"));
    case "a value that is text" (fun () ->
        Alcotest.(check (triple string (list string) string))
          "value"
          ("Thing", [ "label" ], "text")
          (values_of "#/properties/label"));
    case "a value that names no component is refused"
      (refuses
         (table
            ~queries:
              [
                query "thing" ~asks:"demo:get-requested"
                  ~value:"../components/schemas/Other.json";
              ]
            alone)
         [
           "/queries/0/value/$ref: names ../components/schemas/Other.json, \
            which is no component";
         ]);
    case "a value that is not named member by member is refused"
      (refuses (query_value "#/items")
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/items, which is neither a \
            component nor a member within one, named member by member \
            (#/properties/...)";
         ]);
    case "a value that names a member not there is refused"
      (refuses
         (query_value "#/properties/nope")
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/properties/nope, and Thing has \
            no member nope";
         ]);
    case "a value that steps through what is not a member is refused"
      (refuses
         (query_value "#/definitions/items")
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/definitions/items, which is \
            neither a component nor a member within one, named member by \
            member (#/properties/...)";
         ]);
    case
      "a value that names a member not within a component a member refers to \
       is refused"
      (refuses
         (query_value "#/properties/inner/properties/nope")
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/properties/inner/properties/nope, \
            and Inner has no member nope";
         ]);
    case "a persisted value that is one of what its holder requires is refused"
      (refuses
         (table
            ~queries:
              [
                query "thing" ~asks:"demo:get-requested" ~persisted:true
                  ~value:"../components/schemas/Both.json#/properties/a";
              ]
            alone)
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Both.json#/properties/a, and Both requires \
            a, b: a persisted query's value is a member only where it is all \
            its holder requires";
         ]);
    case "a value that names a member not within an inline one is refused"
      (refuses
         (query_value "#/properties/loose/properties/nope")
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/properties/loose/properties/nope, \
            and Thing.loose has no member nope";
         ]);
    case "a value of no type the writers write is refused"
      (refuses
         (query_value "#/properties/count")
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/properties/count, which is of no \
            type the writers write: a component, a list of one, or text";
         ]);
    case "a persisted query per conversation, or per run, is refused" (fun () ->
        List.iter
          (fun per ->
            refuses
              (query_value ~per ~persisted:true "#/properties/items")
              [
                Printf.sprintf
                  "/queries/0/persisted: is true of a query per %s, which is \
                   not kept"
                  (R.per_value per);
              ]
              ())
          [ R.Conversation; R.Conversation_run ]);
    case "a persisted value that is all its holder requires" (fun () ->
        ignore (derived (query_value ~persisted:true "#/properties/items")));
    case "a persisted value that is not all its holder requires is refused"
      (refuses
         (query_value ~persisted:true "#/properties/inner/properties/names")
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/properties/inner/properties/names, \
            and Thing requires items: a persisted query's value is a member \
            only where it is all its holder requires";
         ]);
    case "a persisted value within what requires nothing is refused"
      (refuses
         (query_value ~persisted:true "#/properties/loose/properties/deep")
         [
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/properties/loose/properties/deep, \
            and Thing requires items: a persisted query's value is a member \
            only where it is all its holder requires";
           "/queries/0/value/$ref: names \
            ../components/schemas/Thing.json#/properties/loose/properties/deep, \
            and Thing.loose requires nothing: a persisted query's value is a \
            member only where it is all its holder requires";
         ]);
    case "a persisted query per filters is refused"
      (refuses
         (query_value ~per:R.Filters ~persisted:true "")
         [
           "/queries/0/persisted: is true of a query per filters, which is not \
            kept";
         ]);
    case "a persisted query per a resource and filters is refused"
      (refuses
         (query_value ~per:R.Resource_filters ~persisted:true "")
         [
           "/queries/0/persisted: is true of a query per filters, which is not \
            kept";
         ]);
  ]

let the_queries =
  [
    case "a name that is not camel case is refused"
      (refuses
         (table
            ~queries:[ query "Thing" ~asks:"demo:get-requested" ~value:thing ]
            [
              stream R.Reopened ~reach:R.Held ~refetches:[ "Thing" ];
              stream R.Unreadable ~reach:R.Held ~refetches:[ "Thing" ];
            ])
         [
           "/queries/0/name: is \"Thing\", which is not a query's name: a \
            lower-case letter, then letters";
         ]);
    case "a name with a digit is refused"
      (refuses
         (table
            ~queries:[ query "thing2" ~asks:"demo:get-requested" ~value:thing ]
            [
              stream R.Reopened ~reach:R.Held ~refetches:[ "thing2" ];
              stream R.Unreadable ~reach:R.Held ~refetches:[ "thing2" ];
            ])
         [
           "/queries/0/name: is \"thing2\", which is not a query's name: a \
            lower-case letter, then letters";
         ]);
    case "a query stated twice is refused"
      (refuses
         (table ~queries:(queries @ [ List.nth queries 1 ]) rows)
         [ "/queries/3/name: is items, which /queries/1 states already" ]);
    case "a query that asks what is no operation is refused"
      (refuses
         (table ~queries:[ query "thing" ~asks:"demo:nope" ~value:thing ] alone)
         [
           "/queries/0/asks: is \"demo:nope\", which is no operation of the \
            registry";
         ]);
    case "a query that reads what is no GET is refused"
      (refuses
         (table
            ~queries:[ query "thing" ~reads:"POST /things" ~value:thing ]
            alone)
         [
           "/queries/0/reads: is \"POST /things\", which is no GET of the \
            gateway's API";
         ]);
  ]

let the_rows =
  [
    case "each trigger, in the order first stated, with its rows" (fun () ->
        Alcotest.(
          check (list (pair string (pair string (pair string (list string))))))
          "triggers"
          [
            ( "reopened",
              ("reopened", ("Docs.", [ "- held - - - - - thing,names  " ])) );
            ( "unreadable",
              ( "unreadable",
                ("Docs.", [ "- held - - - - - thing,items,names  " ]) ) );
            ( "demo:changed",
              ( "scoped channel",
                ( "enriched: It changed, and says how. unenriched: It changed.",
                  [
                    "enriched subject resourceId annotation.id - - annotation \
                     thing items ";
                    "unenriched subject resourceId payload.annotationId - - - \
                     items,thing  ";
                  ] ) ) );
            ( "demo:said",
              ( "channel",
                ("Something was said.", [ "- subject - - - - - names  " ]) ) );
          ]
          (List.map
             (fun t ->
               let name, kind, docs, rows = trigger_summary t in
               (name, (kind, (docs, rows))))
             (derived (table rows)).triggers));
    case "a row on what is no channel of the registry is refused"
      (refuses
         (table (rows @ [ row "demo:nope" ~refetches:[ "thing" ] ]))
         [
           "/refresh/5/on: is \"demo:nope\", which is no channel of the \
            registry";
         ]);
    case "a row on reopened, which is the stream's, is refused"
      (refuses
         (table
            (rows @ [ row "reopened" ~reach:R.Held ~refetches:[ "thing" ] ]))
         [
           "/refresh/5/on: is \"reopened\", which is no channel of the registry";
         ]);
    case "a trigger that is no event, reaching its subject, is refused"
      (refuses
         (table
            [
              stream R.Reopened ~refetches:[ "thing"; "names" ];
              unreadable;
              said;
            ])
         [
           "/refresh/0: is of the stream reopened, which is no event: it names \
            no subject and reaches what is held";
         ]);
    case "a row that names a subject and reaches what is held is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped" ~reach:R.Held
                  ~names:(names ~resource:"resourceId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names: names a subject, on a row that reaches what is \
            held";
         ]);
    case "a way through allOf" (fun () ->
        ignore
          (derived
             (table
                (rows
                @ [
                    row "demo:wrapped"
                      ~names:(names ~resource:"resourceId" ())
                      ~refetches:[ "thing" ];
                  ]))));
    case "a way through a member two parts state differently is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:restated"
                  ~names:(names ~resource:"resourceId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/resource: is resourceId, which ends at no \
            component, not at ResourceId";
         ]);
    case "a way that is no way is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped"
                  ~names:(names ~resource:"payload..id" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/resource: is \"payload..id\", which is no way to \
            a member: the names of the members it is within and its own, \
            joined by dots";
         ]);
    case "a way that begins with a digit is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped" ~names:(names ~resource:"1d" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/resource: is \"1d\", which is no way to a member: \
            the names of the members it is within and its own, joined by dots";
         ]);
    case "a way to no member of the event is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped"
                  ~names:(names ~resource:"resource_id" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/resource: is resource_id, and demo:wrapped's \
            event has no member resource_id";
         ]);
    case
      "a way into a channel's payload, which only a recorded event names, is \
       refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped"
                  ~names:(names ~annotation:"payload.annotationId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/annotation: is payload.annotationId, and payload \
            has no member annotationId";
         ]);
    case "a way that ends at another component than its slot's is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped"
                  ~names:(names ~resource:"annotationId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/resource: is annotationId, which ends at \
            AnnotationId, not at ResourceId";
         ]);
    case "a way into the payload of what is not the event is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:added"
                  ~names:(names ~annotation:"plain.payload.annotationId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/annotation: is plain.payload.annotationId, and \
            plain has no member payload";
         ]);
    case "a way that ends at no component is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped"
                  ~names:(names ~annotation:"plain" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/annotation: is plain, which ends at no component, \
            not at AnnotationId";
         ]);
    case "a resource named by an event of no resource is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:added"
                  ~names:(names ~resource:"resourceId" ())
                  ~refetches:[ "thing" ];
                row "demo:named"
                  ~names:(names ~resource:"resourceId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/resource: names a resource, and the registry says \
            demo:added is in no resource's stream";
           "/refresh/6/names/resource: names a resource, and the registry says \
            demo:named is in no resource's stream";
         ]);
    case "a resource named by an event of a conversation is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:told"
                  ~names:(names ~resource:"resourceId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/resource: names a resource, and the registry says \
            demo:told is in no resource's stream";
         ]);
    case "a conversation named by an event of none is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:added"
                  ~names:(names ~conversation:"conversationId" ())
                  ~refetches:[ "thing" ];
                row "demo:named"
                  ~names:(names ~conversation:"conversationId" ~run:"runId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/conversation: names a conversation, and the \
            registry says demo:added is in no conversation's stream";
           "/refresh/6/names/conversation: names a conversation, and the \
            registry says demo:named is in no conversation's stream";
         ]);
    case "a run named without its conversation is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:told"
                  ~names:(names ~run:"payload.runId" ())
                  ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5/names/run: names a run, and not the conversation it is \
            of";
         ]);
    case "a carried value that is no Annotation is refused"
      (refuses
         (table
            (rows
            @ [ row "demo:wrapped" ~carries:"resourceId" ~writes:[ "thing" ] ]))
         [
           "/refresh/5/carries: is resourceId, which ends at ResourceId, not \
            at Annotation";
         ]);
    case "a carried value with no write is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped" ~carries:"annotation" ~refetches:[ "thing" ];
              ]))
         [
           "/refresh/5: writes what its event carries, so it states both \
            writes and carries, or neither";
         ]);
    case "a write with nothing carried is refused"
      (refuses
         (table (rows @ [ row "demo:wrapped" ~writes:[ "thing" ] ]))
         [
           "/refresh/5: writes what its event carries, so it states both \
            writes and carries, or neither";
         ]);
    case "an enriched row that carries nothing is refused"
      (refuses
         (table
            [
              reopened;
              unreadable;
              row "demo:changed" ~when_:R.Enriched ~refetches:[ "thing" ];
              unenriched;
              said;
            ])
         [
           "/refresh/2/when: is enriched, so it carries the value that makes \
            it so";
         ]);
    case "an unenriched row that carries a value is refused"
      (refuses
         (table
            [
              reopened;
              unreadable;
              enriched;
              row "demo:changed" ~when_:R.Unenriched ~carries:"annotation"
                ~writes:[ "items" ];
              said;
            ])
         [ "/refresh/3/when: is unenriched, so it carries nothing" ]);
    case "a split the registry does not say is enriched is refused"
      (refuses
         (table
            (rows
            @ [
                row "demo:wrapped" ~when_:R.Unenriched ~refetches:[ "thing" ];
                row "demo:wrapped" ~when_:R.Enriched ~carries:"annotation"
                  ~writes:[ "items" ];
              ]))
         [
           "/refresh/5/when: splits demo:wrapped, which the registry does not \
            say is enriched";
           "/refresh/6/when: splits demo:wrapped, which the registry does not \
            say is enriched";
         ]);
    case "a split with one row is refused"
      (refuses
         (table [ reopened; unreadable; unenriched; said ])
         [
           "/refresh/2: splits demo:changed, so it has a row for each of \
            enriched and unenriched and no other";
         ]);
    case "a split beside a row of no split is refused"
      (refuses
         (table (rows @ [ row "demo:changed" ~refetches:[ "thing" ] ]))
         [
           "/refresh/2: splits demo:changed, so it has a row for each of \
            enriched and unenriched and no other";
         ]);
    case "a row stated twice is refused"
      (refuses
         (table (rows @ [ said; enriched ]))
         [
           "/refresh/5: is on demo:said again, which /refresh/4 states already";
           "/refresh/6: is on demo:changed (enriched) again, which /refresh/2 \
            states already";
         ]);
    case "an act on what is no query is refused"
      (refuses
         (table (rows @ [ row "demo:wrapped" ~refetches:[ "thing"; "nope" ] ]))
         [ "/refresh/5/refetches/1: is nope, which is no query" ]);
    case "an act on a query the row acts on already is refused"
      (refuses
         (table
            (rows
            @ [ row "demo:wrapped" ~refetches:[ "thing" ] ~removes:[ "thing" ] ]
            ))
         [ "/refresh/5/removes/0: is thing, which the row acts on already" ]);
    case "a row that does nothing is refused"
      (refuses
         (table (rows @ [ row "demo:wrapped" ]))
         [
           "/refresh/5: does nothing: it refetches, writes or removes a query \
            at least";
         ]);
    case "a table with no row for reopened is refused"
      (refuses (table [ unreadable ])
         [ "/refresh: has no row for the stream reopened" ]);
    case "a table with no row for unreadable is refused"
      (refuses (table [ reopened ])
         [ "/refresh: has no row for the stream unreadable" ]);
    case "a passing trigger that writes is refused"
      (refuses
         (table
            (rows
            @ [ row "demo:said" ~carries:"annotation" ~writes:[ "items" ] ]))
         [
           "/refresh/5: is on demo:said again, which /refresh/4 states already";
           "/refresh/5/writes: writes items, and demo:said's frames are \
            passing: one lost must leave the cache right";
         ]);
    case "a passing trigger that removes is refused"
      (refuses
         (table
            [
              reopened;
              unreadable;
              enriched;
              unenriched;
              row "demo:said" ~removes:[ "names"; "thing" ];
            ])
         [
           "/refresh/4/removes: removes names, thing, and demo:said's frames \
            are passing: one lost must leave the cache right";
         ]);
    case "a passing trigger whose refetch reopened does not repair is refused"
      (refuses
         (table
            [
              reopened;
              unreadable;
              enriched;
              unenriched;
              row "demo:said" ~refetches:[ "items"; "names"; "thing" ];
            ])
         [
           "/refresh/4/refetches: refetches items, which nothing replays to a \
            client whose stream was down: reopened must refetch items too";
         ]);
    case
      "the stream's own gap, which cannot be missed, may refetch what reopened \
       does not" (fun () ->
        ignore
          (derived
             (table
                (rows
                @ [
                    row "bus:resume-gap"
                      ~names:(names ~resource:"resourceId" ())
                      ~refetches:[ "items" ];
                  ]))));
  ]

(* ── The writers ───────────────────────────────────────────────────────── *)

(* Docs whose wrap behind a query's lead changes at a column more or less:
   Go's 78 behind a tab and "// ", and Python's 96 behind four spaces and
   "# ". *)
let go_wrapped =
  "resource event remove stream gap scope gap value refetch stream annotation \
   cache value frame cache scope remove write stream subject cache xxxxxxxxx a \
   closes it."

let python_wrapped =
  "query event event key annotation held remove refetch query annotation frame \
   value resource client scope reply remove query cache key scope subject \
   value frame reply annotation held a closes it."

let stated =
  table
    ~queries:
      [
        query "thing" ~per:R.Resource ~asks:"demo:get-requested" ~persisted:true
          ~value:thing ~docs:go_wrapped;
        query "items" ~per:R.Resource ~reads:"GET /things"
          ~value:(thing ^ "#/properties/items")
          ~docs:python_wrapped;
        query "names" ~asks:"demo:get-requested"
          ~value:(thing ^ "#/properties/inner/properties/names")
          ~docs:"Names.";
        query "deep" ~per:R.Annotation ~asks:"demo:get-requested"
          ~persisted:true
          ~value:(thing ^ "#/properties/items")
          ~docs:"Deep.";
        query "labels" ~per:R.Filters ~asks:"demo:get-requested"
          ~value:(thing ^ "#/properties/loose/properties/deep")
          ~docs:"Labels.";
      ]
    [
      reopened;
      unreadable;
      enriched;
      row "demo:changed" ~when_:R.Unenriched
        ~names:
          (names ~resource:"resourceId" ~annotation:"payload.annotationId" ())
        ~refetches:[ "items"; "thing" ] ~removes:[ "names" ] ~docs:"It changed.";
      row "demo:said" ~refetches:[ "names" ] ~docs:"Something */ was said.";
      row "demo:told"
        ~names:
          (names ~conversation:"payload.conversationId" ~run:"payload.runId" ())
        ~refetches:[ "names" ] ~docs:"It was told.";
    ]

let written = derived stated

let writes name (text : Table.t -> string) expected =
  case name (fun () -> Alcotest.(check string) name expected (text written))

let writers =
  [
    writes "Go's table" Cache_refresh.Go.text Cache_refresh_texts.go;
    writes "Python's table" Cache_refresh.Python.text Cache_refresh_texts.python;
    writes "TypeScript's table" Cache_refresh.Typescript.text
      Cache_refresh_texts.typescript;
    writes "Haskell's table" Cache_refresh.Haskell.text
      Cache_refresh_texts.haskell;
    writes "Haskell's live queries" Cache_refresh.Haskell.live_queries
      Cache_refresh_texts.live_queries;
  ]

(* The table with the way to what each row names by [word] told apart from
   every other member's. No row writes or removes: Rust's writer refuses a row
   that does so to any query but those its SDK reads. *)
let elsewhere word =
  let moved = "moved_" ^ word in
  let names ({ resource; annotation; conversation; run } : R.names) : R.names =
    let way named =
      Option.map (fun way -> if named = word then moved else way)
    in
    {
      resource = way "resource" resource;
      annotation = way "annotation" annotation;
      conversation = way "conversation" conversation;
      run = way "run" run;
    }
  in
  let moved_in : R.refresh_item -> R.refresh_item = function
    | On row -> On { row with names = Option.map names row.names }
    | Stream _ as row -> row
  in
  let derived (r : Table.row) =
    {
      r with
      writes = [];
      removes = [];
      names =
        List.map
          (fun (named, way) ->
            ( named,
              if named = word then Option.map (fun _ -> [ moved ]) way else way
            ))
          r.names;
    }
  in
  let trigger (t : Table.trigger) = { t with rows = List.map derived t.rows } in
  ( moved,
    { stated with refresh = List.map moved_in stated.refresh },
    { written with triggers = List.map trigger written.triggers } )

let kotlin_types =
  Typing.make
    (Fixture.definitions_at components)
    ~roots:(List.map (fun (name, _, _) -> name) components)
    ~identifiers:[] ~value_docs:[]

let swift (t : R.t) =
  Swift_syntax.print
    {
      banner = [];
      imports = [];
      decls =
        List.map
          (fun d -> (Swift_syntax.Blank, d))
          (Swift_sdk.Table_decls.cache_refresh t
             ~channels:(List.map fst context.channels));
    }

(* Every writer of the rows. C# has none: it reads the table itself, which its
   typed tables carry whole. *)
let row_writers : (string * (R.t -> Table.t -> string)) list =
  let output (file : Output.file) = file.text in
  [
    ("Go", fun _ t -> Cache_refresh.Go.text t);
    ("Python", fun _ t -> Cache_refresh.Python.text t);
    ("TypeScript", fun _ t -> Cache_refresh.Typescript.text t);
    ("Haskell", fun _ t -> Cache_refresh.Haskell.text t);
    ("OCaml", fun stated _ -> output (Cache_refresh.Ocaml.file stated));
    ( "Kotlin",
      fun _ t -> output (Cache_refresh.Kotlin.file ~types:kotlin_types t) );
    ( "Rust",
      fun stated t ->
        match Cache_refresh.Rust.files stated t with
        | Ok files -> String.concat "" (List.map output files)
        | Error _ -> Alcotest.fail "Rust refused the table" );
    ("Swift", fun stated _ -> swift stated);
  ]

let everything_named =
  List.map
    (fun (word, _) ->
      case
        ("the " ^ word ^ " a row names, in every language")
        (fun () ->
          let moved, stated, derived = elsewhere word in
          List.iter
            (fun (language, write) ->
              if not (Fixture.contains ~sub:moved (write stated derived)) then
                Alcotest.failf "%s says nothing of the %s a row names" language
                  word)
            row_writers))
    Table.named

let () =
  Alcotest.run "cache_refresh"
    [
      ("values", values);
      ("queries", the_queries);
      ("rows", the_rows);
      ("writers", writers);
      ("named", everything_named);
    ]
