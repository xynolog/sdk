{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.StreamFrame (ReadFrame (..), readFrame) where

import Data.Aeson (Result (..), Value (..), eitherDecodeStrict', fromJSON)
import Data.Aeson.Decoding.Text (textToTokens)
import Data.Aeson.Decoding.Tokens (Number (..), TkArray (..), TkRecord (..), Tokens (..))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Scientific (Scientific)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import Xynolog.Internal.Codec (pastDoubles)
import Xynolog.Internal.Required (faultOf, undecoded)
import Xynolog.Types (BusFrame, Fault (..), FrameRefusal (..), FrameRefusalReason (..))

data ReadFrame = Accepted BusFrame | Refused FrameRefusal | Rejected Fault deriving (Eq, Show)

-- | A frame BusFrame allows whose line holds a number past the greatest
-- double is refused for the first the line holds, @malformed@. A refusal
-- whose payload holds one carries no payload, since none can be given as it
-- came.
readFrame :: Text -> ReadFrame
readFrame text = case eitherDecodeStrict' (encodeUtf8 text) of
  Left _ -> Rejected undecoded
  Right value -> case faultOf "BusFrame" value of
    Just issue -> refuse value issue
    Nothing -> case fromJSON value of
      Error _ -> refuse value undecoded
      Success frame -> case past of
        way : _ -> refuse value (Fault (Text.intercalate "." way) FrameRefusalReasonMalformed)
        [] -> Accepted frame
  where
    past = waysPastDoubles text
    nonempty (Just (String value)) | not (Text.null value) = Just value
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
    readScope (Just value) = case fromJSON value of Error _ -> Nothing; Success scope -> Just (Just scope)

-- | The way to each number of a line aeson decoded whose double is infinite,
-- in the order the line holds them: the names of the members it is within,
-- an array adding no step. aeson's objects keep no order, so the line's
-- tokens are read.
waysPastDoubles :: Text -> [[Text]]
waysPastDoubles = within (const []) [] . textToTokens
  where
    within :: (rest -> [[Text]]) -> [Text] -> Tokens rest failure -> [[Text]]
    within next way tokens = case tokens of
      TkLit _ rest -> next rest
      TkText _ rest -> next rest
      TkNumber number rest -> [reverse way | pastDoubles (held number)] ++ next rest
      TkArrayOpen items -> item next way items
      TkRecordOpen members -> member next way members
      -- The line decoded: its tokens hold no error.
      TkErr _ -> []
    item :: (rest -> [[Text]]) -> [Text] -> TkArray rest failure -> [[Text]]
    item next way items = case items of
      TkItem tokens -> within (item next way) way tokens
      TkArrayEnd rest -> next rest
      TkArrayErr _ -> []
    member :: (rest -> [[Text]]) -> [Text] -> TkRecord rest failure -> [[Text]]
    member next way members = case members of
      TkPair name tokens -> within (member next way) (Key.toText name : way) tokens
      TkRecordEnd rest -> next rest
      TkRecordErr _ -> []
    held :: Number -> Scientific
    held (NumInteger integer) = fromInteger integer
    held (NumDecimal decimal) = decimal
    held (NumScientific scientific) = scientific
