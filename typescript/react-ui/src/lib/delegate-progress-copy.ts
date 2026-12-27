import type {
  Job,
  JobProgressMessage,
  MarkJobParams,
  Motivation,
  components,
} from '@xynolog/core';
import { jobDescription } from '@xynolog/sdk';
import type { DelegateProgressTranslations } from '../components/DelegateProgress';
import type en from '../../translations/en.json';

/** The translator shape every call site already holds (`useTranslations(ns)`). */
type Translate = (key: string, params?: Record<string, unknown>) => string;

/**
 * The one code→copy switch.
 *
 * The wire carries codes with typed params; the client owns the sentence.
 * This lives in one place rather than as a threaded string per code, because
 * each call site would otherwise hold a copy of the same mapping.
 *
 * **The `switch` is deliberately exhaustive with no `default`.** Adding a code
 * to `JobProgressMessage` makes this a compile error at the `never` assignment,
 * which is the cheapest possible place to learn that copy is missing — earlier
 * than the locale gate, and far earlier than a user seeing a blank status line.
 *
 * Note the code is NOT the copy: `analyzing` renders as "Marking…" because
 * *mark* is this system's domain verb (`client.mark.delegate`, the `mark:`
 * channels). The producer reports the phase of work it can honestly know; the
 * client chooses the word. That separation is the point of the coded wire — do
 * not "fix" the divergence by renaming either side.
 */
export function delegateProgressCopy(
  t: Translate,
): (m: JobProgressMessage) => string {
  return (m) => {
    switch (m.code) {
      case 'loading':
        return t('codeLoading');
      case 'analyzing':
        return t('codeAnalyzing');
      case 'analyzing-tags':
        return t('codeAnalyzingTags');
      case 'generating-resource':
        return t('codeGeneratingResource');
      case 'creating-resource':
        return t('codeCreatingResource');
      case 'complete-generated':
        // Generation's terminal success. Generic by design: what the resource
        // is called, and which it is, the complete job says, and its display
        // links it by that name. A run cut off at the maxTokens ceiling still
        // completes — but never silently: the producer derives the bit, this
        // is where it becomes a sentence.
        return m.truncated
          ? t('codeCompleteGeneratedTruncated')
          : t('codeCompleteGenerated');
      case 'detecting-entities':
        // The entity type itself belongs on the subject line beneath, not
        // repeated here.
        return t('codeDetectingEntities');
      case 'creating-annotations':
        return t('codeCreatingAnnotations', { count: m.count });
      case 'creating-tag-annotations':
        return t('codeCreatingTagAnnotations', { count: m.count });
      case 'complete-created':
        return t('codeCompleteCreated', {
          count: m.count,
          noun: t(nounKey(m.motivation)),
        });
      default: {
        const unreachable: never = m;
        return unreachable;
      }
    }
  };
}

/** `word` with its first letter in upper case, typed as TypeScript's `Capitalize` types it. */
const capitalize = <S extends string>(word: S) =>
  `${word.charAt(0).toUpperCase()}${word.slice(1)}` as Capitalize<S>;

/**
 * The key of the noun for what a job of `motivation` created: "7 references"
 * is two translated parts, and `nounLinking` holds "references".
 *
 * The key is derived from the motivation, and its type is held to the keys
 * `en.json` has: a motivation with no noun there does not compile.
 * `translations-census.test.ts` holds every other locale to `en.json`.
 */
const nounKey = (
  motivation: Motivation,
): keyof (typeof en)['DelegateProgress'] => `noun${capitalize(motivation)}`;

/** What the run is working on — one shape for every flow. */
type Current = components['schemas']['JobProgress']['current'];

/**
 * The subject line: what is being worked on, with its position when known.
 * Separate from the code copy because the subject is structural (every flow has
 * one or has none) while the code copy is per-phase.
 *
 * The wire sends `{ kind, value }`. `kind` is a CODE and gets a localized name;
 * `value` is KB data — an entity type, a tag category — and is shown verbatim.
 * That is why the line can read "Entity type: Person (2 of 3)" in any locale
 * without the producer ever composing a sentence.
 */
export function delegateSubjectCopy(
  t: Translate,
): (current: NonNullable<Current>, done?: number, total?: number) => string {
  const kindOf = delegateSubjectKind(t);
  return (current, done, total) =>
    done === undefined || total === undefined
      ? t('subject', { kind: kindOf(current.kind), label: current.value })
      : t('subjectWithPosition', {
          kind: kindOf(current.kind),
          label: current.value,
          done: done + 1,
          total,
        });
}

