{-# LANGUAGE OverloadedStrings #-}

module WorkerCases (workerCases) where

import Control.Monad (forM_, unless, when)
import Data.Aeson (FromJSON, Result (..), ToJSON, fromJSON, toJSON)
import Data.Text (Text)
import Data.Text qualified as T
import JobStage (decoded, equal, generation, highlighting, namedCases, running, tagging)
import Xynolog.JobDescription (JobRequest (..), jobDescription)
import Xynolog.JobFilter (jobMatchesFilter)
import Xynolog.ProtocolData qualified as ProtocolData

-- | A value of the table's as the SDK's type of it.
asSdk :: (ToJSON stated, FromJSON sdk) => String -> stated -> IO sdk
asSdk why value = case fromJSON (toJSON value) of
  Success parsed -> pure parsed
  Error problem -> ioError (userError (why ++ ": " ++ problem))

workerCases :: FilePath -> IO ()
workerCases protocol = do
  filters <- ProtocolData.jobsFilterCasesTableCases <$> ProtocolData.jobsFilterCases protocol
  when (null filters) (ioError (userError "the job-filter table has no cases"))
  forM_ filters $ \row -> do
    let why = "job filter: " ++ T.unpack (ProtocolData.jobsFilterCasesCasesItemWhy row)
    filterValue <- asSdk why (ProtocolData.jobsFilterCasesCasesItemFilter row)
    unless
      (jobMatchesFilter filterValue (ProtocolData.jobsFilterCasesCasesItemJob row) == ProtocolData.jobsFilterCasesCasesItemMatches row)
      (ioError (userError why))
  putStrLn ("PASS all " ++ show (length filters) ++ " job-filter cases")
  namedCases "what a job asks for" described

-- | What a job asks for, read from the job by whoever does it.
described :: [(String, IO ())]
described =
  [ ( "a mark job's is its params",
      asks "mark" tagging >>= \asked -> decoded tagging >>= equal "asked" asked . Right . JobRequestMark
    ),
    ( "a yield job's is its params, which have no context",
      asks "yield" generation >>= \asked -> decoded generation >>= equal "asked" asked . Right . JobRequestYield
    ),
    ( "a job whose params are another type's is refused by its first fault",
      asks "yield" highlighting >>= either (const (pure ())) (\asked -> ioError (userError ("it was read as " ++ show asked)))
    )
  ]
  where
    asks kind params = jobDescription <$> decoded (running "job-1" (kind :: Text) [] params)
