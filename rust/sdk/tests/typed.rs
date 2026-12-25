//! The bus typed by channel: what the typed methods put on the wire and read
//! off it, and the shapes the annotation model's types decode.

use serde_json::{Map, Value, json};
use std::sync::Arc;
use std::time::Duration;
use tokio::time::Instant;
use xynolog::bus::{Bus, StreamError, heard};
use xynolog::channels::{
    BRIDGED_CHANNELS, BeckonFocus, BrowseEntityTypesRequested, BrowseEntityTypesResult,
    BrowseResourceFailed, Channel, JobCreate, MarkAdded, MarkArchived, MarkEntityTagAdded,
    MarkEntityTagRemoved, Recorded, Request, YieldCreate, YieldCreated,
};
use xynolog::client::ClientTiming;
use xynolog::errors::{RequestFailure, TransportErrorCode};
use xynolog::testing::as_id;
use xynolog::testing::schema_fault;
use xynolog::testing::{FaultAction, FaultyTransport};
use xynolog::transport::{Frame, Transport};
use xynolog::types::FrameRefusal;
use xynolog::types::{
    Annotation, AnnotationBodies, AnnotationTargetValue, BeckonFocusEvent,
    BrowseEntityTypesRequest, GetAnnotationsResponse, Motivation, ResourceId,
};
use xynolog::types::{BusFrame, Envelope};
use xynolog::types::{Fault, FrameRefusalReason};

fn object(value: Value) -> Map<String, Value> {
    value.as_object().cloned().expect("an object")
}

fn bus() -> (Bus, FaultyTransport) {
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
    (
        Bus::new(Arc::new(transport.clone()), ClientTiming::default()),
        transport,
    )
}

#[test]
fn a_channels_type_names_it_and_an_operations_request_names_its_replies() {
    assert_eq!(JobCreate::NAME, "job:create");
    assert_eq!(<JobCreate as Request>::Result::NAME, "job:created");
    assert_eq!(<JobCreate as Request>::Failure::NAME, "job:create-failed");
    // A stamp is the payload's only where its schema declares it.
    assert!(YieldCreate::STAMPS.contains(&"_userId"));
    assert!(BeckonFocus::STAMPS.is_empty());
}

#[tokio::test]
async fn a_typed_emit_sends_the_channels_name_and_its_payload_as_an_object() {
    let (bus, transport) = bus();
    let mut sent = transport.frames(BeckonFocus::NAME).expect("frames");
    let event: BeckonFocusEvent =
        serde_json::from_value(json!({ "annotationId": "ann-1", "resourceId": "res-1" }))
            .expect("an event");
    bus.emit::<BeckonFocus>(&event, Envelope::default())
        .await
        .expect("it is sent");
    let frame = sent
        .next()
        .await
        .expect("a frame")
        .expect("not lagged")
        .expect("not refused");
    assert_eq!(frame.bus_frame.channel, "beckon:focus");
    assert_eq!(
        frame.bus_frame.payload,
        object(json!({ "annotationId": "ann-1", "resourceId": "res-1" }))
    );
}

