// Generated from protocol/specs/src/client/surface.json; do not edit.
// Regenerate: make generate (codegen/lib/surface/rust.ml)
use crate::bus::Typed;
use crate::cached::Cached;
use crate::channels::JobAnnounce;
use crate::claims::Claims;
use crate::claims::Worker;
use crate::errors::XynologError;
use crate::event_bus::BusFrames;
use crate::namespaces::Delegation;
use crate::running::Running;
use crate::transport::Upload;
use crate::types::AddRepresentationResponse;
use crate::types::Agent;
use crate::types::AnchorRect;
use crate::types::AnchoredTextAnswer;
use crate::types::AnchoredTextJobParams;
use crate::types::Annotation;
use crate::types::AnnotationId;
use crate::types::AnnotationSelector;
use crate::types::AttributedEvent;
use crate::types::BindBodyOperation;
use crate::types::BindInitiateCommand;
use crate::types::BrowseConversationsRequest;
use crate::types::BrowseDirectoryRequestSort;
use crate::types::BrowseDirectoryResultResponse;
use crate::types::BrowseResourcesRequest;
use crate::types::CallId;
use crate::types::ClaimOptions;
use crate::types::CloneResourceWithTokenResponse;
use crate::types::Conversation;
use crate::types::ConversationId;
use crate::types::ConversationRunDetail;
use crate::types::CreateFromTokenOptions;
use crate::types::CreateResourceResponse;
use crate::types::EnginesWithLimits;
use crate::types::GatherAnnotationComplete;
use crate::types::GatherAnnotationOptions;
use crate::types::GatherResourceOptions;
use crate::types::GatheredContext;
use crate::types::GenerationJobParams;
use crate::types::GetAnnotationHistoryResponse;
use crate::types::GetReferencedByResponse;
use crate::types::GetResourceResponse;
use crate::types::HealthResponse;
use crate::types::Instrument;
use crate::types::Job;
use crate::types::JobDescription;
use crate::types::JobId;
use crate::types::JobListRequest;
use crate::types::JobListResponse;
use crate::types::JobReached;
use crate::types::JobReply;
use crate::types::JobResult;
use crate::types::JobRunning;
use crate::types::JobTakeReply;
use crate::types::JobWorkersOfAccount;
use crate::types::KbDescription;
use crate::types::ListConversationsResponse;
use crate::types::ListResourcesResponse;
use crate::types::MarkAnnotationRequest;
use crate::types::MarkCreateOkResponse;
use crate::types::MarkJobParams;
use crate::types::MarkSubmitEvent;
use crate::types::MatchResourcesResponse;
use crate::types::MatchSearchOptions;
use crate::types::MatchSearchRequest;
use crate::types::MatchSearchResult;
use crate::types::MediaUrl;
use crate::types::Motivation;
use crate::types::ProtectedResourceMetadata;
use crate::types::PutAnchoredTextRequest;
use crate::types::PutBinaryRequest;
use crate::types::PutGivenTextRequest;
use crate::types::PutMessageRequest;
use crate::types::PutRepresentationRequest;
use crate::types::ReferencedByFilters;
use crate::types::ResourceDescriptor;
use crate::types::ResourceErrorEvent;
use crate::types::ResourceId;
use crate::types::ResourceRepresentation;
use crate::types::ResourceRepresentationStream;
use crate::types::ResourceSearchFilters;
use crate::types::RunEnd;
use crate::types::RunId;
use crate::types::StatusResponse;
use crate::types::TagSchema;
use crate::types::ToolCall;
use crate::types::ToolCallOutcome;
use crate::types::TurnId;
use crate::types::UserId;
use crate::types::UserResponse;

