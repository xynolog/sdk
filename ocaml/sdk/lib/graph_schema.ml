(* Generated from protocol/specs/src/graph/schema.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type resource = {
  label : string;
  row : string option;
  key : string;
  lookups : string list;
}

let resource_json (r : resource) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("label", (fun s -> `String s) r.label);
         Option.map (fun v -> ("row", (fun s -> `String s) v)) r.row;
         Option.Some ("key", (fun s -> `String s) r.key);
         Option.Some
           ( "lookups",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.lookups );
       ])

let resource_of_json : Yojson.Safe.t -> (resource, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "label"; "row"; "key"; "lookups" ] members in
      let* v_label = required string "label" members in
      let* v_row = optional string "row" members in
      let* v_key = required string "key" members in
      let* v_lookups = required (list string) "lookups" members in
      Ok
        ({ label = v_label; row = v_row; key = v_key; lookups = v_lookups }
          : resource)
  | _ -> malformed ""

type nodes = {
  resource : resource;
  annotation : resource;
  entity_type : resource;
  conversation : resource;
  turn : resource;
}

let nodes_json (r : nodes) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("resource", resource_json r.resource);
         Option.Some ("annotation", resource_json r.annotation);
         Option.Some ("entityType", resource_json r.entity_type);
         Option.Some ("conversation", resource_json r.conversation);
         Option.Some ("turn", resource_json r.turn);
       ])

let nodes_of_json : Yojson.Safe.t -> (nodes, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [ "resource"; "annotation"; "entityType"; "conversation"; "turn" ]
          members
      in
      let* v_resource = required (record resource_of_json) "resource" members in
      let* v_annotation =
        required (record resource_of_json) "annotation" members
      in
      let* v_entity_type =
        required (record resource_of_json) "entityType" members
      in
      let* v_conversation =
        required (record resource_of_json) "conversation" members
      in
      let* v_turn = required (record resource_of_json) "turn" members in
      Ok
        ({
           resource = v_resource;
           annotation = v_annotation;
           entity_type = v_entity_type;
           conversation = v_conversation;
           turn = v_turn;
         }
          : nodes)
  | _ -> malformed ""

type belongs_to = { type_ : string; from : string; to_ : string; says : string }

let belongs_to_json (r : belongs_to) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("type", (fun s -> `String s) r.type_);
         Option.Some ("from", (fun s -> `String s) r.from);
         Option.Some ("to", (fun s -> `String s) r.to_);
         Option.Some ("says", (fun s -> `String s) r.says);
       ])

let belongs_to_of_json : Yojson.Safe.t -> (belongs_to, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "type"; "from"; "to"; "says" ] members in
      let* v_type_ = required string "type" members in
      let* v_from = required string "from" members in
      let* v_to_ = required string "to" members in
      let* v_says = required string "says" members in
      Ok
        ({ type_ = v_type_; from = v_from; to_ = v_to_; says = v_says }
          : belongs_to)
  | _ -> malformed ""

type relationships = {
  belongs_to : belongs_to;
  references : belongs_to;
  tagged_as : belongs_to;
  part_of : belongs_to;
  comes_after : belongs_to;
  has_message : belongs_to;
  was_given : belongs_to;
}

let relationships_json (r : relationships) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("belongsTo", belongs_to_json r.belongs_to);
         Option.Some ("references", belongs_to_json r.references);
         Option.Some ("taggedAs", belongs_to_json r.tagged_as);
         Option.Some ("partOf", belongs_to_json r.part_of);
         Option.Some ("comesAfter", belongs_to_json r.comes_after);
         Option.Some ("hasMessage", belongs_to_json r.has_message);
         Option.Some ("wasGiven", belongs_to_json r.was_given);
       ])

let relationships_of_json :
    Yojson.Safe.t -> (relationships, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only
          [
            "belongsTo";
            "references";
            "taggedAs";
            "partOf";
            "comesAfter";
            "hasMessage";
            "wasGiven";
          ]
          members
      in
      let* v_belongs_to =
        required (record belongs_to_of_json) "belongsTo" members
      in
      let* v_references =
        required (record belongs_to_of_json) "references" members
      in
      let* v_tagged_as =
        required (record belongs_to_of_json) "taggedAs" members
      in
      let* v_part_of = required (record belongs_to_of_json) "partOf" members in
      let* v_comes_after =
        required (record belongs_to_of_json) "comesAfter" members
      in
      let* v_has_message =
        required (record belongs_to_of_json) "hasMessage" members
      in
      let* v_was_given =
        required (record belongs_to_of_json) "wasGiven" members
      in
      Ok
        ({
           belongs_to = v_belongs_to;
           references = v_references;
           tagged_as = v_tagged_as;
           part_of = v_part_of;
           comes_after = v_comes_after;
           has_message = v_has_message;
           was_given = v_was_given;
         }
          : relationships)
  | _ -> malformed ""

type stub = { node : string; marker : string }

let stub_json (r : stub) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("node", (fun s -> `String s) r.node);
         Option.Some ("marker", (fun s -> `String s) r.marker);
       ])

let stub_of_json : Yojson.Safe.t -> (stub, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "node"; "marker" ] members in
      let* v_node = required string "node" members in
      let* v_marker = required string "marker" members in
      Ok ({ node = v_node; marker = v_marker } : stub)
  | _ -> malformed ""

type t = {
  comment : string;
  nodes : nodes;
  relationships : relationships;
  stub : stub;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some ("nodes", nodes_json r.nodes);
         Option.Some ("relationships", relationships_json r.relationships);
         Option.Some ("stub", stub_json r.stub);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "nodes"; "relationships"; "stub" ] members in
      let* v_comment = required string "$comment" members in
      let* v_nodes = required (record nodes_of_json) "nodes" members in
      let* v_relationships =
        required (record relationships_of_json) "relationships" members
      in
      let* v_stub = required (record stub_of_json) "stub" members in
      Ok
        ({
           comment = v_comment;
           nodes = v_nodes;
           relationships = v_relationships;
           stub = v_stub;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The shape of the graph every store keeps (WEAVER.md \194\167 What the \
        graph holds), as a reader of a store finds it: each kind of node by \
        its label, the property it is one of its kind by (`key`) and the \
        properties a reader finds one by (`lookups`); each kind of \
        relationship by its type, the kind of node it goes from and the kind \
        it goes to; and the stub. What a node holds is its codec row, the \
        `properties` and `json` of definitions/tables/graph/codec_cases.ml's \
        part that `row` names; a node without a row holds its key alone. How a \
        store spells a node, a list or a property is its own dialect, as \
        definitions/tables/graph/codec_cases.ml says of a row. What a link, a \
        turn or a conversation goes to and the graph has not been given yet is \
        a stub: a node holding its key and the marker, `true`, and nothing \
        else. It is not a resource the graph holds: no read answers it, lists \
        it, counts it or follows it. Storing the resource fills it in, and the \
        marker goes. A store makes what else it likes of its own, such as a \
        second label or an index; no reader reads it.";
     nodes =
       ({
          resource =
            ({
               label = "Resource";
               row = Some "resourceStored";
               key = "id";
               lookups = [ "name"; "entityTypes" ];
             }
              : resource);
          annotation =
            ({
               label = "Annotation";
               row = Some "annotationStored";
               key = "id";
               lookups = [ "resourceId" ];
             }
              : resource);
          entity_type =
            ({ label = "EntityType"; row = None; key = "name"; lookups = [] }
              : resource);
          conversation =
            ({
               label = "Conversation";
               row = Some "conversationStored";
               key = "id";
               lookups = [];
             }
              : resource);
          turn =
            ({
               label = "Turn";
               row = Some "turnStored";
               key = "id";
               lookups = [ "conversationId" ];
             }
              : resource);
        }
         : nodes);
     relationships =
       ({
          belongs_to =
            ({
               type_ = "BELONGS_TO";
               from = "annotation";
               to_ = "resource";
               says =
                 "The resource the annotation is on, the one its row's \
                  `resourceId` names. An annotation has one.";
             }
              : belongs_to);
          references =
            ({
               type_ = "REFERENCES";
               from = "annotation";
               to_ = "resource";
               says =
                 "The resource the annotation links to, the one its row's \
                  `source` names, held or a stub. An annotation has one where \
                  its row has a `source`, and none where it has not.";
             }
              : belongs_to);
          tagged_as =
            ({
               type_ = "TAGGED_AS";
               from = "annotation";
               to_ = "entityType";
               says =
                 "One of the annotation's entity tags, the entity type of that \
                  name. An annotation has one to each of its tags.";
             }
              : belongs_to);
          part_of =
            ({
               type_ = "PART_OF";
               from = "turn";
               to_ = "conversation";
               says =
                 "The conversation the turn is in, the one its row's \
                  `conversationId` names. A turn has one.";
             }
              : belongs_to);
          comes_after =
            ({
               type_ = "COMES_AFTER";
               from = "turn";
               to_ = "turn";
               says =
                 "The turn, of the same conversation, that the turn comes \
                  after. A turn has one, or none where it begins its \
                  conversation. Two turns that come after one are two \
                  branches.";
             }
              : belongs_to);
          has_message =
            ({
               type_ = "HAS_MESSAGE";
               from = "turn";
               to_ = "resource";
               says =
                 "The resource that is the turn's message, held or a stub. A \
                  turn has one.";
             }
              : belongs_to);
          was_given =
            ({
               type_ = "WAS_GIVEN";
               from = "conversation";
               to_ = "resource";
               says =
                 "A text a model was given in the conversation, held or a \
                  stub. A conversation has one to each text, however many of \
                  its runs were given it.";
             }
              : belongs_to);
        }
         : relationships);
     stub = ({ node = "resource"; marker = "stub" } : stub);
   }
    : t)
