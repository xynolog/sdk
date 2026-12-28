(* Generated from bus/registry.json and its OpenAPI components; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/bus_modules.ml) *)

type 'schema component
type 'schema envelope
type 'schemas recorded
type empty
type void
type record_stream_kind = Resource | Vocabulary | Principal | Conversation
type record_stream = { kind : record_stream_kind; named_by : string option }

type channel_shape =
  | Schema of { component : string }
  | Envelope of { component : string }
  | Stored_event of {
      payload : string;
      enriched : bool;
      stream : record_stream;
    }
  | Void
  | Empty

type channel_kind = Command | Event
type channel_audience = Everyone | Scoped | Declared
type channel_effect = Writes | Reads
type channel_delivery = Positioned | Correlated | Passing
type may_emit = Anyone | Role of string | Nobody

type channel_facts = {
  shape : channel_shape;
  validate : string option;
  kind : channel_kind option;
  audience : channel_audience option;
  effect_ : channel_effect option;
  in_process : bool;
  may_emit : may_emit;
  instrument : bool;
  delivery : channel_delivery option;
  stamps : string list;
}

type 'a channel = { name : string; facts : channel_facts }

type ('request, 'result, 'failure) operation = {
  request : 'request channel;
  result : 'result channel;
  failure : 'failure channel;
  reply_names : string list;
  failure_names : string list;
}

type 'a decoded = Yojson.Raw.t

type decode_error = Schema_codec.error =
  | Invalid_json of string
  | Invalid_payload of Fault.t

type packed_channel = Channel : 'a channel -> packed_channel

