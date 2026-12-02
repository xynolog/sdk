import { mergeConfig, defineConfig } from 'vitest/config';
import baseConfig from '../vitest.shared.config.js';

// The shared config decides what a coverage run emits and which files it
// runs; this package also runs the tests of its conformance drivers' modules,
// which live beside the drivers, outside `src`.
export default mergeConfig(
  baseConfig,
  defineConfig({ test: { include: ['conformance/*.test.ts'] } }),
);
