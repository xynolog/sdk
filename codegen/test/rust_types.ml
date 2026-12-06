(* What the Rust types generator writes for the shapes of component schemas,
   and the shapes it refuses. *)

open Xynolog_codegen
module D = Definitions
module G = Rust_types.Generate
open Fixture

let generated ?(identifiers = []) ?(accessors = []) ?(held = []) schemas root =
  Rust_syntax.text ~header:[]
    (G.items
       (Typing.make (definitions schemas) ~roots:[ root ] ~identifiers
          ~value_docs:[])
       ~accessors ~held)

let thing pattern =
  [
    ( "ThingId",
      Author.schema ~type_:[ String ] ~description:"A thing's id." ~pattern ()
    );
  ]

let identifier pattern =
  generated ~identifiers:[ "ThingId" ] (thing pattern) "ThingId"

(* A file no directory of schemas holds, so written in place, that names
   itself. *)
let looped_file = "in-place/Loop.json"

let looped_schema =
  written looped_file
    (Author.schema ~type_:[ Object ]
       ~properties:[ ("next", Author.schema ~ref_:(Fixture.r "Loop.json") ()) ]
       ())

let looped =
  let schemas = Hashtbl.create 1 in
  Hashtbl.replace schemas looped_file looped_schema;
  schemas

