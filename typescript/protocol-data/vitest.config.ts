import { mergeConfig, defineConfig } from 'vitest/config';
import baseConfig from '../vitest.shared.config.js';

export default mergeConfig(
  baseConfig,
  defineConfig({ test: { coverage: { include: ['src/**/*.ts'] } } }),
);