/**
 * Localized name for what sort of thing the run is iterating. Exhaustive with a
 * `never` default: a new `kind` on the wire is a compile error here, which is
 * the cheapest place to learn the copy is missing.
 */
function delegateSubjectKind(
  t: Translate,
): (kind: NonNullable<Current>['kind']) => string {
  return (kind) => {
    switch (kind) {
      case 'entity-type':
        return t('subjectKindEntityType');
      case 'category':
        return t('subjectKindCategory');
      default: {
        const unreachable: never = kind;
        return unreachable;
      }
    }
  };
}

/** The keys of each member of the union `T`. */
type KeyOfEach<T> = T extends T ? keyof T : never;

/** What a mark job may be asked to go by that its display names, each by its name in the job's params. */
type RequestParamName = Extract<
  KeyOfEach<MarkJobParams>,
  'entityTypes' | 'instructions' | 'tone' | 'density'
>;

/** One thing a job was asked to go by, with the asker's own words or number for it. */
export interface RequestParam {
  name: RequestParamName;
  value: string;
}

/**
 * What `job` was asked to go by, for its display to say beside how it goes. A
 * tag job's schema and categories are not among them, and neither is anything
 * of a generation: what those are at, their progress says.
 */
export function requestParamsOf(job: Job): RequestParam[] {
  const asked = jobDescription(job);
  if (asked.jobType === 'yield') return [];
  const { params } = asked;
  switch (params.motivation) {
    case 'linking':
      // One entity type alone is what the subject line names all along.
      return params.entityTypes.length === 1
        ? []
        : [{ name: 'entityTypes', value: params.entityTypes.join(', ') }];
    case 'tagging':
      return [];
    case 'highlighting':
      return [...stated('instructions', params), ...stated('density', params)];
    case 'commenting':
    case 'assessing':
      return [
        ...stated('instructions', params),
        ...stated('tone', params),
        ...stated('density', params),
      ];
  }
}

/** `name` as `params` state it, or nothing where they do not. */
const stated = <N extends RequestParamName>(
  name: N,
  params: { readonly [K in N]?: string | number },
): RequestParam[] => {
  const value = params[name];
  return value === undefined ? [] : [{ name, value: String(value) }];
};

/**
 * The key of the name of what a job was asked to go by. The value beside it is
 * the user's own input and stays verbatim — translating someone's instructions
 * back at them would be absurd.
 */
const paramKey = (
  name: RequestParamName,
): keyof (typeof en)['DelegateProgress'] => `param${capitalize(name)}`;

/**
 * The whole translations object, from one namespace, in one call.
 *
 * Every string `DelegateProgress` renders lives in the `DelegateProgress`
 * namespace, so the widget reads the same whichever panel it is opened from.
 *
 * `found` and `tally` stay a caller's opt-in: only flows that count per-item
 * results pass `found`, and only the reference flow, whose wire prices a
 * denominator, passes `tally`. Their copy ("5 found", "3 of ~10 entities")
 * belongs to the panel that owns those results.
 */
export function delegateProgressTranslations(
  t: Translate,
  extra?: Pick<DelegateProgressTranslations, 'found' | 'tally'>,
): DelegateProgressTranslations {
  return {
    cancel: t('cancel'),
    cancelling: t('cancelling'),
    cancelled: t('cancelled'),
    close: t('close'),
    inProgress: t('inProgress'),
    waiting: t('waiting'),
    waitingAgain: t('waitingAgain'),
    stopping: t('stopping'),
    unfollowed: t('unfollowed'),
    failed: t('failed'),
    done: t('done'),
    openToAnybody: t('openToAnybody'),
    askedOf: (who) => t('askedOf', { who }),
    since: (time) => t('since', { time }),
    heldBy: (who) => t('heldBy', { who }),
    heardAt: (time) => t('heardAt', { time }),
    stopAskedBy: (who, time) => t('stopAskedBy', { who, time }),
    attemptFailed: (attempt, error) => t('attemptFailed', { attempt, error }),
    attemptGivenBack: (who) => t('attemptGivenBack', { who }),
    message: delegateProgressCopy(t),
    subject: delegateSubjectCopy(t),
    paramLabel: (name) => t(paramKey(name)),
    ...(extra?.found ? { found: extra.found } : {}),
    ...(extra?.tally ? { tally: extra.tally } : {}),
  };
}
