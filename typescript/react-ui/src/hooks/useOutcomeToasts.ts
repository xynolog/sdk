import { useRef } from 'react';
import type { JobComplete, JobFailed, JobId } from '@xynolog/core';
import { useToast } from '../components/Toast';
import { useEventSubscriptions } from '../contexts/useEventSubscription';
import { declineCopyKey, declineReason } from '../lib/job-outcome';
import { useTranslations } from '../contexts/TranslationContext';

/**
 * Toasts for domain **outcome** events on a resource — the complete set of
 * pure event→notification mappings the resource viewer chrome owns:
 *
 *   mark:create-error / mark:delete-error / bind:body-error          → error
 *   job:announce of a job that failed                                → error
 *   job:announce of a job that is complete                           → success,
 *     except a clean decline (e.g. a scanned/image-only PDF with no text
 *     layer) → info: a decline is a valid no-op, neither a success (nothing
 *     was detected) nor a failure (nothing broke).
 *
 * A job is announced each time it changes, and only its end is worth a toast.
 * One that waits again after an attempt has not ended, whatever that attempt
 * says of itself, and one that was cancelled ended as somebody asked. An
 * announcement may come more than once, so the end of a job is toasted once.
 *
 * A job that yields the resource's anchored text toasts nothing, done or
 * failed. Nobody at a viewer need have asked for it, and where the text
 * stands is said where it is wanted: by the canvas that waits for it, and by
 * the Resource Info panel.
 *
 * **Every string here is localized.** Decline copy is keyed on the wire's
 * `reason` CODE — the launcher renders the same codes as English terminal
 * copy, which is correct for a CLI and is exactly why the wire must not carry
 * a sentence.
 *
 * Every subscribed channel is filtered to `resourceId`, so N mounted
 * viewers each toast only their own resource's outcomes.
 *
 * Deliberately NOT subscribed: the `*-failed` wire reply channels
 * (`mark:create-failed`, `mark:delete-failed`, `bind:body-update-failed`).
 * Those carry `CommandError` and are Bus.request correlation plumbing: a
 * reply reaches only the client that made the request, where Bus.request
 * matches it by correlationId — toasting it raw as well would toast the
 * requester twice. The UI-facing counterparts are the client-local `*-error`
 * events above, emitted by the awaiting catch (mark-state-unit;
 * ResourceViewer's delete; ReferenceEntry's unlink), which knows which
 * resource the command failed on. Awaiting callers with their own toast
 * surface (the reference wizard, the compose save flow) surface failures
 * themselves instead.
 *
 * This is deliberately the whole seam: these channels need only the
 * resource id and the toast surface — no SDK client, no navigation, no
 * page state — which is what separates them from the page's other
 * subscriptions (actions, sparkles, settings, navigation).
 */
export function useOutcomeToasts(resourceId: string): void {
  const t = useTranslations('OutcomeToasts');
  const { showError, showSuccess, showInfo } = useToast();
  /** The jobs whose end was toasted. */
  const toasted = useRef(new Set<JobId>());

  const toastFailed = (job: JobFailed): void => {
    const kept = job.metadata.completedUnits?.length ?? 0;
    if (job.metadata.type === 'yield') {
      showError(t('generationFailed', { detail: job.error }));
    } else if (kept > 0) {
      // The failure left durable finds standing (partial results STAND —
      // they are never retracted). Say so, so the annotations on screen are
      // not mistaken for a complete run's.
      showError(t('annotationFailedPartial', { kept }));
    } else {
      showError(job.error);
    }
  };

  const toastComplete = ({ metadata, made, result }: JobComplete): void => {
    const reason = declineReason(result);
    if (reason) {
      showInfo(t(declineCopyKey(reason)));
    } else if (metadata.type === 'yield') {
      // What a job made is by the record: a job that is said to be done and
      // names no resource made none.
      if (made && 'resourceId' in made)
        showSuccess(t('resourceCreatedNamed', { name: made.resourceName }));
      else showInfo(t('noResourceCreated'));
    } else if (
      result &&
      'found' in result &&
      result.underReportedPieces !== undefined
    ) {
      // A partial run, reported on the ephemeral surface: the run finished
      // but the count-verifier accepted under-reported pieces. Info, not
      // success — and only when the wire SAYS so: absence is the holder's
      // claim of cleanliness, never re-derived here.
      showInfo(
        t('annotationCompletePartial', { pieces: result.underReportedPieces }),
      );
    } else {
      showSuccess(t('annotationComplete'));
    }
  };

  useEventSubscriptions({
    'mark:create-error': (event) => {
      if (event.resourceId !== resourceId) return;
      showError(
        t('createFailed', { detail: event.message || t('unknownError') }),
      );
    },
    'mark:delete-error': (event) => {
      if (event.resourceId !== resourceId) return;
      showError(
        t('deleteFailed', { detail: event.message || t('unknownError') }),
      );
    },
    'bind:body-error': (event) => {
      if (event.resourceId !== resourceId) return;
      showError(
        t('referenceUpdateFailed', {
          detail: event.message || t('unknownError'),
        }),
      );
    },
    'job:announce': ({ job }) => {
      if (!job || (job.status !== 'complete' && job.status !== 'failed'))
        return;
      const { resourceId: about, yields } = job.params;
      if (about !== resourceId || yields === 'anchored-text') return;
      if (toasted.current.has(job.metadata.id)) return;
      toasted.current.add(job.metadata.id);
      if (job.status === 'failed') toastFailed(job);
      else toastComplete(job);
    },
  });
}