#[tokio::test]
async fn a_typed_stream_decodes_each_payload_and_leaves_the_gateways_stamps_out_of_it() {
    let (bus, transport) = bus();
    let mut focus = bus.frames::<BeckonFocus>().expect("a stream");
    let deliver = |payload: &Value, correlation_id: Option<&str>| {
        transport.deliver(Frame {
            bus_frame: BusFrame {
                channel: BeckonFocus::NAME.to_owned(),
                payload: object(payload.clone()),
                correlation_id: correlation_id.map(str::to_owned),
                scope: Some(as_id("res-1")),
            },
            trace: None,
            stream_id: None,
        })
    };
    let malformed = json!({ "annotationId": 7, "resourceId": "res-1" });
    let lacking = json!({ "annotationId": "ann-1", "_userId": "did:web:example.org:users:alice" });
    deliver(
        &json!({
            "annotationId": "ann-1",
            "resourceId": "res-1",
            "_userId": "did:web:example.org:users:alice"
        }),
        None,
    );
    deliver(&malformed, Some("c-1"));
    deliver(&lacking, None);

    let delivered = focus.next().await.expect("a frame").expect("it decodes");
    assert_eq!(delivered.payload.annotation_id.as_deref(), Some("ann-1"));
    assert_eq!(
        delivered.user_id.as_deref(),
        Some("did:web:example.org:users:alice")
    );
    assert_eq!(delivered.scope.as_deref(), Some("res-1"));
    // A payload that is not the channel's is refused, not skipped: by its
    // first fault, named within the payload, with the payload as it came,
    // stamps and all, and the frame's scope and correlation id.
    for (member, reason, payload, correlation_id, said) in [
        (
            "payload.annotationId",
            FrameRefusalReason::Malformed,
            malformed,
            Some("c-1"),
            "a frame on beckon:focus is not that channel's: its `payload.annotationId` is malformed",
        ),
        (
            "payload.resourceId",
            FrameRefusalReason::Lacks,
            lacking,
            None,
            "a frame on beckon:focus is not that channel's: it has no `payload.resourceId`",
        ),
    ] {
        match focus.next().await {
            Some(Err(StreamError::Refused(refusal))) => {
                assert_eq!(refusal.to_string(), said);
                assert_eq!(
                    *refusal,
                    FrameRefusal {
                        channel: BeckonFocus::NAME.to_owned(),
                        member: member.to_owned(),
                        reason,
                        payload: Some(payload),
                        scope: Some(as_id("res-1")),
                        correlation_id: correlation_id.map(str::to_owned),
                    }
                );
            }
            Some(Err(other)) => panic!("refused as {other}, not saying {said}"),
            Some(Ok(_)) => panic!("delivered, and it is refused saying {said}"),
            None => panic!("the stream ended before a refusal saying {said}"),
        }
    }
}

/// A frame, a frame whose payload is not the channel's, and a frame its
/// transport refused, each on `channel`.
fn carried(channel: &str) -> [Result<Frame, FrameRefusal>; 3] {
    let frame = |payload: Value| Frame {
        bus_frame: BusFrame {
            channel: channel.to_owned(),
            payload: object(payload),
            correlation_id: Some("c-1".to_owned()),
            scope: None,
        },
        trace: None,
        stream_id: None,
    };
    [
        Ok(frame(
            json!({ "annotationId": "ann-1", "resourceId": "res-1" }),
        )),
        Ok(frame(json!({ "resourceId": 1998 }))),
        Err(FrameRefusal {
            channel: channel.to_owned(),
            member: "correlationId".to_owned(),
            reason: FrameRefusalReason::Malformed,
            payload: None,
            scope: None,
            correlation_id: None,
        }),
    ]
}

#[test]
fn what_was_carried_is_heard_as_a_typed_read_of_its_channel_gives_it() {
    let [frame, unread, refused] = carried(BeckonFocus::NAME);
    let delivered = heard::<BeckonFocus>(frame)
        .expect("its channel's")
        .expect("it decodes");
    assert_eq!(delivered.payload.annotation_id.as_deref(), Some("ann-1"));
    assert_eq!(&*delivered.payload.resource_id, "res-1");
    assert_eq!(delivered.correlation_id.as_deref(), Some("c-1"));
    let unread = heard::<BeckonFocus>(unread)
        .expect("its channel's")
        .expect_err("its payload is not the channel's");
    assert_eq!(
        (unread.member.as_str(), unread.reason),
        ("payload.resourceId", FrameRefusalReason::Malformed)
    );
    let as_it_came = refused.clone().expect_err("a refusal");
    assert_eq!(
        heard::<BeckonFocus>(refused)
            .expect("its channel's")
            .expect_err("its transport refused it"),
        as_it_came
    );
}

#[test]
fn what_was_carried_on_another_channel_is_never_read_as_this_ones() {
    for one in carried(BeckonFocus::NAME) {
        let elsewhere = heard::<BrowseResourceFailed>(one).expect_err("another channel's");
        assert_eq!(elsewhere.code, TransportErrorCode::Error);
        assert_eq!(
            elsewhere.message,
            "a frame on beckon:focus read as one on browse:resource-failed"
        );
    }
}

