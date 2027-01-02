# Generated from protocol/specs/src/control/methods.json; do not edit.
# Regenerate: make generate (codegen/lib/python_types/python_types.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""The launcher's control API: its version, each of its notifications, and each of its methods,
with the models of what each carries. A request that fails carries its error's data as
`ErrorData`.
"""

from collections.abc import Mapping
from types import MappingProxyType
from typing import Final

from xynolog.control import AnyControlMethod, AnyControlNotification, ControlMethod, ControlNotification
from xynolog.types import (
    AboutParams,
    AboutResult,
    ApiVersion,
    AuthLoginParams,
    AuthLoginResult,
    AuthLogoutParams,
    AuthLogoutResult,
    Cancelled,
    IdentityUseraddParams,
    IdentityUseraddResult,
    IdentityUsersListParams,
    IdentityUsersListResult,
    IdentityWorkersGrantParams,
    IdentityWorkersGrantResult,
    IdentityWorkersListParams,
    IdentityWorkersListResult,
    IdentityWorkersRevokeParams,
    LogRecord,
    LogsFollowParams,
    LogsFollowResult,
    MachineWorker,
    Progress,
    RootsForgetParams,
    RootsForgetResult,
    RootsInitParams,
    RootsInitResult,
    RootsListParams,
    RootsListResult,
    RuntimeStartParams,
    RuntimeStartResult,
    RuntimesStatusParams,
    RuntimesStatusResult,
    ServiceHostParams,
    ServiceHostResult,
    ServiceOutput,
    ServiceRunParams,
    ServiceRunResult,
    ServiceSignalParams,
    ServiceSignalResult,
    ServiceStarted,
    Setting,
    SettingsGetParams,
    SettingsListParams,
    SettingsListResult,
    SettingsPathParams,
    SettingsPathResult,
    SettingsSetParams,
    SettingsUnsetParams,
    StackStartParams,
    StackStartResult,
    StackStopParams,
    StackStopResult,
    StatusSnapshotParams,
    StatusSnapshotResult,
    UserAction,
    WorkersAddParams,
    WorkersGiveParams,
    WorkersListParams,
    WorkersListResult,
    WorkersRemoveParams,
    WorkersWithdrawParams,
)

__all__ = [
    "AUTH_LOGIN",
    "AUTH_LOGOUT",
    "CONTROL_API_VERSION",
    "CONTROL_ERROR_DATA_SCHEMA",
    "CONTROL_METHODS",
    "CONTROL_NOTIFICATIONS",
    "IDENTITY_USERADD",
    "IDENTITY_USERS_LIST",
    "IDENTITY_WORKERS_GRANT",
    "IDENTITY_WORKERS_LIST",
    "IDENTITY_WORKERS_REVOKE",
    "LAUNCHER_ABOUT",
    "LOGS_FOLLOW",
    "NOTIFICATIONS_CANCELLED",
    "NOTIFICATIONS_LOG",
    "NOTIFICATIONS_PROGRESS",
    "NOTIFICATIONS_SERVICE_OUTPUT",
    "NOTIFICATIONS_SERVICE_STARTED",
    "NOTIFICATIONS_USER_ACTION",
    "ROOTS_FORGET",
    "ROOTS_INIT",
    "ROOTS_LIST",
    "RUNTIMES_STATUS",
    "RUNTIME_START",
    "SERVICE_HOST",
    "SERVICE_RUN",
    "SERVICE_SIGNAL",
    "SETTINGS_GET",
    "SETTINGS_LIST",
    "SETTINGS_PATH",
    "SETTINGS_SET",
    "SETTINGS_UNSET",
    "STACK_START",
    "STACK_STOP",
    "STATUS_SNAPSHOT",
    "WORKERS_ADD",
    "WORKERS_GIVE",
    "WORKERS_LIST",
    "WORKERS_REMOVE",
    "WORKERS_WITHDRAW",
]

CONTROL_API_VERSION: Final[ApiVersion] = "control.xynolog.org/v1alpha1"
"""The version of the control API these tables state, which every request's params state."""

