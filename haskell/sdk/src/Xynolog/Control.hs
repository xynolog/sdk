-- Generated from protocol/specs/src/control/methods.json; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Control (ControlMethod (..), ControlNotification (..), controlErrorDataSchema, launcherAbout, runtimesStatus, runtimeStart, rootsList, rootsInit, rootsForget, statusSnapshot, stackStart, stackStop, authLogin, authLogout, identityUseradd, identityUsersList, identityWorkersList, identityWorkersGrant, identityWorkersRevoke, workersList, workersAdd, workersRemove, workersGive, workersWithdraw, logsFollow, settingsList, settingsGet, settingsSet, settingsUnset, settingsPath, serviceHost, serviceRun, serviceSignal, notificationsProgress, notificationsUserAction, notificationsLog, notificationsServiceStarted, notificationsServiceOutput, notificationsCancelled) where

import Data.Text (Text)
import Xynolog.Types (AboutParams, AboutResult, AuthLoginParams, AuthLoginResult, AuthLogoutParams, AuthLogoutResult, Cancelled, ControlSender (..), IdentityUseraddParams, IdentityUseraddResult, IdentityUsersListParams, IdentityUsersListResult, IdentityWorkersGrantParams, IdentityWorkersGrantResult, IdentityWorkersListParams, IdentityWorkersListResult, IdentityWorkersRevokeParams, LogRecord, LogsFollowParams, LogsFollowResult, MachineWorker, Progress, RootsForgetParams, RootsForgetResult, RootsInitParams, RootsInitResult, RootsListParams, RootsListResult, RuntimeStartParams, RuntimeStartResult, RuntimesStatusParams, RuntimesStatusResult, ServiceHostParams, ServiceHostResult, ServiceOutput, ServiceRunParams, ServiceRunResult, ServiceSignalParams, ServiceSignalResult, ServiceStarted, Setting, SettingsGetParams, SettingsListParams, SettingsListResult, SettingsPathParams, SettingsPathResult, SettingsSetParams, SettingsUnsetParams, StackStartParams, StackStartResult, StackStopParams, StackStopResult, StatusSnapshotParams, StatusSnapshotResult, UserAction, WorkersAddParams, WorkersGiveParams, WorkersListParams, WorkersListResult, WorkersRemoveParams, WorkersWithdrawParams)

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

