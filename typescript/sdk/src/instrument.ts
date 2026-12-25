import type { Instrument } from '@xynolog/core';

/** The member that says what an act was done with: as its caller gave it, or none where they gave none. */
export const doneWith = (
  instrument: Instrument[] | undefined,
): { instrument?: Instrument[] } =>
  instrument === undefined ? {} : { instrument };
