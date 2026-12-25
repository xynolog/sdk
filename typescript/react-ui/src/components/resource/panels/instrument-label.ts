import type { Instrument } from '@xynolog/core';

/** What an act was done with, each thing by its name, where whoever acted said. */
export function renderInstrumentLabel(
  instrument: Instrument[] | undefined,
): string | undefined {
  return instrument?.map(({ name }) => name).join(', ');
}