-- | What the launcher is: its version and the API versions it speaks. It reads none of the machine's state.
launcherAbout :: ControlMethod AboutParams AboutResult
launcherAbout = ControlMethod {controlMethodName = "launcher.about", controlMethodExclusive = False, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/AboutParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/AboutResult.json"}

-- | Each container runtime the launcher drives: whether this machine has it, and whether it answers, every one asked at once and each within 10 seconds; and the machine's choice. A start asks its runtime the same way before it reads a secret.
runtimesStatus :: ControlMethod RuntimesStatusParams RuntimesStatusResult
runtimesStatus = ControlMethod {controlMethodName = "runtimes.status", controlMethodExclusive = False, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/RuntimesStatusParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/RuntimesStatusResult.json"}

-- | Start a container runtime this machine has, and answer once it answers, or fail after 120 seconds: xynolog runtime start. A runtime the launcher cannot start (another vendor's docker, a daemon the system's service manager runs) is refused with control.runtime-not-startable, and its message says how.
runtimeStart :: ControlMethod RuntimeStartParams RuntimeStartResult
runtimeStart = ControlMethod {controlMethodName = "runtime.start", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/RuntimeStartParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/RuntimeStartResult.json"}

-- | Every knowledge base this machine knows: xynolog roots.
rootsList :: ControlMethod RootsListParams RootsListResult
rootsList = ControlMethod {controlMethodName = "roots.list", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/RootsListParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/RootsListResult.json"}

-- | Create and register a new local knowledge base: xynolog init.
rootsInit :: ControlMethod RootsInitParams RootsInitResult
rootsInit = ControlMethod {controlMethodName = "roots.init", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/RootsInitParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/RootsInitResult.json"}

-- | Remove one registry row, and no file: xynolog forget.
rootsForget :: ControlMethod RootsForgetParams RootsForgetResult
rootsForget = ControlMethod {controlMethodName = "roots.forget", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/RootsForgetParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/RootsForgetResult.json"}

-- | Each knowledge base's stack, and the services they share: xynolog status. A service under a runtime that does not answer reads unknown, and is not inspected.
statusSnapshot :: ControlMethod StatusSnapshotParams StatusSnapshotResult
statusSnapshot = ControlMethod {controlMethodName = "status.snapshot", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/StatusSnapshotParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/StatusSnapshotResult.json"}

-- | Start a stack, or some of its services: xynolog start. Before it reads a secret, it asks its runtime as runtimes.status does, and refuses with control.runtime-not-running or control.runtime-not-answering when the runtime does not answer, and with control.image-missing when an image the stack's documents name as built on this machine is not here.
stackStart :: ControlMethod StackStartParams StackStartResult
stackStart = ControlMethod {controlMethodName = "stack.start", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/StackStartParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/StackStartResult.json"}

-- | Stop a stack, or some of its services: xynolog stop.
stackStop :: ControlMethod StackStopParams StackStopResult
stackStop = ControlMethod {controlMethodName = "stack.stop", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/StackStopParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/StackStopResult.json"}

-- | Sign in at the issuer a stack's knowledge base trusts, by the device grant, and keep the session in the launcher's store: xynolog login. Exclusive until it has sent the device code; the wait for the person is not.
authLogin :: ControlMethod AuthLoginParams AuthLoginResult
authLogin = ControlMethod {controlMethodName = "auth.login", controlMethodExclusive = True, controlMethodSends = ["notifications/progress", "notifications/userAction"], controlMethodParamsSchema = "https://xynolog.org/protocol/AuthLoginParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/AuthLoginResult.json"}

-- | End the launcher's session for a stack: xynolog logout.
authLogout :: ControlMethod AuthLogoutParams AuthLogoutResult
authLogout = ControlMethod {controlMethodName = "auth.logout", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/AuthLogoutParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/AuthLogoutResult.json"}

-- | Create an account in a local knowledge base's launcher-managed Keycloak realm: xynolog useradd. A supplied password is secret request data and is never narrated or persisted; a generated password is returned once in the result.
identityUseradd :: ControlMethod IdentityUseraddParams IdentityUseraddResult
identityUseradd = ControlMethod {controlMethodName = "identity.useradd", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/IdentityUseraddParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/IdentityUseraddResult.json"}

-- | List accounts in one local knowledge base's launcher-managed Keycloak realm. Passwords and tokens are never returned.
identityUsersList :: ControlMethod IdentityUsersListParams IdentityUsersListResult
identityUsersList = ControlMethod {controlMethodName = "identity.users.list", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/IdentityUsersListParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/IdentityUsersListResult.json"}

-- | List the workers other people run that one local knowledge base's launcher-managed Keycloak realm lets in: xynolog identity workers. A worker is not listed as a person, and no key is returned.
identityWorkersList :: ControlMethod IdentityWorkersListParams IdentityWorkersListResult
identityWorkersList = ControlMethod {controlMethodName = "identity.workers.list", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/IdentityWorkersListParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/IdentityWorkersListResult.json"}

-- | Let in a worker somebody else runs, by the public half of its key: xynolog identity grant. Granting a name again gives its account the key stated.
identityWorkersGrant :: ControlMethod IdentityWorkersGrantParams IdentityWorkersGrantResult
identityWorkersGrant = ControlMethod {controlMethodName = "identity.workers.grant", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/IdentityWorkersGrantParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/IdentityWorkersGrantResult.json"}

-- | Take a worker somebody else runs out of the realm, account and all, and answer those that remain: xynolog identity revoke.
identityWorkersRevoke :: ControlMethod IdentityWorkersRevokeParams IdentityWorkersListResult
identityWorkersRevoke = ControlMethod {controlMethodName = "identity.workers.revoke", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/IdentityWorkersRevokeParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/IdentityWorkersListResult.json"}

-- | The workers this machine can run, whoever defines each, with the knowledge bases each is switched on for: xynolog worker list.
workersList :: ControlMethod WorkersListParams WorkersListResult
workersList = ControlMethod {controlMethodName = "workers.list", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/WorkersListParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/WorkersListResult.json"}

-- | Add a worker this machine provides, with a key of its own and the models it is given: xynolog worker add. It does not run yet, and is off at every knowledge base that has started before: xynolog worker kb add switches it on.
workersAdd :: ControlMethod WorkersAddParams MachineWorker
workersAdd = ControlMethod {controlMethodName = "workers.add", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/WorkersAddParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/MachineWorker.json"}

-- | Remove a worker this machine provides, and answer those that remain: xynolog worker remove. It is stopped, gives back what it holds wherever a stack runs, its accounts here are locked, and its key is destroyed. What it did stays in each record under its name.
workersRemove :: ControlMethod WorkersRemoveParams WorkersListResult
workersRemove = ControlMethod {controlMethodName = "workers.remove", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/WorkersRemoveParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/WorkersListResult.json"}

-- | Switch a worker on for one local knowledge base: xynolog worker kb add. Where that stack runs, the worker has its account and works there when this is answered; where it does not, from its next start.
workersGive :: ControlMethod WorkersGiveParams MachineWorker
workersGive = ControlMethod {controlMethodName = "workers.give", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/WorkersGiveParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/MachineWorker.json"}

-- | Switch a worker off for one local knowledge base: xynolog worker kb remove. It gives back what it holds there and its account there is locked, at once where that stack runs, and otherwise when it next starts. At an issuer somebody else runs, its account is theirs to lock, and a warning in the progress says so. Switched on again, it is the same worker in the record.
workersWithdraw :: ControlMethod WorkersWithdrawParams MachineWorker
workersWithdraw = ControlMethod {controlMethodName = "workers.withdraw", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/WorkersWithdrawParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/MachineWorker.json"}

-- | Follow a stack's service logs until the client cancels or every source ends: xynolog logs. Exclusive while it finds the containers; the follow is not.
logsFollow :: ControlMethod LogsFollowParams LogsFollowResult
logsFollow = ControlMethod {controlMethodName = "logs.follow", controlMethodExclusive = True, controlMethodSends = ["notifications/progress", "notifications/log"], controlMethodParamsSchema = "https://xynolog.org/protocol/LogsFollowParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/LogsFollowResult.json"}

-- | Every setting the launcher keeps: xynolog settings.
settingsList :: ControlMethod SettingsListParams SettingsListResult
settingsList = ControlMethod {controlMethodName = "settings.list", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsListParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/SettingsListResult.json"}

-- | One setting: xynolog settings \<name>.
settingsGet :: ControlMethod SettingsGetParams Setting
settingsGet = ControlMethod {controlMethodName = "settings.get", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsGetParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/Setting.json"}

-- | Set a setting, checked as a start would check it: xynolog settings \<name> \<value>.
settingsSet :: ControlMethod SettingsSetParams Setting
settingsSet = ControlMethod {controlMethodName = "settings.set", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsSetParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/Setting.json"}

-- | Return a setting to its default: xynolog settings \<name> --unset.
settingsUnset :: ControlMethod SettingsUnsetParams Setting
settingsUnset = ControlMethod {controlMethodName = "settings.unset", controlMethodExclusive = True, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsUnsetParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/Setting.json"}

-- | Where a machine document is: xynolog settings \<document> --path.
settingsPath :: ControlMethod SettingsPathParams SettingsPathResult
settingsPath = ControlMethod {controlMethodName = "settings.path", controlMethodExclusive = True, controlMethodSends = [], controlMethodParamsSchema = "https://xynolog.org/protocol/SettingsPathParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/SettingsPathResult.json"}

-- | Where this machine and a run's instance meet under a runtime: the host address an instance's ports are published on and its dials of this machine go to. A caller asks it before it writes an instance's document.
serviceHost :: ControlMethod ServiceHostParams ServiceHostResult
serviceHost = ControlMethod {controlMethodName = "service.host", controlMethodExclusive = False, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/ServiceHostParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/ServiceHostResult.json"}

-- | Run one instance of a knowledge base's own service once, from the image its stack documents name, unsupervised, on the caller's document, arguments, environment and mounts, and answer when it exits: xynolog run. Exclusive until its container runs; the wait for its exit is not.
serviceRun :: ControlMethod ServiceRunParams ServiceRunResult
serviceRun = ControlMethod {controlMethodName = "service.run", controlMethodExclusive = True, controlMethodSends = ["notifications/progress", "notifications/serviceStarted", "notifications/serviceOutput"], controlMethodParamsSchema = "https://xynolog.org/protocol/ServiceRunParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/ServiceRunResult.json"}

-- | Send a run's instance SIGTERM, then SIGKILL if it outlives 30 seconds, or SIGKILL at once: xynolog signal.
serviceSignal :: ControlMethod ServiceSignalParams ServiceSignalResult
serviceSignal = ControlMethod {controlMethodName = "service.signal", controlMethodExclusive = False, controlMethodSends = ["notifications/progress"], controlMethodParamsSchema = "https://xynolog.org/protocol/ServiceSignalParams.json", controlMethodResultSchema = "https://xynolog.org/protocol/ServiceSignalResult.json"}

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
