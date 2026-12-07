{-# LANGUAGE OverloadedStrings #-}

module WorkerCases (workerCases) where

import Control.Monad (forM_, unless, when)
import Data.Aeson (FromJSON, Result (..), ToJSON, fromJSON, toJSON)
import Data.Text qualified as T
import Xynolog.Claims (willRetryAfter)
import Xynolog.JobFilter (jobMatchesFilter)
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Types (JobMetadata (..))

-- | A value of the table's as the SDK's type of it.
asSdk :: (ToJSON stated, FromJSON sdk) => String -> stated -> IO sdk
asSdk why value = case fromJSON (toJSON value) of
  Success parsed -> pure parsed
  Error problem -> ioError (userError (why ++ ": " ++ problem))

workerCases :: FilePath -> JobMetadata -> IO ()
workerCases protocol metadata = do
  filters <- ProtocolData.jobsFilterCasesTableCases <$> ProtocolData.jobsFilterCases protocol
  when (null filters) (ioError (userError "the job-filter table has no cases"))
  forM_ filters $ \row -> do
    let why = "job filter: " ++ T.unpack (ProtocolData.jobsFilterCasesCasesItemWhy row)
    filterValue <- asSdk why (ProtocolData.jobsFilterCasesCasesItemFilter row)
    unless
      (jobMatchesFilter filterValue (ProtocolData.jobsFilterCasesCasesItemJob row) == ProtocolData.jobsFilterCasesCasesItemMatches row)
      (ioError (userError why))
  retries <- ProtocolData.jobsRetryCasesTableCases <$> ProtocolData.jobsRetryCases protocol
  when (null retries) (ioError (userError "the job-retry table has no cases"))
  forM_ retries $ \row -> do
    let why = "job retry: " ++ T.unpack (ProtocolData.jobsRetryCasesCasesItemWhy row)
        budget =
          metadata
            { jobMetadataRetryCount = ProtocolData.jobsRetryCasesCasesItemRetryCount row,
              jobMetadataMaxRetries = ProtocolData.jobsRetryCasesCasesItemMaxRetries row
            }
    failure <- traverse (asSdk why) (ProtocolData.jobsRetryCasesCasesItemFailureClass row)
    unless (willRetryAfter budget failure == ProtocolData.jobsRetryCasesCasesItemRetries row) (ioError (userError why))
  putStrLn ("PASS all " ++ show (length filters) ++ " job-filter and " ++ show (length retries) ++ " job-retry cases")
