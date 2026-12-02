import js from '@eslint/js';
import reactHooks from 'eslint-plugin-react-hooks';
import { defineConfig, globalIgnores } from 'eslint/config';
import globals from 'globals';
import tseslint from 'typescript-eslint';

export default defineConfig(
  globalIgnores(['**/dist/', '**/dist-types/', '**/coverage/']),
  js.configs.recommended,
  tseslint.configs.recommended,
  {
    linterOptions: { reportUnusedDisableDirectives: 'error' },
    languageOptions: { globals: { ...globals.node, ...globals.browser } },
    rules: {
      // A name that starts with `_` is unused on purpose: a parameter a
      // signature requires, or a member a rest pattern leaves out.
      '@typescript-eslint/no-unused-vars': [
        'error',
        {
          argsIgnorePattern: '^_',
          varsIgnorePattern: '^_',
          destructuredArrayIgnorePattern: '^_',
          ignoreRestSiblings: true,
        },
      ],
      // A closure that reads a binding before its one assignment needs `let`:
      // as a `const`, a read that comes first throws.
      'prefer-const': ['error', { ignoreReadBeforeAssign: true }],
      // A type Protocol's surface names may be its base type and nothing more.
      '@typescript-eslint/no-empty-object-type': [
        'error',
        { allowInterfaces: 'with-single-extends' },
      ],
      // A package reports what its caller cannot see through console.warn and
      // console.error; any other console call is one its line says it means.
      'no-console': ['error', { allow: ['warn', 'error'] }],
    },
  },
  {
    files: ['**/*.cjs'],
    languageOptions: { sourceType: 'commonjs' },
    rules: { '@typescript-eslint/no-require-imports': 'off' },
  },
  {
    // A script writes its report to the console; a test watches the console.
    files: ['scripts/**', '*/scripts/**', '**/__tests__/**', '**/*.test.{ts,tsx}'],
    rules: { 'no-console': 'off' },
  },
  {
    // The plugin's flat config registers it; of its rules, the two that hold
    // a hook's calls and dependencies apply, and none of the React
    // Compiler's.
    files: ['react-ui/**/*.{ts,tsx}'],
    ...reactHooks.configs.flat.recommended,
    rules: {
      'react-hooks/rules-of-hooks': 'error',
      'react-hooks/exhaustive-deps': 'error',
    },
  },
);
