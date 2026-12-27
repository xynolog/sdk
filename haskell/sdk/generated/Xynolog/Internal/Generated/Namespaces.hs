-- Generated from protocol/specs/src/client/surface.json; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
module Xynolog.Internal.Generated.Namespaces (FrameNamespaceAddEntityType, FrameNamespaceAddEntityTypes, FrameNamespaceAddTagSchema, BrowseNamespaceResource, BrowseNamespaceResources, BrowseNamespaceAnnotations, BrowseNamespaceAnnotation, BrowseNamespaceConversations, BrowseNamespaceConversation, BrowseNamespaceConversationRun, BrowseNamespaceEntityTypes, BrowseNamespaceTagSchemas, BrowseNamespaceEngines, BrowseNamespaceEvents, BrowseNamespaceResourceContent, BrowseNamespaceResourceGraph, BrowseNamespaceResourceAnchoredText, BrowseNamespaceResourceRepresentation, BrowseNamespaceResourceRepresentationStream, BrowseNamespaceResourceEvents, BrowseNamespaceAnnotationHistory, BrowseNamespaceFiles, BrowseNamespaceKb, BrowseNamespaceClick, BrowseNamespaceOpenResource, BrowseNamespaceResourceViewed, MarkNamespaceAnnotation, MarkNamespaceDelete, MarkNamespaceArchive, MarkNamespaceUnarchive, MarkNamespaceUpdateEntityTypes, MarkNamespaceNameConversation, MarkNamespaceDelegate, MarkNamespaceRequest, MarkNamespaceSubmit, MarkNamespaceReportDeleteError, BindNamespaceBody, BindNamespaceInitiate, BindNamespaceReportBodyError, GatherNamespaceAnnotation, GatherNamespaceResource, GatherNamespaceReferencedBy, MatchNamespaceSearch, MatchNamespaceRequestSearch, MatchNamespaceResources, YieldNamespaceResource, YieldNamespaceRepresentation, YieldNamespaceAnchoredText, YieldNamespaceMessage, YieldNamespaceTurn, YieldNamespaceGivenText, YieldNamespaceDelegate, YieldNamespaceDelegateAnchoredText, YieldNamespaceCloneToken, YieldNamespaceFromToken, YieldNamespaceCreateFromToken, YieldNamespaceClone, BeckonNamespaceAttention, BeckonNamespaceClick, BeckonNamespaceOpenResource, BeckonNamespaceSparkleAll, BeckonNamespaceHover, BeckonNamespaceSparkle, JobNamespaceQueued, JobNamespaceProgress, JobNamespaceComplete, JobNamespaceFail, JobNamespaceConclude, JobNamespaceAnnounce, JobNamespaceStatus, JobNamespaceList, JobNamespaceCancel, JobNamespaceClaim, ConversationNamespaceStartRun, ConversationNamespaceCallTools, ConversationNamespaceReturnTool, ConversationNamespaceEndRun, AuthNamespaceMe, AuthNamespaceMediaUrl, AuthNamespaceProtectedResourceMetadata, SystemNamespaceHealthCheck, SystemNamespaceStatus) where

import Control.Concurrent.STM (STM)
import Data.Text (Text)
import Streaming (Of, Stream)
import Xynolog.Internal.Bus (Heard)
import Xynolog.Internal.Cache (Query)
import Xynolog.Internal.Running (Running)
import Xynolog.Types (AddRepresentationResponse, AnchorRect, AnchoredTextAnswer, AnchoredTextJobParams, Annotation, AnnotationId, AnnotationSelector, AttributedEvent, BindBodyOperation, BindInitiateCommand, BrowseConversationsRequest, BrowseDirectoryRequestSort, BrowseDirectoryResultResponse, BrowseResourcesRequest, CallId, ClaimOptions, CloneResourceWithTokenResponse, Conversation, ConversationId, ConversationRunDetail, CreateAnnotationRequest, CreateFromTokenOptions, CreateResourceResponse, EnginesWithLimits, GatherAnnotationComplete, GatherAnnotationOptions, GatherResourceOptions, GatheredContext, GenerationJobParams, GetAnnotationHistoryResponse, GetReferencedByResponse, GetResourceResponse, HealthResponse, Instrument, Job, JobAnnouncement, JobCompleteCommand, JobConclusion, JobEvent, JobFailCommand, JobId, JobListRequest, JobListResponse, JobQueuedEvent, JobReportProgressCommand, KbDescription, ListConversationsResponse, ListResourcesResponse, MarkCreateOkResponse, MarkJobCompleteCommand, MarkJobParams, MarkSubmitEvent, MatchResourcesResponse, MatchSearchOptions, MatchSearchRequest, MatchSearchResult, MediaUrl, Motivation, ProtectedResourceMetadata, PutAnchoredTextRequest, PutBinaryRequest, PutGivenTextRequest, PutMessageRequest, PutRepresentationRequest, ReferencedByFilters, ResourceDescriptor, ResourceErrorEvent, ResourceId, ResourceRepresentation, ResourceRepresentationStream, ResourceSearchFilters, RunEnd, RunId, StatusResponse, TagSchema, ToolCall, ToolCallOutcome, TurnId, UploadProgress, UserResponse, YieldJobCompleteCommand)
import Xynolog.Worker (Claims)

