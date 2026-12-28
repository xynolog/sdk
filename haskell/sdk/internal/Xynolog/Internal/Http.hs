{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Xynolog.Internal.Http
  ( Http,
    HttpClient (..),
    newHttpClient,
    HttpOptions (..),
    newHttp,
    transport,
    spawn,
    json,
    jsonOnce,
    mediaUrl,
    Resend (..),
    exchange,
    PathId (..),
    filledPath,
    currentToken,
    renew,
    quarantine,
    jsonBody,
    formMediaType,
    deadline,
    pause,
    raceOwned,
    request,
    refusal,
    checked,
    readAnswer,
    readJson,
    options,
    lifetime,
    input,
    positions,
    clientId,
    logger,
    openScoped,
    HttpFailure (..),
    report,
  )
where

import Control.Concurrent (forkIO, myThreadId, throwTo)
import Control.Concurrent.Async (Async, ExceptionInLinkedThread (..), asyncThreadId, cancel, link, race)
import Control.Concurrent.MVar
import Control.Concurrent.STM
import Control.Exception (Exception, Handler (..), SomeException, bracket, catch, catches, mask, onException, throwIO, try)
import Control.Monad (unless, void, when)
import Data.Aeson (FromJSON, Result (..), ToJSON, Value, fromJSON, toJSON)
import Data.ByteString qualified as Bytes
import Data.ByteString.Char8 qualified as Char8
import Data.CaseInsensitive qualified as CI
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, decodeUtf8With, encodeUtf8)
import Data.Text.Encoding.Error (lenientDecode)
import Data.UUID.Types (UUID)
import Data.UUID.Types qualified as UUID
import Network.HTTP.Client
import Network.HTTP.Client.Internal (Connection (..), ManagerSettings (managerTlsProxyConnection))
import Network.HTTP.Types (Query, RequestHeaders, hAuthorization, hContentType, hRetryAfter, renderQuery, statusCode, statusMessage)
import Network.URI (parseURI, uriAuthority, uriFragment, uriQuery, uriScheme, uriUserInfo)
import OpenTelemetry.Context.ThreadLocal.Propagation (propagateContext, tracedWithAsync)
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors
import Xynolog.Http.Routes
import Xynolog.Internal.BusLog qualified as BusLog
import Xynolog.Internal.Generated.FaultSaid (said)
import Xynolog.Internal.Generated.GatewayQueryParameter (queryChecksum, queryMediaToken)
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.Required qualified as Required
import Xynolog.Internal.RetryPolicy (repeatableMethod)
import Xynolog.Internal.Telemetry qualified as Telemetry
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Retry qualified as Retry
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types
import Xynolog.WireJson (wireJson)
import Xynolog.WireJson qualified as Json

-- A caller builds this pool once. Its settings retain TLS and proxy policy;
-- implicit retries are disabled because Xynolog owns the attempt budget.
newtype HttpClient = HttpClient Manager

newHttpClient :: ProxyOverride -> ManagerSettings -> IO HttpClient
newHttpClient proxyPolicy settings =
  HttpClient
    <$> newManager
      proxied
        { managerRetryableException = const False,
          managerResponseTimeout = responseTimeoutNone,
          managerRawConnection =
            (\opening address hostName portNumber -> interruptible <$> opening address hostName portNumber)
              <$> managerRawConnection proxied,
          managerTlsConnection =
            (\opening address hostName portNumber -> interruptible <$> opening address hostName portNumber)
              <$> managerTlsConnection proxied,
          managerTlsProxyConnection =
            ( \opening connectRequest tunnel proxyName address hostName portNumber ->
                interruptible <$> opening connectRequest tunnel proxyName address hostName portNumber
            )
              <$> managerTlsProxyConnection proxied
        }
  where
    proxied = managerSetProxy proxyPolicy settings

-- On Windows a socket read is a blocking foreign call, and an exception thrown to a thread inside one waits for
-- the call to return, so a deadline or a cancellation would wait on the peer. Each read runs in a thread of its
-- own; an exception to the reader closes the connection, which ends the read.
interruptible :: Connection -> Connection
interruptible connection =
  connection
    { connectionRead = do
        chunk <- newEmptyMVar
        _ <- forkIO (try (connectionRead connection) >>= putMVar chunk)
        received <- takeMVar chunk `onException` connectionClose connection
        either (\(problem :: SomeException) -> throwIO problem) pure received
    }

