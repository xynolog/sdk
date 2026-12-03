{-# LANGUAGE OverloadedStrings #-}

module ServiceTextShort where

import Data.Text (Text)
import Xynolog.ServiceTexts (archivistMessagesRefusalsUnassignedJob)

refusal :: Text
refusal = archivistMessagesRefusalsUnassignedJob "mark:commit" "job-1"
