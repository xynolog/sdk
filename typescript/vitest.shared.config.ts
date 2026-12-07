import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vitest/config';

const repository = fileURLToPath(new URL('..', import.meta.url));

// Where Protocol's printed tree is laid for the tests: over sdk's protocol/
// checkout (scripts/print-protocol.sh).
const protocol = fileURLToPath(new URL('../protocol', import.meta.url));

/**
 * Shared Vitest configuration for packages
 * Individual packages can extend this configuration
 */
export default defineConfig({
  test: {
    globals: true,
    environment: 'node',
    provide: { protocol },
    // The layout every package in this repo uses: a package with a different
    // layout overrides it, and one with this layout says nothing.
    // `.tsx` is not optional here: react-ui and the browser have `.test.tsx`
    // suites, and a `.ts`-only glob silently runs none of them. One glob,
    // because `src/**` already reaches into `__tests__` directories at any
    // depth.
    include: ['src/**/*.test.{ts,tsx}'],
    exclude: ['node_modules', 'dist'],
    coverage: {
      provider: 'v8',
      // The lcov tracefile names each source by its path in the repository,
      // which is how Codecov places it: named relative to their packages, two
      // packages' files of one name would be one file.
      reporter: [
        'text',
        'json',
        'json-summary',
        'html',
        ['lcov', { projectRoot: repository }],
        'cobertura',
      ],
      exclude: [
        'node_modules/',
        'dist/',
        'build/',
        '**/*.d.ts',
        '**/*.config.*',
        '**/__tests__/**',
        '**/*.test.ts',
        '**/*.test.tsx',
        '**/*.spec.ts',
        '**/*.spec.tsx',
        '**/test/**',
        '**/tests/**',
        '**/examples/**',
        '**/demo/**',
        '**/index.ts', // Export files
        '**/types.ts', // Generated types
      ],
      // No blanket `thresholds` here: one reads as a repo-wide floor and binds
      // only the packages that import this file. A threshold belongs in the
      // package that measured it, at the value it measured.
    },
  },
});
