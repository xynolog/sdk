-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SignInStoreNames (SignInStoreNames (..), SignInStoreNamesDocument (..), SignInStoreNamesLock (..), SignInStoreNamesWindowsLockLength (..), SignInStoreNamesWindowsLockOffsetHigh (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data SignInStoreNames = SignInStoreNames
  { signInStoreNamesComment :: Text,
    signInStoreNamesDocument :: SignInStoreNamesDocument,
    signInStoreNamesLock :: SignInStoreNamesLock,
    signInStoreNamesWindowsLockOffsetHigh :: SignInStoreNamesWindowsLockOffsetHigh,
    signInStoreNamesWindowsLockLength :: SignInStoreNamesWindowsLockLength
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreNames where parseJSON = checked "SignInStoreNames" $ withObject "SignInStoreNames" (\fields -> SignInStoreNames <$> (fields .: "$comment") <*> (fields .: "document") <*> (fields .: "lock") <*> (fields .: "windowsLockOffsetHigh") <*> (fields .: "windowsLockLength"))

instance ToJSON SignInStoreNames where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (signInStoreNamesComment value))], [("document", toJSON (signInStoreNamesDocument value))], [("lock", toJSON (signInStoreNamesLock value))], [("windowsLockOffsetHigh", toJSON (signInStoreNamesWindowsLockOffsetHigh value))], [("windowsLockLength", toJSON (signInStoreNamesWindowsLockLength value))]]))

instance Held SignInStoreNames where heldAs _ = Component "SignInStoreNames"

data SignInStoreNamesDocument = SignInStoreNamesDocument
  { signInStoreNamesDocumentValue :: Text,
    signInStoreNamesDocumentDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreNamesDocument where parseJSON = withObject "SignInStoreNamesDocument" (\fields -> SignInStoreNamesDocument <$> (fields .: "value") <*> (fields .: "docs"))

instance ToJSON SignInStoreNamesDocument where toJSON value = Object (KM.fromList (concat [[("value", toJSON (signInStoreNamesDocumentValue value))], [("docs", toJSON (signInStoreNamesDocumentDocs value))]]))

data SignInStoreNamesLock = SignInStoreNamesLock
  { signInStoreNamesLockValue :: Text,
    signInStoreNamesLockDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreNamesLock where parseJSON = withObject "SignInStoreNamesLock" (\fields -> SignInStoreNamesLock <$> (fields .: "value") <*> (fields .: "docs"))

instance ToJSON SignInStoreNamesLock where toJSON value = Object (KM.fromList (concat [[("value", toJSON (signInStoreNamesLockValue value))], [("docs", toJSON (signInStoreNamesLockDocs value))]]))

data SignInStoreNamesWindowsLockLength = SignInStoreNamesWindowsLockLength
  { signInStoreNamesWindowsLockLengthValue :: Integer,
    signInStoreNamesWindowsLockLengthDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreNamesWindowsLockLength where parseJSON = withObject "SignInStoreNamesWindowsLockLength" (\fields -> SignInStoreNamesWindowsLockLength <$> (fields .: "value") <*> (fields .: "docs"))

instance ToJSON SignInStoreNamesWindowsLockLength where toJSON value = Object (KM.fromList (concat [[("value", toJSON (signInStoreNamesWindowsLockLengthValue value))], [("docs", toJSON (signInStoreNamesWindowsLockLengthDocs value))]]))

data SignInStoreNamesWindowsLockOffsetHigh = SignInStoreNamesWindowsLockOffsetHigh
  { signInStoreNamesWindowsLockOffsetHighValue :: Integer,
    signInStoreNamesWindowsLockOffsetHighDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreNamesWindowsLockOffsetHigh where parseJSON = withObject "SignInStoreNamesWindowsLockOffsetHigh" (\fields -> SignInStoreNamesWindowsLockOffsetHigh <$> (fields .: "value") <*> (fields .: "docs"))

instance ToJSON SignInStoreNamesWindowsLockOffsetHigh where toJSON value = Object (KM.fromList (concat [[("value", toJSON (signInStoreNamesWindowsLockOffsetHighValue value))], [("docs", toJSON (signInStoreNamesWindowsLockOffsetHighDocs value))]]))