data HttpOptions = HttpOptions
  { httpBaseUrl :: Text,
    httpClient :: HttpClient,
    httpToken :: IO (Maybe Text),
    httpRenewToken :: Text -> IO (Maybe Text),
    httpTime :: Retry.RetryOptions,
    httpTiming :: Settings.TransportTiming,
    -- | A fresh UUID on each call for routing and idempotency keys.
    httpNewId :: IO UUID,
    httpGlobalChannels :: Set.Set Text,
    -- | The places kept: read each time the stream opens, for each scope it
    -- holds no place in yet.
    httpLoadPositions :: IO (Map.Map ResourceId Text),
    httpSavePosition :: ResourceId -> Text -> IO ()
  }

data Http = Http
  { options :: HttpOptions,
    transport :: Transport.Transport,
    input :: Transport.TransportInput,
    lifetime :: Lifetime.Lifetime,
    template :: Request,
    replacements :: TVar (Maybe (Text, Maybe Text)),
    refusedTokens :: TVar (Set.Set Text),
    renewing :: MVar (),
    clientId :: Text,
    positions :: TVar (Map.Map ResourceId Text),
    logger :: BusLog.Logger
  }

data EmitCredentialRefused = EmitCredentialRefused HttpFailure Text deriving (Show)

instance Exception EmitCredentialRefused

data HttpFailure = HttpFailure
  { failure :: TransportError,
    expired :: Bool,
    -- | What the gateway refused with, where it answered: empty when it could not be read.
    refusedWith :: Maybe Bytes.ByteString
  }
  deriving (Show)

instance Exception HttpFailure

newHttp :: HttpOptions -> Set.Set Text -> (Http -> IO ()) -> IO Http
newHttp configuration receives actor = do
  _ <- checked (httpTiming configuration)
  let address = Text.dropWhileEnd (== '/') (httpBaseUrl configuration)
  case parseURI (Text.unpack address) of
    Just uri
      | uriScheme uri `elem` ["http:", "https:"]
          && uriQuery uri == ""
          && uriFragment uri == ""
          && maybe False ((== "") . uriUserInfo) (uriAuthority uri) ->
          pure ()
    _ -> throwIO (TransportError Code.TransportError "HTTP base URL is not an absolute credential-free HTTP URL" Nothing Nothing)
  base <- parseRequest (Text.unpack address)
  life <- Lifetime.newLifetime "HTTP transport is closed"
  holder <- newEmptyMVar
  let send frame = readMVar holder >>= \http -> emit http frame
  (wire, source) <- Transport.newTransport (Transport.TransportOptions address receives send (Lifetime.close life))
  identity <- UUID.toText <$> httpNewId configuration
  logging <- BusLog.environmentLogger
  http <- Http configuration wire source life base <$> newTVarIO Nothing <*> newTVarIO Set.empty <*> newMVar () <*> pure identity <*> newTVarIO Map.empty <*> pure logging
  putMVar holder http
  void (spawn http (actor http))
  pure http

spawn :: Http -> IO result -> IO (Async result)
spawn http = Lifetime.start (lifetime http) . Transport.ownAction (transport http)

pause :: Http -> Integer -> IO ()
pause http milliseconds = do
  let clock = httpTime (options http)
  now <- Retry.retryNow clock
  Retry.retryWaitUntil clock (now + milliseconds * 1000000)

raceOwned :: Http -> IO left -> IO right -> IO (Either left right)
raceOwned http left right = do
  inheritedLeft <- propagateContext (Transport.ownAction (transport http) left)
  inheritedRight <- propagateContext (Transport.ownAction (transport http) right)
  race inheritedLeft inheritedRight

deadline :: Http -> Integer -> IO value -> IO value
deadline http milliseconds action = do
  let clock = httpTime (options http)
  now <- Retry.retryNow clock
  result <- raceOwned http action (Retry.retryWaitUntil clock (now + milliseconds * 1000000))
  either pure (const (throwIO (HttpFailure (TransportError Code.TransportUnavailable "HTTP request deadline expired" Nothing Nothing) True Nothing))) result

candidateToken :: Http -> IO (Maybe Text)
candidateToken http = do
  readToken <- httpToken (options http)
  let supplied = readToken >>= \token -> if Text.null token then Nothing else Just token
  replacement <- readTVarIO (replacements http)
  pure $ case replacement of Just (before, after) | supplied == Just before -> after; _ -> supplied

currentToken :: Http -> IO (Maybe Text)
currentToken http = do
  candidate <- candidateToken http
  refused <- readTVarIO (refusedTokens http)
  pure (candidate >>= \value -> if Set.member value refused then Nothing else Just value)