let cases =
  [
    case "every type written for a component schema names it" (fun () ->
        let code =
          generated ~held:[ "Name" ]
            [
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("name", Author.schema ~ref_:(Fixture.r "Name.json") ());
                      ( "inner",
                        Author.schema ~type_:[ Object ] ~properties:[] () );
                    ]
                  () );
              ("Name", Author.schema ~type_:[ String ] ());
            ]
            "Holder"
        in
        has code "schema!(Holder);";
        has code "schema!(Name);";
        Alcotest.(check int) "two" 2 (count code "schema!("));
    case
      "a schema that holds a value of another type, which the Required table \
       holds no value to, is refused"
      (refused
         "Token holds a value of another type, and the table holds no value to \
          it" (fun () ->
           generated
             [ ("Token", Author.schema ~type_:[ String ] ~min_length:1 ()) ]
             "Token"));
    case "a schema that holds a value of another type and keys a map is refused"
      (refused "Key holds a value of another type, and keys a map" (fun () ->
           generated ~held:[ "Key"; "Where" ]
             [
               ("Key", Author.schema ~type_:[ String ] ~min_length:1 ());
               ( "Where",
                 Author.schema ~type_:[ Object ]
                   ~additional_properties:(Author.schema ~type_:[ Integer ] ())
                   ~property_names:
                     (Author.schema ~ref_:(Fixture.r "Key.json") ())
                   () );
             ]
             "Where"));
    case "a type that holds text is ordered, so one can key a map" (fun () ->
        has
          (generated ~held:[ "Token" ]
             [ ("Token", Author.schema ~type_:[ String ] ~min_length:1 ()) ]
             "Token")
          "PartialEq, Eq, Hash, PartialOrd, Ord, serde::Deserialize");
    case
      "a type of a schema the Required table states is Held, and one it does \
       not state is not" (fun () ->
        let code =
          generated ~held:[ "Holder" ]
            [
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [ ("part", Author.schema ~ref_:(Fixture.r "Part.json") ()) ]
                  () );
              ("Part", Author.schema ~type_:[ Object ] ~properties:[] ());
            ]
            "Holder"
        in
        has code "schema!(Holder);\nheld!(Holder);";
        Alcotest.(check int) "one" 1 (count code "held!("));
    case
      "a kind of id is a type of its own that decodes through its constructor"
      (fun () ->
        let code = identifier "^[A-Za-z0-9_-]{1,128}$" in
        lacks code "pub type ThingId";
        has code
          "/// A thing's id.\n\
           #[derive(\n\
          \    Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash, \
           serde::Deserialize, serde::Serialize,\n\
           )]\n\
           #[serde(try_from = \"String\", into = \"String\")]\n\
           pub struct ThingId(String);";
        has code
          "pub fn new(value: impl Into<String>) -> Result<ThingId, \
           InvalidIdentifier>";
        has code "impl std::ops::Deref for ThingId {\n    type Target = str;");
    case
      "a kind of id's pattern is written as the rule its constructor holds a \
       value to" (fun () ->
        has
          (identifier "^[A-Za-z0-9_-]{1,128}$")
          "    const RULE: Rule = Rule {\n\
          \        prefix: \"\",\n\
          \        admitted: &[('A', 'Z'), ('a', 'z'), ('0', '9'), ('_', '_'), \
           ('-', '-')],\n\
          \        least: 1,\n\
          \        most: Some(128),\n\
          \    };";
        has (identifier "^did:\\S+$")
          "        prefix: \"did:\",\n\
          \        admitted: &[\n\
          \            ('\\u{0}', '\\u{8}'),\n\
          \            ('\\u{e}', '\\u{1f}'),\n\
          \            ('!', '\\u{9f}'),\n\
          \            ('\\u{a1}', '\\u{167f}'),\n\
          \            ('\\u{1681}', '\\u{1fff}'),\n\
          \            ('\\u{200b}', '\\u{2027}'),\n\
          \            ('\\u{202a}', '\\u{202e}'),\n\
          \            ('\\u{2030}', '\\u{205e}'),\n\
          \            ('\\u{2060}', '\\u{2fff}'),\n\
          \            ('\\u{3001}', '\\u{fefe}'),\n\
          \            ('\\u{ff00}', '\\u{10ffff}'),\n\
          \        ],\n\
          \        least: 1,\n\
          \        most: None,";
        has
          (identifier "^[A-Za-z0-9_-]{1,128}$")
          "pub const PATTERN: &'static str = \"^[A-Za-z0-9_-]{1,128}$\";");
    case "a kind of id whose pattern cannot be written as a rule is refused"
      (refused "ThingId: a pattern the generator cannot write as a rule"
         (fun () -> identifier "^e-[^:]+:[^:]+:.+$"));
    case "a kind of id with no pattern is refused"
      (refused "ThingId: a kind of id states no pattern" (fun () ->
           generated ~identifiers:[ "ThingId" ]
             [ ("ThingId", Author.schema ~type_:[ String ] ()) ]
             "ThingId"));
    case "a property that refers to a kind of id is of its type" (fun () ->
        let code =
          generated ~identifiers:[ "ThingId" ]
            [
              ("ThingId", Author.schema ~type_:[ String ] ~pattern:"^[a-z]+$" ());
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "thing",
                        Author.schema ~ref_:(Fixture.r "ThingId.json") () );
                      ( "others",
                        Author.schema ~type_:[ Array ]
                          ~items:
                            (Author.schema ~ref_:(Fixture.r "ThingId.json") ())
                          () );
                      ( "maybe",
                        Author.schema
                          ~any_of:
                            [
                              Author.schema ~ref_:(Fixture.r "ThingId.json") ();
                              Author.schema ~type_:[ Null ] ();
                            ]
                          () );
                    ]
                  ~required:[ "thing"; "maybe" ] () );
            ]
            "Holder"
        in
        has code "    pub thing: ThingId,";
        has code "    pub others: Option<Vec<ThingId>>,";
        has code "    pub maybe: Option<ThingId>,");
    case "a map named by its keys' schema is keyed by that type" (fun () ->
        let code =
          generated ~identifiers:[ "ThingId" ] ~held:[ "Where" ]
            [
              ("ThingId", Author.schema ~type_:[ String ] ~pattern:"^[a-z]+$" ());
              ( "Where",
                Author.schema ~type_:[ Object ]
                  ~additional_properties:(Author.schema ~type_:[ Integer ] ())
                  ~property_names:
                    (Author.schema ~ref_:(Fixture.r "ThingId.json") ())
                  () );
            ]
            "Where"
        in
        has code
          "pub struct Where(pub std::collections::BTreeMap<ThingId, i64>);");
    case "a union names each member by what it is" (fun () ->
        has
          (generated ~held:[ "Target" ]
             [
               ("Target", Author.schema ~type_:[ Integer ] ());
               ( "Holder",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "target",
                         Author.schema
                           ~one_of:
                             [
                               Author.schema ~type_:[ String ] ();
                               Author.schema ~ref_:(Fixture.r "Target.json") ();
                               Author.schema ~type_:[ Array ]
                                 ~items:
                                   (Author.schema
                                      ~ref_:(Fixture.r "Target.json") ())
                                 ();
                               Author.schema ~type_:[ Object ]
                                 ~additional_properties:(Boolean_schema true) ();
                             ]
                           () );
                     ]
                   ~required:[ "target" ] () );
             ]
             "Holder")
          "pub enum HolderTarget {\n\
          \    Text(String),\n\
          \    Target(Target),\n\
          \    List(Vec<Target>),\n\
          \    Object(serde_json::Map<String, serde_json::Value>),\n\
           }");
    case "an inline member is named by its discriminant" (fun () ->
        has
          (generated
             [
               ( "Focus",
                 Author.schema
                   ~one_of:
                     [
                       Author.schema ~type_:[ Object ]
                         ~properties:
                           [
                             ( "kind",
                               Author.schema ~type_:[ String ]
                                 ~enum:[ String_literal "annotation" ]
                                 () );
                           ]
                         ~required:[ "kind" ] ();
                       Author.schema ~type_:[ Object ]
                         ~properties:
                           [
                             ( "kind",
                               Author.schema ~type_:[ String ]
                                 ~enum:[ String_literal "resource" ]
                                 () );
                           ]
                         ~required:[ "kind" ] ();
                     ]
                   () );
             ]
             "Focus")
          "pub enum Focus {\n\
          \    Annotation(FocusAnnotation),\n\
          \    Resource(FocusResource),\n\
           }");
    case "a member that takes the name of its signatures is refused"
      (refused "Focus: its member MEMBERS takes the name of its signatures"
         (fun () ->
           generated
             [
               ( "Focus",
                 Author.schema
                   ~one_of:
                     [
                       Author.schema ~type_:[ Object ]
                         ~properties:
                           [
                             ( "kind",
                               Author.schema ~type_:[ String ]
                                 ~enum:[ String_literal "MEMBERS" ]
                                 () );
                           ]
                         ~required:[ "kind" ] ();
                       Author.schema ~type_:[ Object ]
                         ~properties:
                           [
                             ( "kind",
                               Author.schema ~type_:[ String ]
                                 ~enum:[ String_literal "resource" ]
                                 () );
                           ]
                         ~required:[ "kind" ] ();
                     ]
                   () );
             ]
             "Focus"));
    case
      "an enum spells a + in its variant, and says each value as the wire \
       spells it" (fun () ->
        let code =
          generated
            [
              ( "Media",
                Author.schema ~type_:[ String ]
                  ~enum:
                    [
                      String_literal "text/x-c";
                      String_literal "text/x-c++";
                      String_literal "image/svg+xml";
                    ]
                  () );
            ]
            "Media"
        in
        has code "#[serde(rename = \"text/x-c++\")]\n    TextXCPlusPlus,";
        has code "#[serde(rename = \"image/svg+xml\")]\n    ImageSvgPlusXml,";
        has code
          "    /// The value as the wire spells it.\n\
          \    pub const fn as_str(&self) -> &'static str {\n\
          \        match self {\n\
          \            Media::TextXC => \"text/x-c\",\n\
          \            Media::TextXCPlusPlus => \"text/x-c++\",");
    case "two enum values one variant would name are refused"
      (refused "two enum values would both be the variant TextPlain" (fun () ->
           generated
             [
               ( "Media",
                 Author.schema ~type_:[ String ]
                   ~enum:
                     [
                       String_literal "text/plain"; String_literal "text-plain";
                     ]
                   () );
             ]
             "Media"));
    case "two members nothing tells apart are refused"
      (refused "two union members would both be the variant Text" (fun () ->
           generated
             [
               ( "Twice",
                 Author.schema
                   ~one_of:
                     [
                       Author.schema ~type_:[ String ] ();
                       Author.schema ~description:"another" ~type_:[ String ] ();
                       Author.schema ~type_:[ Array ]
                         ~items:(Author.schema ~type_:[ String ] ())
                         ();
                     ]
                   () );
             ]
             "Twice"));
    case "a named string is a newtype of a String, Held as its own schema"
      (fun () ->
        has
          (generated ~held:[ "MediaType" ]
             [
               ( "MediaType",
                 Author.schema ~description:"A MIME type." ~type_:[ String ]
                   ~min_length:1 () );
             ]
             "MediaType")
          "/// A MIME type.\n\
           #[derive(\n\
          \    Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord, \
           serde::Deserialize, serde::Serialize,\n\
           )]\n\
           #[serde(transparent)]\n\
           pub struct MediaType(pub String);\n\n\
           schema!(MediaType);\n\
           held!(MediaType);");
    case "a named integer is a newtype that is Copy" (fun () ->
        has
          (generated ~held:[ "Status" ]
             [
               ( "Status",
                 Author.schema ~type_:[ Integer ] ~minimum:1e+02 ~maximum:599.
                   () );
             ]
             "Status")
          "#[derive(\n\
          \    Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord, \
           serde::Deserialize, serde::Serialize,\n\
           )]\n\
           #[serde(transparent)]\n\
           pub struct Status(pub u16);");
    case "a named list is a newtype of a Vec" (fun () ->
        has
          (generated ~held:[ "Thing"; "Things" ]
             [
               ( "Things",
                 Author.schema ~description:"Some things." ~type_:[ Array ]
                   ~items:(Author.schema ~ref_:(Fixture.r "Thing.json") ())
                   () );
               ("Thing", Author.schema ~type_:[ String ] ());
             ]
             "Things")
          "pub struct Things(pub Vec<Thing>);");
    case "bytes are Bytes, and other text a String" (fun () ->
        let code =
          generated
            [
              ( "Upload",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("file", Author.schema ~type_:[ String ] ~format:Binary ());
                      ("name", Author.schema ~type_:[ String ] ());
                    ]
                  ~required:[ "file"; "name" ] () );
            ]
            "Upload"
        in
        has code "pub file: bytes::Bytes,";
        has code "pub name: String,");
    case "a nullable reference is the referenced type and not a copy of it"
      (fun () ->
        let code =
          generated
            [
              ( "Resource",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("name", Author.schema ~type_:[ String ] ()) ]
                  () );
              ( "Answer",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "resource",
                        Author.schema ~description:"The resource, if any."
                          ~any_of:
                            [
                              Author.schema ~ref_:(Fixture.r "Resource.json") ();
                              Author.schema ~type_:[ Null ] ();
                            ]
                          () );
                    ]
                  ~required:[ "resource" ] () );
            ]
            "Answer"
        in
        has code "pub resource: Option<Resource>,";
        lacks code "AnswerResource");
    case "a type written in place takes a name no schema has" (fun () ->
        let code =
          generated
            [
              ( "NoteBody",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("value", Author.schema ~type_:[ String ] ()) ]
                  () );
              ( "Note",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "body",
                        Author.schema
                          ~one_of:
                            [
                              Author.schema ~ref_:(Fixture.r "NoteBody.json") ();
                              Author.schema ~type_:[ Array ]
                                ~items:
                                  (Author.schema
                                     ~ref_:(Fixture.r "NoteBody.json")
                                     ())
                                ();
                            ]
                          () );
                    ]
                  () );
            ]
            "Note"
        in
        has code
          "pub enum NoteBodyValue {\n\
          \    NoteBody(NoteBody),\n\
          \    List(Vec<NoteBody>),\n\
           }";
        has code "pub body: Option<NoteBodyValue>,");
    case
      "a struct with required and optional properties is made from the \
       required ones" (fun () ->
        has
          (generated
             [
               ( "Ask",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ("title", Author.schema ~type_:[ String ] ());
                       ("note", Author.schema ~type_:[ String ] ());
                       ("cursor", Author.schema ~type_:[ String; Null ] ());
                       ("page", Author.schema ~type_:[ String; Null ] ());
                     ]
                   ~required:[ "title"; "cursor" ]
                   ~additional_properties:(Boolean_schema true) () );
             ]
             "Ask")
          "impl Ask {\n\
          \    /// The `Ask` that states these and nothing else.\n\
          \    pub fn new(title: impl Into<String>, cursor: Option<String>) -> \
           Self {\n\
          \        Self {\n\
          \            title: title.into(),\n\
          \            note: None,\n\
          \            cursor,\n\
          \            page: None,\n\
          \            rest: serde_json::Map::new(),\n\
          \        }\n\
          \    }\n\
           }\n");
    case "a struct that is all required or all optional has no constructor"
      (fun () ->
        let code =
          generated
            [
              ( "Whole",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("title", Author.schema ~type_:[ String ] ()) ]
                  ~required:[ "title" ] () );
            ]
            "Whole"
          ^ generated
              [
                ( "Options",
                  Author.schema ~type_:[ Object ]
                    ~properties:[ ("note", Author.schema ~type_:[ String ] ()) ]
                    () );
              ]
              "Options"
        in
        has code "pub struct Whole {";
        has code "pub struct Options {";
        lacks code "pub fn new(");
    case
      "a property that admits one value is stated by the constructor and not \
       asked for" (fun () ->
        let code =
          generated
            [
              ( "Tagging",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "motivation",
                        Author.schema ~type_:[ String ]
                          ~enum:[ String_literal "tagging" ]
                          () );
                      ("schemaId", Author.schema ~type_:[ String ] ());
                      ("language", Author.schema ~type_:[ String ] ());
                    ]
                  ~required:[ "motivation"; "schemaId" ]
                  ~additional_properties:(Boolean_schema false) () );
            ]
            "Tagging"
        in
        has code
          "    pub fn new(schema_id: impl Into<String>) -> Self {\n\
          \        Self {\n\
          \            motivation: TaggingMotivation::Tagging,\n\
          \            schema_id: schema_id.into(),\n\
          \            language: None,\n\
          \        }\n\
          \    }\n";
        lacks code "impl Default for Tagging");
    case
      "a struct whose one required property admits one value is made from \
       nothing" (fun () ->
        has
          (generated
             [
               ( "Yielding",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "jobType",
                         Author.schema ~type_:[ String ]
                           ~enum:[ String_literal "yield" ] () );
                     ]
                   ~required:[ "jobType" ]
                   ~additional_properties:(Boolean_schema false) () );
             ]
             "Yielding")
          "impl Default for Yielding {\n\
          \    fn default() -> Self {\n\
          \        Self::new()\n\
          \    }\n\
           }\n\n\
           impl Yielding {\n\
          \    /// The `Yielding` that states what it must and nothing else.\n\
          \    pub fn new() -> Self {\n\
          \        Self {\n\
          \            job_type: YieldingJobType::Yield,\n\
          \        }\n\
          \    }\n\
           }\n");
    case "a value stated as a const is the enumeration of its one value"
      (fun () ->
        has
          (generated
             [
               ( "Yielding",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "jobType",
                         Author.schema ~type_:[ String ]
                           ~const:(String_literal "yield") () );
                     ]
                   ~required:[ "jobType" ]
                   ~additional_properties:(Boolean_schema false) () );
             ]
             "Yielding")
          {|"yield"|});
    case "a value of one integer or boolean is a type of that value alone"
      (fun () ->
        let code =
          generated
            [
              ( "Entry",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "v",
                        Author.schema ~type_:[ Integer ] ~const:(Int_literal 3)
                          () );
                      ( "declined",
                        Author.schema ~type_:[ Boolean ]
                          ~const:(Bool_literal true) () );
                      ("stamp", Author.schema ~type_:[ String ] ());
                    ]
                  ~required:[ "v"; "declined"; "stamp" ]
                  ~additional_properties:(Boolean_schema false) () );
            ]
            "Entry"
        in
        has code
          "#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, \
           Ord, Hash)]\n\
           pub struct EntryV;\n\n\
           constant!(EntryV, i64, 3);\n";
        has code "constant!(EntryDeclined, bool, true);\n";
        has code "    pub v: EntryV,\n";
        has code
          "    pub fn new(stamp: impl Into<String>) -> Self {\n\
          \        Self {\n\
          \            v: EntryV,\n\
          \            declined: EntryDeclined,\n\
          \            stamp: stamp.into(),\n\
          \        }\n\
          \    }\n";
        lacks code "pub const V");
    case
      "a code of several vocabularies is a variant per vocabulary, read as the \
       code's text and made from a code of each" (fun () ->
        let code =
          generated
            [
              ( "Failure",
                Author.schema ~type_:[ String ]
                  ~codes:[ "busRequest"; "transport" ]
                  () );
            ]
            "Failure"
        in
        has code
          "#[serde(untagged)]\n\
           pub enum Failure {\n\
          \    BusRequest(crate::errors::BusRequestErrorCode),\n\
          \    Transport(crate::errors::TransportErrorCode),\n\
           }";
        has code
          "    pub const fn as_str(self) -> &'static str {\n\
          \        match self {\n\
          \            Failure::BusRequest(code) => code.as_str(),\n\
          \            Failure::Transport(code) => code.as_str(),";
        has code
          "impl From<crate::errors::TransportErrorCode> for Failure {\n\
          \    fn from(code: crate::errors::TransportErrorCode) -> Failure {\n\
          \        Failure::Transport(code)";
        has code "schema!(Failure);");
    case "a code of several vocabularies written in place is refused"
      (refused "a code of several vocabularies (busRequest, transport)"
         (fun () ->
           generated
             [
               ( "Holder",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "code",
                         Author.schema ~type_:[ String ]
                           ~codes:[ "busRequest"; "transport" ]
                           () );
                     ]
                   () );
             ]
             "Holder"));
    case
      "a source of bytes is a struct of what opens it, as the stream of bytes, \
       and its length, and its holder has no wire form" (fun () ->
        let code =
          generated
            [
              ( "Bytes",
                Author.schema ~type_:[ String ] ~format:Binary ~stream:() () );
              ( "Source",
                Author.schema ~type_:[ String ] ~format:Binary ~source:() () );
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("file", Author.schema ~ref_:(Fixture.r "Source.json") ());
                      ("read", Author.schema ~ref_:(Fixture.r "Bytes.json") ());
                    ]
                  ~required:[ "file"; "read" ] () );
            ]
            "Holder"
        in
        has code
          "#[derive(Clone)]\n\
           pub struct Source {\n\
          \    /// Opens the bytes from the first: each call gives a stream of \
           its own.\n\
          \    pub open: std::sync::Arc<dyn Fn() -> Bytes + Send + Sync>,\n\
          \    /// How many bytes each opening gives, when it is known.\n\
          \    pub length: Option<u64>,\n\
           }";
        Alcotest.(check int) "names no schema" 0 (count code "schema!(Source)");
        Alcotest.(check int) "holder unread" 0 (count code "schema!(Holder)"));
    case
      "a source of bytes the host may hold is held, a file's path, or \
       produced, what opens it and its length" (fun () ->
        let code =
          generated
            [
              ( "Bytes",
                Author.schema ~type_:[ String ] ~format:Binary ~stream:() () );
              ( "Source",
                Author.schema ~type_:[ String ] ~format:Binary ~source:()
                  ~held:() () );
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("file", Author.schema ~ref_:(Fixture.r "Source.json") ());
                      ("read", Author.schema ~ref_:(Fixture.r "Bytes.json") ());
                    ]
                  ~required:[ "file"; "read" ] () );
            ]
            "Holder"
        in
        has code
          "#[derive(Clone)]\n\
           pub enum Source {\n\
          \    /// Bytes the host holds: the file at this path, which the SDK \
           opens and reads, from the first byte, each time they are sent. \
           Their length is its size as the upload begins.\n\
          \    Held(std::path::PathBuf),\n\
          \    /// Bytes the SDK opens and reads, from the first byte, each \
           time they are sent.\n\
          \    Produced {\n\
          \        /// Opens the bytes from the first: each call gives a \
           stream of its own.\n\
          \        open: std::sync::Arc<dyn Fn() -> Bytes + Send + Sync>,\n\
          \        /// How many bytes each opening gives, when it is known.\n\
          \        length: Option<u64>,\n\
          \    },\n\
           }";
        Alcotest.(check int) "names no schema" 0 (count code "schema!(Source)"));
    case "a source of bytes with no stream of bytes to open as is refused"
      (refused "Source: its openings are the one stream of bytes, and 0 are"
         (fun () ->
           generated
             [
               ( "Source",
                 Author.schema ~type_:[ String ] ~format:Binary ~source:() () );
               ( "Holder",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ("file", Author.schema ~ref_:(Fixture.r "Source.json") ());
                     ]
                   ~required:[ "file" ] () );
             ]
             "Holder"));
    case "an enumeration of several integers is refused"
      (refused
         "EntryV: only an enumeration of strings, or one integer or boolean, \
          is generated" (fun () ->
           generated
             [
               ( "Entry",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "v",
                         Author.schema ~type_:[ Integer ]
                           ~enum:[ Int_literal 1; Int_literal 2 ]
                           () );
                     ]
                   ~required:[ "v" ] () );
             ]
             "Entry"));
    case
      "a member that is a schema of its own is its union wherever the union is \
       wanted" (fun () ->
        let code =
          generated ~held:[ "Named" ]
            [
              ("Named", Author.schema ~type_:[ String ] ());
              ( "Target",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("source", Author.schema ~type_:[ String ] ()) ]
                  ~required:[ "source" ] () );
              ( "Holder",
                Author.schema
                  ~one_of:
                    [
                      Author.schema ~ref_:(Fixture.r "Target.json") ();
                      Author.schema ~ref_:(Fixture.r "Named.json") ();
                      Author.schema ~type_:[ Array ]
                        ~items:
                          (Author.schema ~ref_:(Fixture.r "Target.json") ())
                        ();
                    ]
                  () );
            ]
            "Holder"
        in
        has code "member!(Holder::Target(Target));";
        Alcotest.(check int) "one" 1 (count code "member!("));
    case
      "a union is decoded by what each member admits, and one told apart by a \
       property says which value it states" (fun () ->
        let code =
          generated ~accessors:[ "Mark" ]
            [
              ( "Motivation",
                Author.schema ~type_:[ String ]
                  ~enum:
                    [ String_literal "highlighting"; String_literal "tagging" ]
                  () );
              ( "MarkHighlight",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "motivation",
                        Author.schema ~type_:[ String ]
                          ~enum:[ String_literal "highlighting" ]
                          () );
                    ]
                  ~required:[ "motivation" ] () );
              ( "MarkTag",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "motivation",
                        Author.schema ~type_:[ String ]
                          ~enum:[ String_literal "tagging" ]
                          () );
                    ]
                  ~required:[ "motivation" ] () );
              ( "Mark",
                Author.schema
                  ~one_of:
                    [
                      Author.schema ~ref_:(Fixture.r "MarkHighlight.json") ();
                      Author.schema ~ref_:(Fixture.r "MarkTag.json") ();
                    ]
                  ~discriminator:
                    { Schema.property_name = "motivation"; mapping = None }
                  () );
            ]
            "Mark"
        in
        has code
          "#[derive(Debug, Clone, PartialEq, Eq, Hash, serde::Serialize)]\n\
           #[serde(untagged)]\n\
           pub enum Mark {";
        has code "    pub const MEMBERS: &'static [&'static [Signature]] = &[";
        has code {|("motivation", &[Literal::Text("tagging")])|};
        has code "union!(Mark, MarkHighlight, MarkTag);\n";
        lacks code "serde::Deserialize<'de> for Mark";
        has code
          "    pub(crate) const fn motivation(&self) -> Motivation {\n\
          \        match self {\n\
          \            Mark::MarkHighlight(_) => Motivation::Highlighting,\n\
          \            Mark::MarkTag(_) => Motivation::Tagging,\n\
          \        }\n\
          \    }");
    case "a union whose members only a pattern tells apart is refused"
      (refused
         "U: its members A and B are told apart only by a pattern, which the \
          Rust SDK does not read" (fun () ->
           generated ~held:[ "A"; "B" ]
             [
               ("A", Author.schema ~type_:[ String ] ~pattern:"^a$" ());
               ("B", Author.schema ~type_:[ String ] ~pattern:"^b$" ());
               ( "U",
                 Author.schema
                   ~one_of:
                     [
                       Author.schema ~ref_:(Fixture.r "A.json") ();
                       Author.schema ~ref_:(Fixture.r "B.json") ();
                       Author.schema ~type_:[ Integer ] ();
                     ]
                   () );
             ]
             "U"));
    case
      "a member whose value is none of the enumeration its property names is \
       refused"
      (refused
         "a member states the `motivation` `linking`, which is no Motivation"
         (fun () ->
           generated ~accessors:[ "Mark" ]
             [
               ( "Motivation",
                 Author.schema ~type_:[ String ]
                   ~enum:[ String_literal "highlighting" ]
                   () );
               ( "MarkLink",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "motivation",
                         Author.schema ~type_:[ String ]
                           ~enum:[ String_literal "linking" ]
                           () );
                     ]
                   ~required:[ "motivation" ] () );
               ( "Mark",
                 Author.schema
                   ~one_of:
                     [ Author.schema ~ref_:(Fixture.r "MarkLink.json") () ]
                   ~discriminator:
                     { Schema.property_name = "motivation"; mapping = None }
                   () );
             ]
             "Mark"));
    case "a property named by a keyword is a raw field" (fun () ->
        let code =
          generated
            [
              ( "Typed",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("type", Author.schema ~type_:[ String ] ());
                      ("@id", Author.schema ~type_:[ String ] ());
                    ]
                  ~required:[ "type" ] () );
            ]
            "Typed"
        in
        has code "    pub r#type: String,";
        has code
          "    #[serde(rename = \"@id\")]\n\
          \    #[serde(default, skip_serializing_if = \"Option::is_none\")]\n\
          \    pub id: Option<String>,");
    case "a field that holds a number is written by json_number" (fun () ->
        let code =
          generated
            [
              ( "Measured",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("mean", Author.schema ~type_:[ Number ] ());
                      ( "words",
                        Author.schema ~type_:[ Array ]
                          ~items:
                            (Author.schema ~type_:[ Array ]
                               ~items:(Author.schema ~type_:[ Number ] ())
                               ())
                          () );
                      ("lowScore", Author.schema ~type_:[ Number ] ());
                      ("count", Author.schema ~type_:[ Integer ] ());
                    ]
                  ~required:[ "mean"; "words" ] () );
            ]
            "Measured"
        in
        has code
          "    #[serde(serialize_with = \"crate::json_number::write\")]\n\
          \    pub mean: f64,";
        has code
          "    #[serde(serialize_with = \"crate::json_number::write\")]\n\
          \    pub words: Vec<Vec<f64>>,";
        has code
          "    #[serde(rename = \"lowScore\")]\n\
          \    #[serde(serialize_with = \"crate::json_number::write\")]\n\
          \    #[serde(default, skip_serializing_if = \"Option::is_none\")]\n\
          \    pub low_score: Option<f64>,";
        Alcotest.(check int) "three" 3 (count code "serialize_with"));
    case "a number a map holds is refused"
      (refused "Scored.scores: a number in what json_number does not write"
         (fun () ->
           generated
             [
               ( "Scored",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "scores",
                         Author.schema ~type_:[ Object ]
                           ~additional_properties:
                             (Author.schema ~type_:[ Number ] ())
                           () );
                     ]
                   () );
             ]
             "Scored"));
    case "a constructor of more than seven says so to the linter" (fun () ->
        let properties =
          List.map
            (fun p -> (p, Author.schema ~type_:[ String ] ()))
            [ "a"; "b"; "c"; "d"; "e"; "f"; "g"; "h"; "z" ]
        in
        has
          (generated
             [
               ( "Many",
                 Author.schema ~type_:[ Object ]
                   ~required:[ "a"; "b"; "c"; "d"; "e"; "f"; "g"; "h" ]
                   ~properties () );
             ]
             "Many")
          "    #[allow(clippy::too_many_arguments)]\n\
          \    pub fn new(\n\
          \        a: impl Into<String>,");
    case "a schema named as the SDK's own is refused"
      (refused "InvalidIdentifier is a schema's name, and the SDK's own"
         (fun () ->
           generated
             [ ("InvalidIdentifier", Author.schema ~type_:[ String ] ()) ]
             "InvalidIdentifier"));
    case "a file written in place that reaches itself is refused"
      (refused "reaches itself" (fun () ->
           ignore
             (D.view ~ids
                ~named:(fun _ -> None)
                ~schemas:looped
                ~referred:(fun _ -> false)
                ~at:None looped_schema);
           ""));
    case "a file written in place that reaches itself has no references"
      (refused "reaches itself" (fun () ->
           String.concat " "
             (D.references ~ids
                ~named:(fun _ -> None)
                ~schemas:looped looped_schema)));
  ]

let () = Alcotest.run "rust_types" [ ("types", cases) ]
