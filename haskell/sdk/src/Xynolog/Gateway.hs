{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Gateway (GatewayOperations (..), gatewayUrl) where

import Data.Aeson (toJSON)
import Data.Text (Text)
import Data.Text qualified as T
import Xynolog.HostName (isValidHostname)
import Xynolog.Internal.Generated.FaultSaid (said)
import Xynolog.Internal.Required (faultOf)
import Xynolog.Types

data GatewayOperations = GatewayOperations
  { -- | Who the gateway says a token is: the transport's own, asked as the
    -- transport rule says; or the one given, asked as a session asks it, which
    -- is neither renewed nor quarantined when it is refused and is sent once
    -- more only when it got no answer, every answer being the gateway's word.
    getCurrentUser :: Maybe Text -> IO UserResponse,
    -- | Who the gateway says the token given is, asked once, as an agent's
    -- naming request is: never sent again, and the token neither renewed nor
    -- quarantined when it is refused.
    getCurrentUserOnce :: Text -> IO UserResponse,
    -- | The address that opens the one file of the resource that has the
    -- checksum given, for a reader given an address and nothing else, such as
    -- a media player. It is good for as long as its answer says, counted from
    -- when it was asked for, and each call asks for a new one.
    getMediaUrl :: ResourceId -> Text -> IO MediaUrl,
    getProtectedResourceMetadata :: IO ProtectedResourceMetadata,
    healthCheck :: IO HealthResponse,
    getStatus :: IO StatusResponse
  }

-- Preserve a numeric-looking host as a name; URL parsers may reinterpret it.
gatewayUrl :: HttpEndpoint -> Either Text Text
gatewayUrl endpoint = do
  maybe (Right ()) (Left . said) (faultOf "HttpEndpoint" (toJSON endpoint))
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