quarantine :: Http -> Text -> IO ()
quarantine http token = atomically (modifyTVar' (refusedTokens http) (Set.insert token))

renew :: Http -> Text -> IO (Maybe Text)
renew http refused = withMVar (renewing http) $ \() -> do
  actual <- candidateToken http
  if actual /= Just refused
    then currentToken http
    else do
      result <- httpRenewToken (options http) refused
      let usable = result >>= \token -> if Text.null token || token == refused then Nothing else Just token
      atomically (writeTVar (replacements http) (Just (refused, usable)))
      currentToken http

-- | What a route's path is of: an id, which one of its parameters names.
data PathId = OfResource ResourceId | OfConversation ConversationId | OfTurn TurnId | OfRun RunId

-- | A path with each of its parameters filled by the id it names, or, where
-- none of these ids is that parameter's, why there is none. An id is one
-- segment of the path as it is: the rule it is held to admits nothing a URL
-- would carry otherwise.
filledPath :: Text -> [PathId] -> Either Text Text
filledPath written ids = case Text.breakOn "{" written of
  (literal, "") -> Right literal
  (literal, opened) ->
    let (parameter, rest) = Text.breakOn "}" (Text.drop 1 opened)
     in case lookup parameter (map parameterOf ids) of
          Nothing -> Left ("HTTP path parameter was not supplied: " <> parameter)
          Just identity -> ((literal <> identity) <>) <$> filledPath (Text.drop 1 rest) ids
  where
    parameterOf ofPath = case ofPath of
      OfResource identity -> ("id", resourceIdValue identity)
      OfConversation identity -> ("conversationId", conversationIdValue identity)
      OfTurn identity -> ("turnId", turnIdValue identity)
      OfRun identity -> ("runId", runIdValue identity)

-- | A route's path, filled by the ids given.
pathOf :: HttpRoute requestBodyType answer -> [PathId] -> IO Text
pathOf route ids = either (\unfilled -> throwIO (HttpFailure (TransportError Code.TransportBadRequest unfilled Nothing Nothing) False Nothing)) pure (filledPath (routePath route) ids)

-- | A request carrying @trace@, the headers of the trace it is sent in.
request :: Http -> HttpRoute requestBodyType answer -> [PathId] -> Query -> Maybe Text -> RequestHeaders -> RequestBody -> IO Request
request http route ids query token trace body = do
  rendered <- pathOf route ids
  pure
    (template http)
      { method = routeMethod route,
        path = Char8.dropWhileEnd (== '/') (path (template http)) <> encodeUtf8 rendered,
        queryString = renderQuery True query,
        requestHeaders = [(hContentType, media) | media <- maybe [] pure (routeRequestMediaType route)] ++ [("Accept", routeMediaType route)] ++ [(hAuthorization, "Bearer " <> encodeUtf8 value) | value <- maybe [] pure token] ++ trace,
        requestBody = body,
        responseTimeout = responseTimeoutNone,
        redirectCount = 0,
        cookieJar = Nothing,
        checkResponse = \_ _ -> pure ()
      }

checked :: (FromJSON value, ToJSON value) => value -> IO value
checked value = case fromJSON (toJSON value) of
  Error reason -> throwIO (TransportError Code.TransportBadRequest (Text.pack reason) Nothing Nothing)
  Success answer -> pure answer

refusal :: Http -> Response BodyReader -> IO HttpFailure
refusal http response = do
  bodyBytes <-
    (deadline http (Settings.httpRequestTimeoutMs (httpTiming (options http))) (Bytes.concat <$> brConsume (responseBody response)))
      `catch` (\(_ :: HttpFailure) -> pure Bytes.empty)
      `catch` (\(_ :: HttpException) -> pure Bytes.empty)
  let status = statusCode (responseStatus response)
      parsed = Json.readJson bodyBytes :: Either String ErrorResponse
      credential = wireRefusesCredential status (either (const Nothing) Just (Json.readJson bodyBytes))
      message =
        "HTTP "
          <> Text.pack (show status)
          <> " "
          <> decodeUtf8With lenientDecode (statusMessage (responseStatus response))
          <> either (const "") ((": " <>) . errorResponseError) parsed
      retryAfter = Retry.retryAfterMs (decodeUtf8With lenientDecode <$> lookup hRetryAfter (responseHeaders response))
  pure (HttpFailure (TransportError (if credential then Code.TransportUnauthorized else Code.transportCodeFromStatus status) message (Just status) retryAfter) False (Just bodyBytes))

open :: Http -> Request -> IO (Response BodyReader)
open http asked =
  let HttpClient manager = httpClient (options http)
   in responseOpen asked manager
        `catch` ( \(_ :: HttpException) ->
                    throwIO
                      ( HttpFailure
                          (TransportError Code.TransportUnavailable "HTTP request got no answer" Nothing Nothing)
                          False
                          Nothing
                      )
                )

-- | When a request is sent again: by the transport rule, for want of an
-- answer or on a status it retries; or only for want of an answer, as a
-- session's ask of who its token is, whose every answer is the gateway's word
-- (specs/src/session/cases.json, startup).
data Resend = AsTheRuleSays | OnlyUnanswered
  deriving (Eq)

-- The callback stays inside the response scope, including through a renewal.
exchange ::
  Http ->
  HttpRoute requestBodyType answer ->
  [PathId] ->
  Query ->
  IO RequestBody ->
  Maybe Text ->
  Maybe Text ->
  Resend ->
  RequestHeaders ->
  RequestHeaders ->
  (Response BodyReader -> IO value) ->
  IO value
exchange http route ids query body key override resend trace headers consume = do
  requiredHeaders <- case (routeRequiredHeaders route, key) of
    ([], Nothing) -> pure []
    ([name], Just value) -> pure [(CI.mk name, encodeUtf8 value)]
    _ -> throwIO (HttpFailure (TransportError Code.TransportBadRequest "HTTP required headers were not supplied" Nothing Nothing) False Nothing)
  renewed <- newTVarIO False
  let attempt retries = do
        sent <- if routeAuthenticated route then maybe (currentToken http) (pure . Just) override else pure Nothing
        when
          (routeAuthenticated route && sent == Nothing)
          (throwIO (HttpFailure (TransportError Code.TransportUnauthorized "No usable credential" (Just 401) Nothing) False Nothing))
        fresh <- body
        base <- request http route ids query sent trace fresh
        let asked =
              base
                { requestHeaders =
                    filter (\(name, _) -> name `notElem` map fst headers) (requestHeaders base)
                      ++ headers
                      ++ requiredHeaders
                }
            consumeAnswer response =
              if statusCode (responseStatus response) == routeStatus route
                then Right <$> consume response
                else Left <$> refusal http response
            one = case route of
              GetResourceRepresentation -> openScoped http (Settings.httpRequestTimeoutMs (httpTiming (options http))) asked consumeAnswer
              EmitOnBus -> openScoped http Timing.emitTimeoutMs asked consumeAnswer
              _ -> bracket (open http asked) responseClose consumeAnswer
        let bounded = case route of
              GetResourceRepresentation -> one
              EmitOnBus -> one
              -- An upload is as long as its files are.
              _ | routeRequestMediaType route == Just formMediaType -> one
              _ -> deadline http (Settings.httpRequestTimeoutMs (httpTiming (options http))) one
        outcome <- try bounded
        case either Left id outcome of
          Right answer -> pure answer
          Left problem -> do
            let problemError = failure problem
            when (override == Nothing && transportErrorCode problemError == Code.TransportUnauthorized) (mapM_ (quarantine http) sent)
            alreadyRenewed <- readTVarIO renewed
            if override == Nothing && transportErrorCode problemError == Code.TransportUnauthorized && not alreadyRenewed
              then case sent of
                Just refused -> do
                  case route of
                    EmitOnBus -> throwIO (EmitCredentialRefused problem refused)
                    _ -> do
                      atomically (writeTVar renewed True)
                      replacement <- renew http refused
                      if replacement /= Nothing then attempt retries else throwIO problem
                Nothing -> throwIO problem
              else
                -- A request that is keyed, or whose method the transport rule repeats, is sent once more
                -- when it got no answer, whoever's token it carries; one answered is sent again only as
                -- that rule says.
                if (case route of EmitOnBus -> False; _ -> True)
                  && retries == (0 :: Int)
                  && not (expired problem)
                  && transportErrorCode problemError /= Code.TransportUnauthorized
                  && ( (resend == AsTheRuleSays && Retry.retryable Retry.Transport (httpStatus problemError) (Just (decodeUtf8With lenientDecode (routeMethod route))) (key /= Nothing) Nothing)
                         || (httpStatus problemError == Nothing && (key /= Nothing || repeatableMethod (decodeUtf8With lenientDecode (routeMethod route))))
                     )
                  then do
                    pause http (max Timing.requestRetryPauseMs (maybe 0 id (retryAfterMs problemError)))
                    attempt 1
                  else throwIO problem
      emitBudget =
        Retry.retryWithBackoff
          (httpTime (options http))
          (Settings.emitRetry (httpTiming (options http)))
          accepts
          (retryAfterMs . failure)
          (attempt 0)
  case route of
    EmitOnBus ->
      emitBudget `catch` \(EmitCredentialRefused problem refused) -> do
        atomically (writeTVar renewed True)
        replacement <- renew http refused
        if replacement == Nothing then throwIO problem else emitBudget
    _ -> attempt 0
  where
    accepts problem =
      let problemError = failure problem
       in ((httpStatus problemError == Nothing && transportErrorCode problemError == Code.TransportUnavailable) || Retry.retryable Retry.Boot (httpStatus problemError) Nothing False Nothing)
            && transportErrorCode problemError /= Code.TransportUnauthorized

openScoped :: Http -> Integer -> Request -> (Response BodyReader -> IO value) -> IO value
openScoped http milliseconds asked consume = mask $ \restore -> do
  caller <- myThreadId
  answered <- newEmptyTMVarIO
  clockNow <- Retry.retryNow (httpTime (options http))
  let timer = Transport.ownAction (transport http) $ do
        Retry.retryWaitUntil (httpTime (options http)) (clockNow + milliseconds * 1000000)
        won <- atomically (tryPutTMVar answered False)
        when won (throwTo caller (HttpFailure (TransportError Code.TransportUnavailable "HTTP headers deadline expired" Nothing Nothing) True Nothing))
  tracedWithAsync timer $ \watcher ->
    ( do
        link watcher
        bracket (restore (open http asked)) responseClose $ \response -> do
          won <- atomically (tryPutTMVar answered True)
          cancel watcher
          unless won (throwIO (HttpFailure (TransportError Code.TransportUnavailable "HTTP headers deadline expired" Nothing Nothing) True Nothing))
          restore (consume response)
    )
      `catch` \problem@(ExceptionInLinkedThread source exception) ->
        if asyncThreadId source == asyncThreadId watcher then throwIO exception else throwIO problem

report :: Http -> IO value -> IO value
report http action =
  Lifetime.run (lifetime http) (Transport.ownAction (transport http) action)
    `catches` [ Handler (\problem -> Transport.raiseTransportError (transport http) (failure problem)),
                Handler
                  ( \(_ :: HttpException) ->
                      Transport.raiseTransportError
                        (transport http)
                        (TransportError Code.TransportUnavailable "HTTP response could not be read" Nothing Nothing)
                  ),
                Handler (Transport.raiseTransportError (transport http))
              ]

-- | The media type an upload's form is sent as, which its boundary follows.
formMediaType :: Bytes.ByteString
formMediaType = "multipart/form-data"

jsonBody :: (ToJSON requestBodyType) => HttpRoute requestBodyType answer -> requestBodyType -> IO RequestBody
jsonBody route payload = case routeRequestMediaType route of
  Nothing -> pure (RequestBodyBS Bytes.empty)
  Just media | media == "application/json" || "+json" `Bytes.isSuffixOf` media -> either (\unwritten -> throwIO (TransportError Code.TransportError unwritten Nothing Nothing)) (pure . RequestBodyLBS) (wireJson payload)
  _ -> throwIO (TransportError Code.TransportBadRequest "HTTP route requires a non-JSON body" Nothing Nothing)

json :: (ToJSON requestBodyType, FromJSON answer) => Http -> HttpRoute requestBodyType answer -> Maybe Text -> Resend -> requestBodyType -> IO answer
json http route override resend payload = report http $ do
  trace <- Telemetry.outgoingHeaders
  exchange http route [] [] (jsonBody route payload) Nothing override resend trace [] (readJson route)

-- | A JSON answer, read whole and checked against its route's schema.
readJson :: (FromJSON answer) => HttpRoute requestBodyType answer -> Response BodyReader -> IO answer
readJson route response = Bytes.concat <$> brConsume (responseBody response) >>= readAnswer route

-- | One request carrying the token given, as an agent's naming request is
-- (contract/TRANSPORT-HTTP.md § An agent's sign-in): not sent again for want
-- of an answer, and its token neither renewed nor quarantined when refused.
jsonOnce :: (FromJSON answer) => Http -> HttpRoute () answer -> Text -> IO answer
jsonOnce http route token = report http $ do
  trace <- Telemetry.outgoingHeaders
  asked <- request http route [] [] (Just token) trace (RequestBodyBS Bytes.empty)
  deadline http (Settings.httpRequestTimeoutMs (httpTiming (options http))) $
    bracket (open http asked) responseClose $ \response ->
      if statusCode (responseStatus response) == routeStatus route
        then Bytes.concat <$> brConsume (responseBody response) >>= readAnswer route
        else refusal http response >>= throwIO

-- | An address under the base URL that opens one file of a resource, made of a
-- media token asked for that file
-- (contract/TRANSPORT-HTTP.md § An address that opens one file).
mediaUrl :: Http -> ResourceId -> Text -> IO MediaUrl
mediaUrl http resource checksum = report http $ do
  trace <- Telemetry.outgoingHeaders
  let asked = MediaTokenRequest {mediaTokenRequestResourceId = resource, mediaTokenRequestChecksum = checksum}
  minted <- exchange http CreateMediaToken [] [] (jsonBody CreateMediaToken asked) Nothing Nothing AsTheRuleSays trace [] (readJson CreateMediaToken)
  opened <- pathOf GetResourceRepresentationWithMediaToken [OfResource resource]
  let query = renderQuery True [(queryChecksum, Just (encodeUtf8 checksum)), (queryMediaToken, Just (encodeUtf8 (mediaTokenResponseToken minted)))]
  pure MediaUrl {mediaUrlUrl = Transport.baseUrl (transport http) <> opened <> decodeUtf8 query, mediaUrlExpiresInSeconds = mediaTokenResponseExpiresInSeconds minted}

readAnswer :: (FromJSON answer) => HttpRoute request answer -> Bytes.ByteString -> IO answer
readAnswer route bytes = do
  let reject issue =
        throwIO
          ( HttpFailure
              ( TransportError
                  Code.TransportError
                  ("HTTP answer is not its declared schema: " <> said issue)
                  (Just (routeStatus route))
                  Nothing
              )
              False
              Nothing
          )
  case Json.readJson bytes of
    Left _ -> reject Required.undecoded
    Right value -> case Required.faultHttp (routeName route) value of
      Just issue -> reject issue
      Nothing -> case fromJSON value of
        Error _ -> reject Required.undecoded
        Success answer -> pure answer

emit :: Http -> BusFrame -> IO (Maybe Integer)
emit http frame = Telemetry.sending frame $ do
  -- Written in the emit's span: in the trace its request is sent with.
  trace <- Telemetry.outgoingHeaders
  BusLog.frame (logger http) ServiceTelemetryLogLinesBusOpsItemEMIT frame (Telemetry.sentTrace trace)
  key <- UUID.toText <$> httpNewId (options http)
  let body =
        BusEmitRequest {busEmitRequestChannel = (busFrameChannel frame), busEmitRequestClientId = (Just (clientId http)), busEmitRequestCorrelationId = (busFrameCorrelationId frame), busEmitRequestPayload = (BusEmitRequestPayload (busFramePayloadAdditionalProperties (busFramePayload frame))), busEmitRequestScope = (busFrameScope frame)}
      sending = exchange http EmitOnBus [] [] (jsonBody EmitOnBus body) (Just key) Nothing AsTheRuleSays trace [] $ \response -> do
        let count = do
              bytes <- deadline http Timing.emitTimeoutMs (Bytes.concat <$> brConsume (responseBody response))
              pure $ either (const Nothing) busEmitAcceptedSubscribers (Json.readJson bytes)
        count `catch` (\(_ :: HttpFailure) -> pure Nothing) `catch` (\(_ :: HttpException) -> pure Nothing)
  Lifetime.run (lifetime http) (Transport.ownAction (transport http) sending)
    `catch` (\problem -> throwIO (failure problem))

-- | Whether a response refused the credential it was sent with: a status
-- read as the transport's unauthorized code, or a limit's refusal whose status
-- and LimitRefusal code are one that is unauthorized too.
wireRefusesCredential :: Int -> Maybe Value -> Bool
wireRefusesCredential status body = Code.transportCodeFromStatus status == Code.TransportUnauthorized || any refuses Code.limitRefusalTransportCodes
  where
    refuses (limited, code, Code.TransportUnauthorized) = status == limited && maybe False (names code) body
    refuses _ = False
    names code value = case fromJSON value of
      Success stated -> limitRefusalCodeText (limitRefusalCode stated) == code
      Error _ -> False
