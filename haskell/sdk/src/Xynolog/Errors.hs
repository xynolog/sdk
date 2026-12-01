module Xynolog.Errors (BusRequestError (..), TransportError (..), RequestFailure (..), SessionError (..), SignInError (..), UnknownKbError (..), requestFailureOf) where

import Control.Exception (Exception, SomeException, fromException)
import Data.Aeson (Object)
import Data.Foldable (asum)
import Data.Text (Text)
import Xynolog.ErrorCodes (BusRequestCode, SessionCode, SignInCode, TransportCode)
import Xynolog.Internal.Generated.Models.RequestFailureCode (RequestFailureCode (..))

data BusRequestError = BusRequestError
  { busRequestErrorCode :: BusRequestCode,
    busRequestErrorMessage :: Text,
    busRequestFailure :: Maybe Object
  }
  deriving (Eq)

instance Show BusRequestError where
  show failure = "BusRequestError " ++ show (busRequestErrorCode failure) ++ " " ++ show (busRequestErrorMessage failure)

instance Exception BusRequestError

data TransportError = TransportError
  { transportErrorCode :: TransportCode,
    transportErrorMessage :: Text,
    httpStatus :: Maybe Int,
    retryAfterMs :: Maybe Integer
  }
  deriving (Eq, Show)

instance Exception TransportError

-- | Why a request failed: the bus request's failure, or its transport's. Each
-- carries its code as a 'RequestFailureCode'.
data RequestFailure
  = RequestFailureBusRequest BusRequestError
  | RequestFailureTransport TransportError
  deriving (Eq, Show)

-- | Session diagnostics contain no credential or raw issuer response.
data SessionError = SessionError
  { sessionErrorCode :: SessionCode,
    sessionErrorMessage :: Text,
    sessionErrorKbId :: Text
  }
  deriving (Eq, Show)

instance Exception SessionError

data SignInError = SignInError
  { signInErrorCode :: SignInCode,
    signInErrorMessage :: Text,
    signInStatus :: Maybe Int
  }
  deriving (Eq, Show)

instance Exception SignInError

-- | A registry asked to activate, or sign in to, a knowledge base it holds no
-- entry of. A caller's mistake, so it has no code: it names the id.
newtype UnknownKbError = UnknownKbError {unknownKbErrorKbId :: Text}
  deriving (Eq, Show)

instance Exception UnknownKbError

-- | The code a failed request failed with: a bus request's or its
-- transport's. Any other failure is no request's.
requestFailureOf :: SomeException -> Maybe RequestFailureCode
requestFailureOf problem =
  asum
    [ RequestFailureCodeBusRequest . busRequestErrorCode <$> fromException problem,
      RequestFailureCodeTransport . transportErrorCode <$> fromException problem
    ]
