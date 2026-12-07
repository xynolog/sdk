{-# LANGUAGE OverloadedStrings #-}

module ResourceCases (resourceCases) where

import Control.Monad (forM_, unless)
import Data.Aeson (Result (..), fromJSON, toJSON)
import Xynolog.Internal.Required qualified as Required
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Resources qualified as Resources
import Xynolog.Types (Fault (..), ResourceDescriptor)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

resourceCases :: FilePath -> IO ()
resourceCases protocol = do
  rows <- ProtocolData.resourcesReaderCasesTableCases <$> ProtocolData.resourcesReaderCases protocol
  forM_ rows $ \row -> case row of
    ProtocolData.ResourcesReaderCasesCasesItemRefused refusal -> case Required.faultOf "ResourceDescriptor" (ProtocolData.resourcesReaderCasesRefusedResource refusal) of
      Just issue -> do
        require "resource refusal names the wrong member" (faultMember issue == ProtocolData.resourcesReaderCasesRefusedMember refusal)
        require "resource refusal names the wrong reason" (toJSON (faultReason issue) == toJSON (ProtocolData.resourcesReaderCasesRefusedReason refusal))
      Nothing -> ioError (userError ("malformed resource passed its shared shape: " ++ show row))
    ProtocolData.ResourcesReaderCasesCasesItemRead read' -> do
      let raw = ProtocolData.resourcesReaderCasesReadResource read'
      case Required.faultOf "ResourceDescriptor" raw of
        Just _ -> ioError (userError ("valid resource refused: " ++ show row))
        Nothing -> pure ()
      resource <- case fromJSON raw of Error message -> ioError (userError message); Success value -> pure (value :: ResourceDescriptor)
      require "resource primary representation differs" (toJSON (Resources.getPrimaryRepresentation resource) == toJSON (ProtocolData.resourcesReaderCasesReadPrimaryRepresentation read'))
      require "resource primary media type differs" (toJSON (Resources.getPrimaryMediaType resource) == toJSON (ProtocolData.resourcesReaderCasesReadPrimaryMediaType read'))
      require "resource entity types differ" (toJSON (Resources.getResourceEntityTypes resource) == toJSON (ProtocolData.resourcesReaderCasesReadEntityTypes read'))
  putStrLn "PASS every resource reader case, including ordered common member/reason refusals"