type FrameNamespaceAddEntityType = Text -> Maybe [Instrument] -> IO Bool

type FrameNamespaceAddEntityTypes = [Text] -> Maybe [Instrument] -> IO [Text]

type FrameNamespaceAddTagSchema = TagSchema -> Maybe [Instrument] -> IO Bool

type BrowseNamespaceResource = ResourceId -> Query ResourceDescriptor

type BrowseNamespaceResources = Maybe BrowseResourcesRequest -> Query ListResourcesResponse

type BrowseNamespaceAnnotations = ResourceId -> Query [Annotation]

type BrowseNamespaceAnnotation = ResourceId -> AnnotationId -> Query Annotation

type BrowseNamespaceConversations = Maybe BrowseConversationsRequest -> Query ListConversationsResponse

type BrowseNamespaceConversation = ConversationId -> Query Conversation

type BrowseNamespaceConversationRun = ConversationId -> RunId -> Query ConversationRunDetail

type BrowseNamespaceEntityTypes = Query [Text]

type BrowseNamespaceTagSchemas = Query [TagSchema]

type BrowseNamespaceEngines = Query EnginesWithLimits

type BrowseNamespaceEvents = ResourceId -> Query [AttributedEvent]

type BrowseNamespaceResourceContent = ResourceId -> IO Text

type BrowseNamespaceResourceGraph = ResourceId -> IO GetResourceResponse

type BrowseNamespaceResourceAnchoredText = ResourceId -> IO AnchoredTextAnswer

type BrowseNamespaceResourceRepresentation = ResourceId -> Maybe Text -> IO ResourceRepresentation

type BrowseNamespaceResourceRepresentationStream result = ResourceId -> Maybe Text -> (ResourceRepresentationStream -> IO result) -> IO result

type BrowseNamespaceResourceEvents = ResourceId -> IO [AttributedEvent]

type BrowseNamespaceAnnotationHistory = ResourceId -> AnnotationId -> IO GetAnnotationHistoryResponse

type BrowseNamespaceFiles = Maybe Text -> Maybe BrowseDirectoryRequestSort -> IO BrowseDirectoryResultResponse

type BrowseNamespaceKb = IO KbDescription

type BrowseNamespaceClick = AnnotationId -> Maybe AnchorRect -> STM ()

type BrowseNamespaceOpenResource = ResourceId -> STM ()

type BrowseNamespaceResourceViewed = ResourceId -> STM ()

type MarkNamespaceAnnotation = CreateAnnotationRequest -> Maybe [Instrument] -> IO MarkCreateOkResponse

type MarkNamespaceDelete = ResourceId -> AnnotationId -> Maybe [Instrument] -> IO ()

type MarkNamespaceArchive = ResourceId -> Maybe [Instrument] -> IO ()

type MarkNamespaceUnarchive = ResourceId -> Maybe [Instrument] -> IO ()

type MarkNamespaceUpdateEntityTypes = ResourceId -> [Text] -> [Text] -> Maybe [Instrument] -> IO ()

type MarkNamespaceNameConversation = ConversationId -> Text -> Maybe [Instrument] -> IO ()

type MarkNamespaceDelegate = ResourceId -> MarkJobParams -> IO (Running (JobEvent MarkJobCompleteCommand) MarkJobCompleteCommand)

type MarkNamespaceRequest = ResourceId -> AnnotationSelector -> Motivation -> STM ()

type MarkNamespaceSubmit = MarkSubmitEvent -> STM ()

type MarkNamespaceReportDeleteError = ResourceErrorEvent -> STM ()

type BindNamespaceBody = ResourceId -> AnnotationId -> [BindBodyOperation] -> Maybe [Instrument] -> IO ()

type BindNamespaceInitiate = BindInitiateCommand -> STM ()

type BindNamespaceReportBodyError = ResourceErrorEvent -> STM ()

type GatherNamespaceAnnotation = ResourceId -> AnnotationId -> Maybe GatherAnnotationOptions -> IO (Running GatherAnnotationComplete GatherAnnotationComplete)

