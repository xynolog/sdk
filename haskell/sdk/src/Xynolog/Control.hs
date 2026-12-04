-- Generated from protocol/specs/src/control/methods.json; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Control (ControlMethod (..), ControlNotification (..), controlErrorDataSchema, launcherAbout, rootsList, rootsInit, rootsForget, statusSnapshot, stackStart, stackStop, authLogin, authLogout, identityUseradd, identityUsersList, logsFollow, settingsList, settingsGet, settingsSet, settingsUnset, settingsPath, serviceHost, serviceRun, serviceSignal, notificationsProgress, notificationsUserAction, notificationsLog, notificationsServiceStarted, notificationsServiceOutput, notificationsCancelled) where

import Data.Text (Text)
import Xynolog.Types (AboutParams, AboutResult, AuthLoginParams, AuthLoginResult, AuthLogoutParams, AuthLogoutResult, Cancelled, ControlSender (..), IdentityUseraddParams, IdentityUseraddResult, IdentityUsersListParams, IdentityUsersListResult, LogRecord, LogsFollowParams, LogsFollowResult, Progress, RootsForgetParams, RootsForgetResult, RootsInitParams, RootsInitResult, RootsListParams, RootsListResult, ServiceHostParams, ServiceHostResult, ServiceOutput, ServiceRunParams, ServiceRunResult, ServiceSignalParams, ServiceSignalResult, ServiceStarted, Setting, SettingsGetParams, SettingsListParams, SettingsListResult, SettingsPathParams, SettingsPathResult, SettingsSetParams, SettingsUnsetParams, StackStartParams, StackStartResult, StackStopParams, StackStopResult, StatusSnapshotParams, StatusSnapshotResult, UserAction)

-- | A method of the control API: a request whose params are its type variable params, answered with its type variable result. Its params schema is the \$id of the schema a request's params are read against, a key of Xynolog.SchemaTexts.controlSchemas, and its result schema the \$id of the schema its result is read against.
data ControlMethod params result = ControlMethod
  { controlMethodName :: Text,
    controlMethodExclusive :: Bool,
    controlMethodSends :: [Text],
    controlMethodParamsSchema :: Text,
    controlMethodResultSchema :: Text
  }
  deriving (Eq, Show)

-- | A notification of the control API, whose params are its type variable params. Its params schema is the \$id of the schema its params are read against, a key of Xynolog.SchemaTexts.controlSchemas.
data ControlNotification params = ControlNotification
  { controlNotificationName :: Text,
    controlNotificationFrom :: ControlSender,
    controlNotificationParamsSchema :: Text
  }
  deriving (Eq, Show)

-- | The \$id of the schema a failed request's error data is read against.
controlErrorDataSchema :: Text
controlErrorDataSchema = "https://xynolog.org/protocol/ErrorData.json"

