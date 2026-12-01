module Xynolog.Internal.Auth (AuthNamespace, newAuth, me, meHolding, mediaToken, protectedResourceMetadata) where

import Data.Text (Text)
import Xynolog.Gateway
import Xynolog.Internal.Generated.Namespaces (AuthNamespaceMe, AuthNamespaceMediaToken, AuthNamespaceProtectedResourceMetadata)
import Xynolog.Types (UserResponse)

data AuthNamespace = AuthNamespace GatewayOperations

newAuth :: GatewayOperations -> AuthNamespace
newAuth = AuthNamespace

me :: AuthNamespace -> AuthNamespaceMe
me (AuthNamespace gateway) = getCurrentUser gateway Nothing

-- | Who the gateway says the token given is, asked once: neither renewed nor
-- quarantined when it is refused. A session validates its token by it.
meHolding :: AuthNamespace -> Text -> IO UserResponse
meHolding (AuthNamespace gateway) token = getCurrentUser gateway (Just token)

mediaToken :: AuthNamespace -> AuthNamespaceMediaToken
mediaToken (AuthNamespace gateway) = getMediaToken gateway

protectedResourceMetadata :: AuthNamespace -> AuthNamespaceProtectedResourceMetadata
protectedResourceMetadata (AuthNamespace gateway) = getProtectedResourceMetadata gateway