type GatherNamespaceResource = ResourceId -> Maybe GatherResourceOptions -> IO GatheredContext

type GatherNamespaceReferencedBy = ResourceId -> Maybe ReferencedByFilters -> Query GetReferencedByResponse

type MatchNamespaceSearch = ResourceId -> AnnotationId -> GatheredContext -> Maybe MatchSearchOptions -> IO (Running MatchSearchResult MatchSearchResult)

type MatchNamespaceRequestSearch = MatchSearchRequest -> Text -> STM ()

type MatchNamespaceResources = Text -> Maybe ResourceSearchFilters -> Query MatchResourcesResponse

type YieldNamespaceResource = PutBinaryRequest -> IO (Running UploadProgress CreateResourceResponse)

type YieldNamespaceRepresentation = ResourceId -> PutRepresentationRequest -> IO (Running UploadProgress AddRepresentationResponse)

type YieldNamespaceAnchoredText = ResourceId -> PutAnchoredTextRequest -> IO (Running UploadProgress AddRepresentationResponse)

type YieldNamespaceMessage = ConversationId -> TurnId -> PutMessageRequest -> IO (Running UploadProgress CreateResourceResponse)

type YieldNamespaceTurn = ConversationId -> TurnId -> ResourceId -> Maybe TurnId -> Maybe RunId -> Maybe [Instrument] -> IO ()

type YieldNamespaceGivenText = PutGivenTextRequest -> IO (Running UploadProgress CreateResourceResponse)

type YieldNamespaceDelegate = GenerationJobParams -> Maybe Integer -> IO (Running (JobEvent YieldJobCompleteCommand) YieldJobCompleteCommand)

type YieldNamespaceDelegateAnchoredText = ResourceId -> AnchoredTextJobParams -> IO (Running (JobEvent YieldJobCompleteCommand) YieldJobCompleteCommand)

type YieldNamespaceCloneToken = ResourceId -> IO CloneResourceWithTokenResponse

type YieldNamespaceFromToken = Text -> IO ResourceDescriptor

type YieldNamespaceCreateFromToken = CreateFromTokenOptions -> IO CreateResourceResponse

type YieldNamespaceClone = STM ()

type BeckonNamespaceAttention = ResourceId -> Maybe AnnotationId -> IO (Maybe Integer)

type BeckonNamespaceClick = AnnotationId -> IO (Maybe Integer)

type BeckonNamespaceOpenResource = ResourceId -> IO (Maybe Integer)

type BeckonNamespaceSparkleAll = AnnotationId -> IO (Maybe Integer)

type BeckonNamespaceHover = Maybe AnnotationId -> STM ()

type BeckonNamespaceSparkle = AnnotationId -> STM ()

type JobNamespaceQueued result = (Stream (Of (Heard JobQueuedEvent)) IO () -> IO result) -> IO result

type JobNamespaceProgress result = (Stream (Of (Heard JobReportProgressCommand)) IO () -> IO result) -> IO result

type JobNamespaceComplete result = (Stream (Of (Heard JobCompleteCommand)) IO () -> IO result) -> IO result

type JobNamespaceFail result = (Stream (Of (Heard JobFailCommand)) IO () -> IO result) -> IO result

type JobNamespaceConclude result = (Stream (Of (Heard JobConclusion)) IO () -> IO result) -> IO result

type JobNamespaceAnnounce result = (Stream (Of (Heard JobAnnouncement)) IO () -> IO result) -> IO result

type JobNamespaceStatus = JobId -> IO Job

type JobNamespaceList = JobListRequest -> IO JobListResponse

type JobNamespaceCancel = JobId -> IO Bool

type JobNamespaceClaim = ClaimOptions -> IO Claims

type ConversationNamespaceStartRun = ConversationId -> RunId -> TurnId -> TurnId -> [ResourceId] -> Maybe TurnId -> Maybe [Instrument] -> IO ()

type ConversationNamespaceCallTools = ConversationId -> RunId -> [ToolCall] -> Maybe Text -> Maybe [Instrument] -> IO ()

type ConversationNamespaceReturnTool = ConversationId -> RunId -> CallId -> ToolCallOutcome -> Text -> Maybe [Instrument] -> IO ()

type ConversationNamespaceEndRun = ConversationId -> RunId -> RunEnd -> Maybe Text -> Maybe [Instrument] -> IO ()

type AuthNamespaceMe = IO UserResponse

type AuthNamespaceMediaUrl = ResourceId -> Text -> IO MediaUrl

type AuthNamespaceProtectedResourceMetadata = IO ProtectedResourceMetadata

type SystemNamespaceHealthCheck = IO HealthResponse

type SystemNamespaceStatus = IO StatusResponse
