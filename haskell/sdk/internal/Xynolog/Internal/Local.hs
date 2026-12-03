{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Local (signal, signalWithCorrelation, events) where

import Control.Concurrent.STM (STM, throwSTM)
import Data.Aeson (Value (..))
import Data.Text (Text)
import Data.Text qualified as T
import Streaming (Of, Stream)
import Streaming.Prelude qualified as Stream
import Xynolog.Channels
import Xynolog.ErrorCodes qualified as Codes
import Xynolog.Errors (TransportError (..))
import Xynolog.Internal.Bus (Heard, decoded)
import Xynolog.Internal.Transport qualified as Local
import Xynolog.Types (BusFrame (..), BusFramePayload (..), ResourceId)
import Xynolog.WireJson (wireJson)

scopeOf :: ScopeArg scope -> Maybe ResourceId
scopeOf NoScope = Nothing
scopeOf (InScope resource) = Just resource

signal :: Local.EventBus -> Channel scope payload -> payload -> ScopeArg scope -> STM ()
signal bus channel payload scope = signalWithCorrelation bus channel payload scope Nothing

signalWithCorrelation :: Local.EventBus -> Channel scope payload -> payload -> ScopeArg scope -> Maybe Text -> STM ()
signalWithCorrelation bus channel payload scope correlation = case encodePayload channel payload of
  Object fields -> case (decodePayload channel (Object fields), wireJson (Object fields)) of
    (Left reason, _) -> invalid (T.pack reason)
    (_, Left refusal) -> invalid refusal
    (Right _, Right _) -> Local.localSTM bus (Local.Frame (BusFrame (channelName channel) correlation (BusFramePayload fields) (scopeOf scope)) Nothing)
  _ -> invalid "local payload is not an object"
  where
    invalid :: Text -> STM ()
    invalid reason = throwSTM (TransportError Codes.TransportError reason Nothing Nothing)

events ::
  Local.EventBus ->
  Channel scope payload ->
  ScopeArg scope ->
  (Stream (Of (Heard payload)) IO () -> IO result) ->
  IO result
events bus channel scope consume = Local.events bus (channelName channel) $ \frames ->
  consume (Stream.map (decoded channel) (Stream.filter matches frames))
  where
    matches frame = maybe True (\resource -> Local.carriedScope frame == Just resource) (scopeOf scope)
