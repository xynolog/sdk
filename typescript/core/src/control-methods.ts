// Generated from protocol/specs/src/control/methods.json; do not edit.
// Regenerate: make generate (codegen/lib/typescript_types/typescript_types.ml)

import type { components } from './types';

/** The version of the control API these tables state. */
export const CONTROL_API_VERSION = 'control.xynolog.org/v1alpha1' as const;

/** Each notification of the control API: who sends it, and the schema of its params and the `$id` it is read against. */
export const CONTROL_NOTIFICATIONS = {
  /** A line of what a request is doing. */
  'notifications/progress': {
    from: 'launcher',
    params: 'Progress',
    paramsSchema: 'https://xynolog.org/protocol/Progress.json',
  },
  /** A sign-in waits for a person to enter a code. */
  'notifications/userAction': {
    from: 'launcher',
    params: 'UserAction',
    paramsSchema: 'https://xynolog.org/protocol/UserAction.json',
  },
  /** A line a followed service wrote. */
  'notifications/log': {
    from: 'launcher',
    params: 'LogRecord',
    paramsSchema: 'https://xynolog.org/protocol/LogRecord.json',
  },
  /** A run's instance is running. */
  'notifications/serviceStarted': {
    from: 'launcher',
    params: 'ServiceStarted',
    paramsSchema: 'https://xynolog.org/protocol/ServiceStarted.json',
  },
  /** A line a run's instance wrote. */
  'notifications/serviceOutput': {
    from: 'launcher',
    params: 'ServiceOutput',
    paramsSchema: 'https://xynolog.org/protocol/ServiceOutput.json',
  },
  /** The client gives up on a request. */
  'notifications/cancelled': {
    from: 'client',
    params: 'Cancelled',
    paramsSchema: 'https://xynolog.org/protocol/Cancelled.json',
  },
} as const satisfies {
  [key: string]: {
    readonly from: components['schemas']['ControlSender'];
    readonly params: keyof components['schemas'];
    /** The `$id` of the schema its params are read against: a key of `CONTROL_SCHEMAS`. */
    readonly paramsSchema: string;
  };
};

/** A notification of the control API, by its name. */
export type ControlNotification = keyof typeof CONTROL_NOTIFICATIONS;

