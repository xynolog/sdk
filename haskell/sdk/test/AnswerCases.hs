{-# LANGUAGE OverloadedStrings #-}

module AnswerCases (answerCases) where

import Control.Concurrent.STM
import Control.Exception (AsyncException (UserInterrupt), Exception (..), bracket, throwIO, try)
import Control.Monad (forM_, unless)
import Data.Aeson (FromJSON, Result (..), ToJSON, fromJSON, toJSON)
import Data.Aeson.KeyMap qualified as KM
import Data.Foldable (find)
import Data.IORef (newIORef, readIORef, writeIORef)
import Data.Maybe (fromMaybe, isJust)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types (BusFrame (..), BusFramePayload (..), CommandError (..))

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

-- | An error of the handler's language's own, which says its message and nothing else.
newtype Raised = Raised Text deriving (Show)

instance Exception Raised where
  displayException (Raised message) = Text.unpack message

-- | Every case of bus/answer-cases.json: the frame its transport carried on the operation's request
-- channel, read as that channel's by 'Bus.heard' and handed to 'Bus.answer' with a handler that does what
-- the case says, sends what the case says, and nothing else. Beside them, what no case can state: an
-- asynchronous exception is thrown on and never answered, and a failed send fails the answer.
answerCases :: FilePath -> IO ()
answerCases protocol = do
  cases <- ProtocolData.busAnswerCasesTableCases <$> ProtocolData.busAnswerCases protocol
  require "answer-cases.json states no case" (not (null cases))
  forM_ cases answerCase
  asynchronousThrownOn
  failedSendFails
  putStrLn "PASS every shared answer case, an asynchronous exception thrown on and a failed send failing the answer"

-- | A value of a table's own type, read as the SDK's type of the same JSON.
asSdk :: (ToJSON stated, FromJSON value) => String -> stated -> IO value
asSdk why stated = case fromJSON (toJSON stated) of
  Success value -> pure value
  Error problem -> ioError (userError (why <> ": " <> problem))

answerCase :: ProtocolData.BusAnswerCasesCasesItem -> IO ()
answerCase row = do
  let why = Text.unpack (ProtocolData.busAnswerCasesCasesItemWhy row)
      name = ProtocolData.busAnswerCasesOperationNameText (ProtocolData.busAnswerCasesCasesItemOperation row)
  frame <- asSdk why (ProtocolData.busAnswerCasesCasesItemFrame row) :: IO BusFrame
  let sends = maybe [] (pure . toJSON) (ProtocolData.busAnswerCasesCasesItemSends row)
      requestOf (SomeOperation operation) = let (asked, _, _) = operationChannels operation in channelName asked == name
  case find requestOf allOperations of
    Nothing -> ioError (userError (why <> ": no operation is " <> Text.unpack name))
    Just (SomeOperation operation) -> do
      let (asked, result, _) = operationChannels operation
      handling <- traverse (handlingOf why result) (ProtocolData.busAnswerCasesCasesItemHandled row)
      called <- newIORef False
      sent <- sending $ \bus ->
        Bus.answer bus operation (Bus.heard asked (Transport.Arrived (Transport.Frame frame Nothing))) $ \_ -> do
          writeIORef called True
          fromMaybe (pure (Left (CommandError Nothing "no handler was to be called" Nothing))) handling
      handed <- readIORef called
      require (why <> ": the handler was handed " <> (if handed then "a refusal" else "no request")) (handed == isJust handling)
      require (why <> ": sent " <> show (map toJSON sent)) (map toJSON sent == sends)

-- | What the handler does when it is handed the request, as the case's @handled@ says.
handlingOf :: String -> Channel scope output -> ProtocolData.BusAnswerCasesHandled -> IO (IO (Either CommandError output))
handlingOf why result handled = case handled of
  ProtocolData.BusAnswerCasesHandledAnswers answered -> either (ioError . userError . ((why <> ": ") <>)) (pure . pure . Right) (decodePayload result (ProtocolData.busAnswerCasesAnswersAnswers answered))
  ProtocolData.BusAnswerCasesHandledFails failed -> case fromJSON (ProtocolData.busAnswerCasesFailsFails failed) of
    Success commandError -> pure (pure (Left commandError))
    Error problem -> ioError (userError (why <> ": " <> problem))
  ProtocolData.BusAnswerCasesHandledRaises raised -> pure (throwIO (Raised (ProtocolData.busAnswerCasesRaisesRaises raised)))

-- | A transport over no wire that receives every channel and sends with @send@, and a bus over it.
rig :: (BusFrame -> IO (Maybe Integer)) -> (Bus.Bus -> IO result) -> IO result
rig send action =
  bracket
    (Transport.newTransport (Transport.TransportOptions "local://answer-cases" (Set.fromList channelNames) send (pure ())))
    (Transport.dispose . fst)
    $ \(transport, input) -> do
      Transport.setState input Transport.ConnectionStateConnecting
      Transport.setState input Transport.ConnectionStateOpen
      action (Bus.newBus (Bus.BusOptions (pure 0) (const (atomically retry)) (pure "c-1")) Settings.protocolClientTiming transport)

-- | What @action@ sent, in the order it sent it.
sending :: (Bus.Bus -> IO ()) -> IO [BusFrame]
sending action = do
  sent <- newTVarIO []
  rig (\frame -> atomically (modifyTVar' sent (<> [frame])) >> pure Nothing) action
  readTVarIO sent

limitsRequest :: Transport.Carried
limitsRequest = Transport.Arrived (Transport.Frame (BusFrame (channelName GatherLimitsRequested) (Just "c-1") (BusFramePayload KM.empty) Nothing) Nothing)

asynchronousThrownOn :: IO ()
asynchronousThrownOn = do
  outcome <- newIORef Nothing
  sent <- sending $ \bus -> do
    thrown <- try (Bus.answer bus GatherLimitsRequestedOperation (Bus.heard GatherLimitsRequested limitsRequest) (\_ -> throwIO UserInterrupt))
    writeIORef outcome (Just thrown)
  thrown <- readIORef outcome
  require "an asynchronous exception the handler threw was not thrown on" (thrown == Just (Left UserInterrupt))
  require "an asynchronous exception the handler threw was answered" (null sent)

failedSendFails :: IO ()
failedSendFails = do
  let down = TransportError Code.TransportError "the wire is down" Nothing Nothing
      refused = Transport.Arrived (Transport.Frame (BusFrame (channelName BrowseResourceRequested) (Just "c-1") (BusFramePayload KM.empty) Nothing) Nothing)
  rig (\_ -> throwIO down) $ \bus -> do
    handled <- try (Bus.answer bus GatherLimitsRequestedOperation (Bus.heard GatherLimitsRequested limitsRequest) (\_ -> pure (Left (CommandError Nothing "the engine is unreachable" Nothing))))
    require "a request's answer whose send failed did not fail with its error" (handled == Left down)
    answeredRefusal <- try (Bus.answer bus BrowseResourceRequestedOperation (Bus.heard BrowseResourceRequested refused) (\_ -> ioError (userError "a refusal was handed to the handler")))
    require "a refusal's answer whose send failed did not fail with its error" (answeredRefusal == Left down)
