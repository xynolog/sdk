{-# LANGUAGE OverloadedStrings #-}

module IdentityCases (identityCases) where

import Control.Monad (forM_, unless)
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, toJSON)
import Xynolog.Identity qualified as Identity
import Xynolog.ProtocolData qualified as ProtocolData

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

decode :: (FromJSON result) => Value -> IO result
decode value = case fromJSON value of Success parsed -> pure parsed; Error diagnostic -> ioError (userError diagnostic)

identityCases :: FilePath -> IO ()
identityCases protocol = do
  principals <- ProtocolData.principalsCases protocol
  forM_ [(ProtocolData.principalsCasesTablePeople, Identity.personDid), (ProtocolData.principalsCasesTableAgents, Identity.agentDid)] $ \(section, derive) ->
    forM_ (section principals) $ \row -> do
      domain <- decode (String (ProtocolData.principalsCasesPeopleItemDomain row))
      subject <- decode (String (ProtocolData.principalsCasesPeopleItemSubject row))
      actual <- either (ioError . userError) pure (derive domain subject)
      require "principal DID differs from shared authority" (toJSON actual == String (ProtocolData.principalsCasesPeopleItemDid row))
  identities <- ProtocolData.kbIdentityCases protocol
  forM_ (ProtocolData.kbIdentityCasesTableCases identities) $ \row -> case ProtocolData.kbIdentityCasesCasesItemDomain row of
    Nothing -> pure ()
    Just stated -> do
      domain <- decode (String stated)
      did <- either (ioError . userError) pure (Identity.kbDid domain)
      require "knowledge-base DID differs" (toJSON did == toJSON (ProtocolData.kbIdentityCasesCasesItemDid row))
      require "knowledge-base resource audience differs" (toJSON (Identity.kbResource domain) == toJSON (ProtocolData.kbIdentityCasesCasesItemResource row))
  putStrLn "PASS every principal DID and declared knowledge-base identity derivation case"