/** Each method of the control API: the schemas of its params and its result and the `$id` each is read against, whether it is exclusive, and the notifications it sends while it runs. */
export const CONTROL_METHODS = {
  /**
   * What the launcher is: its version and the API versions it speaks. It reads
   * none of the machine's state.
   */
  'launcher.about': {
    params: 'AboutParams',
    result: 'AboutResult',
    paramsSchema: 'https://xynolog.org/protocol/AboutParams.json',
    resultSchema: 'https://xynolog.org/protocol/AboutResult.json',
    exclusive: false,
    sends: [],
  },
  /**
   * Each container runtime the launcher drives: whether this machine has it,
   * and whether it answers, every one asked at once and each within 10 seconds;
   * and the machine's choice. A start asks its runtime the same way before it
   * reads a secret.
   */
  'runtimes.status': {
    params: 'RuntimesStatusParams',
    result: 'RuntimesStatusResult',
    paramsSchema: 'https://xynolog.org/protocol/RuntimesStatusParams.json',
    resultSchema: 'https://xynolog.org/protocol/RuntimesStatusResult.json',
    exclusive: false,
    sends: [],
  },
  /**
   * Start a container runtime this machine has, and answer once it answers, or
   * fail after 120 seconds: xynolog runtime start. A runtime the launcher
   * cannot start (another vendor's docker, a daemon the system's service
   * manager runs) is refused with control.runtime-not-startable, and its
   * message says how.
   */
  'runtime.start': {
    params: 'RuntimeStartParams',
    result: 'RuntimeStartResult',
    paramsSchema: 'https://xynolog.org/protocol/RuntimeStartParams.json',
    resultSchema: 'https://xynolog.org/protocol/RuntimeStartResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /** Every knowledge base this machine knows: xynolog roots. */
  'roots.list': {
    params: 'RootsListParams',
    result: 'RootsListResult',
    paramsSchema: 'https://xynolog.org/protocol/RootsListParams.json',
    resultSchema: 'https://xynolog.org/protocol/RootsListResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /** Create and register a new local knowledge base: xynolog init. */
  'roots.init': {
    params: 'RootsInitParams',
    result: 'RootsInitResult',
    paramsSchema: 'https://xynolog.org/protocol/RootsInitParams.json',
    resultSchema: 'https://xynolog.org/protocol/RootsInitResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /** Remove one registry row, and no file: xynolog forget. */
  'roots.forget': {
    params: 'RootsForgetParams',
    result: 'RootsForgetResult',
    paramsSchema: 'https://xynolog.org/protocol/RootsForgetParams.json',
    resultSchema: 'https://xynolog.org/protocol/RootsForgetResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Each knowledge base's stack, and the services they share: xynolog status. A
   * service under a runtime that does not answer reads unknown, and is not
   * inspected.
   */
  'status.snapshot': {
    params: 'StatusSnapshotParams',
    result: 'StatusSnapshotResult',
    paramsSchema: 'https://xynolog.org/protocol/StatusSnapshotParams.json',
    resultSchema: 'https://xynolog.org/protocol/StatusSnapshotResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Start a stack, or some of its services: xynolog start. Before it reads a
   * secret, it asks its runtime as runtimes.status does, and refuses with
   * control.runtime-not-running or control.runtime-not-answering when the
   * runtime does not answer, and with control.image-missing when an image the
   * stack's documents name as built on this machine is not here.
   */
  'stack.start': {
    params: 'StackStartParams',
    result: 'StackStartResult',
    paramsSchema: 'https://xynolog.org/protocol/StackStartParams.json',
    resultSchema: 'https://xynolog.org/protocol/StackStartResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /** Stop a stack, or some of its services: xynolog stop. */
  'stack.stop': {
    params: 'StackStopParams',
    result: 'StackStopResult',
    paramsSchema: 'https://xynolog.org/protocol/StackStopParams.json',
    resultSchema: 'https://xynolog.org/protocol/StackStopResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Sign in at the issuer a stack's knowledge base trusts, by the device grant,
   * and keep the session in the launcher's store: xynolog login. Exclusive
   * until it has sent the device code; the wait for the person is not.
   */
  'auth.login': {
    params: 'AuthLoginParams',
    result: 'AuthLoginResult',
    paramsSchema: 'https://xynolog.org/protocol/AuthLoginParams.json',
    resultSchema: 'https://xynolog.org/protocol/AuthLoginResult.json',
    exclusive: true,
    sends: ['notifications/progress', 'notifications/userAction'],
  },
  /** End the launcher's session for a stack: xynolog logout. */
  'auth.logout': {
    params: 'AuthLogoutParams',
    result: 'AuthLogoutResult',
    paramsSchema: 'https://xynolog.org/protocol/AuthLogoutParams.json',
    resultSchema: 'https://xynolog.org/protocol/AuthLogoutResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Create an account in a local knowledge base's launcher-managed Keycloak
   * realm: xynolog useradd. A supplied password is secret request data and is
   * never narrated or persisted; a generated password is returned once in the
   * result.
   */
  'identity.useradd': {
    params: 'IdentityUseraddParams',
    result: 'IdentityUseraddResult',
    paramsSchema: 'https://xynolog.org/protocol/IdentityUseraddParams.json',
    resultSchema: 'https://xynolog.org/protocol/IdentityUseraddResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * List accounts in one local knowledge base's launcher-managed Keycloak
   * realm. Passwords and tokens are never returned.
   */
  'identity.users.list': {
    params: 'IdentityUsersListParams',
    result: 'IdentityUsersListResult',
    paramsSchema: 'https://xynolog.org/protocol/IdentityUsersListParams.json',
    resultSchema: 'https://xynolog.org/protocol/IdentityUsersListResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * List the workers other people run that one local knowledge base's
   * launcher-managed Keycloak realm lets in: xynolog identity workers. A worker
   * is not listed as a person, and no key is returned.
   */
  'identity.workers.list': {
    params: 'IdentityWorkersListParams',
    result: 'IdentityWorkersListResult',
    paramsSchema: 'https://xynolog.org/protocol/IdentityWorkersListParams.json',
    resultSchema: 'https://xynolog.org/protocol/IdentityWorkersListResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Let in a worker somebody else runs, by the public half of its key: xynolog
   * identity grant. Granting a name again gives its account the key stated.
   */
  'identity.workers.grant': {
    params: 'IdentityWorkersGrantParams',
    result: 'IdentityWorkersGrantResult',
    paramsSchema:
      'https://xynolog.org/protocol/IdentityWorkersGrantParams.json',
    resultSchema:
      'https://xynolog.org/protocol/IdentityWorkersGrantResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Take a worker somebody else runs out of the realm, account and all, and
   * answer those that remain: xynolog identity revoke.
   */
  'identity.workers.revoke': {
    params: 'IdentityWorkersRevokeParams',
    result: 'IdentityWorkersListResult',
    paramsSchema:
      'https://xynolog.org/protocol/IdentityWorkersRevokeParams.json',
    resultSchema: 'https://xynolog.org/protocol/IdentityWorkersListResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * The workers this machine can run, whoever defines each, with the knowledge
   * bases each is switched on for: xynolog worker list.
   */
  'workers.list': {
    params: 'WorkersListParams',
    result: 'WorkersListResult',
    paramsSchema: 'https://xynolog.org/protocol/WorkersListParams.json',
    resultSchema: 'https://xynolog.org/protocol/WorkersListResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Add a worker this machine provides, with a key of its own and the models it
   * is given: xynolog worker add. It does not run yet, and is off at every
   * knowledge base that has started before: xynolog worker kb add switches it
   * on.
   */
  'workers.add': {
    params: 'WorkersAddParams',
    result: 'MachineWorker',
    paramsSchema: 'https://xynolog.org/protocol/WorkersAddParams.json',
    resultSchema: 'https://xynolog.org/protocol/MachineWorker.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Remove a worker this machine provides, and answer those that remain:
   * xynolog worker remove. It is stopped, gives back what it holds wherever a
   * stack runs, its accounts here are locked, and its key is destroyed. What it
   * did stays in each record under its name.
   */
  'workers.remove': {
    params: 'WorkersRemoveParams',
    result: 'WorkersListResult',
    paramsSchema: 'https://xynolog.org/protocol/WorkersRemoveParams.json',
    resultSchema: 'https://xynolog.org/protocol/WorkersListResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Switch a worker on for one local knowledge base: xynolog worker kb add.
   * Where that stack runs, the worker has its account and works there when this
   * is answered; where it does not, from its next start.
   */
  'workers.give': {
    params: 'WorkersGiveParams',
    result: 'MachineWorker',
    paramsSchema: 'https://xynolog.org/protocol/WorkersGiveParams.json',
    resultSchema: 'https://xynolog.org/protocol/MachineWorker.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Switch a worker off for one local knowledge base: xynolog worker kb remove.
   * It gives back what it holds there and its account there is locked, at once
   * where that stack runs, and otherwise when it next starts. At an issuer
   * somebody else runs, its account is theirs to lock, and a warning in the
   * progress says so. Switched on again, it is the same worker in the record.
   */
  'workers.withdraw': {
    params: 'WorkersWithdrawParams',
    result: 'MachineWorker',
    paramsSchema: 'https://xynolog.org/protocol/WorkersWithdrawParams.json',
    resultSchema: 'https://xynolog.org/protocol/MachineWorker.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Follow a stack's service logs until the client cancels or every source
   * ends: xynolog logs. Exclusive while it finds the containers; the follow is
   * not.
   */
  'logs.follow': {
    params: 'LogsFollowParams',
    result: 'LogsFollowResult',
    paramsSchema: 'https://xynolog.org/protocol/LogsFollowParams.json',
    resultSchema: 'https://xynolog.org/protocol/LogsFollowResult.json',
    exclusive: true,
    sends: ['notifications/progress', 'notifications/log'],
  },
  /** Every setting the launcher keeps: xynolog settings. */
  'settings.list': {
    params: 'SettingsListParams',
    result: 'SettingsListResult',
    paramsSchema: 'https://xynolog.org/protocol/SettingsListParams.json',
    resultSchema: 'https://xynolog.org/protocol/SettingsListResult.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /** One setting: xynolog settings <name>. */
  'settings.get': {
    params: 'SettingsGetParams',
    result: 'Setting',
    paramsSchema: 'https://xynolog.org/protocol/SettingsGetParams.json',
    resultSchema: 'https://xynolog.org/protocol/Setting.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /**
   * Set a setting, checked as a start would check it: xynolog settings <name>
   * <value>.
   */
  'settings.set': {
    params: 'SettingsSetParams',
    result: 'Setting',
    paramsSchema: 'https://xynolog.org/protocol/SettingsSetParams.json',
    resultSchema: 'https://xynolog.org/protocol/Setting.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /** Return a setting to its default: xynolog settings <name> --unset. */
  'settings.unset': {
    params: 'SettingsUnsetParams',
    result: 'Setting',
    paramsSchema: 'https://xynolog.org/protocol/SettingsUnsetParams.json',
    resultSchema: 'https://xynolog.org/protocol/Setting.json',
    exclusive: true,
    sends: ['notifications/progress'],
  },
  /** Where a machine document is: xynolog settings <document> --path. */
  'settings.path': {
    params: 'SettingsPathParams',
    result: 'SettingsPathResult',
    paramsSchema: 'https://xynolog.org/protocol/SettingsPathParams.json',
    resultSchema: 'https://xynolog.org/protocol/SettingsPathResult.json',
    exclusive: true,
    sends: [],
  },
  /**
   * Where this machine and a run's instance meet under a runtime: the host
   * address an instance's ports are published on and its dials of this machine
   * go to. A caller asks it before it writes an instance's document.
   */
  'service.host': {
    params: 'ServiceHostParams',
    result: 'ServiceHostResult',
    paramsSchema: 'https://xynolog.org/protocol/ServiceHostParams.json',
    resultSchema: 'https://xynolog.org/protocol/ServiceHostResult.json',
    exclusive: false,
    sends: ['notifications/progress'],
  },
  /**
   * Run one instance of a knowledge base's own service once, from the image its
   * stack documents name, unsupervised, on the caller's document, arguments,
   * environment and mounts, and answer when it exits: xynolog run. Exclusive
   * until its container runs; the wait for its exit is not.
   */
  'service.run': {
    params: 'ServiceRunParams',
    result: 'ServiceRunResult',
    paramsSchema: 'https://xynolog.org/protocol/ServiceRunParams.json',
    resultSchema: 'https://xynolog.org/protocol/ServiceRunResult.json',
    exclusive: true,
    sends: [
      'notifications/progress',
      'notifications/serviceStarted',
      'notifications/serviceOutput',
    ],
  },
  /**
   * Send a run's instance SIGTERM, then SIGKILL if it outlives 30 seconds, or
   * SIGKILL at once: xynolog signal.
   */
  'service.signal': {
    params: 'ServiceSignalParams',
    result: 'ServiceSignalResult',
    paramsSchema: 'https://xynolog.org/protocol/ServiceSignalParams.json',
    resultSchema: 'https://xynolog.org/protocol/ServiceSignalResult.json',
    exclusive: false,
    sends: ['notifications/progress'],
  },
} as const satisfies {
  [key: string]: {
    readonly params: keyof components['schemas'];
    readonly result: keyof components['schemas'];
    /** The `$id` of the schema its params are read against: a key of `CONTROL_SCHEMAS`. */
    readonly paramsSchema: string;
    /** The `$id` of the schema its result is read against. */
    readonly resultSchema: string;
    readonly exclusive: boolean;
    readonly sends: readonly ControlNotification[];
  };
};

/** A method of the control API, by its name. */
export type ControlMethod = keyof typeof CONTROL_METHODS;

/** What a method of the control API is asked with. */
export type ControlParams<M extends keyof typeof CONTROL_METHODS> =
  components['schemas'][(typeof CONTROL_METHODS)[M]['params']];

/** What a method of the control API answers. */
export type ControlResult<M extends keyof typeof CONTROL_METHODS> =
  components['schemas'][(typeof CONTROL_METHODS)[M]['result']];

/** What a notification of the control API carries. */
export type ControlNotificationParams<
  N extends keyof typeof CONTROL_NOTIFICATIONS,
> = components['schemas'][(typeof CONTROL_NOTIFICATIONS)[N]['params']];

/** The `$id` of the schema a failed request's error data is read against. */
export const CONTROL_ERROR_DATA_SCHEMA =
  'https://xynolog.org/protocol/ErrorData.json' as const;
