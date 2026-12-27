-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConformanceStep (ConformanceStep (..), ConformanceStepAbandon (..), ConformanceStepBackend (..), ConformanceStepBackendBackend (..), conformanceStepBackendBackendText, ConformanceStepBackendTurnedAway (..), ConformanceStepBackendTurnedAwayObject (..), ConformanceStepBackendTurnedAwayRefused (..), conformanceStepBackendTurnedAwayRefusedText, ConformanceStepCarried (..), ConformanceStepClaimed (..), ConformanceStepClosed (..), ConformanceStepCompletes (..), ConformanceStepDriver (..), ConformanceStepError (..), ConformanceStepFetches (..), ConformanceStepFetchesFetchesItem (..), ConformanceStepFrame (..), ConformanceStepFrames (..), ConformanceStepHolds (..), ConformanceStepLeave (..), ConformanceStepLet (..), ConformanceStepObserve (..), ConformanceStepObserveObserve (..), ConformanceStepProgress (..), ConformanceStepQuiet (..), ConformanceStepReaches (..), ConformanceStepRefused (..), ConformanceStepScopes (..), ConformanceStepSettles (..), ConformanceStepSettlesAbandoned (..), ConformanceStepSignalled (..), ConformanceStepStalled (..), ConformanceStepState (..), ConformanceStepStays (..), ConformanceStepWire (..), ConformanceStepWireAt (..), conformanceStepWireAtText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConformanceBusFetch
import Xynolog.Internal.Generated.Models.ConformanceHttpFetch
import Xynolog.Internal.Generated.Models.ConnectionState
import Xynolog.Internal.Generated.Models.HttpStatus
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConformanceStep = ConformanceStepLet ConformanceStepLet | ConformanceStepDriver ConformanceStepDriver | ConformanceStepAbandon ConformanceStepAbandon | ConformanceStepSettles ConformanceStepSettles | ConformanceStepWire ConformanceStepWire | ConformanceStepCarried ConformanceStepCarried | ConformanceStepClosed ConformanceStepClosed | ConformanceStepProgress ConformanceStepProgress | ConformanceStepState ConformanceStepState | ConformanceStepStays ConformanceStepStays | ConformanceStepFrame ConformanceStepFrame | ConformanceStepFrames ConformanceStepFrames | ConformanceStepError ConformanceStepError | ConformanceStepBackend ConformanceStepBackend | ConformanceStepQuiet ConformanceStepQuiet | ConformanceStepObserve ConformanceStepObserve | ConformanceStepLeave ConformanceStepLeave | ConformanceStepReaches ConformanceStepReaches | ConformanceStepHolds ConformanceStepHolds | ConformanceStepCompletes ConformanceStepCompletes | ConformanceStepConformanceBusFetch ConformanceBusFetch | ConformanceStepConformanceHttpFetch ConformanceHttpFetch | ConformanceStepFetches ConformanceStepFetches | ConformanceStepScopes ConformanceStepScopes | ConformanceStepClaimed ConformanceStepClaimed | ConformanceStepRefused ConformanceStepRefused | ConformanceStepSignalled ConformanceStepSignalled | ConformanceStepStalled ConformanceStepStalled deriving (Eq, Show)

instance FromJSON ConformanceStep where parseJSON = checked "ConformanceStep" $ \value -> readMember "ConformanceStep" [([Signature {signatureKind = ObjectKind, signatureRequired = ["let"], signatureAllowed = Just ["let"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepLet <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["driver"], signatureAllowed = Just ["driver", "with", "returns", "fails", "as"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepDriver <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["abandon"], signatureAllowed = Just ["abandon"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepAbandon <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["settles"], signatureAllowed = Just ["settles", "returns", "fails", "abandoned"], signatureFixed = [("abandoned", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepSettles <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["wire"], signatureAllowed = Just ["wire", "at", "status", "params", "body", "token", "headers", "answer", "as", "follows", "waited"], signatureFixed = [("at", [String "arrival", String "answer", String "live"])], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepWire <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["carried", "is"], signatureAllowed = Just ["carried", "is"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepCarried <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["closed"], signatureAllowed = Just ["closed"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepClosed <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["progress"], signatureAllowed = Just ["progress"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepProgress <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["state"], signatureAllowed = Just ["state"], signatureFixed = [("state", [String "initial", String "connecting", String "open", String "reconnecting", String "degraded", String "unauthenticated", String "closed"])], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepState <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["stays"], signatureAllowed = Just ["stays"], signatureFixed = [("stays", [String "initial", String "connecting", String "open", String "reconnecting", String "degraded", String "unauthenticated", String "closed"])], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepStays <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["frame", "is"], signatureAllowed = Just ["frame", "is"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepFrame <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["frames", "count"], signatureAllowed = Just ["frames", "count"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepFrames <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["error"], signatureAllowed = Just ["error"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepError <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["backend"], signatureAllowed = Just ["backend", "with", "turnedAway"], signatureFixed = [("backend", [String "listen", String "emit", String "record", String "content", String "description", String "annotations", String "representation", String "conversation", String "conversation-run", String "uploaded", String "added", String "address-opened", String "refuse", String "unanswered", String "answer-lost", String "hold", String "release", String "rechunk", String "carry", String "cut", String "down", String "up", String "archivist"])], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepBackend <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["quiet"], signatureAllowed = Just ["quiet"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepQuiet <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["observe", "as"], signatureAllowed = Just ["observe", "as"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepObserve <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["leave"], signatureAllowed = Just ["leave"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepLeave <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["reaches", "state"], signatureAllowed = Just ["reaches", "state"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepReaches <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["holds", "state"], signatureAllowed = Just ["holds", "state"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepHolds <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["completes"], signatureAllowed = Just ["completes"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepCompletes <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fetch", "as"], signatureAllowed = Just ["fetch", "payload", "as"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepConformanceBusFetch <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fetch"], signatureAllowed = Just ["fetch", "params", "status"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepConformanceHttpFetch <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fetches"], signatureAllowed = Just ["fetches"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepFetches <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["scopes"], signatureAllowed = Just ["scopes"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepScopes <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["claimed"], signatureAllowed = Just ["claimed"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepClaimed <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["refused"], signatureAllowed = Just ["refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepRefused <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["signalled"], signatureAllowed = Just ["signalled"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepSignalled <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["stalled"], signatureAllowed = Just ["stalled"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepStalled <$> parseJSON value)] value

instance ToJSON ConformanceStep where
  toJSON (ConformanceStepLet value) = toJSON value
  toJSON (ConformanceStepDriver value) = toJSON value
  toJSON (ConformanceStepAbandon value) = toJSON value
  toJSON (ConformanceStepSettles value) = toJSON value
  toJSON (ConformanceStepWire value) = toJSON value
  toJSON (ConformanceStepCarried value) = toJSON value
  toJSON (ConformanceStepClosed value) = toJSON value
  toJSON (ConformanceStepProgress value) = toJSON value
  toJSON (ConformanceStepState value) = toJSON value
  toJSON (ConformanceStepStays value) = toJSON value
  toJSON (ConformanceStepFrame value) = toJSON value
  toJSON (ConformanceStepFrames value) = toJSON value
  toJSON (ConformanceStepError value) = toJSON value
  toJSON (ConformanceStepBackend value) = toJSON value
  toJSON (ConformanceStepQuiet value) = toJSON value
  toJSON (ConformanceStepObserve value) = toJSON value
  toJSON (ConformanceStepLeave value) = toJSON value
  toJSON (ConformanceStepReaches value) = toJSON value
  toJSON (ConformanceStepHolds value) = toJSON value
  toJSON (ConformanceStepCompletes value) = toJSON value
  toJSON (ConformanceStepConformanceBusFetch value) = toJSON value
  toJSON (ConformanceStepConformanceHttpFetch value) = toJSON value
  toJSON (ConformanceStepFetches value) = toJSON value
  toJSON (ConformanceStepScopes value) = toJSON value
  toJSON (ConformanceStepClaimed value) = toJSON value
  toJSON (ConformanceStepRefused value) = toJSON value
  toJSON (ConformanceStepSignalled value) = toJSON value
  toJSON (ConformanceStepStalled value) = toJSON value

instance Held ConformanceStep where heldAs _ = Component "ConformanceStep"

data ConformanceStepAbandon = MkConformanceStepAbandon
  { conformanceStepAbandonAbandon :: Text
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepAbandon where parseJSON = withObject "ConformanceStepAbandon" (\fields -> MkConformanceStepAbandon <$> (fields .: "abandon"))

instance ToJSON ConformanceStepAbandon where toJSON value = Object (KM.fromList (concat [[("abandon", toJSON (conformanceStepAbandonAbandon value))]]))

data ConformanceStepBackend = MkConformanceStepBackend
  { conformanceStepBackendBackend :: ConformanceStepBackendBackend,
    conformanceStepBackendWith :: Maybe (KM.KeyMap Value),
    conformanceStepBackendTurnedAway :: Maybe ConformanceStepBackendTurnedAway
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepBackend where parseJSON = withObject "ConformanceStepBackend" (\fields -> MkConformanceStepBackend <$> (fields .: "backend") <*> optional fields "with" <*> optional fields "turnedAway")

instance ToJSON ConformanceStepBackend where toJSON value = Object (KM.fromList (concat [[("backend", toJSON (conformanceStepBackendBackend value))], optionalPair "with" (conformanceStepBackendWith value), optionalPair "turnedAway" (conformanceStepBackendTurnedAway value)]))

data ConformanceStepBackendBackend = ConformanceStepBackendBackendListen | ConformanceStepBackendBackendEmit | ConformanceStepBackendBackendRecord | ConformanceStepBackendBackendContent | ConformanceStepBackendBackendDescription | ConformanceStepBackendBackendAnnotations | ConformanceStepBackendBackendRepresentation | ConformanceStepBackendBackendConversation | ConformanceStepBackendBackendConversationRun | ConformanceStepBackendBackendUploaded | ConformanceStepBackendBackendAdded | ConformanceStepBackendBackendAddressOpened | ConformanceStepBackendBackendRefuse | ConformanceStepBackendBackendUnanswered | ConformanceStepBackendBackendAnswerLost | ConformanceStepBackendBackendHold | ConformanceStepBackendBackendRelease | ConformanceStepBackendBackendRechunk | ConformanceStepBackendBackendCarry | ConformanceStepBackendBackendCut | ConformanceStepBackendBackendDown | ConformanceStepBackendBackendUp | ConformanceStepBackendBackendArchivist deriving (Eq, Show)

instance FromJSON ConformanceStepBackendBackend where parseJSON = \value -> if value == String "listen" then pure ConformanceStepBackendBackendListen else if value == String "emit" then pure ConformanceStepBackendBackendEmit else if value == String "record" then pure ConformanceStepBackendBackendRecord else if value == String "content" then pure ConformanceStepBackendBackendContent else if value == String "description" then pure ConformanceStepBackendBackendDescription else if value == String "annotations" then pure ConformanceStepBackendBackendAnnotations else if value == String "representation" then pure ConformanceStepBackendBackendRepresentation else if value == String "conversation" then pure ConformanceStepBackendBackendConversation else if value == String "conversation-run" then pure ConformanceStepBackendBackendConversationRun else if value == String "uploaded" then pure ConformanceStepBackendBackendUploaded else if value == String "added" then pure ConformanceStepBackendBackendAdded else if value == String "address-opened" then pure ConformanceStepBackendBackendAddressOpened else if value == String "refuse" then pure ConformanceStepBackendBackendRefuse else if value == String "unanswered" then pure ConformanceStepBackendBackendUnanswered else if value == String "answer-lost" then pure ConformanceStepBackendBackendAnswerLost else if value == String "hold" then pure ConformanceStepBackendBackendHold else if value == String "release" then pure ConformanceStepBackendBackendRelease else if value == String "rechunk" then pure ConformanceStepBackendBackendRechunk else if value == String "carry" then pure ConformanceStepBackendBackendCarry else if value == String "cut" then pure ConformanceStepBackendBackendCut else if value == String "down" then pure ConformanceStepBackendBackendDown else if value == String "up" then pure ConformanceStepBackendBackendUp else if value == String "archivist" then pure ConformanceStepBackendBackendArchivist else fail "unknown enumeration member"

instance ToJSON ConformanceStepBackendBackend where
  toJSON ConformanceStepBackendBackendListen = String "listen"
  toJSON ConformanceStepBackendBackendEmit = String "emit"
  toJSON ConformanceStepBackendBackendRecord = String "record"
  toJSON ConformanceStepBackendBackendContent = String "content"
  toJSON ConformanceStepBackendBackendDescription = String "description"
  toJSON ConformanceStepBackendBackendAnnotations = String "annotations"
  toJSON ConformanceStepBackendBackendRepresentation = String "representation"
  toJSON ConformanceStepBackendBackendConversation = String "conversation"
  toJSON ConformanceStepBackendBackendConversationRun = String "conversation-run"
  toJSON ConformanceStepBackendBackendUploaded = String "uploaded"
  toJSON ConformanceStepBackendBackendAdded = String "added"
  toJSON ConformanceStepBackendBackendAddressOpened = String "address-opened"
  toJSON ConformanceStepBackendBackendRefuse = String "refuse"
  toJSON ConformanceStepBackendBackendUnanswered = String "unanswered"
  toJSON ConformanceStepBackendBackendAnswerLost = String "answer-lost"
  toJSON ConformanceStepBackendBackendHold = String "hold"
  toJSON ConformanceStepBackendBackendRelease = String "release"
  toJSON ConformanceStepBackendBackendRechunk = String "rechunk"
  toJSON ConformanceStepBackendBackendCarry = String "carry"
  toJSON ConformanceStepBackendBackendCut = String "cut"
  toJSON ConformanceStepBackendBackendDown = String "down"
  toJSON ConformanceStepBackendBackendUp = String "up"
  toJSON ConformanceStepBackendBackendArchivist = String "archivist"

conformanceStepBackendBackendText :: ConformanceStepBackendBackend -> Text
conformanceStepBackendBackendText ConformanceStepBackendBackendListen = "listen"
conformanceStepBackendBackendText ConformanceStepBackendBackendEmit = "emit"
conformanceStepBackendBackendText ConformanceStepBackendBackendRecord = "record"
conformanceStepBackendBackendText ConformanceStepBackendBackendContent = "content"
conformanceStepBackendBackendText ConformanceStepBackendBackendDescription = "description"
conformanceStepBackendBackendText ConformanceStepBackendBackendAnnotations = "annotations"
conformanceStepBackendBackendText ConformanceStepBackendBackendRepresentation = "representation"
conformanceStepBackendBackendText ConformanceStepBackendBackendConversation = "conversation"
conformanceStepBackendBackendText ConformanceStepBackendBackendConversationRun = "conversation-run"
conformanceStepBackendBackendText ConformanceStepBackendBackendUploaded = "uploaded"
conformanceStepBackendBackendText ConformanceStepBackendBackendAdded = "added"
conformanceStepBackendBackendText ConformanceStepBackendBackendAddressOpened = "address-opened"
conformanceStepBackendBackendText ConformanceStepBackendBackendRefuse = "refuse"
conformanceStepBackendBackendText ConformanceStepBackendBackendUnanswered = "unanswered"
conformanceStepBackendBackendText ConformanceStepBackendBackendAnswerLost = "answer-lost"
conformanceStepBackendBackendText ConformanceStepBackendBackendHold = "hold"
conformanceStepBackendBackendText ConformanceStepBackendBackendRelease = "release"
conformanceStepBackendBackendText ConformanceStepBackendBackendRechunk = "rechunk"
conformanceStepBackendBackendText ConformanceStepBackendBackendCarry = "carry"
conformanceStepBackendBackendText ConformanceStepBackendBackendCut = "cut"
conformanceStepBackendBackendText ConformanceStepBackendBackendDown = "down"
conformanceStepBackendBackendText ConformanceStepBackendBackendUp = "up"
conformanceStepBackendBackendText ConformanceStepBackendBackendArchivist = "archivist"

data ConformanceStepBackendTurnedAway = ConformanceStepBackendTurnedAwayRefused ConformanceStepBackendTurnedAwayRefused | ConformanceStepBackendTurnedAwayObject ConformanceStepBackendTurnedAwayObject deriving (Eq, Show)

instance FromJSON ConformanceStepBackendTurnedAway where parseJSON = \value -> readMember "ConformanceStepBackendTurnedAway" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Just [String "refused"]}], ConformanceStepBackendTurnedAwayRefused <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["readWithout"], signatureAllowed = Just ["readWithout"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepBackendTurnedAwayObject <$> parseJSON value)] value

instance ToJSON ConformanceStepBackendTurnedAway where
  toJSON (ConformanceStepBackendTurnedAwayRefused value) = toJSON value
  toJSON (ConformanceStepBackendTurnedAwayObject value) = toJSON value

data ConformanceStepBackendTurnedAwayObject = MkConformanceStepBackendTurnedAwayObject
  { conformanceStepBackendTurnedAwayObjectReadWithout :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepBackendTurnedAwayObject where parseJSON = withObject "ConformanceStepBackendTurnedAwayObject" (\fields -> MkConformanceStepBackendTurnedAwayObject <$> (fields .: "readWithout"))

instance ToJSON ConformanceStepBackendTurnedAwayObject where toJSON value = Object (KM.fromList (concat [[("readWithout", toJSON (conformanceStepBackendTurnedAwayObjectReadWithout value))]]))

data ConformanceStepBackendTurnedAwayRefused = ConformanceStepBackendTurnedAwayRefusedRefused deriving (Eq, Show)

instance FromJSON ConformanceStepBackendTurnedAwayRefused where parseJSON = \value -> if value == String "refused" then pure ConformanceStepBackendTurnedAwayRefusedRefused else fail "unknown enumeration member"

instance ToJSON ConformanceStepBackendTurnedAwayRefused where toJSON ConformanceStepBackendTurnedAwayRefusedRefused = String "refused"

conformanceStepBackendTurnedAwayRefusedText :: ConformanceStepBackendTurnedAwayRefused -> Text
conformanceStepBackendTurnedAwayRefusedText ConformanceStepBackendTurnedAwayRefusedRefused = "refused"

data ConformanceStepCarried = MkConformanceStepCarried
  { conformanceStepCarriedCarried :: Text,
    conformanceStepCarriedIs :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepCarried where parseJSON = withObject "ConformanceStepCarried" (\fields -> MkConformanceStepCarried <$> (fields .: "carried") <*> (fields .: "is"))

instance ToJSON ConformanceStepCarried where toJSON value = Object (KM.fromList (concat [[("carried", toJSON (conformanceStepCarriedCarried value))], [("is", toJSON (conformanceStepCarriedIs value))]]))

data ConformanceStepClaimed = MkConformanceStepClaimed
  { conformanceStepClaimedClaimed :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepClaimed where parseJSON = withObject "ConformanceStepClaimed" (\fields -> MkConformanceStepClaimed <$> (fields .: "claimed"))

instance ToJSON ConformanceStepClaimed where toJSON value = Object (KM.fromList (concat [[("claimed", toJSON (conformanceStepClaimedClaimed value))]]))

data ConformanceStepClosed = MkConformanceStepClosed
  { conformanceStepClosedClosed :: Text
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepClosed where parseJSON = withObject "ConformanceStepClosed" (\fields -> MkConformanceStepClosed <$> (fields .: "closed"))

instance ToJSON ConformanceStepClosed where toJSON value = Object (KM.fromList (concat [[("closed", toJSON (conformanceStepClosedClosed value))]]))

data ConformanceStepCompletes = MkConformanceStepCompletes
  { conformanceStepCompletesCompletes :: Text
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepCompletes where parseJSON = withObject "ConformanceStepCompletes" (\fields -> MkConformanceStepCompletes <$> (fields .: "completes"))

instance ToJSON ConformanceStepCompletes where toJSON value = Object (KM.fromList (concat [[("completes", toJSON (conformanceStepCompletesCompletes value))]]))

data ConformanceStepDriver = MkConformanceStepDriver
  { conformanceStepDriverDriver :: Text,
    conformanceStepDriverWith :: Maybe (KM.KeyMap Value),
    conformanceStepDriverReturns :: Maybe Value,
    conformanceStepDriverFails :: Maybe Value,
    conformanceStepDriverAs :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepDriver where parseJSON = withObject "ConformanceStepDriver" (\fields -> MkConformanceStepDriver <$> (fields .: "driver") <*> optional fields "with" <*> optional fields "returns" <*> optional fields "fails" <*> optional fields "as")

instance ToJSON ConformanceStepDriver where toJSON value = Object (KM.fromList (concat [[("driver", toJSON (conformanceStepDriverDriver value))], optionalPair "with" (conformanceStepDriverWith value), optionalPair "returns" (conformanceStepDriverReturns value), optionalPair "fails" (conformanceStepDriverFails value), optionalPair "as" (conformanceStepDriverAs value)]))

data ConformanceStepError = MkConformanceStepError
  { conformanceStepErrorError :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepError where parseJSON = withObject "ConformanceStepError" (\fields -> MkConformanceStepError <$> (fields .: "error"))

instance ToJSON ConformanceStepError where toJSON value = Object (KM.fromList (concat [[("error", toJSON (conformanceStepErrorError value))]]))

data ConformanceStepFetches = MkConformanceStepFetches
  { conformanceStepFetchesFetches :: [ConformanceStepFetchesFetchesItem]
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepFetches where parseJSON = withObject "ConformanceStepFetches" (\fields -> MkConformanceStepFetches <$> (fields .: "fetches"))

instance ToJSON ConformanceStepFetches where toJSON value = Object (KM.fromList (concat [[("fetches", toJSON (conformanceStepFetchesFetches value))]]))

data ConformanceStepFetchesFetchesItem = ConformanceStepFetchesFetchesItemConformanceBusFetch ConformanceBusFetch | ConformanceStepFetchesFetchesItemConformanceHttpFetch ConformanceHttpFetch deriving (Eq, Show)

instance FromJSON ConformanceStepFetchesFetchesItem where parseJSON = \value -> readMember "ConformanceStepFetchesFetchesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["fetch", "as"], signatureAllowed = Just ["fetch", "payload", "as"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepFetchesFetchesItemConformanceBusFetch <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fetch"], signatureAllowed = Just ["fetch", "params", "status"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ConformanceStepFetchesFetchesItemConformanceHttpFetch <$> parseJSON value)] value

instance ToJSON ConformanceStepFetchesFetchesItem where
  toJSON (ConformanceStepFetchesFetchesItemConformanceBusFetch value) = toJSON value
  toJSON (ConformanceStepFetchesFetchesItemConformanceHttpFetch value) = toJSON value

data ConformanceStepFrame = MkConformanceStepFrame
  { conformanceStepFrameFrame :: Text,
    conformanceStepFrameIs :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepFrame where parseJSON = withObject "ConformanceStepFrame" (\fields -> MkConformanceStepFrame <$> (fields .: "frame") <*> (fields .: "is"))

instance ToJSON ConformanceStepFrame where toJSON value = Object (KM.fromList (concat [[("frame", toJSON (conformanceStepFrameFrame value))], [("is", toJSON (conformanceStepFrameIs value))]]))

data ConformanceStepFrames = MkConformanceStepFrames
  { conformanceStepFramesFrames :: Text,
    conformanceStepFramesCount :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepFrames where parseJSON = withObject "ConformanceStepFrames" (\fields -> MkConformanceStepFrames <$> (fields .: "frames") <*> (fields .: "count"))

instance ToJSON ConformanceStepFrames where toJSON value = Object (KM.fromList (concat [[("frames", toJSON (conformanceStepFramesFrames value))], [("count", toJSON (conformanceStepFramesCount value))]]))

data ConformanceStepHolds = MkConformanceStepHolds
  { conformanceStepHoldsHolds :: Text,
    conformanceStepHoldsState :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepHolds where parseJSON = withObject "ConformanceStepHolds" (\fields -> MkConformanceStepHolds <$> (fields .: "holds") <*> (fields .: "state"))

instance ToJSON ConformanceStepHolds where toJSON value = Object (KM.fromList (concat [[("holds", toJSON (conformanceStepHoldsHolds value))], [("state", toJSON (conformanceStepHoldsState value))]]))

data ConformanceStepLeave = MkConformanceStepLeave
  { conformanceStepLeaveLeave :: Text
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepLeave where parseJSON = withObject "ConformanceStepLeave" (\fields -> MkConformanceStepLeave <$> (fields .: "leave"))

instance ToJSON ConformanceStepLeave where toJSON value = Object (KM.fromList (concat [[("leave", toJSON (conformanceStepLeaveLeave value))]]))

data ConformanceStepLet = MkConformanceStepLet
  { conformanceStepLetLet :: KM.KeyMap Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepLet where parseJSON = withObject "ConformanceStepLet" (\fields -> MkConformanceStepLet <$> (fields .: "let"))

instance ToJSON ConformanceStepLet where toJSON value = Object (KM.fromList (concat [[("let", toJSON (conformanceStepLetLet value))]]))

data ConformanceStepObserve = MkConformanceStepObserve
  { conformanceStepObserveObserve :: ConformanceStepObserveObserve,
    conformanceStepObserveAs :: Text
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepObserve where parseJSON = withObject "ConformanceStepObserve" (\fields -> MkConformanceStepObserve <$> (fields .: "observe") <*> (fields .: "as"))

instance ToJSON ConformanceStepObserve where toJSON value = Object (KM.fromList (concat [[("observe", toJSON (conformanceStepObserveObserve value))], [("as", toJSON (conformanceStepObserveAs value))]]))

data ConformanceStepObserveObserve = ConformanceStepObserveObserve
  { conformanceStepObserveObserveQuery :: Text,
    conformanceStepObserveObserveResource :: Maybe Value,
    conformanceStepObserveObserveAnnotation :: Maybe Value,
    conformanceStepObserveObserveConversation :: Maybe Value,
    conformanceStepObserveObserveRun :: Maybe Value,
    conformanceStepObserveObserveSearch :: Maybe Value,
    conformanceStepObserveObserveFilters :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepObserveObserve where parseJSON = withObject "ConformanceStepObserveObserve" (\fields -> ConformanceStepObserveObserve <$> (fields .: "query") <*> optional fields "resource" <*> optional fields "annotation" <*> optional fields "conversation" <*> optional fields "run" <*> optional fields "search" <*> optional fields "filters")

instance ToJSON ConformanceStepObserveObserve where toJSON value = Object (KM.fromList (concat [[("query", toJSON (conformanceStepObserveObserveQuery value))], optionalPair "resource" (conformanceStepObserveObserveResource value), optionalPair "annotation" (conformanceStepObserveObserveAnnotation value), optionalPair "conversation" (conformanceStepObserveObserveConversation value), optionalPair "run" (conformanceStepObserveObserveRun value), optionalPair "search" (conformanceStepObserveObserveSearch value), optionalPair "filters" (conformanceStepObserveObserveFilters value)]))

data ConformanceStepProgress = MkConformanceStepProgress
  { conformanceStepProgressProgress :: Text
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepProgress where parseJSON = withObject "ConformanceStepProgress" (\fields -> MkConformanceStepProgress <$> (fields .: "progress"))

instance ToJSON ConformanceStepProgress where toJSON value = Object (KM.fromList (concat [[("progress", toJSON (conformanceStepProgressProgress value))]]))

data ConformanceStepQuiet = MkConformanceStepQuiet
  { conformanceStepQuietQuiet :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepQuiet where parseJSON = withObject "ConformanceStepQuiet" (\fields -> MkConformanceStepQuiet <$> (fields .: "quiet"))

instance ToJSON ConformanceStepQuiet where toJSON value = Object (KM.fromList (concat [[("quiet", toJSON (conformanceStepQuietQuiet value))]]))

data ConformanceStepReaches = MkConformanceStepReaches
  { conformanceStepReachesReaches :: Text,
    conformanceStepReachesState :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepReaches where parseJSON = withObject "ConformanceStepReaches" (\fields -> MkConformanceStepReaches <$> (fields .: "reaches") <*> (fields .: "state"))

instance ToJSON ConformanceStepReaches where toJSON value = Object (KM.fromList (concat [[("reaches", toJSON (conformanceStepReachesReaches value))], [("state", toJSON (conformanceStepReachesState value))]]))

data ConformanceStepRefused = MkConformanceStepRefused
  { conformanceStepRefusedRefused :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepRefused where parseJSON = withObject "ConformanceStepRefused" (\fields -> MkConformanceStepRefused <$> (fields .: "refused"))

instance ToJSON ConformanceStepRefused where toJSON value = Object (KM.fromList (concat [[("refused", toJSON (conformanceStepRefusedRefused value))]]))

data ConformanceStepScopes = MkConformanceStepScopes
  { conformanceStepScopesScopes :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepScopes where parseJSON = withObject "ConformanceStepScopes" (\fields -> MkConformanceStepScopes <$> (fields .: "scopes"))

instance ToJSON ConformanceStepScopes where toJSON value = Object (KM.fromList (concat [[("scopes", toJSON (conformanceStepScopesScopes value))]]))

data ConformanceStepSettles = MkConformanceStepSettles
  { conformanceStepSettlesSettles :: Text,
    conformanceStepSettlesReturns :: Maybe Value,
    conformanceStepSettlesFails :: Maybe Value,
    conformanceStepSettlesAbandoned :: Maybe ConformanceStepSettlesAbandoned
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepSettles where parseJSON = withObject "ConformanceStepSettles" (\fields -> MkConformanceStepSettles <$> (fields .: "settles") <*> optional fields "returns" <*> optional fields "fails" <*> optional fields "abandoned")

instance ToJSON ConformanceStepSettles where toJSON value = Object (KM.fromList (concat [[("settles", toJSON (conformanceStepSettlesSettles value))], optionalPair "returns" (conformanceStepSettlesReturns value), optionalPair "fails" (conformanceStepSettlesFails value), optionalPair "abandoned" (conformanceStepSettlesAbandoned value)]))

data ConformanceStepSettlesAbandoned = ConformanceStepSettlesAbandonedTrue deriving (Eq, Show)

instance FromJSON ConformanceStepSettlesAbandoned where parseJSON = \value -> if value == Bool True then pure ConformanceStepSettlesAbandonedTrue else fail "unknown enumeration member"

instance ToJSON ConformanceStepSettlesAbandoned where toJSON ConformanceStepSettlesAbandonedTrue = Bool True

data ConformanceStepSignalled = MkConformanceStepSignalled
  { conformanceStepSignalledSignalled :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepSignalled where parseJSON = withObject "ConformanceStepSignalled" (\fields -> MkConformanceStepSignalled <$> (fields .: "signalled"))

instance ToJSON ConformanceStepSignalled where toJSON value = Object (KM.fromList (concat [[("signalled", toJSON (conformanceStepSignalledSignalled value))]]))

data ConformanceStepStalled = MkConformanceStepStalled
  { conformanceStepStalledStalled :: Value
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepStalled where parseJSON = withObject "ConformanceStepStalled" (\fields -> MkConformanceStepStalled <$> (fields .: "stalled"))

instance ToJSON ConformanceStepStalled where toJSON value = Object (KM.fromList (concat [[("stalled", toJSON (conformanceStepStalledStalled value))]]))

data ConformanceStepState = MkConformanceStepState
  { conformanceStepStateState :: ConnectionState
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepState where parseJSON = withObject "ConformanceStepState" (\fields -> MkConformanceStepState <$> (fields .: "state"))

instance ToJSON ConformanceStepState where toJSON value = Object (KM.fromList (concat [[("state", toJSON (conformanceStepStateState value))]]))

data ConformanceStepStays = MkConformanceStepStays
  { conformanceStepStaysStays :: ConnectionState
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepStays where parseJSON = withObject "ConformanceStepStays" (\fields -> MkConformanceStepStays <$> (fields .: "stays"))

instance ToJSON ConformanceStepStays where toJSON value = Object (KM.fromList (concat [[("stays", toJSON (conformanceStepStaysStays value))]]))

data ConformanceStepWire = MkConformanceStepWire
  { conformanceStepWireWire :: Text,
    conformanceStepWireAt :: Maybe ConformanceStepWireAt,
    conformanceStepWireStatus :: Maybe HttpStatus,
    conformanceStepWireParams :: Maybe Value,
    conformanceStepWireBody :: Maybe Value,
    conformanceStepWireToken :: Maybe Value,
    conformanceStepWireHeaders :: Maybe (KM.KeyMap Value),
    conformanceStepWireAnswer :: Maybe Value,
    conformanceStepWireAs :: Maybe Text,
    conformanceStepWireFollows :: Maybe Text,
    conformanceStepWireWaited :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON ConformanceStepWire where parseJSON = withObject "ConformanceStepWire" (\fields -> MkConformanceStepWire <$> (fields .: "wire") <*> optional fields "at" <*> optional fields "status" <*> optional fields "params" <*> optional fields "body" <*> optional fields "token" <*> optional fields "headers" <*> optional fields "answer" <*> optional fields "as" <*> optional fields "follows" <*> optional fields "waited")

instance ToJSON ConformanceStepWire where toJSON value = Object (KM.fromList (concat [[("wire", toJSON (conformanceStepWireWire value))], optionalPair "at" (conformanceStepWireAt value), optionalPair "status" (conformanceStepWireStatus value), optionalPair "params" (conformanceStepWireParams value), optionalPair "body" (conformanceStepWireBody value), optionalPair "token" (conformanceStepWireToken value), optionalPair "headers" (conformanceStepWireHeaders value), optionalPair "answer" (conformanceStepWireAnswer value), optionalPair "as" (conformanceStepWireAs value), optionalPair "follows" (conformanceStepWireFollows value), optionalPair "waited" (conformanceStepWireWaited value)]))

data ConformanceStepWireAt = ConformanceStepWireAtArrival | ConformanceStepWireAtAnswer | ConformanceStepWireAtLive deriving (Eq, Show)

instance FromJSON ConformanceStepWireAt where parseJSON = \value -> if value == String "arrival" then pure ConformanceStepWireAtArrival else if value == String "answer" then pure ConformanceStepWireAtAnswer else if value == String "live" then pure ConformanceStepWireAtLive else fail "unknown enumeration member"

instance ToJSON ConformanceStepWireAt where
  toJSON ConformanceStepWireAtArrival = String "arrival"
  toJSON ConformanceStepWireAtAnswer = String "answer"
  toJSON ConformanceStepWireAtLive = String "live"

conformanceStepWireAtText :: ConformanceStepWireAt -> Text
conformanceStepWireAtText ConformanceStepWireAtArrival = "arrival"
conformanceStepWireAtText ConformanceStepWireAtAnswer = "answer"
conformanceStepWireAtText ConformanceStepWireAtLive = "live"
