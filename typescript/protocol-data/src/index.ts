/**
 * Everything Protocol prints, read by a test from the tree it lays: each
 * table as the type its schema gives it, and each schema, OpenAPI document
 * and conformance case as its JSON.
 */
export * from './protocol-data';
export { asStated } from './printed-tree';
export type { Stated } from './printed-tree';
