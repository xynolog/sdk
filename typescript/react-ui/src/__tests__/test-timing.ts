/**
 * The timing react-ui's tests give every client, session and browser they
 * make: the records protocol/specs/src/client/timing.json gives. A test that
 * means other timing gives its own.
 */

import { DEFAULT_CLIENT_TIMING, DEFAULT_TRANSPORT_TIMING } from '@xynolog/core';
import type { TestTiming } from '../test-utils';

export const testTiming: TestTiming = {
  timing: DEFAULT_CLIENT_TIMING,
  transportTiming: DEFAULT_TRANSPORT_TIMING,
};
