{-# LANGUAGE OverloadedStrings #-}

module ClientAssertionCases (clientAssertionCases) where

import Control.Monad (forM_, unless)
import Crypto.Hash (Digest, SHA256, hash)
import Crypto.Number.Serialize (os2ip)
import Crypto.PubKey.RSA.PKCS15 qualified as RSA
import Crypto.PubKey.RSA.Types (PublicKey (..), private_pub)
import Data.Aeson (eitherDecodeStrict', toJSON)
import Data.ByteString qualified as Bytes
import Data.ByteString.Base64.URL qualified as Base64
import Data.List (sort)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import System.FilePath ((</>))
import Xynolog.ClientAssertion qualified as Assertion
import Xynolog.ProtocolData qualified as ProtocolData

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

unbase64 :: Text -> IO Bytes.ByteString
unbase64 = either (ioError . userError) pure . Base64.decodeUnpadded . encodeUtf8

public :: ProtocolData.SessionClientAssertionCasesJwk -> IO PublicKey
public jwk = do
  modulus <- unbase64 (ProtocolData.sessionClientAssertionCasesJwkN jwk)
  publicExponent <- unbase64 (ProtocolData.sessionClientAssertionCasesJwkE jwk)
  require "shared key is not RSA" (ProtocolData.sessionClientAssertionCasesJwkKty jwk == "RSA")
  pure (PublicKey (Bytes.length modulus) (os2ip modulus) (os2ip publicExponent))

clientAssertionCases :: FilePath -> FilePath -> IO ()
clientAssertionCases root protocol = do
  table <- ProtocolData.sessionClientAssertionCases protocol
  let thumbprints = ProtocolData.sessionClientAssertionCasesTableThumbprints table
      cases = ProtocolData.sessionClientAssertionCasesTableCases table
  require "client assertion authority has no cases" (not (null thumbprints) && not (null cases))
  forM_ thumbprints $ \row -> do
    key <- public (ProtocolData.sessionClientAssertionCasesThumbprintsItemJwk row)
    require "RSA thumbprint differs from RFC 7638" (Assertion.thumbprint key == ProtocolData.sessionClientAssertionCasesThumbprintsItemThumbprint row)
  pem <- Bytes.readFile (root </> "haskell/sdk/test/fixtures/client-assertion-test-only.pem")
  private <- either (ioError . userError . Text.unpack) pure (Assertion.privateKeyFromPem pem)
  nonRsa <- Bytes.readFile (root </> "haskell/sdk/test/fixtures/non-rsa-test-only.pem")
  forM_ [Bytes.empty, "not a key", nonRsa, pem <> pem, "unexpected prefix" <> pem, pem <> "unexpected suffix"] $ \bad ->
    require "PKCS#8 reader accepted an invalid or non-RSA document" (case Assertion.privateKeyFromPem bad of Left message -> not (Text.null message); Right _ -> False)
  forM_ cases $ \row -> do
    key <- public (ProtocolData.sessionClientAssertionCasesCasesItemJwk row)
    require "client assertion header differs from authority" (Assertion.assertionHeader key == toJSON (ProtocolData.sessionClientAssertionCasesCasesItemHeader row))
    let identity = ProtocolData.sessionClientAssertionCasesCasesItemClientId row
        endpoint = ProtocolData.sessionClientAssertionCasesCasesItemTokenEndpoint row
        issued = ProtocolData.sessionClientAssertionCasesCasesItemIssuedAt row
        nonce = ProtocolData.sessionClientAssertionCasesCasesItemJti row
        statedClaims = toJSON (ProtocolData.sessionClientAssertionCasesCasesItemClaims row)
    require
      "client assertion claims differ from authority"
      (Assertion.assertionClaims identity endpoint issued nonce == statedClaims)
    form <- Assertion.assertionForm private identity endpoint issued nonce
    require "assertion grant sends undeclared or missing fields" (sort (map fst form) == sort (ProtocolData.sessionClientAssertionCasesTableForm table))
    let expectedGrant = ProtocolData.sessionClientAssertionCasesTableGrantType table
        expectedType = ProtocolData.sessionClientAssertionCasesTableAssertionType table
    require "assertion grant changed its OAuth type" (lookup "grant_type" form == Just expectedGrant && lookup "client_assertion_type" form == Just expectedType)
    compact <- maybe (ioError (userError "assertion form lacks the signed proof")) pure (lookup "client_assertion" form)
    case Text.splitOn "." compact of
      [header, claims, signature] -> do
        headerValue <- unbase64 header >>= either (ioError . userError) pure . eitherDecodeStrict'
        claimValue <- unbase64 claims >>= either (ioError . userError) pure . eitherDecodeStrict'
        bytes <- unbase64 signature
        let input = encodeUtf8 (header <> "." <> claims)
        require "signed JWT header does not name its actual key" (headerValue == Assertion.assertionHeader (private_pub private))
        require "signed JWT changed the account's claims" (claimValue == statedClaims)
        require "actual RS256 signature did not verify" (RSA.verifyDigest (private_pub private) (hash input :: Digest SHA256) bytes)
        require "modified assertion verified" (not (RSA.verifyDigest (private_pub private) (hash (input <> "x") :: Digest SHA256) bytes))
      _ -> ioError (userError "client assertion is not one compact JWT")
  putStrLn "PASS all shared client-assertion cases, strict PKCS#8 RSA reading and real RS256 signature verification"
