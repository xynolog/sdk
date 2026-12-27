{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RankNTypes #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Xynolog.Internal.Browse
  ( BrowseNamespace,
    newBrowse,
    controls,
    persistencePending,
    fetching,
    keepIn,
    dispose,
    resource,
    resources,
    annotations,
    annotation,
    conversations,
    conversation,
    conversationRun,
    entityTypes,
    tagSchemas,
    engines,
    events,
    resourceContent,
    resourceGraph,
    resourceAnchoredText,
    resourceRepresentation,
    resourceRepresentationStream,
    resourceEvents,
    annotationHistory,
    files,
    kb,
    profiles,
    click,
    openResource,
    resourceViewed,
    writtenInto,
  )
where

import Control.Concurrent.Async (mapConcurrently_)
import Control.Concurrent.STM
import Control.Exception (SomeAsyncException, SomeException, catch, fromException, throwIO, try)
import Control.Monad (forever, void)
import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.List (find)
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Xynolog.Annotations qualified as Annotations
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.Internal.Cache qualified as Cache
import Xynolog.Internal.CacheDocument (Whole (..))
import Xynolog.Internal.Coupled qualified as Coupled
import Xynolog.Internal.Digest (sha256Hex)
import Xynolog.Internal.Generated.CachePersistence qualified as Persisted
import Xynolog.Internal.Generated.CacheRefresh qualified as Fact
import Xynolog.Internal.Generated.Namespaces
import Xynolog.Internal.Generated.OptionDefaults qualified as Option
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.Local qualified as Local
import Xynolog.Internal.Persistence qualified as Persistence
import Xynolog.Internal.Queries (cacheOptions)
import Xynolog.Internal.Refresh qualified as Refresh
import Xynolog.Internal.Transport qualified as LocalBus
import Xynolog.Resources qualified as Resources
import Xynolog.Transport qualified as Transport
import Xynolog.Types

data AnnotationKey = AnnotationKey ResourceId AnnotationId

instance ToJSON AnnotationKey where toJSON (AnnotationKey _ identity) = toJSON identity

data RunKey = RunKey ConversationId RunId

instance ToJSON RunKey where toJSON (RunKey within identity) = toJSON (within, identity)

data BrowseNamespace = BrowseNamespace
  { signalLifetime :: Lifetime.Lifetime,
    -- | The resources viewed, each yet to be reported on the wire.
    viewed :: TQueue ResourceId,
    wire :: Bus.Bus,
    local :: LocalBus.EventBus,
    content :: Content.ContentTransport,
    resourceCache :: Cache.Cache ResourceId Fact.ResourceValue,
    resourcesCache :: Cache.Cache BrowseResourcesRequest Fact.ResourcesValue,
    annotationsCache :: Cache.Cache ResourceId Fact.AnnotationsValue,
    annotationCache :: Cache.Cache AnnotationKey Fact.AnnotationValue,
    conversationsCache :: Cache.Cache BrowseConversationsRequest Fact.ConversationsValue,
    conversationCache :: Cache.Cache ConversationId Fact.ConversationValue,
    conversationRunCache :: Cache.Cache RunKey Fact.ConversationRunValue,
    entityTypesCache :: Cache.Cache Whole Fact.EntityTypesValue,
    tagSchemasCache :: Cache.Cache Whole Fact.TagSchemasValue,
    enginesCache :: Cache.Cache () Fact.EnginesValue,
    limitsCache :: Cache.Cache Text [EngineLimits],
    eventsCache :: Cache.Cache ResourceId Fact.EventsValue
  }

newBrowse :: Bus.Bus -> LocalBus.EventBus -> Transport.Transport -> Content.ContentTransport -> Bus.BusOptions -> IO BrowseNamespace
newBrowse bus signals carrier contents clock = do
  let ask operation input = Bus.request bus operation input Nothing
      unscoped = cacheOptions clock (const (pure (pure ())))
      scoped = cacheOptions clock (Transport.subscribeToResource carrier)
  descriptors <-
    Cache.newCache
      (\identity -> browseResourceResultResponseResource . browseResourceResultResponse <$> ask BrowseResourceRequestedOperation (BrowseResourceRequest identity))
      scoped
  pages <- Cache.newCache (fmap browseResourcesResultResponse . ask BrowseResourcesRequestedOperation) unscoped
  lists <- Cache.newCache (Content.getAnnotations contents) scoped
  details <-
    Cache.newCache
      (\(AnnotationKey identity mark) -> getAnnotationResponseAnnotation . browseAnnotationResultResponse <$> ask BrowseAnnotationRequestedOperation (BrowseAnnotationRequest {browseAnnotationRequestAnnotationId = mark, browseAnnotationRequestResourceId = identity}))
      (cacheOptions clock (\(AnnotationKey identity _) -> Transport.subscribeToResource carrier identity))
  talks <- Cache.newCache (fmap browseConversationsResultResponse . ask BrowseConversationsRequestedOperation) unscoped
  talk <- Cache.newCache (Content.getConversation contents) unscoped
  runs <- Cache.newCache (\(RunKey within identity) -> Content.getConversationRun contents within identity) unscoped
  vocabulary <- Cache.newCache (\_ -> getEntityTypesResponseEntityTypes . browseEntityTypesResultResponse <$> ask BrowseEntityTypesRequestedOperation (BrowseEntityTypesRequest mempty)) unscoped
  schemas <- Cache.newCache (\_ -> getTagSchemasResponseTagSchemas . browseTagSchemasResultResponse <$> ask BrowseTagSchemasRequestedOperation (BrowseTagSchemasRequest mempty)) unscoped
  models <- Cache.newCache (\() -> browseEnginesResultResponseEngines . browseEnginesResultResponse <$> ask BrowseEnginesRequestedOperation (BrowseEnginesRequest mempty)) unscoped
  limits <-
    Cache.newCache
      ( \name -> do
          case find (\operation -> let (request, _, _) = operationChannels operation in channelName request == name) limitsOperations of
            Nothing -> ioError (userError "unknown derived inference-limits operation")
            Just operation ->
              (inferenceLimitsResultResponseLimits . inferenceLimitsResultResponse <$> ask operation (InferenceLimitsRequest mempty))
                `catch` ( \(problem :: SomeException) -> case fromException problem :: Maybe SomeAsyncException of
                            Just _ -> throwIO problem
                            Nothing -> pure []
                        )
      )
      unscoped
  history <-
    Cache.newCache
      (\identity -> getEventsResponseEvents . browseEventsResultResponse <$> ask BrowseEventsRequestedOperation (BrowseEventsRequest {browseEventsRequestLimit = Nothing, browseEventsRequestResourceId = identity, browseEventsRequestType = Nothing, browseEventsRequestUserId = Nothing}))
      scoped
  life <- Lifetime.newLifetime "browse is disposed"
  views <- newTQueueIO
  void (Lifetime.start life (forever (atomically (readTQueue views) >>= reportViewed bus carrier)))
  pure (BrowseNamespace life views bus signals contents descriptors pages lists details talks talk runs vocabulary schemas models limits history)

resource :: BrowseNamespace -> BrowseNamespaceResource
resource namespace = Cache.query (resourceCache namespace)

resources :: BrowseNamespace -> BrowseNamespaceResources
resources namespace options = Cache.query (resourcesCache namespace) chosen
  where
    chosen = fromMaybe (BrowseResourcesRequest {browseResourcesRequestArchived = Nothing, browseResourcesRequestEntityType = Nothing, browseResourcesRequestLimit = Nothing, browseResourcesRequestMadeForConversation = Nothing, browseResourcesRequestOffset = Nothing}) options

annotations :: BrowseNamespace -> BrowseNamespaceAnnotations
annotations namespace identity = getAnnotationsResponseAnnotations <$> Cache.query (annotationsCache namespace) identity

annotation :: BrowseNamespace -> BrowseNamespaceAnnotation
annotation namespace identity mark = Cache.query (annotationCache namespace) (AnnotationKey identity mark)

conversations :: BrowseNamespace -> BrowseNamespaceConversations
conversations namespace options = Cache.query (conversationsCache namespace) chosen
  where
    chosen = fromMaybe (BrowseConversationsRequest {browseConversationsRequestConversationIds = Nothing, browseConversationsRequestLimit = Nothing, browseConversationsRequestOffset = Nothing}) options

-- | A conversation: its turns, each naming the one it comes after, and the
-- runs of models over it. It is read as content is, and not over the bus.
conversation :: BrowseNamespace -> BrowseNamespaceConversation
conversation namespace = Cache.query (conversationCache namespace)

-- | One run over a conversation: what the model was given and shown, each tool
-- it called, what came of the call, and how the run ended. It is read as
-- content is, and not over the bus.
conversationRun :: BrowseNamespace -> BrowseNamespaceConversationRun
conversationRun namespace within identity = Cache.query (conversationRunCache namespace) (RunKey within identity)

entityTypes :: BrowseNamespace -> BrowseNamespaceEntityTypes
entityTypes namespace = Cache.query (entityTypesCache namespace) Whole

tagSchemas :: BrowseNamespace -> BrowseNamespaceTagSchemas
tagSchemas namespace = Cache.query (tagSchemasCache namespace) Whole

engines :: BrowseNamespace -> BrowseNamespaceEngines
engines namespace =
  EnginesWithLimits <$> case reports of
    [] -> error "the derived inference-limits operation set is empty"
    first : rest ->
      Cache.liftQuery2
        combine
        joinLimits
        (Cache.query (enginesCache namespace) ())
        (foldl (Cache.liftQuery2 combineReports (++)) first rest)
  where
    reports = [Cache.query (limitsCache namespace) (channelName request) | operation <- limitsOperations, let (request, _, _) = operationChannels operation]
    combine state limits = case state of
      CacheStatePending -> CacheStatePending
      CacheStateFailed problem -> CacheStateFailed problem
      CacheStateReady entries -> CacheStateReady (joinLimits entries (fromMaybe [] (Cache.readyValue limits)))
    combineReports left right = CacheStateReady (fromMaybe [] (Cache.readyValue left) ++ fromMaybe [] (Cache.readyValue right))
    joinLimits entries limits =
      [ EngineWithLimits
          (engineEntryEngine entry)
          (engineLimitsLimits <$> find (\report -> engineLimitsEngine report == engineEntryEngine entry) limits)
      | entry <- entries
      ]

events :: BrowseNamespace -> BrowseNamespaceEvents
events namespace = Cache.query (eventsCache namespace)

resourceContent :: BrowseNamespace -> BrowseNamespaceResourceContent
resourceContent namespace identity = do
  binary <- Content.getBinary (content namespace) identity Nothing
  Resources.decodeRepresentation (binaryValue (resourceRepresentationData binary)) (resourceRepresentationContentType binary)

resourceGraph :: BrowseNamespace -> BrowseNamespaceResourceGraph
resourceGraph namespace identity = Content.getResourceGraph (content namespace) identity

-- | The resource's anchored text, as its description names it now. It is one
-- of the resource's files, and may be written over between the description and
-- the read: a file that is gone, or holds other bytes, is read once more as a
-- new description names it. It answers at once: nothing is waited for.
resourceAnchoredText :: BrowseNamespace -> BrowseNamespaceResourceAnchoredText
resourceAnchoredText namespace identity = readTaken >>= either (const (readTaken >>= either throwIO pure)) pure
  where
    readTaken = do
      described <- browseResourceResultResponseResource . browseResourceResultResponse <$> Bus.request (wire namespace) BrowseResourceRequestedOperation (BrowseResourceRequest identity) Nothing
      case Resources.anchoredTextChecksum described of
        Left absent -> pure (Right (AnchoredTextAnswerAnchoredTextAbsent absent))
        Right checksum ->
          try (Content.getBinary (content namespace) identity (Just checksum)) >>= \found -> case found of
            Left gone
              | transportErrorCode gone == Code.TransportNotFound -> pure (Left gone)
              | otherwise -> throwIO gone
            Right file
              | sha256Hex bytes == checksum -> either throwIO (pure . Right . answered) (Resources.unpackAnchoredText bytes)
              | otherwise -> pure (Left (TransportError Code.TransportError ("The file read as " <> resourceIdValue identity <> "'s anchored text is not the one of checksum " <> checksum) Nothing Nothing))
              where
                bytes = binaryValue (resourceRepresentationData file)
    answered outcome = case outcome of
      ExtractionOutcomeExtractedText extracted -> AnchoredTextAnswerExtractedText extracted
      ExtractionOutcomeExtractionDeclined declined -> AnchoredTextAnswerExtractionDeclined declined

resourceRepresentation :: BrowseNamespace -> BrowseNamespaceResourceRepresentation
resourceRepresentation namespace = Content.getBinary (content namespace)

resourceRepresentationStream :: BrowseNamespace -> BrowseNamespaceResourceRepresentationStream result
resourceRepresentationStream namespace = Content.getBinaryStream (content namespace)

resourceEvents :: BrowseNamespace -> BrowseNamespaceResourceEvents
resourceEvents namespace identity =
  getEventsResponseEvents . browseEventsResultResponse
    <$> Bus.request (wire namespace) BrowseEventsRequestedOperation (BrowseEventsRequest {browseEventsRequestLimit = Nothing, browseEventsRequestResourceId = identity, browseEventsRequestType = Nothing, browseEventsRequestUserId = Nothing}) Nothing

annotationHistory :: BrowseNamespace -> BrowseNamespaceAnnotationHistory
annotationHistory namespace identity mark =
  browseAnnotationHistoryResultResponse
    <$> Bus.request (wire namespace) BrowseAnnotationHistoryRequestedOperation (BrowseAnnotationHistoryRequest {browseAnnotationHistoryRequestAnnotationId = mark, browseAnnotationHistoryRequestResourceId = identity}) Nothing

files :: BrowseNamespace -> BrowseNamespaceFiles
files namespace path sort =
  browseDirectoryResultResponse
    <$> Bus.request
      (wire namespace)
      BrowseDirectoryRequestedOperation
      (BrowseDirectoryRequest (fromMaybe Option.browseFilesDirPath path) (Just (fromMaybe Option.browseFilesSort sort)))
      Nothing

kb :: BrowseNamespace -> BrowseNamespaceKb
kb namespace = browseKbResultResponse <$> Bus.request (wire namespace) BrowseKbRequestedOperation (BrowseKbRequest mempty) Nothing

-- | The people and the programs the knowledge base knows, or those of them
-- that are named.
profiles :: BrowseNamespace -> BrowseNamespaceProfiles
profiles namespace dids =
  browseProfilesResultResponseProfiles . browseProfilesResultResponse
    <$> Bus.request (wire namespace) BrowseProfilesRequestedOperation (BrowseProfilesRequest dids) Nothing

-- | Open an annotation for this viewer, and where it is on this viewer's
-- screen when that is known.
click :: BrowseNamespace -> BrowseNamespaceClick
click namespace identity anchorRect = Local.signal (local namespace) BrowseClick (BrowseClickEvent {browseClickEventAnchorRect = anchorRect, browseClickEventAnnotationId = identity}) NoScope

openResource :: BrowseNamespace -> BrowseNamespaceOpenResource
openResource namespace identity = Local.signal (local namespace) BrowseResourceOpen (BrowseResourceOpenEvent identity) NoScope

-- | Report that this viewer opened a resource: on the wire, in the order
-- viewed, once the transaction commits.
resourceViewed :: BrowseNamespace -> BrowseNamespaceResourceViewed
resourceViewed namespace identity = do
  Lifetime.ensureOpen (signalLifetime namespace)
  writeTQueue (viewed namespace) identity

reportViewed :: Bus.Bus -> Transport.Transport -> ResourceId -> IO ()
reportViewed bus carrier identity =
  void (Bus.emit bus BrowseResourceViewed (BrowseResourceViewedEvent identity) NoScope Nothing)
    `catch` ( \(problem :: SomeException) -> case fromException problem :: Maybe SomeAsyncException of
                Just _ -> throwIO problem
                Nothing ->
                  LocalBus.reportFailure
                    carrier
                    ( fromMaybe
                        (TransportError Code.TransportError "resource-viewed report failed" Nothing Nothing)
                        (fromException problem)
                    )
            )

-- | The persisted queries keep their values in @persistence@ from now on,
-- each beginning with what it kept, and every save writes the places noted.
keepIn :: BrowseNamespace -> Persistence.CachePersistence -> Coupled.Coupled -> IO ()
keepIn namespace persistence coupled = do
  let kept query decodeKey cache = Persistence.persister persistence coupled query decodeKey >>= Cache.attach cache
  kept Persisted.Resource (\key _ -> parseJSON key) (resourceCache namespace)
  kept Persisted.Annotations (\key _ -> parseJSON key) (annotationsCache namespace)
  kept Persisted.Annotation (\key value -> AnnotationKey (Annotations.targetSource (annotationTarget value)) <$> parseJSON key) (annotationCache namespace)
  kept Persisted.EntityTypes (\key _ -> parseJSON key) (entityTypesCache namespace)
  kept Persisted.TagSchemas (\key _ -> parseJSON key) (tagSchemasCache namespace)

persistencePending :: BrowseNamespace -> STM Bool
persistencePending = anyKept Cache.persistencePending

fetching :: BrowseNamespace -> STM Bool
fetching = anyKept Cache.fetching

anyKept :: (forall key value. Cache.Cache key value -> STM Bool) -> BrowseNamespace -> STM Bool
anyKept probe namespace =
  or
    <$> sequence
      [ probe (resourceCache namespace),
        probe (annotationsCache namespace),
        probe (annotationCache namespace),
        probe (entityTypesCache namespace),
        probe (tagSchemasCache namespace)
      ]

controls :: BrowseNamespace -> [(Fact.Query, Refresh.Acts)]
controls namespace =
  [ (Fact.Resource, refetch (resourceCache namespace) ofResource),
    ( Fact.Annotations,
      (refetch (annotationsCache namespace) ofResource)
        { Refresh.write = Just (Refresh.patchTargets (annotationsCache namespace) ofResource patchList)
        }
    ),
    ( Fact.Annotation,
      (refetch (annotationCache namespace) ofAnnotation)
        { Refresh.write = Just (Refresh.writeTargets (annotationCache namespace) ofAnnotation (\info prior -> case Refresh.subjectWritten info of Just value -> Just value; Nothing -> prior)),
          Refresh.end = Just (Refresh.endTargets (annotationCache namespace) ofAnnotation)
        }
    ),
    (Fact.Events, refetch (eventsCache namespace) ofResource),
    (Fact.Conversations, refetch (conversationsCache namespace) (\_ _ -> True)),
    (Fact.Conversation, refetch (conversationCache namespace) (\info identity -> Refresh.subjectConversation info == Just identity)),
    (Fact.ConversationRun, refetch (conversationRunCache namespace) ofRun),
    (Fact.Resources, refetch (resourcesCache namespace) (\_ _ -> True)),
    (Fact.EntityTypes, refetch (entityTypesCache namespace) (\_ _ -> True)),
    (Fact.TagSchemas, refetch (tagSchemasCache namespace) (\_ _ -> True)),
    ( Fact.Engines,
      Refresh.Acts
        ( \info reach -> do
            entries <- Refresh.cacheTargets (enginesCache namespace) (\_ _ -> True) info reach
            limits <- Refresh.cacheTargets (limitsCache namespace) (\_ _ -> True) info reach
            pure (entries ++ limits)
        )
        Nothing
        Nothing
    )
  ]
  where
    refetch cache matches = Refresh.Acts (Refresh.cacheTargets cache matches) Nothing Nothing
    ofResource info identity = Refresh.subjectResource info == Just identity
    ofAnnotation info (AnnotationKey identity mark) = case Refresh.subjectAnnotation info of
      Just selected -> mark == selected
      Nothing -> Refresh.subjectResource info == Just identity
    ofRun info (RunKey within identity) = Refresh.subjectConversation info == Just within && maybe True (== identity) (Refresh.subjectRun info)
    patchList info prior = maybe prior (`writtenInto` prior) (Refresh.subjectWritten info)

-- | An annotation an event carries, written into its resource's annotation
-- list: one the list holds is replaced where it is; one it lacks is added at
-- its end, and the total the gateway answered with grows by one, so that it
-- stays the list's (specs/src/client/refresh.json).
writtenInto :: Annotation -> GetAnnotationsResponse -> GetAnnotationsResponse
writtenInto written prior =
  let entries = getAnnotationsResponseAnnotations prior
   in if any ((== annotationId written) . annotationId) entries
        then prior {getAnnotationsResponseAnnotations = map (\held -> if annotationId held == annotationId written then written else held) entries}
        else prior {getAnnotationsResponseAnnotations = entries ++ [written], getAnnotationsResponseTotal = getAnnotationsResponseTotal prior + 1}

dispose :: BrowseNamespace -> IO ()
dispose namespace =
  mapConcurrently_
    id
    [ Lifetime.close (signalLifetime namespace),
      Cache.dispose (resourceCache namespace),
      Cache.dispose (resourcesCache namespace),
      Cache.dispose (annotationsCache namespace),
      Cache.dispose (annotationCache namespace),
      Cache.dispose (conversationsCache namespace),
      Cache.dispose (conversationCache namespace),
      Cache.dispose (conversationRunCache namespace),
      Cache.dispose (entityTypesCache namespace),
      Cache.dispose (tagSchemasCache namespace),
      Cache.dispose (enginesCache namespace),
      Cache.dispose (limitsCache namespace),
      Cache.dispose (eventsCache namespace)
    ]
