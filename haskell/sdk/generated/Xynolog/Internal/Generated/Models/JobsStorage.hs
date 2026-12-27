-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobsStorage (JobsStorage (..), JobsStorageBucket (..), JobsStorageConsumer (..), JobsStorageStream (..), JobsStorageWorkers (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data JobsStorage = JobsStorage
  { jobsStorageComment :: Text,
    jobsStorageStream :: JobsStorageStream,
    jobsStorageConsumer :: JobsStorageConsumer,
    jobsStorageBucket :: JobsStorageBucket,
    jobsStorageWorkers :: JobsStorageWorkers
  }
  deriving (Eq, Show)

instance FromJSON JobsStorage where parseJSON = withObject "JobsStorage" (\fields -> JobsStorage <$> (fields .: "$comment") <*> (fields .: "stream") <*> (fields .: "consumer") <*> (fields .: "bucket") <*> (fields .: "workers"))

instance ToJSON JobsStorage where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (jobsStorageComment value))], [("stream", toJSON (jobsStorageStream value))], [("consumer", toJSON (jobsStorageConsumer value))], [("bucket", toJSON (jobsStorageBucket value))], [("workers", toJSON (jobsStorageWorkers value))]]))

data JobsStorageBucket = JobsStorageBucket
  { jobsStorageBucketName :: Text,
    jobsStorageBucketRecord :: Text
  }
  deriving (Eq, Show)

instance FromJSON JobsStorageBucket where parseJSON = withObject "JobsStorageBucket" (\fields -> JobsStorageBucket <$> (fields .: "name") <*> (fields .: "record"))

instance ToJSON JobsStorageBucket where toJSON value = Object (KM.fromList (concat [[("name", toJSON (jobsStorageBucketName value))], [("record", toJSON (jobsStorageBucketRecord value))]]))

data JobsStorageConsumer = JobsStorageConsumer
  { jobsStorageConsumerDurableName :: Text,
    jobsStorageConsumerMaxAckPending :: Integer
  }
  deriving (Eq, Show)

instance FromJSON JobsStorageConsumer where parseJSON = withObject "JobsStorageConsumer" (\fields -> JobsStorageConsumer <$> (fields .: "durableName") <*> (fields .: "maxAckPending"))

instance ToJSON JobsStorageConsumer where toJSON value = Object (KM.fromList (concat [[("durableName", toJSON (jobsStorageConsumerDurableName value))], [("maxAckPending", toJSON (jobsStorageConsumerMaxAckPending value))]]))

data JobsStorageStream = JobsStorageStream
  { jobsStorageStreamName :: Text,
    jobsStorageStreamSubjectRoot :: Text
  }
  deriving (Eq, Show)

instance FromJSON JobsStorageStream where parseJSON = withObject "JobsStorageStream" (\fields -> JobsStorageStream <$> (fields .: "name") <*> (fields .: "subjectRoot"))

instance ToJSON JobsStorageStream where toJSON value = Object (KM.fromList (concat [[("name", toJSON (jobsStorageStreamName value))], [("subjectRoot", toJSON (jobsStorageStreamSubjectRoot value))]]))

data JobsStorageWorkers = JobsStorageWorkers
  { jobsStorageWorkersName :: Text,
    jobsStorageWorkersRecord :: Text
  }
  deriving (Eq, Show)

instance FromJSON JobsStorageWorkers where parseJSON = withObject "JobsStorageWorkers" (\fields -> JobsStorageWorkers <$> (fields .: "name") <*> (fields .: "record"))

instance ToJSON JobsStorageWorkers where toJSON value = Object (KM.fromList (concat [[("name", toJSON (jobsStorageWorkersName value))], [("record", toJSON (jobsStorageWorkersRecord value))]]))