#[tokio::test(start_paused = true)]
async fn a_request_whose_reply_is_refused_fails_at_once_saying_so() {
    // The gateway's reply is lost on the wire; the refusal of a frame that
    // names the request is what comes.
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![FaultAction::DropReply]);
    transport.queue_reply(
        BrowseEntityTypesRequested::NAME,
        [Some(json!({ "entityTypes": [] }))],
    );
    let bus = Bus::new(Arc::new(transport.clone()), ClientTiming::default());
    let asking = tokio::spawn(async move {
        bus.request::<BrowseEntityTypesRequested>(
            &BrowseEntityTypesRequest {},
            Some(Duration::from_secs(60)),
        )
        .await
    });
    tokio::time::sleep(Duration::from_millis(1)).await;
    let [awaited]: [String; 1] = transport
        .pending_replies()
        .try_into()
        .expect("one request awaits its reply");

    let refused = Instant::now();
    transport.deliver_refusal(FrameRefusal {
        channel: BrowseEntityTypesResult::NAME.to_owned(),
        member: "addedByALaterGateway".to_owned(),
        reason: FrameRefusalReason::Malformed,
        payload: Some(json!({ "response": { "entityTypes": [] } })),
        scope: None,
        correlation_id: Some(awaited),
    });
    let error = asking
        .await
        .expect("the request ran")
        .expect_err("the request fails");
    assert_eq!(
        refused.elapsed(),
        Duration::ZERO,
        "at once, not at its timeout"
    );
    match error {
        RequestFailure::Transport(error) => assert_eq!(
            (error.code, error.message.as_str()),
            (
                TransportErrorCode::Error,
                "a frame on browse:entity-types-result is not that channel's: its `addedByALaterGateway` is malformed"
            )
        ),
        other => panic!("a transport error was expected, not {other:?}"),
    }
}

#[tokio::test]
async fn a_typed_request_resolves_with_its_results_payload() {
    let (bus, transport) = bus();
    transport.queue_reply(
        BrowseEntityTypesRequested::NAME,
        [Some(json!({ "entityTypes": ["Person", "Place"] }))],
    );
    let result = bus
        .request::<BrowseEntityTypesRequested>(&BrowseEntityTypesRequest {}, None)
        .await
        .expect("it is answered");
    assert_eq!(result.response.entity_types, ["Person", "Place"]);
    assert_eq!(
        <BrowseEntityTypesRequested as Request>::Result::NAME,
        BrowseEntityTypesResult::NAME
    );

    // A result that is not the operation's is a failure, never a default.
    transport.queue_reply(BrowseEntityTypesRequested::NAME, [Some(json!("not it"))]);
    let error = bus
        .request::<BrowseEntityTypesRequested>(&BrowseEntityTypesRequest {}, None)
        .await
        .expect_err("it does not decode");
    assert!(matches!(error, RequestFailure::Transport(_)), "{error:?}");
}

// The wire's request, as protocol/specs/src/client/surface.json states it:
// with no deadline of its own, it waits the client's `busRequestTimeoutMs`.
#[tokio::test(start_paused = true)]
async fn a_request_with_no_deadline_of_its_own_waits_the_buss_and_one_with_its_own_waits_that() {
    let timing = ClientTiming {
        bus_request_timeout: Duration::from_millis(1_500),
        ..ClientTiming::default()
    };
    let transport = FaultyTransport::new(
        BRIDGED_CHANNELS,
        vec![FaultAction::DropReply, FaultAction::DropReply],
    );
    transport.queue_reply(BrowseEntityTypesRequested::NAME, [None, None]);
    let bus = Bus::new(Arc::new(transport.clone()), timing);

    let started = Instant::now();
    let unanswered = bus
        .request::<BrowseEntityTypesRequested>(&BrowseEntityTypesRequest {}, None)
        .await
        .expect_err("nobody answers");
    assert_eq!(started.elapsed(), timing.bus_request_timeout);
    assert_eq!(
        unanswered.to_string(),
        "Bus request timed out after 1500ms on browse:entity-types-result"
    );

    let started = Instant::now();
    bus.request::<BrowseEntityTypesRequested>(
        &BrowseEntityTypesRequest {},
        Some(Duration::from_millis(400)),
    )
    .await
    .expect_err("nobody answers");
    assert_eq!(started.elapsed(), Duration::from_millis(400));
}

