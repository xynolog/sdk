module Xynolog.System (SystemNamespace, SystemNamespaceHealthCheck, SystemNamespaceStatus, newSystem, healthCheck, status) where

import Xynolog.Gateway qualified as Gateway
import Xynolog.Internal.Generated.Namespaces (SystemNamespaceHealthCheck, SystemNamespaceStatus)

data SystemNamespace = SystemNamespace Gateway.GatewayOperations

newSystem :: Gateway.GatewayOperations -> SystemNamespace
newSystem = SystemNamespace

healthCheck :: SystemNamespace -> SystemNamespaceHealthCheck
healthCheck (SystemNamespace gateway) = Gateway.healthCheck gateway

status :: SystemNamespace -> SystemNamespaceStatus
status (SystemNamespace gateway) = Gateway.getStatus gateway
