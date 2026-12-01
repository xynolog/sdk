/**
 * Branded string types for compile-time type safety
 *
 * These types are zero-cost at runtime but prevent mixing
 * different string types at compile time.
 */

import type { components } from './types';

// ============================================================================
// OPENAPI-GENERATED TYPES (use directly from spec)
// ============================================================================

export type Motivation = components['schemas']['Motivation'];

// ============================================================================
// SYSTEM IDENTIFIERS
// ============================================================================

export type EntityType = string & { readonly __brand: 'EntityType' };
export type BaseUrl = string & { readonly __brand: 'BaseUrl' };

// ============================================================================
// HELPER FUNCTIONS (minimal validation, just branding)
// ============================================================================

export function entityType(value: string): EntityType {
  return value as EntityType;
}
export function baseUrl(value: string): BaseUrl {
  return value as BaseUrl;
}

// Motivation is an OpenAPI enum — use its values directly, no helper needed.
