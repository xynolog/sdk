{-# LANGUAGE OverloadedStrings #-}

module GatewayCases (gatewayCases) where

import Control.Monad (forM_, unless)
import Data.Aeson (Result (..), fromJSON)
import Data.Text qualified as T
import Xynolog.Gateway (gatewayUrl)
import Xynolog.HostName (isValidHostname)
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Types (HttpEndpoint (..))

gatewayCases :: FilePath -> IO ()
gatewayCases protocol = do
  rows <- ProtocolData.sessionGatewayUrlCasesTableCases <$> ProtocolData.sessionGatewayUrlCases protocol
  unless (not (null rows)) (ioError (userError "gateway URL table has no cases"))
  forM_ rows $ \row -> do
    let why = ProtocolData.sessionGatewayUrlCasesCasesItemWhy row
        expected = ProtocolData.sessionGatewayUrlCasesCasesItemOrigin row
    endpoint <- case fromJSON (ProtocolData.sessionGatewayUrlCasesCasesItemEndpoint row) of
      Success endpoint -> pure endpoint
      Error problem -> ioError (userError ("gateway URL case " ++ T.unpack why ++ ": " ++ problem))
    let actual = either (const Nothing) Just (gatewayUrl endpoint)
    unless (actual == expected) (ioError (userError ("gateway URL: " ++ T.unpack why)))
    unless
      (isValidHostname (httpEndpointHost endpoint) == maybe False (const True) expected)
      (ioError (userError ("gateway hostname: " ++ T.unpack why)))
  putStrLn ("PASS all " ++ show (length rows) ++ " gateway URL and hostname cases")
