module Xynolog.Client (Client, CachePersistence (..), newClient, fromHttp, keepIn, baseUrl, transport, content, wire, bus, frame, bind, beckon, browse, gather, match, mark, yield, job, conversation, auth, system, state, dispose) where

import Control.Concurrent.STM
import Control.Exception (bracketOnError, finally, onException)
import Control.Monad (unless, when)
import Data.List (sort)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.UUID.Types qualified as UUID
import Xynolog.Auth (AuthNamespace, newAuth)
import Xynolog.Beckon (BeckonNamespace, newBeckon)
import Xynolog.Bind (BindNamespace, newBind)
import Xynolog.Bus qualified as Bus
import Xynolog.Content qualified as Content
import Xynolog.Conversation (ConversationNamespace, newConversation)
import Xynolog.EventBus qualified as Local
import Xynolog.Frame (FrameNamespace, newFrame)
import Xynolog.Gateway (GatewayOperations)
import Xynolog.Http qualified as Http
import Xynolog.Internal.Browse qualified as Browse
import Xynolog.Internal.Coupled qualified as Coupled
import Xynolog.Internal.Delegation qualified as Delegation
import Xynolog.Internal.Gather qualified as Gather
import Xynolog.Internal.Generated.TimingSettings (settingsOf)
import Xynolog.Internal.Http (checked)
import Xynolog.Internal.Job (JobNamespace, newJob)
import Xynolog.Internal.Kept (lastEventIdKey)
import Xynolog.Internal.Mark qualified as Mark
import Xynolog.Internal.Match qualified as Match
import Xynolog.Internal.Persistence (CachePersistence (..))
import Xynolog.Internal.Refresh qualified as Refresh
import Xynolog.Internal.Worker.Roster qualified as Roster
import Xynolog.Internal.Yield qualified as Yield
import Xynolog.Retry qualified as Retry
import Xynolog.StateValue (StateValue)
import Xynolog.System (SystemNamespace, newSystem)
import Xynolog.Timing.Settings qualified as Timing
import Xynolog.Transport qualified as Transport
import Xynolog.Types (ResourceId)

-- | What a client keeps: nothing yet, one person's things, or nothing more
-- once it is disposed.
data Keeping = Unkept | Keeping Coupled.Coupled | Ended

data Client = Client
  { clientCarrier :: Transport.Transport,
    clientContent :: Content.ContentTransport,
    clientWire :: Bus.Bus,
    clientLocal :: Local.EventBus,
    clientFrame :: FrameNamespace,
    clientBind :: BindNamespace,
    clientBeckon :: BeckonNamespace,
    clientBrowse :: Browse.BrowseNamespace,
    clientGather :: Gather.GatherNamespace,
    clientMatch :: Match.MatchNamespace,
    clientMark :: Mark.MarkNamespace,
    clientYield :: Yield.YieldNamespace,
    clientFollower :: Delegation.Follower,
    clientRefresh :: Refresh.Refresher,
    clientRoster :: Roster.Roster,
    clientJob :: JobNamespace,
    clientConversation :: ConversationNamespace,
    clientAuth :: Maybe AuthNamespace,
    clientSystem :: Maybe SystemNamespace,
    clientKeeping :: TVar Keeping,
    -- | The places kept, where the stream begins each scope it holds no place in.
    clientPlaces :: TVar (Map.Map ResourceId Text),
    clientDisconnect :: IO ()
  }

-- | A client given a CachePersistence keeps from construction on.
--
-- It takes the TransportTiming its transport was made with, though no part of
-- a client reads a transport row: the record fills only the transport rows of
-- the settings Delegation and Refresh are given, and they read client rows
-- alone. The client built the default record here until every maker took the
-- caller's; the record stays so that a transport row a client comes to read
-- is the caller's from the start.
newClient :: Transport.Transport -> Content.ContentTransport -> Maybe GatewayOperations -> Bus.BusOptions -> Timing.ClientTiming -> Timing.TransportTiming -> Maybe CachePersistence -> IO Client
newClient carrier contents gateway options timing transportTiming persistence = do
  keeping <- newTVarIO Unkept
  places <- newTVarIO Map.empty
  made <- construct carrier contents gateway options timing transportTiming keeping places
  mapM_ (keepIn made) persistence `onException` dispose made
  pure made

construct ::
  Transport.Transport ->
  Content.ContentTransport ->
  Maybe GatewayOperations ->
  Bus.BusOptions ->
  Timing.ClientTiming ->
  Timing.TransportTiming ->
  TVar Keeping ->
  TVar (Map.Map ResourceId Text) ->
  IO Client
construct carrier contents gateway options timing transportTiming keeping places =
  bracketOnError Local.newEventBus Local.closeEventBus $ \local ->
    bracketOnError (Transport.bridgeInto carrier local) id $ \disconnect -> do
      let typed = Bus.newBus options timing carrier
          settings = settingsOf timing transportTiming
      bracketOnError (Delegation.newFollower typed local carrier options settings) Delegation.dispose $ \follower ->
        bracketOnError (Browse.newBrowse typed local carrier contents options) Browse.dispose $ \browseQueries ->
          bracketOnError (Gather.newGather typed carrier options) Gather.dispose $ \gatherQueries ->
            bracketOnError (Match.newMatch typed local options) Match.dispose $ \matchQueries -> do
              let controls = Browse.controls browseQueries ++ Gather.controls gatherQueries ++ Match.controls matchQueries
              unless (sort (map fst controls) == [minBound .. maxBound]) (ioError (userError "the client does not own every refresh-table query exactly once"))
              bracketOnError (Refresh.newRefresher local carrier options settings controls) Refresh.dispose $ \refresher -> do
                roster <- Roster.newRoster carrier typed options (Timing.jobAskAgainMs timing)
                pure
                  ( Client
                      carrier
                      contents
                      typed
                      local
                      (newFrame typed)
                      (newBind typed local)
                      (newBeckon typed local)
                      browseQueries
                      gatherQueries
                      matchQueries
                      (Mark.newMark typed local follower)
                      (Yield.newYield typed local contents follower)
                      follower
                      refresher
                      roster
                      (newJob typed local roster)
                      (newConversation typed)
                      (newAuth <$> gateway)
                      (newSystem <$> gateway)
                      keeping
                      places
                      disconnect
                  )

