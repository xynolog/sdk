import { mergeConfig, defineConfig } from 'vitest/config';
import path from 'path';
import baseConfig from '../vitest.shared.config.js';

export default mergeConfig(
  baseConfig,
  defineConfig({
    test: {
      coverage: {
        include: ['src/**/*.ts'],
      },
    },
    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src'),
        // As tsconfig.json's paths: the tests' reader of Protocol's printed
        // tree, over the source they test and not its build.
        '@xynolog/core': path.resolve(__dirname, './src/index.ts'),
        '@xynolog/protocol-data': path.resolve(
          __dirname,
          '../protocol-data/src/index.ts',
        ),
      },
    },
  }),
);
