(* Generated from client/refresh.json; do not edit.
   Regenerate: make generate (codegen/lib/cache_refresh/ocaml.ml) *)

module Query = struct
  let resource = "resource"
  let annotations = "annotations"
  let annotation = "annotation"
  let events = "events"
  let referenced_by = "referencedBy"
  let conversations = "conversations"
  let conversation = "conversation"
  let conversation_run = "conversationRun"
  let resources = "resources"
  let matched_resources = "matchedResources"
  let entity_types = "entityTypes"
  let tag_schemas = "tagSchemas"
  let engines = "engines"
end

let queries =
  [
    ("resource", "browse:resource-requested");
    ("annotation", "browse:annotation-requested");
    ("events", "browse:events-requested");
    ("referencedBy", "gather:referenced-by-requested");
    ("conversations", "browse:conversations-requested");
    ("resources", "browse:resources-requested");
    ("matchedResources", "match:resources-requested");
    ("entityTypes", "browse:entity-types-requested");
    ("tagSchemas", "browse:tag-schemas-requested");
    ("engines", "browse:engines-requested");
  ]

let refresh =
  [
    ( "reopened",
      None,
      true,
      ([], [], [], []),
      [],
      [
        "resources";
        "matchedResources";
        "resource";
        "conversations";
        "conversation";
        "conversationRun";
        "entityTypes";
        "tagSchemas";
        "engines";
      ],
      [],
      [] );
    ( "unreadable",
      None,
      true,
      ([], [], [], []),
      [],
      [
        "resource";
        "annotations";
        "annotation";
        "events";
        "referencedBy";
        "conversations";
        "conversation";
        "conversationRun";
        "resources";
        "matchedResources";
        "entityTypes";
        "tagSchemas";
        "engines";
      ],
      [],
      [] );
    ( "bus:resume-gap",
      None,
      false,
      ([ "scope" ], [], [], []),
      [],
      [ "annotations"; "annotation"; "resource"; "events"; "referencedBy" ],
      [],
      [] );
    ( "mark:added",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "annotations"; "events" ],
      [],
      [] );
    ( "mark:removed",
      None,
      false,
      ([ "resourceId" ], [ "payload"; "annotationId" ], [], []),
      [],
      [ "annotations"; "events" ],
      [],
      [ "annotation" ] );
    ( "mark:delete-ok",
      None,
      false,
      ([], [ "response"; "annotationId" ], [], []),
      [],
      [],
      [],
      [ "annotation" ] );
    ( "mark:body-updated",
      Some "enriched",
      false,
      ([ "resourceId" ], [ "annotation"; "id" ], [], []),
      [ "annotation" ],
      [ "events" ],
      [ "annotations"; "annotation" ],
      [] );
    ( "mark:body-updated",
      Some "unenriched",
      false,
      ([ "resourceId" ], [ "payload"; "annotationId" ], [], []),
      [],
      [ "annotations"; "annotation"; "events" ],
      [],
      [] );
    ( "mark:entity-tag-added",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "annotations"; "resource"; "events" ],
      [],
      [] );
    ( "mark:entity-tag-removed",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "annotations"; "resource"; "events" ],
      [],
      [] );
    ( "mark:archived",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "resource"; "resources"; "matchedResources" ],
      [],
      [] );
    ( "mark:unarchived",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "resource"; "resources"; "matchedResources" ],
      [],
      [] );
    ( "yield:created",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "resource"; "resources"; "matchedResources" ],
      [],
      [] );
    ( "yield:updated",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "resource"; "resources"; "matchedResources" ],
      [],
      [] );
    ( "yield:cloned",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "resource"; "resources"; "matchedResources" ],
      [],
      [] );
    ( "yield:moved",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "resource"; "resources"; "matchedResources" ],
      [],
      [] );
    ( "yield:representation-added",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "resource"; "resources"; "matchedResources" ],
      [],
      [] );
    ( "yield:representation-removed",
      None,
      false,
      ([ "resourceId" ], [], [], []),
      [],
      [ "resource"; "resources"; "matchedResources" ],
      [],
      [] );
    ( "yield:turn-added",
      None,
      false,
      ([], [], [ "payload"; "conversationId" ], [ "payload"; "runId" ]),
      [],
      [ "conversations"; "conversation"; "conversationRun" ],
      [],
      [] );
    ( "mark:conversation-named",
      None,
      false,
      ([], [], [ "payload"; "conversationId" ], []),
      [],
      [ "conversations"; "conversation" ],
      [],
      [] );
    ( "conversation:run-started",
      None,
      false,
      ([], [], [ "payload"; "conversationId" ], [ "payload"; "runId" ]),
      [],
      [ "conversation"; "conversationRun" ],
      [],
      [] );
    ( "conversation:run-ended",
      None,
      false,
      ([], [], [ "payload"; "conversationId" ], [ "payload"; "runId" ]),
      [],
      [ "conversation"; "conversationRun" ],
      [],
      [] );
    ( "frame:entity-type-added",
      None,
      false,
      ([], [], [], []),
      [],
      [ "entityTypes" ],
      [],
      [] );
    ( "frame:tag-schema-added",
      None,
      false,
      ([], [], [], []),
      [],
      [ "tagSchemas" ],
      [],
      [] );
  ]