CONTROL_ERROR_DATA_SCHEMA: Final = "https://xynolog.org/protocol/ErrorData.json"
"""The `$id` of the schema a failed request's error data is read against."""

NOTIFICATIONS_PROGRESS: Final = ControlNotification[Progress](
    name="notifications/progress",
    sent_by="launcher",
    params=Progress,
    params_schema="https://xynolog.org/protocol/Progress.json",
)
"""A line of what a request is doing."""

NOTIFICATIONS_USER_ACTION: Final = ControlNotification[UserAction](
    name="notifications/userAction",
    sent_by="launcher",
    params=UserAction,
    params_schema="https://xynolog.org/protocol/UserAction.json",
)
"""A sign-in waits for a person to enter a code."""

NOTIFICATIONS_LOG: Final = ControlNotification[LogRecord](
    name="notifications/log",
    sent_by="launcher",
    params=LogRecord,
    params_schema="https://xynolog.org/protocol/LogRecord.json",
)
"""A line a followed service wrote."""

NOTIFICATIONS_SERVICE_STARTED: Final = ControlNotification[ServiceStarted](
    name="notifications/serviceStarted",
    sent_by="launcher",
    params=ServiceStarted,
    params_schema="https://xynolog.org/protocol/ServiceStarted.json",
)
"""A run's instance is running."""

NOTIFICATIONS_SERVICE_OUTPUT: Final = ControlNotification[ServiceOutput](
    name="notifications/serviceOutput",
    sent_by="launcher",
    params=ServiceOutput,
    params_schema="https://xynolog.org/protocol/ServiceOutput.json",
)
"""A line a run's instance wrote."""

NOTIFICATIONS_CANCELLED: Final = ControlNotification[Cancelled](
    name="notifications/cancelled",
    sent_by="client",
    params=Cancelled,
    params_schema="https://xynolog.org/protocol/Cancelled.json",
)
"""The client gives up on a request."""

LAUNCHER_ABOUT: Final = ControlMethod[AboutParams, AboutResult](
    name="launcher.about",
    params=AboutParams,
    result=AboutResult,
    params_schema="https://xynolog.org/protocol/AboutParams.json",
    result_schema="https://xynolog.org/protocol/AboutResult.json",
    exclusive=False,
    sends=(),
)
"""What the launcher is: its version and the API versions it speaks. It reads none of the machine's
state.
"""

RUNTIMES_STATUS: Final = ControlMethod[RuntimesStatusParams, RuntimesStatusResult](
    name="runtimes.status",
    params=RuntimesStatusParams,
    result=RuntimesStatusResult,
    params_schema="https://xynolog.org/protocol/RuntimesStatusParams.json",
    result_schema="https://xynolog.org/protocol/RuntimesStatusResult.json",
    exclusive=False,
    sends=(),
)
"""Each container runtime the launcher drives: whether this machine has it, and whether it answers,
every one asked at once and each within 10 seconds; and the machine's choice. A start asks its
runtime the same way before it reads a secret.
"""