fn annotation(body: Value, target: Value) -> Value {
    json!({
        "@context": "http://www.w3.org/ns/anno.jsonld",
        "type": "Annotation",
        "id": "ann-1",
        "motivation": "highlighting",
        "created": "2026-10-01T12:00:00.000Z",
        "target": target,
        "body": body,
    })
}

#[test]
fn an_annotation_decodes_with_one_body_or_several_and_a_target_that_is_text_or_an_object() {
    let body = json!({ "type": "TextualBody", "value": "a note", "purpose": "commenting" });
    let one: Annotation = serde_json::from_value(annotation(body.clone(), json!("res-1")))
        .expect("one body and a text target");
    assert!(matches!(
        one.body,
        Some(AnnotationBodies::AnnotationBody(_))
    ));
    assert!(matches!(one.target, AnnotationTargetValue::ResourceId(ref id) if id == "res-1"));

    let wire = annotation(json!([body.clone(), body]), json!({ "source": "res-1" }));
    let several: Annotation = serde_json::from_value(wire.clone()).expect("several bodies");
    assert!(matches!(several.body, Some(AnnotationBodies::List(ref bodies)) if bodies.len() == 2));
    assert!(matches!(
        several.target,
        AnnotationTargetValue::AnnotationTarget(_)
    ));
    assert_eq!(serde_json::to_value(&several).expect("it encodes"), wire);
}

#[test]
fn a_property_that_is_optional_is_absent_or_a_value_and_a_null_is_refused() {
    let read = |wire: Value| -> GetAnnotationsResponse {
        serde_json::from_value(wire).expect("it decodes")
    };
    let absent = json!({ "annotations": [], "total": 0 });
    let stated = json!({ "annotations": [], "total": 0, "motivation": "highlighting" });
    assert_eq!(read(absent.clone()).motivation, None);
    assert_eq!(
        read(stated.clone()).motivation,
        Some(Motivation::Highlighting)
    );
    // Each is read, and survives being written and read again as what it was.
    for wire in [absent, stated] {
        assert_eq!(
            schema_fault("GetAnnotationsResponse", &mut wire.clone()),
            None
        );
        let written = serde_json::to_value(read(wire.clone())).expect("it encodes");
        assert_eq!(written.get("motivation"), wire.get("motivation"));
        assert_eq!(read(written), read(wire));
    }
    let mut null = json!({ "annotations": [], "total": 0, "motivation": null });
    assert_eq!(
        schema_fault("GetAnnotationsResponse", &mut null),
        Some(Fault {
            member: "motivation".to_owned(),
            reason: FrameRefusalReason::Malformed
        })
    );
}

#[tokio::test]
async fn a_resources_channel_is_read_for_a_resource_whose_scope_the_read_holds() {
    let (bus, transport) = bus();
    let (mine, theirs): (ResourceId, ResourceId) = (as_id("res-1"), as_id("res-2"));
    assert_eq!(transport.holds(&mine), 0);

    let mut archived = bus.frames_of::<MarkArchived>(&mine).expect("a stream");
    // Its scope is held from the call, with nothing else holding it: no query
    // of the resource is watched.
    assert_eq!((transport.holds(&mine), transport.holds(&theirs)), (1, 0));
    // Another read holds the other's scope, so the stream carries both.
    let _their_archived = bus.frames_of::<MarkArchived>(&theirs).expect("a stream");

    let recorded = |resource: &str, id: &str| Frame {
        bus_frame: BusFrame {
            channel: MarkArchived::NAME.to_owned(),
            payload: object(json!({
                "id": id,
                "type": "mark:archived",
                "timestamp": "2026-10-01T12:00:00.000Z",
                "userId": "did:web:example.org:users:alice",
                "resourceId": resource,
                "version": 1,
                "payload": {},
                "metadata": { "sequenceNumber": 3 },
            })),
            correlation_id: None,
            scope: Some(as_id(resource)),
        },
        trace: None,
        stream_id: None,
    };
    // A stream carries every scope it holds on the one channel, and the read
    // is given its own resource's frames and no other's.
    transport.deliver(recorded("res-2", "evt-theirs"));
    transport.deliver(recorded("res-1", "evt-mine"));
    let heard = archived.next().await.expect("a frame").expect("it decodes");
    assert_eq!(heard.payload.id, "evt-mine");
    assert_eq!(heard.scope, Some(mine.clone()));

    // Two reads of one resource are two holds, and each lets go when it is
    // dropped.
    let second = bus.frames_of::<MarkArchived>(&mine).expect("a stream");
    assert_eq!(transport.holds(&mine), 2);
    drop(archived);
    assert_eq!(transport.holds(&mine), 1);
    drop(second);
    assert_eq!(transport.holds(&mine), 0);
}

