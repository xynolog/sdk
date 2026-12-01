{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Gateway (GatewayOperations (..), gatewayUrl) where

import Data.Aeson (toJSON)
import Data.Text (Text)
import Data.Text qualified as T
import Xynolog.HostName (isValidHostname)
import Xynolog.Internal.Required (faultOf, faultSaid)
import Xynolog.Types

data GatewayOperations = GatewayOperations
  { -- | Who the gateway says a token is: the transport's own, or the one given,
    -- which is neither renewed nor quarantined when it is refused. Either ask
    -- is a read, sent once more when it got no answer.
    getCurrentUser :: Maybe Text -> IO UserResponse,
    -- | Who the gateway says the token given is, asked once, as an agent's
    -- naming request is: never sent again, and the token neither renewed nor
    -- quarantined when it is refused.
    getCurrentUserOnce :: Text -> IO UserResponse,
    getMediaToken :: ResourceId -> IO MediaTokenResponse,
    getProtectedResourceMetadata :: IO ProtectedResourceMetadata,
    healthCheck :: IO HealthResponse,
    getStatus :: IO StatusResponse
  }

-- Preserve a numeric-looking host as a name; URL parsers may reinterpret it.
gatewayUrl :: HttpEndpoint -> Either Text Text
gatewayUrl endpoint = do
  maybe (Right ()) (Left . faultSaid) (faultOf "HttpEndpoint" (toJSON endpoint))
  if not (isValidHostname (httpEndpointHost endpoint))
    then Left "invalid gateway hostname"
    else
      Right
        ( httpEndpointProtocolText (httpEndpointProtocol endpoint)
            <> "://"
            <> T.toLower (httpEndpointHost endpoint)
            <> ":"
            <> T.pack (show (httpEndpointPort endpoint))
        )