/// The knowledge base's vocabulary: what kinds of things exist.
pub trait FrameNamespace {
    fn add_entity_type(
        &self,
        r#type: &str,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<bool, XynologError>> + Send;
    fn add_entity_types(
        &self,
        types: Vec<String>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<Vec<String>, XynologError>> + Send;
    fn add_tag_schema(
        &self,
        schema: TagSchema,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<bool, XynologError>> + Send;
}

/// Reads: live queries, one-shot reads, and this viewer's own signals.
pub trait BrowseNamespace {
    fn resource(&self, resource_id: &ResourceId) -> Cached<ResourceDescriptor>;
    fn resources(&self, filters: Option<BrowseResourcesRequest>) -> Cached<ListResourcesResponse>;
    fn annotations(&self, resource_id: &ResourceId) -> Cached<Vec<Annotation>>;
    fn annotation(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
    ) -> Cached<Annotation>;
    fn conversations(
        &self,
        filters: Option<BrowseConversationsRequest>,
    ) -> Cached<ListConversationsResponse>;
    fn conversation(&self, conversation_id: &ConversationId) -> Cached<Conversation>;
    fn conversation_run(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
    ) -> Cached<ConversationRunDetail>;
    fn entity_types(&self) -> Cached<Vec<String>>;
    fn tag_schemas(&self) -> Cached<Vec<TagSchema>>;
    fn engines(&self) -> Cached<EnginesWithLimits>;
    fn profiles(
        &self,
        dids: Option<Vec<UserId>>,
    ) -> impl Future<Output = Result<Vec<Agent>, XynologError>> + Send;
    fn events(&self, resource_id: &ResourceId) -> Cached<Vec<AttributedEvent>>;
    fn resource_content(
        &self,
        resource_id: &ResourceId,
    ) -> impl Future<Output = Result<String, XynologError>> + Send;
    fn resource_graph(
        &self,
        resource_id: &ResourceId,
    ) -> impl Future<Output = Result<GetResourceResponse, XynologError>> + Send;
    fn resource_anchored_text(
        &self,
        resource_id: &ResourceId,
    ) -> impl Future<Output = Result<AnchoredTextAnswer, XynologError>> + Send;
    fn resource_representation(
        &self,
        resource_id: &ResourceId,
        checksum: Option<&str>,
    ) -> impl Future<Output = Result<ResourceRepresentation, XynologError>> + Send;
    fn resource_representation_stream(
        &self,
        resource_id: &ResourceId,
        checksum: Option<&str>,
    ) -> impl Future<Output = Result<ResourceRepresentationStream, XynologError>> + Send;
    fn resource_events(
        &self,
        resource_id: &ResourceId,
    ) -> impl Future<Output = Result<Vec<AttributedEvent>, XynologError>> + Send;
    fn annotation_history(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
    ) -> impl Future<Output = Result<GetAnnotationHistoryResponse, XynologError>> + Send;
    fn files(
        &self,
        dir_path: Option<&str>,
        sort: Option<BrowseDirectoryRequestSort>,
    ) -> impl Future<Output = Result<BrowseDirectoryResultResponse, XynologError>> + Send;
    fn kb(&self) -> impl Future<Output = Result<KbDescription, XynologError>> + Send;
    fn click(
        &self,
        annotation_id: &AnnotationId,
        anchor_rect: Option<AnchorRect>,
    ) -> Result<(), XynologError>;
    fn open_resource(&self, resource_id: &ResourceId) -> Result<(), XynologError>;
    fn resource_viewed(&self, resource_id: &ResourceId) -> Result<(), XynologError>;
}

/// Annotations: their creation and removal, a resource's own metadata, and the annotating of a resource delegated as a job.
pub trait MarkNamespace {
    fn annotation(
        &self,
        input: MarkAnnotationRequest,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<MarkCreateOkResponse, XynologError>> + Send;
    fn delete(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn archive(
        &self,
        resource_id: &ResourceId,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn unarchive(
        &self,
        resource_id: &ResourceId,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn update_entity_types(
        &self,
        resource_id: &ResourceId,
        current: Vec<String>,
        updated: Vec<String>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn name_conversation(
        &self,
        conversation_id: &ConversationId,
        name: &str,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn delegate(
        &self,
        resource_id: &ResourceId,
        params: MarkJobParams,
        asked_of: Option<&UserId>,
    ) -> Delegation;
    fn request(
        &self,
        source: &ResourceId,
        selector: AnnotationSelector,
        motivation: Motivation,
    ) -> Result<(), XynologError>;
    fn submit(&self, input: MarkSubmitEvent) -> Result<(), XynologError>;
    fn report_delete_error(&self, input: ResourceErrorEvent) -> Result<(), XynologError>;
}

/// Linking a reference to what it refers to.
pub trait BindNamespace {
    fn body(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
        operations: Vec<BindBodyOperation>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn initiate(&self, input: BindInitiateCommand) -> Result<(), XynologError>;
    fn report_body_error(&self, input: ResourceErrorEvent) -> Result<(), XynologError>;
}

/// Assembling the context a model is given, and what refers to a resource.
pub trait GatherNamespace {
    fn annotation(
        &self,
        resource_id: &ResourceId,
        annotation_id: &AnnotationId,
        options: Option<GatherAnnotationOptions>,
    ) -> Running<GatherAnnotationComplete, XynologError>;
    fn resource(
        &self,
        resource_id: &ResourceId,
        options: Option<GatherResourceOptions>,
    ) -> impl Future<Output = Result<GatheredContext, XynologError>> + Send;
    fn referenced_by(
        &self,
        resource_id: &ResourceId,
        filters: Option<ReferencedByFilters>,
    ) -> Cached<GetReferencedByResponse>;
}

/// Searching: for what a reference could refer to, and for resources by text.
pub trait MatchNamespace {
    fn search(
        &self,
        resource_id: &ResourceId,
        reference_id: &AnnotationId,
        context: GatheredContext,
        options: Option<MatchSearchOptions>,
    ) -> Running<MatchSearchResult, XynologError>;
    fn request_search(
        &self,
        input: MatchSearchRequest,
        correlation_id: &str,
    ) -> Result<(), XynologError>;
    fn resources(
        &self,
        search: &str,
        filters: Option<ResourceSearchFilters>,
    ) -> Cached<MatchResourcesResponse>;
}

/// Creating resources: by upload, by a generation delegated as a job, by cloning; and adding to a conversation, whose messages are resources.
pub trait YieldNamespace {
    fn resource(&self, data: PutBinaryRequest) -> Upload<CreateResourceResponse>;
    fn representation(
        &self,
        resource_id: &ResourceId,
        data: PutRepresentationRequest,
    ) -> Upload<AddRepresentationResponse>;
    fn anchored_text(
        &self,
        resource_id: &ResourceId,
        data: PutAnchoredTextRequest,
    ) -> Upload<AddRepresentationResponse>;
    fn message(
        &self,
        conversation_id: &ConversationId,
        turn_id: &TurnId,
        data: PutMessageRequest,
    ) -> Upload<CreateResourceResponse>;
    fn turn(
        &self,
        conversation_id: &ConversationId,
        turn_id: &TurnId,
        resource_id: &ResourceId,
        prior_turn_id: Option<&TurnId>,
        run_id: Option<&RunId>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn given_text(&self, data: PutGivenTextRequest) -> Upload<CreateResourceResponse>;
    fn delegate(&self, params: GenerationJobParams, asked_of: Option<&UserId>) -> Delegation;
    fn delegate_anchored_text(
        &self,
        resource_id: &ResourceId,
        params: AnchoredTextJobParams,
        asked_of: Option<&UserId>,
    ) -> Delegation;
    fn clone_token(
        &self,
        resource_id: &ResourceId,
    ) -> impl Future<Output = Result<CloneResourceWithTokenResponse, XynologError>> + Send;
    fn from_token(
        &self,
        token: &str,
    ) -> impl Future<Output = Result<ResourceDescriptor, XynologError>> + Send;
    fn create_from_token(
        &self,
        options: CreateFromTokenOptions,
    ) -> impl Future<Output = Result<CreateResourceResponse, XynologError>> + Send;
    fn clone(&self) -> Result<(), XynologError>;
}

/// Attention: driving the other participants' viewers, and this viewer's own signals.
pub trait BeckonNamespace {
    fn attention(
        &self,
        resource_id: &ResourceId,
        annotation_id: Option<&AnnotationId>,
    ) -> impl Future<Output = Result<Option<u64>, XynologError>> + Send;
    fn click(
        &self,
        annotation_id: &AnnotationId,
    ) -> impl Future<Output = Result<Option<u64>, XynologError>> + Send;
    fn open_resource(
        &self,
        resource_id: &ResourceId,
    ) -> impl Future<Output = Result<Option<u64>, XynologError>> + Send;
    fn sparkle_all(
        &self,
        annotation_id: &AnnotationId,
    ) -> impl Future<Output = Result<Option<u64>, XynologError>> + Send;
    fn hover(&self, annotation_id: Option<&AnnotationId>) -> Result<(), XynologError>;
    fn sparkle(&self, annotation_id: &AnnotationId) -> Result<(), XynologError>;
}

/// Jobs: asking for one, taking one and ending one's attempt at it, asking for one to be stopped, how each stands, by itself, in a list and as it is announced, who takes which, and, for a worker, the claiming of them.
pub trait JobNamespace {
    fn announce(&self) -> Typed<JobAnnounce, BusFrames>;
    fn status(&self, job_id: &JobId) -> impl Future<Output = Result<Job, XynologError>> + Send;
    fn list(
        &self,
        page: JobListRequest,
    ) -> impl Future<Output = Result<JobListResponse, XynologError>> + Send;
    fn create(
        &self,
        job: JobDescription,
        asked_of: Option<&UserId>,
    ) -> impl Future<Output = Result<Job, XynologError>> + Send;
    fn take(
        &self,
        job: Job,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<JobTakeReply, XynologError>> + Send;
    fn complete(
        &self,
        job: JobRunning,
        result: Option<JobResult>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<JobReply, XynologError>> + Send;
    fn release(
        &self,
        job: JobRunning,
        reached: Option<JobReached>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<JobReply, XynologError>> + Send;
    fn cancel(
        &self,
        job_id: &JobId,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<JobReply, XynologError>> + Send;
    fn workers(
        &self,
    ) -> impl Future<Output = Result<Vec<JobWorkersOfAccount>, XynologError>> + Send;
    fn claim(&self, worker: &Worker, options: Option<ClaimOptions>) -> Claims;
}

/// Running a model over a conversation: what is recorded of a run before the model is asked, of each tool it calls before that is run, and of a run that ends with no answer. A run that answers is ended by its turn (`yield.message`).
pub trait ConversationNamespace {
    #[allow(clippy::too_many_arguments)]
    fn start_run(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
        answers_turn_id: &TurnId,
        shown_from_turn_id: &TurnId,
        given_resource_ids: Vec<ResourceId>,
        calls_shown_from_turn_id: Option<&TurnId>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn call_tools(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
        calls: Vec<ToolCall>,
        said: Option<&str>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn return_tool(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
        call_id: &CallId,
        outcome: ToolCallOutcome,
        told: &str,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
    fn end_run(
        &self,
        conversation_id: &ConversationId,
        run_id: &RunId,
        outcome: RunEnd,
        reason: Option<&str>,
        instrument: Option<Vec<Instrument>>,
    ) -> impl Future<Output = Result<(), XynologError>> + Send;
}

/// The gateway's view of who is signed in. Present when the client was given a gateway.
pub trait AuthNamespace {
    fn me(&self) -> impl Future<Output = Result<UserResponse, XynologError>> + Send;
    fn media_url(
        &self,
        resource_id: &ResourceId,
        checksum: &str,
    ) -> impl Future<Output = Result<MediaUrl, XynologError>> + Send;
    fn protected_resource_metadata(
        &self,
    ) -> impl Future<Output = Result<ProtectedResourceMetadata, XynologError>> + Send;
}

/// What the knowledge base says about itself. Present when the client was given a gateway.
pub trait SystemNamespace {
    fn health_check(&self) -> impl Future<Output = Result<HealthResponse, XynologError>> + Send;
    fn status(&self) -> impl Future<Output = Result<StatusResponse, XynologError>> + Send;
}
