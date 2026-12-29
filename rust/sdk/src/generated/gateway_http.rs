// Generated from protocol/specs/src/openapi.json and its paths; do not edit.
// Regenerate: make generate (codegen/lib/gateway_http/rust.ml)
/// A method the gateway's operations use.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Method {
    Get,
    Post,
    Put,
}

/// An operation of the gateway: its method, its path (a `{name}` for each
/// parameter, which the caller fills), whether it is asked with an
/// `Idempotency-Key`, and the media types it sends and answers with, if it
/// has a body.
#[derive(Clone, Copy, Debug)]
pub struct Route {
    pub method: Method,
    pub path: &'static str,
    pub keyed: bool,
    pub sends: Option<&'static str>,
    pub answers: Option<&'static str>,
}

/// `getHealth`.
pub const GET_HEALTH: Route = Route {
    method: Method::Get,
    path: "/api/health",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `getHealthAtRoot`.
pub const GET_HEALTH_AT_ROOT: Route = Route {
    method: Method::Get,
    path: "/",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `getOpenApiDocument`.
pub const GET_OPEN_API_DOCUMENT: Route = Route {
    method: Method::Get,
    path: "/api/openapi.json",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `getProtectedResourceMetadata`.
pub const GET_PROTECTED_RESOURCE_METADATA: Route = Route {
    method: Method::Get,
    path: "/.well-known/oauth-protected-resource",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `createMediaToken`.
pub const CREATE_MEDIA_TOKEN: Route = Route {
    method: Method::Post,
    path: "/api/tokens/media",
    keyed: false,
    sends: Some("application/json"),
    answers: Some("application/json"),
};

/// `getCurrentUser`.
pub const GET_CURRENT_USER: Route = Route {
    method: Method::Get,
    path: "/api/users/me",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `getStatus`.
pub const GET_STATUS: Route = Route {
    method: Method::Get,
    path: "/api/status",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `subscribeToBus`.
pub const SUBSCRIBE_TO_BUS: Route = Route {
    method: Method::Post,
    path: "/bus/subscribe",
    keyed: false,
    sends: Some("application/json"),
    answers: Some("text/event-stream"),
};

/// `emitOnBus`.
pub const EMIT_ON_BUS: Route = Route {
    method: Method::Post,
    path: "/bus/emit",
    keyed: true,
    sends: Some("application/json"),
    answers: Some("application/json"),
};

/// `uploadResource`.
pub const UPLOAD_RESOURCE: Route = Route {
    method: Method::Post,
    path: "/resources",
    keyed: true,
    sends: Some("multipart/form-data"),
    answers: Some("application/json"),
};

/// `getResourceRepresentation`.
pub const GET_RESOURCE_REPRESENTATION: Route = Route {
    method: Method::Get,
    path: "/resources/{id}",
    keyed: false,
    sends: None,
    answers: Some("*/*"),
};

/// `getResourceRepresentationAsLdJson`.
pub const GET_RESOURCE_REPRESENTATION_AS_LD_JSON: Route = Route {
    method: Method::Get,
    path: "/resources/{id}",
    keyed: false,
    sends: None,
    answers: Some("application/ld+json"),
};

/// `uploadRepresentation`.
pub const UPLOAD_REPRESENTATION: Route = Route {
    method: Method::Post,
    path: "/resources/{id}/representations",
    keyed: true,
    sends: Some("multipart/form-data"),
    answers: Some("application/json"),
};

/// `getResourceAnnotations`.
pub const GET_RESOURCE_ANNOTATIONS: Route = Route {
    method: Method::Get,
    path: "/resources/{id}/annotations",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `getResourceRepresentationWithMediaToken`.
pub const GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN: Route = Route {
    method: Method::Get,
    path: "/api/resources/{id}",
    keyed: false,
    sends: None,
    answers: Some("*/*"),
};

/// `getResourceRepresentationWithMediaTokenAsLdJson`.
pub const GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN_AS_LD_JSON: Route = Route {
    method: Method::Get,
    path: "/api/resources/{id}",
    keyed: false,
    sends: None,
    answers: Some("application/ld+json"),
};

/// `getConversation`.
pub const GET_CONVERSATION: Route = Route {
    method: Method::Get,
    path: "/conversations/{conversationId}",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `uploadMessage`.
pub const UPLOAD_MESSAGE: Route = Route {
    method: Method::Put,
    path: "/conversations/{conversationId}/turns/{turnId}",
    keyed: false,
    sends: Some("multipart/form-data"),
    answers: Some("application/json"),
};

/// `getConversationRun`.
pub const GET_CONVERSATION_RUN: Route = Route {
    method: Method::Get,
    path: "/conversations/{conversationId}/runs/{runId}",
    keyed: false,
    sends: None,
    answers: Some("application/json"),
};

/// `uploadGivenText`.
pub const UPLOAD_GIVEN_TEXT: Route = Route {
    method: Method::Post,
    path: "/given-texts",
    keyed: false,
    sends: Some("multipart/form-data"),
    answers: Some("application/json"),
};

pub const REQUEST_HEADER_IDEMPOTENCY_KEY: &str = "Idempotency-Key";
pub const REQUEST_HEADER_IF_RANGE: &str = "If-Range";
pub const REQUEST_HEADER_RANGE: &str = "Range";
pub const REQUEST_HEADER_TRACEPARENT: &str = "traceparent";
pub const REQUEST_HEADER_TRACESTATE: &str = "tracestate";
pub const RESPONSE_HEADER_ACCEPT_RANGES: &str = "Accept-Ranges";
pub const RESPONSE_HEADER_CACHE_CONTROL: &str = "Cache-Control";
pub const RESPONSE_HEADER_CONTENT_LENGTH: &str = "Content-Length";
pub const RESPONSE_HEADER_CONTENT_LOCATION: &str = "Content-Location";
pub const RESPONSE_HEADER_CONTENT_RANGE: &str = "Content-Range";
pub const RESPONSE_HEADER_RETRY_AFTER: &str = "Retry-After";
pub const RESPONSE_HEADER_VARY: &str = "Vary";
pub const RESPONSE_HEADER_WWW_AUTHENTICATE: &str = "WWW-Authenticate";
pub const QUERY_CHECKSUM: &str = "checksum";
pub const QUERY_MEDIA_TOKEN: &str = "token";

/// A member of a `ResourceUpload`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ResourceUploadField {
    Name,
    File,
    Representation,
    RepresentationFields,
    Format,
    StorageUri,
    Language,
    EntityTypes,
    SourceAnnotationId,
    SourceResourceId,
    GenerationPrompt,
    OriginatedFrom,
    Instrument,
    JobId,
    Attempt,
    IsDraft,
    CloneToken,
    ArchiveOriginal,
}

impl ResourceUploadField {
    /// Every member, in the schema's order.
    pub const ALL: [ResourceUploadField; 18] = [
        ResourceUploadField::Name,
        ResourceUploadField::File,
        ResourceUploadField::Representation,
        ResourceUploadField::RepresentationFields,
        ResourceUploadField::Format,
        ResourceUploadField::StorageUri,
        ResourceUploadField::Language,
        ResourceUploadField::EntityTypes,
        ResourceUploadField::SourceAnnotationId,
        ResourceUploadField::SourceResourceId,
        ResourceUploadField::GenerationPrompt,
        ResourceUploadField::OriginatedFrom,
        ResourceUploadField::Instrument,
        ResourceUploadField::JobId,
        ResourceUploadField::Attempt,
        ResourceUploadField::IsDraft,
        ResourceUploadField::CloneToken,
        ResourceUploadField::ArchiveOriginal,
    ];

    /// The name the member is sent under.
    pub const fn name(self) -> &'static str {
        match self {
            ResourceUploadField::Name => "name",
            ResourceUploadField::File => "file",
            ResourceUploadField::Representation => "representation",
            ResourceUploadField::RepresentationFields => "representationFields",
            ResourceUploadField::Format => "format",
            ResourceUploadField::StorageUri => "storageUri",
            ResourceUploadField::Language => "language",
            ResourceUploadField::EntityTypes => "entityTypes",
            ResourceUploadField::SourceAnnotationId => "sourceAnnotationId",
            ResourceUploadField::SourceResourceId => "sourceResourceId",
            ResourceUploadField::GenerationPrompt => "generationPrompt",
            ResourceUploadField::OriginatedFrom => "originatedFrom",
            ResourceUploadField::Instrument => "instrument",
            ResourceUploadField::JobId => "jobId",
            ResourceUploadField::Attempt => "attempt",
            ResourceUploadField::IsDraft => "isDraft",
            ResourceUploadField::CloneToken => "cloneToken",
            ResourceUploadField::ArchiveOriginal => "archiveOriginal",
        }
    }

    /// Whether every upload sends it.
    pub const fn required(self) -> bool {
        match self {
            ResourceUploadField::Name => true,
            ResourceUploadField::File => true,
            ResourceUploadField::Representation => false,
            ResourceUploadField::RepresentationFields => false,
            ResourceUploadField::Format => true,
            ResourceUploadField::StorageUri => true,
            ResourceUploadField::Language => false,
            ResourceUploadField::EntityTypes => false,
            ResourceUploadField::SourceAnnotationId => false,
            ResourceUploadField::SourceResourceId => false,
            ResourceUploadField::GenerationPrompt => false,
            ResourceUploadField::OriginatedFrom => false,
            ResourceUploadField::Instrument => false,
            ResourceUploadField::JobId => false,
            ResourceUploadField::Attempt => false,
            ResourceUploadField::IsDraft => false,
            ResourceUploadField::CloneToken => false,
            ResourceUploadField::ArchiveOriginal => false,
        }
    }
}

/// A member of a `RepresentationUpload`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RepresentationUploadField {
    Format,
    Rel,
    StorageUri,
    Language,
    Instrument,
    File,
}

impl RepresentationUploadField {
    /// Every member, in the schema's order.
    pub const ALL: [RepresentationUploadField; 6] = [
        RepresentationUploadField::Format,
        RepresentationUploadField::Rel,
        RepresentationUploadField::StorageUri,
        RepresentationUploadField::Language,
        RepresentationUploadField::Instrument,
        RepresentationUploadField::File,
    ];

    /// The name the member is sent under.
    pub const fn name(self) -> &'static str {
        match self {
            RepresentationUploadField::Format => "format",
            RepresentationUploadField::Rel => "rel",
            RepresentationUploadField::StorageUri => "storageUri",
            RepresentationUploadField::Language => "language",
            RepresentationUploadField::Instrument => "instrument",
            RepresentationUploadField::File => "file",
        }
    }

    /// Whether every upload sends it.
    pub const fn required(self) -> bool {
        match self {
            RepresentationUploadField::Format => true,
            RepresentationUploadField::Rel => true,
            RepresentationUploadField::StorageUri => true,
            RepresentationUploadField::Language => false,
            RepresentationUploadField::Instrument => false,
            RepresentationUploadField::File => true,
        }
    }
}

/// A member of a `AnchoredTextUpload`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum AnchoredTextUploadField {
    Format,
    Rel,
    ContentChecksum,
    Replaces,
    JobId,
    Attempt,
    Language,
    Instrument,
    File,
}

impl AnchoredTextUploadField {
    /// Every member, in the schema's order.
    pub const ALL: [AnchoredTextUploadField; 9] = [
        AnchoredTextUploadField::Format,
        AnchoredTextUploadField::Rel,
        AnchoredTextUploadField::ContentChecksum,
        AnchoredTextUploadField::Replaces,
        AnchoredTextUploadField::JobId,
        AnchoredTextUploadField::Attempt,
        AnchoredTextUploadField::Language,
        AnchoredTextUploadField::Instrument,
        AnchoredTextUploadField::File,
    ];

    /// The name the member is sent under.
    pub const fn name(self) -> &'static str {
        match self {
            AnchoredTextUploadField::Format => "format",
            AnchoredTextUploadField::Rel => "rel",
            AnchoredTextUploadField::ContentChecksum => "contentChecksum",
            AnchoredTextUploadField::Replaces => "replaces",
            AnchoredTextUploadField::JobId => "jobId",
            AnchoredTextUploadField::Attempt => "attempt",
            AnchoredTextUploadField::Language => "language",
            AnchoredTextUploadField::Instrument => "instrument",
            AnchoredTextUploadField::File => "file",
        }
    }

    /// Whether every upload sends it.
    pub const fn required(self) -> bool {
        match self {
            AnchoredTextUploadField::Format => true,
            AnchoredTextUploadField::Rel => true,
            AnchoredTextUploadField::ContentChecksum => true,
            AnchoredTextUploadField::Replaces => false,
            AnchoredTextUploadField::JobId => false,
            AnchoredTextUploadField::Attempt => false,
            AnchoredTextUploadField::Language => false,
            AnchoredTextUploadField::Instrument => false,
            AnchoredTextUploadField::File => true,
        }
    }
}

/// A member of a `MessageUpload`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MessageUploadField {
    Name,
    File,
    Format,
    PriorTurnId,
    RunId,
    Instrument,
}

impl MessageUploadField {
    /// Every member, in the schema's order.
    pub const ALL: [MessageUploadField; 6] = [
        MessageUploadField::Name,
        MessageUploadField::File,
        MessageUploadField::Format,
        MessageUploadField::PriorTurnId,
        MessageUploadField::RunId,
        MessageUploadField::Instrument,
    ];

    /// The name the member is sent under.
    pub const fn name(self) -> &'static str {
        match self {
            MessageUploadField::Name => "name",
            MessageUploadField::File => "file",
            MessageUploadField::Format => "format",
            MessageUploadField::PriorTurnId => "priorTurnId",
            MessageUploadField::RunId => "runId",
            MessageUploadField::Instrument => "instrument",
        }
    }

    /// Whether every upload sends it.
    pub const fn required(self) -> bool {
        match self {
            MessageUploadField::Name => true,
            MessageUploadField::File => true,
            MessageUploadField::Format => true,
            MessageUploadField::PriorTurnId => false,
            MessageUploadField::RunId => false,
            MessageUploadField::Instrument => false,
        }
    }
}

