{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.StreamFrame (ReadFrame (..), readFrame, notAFrame) where

import Data.Aeson (Result (..), Value (..), fromJSON)
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..))
import Xynolog.Internal.Generated.FaultSaid (faultSaid)
import Xynolog.Internal.ReadJson (readStreamLine)
import Xynolog.Internal.Required (faultOf, undecoded)
import Xynolog.Types (BusFrame, Fault (..), FrameRefusal (..), FrameRefusalReason (..))

data ReadFrame = Accepted BusFrame | Refused FrameRefusal | Rejected Fault deriving (Eq, Show)

-- | A frame BusFrame allows whose line holds a number past the greatest
-- double is refused for the first the line holds, @malformed@. A refusal
-- whose payload holds one carries no payload, since none can be given as it
-- came.
readFrame :: Text -> ReadFrame
readFrame text = case readStreamLine (encodeUtf8 text) of
  Left _ -> Rejected undecoded
  Right (value, past) -> framed value past

framed :: Value -> [[Text]] -> ReadFrame
framed value past = case faultOf "BusFrame" value of
  Just issue -> refuse value issue
  Nothing -> case fromJSON value of
    Error _ -> refuse value undecoded
    Success frame -> case past of
      way : _ -> refuse value (Fault (Text.intercalate "." way) FrameRefusalReasonMalformed)
      [] -> Accepted frame
  where
    nonempty (Just (String member)) | not (Text.null member) = Just member
    nonempty _ = Nothing
    refuse (Object fields) issue
      | Just channel <- nonempty (KM.lookup "channel" fields),
        Just scope <- readScope (KM.lookup "scope" fields) =
          Refused
            ( FrameRefusal
                { frameRefusalChannel = channel,
                  frameRefusalMember = faultMember issue,
                  frameRefusalReason = faultReason issue,
                  frameRefusalPayload = if any ((== ["payload"]) . take 1) past then Nothing else KM.lookup "payload" fields,
                  frameRefusalScope = scope,
                  frameRefusalCorrelationId = nonempty (KM.lookup "correlationId" fields)
                }
            )
    refuse _ issue = Rejected issue
    readScope Nothing = Just Nothing
    readScope (Just scope) = case fromJSON scope of Error _ -> Nothing; Success held -> Just (Just held)

-- | What the transport's failure report is told of a line that is no frame.
notAFrame :: Fault -> TransportError
notAFrame issue = TransportError Code.TransportError ("the stream carried what is not a frame: " <> faultSaid issue) Nothing Nothing
