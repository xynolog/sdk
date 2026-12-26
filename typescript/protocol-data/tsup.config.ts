import { defineConfig } from 'tsup';

export default defineConfig({
  silent: true,
  entry: ['src/index.ts'],
  format: ['esm'],
  dts: false,
  clean: true,
  sourcemap: true,
  splitting: false,
  treeshake: true,
  // @xynolog/core stays external: tsup excludes package.json's dependencies.
});