/// A member of a `GivenTextUpload`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum GivenTextUploadField {
    MadeAs,
    File,
}

impl GivenTextUploadField {
    /// Every member, in the schema's order.
    pub const ALL: [GivenTextUploadField; 2] =
        [GivenTextUploadField::MadeAs, GivenTextUploadField::File];

    /// The name the member is sent under.
    pub const fn name(self) -> &'static str {
        match self {
            GivenTextUploadField::MadeAs => "madeAs",
            GivenTextUploadField::File => "file",
        }
    }

    /// Whether every upload sends it.
    pub const fn required(self) -> bool {
        match self {
            GivenTextUploadField::MadeAs => true,
            GivenTextUploadField::File => true,
        }
    }
}

/// The form a service account posts with a client secret, each member
/// by its name, in the schema's order.
pub fn client_secret_form<'a>(
    client_id: &'a str,
    client_secret: &'a str,
) -> [(&'static str, &'a str); 3] {
    [
        (
            "grant_type",
            crate::types::ClientSecretFormGrantType::ClientCredentials.as_str(),
        ),
        ("client_id", client_id),
        ("client_secret", client_secret),
    ]
}

/// The media type a text a model is given is sent as, by which text it
/// is: what the knowledge base keeps it as.
pub const fn given_text_format(made_as: crate::types::GivenTextKind) -> &'static str {
    match made_as {
        crate::types::GivenTextKind::Instructions => "text/plain",
        crate::types::GivenTextKind::ToolDefinitions => "application/json",
    }
}