type packed_operation =
  | Operation : ('request, 'result, 'failure) operation -> packed_operation

let json value = value
let encode value = Yojson.Raw.to_string value

let schema_shape channel =
  let open Schema_shape in
  match channel.facts.shape with
  | Schema { component } -> reference component
  | Stored_event { payload; enriched; _ } ->
      {
        any with
        all_of =
          [
            reference
              (if enriched then "EnrichedResourceEvent"
               else "StoredEventResponse");
            object_ ~members:[ ("payload", reference payload) ] ();
          ];
      }
  | Envelope { component } ->
      object_ ~required:[ "response" ]
        ~members:[ ("response", reference component) ]
        ~closed:[ "response" ] ()
  | Empty | Void -> object_ ~closed:[] ()

let decode channel = Schema_codec.decode (schema_shape channel)

let decode_received channel =
  let shape =
    match channel.facts.shape with
    | Stored_event { enriched; _ } ->
        Schema_shape.reference
          (if enriched then "EnrichedResourceEvent" else "StoredEventResponse")
    | _ -> schema_shape channel
  in
  Schema_codec.decode_received channel.facts.stamps shape

let name value = value.name
let facts value = value.facts
let request value = value.request
let result value = value.result
let failure value = value.failure
let reply_names value = value.reply_names
let failure_names value = value.failure_names
let trace_field = "_trace"
let user_field = "_userId"
let stream_event = "bus-event"

module Channels = struct
  let yield_created =
    {
      name = "yield:created";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ResourceCreatedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let yield_cloned =
    {
      name = "yield:cloned";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ResourceClonedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let yield_updated =
    {
      name = "yield:updated";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ResourceUpdatedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let yield_moved =
    {
      name = "yield:moved";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ResourceMovedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let yield_representation_added =
    {
      name = "yield:representation-added";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "RepresentationAddedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let yield_representation_removed =
    {
      name = "yield:representation-removed";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "RepresentationRemovedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let yield_turn_added =
    {
      name = "yield:turn-added";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "TurnAddedPayload";
                enriched = false;
                stream =
                  {
                    kind = Conversation;
                    named_by = Some "/payload/conversationId";
                  };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let yield_create =
    {
      name = "yield:create";
      facts =
        {
          shape = Schema { component = "YieldCreateCommand" };
          validate = Some "YieldCreateCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let yield_clone_persist =
    {
      name = "yield:clone-persist";
      facts =
        {
          shape = Schema { component = "YieldClonePersistCommand" };
          validate = Some "YieldClonePersistCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let yield_update =
    {
      name = "yield:update";
      facts =
        {
          shape = Schema { component = "YieldUpdateCommand" };
          validate = Some "YieldUpdateCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let yield_clone =
    {
      name = "yield:clone";
      facts =
        {
          shape = Void;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let yield_clone_token_requested =
    {
      name = "yield:clone-token-requested";
      facts =
        {
          shape = Schema { component = "YieldCloneTokenRequest" };
          validate = Some "YieldCloneTokenRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let yield_clone_resource_requested =
    {
      name = "yield:clone-resource-requested";
      facts =
        {
          shape = Schema { component = "YieldCloneResourceRequest" };
          validate = Some "YieldCloneResourceRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let yield_clone_create =
    {
      name = "yield:clone-create";
      facts =
        {
          shape = Schema { component = "YieldCloneCreateCommand" };
          validate = Some "YieldCloneCreateCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let yield_create_ok =
    {
      name = "yield:create-ok";
      facts =
        {
          shape = Schema { component = "YieldCreateOk" };
          validate = Some "YieldCreateOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_create_failed =
    {
      name = "yield:create-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_clone_persist_ok =
    {
      name = "yield:clone-persist-ok";
      facts =
        {
          shape = Schema { component = "YieldClonePersistOk" };
          validate = Some "YieldClonePersistOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_clone_persist_failed =
    {
      name = "yield:clone-persist-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_update_ok =
    {
      name = "yield:update-ok";
      facts =
        {
          shape = Schema { component = "YieldUpdateOk" };
          validate = Some "YieldUpdateOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_update_failed =
    {
      name = "yield:update-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_clone_token_generated =
    {
      name = "yield:clone-token-generated";
      facts =
        {
          shape = Envelope { component = "CloneResourceWithTokenResponse" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_clone_token_failed =
    {
      name = "yield:clone-token-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_clone_resource_result =
    {
      name = "yield:clone-resource-result";
      facts =
        {
          shape = Envelope { component = "GetResourceByTokenResponse" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_clone_resource_failed =
    {
      name = "yield:clone-resource-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_clone_created =
    {
      name = "yield:clone-created";
      facts =
        {
          shape = Schema { component = "YieldCloneCreated" };
          validate = Some "YieldCloneCreated";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_clone_create_failed =
    {
      name = "yield:clone-create-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_add_turn =
    {
      name = "yield:add-turn";
      facts =
        {
          shape = Schema { component = "YieldAddTurnCommand" };
          validate = Some "YieldAddTurnCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let yield_add_turn_ok =
    {
      name = "yield:add-turn-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let yield_add_turn_failed =
    {
      name = "yield:add-turn-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_added =
    {
      name = "mark:added";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "AnnotationAddedPayload";
                enriched = true;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let mark_removed =
    {
      name = "mark:removed";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "AnnotationRemovedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let mark_body_updated =
    {
      name = "mark:body-updated";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "AnnotationBodyUpdatedPayload";
                enriched = true;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let mark_entity_tag_added =
    {
      name = "mark:entity-tag-added";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "EntityTagChangedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let mark_entity_tag_removed =
    {
      name = "mark:entity-tag-removed";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "EntityTagChangedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let mark_archived =
    {
      name = "mark:archived";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ResourceArchivedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let mark_unarchived =
    {
      name = "mark:unarchived";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ResourceUnarchivedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let mark_conversation_named =
    {
      name = "mark:conversation-named";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ConversationNamedPayload";
                enriched = false;
                stream =
                  {
                    kind = Conversation;
                    named_by = Some "/payload/conversationId";
                  };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let mark_create_request =
    {
      name = "mark:create-request";
      facts =
        {
          shape = Schema { component = "MarkCreateRequest" };
          validate = Some "MarkCreateRequest";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let mark_delete =
    {
      name = "mark:delete";
      facts =
        {
          shape = Schema { component = "MarkDeleteCommand" };
          validate = Some "MarkDeleteCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let mark_update_body =
    {
      name = "mark:update-body";
      facts =
        {
          shape = Schema { component = "MarkUpdateBodyCommand" };
          validate = Some "MarkUpdateBodyCommand";
          kind = Some Command;
          audience = Some Declared;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let mark_archive =
    {
      name = "mark:archive";
      facts =
        {
          shape = Schema { component = "MarkArchiveCommand" };
          validate = Some "MarkArchiveCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let mark_unarchive =
    {
      name = "mark:unarchive";
      facts =
        {
          shape = Schema { component = "MarkUnarchiveCommand" };
          validate = Some "MarkUnarchiveCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let mark_update_entity_types =
    {
      name = "mark:update-entity-types";
      facts =
        {
          shape = Schema { component = "MarkUpdateEntityTypesCommand" };
          validate = Some "MarkUpdateEntityTypesCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let mark_create_ok =
    {
      name = "mark:create-ok";
      facts =
        {
          shape = Schema { component = "MarkCreateOk" };
          validate = Some "MarkCreateOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_create_failed =
    {
      name = "mark:create-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_commit =
    {
      name = "mark:commit";
      facts =
        {
          shape = Schema { component = "MarkCommitCommand" };
          validate = Some "MarkCommitCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let mark_commit_ok =
    {
      name = "mark:commit-ok";
      facts =
        {
          shape = Schema { component = "MarkCommitOk" };
          validate = Some "MarkCommitOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_commit_failed =
    {
      name = "mark:commit-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_delete_ok =
    {
      name = "mark:delete-ok";
      facts =
        {
          shape = Schema { component = "MarkDeleteOk" };
          validate = Some "MarkDeleteOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_delete_failed =
    {
      name = "mark:delete-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_archive_ok =
    {
      name = "mark:archive-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_archive_failed =
    {
      name = "mark:archive-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_unarchive_ok =
    {
      name = "mark:unarchive-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_unarchive_failed =
    {
      name = "mark:unarchive-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_update_entity_types_ok =
    {
      name = "mark:update-entity-types-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_update_entity_types_failed =
    {
      name = "mark:update-entity-types-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_name_conversation =
    {
      name = "mark:name-conversation";
      facts =
        {
          shape = Schema { component = "MarkNameConversationCommand" };
          validate = Some "MarkNameConversationCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let mark_name_conversation_ok =
    {
      name = "mark:name-conversation-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_name_conversation_failed =
    {
      name = "mark:name-conversation-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let mark_body_update_failed =
    {
      name = "mark:body-update-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = Some Event;
          audience = Some Declared;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let mark_requested =
    {
      name = "mark:requested";
      facts =
        {
          shape = Schema { component = "MarkRequestedEvent" };
          validate = Some "MarkRequestedEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let mark_submit =
    {
      name = "mark:submit";
      facts =
        {
          shape = Schema { component = "MarkSubmitEvent" };
          validate = Some "MarkSubmitEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let mark_create_error =
    {
      name = "mark:create-error";
      facts =
        {
          shape = Schema { component = "ResourceErrorEvent" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let mark_delete_error =
    {
      name = "mark:delete-error";
      facts =
        {
          shape = Schema { component = "ResourceErrorEvent" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let bind_body_error =
    {
      name = "bind:body-error";
      facts =
        {
          shape = Schema { component = "ResourceErrorEvent" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let frame_entity_type_added =
    {
      name = "frame:entity-type-added";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "EntityTypeAddedPayload";
                enriched = false;
                stream = { kind = Vocabulary; named_by = None };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let frame_tag_schema_added =
    {
      name = "frame:tag-schema-added";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "TagSchemaAddedPayload";
                enriched = false;
                stream = { kind = Vocabulary; named_by = None };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let frame_add_entity_type =
    {
      name = "frame:add-entity-type";
      facts =
        {
          shape = Schema { component = "FrameAddEntityTypeCommand" };
          validate = Some "FrameAddEntityTypeCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let frame_add_tag_schema =
    {
      name = "frame:add-tag-schema";
      facts =
        {
          shape = Schema { component = "FrameAddTagSchemaCommand" };
          validate = Some "FrameAddTagSchemaCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let frame_entity_type_add_ok =
    {
      name = "frame:entity-type-add-ok";
      facts =
        {
          shape = Schema { component = "FrameAddOk" };
          validate = Some "FrameAddOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let frame_entity_type_add_failed =
    {
      name = "frame:entity-type-add-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let frame_tag_schema_add_ok =
    {
      name = "frame:tag-schema-add-ok";
      facts =
        {
          shape = Schema { component = "FrameAddOk" };
          validate = Some "FrameAddOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let frame_tag_schema_add_failed =
    {
      name = "frame:tag-schema-add-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let principal_profiled =
    {
      name = "principal:profiled";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "PrincipalProfiledPayload";
                enriched = false;
                stream = { kind = Principal; named_by = Some "/userId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Declared;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let principal_profile =
    {
      name = "principal:profile";
      facts =
        {
          shape = Schema { component = "PrincipalProfileCommand" };
          validate = None;
          kind = Some Command;
          audience = Some Declared;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Nobody;
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let bind_initiate =
    {
      name = "bind:initiate";
      facts =
        {
          shape = Schema { component = "BindInitiateCommand" };
          validate = Some "BindInitiateCommand";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let bind_update_body =
    {
      name = "bind:update-body";
      facts =
        {
          shape = Schema { component = "BindUpdateBodyCommand" };
          validate = Some "BindUpdateBodyCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let bind_body_updated =
    {
      name = "bind:body-updated";
      facts =
        {
          shape = Schema { component = "BindBodyUpdated" };
          validate = Some "BindBodyUpdated";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let bind_body_update_failed =
    {
      name = "bind:body-update-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let match_search_requested =
    {
      name = "match:search-requested";
      facts =
        {
          shape = Schema { component = "MatchSearchRequest" };
          validate = Some "MatchSearchRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let match_search_results =
    {
      name = "match:search-results";
      facts =
        {
          shape = Schema { component = "MatchSearchResult" };
          validate = Some "MatchSearchResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let match_search_failed =
    {
      name = "match:search-failed";
      facts =
        {
          shape = Schema { component = "MatchSearchFailed" };
          validate = Some "MatchSearchFailed";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let match_resources_requested =
    {
      name = "match:resources-requested";
      facts =
        {
          shape = Schema { component = "MatchResourcesRequest" };
          validate = Some "MatchResourcesRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let match_resources_result =
    {
      name = "match:resources-result";
      facts =
        {
          shape = Schema { component = "MatchResourcesResult" };
          validate = Some "MatchResourcesResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let match_resources_failed =
    {
      name = "match:resources-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let match_limits_requested =
    {
      name = "match:limits-requested";
      facts =
        {
          shape = Schema { component = "InferenceLimitsRequest" };
          validate = Some "InferenceLimitsRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let match_limits_result =
    {
      name = "match:limits-result";
      facts =
        {
          shape = Schema { component = "InferenceLimitsResult" };
          validate = Some "InferenceLimitsResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let match_limits_failed =
    {
      name = "match:limits-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_requested =
    {
      name = "gather:requested";
      facts =
        {
          shape = Schema { component = "GatherAnnotationRequest" };
          validate = Some "GatherAnnotationRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let gather_complete =
    {
      name = "gather:complete";
      facts =
        {
          shape = Schema { component = "GatherAnnotationComplete" };
          validate = Some "GatherAnnotationComplete";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_failed =
    {
      name = "gather:failed";
      facts =
        {
          shape = Schema { component = "GatherFailed" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_resource_requested =
    {
      name = "gather:resource-requested";
      facts =
        {
          shape = Schema { component = "GatherResourceRequest" };
          validate = Some "GatherResourceRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let gather_resource_complete =
    {
      name = "gather:resource-complete";
      facts =
        {
          shape = Schema { component = "GatherResourceComplete" };
          validate = Some "GatherResourceComplete";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_resource_failed =
    {
      name = "gather:resource-failed";
      facts =
        {
          shape = Schema { component = "GatherResourceFailed" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_summary_requested =
    {
      name = "gather:summary-requested";
      facts =
        {
          shape = Schema { component = "GatherSummaryRequest" };
          validate = Some "GatherSummaryRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let gather_summary_result =
    {
      name = "gather:summary-result";
      facts =
        {
          shape = Envelope { component = "ContextualSummaryResponse" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_summary_failed =
    {
      name = "gather:summary-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_referenced_by_requested =
    {
      name = "gather:referenced-by-requested";
      facts =
        {
          shape = Schema { component = "GatherReferencedByRequest" };
          validate = Some "GatherReferencedByRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let gather_referenced_by_result =
    {
      name = "gather:referenced-by-result";
      facts =
        {
          shape = Schema { component = "GatherReferencedByResult" };
          validate = Some "GatherReferencedByResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_referenced_by_failed =
    {
      name = "gather:referenced-by-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_limits_requested =
    {
      name = "gather:limits-requested";
      facts =
        {
          shape = Schema { component = "InferenceLimitsRequest" };
          validate = Some "InferenceLimitsRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let gather_limits_result =
    {
      name = "gather:limits-result";
      facts =
        {
          shape = Schema { component = "InferenceLimitsResult" };
          validate = Some "InferenceLimitsResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let gather_limits_failed =
    {
      name = "gather:limits-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_resource_requested =
    {
      name = "browse:resource-requested";
      facts =
        {
          shape = Schema { component = "BrowseResourceRequest" };
          validate = Some "BrowseResourceRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_resource_result =
    {
      name = "browse:resource-result";
      facts =
        {
          shape = Schema { component = "BrowseResourceResult" };
          validate = Some "BrowseResourceResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_resource_failed =
    {
      name = "browse:resource-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_resources_requested =
    {
      name = "browse:resources-requested";
      facts =
        {
          shape = Schema { component = "BrowseResourcesRequest" };
          validate = Some "BrowseResourcesRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_resources_result =
    {
      name = "browse:resources-result";
      facts =
        {
          shape = Schema { component = "BrowseResourcesResult" };
          validate = Some "BrowseResourcesResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_resources_failed =
    {
      name = "browse:resources-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_annotation_requested =
    {
      name = "browse:annotation-requested";
      facts =
        {
          shape = Schema { component = "BrowseAnnotationRequest" };
          validate = Some "BrowseAnnotationRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_annotation_result =
    {
      name = "browse:annotation-result";
      facts =
        {
          shape = Schema { component = "BrowseAnnotationResult" };
          validate = Some "BrowseAnnotationResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_annotation_failed =
    {
      name = "browse:annotation-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_events_requested =
    {
      name = "browse:events-requested";
      facts =
        {
          shape = Schema { component = "BrowseEventsRequest" };
          validate = Some "BrowseEventsRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_events_result =
    {
      name = "browse:events-result";
      facts =
        {
          shape = Schema { component = "BrowseEventsResult" };
          validate = Some "BrowseEventsResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_events_failed =
    {
      name = "browse:events-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_annotation_history_requested =
    {
      name = "browse:annotation-history-requested";
      facts =
        {
          shape = Schema { component = "BrowseAnnotationHistoryRequest" };
          validate = Some "BrowseAnnotationHistoryRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_annotation_history_result =
    {
      name = "browse:annotation-history-result";
      facts =
        {
          shape = Schema { component = "BrowseAnnotationHistoryResult" };
          validate = Some "BrowseAnnotationHistoryResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_annotation_history_failed =
    {
      name = "browse:annotation-history-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_entity_types_requested =
    {
      name = "browse:entity-types-requested";
      facts =
        {
          shape = Schema { component = "BrowseEntityTypesRequest" };
          validate = Some "BrowseEntityTypesRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_entity_types_result =
    {
      name = "browse:entity-types-result";
      facts =
        {
          shape = Schema { component = "BrowseEntityTypesResult" };
          validate = Some "BrowseEntityTypesResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_entity_types_failed =
    {
      name = "browse:entity-types-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_tag_schemas_requested =
    {
      name = "browse:tag-schemas-requested";
      facts =
        {
          shape = Schema { component = "BrowseTagSchemasRequest" };
          validate = Some "BrowseTagSchemasRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_tag_schemas_result =
    {
      name = "browse:tag-schemas-result";
      facts =
        {
          shape = Schema { component = "BrowseTagSchemasResult" };
          validate = Some "BrowseTagSchemasResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_tag_schemas_failed =
    {
      name = "browse:tag-schemas-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_engines_requested =
    {
      name = "browse:engines-requested";
      facts =
        {
          shape = Schema { component = "BrowseEnginesRequest" };
          validate = Some "BrowseEnginesRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_engines_result =
    {
      name = "browse:engines-result";
      facts =
        {
          shape = Schema { component = "BrowseEnginesResult" };
          validate = Some "BrowseEnginesResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_engines_failed =
    {
      name = "browse:engines-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_profiles_requested =
    {
      name = "browse:profiles-requested";
      facts =
        {
          shape = Schema { component = "BrowseProfilesRequest" };
          validate = Some "BrowseProfilesRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_profiles_result =
    {
      name = "browse:profiles-result";
      facts =
        {
          shape = Schema { component = "BrowseProfilesResult" };
          validate = Some "BrowseProfilesResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_profiles_failed =
    {
      name = "browse:profiles-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_kb_requested =
    {
      name = "browse:kb-requested";
      facts =
        {
          shape = Schema { component = "BrowseKbRequest" };
          validate = Some "BrowseKbRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_kb_result =
    {
      name = "browse:kb-result";
      facts =
        {
          shape = Schema { component = "BrowseKbResult" };
          validate = Some "BrowseKbResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_kb_failed =
    {
      name = "browse:kb-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_directory_requested =
    {
      name = "browse:directory-requested";
      facts =
        {
          shape = Schema { component = "BrowseDirectoryRequest" };
          validate = Some "BrowseDirectoryRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_directory_result =
    {
      name = "browse:directory-result";
      facts =
        {
          shape = Schema { component = "BrowseDirectoryResult" };
          validate = Some "BrowseDirectoryResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_directory_failed =
    {
      name = "browse:directory-failed";
      facts =
        {
          shape = Schema { component = "BrowseDirectoryFailed" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_conversations_requested =
    {
      name = "browse:conversations-requested";
      facts =
        {
          shape = Schema { component = "BrowseConversationsRequest" };
          validate = Some "BrowseConversationsRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_conversations_result =
    {
      name = "browse:conversations-result";
      facts =
        {
          shape = Schema { component = "BrowseConversationsResult" };
          validate = Some "BrowseConversationsResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_conversations_failed =
    {
      name = "browse:conversations-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let browse_click =
    {
      name = "browse:click";
      facts =
        {
          shape = Schema { component = "BrowseClickEvent" };
          validate = Some "BrowseClickEvent";
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_resource_open =
    {
      name = "browse:resource-open";
      facts =
        {
          shape = Schema { component = "BrowseResourceOpenEvent" };
          validate = Some "BrowseResourceOpenEvent";
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_resource_viewed =
    {
      name = "browse:resource-viewed";
      facts =
        {
          shape = Schema { component = "BrowseResourceViewedEvent" };
          validate = Some "BrowseResourceViewedEvent";
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let browse_entity_type_clicked =
    {
      name = "browse:entity-type-clicked";
      facts =
        {
          shape = Schema { component = "BrowseEntityTypeClickedEvent" };
          validate = Some "BrowseEntityTypeClickedEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let panel_toggle =
    {
      name = "panel:toggle";
      facts =
        {
          shape = Schema { component = "BrowsePanelToggleEvent" };
          validate = Some "BrowsePanelToggleEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let panel_open =
    {
      name = "panel:open";
      facts =
        {
          shape = Schema { component = "BrowsePanelOpenEvent" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let panel_close =
    {
      name = "panel:close";
      facts =
        {
          shape = Void;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let shell_sidebar_toggle =
    {
      name = "shell:sidebar-toggle";
      facts =
        {
          shape = Void;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let tabs_close =
    {
      name = "tabs:close";
      facts =
        {
          shape = Schema { component = "BrowseResourceCloseEvent" };
          validate = Some "BrowseResourceCloseEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let tabs_reorder =
    {
      name = "tabs:reorder";
      facts =
        {
          shape = Schema { component = "BrowseResourceReorderEvent" };
          validate = Some "BrowseResourceReorderEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let nav_link_clicked =
    {
      name = "nav:link-clicked";
      facts =
        {
          shape = Schema { component = "BrowseLinkClickedEvent" };
          validate = Some "BrowseLinkClickedEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let nav_push =
    {
      name = "nav:push";
      facts =
        {
          shape = Schema { component = "BrowseRouterPushEvent" };
          validate = Some "BrowseRouterPushEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let nav_external =
    {
      name = "nav:external";
      facts =
        {
          shape = Schema { component = "BrowseExternalNavigateEvent" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let beckon_hover =
    {
      name = "beckon:hover";
      facts =
        {
          shape = Schema { component = "BeckonHoverEvent" };
          validate = Some "BeckonHoverEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let beckon_focus =
    {
      name = "beckon:focus";
      facts =
        {
          shape = Schema { component = "BeckonFocusEvent" };
          validate = Some "BeckonFocusEvent";
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let beckon_sparkle =
    {
      name = "beckon:sparkle";
      facts =
        {
          shape = Schema { component = "BeckonSparkleEvent" };
          validate = Some "BeckonSparkleEvent";
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let job_assigned =
    {
      name = "job:assigned";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "JobAssignedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let job_cancel_accepted =
    {
      name = "job:cancel-accepted";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "JobCancelAcceptedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let job_released =
    {
      name = "job:released";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "JobReleasedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let job_completed =
    {
      name = "job:completed";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "JobCompletedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let job_failed =
    {
      name = "job:failed";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "JobFailedPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let job_cancelled =
    {
      name = "job:cancelled";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "JobCancelledPayload";
                enriched = false;
                stream = { kind = Resource; named_by = Some "/resourceId" };
              };
          validate = None;
          kind = Some Event;
          audience = Some Scoped;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Positioned;
          stamps = [];
        };
    }

  let job_append =
    {
      name = "job:append";
      facts =
        {
          shape = Schema { component = "JobAppendCommand" };
          validate = Some "JobAppendCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_append_ok =
    {
      name = "job:append-ok";
      facts =
        {
          shape = Schema { component = "JobAppendOk" };
          validate = Some "JobAppendOk";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_append_failed =
    {
      name = "job:append-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_report_progress =
    {
      name = "job:report-progress";
      facts =
        {
          shape = Schema { component = "JobReportProgressCommand" };
          validate = Some "JobReportProgressCommand";
          kind = Some Command;
          audience = Some Declared;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_checkpoint =
    {
      name = "job:checkpoint";
      facts =
        {
          shape = Schema { component = "JobCheckpointCommand" };
          validate = Some "JobCheckpointCommand";
          kind = Some Command;
          audience = Some Declared;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_announce =
    {
      name = "job:announce";
      facts =
        {
          shape = Schema { component = "JobAnnouncement" };
          validate = Some "JobAnnouncement";
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_status_requested =
    {
      name = "job:status-requested";
      facts =
        {
          shape = Schema { component = "JobStatusRequest" };
          validate = Some "JobStatusRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let job_list_requested =
    {
      name = "job:list-requested";
      facts =
        {
          shape = Schema { component = "JobListRequest" };
          validate = Some "JobListRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let job_create =
    {
      name = "job:create";
      facts =
        {
          shape = Schema { component = "JobCreateCommand" };
          validate = Some "JobCreateCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_ask =
    {
      name = "job:ask";
      facts =
        {
          shape = Schema { component = "JobAskCommand" };
          validate = Some "JobAskCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_take =
    {
      name = "job:take";
      facts =
        {
          shape = Schema { component = "JobTakeCommand" };
          validate = Some "JobTakeCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_claim =
    {
      name = "job:claim";
      facts =
        {
          shape = Schema { component = "JobClaimCommand" };
          validate = Some "JobClaimCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_settle =
    {
      name = "job:settle";
      facts =
        {
          shape = Schema { component = "JobSettleCommand" };
          validate = Some "JobSettleCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_cancel_requested =
    {
      name = "job:cancel-requested";
      facts =
        {
          shape = Schema { component = "JobCancelRequest" };
          validate = Some "JobCancelRequest";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_register_workers =
    {
      name = "job:register-workers";
      facts =
        {
          shape = Schema { component = "JobRegisterWorkersCommand" };
          validate = Some "JobRegisterWorkersCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let job_workers_requested =
    {
      name = "job:workers-requested";
      facts =
        {
          shape = Schema { component = "JobWorkersRequest" };
          validate = Some "JobWorkersRequest";
          kind = None;
          audience = None;
          effect_ = Some Reads;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let job_status_result =
    {
      name = "job:status-result";
      facts =
        {
          shape = Schema { component = "JobStatusResult" };
          validate = Some "JobStatusResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_status_failed =
    {
      name = "job:status-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_list_result =
    {
      name = "job:list-result";
      facts =
        {
          shape = Schema { component = "JobListResult" };
          validate = Some "JobListResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_list_failed =
    {
      name = "job:list-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_created =
    {
      name = "job:created";
      facts =
        {
          shape = Schema { component = "JobCreatedResult" };
          validate = Some "JobCreatedResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_create_failed =
    {
      name = "job:create-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_ask_ok =
    {
      name = "job:ask-ok";
      facts =
        {
          shape = Schema { component = "JobCreatedResult" };
          validate = Some "JobCreatedResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_ask_failed =
    {
      name = "job:ask-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_take_ok =
    {
      name = "job:take-ok";
      facts =
        {
          shape = Schema { component = "JobTakeResult" };
          validate = Some "JobTakeResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_take_failed =
    {
      name = "job:take-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_claimed =
    {
      name = "job:claimed";
      facts =
        {
          shape = Schema { component = "JobClaimedResult" };
          validate = Some "JobClaimedResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_claim_failed =
    {
      name = "job:claim-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_settle_ok =
    {
      name = "job:settle-ok";
      facts =
        {
          shape = Schema { component = "JobSettleResult" };
          validate = Some "JobSettleResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_settle_failed =
    {
      name = "job:settle-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_cancel_ok =
    {
      name = "job:cancel-ok";
      facts =
        {
          shape = Schema { component = "JobCancelResult" };
          validate = Some "JobCancelResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_cancel_failed =
    {
      name = "job:cancel-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_register_workers_ok =
    {
      name = "job:register-workers-ok";
      facts =
        {
          shape = Schema { component = "JobRegisterWorkersResult" };
          validate = Some "JobRegisterWorkersResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_register_workers_failed =
    {
      name = "job:register-workers-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_workers_result =
    {
      name = "job:workers-result";
      facts =
        {
          shape = Schema { component = "JobWorkersResult" };
          validate = Some "JobWorkersResult";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let job_workers_failed =
    {
      name = "job:workers-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let conversation_run_started =
    {
      name = "conversation:run-started";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "RunStartedPayload";
                enriched = false;
                stream =
                  {
                    kind = Conversation;
                    named_by = Some "/payload/conversationId";
                  };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let conversation_tools_called =
    {
      name = "conversation:tools-called";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ToolsCalledPayload";
                enriched = false;
                stream =
                  {
                    kind = Conversation;
                    named_by = Some "/payload/conversationId";
                  };
              };
          validate = None;
          kind = Some Event;
          audience = Some Declared;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let conversation_tool_returned =
    {
      name = "conversation:tool-returned";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "ToolReturnedPayload";
                enriched = false;
                stream =
                  {
                    kind = Conversation;
                    named_by = Some "/payload/conversationId";
                  };
              };
          validate = None;
          kind = Some Event;
          audience = Some Declared;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let conversation_run_ended =
    {
      name = "conversation:run-ended";
      facts =
        {
          shape =
            Stored_event
              {
                payload = "RunEndedPayload";
                enriched = false;
                stream =
                  {
                    kind = Conversation;
                    named_by = Some "/payload/conversationId";
                  };
              };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let conversation_start_run =
    {
      name = "conversation:start-run";
      facts =
        {
          shape = Schema { component = "ConversationStartRunCommand" };
          validate = Some "ConversationStartRunCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let conversation_start_run_ok =
    {
      name = "conversation:start-run-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let conversation_start_run_failed =
    {
      name = "conversation:start-run-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let conversation_call_tools =
    {
      name = "conversation:call-tools";
      facts =
        {
          shape = Schema { component = "ConversationCallToolsCommand" };
          validate = Some "ConversationCallToolsCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let conversation_call_tools_ok =
    {
      name = "conversation:call-tools-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let conversation_call_tools_failed =
    {
      name = "conversation:call-tools-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let conversation_return_tool =
    {
      name = "conversation:return-tool";
      facts =
        {
          shape = Schema { component = "ConversationReturnToolCommand" };
          validate = Some "ConversationReturnToolCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let conversation_return_tool_ok =
    {
      name = "conversation:return-tool-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let conversation_return_tool_failed =
    {
      name = "conversation:return-tool-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let conversation_end_run =
    {
      name = "conversation:end-run";
      facts =
        {
          shape = Schema { component = "ConversationEndRunCommand" };
          validate = Some "ConversationEndRunCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = true;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let conversation_end_run_ok =
    {
      name = "conversation:end-run-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let conversation_end_run_failed =
    {
      name = "conversation:end-run-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = Some "CommandError";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let weave_applied =
    {
      name = "weave:applied";
      facts =
        {
          shape = Schema { component = "WeaveApplied" };
          validate = None;
          kind = Some Event;
          audience = Some Declared;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let smelt_settled =
    {
      name = "smelt:settled";
      facts =
        {
          shape = Schema { component = "SmeltSettled" };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let weave_rebuild =
    {
      name = "weave:rebuild";
      facts =
        {
          shape = Schema { component = "WeaveRebuildCommand" };
          validate = Some "WeaveRebuildCommand";
          kind = None;
          audience = None;
          effect_ = Some Writes;
          in_process = false;
          may_emit = Anyone;
          instrument = false;
          delivery = Some Passing;
          stamps = [ "_userId" ];
        };
    }

  let weave_rebuild_ok =
    {
      name = "weave:rebuild-ok";
      facts =
        {
          shape = Empty;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let weave_rebuild_failed =
    {
      name = "weave:rebuild-failed";
      facts =
        {
          shape = Schema { component = "CommandError" };
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = false;
          may_emit = Role "xynolog-service";
          instrument = false;
          delivery = Some Correlated;
          stamps = [];
        };
    }

  let settings_theme_changed =
    {
      name = "settings:theme-changed";
      facts =
        {
          shape = Schema { component = "SettingsThemeChangedEvent" };
          validate = Some "SettingsThemeChangedEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let settings_line_numbers_toggled =
    {
      name = "settings:line-numbers-toggled";
      facts =
        {
          shape = Void;
          validate = None;
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let settings_locale_changed =
    {
      name = "settings:locale-changed";
      facts =
        {
          shape = Schema { component = "SettingsLocaleChangedEvent" };
          validate = Some "SettingsLocaleChangedEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let settings_hover_delay_changed =
    {
      name = "settings:hover-delay-changed";
      facts =
        {
          shape = Schema { component = "SettingsHoverDelayChangedEvent" };
          validate = Some "SettingsHoverDelayChangedEvent";
          kind = None;
          audience = None;
          effect_ = None;
          in_process = true;
          may_emit = Nobody;
          instrument = false;
          delivery = None;
          stamps = [];
        };
    }

  let bus_resume_gap =
    {
      name = "bus:resume-gap";
      facts =
        {
          shape = Schema { component = "BusResumeGap" };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Nobody;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let session_joined =
    {
      name = "session:joined";
      facts =
        {
          shape = Schema { component = "SessionJoinedEvent" };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Nobody;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }

  let session_left =
    {
      name = "session:left";
      facts =
        {
          shape = Schema { component = "SessionLeftEvent" };
          validate = None;
          kind = Some Event;
          audience = Some Everyone;
          effect_ = None;
          in_process = false;
          may_emit = Nobody;
          instrument = false;
          delivery = Some Passing;
          stamps = [];
        };
    }
end

module Operations = struct
  let bind_update_body =
    {
      request = Channels.bind_update_body;
      result = Channels.bind_body_updated;
      failure = Channels.bind_body_update_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_resource_requested =
    {
      request = Channels.browse_resource_requested;
      result = Channels.browse_resource_result;
      failure = Channels.browse_resource_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_resources_requested =
    {
      request = Channels.browse_resources_requested;
      result = Channels.browse_resources_result;
      failure = Channels.browse_resources_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_annotation_requested =
    {
      request = Channels.browse_annotation_requested;
      result = Channels.browse_annotation_result;
      failure = Channels.browse_annotation_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_annotation_history_requested =
    {
      request = Channels.browse_annotation_history_requested;
      result = Channels.browse_annotation_history_result;
      failure = Channels.browse_annotation_history_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_events_requested =
    {
      request = Channels.browse_events_requested;
      result = Channels.browse_events_result;
      failure = Channels.browse_events_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_entity_types_requested =
    {
      request = Channels.browse_entity_types_requested;
      result = Channels.browse_entity_types_result;
      failure = Channels.browse_entity_types_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_tag_schemas_requested =
    {
      request = Channels.browse_tag_schemas_requested;
      result = Channels.browse_tag_schemas_result;
      failure = Channels.browse_tag_schemas_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_engines_requested =
    {
      request = Channels.browse_engines_requested;
      result = Channels.browse_engines_result;
      failure = Channels.browse_engines_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_profiles_requested =
    {
      request = Channels.browse_profiles_requested;
      result = Channels.browse_profiles_result;
      failure = Channels.browse_profiles_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_kb_requested =
    {
      request = Channels.browse_kb_requested;
      result = Channels.browse_kb_result;
      failure = Channels.browse_kb_failed;
      reply_names = [];
      failure_names = [];
    }

  let browse_directory_requested =
    {
      request = Channels.browse_directory_requested;
      result = Channels.browse_directory_result;
      failure = Channels.browse_directory_failed;
      reply_names = [];
      failure_names = [ "path" ];
    }

  let browse_conversations_requested =
    {
      request = Channels.browse_conversations_requested;
      result = Channels.browse_conversations_result;
      failure = Channels.browse_conversations_failed;
      reply_names = [];
      failure_names = [];
    }

  let frame_add_entity_type =
    {
      request = Channels.frame_add_entity_type;
      result = Channels.frame_entity_type_add_ok;
      failure = Channels.frame_entity_type_add_failed;
      reply_names = [];
      failure_names = [];
    }

  let frame_add_tag_schema =
    {
      request = Channels.frame_add_tag_schema;
      result = Channels.frame_tag_schema_add_ok;
      failure = Channels.frame_tag_schema_add_failed;
      reply_names = [];
      failure_names = [];
    }

  let gather_requested =
    {
      request = Channels.gather_requested;
      result = Channels.gather_complete;
      failure = Channels.gather_failed;
      reply_names = [ "annotationId" ];
      failure_names = [ "annotationId" ];
    }

  let gather_resource_requested =
    {
      request = Channels.gather_resource_requested;
      result = Channels.gather_resource_complete;
      failure = Channels.gather_resource_failed;
      reply_names = [ "resourceId" ];
      failure_names = [ "resourceId" ];
    }

  let gather_summary_requested =
    {
      request = Channels.gather_summary_requested;
      result = Channels.gather_summary_result;
      failure = Channels.gather_summary_failed;
      reply_names = [];
      failure_names = [];
    }

  let gather_referenced_by_requested =
    {
      request = Channels.gather_referenced_by_requested;
      result = Channels.gather_referenced_by_result;
      failure = Channels.gather_referenced_by_failed;
      reply_names = [];
      failure_names = [];
    }

  let gather_limits_requested =
    {
      request = Channels.gather_limits_requested;
      result = Channels.gather_limits_result;
      failure = Channels.gather_limits_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_create =
    {
      request = Channels.job_create;
      result = Channels.job_created;
      failure = Channels.job_create_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_ask =
    {
      request = Channels.job_ask;
      result = Channels.job_ask_ok;
      failure = Channels.job_ask_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_status_requested =
    {
      request = Channels.job_status_requested;
      result = Channels.job_status_result;
      failure = Channels.job_status_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_list_requested =
    {
      request = Channels.job_list_requested;
      result = Channels.job_list_result;
      failure = Channels.job_list_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_take =
    {
      request = Channels.job_take;
      result = Channels.job_take_ok;
      failure = Channels.job_take_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_claim =
    {
      request = Channels.job_claim;
      result = Channels.job_claimed;
      failure = Channels.job_claim_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_settle =
    {
      request = Channels.job_settle;
      result = Channels.job_settle_ok;
      failure = Channels.job_settle_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_cancel_requested =
    {
      request = Channels.job_cancel_requested;
      result = Channels.job_cancel_ok;
      failure = Channels.job_cancel_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_register_workers =
    {
      request = Channels.job_register_workers;
      result = Channels.job_register_workers_ok;
      failure = Channels.job_register_workers_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_workers_requested =
    {
      request = Channels.job_workers_requested;
      result = Channels.job_workers_result;
      failure = Channels.job_workers_failed;
      reply_names = [];
      failure_names = [];
    }

  let job_append =
    {
      request = Channels.job_append;
      result = Channels.job_append_ok;
      failure = Channels.job_append_failed;
      reply_names = [];
      failure_names = [];
    }

  let conversation_start_run =
    {
      request = Channels.conversation_start_run;
      result = Channels.conversation_start_run_ok;
      failure = Channels.conversation_start_run_failed;
      reply_names = [];
      failure_names = [];
    }

  let conversation_call_tools =
    {
      request = Channels.conversation_call_tools;
      result = Channels.conversation_call_tools_ok;
      failure = Channels.conversation_call_tools_failed;
      reply_names = [];
      failure_names = [];
    }

  let conversation_return_tool =
    {
      request = Channels.conversation_return_tool;
      result = Channels.conversation_return_tool_ok;
      failure = Channels.conversation_return_tool_failed;
      reply_names = [];
      failure_names = [];
    }

  let conversation_end_run =
    {
      request = Channels.conversation_end_run;
      result = Channels.conversation_end_run_ok;
      failure = Channels.conversation_end_run_failed;
      reply_names = [];
      failure_names = [];
    }

  let mark_create_request =
    {
      request = Channels.mark_create_request;
      result = Channels.mark_create_ok;
      failure = Channels.mark_create_failed;
      reply_names = [];
      failure_names = [];
    }

  let mark_commit =
    {
      request = Channels.mark_commit;
      result = Channels.mark_commit_ok;
      failure = Channels.mark_commit_failed;
      reply_names = [];
      failure_names = [];
    }

  let mark_delete =
    {
      request = Channels.mark_delete;
      result = Channels.mark_delete_ok;
      failure = Channels.mark_delete_failed;
      reply_names = [];
      failure_names = [];
    }

  let mark_archive =
    {
      request = Channels.mark_archive;
      result = Channels.mark_archive_ok;
      failure = Channels.mark_archive_failed;
      reply_names = [];
      failure_names = [];
    }

  let mark_unarchive =
    {
      request = Channels.mark_unarchive;
      result = Channels.mark_unarchive_ok;
      failure = Channels.mark_unarchive_failed;
      reply_names = [];
      failure_names = [];
    }

  let mark_update_entity_types =
    {
      request = Channels.mark_update_entity_types;
      result = Channels.mark_update_entity_types_ok;
      failure = Channels.mark_update_entity_types_failed;
      reply_names = [];
      failure_names = [];
    }

  let mark_name_conversation =
    {
      request = Channels.mark_name_conversation;
      result = Channels.mark_name_conversation_ok;
      failure = Channels.mark_name_conversation_failed;
      reply_names = [];
      failure_names = [];
    }

  let match_search_requested =
    {
      request = Channels.match_search_requested;
      result = Channels.match_search_results;
      failure = Channels.match_search_failed;
      reply_names = [ "referenceId" ];
      failure_names = [ "referenceId" ];
    }

  let match_resources_requested =
    {
      request = Channels.match_resources_requested;
      result = Channels.match_resources_result;
      failure = Channels.match_resources_failed;
      reply_names = [];
      failure_names = [];
    }

  let match_limits_requested =
    {
      request = Channels.match_limits_requested;
      result = Channels.match_limits_result;
      failure = Channels.match_limits_failed;
      reply_names = [];
      failure_names = [];
    }

  let weave_rebuild =
    {
      request = Channels.weave_rebuild;
      result = Channels.weave_rebuild_ok;
      failure = Channels.weave_rebuild_failed;
      reply_names = [];
      failure_names = [];
    }

  let yield_create =
    {
      request = Channels.yield_create;
      result = Channels.yield_create_ok;
      failure = Channels.yield_create_failed;
      reply_names = [];
      failure_names = [];
    }

  let yield_clone_persist =
    {
      request = Channels.yield_clone_persist;
      result = Channels.yield_clone_persist_ok;
      failure = Channels.yield_clone_persist_failed;
      reply_names = [];
      failure_names = [];
    }

  let yield_update =
    {
      request = Channels.yield_update;
      result = Channels.yield_update_ok;
      failure = Channels.yield_update_failed;
      reply_names = [];
      failure_names = [];
    }

  let yield_clone_create =
    {
      request = Channels.yield_clone_create;
      result = Channels.yield_clone_created;
      failure = Channels.yield_clone_create_failed;
      reply_names = [];
      failure_names = [];
    }

  let yield_clone_resource_requested =
    {
      request = Channels.yield_clone_resource_requested;
      result = Channels.yield_clone_resource_result;
      failure = Channels.yield_clone_resource_failed;
      reply_names = [];
      failure_names = [];
    }

  let yield_clone_token_requested =
    {
      request = Channels.yield_clone_token_requested;
      result = Channels.yield_clone_token_generated;
      failure = Channels.yield_clone_token_failed;
      reply_names = [];
      failure_names = [];
    }

  let yield_add_turn =
    {
      request = Channels.yield_add_turn;
      result = Channels.yield_add_turn_ok;
      failure = Channels.yield_add_turn_failed;
      reply_names = [];
      failure_names = [];
    }
end

let channels =
  [
    Channel Channels.yield_created;
    Channel Channels.yield_cloned;
    Channel Channels.yield_updated;
    Channel Channels.yield_moved;
    Channel Channels.yield_representation_added;
    Channel Channels.yield_representation_removed;
    Channel Channels.yield_turn_added;
    Channel Channels.yield_create;
    Channel Channels.yield_clone_persist;
    Channel Channels.yield_update;
    Channel Channels.yield_clone;
    Channel Channels.yield_clone_token_requested;
    Channel Channels.yield_clone_resource_requested;
    Channel Channels.yield_clone_create;
    Channel Channels.yield_create_ok;
    Channel Channels.yield_create_failed;
    Channel Channels.yield_clone_persist_ok;
    Channel Channels.yield_clone_persist_failed;
    Channel Channels.yield_update_ok;
    Channel Channels.yield_update_failed;
    Channel Channels.yield_clone_token_generated;
    Channel Channels.yield_clone_token_failed;
    Channel Channels.yield_clone_resource_result;
    Channel Channels.yield_clone_resource_failed;
    Channel Channels.yield_clone_created;
    Channel Channels.yield_clone_create_failed;
    Channel Channels.yield_add_turn;
    Channel Channels.yield_add_turn_ok;
    Channel Channels.yield_add_turn_failed;
    Channel Channels.mark_added;
    Channel Channels.mark_removed;
    Channel Channels.mark_body_updated;
    Channel Channels.mark_entity_tag_added;
    Channel Channels.mark_entity_tag_removed;
    Channel Channels.mark_archived;
    Channel Channels.mark_unarchived;
    Channel Channels.mark_conversation_named;
    Channel Channels.mark_create_request;
    Channel Channels.mark_delete;
    Channel Channels.mark_update_body;
    Channel Channels.mark_archive;
    Channel Channels.mark_unarchive;
    Channel Channels.mark_update_entity_types;
    Channel Channels.mark_create_ok;
    Channel Channels.mark_create_failed;
    Channel Channels.mark_commit;
    Channel Channels.mark_commit_ok;
    Channel Channels.mark_commit_failed;
    Channel Channels.mark_delete_ok;
    Channel Channels.mark_delete_failed;
    Channel Channels.mark_archive_ok;
    Channel Channels.mark_archive_failed;
    Channel Channels.mark_unarchive_ok;
    Channel Channels.mark_unarchive_failed;
    Channel Channels.mark_update_entity_types_ok;
    Channel Channels.mark_update_entity_types_failed;
    Channel Channels.mark_name_conversation;
    Channel Channels.mark_name_conversation_ok;
    Channel Channels.mark_name_conversation_failed;
    Channel Channels.mark_body_update_failed;
    Channel Channels.mark_requested;
    Channel Channels.mark_submit;
    Channel Channels.mark_create_error;
    Channel Channels.mark_delete_error;
    Channel Channels.bind_body_error;
    Channel Channels.frame_entity_type_added;
    Channel Channels.frame_tag_schema_added;
    Channel Channels.frame_add_entity_type;
    Channel Channels.frame_add_tag_schema;
    Channel Channels.frame_entity_type_add_ok;
    Channel Channels.frame_entity_type_add_failed;
    Channel Channels.frame_tag_schema_add_ok;
    Channel Channels.frame_tag_schema_add_failed;
    Channel Channels.principal_profiled;
    Channel Channels.principal_profile;
    Channel Channels.bind_initiate;
    Channel Channels.bind_update_body;
    Channel Channels.bind_body_updated;
    Channel Channels.bind_body_update_failed;
    Channel Channels.match_search_requested;
    Channel Channels.match_search_results;
    Channel Channels.match_search_failed;
    Channel Channels.match_resources_requested;
    Channel Channels.match_resources_result;
    Channel Channels.match_resources_failed;
    Channel Channels.match_limits_requested;
    Channel Channels.match_limits_result;
    Channel Channels.match_limits_failed;
    Channel Channels.gather_requested;
    Channel Channels.gather_complete;
    Channel Channels.gather_failed;
    Channel Channels.gather_resource_requested;
    Channel Channels.gather_resource_complete;
    Channel Channels.gather_resource_failed;
    Channel Channels.gather_summary_requested;
    Channel Channels.gather_summary_result;
    Channel Channels.gather_summary_failed;
    Channel Channels.gather_referenced_by_requested;
    Channel Channels.gather_referenced_by_result;
    Channel Channels.gather_referenced_by_failed;
    Channel Channels.gather_limits_requested;
    Channel Channels.gather_limits_result;
    Channel Channels.gather_limits_failed;
    Channel Channels.browse_resource_requested;
    Channel Channels.browse_resource_result;
    Channel Channels.browse_resource_failed;
    Channel Channels.browse_resources_requested;
    Channel Channels.browse_resources_result;
    Channel Channels.browse_resources_failed;
    Channel Channels.browse_annotation_requested;
    Channel Channels.browse_annotation_result;
    Channel Channels.browse_annotation_failed;
    Channel Channels.browse_events_requested;
    Channel Channels.browse_events_result;
    Channel Channels.browse_events_failed;
    Channel Channels.browse_annotation_history_requested;
    Channel Channels.browse_annotation_history_result;
    Channel Channels.browse_annotation_history_failed;
    Channel Channels.browse_entity_types_requested;
    Channel Channels.browse_entity_types_result;
    Channel Channels.browse_entity_types_failed;
    Channel Channels.browse_tag_schemas_requested;
    Channel Channels.browse_tag_schemas_result;
    Channel Channels.browse_tag_schemas_failed;
    Channel Channels.browse_engines_requested;
    Channel Channels.browse_engines_result;
    Channel Channels.browse_engines_failed;
    Channel Channels.browse_profiles_requested;
    Channel Channels.browse_profiles_result;
    Channel Channels.browse_profiles_failed;
    Channel Channels.browse_kb_requested;
    Channel Channels.browse_kb_result;
    Channel Channels.browse_kb_failed;
    Channel Channels.browse_directory_requested;
    Channel Channels.browse_directory_result;
    Channel Channels.browse_directory_failed;
    Channel Channels.browse_conversations_requested;
    Channel Channels.browse_conversations_result;
    Channel Channels.browse_conversations_failed;
    Channel Channels.browse_click;
    Channel Channels.browse_resource_open;
    Channel Channels.browse_resource_viewed;
    Channel Channels.browse_entity_type_clicked;
    Channel Channels.panel_toggle;
    Channel Channels.panel_open;
    Channel Channels.panel_close;
    Channel Channels.shell_sidebar_toggle;
    Channel Channels.tabs_close;
    Channel Channels.tabs_reorder;
    Channel Channels.nav_link_clicked;
    Channel Channels.nav_push;
    Channel Channels.nav_external;
    Channel Channels.beckon_hover;
    Channel Channels.beckon_focus;
    Channel Channels.beckon_sparkle;
    Channel Channels.job_assigned;
    Channel Channels.job_cancel_accepted;
    Channel Channels.job_released;
    Channel Channels.job_completed;
    Channel Channels.job_failed;
    Channel Channels.job_cancelled;
    Channel Channels.job_append;
    Channel Channels.job_append_ok;
    Channel Channels.job_append_failed;
    Channel Channels.job_report_progress;
    Channel Channels.job_checkpoint;
    Channel Channels.job_announce;
    Channel Channels.job_status_requested;
    Channel Channels.job_list_requested;
    Channel Channels.job_create;
    Channel Channels.job_ask;
    Channel Channels.job_take;
    Channel Channels.job_claim;
    Channel Channels.job_settle;
    Channel Channels.job_cancel_requested;
    Channel Channels.job_register_workers;
    Channel Channels.job_workers_requested;
    Channel Channels.job_status_result;
    Channel Channels.job_status_failed;
    Channel Channels.job_list_result;
    Channel Channels.job_list_failed;
    Channel Channels.job_created;
    Channel Channels.job_create_failed;
    Channel Channels.job_ask_ok;
    Channel Channels.job_ask_failed;
    Channel Channels.job_take_ok;
    Channel Channels.job_take_failed;
    Channel Channels.job_claimed;
    Channel Channels.job_claim_failed;
    Channel Channels.job_settle_ok;
    Channel Channels.job_settle_failed;
    Channel Channels.job_cancel_ok;
    Channel Channels.job_cancel_failed;
    Channel Channels.job_register_workers_ok;
    Channel Channels.job_register_workers_failed;
    Channel Channels.job_workers_result;
    Channel Channels.job_workers_failed;
    Channel Channels.conversation_run_started;
    Channel Channels.conversation_tools_called;
    Channel Channels.conversation_tool_returned;
    Channel Channels.conversation_run_ended;
    Channel Channels.conversation_start_run;
    Channel Channels.conversation_start_run_ok;
    Channel Channels.conversation_start_run_failed;
    Channel Channels.conversation_call_tools;
    Channel Channels.conversation_call_tools_ok;
    Channel Channels.conversation_call_tools_failed;
    Channel Channels.conversation_return_tool;
    Channel Channels.conversation_return_tool_ok;
    Channel Channels.conversation_return_tool_failed;
    Channel Channels.conversation_end_run;
    Channel Channels.conversation_end_run_ok;
    Channel Channels.conversation_end_run_failed;
    Channel Channels.weave_applied;
    Channel Channels.smelt_settled;
    Channel Channels.weave_rebuild;
    Channel Channels.weave_rebuild_ok;
    Channel Channels.weave_rebuild_failed;
    Channel Channels.settings_theme_changed;
    Channel Channels.settings_line_numbers_toggled;
    Channel Channels.settings_locale_changed;
    Channel Channels.settings_hover_delay_changed;
    Channel Channels.bus_resume_gap;
    Channel Channels.session_joined;
    Channel Channels.session_left;
  ]

let operations =
  [
    Operation Operations.bind_update_body;
    Operation Operations.browse_resource_requested;
    Operation Operations.browse_resources_requested;
    Operation Operations.browse_annotation_requested;
    Operation Operations.browse_annotation_history_requested;
    Operation Operations.browse_events_requested;
    Operation Operations.browse_entity_types_requested;
    Operation Operations.browse_tag_schemas_requested;
    Operation Operations.browse_engines_requested;
    Operation Operations.browse_profiles_requested;
    Operation Operations.browse_kb_requested;
    Operation Operations.browse_directory_requested;
    Operation Operations.browse_conversations_requested;
    Operation Operations.frame_add_entity_type;
    Operation Operations.frame_add_tag_schema;
    Operation Operations.gather_requested;
    Operation Operations.gather_resource_requested;
    Operation Operations.gather_summary_requested;
    Operation Operations.gather_referenced_by_requested;
    Operation Operations.gather_limits_requested;
    Operation Operations.job_create;
    Operation Operations.job_ask;
    Operation Operations.job_status_requested;
    Operation Operations.job_list_requested;
    Operation Operations.job_take;
    Operation Operations.job_claim;
    Operation Operations.job_settle;
    Operation Operations.job_cancel_requested;
    Operation Operations.job_register_workers;
    Operation Operations.job_workers_requested;
    Operation Operations.job_append;
    Operation Operations.conversation_start_run;
    Operation Operations.conversation_call_tools;
    Operation Operations.conversation_return_tool;
    Operation Operations.conversation_end_run;
    Operation Operations.mark_create_request;
    Operation Operations.mark_commit;
    Operation Operations.mark_delete;
    Operation Operations.mark_archive;
    Operation Operations.mark_unarchive;
    Operation Operations.mark_update_entity_types;
    Operation Operations.mark_name_conversation;
    Operation Operations.match_search_requested;
    Operation Operations.match_resources_requested;
    Operation Operations.match_limits_requested;
    Operation Operations.weave_rebuild;
    Operation Operations.yield_create;
    Operation Operations.yield_clone_persist;
    Operation Operations.yield_update;
    Operation Operations.yield_clone_create;
    Operation Operations.yield_clone_resource_requested;
    Operation Operations.yield_clone_token_requested;
    Operation Operations.yield_add_turn;
  ]

let bridged_channels =
  [
    Channel Channels.yield_created;
    Channel Channels.yield_cloned;
    Channel Channels.yield_updated;
    Channel Channels.yield_moved;
    Channel Channels.yield_turn_added;
    Channel Channels.yield_create_ok;
    Channel Channels.yield_create_failed;
    Channel Channels.yield_clone_persist_ok;
    Channel Channels.yield_clone_persist_failed;
    Channel Channels.yield_update_ok;
    Channel Channels.yield_update_failed;
    Channel Channels.yield_clone_token_generated;
    Channel Channels.yield_clone_token_failed;
    Channel Channels.yield_clone_resource_result;
    Channel Channels.yield_clone_resource_failed;
    Channel Channels.yield_clone_created;
    Channel Channels.yield_clone_create_failed;
    Channel Channels.yield_add_turn_ok;
    Channel Channels.yield_add_turn_failed;
    Channel Channels.mark_conversation_named;
    Channel Channels.mark_create_ok;
    Channel Channels.mark_create_failed;
    Channel Channels.mark_commit_ok;
    Channel Channels.mark_commit_failed;
    Channel Channels.mark_delete_ok;
    Channel Channels.mark_delete_failed;
    Channel Channels.mark_archive_ok;
    Channel Channels.mark_archive_failed;
    Channel Channels.mark_unarchive_ok;
    Channel Channels.mark_unarchive_failed;
    Channel Channels.mark_update_entity_types_ok;
    Channel Channels.mark_update_entity_types_failed;
    Channel Channels.mark_name_conversation_ok;
    Channel Channels.mark_name_conversation_failed;
    Channel Channels.frame_entity_type_added;
    Channel Channels.frame_tag_schema_added;
    Channel Channels.frame_entity_type_add_ok;
    Channel Channels.frame_entity_type_add_failed;
    Channel Channels.frame_tag_schema_add_ok;
    Channel Channels.frame_tag_schema_add_failed;
    Channel Channels.bind_body_updated;
    Channel Channels.bind_body_update_failed;
    Channel Channels.match_search_results;
    Channel Channels.match_search_failed;
    Channel Channels.match_resources_result;
    Channel Channels.match_resources_failed;
    Channel Channels.match_limits_result;
    Channel Channels.match_limits_failed;
    Channel Channels.gather_complete;
    Channel Channels.gather_failed;
    Channel Channels.gather_resource_complete;
    Channel Channels.gather_resource_failed;
    Channel Channels.gather_summary_result;
    Channel Channels.gather_summary_failed;
    Channel Channels.gather_referenced_by_result;
    Channel Channels.gather_referenced_by_failed;
    Channel Channels.gather_limits_result;
    Channel Channels.gather_limits_failed;
    Channel Channels.browse_resource_result;
    Channel Channels.browse_resource_failed;
    Channel Channels.browse_resources_result;
    Channel Channels.browse_resources_failed;
    Channel Channels.browse_annotation_result;
    Channel Channels.browse_annotation_failed;
    Channel Channels.browse_events_result;
    Channel Channels.browse_events_failed;
    Channel Channels.browse_annotation_history_result;
    Channel Channels.browse_annotation_history_failed;
    Channel Channels.browse_entity_types_result;
    Channel Channels.browse_entity_types_failed;
    Channel Channels.browse_tag_schemas_result;
    Channel Channels.browse_tag_schemas_failed;
    Channel Channels.browse_engines_result;
    Channel Channels.browse_engines_failed;
    Channel Channels.browse_profiles_result;
    Channel Channels.browse_profiles_failed;
    Channel Channels.browse_kb_result;
    Channel Channels.browse_kb_failed;
    Channel Channels.browse_directory_result;
    Channel Channels.browse_directory_failed;
    Channel Channels.browse_conversations_result;
    Channel Channels.browse_conversations_failed;
    Channel Channels.browse_click;
    Channel Channels.browse_resource_open;
    Channel Channels.browse_resource_viewed;
    Channel Channels.beckon_focus;
    Channel Channels.beckon_sparkle;
    Channel Channels.job_append_ok;
    Channel Channels.job_append_failed;
    Channel Channels.job_announce;
    Channel Channels.job_status_result;
    Channel Channels.job_status_failed;
    Channel Channels.job_list_result;
    Channel Channels.job_list_failed;
    Channel Channels.job_created;
    Channel Channels.job_create_failed;
    Channel Channels.job_ask_ok;
    Channel Channels.job_ask_failed;
    Channel Channels.job_take_ok;
    Channel Channels.job_take_failed;
    Channel Channels.job_claimed;
    Channel Channels.job_claim_failed;
    Channel Channels.job_settle_ok;
    Channel Channels.job_settle_failed;
    Channel Channels.job_cancel_ok;
    Channel Channels.job_cancel_failed;
    Channel Channels.job_register_workers_ok;
    Channel Channels.job_register_workers_failed;
    Channel Channels.job_workers_result;
    Channel Channels.job_workers_failed;
    Channel Channels.conversation_run_started;
    Channel Channels.conversation_run_ended;
    Channel Channels.conversation_start_run_ok;
    Channel Channels.conversation_start_run_failed;
    Channel Channels.conversation_call_tools_ok;
    Channel Channels.conversation_call_tools_failed;
    Channel Channels.conversation_return_tool_ok;
    Channel Channels.conversation_return_tool_failed;
    Channel Channels.conversation_end_run_ok;
    Channel Channels.conversation_end_run_failed;
    Channel Channels.smelt_settled;
    Channel Channels.weave_rebuild_ok;
    Channel Channels.weave_rebuild_failed;
    Channel Channels.bus_resume_gap;
    Channel Channels.session_joined;
    Channel Channels.session_left;
  ]

let scoped_channels =
  [
    Channel Channels.yield_representation_added;
    Channel Channels.yield_representation_removed;
    Channel Channels.mark_added;
    Channel Channels.mark_removed;
    Channel Channels.mark_body_updated;
    Channel Channels.mark_entity_tag_added;
    Channel Channels.mark_entity_tag_removed;
    Channel Channels.mark_archived;
    Channel Channels.mark_unarchived;
    Channel Channels.job_assigned;
    Channel Channels.job_cancel_accepted;
    Channel Channels.job_released;
    Channel Channels.job_completed;
    Channel Channels.job_failed;
    Channel Channels.job_cancelled;
  ]

let persisted_event_types =
  [
    "yield:created";
    "yield:cloned";
    "yield:updated";
    "yield:moved";
    "yield:representation-added";
    "yield:representation-removed";
    "yield:turn-added";
    "mark:added";
    "mark:removed";
    "mark:body-updated";
    "mark:entity-tag-added";
    "mark:entity-tag-removed";
    "mark:archived";
    "mark:unarchived";
    "mark:conversation-named";
    "frame:entity-type-added";
    "frame:tag-schema-added";
    "principal:profiled";
    "job:assigned";
    "job:cancel-accepted";
    "job:released";
    "job:completed";
    "job:failed";
    "job:cancelled";
    "conversation:run-started";
    "conversation:tools-called";
    "conversation:tool-returned";
    "conversation:run-ended";
  ]

let limits_operations =
  [
    Operation Operations.gather_limits_requested;
    Operation Operations.match_limits_requested;
  ]

let channel_facts =
  List.map (fun (Channel channel) -> (channel.name, channel.facts)) channels