-- | The client's stream begins each scope it holds no place in where the
-- places kept say, and notes each place it reaches for them: these replace
-- the options' own place actions.
fromHttp :: Http.HttpOptions -> Timing.ClientTiming -> Maybe CachePersistence -> IO Client
fromHttp options timing persistence = do
  _ <- checked timing
  keeping <- newTVarIO Unkept
  places <- newTVarIO Map.empty
  let noted scope identity =
        readTVarIO keeping >>= \kept -> case kept of
          Keeping coupled -> Coupled.savePosition coupled scope identity
          _ -> pure ()
      actual = options {Http.httpLoadPositions = readTVarIO places, Http.httpSavePosition = noted}
  http <- Http.newHttpTransport actual
  let time = Http.httpTime options
      busOptions = Bus.BusOptions (Retry.retryNow time) (Retry.retryWaitUntil time) (UUID.toText <$> Http.httpNewId options)
  made <-
    construct (Http.transport http) (Http.content http) (Just (Http.gateway http)) busOptions timing (Http.httpTiming options) keeping places
      `onException` Http.dispose http
  mapM_ (keepIn made) persistence `onException` dispose made
  pure made

-- | A client that keeps nothing keeps its persisted queries' values, and its
-- stream's places beside them, in @persistence@ from now on: each begins
-- with what was kept, and the stream begins each scope it holds no place in
-- where the places kept say. A place is written with the caches' writes, and
-- only while what the client keeps is at rest. A client that keeps already,
-- or is disposed, is left as it is.
keepIn :: Client -> CachePersistence -> IO ()
keepIn client persistence = do
  coupled <- Coupled.newCoupled (cacheStorage persistence) (lastEventIdKey (cacheKbId persistence) (cachePersonKey persistence))
  begun <- atomically $ do
    current <- readTVar (clientKeeping client)
    case current of
      Unkept -> writeTVar (clientKeeping client) (Keeping coupled) >> pure True
      _ -> pure False
  when begun $ do
    Coupled.start
      coupled
      (Browse.persistencePending (clientBrowse client))
      ((||) <$> Browse.fetching (clientBrowse client) <*> Refresh.owes (clientRefresh client))
    Coupled.loadPositions coupled >>= atomically . writeTVar (clientPlaces client)
    Browse.keepIn (clientBrowse client) persistence coupled

baseUrl :: Client -> Text
baseUrl = Transport.baseUrl . transport

transport :: Client -> Transport.Transport
transport Client {clientCarrier = value} = value

content :: Client -> Content.ContentTransport
content Client {clientContent = value} = value

wire :: Client -> Bus.Bus
wire Client {clientWire = value} = value

bus :: Client -> Local.EventBus
bus Client {clientLocal = value} = value

frame :: Client -> FrameNamespace
frame Client {clientFrame = value} = value

bind :: Client -> BindNamespace
bind Client {clientBind = value} = value

beckon :: Client -> BeckonNamespace
beckon Client {clientBeckon = value} = value

browse :: Client -> Browse.BrowseNamespace
browse Client {clientBrowse = value} = value

gather :: Client -> Gather.GatherNamespace
gather Client {clientGather = value} = value

match :: Client -> Match.MatchNamespace
match Client {clientMatch = value} = value

mark :: Client -> Mark.MarkNamespace
mark Client {clientMark = value} = value

yield :: Client -> Yield.YieldNamespace
yield Client {clientYield = value} = value

job :: Client -> JobNamespace
job Client {clientJob = value} = value

conversation :: Client -> ConversationNamespace
conversation Client {clientConversation = value} = value

auth :: Client -> Maybe AuthNamespace
auth Client {clientAuth = value} = value

system :: Client -> Maybe SystemNamespace
system Client {clientSystem = value} = value

state :: Client -> StateValue Transport.ConnectionState
state = Transport.state . transport

-- | The places' gate is read first, before what it reads is disposed.
dispose :: Client -> IO ()
dispose client = do
  kept <- atomically (readTVar (clientKeeping client) <* writeTVar (clientKeeping client) Ended)
  (case kept of Keeping coupled -> Coupled.dispose coupled; _ -> pure ())
    `finally` Delegation.dispose (clientFollower client)
    `finally` Refresh.dispose (clientRefresh client)
    `finally` ( Browse.dispose (browse client)
                  `finally` Gather.dispose (gather client)
                  `finally` Match.dispose (match client)
                  `finally` Transport.dispose (transport client)
                  -- What waits for the end of an attempt sees the transport close,
                  -- and leaves that end to the worker's next client.
                  `finally` Roster.dispose (clientRoster client)
              )
    `finally` ( Content.dispose (content client)
                  `finally` (clientDisconnect client `finally` Local.closeEventBus (bus client))
              )
