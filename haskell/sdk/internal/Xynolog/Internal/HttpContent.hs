{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.HttpContent (newContent) where

import Control.Concurrent.STM
import Control.Exception (Exception, IOException, SomeAsyncException, SomeException (..), bracket, bracket_, catch, displayException, finally, fromException, throwIO, toException, try)
import Control.Monad (mfilter, unless, when, zipWithM)
import Control.Monad.IO.Class (liftIO)
import Data.Aeson (FromJSON, ToJSON, Value (..), object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (Pair)
import Data.ByteString qualified as Bytes
import Data.ByteString.Lazy qualified as Lazy
import Data.Char (ord)
import Data.IORef
import Data.Int (Int64)
import Data.Maybe (isJust)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, decodeUtf8With, encodeUtf8)
import Data.Text.Encoding.Error (lenientDecode)
import Data.UUID.Types qualified as UUID
import Network.HTTP.Client (GivesPopper, NeedsPopper, Popper, RequestBody (..), brConsume, brRead, responseBody, responseHeaders)
import Network.HTTP.Types (Query, RequestHeaders, hAccept)
import Numeric (showHex)
import OpenTelemetry.Attributes (toAttribute)
import OpenTelemetry.Trace.Core qualified as Trace
import Streaming.Prelude qualified as Stream
import System.IO (IOMode (ReadMode), hClose, hFileSize, openBinaryFile)
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors
import Xynolog.Http.Routes
import Xynolog.Internal.BusLog qualified as BusLog
import Xynolog.Internal.Generated.GatewayQueryParameter (queryChecksum)
import Xynolog.Internal.Generated.GivenTextFormat (givenTextFormat)
import Xynolog.Internal.Generated.TelemetryKeys (attributeContentStream, attributeResourceId)
import Xynolog.Internal.Generated.TelemetryNames (spanContentGet, spanContentGetAnnotations, spanContentGetGraph)
import Xynolog.Internal.Http
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.Telemetry qualified as Telemetry
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Resources (unpackAnchoredText)
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types
import Xynolog.WireJson (wireJson)
import Xynolog.WireJson qualified as Json

newContent :: Http -> IO Content.ContentTransport
newContent http = do
  life <- Lifetime.newLifetime "HTTP transport is closed"
  let owned :: IO result -> IO result
      owned = Lifetime.run life
      -- A read of a resource's content, in its span.
      getting :: Bool -> ResourceId -> IO result -> IO result
      getting streaming resource =
        owned
          . report http
          . Telemetry.withSpan
            Trace.Client
            spanContentGet
            ((attributeResourceId, toAttribute (resourceIdValue resource)) : [(attributeContentStream, toAttribute True) | streaming])
      stream :: Bool -> ResourceId -> Maybe Text.Text -> (Text.Text -> Stream.Stream (Stream.Of Bytes.ByteString) IO () -> IO result) -> IO result
      stream streaming resource checksum =
        getting streaming resource
          . chunksOf
            resource
            (["checksum" .= value | Just value <- [checksum]] <> ["stream" .= True | streaming])
            [(queryChecksum, Just (encodeUtf8 value)) | Just value <- [checksum]]
            []
      -- The bytes of one of a resource's files, asked for by the query and the headers given, with what its bus log
      -- line says of that.
      chunksOf :: ResourceId -> [Pair] -> Query -> RequestHeaders -> (Text.Text -> Stream.Stream (Stream.Of Bytes.ByteString) IO () -> IO result) -> IO result
      chunksOf resource logged query headers consume = do
          trace <- Telemetry.outgoingHeaders
          BusLog.content (logger http) ServiceTelemetryLogLinesBusOpsItemGET (object ("resourceId" .= resource : logged)) (Telemetry.sentTrace trace)
          exchange http GetResourceRepresentation [OfResource resource] query (pure (RequestBodyBS Bytes.empty)) Nothing Nothing AsTheRuleSays trace headers $ \response -> do
            media <-
              maybe
                (throwIO (TransportError Code.TransportError "Content response has no media type" Nothing Nothing))
                pure
                (lookup "Content-Type" (responseHeaders response))
            active <- newTVarIO True
            let chunks = do
                  bytes <- liftIO $ do
                    available <- atomically ((&&) <$> readTVar active <*> (not <$> Lifetime.isClosed life))
                    unless available (throwIO (TransportError Code.TransportError "Content reader is outside its response scope" Nothing Nothing))
                    brRead (responseBody response)
                  unless (Bytes.null bytes) (Stream.yield bytes >> chunks)
            bracket_ (pure ()) (atomically (writeTVar active False)) (consume (decodeUtf8With lenientDecode media) chunks)
      whole :: Text.Text -> Stream.Stream (Stream.Of Bytes.ByteString) IO () -> IO ResourceRepresentation
      whole media chunks = deadline http (Settings.httpRequestTimeoutMs (httpTiming (options http))) ((\bytes -> ResourceRepresentation {resourceRepresentationData = Binary bytes, resourceRepresentationContentType = media}) . Bytes.concat <$> Stream.toList_ chunks)
      -- Which of the resource's files the text is, the knowledge base says.
      textOf :: ResourceId -> IO AnchoredTextAnswer
      textOf resource = getting False resource $ do
        found <- try (chunksOf resource ["accept" .= packedText] [] [(hAccept, encodeUtf8 packedText)] whole)
        case found of
          Right file -> either throwIO (pure . unpacked) (unpackAnchoredText (binaryValue (resourceRepresentationData file)))
          Left refused -> maybe (throwIO refused) (pure . AnchoredTextAnswerAnchoredTextAbsent . AnchoredTextAbsent) (whyAbsent refused)
      unpacked outcome = case outcome of
        ExtractionOutcomeExtractedText extracted -> AnchoredTextAnswerExtractedText extracted
        ExtractionOutcomeExtractionDeclined declined -> AnchoredTextAnswerExtractionDeclined declined
  -- A read of JSON, written in the trace its request is sent with. Its bus log line is what it reads (asked).
  let answered :: (FromJSON answer) => [Pair] -> HttpRoute () answer -> [PathId] -> IO answer
      answered asked route ids = do
        trace <- Telemetry.outgoingHeaders
        BusLog.content (logger http) ServiceTelemetryLogLinesBusOpsItemGET (object asked) (Telemetry.sentTrace trace)
        report http $ exchange http route ids [] (jsonBody route ()) Nothing Nothing AsTheRuleSays trace [] (readJson route)
      -- A read of JSON of a resource, in its span.
      reading :: (FromJSON answer) => Text.Text -> Key.Key -> HttpRoute () answer -> ResourceId -> IO answer
      reading named asked route resource =
        Telemetry.withSpan Trace.Client named [(attributeResourceId, toAttribute (resourceIdValue resource))] $
          answered ["resourceId" .= resource, asked .= True] route [OfResource resource]
  pure
    Content.ContentTransport
      { Content.putBinary = \asked -> owned . upload http (resourceUpload asked),
        Content.putRepresentation = \resource asked -> owned . upload http (representationUpload resource asked),
        Content.putAnchoredText = \resource asked -> owned . upload http (anchoredTextUpload resource asked),
        Content.putMessage = \conversation turn asked -> owned . upload http (messageUpload conversation turn asked),
        Content.putGivenText = \asked -> owned . upload http (givenTextUpload asked),
        Content.getBinaryStream = \resource checksum consume -> stream True resource checksum (\media chunks -> consume ResourceRepresentationStream {resourceRepresentationStreamStream = chunks, resourceRepresentationStreamContentType = media}),
        Content.getBinary = \resource checksum -> stream False resource checksum whole,
        Content.getResourceGraph = \resource -> owned (reading spanContentGetGraph "graph" GetResourceRepresentationAsLdJson resource),
        Content.getAnnotations = \resource -> owned (reading spanContentGetAnnotations "annotations" GetResourceAnnotations resource),
        Content.getAnchoredText = textOf,
        Content.getConversation = \conversation -> owned (answered ["conversationId" .= conversation] GetConversation [OfConversation conversation]),
        Content.getConversationRun = \conversation run -> owned (answered ["conversationId" .= conversation, "runId" .= run] GetConversationRun [OfConversation conversation, OfRun run]),
        Content.dispose = Lifetime.close life
      }

-- | The media type of a packed anchored text: what one is uploaded as, and
-- asked for by.
packedText :: Text.Text
packedText = anchoredTextFieldsFormatText AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson

-- | Why a resource has no anchored text to give, where a refusal says so.
whyAbsent :: HttpFailure -> Maybe AnchoredTextAbsentKind
whyAbsent refused = case httpStatus (failure refused) of
  Just 406 -> kindOf . representationNotAcceptableCode <$> said
  Just 404 -> said >>= \answer -> if representationNotFoundCode answer == RepresentationNotFoundCodeRepresentation then Just AnchoredTextAbsentKindNoMap else Nothing
  _ -> Nothing
  where
    said :: (FromJSON answer) => Maybe answer
    said = refusedWith refused >>= either (const Nothing) Just . Json.readJson
    kindOf code = case code of
      RepresentationNotAcceptableCodeNotYet -> AnchoredTextAbsentKindNotYet
      RepresentationNotAcceptableCodeNoSuchType -> AnchoredTextAbsentKindNoMap

-- | One upload: where it goes, its form, and what is said of it.
data Upload form answer = Upload
  { uploadRoute :: HttpRoute form answer,
    -- | What its route's path names.
    uploadTarget :: [PathId],
    -- | The format its span states.
    uploadFormat :: Text.Text,
    -- | What its bus log line states of it, beside its size.
    uploadLogged :: [Pair],
    -- | Its form's other members, in the order they are sent: those before its files, and those after.
    uploadFields :: IO ([Pair], [Pair]),
    -- | Its form's files, in the order they are sent.
    uploadFiles :: [FilePart],
    -- | The resource its answer is of.
    uploadAnswered :: answer -> ResourceId
  }

-- | A file of an upload's form: its part's name, the file's own, its media type and its bytes.
data FilePart = FilePart
  { partName :: Text.Text,
    partFilename :: Text.Text,
    partFormat :: Text.Text,
    partSource :: ByteSource
  }

resourceUpload :: PutBinaryRequest -> Upload ResourceUpload CreateResourceResponse
resourceUpload asked =
  Upload
    { uploadRoute = UploadResource,
      uploadTarget = [],
      uploadFormat = putBinaryRequestFormat asked,
      uploadLogged = ["name" .= putBinaryRequestName asked, "format" .= putBinaryRequestFormat asked, "storageUri" .= putBinaryRequestStorageUri asked],
      uploadFields = resourceFields asked >>= membersBefore,
      uploadFiles =
        FilePart {partName = "file", partFilename = putBinaryRequestName asked, partFormat = putBinaryRequestFormat asked, partSource = putBinaryRequestFile asked}
          : map (representationPart "representation") (concat (putBinaryRequestRepresentations asked)),
      uploadAnswered = createResourceResponseResourceId
    }

representationUpload :: ResourceId -> PutRepresentationRequest -> Upload UploadRepresentationRequest AddRepresentationResponse
representationUpload resource asked =
  Upload
    { uploadRoute = UploadRepresentation,
      uploadTarget = [OfResource resource],
      uploadFormat = putRepresentationRequestFormat asked,
      uploadLogged = ["resourceId" .= resource, "rel" .= putRepresentationRequestRel asked, "format" .= putRepresentationRequestFormat asked, "storageUri" .= putRepresentationRequestStorageUri asked],
      uploadFields = representationFields asked >>= membersBefore,
      uploadFiles = [representationPart "file" asked],
      uploadAnswered = const resource
    }

-- | No caller says its type or its role: the form states both, and the file is
-- named by the role.
anchoredTextUpload :: ResourceId -> PutAnchoredTextRequest -> Upload UploadRepresentationRequest AddRepresentationResponse
anchoredTextUpload resource asked =
  Upload
    { uploadRoute = UploadRepresentation,
      uploadTarget = [OfResource resource],
      uploadFormat = packedText,
      uploadLogged = ["resourceId" .= resource, "format" .= packedText, "rel" .= rel, "contentChecksum" .= putAnchoredTextRequestContentChecksum asked],
      uploadFields = anchoredTextFields asked >>= membersBefore,
      uploadFiles = [FilePart {partName = "file", partFilename = rel, partFormat = packedText, partSource = putAnchoredTextRequestFile asked}],
      uploadAnswered = const resource
    }
  where
    rel = anchoredTextFieldsRelText AnchoredTextFieldsRelAnchoredText

messageUpload :: ConversationId -> TurnId -> PutMessageRequest -> Upload MessageUpload CreateResourceResponse
messageUpload conversation turn asked =
  Upload
    { uploadRoute = UploadMessage,
      uploadTarget = [OfConversation conversation, OfTurn turn],
      uploadFormat = putMessageRequestFormat asked,
      uploadLogged = ["conversationId" .= conversation, "turnId" .= turn, "name" .= putMessageRequestName asked, "format" .= putMessageRequestFormat asked],
      uploadFields = messageFields asked,
      uploadFiles = [FilePart {partName = "file", partFilename = putMessageRequestName asked, partFormat = putMessageRequestFormat asked, partSource = putMessageRequestFile asked}],
      uploadAnswered = createResourceResponseResourceId
    }

-- | Its caller names no file: the file is named by which text it is.
givenTextUpload :: PutGivenTextRequest -> Upload GivenTextUpload CreateResourceResponse
givenTextUpload asked =
  Upload
    { uploadRoute = UploadGivenText,
      uploadTarget = [],
      uploadFormat = format,
      uploadLogged = ["madeAs" .= madeAs, "format" .= format],
      uploadFields = pure (["madeAs" .= madeAs], []),
      uploadFiles = [FilePart {partName = "file", partFilename = givenTextKindText madeAs, partFormat = format, partSource = putGivenTextRequestFile asked}],
      uploadAnswered = createResourceResponseResourceId
    }
  where
    madeAs = putGivenTextRequestMadeAs asked
    format = givenTextFormat madeAs

-- | A file beside a resource's display, named by the last segment of where it goes.
representationPart :: Text.Text -> PutRepresentationRequest -> FilePart
representationPart name asked =
  FilePart
    { partName = name,
      partFilename = Text.takeWhileEnd (/= '/') (putRepresentationRequestStorageUri asked),
      partFormat = putRepresentationRequestFormat asked,
      partSource = putRepresentationRequestFile asked
    }

-- | A resource's upload's members as its form states them beside its files,
-- each as text: one with nothing to say is left out.
resourceFields :: PutBinaryRequest -> IO ResourceUploadMetadata
resourceFields asked = do
  representations <- traverse written =<< traverse (traverse representationFields) (some (putBinaryRequestRepresentations asked))
  entityTypes <- traverse written (some (putBinaryRequestEntityTypes asked))
  originatedFrom <- traverse written (putBinaryRequestOriginatedFrom asked)
  instrument <- traverse written (putBinaryRequestInstrument asked)
  checked
    ResourceUploadMetadata
      { resourceUploadMetadataName = putBinaryRequestName asked,
        resourceUploadMetadataRepresentationFields = representations,
        resourceUploadMetadataFormat = putBinaryRequestFormat asked,
        resourceUploadMetadataStorageUri = putBinaryRequestStorageUri asked,
        resourceUploadMetadataLanguage = said (putBinaryRequestLanguage asked),
        resourceUploadMetadataEntityTypes = entityTypes,
        resourceUploadMetadataSourceAnnotationId = putBinaryRequestSourceAnnotationId asked,
        resourceUploadMetadataSourceResourceId = putBinaryRequestSourceResourceId asked,
        resourceUploadMetadataGenerationPrompt = said (putBinaryRequestGenerationPrompt asked),
        resourceUploadMetadataOriginatedFrom = originatedFrom,
        resourceUploadMetadataInstrument = instrument,
        resourceUploadMetadataJobId = putBinaryRequestJobId asked,
        resourceUploadMetadataAttempt = attempted <$> putBinaryRequestAttempt asked,
        resourceUploadMetadataIsDraft = flag <$> putBinaryRequestIsDraft asked,
        resourceUploadMetadataCloneToken = said (putBinaryRequestCloneToken asked),
        resourceUploadMetadataArchiveOriginal = flag <$> putBinaryRequestArchiveOriginal asked
      }
  where
    some :: Maybe [item] -> Maybe [item]
    some = mfilter (not . null)
    flag value = if value then "true" else "false"

-- | The members of what a form says of its files, each sent before them.
membersBefore :: (ToJSON form) => form -> IO ([Pair], [Pair])
membersBefore form = case toJSON form of
  Object fields -> pure (KM.toList fields, [])
  _ -> throwIO (TransportError Code.TransportBadRequest "Upload metadata is not an object" Nothing Nothing)

-- | A message's upload's members as its form states them, in the order of
-- 'MessageUpload', whose file comes after its name: one with nothing to say is
-- left out.
messageFields :: PutMessageRequest -> IO ([Pair], [Pair])
messageFields asked = do
  instrument <- traverse written (putMessageRequestInstrument asked)
  pure
    ( ["name" .= putMessageRequestName asked],
      ["format" .= putMessageRequestFormat asked]
        <> ["priorTurnId" .= prior | Just prior <- [putMessageRequestPriorTurnId asked]]
        <> ["runId" .= run | Just run <- [putMessageRequestRunId asked]]
        <> ["instrument" .= stated | Just stated <- [instrument]]
    )

-- | A value's JSON text, as a member of a form states it.
written :: (ToJSON value) => value -> IO Text.Text
written = fmap decodeUtf8 . jsonText

-- | A value's JSON text. One that has none ends its upload.
jsonText :: (ToJSON value) => value -> IO Bytes.ByteString
jsonText = either (\unwritten -> throwIO (TransportError Code.TransportError unwritten Nothing Nothing)) (pure . Lazy.toStrict) . wireJson

representationFields :: PutRepresentationRequest -> IO RepresentationFields
representationFields asked = do
  instrument <- traverse written (putRepresentationRequestInstrument asked)
  checked
    RepresentationFields
      { representationFieldsFormat = putRepresentationRequestFormat asked,
        representationFieldsRel = putRepresentationRequestRel asked,
        representationFieldsStorageUri = putRepresentationRequestStorageUri asked,
        representationFieldsLanguage = said (putRepresentationRequestLanguage asked),
        representationFieldsInstrument = instrument
      }

anchoredTextFields :: PutAnchoredTextRequest -> IO AnchoredTextFields
anchoredTextFields asked = do
  instrument <- traverse written (putAnchoredTextRequestInstrument asked)
  checked
    AnchoredTextFields
      { anchoredTextFieldsFormat = AnchoredTextFieldsFormatApplicationVndXynologAnchoredTextPlusJson,
        anchoredTextFieldsRel = AnchoredTextFieldsRelAnchoredText,
        anchoredTextFieldsContentChecksum = putAnchoredTextRequestContentChecksum asked,
        anchoredTextFieldsReplaces = putAnchoredTextRequestReplaces asked,
        anchoredTextFieldsJobId = putAnchoredTextRequestJobId asked,
        anchoredTextFieldsAttempt = attempted <$> putAnchoredTextRequestAttempt asked,
        anchoredTextFieldsLanguage = said (putAnchoredTextRequestLanguage asked),
        anchoredTextFieldsInstrument = instrument
      }

-- | An attempt's number, as a member of a form states it.
attempted :: JobAttempt -> Text.Text
attempted = Text.pack . show . jobAttemptValue

said :: Maybe Text.Text -> Maybe Text.Text
said = mfilter (not . Text.null)

-- | What a sending's body gives next: bytes of the form, or a file's, of
-- which so many are given, of the length its source states.
data Stretch = FormBytes Bytes.ByteString | FileBytes Integer (Maybe Int64) Popper

upload :: (FromJSON answer) => Http -> Upload form answer -> (UploadProgress -> IO ()) -> IO answer
upload http asked progress = report http $ do
  let files = uploadFiles asked
      route = uploadRoute asked
      started = progress . UploadProgressStarted . MkUploadProgressStarted UploadProgressStartedPhaseStarted
      refused reason = throwIO (TransportError Code.TransportBadRequest reason Nothing Nothing)
      measured readings = do
        -- A held file that cannot be opened has no length: its upload begins stating none, and ends with its failure.
        lengths <- traverse readingLength readings `catch` \(failed :: TransportError) -> started Nothing >> throwIO failed
        when (any (maybe False (< 0)) lengths) (refused "Negative upload length")
        let total = sum . map toInteger <$> sequence lengths
        when (maybe False (> toInteger (maxBound :: Int64)) total) (refused "Upload length exceeds the HTTP body's range")
        pure (lengths, fromInteger <$> total)
  readings <- traverse (readingOf (transport http) . partSource) files
  (`finally` mapM_ readingUnsent readings) $ Telemetry.withUpload (uploadFormat asked) (measured readings) $ \(lengths, stated) -> do
    trace <- Telemetry.outgoingHeaders
    BusLog.content (logger http) ServiceTelemetryLogLinesBusOpsItemPUT (object (uploadLogged asked <> ["sizeBytes" .= size | Just size <- [stated]])) (Telemetry.sentTrace trace)
    (fieldsBefore, fieldsAfter) <- uploadFields asked
    key <- if null (routeRequiredHeaders route) then pure Nothing else Just . UUID.toText <$> httpNewId (options http)
    boundary <- UUID.toText <$> httpNewId (options http)
    unless
      (all ((\format -> Text.all (\c -> c >= ' ' && c <= '~') format && not (Text.null format)) . partFormat) files)
      (refused "Invalid multipart header value")
    let quoted =
          encodeUtf8
            . Text.concatMap
              ( \c ->
                  if c < ' ' || c `elem` ['\DEL', '\r', '\n', '\\', '\"', '%']
                    then let hex = showHex (ord c) "" in "%" <> Text.pack (if length hex == 1 then '0' : hex else hex)
                    else Text.singleton c
              )
        marker = encodeUtf8 boundary
        disposition name = "--" <> marker <> "\r\nContent-Disposition: form-data; name=\"" <> quoted name <> "\""
        member (name, value) = (\text -> disposition (Key.toText name) <> "\r\n\r\n" <> text <> "\r\n") <$> (case value of String text -> pure (encodeUtf8 text); _ -> jsonText value)
        heading file = disposition (partName file) <> "; filename=\"" <> quoted (partFilename file) <> "\"\r\nContent-Type: " <> encodeUtf8 (partFormat file) <> "\r\n\r\n"
    before <- Bytes.concat <$> traverse member fieldsBefore
    after <- Bytes.concat <$> traverse member fieldsAfter
    let headings = zipWith (<>) (before : repeat "\r\n") (map heading files)
        ending = "\r\n" <> after <> "--" <> marker <> "--\r\n"
        framed size = do
          let whole = toInteger size + toInteger (sum (map Bytes.length headings) + Bytes.length ending)
          when (whole > toInteger (maxBound :: Int64)) (refused "Upload length exceeds the HTTP body's range")
          pure (fromInteger whole)
        total = toInteger <$> stated
    whole <- traverse framed stated
    started total
    high <- newIORef (-1 :: Integer)
    let reached actual = do
          previous <- readIORef high
          when (actual > previous) (writeIORef high actual >> progress (UploadProgressProgress (MkUploadProgressProgress UploadProgressProgressPhaseProgress actual total)))
        give :: [GivesPopper ()] -> GivesPopper ()
        give openings consume = openedAll (transport http) openings $ \poppers -> do
          left <- newIORef (concat (zipWith3 (\framing size popper -> [FormBytes framing, FileBytes 0 size popper]) headings lengths poppers) <> [FormBytes ending])
          sent <- newIORef 0
          let next = do
                stretches <- readIORef left
                case stretches of
                  [] -> pure Bytes.empty
                  FormBytes bytes : rest -> writeIORef left rest >> pure bytes
                  FileBytes given size popper : rest -> do
                    chunk <- popper
                    let given' = given + toInteger (Bytes.length chunk)
                    if Bytes.null chunk
                      then do
                        when (maybe False ((given <) . toInteger) size) (throwIO (sourceFailed "it gave fewer bytes than the length it states"))
                        readIORef sent >>= reached
                        writeIORef left rest
                        next
                      else do
                        when (maybe False ((given' >) . toInteger) size) (throwIO (sourceFailed "it gave more bytes than the length it states"))
                        modifyIORef' sent (+ toInteger (Bytes.length chunk))
                        readIORef sent >>= reached
                        writeIORef left (FileBytes given' size popper : rest)
                        pure chunk
          consume next
        body = maybe RequestBodyStreamChunked RequestBodyStream whole . give <$> zipWithM readingOpening readings lengths
    media <- case routeRequestMediaType route of
      Just value | value == formMediaType -> pure value
      _ -> refused "Upload route no longer accepts multipart"
    exchange http route (uploadTarget asked) [] body key Nothing AsTheRuleSays trace [("Content-Type", media <> "; boundary=" <> marker)] $ \response -> do
      bytes <- deadline http (Settings.httpRequestTimeoutMs (httpTiming (options http))) (Bytes.concat <$> brConsume (responseBody response))
      answer <- readAnswer route bytes
      progress (UploadProgressFinished (MkUploadProgressFinished UploadProgressFinishedPhaseFinished (uploadAnswered asked answer)))
      pure answer

-- | A source as one upload reads it.
data Reading = Reading
  { -- | The length it states, as the upload begins.
    readingLength :: IO (Maybe Int64),
    -- | What opens it for one sending. One upload has one length: a source that no longer has it fails.
    readingOpening :: Maybe Int64 -> IO (GivesPopper ()),
    -- | Releases what was opened for a sending that never took it.
    readingUnsent :: IO ()
  }

-- | A held file's length is the size of its first opening.
readingOf :: Transport.Transport -> ByteSource -> IO Reading
readingOf _ (Produced {byteSourceLength = stated, byteSourceOpen = opening}) = pure (Reading (pure stated) (const (pure opening)) (pure ()))
readingOf failures (Held path) = do
  -- The opening the next sending reads, made before its request is: none once a sending has taken it.
  unread <- newIORef Nothing
  let taken = atomicModifyIORef' unread (\handle -> (Nothing, handle))
      release handle = hClose handle `catch` \(problem :: IOException) -> releaseFailed failures (toException problem)
      -- The file, opened for the next sending, and the size of the file it opened.
      measured = do
        handle <- taken >>= maybe (openBinaryFile path ReadMode `catch` heldFailed) pure
        size <- hFileSize handle `catch` \problem -> release handle >> heldFailed problem
        writeIORef unread (Just handle)
        pure (fromInteger size :: Int64)
      opened stated = do
        size <- measured
        unless
          (stated == Just size)
          (throwIO (sourceFailed ("it is " <> Text.pack (show size) <> " bytes, not the " <> foldMap (Text.pack . show) stated <> " it states")))
        -- The sending reads the opening made for it, or, made again, a fresh one.
        pure (\consume -> bracket (taken >>= maybe (openBinaryFile path ReadMode) pure) hClose (\handle -> consume (Bytes.hGetSome handle 65536)))
  pure (Reading (Just <$> measured) opened (taken >>= mapM_ release))

heldFailed :: IOException -> IO result
heldFailed problem = throwIO (sourceFailed (described (toException problem)))

-- | A source that fails ends its upload: it could not be opened or read, or
-- gave other than the length it states. It is not the network's failure, so
-- it is not retried.
sourceFailed :: Text.Text -> TransportError
sourceFailed reason = TransportError Code.TransportError ("Upload source failed: " <> reason) Nothing Nothing

releaseFailed :: Transport.Transport -> SomeException -> IO ()
releaseFailed failures problem = Transport.reportFailure failures (sourceFailed ("its release failed: " <> described problem))

described :: SomeException -> Text.Text
described (SomeException problem) = Text.pack (displayException problem)

asynchronous :: SomeException -> Bool
asynchronous problem = isJust (fromException problem :: Maybe SomeAsyncException)

-- | How the sending inside a source's opening ended, carried through the
-- source's release, so that what the release throws is told from it.
newtype Ended = Ended SomeException deriving (Show)

instance Exception Ended

-- | Opens each source inside the opening of the one before it, and sends what
-- they give: all are open until the sending ends, and each is then released.
openedAll :: Transport.Transport -> [GivesPopper ()] -> ([Popper] -> IO ()) -> IO ()
openedAll _ [] sending = sending []
openedAll failures (opening : rest) sending = openedOne failures opening (\popper -> openedAll failures rest (sending . (popper :)))

-- | What fails before a source's opening hands over its bytes, or as they are
-- read, is the source's: it ends the upload. What fails after, in its release,
-- never changes the upload's outcome: it is reported, and the sending's own
-- outcome stands.
openedOne :: Transport.Transport -> GivesPopper () -> NeedsPopper () -> IO ()
openedOne failures opening sending = do
  ended <- newIORef Nothing
  let send popper = do
        outcome <- try (sending (popper `catch` \problem -> throwIO (if asynchronous problem then problem else toException (sourceFailed (described problem)))))
        writeIORef ended (Just outcome)
        either (\problem -> throwIO (if asynchronous problem then problem else toException (Ended problem))) pure outcome
  opening send `catch` \problem -> do
    sent <- readIORef ended
    let released = unless (asynchronous problem) (releaseFailed failures problem)
    case sent of
      Nothing
        | asynchronous problem -> throwIO problem
        | otherwise -> throwIO (sourceFailed (described problem))
      Just (Right ())
        | asynchronous problem -> throwIO problem
        | otherwise -> released
      Just (Left ending) -> do
        unless (isJust (fromException problem :: Maybe Ended)) released
        throwIO ending