#[test]
fn a_recorded_channel_gives_the_events_own_payload() {
    let stored = json!({
        "id": "0e2f8c0a-4a34-4a8e-9b47-0d6d5a3f8a11",
        "type": "mark:added",
        "timestamp": "2026-10-01T12:00:00.000Z",
        "userId": "did:web:example.org:users:alice",
        "resourceId": "res-1",
        "version": 1,
        "payload": { "annotation": annotation(
            json!({ "type": "TextualBody", "value": "a note", "purpose": "commenting" }),
            json!("res-1"),
        ) },
        "metadata": { "sequenceNumber": 3 },
    });
    let stored: <MarkAdded as Channel>::Payload =
        serde_json::from_value(stored).expect("a stored event decodes");
    let event = MarkAdded::event(&stored).expect("its payload is the channel's");
    assert_eq!(event.annotation.id, "ann-1");
}

#[test]
fn a_recorded_channel_refuses_a_stored_event_of_another_type() {
    // A tag's adding and its removal carry the same payload: read by its
    // payload alone, one would be taken for the other.
    let stored = json!({
        "id": "e-7",
        "type": "mark:entity-tag-removed",
        "timestamp": "2026-10-01T12:00:00.000Z",
        "userId": "did:web:example.org:users:alice",
        "resourceId": "res-1",
        "version": 1,
        "payload": { "entityType": "Person" },
        "metadata": { "sequenceNumber": 4 },
    });
    let stored: <MarkEntityTagRemoved as Channel>::Payload =
        serde_json::from_value(stored).expect("a stored event decodes");
    let refused = MarkEntityTagAdded::event(&stored).expect_err("it is another channel's event");
    assert_eq!(
        refused.to_string(),
        "mark:entity-tag-removed e-7 is not a mark:entity-tag-added event"
    );
    let event = MarkEntityTagRemoved::event(&stored).expect("its payload is the channel's");
    assert_eq!(event.entity_type, "Person");
}

#[test]
fn a_recorded_channel_refuses_a_payload_that_is_not_its_events() {
    // A null where the event's schema allows none is refused, not read as
    // absent.
    let stored = |payload: Value| {
        let stored = json!({
            "id": "e-9",
            "type": "yield:created",
            "timestamp": "2026-10-01T12:00:00.000Z",
            "userId": "did:web:example.org:users:alice",
            "resourceId": "res-1",
            "version": 1,
            "payload": payload,
            "metadata": { "sequenceNumber": 5 },
        });
        serde_json::from_value::<<YieldCreated as Channel>::Payload>(stored)
            .expect("a stored event decodes")
    };
    let alice = json!({ "@type": "Person", "@id": "did:web:example.org:users:alice" });
    let created = json!({
        "name": "Doc", "format": "text/plain", "contentChecksum": "sha256:00",
        "generator": alice, "creator": alice, "wasAttributedTo": alice,
    });
    let event =
        YieldCreated::event(&stored(created.clone())).expect("its payload is the channel's");
    assert_eq!(event.name, "Doc");
    let mut nulled = created;
    nulled["isDraft"] = Value::Null;
    let refused = YieldCreated::event(&stored(nulled)).expect_err("a null isDraft is refused");
    assert_eq!(
        refused.to_string(),
        "the payload of yield:created e-9 is not its event's: its `isDraft` is malformed"
    );
}
