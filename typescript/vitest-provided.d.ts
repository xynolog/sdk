/**
 * What vitest.shared.config.ts provides each package's tests, which a test
 * reads with vitest's `inject`.
 */
import 'vitest';

declare module 'vitest' {
  export interface ProvidedContext {
    /**
     * The root of Protocol's printed tree, which a test hands each loader of
     * `@xynolog/core/protocol-data`.
     */
    protocol: string;
  }
}