-- | What the launcher is: its version, the API versions it speaks, the runtimes it detects. It reads none of the machine's state.
launcherAbout :: ControlMethod AboutParams AboutResult
launcherAbout = ControlMethod {controlMethodName = "launcher.about", controlMethodExclusive = False, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/AboutParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/AboutResult.json"}

-- | Every knowledge base this machine knows: xynolog roots.
rootsList :: ControlMethod RootsListParams RootsListResult
rootsList = ControlMethod {controlMethodName = "roots.list", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/RootsListParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/RootsListResult.json"}

-- | Create and register a new local knowledge base: xynolog init.
rootsInit :: ControlMethod RootsInitParams RootsInitResult
rootsInit = ControlMethod {controlMethodName = "roots.init", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/RootsInitParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/RootsInitResult.json"}

-- | Remove one registry row, and no file: xynolog forget.
rootsForget :: ControlMethod RootsForgetParams RootsForgetResult
rootsForget = ControlMethod {controlMethodName = "roots.forget", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/RootsForgetParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/RootsForgetResult.json"}

-- | Each knowledge base's stack, and the services they share: xynolog status.
statusSnapshot :: ControlMethod StatusSnapshotParams StatusSnapshotResult
statusSnapshot = ControlMethod {controlMethodName = "status.snapshot", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/StatusSnapshotParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/StatusSnapshotResult.json"}

-- | Start a stack, or some of its services: xynolog start.
stackStart :: ControlMethod StackStartParams StackStartResult
stackStart = ControlMethod {controlMethodName = "stack.start", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/StackStartParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/StackStartResult.json"}

-- | Stop a stack, or some of its services: xynolog stop.
stackStop :: ControlMethod StackStopParams StackStopResult
stackStop = ControlMethod {controlMethodName = "stack.stop", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/StackStopParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/StackStopResult.json"}

-- | Sign in at the issuer a stack's knowledge base trusts, by the device grant, and keep the session in the launcher's store: xynolog login. Exclusive while it finds the stack; the wait for the person is not.
authLogin :: ControlMethod AuthLoginParams AuthLoginResult
authLogin = ControlMethod {controlMethodName = "auth.login", controlMethodExclusive = True, controlMethodSends = ["notifications/userAction"], controlMethodParamsSchema = "https://xynolog.org/protocol/AuthLoginParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/AuthLoginResult.json"}

-- | End the launcher's session for a stack: xynolog logout.
authLogout :: ControlMethod AuthLogoutParams AuthLogoutResult
authLogout = ControlMethod {controlMethodName = "auth.logout", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/AuthLogoutParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/AuthLogoutResult.json"}

-- | Create an account in a local knowledge base's launcher-managed Keycloak realm: xynolog useradd. A supplied password is secret request data and is never narrated or persisted; a generated password is returned once in the result.
identityUseradd :: ControlMethod IdentityUseraddParams IdentityUseraddResult
identityUseradd = ControlMethod {controlMethodName = "identity.useradd", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/IdentityUseraddParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/IdentityUseraddResult.json"}

-- | List accounts in one local knowledge base's launcher-managed Keycloak realm. Passwords and tokens are never returned.
identityUsersList :: ControlMethod IdentityUsersListParams IdentityUsersListResult
identityUsersList = ControlMethod {controlMethodName = "identity.users.list", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/IdentityUsersListParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/IdentityUsersListResult.json"}

-- | Follow a stack's service logs until the client cancels or every source ends: xynolog logs. Exclusive while it finds the containers; the follow is not.
logsFollow :: ControlMethod LogsFollowParams LogsFollowResult
logsFollow = ControlMethod {controlMethodName = "logs.follow", controlMethodExclusive = True, controlMethodSends = ["notifications/log"], controlMethodParamsSchema = "https://xynolog.org/protocol/LogsFollowParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/LogsFollowResult.json"}

-- | Every setting the launcher keeps: xynolog settings.
settingsList :: ControlMethod SettingsListParams SettingsListResult
settingsList = ControlMethod {controlMethodName = "settings.list", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsListParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/SettingsListResult.json"}

-- | One setting: xynolog settings \<name>.
settingsGet :: ControlMethod SettingsGetParams Setting
settingsGet = ControlMethod {controlMethodName = "settings.get", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsGetParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/Setting.json"}

-- | Set a setting, checked as a start would check it: xynolog settings \<name> \<value>.
settingsSet :: ControlMethod SettingsSetParams Setting
settingsSet = ControlMethod {controlMethodName = "settings.set", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsSetParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/Setting.json"}

-- | Return a setting to its default: xynolog settings \<name> --unset.
settingsUnset :: ControlMethod SettingsUnsetParams Setting
settingsUnset = ControlMethod {controlMethodName = "settings.unset", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsUnsetParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/Setting.json"}

-- | Where a machine document is: xynolog settings \<document> --path.
settingsPath :: ControlMethod SettingsPathParams SettingsPathResult
settingsPath = ControlMethod {controlMethodName = "settings.path", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsPathParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/SettingsPathResult.json"}

-- | Where this machine and a run's instance meet under a runtime: the host address an instance's ports are published on and its dials of this machine go to. A caller asks it before it writes an instance's document.
serviceHost :: ControlMethod ServiceHostParams ServiceHostResult
serviceHost = ControlMethod {controlMethodName = "service.host", controlMethodExclusive = False, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/ServiceHostParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/ServiceHostResult.json"}

-- | Run one instance of a knowledge base's own service once, from the image its stack documents name, unsupervised, on the caller's document, arguments, environment and mounts, and answer when it exits: xynolog run. Exclusive until its container runs; the wait for its exit is not.
serviceRun :: ControlMethod ServiceRunParams ServiceRunResult
serviceRun = ControlMethod {controlMethodName = "service.run", controlMethodExclusive = True, controlMethodSends = ["notifications/serviceStarted", "notifications/serviceOutput"], controlMethodParamsSchema = "https://xynolog.org/protocol/ServiceRunParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/ServiceRunResult.json"}

-- | Send a run's instance SIGTERM, then SIGKILL if it outlives 15 seconds, or SIGKILL at once: xynolog signal.
serviceSignal :: ControlMethod ServiceSignalParams ServiceSignalResult
serviceSignal = ControlMethod {controlMethodName = "service.signal", controlMethodExclusive = False, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/ServiceSignalParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/ServiceSignalResult.json"}

-- | A line of what a request is doing.
notificationsProgress :: ControlNotification Progress
notificationsProgress = ControlNotification {controlNotificationName = "notifications/progress", controlNotificationFrom = ControlSenderLauncher, controlNotificationParamsSchema = "https://xynolog.org/protocol/Progress.json"}

-- | A sign-in waits for a person to enter a code.
notificationsUserAction :: ControlNotification UserAction
notificationsUserAction = ControlNotification {controlNotificationName = "notifications/userAction", controlNotificationFrom = ControlSenderLauncher, controlNotificationParamsSchema = "https://xynolog.org/protocol/UserAction.json"}

-- | A line a followed service wrote.
notificationsLog :: ControlNotification LogRecord
notificationsLog = ControlNotification {controlNotificationName = "notifications/log", controlNotificationFrom = ControlSenderLauncher, controlNotificationParamsSchema = "https://xynolog.org/protocol/LogRecord.json"}

-- | A run's instance is running.
notificationsServiceStarted :: ControlNotification ServiceStarted
notificationsServiceStarted = ControlNotification {controlNotificationName = "notifications/serviceStarted", controlNotificationFrom = ControlSenderLauncher, controlNotificationParamsSchema = "https://xynolog.org/protocol/ServiceStarted.json"}

-- | A line a run's instance wrote.
notificationsServiceOutput :: ControlNotification ServiceOutput
notificationsServiceOutput = ControlNotification {controlNotificationName = "notifications/serviceOutput", controlNotificationFrom = ControlSenderLauncher, controlNotificationParamsSchema = "https://xynolog.org/protocol/ServiceOutput.json"}

-- | The client gives up on a request.
notificationsCancelled :: ControlNotification Cancelled
notificationsCancelled = ControlNotification {controlNotificationName = "notifications/cancelled", controlNotificationFrom = ControlSenderClient, controlNotificationParamsSchema = "https://xynolog.org/protocol/Cancelled.json"}
