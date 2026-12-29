-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ServiceStatus (ServiceStatus (..), ServiceStatusState (..), serviceStatusStateText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ServiceContainer
import Xynolog.Internal.Generated.Models.ServiceGroup
import Xynolog.Internal.Generated.Models.ServiceRole
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ServiceStatus = ServiceStatus
  { serviceStatusRole :: ServiceRole,
    serviceStatusWorker :: Maybe WorkerName,
    serviceStatusGroup :: ServiceGroup,
    serviceStatusProduct :: Maybe Text,
    serviceStatusRunsOn :: Maybe Text,
    serviceStatusState :: ServiceStatusState,
    serviceStatusContainerState :: Maybe Text,
    serviceStatusContainer :: Maybe ServiceContainer,
    serviceStatusHealthy :: Bool,
    serviceStatusCounted :: Bool,
    serviceStatusProbe :: Maybe Text,
    serviceStatusPage :: Maybe Text,
    serviceStatusRealm :: Maybe Text,
    serviceStatusServes :: Maybe [Text]
  }
  deriving (Eq, Show)

instance FromJSON ServiceStatus where parseJSON = checked "ServiceStatus" $ withObject "ServiceStatus" (\fields -> ServiceStatus <$> (fields .: "role") <*> optional fields "worker" <*> (fields .: "group") <*> optional fields "product" <*> optional fields "runsOn" <*> (fields .: "state") <*> optional fields "containerState" <*> optional fields "container" <*> (fields .: "healthy") <*> (fields .: "counted") <*> optional fields "probe" <*> optional fields "page" <*> optional fields "realm" <*> optional fields "serves")

instance ToJSON ServiceStatus where toJSON value = Object (KM.fromList (concat [[("role", toJSON (serviceStatusRole value))], optionalPair "worker" (serviceStatusWorker value), [("group", toJSON (serviceStatusGroup value))], optionalPair "product" (serviceStatusProduct value), optionalPair "runsOn" (serviceStatusRunsOn value), [("state", toJSON (serviceStatusState value))], optionalPair "containerState" (serviceStatusContainerState value), optionalPair "container" (serviceStatusContainer value), [("healthy", toJSON (serviceStatusHealthy value))], [("counted", toJSON (serviceStatusCounted value))], optionalPair "probe" (serviceStatusProbe value), optionalPair "page" (serviceStatusPage value), optionalPair "realm" (serviceStatusRealm value), optionalPair "serves" (serviceStatusServes value)]))

instance Held ServiceStatus where heldAs _ = Component "ServiceStatus"

data ServiceStatusState = ServiceStatusStateRunning | ServiceStatusStateStopped | ServiceStatusStateReachable | ServiceStatusStateUnreachable | ServiceStatusStateAbsent | ServiceStatusStateNotConfigured | ServiceStatusStateUnknown deriving (Eq, Show)

instance FromJSON ServiceStatusState where parseJSON = \value -> if value == String "running" then pure ServiceStatusStateRunning else if value == String "stopped" then pure ServiceStatusStateStopped else if value == String "reachable" then pure ServiceStatusStateReachable else if value == String "unreachable" then pure ServiceStatusStateUnreachable else if value == String "absent" then pure ServiceStatusStateAbsent else if value == String "not-configured" then pure ServiceStatusStateNotConfigured else if value == String "unknown" then pure ServiceStatusStateUnknown else fail "unknown enumeration member"

instance ToJSON ServiceStatusState where
  toJSON ServiceStatusStateRunning = String "running"
  toJSON ServiceStatusStateStopped = String "stopped"
  toJSON ServiceStatusStateReachable = String "reachable"
  toJSON ServiceStatusStateUnreachable = String "unreachable"
  toJSON ServiceStatusStateAbsent = String "absent"
  toJSON ServiceStatusStateNotConfigured = String "not-configured"
  toJSON ServiceStatusStateUnknown = String "unknown"

serviceStatusStateText :: ServiceStatusState -> Text
serviceStatusStateText ServiceStatusStateRunning = "running"
serviceStatusStateText ServiceStatusStateStopped = "stopped"
serviceStatusStateText ServiceStatusStateReachable = "reachable"
serviceStatusStateText ServiceStatusStateUnreachable = "unreachable"
serviceStatusStateText ServiceStatusStateAbsent = "absent"
serviceStatusStateText ServiceStatusStateNotConfigured = "not-configured"
serviceStatusStateText ServiceStatusStateUnknown = "unknown"
