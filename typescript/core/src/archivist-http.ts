// Generated from protocol/specs/src/archivist/openapi.json and its paths; do not edit.
// Regenerate: make generate (codegen/lib/typescript_types/table_modules.ml)

/** Each operation of the Archivist, by its operationId: its method, and its path (a `{name}` for each parameter, which the caller fills). */
export const archivistRoutes = {
  getHealth: { method: 'GET', path: '/health' },
  listStreams: { method: 'GET', path: '/events' },
  getResourceEvents: { method: 'GET', path: '/events/resources/{resourceId}' },
  getVocabularyEvents: { method: 'GET', path: '/events/vocabulary' },
  getPrincipalEvents: {
    method: 'GET',
    path: '/events/principals/{principalDid}',
  },
  getConversationEvents: {
    method: 'GET',
    path: '/events/conversations/{conversationId}',
  },
  storeResource: { method: 'POST', path: '/resources' },
  getResourceContent: { method: 'GET', path: '/resources/{id}/content' },
  storeRepresentation: {
    method: 'POST',
    path: '/resources/{id}/representations',
  },
  getResourceJsonLd: { method: 'GET', path: '/resources/{id}/jsonld' },
  getResourceAnnotations: {
    method: 'GET',
    path: '/resources/{id}/annotations',
  },
  getResourceAnchoredText: {
    method: 'GET',
    path: '/resources/{id}/anchored-text',
  },
  putResourceAnchoredText: {
    method: 'PUT',
    path: '/resources/{id}/anchored-text',
  },
  getConversation: { method: 'GET', path: '/conversations/{conversationId}' },
  storeMessage: {
    method: 'PUT',
    path: '/conversations/{conversationId}/turns/{turnId}',
  },
  getConversationRun: {
    method: 'GET',
    path: '/conversations/{conversationId}/runs/{runId}',
  },
  storeGivenText: { method: 'POST', path: '/given-texts' },
  listAnchoredTextEntries: { method: 'GET', path: '/anchored-text/entries' },
  getStoredResourceAnchoredText: {
    method: 'GET',
    path: '/resources/{id}/anchored-text/stored',
  },
  putAnchoredTextStamp: { method: 'PUT', path: '/anchored-text/stamp' },
} as const;

/** `connectSeconds`: How long the Archivist is given to take a connection. */
export const ARCHIVIST_CONNECT_SECONDS = 5;

/** `readSeconds`: How long the Archivist is given for each part of an answer: for the answer to begin once its request is sent whole, and for each next part. No bound is put on a whole answer. */
export const ARCHIVIST_READ_SECONDS = 20;