RUNTIME_START: Final = ControlMethod[RuntimeStartParams, RuntimeStartResult](
    name="runtime.start",
    params=RuntimeStartParams,
    result=RuntimeStartResult,
    params_schema="https://xynolog.org/protocol/RuntimeStartParams.json",
    result_schema="https://xynolog.org/protocol/RuntimeStartResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Start a container runtime this machine has, and answer once it answers, or fail after 120
seconds: xynolog runtime start. A runtime the launcher cannot start (another vendor's docker, a
daemon the system's service manager runs) is refused with control.runtime-not-startable, and its
message says how.
"""

ROOTS_LIST: Final = ControlMethod[RootsListParams, RootsListResult](
    name="roots.list",
    params=RootsListParams,
    result=RootsListResult,
    params_schema="https://xynolog.org/protocol/RootsListParams.json",
    result_schema="https://xynolog.org/protocol/RootsListResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Every knowledge base this machine knows: xynolog roots."""

ROOTS_INIT: Final = ControlMethod[RootsInitParams, RootsInitResult](
    name="roots.init",
    params=RootsInitParams,
    result=RootsInitResult,
    params_schema="https://xynolog.org/protocol/RootsInitParams.json",
    result_schema="https://xynolog.org/protocol/RootsInitResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Create and register a new local knowledge base: xynolog init."""

ROOTS_FORGET: Final = ControlMethod[RootsForgetParams, RootsForgetResult](
    name="roots.forget",
    params=RootsForgetParams,
    result=RootsForgetResult,
    params_schema="https://xynolog.org/protocol/RootsForgetParams.json",
    result_schema="https://xynolog.org/protocol/RootsForgetResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Remove one registry row, and no file: xynolog forget."""

STATUS_SNAPSHOT: Final = ControlMethod[StatusSnapshotParams, StatusSnapshotResult](
    name="status.snapshot",
    params=StatusSnapshotParams,
    result=StatusSnapshotResult,
    params_schema="https://xynolog.org/protocol/StatusSnapshotParams.json",
    result_schema="https://xynolog.org/protocol/StatusSnapshotResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Each knowledge base's stack, and the services they share: xynolog status. A service under a
runtime that does not answer reads unknown, and is not inspected.
"""

STACK_START: Final = ControlMethod[StackStartParams, StackStartResult](
    name="stack.start",
    params=StackStartParams,
    result=StackStartResult,
    params_schema="https://xynolog.org/protocol/StackStartParams.json",
    result_schema="https://xynolog.org/protocol/StackStartResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Start a stack, or some of its services: xynolog start. Before it reads a secret, it asks its
runtime as runtimes.status does, and refuses with control.runtime-not-running or
control.runtime-not-answering when the runtime does not answer, and with control.image-missing
when an image the stack's documents name as built on this machine is not here.
"""

STACK_STOP: Final = ControlMethod[StackStopParams, StackStopResult](
    name="stack.stop",
    params=StackStopParams,
    result=StackStopResult,
    params_schema="https://xynolog.org/protocol/StackStopParams.json",
    result_schema="https://xynolog.org/protocol/StackStopResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Stop a stack, or some of its services: xynolog stop."""

AUTH_LOGIN: Final = ControlMethod[AuthLoginParams, AuthLoginResult](
    name="auth.login",
    params=AuthLoginParams,
    result=AuthLoginResult,
    params_schema="https://xynolog.org/protocol/AuthLoginParams.json",
    result_schema="https://xynolog.org/protocol/AuthLoginResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS, NOTIFICATIONS_USER_ACTION),
)
"""Sign in at the issuer a stack's knowledge base trusts, by the device grant, and keep the session
in the launcher's store: xynolog login. Exclusive until it has sent the device code; the wait
for the person is not.
"""

AUTH_LOGOUT: Final = ControlMethod[AuthLogoutParams, AuthLogoutResult](
    name="auth.logout",
    params=AuthLogoutParams,
    result=AuthLogoutResult,
    params_schema="https://xynolog.org/protocol/AuthLogoutParams.json",
    result_schema="https://xynolog.org/protocol/AuthLogoutResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""End the launcher's session for a stack: xynolog logout."""

IDENTITY_USERADD: Final = ControlMethod[IdentityUseraddParams, IdentityUseraddResult](
    name="identity.useradd",
    params=IdentityUseraddParams,
    result=IdentityUseraddResult,
    params_schema="https://xynolog.org/protocol/IdentityUseraddParams.json",
    result_schema="https://xynolog.org/protocol/IdentityUseraddResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Create an account in a local knowledge base's launcher-managed Keycloak realm: xynolog useradd.
A supplied password is secret request data and is never narrated or persisted; a generated
password is returned once in the result.
"""

IDENTITY_USERS_LIST: Final = ControlMethod[IdentityUsersListParams, IdentityUsersListResult](
    name="identity.users.list",
    params=IdentityUsersListParams,
    result=IdentityUsersListResult,
    params_schema="https://xynolog.org/protocol/IdentityUsersListParams.json",
    result_schema="https://xynolog.org/protocol/IdentityUsersListResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""List accounts in one local knowledge base's launcher-managed Keycloak realm. Passwords and
tokens are never returned.
"""

IDENTITY_WORKERS_LIST: Final = ControlMethod[IdentityWorkersListParams, IdentityWorkersListResult](
    name="identity.workers.list",
    params=IdentityWorkersListParams,
    result=IdentityWorkersListResult,
    params_schema="https://xynolog.org/protocol/IdentityWorkersListParams.json",
    result_schema="https://xynolog.org/protocol/IdentityWorkersListResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""List the workers other people run that one local knowledge base's launcher-managed Keycloak
realm lets in: xynolog identity workers. A worker is not listed as a person, and no key is
returned.
"""

IDENTITY_WORKERS_GRANT: Final = ControlMethod[IdentityWorkersGrantParams, IdentityWorkersGrantResult](
    name="identity.workers.grant",
    params=IdentityWorkersGrantParams,
    result=IdentityWorkersGrantResult,
    params_schema="https://xynolog.org/protocol/IdentityWorkersGrantParams.json",
    result_schema="https://xynolog.org/protocol/IdentityWorkersGrantResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Let in a worker somebody else runs, by the public half of its key: xynolog identity grant.
Granting a name again gives its account the key stated.
"""

IDENTITY_WORKERS_REVOKE: Final = ControlMethod[IdentityWorkersRevokeParams, IdentityWorkersListResult](
    name="identity.workers.revoke",
    params=IdentityWorkersRevokeParams,
    result=IdentityWorkersListResult,
    params_schema="https://xynolog.org/protocol/IdentityWorkersRevokeParams.json",
    result_schema="https://xynolog.org/protocol/IdentityWorkersListResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Take a worker somebody else runs out of the realm, account and all, and answer those that
remain: xynolog identity revoke.
"""

WORKERS_LIST: Final = ControlMethod[WorkersListParams, WorkersListResult](
    name="workers.list",
    params=WorkersListParams,
    result=WorkersListResult,
    params_schema="https://xynolog.org/protocol/WorkersListParams.json",
    result_schema="https://xynolog.org/protocol/WorkersListResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""The workers this machine can run, whoever defines each, with the knowledge bases each is
switched on for: xynolog worker list.
"""

WORKERS_ADD: Final = ControlMethod[WorkersAddParams, MachineWorker](
    name="workers.add",
    params=WorkersAddParams,
    result=MachineWorker,
    params_schema="https://xynolog.org/protocol/WorkersAddParams.json",
    result_schema="https://xynolog.org/protocol/MachineWorker.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Add a worker this machine provides, with a key of its own and the models it is given: xynolog
worker add. It does not run yet, and is off at every knowledge base that has started before:
xynolog worker kb add switches it on.
"""

WORKERS_REMOVE: Final = ControlMethod[WorkersRemoveParams, WorkersListResult](
    name="workers.remove",
    params=WorkersRemoveParams,
    result=WorkersListResult,
    params_schema="https://xynolog.org/protocol/WorkersRemoveParams.json",
    result_schema="https://xynolog.org/protocol/WorkersListResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Remove a worker this machine provides, and answer those that remain: xynolog worker remove. It
is stopped, gives back what it holds wherever a stack runs, its accounts here are locked, and
its key is destroyed. What it did stays in each record under its name.
"""

WORKERS_GIVE: Final = ControlMethod[WorkersGiveParams, MachineWorker](
    name="workers.give",
    params=WorkersGiveParams,
    result=MachineWorker,
    params_schema="https://xynolog.org/protocol/WorkersGiveParams.json",
    result_schema="https://xynolog.org/protocol/MachineWorker.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Switch a worker on for one local knowledge base: xynolog worker kb add. Where that stack runs,
the worker has its account and works there when this is answered; where it does not, from its
next start.
"""

WORKERS_WITHDRAW: Final = ControlMethod[WorkersWithdrawParams, MachineWorker](
    name="workers.withdraw",
    params=WorkersWithdrawParams,
    result=MachineWorker,
    params_schema="https://xynolog.org/protocol/WorkersWithdrawParams.json",
    result_schema="https://xynolog.org/protocol/MachineWorker.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Switch a worker off for one local knowledge base: xynolog worker kb remove. It gives back what
it holds there and its account there is locked, at once where that stack runs, and otherwise
when it next starts. At an issuer somebody else runs, its account is theirs to lock, and a
warning in the progress says so. Switched on again, it is the same worker in the record.
"""

LOGS_FOLLOW: Final = ControlMethod[LogsFollowParams, LogsFollowResult](
    name="logs.follow",
    params=LogsFollowParams,
    result=LogsFollowResult,
    params_schema="https://xynolog.org/protocol/LogsFollowParams.json",
    result_schema="https://xynolog.org/protocol/LogsFollowResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS, NOTIFICATIONS_LOG),
)
"""Follow a stack's service logs until the client cancels or every source ends: xynolog logs.
Exclusive while it finds the containers; the follow is not.
"""

SETTINGS_LIST: Final = ControlMethod[SettingsListParams, SettingsListResult](
    name="settings.list",
    params=SettingsListParams,
    result=SettingsListResult,
    params_schema="https://xynolog.org/protocol/SettingsListParams.json",
    result_schema="https://xynolog.org/protocol/SettingsListResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Every setting the launcher keeps: xynolog settings."""

SETTINGS_GET: Final = ControlMethod[SettingsGetParams, Setting](
    name="settings.get",
    params=SettingsGetParams,
    result=Setting,
    params_schema="https://xynolog.org/protocol/SettingsGetParams.json",
    result_schema="https://xynolog.org/protocol/Setting.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""One setting: xynolog settings <name>."""

SETTINGS_SET: Final = ControlMethod[SettingsSetParams, Setting](
    name="settings.set",
    params=SettingsSetParams,
    result=Setting,
    params_schema="https://xynolog.org/protocol/SettingsSetParams.json",
    result_schema="https://xynolog.org/protocol/Setting.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Set a setting, checked as a start would check it: xynolog settings <name> <value>."""

SETTINGS_UNSET: Final = ControlMethod[SettingsUnsetParams, Setting](
    name="settings.unset",
    params=SettingsUnsetParams,
    result=Setting,
    params_schema="https://xynolog.org/protocol/SettingsUnsetParams.json",
    result_schema="https://xynolog.org/protocol/Setting.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Return a setting to its default: xynolog settings <name> --unset."""

SETTINGS_PATH: Final = ControlMethod[SettingsPathParams, SettingsPathResult](
    name="settings.path",
    params=SettingsPathParams,
    result=SettingsPathResult,
    params_schema="https://xynolog.org/protocol/SettingsPathParams.json",
    result_schema="https://xynolog.org/protocol/SettingsPathResult.json",
    exclusive=True,
    sends=(),
)
"""Where a machine document is: xynolog settings <document> --path."""

SERVICE_HOST: Final = ControlMethod[ServiceHostParams, ServiceHostResult](
    name="service.host",
    params=ServiceHostParams,
    result=ServiceHostResult,
    params_schema="https://xynolog.org/protocol/ServiceHostParams.json",
    result_schema="https://xynolog.org/protocol/ServiceHostResult.json",
    exclusive=False,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Where this machine and a run's instance meet under a runtime: the host address an instance's
ports are published on and its dials of this machine go to. A caller asks it before it writes an
instance's document.
"""

SERVICE_RUN: Final = ControlMethod[ServiceRunParams, ServiceRunResult](
    name="service.run",
    params=ServiceRunParams,
    result=ServiceRunResult,
    params_schema="https://xynolog.org/protocol/ServiceRunParams.json",
    result_schema="https://xynolog.org/protocol/ServiceRunResult.json",
    exclusive=True,
    sends=(NOTIFICATIONS_PROGRESS, NOTIFICATIONS_SERVICE_STARTED, NOTIFICATIONS_SERVICE_OUTPUT),
)
"""Run one instance of a knowledge base's own service once, from the image its stack documents
name, unsupervised, on the caller's document, arguments, environment and mounts, and answer when
it exits: xynolog run. Exclusive until its container runs; the wait for its exit is not.
"""

SERVICE_SIGNAL: Final = ControlMethod[ServiceSignalParams, ServiceSignalResult](
    name="service.signal",
    params=ServiceSignalParams,
    result=ServiceSignalResult,
    params_schema="https://xynolog.org/protocol/ServiceSignalParams.json",
    result_schema="https://xynolog.org/protocol/ServiceSignalResult.json",
    exclusive=False,
    sends=(NOTIFICATIONS_PROGRESS,),
)
"""Send a run's instance SIGTERM, then SIGKILL if it outlives 30 seconds, or SIGKILL at once:
xynolog signal.
"""

# Every notification, by its name: for code that is given a name and not a constant.
CONTROL_NOTIFICATIONS: Final[Mapping[str, AnyControlNotification]] = MappingProxyType(
    {
        "notifications/progress": NOTIFICATIONS_PROGRESS,
        "notifications/userAction": NOTIFICATIONS_USER_ACTION,
        "notifications/log": NOTIFICATIONS_LOG,
        "notifications/serviceStarted": NOTIFICATIONS_SERVICE_STARTED,
        "notifications/serviceOutput": NOTIFICATIONS_SERVICE_OUTPUT,
        "notifications/cancelled": NOTIFICATIONS_CANCELLED,
    }
)

# Every method, by its name: for code that is given a name and not a constant.
CONTROL_METHODS: Final[Mapping[str, AnyControlMethod]] = MappingProxyType(
    {
        "launcher.about": LAUNCHER_ABOUT,
        "runtimes.status": RUNTIMES_STATUS,
        "runtime.start": RUNTIME_START,
        "roots.list": ROOTS_LIST,
        "roots.init": ROOTS_INIT,
        "roots.forget": ROOTS_FORGET,
        "status.snapshot": STATUS_SNAPSHOT,
        "stack.start": STACK_START,
        "stack.stop": STACK_STOP,
        "auth.login": AUTH_LOGIN,
        "auth.logout": AUTH_LOGOUT,
        "identity.useradd": IDENTITY_USERADD,
        "identity.users.list": IDENTITY_USERS_LIST,
        "identity.workers.list": IDENTITY_WORKERS_LIST,
        "identity.workers.grant": IDENTITY_WORKERS_GRANT,
        "identity.workers.revoke": IDENTITY_WORKERS_REVOKE,
        "workers.list": WORKERS_LIST,
        "workers.add": WORKERS_ADD,
        "workers.remove": WORKERS_REMOVE,
        "workers.give": WORKERS_GIVE,
        "workers.withdraw": WORKERS_WITHDRAW,
        "logs.follow": LOGS_FOLLOW,
        "settings.list": SETTINGS_LIST,
        "settings.get": SETTINGS_GET,
        "settings.set": SETTINGS_SET,
        "settings.unset": SETTINGS_UNSET,
        "settings.path": SETTINGS_PATH,
        "service.host": SERVICE_HOST,
        "service.run": SERVICE_RUN,
        "service.signal": SERVICE_SIGNAL,
    }
)
