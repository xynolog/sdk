// Generated from protocol/specs/src/openapi.json and its paths; do not edit.
// Regenerate: make generate (codegen/lib/gateway_http/rust.ml)
/// A method the gateway's operations use.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Method {
    Get,
    Post,
}

/// An operation of the gateway: its method, its path (a `{name}` for each
/// parameter, which the caller fills), and the media types it sends and
/// answers with, if it has a body.
#[derive(Clone, Copy, Debug)]
pub struct Route {
    pub method: Method,
    pub path: &'static str,
    pub sends: Option<&'static str>,
    pub answers: Option<&'static str>,
}

/// `getHealth`.
pub const GET_HEALTH: Route = Route {
    method: Method::Get,
    path: "/api/health",
    sends: None,
    answers: Some("application/json"),
};

/// `getHealthAtRoot`.
pub const GET_HEALTH_AT_ROOT: Route = Route {
    method: Method::Get,
    path: "/",
    sends: None,
    answers: Some("application/json"),
};

/// `getOpenApiDocument`.
pub const GET_OPEN_API_DOCUMENT: Route = Route {
    method: Method::Get,
    path: "/api/openapi.json",
    sends: None,
    answers: Some("application/json"),
};

/// `getProtectedResourceMetadata`.
pub const GET_PROTECTED_RESOURCE_METADATA: Route = Route {
    method: Method::Get,
    path: "/.well-known/oauth-protected-resource",
    sends: None,
    answers: Some("application/json"),
};

/// `createMediaToken`.
pub const CREATE_MEDIA_TOKEN: Route = Route {
    method: Method::Post,
    path: "/api/tokens/media",
    sends: Some("application/json"),
    answers: Some("application/json"),
};

/// `getCurrentUser`.
pub const GET_CURRENT_USER: Route = Route {
    method: Method::Get,
    path: "/api/users/me",
    sends: None,
    answers: Some("application/json"),
};

/// `getStatus`.
pub const GET_STATUS: Route = Route {
    method: Method::Get,
    path: "/api/status",
    sends: None,
    answers: Some("application/json"),
};

/// `subscribeToBus`.
pub const SUBSCRIBE_TO_BUS: Route = Route {
    method: Method::Post,
    path: "/bus/subscribe",
    sends: Some("application/json"),
    answers: Some("text/event-stream"),
};

/// `emitOnBus`.
pub const EMIT_ON_BUS: Route = Route {
    method: Method::Post,
    path: "/bus/emit",
    sends: Some("application/json"),
    answers: Some("application/json"),
};

/// `uploadResource`.
pub const UPLOAD_RESOURCE: Route = Route {
    method: Method::Post,
    path: "/resources",
    sends: Some("multipart/form-data"),
    answers: Some("application/json"),
};

/// `getResourceRepresentation`.
pub const GET_RESOURCE_REPRESENTATION: Route = Route {
    method: Method::Get,
    path: "/resources/{id}",
    sends: None,
    answers: Some("*/*"),
};

/// `uploadRepresentation`.
pub const UPLOAD_REPRESENTATION: Route = Route {
    method: Method::Post,
    path: "/resources/{id}/representations",
    sends: Some("multipart/form-data"),
    answers: Some("application/json"),
};

/// `getResourceJsonLd`.
pub const GET_RESOURCE_JSON_LD: Route = Route {
    method: Method::Get,
    path: "/resources/{id}/jsonld",
    sends: None,
    answers: Some("application/ld+json"),
};

/// `getResourceAnnotations`.
pub const GET_RESOURCE_ANNOTATIONS: Route = Route {
    method: Method::Get,
    path: "/resources/{id}/annotations",
    sends: None,
    answers: Some("application/json"),
};

/// `getResourceAnchoredText`.
pub const GET_RESOURCE_ANCHORED_TEXT: Route = Route {
    method: Method::Get,
    path: "/resources/{id}/anchored-text",
    sends: None,
    answers: Some("application/json"),
};

/// `getResourceRepresentationWithMediaToken`.
pub const GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN: Route = Route {
    method: Method::Get,
    path: "/api/resources/{id}",
    sends: None,
    answers: Some("*/*"),
};

pub const REQUEST_HEADER_IDEMPOTENCY_KEY: &str = "Idempotency-Key";
pub const REQUEST_HEADER_IF_RANGE: &str = "If-Range";
pub const REQUEST_HEADER_RANGE: &str = "Range";
pub const REQUEST_HEADER_TRACEPARENT: &str = "traceparent";
pub const REQUEST_HEADER_TRACESTATE: &str = "tracestate";
pub const RESPONSE_HEADER_ACCEPT_RANGES: &str = "Accept-Ranges";
pub const RESPONSE_HEADER_CACHE_CONTROL: &str = "Cache-Control";
pub const RESPONSE_HEADER_CONTENT_LENGTH: &str = "Content-Length";
pub const RESPONSE_HEADER_CONTENT_RANGE: &str = "Content-Range";
pub const RESPONSE_HEADER_LINK: &str = "Link";
pub const RESPONSE_HEADER_RETRY_AFTER: &str = "Retry-After";
pub const RESPONSE_HEADER_WWW_AUTHENTICATE: &str = "WWW-Authenticate";
pub const QUERY_CHECKSUM: &str = "checksum";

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
    IsDraft,
    CloneToken,
    ArchiveOriginal,
}

impl ResourceUploadField {
    /// Every member, in the schema's order.
    pub const ALL: [ResourceUploadField; 17] = [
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
