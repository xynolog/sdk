(* Generated from protocol/specs/src: openapi.json, archivist/openapi.json, the services' schemas, control/methods.json and the schemas it names, and stack/ and kb-identity/ProjectConfig.json; do not edit.
   Regenerate: make generate (codegen/lib/schema_texts/ocaml.ml) *)

let gateway_openapi =
  "{\"openapi\":\"3.1.1\",\"info\":{\"title\":\"Xynolog \
   API\",\"version\":\"0.1.0\",\"description\":\"Semantic Knowledge Platform \
   API\\n\\n**How long a connection waits.** A connection must send its first \
   request's head whole within `x-xynolog-limits.requestHeadSeconds` of \
   opening. After each answer it is kept open `idleConnectionSeconds` for the \
   first byte of its next request, longer than HTTP clients commonly keep an \
   idle connection pooled, so the gateway is not the side that closes a \
   connection a client may still reuse. Once a head has begun arriving, it \
   must be whole within `requestHeadSeconds` of its first byte. Past any of \
   these, the connection is closed with nothing written to \
   it.\",\"license\":{\"name\":\"Apache-2.0\",\"url\":\"https://www.apache.org/licenses/LICENSE-2.0\"}},\"servers\":[{\"url\":\"http://{host}:{port}\",\"description\":\"A \
   knowledge base's gateway, at the address its operator gives \
   it.\",\"variables\":{\"host\":{\"default\":\"localhost\"},\"port\":{\"default\":\"4000\"}}}],\"x-xynolog-limits\":{\"requestHeadSeconds\":30,\"idleConnectionSeconds\":120},\"paths\":{\"/api/health\":{\"get\":{\"operationId\":\"getHealth\",\"summary\":\"Health \
   Check\",\"description\":\"Check if the API is operational. GET / makes the \
   same \
   check.\",\"tags\":[\"System\"],\"security\":[],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"Health \
   status of the \
   API\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/HealthResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/\":{\"get\":{\"operationId\":\"getHealthAtRoot\",\"summary\":\"Health \
   Check at the root\",\"description\":\"The check GET /api/health makes, \
   served at / so a person who types the host gets an answer rather than a \
   404.\",\"tags\":[\"System\"],\"security\":[],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"Health \
   status of the \
   API\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/HealthResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/api/openapi.json\":{\"get\":{\"operationId\":\"getOpenApiDocument\",\"summary\":\"The \
   OpenAPI document\",\"description\":\"This document, as the running gateway \
   serves it: `info.version` is the running build's version, and `servers` \
   names this gateway's public URL. \
   Public.\",\"tags\":[\"System\"],\"security\":[],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   OpenAPI 3.0 \
   document\",\"content\":{\"application/json\":{\"schema\":{\"type\":\"object\",\"properties\":{\"openapi\":{\"type\":\"string\"},\"info\":{\"type\":\"object\"},\"paths\":{\"type\":\"object\"}},\"required\":[\"openapi\",\"info\",\"paths\"]}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/.well-known/oauth-protected-resource\":{\"get\":{\"operationId\":\"getProtectedResourceMetadata\",\"summary\":\"Protected \
   Resource Metadata\",\"description\":\"OAuth 2.0 Protected Resource Metadata \
   (RFC 9728): the authorization server whose tokens this knowledge base \
   accepts, and how a bearer token reaches it. Public \226\128\148 a client \
   reads it before it has any \
   token.\",\"tags\":[\"System\"],\"security\":[],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   resource's \
   metadata.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ProtectedResourceMetadata\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/api/tokens/media\":{\"post\":{\"operationId\":\"createMediaToken\",\"summary\":\"Generate \
   Media Token\",\"description\":\"A media token (see the `mediaToken` scheme) \
   for the `token` query parameter of `GET /api/resources/{id}`, for `<img>`, \
   media players, PDF.js and download links, which are given an address and \
   nothing else. It reads one file of one resource, the one `checksum` names, \
   and the read names that `checksum` too. The Archivist is asked nothing: a \
   token for a file the resource does not have is minted, and what it opens is \
   a 404. Requires a bearer \
   token.\",\"tags\":[\"Authentication\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"requestBody\":{\"required\":true,\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/MediaTokenRequest\"}}}},\"responses\":{\"200\":{\"description\":\"Media \
   token \
   generated\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/MediaTokenResponse\"}}}},\"400\":{\"description\":\"The \
   body is not JSON, or does not match \
   MediaTokenRequest.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"413\":{\"$ref\":\"#/components/responses/PayloadTooLarge\"},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}},\"x-xynolog-limits\":{\"maxBodyBytes\":1048576}}},\"/api/users/me\":{\"get\":{\"operationId\":\"getCurrentUser\",\"summary\":\"Get \
   Current User\",\"description\":\"Get information about the authenticated \
   user\",\"tags\":[\"Users\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"User \
   information\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/UserResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/api/status\":{\"get\":{\"operationId\":\"getStatus\",\"summary\":\"Get \
   Service Status\",\"description\":\"Get service status and feature \
   availability\",\"tags\":[\"General\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"Service \
   status \
   information\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/StatusResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/bus/subscribe\":{\"post\":{\"operationId\":\"subscribeToBus\",\"summary\":\"Subscribe \
   to the Xynolog event bus (SSE)\",\"description\":\"Opens a long-lived \
   Server-Sent Events stream of the bus frames the subscription matrix \
   selects: `global` channels unscoped, and each `scoped` entry's channels \
   within its resource scope. One connection holds any number of scopes up to \
   the cap.\\n\\n**Messages** are BusStreamMessage: `bus-event` messages \
   carrying a BusFrame, and `ping` heartbeats. Each `data:` is one \
   line.\\n\\n**Order.** For each scoped entry that carries a `lastEventId`, \
   in the order the entries were sent: that scope's persisted events after the \
   watermark, on the entry's channels, in sequence order \226\128\148 or a \
   scoped `bus:resume-gap` when the watermark cannot be honoured (for \
   `retention-exceeded`, the gap and then what the record still holds). Then \
   every retained reply named by `pendingReplies`. Then the live frames that \
   arrived meanwhile, less any persisted event the replay already delivered. \
   Then the live tail. An entry without a watermark is a fresh subscription: \
   no replay and no gap.\\n\\n**Delivery.** A frame on a correlated channel (a \
   registry operation's result or failure) reaches only connections whose \
   `clientId` and principal emitted the request it answers; every other frame \
   reaches every connection subscribed to its channel (and scope). Delivery is \
   at most once; ids let a client dedup (see \
   BusEventMessage).\\n\\n**Presence.** Opening the stream publishes \
   `session:joined` and closing it `session:left`, each `{participant: <the \
   principal's DID>, connectionId}`.\\n\\n**Bounds.** A connection that has \
   `x-xynolog-limits.pendingWriteBytes` of frames written but not yet taken by \
   the client, or that receives more than `replayBufferEvents` live frames \
   while its replay runs, is closed; the client reconnects with its watermarks \
   and \
   `pendingReplies`.\",\"tags\":[\"Bus\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"requestBody\":{\"required\":true,\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/BusSubscribeRequest\"}}}},\"responses\":{\"200\":{\"description\":\"The \
   stream\",\"content\":{\"text/event-stream\":{\"schema\":{\"$ref\":\"#/components/schemas/BusStreamMessage\"}}}},\"400\":{\"description\":\"The \
   body is not JSON or does not match BusSubscribeRequest, or two scoped \
   entries name the same \
   scope.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"413\":{\"$ref\":\"#/components/responses/PayloadTooLarge\"},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/AtCapacity\"}},\"x-xynolog-limits\":{\"maxBodyBytes\":1048576,\"heartbeatSeconds\":15,\"replyRetentionSeconds\":60,\"pendingWriteBytes\":16777216,\"replayBufferEvents\":1000,\"streamsPerPrincipal\":{\"baseline\":64,\"roles\":{\"xynolog-service\":\"unlimited\",\"xynolog-worker\":\"unlimited\"}},\"streamLeaseSeconds\":30}}},\"/bus/emit\":{\"post\":{\"operationId\":\"emitOnBus\",\"summary\":\"Emit \
   an event on the bus\",\"description\":\"Publishes one frame. The channel \
   must be one the bus registry declares, and the payload must match the \
   schema its entry names.\\n\\n**Who may emit.** The registry's `mayEmit` \
   names, for each channel, who may emit it: any principal, a principal whose \
   token carries one role, or nobody. An operation's result and failure need \
   the role `mayEmit.replies` names, unless another role lists them, and a \
   channel that never leaves a process is emitted by nobody. An emit on a \
   channel nobody emits is refused 400, and one by a principal without the \
   channel's role 403, before its payload is read. Whether a request is then \
   granted is the service's that answers it.\\n\\n**Identity.** The verified \
   holder's DID is written to the payload as `_userId` and the token's roles \
   as `_roles`, replacing anything the caller put there. `_userId` is the only \
   identity fact an event carries: who requested a piece of work is derived by \
   the knowledge base from the job a write cites.\\n\\n**Profile.** When the \
   channel is one whose registry `effect` writes, and the holder's token \
   carries `name`, a person's or an agent's, the gateway also publishes \
   `principal:profile` `{_userId, name}`. Nobody else may emit it: what a \
   principal is called is its issuer's to say.\\n\\n**A key.** Every emit \
   carries an `Idempotency-Key`: the client's name for it, a new one for each \
   emit and the same on every attempt at it. A key is its principal's: another \
   principal's key of the same text is another key. Once an emit has an \
   outcome another attempt would get again (an acceptance, or a refusal other \
   than 401, 403, 429 and 503), the gateway holds its key for \
   `x-xynolog-limits.idempotencySeconds`, on every replica, and an emit with \
   that key is not carried out again. With the body the key was first sent \
   with, it is answered as the first was, status and body; with another body, \
   it is refused 422. One that arrives while the first is still being carried \
   out waits for it, then is answered the same way; a first attempt that has \
   not settled within `emitTimeoutMs` (definitions/tables/client/timing.ml) is \
   taken as never carried out. A refusal another attempt may not get holds \
   nothing, so the attempt after it is carried out afresh.\\n\\n**Claims.** On \
   a registry operation's request carrying a `correlationId`, the emit claims \
   that id for (`clientId`, principal) before it is published, so the reply \
   reaches only that client (see `POST /bus/subscribe`). A live id cannot be \
   claimed twice (409); a repeat of the request that claimed it is answered by \
   its key before it reaches its claim, so a 409 is another request reusing a \
   live id. A claim whose request then cannot be published is let go with the \
   503, so the attempt after it may claim the id again. A client may have as \
   many unanswered requests as `BusSubscribeRequest.pendingReplies` may name \
   (its `maxItems`); one more is refused with 429 until a reply arrives or a \
   claim expires after `x-xynolog-limits.claimSeconds`.\\n\\n**An unanswerable \
   request.** When a registry operation's request with a `correlationId` \
   reaches no subscriber, the gateway publishes the operation's failure \
   channel itself, with the request's own fields, `code: \
   \\\"peer-unavailable\\\"` and a message, so the caller learns at once that \
   the service that answers it is not connected. It does so on every signal \
   plane: one that counts subscribers sees the zero, and a broker answers a \
   request nothing subscribes to with its own no-responders status. Every \
   subscription on a request's subject is some replica's client stream, so on \
   a broker the zero holds across replicas.\\n\\nReturns 202 once the frame is \
   published; what it causes happens \
   asynchronously.\",\"tags\":[\"Bus\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"Idempotency-Key\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   client's own name for this emit: a new one for each emit, and the same on \
   every attempt at it, whether its credential was renewed or not. The gateway \
   answers a repeat by it \
   (above).\",\"schema\":{\"type\":\"string\",\"minLength\":1,\"maxLength\":255}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"requestBody\":{\"required\":true,\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/BusEmitRequest\"}}}},\"responses\":{\"202\":{\"description\":\"Event \
   accepted and published. The body reports how many subscribers the target \
   subject had at dispatch; zero means the signal reached nobody. On a broker \
   signal plane the gateway cannot count, and the count is absent, except for \
   an unanswerable request (above): the broker reports that nothing \
   subscribes, and the body states \
   zero.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/BusEmitAccepted\"}}}},\"400\":{\"description\":\"The \
   body is not JSON or does not match BusEmitRequest; the channel is not in \
   the registry, or is one no principal may emit through the gateway; the \
   payload does not match the channel's schema; a registry operation's request \
   carries a correlationId and no clientId; or the emit carries no \
   `Idempotency-Key`, or one that is not 1 to 255 \
   characters.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"403\":{\"description\":\"The \
   channel is one only a principal holding a role may emit, and the token does \
   not carry it. Nothing is published, and the key is not held: once the \
   principal holds the role, the same emit under the same key is carried \
   out.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"409\":{\"description\":\"The \
   correlationId is already claimed and its claim has not \
   expired.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"413\":{\"$ref\":\"#/components/responses/PayloadTooLarge\"},\"422\":{\"description\":\"The \
   `Idempotency-Key` names an emit the gateway holds whose body was another: a \
   key used for two different emits. Nothing is published. Final: the same key \
   with the same body is refused \
   again.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"description\":\"The \
   signal plane's broker is not connected, or went away while the gateway \
   recorded the emit's claim or key. The event is refused rather than \
   accepted: a frame handed to a disconnected broker client is discarded when \
   it reconnects. Retry once the broker is back; the emit's key makes the \
   retry \
   safe.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"x-xynolog-limits\":{\"maxBodyBytes\":4194304,\"claimSeconds\":900,\"idempotencySeconds\":600,\"emitsPerPrincipal\":{\"baseline\":{\"perSecond\":100,\"burst\":500},\"roles\":{\"xynolog-service\":\"unlimited\",\"xynolog-worker\":\"unlimited\"}}}}},\"/resources\":{\"post\":{\"operationId\":\"uploadResource\",\"summary\":\"Create \
   a resource\",\"description\":\"Upload a representation's bytes with its \
   metadata, as multipart/form-data. The gateway forwards the upload untouched \
   to the Archivist, which holds the knowledge base's tree: it stores the \
   bytes and records the resource \226\128\148 as a clone of the token's \
   source when the upload carries `cloneToken` \226\128\148 for the caller the \
   gateway verified, and the new resource's id comes back with 202. What \
   follows from the resource's creation \226\128\148 graph, views, vectors \
   \226\128\148 settles afterwards, announced by `yield:created` on the \
   bus.\\n\\n**Further files.** `file` is the resource's display. An upload \
   may carry more files of the same resource, each a `representation` part \
   that `representationFields` describes: a drawing beside its picture. Each \
   is added as `POST /resources/{id}/representations` adds a file, by the same \
   rules, and the upload is answered once all of them are recorded. One that \
   is refused, or cannot be stored, refuses the upload whole: no file of it is \
   kept, and nothing is recorded.\\n\\n**A key.** Every upload carries an \
   `Idempotency-Key`: the uploader's name for it, a new one for each upload \
   and the same on every attempt at it. The gateway passes it to the Archivist \
   with the upload, which holds it as long as the resource it made. An upload \
   with a key the Archivist holds makes no new resource. With the display's \
   fields and bytes the key was first sent with, it is answered with that \
   resource's id, once each further file it carries that the resource does not \
   hold is added; with others, it is refused 422. One that arrives while the \
   first is still being recorded waits for it. A key is its uploader's: \
   another principal's key of the same text is another key.\\n\\nBytes travel \
   on this HTTP request, never on the \
   bus.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"Idempotency-Key\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   uploader's own name for this upload: a new one for each upload, and the \
   same on every attempt at it, whether its credential was renewed or not. The \
   Archivist answers a repeat by it \
   (above).\",\"schema\":{\"type\":\"string\",\"minLength\":1,\"maxLength\":255}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"$ref\":\"#/components/schemas/ResourceUpload\"}}}},\"responses\":{\"202\":{\"description\":\"Resource \
   accepted for \
   creation\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/CreateResourceResponse\"}}}},\"400\":{\"description\":\"The \
   upload is not multipart/form-data, or not a ResourceUpload (a field it \
   requires is missing, or one is not what it must be); the format's base \
   media type is not a SupportedMediaType; `storageUri` names no place an \
   upload may; `entityTypes`, `instrument` or `originatedFrom` is not what it \
   must be; `representationFields` is not, does not describe each \
   `representation` part, or gives one a bad `instrument` or a place no file \
   may be added at; or the upload carries no `Idempotency-Key`, or one that is \
   not 1 to 255 characters. The message names what is \
   wrong.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"409\":{\"description\":\"The \
   upload's `storageUri`, or a `representation` part's, is where another file \
   is, where a resource holds one that is gone, or where another of this \
   upload is to be. Nothing is stored or recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"422\":{\"description\":\"The \
   `Idempotency-Key` names an upload the Archivist recorded with other fields \
   or other bytes of the display: a key used for two different uploads. \
   Nothing is stored or recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"description\":\"The \
   knowledge base could not store a file of the upload, or record the resource \
   or a further file; the message says why. A resource recorded without a \
   further file gets it when the upload is sent again under its key, unless \
   the file's place is taken by \
   then.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/resources/{id}\":{\"get\":{\"operationId\":\"getResourceRepresentation\",\"summary\":\"Get \
   a resource's stored representation (the pipe)\",\"description\":\"Returns \
   the bytes of the resource's display, verbatim, with the stored media type \
   in Content-Type (`application/octet-stream` when the stored metadata \
   carries none). A resource may hold other representations: its description \
   lists each with its `rel`, its media type and its `checksum`, and \
   `checksum` here asks for one. The client chooses; the Accept header is \
   never read, and there is no content negotiation and no transcoding: the \
   bytes are the stored file's, which hashes to the representation's \
   registered checksum unless somebody has changed it since. A `Range` asks \
   for one range of them (contract/TRANSPORT-HTTP.md \194\167 A range of a \
   resource's bytes).\\n\\nThe resource's JSON-LD description (descriptor + \
   annotations) lives at GET /resources/{id}/jsonld; every content response \
   advertises it via a `Link: rel=\\\"describedby\\\"` header.\\n\\nThe \
   reader's own cache may go on answering with the bytes it holds after the \
   resource is given new content. A reader that must have the new bytes names \
   their \
   `checksum`.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"name\":\"checksum\",\"in\":\"query\",\"required\":false,\"description\":\"Which \
   of the resource's representations to answer, by the `checksum` its \
   description gives it. Absent, the display. One that is no representation's, \
   or no checksum, names \
   none.\",\"schema\":{\"type\":\"string\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"},{\"name\":\"Range\",\"in\":\"header\",\"required\":false,\"description\":\"Asks \
   for one range of the bytes in place of the whole (RFC 9110 \194\167 14.2): \
   `bytes=<first>-<last>`, `bytes=<first>-` for every byte from `<first>` on, \
   or `bytes=-<count>` for the last `<count>`. The first byte is 0. \
   contract/TRANSPORT-HTTP.md \194\167 A range of a resource's bytes says how \
   each is answered, and which are \
   ignored.\",\"schema\":{\"type\":\"string\"}},{\"name\":\"If-Range\",\"in\":\"header\",\"required\":false,\"description\":\"Asks \
   for the range only if the bytes are still those this validator names (RFC \
   9110 \194\167 13.1.5). No answer here carries a validator, so none can \
   match, and the whole is \
   answered.\",\"schema\":{\"type\":\"string\"}}],\"responses\":{\"200\":{\"description\":\"The \
   stored representation's bytes, verbatim, with the stored media type as \
   Content-Type (`application/octet-stream` when none is \
   recorded).\",\"headers\":{\"Link\":{\"description\":\"`</resources/{id}/jsonld>; \
   rel=\\\"describedby\\\"; type=\\\"application/ld+json\\\"` \226\128\148 \
   where the resource's JSON-LD description \
   is.\",\"schema\":{\"type\":\"string\"}},\"Cache-Control\":{\"description\":\"The \
   reader's own cache may keep the bytes for a year and not ask for them \
   again. `private`: no shared cache may keep them, since it answers other \
   people too, and would give them the bytes once the credential has expired, \
   or with no credential at \
   all.\",\"schema\":{\"type\":\"string\",\"enum\":[\"private, \
   max-age=31536000, immutable\"]}},\"Accept-Ranges\":{\"description\":\"A \
   range of these bytes may be asked \
   for.\",\"schema\":{\"type\":\"string\",\"enum\":[\"bytes\"]}},\"Content-Length\":{\"description\":\"How \
   many bytes this answer \
   carries.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9]+$\"}}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"206\":{\"description\":\"Of \
   those bytes, the ones `Range` asks for: as many as there are, and no \
   others.\",\"headers\":{\"Link\":{\"description\":\"`</resources/{id}/jsonld>; \
   rel=\\\"describedby\\\"; type=\\\"application/ld+json\\\"` \226\128\148 \
   where the resource's JSON-LD description \
   is.\",\"schema\":{\"type\":\"string\"}},\"Cache-Control\":{\"description\":\"The \
   reader's own cache may keep the bytes for a year and not ask for them \
   again. `private`: no shared cache may keep them, since it answers other \
   people too, and would give them the bytes once the credential has expired, \
   or with no credential at \
   all.\",\"schema\":{\"type\":\"string\",\"enum\":[\"private, \
   max-age=31536000, immutable\"]}},\"Accept-Ranges\":{\"description\":\"A \
   range of these bytes may be asked \
   for.\",\"schema\":{\"type\":\"string\",\"enum\":[\"bytes\"]}},\"Content-Length\":{\"description\":\"How \
   many bytes this answer \
   carries.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9]+$\"}},\"Content-Range\":{\"description\":\"`bytes \
   <from>-<to>/<length>`: the first byte sent and the last, counted from 0, \
   and how many the representation \
   holds.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^bytes \
   [0-9]+-[0-9]+/[0-9]+$\"}}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"`Resource \
   not found` when the knowledge base has no such resource, or the path's \
   `{id}` is not a `ResourceId` and so names none; `Resource representation \
   not found` when it has the resource but not its bytes, or no representation \
   with that \
   `checksum`.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"416\":{\"$ref\":\"#/components/responses/RangeNotSatisfiable\"},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/resources/{id}/representations\":{\"post\":{\"operationId\":\"uploadRepresentation\",\"summary\":\"Add \
   a representation to a resource\",\"description\":\"Upload one more file of \
   a resource, beside its display, as multipart/form-data: the drawing a \
   picture was made from, the Markdown behind a PDF. The gateway forwards the \
   upload untouched to the Archivist, which stores the bytes and records the \
   representation for the caller the gateway verified, whose roles it is told. \
   Anyone who may upload a resource may add to one. The representation comes \
   back with 202, as the resource now holds it. What follows from it settles \
   afterwards, announced by `yield:representation-added` on the bus.\\n\\nA \
   resource's display is the file it was created with, so an added file's \
   `rel` is never `display`.\\n\\n**An anchored text** (`rel` `anchored-text`) \
   is the display's text with the place of each word, where the display's \
   media type is one whose text is derived. Its upload states \
   AnchoredTextFields. It names no place, since the Archivist chooses it, and \
   says what bytes it was read from. Those have at most one: a newer one takes \
   the place of the one its `replaces` names. A worker's cites, as `jobId`, \
   the job it is for. The resource shows the one of its display's present \
   bytes. One read from bytes the display had before is kept as theirs, and \
   answered so, and the resource shows it if they come back.\\n\\n**A \
   repeat.** A resource holds the same bytes once. An upload of bytes the \
   resource holds stores and records nothing, and is answered with the \
   representation that holds them, so an upload may be sent again without \
   being recorded twice. An anchored text is a repeat where the one of its \
   content has the same bytes and was stated the same, by the same \
   caller.\\n\\nBytes travel on this HTTP request, never on the \
   bus.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"name\":\"Idempotency-Key\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   uploader's own name for this upload, as for `POST /resources`: a new one \
   for each upload, and the same on every attempt at it. A repeat is told by \
   its bytes (above), not by its \
   key.\",\"schema\":{\"type\":\"string\",\"minLength\":1,\"maxLength\":255}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/RepresentationUpload\"},{\"$ref\":\"#/components/schemas/AnchoredTextUpload\"}],\"discriminator\":{\"propertyName\":\"rel\",\"mapping\":{\"source\":\"#/components/schemas/RepresentationUpload\",\"thumbnail\":\"#/components/schemas/RepresentationUpload\",\"preview\":\"#/components/schemas/RepresentationUpload\",\"optimized\":\"#/components/schemas/RepresentationUpload\",\"other\":\"#/components/schemas/RepresentationUpload\",\"anchored-text\":\"#/components/schemas/AnchoredTextUpload\"}}}}}},\"responses\":{\"202\":{\"description\":\"The \
   resource holds the file: added by this upload, or held before \
   it.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/AddRepresentationResponse\"}}}},\"400\":{\"description\":\"The \
   upload is not multipart/form-data, or not what its `rel` says it is, a \
   RepresentationUpload or an AnchoredTextUpload (a field it requires is \
   missing, or one is not what it must be, `rel` `display` among them); \
   `instrument` is not what it must be; the format's base media type is not a \
   SupportedMediaType; `storageUri` names no place a file may be added at; an \
   anchored text does not unpack, names a `storageUri`, is for a display whose \
   text is not derived, or was read from bytes the display never had; or the \
   upload carries no `Idempotency-Key`, or one that is not 1 to 255 \
   characters. The message names what is \
   wrong.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"403\":{\"description\":\"An \
   anchored text of a worker's that cites no job, or one that cites a job that \
   is not the caller's or does not give this resource its text. Nothing is \
   stored or recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"404\":{\"description\":\"`Resource \
   not found`: the knowledge base has no such resource, or the path's `{id}` \
   is not a `ResourceId` and so names \
   none.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"409\":{\"description\":\"Another \
   file is at `storageUri`, of this resource, of another or of none, or a \
   resource holds one there that is gone. An addition replaces no file. Or the \
   bytes an anchored text was read from have another than the one it \
   `replaces`. Nothing is stored or recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"description\":\"The \
   knowledge base could not store or record the representation; the message \
   says \
   why.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/resources/{id}/jsonld\":{\"get\":{\"operationId\":\"getResourceJsonLd\",\"summary\":\"Get \
   a resource's JSON-LD description\",\"description\":\"The linked-data \
   description of the resource: its descriptor, all its annotations, and the \
   annotations on other resources that reference it \226\128\148 the \
   Archivist's answer, proxied. This is where the `Link: \
   rel=\\\"describedby\\\"` header of every content response \
   points.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   resource's JSON-LD \
   description\",\"headers\":{\"Cache-Control\":{\"description\":\"Annotations \
   and references change, so a cache must \
   revalidate.\",\"schema\":{\"type\":\"string\",\"enum\":[\"no-cache\"]}}},\"content\":{\"application/ld+json\":{\"schema\":{\"$ref\":\"#/components/schemas/GetResourceResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"The \
   knowledge base has no such resource, or the path's `{id}` is not a \
   `ResourceId` and so names \
   none.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/resources/{id}/annotations\":{\"get\":{\"operationId\":\"getResourceAnnotations\",\"summary\":\"Get \
   a resource's annotations\",\"description\":\"Every annotation on the \
   resource, with people named, and how many there are: the Archivist's \
   answer, passed through as it arrives. This is a read of content, so it is \
   here and not on the bus: a resource's annotations grow without a bound, and \
   a bus message has \
   one.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   resource's \
   annotations\",\"headers\":{\"Cache-Control\":{\"description\":\"Annotations \
   change, so a cache must \
   revalidate.\",\"schema\":{\"type\":\"string\",\"enum\":[\"no-cache\"]}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/GetAnnotationsResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"The \
   knowledge base has no such resource, or the path's `{id}` is not a \
   `ResourceId` and so names \
   none.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/api/resources/{id}\":{\"get\":{\"operationId\":\"getResourceRepresentationWithMediaToken\",\"summary\":\"Get \
   a resource's stored representation (browser-friendly \
   alias)\",\"description\":\"Identical pipe to GET /resources/{id} \
   \226\128\148 verbatim bytes, of the display or of the representation \
   `checksum` names, whole or a range of them, stored media type in \
   Content-Type, Accept never read. Exists only as the auth affordance for \
   `<img>`, media players, PDF.js and download links, which are given an \
   address and nothing else: the `?token=` media token rides along \
   automatically. A read with a media token names the token's own `checksum`, \
   and is refused 401 when it names another or none, whatever bearer token \
   comes beside \
   it.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]},{\"mediaToken\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"name\":\"checksum\",\"in\":\"query\",\"required\":false,\"description\":\"Which \
   of the resource's representations to answer, by the `checksum` its \
   description gives it. Absent, the display. One that is no representation's, \
   or no checksum, names none. With a media token, the `checksum` the token \
   was asked \
   for.\",\"schema\":{\"type\":\"string\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"},{\"name\":\"Range\",\"in\":\"header\",\"required\":false,\"description\":\"Asks \
   for one range of the bytes in place of the whole (RFC 9110 \194\167 14.2): \
   `bytes=<first>-<last>`, `bytes=<first>-` for every byte from `<first>` on, \
   or `bytes=-<count>` for the last `<count>`. The first byte is 0. \
   contract/TRANSPORT-HTTP.md \194\167 A range of a resource's bytes says how \
   each is answered, and which are \
   ignored.\",\"schema\":{\"type\":\"string\"}},{\"name\":\"If-Range\",\"in\":\"header\",\"required\":false,\"description\":\"Asks \
   for the range only if the bytes are still those this validator names (RFC \
   9110 \194\167 13.1.5). No answer here carries a validator, so none can \
   match, and the whole is \
   answered.\",\"schema\":{\"type\":\"string\"}}],\"responses\":{\"200\":{\"description\":\"The \
   stored representation's bytes, verbatim, with the stored media type as \
   Content-Type (`application/octet-stream` when none is \
   recorded).\",\"headers\":{\"Link\":{\"description\":\"`</resources/{id}/jsonld>; \
   rel=\\\"describedby\\\"; type=\\\"application/ld+json\\\"` \226\128\148 \
   where the resource's JSON-LD description \
   is.\",\"schema\":{\"type\":\"string\"}},\"Cache-Control\":{\"description\":\"The \
   reader's own cache may keep the bytes for a year and not ask for them \
   again. `private`: no shared cache may keep them, since it answers other \
   people too, and would give them the bytes once the credential has expired, \
   or with no credential at \
   all.\",\"schema\":{\"type\":\"string\",\"enum\":[\"private, \
   max-age=31536000, immutable\"]}},\"Accept-Ranges\":{\"description\":\"A \
   range of these bytes may be asked \
   for.\",\"schema\":{\"type\":\"string\",\"enum\":[\"bytes\"]}},\"Content-Length\":{\"description\":\"How \
   many bytes this answer \
   carries.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9]+$\"}}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"206\":{\"description\":\"Of \
   those bytes, the ones `Range` asks for: as many as there are, and no \
   others.\",\"headers\":{\"Link\":{\"description\":\"`</resources/{id}/jsonld>; \
   rel=\\\"describedby\\\"; type=\\\"application/ld+json\\\"` \226\128\148 \
   where the resource's JSON-LD description \
   is.\",\"schema\":{\"type\":\"string\"}},\"Cache-Control\":{\"description\":\"The \
   reader's own cache may keep the bytes for a year and not ask for them \
   again. `private`: no shared cache may keep them, since it answers other \
   people too, and would give them the bytes once the credential has expired, \
   or with no credential at \
   all.\",\"schema\":{\"type\":\"string\",\"enum\":[\"private, \
   max-age=31536000, immutable\"]}},\"Accept-Ranges\":{\"description\":\"A \
   range of these bytes may be asked \
   for.\",\"schema\":{\"type\":\"string\",\"enum\":[\"bytes\"]}},\"Content-Length\":{\"description\":\"How \
   many bytes this answer \
   carries.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9]+$\"}},\"Content-Range\":{\"description\":\"`bytes \
   <from>-<to>/<length>`: the first byte sent and the last, counted from 0, \
   and how many the representation \
   holds.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^bytes \
   [0-9]+-[0-9]+/[0-9]+$\"}}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"`Resource \
   not found` when the knowledge base has no such resource, or the path's \
   `{id}` is not a `ResourceId` and so names none; `Resource representation \
   not found` when it has the resource but not its bytes, or no representation \
   with that \
   `checksum`.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"416\":{\"$ref\":\"#/components/responses/RangeNotSatisfiable\"},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/conversations/{conversationId}\":{\"get\":{\"operationId\":\"getConversation\",\"summary\":\"Get \
   a conversation\",\"description\":\"A conversation's turns, and the runs of \
   a model over it with how each stands, with people named: the Archivist's \
   answer, passed through as it arrives. It holds no message's words, which \
   are its resource's content, and no tool call, which is its run's. A \
   conversation grows without a bound, and a bus message has one, so this read \
   is here and not on the \
   bus.\",\"tags\":[\"Conversations\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"conversationId\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ConversationId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   conversation\",\"headers\":{\"Cache-Control\":{\"description\":\"A \
   conversation grows, so a cache must \
   revalidate.\",\"schema\":{\"type\":\"string\",\"enum\":[\"no-cache\"]}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/Conversation\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"The \
   knowledge base has no such conversation, or the path's `{conversationId}` \
   is not a `ConversationId` and so names \
   none.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/conversations/{conversationId}/turns/{turnId}\":{\"put\":{\"operationId\":\"uploadMessage\",\"summary\":\"Add \
   a turn with its message\",\"description\":\"Upload a message's bytes with \
   its name and media type, as multipart/form-data, and add it to a \
   conversation as a turn. The gateway forwards the upload untouched to the \
   Archivist, which makes the message a resource, chooses where its file goes, \
   and records the resource and then the turn, both for the caller the gateway \
   verified. The message's resource id comes back with 202. A conversation \
   begins with its first turn, so an upload under a `conversationId` the \
   knowledge base does not hold begins one.\\n\\n**The two ids.** The sender \
   chooses both. Under them the same upload may be sent any number of times: \
   it is recorded once, and every later one is answered as the first was, and \
   finishes what a crash left half done. Another upload under the same two ids \
   is refused 422. It carries no `Idempotency-Key`, since the path is its \
   name.\\n\\nA turn whose message is a resource already there has no bytes to \
   send, and is `yield:add-turn` on the bus. Bytes travel on this HTTP \
   request, never on the \
   bus.\",\"tags\":[\"Conversations\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"conversationId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   conversation the turn joins, or \
   begins.\",\"schema\":{\"$ref\":\"#/components/schemas/ConversationId\"}},{\"name\":\"turnId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   turn's own id in \
   it.\",\"schema\":{\"$ref\":\"#/components/schemas/TurnId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"$ref\":\"#/components/schemas/MessageUpload\"}}}},\"responses\":{\"202\":{\"description\":\"The \
   message is a resource, and the turn is in the \
   conversation\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/CreateResourceResponse\"}}}},\"400\":{\"description\":\"The \
   body is not multipart/form-data, or not a MessageUpload (a field it \
   requires is missing, or one is not what it must be); the format's base \
   media type is not a SupportedMediaType; or `instrument` is not what it must \
   be. The message names what is wrong. Nothing is stored or recorded. A path \
   whose `{conversationId}` or `{turnId}` is not what its kind of id is, is \
   refused here \
   too.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"409\":{\"description\":\"The \
   conversation cannot take the turn as it stands: `priorTurnId` names no turn \
   of it, or `runId` no run of it that is open, or the turn does not come \
   after the one its run answers. The message says which. Nothing is stored or \
   recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"422\":{\"description\":\"The \
   conversation holds a turn under this id that is another: of another sender, \
   of other fields, or with other bytes. Nothing is stored or recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"description\":\"The \
   message could not be stored, or the record refused the message or the turn; \
   the message says why. A message recorded without its turn gets it when the \
   upload is sent \
   again.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/conversations/{conversationId}/runs/{runId}\":{\"get\":{\"operationId\":\"getConversationRun\",\"summary\":\"Get \
   a run of a conversation\",\"description\":\"A run of a model over a \
   conversation: what it was given and shown, how it stands, and each tool it \
   called, with what became of the call and what the model was told, with \
   people named. It is the Archivist's answer, passed through as it arrives. \
   What a tool answers may be longer than a bus message, so this read is here \
   and not on the \
   bus.\",\"tags\":[\"Conversations\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"conversationId\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ConversationId\"}},{\"name\":\"runId\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/RunId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   run\",\"headers\":{\"Cache-Control\":{\"description\":\"A run grows until \
   it ends, so a cache must \
   revalidate.\",\"schema\":{\"type\":\"string\",\"enum\":[\"no-cache\"]}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ConversationRunDetail\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"The \
   knowledge base has no such conversation, or it has no such run; or an id of \
   the path is not what its kind of id is, and so names \
   nothing.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/given-texts\":{\"post\":{\"operationId\":\"uploadGivenText\",\"summary\":\"Keep \
   a text a model is given\",\"description\":\"Upload the instructions a model \
   is given beside a conversation, or the definitions of its tools, as \
   multipart/form-data, before the run that is given them starts. The gateway \
   forwards the upload untouched to the Archivist, and the id of the resource \
   that holds the text comes back with 202.\\n\\nThe same text is one \
   resource, whoever sends it and for whichever conversation: the resource's \
   id is made of its checksum. So an upload carries no `Idempotency-Key`, and \
   one of a text the knowledge base holds records nothing and is answered with \
   the resource that holds \
   it.\",\"tags\":[\"Conversations\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"$ref\":\"#/components/schemas/GivenTextUpload\"}}}},\"responses\":{\"202\":{\"description\":\"The \
   knowledge base holds the \
   text\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/CreateResourceResponse\"}}}},\"400\":{\"description\":\"The \
   body is not multipart/form-data, or not a GivenTextUpload; the text is not \
   UTF-8, or is empty; or tool definitions are not JSON. The message names \
   what is wrong. Nothing is stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"422\":{\"description\":\"The \
   knowledge base holds this very text as the other kind: instructions as tool \
   definitions, or the reverse. Nothing is recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"description\":\"The \
   text could not be stored, or the record refused it; the message says \
   why.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}}},\"components\":{\"parameters\":{\"Traceparent\":{\"name\":\"traceparent\",\"in\":\"header\",\"required\":false,\"description\":\"The \
   W3C trace context's `traceparent`: the trace and span the request is made \
   in. The gateway's span of the request is that span's child, and every frame \
   it publishes for the request travels in the same trace \
   (contract/EVENT-BUS.md \194\167 Trace context on a relayed frame). Without \
   one, or with one it cannot read, which it reads as none (W3C Trace Context \
   \194\167 3.2), the gateway roots a trace of its \
   own.\",\"schema\":{\"type\":\"string\",\"minLength\":1}},\"Tracestate\":{\"name\":\"tracestate\",\"in\":\"header\",\"required\":false,\"description\":\"The \
   W3C trace context's `tracestate`, when the request's trace has one: carried \
   on with its `traceparent`, and read only with \
   one.\",\"schema\":{\"type\":\"string\",\"minLength\":1}}},\"responses\":{\"AtCapacity\":{\"description\":\"The \
   gateway holds as much as it can: the bytes queued for its streams have \
   reached its capacity (GatewayConfig `capacity`). The body's `code` is \
   `capacity`. Nothing about the caller is at fault; `Retry-After` is the \
   number of seconds to wait before trying \
   again.\",\"headers\":{\"Retry-After\":{\"description\":\"Seconds to wait \
   before trying \
   again.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9]+$\"}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/LimitRefusal\"}}}},\"InternalError\":{\"description\":\"The \
   service failed in a way no other status describes. The body is an \
   ErrorResponse like every other \
   error.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"PayloadTooLarge\":{\"description\":\"The \
   body is larger than the operation's `x-xynolog-limits.maxBodyBytes`. A body \
   whose Content-Length says so is refused before any of it is read; one sent \
   without a length is refused once more than that has \
   arrived.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"RangeNotSatisfiable\":{\"description\":\"The \
   representation is not empty, and holds no byte of the range that `Range` \
   asks for: one that begins at `<length>` or later, or the last 0 \
   bytes.\",\"headers\":{\"Content-Range\":{\"description\":\"`bytes \
   */<length>`: how many bytes the representation \
   holds.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^bytes \
   \\\\*/[0-9]+$\"}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"ServiceUnavailable\":{\"description\":\"The \
   Archivist, which holds the knowledge base's record and bytes, could not be \
   reached or refused the \
   gateway.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"TooManyRequests\":{\"description\":\"A \
   limit on the caller was met; the body's `code` names which. `Retry-After` \
   is the number of seconds after which the refusal will have lifted. For \
   `unanswered-requests` that is when the client's oldest unanswered request \
   expires; a reply to any of them frees a slot sooner. A `refusal-rate` \
   refusal answers a refused credential: a client that can renew its token \
   does not wait, it renews and sends \
   again.\",\"headers\":{\"Retry-After\":{\"description\":\"Seconds to wait \
   before trying \
   again.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9]+$\"}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/LimitRefusal\"}}}},\"Unauthorized\":{\"description\":\"No \
   credential, or one the gateway does not accept (see the `bearerAuth` \
   scheme). The challenge names where to learn which issuer to sign in at: \
   `Bearer \
   resource_metadata=\\\"<origin>/.well-known/oauth-protected-resource\\\"`, \
   with `error=\\\"invalid_token\\\"` first when a credential was presented \
   and refused (RFC 6750 \194\1673, RFC 9728 \194\1675.1). `<origin>` is the \
   one the request's `Host` names, and for a request that names none, the \
   gateway's `publicUrl`. With no credential, the body's `hint` names the \
   header to send; a refused credential is not told why it was \
   refused.\",\"headers\":{\"WWW-Authenticate\":{\"description\":\"`Bearer \
   [error=\\\"invalid_token\\\", \
   ]resource_metadata=\\\"<origin>/.well-known/oauth-protected-resource\\\"`\",\"schema\":{\"type\":\"string\",\"pattern\":\"^Bearer \
   (error=\\\"invalid_token\\\", \
   )?resource_metadata=\\\"[^\\\"]+/\\\\.well-known/oauth-protected-resource\\\"$\"}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"schemas\":{\"AddRepresentationResponse\":{\"description\":\"The \
   representation an upload added, as the resource now holds it. Bytes the \
   resource held already add nothing, and the answer is the representation \
   that holds them: its `rel` and `storageUri` are its own, and may not be the \
   upload's.\",\"type\":\"object\",\"properties\":{\"representation\":{\"$ref\":\"#/components/schemas/Representation\"}},\"required\":[\"representation\"]},\"AddedRepresentationRole\":{\"description\":\"What \
   a file added to a resource is for, as Representation's `rel` says it. Never \
   `display`: a resource has one, the file it was created with. Never \
   `anchored-text`: AnchoredTextFields is what an upload states of \
   one.\",\"type\":\"string\",\"enum\":[\"source\",\"thumbnail\",\"preview\",\"optimized\",\"other\"]},\"Agent\":{\"description\":\"Who \
   did something, or asked for it: a Web Annotation / W3C PROV Agent, \
   identified by its DID and nothing else. Discriminated by @type: Person or \
   Software (named member schemas: AgentPerson, AgentSoftware). The two are \
   peers, and are described alike. What an agent used is no part of who it is: \
   an act says that in its \
   `instrument`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/AgentPerson\"},{\"$ref\":\"#/components/schemas/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/components/schemas/AgentPerson\",\"Software\":\"#/components/schemas/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
   human participant, the Person branch of Agent: who they are, and nothing \
   else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
   identifier (e.g. \
   did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
   name. ABSENT until resolved: a Person is identified by `@id` and nothing \
   else, and what they are called is recorded once per change, in a log of \
   their own, and filled in when a record is read. An artifact therefore never \
   freezes a name, which is what lets a correction reach every artifact its \
   subject ever wrote. Absent also means genuinely unknown \226\128\148 a DID \
   this knowledge base has no profile \
   for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
   software peer, the Software branch of Agent: an agent, which is an account \
   as a person is. It is who it is, and nothing else: the model it ran, and \
   how that was set, are its act's `instrument`. Its `name` is no part of what \
   the knowledge base writes: what its issuer calls it is its profile, and \
   readers fill it in, as they do a \
   person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
   agent's DID: did:web:<domain>:agents:<subject>, its account at the \
   knowledge base's \
   issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
   the agent is called. ABSENT until resolved: filled in from its profile when \
   a record is read, as a Person's name is. Absent also where its issuer has \
   given it no name. Not \
   parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AnchorRect\":{\"description\":\"Where \
   a clicked annotation's element is on the viewer's screen: its rectangle in \
   viewport pixels, as a DOM rectangle states it. A viewer's own geometry: it \
   rides a viewer's local frames, and a frame another participant's screen \
   receives carries \
   none.\",\"type\":\"object\",\"properties\":{\"x\":{\"description\":\"The \
   rectangle's horizontal \
   origin.\",\"type\":\"number\"},\"y\":{\"description\":\"The rectangle's \
   vertical origin.\",\"type\":\"number\"},\"width\":{\"description\":\"The \
   rectangle's width.\",\"type\":\"number\"},\"height\":{\"description\":\"The \
   rectangle's height.\",\"type\":\"number\"},\"top\":{\"description\":\"The \
   rectangle's top \
   edge.\",\"type\":\"number\"},\"right\":{\"description\":\"The rectangle's \
   right edge.\",\"type\":\"number\"},\"bottom\":{\"description\":\"The \
   rectangle's bottom \
   edge.\",\"type\":\"number\"},\"left\":{\"description\":\"The rectangle's \
   left \
   edge.\",\"type\":\"number\"}},\"required\":[\"x\",\"y\",\"width\",\"height\",\"top\",\"right\",\"bottom\",\"left\"]},\"AnchoredText\":{\"description\":\"Text \
   paired with the geometry that indexes it \226\128\148 the minimum needed to \
   turn a range of the text, two offsets counted in Unicode code points, into \
   a selection, or a rectangle into a quote. Whole-resource: a producer \
   iterates page by page, but every consumer wants one \
   map.\",\"type\":\"object\",\"properties\":{\"text\":{\"description\":\"Reading-order \
   text of the whole \
   resource.\",\"type\":\"string\"},\"items\":{\"description\":\"Positioned \
   runs indexing `text`, roughly one per \
   word.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/PdfTextItem\"}}},\"required\":[\"text\",\"items\"]},\"AnchoredTextAbsent\":{\"description\":\"There \
   is no coordinate map to serve, and WHY \226\128\148 the distinction a bare \
   null could not carry.\\n\\nOne member covers both absences because neither \
   carries a payload; `kind` alone is the fact. Retryability is legible from \
   the name, deliberately: a caller must not need a lookup table to decide \
   whether to come \
   back.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant, \
   sharing the `kind` field with the ExtractedText/ExtractionDeclined members \
   so the whole answer is one flat union.\\n\\n`not-yet` \226\128\148 the \
   resource's media type has text that is derived by reading its content, and \
   nobody has added a text read from the display's present bytes. \
   RETRY.\\n\\n`no-map` \226\128\148 the resource's media type has no derived \
   text, or the resource has no display. TERMINAL, while its display is of \
   that \
   type.\",\"type\":\"string\",\"enum\":[\"not-yet\",\"no-map\"]}},\"required\":[\"kind\"]},\"AnchoredTextAnswer\":{\"description\":\"What \
   a reader gets when it asks for a resource's coordinate map: the map, a \
   decline, or a named absence.\\n\\nDistinct from `ExtractionOutcome` on \
   purpose. That type is what an extractor RETURNS, which can never be 'not \
   yet'. This is the read answer, which can, so widening ExtractionOutcome \
   itself would have put an impossible state into an extraction's own \
   type.\\n\\nFlat, one discriminant: every member carries `kind`, rather than \
   nesting an outcome inside a status envelope and giving the wire two `kind` \
   fields at different \
   depths.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ExtractedText\"},{\"$ref\":\"#/components/schemas/ExtractionDeclined\"},{\"$ref\":\"#/components/schemas/AnchoredTextAbsent\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/components/schemas/ExtractedText\",\"declined\":\"#/components/schemas/ExtractionDeclined\",\"not-yet\":\"#/components/schemas/AnchoredTextAbsent\",\"no-map\":\"#/components/schemas/AnchoredTextAbsent\"}}},\"AnchoredTextFields\":{\"description\":\"What \
   an upload states of an anchored text it adds to a resource. It names no \
   place: the Archivist chooses it. The text belongs to the content it was \
   read from, which has at most one, so the one added takes the place of that \
   content's. The resource shows the one of its display's present \
   bytes.\",\"type\":\"object\",\"properties\":{\"format\":{\"description\":\"The \
   media type of an anchored text, which no upload gives a file of another \
   `rel`. The bytes are a \
   PageAnchoredText.\",\"type\":\"string\",\"enum\":[\"application/vnd.xynolog.anchored-text+json\"]},\"rel\":{\"type\":\"string\",\"enum\":[\"anchored-text\"]},\"contentChecksum\":{\"description\":\"The \
   checksum of the bytes this text was read from: the display's, or those of a \
   content it had before, as when it was given new content while the text was \
   read. The upload is refused where the display never had \
   them.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"},\"replaces\":{\"description\":\"The \
   checksum of the anchored text this one takes the place of, which is the one \
   read from the same bytes. Absent where there is none. The upload is refused \
   where those bytes have another by \
   now.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this text is added for: one that yields it, or the one that made the \
   resource. The knowledge base records it, holds the upload to that job, and \
   refuses a worker-role upload that cites none. Absent for a person's \
   own.\"},\"language\":{\"description\":\"IETF BCP 47 language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"instrument\":{\"description\":\"What this \
   file was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   adds the file, as the uploader's own word, and the representation shows it. \
   The display, and each other file, says its \
   own.\",\"type\":\"string\"}},\"required\":[\"format\",\"rel\",\"contentChecksum\"],\"not\":{\"required\":[\"storageUri\"]}},\"AnchoredTextJobDone\":{\"description\":\"What \
   a `yield` job that yields an anchored text reports, where it read a text or \
   added nothing. Where the resource has no text to read, that is added as a \
   decline, and the job reports \
   JobDeclined.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"What \
   became of the text. `added`: the content has it. The rest say why nothing \
   was added. `other-media-type`: the resource has no display, or one that is \
   not of the job's `mediaType`. `already-there`: the content has an anchored \
   text, and the job does not name it as the one to replace. \
   `content-unrecorded`: the display's file holds bytes the record does not \
   say it has, as when new content was saved there and is not recorded \
   yet.\",\"type\":\"string\",\"enum\":[\"added\",\"other-media-type\",\"already-there\",\"content-unrecorded\"]},\"contentChecksum\":{\"description\":\"The \
   content this is about, on a job that was to add a resource's anchored text: \
   the checksum of the bytes the job read, or, where it read none, of the \
   display's by the record. Absent where the record has none to name, since \
   the resource has no display or its file holds bytes the record does not say \
   it has; and on any other \
   job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnchoredTextJobParams\":{\"description\":\"The \
   parameters of a `yield` job that yields a resource's anchored text. The \
   resource is the `job:create`'s own `resourceId`. Whoever holds the job \
   reads the bytes the resource's display has when it begins, and adds the \
   text to the resource as theirs, or a decline that says why they have \
   none.\",\"type\":\"object\",\"properties\":{\"yields\":{\"type\":\"string\",\"enum\":[\"anchored-text\"]},\"mediaType\":{\"$ref\":\"#/components/schemas/DerivedTextMediaType\",\"description\":\"The \
   media type of the resource's display, without its parameters and in lower \
   case: of the file the text is read from, which a worker says it reads. \
   Where the display is of another type, nothing is \
   added.\"},\"replaces\":{\"description\":\"The checksum of the anchored text \
   this one is to take the place of. Where the bytes the display has by then \
   have a text that is not named here, nothing is added. Where they have none, \
   this says \
   nothing.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"yields\",\"mediaType\"],\"additionalProperties\":false},\"AnchoredTextUpload\":{\"description\":\"The \
   multipart upload that adds an anchored text to a resource: the file, and \
   its AnchoredTextFields. It is sent and forwarded as a RepresentationUpload \
   is, and by the same \
   routes.\",\"allOf\":[{\"$ref\":\"#/components/schemas/AnchoredTextFields\"},{\"type\":\"object\",\"properties\":{\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"}},\"required\":[\"file\"]}]},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"W3C \
   Web Annotation JSON-LD \
   context\",\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\"},\"type\":{\"description\":\"W3C \
   Annotation \
   type\",\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\"},\"id\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"target\":{\"description\":\"W3C \
   Web Annotation target: the id of the resource annotated, when the whole of \
   it is, or an object with source and optional selector \
   (fragment)\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ResourceId\"},{\"$ref\":\"#/components/schemas/AnnotationTarget\"}]},\"body\":{\"$ref\":\"#/components/schemas/AnnotationBodies\",\"description\":\"W3C \
   Web Annotation body. Optional per the W3C spec \226\128\148 annotations \
   whose motivation alone is meaningful (highlighting) legitimately omit it. \
   Present values are either a single body or a non-empty array of bodies; \
   there is no empty \
   array.\"},\"creator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Web \
   Annotation creator \226\128\148 whom the annotation was made for. DERIVED \
   by the knowledge base at write time, never accepted from an emitter (a \
   payload carrying it is refused): the verified emitter of the write, or, \
   when the write cites a job, whoever that job was for. A Person for \
   human-requested work; a Software peer for autonomous-agent \
   work.\"},\"created\":{\"description\":\"When the annotation was MADE \
   \226\128\148 the authoring moment, carried from the event that created it. \
   Not when a projection happened to write it: a store that rebuilds from the \
   log must preserve this value, never restamp \
   it.\",\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Web \
   Annotation generator \226\128\148 who made the annotation: the verified \
   emitter of the write, a person or software alike. DERIVED by the knowledge \
   base at write time, never accepted from an emitter (a payload carrying it \
   is refused). It is the `creator` too, unless one agent asked for the work \
   and another did it. What the maker used is \
   `instrument`.\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo \226\128\148 every party responsible for this annotation, \
   DERIVED by the knowledge base from `creator` and `generator`: `[creator, \
   generator]` when one agent asked for the work and another did it; collapsed \
   to the one agent when they are the same. Never accepted from an \
   emitter.\"},\"instrument\":{\"description\":\"What the annotation was made \
   with, each thing by its name, as the write that made it states: its maker's \
   own word, which nothing checks. What a later act was done with, an edit of \
   the body among them, is on that act's own event and never here. Set by the \
   knowledge base from the event that made the annotation: a write states it \
   beside the annotation, and one that carries it here is refused. Xynolog's \
   own member: the Web Annotation model has none for \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationAddedPayload\":{\"description\":\"Payload \
   for mark:added domain \
   event\",\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\"},\"contentChecksum\":{\"description\":\"SHA-256 \
   of resource content at annotation \
   time\",\"type\":\"string\"}},\"required\":[\"annotation\"]},\"AnnotationBodies\":{\"description\":\"What \
   an annotation's `body` holds: one body, or a non-empty list of them. There \
   is no empty list: an annotation with nothing to say has no \
   `body`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/AnnotationBody\"},{\"description\":\"Non-empty \
   array of mixed TextualBody (tagging) and SpecificResource (linking) \
   bodies\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AnnotationBody\"},\"minItems\":1}]},\"AnnotationBody\":{\"description\":\"An \
   annotation's body: a TextualBody carries text the annotation states (entity \
   tags, descriptions, comments), a SpecificResource points at what it links \
   to. Tell them apart by `type`, which is required on both and single-valued \
   \226\128\148 a consumer never has to probe for which fields happen to be \
   present.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/TextualBody\"},{\"$ref\":\"#/components/schemas/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/components/schemas/TextualBody\",\"SpecificResource\":\"#/components/schemas/SpecificResource\"}}},\"AnnotationBodyUpdatedPayload\":{\"description\":\"Payload \
   for mark:body-updated domain \
   event\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/BodyOperation\"}}},\"required\":[\"annotationId\",\"operations\"]},\"AnnotationId\":{\"description\":\"An \
   annotation's id: a name, never the annotation's URI. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationReference\":{\"description\":\"An \
   annotation elsewhere that refers to a \
   resource.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"id\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Reference \
   annotation ID\"},\"resourceName\":{\"description\":\"Name of the resource \
   containing the reference. Absent where no description of that resource is \
   held, and where its name is \
   empty.\",\"type\":\"string\",\"minLength\":1},\"target\":{\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"ID \
   of resource containing the \
   reference\"},\"selector\":{\"type\":\"object\",\"properties\":{\"exact\":{\"description\":\"The \
   selected text that references this \
   resource\",\"type\":\"string\"}},\"required\":[\"exact\"]}},\"required\":[\"source\",\"selector\"]}},\"required\":[\"kind\",\"id\",\"target\"]},\"AnnotationRemovedPayload\":{\"description\":\"Payload \
   for mark:removed domain \
   event\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"annotationId\"]},\"AnnotationSelector\":{\"description\":\"What \
   the `selector` of a target, or of a body that links to a passage, holds: \
   one W3C selector, or several of the same \
   segment.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/Selector\"},{\"description\":\"Several \
   selectors of the same segment, each a different way of finding \
   it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Selector\"}}]},\"AnnotationTarget\":{\"description\":\"W3C \
   Web Annotation target object - source is required, selector is \
   optional\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Stated \
   by the annotation of a span: the target is a part of its source, which the \
   selector picks out. An annotation of a resource as a whole states \
   none.\",\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource being \
   annotated\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"Optional \
   selector to identify a specific segment of the source \
   resource\"}},\"required\":[\"source\"]},\"ArchivistEngines\":{\"description\":\"The \
   engine for each job and each Librarian actor, behind `browse:engines`: a \
   provider and a model, and no credential. It is the knowledge base's \
   Inference document's `engines` as they stand, with no fallback, so a job or \
   an actor absent here has no \
   engine.\",\"type\":\"object\",\"properties\":{\"jobs\":{\"description\":\"The \
   engine each job is done with when software does it, keyed as a job \
   description is: by `jobType`, for `mark` by motivation, and for `yield` by \
   what is \
   yielded.\",\"type\":\"object\",\"properties\":{\"mark\":{\"description\":\"The \
   engine for `mark` jobs of each \
   motivation.\",\"type\":\"object\",\"properties\":{\"highlighting\":{\"$ref\":\"#/components/schemas/Engine\"},\"commenting\":{\"$ref\":\"#/components/schemas/Engine\"},\"assessing\":{\"$ref\":\"#/components/schemas/Engine\"},\"linking\":{\"$ref\":\"#/components/schemas/Engine\"},\"tagging\":{\"$ref\":\"#/components/schemas/Engine\"}},\"additionalProperties\":false},\"yield\":{\"description\":\"The \
   engine for `yield` jobs of each thing a model \
   yields.\",\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/Engine\"}},\"additionalProperties\":false}},\"additionalProperties\":false},\"actors\":{\"description\":\"The \
   engine each Librarian actor that calls a model \
   asks.\",\"type\":\"object\",\"properties\":{\"gatherer\":{\"$ref\":\"#/components/schemas/Engine\"},\"matcher\":{\"$ref\":\"#/components/schemas/Engine\"}},\"additionalProperties\":false}},\"required\":[\"jobs\",\"actors\"],\"additionalProperties\":false},\"AssessingJobParams\":{\"description\":\"What \
   an assessing job takes: passages of the resource are marked, each with an \
   assessment of \
   it.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"assessing\"]},\"instructions\":{\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\",\"type\":\"string\"},\"tone\":{\"description\":\"The stance the \
   assessments are written \
   from.\",\"type\":\"string\",\"enum\":[\"analytical\",\"critical\",\"balanced\",\"constructive\"]},\"density\":{\"description\":\"How \
   many annotations to aim for per 2000 words of the \
   resource.\",\"type\":\"number\"},\"language\":{\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"AttributedEvent\":{\"description\":\"A \
   persisted event as a history reply carries it: the stored event, and the \
   agent its `userId` identifies. The agent is derived when the reply is made \
   \226\128\148 the DID read into a Person or a Software agent, and its `name` \
   filled in from the knowledge base's profiles \226\128\148 and is stored \
   nowhere. An agent with no profile carries no \
   `name`.\",\"type\":\"object\",\"allOf\":[{\"$ref\":\"#/components/schemas/StoredEventResponse\"},{\"type\":\"object\",\"properties\":{\"agent\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   `userId` \
   is.\"}},\"required\":[\"agent\"]}]},\"BeckonFocusEvent\":{\"description\":\"Emitted \
   to draw attention to a resource: to one of its annotations, or, with no \
   annotation, to the resource as a whole. The resource is always named. A \
   focus on an annotation scrolls a viewer showing that resource to it, and a \
   viewer showing a different resource ignores it \226\128\148 a deliberate \
   ignore rather than a silent no-op. A focus on the resource as a whole \
   brings that resource forward, opened if it is not open, at its \
   top.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource this focus applies to, always named. With an annotation it is a \
   guard: a viewer showing a different resource ignores the event. With none \
   it is the resource the focus brings \
   forward.\"}},\"required\":[\"resourceId\"]},\"BeckonHoverEvent\":{\"description\":\"Emitted \
   when an annotation is hovered over for \
   beckoning\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"anyOf\":[{\"$ref\":\"#/components/schemas/AnnotationId\"},{\"type\":\"null\"}]}},\"required\":[\"annotationId\"]},\"BeckonSparkleEvent\":{\"description\":\"Emitted \
   when a sparkle effect is triggered on an \
   annotation\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"annotationId\"]},\"Binary\":{\"description\":\"Bytes \
   held whole: all of them at once, read as often as wanted. In JSON, the \
   standard base64 of the bytes, padded (RFC 4648 section 4), as \
   definitions/tables/json/binary_cases.ml states \
   it.\",\"type\":\"string\",\"format\":\"binary\"},\"BindBodyOperation\":{\"description\":\"One \
   edit to a linking annotation's body list: add or remove a body item, or \
   replace an existing \
   one.\",\"type\":\"object\",\"properties\":{\"op\":{\"description\":\"The \
   type of body \
   operation\",\"type\":\"string\",\"enum\":[\"add\",\"remove\",\"replace\"]},\"item\":{\"$ref\":\"#/components/schemas/AnnotationBody\",\"description\":\"Body \
   item for add \
   operations\"},\"oldItem\":{\"$ref\":\"#/components/schemas/AnnotationBody\",\"description\":\"Previous \
   body item for replace \
   operations\"},\"newItem\":{\"$ref\":\"#/components/schemas/AnnotationBody\",\"description\":\"Replacement \
   body item for replace \
   operations\"}},\"required\":[\"op\"]},\"BindBodyUpdated\":{\"description\":\"Void \
   success reply emitted on the bind:body-updated channel after \
   bind:update-body has been applied, matched to the originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{}},\"BindInitiateCommand\":{\"description\":\"Command \
   payload sent on the bind:initiate bus channel to start a bind \
   flow.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation being \
   bound\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource being bound \
   to\"},\"defaultTitle\":{\"description\":\"Default title for the bound \
   annotation\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
   types to associate with the \
   annotation\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"annotationId\",\"resourceId\",\"defaultTitle\",\"entityTypes\"]},\"BindUpdateBodyCommand\":{\"description\":\"Command \
   payload sent on the bind:update-body bus channel to modify annotation \
   bodies.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation whose body is being \
   updated\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource the annotation belongs \
   to\"},\"operations\":{\"description\":\"Ordered body-list edits to \
   apply.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/BindBodyOperation\"}}},\"required\":[\"annotationId\",\"resourceId\",\"operations\"]},\"BodyOperation\":{\"description\":\"One \
   change to an annotation's bodies: a body added, a body removed, or one body \
   replaced by \
   another.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/BodyOperationAdd\"},{\"$ref\":\"#/components/schemas/BodyOperationRemove\"},{\"$ref\":\"#/components/schemas/BodyOperationReplace\"}]},\"BodyOperationAdd\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"add\"]},\"item\":{\"$ref\":\"#/components/schemas/AnnotationBody\"}},\"required\":[\"op\",\"item\"]},\"BodyOperationRemove\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"remove\"]},\"item\":{\"$ref\":\"#/components/schemas/AnnotationBody\"}},\"required\":[\"op\",\"item\"]},\"BodyOperationReplace\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"replace\"]},\"oldItem\":{\"$ref\":\"#/components/schemas/AnnotationBody\"},\"newItem\":{\"$ref\":\"#/components/schemas/AnnotationBody\"}},\"required\":[\"op\",\"oldItem\",\"newItem\"]},\"BodyPurpose\":{\"description\":\"W3C \
   Web Annotation body purpose vocabulary - \
   https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"BrowseAnnotationHistoryRequest\":{\"description\":\"Request \
   to browse the history of an \
   annotation\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"]},\"BrowseAnnotationHistoryResult\":{\"description\":\"Result \
   of browsing annotation \
   history\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetAnnotationHistoryResponse\"}},\"required\":[\"response\"]},\"BrowseAnnotationRequest\":{\"description\":\"Request \
   to browse a single \
   annotation\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"]},\"BrowseAnnotationResult\":{\"description\":\"Result \
   of browsing a single \
   annotation\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetAnnotationResponse\"}},\"required\":[\"response\"]},\"BrowseClickEvent\":{\"description\":\"An \
   annotation was clicked \226\128\148 open it: the viewer selects its entry \
   in the annotations panel and relays a focus signal to scroll to it. The \
   annotation id is the whole address; it identifies exactly one annotation on \
   exactly one resource, so no resource field is carried and none is needed to \
   scope the event. Motivation is NOT on the wire either: the viewer derives \
   it from the annotation the id names, so the wire states the fact once. A \
   viewer that has not loaded that annotation finds nothing and does nothing. \
   Emitted locally by every clickable annotation surface, and over the wire by \
   a driver opening an annotation on another participant's \
   screen.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"anchorRect\":{\"$ref\":\"#/components/schemas/AnchorRect\"}},\"required\":[\"annotationId\"]},\"BrowseConversationsRequest\":{\"description\":\"Request \
   for a page of the knowledge base's conversations, the one with the latest \
   turn \
   first.\",\"type\":\"object\",\"properties\":{\"conversationIds\":{\"description\":\"Which \
   conversations to list. Absent for all of them. One the knowledge base does \
   not hold is left \
   out.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"minItems\":1,\"maxItems\":200,\"uniqueItems\":true},\"offset\":{\"description\":\"How \
   many of the conversations are passed over before the page \
   begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   most conversations a page \
   has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":200}}},\"BrowseConversationsResult\":{\"description\":\"Result \
   of browsing \
   conversations\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/ListConversationsResponse\"}},\"required\":[\"response\"]},\"BrowseDirectoryFailed\":{\"description\":\"The \
   payload of `browse:directory-failed`: a CommandError that names the \
   directory that could not be \
   read.\",\"allOf\":[{\"$ref\":\"#/components/schemas/CommandError\"},{\"type\":\"object\",\"properties\":{\"path\":{\"description\":\"The \
   path the read was asked \
   for.\",\"type\":\"string\"}},\"required\":[\"path\"]}]},\"BrowseDirectoryRequest\":{\"description\":\"Request \
   to browse a directory \
   listing\",\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\"},\"sort\":{\"type\":\"string\",\"enum\":[\"name\",\"mtime\",\"annotationCount\"]}},\"required\":[\"path\"]},\"BrowseDirectoryResult\":{\"description\":\"Result \
   of browsing a directory \
   listing\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/BrowseDirectoryResultResponse\"}},\"required\":[\"response\"]},\"BrowseDirectoryResultResponse\":{\"description\":\"A \
   listing of a directory of the working tree, as the Archivist answers \
   `browse:directory-requested` with it \
   (contract/ARCHIVIST.md).\",\"type\":\"object\",\"properties\":{\"path\":{\"description\":\"The \
   directory path that was listed, relative to project \
   root\",\"type\":\"string\"},\"entries\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/DirectoryEntry\"}}},\"required\":[\"path\",\"entries\"],\"additionalProperties\":false},\"BrowseEnginesRequest\":{\"description\":\"Request \
   for the knowledge base's engines: those its Inference document \
   names\",\"type\":\"object\",\"properties\":{}},\"BrowseEnginesResult\":{\"description\":\"The \
   knowledge base's engines: those its Inference document names, and the jobs \
   it has each used \
   for\",\"type\":\"object\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"engines\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/EngineEntry\"}}},\"required\":[\"engines\"]}},\"required\":[\"response\"]},\"BrowseEntityTypeClickedEvent\":{\"description\":\"Emitted \
   when an entity type is clicked in the browse \
   panel\",\"type\":\"object\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"BrowseEntityTypesRequest\":{\"description\":\"Request \
   to browse available entity \
   types\",\"type\":\"object\",\"properties\":{}},\"BrowseEntityTypesResult\":{\"description\":\"Result \
   of browsing entity \
   types\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetEntityTypesResponse\"}},\"required\":[\"response\"]},\"BrowseEventsRequest\":{\"description\":\"Request \
   to browse events for a \
   resource\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"type\":{\"type\":\"string\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resourceId\"]},\"BrowseEventsResult\":{\"description\":\"Result \
   of browsing events for a \
   resource\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetEventsResponse\"}},\"required\":[\"response\"]},\"BrowseExternalNavigateEvent\":{\"description\":\"Emitted \
   when navigation to an external URL is \
   requested\",\"type\":\"object\",\"properties\":{\"url\":{\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"url\"]},\"BrowseKbRequest\":{\"description\":\"Request \
   for the knowledge base's description of \
   itself\",\"type\":\"object\",\"properties\":{}},\"BrowseKbResult\":{\"description\":\"Result \
   of \
   browse:kb-requested\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/KbDescription\"}},\"required\":[\"response\"]},\"BrowseLinkClickedEvent\":{\"description\":\"Emitted \
   when a link is clicked in the browse \
   panel\",\"type\":\"object\",\"properties\":{\"href\":{\"type\":\"string\"},\"label\":{\"type\":\"string\"}},\"required\":[\"href\"]},\"BrowsePanelOpenEvent\":{\"description\":\"Emitted \
   when a browse panel is \
   opened\",\"type\":\"object\",\"properties\":{\"panel\":{\"type\":\"string\"},\"scrollToAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"anchorRect\":{\"$ref\":\"#/components/schemas/AnchorRect\"}},\"required\":[\"panel\"]},\"BrowsePanelToggleEvent\":{\"description\":\"Emitted \
   when a browse panel is \
   toggled\",\"type\":\"object\",\"properties\":{\"panel\":{\"type\":\"string\"}},\"required\":[\"panel\"]},\"BrowseProfilesRequest\":{\"description\":\"Request \
   for the profiles of some principals: the DIDs a reply mentions. Bounded by \
   the question: a reader that has more asks in \
   parts.\",\"type\":\"object\",\"properties\":{\"dids\":{\"description\":\"The \
   principals asked \
   after.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/UserId\"},\"minItems\":1,\"maxItems\":500,\"uniqueItems\":true}},\"required\":[\"dids\"],\"additionalProperties\":false},\"BrowseProfilesResult\":{\"description\":\"The \
   profiles of the principals asked after: each that has one, keyed by DID. A \
   DID with no profile is absent, and is named by no \
   one.\",\"type\":\"object\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"profiles\":{\"description\":\"Each \
   profile, keyed by \
   DID.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/Profile\"}}},\"required\":[\"profiles\"],\"additionalProperties\":false}},\"required\":[\"response\"]},\"BrowseResourceCloseEvent\":{\"description\":\"Emitted \
   when a resource is closed in the browse \
   panel\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceOpenEvent\":{\"description\":\"Domain \
   intent to open a resource in the viewer: emitted locally by in-app link \
   handlers and remotely by another participant or a script; the viewer \
   translates it to host routing (nav:push), which never crosses the wire. \
   Deliberately not named 'navigate' \226\128\148 that word and the nav:* \
   prefix belong to the host-local framework \
   layer.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceReorderEvent\":{\"description\":\"Emitted \
   when resources are reordered in the browse \
   panel\",\"type\":\"object\",\"properties\":{\"oldIndex\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"newIndex\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"oldIndex\",\"newIndex\"]},\"BrowseResourceRequest\":{\"description\":\"Request \
   to browse a single \
   resource\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceResult\":{\"description\":\"A \
   resource's descriptor, and the sequence number of the last of its events \
   the descriptor reflects. Its annotations are not here: their number follows \
   the document's, so they are read over HTTP (`GET \
   /resources/{id}/annotations`).\",\"type\":\"object\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"lastSequence\":{\"description\":\"The \
   sequence number of the resource's last event. A graph read that follows a \
   write waits for the graph projection to reach \
   it.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resource\",\"lastSequence\"],\"additionalProperties\":false}},\"required\":[\"response\"]},\"BrowseResourceViewedEvent\":{\"description\":\"REPORT \
   that a resource has loaded in a viewer \226\128\148 emitted on arrival by \
   ANY means: a followed cue, an in-app link, the back button, a typed URL. \
   Deliberately distinct from the imperative browse:resource-open: drive and \
   report never share a channel, or the driver hears its own commands and one \
   viewer's arrival steers another's \
   page.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourcesRequest\":{\"description\":\"Request \
   to browse resources with optional filtering and \
   pagination\",\"type\":\"object\",\"properties\":{\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"madeForConversation\":{\"description\":\"True \
   for the resources that were made for a conversation alone, its messages and \
   the texts models were given, and false for all the others. Absent for every \
   resource.\",\"type\":\"boolean\"},\"offset\":{\"description\":\"How many of \
   the resources the filters admit are passed over before the page \
   begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   most resources a page \
   has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":9007199254740991}}},\"BrowseResourcesResult\":{\"description\":\"Result \
   of browsing \
   resources\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/ListResourcesResponse\"}},\"required\":[\"response\"]},\"BrowseRouterPushEvent\":{\"description\":\"Emitted \
   when the browse panel requests a router \
   navigation\",\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\"},\"reason\":{\"type\":\"string\"}},\"required\":[\"path\"]},\"BrowseTagSchemasRequest\":{\"description\":\"Request \
   to browse registered tag \
   schemas\",\"type\":\"object\",\"properties\":{}},\"BrowseTagSchemasResult\":{\"description\":\"Result \
   of browsing tag \
   schemas\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetTagSchemasResponse\"}},\"required\":[\"response\"]},\"BusEmitAccepted\":{\"description\":\"Result \
   of publishing one event. `subscribers` is the number of observers attached \
   to the target subject at dispatch \226\128\148 the GLOBAL subject for an \
   unscoped emit, the scoped one when `scope` is set. Zero means the signal \
   reached nobody: /bus/subscribe enforces no channel allowlist and the emit \
   handler publishes unconditionally, so a client can emit a channel no \
   participant subscribes to and otherwise receive a clean 202 with no way to \
   tell. Deliberately NOT named `delivered`: this is the count at dispatch, \
   and a subscriber may still drop the frame downstream, so the field is named \
   after what the server can actually \
   observe.\",\"type\":\"object\",\"properties\":{\"subscribers\":{\"description\":\"Observers \
   on the target subject when the event was dispatched. ABSENT means the \
   gateway could not count: under a broker signal plane (the KnowledgeBase \
   document's `spec.messaging.signal.type: nats`) the event is published to a \
   fabric whose observers the gateway cannot see. The one zero a broker plane \
   states is a registry operation's request with a `correlationId` that \
   reached nobody, which the broker itself reports (no responders). Never \
   defaulted: a zero here is the claim that nobody was listening, and a \
   gateway that did not observe that never makes \
   it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}}},\"BusEmitRequest\":{\"description\":\"One \
   event for the bus. `channel` names a channel of the bus registry \
   (definitions/tables/bus/registry.ml) and `payload` must match the schema \
   the registry's `validate` names for it. `scope` publishes a resource-bound \
   broadcast to that resource's subscribers only; everything else is unscoped. \
   `clientId` and `correlationId` are routing facts beside the payload, never \
   inside \
   it.\",\"type\":\"object\",\"properties\":{\"channel\":{\"description\":\"A \
   channel of the bus \
   registry.\",\"type\":\"string\",\"minLength\":1},\"payload\":{\"description\":\"The \
   channel's payload, validated against the schema its registry entry names. \
   `_userId` and `_roles` are the gateway's to write: whatever a caller puts \
   there is \
   replaced.\",\"type\":\"object\",\"additionalProperties\":true},\"scope\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource scope of a resource-bound broadcast. Publishers of those \
   broadcasts only; a command or request never carries \
   one.\"},\"clientId\":{\"description\":\"The address this request's reply is \
   delivered to: the emit claims `correlationId` for this clientId and the \
   verified principal. Required when `channel` is a registry operation's \
   request and a correlationId is present; ignored otherwise. An empty string \
   counts as \
   absent.\",\"type\":\"string\"},\"correlationId\":{\"description\":\"Pairs a \
   reply with its request. On a registry operation's request it claims the id: \
   a second claim of a live id is refused with 409. Replies carry it back on \
   the frame, never in the \
   payload.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"channel\",\"payload\"]},\"BusEventMessage\":{\"description\":\"A \
   bus frame on the stream: `event: bus-event`, an `id:` line, and one `data:` \
   line holding the JSON-serialised BusFrame. This schema describes the \
   message with `data` already \
   parsed.\",\"type\":\"object\",\"properties\":{\"event\":{\"type\":\"string\",\"enum\":[\"bus-event\"]},\"id\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/PersistedEventId\"},{\"$ref\":\"#/components/schemas/ReplyEventId\"},{\"$ref\":\"#/components/schemas/EphemeralEventId\"}]},\"data\":{\"$ref\":\"#/components/schemas/BusFrame\"}},\"required\":[\"event\",\"id\",\"data\"],\"additionalProperties\":false},\"BusFrame\":{\"description\":\"One \
   frame of the bus stream, as the `data` line of a `bus-event` message \
   carries it (JSON-serialised on one line). `payload` is the channel's \
   payload as its registry entry declares it. A frame on a scoped subscription \
   carries the scope it was published on; a correlated reply carries the \
   `correlationId` of the request it \
   answers.\",\"type\":\"object\",\"properties\":{\"channel\":{\"description\":\"A \
   channel of the bus registry \
   (definitions/tables/bus/registry.ml).\",\"type\":\"string\",\"minLength\":1},\"correlationId\":{\"description\":\"The \
   request this frame answers. Present on correlated replies; absent \
   otherwise.\",\"type\":\"string\",\"minLength\":1},\"payload\":{\"description\":\"The \
   channel's payload. A replayed persisted event is the stored event itself, \
   whose `metadata.sequenceNumber` the message id \
   carries.\",\"type\":\"object\",\"additionalProperties\":true},\"scope\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource scope the frame was published on. Present exactly when it arrived \
   through a `scoped` entry of the \
   subscription.\"}},\"required\":[\"channel\",\"payload\"],\"additionalProperties\":false},\"BusPingMessage\":{\"description\":\"The \
   heartbeat: `event: ping` with an empty `data:` line. The first is written \
   once the stream has caught up (after any replay), then one every \
   `x-xynolog-limits.heartbeatSeconds`. It carries no id, so it never disturbs \
   a client's last-seen \
   ids.\",\"type\":\"object\",\"properties\":{\"event\":{\"type\":\"string\",\"enum\":[\"ping\"]},\"data\":{\"type\":\"string\",\"maxLength\":0}},\"required\":[\"event\",\"data\"],\"additionalProperties\":false},\"BusResumeGap\":{\"description\":\"The \
   payload of `bus:resume-gap`: a scope's `lastEventId` could not be honoured, \
   so the client cannot trust that it has every persisted event of that scope \
   and must refetch what it caches for it. Written by the gateway, never by a \
   participant.\",\"type\":\"object\",\"properties\":{\"scope\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   scope of the subscription entry whose watermark \
   failed.\"},\"lastSeenId\":{\"description\":\"The watermark the entry \
   carried.\",\"type\":\"string\"},\"reason\":{\"description\":\"`unparseable-last-event-id`: \
   the watermark is not a PersistedEventId. `scope-mismatch`: it names another \
   scope. `retention-exceeded`: the record no longer holds the events after it \
   (what it still holds is replayed first). `query-error`: the record could \
   not be \
   read.\",\"type\":\"string\",\"enum\":[\"unparseable-last-event-id\",\"scope-mismatch\",\"retention-exceeded\",\"query-error\"]}},\"required\":[\"scope\",\"lastSeenId\",\"reason\"],\"additionalProperties\":false},\"BusStreamMessage\":{\"description\":\"Every \
   message the bus stream carries. A client ignores an `event` it does not \
   know; the gateway writes no \
   other.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/BusEventMessage\"},{\"$ref\":\"#/components/schemas/BusPingMessage\"}]},\"BusSubscribeRequest\":{\"description\":\"Subscription \
   matrix for the bus stream. `global` channels are delivered unscoped; each \
   `scoped` entry subscribes the connection to one resource scope's channels, \
   optionally resuming from that scope's last-seen persisted event id. At \
   least one global channel or one scoped entry is required, and no scope may \
   appear in two \
   entries.\",\"type\":\"object\",\"properties\":{\"global\":{\"description\":\"Unscoped \
   channels to subscribe \
   to.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1}},\"pendingReplies\":{\"description\":\"Correlation \
   ids of requests this client still awaits a reply to. The gateway writes \
   every reply it still retains for them (for \
   `x-xynolog-limits.replyRetentionSeconds` after it was published) as an \
   ordinary frame with its ReplyEventId, so a reply that also arrived live \
   dedups client-side. A client can have no more pending than it may have \
   unanswered requests, so this bound is also the number of unanswered \
   requests `POST /bus/emit` allows a \
   client.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"maxItems\":256},\"scoped\":{\"description\":\"Per-resource-scope \
   subscriptions, at most 512 on one connection. Scopes must be unique across \
   entries.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"scope\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   scope (a resourceId).\"},\"channels\":{\"description\":\"Channels to \
   subscribe within this \
   scope.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"minItems\":1},\"lastEventId\":{\"description\":\"This \
   scope's last-seen PersistedEventId. The gateway replays this scope's \
   persisted events after it \226\128\148 those on the entry's channels \
   \226\128\148 before the live tail, and writes a scoped `bus:resume-gap` \
   (BusResumeGap) when it cannot cover the \
   gap.\",\"type\":\"string\"}},\"required\":[\"scope\",\"channels\"],\"additionalProperties\":false},\"maxItems\":512},\"clientId\":{\"description\":\"Routing \
   address for correlated replies: a UUID minted once per bus-client lifetime \
   \226\128\148 per actor, not per connection, so it survives a reconnect and \
   two overlapping connections share it. A correlated reply is delivered to a \
   connection only when its request was emitted under the same clientId by the \
   same principal. Not authentication \226\128\148 the bearer token stays that \
   \226\128\148 and never echoed into any payload or broadcast \
   frame.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"clientId\"],\"additionalProperties\":false},\"CallId\":{\"description\":\"The \
   id of a tool call, which is its own within its run. 1 to 128 of the letters \
   `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. Whoever \
   records the call chooses it. A model's own id for a call may be one, where \
   it is of this \
   form.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"CancelledJobConclusion\":{\"description\":\"The \
   dispatcher's word that it moved a job to `cancelled`: a pending one on a \
   `job:cancel-requested` or a `job:cancel`, or a running one its worker \
   stopped and confirmed with \
   `job:cancel`.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"outcome\":{\"type\":\"string\",\"enum\":[\"cancelled\"]},\"requester\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/components/schemas/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"},\"cancelledBy\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   cancelled record's `cancelledBy`: the DID of the principal who asked for \
   the cancellation. Absent when the record has \
   none.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"outcome\",\"requester\"]},\"CloneResourceWithTokenResponse\":{\"type\":\"object\",\"properties\":{\"token\":{\"description\":\"Generated \
   clone token\",\"type\":\"string\"},\"expiresAt\":{\"description\":\"ISO \
   8601 timestamp when token \
   expires\",\"type\":\"string\"},\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"}},\"required\":[\"token\",\"expiresAt\",\"resource\"]},\"CommandError\":{\"description\":\"Error \
   response for failed bus commands. Replaces native Error objects on the \
   EventBus so payloads are serializable and \
   OpenAPI-typed.\",\"type\":\"object\",\"properties\":{\"code\":{\"description\":\"Machine-readable \
   failure class, for consumers that must BRANCH on why a command failed \
   rather than log it. Optional and deliberately sparse: absent means 'no \
   class declared', and every existing failure stays that way. An enum rather \
   than a free string so the vocabulary has an owner \226\128\148 an \
   unconstrained code is a mirror with no gate, and adding one should be a \
   deliberate spec change. `message` remains the human-readable text and is \
   unaffected. Members: `peer-unavailable` \226\128\148 the channel this \
   command was sent on has no subscriber, i.e. the service that answers it has \
   not connected yet. Transient by nature (a peer still starting), which is \
   what distinguishes it from a refusal: retrying is the correct response. \
   `not-found` \226\128\148 what this command named is not here: a resource, \
   or an annotation on one, that this knowledge base as the Archivist holds it \
   does not have, or a job the queue has no record of. A verdict, not a \
   symptom, so unlike `peer-unavailable` retrying is pointless. Of \
   `browse:resource-requested` it is never the answer of a view that is \
   missing or behind, so a consumer may act destructively on that one (the SDK \
   deletes a restored tab). Absence is not denial: a future 'exists, but not \
   for you' must travel as its own code, never as this one. `unauthorized` \
   \226\128\148 that code: the caller is authenticated but not permitted to do \
   what it asked. A verdict about the CALLER, not the resource, so retrying \
   under the same credential cannot succeed and a consumer must never spin on \
   it; emitted by `job:claim` for a caller whose token carries no worker role. \
   `none-pending` \226\128\148 a declined claim, not an error: the queue holds \
   no pending job of the requested types. Nothing went wrong; the one code a \
   consumer PARKS on, meaning 'nothing to do until a wake-up'. Emitted by \
   `job:claim` only. A `job:claim` refusal carrying neither `unauthorized` nor \
   `none-pending` is unclassified \226\128\148 a malformed record or a missing \
   injection \226\128\148 and a consumer treats it as 'log it, assume \
   nothing'.\",\"type\":\"string\",\"enum\":[\"peer-unavailable\",\"not-found\",\"unauthorized\",\"none-pending\"]},\"message\":{\"description\":\"Human-readable \
   error \
   message\",\"type\":\"string\"},\"details\":{\"description\":\"Optional \
   additional context (stack trace, field name, \
   etc.)\",\"type\":\"string\"}},\"required\":[\"message\"]},\"CommentingJobParams\":{\"description\":\"What \
   a commenting job takes: passages of the resource are marked, each with a \
   comment on \
   it.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"commenting\"]},\"instructions\":{\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\",\"type\":\"string\"},\"tone\":{\"description\":\"The voice the \
   comments are written \
   in.\",\"type\":\"string\",\"enum\":[\"scholarly\",\"explanatory\",\"conversational\",\"technical\"]},\"density\":{\"description\":\"How \
   many annotations to aim for per 2000 words of the \
   resource.\",\"type\":\"number\"},\"language\":{\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"ContentFormat\":{\"description\":\"Content \
   format as a MIME type, optionally with parameters. The base type \
   (everything before the first ';') MUST be a SupportedMediaType; parameters \
   such as charset are preserved as metadata. It holds no ASCII control code \
   but a tab: a file is answered with it as its Content-Type, which carries \
   none. Semantic validation happens in code at the create/yield boundary \
   \226\128\148 there is deliberately no pattern here, the vocabulary lives in \
   SupportedMediaType. Examples: text/plain, text/plain; charset=iso-8859-1, \
   text/markdown; charset=windows-1252, image/png, \
   application/pdf\",\"type\":\"string\",\"examples\":[\"text/plain; \
   charset=utf-8\"]},\"ContextualSummaryResponse\":{\"type\":\"object\",\"properties\":{\"summary\":{\"type\":\"string\"},\"relevantFields\":{\"description\":\"What \
   the summary is of: the resource the annotation is on, and the annotation's \
   entity \
   types.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"resourceName\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"resourceId\",\"resourceName\",\"entityTypes\"],\"additionalProperties\":false},\"context\":{\"type\":\"object\",\"properties\":{\"before\":{\"type\":\"string\"},\"selected\":{\"type\":\"string\"},\"after\":{\"type\":\"string\"}},\"required\":[\"selected\"]}},\"required\":[\"summary\",\"relevantFields\",\"context\"]},\"Conversation\":{\"description\":\"A \
   conversation, as its log adds it up: its turns, and the runs of a model \
   over it with how each stands. The words of its messages are their \
   resources', and what a run called is in \
   ConversationRunDetail.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"title\":{\"description\":\"What \
   to call the conversation: the name it was given, or else the name of its \
   first turn's \
   message.\",\"type\":\"string\"},\"name\":{\"description\":\"The name it was \
   given last. Absent when it was given \
   none.\",\"type\":\"string\",\"minLength\":1},\"turns\":{\"description\":\"Its \
   turns, in the order they were recorded. Each says which it comes after, so \
   two that come after one turn are two \
   branches.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ConversationTurn\"},\"minItems\":1},\"runs\":{\"description\":\"Its \
   runs, in the order they were \
   started.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ConversationRun\"}}},\"required\":[\"conversationId\",\"title\",\"turns\",\"runs\"],\"additionalProperties\":false},\"ConversationCallToolsCommand\":{\"description\":\"Bus \
   command to record the tool calls a model made at once. It is sent before \
   any of them is run, and a call whose recording is refused is not \
   made.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"said\":{\"description\":\"What \
   the model said beside its calls, in its own words. Absent when it said \
   nothing.\",\"type\":\"string\",\"minLength\":1},\"calls\":{\"description\":\"Each \
   call, in the order the model made \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ToolCall\"},\"minItems\":1},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"calls\"]},\"ConversationEndRunCommand\":{\"description\":\"Bus \
   command to record that a run ended without an answer. An application that \
   starts again sends one for each run it left \
   open.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"outcome\":{\"$ref\":\"#/components/schemas/RunEnd\"},\"reason\":{\"description\":\"Why, \
   in words: a failure's message, or what cut the run off. Absent when there \
   is nothing to \
   say.\",\"type\":\"string\",\"minLength\":1},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"outcome\"]},\"ConversationId\":{\"description\":\"A \
   conversation's id: a name, never a path. 1 to 128 of the letters \
   `a`\226\128\147`z`, the digits, `_` and `-`. It names the folder the \
   conversation is kept in, and has no capital, since a file system may ignore \
   case: two ids that differed in nothing else would name one folder. Nor is \
   it `aux`, `con`, `nul`, `prn`, `com1` to `com9` or `lpt0` to `lpt9`: a \
   knowledge base with a folder of such a name cannot be checked out on \
   Windows. A longer id may begin with one. Whoever begins a conversation \
   chooses its id, and another conversation of the knowledge base has \
   another.\",\"type\":\"string\",\"pattern\":\"^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})$\"},\"ConversationNamedPayload\":{\"description\":\"Payload \
   for mark:conversation-named domain event: a conversation was given a name, \
   in place of any it \
   had.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"name\":{\"description\":\"What \
   the conversation is \
   called.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"conversationId\",\"name\"]},\"ConversationReference\":{\"description\":\"A \
   conversation that refers to a resource: the resource is the message of one \
   of its turns, or a text a model was given in it. It is one entry, however \
   many of its turns and runs refer to the \
   resource.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"conversation\"]},\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"title\":{\"description\":\"What \
   to call the conversation, as Conversation's `title` is. Absent where the \
   Archivist did not \
   say.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"kind\",\"conversationId\"]},\"ConversationReturnToolCommand\":{\"description\":\"Bus \
   command to record what became of one tool call, and what the model is told \
   of \
   it.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"callId\":{\"$ref\":\"#/components/schemas/CallId\"},\"outcome\":{\"$ref\":\"#/components/schemas/ToolCallOutcome\"},\"told\":{\"description\":\"What \
   the model was told of it, word for word: the tool's result, its failure, or \
   that the person \
   declined.\",\"type\":\"string\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"callId\",\"outcome\",\"told\"]},\"ConversationRun\":{\"description\":\"A \
   run of a model over a conversation, as the conversation's log recorded it: \
   what it was given, and how it stands. Its calls are in \
   ConversationRunDetail.\",\"type\":\"object\",\"properties\":{\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"answersTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn the run answers.\"},\"given\":{\"description\":\"Each text the model \
   was given beside the conversation, its instructions and its tool \
   definitions, in the order it was given them. Empty when it was given \
   none.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceAtChecksum\"}},\"shownFromTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   oldest turn whose message the model was shown: a turn on the way back from \
   the one it answers, or that \
   one.\"},\"callsShownFromTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   oldest turn from which on the model was also shown the tool calls and \
   results of the runs that made the messages it was shown. Absent when it was \
   shown \
   none.\"},\"by\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   started the run: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they ran, by their own \
   account: the model and its settings, and the application. Absent when they \
   said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"started\":{\"description\":\"When \
   the run's start was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"},\"state\":{\"$ref\":\"#/components/schemas/ConversationRunState\"},\"ended\":{\"description\":\"When \
   what ended the run was recorded: its turn, or its end. Absent while it is \
   open.\",\"type\":\"string\",\"format\":\"date-time\"},\"reason\":{\"description\":\"Why, \
   in words: a failure's message, or what cut the run off. Absent when there \
   is nothing to \
   say.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"runId\",\"answersTurnId\",\"given\",\"shownFromTurnId\",\"by\",\"started\",\"state\"],\"additionalProperties\":false},\"ConversationRunDetail\":{\"description\":\"A \
   run of a model over a conversation, with each tool it \
   called.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"run\":{\"$ref\":\"#/components/schemas/ConversationRun\"},\"steps\":{\"description\":\"Each \
   time the model called tools, in \
   order.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ToolCallsMade\"}}},\"required\":[\"conversationId\",\"run\",\"steps\"],\"additionalProperties\":false},\"ConversationRunState\":{\"description\":\"How \
   a run stands: `answered`, once a turn has its answer; `failed` or \
   `stopped`, as it was ended; and `open` until then. An open run is under \
   way, or was cut off, and nothing in the record tells the two \
   apart.\",\"type\":\"string\",\"enum\":[\"open\",\"answered\",\"failed\",\"stopped\"]},\"ConversationStartRunCommand\":{\"description\":\"Bus \
   command to record that a model is being given a conversation to answer. It \
   is sent before the model is \
   asked.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"answersTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn the run answers.\"},\"givenResourceIds\":{\"description\":\"Each text \
   the model is given beside the conversation, by the resource that holds it, \
   in the order it is given them: one that `POST /given-texts` made. Empty \
   when it is given \
   none.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"uniqueItems\":true},\"shownFromTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   oldest turn whose message the model was shown: a turn on the way back from \
   the one it answers, or that \
   one.\"},\"callsShownFromTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   oldest turn from which on the model was also shown the tool calls and \
   results of the runs that made the messages it was shown. Absent when it was \
   shown \
   none.\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"answersTurnId\",\"givenResourceIds\",\"shownFromTurnId\"]},\"ConversationSummary\":{\"description\":\"A \
   conversation, as a list of them shows \
   it.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"title\":{\"description\":\"What \
   to call the conversation: the name it was given, or else the name of its \
   first turn's \
   message.\",\"type\":\"string\"},\"began\":{\"description\":\"When its first \
   turn was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"},\"lastAddedTo\":{\"description\":\"When \
   its latest turn was recorded. Neither a run nor a new name moves \
   it.\",\"type\":\"string\",\"format\":\"date-time\"},\"writers\":{\"description\":\"Who \
   has written in it: whoever added a turn, each once, in the order of their \
   first.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Agent\"},\"minItems\":1}},\"required\":[\"conversationId\",\"title\",\"began\",\"lastAddedTo\",\"writers\"],\"additionalProperties\":false},\"ConversationTurn\":{\"description\":\"A \
   turn of a conversation, as its log recorded \
   it.\",\"type\":\"object\",\"properties\":{\"turnId\":{\"$ref\":\"#/components/schemas/TurnId\"},\"priorTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"message\":{\"$ref\":\"#/components/schemas/ResourceAtChecksum\",\"description\":\"The \
   resource that is the turn's message, and the content it then \
   had.\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"},\"by\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   added the turn: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they added it with, by \
   their own account. Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"added\":{\"description\":\"When \
   the turn was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"turnId\",\"message\",\"by\",\"added\"],\"additionalProperties\":false},\"CreateAnnotationRequest\":{\"type\":\"object\",\"properties\":{\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"target\":{\"$ref\":\"#/components/schemas/AnnotationTarget\"},\"body\":{\"$ref\":\"#/components/schemas/AnnotationBodies\",\"description\":\"Optional \
   body. Omit for annotations whose motivation alone is meaningful \
   (highlighting) or whose user-supplied content is empty. Shape matches \
   Annotation.body.\"}},\"required\":[\"target\",\"motivation\"]},\"CreateResourceResponse\":{\"description\":\"The \
   id of the resource an upload created. The Archivist answers it (200) once \
   it has stored the bytes and recorded the resource, and the gateway forwards \
   it (202), so the id is the one the record minted and its creation event is \
   persisted. What remains asynchronous is downstream projection: graph, views \
   and vectors settle \
   afterwards.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the newly created resource, as the record minted \
   it.\"}},\"required\":[\"resourceId\"]},\"CursorsPath\":{\"description\":\"The \
   file a follower of the record keeps its cursors in: for each log of the \
   record it follows, the sequence number of the last event of it taken \
   (contract/TRANSPORT-CONTRACT.md \194\167 What repairs a passing frame). A \
   file of the service's own disk, never of the knowledge base: a service that \
   finds none starts each log as it starts one with no cursor, so losing it \
   costs time and never \
   correctness.\",\"type\":\"string\",\"minLength\":1},\"DerivedTextMediaType\":{\"description\":\"A \
   media type whose text is derived: not its bytes decoded, but read from them \
   and added to the resource as an anchored text. Each type whose `textSource` \
   in definitions/tables/media_types/registry.ml is `derived`, and no \
   other.\",\"type\":\"string\",\"enum\":[\"application/pdf\"]},\"DirEntry\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"dir\"]},\"name\":{\"description\":\"Entry \
   name (basename)\",\"type\":\"string\"},\"path\":{\"description\":\"Path \
   relative to project \
   root\",\"type\":\"string\"},\"mtime\":{\"description\":\"Last modified time \
   (ISO \
   8601)\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"type\",\"name\",\"path\",\"mtime\"],\"additionalProperties\":false},\"DirectoryEntry\":{\"description\":\"One \
   entry in a directory listing: a file, which may carry the resource it was \
   ingested as, or a subdirectory. Tell them apart by `type`, which is \
   required on both and \
   single-valued.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/FileEntry\"},{\"$ref\":\"#/components/schemas/DirEntry\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"file\":\"#/components/schemas/FileEntry\",\"dir\":\"#/components/schemas/DirEntry\"}}},\"Engine\":{\"description\":\"An \
   engine: an inference provider and a model, which software does a job or an \
   actor's step with. An engine is not a principal: the principal that used \
   one names it on each write it produced with it (`instrument`). A person who \
   does a job uses \
   none.\",\"type\":\"object\",\"properties\":{\"provider\":{\"$ref\":\"#/components/schemas/InferenceProvider\"},\"model\":{\"description\":\"The \
   model identifier, as the provider names \
   it.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"provider\",\"model\"],\"additionalProperties\":false},\"EngineEntry\":{\"description\":\"One \
   of the knowledge base's engines: a provider and a model its Inference \
   document names, and the jobs the document has it used for. An engine is not \
   a principal: whichever worker claims a job does it, under its own account, \
   and names on each write the engine it used, if any. Carries no inference \
   limits: the services that hold the inference credentials report those \
   (InferenceLimitsResult).\",\"type\":\"object\",\"properties\":{\"engine\":{\"$ref\":\"#/components/schemas/Engine\"},\"jobs\":{\"description\":\"The \
   jobs the knowledge base's Inference document has this engine used for, as a \
   claim names them. Absent for an engine only Librarian actors \
   ask.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/JobFilter\"}}},\"required\":[\"engine\"],\"additionalProperties\":false},\"EngineLimits\":{\"description\":\"The \
   discovered limits of one \
   engine.\",\"type\":\"object\",\"properties\":{\"engine\":{\"$ref\":\"#/components/schemas/Engine\"},\"limits\":{\"$ref\":\"#/components/schemas/InferenceLimits\"}},\"required\":[\"engine\",\"limits\"],\"additionalProperties\":false},\"EnrichedResourceEvent\":{\"description\":\"Wire \
   format for persisted events delivered over the bus SSE stream (GET \
   /bus/subscribe). Extends StoredEventResponse with optional enrichment \
   fields the EventStore populates from the materialized view at publish time \
   (persistence \226\134\146 view \226\134\146 enrich \226\134\146 \
   notification). Subscribers read the enrichment fields directly to update \
   local caches without an additional \
   fetch.\",\"type\":\"object\",\"allOf\":[{\"$ref\":\"#/components/schemas/StoredEventResponse\"},{\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\",\"description\":\"Populated \
   for events that mutate an annotation (mark:added, mark:body-updated, \
   mark:removed). Carries the post-materialization annotation as it exists in \
   the view, so subscribers can update local caches in-place without \
   refetching. Absent for events that don't touch \
   annotations.\"}}}]},\"EntityTagChangedPayload\":{\"description\":\"Payload \
   for mark:entity-tag-added and mark:entity-tag-removed domain \
   events\",\"type\":\"object\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"EntityTypeAddedPayload\":{\"description\":\"Payload \
   for frame:entity-type-added domain event, in the vocabulary's stream: no \
   resourceId, and its fan-out is global to the \
   KB.\",\"type\":\"object\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"EntityTypesProjection\":{\"description\":\"The \
   knowledge base's entity-type vocabulary: the file \
   `projections/entitytypes.json` under the state directory, the sum of the \
   `frame:entity-type-added` events. Written as JSON indented by two \
   spaces.\",\"type\":\"object\",\"properties\":{\"entityTypes\":{\"description\":\"Every \
   entity type added, each once, \
   sorted.\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"uniqueItems\":true}},\"required\":[\"entityTypes\"],\"additionalProperties\":false},\"EphemeralEventId\":{\"description\":\"`e-<publishId>` \
   \226\128\148 the id of any other frame, given once when the frame is \
   published: the same on every connection that carries it, through every \
   replica, so a copy arriving on two connections (a reconnect overlap) \
   dedups. Never a resumption \
   watermark.\",\"type\":\"string\",\"pattern\":\"^e-[^:]+$\"},\"ErrorResponse\":{\"description\":\"The \
   body of every error the gateway answers, whatever the status and whatever \
   the route \226\128\148 including a path it does not \
   serve.\",\"type\":\"object\",\"properties\":{\"error\":{\"description\":\"What \
   went wrong, in a \
   sentence.\",\"type\":\"string\"},\"code\":{\"description\":\"A \
   machine-readable class, when the route defines \
   one.\",\"type\":\"string\"},\"hint\":{\"description\":\"What the caller can \
   do about it, when there is something to \
   say.\",\"type\":\"string\"},\"details\":{}},\"required\":[\"error\"]},\"EventMetadata\":{\"description\":\"Metadata \
   added at persistence time. Part of every StoredEvent. Integrity is provided \
   by git at the commit level (when gitSync is enabled), not by in-event \
   metadata \
   fields.\",\"type\":\"object\",\"properties\":{\"sequenceNumber\":{\"description\":\"Monotonic \
   position in the event log (ordering \
   authority)\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"sequenceNumber\"]},\"ExtractedText\":{\"description\":\"A \
   successful extraction: the anchored text plus its provenance. The \
   'extracted' member of \
   ExtractionOutcome.\",\"allOf\":[{\"$ref\":\"#/components/schemas/AnchoredText\"},{\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `method`.\",\"type\":\"string\",\"enum\":[\"extracted\"]},\"method\":{\"$ref\":\"#/components/schemas/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/components/schemas/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/components/schemas/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"description\":\"1-indexed pages this extraction \
   could not read \226\128\148 present only for partially covered documents \
   (class \
   C).\",\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}},\"required\":[\"kind\",\"method\"]}]},\"ExtractionDeclined\":{\"description\":\"A \
   named decline: extraction ran and yielded nothing, by class. A first-class, \
   cacheable outcome \226\128\148 'we ran and there was nothing' costs a full \
   recognition pass to \
   discover.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `declined`.\",\"type\":\"string\",\"enum\":[\"declined\"]},\"declined\":{\"$ref\":\"#/components/schemas/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"kind\",\"declined\"]},\"ExtractionDeclinedReason\":{\"description\":\"Why \
   extraction yielded nothing, by \
   class.\",\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"]},\"ExtractionMethod\":{\"description\":\"How \
   a text was read: a PDF's text layer (`pdf-text-layer`), a grid written as \
   rows (`table`), a filled form's values (`form`), pixels by OCR (`ocr`), or \
   by somebody who wrote it out or corrected it, a person or a model \
   (`transcribed`).\",\"type\":\"string\",\"enum\":[\"pdf-text-layer\",\"table\",\"form\",\"ocr\",\"transcribed\"]},\"ExtractionOutcome\":{\"description\":\"The \
   full outcome of text extraction for one representation. Discriminated on \
   `kind`: 'extracted' \226\128\148 the anchored text with its provenance; \
   'declined' \226\128\148 a named decline. ocrConfidence is extraction \
   quality for operators, deliberately not anchor \
   confidence.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ExtractedText\"},{\"$ref\":\"#/components/schemas/ExtractionDeclined\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/components/schemas/ExtractedText\",\"declined\":\"#/components/schemas/ExtractionDeclined\"}}},\"FailedJobConclusion\":{\"description\":\"The \
   dispatcher's word that the dead-worker sweep concluded a running job whose \
   worker had gone silent, as a `job:fail` would have: it is retried when its \
   budget allows, and failed \
   otherwise.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"outcome\":{\"type\":\"string\",\"enum\":[\"failed\"]},\"requester\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"attempt\":{\"description\":\"Which attempt the sweep concluded, \
   1-based: the job's `retryCount` before it, and \
   one.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"error\":{\"description\":\"The \
   sweep's error, the `presumed-dead` of \
   definitions/tables/dispatcher/messages.ml.\",\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/components/schemas/FailureClass\"},\"willRetry\":{\"description\":\"Whether \
   the job was put back to `pending` to be tried again, by the predicate a \
   `job:fail` is judged \
   by.\",\"type\":\"boolean\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"outcome\",\"requester\",\"attempt\",\"error\",\"failureClass\",\"willRetry\"]},\"FailureClass\":{\"description\":\"The \
   class of a job's failure, stated by the worker, where the failure is still \
   typed: at the gateway it is already text, and classing a failure by its \
   text is what this exists to avoid. A job no worker concluded, because its \
   worker stopped reporting, is classed by the dispatcher, as 'transient'. \
   Each value is a claim. 'transient': nothing about the request was judged \
   (the worker's own bound ran out, the provider said not now), so another \
   attempt may succeed. 'deterministic': the same request cannot succeed on a \
   second attempt. 'withheld': the model's provider had the request and \
   withheld its answer, by a refusal or a content filter, and the same request \
   is withheld again; nothing broke. A 'deterministic' or a 'withheld' failure \
   is not retried, whatever retry budget is left. ABSENT means the failure was \
   not classified, which is not the claim 'transient' makes; it is retried as \
   a transient one is. Only a failure known to be deterministic or withheld is \
   called so: calling a transient failure either one halves reliability, where \
   the reverse costs one wasted \
   attempt.\",\"type\":\"string\",\"enum\":[\"transient\",\"deterministic\",\"withheld\"]},\"FileEntry\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"file\"]},\"name\":{\"description\":\"Entry \
   name (basename)\",\"type\":\"string\"},\"path\":{\"description\":\"Path \
   relative to project \
   root\",\"type\":\"string\"},\"size\":{\"description\":\"File size in \
   bytes\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"mtime\":{\"description\":\"Last \
   modified time (ISO \
   8601)\",\"type\":\"string\",\"format\":\"date-time\"},\"tracked\":{\"description\":\"True \
   if this file is a tracked resource in the Knowledge \
   Base\",\"type\":\"boolean\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   ID (only when tracked is true)\"},\"entityTypes\":{\"description\":\"Entity \
   types assigned to this resource (only when tracked is \
   true)\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"annotationCount\":{\"description\":\"Number \
   of annotations on this resource (only when tracked is \
   true)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"creator\":{\"description\":\"DID \
   of the resource's creator \226\128\148 the first of its derived \
   `wasAttributedTo`, the requester as the knowledge base recorded it (only \
   when tracked is \
   true)\",\"type\":\"string\"}},\"required\":[\"type\",\"name\",\"path\",\"size\",\"mtime\",\"tracked\"],\"additionalProperties\":false},\"FragmentSelector\":{\"description\":\"W3C \
   Web Annotation FragmentSelector: a part of a PDF, named by an RFC 3778 \
   fragment, or of audio or video, named by a Media Fragments one. The \
   resource's media type says which of the two its value is read as, whether \
   or not `conformsTo` \
   does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
   fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of a PDF, \
   't=12.5,17' of audio or \
   video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
   identifying the fragment syntax \
   specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"FrameAddEntityTypeCommand\":{\"description\":\"Bus \
   command to add a new entity type to the KB's vocabulary. Carried on the \
   `frame:add-entity-type` channel \226\128\148 Frame is the schema-layer flow \
   that owns vocabulary \
   writes.\",\"type\":\"object\",\"properties\":{\"tag\":{\"type\":\"string\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"tag\"]},\"FrameAddOk\":{\"description\":\"Success \
   reply to a command that adds to the KB's vocabulary, matched to the \
   originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/FrameAddOkResponse\"}},\"required\":[\"response\"]},\"FrameAddOkResponse\":{\"description\":\"What \
   the command did to the KB's \
   vocabulary.\",\"type\":\"object\",\"properties\":{\"changed\":{\"description\":\"Whether \
   the vocabulary changed. False when it had the entity type, or an equal tag \
   schema under the same id: nothing was recorded, and no event \
   follows.\",\"type\":\"boolean\"}},\"required\":[\"changed\"]},\"FrameAddTagSchemaCommand\":{\"description\":\"Bus \
   command to register a tag schema with the KB's runtime registry. Carried on \
   the `frame:add-tag-schema` channel \226\128\148 Frame is the schema-layer \
   flow that owns vocabulary writes. Most-recent registration of a given \
   `schema.id` wins; the projection reflects the latest content. Identical \
   re-registrations are silent; differing content overwrites and logs a \
   warning.\",\"type\":\"object\",\"properties\":{\"schema\":{\"$ref\":\"#/components/schemas/TagSchema\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"schema\"]},\"GatherAnnotationComplete\":{\"description\":\"Completion \
   payload emitted on the gather:annotation-complete bus channel when \
   annotation context gathering \
   finishes.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation whose context was \
   gathered\"},\"response\":{\"$ref\":\"#/components/schemas/GatheredContext\",\"description\":\"The \
   gathered annotation context (unified GatheredContext, \
   focus.kind:'annotation')\"}},\"required\":[\"annotationId\",\"response\"]},\"GatherAnnotationOptions\":{\"description\":\"Optional \
   configuration for an annotation-focus gather, which windows text around a \
   mark. Distinct from the resource-focus options (depth / maxResources / \
   includeContent / includeSummary), which traverse the resource \
   graph.\",\"type\":\"object\",\"properties\":{\"includeSourceContext\":{\"description\":\"Whether \
   to include source context in the gathered \
   result\",\"type\":\"boolean\",\"default\":true},\"includeTargetContext\":{\"description\":\"Whether \
   to include target context in the gathered \
   result\",\"type\":\"boolean\",\"default\":true},\"contextWindow\":{\"description\":\"How \
   much of the text on each side of the annotation to include, counted in \
   Unicode code \
   points\",\"type\":\"integer\",\"default\":1000,\"minimum\":100,\"maximum\":5000}}},\"GatherAnnotationRequest\":{\"description\":\"Request \
   payload sent on the gather:requested bus channel to gather context for an \
   annotation.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation to gather context \
   for\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource the annotation belongs \
   to\"},\"options\":{\"$ref\":\"#/components/schemas/GatherAnnotationOptions\"}},\"required\":[\"annotationId\",\"resourceId\"]},\"GatherFailed\":{\"description\":\"The \
   payload of `gather:failed`: a CommandError that names the annotation whose \
   context could not be \
   gathered.\",\"allOf\":[{\"$ref\":\"#/components/schemas/CommandError\"},{\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   annotation the gather was asked \
   for.\"}},\"required\":[\"annotationId\"]}]},\"GatherReferencedByRequest\":{\"description\":\"Request \
   for a page of the annotations elsewhere, and the conversations, that refer \
   to a resource. The Librarian answers from the \
   graph.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\",\"description\":\"The \
   one motivation the annotations answered have. A conversation has none, so \
   where one is stated annotations alone are answered. Where none is, every \
   annotation and every conversation that refers to the resource \
   is.\"},\"offset\":{\"description\":\"How many of what refers to the \
   resource are passed over before the page \
   begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   most entries a page \
   has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":100}},\"required\":[\"resourceId\"]},\"GatherReferencedByResult\":{\"description\":\"A \
   page of the annotations elsewhere that refer to a \
   resource\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetReferencedByResponse\"}},\"required\":[\"response\"]},\"GatherResourceComplete\":{\"description\":\"Completion \
   payload emitted on the gather:resource-complete bus channel when resource \
   context gathering \
   finishes.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource whose context was \
   gathered\"},\"response\":{\"$ref\":\"#/components/schemas/GatheredContext\",\"description\":\"The \
   gathered resource context (unified GatheredContext, \
   focus.kind:'resource')\"}},\"required\":[\"resourceId\",\"response\"]},\"GatherResourceFailed\":{\"description\":\"The \
   payload of `gather:resource-failed`: a CommandError that names the resource \
   whose context could not be \
   gathered.\",\"allOf\":[{\"$ref\":\"#/components/schemas/CommandError\"},{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the gather was asked \
   for.\"}},\"required\":[\"resourceId\"]}]},\"GatherResourceRequest\":{\"description\":\"Request \
   payload sent on the gather:resource-requested bus channel to gather context \
   for a \
   resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource to gather context \
   for\"},\"options\":{\"$ref\":\"#/components/schemas/GatherResourceRequestOptions\"}},\"required\":[\"resourceId\",\"options\"]},\"GatherResourceRequestOptions\":{\"description\":\"Gathering \
   configuration\",\"type\":\"object\",\"properties\":{\"depth\":{\"description\":\"How \
   many links out from the resource the knowledge graph reaches, nearest \
   first: 1 is what the resource links to and what cites it, and each further \
   link out adds what those link to and what cites \
   them\",\"type\":\"integer\",\"minimum\":1,\"maximum\":3},\"maxResources\":{\"description\":\"The \
   most resources the context takes, the resource it is gathered around among \
   them, and the most passages like \
   it\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200},\"includeContent\":{\"description\":\"Whether \
   to include resource content in the gathered \
   result\",\"type\":\"boolean\"},\"includeSummary\":{\"description\":\"Whether \
   to include resource summaries in the gathered \
   result\",\"type\":\"boolean\"},\"excludeEntityTypes\":{\"description\":\"Entity \
   types to exclude from the semantic recall built into this context \
   (caller-supplied; e.g. a chat consumer passes ['Question'] so prior \
   questions never ground answer generation). Optional; default \
   none.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"depth\",\"maxResources\",\"includeContent\",\"includeSummary\"]},\"GatherSummaryRequest\":{\"description\":\"Request \
   to generate an AI summary of an \
   annotation\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"annotationId\",\"resourceId\"]},\"GatheredContext\":{\"description\":\"Context \
   gathered for a gather.* call \226\128\148 consumed by yield.* (generation) \
   and the matcher. A shared base (graph, semanticContext, metadata, \
   inferredRelationshipSummary) plus a discriminated `focus` that names the \
   anchor: an annotation or a whole \
   resource.\",\"type\":\"object\",\"properties\":{\"focus\":{\"description\":\"The \
   gather anchor. Discriminated on \
   `kind`.\",\"oneOf\":[{\"description\":\"Annotation-anchored \
   focus.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\",\"description\":\"The \
   annotation this context was gathered \
   for\"},\"sourceResource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\",\"description\":\"The \
   resource containing the annotation\"},\"selected\":{\"description\":\"Text \
   context around the annotation \
   target\",\"type\":\"object\",\"properties\":{\"before\":{\"description\":\"Text \
   appearing before the selected \
   passage\",\"type\":\"string\"},\"text\":{\"description\":\"The selected \
   text passage (the annotation \
   target)\",\"type\":\"string\"},\"after\":{\"description\":\"Text appearing \
   after the selected \
   passage\",\"type\":\"string\"}},\"required\":[\"text\"]},\"userHint\":{\"description\":\"User-provided \
   hint to supplement or replace the selected text for search and \
   generation\",\"type\":\"string\"},\"targetResource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\",\"description\":\"The \
   resource the annotation links to, if it is a resolved reference. Dormant \
   capability \226\128\148 produced/exposed but not yet \
   consumed.\"},\"targetContext\":{\"description\":\"Context about the \
   annotation's link target. Dormant \226\128\148 produced/exposed but not yet \
   consumed.\",\"type\":\"object\",\"properties\":{\"content\":{\"type\":\"string\"},\"summary\":{\"type\":\"string\"}},\"required\":[\"content\"]}},\"required\":[\"kind\",\"annotation\",\"sourceResource\"]},{\"description\":\"Whole-resource \
   focus.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\",\"description\":\"The \
   resource this context was gathered \
   for\"},\"summary\":{\"type\":\"string\"},\"suggestedReferences\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"maxItems\":3},\"content\":{\"description\":\"Resource \
   content (included when \
   requested)\",\"type\":\"object\",\"properties\":{\"main\":{\"description\":\"Content \
   of the focal \
   resource\",\"type\":\"string\"},\"related\":{\"description\":\"Map of \
   related resource IDs to their \
   content\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"maxProperties\":199}}}},\"required\":[\"kind\",\"resource\"]}]},\"graph\":{\"$ref\":\"#/components/schemas/KnowledgeGraph\",\"description\":\"Knowledge \
   graph backbone \226\128\148 resources AND annotations as typed nodes. The \
   flattened views (connections, citedBy, siblings) are derived from \
   this.\"},\"semanticContext\":{\"description\":\"Semantically similar \
   passages from across the knowledge base, found via vector \
   search\",\"type\":\"object\",\"properties\":{\"similar\":{\"description\":\"Passages \
   ranked by cosine similarity to the focal \
   text\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/SemanticMatch\"},\"maxItems\":200},\"excludedEntityTypes\":{\"description\":\"Entity \
   types excluded from this recall \226\128\148 a record of how `similar` was \
   filtered (e.g. ['Question'] so answer-generation never surfaces prior \
   questions). Absent when no exclusion was \
   applied.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"similar\"]},\"metadata\":{\"description\":\"Context \
   metadata about the focal anchor and its \
   source\",\"type\":\"object\",\"properties\":{\"resourceType\":{\"description\":\"Type \
   of source resource (e.g., 'document', 'image', \
   'video')\",\"type\":\"string\"},\"language\":{\"description\":\"BCP 47 \
   language tag of source \
   content\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
   types associated with the focal \
   anchor\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"maxItems\":100},\"entityTypeFrequencies\":{\"description\":\"How \
   many of the knowledge base's resources carry each of `entityTypes` (for \
   IDF-like weighting): one no resource carries is not named. A KB-wide \
   statistic, not a neighborhood property \226\128\148 kept here rather than \
   on the \
   graph.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxProperties\":100}}},\"inferredRelationshipSummary\":{\"description\":\"LLM-generated \
   summary of the focal anchor's relationships in the knowledge \
   graph\",\"type\":\"string\"}},\"required\":[\"focus\",\"graph\",\"metadata\"]},\"GenerationJobParams\":{\"description\":\"The \
   parameters of a `yield` job that yields a resource: what it is asked to \
   make (GenerationJobRequest) and the gathered context it is made from. The \
   job's resource is derived from `context.focus` by the dispatcher (resource \
   focus \226\134\146 focus.resource; annotation focus \226\134\146 \
   focus.sourceResource, with the worker binding to focus.annotation), and the \
   dispatcher refuses a parameter this schema does not \
   name.\",\"allOf\":[{\"$ref\":\"#/components/schemas/GenerationJobRequest\"},{\"type\":\"object\",\"properties\":{\"context\":{\"$ref\":\"#/components/schemas/GatheredContext\",\"description\":\"The \
   gathered context that grounds the generation. Its `focus` names the anchor: \
   the DISPATCHER derives the job's resourceId from it (resource focus \
   \226\134\146 focus.resource; annotation focus \226\134\146 \
   focus.sourceResource, with the worker auto-binding to focus.annotation) and \
   REJECTS a caller-supplied id \226\128\148 the context is authoritative. \
   Under `cite`, the ids its embedding carries are the only valid citation \
   targets.\"}},\"required\":[\"context\"]}]},\"GenerationJobRequest\":{\"description\":\"What \
   a `yield` job that yields a resource is asked to make: every parameter of \
   GenerationJobParams but its `context`, the input the resource is made from. \
   It is what `job:queued` carries of the job's \
   parameters.\",\"type\":\"object\",\"properties\":{\"yields\":{\"description\":\"What \
   the job yields: a resource. A job that yields a resource's anchored text \
   takes other \
   parameters.\",\"type\":\"string\",\"enum\":[\"resource\"]},\"title\":{\"description\":\"Title \
   of the generated resource. Not empty: the gateway refuses a `job:create` \
   whose title \
   is.\",\"type\":\"string\",\"minLength\":1},\"storageUri\":{\"description\":\"Storage \
   URI for the generated resource's content \226\128\148 AUTHORITATIVE: the \
   worker writes exactly here and never derives a location from the title. Not \
   empty, and there is no fallback: the gateway refuses a `job:create` whose \
   storageUri is. No part of its path begins with a `.`, unless it is `.` \
   alone. No other file is there, and no resource holds one there, by whatever \
   name of the place, though the file be gone. The Archivist refuses the \
   content otherwise, once it is \
   made.\",\"type\":\"string\",\"minLength\":1},\"prompt\":{\"description\":\"Refining \
   instruction, composed with `task` (task = what, prompt = \
   how).\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity-type \
   tags to stamp on the synthesized resource. Used both as a prompt bias for \
   the generation worker and as the `entityTypes` set on the resulting \
   resource.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"language\":{\"description\":\"Annotation/resource \
   body locale \226\128\148 language the generated resource is written in \
   (typically the user's UI locale). \
   BCP-47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"Source-resource \
   locale \226\128\148 language of the resource being referenced, used in the \
   prompt so the LLM understands embedded source-context snippets when source \
   \226\137\160 target language. \
   BCP-47.\",\"type\":\"string\"},\"temperature\":{\"description\":\"Sampling \
   temperature for the generation, sent where the engine's provider takes one \
   (WORKER-SERVICE.md Y2). An Anthropic engine sends none, whatever the job \
   says (D20).\",\"type\":\"number\"},\"maxTokens\":{\"description\":\"Output \
   token budget forwarded to the model. Length never determines \
   structure.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"outputMediaType\":{\"$ref\":\"#/components/schemas/SupportedMediaType\",\"description\":\"Requested \
   media type of the generated resource's content. Default `text/markdown` at \
   the worker, which validates it against its supported output set and FAILS \
   the job for anything it can't write \226\128\148 not a silent \
   fallback.\"},\"task\":{\"description\":\"What the model is asked to produce \
   \226\128\148 the prompt's framing verb. The examples are the values the \
   worker has tested framings for, the `tasks` of \
   definitions/tables/worker/generation_choices.ml; any other string is used \
   VERBATIM as the framing instruction (loud degrade: the worker warns, never \
   silently falls back). Unset \226\135\146 \
   'resource'.\",\"type\":\"string\",\"examples\":[\"resource\",\"answer\",\"summary\"]},\"structure\":{\"description\":\"How \
   the output is internally segmented \226\128\148 shape for text-bearing \
   media, subordinate to `outputMediaType` (never its peer). The examples are \
   the values the worker has directives of its own for, the `structures` of \
   definitions/tables/worker/generation_choices.ml; any other string becomes a \
   freeform \\\"organize as: \226\128\166\\\" directive (loud degrade). Unset \
   \226\135\146 NO structure directive at all \226\128\148 the task framing \
   and the model determine \
   shape.\",\"type\":\"string\",\"examples\":[\"prose\",\"sections\",\"chat\"]},\"cite\":{\"description\":\"Ask \
   the model to cite its sources, by the ids the gathered context labels its \
   passages with. The model wraps the words a source supports as `[[<id>: \
   <claim>]]`, the ids of several sources separated by commas; a bare \
   `[[<id>]]` is replaced by the source's name. The worker checks every id \
   against the gathered context (an id it did not show is dropped, with a \
   warning), takes every token out of the stored content, and mints a W3C \
   linking annotation on the new resource over exactly the words each token \
   cites.\",\"type\":\"boolean\"}},\"required\":[\"yields\",\"title\",\"storageUri\"]},\"GetAnnotationHistoryResponse\":{\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AttributedEvent\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"events\",\"total\",\"annotationId\",\"resourceId\"]},\"GetAnnotationResponse\":{\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\"},\"resource\":{\"anyOf\":[{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},{\"type\":\"null\"}]},\"resolvedResource\":{\"anyOf\":[{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},{\"type\":\"null\"}]}},\"required\":[\"annotation\",\"resource\",\"resolvedResource\"]},\"GetAnnotationsResponse\":{\"type\":\"object\",\"properties\":{\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}},\"total\":{\"description\":\"Total \
   number of \
   annotations\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\",\"description\":\"Motivation \
   filter applied (if \
   any)\"}},\"required\":[\"annotations\",\"total\"]},\"GetEntityTypesResponse\":{\"type\":\"object\",\"properties\":{\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"entityTypes\"]},\"GetEventsResponse\":{\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AttributedEvent\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"events\",\"total\",\"resourceId\"]},\"GetReferencedByResponse\":{\"description\":\"One \
   page of the annotations elsewhere, and the conversations, that refer to a \
   resource.\",\"type\":\"object\",\"properties\":{\"referencedBy\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/IncomingReference\"}},\"total\":{\"description\":\"How \
   many annotations and conversations refer to the resource in all, or \
   annotations alone, of the motivation the request states, where it states \
   one, and not only on this \
   page.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
   many of what refers to the resource were passed over before this page, as \
   the request \
   stated.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   limit the page was made \
   with.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"referencedBy\",\"total\",\"offset\",\"limit\"]},\"GetResourceByTokenResponse\":{\"type\":\"object\",\"properties\":{\"sourceResource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"expiresAt\":{\"description\":\"ISO \
   8601 timestamp when token \
   expires\",\"type\":\"string\"}},\"required\":[\"sourceResource\",\"expiresAt\"]},\"GetResourceResponse\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"annotations\":{\"description\":\"All \
   annotations for the resource (highlights, references, assessments, \
   etc.)\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}}},\"required\":[\"resource\",\"annotations\"]},\"GetTagSchemasResponse\":{\"type\":\"object\",\"properties\":{\"tagSchemas\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/TagSchema\"}}},\"required\":[\"tagSchemas\"]},\"GivenTextKind\":{\"description\":\"Which \
   text a model is given beside a conversation: its `instructions`, or its \
   `tool-definitions`. Each is what the text's resource was made \
   as.\",\"type\":\"string\",\"enum\":[\"instructions\",\"tool-definitions\"]},\"GivenTextUpload\":{\"description\":\"The \
   multipart upload of a text a model is given beside a conversation: its \
   instructions, or the definitions of its tools. A client sends it to the \
   gateway's `POST /given-texts`, which forwards it untouched to the \
   Archivist's route of the same path. The same text is one resource, whoever \
   sends it and for whichever conversation, so an upload says nothing else of \
   it.\",\"type\":\"object\",\"properties\":{\"madeAs\":{\"$ref\":\"#/components/schemas/GivenTextKind\"},\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   text, in UTF-8. Tool definitions are JSON, spelled in any way: the \
   knowledge base keeps them as canonical JSON, so that the same tools are the \
   same \
   text.\"}},\"required\":[\"madeAs\",\"file\"]},\"GraphAnnotationNode\":{\"description\":\"An \
   annotation's graph presence. The node IS the annotation as the graph holds \
   it, so the W3C object is required: its target's selectors are there, which \
   is what lets a client place context annotations without a second fetch, and \
   a link in its body is without the passage it names, which \
   `browse:annotation-requested` gives. Citations ride here too: an inbound \
   reference is its linking annotation, anchored by an `annotation-of` edge to \
   the resource it lives on and a `cites` edge to the focal \
   resource.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   AnnotationId \226\128\148 the same value as \
   annotation.id\"},\"type\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"label\":{\"description\":\"The \
   annotation's motivation, as a display \
   label\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
   types carried by the \
   annotation\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\",\"annotation\"]},\"GraphCiter\":{\"description\":\"A \
   resource an annotation on which cites a knowledge graph's main \
   resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"resourceName\":{\"description\":\"Its \
   node's label, or its id where the graph has no node for \
   it.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"resourceName\"],\"additionalProperties\":false},\"GraphConnection\":{\"description\":\"An \
   edge out of a knowledge graph's main resource that is no citation, and the \
   node at its other \
   end.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"resourceName\":{\"description\":\"The \
   name of the edge's target: its node's label, or its id where the graph has \
   no node for \
   it.\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"The entity \
   types of the target's node, none where it has no node or its node states \
   none.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"bidirectional\":{\"description\":\"The \
   edge's flag, false where it states \
   none.\",\"type\":\"boolean\"}},\"required\":[\"resourceId\",\"resourceName\",\"entityTypes\",\"bidirectional\"],\"additionalProperties\":false},\"GraphResourceNode\":{\"description\":\"A \
   resource's presence in the gathered knowledge \
   graph.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource's \
   ResourceId\"},\"type\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"label\":{\"description\":\"The \
   resource's display name \226\128\148 its raw id when the resource's view \
   was missing at build \
   time\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity types \
   on the \
   resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\"]},\"HealthResponse\":{\"description\":\"Liveness: \
   the process is up and serving. It asks nothing of the Archivist or the \
   broker \226\128\148 a gateway that cannot reach them refuses to start, so \
   one that answers here got past both at \
   boot.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\"},\"message\":{\"type\":\"string\"},\"version\":{\"type\":\"string\"},\"timestamp\":{\"type\":\"string\"}},\"required\":[\"status\",\"message\",\"version\",\"timestamp\"]},\"HighlightingJobParams\":{\"description\":\"What \
   a highlighting job takes: passages of the resource worth a reader's \
   attention are marked, with no text of the job's \
   own.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"highlighting\"]},\"instructions\":{\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\",\"type\":\"string\"},\"density\":{\"description\":\"How many \
   annotations to aim for per 2000 words of the \
   resource.\",\"type\":\"number\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"HttpEndpoint\":{\"description\":\"A \
   knowledge base reached through its gateway, over HTTP. The gateway's origin \
   is the protocol, the host in lowercase and the port; a host that is not a \
   host's name is refused before it is put into a URL \
   (definitions/tables/session/gateway_url_cases.ml).\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant: \
   the endpoint is a gateway reached over \
   HTTP.\",\"type\":\"string\",\"enum\":[\"http\"]},\"host\":{\"description\":\"The \
   gateway's host, as a person or the launcher gave \
   it.\",\"type\":\"string\"},\"port\":{\"description\":\"The gateway's \
   port.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"protocol\":{\"description\":\"What \
   the gateway is reached \
   over.\",\"type\":\"string\",\"enum\":[\"http\",\"https\"]}},\"required\":[\"kind\",\"host\",\"port\",\"protocol\"]},\"IncomingReference\":{\"description\":\"What \
   refers to a resource from elsewhere: an annotation, or a conversation. Tell \
   them apart by \
   `kind`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/AnnotationReference\"},{\"$ref\":\"#/components/schemas/ConversationReference\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"annotation\":\"#/components/schemas/AnnotationReference\",\"conversation\":\"#/components/schemas/ConversationReference\"}}},\"InferenceLimits\":{\"description\":\"A \
   model's ceilings as its engine has learned them: from the provider itself \
   where the provider states them (WORKER-SERVICE.md: Ollama's /api/show, M2; \
   Anthropic's Models API, M5; Google's models.get, M6; the window of \
   Together's model list, M8), and otherwise from the model catalogue the \
   service's document names (B4): all of an OpenAI model's (M7), and what a \
   Together model writes and the most input it takes. contextTokens is the \
   most input a model takes, and maxOutputTokens the most it writes. Ollama \
   has one window for both and no separate ceiling on either, so it reports \
   the window as both: maxOutputTokens === contextTokens is read as a shared \
   window.\",\"type\":\"object\",\"properties\":{\"contextTokens\":{\"description\":\"The \
   most input the model takes, in tokens. Ollama: its window, which what it \
   writes shares. OpenAI and Together: the window too, where nothing states \
   that the model takes less input than \
   that.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"maxOutputTokens\":{\"description\":\"Maximum \
   output tokens per generation. Equal to contextTokens when the provider has \
   a single shared \
   window.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"acceptsTemperature\":{\"description\":\"Whether \
   this engine accepts a caller-supplied sampling temperature (Anthropic: \
   false, since under version 2026-10-21 of its API, which every request of an \
   Anthropic engine names, the provider refuses a temperature on every model, \
   WORKER-SERVICE.md M5; Ollama: always true, M2; Google, OpenAI and Together: \
   what the model catalogue says, M6 to M8). Consumers treat only an explicit \
   false as 'hide temperature controls' \226\128\148 absence means no \
   claim.\",\"type\":\"boolean\"}},\"required\":[\"contextTokens\",\"maxOutputTokens\"]},\"InferenceLimitsRequest\":{\"description\":\"Request \
   for the inference limits of the engines one service holds a client for. \
   Answered on job:limits-requested by the worker, and on \
   gather:limits-requested and match:limits-requested by the librarian: each \
   service that holds an inference credential reports for its own engines, so \
   no other service needs \
   one.\",\"type\":\"object\",\"properties\":{}},\"InferenceLimitsResult\":{\"description\":\"The \
   inference limits one service discovered for the engines it holds a client \
   for. An engine whose discovery is currently unavailable is \
   absent.\",\"type\":\"object\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"limits\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/EngineLimits\"}}},\"required\":[\"limits\"]}},\"required\":[\"response\"]},\"InferenceProvider\":{\"description\":\"The \
   inference provider: who serves the model. `anthropic`, `google`, `openai` \
   and `together` are those companies' own APIs. `llamacpp`, `ollama` and \
   `vllm` are servers a deployment runs or reaches, each named for the \
   server's software. Which of them take a key, and what each is called, is \
   definitions/tables/inference/provider_keys.ml's to \
   say.\",\"type\":\"string\",\"enum\":[\"anthropic\",\"google\",\"llamacpp\",\"ollama\",\"openai\",\"together\",\"vllm\"]},\"Instrument\":{\"description\":\"One \
   thing an act was done with: a model, a text extractor, an application, a \
   pen. It is what the one who acted says, recorded as theirs and not checked. \
   Who acted is never said here: that is the event's `userId`, which the \
   gateway \
   verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
   the thing is called. A model's is the identifier its provider gives it \
   (e.g. gemma2:27b, \
   claude-sonnet-5).\",\"type\":\"string\",\"minLength\":1},\"provider\":{\"description\":\"Who \
   serves the thing, where somebody does (e.g. ollama, \
   anthropic).\",\"type\":\"string\",\"minLength\":1},\"version\":{\"description\":\"Which \
   version of the thing it \
   was.\",\"type\":\"string\",\"minLength\":1},\"settings\":{\"description\":\"How \
   the thing was set (e.g. temperature, maxTokens): names of the writer's \
   choosing, each with a number, true or false, or a text of at most 256 code \
   points. A name a credential goes by is refused; a credential under any \
   other name is recorded as any setting \
   is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"minProperties\":1,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"Job\":{\"description\":\"A \
   job as the dispatcher holds it. Its `status` decides which timestamps and \
   outcome fields it carries. It is what the queue stores, inside a JobRecord, \
   what a claim returns (`job:claimed`, always `running`), and what a status \
   and a list answer and an announcement tells (`job:status-result`, \
   `job:list-result`, `job:announce`), a `yield` job's params there without \
   their \
   `context`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/JobPending\"},{\"$ref\":\"#/components/schemas/JobRunning\"},{\"$ref\":\"#/components/schemas/JobComplete\"},{\"$ref\":\"#/components/schemas/JobFailed\"},{\"$ref\":\"#/components/schemas/JobCancelled\"}],\"discriminator\":{\"propertyName\":\"status\",\"mapping\":{\"pending\":\"#/components/schemas/JobPending\",\"running\":\"#/components/schemas/JobRunning\",\"complete\":\"#/components/schemas/JobComplete\",\"failed\":\"#/components/schemas/JobFailed\",\"cancelled\":\"#/components/schemas/JobCancelled\"}}},\"JobAnnouncement\":{\"description\":\"How \
   a job stands, which the dispatcher tells every client each time it has \
   written a change of one: created, claimed, its progress recorded, asked to \
   stop, put back to `pending`, or ended; and when the queue lets go of one. \
   It says what a status would. One may be said more than once, and two that \
   carry a job may arrive in either order: the one whose job has the higher \
   `metadata.revision` is the later. That the queue has let go of a job is the \
   last said of \
   it.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job's id, its \
   `metadata.id`.\"},\"job\":{\"$ref\":\"#/components/schemas/Job\",\"description\":\"The \
   job as `job:status-result` gives it: a `yield` job's params are without \
   their `context`. Absent: the queue has let go of the job, and has it no \
   longer.\"}},\"required\":[\"jobId\"]},\"JobAskCommand\":{\"description\":\"Have \
   the queue hold a job that a rule asks for. Only a service may send it. The \
   job is not the sender's: `requester` is whom it is for, and `rule` says \
   that they did not ask for it. The sender gives the job its id, so an ask \
   that is sent twice is one job: where the queue has a job of that id, \
   however it stands, nothing is \
   changed.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's roles, injected by the \
   gateway when it has any. Clients do not set \
   this.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   id the job is to have, which its sender derives from what is asked for \
   (definitions/tables/steward/id_cases.ml).\"},\"requester\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/components/schemas/JobRule\",\"description\":\"The \
   rule that asks for the \
   job.\"},\"job\":{\"$ref\":\"#/components/schemas/JobCreateCommand\",\"description\":\"What \
   is asked for, as the `job:create` for it would say it. What it says of an \
   emitter is not \
   read.\"}},\"required\":[\"jobId\",\"requester\",\"rule\",\"job\"],\"additionalProperties\":false},\"JobAssignCommand\":{\"description\":\"Bus \
   command the dispatcher emits, under its own service identity, immediately \
   after it accepts a job:claim \226\128\148 the correlated job:claimed reply \
   is unchanged. The Stower persists it as job:assigned. It is the one fact \
   only the dispatcher can vouch for: which holder took which job, and whom it \
   is for. A later write citing `jobId` is checked against the holder and its \
   `creator` derived from the requester by reading the resource's own log, \
   with nothing outside the \
   record.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"yields\":{\"$ref\":\"#/components/schemas/JobYield\",\"description\":\"What \
   the job yields. On a `yield` job, and on no \
   other.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   job's resource \226\128\148 for a generation, the source it generates from. \
   The assignment is persisted on this resource's \
   log.\"},\"holder\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the claimant whose claim was accepted \226\128\148 the `_userId` the \
   gateway stamped on the job:claim, restated by the \
   dispatcher.\"},\"requester\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/components/schemas/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"holder\",\"requester\"],\"oneOf\":[{\"properties\":{\"jobType\":{\"enum\":[\"mark\"]}},\"not\":{\"required\":[\"yields\"]}},{\"properties\":{\"jobType\":{\"enum\":[\"yield\"]}},\"required\":[\"yields\"]}]},\"JobAssignedPayload\":{\"description\":\"Payload \
   for job:assigned \226\128\148 the dispatcher's own record that it accepted \
   a claim. Emitted by the dispatcher under its service identity after a \
   successful job:claim (the correlated job:claimed reply is unchanged). This \
   is the one fact only the dispatcher can vouch for: which holder took which \
   job, and whom it is for. The Stower persists it beside job:started so that \
   a write citing `jobId` can be checked against the holder and its `creator` \
   derived from the requester with no read outside the event \
   log.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"yields\":{\"$ref\":\"#/components/schemas/JobYield\",\"description\":\"What \
   the job yields. On a `yield` job, and on no \
   other.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   job's resource \226\128\148 for a generation, the source it generates from. \
   Job events are scoped \
   here.\"},\"holder\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the emitter whose claim the dispatcher accepted. The bus stamped it on \
   the job:claim as `_userId`; the dispatcher restates it here under its own \
   identity.\"},\"requester\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/components/schemas/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"holder\",\"requester\"],\"oneOf\":[{\"properties\":{\"jobType\":{\"enum\":[\"mark\"]}},\"not\":{\"required\":[\"yields\"]}},{\"properties\":{\"jobType\":{\"enum\":[\"yield\"]}},\"required\":[\"yields\"]}]},\"JobCancelCommand\":{\"description\":\"A \
   worker's settling of a running job it holds whose work it has stopped for a \
   cancellation \226\128\148 the queue moves the job to cancelled/. Distinct \
   from JobCancelRequest (the client\226\134\146worker REQUEST to stop): this \
   is the worker saying it did, so the running job is never yanked to \
   cancelled/ out from under a live worker (the roach-motel \
   race).\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI route cancellation \
   feedback to a specific \
   annotation.\"},\"completedUnits\":{\"description\":\"The units the worker \
   had finished when it stopped. Recorded on the cancelled job's metadata so \
   the work already done stays \
   visible.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/UnitCursor\"}}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"JobCancelRequest\":{\"description\":\"Request \
   to cancel one job, named by its id. A pending job is cancelled immediately \
   by the dispatcher. A running job is cancelled only by the worker that holds \
   it: the worker stops its work and settles the job with `job:cancel` \
   (JobCancelCommand). The queue is never made to yank a running job out from \
   under a live \
   worker.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"}},\"required\":[\"jobId\"]},\"JobCancelResult\":{\"description\":\"What \
   a cancel did, in the `response` of `job:cancel-ok`: whether the queue acted \
   on the job it named. A pending job is cancelled outright; a running one is \
   left to its worker, so for it true means accepted, not \
   stopped.\",\"type\":\"object\",\"properties\":{\"cancelled\":{\"description\":\"True \
   when the queue acted on the job; false when the job is unknown, is over, or \
   left the state it was found in before the queue could \
   act.\",\"type\":\"boolean\"}},\"required\":[\"cancelled\"]},\"JobCancelled\":{\"description\":\"A \
   job cancelled before it \
   concluded.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"cancelled\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"},\"startedAt\":{\"description\":\"When \
   its claim was made; absent when it was cancelled while \
   pending.\",\"type\":\"string\"},\"completedAt\":{\"description\":\"When it \
   was \
   cancelled.\",\"type\":\"string\"},\"cancelledBy\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of the principal who asked for the cancellation: whoever sent the \
   `job:cancel-requested` that cancelled it pending, or whose request its \
   running record held. Absent when the queue has no record of who asked: the \
   worker that stopped it is not named in their \
   place.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\"],\"additionalProperties\":false},\"JobCancelledPayload\":{\"description\":\"Payload \
   for the job:cancelled domain event: the dispatcher's `job:conclude` of a \
   cancellation, recorded in the job's resource's \
   stream.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"requester\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/components/schemas/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"},\"cancelledBy\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of the principal who asked for the cancellation. Absent when the \
   `job:conclude` names \
   nobody.\"}},\"required\":[\"jobId\",\"jobType\",\"requester\"]},\"JobCheckpointCommand\":{\"description\":\"Command \
   to persist a running job's completed-unit checkpoint AT unit completion. \
   Distinct from JobFailCommand's checkpoint, which lands only on a clean \
   failure: a worker that dies (crash/OOM/kill) never emits job:fail, so this \
   durable, unthrottled write is what lets the janitor's stale-running \
   recovery resume a dead worker's job rather than redo its finished \
   units.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"completedUnits\":{\"description\":\"Entity-type \
   units whose annotations have been fully emitted so far. Unioned into the \
   running job's metadata checkpoint; a retry after recovery skips \
   them.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/UnitCursor\"}}},\"required\":[\"jobId\",\"completedUnits\"]},\"JobClaimCommand\":{\"description\":\"Claim \
   the NEXT pending job that matches one of `accepts` (atomic: pending \
   \226\134\146 running). A job:queued is a WAKE-UP, not a reservation: the \
   claimed job may differ from the one it names, and two claims after one \
   wake-up both succeed on different jobs instead of racing for one. \
   job:claimed carries the claimed job; job:claim-failed reports that nothing \
   matching is \
   pending.\",\"type\":\"object\",\"properties\":{\"accepts\":{\"description\":\"The \
   jobs this claim takes. A job is handed over when it matches any one of \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/JobFilter\"},\"minItems\":1},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   claimant's DID, injected by the /bus/emit gateway. Clients do not set this. \
   The dispatcher records it as the holder on \
   job:assigned.\"},\"_roles\":{\"description\":\"The claimant's capabilities \
   (the token's `roles`), injected by the /bus/emit gateway. Clients do not \
   set this. The dispatcher authorizes the claim by capability \226\128\148 it \
   admits the claim only when this carries the worker role \226\128\148 so a \
   claimant that is not a worker for this knowledge base is refused before the \
   queue is \
   consulted.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"accepts\"]},\"JobClaimedResult\":{\"description\":\"The \
   reply to a successful `job:claim`: the claimed job, now running under the \
   claimant.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/JobRunning\"}},\"required\":[\"response\"],\"additionalProperties\":false},\"JobComplete\":{\"description\":\"A \
   job its worker \
   completed.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"complete\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"},\"startedAt\":{\"description\":\"When \
   the claim that completed it was \
   made.\",\"type\":\"string\"},\"completedAt\":{\"description\":\"When it \
   completed.\",\"type\":\"string\"},\"result\":{\"$ref\":\"#/components/schemas/JobStoredResult\"}},\"required\":[\"status\",\"metadata\",\"params\",\"startedAt\",\"completedAt\",\"result\"],\"additionalProperties\":false},\"JobCompleteCommand\":{\"description\":\"A \
   job's worker says the job is complete. The result it carries is its verb's: \
   a `mark` job's counts or the resource a `yield` job made, or a decline from \
   either. A completion whose result is the other verb's is refused where the \
   command is \
   admitted.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobCompleteCommand\"},{\"$ref\":\"#/components/schemas/YieldJobCompleteCommand\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/components/schemas/MarkJobCompleteCommand\",\"yield\":\"#/components/schemas/YieldJobCompleteCommand\"}}},\"JobCompletedPayload\":{\"description\":\"Payload \
   for job:completed domain \
   event\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job was attached to, when \
   applicable\"},\"totalSteps\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"foundCount\":{\"description\":\"For \
   detection: total entities \
   found\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resultResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"For \
   generation: ID of generated \
   resource\"},\"annotationUri\":{\"description\":\"For generation: URI of \
   annotation that triggered \
   generation\",\"type\":\"string\"},\"result\":{\"description\":\"Full result \
   object for \
   extensibility\",\"type\":\"object\",\"additionalProperties\":true}},\"required\":[\"jobId\",\"jobType\"]},\"JobConclusion\":{\"description\":\"What \
   the dispatcher says when it concludes a job itself, where no worker's \
   `job:complete` or `job:fail` says so: a cancellation, or the dead-worker \
   sweep's conclusion. It is emitted once the transition is written, reaches \
   every client, and is recorded in the job's resource's stream, as \
   `job:cancelled` or \
   `job:failed`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/CancelledJobConclusion\"},{\"$ref\":\"#/components/schemas/FailedJobConclusion\"}],\"discriminator\":{\"propertyName\":\"outcome\",\"mapping\":{\"cancelled\":\"#/components/schemas/CancelledJobConclusion\",\"failed\":\"#/components/schemas/FailedJobConclusion\"}}},\"JobCreateCommand\":{\"description\":\"Create \
   a job. A job description is its `jobType` and enough parameters to be well \
   formed: a `mark` job names its resource and, in its parameters, its \
   motivation; a `yield` job names its \
   context.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobCreateCommand\"},{\"$ref\":\"#/components/schemas/YieldJobCreateCommand\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/components/schemas/MarkJobCreateCommand\",\"yield\":\"#/components/schemas/YieldJobCreateCommand\"}}},\"JobCreatedResult\":{\"description\":\"Result \
   of a job:create, or of a job:ask: the queue has a job of this \
   id.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/JobCreatedResultResponse\"}},\"required\":[\"response\"]},\"JobCreatedResultResponse\":{\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"}},\"required\":[\"jobId\"]},\"JobDeclined\":{\"description\":\"Result \
   of a job that completed without doing its work because the resource could \
   not be read. Distinct from a failure: nothing went wrong, there was simply \
   no text to work with \226\128\148 an encrypted or damaged PDF, a scan whose \
   text could not be recognized, or a document that yielded nothing. A job \
   that was to add a resource's anchored text completes so when there is none \
   to add, and the decline is added in its place. The reasons are the \
   extraction vocabulary the Smelter reports on `smelt:settled`, MINUS \
   `no-extractor`: a media type that can never yield text (a zip, an image) is \
   a bad request rather than a decline, so a worker asked to detect over one \
   throws and the job reports `job:fail`. Everything here is a \
   resource-specific outcome \226\128\148 the same media type would have \
   succeeded on a different \
   document.\",\"type\":\"object\",\"properties\":{\"declined\":{\"description\":\"Always \
   true. It is what tells a decline from the result of a job that did its \
   work, which never carries \
   it.\",\"type\":\"boolean\",\"enum\":[true]},\"reason\":{\"description\":\"Why \
   the resource could not be read. A CODE, not a sentence: the client owns the \
   wording, so a browser renders it in the user's language and the CLI renders \
   English terminal copy from the same value. A prose `message` composed \
   server-side would be English \
   everywhere.\",\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\",\"empty\"]},\"contentChecksum\":{\"description\":\"The \
   content this is about, on a job that was to add a resource's anchored text: \
   the checksum of the bytes the job read, or, where it read none, of the \
   display's by the record. Absent where the record has none to name, since \
   the resource has no display or its file holds bytes the record does not say \
   it has; and on any other \
   job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"declined\",\"reason\"],\"additionalProperties\":false},\"JobFailCommand\":{\"description\":\"Command \
   to mark a job as \
   failed\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI route failure \
   feedback (error toast, revert state) to a specific \
   annotation.\"},\"error\":{\"type\":\"string\"},\"completedUnits\":{\"description\":\"Entity-type \
   units whose annotations were fully emitted before this failure \
   (checkpointed resume). The queue records them on the retried job's \
   metadata; a retried claim skips them so completed work is neither redone \
   nor \
   duplicated.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/UnitCursor\"}},\"failureClass\":{\"$ref\":\"#/components/schemas/FailureClass\"},\"willRetry\":{\"description\":\"Whether \
   the queue will re-queue this job for another attempt. Computed by the \
   worker from the SAME rule the queue applies when it takes the failure \
   (definitions/tables/jobs/retry_cases.ml, which every SDK and the dispatcher \
   run) using the retry budget carried on the claimed record. FALSE (or \
   absent) means this failure is TERMINAL: a client's job-watch stream ends \
   here. TRUE means the work continues on a fresh attempt \226\128\148 the \
   failure is an event, not the end, and a stream that terminated on it would \
   report a recovering run as a failed \
   one.\",\"type\":\"boolean\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\",\"error\"]},\"JobFailed\":{\"description\":\"A \
   job that failed and will not be \
   retried.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"failed\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"},\"startedAt\":{\"description\":\"When \
   the last claim was made; absent when it failed without \
   one.\",\"type\":\"string\"},\"completedAt\":{\"description\":\"When it \
   failed.\",\"type\":\"string\"},\"error\":{\"description\":\"The failure's \
   message.\",\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/components/schemas/FailureClass\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\",\"error\"],\"additionalProperties\":false},\"JobFailedPayload\":{\"description\":\"Payload \
   for the job:failed domain event \226\128\148 a permanent fact of the \
   resource, not operational state. It is recorded of a worker's `job:fail`, \
   and of the dispatcher's `job:conclude` when the dead-worker sweep concluded \
   the job. It carries the judgments the emitter COMPUTED, not just its \
   message: at the log they are otherwise unrecoverable, the only remaining \
   witness being a flattened English \
   string.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job was attached to, when \
   applicable\"},\"error\":{\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/components/schemas/FailureClass\"},\"willRetry\":{\"description\":\"Whether \
   the worker computed that the queue would re-queue this job (same predicate \
   the queue applies, `willRetryAfter`), or, of the sweep, whether the \
   dispatcher re-queued it. Absent means the worker stated nothing. Without it \
   a reader of the log cannot tell a run recovering across several job:failed \
   events from that many dead \
   jobs.\",\"type\":\"boolean\"}},\"required\":[\"jobId\",\"jobType\",\"error\"]},\"JobFilter\":{\"description\":\"Some \
   jobs, named by fields of the job description: a partial description, at the \
   description's own paths. A job matches when every field stated here equals \
   the job's. A `mark` filter always states its \
   motivation.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobFilter\"},{\"$ref\":\"#/components/schemas/YieldJobFilter\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/components/schemas/MarkJobFilter\",\"yield\":\"#/components/schemas/YieldJobFilter\"}}},\"JobId\":{\"description\":\"A \
   job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
   `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a URL and \
   one name in a file system, and it is held to that wherever it enters: a \
   gateway refuses a payload that carries anything else. How one is made is no \
   part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"JobListRequest\":{\"description\":\"Asks \
   for one page of the jobs the queue has, oldest first: the open ones, and \
   each that ended, for as long as the queue keeps \
   it.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Only \
   the jobs asked for of this resource, their `params.resourceId`. Absent: the \
   whole knowledge \
   base's.\"},\"after\":{\"$ref\":\"#/components/schemas/JobPosition\",\"description\":\"Where \
   the page begins: with the first job after this place, the `next` of the \
   page before. Absent: with the oldest \
   job.\"},\"limit\":{\"description\":\"The most jobs the page \
   has.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200}},\"required\":[\"limit\"],\"additionalProperties\":false},\"JobListResponse\":{\"description\":\"One \
   page of the jobs the queue \
   has.\",\"type\":\"object\",\"properties\":{\"jobs\":{\"description\":\"The \
   page: each job as `job:status-result` gives it, oldest `metadata.created` \
   first, and by id among \
   equals.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Job\"}},\"total\":{\"description\":\"How \
   many jobs the queue had, of the resource the request names where it names \
   one, when the page was \
   read.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   request's.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200},\"next\":{\"$ref\":\"#/components/schemas/JobPosition\",\"description\":\"Where \
   the next page begins, for its request's `after`: the place of the last job \
   this page gives or passes over. Absent: no job comes after it. A page with \
   a `next` may have fewer jobs than its `limit`, or \
   none.\"}},\"required\":[\"jobs\",\"total\",\"limit\"],\"additionalProperties\":false},\"JobListResult\":{\"description\":\"The \
   reply to \
   `job:list-requested`.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/JobListResponse\"}},\"required\":[\"response\"]},\"JobMetadata\":{\"description\":\"What \
   the dispatcher records about a job beside its parameters. `completedUnits` \
   and `unitCursors` appear once a worker has checkpointed. `retryCount` \
   counts the times the queue has put the job back to pending after a failure \
   it classes as \
   transient.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job's id: `job-` followed by 32 lowercase hex digits. They are a version 4 \
   UUID's, without dashes, where somebody asked for the job. Where a `rule` \
   did, they are derived from what is asked for \
   (definitions/tables/steward/id_cases.ml).\"},\"type\":{\"$ref\":\"#/components/schemas/JobType\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/components/schemas/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"},\"created\":{\"description\":\"When the job was created, as an ISO \
   8601 timestamp.\",\"type\":\"string\"},\"revision\":{\"description\":\"How \
   many times the job has been written: 1 when it is created, and one more at \
   every write after. Of two copies of a job, the one with the higher revision \
   is the later, whichever arrived \
   last.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"retryCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxRetries\":{\"description\":\"How \
   many transient failures the queue retries, which \
   definitions/tables/jobs/budgets.ml states for each kind of job: 0 for one \
   that yields a resource, whose re-run makes another; 1 for every \
   other.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedUnits\":{\"description\":\"The \
   units a worker has finished, merged across checkpoints and failures as a \
   set.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted \
   there. A finished unit keeps its cursor: where it ended, and its final \
   counts.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/UnitCursor\"}}},\"required\":[\"id\",\"type\",\"userId\",\"created\",\"revision\",\"retryCount\",\"maxRetries\"],\"additionalProperties\":false},\"JobParams\":{\"description\":\"A \
   job's parameters as the Dispatcher holds them: the `params` of its \
   `job:create`, and what the Dispatcher adds. It adds `resourceId`, the \
   resource the job is about: the one the `job:create` names, or, for a job \
   that yields a resource, the one its context focuses on. For a `yield` job \
   whose context focuses on an annotation it adds `annotationId`, that \
   annotation's id. For a tagging job it adds `schema`, the tag schema its \
   `schemaId` names, so that whoever holds the job needs no registry. Nothing \
   the caller sent is changed or \
   removed.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   annotation a `yield` job's context focuses on: the reference the resource \
   is generated for. Absent when the context focuses on a resource, and from \
   every job that has no \
   context.\"},\"schema\":{\"$ref\":\"#/components/schemas/TagSchema\",\"description\":\"The \
   tag schema a tagging job's `schemaId` names, as the knowledge base \
   registered it when the job was created. On a tagging job, and on no \
   other.\"}},\"required\":[\"resourceId\"],\"additionalProperties\":true},\"JobPending\":{\"description\":\"A \
   job waiting for a worker to claim \
   it.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"pending\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"}},\"required\":[\"status\",\"metadata\",\"params\"],\"additionalProperties\":false},\"JobPosition\":{\"description\":\"A \
   place in the order jobs are listed in, just after one job: oldest \
   `metadata.created` first, and by id among equals. It stays where it is \
   whatever becomes of that \
   job.\",\"type\":\"object\",\"properties\":{\"created\":{\"description\":\"The \
   job's \
   `metadata.created`.\",\"type\":\"string\"},\"id\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job's \
   `metadata.id`.\"}},\"required\":[\"created\",\"id\"],\"additionalProperties\":false},\"JobProgress\":{\"description\":\"Progress \
   report from a running job. The required field is `percentage`; `message` \
   carries the coded phase and the rest are optional job-shape fields. This is \
   the single progress shape for every job type \226\128\148 annotation \
   workers and generation alike. Terminality is signalled on `job:complete` / \
   `job:fail`, not here. A flow that iterates a user-chosen list (entity types \
   for references, categories for tags) reports its position as one \
   `current`/`processed`/`total` triple, the same shape for both, so a client \
   never needs to know which flow it is \
   drawing.\",\"type\":\"object\",\"properties\":{\"percentage\":{\"description\":\"Completion \
   percentage \
   (0-100)\",\"type\":\"number\"},\"message\":{\"$ref\":\"#/components/schemas/JobProgressMessage\",\"description\":\"What \
   the job is doing right now, as a code plus typed params; the client renders \
   the sentence. Optional: pure percentage heartbeats carry none, and \
   consumers render nothing message-shaped when it is \
   absent.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Echoed inside JobProgress (in \
   addition to the outer command envelope) so consumers that only see the \
   inner progress object (e.g. what `yield.delegate` returns) can still route \
   visual feedback to a specific \
   annotation.\"},\"current\":{\"description\":\"What the run is working on \
   right now. `kind` is a CODE the client renders a localized name for; \
   `value` is KB data (an entity type, a tag category) shown verbatim \
   \226\128\148 the same split as `requestParams`. Absent on flows that \
   iterate nothing, such as \
   generation.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"What \
   sort of thing `value` is. Adding a variant means adding client copy for it \
   in every \
   locale.\",\"type\":\"string\",\"enum\":[\"entity-type\",\"category\"]},\"value\":{\"description\":\"The \
   item itself, shown verbatim and never \
   translated.\",\"type\":\"string\"}},\"required\":[\"kind\",\"value\"]},\"processed\":{\"description\":\"Items \
   completed so far, zero-based \226\128\148 the item in `current` is the one \
   after these. Paired with \
   `total`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"total\":{\"description\":\"Items \
   this run will process in \
   all.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesFound\":{\"description\":\"Entities \
   found so far (a linking \
   job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesExpected\":{\"description\":\"Cumulative \
   mentions the count-verifier priced across the pieces accepted so far \
   \226\128\148 the denominator for a real progress bar (found of ~expected). \
   Approximate by nature (the count saturates on very large pieces) and \
   monotonically growing within a run. ABSENT when the provider does not \
   verify detection yield, or before any piece has been priced: no claim, \
   never \
   zero.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesEmitted\":{\"description\":\"Annotations \
   emitted so far (a linking \
   job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedItems\":{\"description\":\"Per-item \
   results for the items already finished, for the UI's completed log. Generic \
   across flows for the same reason `current` \
   is.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"value\":{\"description\":\"The \
   item, shown \
   verbatim.\",\"type\":\"string\"},\"foundCount\":{\"description\":\"Annotations \
   found for \
   it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"persistedCount\":{\"description\":\"Annotations \
   actually persisted for it \226\128\148 post-dedupe and \
   post-durability-acknowledgement, so it counts what the event log holds, not \
   what was proposed. Beside foundCount this is the per-unit yield the sizing \
   work is judged by. Present on flows whose units persist as they complete (a \
   linking job); the tagging flow reports the same fact as byCategory on its \
   result, because its annotations are built after the per-category \
   loop.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"underReported\":{\"description\":\"Present \
   only when pieces of this unit were accepted at the subdivision floor while \
   a count call said more was present. The unit completed, but incompletely \
   \226\128\148 this carries the EVIDENCE (found vs counted, over how many \
   pieces), never a judgment against any expected yield. Absent means \
   complete: genuinely absent, not \
   defaulted.\",\"type\":\"object\",\"properties\":{\"pieces\":{\"description\":\"Floor-accepted \
   pieces in this \
   unit.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"found\":{\"description\":\"Annotations \
   extraction did find on those pieces \226\128\148 every span \
   write-time-verified.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"counted\":{\"description\":\"Mentions \
   the count calls reported across those pieces (approximate by \
   nature).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"pieces\",\"found\",\"counted\"]}},\"required\":[\"value\",\"foundCount\"]}},\"requestParams\":{\"description\":\"Echoed \
   job parameters for display in the progress UI. `label` is a CODE, not a \
   sentence \226\128\148 the client owns the wording, same rule as the \
   progress message. `value` is the user's own input (an entity-type list, \
   their instructions) and is deliberately NOT translated: it is their words, \
   not \
   ours.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"label\":{\"description\":\"Which \
   parameter this is. The client renders a localized name for \
   it.\",\"type\":\"string\",\"enum\":[\"entity-types\",\"instructions\",\"tone\",\"density\"]},\"value\":{\"description\":\"The \
   user's own input, shown \
   verbatim.\",\"type\":\"string\"}},\"required\":[\"label\",\"value\"]}}},\"required\":[\"percentage\"]},\"JobProgressAnalyzing\":{\"description\":\"Analyzing \
   the \
   content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing\"]}},\"required\":[\"code\"]},\"JobProgressAnalyzingTags\":{\"description\":\"Analyzing \
   the content against the tag \
   schema.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing-tags\"]}},\"required\":[\"code\"]},\"JobProgressCompleteCreated\":{\"description\":\"Terminal \
   success \
   summary.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-created\"]},\"count\":{\"description\":\"How \
   many annotations were \
   created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\",\"description\":\"The \
   motivation of the job, and so of what it created. A client words it in its \
   own \
   language.\"}},\"required\":[\"code\",\"count\",\"motivation\"]},\"JobProgressCompleteGenerated\":{\"description\":\"Generation's \
   terminal success. Deliberately generic \226\128\148 the client already \
   holds the title it typed, and the outcome (name + resource link) travels on \
   job:complete, not on progress. `truncated` qualifies the completion: the \
   same bit `YieldJobDone.truncated` carries, so the two surfaces cannot \
   drift.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-generated\"]},\"truncated\":{\"description\":\"True \
   when the work stopped at its length limit: the resource is cut off, not \
   complete.\",\"type\":\"boolean\"}},\"required\":[\"code\",\"truncated\"]},\"JobProgressCreatingAnnotations\":{\"description\":\"Writing \
   detected annotations back to the \
   resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-annotations\"]},\"count\":{\"description\":\"How \
   many annotations are being \
   created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressCreatingResource\":{\"description\":\"Writing \
   the generated \
   resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-resource\"]}},\"required\":[\"code\"]},\"JobProgressCreatingTagAnnotations\":{\"description\":\"Writing \
   detected tag annotations back to the \
   resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-tag-annotations\"]},\"count\":{\"description\":\"How \
   many annotations are being \
   created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressDetectingEntities\":{\"description\":\"Entity \
   detection, one entity type at a \
   time.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"detecting-entities\"]},\"entityType\":{\"description\":\"Entity \
   type currently being \
   detected\",\"type\":\"string\"}},\"required\":[\"code\",\"entityType\"]},\"JobProgressGeneratingResource\":{\"description\":\"The \
   resource is being \
   generated.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"generating-resource\"]}},\"required\":[\"code\"]},\"JobProgressLoading\":{\"description\":\"Loading \
   the resource \
   content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"loading\"]}},\"required\":[\"code\"]},\"JobProgressMessage\":{\"description\":\"What \
   a running job is doing right now, as a code plus typed params \226\128\148 \
   never a prose sentence. The producer reports what happened; each client \
   renders it in the user's language (react-ui from its translations, the Go \
   launcher from its English map). One named schema per code, discriminated on \
   `code`, so generated clients get typed variants and copy-map completeness \
   is statically checkable. The vocabulary is every report Xynolog's worker \
   makes (contract/WORKER-SERVICE.md, D16 to D19, Y8 and W11); extending it \
   means adding a named variant here and copy in every client, gated by the \
   locale-completeness \
   check.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/JobProgressLoading\"},{\"$ref\":\"#/components/schemas/JobProgressAnalyzing\"},{\"$ref\":\"#/components/schemas/JobProgressAnalyzingTags\"},{\"$ref\":\"#/components/schemas/JobProgressGeneratingResource\"},{\"$ref\":\"#/components/schemas/JobProgressCreatingResource\"},{\"$ref\":\"#/components/schemas/JobProgressCompleteGenerated\"},{\"$ref\":\"#/components/schemas/JobProgressDetectingEntities\"},{\"$ref\":\"#/components/schemas/JobProgressCreatingAnnotations\"},{\"$ref\":\"#/components/schemas/JobProgressCreatingTagAnnotations\"},{\"$ref\":\"#/components/schemas/JobProgressCompleteCreated\"}],\"discriminator\":{\"propertyName\":\"code\",\"mapping\":{\"loading\":\"#/components/schemas/JobProgressLoading\",\"analyzing\":\"#/components/schemas/JobProgressAnalyzing\",\"analyzing-tags\":\"#/components/schemas/JobProgressAnalyzingTags\",\"generating-resource\":\"#/components/schemas/JobProgressGeneratingResource\",\"creating-resource\":\"#/components/schemas/JobProgressCreatingResource\",\"complete-generated\":\"#/components/schemas/JobProgressCompleteGenerated\",\"detecting-entities\":\"#/components/schemas/JobProgressDetectingEntities\",\"creating-annotations\":\"#/components/schemas/JobProgressCreatingAnnotations\",\"creating-tag-annotations\":\"#/components/schemas/JobProgressCreatingTagAnnotations\",\"complete-created\":\"#/components/schemas/JobProgressCompleteCreated\"}}},\"JobQueuedEvent\":{\"description\":\"What \
   wakes workers for a pending job: sent when the job is created and again at \
   each tick while it waits. It carries the job description less the job's \
   input, so that a party deciding whether to claim reads here what its claim \
   would be matched against. It is no offer of this job: a claim is answered \
   with the next pending job it \
   matches.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobQueuedEvent\"},{\"$ref\":\"#/components/schemas/YieldJobQueuedEvent\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/components/schemas/MarkJobQueuedEvent\",\"yield\":\"#/components/schemas/YieldJobQueuedEvent\"}}},\"JobRecord\":{\"description\":\"One \
   job as the queue stores it: the job, and when it last showed life. The \
   dead-worker sweep reads `lastProgressAt`: a running job whose worker has \
   reported nothing for the configured interval is presumed dead. Where the \
   queue keeps these records is the job storage layout, \
   definitions/tables/jobs/storage.ml.\",\"type\":\"object\",\"properties\":{\"job\":{\"$ref\":\"#/components/schemas/Job\"},\"lastProgressAt\":{\"description\":\"When \
   the job was created, claimed, checkpointed or last reported progress, as an \
   ISO 8601 \
   timestamp.\",\"type\":\"string\"}},\"required\":[\"job\",\"lastProgressAt\"],\"additionalProperties\":false},\"JobReportProgressCommand\":{\"description\":\"Command \
   to report progress on a \
   job\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI attach progress \
   visuals to a specific annotation (e.g. a reference whose generation is \
   running).\"},\"percentage\":{\"type\":\"number\"},\"progress\":{\"$ref\":\"#/components/schemas/JobProgress\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\",\"percentage\"]},\"JobResult\":{\"description\":\"What \
   a job reports when it concludes without failing: a `mark` job's counts, the \
   resource a `yield` job made or what became of the anchored text it was to \
   add, or a decline from any. A result has no discriminant of its own: the \
   job description beside it says which job it answers, and the four share no \
   member, so each is told from the others by what it alone \
   carries.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobDone\"},{\"$ref\":\"#/components/schemas/YieldJobDone\"},{\"$ref\":\"#/components/schemas/AnchoredTextJobDone\"},{\"$ref\":\"#/components/schemas/JobDeclined\"}]},\"JobRule\":{\"description\":\"A \
   rule by which the Steward asks for jobs, by its name in \
   definitions/tables/steward/rules.ml. `resource-text`: every resource that \
   is not archived has its \
   text.\",\"type\":\"string\",\"enum\":[\"resource-text\"]},\"JobRunning\":{\"description\":\"A \
   job a worker has claimed and not yet \
   concluded.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"running\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"},\"startedAt\":{\"description\":\"When \
   the claim that holds it was made, as an ISO 8601 \
   timestamp.\",\"type\":\"string\"},\"progress\":{\"$ref\":\"#/components/schemas/JobStoredProgress\"},\"cancelRequestedBy\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of the principal whose `job:cancel-requested` the dispatcher accepted \
   for this job, the first such: its worker is asked to stop. Absent while no \
   cancellation has been asked \
   for.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"startedAt\",\"progress\"],\"additionalProperties\":false},\"JobStartCommand\":{\"description\":\"Command \
   to start a \
   job\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"yields\":{\"$ref\":\"#/components/schemas/JobYield\",\"description\":\"What \
   the job yields. On a `yield` job, and on no \
   other.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Set for annotation-scoped jobs \
   like generation (from a specific reference). Unset for resource-scoped jobs \
   like bulk reference/tag/highlight \
   detection.\"},\"attempt\":{\"description\":\"Which attempt produced this \
   event, 1-based (a first run is 1). ALWAYS present: the queue re-runs a \
   failed job silently, so an operator reading progress or a terminal record \
   has no other way to tell a re-run from a first run \226\128\148 and \
   provider spend, already counted in xynolog_inference_tokens_total, cannot \
   be attributed to a repeated document without it. Stated rather than \
   inferred from absence, because 'attempt 1' is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"],\"oneOf\":[{\"properties\":{\"jobType\":{\"enum\":[\"mark\"]}},\"not\":{\"required\":[\"yields\"]}},{\"properties\":{\"jobType\":{\"enum\":[\"yield\"]}},\"required\":[\"yields\"]}]},\"JobStartedPayload\":{\"description\":\"Payload \
   for job:started domain \
   event\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"yields\":{\"$ref\":\"#/components/schemas/JobYield\",\"description\":\"What \
   the job yields. On a `yield` job, and on no \
   other.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when \
   applicable\"},\"totalSteps\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"jobId\",\"jobType\"],\"oneOf\":[{\"properties\":{\"jobType\":{\"enum\":[\"mark\"]}},\"not\":{\"required\":[\"yields\"]}},{\"properties\":{\"jobType\":{\"enum\":[\"yield\"]}},\"required\":[\"yields\"]}]},\"JobStatusRequest\":{\"description\":\"Request \
   to check the status of a \
   job\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"}},\"required\":[\"jobId\"]},\"JobStatusResult\":{\"description\":\"The \
   reply to `job:status-requested`: the job as the queue holds it, but that a \
   `yield` job's params are given without their \
   `context`.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/Job\"}},\"required\":[\"response\"]},\"JobStoredProgress\":{\"description\":\"A \
   running job's progress as the dispatcher stores it: the last JobProgress \
   its worker reported with `job:report-progress`, or an empty object before \
   the first \
   report.\",\"anyOf\":[{\"$ref\":\"#/components/schemas/JobProgress\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobStoredResult\":{\"description\":\"A \
   completed job's result as the dispatcher stores it: the result its worker \
   reported with `job:complete`, or an empty object when it reported \
   none.\",\"anyOf\":[{\"$ref\":\"#/components/schemas/JobResult\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobType\":{\"description\":\"What \
   a job does, as the verb that asks for it: `mark` annotates a resource, \
   `yield` makes one, or makes the anchored text of one. A job description is \
   its `jobType` and the parameters that verb takes; a `mark` job's parameters \
   state its motivation, and a `yield` job's what it \
   yields.\",\"type\":\"string\",\"enum\":[\"mark\",\"yield\"]},\"JobYield\":{\"description\":\"What \
   a `yield` job yields. `resource`: a new resource, made from a gathered \
   context. `anchored-text`: the text of a resource that is there, with the \
   place of each word, which is added to \
   it.\",\"type\":\"string\",\"enum\":[\"resource\",\"anchored-text\"]},\"KbDescription\":{\"description\":\"What \
   a knowledge base says about itself, answered by the Archivist from the \
   committed .xynolog/config.yaml and the working tree it holds. The only \
   source clients use for a knowledge base's name and \
   domain.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   committed project.name, or the knowledge base directory's name when it \
   commits no \
   .xynolog/config.yaml.\",\"type\":\"string\"},\"domain\":{\"description\":\"The \
   committed site.domain: the knowledge base's permanent identity. Its did is \
   'did:web:' + this domain (kbDid in @xynolog/core). It names WHICH knowledge \
   base this is, not which running copy: a local clone and a codespace of one \
   repo report the same domain, so use it to verify what you connected to, \
   never to select among copies. A knowledge base that commits no \
   .xynolog/config.yaml declares none, and is refused with \
   browse:kb-failed.\",\"type\":\"string\"},\"gitBranch\":{\"description\":\"The \
   working tree's current git branch. Absent when the knowledge base does not \
   sync git (`git.sync` in its committed .xynolog/config.yaml), and when its \
   tree is not a git \
   checkout.\",\"type\":\"string\"}},\"required\":[\"name\",\"domain\"]},\"KbDid\":{\"description\":\"A \
   knowledge base's DID: `did:web:` and its domain, whose parts `:` separates. \
   What a knowledge base reports of itself: the knowledge base a service's \
   health names, and the one a client connected to. It has one spelling. A \
   part is ASCII letters, digits, `.`, `-` and `_`, written as themselves, and \
   any other code point percent-encoded in upper case, but for `~`, which no \
   DID holds; and none is empty, `.` or `..`. So nothing that normalizes a URL \
   changes one, and two are the same knowledge base's only when they are the \
   same code \
   points.\",\"type\":\"string\",\"pattern\":\"^did:web(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+$\"},\"KbEndpoint\":{\"description\":\"How \
   a knowledge base is reached: a gateway over HTTP, or a knowledge base the \
   host process has loaded. Told apart by `kind`. Only what builds a \
   transport, or signs in at an issuer, reads \
   it.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/HttpEndpoint\"},{\"$ref\":\"#/components/schemas/LocalEndpoint\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"http\":\"#/components/schemas/HttpEndpoint\",\"local\":\"#/components/schemas/LocalEndpoint\"}}},\"KbIdentity\":{\"description\":\"A \
   knowledge base's committed identity (`project.name` and `site.domain` in \
   its .xynolog/config.yaml), as a service's document names the knowledge base \
   it serves. Its telemetry names it by its DID (`xynolog.kb`, \
   definitions/tables/service_telemetry/telemetry.ml).\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"Its \
   name. The gateway publishes it as its resource metadata's \
   `resource_name`.\",\"type\":\"string\",\"minLength\":1},\"domain\":{\"description\":\"Its \
   did:web domain: its permanent identity, the source of the audience its \
   tokens must carry, and the authority its people and agents are named \
   under.\",\"type\":\"string\",\"pattern\":\"^(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)*$\"}},\"required\":[\"name\",\"domain\"],\"additionalProperties\":false},\"KbRead\":{\"description\":\"When \
   a knowledge base last described itself, and what it said beyond its name. A \
   client shows it as current only while a session to the knowledge base is \
   live, and as of `at` \
   otherwise.\",\"type\":\"object\",\"properties\":{\"at\":{\"description\":\"When \
   the description \
   arrived.\",\"type\":\"string\",\"format\":\"date-time\"},\"gitBranch\":{\"description\":\"The \
   branch of the knowledge base's working tree then. Absent when the working \
   tree was not a git \
   checkout.\",\"type\":\"string\"}},\"required\":[\"at\"]},\"KbTarget\":{\"description\":\"Where \
   to connect to a knowledge base: an endpoint, and the labels a client keeps \
   of it. It carries no identity: which knowledge base answers at an address \
   is known only once it has been reached with a token and asked, so a target \
   is what every caller can build before then, and a session's whole input. A \
   client keeps it locally; it is never \
   sent.\",\"type\":\"object\",\"properties\":{\"id\":{\"description\":\"The \
   key the client stores a session's credentials under. Two sessions that \
   share one storage have two ids, or each overwrites the other's tokens. \
   Whoever builds the target chooses it; none is made \
   up.\",\"type\":\"string\"},\"label\":{\"description\":\"What a person reads \
   the knowledge base as. Once the knowledge base has described itself, its \
   own \
   name.\",\"type\":\"string\"},\"endpoint\":{\"$ref\":\"#/components/schemas/KbEndpoint\"}},\"required\":[\"id\",\"label\",\"endpoint\"]},\"KnowledgeBase\":{\"description\":\"A \
   registered knowledge base: a target, and what registering it took, the \
   identity the knowledge base reported of itself when it was reached (`did`) \
   among it. What a client's list of knowledge bases holds. A did says which \
   knowledge base, not which running copy: a clone and a codespace of one \
   repository are one knowledge base at two addresses and report one did. So \
   an entry is looked up by its endpoint, and its did is what an answer is \
   verified against; nothing selects by did. Its `label` and `lastRead` are \
   written only from an answer that carried its \
   did.\",\"allOf\":[{\"$ref\":\"#/components/schemas/KbTarget\"},{\"$ref\":\"#/components/schemas/NewKnowledgeBase\"}]},\"KnowledgeGraph\":{\"description\":\"Knowledge \
   graph gathered for an LLM context \226\128\148 a shared backbone in which \
   resources AND annotations are typed nodes, connected by typed (optionally \
   bidirectional) edges. The flat views the matcher and generation read, \
   KnowledgeGraphViews, are derived from these nodes and \
   edges.\",\"type\":\"object\",\"properties\":{\"nodes\":{\"type\":\"array\",\"items\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/GraphResourceNode\"},{\"$ref\":\"#/components/schemas/GraphAnnotationNode\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"resource\":\"#/components/schemas/GraphResourceNode\",\"annotation\":\"#/components/schemas/GraphAnnotationNode\"}}},\"maxItems\":500},\"edges\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"source\":{\"type\":\"string\"},\"target\":{\"type\":\"string\"},\"type\":{\"description\":\"Edge \
   kind: `annotation-of` (an annotation \226\134\146 the resource it lives \
   on), `cites` (a citing linking annotation \226\134\146 the focal resource), \
   or `link` (a resource \226\134\146 a resource it links \
   to)\",\"type\":\"string\"},\"bidirectional\":{\"description\":\"Whether the \
   connection goes both ways. Absent on a `link` edge found through what cites \
   a resource, which says nothing of the way \
   back\",\"type\":\"boolean\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"source\",\"target\",\"type\"]},\"maxItems\":1000},\"truncated\":{\"description\":\"Whether \
   one of the graph's bounds kept something within the depth asked for out of \
   it: the most nodes it holds, 500; the most edges, 1000; or, beyond the \
   first link out, the most resource nodes, 200. Present, and true, only \
   then\",\"type\":\"boolean\"}},\"required\":[\"nodes\",\"edges\"]},\"KnowledgeGraphViews\":{\"description\":\"The \
   flat views of a knowledge graph's main resource: what it is connected to, \
   which resources cite it, and the entity types of the other annotations on \
   it. No message carries them: each reader derives them from the graph, as \
   definitions/tables/librarian/derive_views_cases.ml \
   states.\",\"type\":\"object\",\"properties\":{\"connections\":{\"description\":\"One \
   for each edge from the main resource that is no citation, in the order of \
   the \
   edges.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/GraphConnection\"}},\"citedBy\":{\"description\":\"One \
   for each resource that cites the main resource, in the order of its first \
   citation.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/GraphCiter\"}},\"citedByCount\":{\"description\":\"How \
   many resources cite the main \
   resource.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"siblingEntityTypes\":{\"description\":\"The \
   entity types of the annotations on the main resource but the focal one, \
   each once, in the order they are first \
   stated.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"connections\",\"citedBy\",\"citedByCount\",\"siblingEntityTypes\"],\"additionalProperties\":false},\"LimitRefusal\":{\"description\":\"An \
   ErrorResponse that names, in `code`, the limit the request \
   met.\",\"allOf\":[{\"$ref\":\"#/components/schemas/ErrorResponse\"},{\"type\":\"object\",\"properties\":{\"code\":{\"description\":\"`streams`: \
   the principal already holds as many streams as its coefficient of \
   `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`: the principal's \
   emits have used its bucket, whose rate and burst are its coefficient of \
   `x-xynolog-limits.emitsPerPrincipal`, per gateway process. \
   `unanswered-requests`: the client already awaits as many replies as \
   `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway \
   holds as many queued bytes as it can. `refusal-rate`: the request's \
   credential was refused, and the requests its holder has had refused have \
   used their allowance; it answers only a request whose token has already \
   failed verification, so it says what a 401 says, and a client that can \
   renew its token renews it and sends the request again rather than waiting \
   (contract/TRANSPORT-CONTRACT.md \194\167 A refused \
   credential).\",\"type\":\"string\",\"enum\":[\"streams\",\"emit-rate\",\"unanswered-requests\",\"capacity\",\"refusal-rate\"]}},\"required\":[\"code\"]}]},\"LinkingJobParams\":{\"description\":\"What \
   a linking job takes: mentions of the named entity types are marked as \
   references, each unresolved until it is bound to a \
   resource.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"linking\"]},\"entityTypes\":{\"description\":\"The \
   entity types to find mentions of. Each is one the knowledge base \
   registers.\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},\"includeDescriptiveReferences\":{\"description\":\"Whether \
   a description that stands for an entity (\\\"the wily hero\\\") counts as a \
   mention of it, beside its \
   name.\",\"type\":\"boolean\"},\"language\":{\"description\":\"The language \
   the annotations' own text is written in. BCP \
   47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\",\"entityTypes\"],\"additionalProperties\":false},\"ListConversationsResponse\":{\"description\":\"One \
   page of the knowledge base's \
   conversations.\",\"type\":\"object\",\"properties\":{\"conversations\":{\"description\":\"The \
   conversation with the latest turn first, and by id where two were added to \
   at one \
   moment.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ConversationSummary\"}},\"total\":{\"description\":\"How \
   many conversations the request asks for in all, and not only on this \
   page.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
   many were passed over before this page, as the request \
   stated.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   limit the page was made \
   with.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"conversations\",\"total\",\"offset\",\"limit\"]},\"ListResourcesResponse\":{\"type\":\"object\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\"]},\"LocalEndpoint\":{\"description\":\"A \
   knowledge base the host process has loaded and reaches through a transport \
   with no \
   wire.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant: \
   the endpoint is in the host \
   process.\",\"type\":\"string\",\"enum\":[\"local\"]},\"kbId\":{\"description\":\"Which \
   loaded knowledge base, named by an id that means something to the host \
   process \
   alone.\",\"type\":\"string\"}},\"required\":[\"kind\",\"kbId\"]},\"LogFormat\":{\"description\":\"How \
   each log line is written to stdout \
   (definitions/tables/service_telemetry/log_lines.ml): `json`, one JSON \
   object per line; or `simple`, a line of words followed by any metadata as \
   JSON.\",\"type\":\"string\",\"enum\":[\"json\",\"simple\"]},\"LogLevel\":{\"description\":\"How \
   much a service logs: the least severe level it writes, from error, the most \
   severe, to \
   debug.\",\"type\":\"string\",\"enum\":[\"error\",\"warn\",\"info\",\"http\",\"debug\"]},\"MadeAs\":{\"description\":\"What \
   a resource was made as, when it was made for a conversation: a `message` of \
   one, or a text a model was given, its `instructions` or its \
   `tool-definitions`. It is the Archivist's word, written when the resource \
   is made, and names no conversation: which one points to the resource is in \
   the conversation's own \
   log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"MarkArchiveCommand\":{\"description\":\"Bus \
   command to archive a \
   resource.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"MarkCommitCommand\":{\"description\":\"Bus \
   command to persist a detection unit's annotations as one acknowledged \
   batch. It is answered only after every annotation is in the event log, so a \
   worker can gate unit completion on durability rather than on emission. The \
   batch is the unit: a partial commit is reported as a failure, and the \
   worker retries the whole unit, which is safe because annotation ids are \
   deterministic: content-addressed, so re-emitting one is a \
   no-op.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's capabilities (the \
   token's `roles`), injected by the /bus/emit gateway. Clients do not set \
   this. An emitter carrying the worker role must cite the job this batch \
   fulfils in `jobId`; the Stower refuses the batch \
   otherwise.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"instrument\":{\"description\":\"What \
   the emitter does this with, each thing by its name, when they say: a model, \
   an application, a pen. The knowledge base records it on each event this \
   command appends, beside the emitter's DID, as their own word. Unlike \
   `_userId`, which the gateway sets, nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this batch fulfils. Required when the emitter carries the worker role; \
   absent for self-initiated work (a person, or an agent acting on its own). \
   The knowledge base derives who requested these annotations from the cited \
   job's own events \226\128\148 the emitter never says who the work was \
   for.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   every annotation in this batch \
   targets.\"},\"annotations\":{\"description\":\"The unit's annotations, \
   already built with deterministic ids. Re-committing an identical batch is a \
   no-op rather than a \
   duplicate.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}}},\"required\":[\"resourceId\",\"annotations\"]},\"MarkCommitOk\":{\"description\":\"Durability \
   acknowledgement for a mark:commit batch: every annotation named by the \
   command is in the event log at the moment this is \
   emitted.\",\"type\":\"object\",\"properties\":{\"response\":{\"description\":\"What \
   the commit \
   persisted.\",\"type\":\"object\",\"properties\":{\"persisted\":{\"description\":\"Annotations \
   the command named that are durable in the event log. Equals the batch size \
   on success, on a first commit and on a retry alike \226\128\148 the commit \
   appends only what the resource does not already hold and, of a job's batch, \
   what nobody has removed from it since the job was first assigned, so a \
   wholly-redundant retry has still succeeded and says so. Not an append \
   tally: a caller must never have to read a 0 as 'all \
   good'.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationIds\":{\"description\":\"Ids \
   the batch covers, whether appended now, already present, or removed since \
   the job was first \
   assigned.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AnnotationId\"}}},\"required\":[\"persisted\",\"annotationIds\"]}},\"required\":[\"response\"]},\"MarkCreateOk\":{\"description\":\"Success \
   reply after creating an annotation, matched to the originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/MarkCreateOkResponse\"}},\"required\":[\"response\"]},\"MarkCreateOkResponse\":{\"description\":\"The \
   created annotation's \
   identity.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"annotationId\"]},\"MarkCreateRequest\":{\"description\":\"Raw \
   annotation creation intent \226\128\148 bus handler assembles the W3C \
   annotation\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"request\":{\"$ref\":\"#/components/schemas/CreateAnnotationRequest\"},\"instrument\":{\"description\":\"What \
   the emitter does this with, each thing by its name, when they say: a model, \
   an application, a pen. The knowledge base records it on each event this \
   command appends, beside the emitter's DID, as their own word. Unlike \
   `_userId`, which the gateway sets, nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"resourceId\",\"request\"]},\"MarkDelegateTimeoutEvent\":{\"description\":\"The \
   payload of `mark:delegate-timeout`, a client-local signal: a delegated job \
   went silent past its deadline, with no progress, no completion and no \
   `job:fail`. A real job failure arrives as `job:fail` and never produces \
   this.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the job was delegated \
   for.\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"}},\"required\":[\"resourceId\",\"motivation\"]},\"MarkDeleteCommand\":{\"description\":\"Bus \
   command to delete an \
   annotation.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"annotationId\"]},\"MarkDeleteOk\":{\"description\":\"Success \
   reply after deleting an annotation, matched to the originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"description\":\"The \
   deleted annotation's \
   identity.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"annotationId\"]}},\"required\":[\"response\"]},\"MarkJobCompleteCommand\":{\"description\":\"A \
   `mark` job's worker says the job is complete, with what a `mark` job \
   reports.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"result\":{\"$ref\":\"#/components/schemas/MarkJobResult\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"MarkJobCreateCommand\":{\"description\":\"Create \
   a `mark` job: annotate one resource for one \
   motivation.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's roles, injected by the \
   gateway when it has any. Clients do not set \
   this.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource to \
   annotate.\"},\"params\":{\"$ref\":\"#/components/schemas/MarkJobParams\"}},\"required\":[\"jobType\",\"resourceId\",\"params\"],\"additionalProperties\":false},\"MarkJobDone\":{\"description\":\"What \
   a `mark` job reports when it has done its work, whatever its \
   motivation.\",\"type\":\"object\",\"properties\":{\"found\":{\"description\":\"How \
   many annotations were proposed, before any was checked against the \
   text.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"persisted\":{\"description\":\"What \
   the log holds: the annotations committed, after the ones that could not be \
   anchored were dropped and repeats were \
   collapsed.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"How \
   many of the proposed could not be anchored in the text. Absent means \
   none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"byCategory\":{\"description\":\"The \
   annotations persisted per category. A tagging job's; absent from every \
   other.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"underReportedPieces\":{\"description\":\"Total \
   floor-accepted under-reported pieces across the job's units. Absent means \
   none \226\128\148 the per-unit evidence rides the terminal progress frame's \
   completedItems; this keeps the result self-describing without the progress \
   stream.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"uncheckedPieces\":{\"description\":\"Pieces \
   whose yield was to be checked against a count and was not: the count \
   failed, was cut off, or answered no count. What they found was kept \
   unchecked. Absent means none: every piece that was to be checked was. A job \
   whose provider checks no yield has \
   none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"found\",\"persisted\"],\"additionalProperties\":false},\"MarkJobFilter\":{\"description\":\"`mark` \
   jobs of one \
   motivation.\",\"type\":\"object\",\"properties\":{\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"params\":{\"type\":\"object\",\"properties\":{\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"}},\"required\":[\"motivation\"],\"additionalProperties\":false}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false},\"MarkJobParams\":{\"description\":\"The \
   parameters of a `mark` job, told apart by `motivation`. Each motivation \
   takes its own parameters and no others: a parameter a job does not take is \
   refused where the job is \
   created.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/HighlightingJobParams\"},{\"$ref\":\"#/components/schemas/CommentingJobParams\"},{\"$ref\":\"#/components/schemas/AssessingJobParams\"},{\"$ref\":\"#/components/schemas/LinkingJobParams\"},{\"$ref\":\"#/components/schemas/TaggingJobParams\"}],\"discriminator\":{\"propertyName\":\"motivation\",\"mapping\":{\"highlighting\":\"#/components/schemas/HighlightingJobParams\",\"commenting\":\"#/components/schemas/CommentingJobParams\",\"assessing\":\"#/components/schemas/AssessingJobParams\",\"linking\":\"#/components/schemas/LinkingJobParams\",\"tagging\":\"#/components/schemas/TaggingJobParams\"}}},\"MarkJobQueuedEvent\":{\"description\":\"What \
   wakes workers for a pending `mark` job: its parameters as it was \
   created.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"params\":{\"$ref\":\"#/components/schemas/MarkJobParams\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"userId\",\"params\"]},\"MarkJobResult\":{\"description\":\"What \
   a `mark` job reports when it concludes without failing: its counts, or a \
   decline. Neither names its kind: a decline is the one with \
   `declined`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobDone\"},{\"$ref\":\"#/components/schemas/JobDeclined\"}]},\"MarkNameConversationCommand\":{\"description\":\"Bus \
   command to name a conversation, in place of any name it \
   has.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"name\":{\"description\":\"What \
   the conversation is \
   called.\",\"type\":\"string\",\"minLength\":1},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"name\"]},\"MarkRequestedEvent\":{\"description\":\"Emitted \
   when the user requests a new mark (annotation) on a \
   resource\",\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   '@id' of the resource the mark belongs to (W3C target.source). Routes the \
   event to the right viewer/state unit when a host mounts many viewers on one \
   session.\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"One \
   or more W3C \
   selectors\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"}},\"required\":[\"source\",\"selector\",\"motivation\"]},\"MarkSubmitEvent\":{\"description\":\"Emitted \
   when a mark is submitted with its annotation \
   body\",\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   '@id' of the resource the mark belongs to (W3C target.source). Routes the \
   submit to the state unit bound to that resource \226\128\148 without it, N \
   mounted units each create the annotation (N copies on N \
   resources).\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"One \
   or more W3C \
   selectors\"},\"body\":{\"$ref\":\"#/components/schemas/AnnotationBodies\",\"description\":\"Optional \
   body. Omit for annotations whose motivation alone is meaningful (e.g. \
   highlighting) or whose user-supplied content is empty (e.g. an assessing \
   annotation saved without comment text). Shape matches \
   Annotation.body.\"}},\"required\":[\"source\",\"motivation\",\"selector\"]},\"MarkUnarchiveCommand\":{\"description\":\"Bus \
   command to unarchive a previously archived \
   resource.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"MarkUpdateBodyCommand\":{\"description\":\"Bus \
   command to update an annotation's body with patch \
   operations.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/BodyOperation\"}}},\"required\":[\"annotationId\",\"resourceId\",\"operations\"]},\"MarkUpdateEntityTypesCommand\":{\"description\":\"Bus \
   command to replace the entity types on a \
   resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"currentEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"updatedEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"resourceId\",\"currentEntityTypes\",\"updatedEntityTypes\"]},\"MatchResourcesRequest\":{\"description\":\"Request \
   to search the knowledge base's resources by text. The Librarian answers: it \
   matches the text lexically, and when nothing matches, by \
   meaning.\",\"type\":\"object\",\"properties\":{\"search\":{\"description\":\"The \
   text to search \
   for.\",\"type\":\"string\"},\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"offset\":{\"description\":\"How \
   many of the resources the search finds are passed over before the page \
   begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   most resources a page \
   has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":200}},\"required\":[\"search\"]},\"MatchResourcesResponse\":{\"description\":\"One \
   page of the resources a text search found, and which kind of answer it \
   is.\",\"type\":\"object\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"}},\"total\":{\"description\":\"How \
   many resources the search found in all, and not only on this \
   page.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
   many of the resources the search found were passed over before this page, \
   as the request \
   stated.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   limit the search was made \
   with.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"matchKind\":{\"description\":\"What \
   kind of answer this is: 'lexical' \226\128\148 the resources matched the \
   query text; 'semantic' \226\128\148 no lexical match existed, and these \
   resources discuss the query per the vector index. Required so every \
   producer labels its answer; a UI can render semantic results as a different \
   kind of page ('no title matches, but these documents discuss \
   it').\",\"type\":\"string\",\"enum\":[\"lexical\",\"semantic\"]}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\",\"matchKind\"]},\"MatchResourcesResult\":{\"description\":\"Result \
   of searching resources by \
   text\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/MatchResourcesResponse\"}},\"required\":[\"response\"]},\"MatchSearchFailed\":{\"description\":\"The \
   payload of `match:search-failed`: a CommandError that names the reference \
   whose candidates could not be searched \
   for.\",\"allOf\":[{\"$ref\":\"#/components/schemas/CommandError\"},{\"type\":\"object\",\"properties\":{\"referenceId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   reference the search was asked \
   for.\"}},\"required\":[\"referenceId\"]}]},\"MatchSearchRequest\":{\"description\":\"Request \
   payload sent on the match:search-request bus channel to find candidate \
   matches.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   ID the reference annotation belongs to. Used to scope result events on the \
   EventBus so the events-stream delivers them to participants viewing this \
   resource.\"},\"referenceId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   ID of the reference to search candidates \
   for\"},\"context\":{\"$ref\":\"#/components/schemas/GatheredContext\",\"description\":\"Gathered \
   context for the reference \
   annotation\"},\"limit\":{\"description\":\"Maximum number of candidate \
   results to \
   return\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200},\"useSemanticScoring\":{\"description\":\"Enable \
   semantic similarity scoring in addition to keyword \
   matching\",\"type\":\"boolean\",\"default\":true}},\"required\":[\"resourceId\",\"referenceId\",\"context\"]},\"MatchSearchResult\":{\"description\":\"Search \
   results payload emitted on match:search-results SSE \
   channel.\",\"type\":\"object\",\"properties\":{\"referenceId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"response\":{\"description\":\"The \
   scored candidates, best \
   first.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ScoredResource\"}}},\"required\":[\"referenceId\",\"response\"]},\"MediaTokenRequest\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource whose file the token opens.\"},\"checksum\":{\"description\":\"The \
   one file of it that the token opens: the `checksum` of its Representation. \
   Whether the resource has it is not looked \
   up.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"resourceId\",\"checksum\"]},\"MediaTokenResponse\":{\"type\":\"object\",\"properties\":{\"token\":{\"description\":\"The \
   media token, for the `token` query parameter of `GET /api/resources/{id}`, \
   beside the `checksum` it was asked \
   for.\",\"type\":\"string\"},\"expiresInSeconds\":{\"description\":\"How \
   long the token is good for, from when it was minted: its `exp` less its \
   `iat`.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"token\",\"expiresInSeconds\"]},\"MessageUpload\":{\"description\":\"The \
   multipart upload of a turn with its message. A client sends it to the \
   gateway's `PUT /conversations/{conversationId}/turns/{turnId}`, which \
   forwards it untouched to the Archivist's route of the same path. The \
   Archivist makes the message a resource, chooses where its file goes, and \
   adds the turn. The two ids of the path name the turn, so an upload sent \
   again under them is the same \
   one.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   message's name, as its resource has it. The first turn's is the \
   conversation's title until the conversation is \
   named.\",\"type\":\"string\",\"minLength\":1},\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   message's bytes, as the part carries \
   them.\"},\"format\":{\"description\":\"Media type of the message (e.g. \
   text/markdown)\",\"type\":\"string\"},\"priorTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"},\"instrument\":{\"description\":\"What the message was written \
   with, when the uploader says: a JSON-stringified array of Instrument, never \
   empty. The knowledge base records it on the event that makes the resource \
   and on the one that adds the turn, as the uploader's own \
   word.\",\"type\":\"string\"}},\"required\":[\"name\",\"file\",\"format\"]},\"Motivation\":{\"description\":\"Xynolog-supported \
   W3C Web Annotation motivations - \
   https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"NewKnowledgeBase\":{\"description\":\"What \
   registering a knowledge base takes: everything a registered one holds but \
   its id, which the client's list makes. It has a did, because registering \
   follows a sign-in: the knowledge base has already said what it \
   is.\",\"type\":\"object\",\"properties\":{\"label\":{\"description\":\"What \
   a person reads the knowledge base as. Once the knowledge base has described \
   itself, its own \
   name.\",\"type\":\"string\"},\"endpoint\":{\"$ref\":\"#/components/schemas/KbEndpoint\"},\"did\":{\"$ref\":\"#/components/schemas/KbDid\",\"description\":\"The \
   did the knowledge base reported of \
   itself.\"},\"lastRead\":{\"$ref\":\"#/components/schemas/KbRead\",\"description\":\"The \
   last time the knowledge base described itself. Absent until it has, in an \
   answer that carried this entry's \
   did.\"}},\"required\":[\"label\",\"endpoint\",\"did\"]},\"OcrConfidence\":{\"description\":\"How \
   well an OCR engine read the \
   pixels.\",\"type\":\"object\",\"properties\":{\"mean\":{\"description\":\"Mean \
   per-word confidence, \
   0-100.\",\"type\":\"number\"},\"lowConfidenceWords\":{\"description\":\"Words \
   the engine was unsure \
   of.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"totalWords\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"mean\",\"lowConfidenceWords\",\"totalWords\"]},\"OneOrMoreAgents\":{\"description\":\"One \
   Agent, or a non-empty list of them: the parties PROV-O and the Web \
   Annotation model let a resource or an annotation name in one place, as one \
   agent or \
   several.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
   string, or a non-empty list of them: a JSON-LD term that may take one value \
   or \
   several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
   URI, or a non-empty list of them: a JSON-LD term that may name one resource \
   or \
   several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
   the address a resource came from was learned, in the word of whoever \
   yielded the resource. 'given': the application the content was in handed \
   the address over with it. 'read': the address was looked for, as in the \
   page a browser had in front, so it may be the wrong one. 'stated': a person \
   typed the address, or corrected it. Never defaulted: an address whose \
   learning is not known is not \
   recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"PageAnchoredText\":{\"description\":\"What \
   the bytes of an anchored text are, as JSON, where its words have places on \
   pages: the text with each word's place, the words packed in lines, or a \
   decline naming why there is no text. \
   definitions/tables/text/unpack_cases.ml states the ExtractionOutcome each \
   unpacks to, and what is refused that no schema can \
   state.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/PageAnchoredTextExtracted\"},{\"$ref\":\"#/components/schemas/PageAnchoredTextDeclined\"}]},\"PageAnchoredTextDeclined\":{\"description\":\"A \
   decline: the content was read, and gave no \
   text.\",\"type\":\"object\",\"properties\":{\"declined\":{\"$ref\":\"#/components/schemas/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"declined\"],\"additionalProperties\":false},\"PageAnchoredTextExtracted\":{\"description\":\"A \
   text, where each of its words is on the pages, and how the text was \
   read.\",\"type\":\"object\",\"properties\":{\"text\":{\"description\":\"Reading-order \
   text of the whole \
   resource.\",\"type\":\"string\"},\"lines\":{\"description\":\"Where each \
   word of `text` is, line by line. The words of a line are packed under what \
   they share, and a line's place in the list says nothing of its place in the \
   text.\",\"type\":\"array\",\"items\":{\"description\":\"Words that share a \
   page, a baseline and a \
   height.\",\"type\":\"object\",\"properties\":{\"p\":{\"description\":\"The \
   page, counted from \
   1.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"y\":{\"description\":\"The \
   words' vertical position in PDF points, from the bottom of the \
   page.\",\"type\":\"number\"},\"h\":{\"description\":\"The words' height in \
   PDF points.\",\"type\":\"number\"},\"words\":{\"description\":\"Each word \
   as `[x, width, start, end]`: its horizontal position and width in PDF \
   points, and the offsets of its text in `text`, which are whole numbers of \
   Unicode code points from the start of \
   `text`.\",\"type\":\"array\",\"items\":{\"type\":\"array\",\"items\":{\"type\":\"number\"},\"minItems\":4,\"maxItems\":4}}},\"required\":[\"p\",\"y\",\"h\",\"words\"],\"additionalProperties\":false}},\"method\":{\"$ref\":\"#/components/schemas/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/components/schemas/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/components/schemas/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"description\":\"1-indexed pages this extraction \
   could not read \226\128\148 present only for partially covered documents \
   (class \
   C).\",\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}},\"required\":[\"text\",\"lines\",\"method\"],\"additionalProperties\":false},\"PdfClass\":{\"description\":\"The \
   class a PDF is sorted into, which decides how its text is read. \
   definitions/tables/worker/extraction_cases.ml states what each class \
   is.\",\"type\":\"string\",\"enum\":[\"A\",\"B\",\"C\",\"D\",\"E\",\"F\",\"G\"]},\"PdfTextItem\":{\"description\":\"One \
   positioned text run. Coordinates are PDF points with the origin at the \
   bottom-left of the page, Y increasing upward; the flip to canvas pixels \
   happens in the \
   browser.\",\"type\":\"object\",\"properties\":{\"start\":{\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   inclusive.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   exclusive.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"page\":{\"description\":\"1-indexed \
   page \
   number.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"x\":{\"type\":\"number\"},\"y\":{\"type\":\"number\"},\"width\":{\"type\":\"number\"},\"height\":{\"type\":\"number\"}},\"required\":[\"start\",\"end\",\"page\",\"x\",\"y\",\"width\",\"height\"]},\"PersistedEventId\":{\"description\":\"`p-<scope>-<sequenceNumber>` \
   \226\128\148 the id of a persisted event delivered on a scoped \
   subscription. Resumable: send it back as that scope's `lastEventId`. Stable \
   across connections, so a client dedups by \
   it.\",\"type\":\"string\",\"pattern\":\"^p-.+-[0-9]+$\"},\"PrincipalDid\":{\"description\":\"A \
   principal's DID, a person's or an agent's: `did:web:`, the domain of the \
   knowledge base that named them, `:users:` or `:agents:`, and their subject, \
   percent-encoded. It is as the gateway writes it \
   (definitions/tables/principals/cases.ml), so it has one spelling, and a \
   link that ends in one has one too. A `UserId` is any DID that did \
   something, and a knowledge base's own is one of those; this is the DID of \
   somebody it has a log \
   of.\",\"type\":\"string\",\"pattern\":\"^did:web(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*$\"},\"PrincipalProfileCommand\":{\"description\":\"Bus \
   command saying what a principal is called. The gateway publishes it when a \
   principal ACTS, carrying the display name it just verified on its token, a \
   person's or an agent's. Nobody else may emit it, so a profile is its \
   issuer's word and never its owner's own. The Stower persists it as \
   principal:profiled, and only when the name differs from the latest one \
   recorded for that DID \226\128\148 so the log holds one line per name a \
   principal has had, not one per act. A name is a fact ABOUT an identity, \
   never part of the record of an act: no artifact carries it, and readers \
   resolve it from the profiles projection. Published for a person and for an \
   agent alike; never for a request that merely \
   reads.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   principal's DID, injected by the /bus/emit gateway from the verified token. \
   Clients do not set this.\"},\"name\":{\"description\":\"The display name: \
   the issuer's `name` claim, as verified on the token that carried an act. A \
   token with no name produces no command: the issuer is where a principal's \
   name is set, and the name last recorded \
   stays.\",\"type\":\"string\"}},\"required\":[\"name\"]},\"PrincipalProfiledPayload\":{\"description\":\"Payload \
   for principal:profiled \226\128\148 what this principal is called, as the \
   issuer's verified `name` claim said, recorded once per change in that \
   principal's own stream. The event's `userId` is the principal's DID; this \
   payload is the fact about it. Provenance never reads it: every artifact \
   joins on the DID alone, and this is projected into profiles.json for \
   readers to resolve against. Two lines for one DID mean the name changed, \
   and the timestamps say when \226\128\148 which is why no artifact ever had \
   to freeze a \
   copy.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   display name as of this event: the issuer's verified `name` \
   claim.\",\"type\":\"string\"}},\"required\":[\"name\"]},\"Profile\":{\"description\":\"What \
   a principal is called, and since when: the profile its latest \
   `principal:profiled` event \
   gives.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   name its issuer last gave \
   it.\",\"type\":\"string\"},\"since\":{\"description\":\"The timestamp of \
   the event that gave \
   it.\",\"type\":\"string\"}},\"required\":[\"name\",\"since\"],\"additionalProperties\":false},\"ProfilesProjection\":{\"description\":\"What \
   the principals of a knowledge base are called: the file \
   `projections/profiles.json` under the state directory, the sum of the \
   `principal:profiled` events. The Archivist writes it, and reads it to name \
   the principals a reply mentions. Written as JSON indented by two \
   spaces.\",\"type\":\"object\",\"properties\":{\"profiles\":{\"description\":\"Each \
   principal's current profile, keyed by its DID, in the order of the DIDs' \
   bytes, whatever order their streams were read \
   in.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/Profile\"}}},\"required\":[\"profiles\"],\"additionalProperties\":false},\"ProtectedResourceMetadata\":{\"description\":\"OAuth \
   2.0 Protected Resource Metadata (RFC 9728): which authorization server this \
   knowledge base trusts, served at /.well-known/oauth-protected-resource so a \
   client \226\128\148 a desktop app, an MCP client \226\128\148 learns where \
   to send a user to sign in without configuration. A 401 from any protected \
   route points here in its WWW-Authenticate \
   challenge.\",\"type\":\"object\",\"properties\":{\"resource\":{\"description\":\"This \
   knowledge base's resource identifier: its did:web identity resolved to an \
   https URL (did:web:example.github.io:my-kb identifies \
   https://example.github.io/my-kb). This is the exact value a token's aud \
   claim must carry. It is an identifier, not an address \226\128\148 nothing \
   dereferences it, and a knowledge base reached over http in local \
   development still names itself by the https form, which is what makes the \
   value stable across every host, port and proxy it is reached \
   through.\",\"type\":\"string\"},\"authorization_servers\":{\"description\":\"Issuer \
   identifiers whose tokens this resource accepts \226\128\148 the configured \
   identity \
   issuer.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"bearer_methods_supported\":{\"description\":\"How \
   a bearer token reaches this resource: the Authorization header \
   only.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"header\"]}},\"resource_name\":{\"description\":\"The \
   knowledge base's name, for a client's sign-in \
   prompt.\",\"type\":\"string\"}},\"required\":[\"resource\",\"authorization_servers\",\"bearer_methods_supported\"],\"additionalProperties\":false},\"ReplyEventId\":{\"description\":\"`e-<channel>:<correlationId>` \
   \226\128\148 the id of a frame that carries a correlationId. Deterministic: \
   the same reply has the same id on every connection, so a copy arriving on \
   two connections (a reconnect overlap, or a replay of a retained reply) \
   dedups. Never a resumption \
   watermark.\",\"type\":\"string\",\"pattern\":\"^e-[^:]+:[^:]+:.+$\"},\"Representation\":{\"description\":\"A \
   specific, byte-addressable rendition of a resource \
   (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
   ID for this \
   representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/components/schemas/OneOrMoreStrings\",\"description\":\"Type(s), \
   e.g., schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
   type (e.g., text/markdown, \
   image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
   URI identifying where this rendition's bytes live. Only file:// is \
   supported (e.g. file://docs/overview.md). The single home of the storage \
   location: maintained across moves (yield:moved relocates it), absent when \
   the rendition has no stored \
   bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
   of the payload in \
   bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
   SHA-256 of the bytes, as 64 lower-case hexadecimal digits with nothing \
   before them. Whatever compares the checksums of two representations \
   compares this \
   text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
   encoding if \
   applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF BCP \
   47 language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
   (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
   (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
   (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/components/schemas/OneOrMoreUris\",\"description\":\"Profile/shape \
   the bytes conform to (e.g., a JSON profile or SVG \
   profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
   this rendition is for. `display`: what a reader shows and annotations \
   attach to, the resource's content; a resource has one. `source`: what the \
   display was made from, in the form it is edited in (a drawing beside its \
   picture, Markdown beside its PDF). `thumbnail`, `preview`, `optimized`: the \
   display made smaller or quicker to show. `anchored-text`: the content's \
   words and where each is. `other`: none of these. Where a rendition came \
   from is not said \
   here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
   checksum of the content an anchored text was read from, as its upload \
   states. A resource shows the text of its display's present bytes alone. An \
   event that adds one may be of a text read from content the resource had \
   before: where this is not the display's `checksum`, the text is not what \
   the display says. No other rendition has \
   it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   added this rendition to the resource: the verified sender of the upload, a \
   person or software alike. Never accepted from an uploader. The display has \
   none: the resource's `generator` made it. A rendition read from the graph, \
   as a search's may be, does not carry \
   it.\"},\"instrument\":{\"description\":\"What this rendition was made with, \
   each thing by its name, as the upload or command that gave its bytes \
   states: their own word, which nothing checks. New bytes for a resource's \
   display are a new rendition, so the display carries what they were made \
   with, or nothing where nothing was stated. A rendition read from the graph, \
   as a search's may be, does not carry \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"mediaType\"],\"additionalProperties\":true},\"RepresentationAddedPayload\":{\"description\":\"Payload \
   for yield:representation-added domain \
   event\",\"type\":\"object\",\"properties\":{\"representation\":{\"$ref\":\"#/components/schemas/Representation\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job an anchored text was added for, as its upload cited it. Absent where it \
   cited none, and for any other \
   file.\"}},\"required\":[\"representation\"]},\"RepresentationFields\":{\"description\":\"What \
   an upload states of a file it adds to a resource beside its \
   display.\",\"type\":\"object\",\"properties\":{\"format\":{\"description\":\"Media \
   type of the file (e.g. application/pdf, image/png): one the media-type \
   registry \
   has.\",\"type\":\"string\"},\"rel\":{\"$ref\":\"#/components/schemas/AddedRepresentationRole\"},\"storageUri\":{\"description\":\"Where \
   the file goes in the working tree (file://...). No part of its path begins \
   with a `.`, unless it is `.` alone. No other file is there, and no resource \
   holds one there, by whatever name of the place, though the file be \
   gone.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF BCP 47 \
   language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"instrument\":{\"description\":\"What this \
   file was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   adds the file, as the uploader's own word, and the representation shows it. \
   The display, and each other file, says its \
   own.\",\"type\":\"string\"}},\"required\":[\"format\",\"rel\",\"storageUri\"]},\"RepresentationRemovedPayload\":{\"description\":\"Payload \
   for yield:representation-removed domain \
   event\",\"type\":\"object\",\"properties\":{\"checksum\":{\"description\":\"Checksum \
   of the representation to \
   remove\",\"type\":\"string\"}},\"required\":[\"checksum\"]},\"RepresentationUpload\":{\"description\":\"The \
   multipart upload that adds a representation to a resource: the file, and \
   its RepresentationFields. A client sends it to the gateway's `POST \
   /resources/{id}/representations`; the gateway forwards it untouched to the \
   Archivist's, which stores the bytes and records the \
   representation.\",\"allOf\":[{\"$ref\":\"#/components/schemas/RepresentationFields\"},{\"type\":\"object\",\"properties\":{\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"}},\"required\":[\"file\"]}]},\"ResourceAnnotations\":{\"description\":\"The \
   annotations on one resource, as its materialized view holds \
   them.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotations\":{\"description\":\"Each \
   annotation as the `mark:added` event that recorded it carried it, with the \
   body changes recorded since applied. In the order they were first \
   recorded.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}},\"version\":{\"description\":\"How \
   many of the resource's events the view has \
   applied.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"updatedAt\":{\"description\":\"The \
   timestamp of the last event applied; the empty string before \
   any.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"annotations\",\"version\",\"updatedAt\"],\"additionalProperties\":false},\"ResourceArchivedPayload\":{\"description\":\"Payload \
   for mark:archived domain \
   event\",\"type\":\"object\",\"properties\":{\"reason\":{\"type\":\"string\"}}},\"ResourceAtChecksum\":{\"description\":\"A \
   resource, and the content it had when it was pointed to: the checksum of \
   its display, as the Archivist read it from its \
   record.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"contentChecksum\":{\"description\":\"SHA-256 \
   of the \
   content\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"contentChecksum\"],\"additionalProperties\":false},\"ResourceClonedPayload\":{\"description\":\"Payload \
   for yield:cloned domain \
   event\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"contentChecksum\":{\"type\":\"string\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"storageUri\":{\"description\":\"Where \
   the clone's bytes are, on the resource's display Representation \
   \226\128\148 the same single home `yield:created` writes \
   to.\",\"type\":\"string\"},\"parentResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"language\":{\"type\":\"string\"},\"generator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   made the clone: its verified emitter, a person or software alike. Set by \
   the knowledge base at write time, never sent by the \
   emitter.\"},\"creator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   asked for the clone. A clone fulfils no job, so this is its emitter, as \
   `generator` is. Set by the knowledge base at write time, never sent by the \
   emitter.\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo, derived at write time: the cloner alone. The value the \
   resource view \
   carries.\"}},\"required\":[\"name\",\"format\",\"contentChecksum\",\"parentResourceId\",\"generator\",\"creator\",\"wasAttributedTo\"]},\"ResourceCreatedPayload\":{\"description\":\"Payload \
   for yield:created domain \
   event\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"contentChecksum\":{\"description\":\"SHA-256 \
   of \
   content\",\"type\":\"string\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"storageUri\":{\"description\":\"The \
   creating instruction's URI, recorded on the event. Append-only, so this \
   value never changes \226\128\148 the LOCATION the projection serves is \
   maintained across moves and lives on the resource's display, relocated by \
   yield:moved. Optional: a resource may have no bytes. Working-tree URI, only \
   file:// is supported (e.g. \
   file://docs/overview.md).\",\"type\":\"string\"},\"language\":{\"type\":\"string\"},\"isDraft\":{\"type\":\"boolean\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this resource was made in fulfilment of, when its create cited one. A \
   write that cites the same job on this resource, by the one who made it, is \
   attributed to that job's requester: the `creator` \
   here.\"},\"generatedFrom\":{\"description\":\"What this resource was \
   generated from: the resource, and the annotation on it when the generation \
   was for one. The resource's descriptor names the resource as \
   `wasDerivedFrom`.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"resourceId\"]},\"generationPrompt\":{\"type\":\"string\"},\"originatedFrom\":{\"$ref\":\"#/components/schemas/ResourceOrigin\",\"description\":\"The \
   address this resource came from and how it was learned, as the create \
   stated them. The resource's descriptor carries the same. Absent when the \
   create stated \
   none.\"},\"madeAs\":{\"$ref\":\"#/components/schemas/MadeAs\",\"description\":\"What \
   this resource was made as, when it was made for a conversation. The \
   Archivist's own word, of an upload that only it may make one by: no other \
   command or upload carries it. Absent for any other \
   resource.\"},\"generator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   made this resource: the verified emitter of the create, a person or \
   software alike. Set by the knowledge base at write time, never sent by the \
   emitter.\"},\"creator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   requested this resource \226\128\148 derived by the knowledge base at write \
   time, never sent by the emitter. For a resource created in fulfilment of a \
   job, the requester recorded on that job's job:assigned; otherwise the \
   emitter \
   itself.\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo, derived at write time from `creator` and the executor: \
   both parties when they differ, one when they are the same. The value the \
   resource view carries; readers do not re-derive \
   it.\"}},\"required\":[\"name\",\"format\",\"contentChecksum\",\"generator\",\"creator\",\"wasAttributedTo\"]},\"ResourceDescriptor\":{\"description\":\"Metadata \
   about a resource (1:1 with its URI). JSON-LD subject is @id. Link to \
   concrete bytes via \
   representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
   context; URI, object, or array of \
   these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource being \
   described.\"},\"@type\":{\"$ref\":\"#/components/schemas/OneOrMoreStrings\",\"description\":\"Type(s) \
   of the resource (IRIs/CURIEs via \
   @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
   identifiers (e.g., DOI, \
   URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/components/schemas/OneOrMoreStrings\",\"description\":\"Topics \
   (IRIs or \
   strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
   references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
   PROV: the resource, or resources, this one was derived from, each by its \
   id\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"W3C \
   PROV \226\128\148 every party responsible for this resource, derived by the \
   knowledge base at creation from verified identities: `[requester, \
   generator]` for a resource a job made, collapsed to the one agent when the \
   requester made it. Never accepted from an \
   emitter.\"},\"generator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   made this resource (W3C Web Annotation model): the verified emitter of the \
   write that created it, a person or software alike. Never accepted from an \
   emitter. What the maker used is `instrument`. A descriptor read from the \
   graph, as a search's may be, does not carry \
   it.\"},\"instrument\":{\"description\":\"What the resource was made with, \
   each thing by its name, as the upload or command that made it states: its \
   maker's own word, which nothing checks. It says how the resource came to \
   be, so new content leaves it as it is; what the new content was made with \
   is on the resource's display. A clone's is its own, and never its source's. \
   A descriptor read from the record carries it when one was stated. One read \
   from the graph, as a search's may be, does not carry \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"conformsTo\":{\"$ref\":\"#/components/schemas/OneOrMoreUris\",\"description\":\"Profile/shape \
   URI this resource description conforms \
   to.\"},\"availableFormats\":{\"description\":\"Convenience set summarizing \
   media types across \
   representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
   or referenced byte-level renditions of this resource, each with its `rel`. \
   The one whose `rel` is `display` is the resource's \
   content.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
   Whether this resource is \
   archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
   Entity types for this \
   resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
   Whether this resource is a \
   draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/components/schemas/MadeAs\",\"description\":\"What \
   the resource was made as, when it was made for a conversation, as its \
   `yield:created` records it. Absent for any other: a clone of a message is a \
   document of its own, and a document a turn points to stays \
   one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Application-specific: \
   ID of annotation that triggered \
   generation\"},\"sourceResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Application-specific: \
   ID of source resource for \
   clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/components/schemas/ResourceOrigin\",\"description\":\"The \
   address this resource came from and how it was learned, as its \
   `yield:created` records them. It says how the resource came to be, so new \
   content leaves it as it is. A descriptor read from the record carries it \
   when one was stated. One read from the graph, as a search's may be, does \
   not carry it. A clone has none of its own; its source, `sourceResourceId`, \
   may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceErrorEvent\":{\"description\":\"A \
   client-local notice that a command on a resource failed, for a UI to show: \
   the payload of `mark:create-error`, `mark:delete-error` and \
   `bind:body-error`. Emitted by the caller that awaited the command, which \
   knows whose command failed on which resource. The `*-failed` wire replies \
   are correlation plumbing and are not for \
   this.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the command \
   addressed.\"},\"message\":{\"description\":\"Human-readable error \
   message.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"message\"]},\"ResourceId\":{\"description\":\"A \
   resource's id: a name, never the resource's URI or a path. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceMovedPayload\":{\"description\":\"Payload \
   for yield:moved domain \
   event\",\"type\":\"object\",\"properties\":{\"fromUri\":{\"description\":\"Previous \
   file:// URI: the `storageUri` of the representation that \
   moved.\",\"type\":\"string\"},\"toUri\":{\"description\":\"New file:// \
   URI\",\"type\":\"string\"}},\"required\":[\"fromUri\",\"toUri\"]},\"ResourceOrigin\":{\"description\":\"The \
   address a resource came from, and how that address was learned. A whole \
   page and a passage of it have the same one: nothing here says which the \
   resource is. It is the word of whoever yielded the resource: the knowledge \
   base records it and does not check \
   it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
   the content was: any absolute URI, a web page's (`https:`) or a mail \
   message's (`message:`) among them. A reader makes a link of it only when it \
   knows the scheme to be safe to \
   open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/components/schemas/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false},\"ResourceUnarchivedPayload\":{\"description\":\"Payload \
   for mark:unarchived domain event (empty \
   payload)\",\"type\":\"object\"},\"ResourceUpdatedPayload\":{\"description\":\"Payload \
   for yield:updated domain \
   event\",\"type\":\"object\",\"properties\":{\"contentChecksum\":{\"description\":\"SHA-256 \
   of new \
   content\",\"type\":\"string\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"contentChecksum\"]},\"ResourceUpload\":{\"description\":\"The \
   multipart upload that creates a resource. A client sends it to the \
   gateway's `POST /resources`; the gateway forwards it untouched to the \
   Archivist's `POST /resources`, which stores the bytes and records the \
   resource. One body, two hops. Who made the resource and who asked for it \
   are never sent: the knowledge base derives `generator`, `creator` and \
   `wasAttributedTo` from the verified uploader and the cited \
   job.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"Human-readable \
   resource \
   name\",\"type\":\"string\"},\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   bytes, as the part carries them: the resource's \
   display.\"},\"representation\":{\"description\":\"Further files of the \
   resource, a part each: its representations beside the display. Each is \
   stored and recorded as `POST /resources/{id}/representations` \
   does.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Binary\"}},\"representationFields\":{\"description\":\"What \
   the `representation` parts are: a JSON-stringified array of \
   RepresentationFields, one for each part, in the parts' order. Absent when \
   there is none.\",\"type\":\"string\"},\"format\":{\"description\":\"Media \
   type of the content (e.g. text/plain, text/markdown, \
   image/png)\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Where \
   the content lives (file://... for local). Required \226\128\148 the client \
   names the location; the server does not derive one. No part of its path \
   begins with a `.`, unless it is `.` alone. No other file is there, and no \
   resource holds one there, by whatever name of the place, though the file be \
   gone.\",\"type\":\"string\"},\"language\":{\"description\":\"ISO 639-1 \
   language \
   code\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"JSON-stringified \
   array of entity type \
   names\",\"type\":\"string\"},\"sourceAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   annotation the content was made for, when it was made for one. Nested into \
   generatedFrom.annotationId on the persisted \
   event.\"},\"sourceResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the content was made from, which that annotation is on. Nested \
   into generatedFrom.resourceId on the persisted \
   event.\"},\"generationPrompt\":{\"description\":\"What whoever made the \
   content was asked for, in the words they were asked \
   in.\",\"type\":\"string\"},\"originatedFrom\":{\"description\":\"The \
   address the content came from and how it was learned: a JSON-stringified \
   ResourceOrigin. Absent when the uploader knows \
   none.\",\"type\":\"string\"},\"instrument\":{\"description\":\"What the \
   content was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   creates the resource, as the uploader's own word. Each file of \
   `representation` states its own in \
   `representationFields`.\",\"type\":\"string\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this resource fulfils, when a worker is creating it. Forwarded onto \
   yield:create; the knowledge base derives who requested the resource from \
   the cited job's own events, and refuses a worker-role create that cites \
   none. Absent for a person's own \
   upload.\"},\"isDraft\":{\"description\":\"'true' or 'false' \226\128\148 \
   whether the resource is a \
   draft\",\"type\":\"string\"},\"cloneToken\":{\"description\":\"A clone \
   token from `yield:clone-token-requested`. With it, the resource is created \
   as a clone of the token's source, inheriting its entity types; `language`, \
   `entityTypes`, `originatedFrom`, `sourceAnnotationId`, `sourceResourceId` \
   and `generationPrompt` are then not read. `instrument` is: it says what the \
   clone was made \
   with.\",\"type\":\"string\"},\"archiveOriginal\":{\"description\":\"With \
   `cloneToken`: 'true' archives the source once the clone \
   exists.\",\"type\":\"string\"}},\"required\":[\"name\",\"file\",\"format\",\"storageUri\"]},\"ResourceView\":{\"description\":\"A \
   resource's materialized view: the file the Archivist writes at \
   `resources/<ab>/<cd>/<resourceId>.json` under the knowledge base's state \
   directory, and every reader of that file reads. It is what the resource's \
   events add up to, and is rebuilt from the event log whenever it is missing. \
   Written as JSON indented by two spaces, by writing a sibling temporary file \
   and renaming it onto the path, so a reader sees a whole document or \
   none.\",\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"annotations\":{\"$ref\":\"#/components/schemas/ResourceAnnotations\"},\"lastSequence\":{\"description\":\"The \
   sequence number of the last event applied. A graph read that follows a \
   write waits for the graph projection to reach \
   it.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resource\",\"annotations\",\"lastSequence\"],\"additionalProperties\":false},\"RunEnd\":{\"description\":\"How \
   a run ended without an answer: it `failed`, or somebody `stopped` it. A run \
   that answers is ended by its \
   turn.\",\"type\":\"string\",\"enum\":[\"failed\",\"stopped\"]},\"RunEndedPayload\":{\"description\":\"Payload \
   for conversation:run-ended domain event: a run ended without an \
   answer.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"outcome\":{\"$ref\":\"#/components/schemas/RunEnd\"},\"reason\":{\"description\":\"Why, \
   in words: a failure's message, or what cut the run off. Absent when there \
   is nothing to \
   say.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"conversationId\",\"runId\",\"outcome\"]},\"RunId\":{\"description\":\"The \
   id of a run of a model, which is its own within its conversation. 1 to 128 \
   of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
   and `-`. Whoever starts the run chooses \
   it.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"RunStartedPayload\":{\"description\":\"Payload \
   for conversation:run-started domain event: a model was given a conversation \
   to answer. With the texts it was given, the turns from the oldest it was \
   shown to the one it answers, and the calls and results of their runs, what \
   it read can be put together \
   again.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"answersTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn the run answers.\"},\"given\":{\"description\":\"Each text the model \
   was given beside the conversation, its instructions and its tool \
   definitions, in the order it was given them. Empty when it was given \
   none.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceAtChecksum\"}},\"shownFromTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   oldest turn whose message the model was shown: a turn on the way back from \
   the one it answers, or that \
   one.\"},\"callsShownFromTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   oldest turn from which on the model was also shown the tool calls and \
   results of the runs that made the messages it was shown. Absent when it was \
   shown \
   none.\"}},\"required\":[\"conversationId\",\"runId\",\"answersTurnId\",\"given\",\"shownFromTurnId\"]},\"ScoredResource\":{\"description\":\"A \
   resource returned by a search, carrying its relevance score and the reason \
   it \
   matched.\",\"allOf\":[{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},{\"type\":\"object\",\"properties\":{\"score\":{\"description\":\"Relevance \
   score assigned by the matcher; higher is a better \
   candidate.\",\"type\":\"number\"},\"matchReason\":{\"description\":\"Human-readable \
   reason for the \
   match.\",\"type\":\"string\"}}}]},\"Selector\":{\"description\":\"One W3C \
   selector: a way of finding a segment of a resource. Tell them apart by \
   `type`, which is required on each and \
   single-valued.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/TextPositionSelector\"},{\"$ref\":\"#/components/schemas/TextQuoteSelector\"},{\"$ref\":\"#/components/schemas/SvgSelector\"},{\"$ref\":\"#/components/schemas/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/components/schemas/TextPositionSelector\",\"TextQuoteSelector\":\"#/components/schemas/TextQuoteSelector\",\"SvgSelector\":\"#/components/schemas/SvgSelector\",\"FragmentSelector\":\"#/components/schemas/FragmentSelector\"}}},\"SemanticMatch\":{\"type\":\"object\",\"properties\":{\"text\":{\"description\":\"The \
   chunk text that \
   matched\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Source \
   resource ID\"},\"resourceName\":{\"description\":\"The source resource's \
   display name, resolved from its view at gather time. Required: a match card \
   must name its source, and corpus matches routinely come from outside the \
   graph neighborhood, so there is no node to borrow a name from. A match \
   whose source no longer resolves to a view is dropped by the producer rather \
   than served \
   nameless.\",\"type\":\"string\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Source \
   annotation ID, if the match is from an \
   annotation\"},\"score\":{\"description\":\"Cosine similarity score \
   (0-1)\",\"type\":\"number\"},\"entityTypes\":{\"description\":\"Entity \
   types on the matched \
   passage\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"machineRead\":{\"description\":\"True \
   when this passage's text was recognized from pixels (OCR of a scanned page) \
   rather than read from the document. Absent means read directly \226\128\148 \
   the common case \226\128\148 so the flag is only present where it changes \
   how the text should be trusted. It travels with the passage because a \
   consumer receives the chunk with no document attached and cannot recompute \
   how the text was \
   obtained.\",\"type\":\"boolean\"}},\"required\":[\"text\",\"resourceId\",\"resourceName\",\"score\"]},\"ServiceAddress\":{\"description\":\"The \
   host and port a service listens \
   at.\",\"type\":\"object\",\"properties\":{\"host\":{\"type\":\"string\",\"minLength\":1},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535}},\"required\":[\"host\",\"port\"],\"additionalProperties\":false},\"ServiceIdentity\":{\"description\":\"The \
   identity provider a service's account signs in at, by its \
   issuer.\",\"type\":\"object\",\"properties\":{\"issuer\":{\"description\":\"The \
   issuer URL, exactly as tokens carry it in \
   `iss`.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"issuer\"],\"additionalProperties\":false},\"SessionJoinedEvent\":{\"description\":\"A \
   participant opened a live connection to this KB \226\128\148 an SSE stream \
   on /bus/subscribe. Presence is CONNECTION lifecycle, not login: a token can \
   be minted and sit unused, so what this reports is that someone is WATCHING. \
   One person with two tabs produces two of these, which is why connectionId \
   is required \226\128\148 the DID alone cannot tell two connections apart, \
   and a consumer that counts DIDs will undercount \
   viewers.\",\"type\":\"object\",\"properties\":{\"participant\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the authenticated principal on that connection. A person or a software \
   agent \226\128\148 the bus does not \
   distinguish.\"},\"connectionId\":{\"description\":\"Identifies this \
   connection for its lifetime. The matching session:left carries the same \
   value.\",\"type\":\"string\"}},\"required\":[\"participant\",\"connectionId\"]},\"SessionLeftEvent\":{\"description\":\"A \
   participant's live connection to this KB ended \226\128\148 the SSE stream \
   aborted. Carries the same connectionId as the session:joined that opened \
   it, so a consumer tracking who is present can retire the right connection \
   rather than assuming one per \
   participant.\",\"type\":\"object\",\"properties\":{\"participant\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the authenticated principal on that \
   connection.\"},\"connectionId\":{\"description\":\"The connectionId \
   announced by the matching \
   session:joined.\",\"type\":\"string\"}},\"required\":[\"participant\",\"connectionId\"]},\"SettingsHoverDelayChangedEvent\":{\"description\":\"Emitted \
   when the hover delay setting \
   changes\",\"type\":\"object\",\"properties\":{\"hoverDelayMs\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"hoverDelayMs\"]},\"SettingsLocaleChangedEvent\":{\"description\":\"Emitted \
   when the UI locale setting \
   changes\",\"type\":\"object\",\"properties\":{\"locale\":{\"type\":\"string\"}},\"required\":[\"locale\"]},\"SettingsThemeChangedEvent\":{\"description\":\"Emitted \
   when the UI theme setting \
   changes\",\"type\":\"object\",\"properties\":{\"theme\":{\"type\":\"string\",\"enum\":[\"light\",\"dark\",\"system\"]}},\"required\":[\"theme\"]},\"SmeltSettled\":{\"description\":\"The \
   payload of `smelt:settled`: the Smelter's decision for one resource's \
   content, keyed by the checksum of the bytes it inspected. `indexed`: the \
   content is in the vector index. `skipped`: it declined, and `reason` says \
   why.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource whose content was \
   inspected.\"},\"contentChecksum\":{\"description\":\"The checksum of the \
   bytes \
   inspected.\",\"type\":\"string\"},\"outcome\":{\"type\":\"string\",\"enum\":[\"indexed\",\"skipped\"]},\"reason\":{\"description\":\"Why \
   the content was \
   skipped.\",\"type\":\"string\",\"enum\":[\"no-extractor\",\"empty\",\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"]}},\"required\":[\"resourceId\",\"contentChecksum\",\"outcome\"]},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource this body leads \
   to\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"The \
   part of `source` this body leads to, where it leads to a part: a generated \
   text's citation names the passage it cites so. Absent where it leads to the \
   resource as a \
   whole.\"},\"purpose\":{\"$ref\":\"#/components/schemas/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"}},\"required\":[\"type\",\"source\"]},\"StatusResponse\":{\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\"},\"version\":{\"type\":\"string\"},\"features\":{\"type\":\"object\",\"properties\":{\"semanticContent\":{\"type\":\"string\"},\"collaboration\":{\"type\":\"string\"}},\"required\":[\"semanticContent\",\"collaboration\"]},\"message\":{\"type\":\"string\"},\"authenticatedAs\":{\"type\":\"string\"}},\"required\":[\"status\",\"version\",\"features\",\"message\"]},\"StorageUriEntry\":{\"description\":\"One \
   entry of the storage-uri index: the file \
   `projections/storage-uri/<ab>/<cd>/<h>.json` under the state directory, \
   where `<h>` is the SHA-256 of `uri`, its UTF-8 bytes, in lowercase hex. It \
   answers which resource holds the file at a place in the working tree, as \
   its display or as another of its representations. Written as JSON indented \
   by two spaces, `uri` \
   first.\",\"type\":\"object\",\"properties\":{\"uri\":{\"description\":\"The \
   one URI of a path in the working tree: `file://` and the path from the \
   knowledge base's root, with no `/` before it and no empty or `.` part, \
   however the record spells \
   it.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"uri\",\"resourceId\"],\"additionalProperties\":false},\"StoredEventResponse\":{\"description\":\"A \
   persisted domain event with metadata. Flat shape \226\128\148 event fields \
   and metadata are \
   peers.\",\"type\":\"object\",\"properties\":{\"id\":{\"description\":\"Unique \
   event ID (UUID)\",\"type\":\"string\"},\"type\":{\"description\":\"Event \
   type (flow verb name, e.g. \
   mark:added)\",\"type\":\"string\"},\"timestamp\":{\"description\":\"When \
   the event \
   occurred\",\"type\":\"string\",\"format\":\"date-time\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the user who triggered the \
   event\"},\"instrument\":{\"description\":\"What the emitter did this with, \
   each thing by its name, as the command or upload that appended this event \
   states it: their own word, which nothing checks. Who they are, `userId`, is \
   verified. Absent when they stated nothing, and on an event no emitter's \
   command \
   appended.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource whose stream the event is in. Absent from an event of any other \
   stream.\"},\"version\":{\"description\":\"Event schema \
   version\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"payload\":{\"description\":\"Event-type-specific \
   payload\",\"type\":\"object\",\"additionalProperties\":true},\"metadata\":{\"$ref\":\"#/components/schemas/EventMetadata\"}},\"required\":[\"id\",\"type\",\"timestamp\",\"userId\",\"version\",\"payload\",\"metadata\"]},\"SupportedMediaType\":{\"description\":\"Base \
   MIME types (no parameters) admitted by Xynolog. Membership is the \
   create/yield gate \226\128\148 every member is storable, nameable, and \
   uploadable. What more the system can do with a type (render, annotate, \
   extract text, author) is curated per type in @xynolog/core's media-type \
   registry, which is keyed by this \
   enum.\",\"type\":\"string\",\"enum\":[\"text/plain\",\"text/markdown\",\"text/html\",\"text/css\",\"text/csv\",\"text/xml\",\"application/json\",\"application/xml\",\"application/yaml\",\"application/x-yaml\",\"application/pdf\",\"application/msword\",\"application/vnd.openxmlformats-officedocument.wordprocessingml.document\",\"application/vnd.ms-excel\",\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\",\"application/vnd.ms-powerpoint\",\"application/vnd.openxmlformats-officedocument.presentationml.presentation\",\"application/zip\",\"application/gzip\",\"application/x-tar\",\"application/x-7z-compressed\",\"application/octet-stream\",\"application/wasm\",\"image/png\",\"image/jpeg\",\"image/gif\",\"image/webp\",\"image/svg+xml\",\"image/bmp\",\"image/tiff\",\"image/x-icon\",\"application/vnd.apple.drawing\",\"application/vnd.xynolog.anchored-text+json\",\"video/mp4\",\"video/mpeg\",\"video/webm\",\"video/ogg\",\"video/quicktime\",\"video/x-msvideo\",\"audio/mpeg\",\"audio/wav\",\"audio/ogg\",\"audio/webm\",\"audio/aac\",\"audio/flac\",\"audio/mp4\",\"text/javascript\",\"application/javascript\",\"text/x-typescript\",\"application/typescript\",\"text/x-python\",\"text/x-java\",\"text/x-c\",\"text/x-c++\",\"text/x-csharp\",\"text/x-go\",\"text/x-rust\",\"text/x-ruby\",\"text/x-php\",\"text/x-swift\",\"text/x-kotlin\",\"text/x-shell\",\"font/woff\",\"font/woff2\",\"font/ttf\",\"font/otf\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
   markup defining the region (must include xmlns \
   attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TagCategory\":{\"description\":\"A \
   single category within a tag schema (e.g. 'Issue' in IRAC, 'distinguished' \
   in legal-citation-treatment). Each category carries methodology-bound \
   semantics: a name, a description, and examples used in the LLM \
   prompt.\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"description\":\"A \
   structural-analysis schema (e.g. legal-irac, scientific-imrad, \
   argument-toulmin). Defines a methodology framework as an id, name, \
   description, domain hint, and an ordered list of categories. KBs and their \
   skills register schemas with the runtime registry via \
   `frame.addTagSchema(...)` at session \
   start.\",\"type\":\"object\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"description\":\"Free-form \
   domain hint (e.g. 'legal', 'scientific', 'general'). Used in the LLM prompt \
   to tune the model's analysis voice. KB authors \
   choose.\",\"type\":\"string\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]},\"TagSchemaAddedPayload\":{\"description\":\"Payload \
   for frame:tag-schema-added domain event, in the vocabulary's stream: no \
   resourceId, and its fan-out is global to the \
   KB.\",\"type\":\"object\",\"properties\":{\"schema\":{\"$ref\":\"#/components/schemas/TagSchema\"}},\"required\":[\"schema\"]},\"TagSchemasProjection\":{\"description\":\"The \
   knowledge base's tag schemas: the file `projections/tagschemas.json` under \
   the state directory, the sum of the `frame:tag-schema-added` events. \
   Written as JSON indented by two \
   spaces.\",\"type\":\"object\",\"properties\":{\"tagSchemas\":{\"description\":\"Every \
   tag schema added, sorted by `id`. A schema added again under an `id` \
   replaces the one \
   held.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/TagSchema\"}}},\"required\":[\"tagSchemas\"],\"additionalProperties\":false},\"TaggingJobParams\":{\"description\":\"What \
   a tagging job takes: passages of the resource are marked with categories of \
   one tag \
   schema.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"tagging\"]},\"schemaId\":{\"description\":\"The \
   tag schema to tag by. It is one the knowledge base \
   registers.\",\"type\":\"string\",\"minLength\":1},\"categories\":{\"description\":\"The \
   categories of that schema to tag \
   with.\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},\"language\":{\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\",\"schemaId\",\"categories\"],\"additionalProperties\":false},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: where the selected text \
   starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: just past where the selected text \
   ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
   text content (e.g., entity type \
   name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/components/schemas/BodyPurpose\",\"description\":\"Why \
   this body is included\"},\"format\":{\"description\":\"MIME type (defaults \
   to text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
   47 language \
   tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"ToolArgument\":{\"description\":\"A \
   value within a tool call's arguments: any JSON, with no member, at any \
   depth, under a name a credential goes \
   by.\",\"type\":[\"object\",\"array\",\"string\",\"number\",\"boolean\",\"null\"],\"additionalProperties\":{\"$ref\":\"#/components/schemas/ToolArgument\"},\"propertyNames\":{\"not\":{\"enum\":[\"token\",\"cloneToken\",\"accessToken\",\"access_token\",\"refreshToken\",\"refresh_token\",\"apiKey\",\"api_key\",\"clientSecret\",\"client_secret\",\"secret\",\"password\",\"authorization\",\"Authorization\",\"x-api-key\",\"x-goog-api-key\"]}},\"items\":{\"$ref\":\"#/components/schemas/ToolArgument\"}},\"ToolArguments\":{\"description\":\"A \
   tool call's arguments, by name, as the model gave them, in no model API's \
   shape. A member under a name a credential goes by is refused, however deep \
   in them it is; a credential under any other name is recorded as any \
   argument \
   is.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/ToolArgument\"},\"propertyNames\":{\"not\":{\"enum\":[\"token\",\"cloneToken\",\"accessToken\",\"access_token\",\"refreshToken\",\"refresh_token\",\"apiKey\",\"api_key\",\"clientSecret\",\"client_secret\",\"secret\",\"password\",\"authorization\",\"Authorization\",\"x-api-key\",\"x-goog-api-key\"]}}},\"ToolCall\":{\"description\":\"A \
   model's call of a tool: which tool, and with \
   what.\",\"type\":\"object\",\"properties\":{\"callId\":{\"$ref\":\"#/components/schemas/CallId\"},\"tool\":{\"description\":\"The \
   tool's name, as the model was given \
   it.\",\"type\":\"string\",\"minLength\":1},\"arguments\":{\"$ref\":\"#/components/schemas/ToolArguments\"}},\"required\":[\"callId\",\"tool\",\"arguments\"],\"additionalProperties\":false},\"ToolCallMade\":{\"description\":\"A \
   tool call of a run, with what became of \
   it.\",\"type\":\"object\",\"properties\":{\"callId\":{\"$ref\":\"#/components/schemas/CallId\"},\"tool\":{\"description\":\"The \
   tool's name, as the model was given \
   it.\",\"type\":\"string\",\"minLength\":1},\"arguments\":{\"$ref\":\"#/components/schemas/ToolArguments\"},\"result\":{\"$ref\":\"#/components/schemas/ToolCallResult\",\"description\":\"What \
   became of it. Absent until that is recorded: the call was cut off, or is \
   under \
   way.\"}},\"required\":[\"callId\",\"tool\",\"arguments\"],\"additionalProperties\":false},\"ToolCallOutcome\":{\"description\":\"What \
   became of a tool call: the tool `returned`, it `failed`, or the person \
   `declined` the call, so that it was never \
   made.\",\"type\":\"string\",\"enum\":[\"returned\",\"failed\",\"declined\"]},\"ToolCallResult\":{\"description\":\"What \
   became of a tool call, and what the model was told, as the conversation's \
   log recorded \
   it.\",\"type\":\"object\",\"properties\":{\"outcome\":{\"$ref\":\"#/components/schemas/ToolCallOutcome\"},\"told\":{\"description\":\"What \
   the model was told of it, word for word: the tool's result, its failure, or \
   that the person \
   declined.\",\"type\":\"string\"},\"by\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   recorded it: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they recorded it with, \
   by their own account: the application, or the program that ran the tool. \
   Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"returned\":{\"description\":\"When \
   it was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"outcome\",\"told\",\"by\",\"returned\"],\"additionalProperties\":false},\"ToolCallsMade\":{\"description\":\"The \
   tools a model called at once in a run, and what it said beside \
   them.\",\"type\":\"object\",\"properties\":{\"said\":{\"description\":\"What \
   the model said beside its calls, in its own words. Absent when it said \
   nothing.\",\"type\":\"string\",\"minLength\":1},\"calls\":{\"description\":\"Each \
   call, in the order the model made \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ToolCallMade\"},\"minItems\":1},\"by\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   recorded the calls: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What the calls were made \
   with, by their own account. Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"called\":{\"description\":\"When \
   the calls were recorded, before any was \
   run.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"calls\",\"by\",\"called\"],\"additionalProperties\":false},\"ToolReturnedPayload\":{\"description\":\"Payload \
   for conversation:tool-returned domain event: what became of one tool call, \
   and what the model was \
   told.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"callId\":{\"$ref\":\"#/components/schemas/CallId\"},\"outcome\":{\"$ref\":\"#/components/schemas/ToolCallOutcome\"},\"told\":{\"description\":\"What \
   the model was told of it, word for word: the tool's result, its failure, or \
   that the person \
   declined.\",\"type\":\"string\"}},\"required\":[\"conversationId\",\"runId\",\"callId\",\"outcome\",\"told\"]},\"ToolsCalledPayload\":{\"description\":\"Payload \
   for conversation:tools-called domain event: a model called tools, all at \
   once. It is recorded before any of them is \
   run.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"said\":{\"description\":\"What \
   the model said beside its calls, in its own words. Absent when it said \
   nothing.\",\"type\":\"string\",\"minLength\":1},\"calls\":{\"description\":\"Each \
   call, in the order the model made \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ToolCall\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"calls\"]},\"TurnAddedPayload\":{\"description\":\"Payload \
   for yield:turn-added domain event: a message joined a \
   conversation.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"turnId\":{\"$ref\":\"#/components/schemas/TurnId\"},\"priorTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"message\":{\"$ref\":\"#/components/schemas/ResourceAtChecksum\",\"description\":\"The \
   resource that is the turn's message, and the content it then \
   had.\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"}},\"required\":[\"conversationId\",\"turnId\",\"message\"]},\"TurnId\":{\"description\":\"A \
   turn's id, which is its own within its conversation. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   Whoever adds the turn chooses it, and sends it again with every attempt at \
   that \
   turn.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"UnitCursor\":{\"description\":\"The \
   furthest a single unit got, and what it had counted when it got there. A \
   unit left partway is resumed from its cursor rather than redone. A finished \
   unit keeps its cursor: `next` at the length of the text, `size` the size \
   its last piece was cut at, and its final `found`, `emitted` and `errors`, \
   so that an attempt that skips the unit still counts it. A cursor never says \
   a unit is finished, wherever it stands: `completedUnits` does. A unit is an \
   entity type for a linking job, a category for a tagging job, and the job's \
   own motivation for every other \226\128\148 which is why a unit-grain \
   checkpoint alone is too coarse: those three have exactly one unit, so \
   nothing could be recorded until the whole document was done.\\n\\nMERGE IS \
   MONOTONE PER UNIT, not a union. `completedUnits` is a set and converges \
   under concurrent snapshots because a set only grows; a cursor converges \
   only if a stale snapshot can never move it backward.\\n\\nIT CARRIES THE \
   UNIT'S RUNNING TALLIES TOO, and they are required. A resumed unit counts \
   only the chunks it actually runs, so without them a retry's terminal record \
   reports the remainder of the document as if it were the whole \226\128\148 \
   measured at a `found` of 19 where the document yielded 25. The position and \
   the tallies are ONE observation of the same committed chunk; splitting them \
   would let a resume take the saving and still report a number nobody can \
   trust.\",\"type\":\"object\",\"properties\":{\"next\":{\"description\":\"Unicode \
   code points of the text consumed once the last COMMITTED chunk completed \
   \226\128\148 the resume position, and the length of the text for a unit \
   whose last chunk it was. Deliberately the chunk's `next`, never its `at`: \
   the checkpoint must not lead the log, so it records where a chunk that is \
   already durable ended, not where the in-flight one began. Recording `at` \
   would make a resume re-run the chunk it already paid \
   for.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"size\":{\"description\":\"The \
   token size that last committed chunk was cut at \226\128\148 the \
   calibration the attempt paid for over the chunks before it. A resume seeds \
   from this and then takes ONE adaptive step, as if the last outcome were a \
   failure, which it was: the job died. Seeding alone would re-cut the failing \
   piece identically; opening at the default would discard the \
   calibration.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"found\":{\"description\":\"Items \
   detection has returned for this unit through the last committed chunk \
   \226\128\148 the numerator a resumed attempt continues from rather than \
   restarting at zero. Counts what was proposed, before \
   dedupe.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"emitted\":{\"description\":\"Annotations \
   actually committed for this unit through the last committed chunk, after \
   dedupe. With `found` and `errors` it is what the job's terminal result \
   reports, so a resumed unit seeds all three and its record describes the \
   whole document rather than one attempt's \
   share.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"Items \
   detection returned for this unit through the last committed chunk that \
   could not be anchored in the text. Carried with the other two tallies so \
   that a resumed job reports the whole document's, and not only its last \
   attempt's.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"next\",\"size\",\"found\",\"emitted\",\"errors\"]},\"UpdateAnnotationBodyRequest\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   ID containing the annotation (required for O(1) Layer 3 \
   lookup)\"},\"operations\":{\"description\":\"Array of body modification \
   operations to \
   apply\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/BodyOperation\"},\"minItems\":1}},\"required\":[\"resourceId\",\"operations\"]},\"UserId\":{\"description\":\"The \
   identity of whoever did something, a person or a software agent alike: a \
   DID (`did:web:<domain>:users:<subject>`, \
   `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a \
   name, an address, or a row in a table. What follows `did:` is not \
   constrained further: a subject is the issuer's, percent-encoded, and that \
   encoding leaves some punctuation as it \
   is.\",\"type\":\"string\",\"pattern\":\"^did:\\\\S+$\"},\"UserResponse\":{\"description\":\"The \
   authenticated principal, as this knowledge base names it.\\n\\nThe `did` is \
   the identity: it is what the bus stamps on every event, what resource \
   creation is attributed to, and what a client must compare against to \
   recognise its own work in the data. It is the only identifier: a row id \
   would appear nowhere else in the system and correlate with \
   nothing.\\n\\nThe remaining fields exist to be displayed, and all of them \
   come from the token's own \
   claims.\",\"type\":\"object\",\"properties\":{\"did\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   authenticated principal's DID: `did:web:<domain>:agents:<subject>` for an \
   agent, whose token's `kind` claim is `agent`, and \
   `did:web:<domain>:users:<subject>` for a person, where the subject is the \
   issuer claim the knowledge base names its principals by \
   (`identity.subjectClaim`).\"},\"email\":{\"description\":\"The address the \
   token carries, when it carries one: an agent's account need not have \
   one.\",\"type\":[\"string\",\"null\"]},\"name\":{\"type\":[\"string\",\"null\"]},\"image\":{\"type\":[\"string\",\"null\"]},\"domain\":{\"description\":\"The \
   knowledge base's domain: the authority the principal is named \
   under.\",\"type\":\"string\"}},\"required\":[\"did\",\"email\",\"name\",\"image\",\"domain\"]},\"WeaveApplied\":{\"description\":\"The \
   payload of `weave:applied`: the Weaver has applied a resource's events to \
   the graph up to this sequence number. Emitted after applying an event, or a \
   batch's last \
   event.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource whose events were \
   applied.\"},\"sequenceNumber\":{\"description\":\"The resource-stream \
   sequence of the last applied \
   event.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"sequenceNumber\"]},\"WeaveRebuildCommand\":{\"description\":\"Bus \
   command to rebuild the graph projection from the event log \226\128\148 the \
   whole graph when resourceId is absent, one resource when present. Served by \
   the Weaver; replaces direct rebuild access, which does not survive the \
   Weaver's container \
   split.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"When \
   present, rebuild only this resource; otherwise clear and rebuild the entire \
   graph.\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}}},\"YieldAddTurnCommand\":{\"description\":\"Bus command to add a \
   turn whose message is a resource the knowledge base already holds. A \
   message that is not there yet is uploaded with its turn, at `PUT \
   /conversations/{conversationId}/turns/{turnId}`.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"turnId\":{\"$ref\":\"#/components/schemas/TurnId\"},\"priorTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource that is the turn's \
   message.\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"turnId\",\"resourceId\"]},\"YieldCloneCreateCommand\":{\"description\":\"Bus \
   command to create a cloned resource from a clone token. The copy's bytes \
   are a file of the working tree BEFORE this command is emitted, because \
   bytes never travel over the bus \226\128\148 the command carries the \
   storage coordinates, never content. A copy whose bytes are uploaded is made \
   by the upload, which carries the \
   token.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"token\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"description\":\"Where \
   the caller already wrote the clone's bytes \226\128\148 an instruction, not \
   a copy of the stored fact (that lives on the clone's display). It names a \
   file that is there already and that no resource holds, by whatever name of \
   the place, though the file be gone. Working-tree URI, only file:// is \
   supported.\",\"type\":\"string\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"archiveOriginal\":{\"type\":\"boolean\"}},\"required\":[\"token\",\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\"]},\"YieldCloneCreated\":{\"description\":\"Success \
   response after creating a cloned \
   resource.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/YieldedResource\"}},\"required\":[\"response\"]},\"YieldClonePersistCommand\":{\"description\":\"Command: \
   take a clone's file, which is in the working tree already, into the record \
   and append `yield:cloned`.\\n\\nThe INNER half of the clone flow. \
   `yield:clone-create` reaches the CloneTokenManager, which alone can \
   validate the token and read the source's entity types; it then emits this \
   so the Stower \226\128\148 the only appendEvent caller \226\128\148 writes \
   the domain event.\\n\\nDistinct from `yield:create` because a clone is a \
   distinct operation, not a creation with an extra field. It REQUIRES a \
   parent, and that requirement is what a separate command expresses: an \
   optional `parentResourceId` on the create command could not say that a \
   clone without a parent is not a clone. `ResourceClonedPayload` requires it \
   for the same reason.\\n\\nGenerated resources are NOT clones: they carry \
   provenance in `generatedFrom` and stay on \
   `yield:create`.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Injected \
   by the gateway from the authenticated principal; never supplied by a wire \
   caller.\"},\"instrument\":{\"description\":\"What the emitter does this \
   with, each thing by its name, when they say: a model, an application, a \
   pen. The knowledge base records it on each event this command appends, \
   beside the emitter's DID, as their own word. Unlike `_userId`, which the \
   gateway sets, nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"name\":{\"type\":\"string\"},\"storageUri\":{\"description\":\"The \
   caller's instruction for WHERE the bytes are: a file that is there already \
   and that no resource holds, by whatever name of the place, though the file \
   be gone. The stored location lives on the clone's display, the one home of \
   a storage \
   URI.\",\"type\":\"string\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"language\":{\"type\":\"string\"},\"entityTypes\":{\"description\":\"Inherited \
   from the source resource by the CloneTokenManager, which is the only party \
   that knows the token is \
   valid.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"parentResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource this one is cloned FROM. Required: it is what makes this a clone \
   rather than a \
   creation.\"}},\"required\":[\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\",\"parentResourceId\"]},\"YieldClonePersistOk\":{\"description\":\"Success \
   reply after cloning a resource, matched to the originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/YieldedResource\",\"description\":\"The \
   clone's identity \226\128\148 a new resource, distinct from its \
   parent.\"}},\"required\":[\"response\"]},\"YieldCloneResourceRequest\":{\"description\":\"Bus \
   command to request cloning a resource using a clone \
   token.\",\"type\":\"object\",\"properties\":{\"token\":{\"type\":\"string\"}},\"required\":[\"token\"]},\"YieldCloneTokenRequest\":{\"description\":\"Bus \
   command to request a clone token for a \
   resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"YieldCreateCommand\":{\"description\":\"Bus \
   command to create a yielded resource in the knowledge base. Who made it and \
   who asked for it are never sent: the knowledge base derives `generator`, \
   `creator` and `wasAttributedTo` from the verified emitter and the cited \
   job.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's capabilities (the \
   token's `roles`), injected by the /bus/emit gateway. Clients do not set \
   this. An emitter carrying the worker role must cite the job this resource \
   fulfils in `jobId`; the Stower refuses the create \
   otherwise.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"instrument\":{\"description\":\"What \
   the emitter does this with, each thing by its name, when they say: a model, \
   an application, a pen. The knowledge base records it on each event this \
   command appends, beside the emitter's DID, as their own word. Unlike \
   `_userId`, which the gateway sets, nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this resource fulfils. Required when the emitter carries the worker \
   role; absent for self-initiated work (a person, or an agent acting on its \
   own). The knowledge base derives who requested this resource from the cited \
   job's own events \226\128\148 the emitter never says who the work was \
   for.\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"description\":\"The \
   caller's instruction for WHERE the bytes are \226\128\148 not a copy of the \
   stored fact. The stored location lives on the resource's display \
   (`Representation.storageUri`), which is its single home; this field is the \
   message that puts it there. It names a file that is there already and that \
   no resource holds, by whatever name of the place, though the file be gone. \
   Working-tree URI, only file:// is supported (e.g. \
   file://docs/overview.md).\",\"type\":\"string\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"language\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"type\":\"boolean\"},\"generatedFrom\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}}},\"generationPrompt\":{\"type\":\"string\"},\"originatedFrom\":{\"$ref\":\"#/components/schemas/ResourceOrigin\",\"description\":\"The \
   address the content came from and how it was learned. Absent when the \
   emitter knows \
   none.\"}},\"required\":[\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\"]},\"YieldCreateOk\":{\"description\":\"Success \
   reply after creating a yielded resource, matched to the originating command \
   by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/YieldedResource\",\"description\":\"The \
   created resource's \
   identity.\"}},\"required\":[\"response\"]},\"YieldJobCompleteCommand\":{\"description\":\"A \
   `yield` job's worker says the job is complete, with what a `yield` job \
   reports.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   annotation the job's context was focused on, when it was focused on one. \
   Lets a client route the completion to that \
   annotation.\"},\"result\":{\"$ref\":\"#/components/schemas/YieldJobResult\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"YieldJobCreateCommand\":{\"description\":\"Create \
   a `yield` job, which makes what its `params` say it `yields`. One that \
   yields an anchored text names the resource whose text it is, in \
   `resourceId`. One that yields a resource names none: it is about the \
   resource its context focuses on, which the Dispatcher reads from \
   `params.context.focus`.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's roles, injected by the \
   gateway when it has any. Clients do not set \
   this.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource whose anchored text is yielded. On a job that yields one, and on \
   no \
   other.\"},\"params\":{\"$ref\":\"#/components/schemas/YieldJobParams\"}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false,\"oneOf\":[{\"properties\":{\"params\":{\"properties\":{\"yields\":{\"enum\":[\"resource\"]}}}},\"not\":{\"required\":[\"resourceId\"]}},{\"properties\":{\"params\":{\"properties\":{\"yields\":{\"enum\":[\"anchored-text\"]}}}},\"required\":[\"resourceId\"]}]},\"YieldJobDone\":{\"description\":\"What \
   a `yield` job that yields a resource reports when it has made it. The \
   worker creates the resource first (the create round trip returns its id), \
   then emits job:complete carrying it, so resourceId is always present on the \
   wire.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"ID \
   of the generated resource, obtained by the worker from the create \
   round-trip before job:complete is \
   emitted\"},\"resourceName\":{\"description\":\"Name of the generated \
   resource\",\"type\":\"string\"},\"truncated\":{\"description\":\"True when \
   the work stopped at its length limit: the resource is cut off, not \
   complete. Required, because whoever made it always knows: software that a \
   model wrote it for, by the provider's stopReason ('max_tokens' \226\134\146 \
   true).\",\"type\":\"boolean\"},\"citations\":{\"description\":\"The \
   citations made: the annotations committed on the generated resource, each \
   linking a claim to what it cites. 0 when the job did not ask for \
   `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"citationsDropped\":{\"description\":\"The \
   citations written in the document uploaded that were not made, whatever the \
   reason: a source the context did not show, a claim that could not be placed \
   in the document, or a source the claim had named already. 0 when the job \
   did not ask for \
   `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"resourceName\",\"truncated\",\"citations\",\"citationsDropped\"],\"additionalProperties\":false},\"YieldJobFilter\":{\"description\":\"`yield` \
   jobs that yield one thing: a resource, or the anchored text of a file of \
   one media \
   type.\",\"type\":\"object\",\"properties\":{\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"params\":{\"type\":\"object\",\"properties\":{\"yields\":{\"$ref\":\"#/components/schemas/JobYield\"},\"mediaType\":{\"$ref\":\"#/components/schemas/DerivedTextMediaType\",\"description\":\"The \
   type of file whose text is yielded. Stated where that is what is yielded, \
   and nowhere \
   else.\"}},\"required\":[\"yields\"],\"additionalProperties\":false,\"oneOf\":[{\"properties\":{\"yields\":{\"enum\":[\"resource\"]}},\"not\":{\"required\":[\"mediaType\"]}},{\"properties\":{\"yields\":{\"enum\":[\"anchored-text\"]}},\"required\":[\"mediaType\"]}]}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false},\"YieldJobParams\":{\"description\":\"The \
   parameters of a `yield` job, told apart by what it \
   `yields`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/GenerationJobParams\"},{\"$ref\":\"#/components/schemas/AnchoredTextJobParams\"}],\"discriminator\":{\"propertyName\":\"yields\",\"mapping\":{\"resource\":\"#/components/schemas/GenerationJobParams\",\"anchored-text\":\"#/components/schemas/AnchoredTextJobParams\"}}},\"YieldJobQueuedEvent\":{\"description\":\"What \
   wakes workers for a pending `yield` job: what it is asked to make, without \
   the `context` it is made \
   from.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"params\":{\"$ref\":\"#/components/schemas/YieldJobRequest\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"userId\",\"params\"]},\"YieldJobRequest\":{\"description\":\"What \
   `job:queued` carries of a `yield` job's parameters, told apart by what it \
   `yields`: all of them but the `context` a resource is made \
   from.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/GenerationJobRequest\"},{\"$ref\":\"#/components/schemas/AnchoredTextJobParams\"}],\"discriminator\":{\"propertyName\":\"yields\",\"mapping\":{\"resource\":\"#/components/schemas/GenerationJobRequest\",\"anchored-text\":\"#/components/schemas/AnchoredTextJobParams\"}}},\"YieldJobResult\":{\"description\":\"What \
   a `yield` job reports when it concludes without failing: the resource it \
   made, what became of the anchored text it was to add, or a decline. None \
   names its kind: each is told by what it alone carries, a decline by \
   `declined`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/YieldJobDone\"},{\"$ref\":\"#/components/schemas/AnchoredTextJobDone\"},{\"$ref\":\"#/components/schemas/JobDeclined\"}]},\"YieldUpdateCommand\":{\"description\":\"Bus \
   command to record new bytes of a resource's \
   display.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"storageUri\":{\"description\":\"Where \
   the new bytes are: the place of the resource's display, which an update \
   leaves where it is. Any other is refused. Working-tree URI, only file:// is \
   supported (e.g. \
   file://docs/overview.md).\",\"type\":\"string\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"storageUri\",\"contentChecksum\",\"byteSize\"]},\"YieldUpdateOk\":{\"description\":\"Success \
   reply after updating a yielded resource, matched to the originating command \
   by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/YieldedResource\",\"description\":\"The \
   updated resource's \
   identity.\"}},\"required\":[\"response\"]},\"YieldedResource\":{\"description\":\"The \
   resource a yield command wrote, by its \
   id.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]}},\"securitySchemes\":{\"bearerAuth\":{\"type\":\"http\",\"scheme\":\"bearer\",\"bearerFormat\":\"JWT\",\"description\":\"`Authorization: \
   Bearer <JWT>` \226\128\148 the scheme name in any case (RFC 7235); a header \
   naming another scheme, or none, carries no credential, and nor does a \
   cookie.\\n\\n**The issuer's token.** People and agents alike sign in at the \
   knowledge base's trusted issuer (`identity.issuer` in the gateway's \
   configuration document), and the token it mints is their bearer here. \
   Signed RS256 by a key the issuer publishes at the `jwks_uri` its \
   `/.well-known/openid-configuration` names. The gateway fetches that key set \
   when it holds none, when the one it holds is \
   `x-xynolog-limits.keySetMaxAgeSeconds` old, and for a `kid` the set does \
   not have once the set is `keyRefetchCooldownSeconds` old. A fetch is given \
   `keyFetchDeadlineSeconds`, discovery included; one that fails is not tried \
   again for `keyRefetchCooldownSeconds`, and requests that need the keys \
   meanwhile share the one fetch or its failure. With no usable set, a token \
   is refused. `iss` must equal the configured issuer exactly. `aud` must \
   contain this knowledge base's resource identifier: its did:web resolved to \
   an https URL, the value `/.well-known/oauth-protected-resource` publishes \
   as `resource`. Expired, not-yet-valid or wrongly signed tokens are refused. \
   The holder is named by the subject its issuer asserted, the value of the \
   claim `identity.subjectClaim` selects, which must be a non-empty string, \
   percent-encoded, under the knowledge base's `site.domain`: \
   `did:web:<domain>:agents:<subject>` when the token's `kind` claim is \
   `agent`, which the issuer stamps on every agent's account and no person's, \
   and `did:web:<domain>:users:<subject>` otherwise. `email` is optional; when \
   present, `email_verified: false` is refused. `name` and `picture` are \
   displayed when present, and `name` is what the record calls the holder, a \
   person or an agent: one whose token has never carried a name has none \
   there. Capabilities ride a flat `roles` array: `xynolog-service` marks a \
   service's account, and `xynolog-worker` grants the right to claim jobs. \
   definitions/tables/principals/roles.ml states the claims and the roles. A \
   token whose claims do not make a `UserId` names no principal and is \
   refused. Whatever route it reaches, the verified holder's DID is what `POST \
   /bus/emit` stamps as `_userId`, and the token's `roles` what it stamps as \
   `_roles`. How every name here is formed \226\128\148 the encoding exactly, \
   with cases \226\128\148 is \
   definitions/tables/principals/cases.ml.\\n\\n**Refused requests.** A \
   request whose credential is refused is counted against the holder its token \
   names, read without verifying it: the claim the gateway names a holder by, \
   `identity.subjectClaim`, of a token naming the trusted issuer as its `iss`. \
   A request with no token, or with one that names another issuer or no \
   holder, is counted in one count shared by every such request. Each holder \
   may have `x-xynolog-limits.refusalBurst` requests refused at once, and \
   `refusalsPerSecond` after, per gateway process; past that, a refused \
   request is answered 429 with the `LimitRefusal` code `refusal-rate` and a \
   `Retry-After` in place of its 401. A token that verifies is never counted \
   and never limited, whatever its holder's count, so naming another's holder \
   in a forged token cannot lock them out; and the roles a refused token \
   claims are not read. The gateway counts at most `refusalHolders` holders, \
   and drops the one it began counting first to count \
   another.\",\"x-xynolog-limits\":{\"keySetMaxAgeSeconds\":600,\"keyRefetchCooldownSeconds\":30,\"keyFetchDeadlineSeconds\":5,\"refusalsPerSecond\":10,\"refusalBurst\":100,\"refusalHolders\":1024}},\"mediaToken\":{\"type\":\"apiKey\",\"in\":\"query\",\"name\":\"token\",\"description\":\"A \
   media token from `POST /api/tokens/media`, as \
   definitions/tables/gateway/media_token.ml states it: signed by the \
   gateway's own key ring (`JWT_SECRET`), which signs nothing else, naming the \
   knowledge base whose gateway minted it, one of its resources and one file \
   of that, by its checksum. Accepted only by `GET /api/resources/{id}` of \
   that knowledge base's gateway, and only for the file it names, which the \
   read's `checksum` names too: a gateway sharing the ring but serving another \
   knowledge base refuses it \226\128\148 for `<img>`, media players, PDF.js \
   and download links, which are given an address and nothing else.\"}}}}"
[@@ocaml.doc
  "The gateway's OpenAPI document, bundled whole, as the gateway serves it."]

let archivist_openapi =
  "{\"openapi\":\"3.1.1\",\"info\":{\"title\":\"Xynolog \
   Archivist\",\"version\":\"0.1.0\",\"description\":\"The Archivist's HTTP \
   surface: what the gateway (and only the fleet's own services) call to store \
   and read the knowledge base's bytes, read its linked-data descriptions, and \
   read the event log by position, to replay a resource's events and to follow \
   the record. Everything else reaches the Archivist over the bus.\\n\\n**How \
   long a caller waits.** A caller gives the Archivist \
   `x-xynolog-limits.connectSeconds` to take its connection, and `readSeconds` \
   for each part of an answer: for the answer to begin once its request is \
   sent whole, and for each next part of an answer that streams. Past either, \
   the call has failed. A connection not taken within `connectSeconds` means \
   the Archivist cannot be reached: that call is not made again. No bound is \
   put on a whole answer, nor on sending a request: a large upload or a large \
   document takes as long as it takes, as long as it keeps coming.\\n\\nThe \
   waits nest, so the one inside ends first and is answered: `connectSeconds` \
   and `readSeconds` together, within which the answer to a read the gateway \
   makes begins from the read's first send, its retry included, are shorter \
   than a client's deadline on a request to the gateway \
   (`httpRequestTimeoutMs`, definitions/tables/client/timing.ml), so a read \
   the gateway makes for a client has failed, and the gateway has answered, \
   before the client stops waiting. The compiler's protocol rules \
   (`compiler/lib/protocol_rules.ml`) hold the \
   order.\",\"license\":{\"name\":\"Apache-2.0\",\"url\":\"https://www.apache.org/licenses/LICENSE-2.0\"}},\"servers\":[{\"url\":\"http://{host}:{port}\",\"description\":\"The \
   address the gateway's configuration names (`archivist.host`, \
   `archivist.port`).\",\"variables\":{\"host\":{\"default\":\"archivist\"},\"port\":{\"default\":\"24103\"}}}],\"x-xynolog-limits\":{\"connectSeconds\":5,\"readSeconds\":20},\"paths\":{\"/health\":{\"get\":{\"operationId\":\"getHealth\",\"summary\":\"Liveness\",\"description\":\"Answers \
   while the process serves. Public: the launcher probes it before any \
   credential \
   exists.\",\"security\":[],\"responses\":{\"200\":{\"description\":\"The \
   Archivist \
   serves.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistHealth\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/events\":{\"get\":{\"operationId\":\"listStreams\",\"summary\":\"Every \
   stream of the event log, and where each stands\",\"description\":\"Every \
   stream the event log holds, of whatever kind, by its name, with the \
   sequence number of its last event. One with no event is not listed. A \
   service that follows the record reads it as it starts and each time its \
   stream opens again, and reads on only the streams that \
   moved.\",\"security\":[{\"serviceAccount\":[]}],\"responses\":{\"200\":{\"description\":\"The \
   streams.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistStreamsResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"description\":\"The \
   event log could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/events/resources/{resourceId}\":{\"get\":{\"operationId\":\"getResourceEvents\",\"summary\":\"The \
   events of a resource from one sequence number, a page at a \
   time\",\"description\":\"The events of the stream of a resource whose \
   sequence number is at least `fromSequence`, in log order: at most \
   `x-xynolog-limits.maxEvents` of them, with the sequence number of the \
   stream's last event. A reader that wants every event from there asks again \
   from the sequence after the last one it was given, until it has the last. A \
   stream of any kind is read so, at `/events/` and its name. These are the \
   reads of the event log by position this surface serves: the gateway reads a \
   resource's to replay a scope a subscriber resumes, and a service that \
   follows the record reads a stream to take what was not delivered to \
   it.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"resourceId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource whose stream is read; \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"name\":\"fromSequence\",\"in\":\"query\",\"required\":true,\"description\":\"The \
   first sequence number wanted, \
   inclusive.\",\"schema\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}],\"responses\":{\"200\":{\"description\":\"The \
   events, possibly none, and the stream's last sequence \
   number.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistEventsResponse\"}}}},\"400\":{\"description\":\"`resourceId` \
   is not one, or `fromSequence` is not an integer of at least \
   1.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"description\":\"The \
   stream could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"x-xynolog-limits\":{\"maxEvents\":1000}}},\"/events/vocabulary\":{\"get\":{\"operationId\":\"getVocabularyEvents\",\"summary\":\"The \
   events of the vocabulary from one sequence number, a page at a \
   time\",\"description\":\"The events of the stream of the vocabulary whose \
   sequence number is at least `fromSequence`, in log order: at most \
   `x-xynolog-limits.maxEvents` of them, with the sequence number of the \
   stream's last event. A reader that wants every event from there asks again \
   from the sequence after the last one it was given, until it has the last. A \
   stream of any kind is read so, at `/events/` and its name. These are the \
   reads of the event log by position this surface serves: the gateway reads a \
   resource's to replay a scope a subscriber resumes, and a service that \
   follows the record reads a stream to take what was not delivered to \
   it.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"fromSequence\",\"in\":\"query\",\"required\":true,\"description\":\"The \
   first sequence number wanted, \
   inclusive.\",\"schema\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}],\"responses\":{\"200\":{\"description\":\"The \
   events, possibly none, and the stream's last sequence \
   number.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistEventsResponse\"}}}},\"400\":{\"description\":\"`fromSequence` \
   is not an integer of at least \
   1.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"description\":\"The \
   stream could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"x-xynolog-limits\":{\"maxEvents\":1000}}},\"/events/principals/{principalDid}\":{\"get\":{\"operationId\":\"getPrincipalEvents\",\"summary\":\"The \
   events of a principal from one sequence number, a page at a \
   time\",\"description\":\"The events of the stream of a principal whose \
   sequence number is at least `fromSequence`, in log order: at most \
   `x-xynolog-limits.maxEvents` of them, with the sequence number of the \
   stream's last event. A reader that wants every event from there asks again \
   from the sequence after the last one it was given, until it has the last. A \
   stream of any kind is read so, at `/events/` and its name. These are the \
   reads of the event log by position this surface serves: the gateway reads a \
   resource's to replay a scope a subscriber resumes, and a service that \
   follows the record reads a stream to take what was not delivered to \
   it.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"principalDid\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   DID of the person or the agent whose stream is read; percent-encoded, so \
   the `%` of its own escapes is written \
   `%25`.\",\"schema\":{\"$ref\":\"#/components/schemas/PrincipalDid\"}},{\"name\":\"fromSequence\",\"in\":\"query\",\"required\":true,\"description\":\"The \
   first sequence number wanted, \
   inclusive.\",\"schema\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}],\"responses\":{\"200\":{\"description\":\"The \
   events, possibly none, and the stream's last sequence \
   number.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistEventsResponse\"}}}},\"400\":{\"description\":\"`principalDid` \
   is not one, or `fromSequence` is not an integer of at least \
   1.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"description\":\"The \
   stream could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"x-xynolog-limits\":{\"maxEvents\":1000}}},\"/events/conversations/{conversationId}\":{\"get\":{\"operationId\":\"getConversationEvents\",\"summary\":\"The \
   events of a conversation from one sequence number, a page at a \
   time\",\"description\":\"The events of the stream of a conversation whose \
   sequence number is at least `fromSequence`, in log order: at most \
   `x-xynolog-limits.maxEvents` of them, with the sequence number of the \
   stream's last event. A reader that wants every event from there asks again \
   from the sequence after the last one it was given, until it has the last. A \
   stream of any kind is read so, at `/events/` and its name. These are the \
   reads of the event log by position this surface serves: the gateway reads a \
   resource's to replay a scope a subscriber resumes, and a service that \
   follows the record reads a stream to take what was not delivered to \
   it.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"conversationId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   conversation whose stream is \
   read.\",\"schema\":{\"$ref\":\"#/components/schemas/ConversationId\"}},{\"name\":\"fromSequence\",\"in\":\"query\",\"required\":true,\"description\":\"The \
   first sequence number wanted, \
   inclusive.\",\"schema\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}],\"responses\":{\"200\":{\"description\":\"The \
   events, possibly none, and the stream's last sequence \
   number.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistEventsResponse\"}}}},\"400\":{\"description\":\"`conversationId` \
   is not one, or `fromSequence` is not an integer of at least \
   1.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"description\":\"The \
   stream could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"x-xynolog-limits\":{\"maxEvents\":1000}}},\"/resources\":{\"post\":{\"operationId\":\"storeResource\",\"summary\":\"Store \
   an upload and record the resource\",\"description\":\"The gateway's `POST \
   /resources`, forwarded untouched, with the principal the gateway verified. \
   The Archivist stores the bytes at `storageUri` and records the resource \
   \226\128\148 as a clone of the token's source when the upload carries \
   `cloneToken` \226\128\148 attributed to `Xynolog-Principal`. Each \
   `representation` part is stored before the resource is recorded, and \
   recorded after it, by the rules `POST /resources/{id}/representations` adds \
   a file by. One that is refused, or cannot be stored, refuses the upload \
   whole. The Archivist answers once every file is recorded. An upload whose \
   `Idempotency-Key` the Archivist holds for the same principal makes no new \
   resource: with the same fields and bytes of the display it is answered with \
   the resource that key made, once each further file it carries that the \
   resource does not hold is added, and with others it is refused 422. One \
   that arrives while the first is still being recorded waits for it. The \
   Archivist holds a key as long as the resource it \
   made.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"Xynolog-Principal\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   DID of the caller the gateway verified. The record attributes the resource \
   to it. Believed because only one of the knowledge base's own services can \
   call this \
   route.\",\"schema\":{\"type\":\"string\",\"minLength\":1}},{\"name\":\"Xynolog-Roles\",\"in\":\"header\",\"required\":false,\"description\":\"That \
   caller's roles, comma-separated; absent when it has none. A worker's \
   `xynolog-worker` is what obliges its upload to cite a \
   job.\",\"schema\":{\"type\":\"string\"}},{\"name\":\"Idempotency-Key\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   uploader's name for this upload, as the gateway received it: the same on \
   every attempt at one \
   upload.\",\"schema\":{\"type\":\"string\",\"minLength\":1,\"maxLength\":255}}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"$ref\":\"#/components/schemas/ResourceUpload\"}}}},\"responses\":{\"200\":{\"description\":\"The \
   resource is recorded: by this upload, or by the first with its \
   key.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/CreateResourceResponse\"}}}},\"400\":{\"description\":\"`Xynolog-Principal` \
   or `Idempotency-Key` is missing; the body is not multipart/form-data, or \
   not a ResourceUpload; the base media type is not supported; `storageUri` \
   names no place an upload may; `entityTypes`, `instrument` or \
   `originatedFrom` is not what it must be; or `representationFields` is not, \
   does not describe each `representation` part, or gives one a bad \
   `instrument` or a place no file may be added at. The message names what is \
   wrong. Nothing is stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"409\":{\"description\":\"The \
   upload's `storageUri`, or a `representation` part's, is where another file \
   is, where a resource holds one that is gone, or where another of this \
   upload is to be. Nothing is stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"422\":{\"description\":\"The \
   `Idempotency-Key` names a resource its principal recorded from other fields \
   or other bytes of the display. Nothing is stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"description\":\"A \
   file could not be stored, or the record refused the resource or a further \
   file; the message says why. A resource recorded without a further file gets \
   it when the upload is sent again under its key, unless the file's place is \
   taken by \
   then.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/resources/{id}/content\":{\"get\":{\"operationId\":\"getResourceContent\",\"summary\":\"A \
   resource's bytes\",\"description\":\"The bytes of the resource's display, \
   or of the representation `checksum` names, streamed, with the media type \
   the record stores: the whole, or the range a `Range` asks for \
   (contract/TRANSPORT-HTTP.md \194\167 A range of a resource's \
   bytes).\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource, \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"name\":\"checksum\",\"in\":\"query\",\"required\":false,\"description\":\"Which \
   of the resource's representations to answer, by the `checksum` its \
   description gives it. Absent, the display. One that is no representation's, \
   or no checksum, names \
   none.\",\"schema\":{\"type\":\"string\"}},{\"name\":\"Range\",\"in\":\"header\",\"required\":false,\"description\":\"Asks \
   for one range of the bytes in place of the whole (RFC 9110 \194\167 14.2): \
   `bytes=<first>-<last>`, `bytes=<first>-` for every byte from `<first>` on, \
   or `bytes=-<count>` for the last `<count>`. The first byte is 0. \
   contract/TRANSPORT-HTTP.md \194\167 A range of a resource's bytes says how \
   each is answered, and which are \
   ignored.\",\"schema\":{\"type\":\"string\"}},{\"name\":\"If-Range\",\"in\":\"header\",\"required\":false,\"description\":\"Asks \
   for the range only if the bytes are still those this validator names (RFC \
   9110 \194\167 13.1.5). No answer here carries a validator, so none can \
   match, and the whole is \
   answered.\",\"schema\":{\"type\":\"string\"}}],\"responses\":{\"200\":{\"description\":\"The \
   bytes, verbatim. A read that fails after the first byte closes the \
   connection rather than end a truncated body as if it were \
   whole.\",\"headers\":{\"Content-Type\":{\"description\":\"The media type \
   the record \
   stores.\",\"schema\":{\"type\":\"string\"}},\"Accept-Ranges\":{\"description\":\"A \
   range of these bytes may be asked \
   for.\",\"schema\":{\"type\":\"string\",\"enum\":[\"bytes\"]}},\"Content-Length\":{\"description\":\"How \
   many bytes this answer \
   carries.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9]+$\"}}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"206\":{\"description\":\"Of \
   those bytes, the ones `Range` asks for: as many as there are, and no \
   others. A read that fails after the first byte closes the connection rather \
   than end a truncated body as if it were \
   whole.\",\"headers\":{\"Content-Type\":{\"description\":\"The media type \
   the record \
   stores.\",\"schema\":{\"type\":\"string\"}},\"Accept-Ranges\":{\"description\":\"A \
   range of these bytes may be asked \
   for.\",\"schema\":{\"type\":\"string\",\"enum\":[\"bytes\"]}},\"Content-Length\":{\"description\":\"How \
   many bytes this answer \
   carries.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9]+$\"}},\"Content-Range\":{\"description\":\"`bytes \
   <from>-<to>/<length>`: the first byte sent and the last, counted from 0, \
   and how many the representation \
   holds.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^bytes \
   [0-9]+-[0-9]+/[0-9]+$\"}}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"404\":{\"description\":\"The \
   record holds no such resource, or holds it but not its bytes, or no \
   representation with that `checksum`; `code` says \
   which.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/RepresentationNotFound\"}}}},\"416\":{\"$ref\":\"#/components/responses/RangeNotSatisfiable\"},\"500\":{\"description\":\"The \
   bytes could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/resources/{id}/representations\":{\"post\":{\"operationId\":\"storeRepresentation\",\"summary\":\"Store \
   a file and add it to a resource\",\"description\":\"The gateway's `POST \
   /resources/{id}/representations`, forwarded untouched, with the principal \
   the gateway verified. The Archivist stores the file at `storageUri` and \
   records `yield:representation-added` with its `mediaType`, `rel`, \
   `storageUri`, `language`, and the `checksum` and `byteSize` of its bytes, \
   attributed to `Xynolog-Principal`. It answers once the representation is \
   recorded. A file whose bytes the resource holds is not stored or recorded \
   again, and the answer is the representation that holds them: so an upload \
   sent again is answered as the first was, whatever its key. An anchored text \
   names no `storageUri`: the Archivist chooses its place, writes it over the \
   one that its content has, and records its `contentChecksum` and its \
   `conformsTo` too. The Archivist adds to one resource one file at a \
   time.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource, \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"name\":\"Xynolog-Principal\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   DID of the caller the gateway verified. The record attributes the addition \
   to it. Believed because only one of the knowledge base's own services can \
   call this \
   route.\",\"schema\":{\"type\":\"string\",\"minLength\":1}},{\"name\":\"Xynolog-Roles\",\"in\":\"header\",\"required\":false,\"description\":\"That \
   caller's roles, comma-separated; absent when it has none. A worker's \
   `xynolog-worker` is what obliges an anchored text of its own to cite a \
   job.\",\"schema\":{\"type\":\"string\"}},{\"name\":\"Idempotency-Key\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   uploader's name for this upload, as the gateway received it: the same on \
   every attempt at one upload. The Archivist keeps none of it: a repeat is \
   told by its \
   bytes.\",\"schema\":{\"type\":\"string\",\"minLength\":1,\"maxLength\":255}}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/RepresentationUpload\"},{\"$ref\":\"#/components/schemas/AnchoredTextUpload\"}],\"discriminator\":{\"propertyName\":\"rel\",\"mapping\":{\"source\":\"#/components/schemas/RepresentationUpload\",\"thumbnail\":\"#/components/schemas/RepresentationUpload\",\"preview\":\"#/components/schemas/RepresentationUpload\",\"optimized\":\"#/components/schemas/RepresentationUpload\",\"other\":\"#/components/schemas/RepresentationUpload\",\"anchored-text\":\"#/components/schemas/AnchoredTextUpload\"}}}}}},\"responses\":{\"200\":{\"description\":\"The \
   resource holds the file: added by this upload, or held before \
   it.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/AddRepresentationResponse\"}}}},\"400\":{\"description\":\"`Xynolog-Principal` \
   or `Idempotency-Key` is missing; the body is not multipart/form-data, or \
   not what its `rel` says it is, a RepresentationUpload or an \
   AnchoredTextUpload (`rel` `display` among them); `instrument` is not what \
   it must be; the base media type is not supported; `storageUri` names no \
   place a file may be added at; or an anchored text does not unpack, names a \
   `storageUri`, is for a display whose text is not derived, or was read from \
   bytes the display never had. The message names what is \
   wrong.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"403\":{\"description\":\"An \
   anchored text of a worker's that cites no job, or one that cites a job that \
   is not the caller's or does not give this resource its text. Nothing is \
   stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"404\":{\"description\":\"The \
   record holds no such resource, or the path's `{id}` is not a `ResourceId` \
   and so names \
   none.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"409\":{\"description\":\"Another \
   file is at `storageUri`, one of the working tree's that the record does not \
   hold among them, or a resource, this one or another, holds one there that \
   is gone. Or the bytes an anchored text was read from have another than the \
   one it `replaces`. Nothing is stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"description\":\"The \
   bytes could not be stored, or the representation recorded; the message says \
   why.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/resources/{id}/jsonld\":{\"get\":{\"operationId\":\"getResourceJsonLd\",\"summary\":\"A \
   resource's linked-data description\",\"description\":\"The descriptor, its \
   annotations, and the annotations elsewhere that reference it \226\128\148 \
   what the gateway serves at its own `GET \
   /resources/{id}/jsonld`.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource, \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}}],\"responses\":{\"200\":{\"description\":\"The \
   description.\",\"content\":{\"application/ld+json\":{\"schema\":{\"$ref\":\"#/components/schemas/GetResourceResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"404\":{\"description\":\"The \
   record holds no such \
   resource.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/resources/{id}/annotations\":{\"get\":{\"operationId\":\"getResourceAnnotations\",\"summary\":\"A \
   resource's annotations\",\"description\":\"Every annotation on the \
   resource, with the people it mentions named, and how many there are: what \
   the gateway serves at its own `GET /resources/{id}/annotations`, and what a \
   service reads directly. Never the bus's: a resource's annotations grow \
   without a \
   bound.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource, \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}}],\"responses\":{\"200\":{\"description\":\"The \
   annotations.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/GetAnnotationsResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"404\":{\"description\":\"The \
   record holds no such \
   resource.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/conversations/{conversationId}\":{\"get\":{\"operationId\":\"getConversation\",\"summary\":\"A \
   conversation\",\"description\":\"A conversation's turns and runs, as its \
   log adds them up, with the people it mentions named: what the gateway \
   serves at its own `GET /conversations/{conversationId}`. Never the bus's: a \
   conversation grows without a \
   bound.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"conversationId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   conversation.\",\"schema\":{\"$ref\":\"#/components/schemas/ConversationId\"}}],\"responses\":{\"200\":{\"description\":\"The \
   conversation.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/Conversation\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"404\":{\"description\":\"The \
   record holds no such \
   conversation.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/conversations/{conversationId}/turns/{turnId}\":{\"put\":{\"operationId\":\"storeMessage\",\"summary\":\"Store \
   a message and add its turn\",\"description\":\"The gateway's `PUT \
   /conversations/{conversationId}/turns/{turnId}`, forwarded untouched, with \
   the principal the gateway verified. The Archivist makes the message a \
   resource, whose id it derives from the two ids of the path, stores the \
   bytes at the place its layout gives a message, and records the resource and \
   then the turn, each attributed to `Xynolog-Principal`. An upload sent again \
   under the same two ids, by the same principal with the same fields and \
   bytes, is answered as the first was, once what a crash left undone is done. \
   Its `instrument` is not compared: the first recorded \
   stands.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"conversationId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   conversation the turn joins, or \
   begins.\",\"schema\":{\"$ref\":\"#/components/schemas/ConversationId\"}},{\"name\":\"turnId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   turn's own id in \
   it.\",\"schema\":{\"$ref\":\"#/components/schemas/TurnId\"}},{\"name\":\"Xynolog-Principal\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   DID of the caller the gateway verified. The record attributes the message \
   and the turn to it. Believed because only one of the knowledge base's own \
   services can call this \
   route.\",\"schema\":{\"type\":\"string\",\"minLength\":1}}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"$ref\":\"#/components/schemas/MessageUpload\"}}}},\"responses\":{\"200\":{\"description\":\"The \
   message and its turn are recorded: by this upload, or by the first under \
   its two \
   ids.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/CreateResourceResponse\"}}}},\"400\":{\"description\":\"`Xynolog-Principal` \
   is missing; the body is not multipart/form-data, or not a MessageUpload (a \
   field it requires is missing, or one is not what it must be); the format's \
   base media type is not a SupportedMediaType; or `instrument` is not what it \
   must be. The message names what is wrong. Nothing is stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"409\":{\"description\":\"The \
   conversation cannot take the turn as it stands: `priorTurnId` names no turn \
   of it, or `runId` no run of it that is open, or the turn does not come \
   after the one its run answers. The message says which. Nothing is stored or \
   recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"422\":{\"description\":\"The \
   conversation holds a turn under this id that is another: of another sender, \
   of other fields, or with other bytes. Nothing is stored or recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"description\":\"The \
   message could not be stored, or the record refused the message or the turn; \
   the message says why. A message recorded without its turn gets it when the \
   upload is sent \
   again.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/conversations/{conversationId}/runs/{runId}\":{\"get\":{\"operationId\":\"getConversationRun\",\"summary\":\"A \
   run of a conversation\",\"description\":\"A run of a model over a \
   conversation, with its tool calls and their results, as the conversation's \
   log adds them up, with the people it mentions named: what the gateway \
   serves at its own `GET \
   /conversations/{conversationId}/runs/{runId}`.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"conversationId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   conversation.\",\"schema\":{\"$ref\":\"#/components/schemas/ConversationId\"}},{\"name\":\"runId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   run.\",\"schema\":{\"$ref\":\"#/components/schemas/RunId\"}}],\"responses\":{\"200\":{\"description\":\"The \
   run.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ConversationRunDetail\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"404\":{\"description\":\"The \
   record holds no such conversation, or the conversation no such \
   run.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/given-texts\":{\"post\":{\"operationId\":\"storeGivenText\",\"summary\":\"Store \
   a text a model is given\",\"description\":\"The gateway's `POST \
   /given-texts`, forwarded untouched, with the principal the gateway \
   verified. The Archivist keeps instructions as they are sent and tool \
   definitions as canonical JSON, at the place its layout gives such a text, \
   under a resource id made of the text's checksum. The first upload of a text \
   records its resource, attributed to `Xynolog-Principal`. A later one of the \
   same text, whoever sends it, records nothing and is answered with that \
   resource.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"Xynolog-Principal\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   DID of the caller the gateway verified. The record attributes the resource \
   to it, when this upload makes one. Believed because only one of the \
   knowledge base's own services can call this \
   route.\",\"schema\":{\"type\":\"string\",\"minLength\":1}}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"$ref\":\"#/components/schemas/GivenTextUpload\"}}}},\"responses\":{\"200\":{\"description\":\"The \
   resource that holds the text: made by this upload, or by the first of \
   it.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/CreateResourceResponse\"}}}},\"400\":{\"description\":\"`Xynolog-Principal` \
   is missing; the body is not multipart/form-data, or not a GivenTextUpload; \
   the text is not UTF-8, or is empty; or tool definitions are not JSON. The \
   message names what is wrong. Nothing is stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"422\":{\"description\":\"The \
   knowledge base holds this very text as the other kind: instructions as tool \
   definitions, or the reverse. Nothing is recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"description\":\"The \
   text could not be stored, or the record refused it; the message says \
   why.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}}},\"components\":{\"responses\":{\"ArchivistUnauthorized\":{\"description\":\"No \
   bearer token, or one that does not verify against the knowledge base's \
   trusted issuer or carries no `xynolog-service` role (see the \
   `serviceAccount` scheme). The body never says \
   which.\",\"headers\":{\"WWW-Authenticate\":{\"description\":\"`Bearer` when \
   no token was presented; `Bearer error=\\\"invalid_token\\\"` when one was \
   presented and refused (RFC 6750 \
   \194\1673).\",\"schema\":{\"type\":\"string\",\"pattern\":\"^Bearer( \
   error=\\\"invalid_token\\\")?$\"}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"InternalError\":{\"description\":\"The \
   service failed in a way no other status describes. The body is an \
   ErrorResponse like every other \
   error.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"RangeNotSatisfiable\":{\"description\":\"The \
   representation is not empty, and holds no byte of the range that `Range` \
   asks for: one that begins at `<length>` or later, or the last 0 \
   bytes.\",\"headers\":{\"Content-Range\":{\"description\":\"`bytes \
   */<length>`: how many bytes the representation \
   holds.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^bytes \
   \\\\*/[0-9]+$\"}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"schemas\":{\"AddRepresentationResponse\":{\"description\":\"The \
   representation an upload added, as the resource now holds it. Bytes the \
   resource held already add nothing, and the answer is the representation \
   that holds them: its `rel` and `storageUri` are its own, and may not be the \
   upload's.\",\"type\":\"object\",\"properties\":{\"representation\":{\"$ref\":\"#/components/schemas/Representation\"}},\"required\":[\"representation\"]},\"AddedRepresentationRole\":{\"description\":\"What \
   a file added to a resource is for, as Representation's `rel` says it. Never \
   `display`: a resource has one, the file it was created with. Never \
   `anchored-text`: AnchoredTextFields is what an upload states of \
   one.\",\"type\":\"string\",\"enum\":[\"source\",\"thumbnail\",\"preview\",\"optimized\",\"other\"]},\"Agent\":{\"description\":\"Who \
   did something, or asked for it: a Web Annotation / W3C PROV Agent, \
   identified by its DID and nothing else. Discriminated by @type: Person or \
   Software (named member schemas: AgentPerson, AgentSoftware). The two are \
   peers, and are described alike. What an agent used is no part of who it is: \
   an act says that in its \
   `instrument`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/AgentPerson\"},{\"$ref\":\"#/components/schemas/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/components/schemas/AgentPerson\",\"Software\":\"#/components/schemas/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
   human participant, the Person branch of Agent: who they are, and nothing \
   else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
   identifier (e.g. \
   did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
   name. ABSENT until resolved: a Person is identified by `@id` and nothing \
   else, and what they are called is recorded once per change, in a log of \
   their own, and filled in when a record is read. An artifact therefore never \
   freezes a name, which is what lets a correction reach every artifact its \
   subject ever wrote. Absent also means genuinely unknown \226\128\148 a DID \
   this knowledge base has no profile \
   for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
   software peer, the Software branch of Agent: an agent, which is an account \
   as a person is. It is who it is, and nothing else: the model it ran, and \
   how that was set, are its act's `instrument`. Its `name` is no part of what \
   the knowledge base writes: what its issuer calls it is its profile, and \
   readers fill it in, as they do a \
   person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
   agent's DID: did:web:<domain>:agents:<subject>, its account at the \
   knowledge base's \
   issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
   the agent is called. ABSENT until resolved: filled in from its profile when \
   a record is read, as a Person's name is. Absent also where its issuer has \
   given it no name. Not \
   parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AnchoredTextFields\":{\"description\":\"What \
   an upload states of an anchored text it adds to a resource. It names no \
   place: the Archivist chooses it. The text belongs to the content it was \
   read from, which has at most one, so the one added takes the place of that \
   content's. The resource shows the one of its display's present \
   bytes.\",\"type\":\"object\",\"properties\":{\"format\":{\"description\":\"The \
   media type of an anchored text, which no upload gives a file of another \
   `rel`. The bytes are a \
   PageAnchoredText.\",\"type\":\"string\",\"enum\":[\"application/vnd.xynolog.anchored-text+json\"]},\"rel\":{\"type\":\"string\",\"enum\":[\"anchored-text\"]},\"contentChecksum\":{\"description\":\"The \
   checksum of the bytes this text was read from: the display's, or those of a \
   content it had before, as when it was given new content while the text was \
   read. The upload is refused where the display never had \
   them.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"},\"replaces\":{\"description\":\"The \
   checksum of the anchored text this one takes the place of, which is the one \
   read from the same bytes. Absent where there is none. The upload is refused \
   where those bytes have another by \
   now.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this text is added for: one that yields it, or the one that made the \
   resource. The knowledge base records it, holds the upload to that job, and \
   refuses a worker-role upload that cites none. Absent for a person's \
   own.\"},\"language\":{\"description\":\"IETF BCP 47 language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"instrument\":{\"description\":\"What this \
   file was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   adds the file, as the uploader's own word, and the representation shows it. \
   The display, and each other file, says its \
   own.\",\"type\":\"string\"}},\"required\":[\"format\",\"rel\",\"contentChecksum\"],\"not\":{\"required\":[\"storageUri\"]}},\"AnchoredTextUpload\":{\"description\":\"The \
   multipart upload that adds an anchored text to a resource: the file, and \
   its AnchoredTextFields. It is sent and forwarded as a RepresentationUpload \
   is, and by the same \
   routes.\",\"allOf\":[{\"$ref\":\"#/components/schemas/AnchoredTextFields\"},{\"type\":\"object\",\"properties\":{\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"}},\"required\":[\"file\"]}]},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"W3C \
   Web Annotation JSON-LD \
   context\",\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\"},\"type\":{\"description\":\"W3C \
   Annotation \
   type\",\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\"},\"id\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"target\":{\"description\":\"W3C \
   Web Annotation target: the id of the resource annotated, when the whole of \
   it is, or an object with source and optional selector \
   (fragment)\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ResourceId\"},{\"$ref\":\"#/components/schemas/AnnotationTarget\"}]},\"body\":{\"$ref\":\"#/components/schemas/AnnotationBodies\",\"description\":\"W3C \
   Web Annotation body. Optional per the W3C spec \226\128\148 annotations \
   whose motivation alone is meaningful (highlighting) legitimately omit it. \
   Present values are either a single body or a non-empty array of bodies; \
   there is no empty \
   array.\"},\"creator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Web \
   Annotation creator \226\128\148 whom the annotation was made for. DERIVED \
   by the knowledge base at write time, never accepted from an emitter (a \
   payload carrying it is refused): the verified emitter of the write, or, \
   when the write cites a job, whoever that job was for. A Person for \
   human-requested work; a Software peer for autonomous-agent \
   work.\"},\"created\":{\"description\":\"When the annotation was MADE \
   \226\128\148 the authoring moment, carried from the event that created it. \
   Not when a projection happened to write it: a store that rebuilds from the \
   log must preserve this value, never restamp \
   it.\",\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Web \
   Annotation generator \226\128\148 who made the annotation: the verified \
   emitter of the write, a person or software alike. DERIVED by the knowledge \
   base at write time, never accepted from an emitter (a payload carrying it \
   is refused). It is the `creator` too, unless one agent asked for the work \
   and another did it. What the maker used is \
   `instrument`.\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo \226\128\148 every party responsible for this annotation, \
   DERIVED by the knowledge base from `creator` and `generator`: `[creator, \
   generator]` when one agent asked for the work and another did it; collapsed \
   to the one agent when they are the same. Never accepted from an \
   emitter.\"},\"instrument\":{\"description\":\"What the annotation was made \
   with, each thing by its name, as the write that made it states: its maker's \
   own word, which nothing checks. What a later act was done with, an edit of \
   the body among them, is on that act's own event and never here. Set by the \
   knowledge base from the event that made the annotation: a write states it \
   beside the annotation, and one that carries it here is refused. Xynolog's \
   own member: the Web Annotation model has none for \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationBodies\":{\"description\":\"What \
   an annotation's `body` holds: one body, or a non-empty list of them. There \
   is no empty list: an annotation with nothing to say has no \
   `body`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/AnnotationBody\"},{\"description\":\"Non-empty \
   array of mixed TextualBody (tagging) and SpecificResource (linking) \
   bodies\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AnnotationBody\"},\"minItems\":1}]},\"AnnotationBody\":{\"description\":\"An \
   annotation's body: a TextualBody carries text the annotation states (entity \
   tags, descriptions, comments), a SpecificResource points at what it links \
   to. Tell them apart by `type`, which is required on both and single-valued \
   \226\128\148 a consumer never has to probe for which fields happen to be \
   present.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/TextualBody\"},{\"$ref\":\"#/components/schemas/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/components/schemas/TextualBody\",\"SpecificResource\":\"#/components/schemas/SpecificResource\"}}},\"AnnotationId\":{\"description\":\"An \
   annotation's id: a name, never the annotation's URI. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationSelector\":{\"description\":\"What \
   the `selector` of a target, or of a body that links to a passage, holds: \
   one W3C selector, or several of the same \
   segment.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/Selector\"},{\"description\":\"Several \
   selectors of the same segment, each a different way of finding \
   it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Selector\"}}]},\"AnnotationTarget\":{\"description\":\"W3C \
   Web Annotation target object - source is required, selector is \
   optional\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Stated \
   by the annotation of a span: the target is a part of its source, which the \
   selector picks out. An annotation of a resource as a whole states \
   none.\",\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource being \
   annotated\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"Optional \
   selector to identify a specific segment of the source \
   resource\"}},\"required\":[\"source\"]},\"ArchivistEventsResponse\":{\"description\":\"A \
   page of one stream's events from one sequence number, inclusive, in log \
   order, and the sequence number of the stream's last event: the Archivist's \
   answer to `GET /events/` and a stream's \
   name.\",\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/StoredEventResponse\"}},\"lastSequence\":{\"description\":\"The \
   sequence number of the stream's last event when it was read: 0 for a stream \
   with none, and for one that is not there. More events follow the page while \
   its last event's number is below \
   it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"events\",\"lastSequence\"]},\"ArchivistHealth\":{\"description\":\"The \
   Archivist's liveness answer: it serves, and the actors it \
   hosts.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"actors\":{\"description\":\"The \
   record actors this process hosts: each of the enum's, once, in the order \
   the enum lists \
   them.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"stower\",\"browser\",\"cloneTokenManager\"]},\"minItems\":3,\"maxItems\":3,\"uniqueItems\":true}},\"required\":[\"status\",\"actors\"]},\"ArchivistStream\":{\"description\":\"One \
   stream of the record, by its name, and where it stands: the sequence number \
   of its last \
   event.\",\"type\":\"object\",\"properties\":{\"name\":{\"$ref\":\"#/components/schemas/ArchivistStreamName\"},\"lastSequence\":{\"description\":\"The \
   sequence number of the stream's last event when it was \
   read.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"name\",\"lastSequence\"],\"additionalProperties\":false},\"ArchivistStreamName\":{\"description\":\"What \
   a stream of the record is called, by what it is of: `resources/` and a \
   resource's id, `vocabulary`, `principals/` and the DID of a person or an \
   agent, as it is spelled, or `conversations/` and a conversation's id. \
   `xyno:`, the knowledge base's DID, `/` and this name are the link to what \
   the stream is of. Its pattern is `streams` in \
   definitions/tables/archivist/layout.ml: each kind's `name`, its id's own \
   pattern in place of the \
   id.\",\"type\":\"string\",\"pattern\":\"^(resources/[A-Za-z0-9_-]{1,128}|vocabulary|principals/did:web(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*|conversations/([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128}))$\"},\"ArchivistStreamsResponse\":{\"description\":\"Every \
   stream of the event log that holds an event, of whatever kind, each by its \
   name with the sequence number of its last event, in no order: the \
   Archivist's answer to `GET \
   /events`.\",\"type\":\"object\",\"properties\":{\"streams\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ArchivistStream\"}}},\"required\":[\"streams\"],\"additionalProperties\":false},\"Binary\":{\"description\":\"Bytes \
   held whole: all of them at once, read as often as wanted. In JSON, the \
   standard base64 of the bytes, padded (RFC 4648 section 4), as \
   definitions/tables/json/binary_cases.ml states \
   it.\",\"type\":\"string\",\"format\":\"binary\"},\"BodyPurpose\":{\"description\":\"W3C \
   Web Annotation body purpose vocabulary - \
   https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"CallId\":{\"description\":\"The \
   id of a tool call, which is its own within its run. 1 to 128 of the letters \
   `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. Whoever \
   records the call chooses it. A model's own id for a call may be one, where \
   it is of this \
   form.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Conversation\":{\"description\":\"A \
   conversation, as its log adds it up: its turns, and the runs of a model \
   over it with how each stands. The words of its messages are their \
   resources', and what a run called is in \
   ConversationRunDetail.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"title\":{\"description\":\"What \
   to call the conversation: the name it was given, or else the name of its \
   first turn's \
   message.\",\"type\":\"string\"},\"name\":{\"description\":\"The name it was \
   given last. Absent when it was given \
   none.\",\"type\":\"string\",\"minLength\":1},\"turns\":{\"description\":\"Its \
   turns, in the order they were recorded. Each says which it comes after, so \
   two that come after one turn are two \
   branches.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ConversationTurn\"},\"minItems\":1},\"runs\":{\"description\":\"Its \
   runs, in the order they were \
   started.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ConversationRun\"}}},\"required\":[\"conversationId\",\"title\",\"turns\",\"runs\"],\"additionalProperties\":false},\"ConversationId\":{\"description\":\"A \
   conversation's id: a name, never a path. 1 to 128 of the letters \
   `a`\226\128\147`z`, the digits, `_` and `-`. It names the folder the \
   conversation is kept in, and has no capital, since a file system may ignore \
   case: two ids that differed in nothing else would name one folder. Nor is \
   it `aux`, `con`, `nul`, `prn`, `com1` to `com9` or `lpt0` to `lpt9`: a \
   knowledge base with a folder of such a name cannot be checked out on \
   Windows. A longer id may begin with one. Whoever begins a conversation \
   chooses its id, and another conversation of the knowledge base has \
   another.\",\"type\":\"string\",\"pattern\":\"^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})$\"},\"ConversationRun\":{\"description\":\"A \
   run of a model over a conversation, as the conversation's log recorded it: \
   what it was given, and how it stands. Its calls are in \
   ConversationRunDetail.\",\"type\":\"object\",\"properties\":{\"runId\":{\"$ref\":\"#/components/schemas/RunId\"},\"answersTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn the run answers.\"},\"given\":{\"description\":\"Each text the model \
   was given beside the conversation, its instructions and its tool \
   definitions, in the order it was given them. Empty when it was given \
   none.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceAtChecksum\"}},\"shownFromTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   oldest turn whose message the model was shown: a turn on the way back from \
   the one it answers, or that \
   one.\"},\"callsShownFromTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   oldest turn from which on the model was also shown the tool calls and \
   results of the runs that made the messages it was shown. Absent when it was \
   shown \
   none.\"},\"by\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   started the run: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they ran, by their own \
   account: the model and its settings, and the application. Absent when they \
   said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"started\":{\"description\":\"When \
   the run's start was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"},\"state\":{\"$ref\":\"#/components/schemas/ConversationRunState\"},\"ended\":{\"description\":\"When \
   what ended the run was recorded: its turn, or its end. Absent while it is \
   open.\",\"type\":\"string\",\"format\":\"date-time\"},\"reason\":{\"description\":\"Why, \
   in words: a failure's message, or what cut the run off. Absent when there \
   is nothing to \
   say.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"runId\",\"answersTurnId\",\"given\",\"shownFromTurnId\",\"by\",\"started\",\"state\"],\"additionalProperties\":false},\"ConversationRunDetail\":{\"description\":\"A \
   run of a model over a conversation, with each tool it \
   called.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/components/schemas/ConversationId\"},\"run\":{\"$ref\":\"#/components/schemas/ConversationRun\"},\"steps\":{\"description\":\"Each \
   time the model called tools, in \
   order.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ToolCallsMade\"}}},\"required\":[\"conversationId\",\"run\",\"steps\"],\"additionalProperties\":false},\"ConversationRunState\":{\"description\":\"How \
   a run stands: `answered`, once a turn has its answer; `failed` or \
   `stopped`, as it was ended; and `open` until then. An open run is under \
   way, or was cut off, and nothing in the record tells the two \
   apart.\",\"type\":\"string\",\"enum\":[\"open\",\"answered\",\"failed\",\"stopped\"]},\"ConversationTurn\":{\"description\":\"A \
   turn of a conversation, as its log recorded \
   it.\",\"type\":\"object\",\"properties\":{\"turnId\":{\"$ref\":\"#/components/schemas/TurnId\"},\"priorTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"message\":{\"$ref\":\"#/components/schemas/ResourceAtChecksum\",\"description\":\"The \
   resource that is the turn's message, and the content it then \
   had.\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"},\"by\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   added the turn: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they added it with, by \
   their own account. Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"added\":{\"description\":\"When \
   the turn was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"turnId\",\"message\",\"by\",\"added\"],\"additionalProperties\":false},\"CreateResourceResponse\":{\"description\":\"The \
   id of the resource an upload created. The Archivist answers it (200) once \
   it has stored the bytes and recorded the resource, and the gateway forwards \
   it (202), so the id is the one the record minted and its creation event is \
   persisted. What remains asynchronous is downstream projection: graph, views \
   and vectors settle \
   afterwards.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the newly created resource, as the record minted \
   it.\"}},\"required\":[\"resourceId\"]},\"ErrorResponse\":{\"description\":\"The \
   body of every error the gateway answers, whatever the status and whatever \
   the route \226\128\148 including a path it does not \
   serve.\",\"type\":\"object\",\"properties\":{\"error\":{\"description\":\"What \
   went wrong, in a \
   sentence.\",\"type\":\"string\"},\"code\":{\"description\":\"A \
   machine-readable class, when the route defines \
   one.\",\"type\":\"string\"},\"hint\":{\"description\":\"What the caller can \
   do about it, when there is something to \
   say.\",\"type\":\"string\"},\"details\":{}},\"required\":[\"error\"]},\"EventMetadata\":{\"description\":\"Metadata \
   added at persistence time. Part of every StoredEvent. Integrity is provided \
   by git at the commit level (when gitSync is enabled), not by in-event \
   metadata \
   fields.\",\"type\":\"object\",\"properties\":{\"sequenceNumber\":{\"description\":\"Monotonic \
   position in the event log (ordering \
   authority)\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"sequenceNumber\"]},\"FragmentSelector\":{\"description\":\"W3C \
   Web Annotation FragmentSelector: a part of a PDF, named by an RFC 3778 \
   fragment, or of audio or video, named by a Media Fragments one. The \
   resource's media type says which of the two its value is read as, whether \
   or not `conformsTo` \
   does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
   fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of a PDF, \
   't=12.5,17' of audio or \
   video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
   identifying the fragment syntax \
   specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"GetAnnotationsResponse\":{\"type\":\"object\",\"properties\":{\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}},\"total\":{\"description\":\"Total \
   number of \
   annotations\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\",\"description\":\"Motivation \
   filter applied (if \
   any)\"}},\"required\":[\"annotations\",\"total\"]},\"GetResourceResponse\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"annotations\":{\"description\":\"All \
   annotations for the resource (highlights, references, assessments, \
   etc.)\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}}},\"required\":[\"resource\",\"annotations\"]},\"GivenTextKind\":{\"description\":\"Which \
   text a model is given beside a conversation: its `instructions`, or its \
   `tool-definitions`. Each is what the text's resource was made \
   as.\",\"type\":\"string\",\"enum\":[\"instructions\",\"tool-definitions\"]},\"GivenTextUpload\":{\"description\":\"The \
   multipart upload of a text a model is given beside a conversation: its \
   instructions, or the definitions of its tools. A client sends it to the \
   gateway's `POST /given-texts`, which forwards it untouched to the \
   Archivist's route of the same path. The same text is one resource, whoever \
   sends it and for whichever conversation, so an upload says nothing else of \
   it.\",\"type\":\"object\",\"properties\":{\"madeAs\":{\"$ref\":\"#/components/schemas/GivenTextKind\"},\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   text, in UTF-8. Tool definitions are JSON, spelled in any way: the \
   knowledge base keeps them as canonical JSON, so that the same tools are the \
   same \
   text.\"}},\"required\":[\"madeAs\",\"file\"]},\"Instrument\":{\"description\":\"One \
   thing an act was done with: a model, a text extractor, an application, a \
   pen. It is what the one who acted says, recorded as theirs and not checked. \
   Who acted is never said here: that is the event's `userId`, which the \
   gateway \
   verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
   the thing is called. A model's is the identifier its provider gives it \
   (e.g. gemma2:27b, \
   claude-sonnet-5).\",\"type\":\"string\",\"minLength\":1},\"provider\":{\"description\":\"Who \
   serves the thing, where somebody does (e.g. ollama, \
   anthropic).\",\"type\":\"string\",\"minLength\":1},\"version\":{\"description\":\"Which \
   version of the thing it \
   was.\",\"type\":\"string\",\"minLength\":1},\"settings\":{\"description\":\"How \
   the thing was set (e.g. temperature, maxTokens): names of the writer's \
   choosing, each with a number, true or false, or a text of at most 256 code \
   points. A name a credential goes by is refused; a credential under any \
   other name is recorded as any setting \
   is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"minProperties\":1,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"JobId\":{\"description\":\"A \
   job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
   `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a URL and \
   one name in a file system, and it is held to that wherever it enters: a \
   gateway refuses a payload that carries anything else. How one is made is no \
   part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"MadeAs\":{\"description\":\"What \
   a resource was made as, when it was made for a conversation: a `message` of \
   one, or a text a model was given, its `instructions` or its \
   `tool-definitions`. It is the Archivist's word, written when the resource \
   is made, and names no conversation: which one points to the resource is in \
   the conversation's own \
   log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"MessageUpload\":{\"description\":\"The \
   multipart upload of a turn with its message. A client sends it to the \
   gateway's `PUT /conversations/{conversationId}/turns/{turnId}`, which \
   forwards it untouched to the Archivist's route of the same path. The \
   Archivist makes the message a resource, chooses where its file goes, and \
   adds the turn. The two ids of the path name the turn, so an upload sent \
   again under them is the same \
   one.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   message's name, as its resource has it. The first turn's is the \
   conversation's title until the conversation is \
   named.\",\"type\":\"string\",\"minLength\":1},\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   message's bytes, as the part carries \
   them.\"},\"format\":{\"description\":\"Media type of the message (e.g. \
   text/markdown)\",\"type\":\"string\"},\"priorTurnId\":{\"$ref\":\"#/components/schemas/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"runId\":{\"$ref\":\"#/components/schemas/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"},\"instrument\":{\"description\":\"What the message was written \
   with, when the uploader says: a JSON-stringified array of Instrument, never \
   empty. The knowledge base records it on the event that makes the resource \
   and on the one that adds the turn, as the uploader's own \
   word.\",\"type\":\"string\"}},\"required\":[\"name\",\"file\",\"format\"]},\"Motivation\":{\"description\":\"Xynolog-supported \
   W3C Web Annotation motivations - \
   https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"OneOrMoreAgents\":{\"description\":\"One \
   Agent, or a non-empty list of them: the parties PROV-O and the Web \
   Annotation model let a resource or an annotation name in one place, as one \
   agent or \
   several.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
   string, or a non-empty list of them: a JSON-LD term that may take one value \
   or \
   several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
   URI, or a non-empty list of them: a JSON-LD term that may name one resource \
   or \
   several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
   the address a resource came from was learned, in the word of whoever \
   yielded the resource. 'given': the application the content was in handed \
   the address over with it. 'read': the address was looked for, as in the \
   page a browser had in front, so it may be the wrong one. 'stated': a person \
   typed the address, or corrected it. Never defaulted: an address whose \
   learning is not known is not \
   recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"PrincipalDid\":{\"description\":\"A \
   principal's DID, a person's or an agent's: `did:web:`, the domain of the \
   knowledge base that named them, `:users:` or `:agents:`, and their subject, \
   percent-encoded. It is as the gateway writes it \
   (definitions/tables/principals/cases.ml), so it has one spelling, and a \
   link that ends in one has one too. A `UserId` is any DID that did \
   something, and a knowledge base's own is one of those; this is the DID of \
   somebody it has a log \
   of.\",\"type\":\"string\",\"pattern\":\"^did:web(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*$\"},\"Representation\":{\"description\":\"A \
   specific, byte-addressable rendition of a resource \
   (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
   ID for this \
   representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/components/schemas/OneOrMoreStrings\",\"description\":\"Type(s), \
   e.g., schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
   type (e.g., text/markdown, \
   image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
   URI identifying where this rendition's bytes live. Only file:// is \
   supported (e.g. file://docs/overview.md). The single home of the storage \
   location: maintained across moves (yield:moved relocates it), absent when \
   the rendition has no stored \
   bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
   of the payload in \
   bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
   SHA-256 of the bytes, as 64 lower-case hexadecimal digits with nothing \
   before them. Whatever compares the checksums of two representations \
   compares this \
   text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
   encoding if \
   applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF BCP \
   47 language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
   (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
   (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
   (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/components/schemas/OneOrMoreUris\",\"description\":\"Profile/shape \
   the bytes conform to (e.g., a JSON profile or SVG \
   profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
   this rendition is for. `display`: what a reader shows and annotations \
   attach to, the resource's content; a resource has one. `source`: what the \
   display was made from, in the form it is edited in (a drawing beside its \
   picture, Markdown beside its PDF). `thumbnail`, `preview`, `optimized`: the \
   display made smaller or quicker to show. `anchored-text`: the content's \
   words and where each is. `other`: none of these. Where a rendition came \
   from is not said \
   here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
   checksum of the content an anchored text was read from, as its upload \
   states. A resource shows the text of its display's present bytes alone. An \
   event that adds one may be of a text read from content the resource had \
   before: where this is not the display's `checksum`, the text is not what \
   the display says. No other rendition has \
   it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   added this rendition to the resource: the verified sender of the upload, a \
   person or software alike. Never accepted from an uploader. The display has \
   none: the resource's `generator` made it. A rendition read from the graph, \
   as a search's may be, does not carry \
   it.\"},\"instrument\":{\"description\":\"What this rendition was made with, \
   each thing by its name, as the upload or command that gave its bytes \
   states: their own word, which nothing checks. New bytes for a resource's \
   display are a new rendition, so the display carries what they were made \
   with, or nothing where nothing was stated. A rendition read from the graph, \
   as a search's may be, does not carry \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1}},\"required\":[\"mediaType\"],\"additionalProperties\":true},\"RepresentationFields\":{\"description\":\"What \
   an upload states of a file it adds to a resource beside its \
   display.\",\"type\":\"object\",\"properties\":{\"format\":{\"description\":\"Media \
   type of the file (e.g. application/pdf, image/png): one the media-type \
   registry \
   has.\",\"type\":\"string\"},\"rel\":{\"$ref\":\"#/components/schemas/AddedRepresentationRole\"},\"storageUri\":{\"description\":\"Where \
   the file goes in the working tree (file://...). No part of its path begins \
   with a `.`, unless it is `.` alone. No other file is there, and no resource \
   holds one there, by whatever name of the place, though the file be \
   gone.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF BCP 47 \
   language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"instrument\":{\"description\":\"What this \
   file was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   adds the file, as the uploader's own word, and the representation shows it. \
   The display, and each other file, says its \
   own.\",\"type\":\"string\"}},\"required\":[\"format\",\"rel\",\"storageUri\"]},\"RepresentationNotFound\":{\"description\":\"The \
   Archivist's 404 for a resource's bytes: an ErrorResponse whose `code` says \
   which half of the lookup failed \226\128\148 `resource` when the record \
   holds no such resource, `representation` when it holds the resource but not \
   its bytes, or no representation with the checksum asked for. Each reader \
   answers the two \
   differently.\",\"allOf\":[{\"$ref\":\"#/components/schemas/ErrorResponse\"},{\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"resource\",\"representation\"]}},\"required\":[\"code\"]}]},\"RepresentationUpload\":{\"description\":\"The \
   multipart upload that adds a representation to a resource: the file, and \
   its RepresentationFields. A client sends it to the gateway's `POST \
   /resources/{id}/representations`; the gateway forwards it untouched to the \
   Archivist's, which stores the bytes and records the \
   representation.\",\"allOf\":[{\"$ref\":\"#/components/schemas/RepresentationFields\"},{\"type\":\"object\",\"properties\":{\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"}},\"required\":[\"file\"]}]},\"ResourceAtChecksum\":{\"description\":\"A \
   resource, and the content it had when it was pointed to: the checksum of \
   its display, as the Archivist read it from its \
   record.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"contentChecksum\":{\"description\":\"SHA-256 \
   of the \
   content\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"contentChecksum\"],\"additionalProperties\":false},\"ResourceDescriptor\":{\"description\":\"Metadata \
   about a resource (1:1 with its URI). JSON-LD subject is @id. Link to \
   concrete bytes via \
   representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
   context; URI, object, or array of \
   these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource being \
   described.\"},\"@type\":{\"$ref\":\"#/components/schemas/OneOrMoreStrings\",\"description\":\"Type(s) \
   of the resource (IRIs/CURIEs via \
   @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
   identifiers (e.g., DOI, \
   URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/components/schemas/OneOrMoreStrings\",\"description\":\"Topics \
   (IRIs or \
   strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
   references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
   PROV: the resource, or resources, this one was derived from, each by its \
   id\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"W3C \
   PROV \226\128\148 every party responsible for this resource, derived by the \
   knowledge base at creation from verified identities: `[requester, \
   generator]` for a resource a job made, collapsed to the one agent when the \
   requester made it. Never accepted from an \
   emitter.\"},\"generator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   made this resource (W3C Web Annotation model): the verified emitter of the \
   write that created it, a person or software alike. Never accepted from an \
   emitter. What the maker used is `instrument`. A descriptor read from the \
   graph, as a search's may be, does not carry \
   it.\"},\"instrument\":{\"description\":\"What the resource was made with, \
   each thing by its name, as the upload or command that made it states: its \
   maker's own word, which nothing checks. It says how the resource came to \
   be, so new content leaves it as it is; what the new content was made with \
   is on the resource's display. A clone's is its own, and never its source's. \
   A descriptor read from the record carries it when one was stated. One read \
   from the graph, as a search's may be, does not carry \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"conformsTo\":{\"$ref\":\"#/components/schemas/OneOrMoreUris\",\"description\":\"Profile/shape \
   URI this resource description conforms \
   to.\"},\"availableFormats\":{\"description\":\"Convenience set summarizing \
   media types across \
   representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
   or referenced byte-level renditions of this resource, each with its `rel`. \
   The one whose `rel` is `display` is the resource's \
   content.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
   Whether this resource is \
   archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
   Entity types for this \
   resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
   Whether this resource is a \
   draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/components/schemas/MadeAs\",\"description\":\"What \
   the resource was made as, when it was made for a conversation, as its \
   `yield:created` records it. Absent for any other: a clone of a message is a \
   document of its own, and a document a turn points to stays \
   one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Application-specific: \
   ID of annotation that triggered \
   generation\"},\"sourceResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Application-specific: \
   ID of source resource for \
   clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/components/schemas/ResourceOrigin\",\"description\":\"The \
   address this resource came from and how it was learned, as its \
   `yield:created` records them. It says how the resource came to be, so new \
   content leaves it as it is. A descriptor read from the record carries it \
   when one was stated. One read from the graph, as a search's may be, does \
   not carry it. A clone has none of its own; its source, `sourceResourceId`, \
   may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceId\":{\"description\":\"A \
   resource's id: a name, never the resource's URI or a path. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceOrigin\":{\"description\":\"The \
   address a resource came from, and how that address was learned. A whole \
   page and a passage of it have the same one: nothing here says which the \
   resource is. It is the word of whoever yielded the resource: the knowledge \
   base records it and does not check \
   it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
   the content was: any absolute URI, a web page's (`https:`) or a mail \
   message's (`message:`) among them. A reader makes a link of it only when it \
   knows the scheme to be safe to \
   open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/components/schemas/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false},\"ResourceUpload\":{\"description\":\"The \
   multipart upload that creates a resource. A client sends it to the \
   gateway's `POST /resources`; the gateway forwards it untouched to the \
   Archivist's `POST /resources`, which stores the bytes and records the \
   resource. One body, two hops. Who made the resource and who asked for it \
   are never sent: the knowledge base derives `generator`, `creator` and \
   `wasAttributedTo` from the verified uploader and the cited \
   job.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"Human-readable \
   resource \
   name\",\"type\":\"string\"},\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   bytes, as the part carries them: the resource's \
   display.\"},\"representation\":{\"description\":\"Further files of the \
   resource, a part each: its representations beside the display. Each is \
   stored and recorded as `POST /resources/{id}/representations` \
   does.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Binary\"}},\"representationFields\":{\"description\":\"What \
   the `representation` parts are: a JSON-stringified array of \
   RepresentationFields, one for each part, in the parts' order. Absent when \
   there is none.\",\"type\":\"string\"},\"format\":{\"description\":\"Media \
   type of the content (e.g. text/plain, text/markdown, \
   image/png)\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Where \
   the content lives (file://... for local). Required \226\128\148 the client \
   names the location; the server does not derive one. No part of its path \
   begins with a `.`, unless it is `.` alone. No other file is there, and no \
   resource holds one there, by whatever name of the place, though the file be \
   gone.\",\"type\":\"string\"},\"language\":{\"description\":\"ISO 639-1 \
   language \
   code\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"JSON-stringified \
   array of entity type \
   names\",\"type\":\"string\"},\"sourceAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   annotation the content was made for, when it was made for one. Nested into \
   generatedFrom.annotationId on the persisted \
   event.\"},\"sourceResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the content was made from, which that annotation is on. Nested \
   into generatedFrom.resourceId on the persisted \
   event.\"},\"generationPrompt\":{\"description\":\"What whoever made the \
   content was asked for, in the words they were asked \
   in.\",\"type\":\"string\"},\"originatedFrom\":{\"description\":\"The \
   address the content came from and how it was learned: a JSON-stringified \
   ResourceOrigin. Absent when the uploader knows \
   none.\",\"type\":\"string\"},\"instrument\":{\"description\":\"What the \
   content was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   creates the resource, as the uploader's own word. Each file of \
   `representation` states its own in \
   `representationFields`.\",\"type\":\"string\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this resource fulfils, when a worker is creating it. Forwarded onto \
   yield:create; the knowledge base derives who requested the resource from \
   the cited job's own events, and refuses a worker-role create that cites \
   none. Absent for a person's own \
   upload.\"},\"isDraft\":{\"description\":\"'true' or 'false' \226\128\148 \
   whether the resource is a \
   draft\",\"type\":\"string\"},\"cloneToken\":{\"description\":\"A clone \
   token from `yield:clone-token-requested`. With it, the resource is created \
   as a clone of the token's source, inheriting its entity types; `language`, \
   `entityTypes`, `originatedFrom`, `sourceAnnotationId`, `sourceResourceId` \
   and `generationPrompt` are then not read. `instrument` is: it says what the \
   clone was made \
   with.\",\"type\":\"string\"},\"archiveOriginal\":{\"description\":\"With \
   `cloneToken`: 'true' archives the source once the clone \
   exists.\",\"type\":\"string\"}},\"required\":[\"name\",\"file\",\"format\",\"storageUri\"]},\"RunId\":{\"description\":\"The \
   id of a run of a model, which is its own within its conversation. 1 to 128 \
   of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
   and `-`. Whoever starts the run chooses \
   it.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Selector\":{\"description\":\"One \
   W3C selector: a way of finding a segment of a resource. Tell them apart by \
   `type`, which is required on each and \
   single-valued.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/TextPositionSelector\"},{\"$ref\":\"#/components/schemas/TextQuoteSelector\"},{\"$ref\":\"#/components/schemas/SvgSelector\"},{\"$ref\":\"#/components/schemas/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/components/schemas/TextPositionSelector\",\"TextQuoteSelector\":\"#/components/schemas/TextQuoteSelector\",\"SvgSelector\":\"#/components/schemas/SvgSelector\",\"FragmentSelector\":\"#/components/schemas/FragmentSelector\"}}},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource this body leads \
   to\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"The \
   part of `source` this body leads to, where it leads to a part: a generated \
   text's citation names the passage it cites so. Absent where it leads to the \
   resource as a \
   whole.\"},\"purpose\":{\"$ref\":\"#/components/schemas/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"}},\"required\":[\"type\",\"source\"]},\"StoredEventResponse\":{\"description\":\"A \
   persisted domain event with metadata. Flat shape \226\128\148 event fields \
   and metadata are \
   peers.\",\"type\":\"object\",\"properties\":{\"id\":{\"description\":\"Unique \
   event ID (UUID)\",\"type\":\"string\"},\"type\":{\"description\":\"Event \
   type (flow verb name, e.g. \
   mark:added)\",\"type\":\"string\"},\"timestamp\":{\"description\":\"When \
   the event \
   occurred\",\"type\":\"string\",\"format\":\"date-time\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the user who triggered the \
   event\"},\"instrument\":{\"description\":\"What the emitter did this with, \
   each thing by its name, as the command or upload that appended this event \
   states it: their own word, which nothing checks. Who they are, `userId`, is \
   verified. Absent when they stated nothing, and on an event no emitter's \
   command \
   appended.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource whose stream the event is in. Absent from an event of any other \
   stream.\"},\"version\":{\"description\":\"Event schema \
   version\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"payload\":{\"description\":\"Event-type-specific \
   payload\",\"type\":\"object\",\"additionalProperties\":true},\"metadata\":{\"$ref\":\"#/components/schemas/EventMetadata\"}},\"required\":[\"id\",\"type\",\"timestamp\",\"userId\",\"version\",\"payload\",\"metadata\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
   markup defining the region (must include xmlns \
   attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: where the selected text \
   starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: just past where the selected text \
   ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
   text content (e.g., entity type \
   name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/components/schemas/BodyPurpose\",\"description\":\"Why \
   this body is included\"},\"format\":{\"description\":\"MIME type (defaults \
   to text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
   47 language \
   tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"ToolArgument\":{\"description\":\"A \
   value within a tool call's arguments: any JSON, with no member, at any \
   depth, under a name a credential goes \
   by.\",\"type\":[\"object\",\"array\",\"string\",\"number\",\"boolean\",\"null\"],\"additionalProperties\":{\"$ref\":\"#/components/schemas/ToolArgument\"},\"propertyNames\":{\"not\":{\"enum\":[\"token\",\"cloneToken\",\"accessToken\",\"access_token\",\"refreshToken\",\"refresh_token\",\"apiKey\",\"api_key\",\"clientSecret\",\"client_secret\",\"secret\",\"password\",\"authorization\",\"Authorization\",\"x-api-key\",\"x-goog-api-key\"]}},\"items\":{\"$ref\":\"#/components/schemas/ToolArgument\"}},\"ToolArguments\":{\"description\":\"A \
   tool call's arguments, by name, as the model gave them, in no model API's \
   shape. A member under a name a credential goes by is refused, however deep \
   in them it is; a credential under any other name is recorded as any \
   argument \
   is.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/ToolArgument\"},\"propertyNames\":{\"not\":{\"enum\":[\"token\",\"cloneToken\",\"accessToken\",\"access_token\",\"refreshToken\",\"refresh_token\",\"apiKey\",\"api_key\",\"clientSecret\",\"client_secret\",\"secret\",\"password\",\"authorization\",\"Authorization\",\"x-api-key\",\"x-goog-api-key\"]}}},\"ToolCallMade\":{\"description\":\"A \
   tool call of a run, with what became of \
   it.\",\"type\":\"object\",\"properties\":{\"callId\":{\"$ref\":\"#/components/schemas/CallId\"},\"tool\":{\"description\":\"The \
   tool's name, as the model was given \
   it.\",\"type\":\"string\",\"minLength\":1},\"arguments\":{\"$ref\":\"#/components/schemas/ToolArguments\"},\"result\":{\"$ref\":\"#/components/schemas/ToolCallResult\",\"description\":\"What \
   became of it. Absent until that is recorded: the call was cut off, or is \
   under \
   way.\"}},\"required\":[\"callId\",\"tool\",\"arguments\"],\"additionalProperties\":false},\"ToolCallOutcome\":{\"description\":\"What \
   became of a tool call: the tool `returned`, it `failed`, or the person \
   `declined` the call, so that it was never \
   made.\",\"type\":\"string\",\"enum\":[\"returned\",\"failed\",\"declined\"]},\"ToolCallResult\":{\"description\":\"What \
   became of a tool call, and what the model was told, as the conversation's \
   log recorded \
   it.\",\"type\":\"object\",\"properties\":{\"outcome\":{\"$ref\":\"#/components/schemas/ToolCallOutcome\"},\"told\":{\"description\":\"What \
   the model was told of it, word for word: the tool's result, its failure, or \
   that the person \
   declined.\",\"type\":\"string\"},\"by\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   recorded it: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they recorded it with, \
   by their own account: the application, or the program that ran the tool. \
   Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"returned\":{\"description\":\"When \
   it was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"outcome\",\"told\",\"by\",\"returned\"],\"additionalProperties\":false},\"ToolCallsMade\":{\"description\":\"The \
   tools a model called at once in a run, and what it said beside \
   them.\",\"type\":\"object\",\"properties\":{\"said\":{\"description\":\"What \
   the model said beside its calls, in its own words. Absent when it said \
   nothing.\",\"type\":\"string\",\"minLength\":1},\"calls\":{\"description\":\"Each \
   call, in the order the model made \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ToolCallMade\"},\"minItems\":1},\"by\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   recorded the calls: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What the calls were made \
   with, by their own account. Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Instrument\"},\"minItems\":1},\"called\":{\"description\":\"When \
   the calls were recorded, before any was \
   run.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"calls\",\"by\",\"called\"],\"additionalProperties\":false},\"TurnId\":{\"description\":\"A \
   turn's id, which is its own within its conversation. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   Whoever adds the turn chooses it, and sends it again with every attempt at \
   that \
   turn.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"UserId\":{\"description\":\"The \
   identity of whoever did something, a person or a software agent alike: a \
   DID (`did:web:<domain>:users:<subject>`, \
   `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a \
   name, an address, or a row in a table. What follows `did:` is not \
   constrained further: a subject is the issuer's, percent-encoded, and that \
   encoding leaves some punctuation as it \
   is.\",\"type\":\"string\",\"pattern\":\"^did:\\\\S+$\"}},\"securitySchemes\":{\"serviceAccount\":{\"type\":\"http\",\"scheme\":\"bearer\",\"bearerFormat\":\"JWT\",\"description\":\"`Authorization: \
   Bearer <JWT>` from the knowledge base's trusted issuer \226\128\148 the \
   issuer and audience the `bearerAuth` scheme of the gateway's API names \
   \226\128\148 carrying `xynolog-service` in its flat `roles` claim: the \
   account of one of this knowledge base's own services. Neither a person nor \
   a worker calls the Archivist; the gateway does, as itself, and so do the \
   stack's other services.\"}}}}"
[@@ocaml.doc "The Archivist's OpenAPI document, bundled whole."]

let service_schemas =
  "{\"$schema\":\"http://json-schema.org/draft-07/schema#\",\"definitions\":{\"AddRepresentationResponse\":{\"description\":\"The \
   representation an upload added, as the resource now holds it. Bytes the \
   resource held already add nothing, and the answer is the representation \
   that holds them: its `rel` and `storageUri` are its own, and may not be the \
   upload's.\",\"type\":\"object\",\"properties\":{\"representation\":{\"$ref\":\"#/definitions/Representation\"}},\"required\":[\"representation\"]},\"AddedRepresentationRole\":{\"description\":\"What \
   a file added to a resource is for, as Representation's `rel` says it. Never \
   `display`: a resource has one, the file it was created with. Never \
   `anchored-text`: AnchoredTextFields is what an upload states of \
   one.\",\"type\":\"string\",\"enum\":[\"source\",\"thumbnail\",\"preview\",\"optimized\",\"other\"]},\"Agent\":{\"description\":\"Who \
   did something, or asked for it: a Web Annotation / W3C PROV Agent, \
   identified by its DID and nothing else. Discriminated by @type: Person or \
   Software (named member schemas: AgentPerson, AgentSoftware). The two are \
   peers, and are described alike. What an agent used is no part of who it is: \
   an act says that in its \
   `instrument`.\",\"oneOf\":[{\"$ref\":\"#/definitions/AgentPerson\"},{\"$ref\":\"#/definitions/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/definitions/AgentPerson\",\"Software\":\"#/definitions/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
   human participant, the Person branch of Agent: who they are, and nothing \
   else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
   identifier (e.g. \
   did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
   name. ABSENT until resolved: a Person is identified by `@id` and nothing \
   else, and what they are called is recorded once per change, in a log of \
   their own, and filled in when a record is read. An artifact therefore never \
   freezes a name, which is what lets a correction reach every artifact its \
   subject ever wrote. Absent also means genuinely unknown \226\128\148 a DID \
   this knowledge base has no profile \
   for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
   software peer, the Software branch of Agent: an agent, which is an account \
   as a person is. It is who it is, and nothing else: the model it ran, and \
   how that was set, are its act's `instrument`. Its `name` is no part of what \
   the knowledge base writes: what its issuer calls it is its profile, and \
   readers fill it in, as they do a \
   person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
   agent's DID: did:web:<domain>:agents:<subject>, its account at the \
   knowledge base's \
   issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
   the agent is called. ABSENT until resolved: filled in from its profile when \
   a record is read, as a Person's name is. Absent also where its issuer has \
   given it no name. Not \
   parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AnchorRect\":{\"description\":\"Where \
   a clicked annotation's element is on the viewer's screen: its rectangle in \
   viewport pixels, as a DOM rectangle states it. A viewer's own geometry: it \
   rides a viewer's local frames, and a frame another participant's screen \
   receives carries \
   none.\",\"type\":\"object\",\"properties\":{\"x\":{\"description\":\"The \
   rectangle's horizontal \
   origin.\",\"type\":\"number\"},\"y\":{\"description\":\"The rectangle's \
   vertical origin.\",\"type\":\"number\"},\"width\":{\"description\":\"The \
   rectangle's width.\",\"type\":\"number\"},\"height\":{\"description\":\"The \
   rectangle's height.\",\"type\":\"number\"},\"top\":{\"description\":\"The \
   rectangle's top \
   edge.\",\"type\":\"number\"},\"right\":{\"description\":\"The rectangle's \
   right edge.\",\"type\":\"number\"},\"bottom\":{\"description\":\"The \
   rectangle's bottom \
   edge.\",\"type\":\"number\"},\"left\":{\"description\":\"The rectangle's \
   left \
   edge.\",\"type\":\"number\"}},\"required\":[\"x\",\"y\",\"width\",\"height\",\"top\",\"right\",\"bottom\",\"left\"]},\"AnchoredText\":{\"description\":\"Text \
   paired with the geometry that indexes it \226\128\148 the minimum needed to \
   turn a range of the text, two offsets counted in Unicode code points, into \
   a selection, or a rectangle into a quote. Whole-resource: a producer \
   iterates page by page, but every consumer wants one \
   map.\",\"type\":\"object\",\"properties\":{\"text\":{\"description\":\"Reading-order \
   text of the whole \
   resource.\",\"type\":\"string\"},\"items\":{\"description\":\"Positioned \
   runs indexing `text`, roughly one per \
   word.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/PdfTextItem\"}}},\"required\":[\"text\",\"items\"]},\"AnchoredTextAbsent\":{\"description\":\"There \
   is no coordinate map to serve, and WHY \226\128\148 the distinction a bare \
   null could not carry.\\n\\nOne member covers both absences because neither \
   carries a payload; `kind` alone is the fact. Retryability is legible from \
   the name, deliberately: a caller must not need a lookup table to decide \
   whether to come \
   back.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant, \
   sharing the `kind` field with the ExtractedText/ExtractionDeclined members \
   so the whole answer is one flat union.\\n\\n`not-yet` \226\128\148 the \
   resource's media type has text that is derived by reading its content, and \
   nobody has added a text read from the display's present bytes. \
   RETRY.\\n\\n`no-map` \226\128\148 the resource's media type has no derived \
   text, or the resource has no display. TERMINAL, while its display is of \
   that \
   type.\",\"type\":\"string\",\"enum\":[\"not-yet\",\"no-map\"]}},\"required\":[\"kind\"]},\"AnchoredTextAnswer\":{\"description\":\"What \
   a reader gets when it asks for a resource's coordinate map: the map, a \
   decline, or a named absence.\\n\\nDistinct from `ExtractionOutcome` on \
   purpose. That type is what an extractor RETURNS, which can never be 'not \
   yet'. This is the read answer, which can, so widening ExtractionOutcome \
   itself would have put an impossible state into an extraction's own \
   type.\\n\\nFlat, one discriminant: every member carries `kind`, rather than \
   nesting an outcome inside a status envelope and giving the wire two `kind` \
   fields at different \
   depths.\",\"oneOf\":[{\"$ref\":\"#/definitions/ExtractedText\"},{\"$ref\":\"#/definitions/ExtractionDeclined\"},{\"$ref\":\"#/definitions/AnchoredTextAbsent\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/definitions/ExtractedText\",\"declined\":\"#/definitions/ExtractionDeclined\",\"not-yet\":\"#/definitions/AnchoredTextAbsent\",\"no-map\":\"#/definitions/AnchoredTextAbsent\"}}},\"AnchoredTextFields\":{\"description\":\"What \
   an upload states of an anchored text it adds to a resource. It names no \
   place: the Archivist chooses it. The text belongs to the content it was \
   read from, which has at most one, so the one added takes the place of that \
   content's. The resource shows the one of its display's present \
   bytes.\",\"type\":\"object\",\"properties\":{\"format\":{\"description\":\"The \
   media type of an anchored text, which no upload gives a file of another \
   `rel`. The bytes are a \
   PageAnchoredText.\",\"type\":\"string\",\"enum\":[\"application/vnd.xynolog.anchored-text+json\"]},\"rel\":{\"type\":\"string\",\"enum\":[\"anchored-text\"]},\"contentChecksum\":{\"description\":\"The \
   checksum of the bytes this text was read from: the display's, or those of a \
   content it had before, as when it was given new content while the text was \
   read. The upload is refused where the display never had \
   them.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"},\"replaces\":{\"description\":\"The \
   checksum of the anchored text this one takes the place of, which is the one \
   read from the same bytes. Absent where there is none. The upload is refused \
   where those bytes have another by \
   now.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this text is added for: one that yields it, or the one that made the \
   resource. The knowledge base records it, holds the upload to that job, and \
   refuses a worker-role upload that cites none. Absent for a person's \
   own.\"},\"language\":{\"description\":\"IETF BCP 47 language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"instrument\":{\"description\":\"What this \
   file was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   adds the file, as the uploader's own word, and the representation shows it. \
   The display, and each other file, says its \
   own.\",\"type\":\"string\"}},\"required\":[\"format\",\"rel\",\"contentChecksum\"],\"not\":{\"required\":[\"storageUri\"]}},\"AnchoredTextJobDone\":{\"description\":\"What \
   a `yield` job that yields an anchored text reports, where it read a text or \
   added nothing. Where the resource has no text to read, that is added as a \
   decline, and the job reports \
   JobDeclined.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"What \
   became of the text. `added`: the content has it. The rest say why nothing \
   was added. `other-media-type`: the resource has no display, or one that is \
   not of the job's `mediaType`. `already-there`: the content has an anchored \
   text, and the job does not name it as the one to replace. \
   `content-unrecorded`: the display's file holds bytes the record does not \
   say it has, as when new content was saved there and is not recorded \
   yet.\",\"type\":\"string\",\"enum\":[\"added\",\"other-media-type\",\"already-there\",\"content-unrecorded\"]},\"contentChecksum\":{\"description\":\"The \
   content this is about, on a job that was to add a resource's anchored text: \
   the checksum of the bytes the job read, or, where it read none, of the \
   display's by the record. Absent where the record has none to name, since \
   the resource has no display or its file holds bytes the record does not say \
   it has; and on any other \
   job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnchoredTextJobParams\":{\"description\":\"The \
   parameters of a `yield` job that yields a resource's anchored text. The \
   resource is the `job:create`'s own `resourceId`. Whoever holds the job \
   reads the bytes the resource's display has when it begins, and adds the \
   text to the resource as theirs, or a decline that says why they have \
   none.\",\"type\":\"object\",\"properties\":{\"yields\":{\"type\":\"string\",\"enum\":[\"anchored-text\"]},\"mediaType\":{\"$ref\":\"#/definitions/DerivedTextMediaType\",\"description\":\"The \
   media type of the resource's display, without its parameters and in lower \
   case: of the file the text is read from, which a worker says it reads. \
   Where the display is of another type, nothing is \
   added.\"},\"replaces\":{\"description\":\"The checksum of the anchored text \
   this one is to take the place of. Where the bytes the display has by then \
   have a text that is not named here, nothing is added. Where they have none, \
   this says \
   nothing.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"yields\",\"mediaType\"],\"additionalProperties\":false},\"AnchoredTextUpload\":{\"description\":\"The \
   multipart upload that adds an anchored text to a resource: the file, and \
   its AnchoredTextFields. It is sent and forwarded as a RepresentationUpload \
   is, and by the same \
   routes.\",\"allOf\":[{\"$ref\":\"#/definitions/AnchoredTextFields\"},{\"type\":\"object\",\"properties\":{\"file\":{\"$ref\":\"#/definitions/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"}},\"required\":[\"file\"]}]},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"W3C \
   Web Annotation JSON-LD \
   context\",\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\"},\"type\":{\"description\":\"W3C \
   Annotation \
   type\",\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\"},\"id\":{\"$ref\":\"#/definitions/AnnotationId\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"},\"target\":{\"description\":\"W3C \
   Web Annotation target: the id of the resource annotated, when the whole of \
   it is, or an object with source and optional selector \
   (fragment)\",\"oneOf\":[{\"$ref\":\"#/definitions/ResourceId\"},{\"$ref\":\"#/definitions/AnnotationTarget\"}]},\"body\":{\"$ref\":\"#/definitions/AnnotationBodies\",\"description\":\"W3C \
   Web Annotation body. Optional per the W3C spec \226\128\148 annotations \
   whose motivation alone is meaningful (highlighting) legitimately omit it. \
   Present values are either a single body or a non-empty array of bodies; \
   there is no empty \
   array.\"},\"creator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Web \
   Annotation creator \226\128\148 whom the annotation was made for. DERIVED \
   by the knowledge base at write time, never accepted from an emitter (a \
   payload carrying it is refused): the verified emitter of the write, or, \
   when the write cites a job, whoever that job was for. A Person for \
   human-requested work; a Software peer for autonomous-agent \
   work.\"},\"created\":{\"description\":\"When the annotation was MADE \
   \226\128\148 the authoring moment, carried from the event that created it. \
   Not when a projection happened to write it: a store that rebuilds from the \
   log must preserve this value, never restamp \
   it.\",\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Web \
   Annotation generator \226\128\148 who made the annotation: the verified \
   emitter of the write, a person or software alike. DERIVED by the knowledge \
   base at write time, never accepted from an emitter (a payload carrying it \
   is refused). It is the `creator` too, unless one agent asked for the work \
   and another did it. What the maker used is \
   `instrument`.\"},\"wasAttributedTo\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo \226\128\148 every party responsible for this annotation, \
   DERIVED by the knowledge base from `creator` and `generator`: `[creator, \
   generator]` when one agent asked for the work and another did it; collapsed \
   to the one agent when they are the same. Never accepted from an \
   emitter.\"},\"instrument\":{\"description\":\"What the annotation was made \
   with, each thing by its name, as the write that made it states: its maker's \
   own word, which nothing checks. What a later act was done with, an edit of \
   the body among them, is on that act's own event and never here. Set by the \
   knowledge base from the event that made the annotation: a write states it \
   beside the annotation, and one that carries it here is refused. Xynolog's \
   own member: the Web Annotation model has none for \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationAddedPayload\":{\"description\":\"Payload \
   for mark:added domain \
   event\",\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/definitions/Annotation\"},\"contentChecksum\":{\"description\":\"SHA-256 \
   of resource content at annotation \
   time\",\"type\":\"string\"}},\"required\":[\"annotation\"]},\"AnnotationBodies\":{\"description\":\"What \
   an annotation's `body` holds: one body, or a non-empty list of them. There \
   is no empty list: an annotation with nothing to say has no \
   `body`.\",\"oneOf\":[{\"$ref\":\"#/definitions/AnnotationBody\"},{\"description\":\"Non-empty \
   array of mixed TextualBody (tagging) and SpecificResource (linking) \
   bodies\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/AnnotationBody\"},\"minItems\":1}]},\"AnnotationBody\":{\"description\":\"An \
   annotation's body: a TextualBody carries text the annotation states (entity \
   tags, descriptions, comments), a SpecificResource points at what it links \
   to. Tell them apart by `type`, which is required on both and single-valued \
   \226\128\148 a consumer never has to probe for which fields happen to be \
   present.\",\"oneOf\":[{\"$ref\":\"#/definitions/TextualBody\"},{\"$ref\":\"#/definitions/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/definitions/TextualBody\",\"SpecificResource\":\"#/definitions/SpecificResource\"}}},\"AnnotationBodyUpdatedPayload\":{\"description\":\"Payload \
   for mark:body-updated domain \
   event\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/BodyOperation\"}}},\"required\":[\"annotationId\",\"operations\"]},\"AnnotationId\":{\"description\":\"An \
   annotation's id: a name, never the annotation's URI. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationReference\":{\"description\":\"An \
   annotation elsewhere that refers to a \
   resource.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"id\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Reference \
   annotation ID\"},\"resourceName\":{\"description\":\"Name of the resource \
   containing the reference. Absent where no description of that resource is \
   held, and where its name is \
   empty.\",\"type\":\"string\",\"minLength\":1},\"target\":{\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"ID \
   of resource containing the \
   reference\"},\"selector\":{\"type\":\"object\",\"properties\":{\"exact\":{\"description\":\"The \
   selected text that references this \
   resource\",\"type\":\"string\"}},\"required\":[\"exact\"]}},\"required\":[\"source\",\"selector\"]}},\"required\":[\"kind\",\"id\",\"target\"]},\"AnnotationRemovedPayload\":{\"description\":\"Payload \
   for mark:removed domain \
   event\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"annotationId\"]},\"AnnotationSelector\":{\"description\":\"What \
   the `selector` of a target, or of a body that links to a passage, holds: \
   one W3C selector, or several of the same \
   segment.\",\"oneOf\":[{\"$ref\":\"#/definitions/Selector\"},{\"description\":\"Several \
   selectors of the same segment, each a different way of finding \
   it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Selector\"}}]},\"AnnotationTarget\":{\"description\":\"W3C \
   Web Annotation target object - source is required, selector is \
   optional\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Stated \
   by the annotation of a span: the target is a part of its source, which the \
   selector picks out. An annotation of a resource as a whole states \
   none.\",\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   id of the resource being \
   annotated\"},\"selector\":{\"$ref\":\"#/definitions/AnnotationSelector\",\"description\":\"Optional \
   selector to identify a specific segment of the source \
   resource\"}},\"required\":[\"source\"]},\"ArchivistConfig\":{\"description\":\"Everything \
   the Archivist reads at boot: nothing in it is defaulted by the Archivist. \
   The launcher writes it for the Archivist it starts, from the knowledge \
   base's stack documents, and the Archivist reads it from the path its \
   `--config` flag names (its image passes `/etc/xynolog/archivist.json`). \
   Started without `--config`, or with a path that names no file, the \
   Archivist refuses to start and says which. No secret is a value here. What \
   the knowledge base says of itself is not here either: its name, its \
   `site.domain` and its `git.sync` are read from the committed \
   `.xynolog/config.yaml` of the tree at `root`. The Archivist's other inputs \
   are the environment variables \
   definitions/tables/service_environment/variables.ml lists for it. A \
   document that is not this schema's is refused at boot, by its first fault \
   (definitions/tables/service_environment/boot_refusals.ml's \
   `invalid`).\",\"type\":\"object\",\"properties\":{\"gatewayUrl\":{\"description\":\"The \
   URL the Archivist reaches the gateway at: its only route to the \
   bus.\",\"type\":\"string\",\"minLength\":1},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the Archivist's service account signs in at, and whose tokens it \
   admits callers of its HTTP surface by.\"},\"root\":{\"description\":\"The \
   knowledge base's working tree: the directory holding `.xynolog/`. The event \
   log, the content and the committed config are under \
   it.\",\"type\":\"string\",\"minLength\":1},\"stateHome\":{\"description\":\"The \
   state volume, this knowledge base's alone: the Archivist keeps the \
   knowledge base's views and projections in it, at its \
   top.\",\"type\":\"string\",\"minLength\":1},\"engines\":{\"$ref\":\"#/definitions/ArchivistEngines\"},\"port\":{\"description\":\"The \
   port the Archivist's HTTP surface answers on, `/health` \
   included.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"skipRebuild\":{\"description\":\"Whether \
   the Archivist serves the views it finds at boot instead of rebuilding them \
   from the event log \
   first.\",\"type\":\"boolean\"},\"staging\":{\"description\":\"The bounds on \
   how far the staging driver may run behind the working tree, in \
   milliseconds. A knowledge base that does not sync git stages nothing, and \
   reads \
   neither.\",\"type\":\"object\",\"properties\":{\"flushMs\":{\"description\":\"The \
   quiet period after the last change before pending changes are \
   staged.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"maxWaitMs\":{\"description\":\"The \
   longest a change waits to be staged while others keep arriving, measured \
   from the oldest pending \
   change.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"flushMs\",\"maxWaitMs\"],\"additionalProperties\":false},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"gatewayUrl\",\"identity\",\"root\",\"stateHome\",\"engines\",\"port\",\"skipRebuild\",\"staging\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"ArchivistEngines\":{\"description\":\"The \
   engine for each job and each Librarian actor, behind `browse:engines`: a \
   provider and a model, and no credential. It is the knowledge base's \
   Inference document's `engines` as they stand, with no fallback, so a job or \
   an actor absent here has no \
   engine.\",\"type\":\"object\",\"properties\":{\"jobs\":{\"description\":\"The \
   engine each job is done with when software does it, keyed as a job \
   description is: by `jobType`, for `mark` by motivation, and for `yield` by \
   what is \
   yielded.\",\"type\":\"object\",\"properties\":{\"mark\":{\"description\":\"The \
   engine for `mark` jobs of each \
   motivation.\",\"type\":\"object\",\"properties\":{\"highlighting\":{\"$ref\":\"#/definitions/Engine\"},\"commenting\":{\"$ref\":\"#/definitions/Engine\"},\"assessing\":{\"$ref\":\"#/definitions/Engine\"},\"linking\":{\"$ref\":\"#/definitions/Engine\"},\"tagging\":{\"$ref\":\"#/definitions/Engine\"}},\"additionalProperties\":false},\"yield\":{\"description\":\"The \
   engine for `yield` jobs of each thing a model \
   yields.\",\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/definitions/Engine\"}},\"additionalProperties\":false}},\"additionalProperties\":false},\"actors\":{\"description\":\"The \
   engine each Librarian actor that calls a model \
   asks.\",\"type\":\"object\",\"properties\":{\"gatherer\":{\"$ref\":\"#/definitions/Engine\"},\"matcher\":{\"$ref\":\"#/definitions/Engine\"}},\"additionalProperties\":false}},\"required\":[\"jobs\",\"actors\"],\"additionalProperties\":false},\"ArchivistEventsResponse\":{\"description\":\"A \
   page of one stream's events from one sequence number, inclusive, in log \
   order, and the sequence number of the stream's last event: the Archivist's \
   answer to `GET /events/` and a stream's \
   name.\",\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/StoredEventResponse\"}},\"lastSequence\":{\"description\":\"The \
   sequence number of the stream's last event when it was read: 0 for a stream \
   with none, and for one that is not there. More events follow the page while \
   its last event's number is below \
   it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"events\",\"lastSequence\"]},\"ArchivistHealth\":{\"description\":\"The \
   Archivist's liveness answer: it serves, and the actors it \
   hosts.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"actors\":{\"description\":\"The \
   record actors this process hosts: each of the enum's, once, in the order \
   the enum lists \
   them.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"stower\",\"browser\",\"cloneTokenManager\"]},\"minItems\":3,\"maxItems\":3,\"uniqueItems\":true}},\"required\":[\"status\",\"actors\"]},\"ArchivistStream\":{\"description\":\"One \
   stream of the record, by its name, and where it stands: the sequence number \
   of its last \
   event.\",\"type\":\"object\",\"properties\":{\"name\":{\"$ref\":\"#/definitions/ArchivistStreamName\"},\"lastSequence\":{\"description\":\"The \
   sequence number of the stream's last event when it was \
   read.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"name\",\"lastSequence\"],\"additionalProperties\":false},\"ArchivistStreamName\":{\"description\":\"What \
   a stream of the record is called, by what it is of: `resources/` and a \
   resource's id, `vocabulary`, `principals/` and the DID of a person or an \
   agent, as it is spelled, or `conversations/` and a conversation's id. \
   `xyno:`, the knowledge base's DID, `/` and this name are the link to what \
   the stream is of. Its pattern is `streams` in \
   definitions/tables/archivist/layout.ml: each kind's `name`, its id's own \
   pattern in place of the \
   id.\",\"type\":\"string\",\"pattern\":\"^(resources/[A-Za-z0-9_-]{1,128}|vocabulary|principals/did:web(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*|conversations/([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128}))$\"},\"ArchivistStreamsResponse\":{\"description\":\"Every \
   stream of the event log that holds an event, of whatever kind, each by its \
   name with the sequence number of its last event, in no order: the \
   Archivist's answer to `GET \
   /events`.\",\"type\":\"object\",\"properties\":{\"streams\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ArchivistStream\"}}},\"required\":[\"streams\"],\"additionalProperties\":false},\"AssessingJobParams\":{\"description\":\"What \
   an assessing job takes: passages of the resource are marked, each with an \
   assessment of \
   it.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"assessing\"]},\"instructions\":{\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\",\"type\":\"string\"},\"tone\":{\"description\":\"The stance the \
   assessments are written \
   from.\",\"type\":\"string\",\"enum\":[\"analytical\",\"critical\",\"balanced\",\"constructive\"]},\"density\":{\"description\":\"How \
   many annotations to aim for per 2000 words of the \
   resource.\",\"type\":\"number\"},\"language\":{\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"AttributedEvent\":{\"description\":\"A \
   persisted event as a history reply carries it: the stored event, and the \
   agent its `userId` identifies. The agent is derived when the reply is made \
   \226\128\148 the DID read into a Person or a Software agent, and its `name` \
   filled in from the knowledge base's profiles \226\128\148 and is stored \
   nowhere. An agent with no profile carries no \
   `name`.\",\"type\":\"object\",\"allOf\":[{\"$ref\":\"#/definitions/StoredEventResponse\"},{\"type\":\"object\",\"properties\":{\"agent\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   `userId` \
   is.\"}},\"required\":[\"agent\"]}]},\"BeckonFocusEvent\":{\"description\":\"Emitted \
   to draw attention to a resource: to one of its annotations, or, with no \
   annotation, to the resource as a whole. The resource is always named. A \
   focus on an annotation scrolls a viewer showing that resource to it, and a \
   viewer showing a different resource ignores it \226\128\148 a deliberate \
   ignore rather than a silent no-op. A focus on the resource as a whole \
   brings that resource forward, opened if it is not open, at its \
   top.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource this focus applies to, always named. With an annotation it is a \
   guard: a viewer showing a different resource ignores the event. With none \
   it is the resource the focus brings \
   forward.\"}},\"required\":[\"resourceId\"]},\"BeckonHoverEvent\":{\"description\":\"Emitted \
   when an annotation is hovered over for \
   beckoning\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"anyOf\":[{\"$ref\":\"#/definitions/AnnotationId\"},{\"type\":\"null\"}]}},\"required\":[\"annotationId\"]},\"BeckonSparkleEvent\":{\"description\":\"Emitted \
   when a sparkle effect is triggered on an \
   annotation\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"annotationId\"]},\"Binary\":{\"description\":\"Bytes \
   held whole: all of them at once, read as often as wanted. In JSON, the \
   standard base64 of the bytes, padded (RFC 4648 section 4), as \
   definitions/tables/json/binary_cases.ml states \
   it.\",\"type\":\"string\",\"format\":\"binary\"},\"BindBodyOperation\":{\"description\":\"One \
   edit to a linking annotation's body list: add or remove a body item, or \
   replace an existing \
   one.\",\"type\":\"object\",\"properties\":{\"op\":{\"description\":\"The \
   type of body \
   operation\",\"type\":\"string\",\"enum\":[\"add\",\"remove\",\"replace\"]},\"item\":{\"$ref\":\"#/definitions/AnnotationBody\",\"description\":\"Body \
   item for add \
   operations\"},\"oldItem\":{\"$ref\":\"#/definitions/AnnotationBody\",\"description\":\"Previous \
   body item for replace \
   operations\"},\"newItem\":{\"$ref\":\"#/definitions/AnnotationBody\",\"description\":\"Replacement \
   body item for replace \
   operations\"}},\"required\":[\"op\"]},\"BindBodyUpdated\":{\"description\":\"Void \
   success reply emitted on the bind:body-updated channel after \
   bind:update-body has been applied, matched to the originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{}},\"BindInitiateCommand\":{\"description\":\"Command \
   payload sent on the bind:initiate bus channel to start a bind \
   flow.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation being \
   bound\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource being bound \
   to\"},\"defaultTitle\":{\"description\":\"Default title for the bound \
   annotation\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
   types to associate with the \
   annotation\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"annotationId\",\"resourceId\",\"defaultTitle\",\"entityTypes\"]},\"BindUpdateBodyCommand\":{\"description\":\"Command \
   payload sent on the bind:update-body bus channel to modify annotation \
   bodies.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation whose body is being \
   updated\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource the annotation belongs \
   to\"},\"operations\":{\"description\":\"Ordered body-list edits to \
   apply.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/BindBodyOperation\"}}},\"required\":[\"annotationId\",\"resourceId\",\"operations\"]},\"BodyOperation\":{\"description\":\"One \
   change to an annotation's bodies: a body added, a body removed, or one body \
   replaced by \
   another.\",\"oneOf\":[{\"$ref\":\"#/definitions/BodyOperationAdd\"},{\"$ref\":\"#/definitions/BodyOperationRemove\"},{\"$ref\":\"#/definitions/BodyOperationReplace\"}]},\"BodyOperationAdd\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"add\"]},\"item\":{\"$ref\":\"#/definitions/AnnotationBody\"}},\"required\":[\"op\",\"item\"]},\"BodyOperationRemove\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"remove\"]},\"item\":{\"$ref\":\"#/definitions/AnnotationBody\"}},\"required\":[\"op\",\"item\"]},\"BodyOperationReplace\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"replace\"]},\"oldItem\":{\"$ref\":\"#/definitions/AnnotationBody\"},\"newItem\":{\"$ref\":\"#/definitions/AnnotationBody\"}},\"required\":[\"op\",\"oldItem\",\"newItem\"]},\"BodyPurpose\":{\"description\":\"W3C \
   Web Annotation body purpose vocabulary - \
   https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"BrowseAnnotationHistoryRequest\":{\"description\":\"Request \
   to browse the history of an \
   annotation\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"]},\"BrowseAnnotationHistoryResult\":{\"description\":\"Result \
   of browsing annotation \
   history\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetAnnotationHistoryResponse\"}},\"required\":[\"response\"]},\"BrowseAnnotationRequest\":{\"description\":\"Request \
   to browse a single \
   annotation\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"]},\"BrowseAnnotationResult\":{\"description\":\"Result \
   of browsing a single \
   annotation\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetAnnotationResponse\"}},\"required\":[\"response\"]},\"BrowseClickEvent\":{\"description\":\"An \
   annotation was clicked \226\128\148 open it: the viewer selects its entry \
   in the annotations panel and relays a focus signal to scroll to it. The \
   annotation id is the whole address; it identifies exactly one annotation on \
   exactly one resource, so no resource field is carried and none is needed to \
   scope the event. Motivation is NOT on the wire either: the viewer derives \
   it from the annotation the id names, so the wire states the fact once. A \
   viewer that has not loaded that annotation finds nothing and does nothing. \
   Emitted locally by every clickable annotation surface, and over the wire by \
   a driver opening an annotation on another participant's \
   screen.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"anchorRect\":{\"$ref\":\"#/definitions/AnchorRect\"}},\"required\":[\"annotationId\"]},\"BrowseConversationsRequest\":{\"description\":\"Request \
   for a page of the knowledge base's conversations, the one with the latest \
   turn \
   first.\",\"type\":\"object\",\"properties\":{\"conversationIds\":{\"description\":\"Which \
   conversations to list. Absent for all of them. One the knowledge base does \
   not hold is left \
   out.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ConversationId\"},\"minItems\":1,\"maxItems\":200,\"uniqueItems\":true},\"offset\":{\"description\":\"How \
   many of the conversations are passed over before the page \
   begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   most conversations a page \
   has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":200}}},\"BrowseConversationsResult\":{\"description\":\"Result \
   of browsing \
   conversations\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/ListConversationsResponse\"}},\"required\":[\"response\"]},\"BrowseDirectoryFailed\":{\"description\":\"The \
   payload of `browse:directory-failed`: a CommandError that names the \
   directory that could not be \
   read.\",\"allOf\":[{\"$ref\":\"#/definitions/CommandError\"},{\"type\":\"object\",\"properties\":{\"path\":{\"description\":\"The \
   path the read was asked \
   for.\",\"type\":\"string\"}},\"required\":[\"path\"]}]},\"BrowseDirectoryRequest\":{\"description\":\"Request \
   to browse a directory \
   listing\",\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\"},\"sort\":{\"type\":\"string\",\"enum\":[\"name\",\"mtime\",\"annotationCount\"]}},\"required\":[\"path\"]},\"BrowseDirectoryResult\":{\"description\":\"Result \
   of browsing a directory \
   listing\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/BrowseDirectoryResultResponse\"}},\"required\":[\"response\"]},\"BrowseDirectoryResultResponse\":{\"description\":\"A \
   listing of a directory of the working tree, as the Archivist answers \
   `browse:directory-requested` with it \
   (contract/ARCHIVIST.md).\",\"type\":\"object\",\"properties\":{\"path\":{\"description\":\"The \
   directory path that was listed, relative to project \
   root\",\"type\":\"string\"},\"entries\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/DirectoryEntry\"}}},\"required\":[\"path\",\"entries\"],\"additionalProperties\":false},\"BrowseEnginesRequest\":{\"description\":\"Request \
   for the knowledge base's engines: those its Inference document \
   names\",\"type\":\"object\",\"properties\":{}},\"BrowseEnginesResult\":{\"description\":\"The \
   knowledge base's engines: those its Inference document names, and the jobs \
   it has each used \
   for\",\"type\":\"object\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"engines\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/EngineEntry\"}}},\"required\":[\"engines\"]}},\"required\":[\"response\"]},\"BrowseEntityTypeClickedEvent\":{\"description\":\"Emitted \
   when an entity type is clicked in the browse \
   panel\",\"type\":\"object\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"BrowseEntityTypesRequest\":{\"description\":\"Request \
   to browse available entity \
   types\",\"type\":\"object\",\"properties\":{}},\"BrowseEntityTypesResult\":{\"description\":\"Result \
   of browsing entity \
   types\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetEntityTypesResponse\"}},\"required\":[\"response\"]},\"BrowseEventsRequest\":{\"description\":\"Request \
   to browse events for a \
   resource\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"type\":{\"type\":\"string\"},\"userId\":{\"$ref\":\"#/definitions/UserId\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resourceId\"]},\"BrowseEventsResult\":{\"description\":\"Result \
   of browsing events for a \
   resource\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetEventsResponse\"}},\"required\":[\"response\"]},\"BrowseExternalNavigateEvent\":{\"description\":\"Emitted \
   when navigation to an external URL is \
   requested\",\"type\":\"object\",\"properties\":{\"url\":{\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"url\"]},\"BrowseKbRequest\":{\"description\":\"Request \
   for the knowledge base's description of \
   itself\",\"type\":\"object\",\"properties\":{}},\"BrowseKbResult\":{\"description\":\"Result \
   of \
   browse:kb-requested\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/KbDescription\"}},\"required\":[\"response\"]},\"BrowseLinkClickedEvent\":{\"description\":\"Emitted \
   when a link is clicked in the browse \
   panel\",\"type\":\"object\",\"properties\":{\"href\":{\"type\":\"string\"},\"label\":{\"type\":\"string\"}},\"required\":[\"href\"]},\"BrowsePanelOpenEvent\":{\"description\":\"Emitted \
   when a browse panel is \
   opened\",\"type\":\"object\",\"properties\":{\"panel\":{\"type\":\"string\"},\"scrollToAnnotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"},\"anchorRect\":{\"$ref\":\"#/definitions/AnchorRect\"}},\"required\":[\"panel\"]},\"BrowsePanelToggleEvent\":{\"description\":\"Emitted \
   when a browse panel is \
   toggled\",\"type\":\"object\",\"properties\":{\"panel\":{\"type\":\"string\"}},\"required\":[\"panel\"]},\"BrowseProfilesRequest\":{\"description\":\"Request \
   for the profiles of some principals: the DIDs a reply mentions. Bounded by \
   the question: a reader that has more asks in \
   parts.\",\"type\":\"object\",\"properties\":{\"dids\":{\"description\":\"The \
   principals asked \
   after.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/UserId\"},\"minItems\":1,\"maxItems\":500,\"uniqueItems\":true}},\"required\":[\"dids\"],\"additionalProperties\":false},\"BrowseProfilesResult\":{\"description\":\"The \
   profiles of the principals asked after: each that has one, keyed by DID. A \
   DID with no profile is absent, and is named by no \
   one.\",\"type\":\"object\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"profiles\":{\"description\":\"Each \
   profile, keyed by \
   DID.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/Profile\"}}},\"required\":[\"profiles\"],\"additionalProperties\":false}},\"required\":[\"response\"]},\"BrowseResourceCloseEvent\":{\"description\":\"Emitted \
   when a resource is closed in the browse \
   panel\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceOpenEvent\":{\"description\":\"Domain \
   intent to open a resource in the viewer: emitted locally by in-app link \
   handlers and remotely by another participant or a script; the viewer \
   translates it to host routing (nav:push), which never crosses the wire. \
   Deliberately not named 'navigate' \226\128\148 that word and the nav:* \
   prefix belong to the host-local framework \
   layer.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceReorderEvent\":{\"description\":\"Emitted \
   when resources are reordered in the browse \
   panel\",\"type\":\"object\",\"properties\":{\"oldIndex\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"newIndex\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"oldIndex\",\"newIndex\"]},\"BrowseResourceRequest\":{\"description\":\"Request \
   to browse a single \
   resource\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceResult\":{\"description\":\"A \
   resource's descriptor, and the sequence number of the last of its events \
   the descriptor reflects. Its annotations are not here: their number follows \
   the document's, so they are read over HTTP (`GET \
   /resources/{id}/annotations`).\",\"type\":\"object\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"},\"lastSequence\":{\"description\":\"The \
   sequence number of the resource's last event. A graph read that follows a \
   write waits for the graph projection to reach \
   it.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resource\",\"lastSequence\"],\"additionalProperties\":false}},\"required\":[\"response\"]},\"BrowseResourceViewedEvent\":{\"description\":\"REPORT \
   that a resource has loaded in a viewer \226\128\148 emitted on arrival by \
   ANY means: a followed cue, an in-app link, the back button, a typed URL. \
   Deliberately distinct from the imperative browse:resource-open: drive and \
   report never share a channel, or the driver hears its own commands and one \
   viewer's arrival steers another's \
   page.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourcesRequest\":{\"description\":\"Request \
   to browse resources with optional filtering and \
   pagination\",\"type\":\"object\",\"properties\":{\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"madeForConversation\":{\"description\":\"True \
   for the resources that were made for a conversation alone, its messages and \
   the texts models were given, and false for all the others. Absent for every \
   resource.\",\"type\":\"boolean\"},\"offset\":{\"description\":\"How many of \
   the resources the filters admit are passed over before the page \
   begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   most resources a page \
   has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":9007199254740991}}},\"BrowseResourcesResult\":{\"description\":\"Result \
   of browsing \
   resources\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/ListResourcesResponse\"}},\"required\":[\"response\"]},\"BrowseRouterPushEvent\":{\"description\":\"Emitted \
   when the browse panel requests a router \
   navigation\",\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\"},\"reason\":{\"type\":\"string\"}},\"required\":[\"path\"]},\"BrowseTagSchemasRequest\":{\"description\":\"Request \
   to browse registered tag \
   schemas\",\"type\":\"object\",\"properties\":{}},\"BrowseTagSchemasResult\":{\"description\":\"Result \
   of browsing tag \
   schemas\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetTagSchemasResponse\"}},\"required\":[\"response\"]},\"BusEmitAccepted\":{\"description\":\"Result \
   of publishing one event. `subscribers` is the number of observers attached \
   to the target subject at dispatch \226\128\148 the GLOBAL subject for an \
   unscoped emit, the scoped one when `scope` is set. Zero means the signal \
   reached nobody: /bus/subscribe enforces no channel allowlist and the emit \
   handler publishes unconditionally, so a client can emit a channel no \
   participant subscribes to and otherwise receive a clean 202 with no way to \
   tell. Deliberately NOT named `delivered`: this is the count at dispatch, \
   and a subscriber may still drop the frame downstream, so the field is named \
   after what the server can actually \
   observe.\",\"type\":\"object\",\"properties\":{\"subscribers\":{\"description\":\"Observers \
   on the target subject when the event was dispatched. ABSENT means the \
   gateway could not count: under a broker signal plane (the KnowledgeBase \
   document's `spec.messaging.signal.type: nats`) the event is published to a \
   fabric whose observers the gateway cannot see. The one zero a broker plane \
   states is a registry operation's request with a `correlationId` that \
   reached nobody, which the broker itself reports (no responders). Never \
   defaulted: a zero here is the claim that nobody was listening, and a \
   gateway that did not observe that never makes \
   it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}}},\"BusEmitRequest\":{\"description\":\"One \
   event for the bus. `channel` names a channel of the bus registry \
   (definitions/tables/bus/registry.ml) and `payload` must match the schema \
   the registry's `validate` names for it. `scope` publishes a resource-bound \
   broadcast to that resource's subscribers only; everything else is unscoped. \
   `clientId` and `correlationId` are routing facts beside the payload, never \
   inside \
   it.\",\"type\":\"object\",\"properties\":{\"channel\":{\"description\":\"A \
   channel of the bus \
   registry.\",\"type\":\"string\",\"minLength\":1},\"payload\":{\"description\":\"The \
   channel's payload, validated against the schema its registry entry names. \
   `_userId` and `_roles` are the gateway's to write: whatever a caller puts \
   there is \
   replaced.\",\"type\":\"object\",\"additionalProperties\":true},\"scope\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource scope of a resource-bound broadcast. Publishers of those \
   broadcasts only; a command or request never carries \
   one.\"},\"clientId\":{\"description\":\"The address this request's reply is \
   delivered to: the emit claims `correlationId` for this clientId and the \
   verified principal. Required when `channel` is a registry operation's \
   request and a correlationId is present; ignored otherwise. An empty string \
   counts as \
   absent.\",\"type\":\"string\"},\"correlationId\":{\"description\":\"Pairs a \
   reply with its request. On a registry operation's request it claims the id: \
   a second claim of a live id is refused with 409. Replies carry it back on \
   the frame, never in the \
   payload.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"channel\",\"payload\"]},\"BusEventMessage\":{\"description\":\"A \
   bus frame on the stream: `event: bus-event`, an `id:` line, and one `data:` \
   line holding the JSON-serialised BusFrame. This schema describes the \
   message with `data` already \
   parsed.\",\"type\":\"object\",\"properties\":{\"event\":{\"type\":\"string\",\"enum\":[\"bus-event\"]},\"id\":{\"oneOf\":[{\"$ref\":\"#/definitions/PersistedEventId\"},{\"$ref\":\"#/definitions/ReplyEventId\"},{\"$ref\":\"#/definitions/EphemeralEventId\"}]},\"data\":{\"$ref\":\"#/definitions/BusFrame\"}},\"required\":[\"event\",\"id\",\"data\"],\"additionalProperties\":false},\"BusFrame\":{\"description\":\"One \
   frame of the bus stream, as the `data` line of a `bus-event` message \
   carries it (JSON-serialised on one line). `payload` is the channel's \
   payload as its registry entry declares it. A frame on a scoped subscription \
   carries the scope it was published on; a correlated reply carries the \
   `correlationId` of the request it \
   answers.\",\"type\":\"object\",\"properties\":{\"channel\":{\"description\":\"A \
   channel of the bus registry \
   (definitions/tables/bus/registry.ml).\",\"type\":\"string\",\"minLength\":1},\"correlationId\":{\"description\":\"The \
   request this frame answers. Present on correlated replies; absent \
   otherwise.\",\"type\":\"string\",\"minLength\":1},\"payload\":{\"description\":\"The \
   channel's payload. A replayed persisted event is the stored event itself, \
   whose `metadata.sequenceNumber` the message id \
   carries.\",\"type\":\"object\",\"additionalProperties\":true},\"scope\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource scope the frame was published on. Present exactly when it arrived \
   through a `scoped` entry of the \
   subscription.\"}},\"required\":[\"channel\",\"payload\"],\"additionalProperties\":false},\"BusPingMessage\":{\"description\":\"The \
   heartbeat: `event: ping` with an empty `data:` line. The first is written \
   once the stream has caught up (after any replay), then one every \
   `x-xynolog-limits.heartbeatSeconds`. It carries no id, so it never disturbs \
   a client's last-seen \
   ids.\",\"type\":\"object\",\"properties\":{\"event\":{\"type\":\"string\",\"enum\":[\"ping\"]},\"data\":{\"type\":\"string\",\"maxLength\":0}},\"required\":[\"event\",\"data\"],\"additionalProperties\":false},\"BusResumeGap\":{\"description\":\"The \
   payload of `bus:resume-gap`: a scope's `lastEventId` could not be honoured, \
   so the client cannot trust that it has every persisted event of that scope \
   and must refetch what it caches for it. Written by the gateway, never by a \
   participant.\",\"type\":\"object\",\"properties\":{\"scope\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   scope of the subscription entry whose watermark \
   failed.\"},\"lastSeenId\":{\"description\":\"The watermark the entry \
   carried.\",\"type\":\"string\"},\"reason\":{\"description\":\"`unparseable-last-event-id`: \
   the watermark is not a PersistedEventId. `scope-mismatch`: it names another \
   scope. `retention-exceeded`: the record no longer holds the events after it \
   (what it still holds is replayed first). `query-error`: the record could \
   not be \
   read.\",\"type\":\"string\",\"enum\":[\"unparseable-last-event-id\",\"scope-mismatch\",\"retention-exceeded\",\"query-error\"]}},\"required\":[\"scope\",\"lastSeenId\",\"reason\"],\"additionalProperties\":false},\"BusStreamMessage\":{\"description\":\"Every \
   message the bus stream carries. A client ignores an `event` it does not \
   know; the gateway writes no \
   other.\",\"oneOf\":[{\"$ref\":\"#/definitions/BusEventMessage\"},{\"$ref\":\"#/definitions/BusPingMessage\"}]},\"BusSubscribeRequest\":{\"description\":\"Subscription \
   matrix for the bus stream. `global` channels are delivered unscoped; each \
   `scoped` entry subscribes the connection to one resource scope's channels, \
   optionally resuming from that scope's last-seen persisted event id. At \
   least one global channel or one scoped entry is required, and no scope may \
   appear in two \
   entries.\",\"type\":\"object\",\"properties\":{\"global\":{\"description\":\"Unscoped \
   channels to subscribe \
   to.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1}},\"pendingReplies\":{\"description\":\"Correlation \
   ids of requests this client still awaits a reply to. The gateway writes \
   every reply it still retains for them (for \
   `x-xynolog-limits.replyRetentionSeconds` after it was published) as an \
   ordinary frame with its ReplyEventId, so a reply that also arrived live \
   dedups client-side. A client can have no more pending than it may have \
   unanswered requests, so this bound is also the number of unanswered \
   requests `POST /bus/emit` allows a \
   client.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"maxItems\":256},\"scoped\":{\"description\":\"Per-resource-scope \
   subscriptions, at most 512 on one connection. Scopes must be unique across \
   entries.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"scope\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   scope (a resourceId).\"},\"channels\":{\"description\":\"Channels to \
   subscribe within this \
   scope.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"minItems\":1},\"lastEventId\":{\"description\":\"This \
   scope's last-seen PersistedEventId. The gateway replays this scope's \
   persisted events after it \226\128\148 those on the entry's channels \
   \226\128\148 before the live tail, and writes a scoped `bus:resume-gap` \
   (BusResumeGap) when it cannot cover the \
   gap.\",\"type\":\"string\"}},\"required\":[\"scope\",\"channels\"],\"additionalProperties\":false},\"maxItems\":512},\"clientId\":{\"description\":\"Routing \
   address for correlated replies: a UUID minted once per bus-client lifetime \
   \226\128\148 per actor, not per connection, so it survives a reconnect and \
   two overlapping connections share it. A correlated reply is delivered to a \
   connection only when its request was emitted under the same clientId by the \
   same principal. Not authentication \226\128\148 the bearer token stays that \
   \226\128\148 and never echoed into any payload or broadcast \
   frame.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"clientId\"],\"additionalProperties\":false},\"CallId\":{\"description\":\"The \
   id of a tool call, which is its own within its run. 1 to 128 of the letters \
   `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. Whoever \
   records the call chooses it. A model's own id for a call may be one, where \
   it is of this \
   form.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"CancelledJobConclusion\":{\"description\":\"The \
   dispatcher's word that it moved a job to `cancelled`: a pending one on a \
   `job:cancel-requested` or a `job:cancel`, or a running one its worker \
   stopped and confirmed with \
   `job:cancel`.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"outcome\":{\"type\":\"string\",\"enum\":[\"cancelled\"]},\"requester\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/definitions/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"},\"cancelledBy\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   cancelled record's `cancelledBy`: the DID of the principal who asked for \
   the cancellation. Absent when the record has \
   none.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"outcome\",\"requester\"]},\"CloneResourceWithTokenResponse\":{\"type\":\"object\",\"properties\":{\"token\":{\"description\":\"Generated \
   clone token\",\"type\":\"string\"},\"expiresAt\":{\"description\":\"ISO \
   8601 timestamp when token \
   expires\",\"type\":\"string\"},\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"}},\"required\":[\"token\",\"expiresAt\",\"resource\"]},\"CommandError\":{\"description\":\"Error \
   response for failed bus commands. Replaces native Error objects on the \
   EventBus so payloads are serializable and \
   OpenAPI-typed.\",\"type\":\"object\",\"properties\":{\"code\":{\"description\":\"Machine-readable \
   failure class, for consumers that must BRANCH on why a command failed \
   rather than log it. Optional and deliberately sparse: absent means 'no \
   class declared', and every existing failure stays that way. An enum rather \
   than a free string so the vocabulary has an owner \226\128\148 an \
   unconstrained code is a mirror with no gate, and adding one should be a \
   deliberate spec change. `message` remains the human-readable text and is \
   unaffected. Members: `peer-unavailable` \226\128\148 the channel this \
   command was sent on has no subscriber, i.e. the service that answers it has \
   not connected yet. Transient by nature (a peer still starting), which is \
   what distinguishes it from a refusal: retrying is the correct response. \
   `not-found` \226\128\148 what this command named is not here: a resource, \
   or an annotation on one, that this knowledge base as the Archivist holds it \
   does not have, or a job the queue has no record of. A verdict, not a \
   symptom, so unlike `peer-unavailable` retrying is pointless. Of \
   `browse:resource-requested` it is never the answer of a view that is \
   missing or behind, so a consumer may act destructively on that one (the SDK \
   deletes a restored tab). Absence is not denial: a future 'exists, but not \
   for you' must travel as its own code, never as this one. `unauthorized` \
   \226\128\148 that code: the caller is authenticated but not permitted to do \
   what it asked. A verdict about the CALLER, not the resource, so retrying \
   under the same credential cannot succeed and a consumer must never spin on \
   it; emitted by `job:claim` for a caller whose token carries no worker role. \
   `none-pending` \226\128\148 a declined claim, not an error: the queue holds \
   no pending job of the requested types. Nothing went wrong; the one code a \
   consumer PARKS on, meaning 'nothing to do until a wake-up'. Emitted by \
   `job:claim` only. A `job:claim` refusal carrying neither `unauthorized` nor \
   `none-pending` is unclassified \226\128\148 a malformed record or a missing \
   injection \226\128\148 and a consumer treats it as 'log it, assume \
   nothing'.\",\"type\":\"string\",\"enum\":[\"peer-unavailable\",\"not-found\",\"unauthorized\",\"none-pending\"]},\"message\":{\"description\":\"Human-readable \
   error \
   message\",\"type\":\"string\"},\"details\":{\"description\":\"Optional \
   additional context (stack trace, field name, \
   etc.)\",\"type\":\"string\"}},\"required\":[\"message\"]},\"CommentingJobParams\":{\"description\":\"What \
   a commenting job takes: passages of the resource are marked, each with a \
   comment on \
   it.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"commenting\"]},\"instructions\":{\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\",\"type\":\"string\"},\"tone\":{\"description\":\"The voice the \
   comments are written \
   in.\",\"type\":\"string\",\"enum\":[\"scholarly\",\"explanatory\",\"conversational\",\"technical\"]},\"density\":{\"description\":\"How \
   many annotations to aim for per 2000 words of the \
   resource.\",\"type\":\"number\"},\"language\":{\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"ConnectionState\":{\"title\":\"ConnectionState\",\"description\":\"Where \
   a client's stream is: one of the states of \
   definitions/tables/client/connection_states.ml, which says what each means \
   and where it \
   moves.\",\"type\":\"string\",\"enum\":[\"initial\",\"connecting\",\"open\",\"reconnecting\",\"degraded\",\"unauthenticated\",\"closed\"]},\"ContentFormat\":{\"description\":\"Content \
   format as a MIME type, optionally with parameters. The base type \
   (everything before the first ';') MUST be a SupportedMediaType; parameters \
   such as charset are preserved as metadata. It holds no ASCII control code \
   but a tab: a file is answered with it as its Content-Type, which carries \
   none. Semantic validation happens in code at the create/yield boundary \
   \226\128\148 there is deliberately no pattern here, the vocabulary lives in \
   SupportedMediaType. Examples: text/plain, text/plain; charset=iso-8859-1, \
   text/markdown; charset=windows-1252, image/png, \
   application/pdf\",\"type\":\"string\",\"examples\":[\"text/plain; \
   charset=utf-8\"]},\"ContextualSummaryResponse\":{\"type\":\"object\",\"properties\":{\"summary\":{\"type\":\"string\"},\"relevantFields\":{\"description\":\"What \
   the summary is of: the resource the annotation is on, and the annotation's \
   entity \
   types.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"resourceName\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"resourceId\",\"resourceName\",\"entityTypes\"],\"additionalProperties\":false},\"context\":{\"type\":\"object\",\"properties\":{\"before\":{\"type\":\"string\"},\"selected\":{\"type\":\"string\"},\"after\":{\"type\":\"string\"}},\"required\":[\"selected\"]}},\"required\":[\"summary\",\"relevantFields\",\"context\"]},\"Conversation\":{\"description\":\"A \
   conversation, as its log adds it up: its turns, and the runs of a model \
   over it with how each stands. The words of its messages are their \
   resources', and what a run called is in \
   ConversationRunDetail.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"title\":{\"description\":\"What \
   to call the conversation: the name it was given, or else the name of its \
   first turn's \
   message.\",\"type\":\"string\"},\"name\":{\"description\":\"The name it was \
   given last. Absent when it was given \
   none.\",\"type\":\"string\",\"minLength\":1},\"turns\":{\"description\":\"Its \
   turns, in the order they were recorded. Each says which it comes after, so \
   two that come after one turn are two \
   branches.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ConversationTurn\"},\"minItems\":1},\"runs\":{\"description\":\"Its \
   runs, in the order they were \
   started.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ConversationRun\"}}},\"required\":[\"conversationId\",\"title\",\"turns\",\"runs\"],\"additionalProperties\":false},\"ConversationCallToolsCommand\":{\"description\":\"Bus \
   command to record the tool calls a model made at once. It is sent before \
   any of them is run, and a call whose recording is refused is not \
   made.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"said\":{\"description\":\"What \
   the model said beside its calls, in its own words. Absent when it said \
   nothing.\",\"type\":\"string\",\"minLength\":1},\"calls\":{\"description\":\"Each \
   call, in the order the model made \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ToolCall\"},\"minItems\":1},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"calls\"]},\"ConversationEndRunCommand\":{\"description\":\"Bus \
   command to record that a run ended without an answer. An application that \
   starts again sends one for each run it left \
   open.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"outcome\":{\"$ref\":\"#/definitions/RunEnd\"},\"reason\":{\"description\":\"Why, \
   in words: a failure's message, or what cut the run off. Absent when there \
   is nothing to \
   say.\",\"type\":\"string\",\"minLength\":1},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"outcome\"]},\"ConversationId\":{\"description\":\"A \
   conversation's id: a name, never a path. 1 to 128 of the letters \
   `a`\226\128\147`z`, the digits, `_` and `-`. It names the folder the \
   conversation is kept in, and has no capital, since a file system may ignore \
   case: two ids that differed in nothing else would name one folder. Nor is \
   it `aux`, `con`, `nul`, `prn`, `com1` to `com9` or `lpt0` to `lpt9`: a \
   knowledge base with a folder of such a name cannot be checked out on \
   Windows. A longer id may begin with one. Whoever begins a conversation \
   chooses its id, and another conversation of the knowledge base has \
   another.\",\"type\":\"string\",\"pattern\":\"^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})$\"},\"ConversationNamedPayload\":{\"description\":\"Payload \
   for mark:conversation-named domain event: a conversation was given a name, \
   in place of any it \
   had.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"name\":{\"description\":\"What \
   the conversation is \
   called.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"conversationId\",\"name\"]},\"ConversationReference\":{\"description\":\"A \
   conversation that refers to a resource: the resource is the message of one \
   of its turns, or a text a model was given in it. It is one entry, however \
   many of its turns and runs refer to the \
   resource.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"conversation\"]},\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"title\":{\"description\":\"What \
   to call the conversation, as Conversation's `title` is. Absent where the \
   Archivist did not \
   say.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"kind\",\"conversationId\"]},\"ConversationReturnToolCommand\":{\"description\":\"Bus \
   command to record what became of one tool call, and what the model is told \
   of \
   it.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"callId\":{\"$ref\":\"#/definitions/CallId\"},\"outcome\":{\"$ref\":\"#/definitions/ToolCallOutcome\"},\"told\":{\"description\":\"What \
   the model was told of it, word for word: the tool's result, its failure, or \
   that the person \
   declined.\",\"type\":\"string\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"callId\",\"outcome\",\"told\"]},\"ConversationRun\":{\"description\":\"A \
   run of a model over a conversation, as the conversation's log recorded it: \
   what it was given, and how it stands. Its calls are in \
   ConversationRunDetail.\",\"type\":\"object\",\"properties\":{\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"answersTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   turn the run answers.\"},\"given\":{\"description\":\"Each text the model \
   was given beside the conversation, its instructions and its tool \
   definitions, in the order it was given them. Empty when it was given \
   none.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceAtChecksum\"}},\"shownFromTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   oldest turn whose message the model was shown: a turn on the way back from \
   the one it answers, or that \
   one.\"},\"callsShownFromTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   oldest turn from which on the model was also shown the tool calls and \
   results of the runs that made the messages it was shown. Absent when it was \
   shown \
   none.\"},\"by\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   started the run: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they ran, by their own \
   account: the model and its settings, and the application. Absent when they \
   said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"started\":{\"description\":\"When \
   the run's start was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"},\"state\":{\"$ref\":\"#/definitions/ConversationRunState\"},\"ended\":{\"description\":\"When \
   what ended the run was recorded: its turn, or its end. Absent while it is \
   open.\",\"type\":\"string\",\"format\":\"date-time\"},\"reason\":{\"description\":\"Why, \
   in words: a failure's message, or what cut the run off. Absent when there \
   is nothing to \
   say.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"runId\",\"answersTurnId\",\"given\",\"shownFromTurnId\",\"by\",\"started\",\"state\"],\"additionalProperties\":false},\"ConversationRunDetail\":{\"description\":\"A \
   run of a model over a conversation, with each tool it \
   called.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"run\":{\"$ref\":\"#/definitions/ConversationRun\"},\"steps\":{\"description\":\"Each \
   time the model called tools, in \
   order.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ToolCallsMade\"}}},\"required\":[\"conversationId\",\"run\",\"steps\"],\"additionalProperties\":false},\"ConversationRunState\":{\"description\":\"How \
   a run stands: `answered`, once a turn has its answer; `failed` or \
   `stopped`, as it was ended; and `open` until then. An open run is under \
   way, or was cut off, and nothing in the record tells the two \
   apart.\",\"type\":\"string\",\"enum\":[\"open\",\"answered\",\"failed\",\"stopped\"]},\"ConversationStartRunCommand\":{\"description\":\"Bus \
   command to record that a model is being given a conversation to answer. It \
   is sent before the model is \
   asked.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"answersTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   turn the run answers.\"},\"givenResourceIds\":{\"description\":\"Each text \
   the model is given beside the conversation, by the resource that holds it, \
   in the order it is given them: one that `POST /given-texts` made. Empty \
   when it is given \
   none.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceId\"},\"uniqueItems\":true},\"shownFromTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   oldest turn whose message the model was shown: a turn on the way back from \
   the one it answers, or that \
   one.\"},\"callsShownFromTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   oldest turn from which on the model was also shown the tool calls and \
   results of the runs that made the messages it was shown. Absent when it was \
   shown \
   none.\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"answersTurnId\",\"givenResourceIds\",\"shownFromTurnId\"]},\"ConversationSummary\":{\"description\":\"A \
   conversation, as a list of them shows \
   it.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"title\":{\"description\":\"What \
   to call the conversation: the name it was given, or else the name of its \
   first turn's \
   message.\",\"type\":\"string\"},\"began\":{\"description\":\"When its first \
   turn was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"},\"lastAddedTo\":{\"description\":\"When \
   its latest turn was recorded. Neither a run nor a new name moves \
   it.\",\"type\":\"string\",\"format\":\"date-time\"},\"writers\":{\"description\":\"Who \
   has written in it: whoever added a turn, each once, in the order of their \
   first.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Agent\"},\"minItems\":1}},\"required\":[\"conversationId\",\"title\",\"began\",\"lastAddedTo\",\"writers\"],\"additionalProperties\":false},\"ConversationTurn\":{\"description\":\"A \
   turn of a conversation, as its log recorded \
   it.\",\"type\":\"object\",\"properties\":{\"turnId\":{\"$ref\":\"#/definitions/TurnId\"},\"priorTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"message\":{\"$ref\":\"#/definitions/ResourceAtChecksum\",\"description\":\"The \
   resource that is the turn's message, and the content it then \
   had.\"},\"runId\":{\"$ref\":\"#/definitions/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"},\"by\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   added the turn: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they added it with, by \
   their own account. Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"added\":{\"description\":\"When \
   the turn was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"turnId\",\"message\",\"by\",\"added\"],\"additionalProperties\":false},\"CreateAnnotationRequest\":{\"type\":\"object\",\"properties\":{\"motivation\":{\"$ref\":\"#/definitions/Motivation\"},\"target\":{\"$ref\":\"#/definitions/AnnotationTarget\"},\"body\":{\"$ref\":\"#/definitions/AnnotationBodies\",\"description\":\"Optional \
   body. Omit for annotations whose motivation alone is meaningful \
   (highlighting) or whose user-supplied content is empty. Shape matches \
   Annotation.body.\"}},\"required\":[\"target\",\"motivation\"]},\"CreateResourceResponse\":{\"description\":\"The \
   id of the resource an upload created. The Archivist answers it (200) once \
   it has stored the bytes and recorded the resource, and the gateway forwards \
   it (202), so the id is the one the record minted and its creation event is \
   persisted. What remains asynchronous is downstream projection: graph, views \
   and vectors settle \
   afterwards.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   id of the newly created resource, as the record minted \
   it.\"}},\"required\":[\"resourceId\"]},\"CursorsPath\":{\"description\":\"The \
   file a follower of the record keeps its cursors in: for each log of the \
   record it follows, the sequence number of the last event of it taken \
   (contract/TRANSPORT-CONTRACT.md \194\167 What repairs a passing frame). A \
   file of the service's own disk, never of the knowledge base: a service that \
   finds none starts each log as it starts one with no cursor, so losing it \
   costs time and never \
   correctness.\",\"type\":\"string\",\"minLength\":1},\"DerivedTextMediaType\":{\"description\":\"A \
   media type whose text is derived: not its bytes decoded, but read from them \
   and added to the resource as an anchored text. Each type whose `textSource` \
   in definitions/tables/media_types/registry.ml is `derived`, and no \
   other.\",\"type\":\"string\",\"enum\":[\"application/pdf\"]},\"DirEntry\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"dir\"]},\"name\":{\"description\":\"Entry \
   name (basename)\",\"type\":\"string\"},\"path\":{\"description\":\"Path \
   relative to project \
   root\",\"type\":\"string\"},\"mtime\":{\"description\":\"Last modified time \
   (ISO \
   8601)\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"type\",\"name\",\"path\",\"mtime\"],\"additionalProperties\":false},\"DirectoryEntry\":{\"description\":\"One \
   entry in a directory listing: a file, which may carry the resource it was \
   ingested as, or a subdirectory. Tell them apart by `type`, which is \
   required on both and \
   single-valued.\",\"oneOf\":[{\"$ref\":\"#/definitions/FileEntry\"},{\"$ref\":\"#/definitions/DirEntry\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"file\":\"#/definitions/FileEntry\",\"dir\":\"#/definitions/DirEntry\"}}},\"DispatcherConfig\":{\"description\":\"Everything \
   the dispatcher reads at boot: nothing in it is defaulted by the dispatcher. \
   The launcher writes it for the dispatcher it starts, from the knowledge \
   base's stack documents, and the dispatcher reads it from the path its \
   `--config` flag names (its image passes `/etc/xynolog/dispatcher.json`). \
   Started without `--config`, or with a path that names no file, the \
   dispatcher refuses to start and says which. Secrets are never values here: \
   a field that needs one names the environment variable holding it. The \
   dispatcher's other inputs are the environment variables \
   definitions/tables/service_environment/variables.ml lists for it, and the \
   ones this document names. A document that is not this schema's is refused \
   at boot, by its first fault \
   (definitions/tables/service_environment/boot_refusals.ml's \
   `invalid`).\",\"type\":\"object\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"gatewayUrl\":{\"description\":\"The \
   URL the dispatcher reaches the gateway at: its only route to the \
   bus.\",\"type\":\"string\",\"minLength\":1},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the dispatcher's service account signs in \
   at.\"},\"queue\":{\"description\":\"The JetStream broker holding the job \
   queue, whose layout is \
   definitions/tables/jobs/storage.ml.\",\"type\":\"object\",\"properties\":{\"servers\":{\"description\":\"The \
   broker's address (`host:port`, or several, \
   comma-separated).\",\"type\":\"string\",\"minLength\":1},\"userEnv\":{\"description\":\"The \
   environment variable holding the broker user, when the broker requires \
   one.\",\"type\":\"string\",\"minLength\":1},\"passwordEnv\":{\"description\":\"The \
   environment variable holding the broker password, when the broker requires \
   one.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"servers\"],\"additionalProperties\":false},\"port\":{\"description\":\"The \
   port the dispatcher answers `/health` \
   on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"timing\":{\"description\":\"The \
   queue's clocks, in milliseconds. The launcher writes the values a \
   deployment runs with; a test harness shrinks \
   them.\",\"type\":\"object\",\"properties\":{\"tickMs\":{\"description\":\"How \
   often the queue wakes workers again for its pending jobs and sweeps for \
   dead workers, and how soon the Steward asks again for what it could not \
   read or ask for. Waking workers again is insurance against a lost wake-up, \
   not \
   dispatch.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"staleRunningMs\":{\"description\":\"How \
   long a running job may go without progress, a checkpoint or a claim before \
   its worker is presumed \
   dead.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"ackWaitMs\":{\"description\":\"How \
   long the broker waits, after this dispatcher stops renewing a job's lease, \
   before redelivering its \
   message.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"retentionMs\":{\"description\":\"How \
   long the queue keeps a job once it has ended, and a job record that does \
   not decode after its last write. Past it no list and no status gives the \
   job.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"retentionSweepMs\":{\"description\":\"How \
   often the jobs and records past `retentionMs` are announced as let go of, \
   and deleted, and how often the Steward looks at every \
   resource.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"progressWriteIntervalMs\":{\"description\":\"The \
   least time between two progress writes for one job. A report that comes \
   sooner waits, in place of any that waits already, and is written when this \
   has \
   passed.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"bootDeadlineMs\":{\"description\":\"How \
   long the dispatcher waits at boot for the broker before it exits, so that a \
   restart policy can \
   retry.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"tickMs\",\"staleRunningMs\",\"ackWaitMs\",\"retentionMs\",\"retentionSweepMs\",\"progressWriteIntervalMs\",\"bootDeadlineMs\"],\"additionalProperties\":false},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"kb\",\"gatewayUrl\",\"identity\",\"queue\",\"port\",\"timing\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"DispatcherHealth\":{\"description\":\"The \
   dispatcher's liveness answer. It answers only once its queue has connected \
   and its bus pumps are attached, so a 200 means it can take \
   work.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"queue\":{\"description\":\"The \
   queue it \
   holds.\",\"type\":\"string\",\"enum\":[\"jetstream\"]}},\"required\":[\"status\",\"queue\"],\"additionalProperties\":false},\"EmbeddingConfig\":{\"description\":\"The \
   embedding provider a service asks for vectors, and what that kind of \
   provider needs to be asked: one of the providers `xynolog-vectors` has, \
   told apart by `type`. Two services that share an index name the same \
   provider and the same model: a vector is compared only with vectors of the \
   model that made it. A secret is never a value here: a provider's key is \
   named by the environment variable that holds \
   it.\",\"oneOf\":[{\"$ref\":\"#/definitions/OllamaEmbeddingConfig\"},{\"$ref\":\"#/definitions/VoyageEmbeddingConfig\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"ollama\":\"#/definitions/OllamaEmbeddingConfig\",\"voyage\":\"#/definitions/VoyageEmbeddingConfig\"}}},\"Engine\":{\"description\":\"An \
   engine: an inference provider and a model, which software does a job or an \
   actor's step with. An engine is not a principal: the principal that used \
   one names it on each write it produced with it (`instrument`). A person who \
   does a job uses \
   none.\",\"type\":\"object\",\"properties\":{\"provider\":{\"$ref\":\"#/definitions/InferenceProvider\"},\"model\":{\"description\":\"The \
   model identifier, as the provider names \
   it.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"provider\",\"model\"],\"additionalProperties\":false},\"EngineEntry\":{\"description\":\"One \
   of the knowledge base's engines: a provider and a model its Inference \
   document names, and the jobs the document has it used for. An engine is not \
   a principal: whichever worker claims a job does it, under its own account, \
   and names on each write the engine it used, if any. Carries no inference \
   limits: the services that hold the inference credentials report those \
   (InferenceLimitsResult).\",\"type\":\"object\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"jobs\":{\"description\":\"The \
   jobs the knowledge base's Inference document has this engine used for, as a \
   claim names them. Absent for an engine only Librarian actors \
   ask.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/JobFilter\"}}},\"required\":[\"engine\"],\"additionalProperties\":false},\"EngineLimits\":{\"description\":\"The \
   discovered limits of one \
   engine.\",\"type\":\"object\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"limits\":{\"$ref\":\"#/definitions/InferenceLimits\"}},\"required\":[\"engine\",\"limits\"],\"additionalProperties\":false},\"EnrichedResourceEvent\":{\"description\":\"Wire \
   format for persisted events delivered over the bus SSE stream (GET \
   /bus/subscribe). Extends StoredEventResponse with optional enrichment \
   fields the EventStore populates from the materialized view at publish time \
   (persistence \226\134\146 view \226\134\146 enrich \226\134\146 \
   notification). Subscribers read the enrichment fields directly to update \
   local caches without an additional \
   fetch.\",\"type\":\"object\",\"allOf\":[{\"$ref\":\"#/definitions/StoredEventResponse\"},{\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/definitions/Annotation\",\"description\":\"Populated \
   for events that mutate an annotation (mark:added, mark:body-updated, \
   mark:removed). Carries the post-materialization annotation as it exists in \
   the view, so subscribers can update local caches in-place without \
   refetching. Absent for events that don't touch \
   annotations.\"}}}]},\"EntityTagChangedPayload\":{\"description\":\"Payload \
   for mark:entity-tag-added and mark:entity-tag-removed domain \
   events\",\"type\":\"object\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"EntityTypeAddedPayload\":{\"description\":\"Payload \
   for frame:entity-type-added domain event, in the vocabulary's stream: no \
   resourceId, and its fan-out is global to the \
   KB.\",\"type\":\"object\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"EntityTypesProjection\":{\"description\":\"The \
   knowledge base's entity-type vocabulary: the file \
   `projections/entitytypes.json` under the state directory, the sum of the \
   `frame:entity-type-added` events. Written as JSON indented by two \
   spaces.\",\"type\":\"object\",\"properties\":{\"entityTypes\":{\"description\":\"Every \
   entity type added, each once, \
   sorted.\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"uniqueItems\":true}},\"required\":[\"entityTypes\"],\"additionalProperties\":false},\"EphemeralEventId\":{\"description\":\"`e-<publishId>` \
   \226\128\148 the id of any other frame, given once when the frame is \
   published: the same on every connection that carries it, through every \
   replica, so a copy arriving on two connections (a reconnect overlap) \
   dedups. Never a resumption \
   watermark.\",\"type\":\"string\",\"pattern\":\"^e-[^:]+$\"},\"ErrorResponse\":{\"description\":\"The \
   body of every error the gateway answers, whatever the status and whatever \
   the route \226\128\148 including a path it does not \
   serve.\",\"type\":\"object\",\"properties\":{\"error\":{\"description\":\"What \
   went wrong, in a \
   sentence.\",\"type\":\"string\"},\"code\":{\"description\":\"A \
   machine-readable class, when the route defines \
   one.\",\"type\":\"string\"},\"hint\":{\"description\":\"What the caller can \
   do about it, when there is something to \
   say.\",\"type\":\"string\"},\"details\":{}},\"required\":[\"error\"]},\"EventMetadata\":{\"description\":\"Metadata \
   added at persistence time. Part of every StoredEvent. Integrity is provided \
   by git at the commit level (when gitSync is enabled), not by in-event \
   metadata \
   fields.\",\"type\":\"object\",\"properties\":{\"sequenceNumber\":{\"description\":\"Monotonic \
   position in the event log (ordering \
   authority)\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"sequenceNumber\"]},\"ExtractedText\":{\"description\":\"A \
   successful extraction: the anchored text plus its provenance. The \
   'extracted' member of \
   ExtractionOutcome.\",\"allOf\":[{\"$ref\":\"#/definitions/AnchoredText\"},{\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `method`.\",\"type\":\"string\",\"enum\":[\"extracted\"]},\"method\":{\"$ref\":\"#/definitions/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/definitions/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/definitions/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"description\":\"1-indexed pages this extraction \
   could not read \226\128\148 present only for partially covered documents \
   (class \
   C).\",\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}},\"required\":[\"kind\",\"method\"]}]},\"ExtractionDeclined\":{\"description\":\"A \
   named decline: extraction ran and yielded nothing, by class. A first-class, \
   cacheable outcome \226\128\148 'we ran and there was nothing' costs a full \
   recognition pass to \
   discover.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `declined`.\",\"type\":\"string\",\"enum\":[\"declined\"]},\"declined\":{\"$ref\":\"#/definitions/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"kind\",\"declined\"]},\"ExtractionDeclinedReason\":{\"description\":\"Why \
   extraction yielded nothing, by \
   class.\",\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"]},\"ExtractionMethod\":{\"description\":\"How \
   a text was read: a PDF's text layer (`pdf-text-layer`), a grid written as \
   rows (`table`), a filled form's values (`form`), pixels by OCR (`ocr`), or \
   by somebody who wrote it out or corrected it, a person or a model \
   (`transcribed`).\",\"type\":\"string\",\"enum\":[\"pdf-text-layer\",\"table\",\"form\",\"ocr\",\"transcribed\"]},\"ExtractionOutcome\":{\"description\":\"The \
   full outcome of text extraction for one representation. Discriminated on \
   `kind`: 'extracted' \226\128\148 the anchored text with its provenance; \
   'declined' \226\128\148 a named decline. ocrConfidence is extraction \
   quality for operators, deliberately not anchor \
   confidence.\",\"oneOf\":[{\"$ref\":\"#/definitions/ExtractedText\"},{\"$ref\":\"#/definitions/ExtractionDeclined\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/definitions/ExtractedText\",\"declined\":\"#/definitions/ExtractionDeclined\"}}},\"FailedJobConclusion\":{\"description\":\"The \
   dispatcher's word that the dead-worker sweep concluded a running job whose \
   worker had gone silent, as a `job:fail` would have: it is retried when its \
   budget allows, and failed \
   otherwise.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"outcome\":{\"type\":\"string\",\"enum\":[\"failed\"]},\"requester\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"attempt\":{\"description\":\"Which attempt the sweep concluded, \
   1-based: the job's `retryCount` before it, and \
   one.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"error\":{\"description\":\"The \
   sweep's error, the `presumed-dead` of \
   definitions/tables/dispatcher/messages.ml.\",\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/definitions/FailureClass\"},\"willRetry\":{\"description\":\"Whether \
   the job was put back to `pending` to be tried again, by the predicate a \
   `job:fail` is judged \
   by.\",\"type\":\"boolean\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"outcome\",\"requester\",\"attempt\",\"error\",\"failureClass\",\"willRetry\"]},\"FailureClass\":{\"description\":\"The \
   class of a job's failure, stated by the worker, where the failure is still \
   typed: at the gateway it is already text, and classing a failure by its \
   text is what this exists to avoid. A job no worker concluded, because its \
   worker stopped reporting, is classed by the dispatcher, as 'transient'. \
   Each value is a claim. 'transient': nothing about the request was judged \
   (the worker's own bound ran out, the provider said not now), so another \
   attempt may succeed. 'deterministic': the same request cannot succeed on a \
   second attempt. 'withheld': the model's provider had the request and \
   withheld its answer, by a refusal or a content filter, and the same request \
   is withheld again; nothing broke. A 'deterministic' or a 'withheld' failure \
   is not retried, whatever retry budget is left. ABSENT means the failure was \
   not classified, which is not the claim 'transient' makes; it is retried as \
   a transient one is. Only a failure known to be deterministic or withheld is \
   called so: calling a transient failure either one halves reliability, where \
   the reverse costs one wasted \
   attempt.\",\"type\":\"string\",\"enum\":[\"transient\",\"deterministic\",\"withheld\"]},\"FileEntry\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"file\"]},\"name\":{\"description\":\"Entry \
   name (basename)\",\"type\":\"string\"},\"path\":{\"description\":\"Path \
   relative to project \
   root\",\"type\":\"string\"},\"size\":{\"description\":\"File size in \
   bytes\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"mtime\":{\"description\":\"Last \
   modified time (ISO \
   8601)\",\"type\":\"string\",\"format\":\"date-time\"},\"tracked\":{\"description\":\"True \
   if this file is a tracked resource in the Knowledge \
   Base\",\"type\":\"boolean\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   ID (only when tracked is true)\"},\"entityTypes\":{\"description\":\"Entity \
   types assigned to this resource (only when tracked is \
   true)\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"annotationCount\":{\"description\":\"Number \
   of annotations on this resource (only when tracked is \
   true)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"creator\":{\"description\":\"DID \
   of the resource's creator \226\128\148 the first of its derived \
   `wasAttributedTo`, the requester as the knowledge base recorded it (only \
   when tracked is \
   true)\",\"type\":\"string\"}},\"required\":[\"type\",\"name\",\"path\",\"size\",\"mtime\",\"tracked\"],\"additionalProperties\":false},\"FollowerFollowing\":{\"description\":\"How \
   far a follower of the record has followed it, as every follower says it at \
   its health port (WEAVER.md \194\167 Health, SMELTER.md \194\167 \
   Health).\",\"type\":\"object\",\"properties\":{\"sweep\":{\"description\":\"The \
   latest sweep's phase: `pending` before its stream first opens, `running`, \
   `done`, or `due` where the record could not be listed and the sweep is \
   tried \
   again.\",\"type\":\"string\",\"enum\":[\"pending\",\"running\",\"done\",\"due\"]},\"stopped\":{\"description\":\"How \
   many resources' logs a failed taking has stopped until the next \
   sweep.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"refused\":{\"description\":\"How \
   many events it refused as recorded since it \
   started.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"streamDrops\":{\"description\":\"How \
   many times its stream has dropped since it \
   started.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"sweep\",\"stopped\",\"refused\",\"streamDrops\"],\"additionalProperties\":false},\"FragmentSelector\":{\"description\":\"W3C \
   Web Annotation FragmentSelector: a part of a PDF, named by an RFC 3778 \
   fragment, or of audio or video, named by a Media Fragments one. The \
   resource's media type says which of the two its value is read as, whether \
   or not `conformsTo` \
   does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
   fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of a PDF, \
   't=12.5,17' of audio or \
   video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
   identifying the fragment syntax \
   specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"FrameAddEntityTypeCommand\":{\"description\":\"Bus \
   command to add a new entity type to the KB's vocabulary. Carried on the \
   `frame:add-entity-type` channel \226\128\148 Frame is the schema-layer flow \
   that owns vocabulary \
   writes.\",\"type\":\"object\",\"properties\":{\"tag\":{\"type\":\"string\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"tag\"]},\"FrameAddOk\":{\"description\":\"Success \
   reply to a command that adds to the KB's vocabulary, matched to the \
   originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/FrameAddOkResponse\"}},\"required\":[\"response\"]},\"FrameAddOkResponse\":{\"description\":\"What \
   the command did to the KB's \
   vocabulary.\",\"type\":\"object\",\"properties\":{\"changed\":{\"description\":\"Whether \
   the vocabulary changed. False when it had the entity type, or an equal tag \
   schema under the same id: nothing was recorded, and no event \
   follows.\",\"type\":\"boolean\"}},\"required\":[\"changed\"]},\"FrameAddTagSchemaCommand\":{\"description\":\"Bus \
   command to register a tag schema with the KB's runtime registry. Carried on \
   the `frame:add-tag-schema` channel \226\128\148 Frame is the schema-layer \
   flow that owns vocabulary writes. Most-recent registration of a given \
   `schema.id` wins; the projection reflects the latest content. Identical \
   re-registrations are silent; differing content overwrites and logs a \
   warning.\",\"type\":\"object\",\"properties\":{\"schema\":{\"$ref\":\"#/definitions/TagSchema\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"schema\"]},\"GatewayConfig\":{\"description\":\"Everything \
   the gateway reads at boot: nothing in it is defaulted by the gateway. The \
   launcher writes it for the gateway it starts \226\128\148 from the \
   knowledge base's committed identity and its stack documents \226\128\148 \
   and a gateway started any other way is given the same document at the path \
   its `--config` flag names (the image passes `/etc/xynolog/gateway.json`). \
   Started without `--config`, or with a path that names no file, the gateway \
   refuses to start and says which. Secrets are never values here: a field \
   that needs one names the environment variable holding it. The gateway's \
   other inputs are the environment variables \
   definitions/tables/service_environment/variables.ml lists for it, and the \
   ones this document names. A document that is not this schema's is refused \
   at boot, by its first fault \
   (definitions/tables/service_environment/boot_refusals.ml's \
   `invalid`).\",\"type\":\"object\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"port\":{\"description\":\"The \
   port the gateway listens on, on every address the host has: IPv4 and \
   IPv6.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"publicUrl\":{\"description\":\"The \
   URL clients reach this gateway at: the `servers` entry of the OpenAPI \
   document it \
   serves.\",\"type\":\"string\",\"minLength\":1},\"identity\":{\"description\":\"The \
   issuer this knowledge base \
   trusts.\",\"type\":\"object\",\"properties\":{\"issuer\":{\"description\":\"The \
   issuer URL, exactly as tokens carry it in \
   `iss`.\",\"type\":\"string\",\"minLength\":1},\"subjectClaim\":{\"description\":\"The \
   claim a person's DID is built from: `did:web:<domain>:users:<its \
   value>`.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"issuer\",\"subjectClaim\"],\"additionalProperties\":false},\"archivist\":{\"$ref\":\"#/definitions/ServiceAddress\",\"description\":\"Where \
   the Archivist listens.\"},\"signal\":{\"description\":\"The signal plane: \
   `in-process`, one gateway on its own fabric; or `nats`, the fabric every \
   replica on one broker shares, which requires `servers` and a broker with \
   JetStream.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"in-process\",\"nats\"]},\"servers\":{\"description\":\"The \
   broker's address (`host:port`, or several, comma-separated). Required for \
   `nats`.\",\"type\":\"string\",\"minLength\":1},\"userEnv\":{\"description\":\"The \
   environment variable holding the broker user, when the broker requires \
   one.\",\"type\":\"string\",\"minLength\":1},\"passwordEnv\":{\"description\":\"The \
   environment variable holding the broker password, when the broker requires \
   one.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\"],\"additionalProperties\":false},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"},\"capacity\":{\"description\":\"What \
   this gateway process can hold, from the memory its deployment gives it. \
   `queuedBytes`: the bytes queued for all its streams together; at it, a new \
   stream is refused with 503 (`AtCapacity`, code `capacity`) until the queues \
   drain \226\128\148 each stream's own bound is \
   `x-xynolog-limits.pendingWriteBytes`. `connections`: the connections it \
   holds open at once; one past it is closed unanswered. The launcher derives \
   both from the memory it gives the gateway's \
   container.\",\"type\":\"object\",\"properties\":{\"queuedBytes\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"connections\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"queuedBytes\",\"connections\"],\"additionalProperties\":false}},\"required\":[\"kb\",\"port\",\"publicUrl\",\"identity\",\"archivist\",\"signal\",\"logLevel\",\"logFormat\",\"capacity\"],\"additionalProperties\":false},\"GatherAnnotationComplete\":{\"description\":\"Completion \
   payload emitted on the gather:annotation-complete bus channel when \
   annotation context gathering \
   finishes.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation whose context was \
   gathered\"},\"response\":{\"$ref\":\"#/definitions/GatheredContext\",\"description\":\"The \
   gathered annotation context (unified GatheredContext, \
   focus.kind:'annotation')\"}},\"required\":[\"annotationId\",\"response\"]},\"GatherAnnotationOptions\":{\"description\":\"Optional \
   configuration for an annotation-focus gather, which windows text around a \
   mark. Distinct from the resource-focus options (depth / maxResources / \
   includeContent / includeSummary), which traverse the resource \
   graph.\",\"type\":\"object\",\"properties\":{\"includeSourceContext\":{\"description\":\"Whether \
   to include source context in the gathered \
   result\",\"type\":\"boolean\",\"default\":true},\"includeTargetContext\":{\"description\":\"Whether \
   to include target context in the gathered \
   result\",\"type\":\"boolean\",\"default\":true},\"contextWindow\":{\"description\":\"How \
   much of the text on each side of the annotation to include, counted in \
   Unicode code \
   points\",\"type\":\"integer\",\"default\":1000,\"minimum\":100,\"maximum\":5000}}},\"GatherAnnotationRequest\":{\"description\":\"Request \
   payload sent on the gather:requested bus channel to gather context for an \
   annotation.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation to gather context \
   for\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource the annotation belongs \
   to\"},\"options\":{\"$ref\":\"#/definitions/GatherAnnotationOptions\"}},\"required\":[\"annotationId\",\"resourceId\"]},\"GatherFailed\":{\"description\":\"The \
   payload of `gather:failed`: a CommandError that names the annotation whose \
   context could not be \
   gathered.\",\"allOf\":[{\"$ref\":\"#/definitions/CommandError\"},{\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   annotation the gather was asked \
   for.\"}},\"required\":[\"annotationId\"]}]},\"GatherReferencedByRequest\":{\"description\":\"Request \
   for a page of the annotations elsewhere, and the conversations, that refer \
   to a resource. The Librarian answers from the \
   graph.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\",\"description\":\"The \
   one motivation the annotations answered have. A conversation has none, so \
   where one is stated annotations alone are answered. Where none is, every \
   annotation and every conversation that refers to the resource \
   is.\"},\"offset\":{\"description\":\"How many of what refers to the \
   resource are passed over before the page \
   begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   most entries a page \
   has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":100}},\"required\":[\"resourceId\"]},\"GatherReferencedByResult\":{\"description\":\"A \
   page of the annotations elsewhere that refer to a \
   resource\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetReferencedByResponse\"}},\"required\":[\"response\"]},\"GatherResourceComplete\":{\"description\":\"Completion \
   payload emitted on the gather:resource-complete bus channel when resource \
   context gathering \
   finishes.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource whose context was \
   gathered\"},\"response\":{\"$ref\":\"#/definitions/GatheredContext\",\"description\":\"The \
   gathered resource context (unified GatheredContext, \
   focus.kind:'resource')\"}},\"required\":[\"resourceId\",\"response\"]},\"GatherResourceFailed\":{\"description\":\"The \
   payload of `gather:resource-failed`: a CommandError that names the resource \
   whose context could not be \
   gathered.\",\"allOf\":[{\"$ref\":\"#/definitions/CommandError\"},{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the gather was asked \
   for.\"}},\"required\":[\"resourceId\"]}]},\"GatherResourceRequest\":{\"description\":\"Request \
   payload sent on the gather:resource-requested bus channel to gather context \
   for a \
   resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource to gather context \
   for\"},\"options\":{\"$ref\":\"#/definitions/GatherResourceRequestOptions\"}},\"required\":[\"resourceId\",\"options\"]},\"GatherResourceRequestOptions\":{\"description\":\"Gathering \
   configuration\",\"type\":\"object\",\"properties\":{\"depth\":{\"description\":\"How \
   many links out from the resource the knowledge graph reaches, nearest \
   first: 1 is what the resource links to and what cites it, and each further \
   link out adds what those link to and what cites \
   them\",\"type\":\"integer\",\"minimum\":1,\"maximum\":3},\"maxResources\":{\"description\":\"The \
   most resources the context takes, the resource it is gathered around among \
   them, and the most passages like \
   it\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200},\"includeContent\":{\"description\":\"Whether \
   to include resource content in the gathered \
   result\",\"type\":\"boolean\"},\"includeSummary\":{\"description\":\"Whether \
   to include resource summaries in the gathered \
   result\",\"type\":\"boolean\"},\"excludeEntityTypes\":{\"description\":\"Entity \
   types to exclude from the semantic recall built into this context \
   (caller-supplied; e.g. a chat consumer passes ['Question'] so prior \
   questions never ground answer generation). Optional; default \
   none.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"depth\",\"maxResources\",\"includeContent\",\"includeSummary\"]},\"GatherSummaryRequest\":{\"description\":\"Request \
   to generate an AI summary of an \
   annotation\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"annotationId\",\"resourceId\"]},\"GatheredContext\":{\"description\":\"Context \
   gathered for a gather.* call \226\128\148 consumed by yield.* (generation) \
   and the matcher. A shared base (graph, semanticContext, metadata, \
   inferredRelationshipSummary) plus a discriminated `focus` that names the \
   anchor: an annotation or a whole \
   resource.\",\"type\":\"object\",\"properties\":{\"focus\":{\"description\":\"The \
   gather anchor. Discriminated on \
   `kind`.\",\"oneOf\":[{\"description\":\"Annotation-anchored \
   focus.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"annotation\":{\"$ref\":\"#/definitions/Annotation\",\"description\":\"The \
   annotation this context was gathered \
   for\"},\"sourceResource\":{\"$ref\":\"#/definitions/ResourceDescriptor\",\"description\":\"The \
   resource containing the annotation\"},\"selected\":{\"description\":\"Text \
   context around the annotation \
   target\",\"type\":\"object\",\"properties\":{\"before\":{\"description\":\"Text \
   appearing before the selected \
   passage\",\"type\":\"string\"},\"text\":{\"description\":\"The selected \
   text passage (the annotation \
   target)\",\"type\":\"string\"},\"after\":{\"description\":\"Text appearing \
   after the selected \
   passage\",\"type\":\"string\"}},\"required\":[\"text\"]},\"userHint\":{\"description\":\"User-provided \
   hint to supplement or replace the selected text for search and \
   generation\",\"type\":\"string\"},\"targetResource\":{\"$ref\":\"#/definitions/ResourceDescriptor\",\"description\":\"The \
   resource the annotation links to, if it is a resolved reference. Dormant \
   capability \226\128\148 produced/exposed but not yet \
   consumed.\"},\"targetContext\":{\"description\":\"Context about the \
   annotation's link target. Dormant \226\128\148 produced/exposed but not yet \
   consumed.\",\"type\":\"object\",\"properties\":{\"content\":{\"type\":\"string\"},\"summary\":{\"type\":\"string\"}},\"required\":[\"content\"]}},\"required\":[\"kind\",\"annotation\",\"sourceResource\"]},{\"description\":\"Whole-resource \
   focus.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\",\"description\":\"The \
   resource this context was gathered \
   for\"},\"summary\":{\"type\":\"string\"},\"suggestedReferences\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"maxItems\":3},\"content\":{\"description\":\"Resource \
   content (included when \
   requested)\",\"type\":\"object\",\"properties\":{\"main\":{\"description\":\"Content \
   of the focal \
   resource\",\"type\":\"string\"},\"related\":{\"description\":\"Map of \
   related resource IDs to their \
   content\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"maxProperties\":199}}}},\"required\":[\"kind\",\"resource\"]}]},\"graph\":{\"$ref\":\"#/definitions/KnowledgeGraph\",\"description\":\"Knowledge \
   graph backbone \226\128\148 resources AND annotations as typed nodes. The \
   flattened views (connections, citedBy, siblings) are derived from \
   this.\"},\"semanticContext\":{\"description\":\"Semantically similar \
   passages from across the knowledge base, found via vector \
   search\",\"type\":\"object\",\"properties\":{\"similar\":{\"description\":\"Passages \
   ranked by cosine similarity to the focal \
   text\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/SemanticMatch\"},\"maxItems\":200},\"excludedEntityTypes\":{\"description\":\"Entity \
   types excluded from this recall \226\128\148 a record of how `similar` was \
   filtered (e.g. ['Question'] so answer-generation never surfaces prior \
   questions). Absent when no exclusion was \
   applied.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"similar\"]},\"metadata\":{\"description\":\"Context \
   metadata about the focal anchor and its \
   source\",\"type\":\"object\",\"properties\":{\"resourceType\":{\"description\":\"Type \
   of source resource (e.g., 'document', 'image', \
   'video')\",\"type\":\"string\"},\"language\":{\"description\":\"BCP 47 \
   language tag of source \
   content\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
   types associated with the focal \
   anchor\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"maxItems\":100},\"entityTypeFrequencies\":{\"description\":\"How \
   many of the knowledge base's resources carry each of `entityTypes` (for \
   IDF-like weighting): one no resource carries is not named. A KB-wide \
   statistic, not a neighborhood property \226\128\148 kept here rather than \
   on the \
   graph.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxProperties\":100}}},\"inferredRelationshipSummary\":{\"description\":\"LLM-generated \
   summary of the focal anchor's relationships in the knowledge \
   graph\",\"type\":\"string\"}},\"required\":[\"focus\",\"graph\",\"metadata\"]},\"GenerationJobParams\":{\"description\":\"The \
   parameters of a `yield` job that yields a resource: what it is asked to \
   make (GenerationJobRequest) and the gathered context it is made from. The \
   job's resource is derived from `context.focus` by the dispatcher (resource \
   focus \226\134\146 focus.resource; annotation focus \226\134\146 \
   focus.sourceResource, with the worker binding to focus.annotation), and the \
   dispatcher refuses a parameter this schema does not \
   name.\",\"allOf\":[{\"$ref\":\"#/definitions/GenerationJobRequest\"},{\"type\":\"object\",\"properties\":{\"context\":{\"$ref\":\"#/definitions/GatheredContext\",\"description\":\"The \
   gathered context that grounds the generation. Its `focus` names the anchor: \
   the DISPATCHER derives the job's resourceId from it (resource focus \
   \226\134\146 focus.resource; annotation focus \226\134\146 \
   focus.sourceResource, with the worker auto-binding to focus.annotation) and \
   REJECTS a caller-supplied id \226\128\148 the context is authoritative. \
   Under `cite`, the ids its embedding carries are the only valid citation \
   targets.\"}},\"required\":[\"context\"]}]},\"GenerationJobRequest\":{\"description\":\"What \
   a `yield` job that yields a resource is asked to make: every parameter of \
   GenerationJobParams but its `context`, the input the resource is made from. \
   It is what `job:queued` carries of the job's \
   parameters.\",\"type\":\"object\",\"properties\":{\"yields\":{\"description\":\"What \
   the job yields: a resource. A job that yields a resource's anchored text \
   takes other \
   parameters.\",\"type\":\"string\",\"enum\":[\"resource\"]},\"title\":{\"description\":\"Title \
   of the generated resource. Not empty: the gateway refuses a `job:create` \
   whose title \
   is.\",\"type\":\"string\",\"minLength\":1},\"storageUri\":{\"description\":\"Storage \
   URI for the generated resource's content \226\128\148 AUTHORITATIVE: the \
   worker writes exactly here and never derives a location from the title. Not \
   empty, and there is no fallback: the gateway refuses a `job:create` whose \
   storageUri is. No part of its path begins with a `.`, unless it is `.` \
   alone. No other file is there, and no resource holds one there, by whatever \
   name of the place, though the file be gone. The Archivist refuses the \
   content otherwise, once it is \
   made.\",\"type\":\"string\",\"minLength\":1},\"prompt\":{\"description\":\"Refining \
   instruction, composed with `task` (task = what, prompt = \
   how).\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity-type \
   tags to stamp on the synthesized resource. Used both as a prompt bias for \
   the generation worker and as the `entityTypes` set on the resulting \
   resource.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"language\":{\"description\":\"Annotation/resource \
   body locale \226\128\148 language the generated resource is written in \
   (typically the user's UI locale). \
   BCP-47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"Source-resource \
   locale \226\128\148 language of the resource being referenced, used in the \
   prompt so the LLM understands embedded source-context snippets when source \
   \226\137\160 target language. \
   BCP-47.\",\"type\":\"string\"},\"temperature\":{\"description\":\"Sampling \
   temperature for the generation, sent where the engine's provider takes one \
   (WORKER-SERVICE.md Y2). An Anthropic engine sends none, whatever the job \
   says (D20).\",\"type\":\"number\"},\"maxTokens\":{\"description\":\"Output \
   token budget forwarded to the model. Length never determines \
   structure.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"outputMediaType\":{\"$ref\":\"#/definitions/SupportedMediaType\",\"description\":\"Requested \
   media type of the generated resource's content. Default `text/markdown` at \
   the worker, which validates it against its supported output set and FAILS \
   the job for anything it can't write \226\128\148 not a silent \
   fallback.\"},\"task\":{\"description\":\"What the model is asked to produce \
   \226\128\148 the prompt's framing verb. The examples are the values the \
   worker has tested framings for, the `tasks` of \
   definitions/tables/worker/generation_choices.ml; any other string is used \
   VERBATIM as the framing instruction (loud degrade: the worker warns, never \
   silently falls back). Unset \226\135\146 \
   'resource'.\",\"type\":\"string\",\"examples\":[\"resource\",\"answer\",\"summary\"]},\"structure\":{\"description\":\"How \
   the output is internally segmented \226\128\148 shape for text-bearing \
   media, subordinate to `outputMediaType` (never its peer). The examples are \
   the values the worker has directives of its own for, the `structures` of \
   definitions/tables/worker/generation_choices.ml; any other string becomes a \
   freeform \\\"organize as: \226\128\166\\\" directive (loud degrade). Unset \
   \226\135\146 NO structure directive at all \226\128\148 the task framing \
   and the model determine \
   shape.\",\"type\":\"string\",\"examples\":[\"prose\",\"sections\",\"chat\"]},\"cite\":{\"description\":\"Ask \
   the model to cite its sources, by the ids the gathered context labels its \
   passages with. The model wraps the words a source supports as `[[<id>: \
   <claim>]]`, the ids of several sources separated by commas; a bare \
   `[[<id>]]` is replaced by the source's name. The worker checks every id \
   against the gathered context (an id it did not show is dropped, with a \
   warning), takes every token out of the stored content, and mints a W3C \
   linking annotation on the new resource over exactly the words each token \
   cites.\",\"type\":\"boolean\"}},\"required\":[\"yields\",\"title\",\"storageUri\"]},\"GetAnnotationHistoryResponse\":{\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/AttributedEvent\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"events\",\"total\",\"annotationId\",\"resourceId\"]},\"GetAnnotationResponse\":{\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/definitions/Annotation\"},\"resource\":{\"anyOf\":[{\"$ref\":\"#/definitions/ResourceDescriptor\"},{\"type\":\"null\"}]},\"resolvedResource\":{\"anyOf\":[{\"$ref\":\"#/definitions/ResourceDescriptor\"},{\"type\":\"null\"}]}},\"required\":[\"annotation\",\"resource\",\"resolvedResource\"]},\"GetAnnotationsResponse\":{\"type\":\"object\",\"properties\":{\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Annotation\"}},\"total\":{\"description\":\"Total \
   number of \
   annotations\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"motivation\":{\"$ref\":\"#/definitions/Motivation\",\"description\":\"Motivation \
   filter applied (if \
   any)\"}},\"required\":[\"annotations\",\"total\"]},\"GetEntityTypesResponse\":{\"type\":\"object\",\"properties\":{\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"entityTypes\"]},\"GetEventsResponse\":{\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/AttributedEvent\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"events\",\"total\",\"resourceId\"]},\"GetReferencedByResponse\":{\"description\":\"One \
   page of the annotations elsewhere, and the conversations, that refer to a \
   resource.\",\"type\":\"object\",\"properties\":{\"referencedBy\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/IncomingReference\"}},\"total\":{\"description\":\"How \
   many annotations and conversations refer to the resource in all, or \
   annotations alone, of the motivation the request states, where it states \
   one, and not only on this \
   page.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
   many of what refers to the resource were passed over before this page, as \
   the request \
   stated.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   limit the page was made \
   with.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"referencedBy\",\"total\",\"offset\",\"limit\"]},\"GetResourceByTokenResponse\":{\"type\":\"object\",\"properties\":{\"sourceResource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"},\"expiresAt\":{\"description\":\"ISO \
   8601 timestamp when token \
   expires\",\"type\":\"string\"}},\"required\":[\"sourceResource\",\"expiresAt\"]},\"GetResourceResponse\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"},\"annotations\":{\"description\":\"All \
   annotations for the resource (highlights, references, assessments, \
   etc.)\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Annotation\"}}},\"required\":[\"resource\",\"annotations\"]},\"GetTagSchemasResponse\":{\"type\":\"object\",\"properties\":{\"tagSchemas\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/TagSchema\"}}},\"required\":[\"tagSchemas\"]},\"GivenTextKind\":{\"description\":\"Which \
   text a model is given beside a conversation: its `instructions`, or its \
   `tool-definitions`. Each is what the text's resource was made \
   as.\",\"type\":\"string\",\"enum\":[\"instructions\",\"tool-definitions\"]},\"GivenTextUpload\":{\"description\":\"The \
   multipart upload of a text a model is given beside a conversation: its \
   instructions, or the definitions of its tools. A client sends it to the \
   gateway's `POST /given-texts`, which forwards it untouched to the \
   Archivist's route of the same path. The same text is one resource, whoever \
   sends it and for whichever conversation, so an upload says nothing else of \
   it.\",\"type\":\"object\",\"properties\":{\"madeAs\":{\"$ref\":\"#/definitions/GivenTextKind\"},\"file\":{\"$ref\":\"#/definitions/Binary\",\"description\":\"The \
   text, in UTF-8. Tool definitions are JSON, spelled in any way: the \
   knowledge base keeps them as canonical JSON, so that the same tools are the \
   same \
   text.\"}},\"required\":[\"madeAs\",\"file\"]},\"GraphAnnotationNode\":{\"description\":\"An \
   annotation's graph presence. The node IS the annotation as the graph holds \
   it, so the W3C object is required: its target's selectors are there, which \
   is what lets a client place context annotations without a second fetch, and \
   a link in its body is without the passage it names, which \
   `browse:annotation-requested` gives. Citations ride here too: an inbound \
   reference is its linking annotation, anchored by an `annotation-of` edge to \
   the resource it lives on and a `cites` edge to the focal \
   resource.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   AnnotationId \226\128\148 the same value as \
   annotation.id\"},\"type\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"label\":{\"description\":\"The \
   annotation's motivation, as a display \
   label\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
   types carried by the \
   annotation\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"annotation\":{\"$ref\":\"#/definitions/Annotation\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\",\"annotation\"]},\"GraphCiter\":{\"description\":\"A \
   resource an annotation on which cites a knowledge graph's main \
   resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"resourceName\":{\"description\":\"Its \
   node's label, or its id where the graph has no node for \
   it.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"resourceName\"],\"additionalProperties\":false},\"GraphConfig\":{\"description\":\"The \
   graph database a service writes or reads, and what that kind of database \
   needs to be reached: one of the kinds `xynolog-graph` has a store for, told \
   apart by `type`. A secret is never a value here: a database's password is \
   named by the environment variable that holds \
   it.\",\"oneOf\":[{\"$ref\":\"#/definitions/Neo4jGraphConfig\"},{\"$ref\":\"#/definitions/JanusGraphConfig\"},{\"$ref\":\"#/definitions/MemoryGraphConfig\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"neo4j\":\"#/definitions/Neo4jGraphConfig\",\"janusgraph\":\"#/definitions/JanusGraphConfig\",\"memory\":\"#/definitions/MemoryGraphConfig\"}}},\"GraphConnection\":{\"description\":\"An \
   edge out of a knowledge graph's main resource that is no citation, and the \
   node at its other \
   end.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"resourceName\":{\"description\":\"The \
   name of the edge's target: its node's label, or its id where the graph has \
   no node for \
   it.\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"The entity \
   types of the target's node, none where it has no node or its node states \
   none.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"bidirectional\":{\"description\":\"The \
   edge's flag, false where it states \
   none.\",\"type\":\"boolean\"}},\"required\":[\"resourceId\",\"resourceName\",\"entityTypes\",\"bidirectional\"],\"additionalProperties\":false},\"GraphResourceNode\":{\"description\":\"A \
   resource's presence in the gathered knowledge \
   graph.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource's \
   ResourceId\"},\"type\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"label\":{\"description\":\"The \
   resource's display name \226\128\148 its raw id when the resource's view \
   was missing at build \
   time\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity types \
   on the \
   resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\"]},\"HealthResponse\":{\"description\":\"Liveness: \
   the process is up and serving. It asks nothing of the Archivist or the \
   broker \226\128\148 a gateway that cannot reach them refuses to start, so \
   one that answers here got past both at \
   boot.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\"},\"message\":{\"type\":\"string\"},\"version\":{\"type\":\"string\"},\"timestamp\":{\"type\":\"string\"}},\"required\":[\"status\",\"message\",\"version\",\"timestamp\"]},\"HighlightingJobParams\":{\"description\":\"What \
   a highlighting job takes: passages of the resource worth a reader's \
   attention are marked, with no text of the job's \
   own.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"highlighting\"]},\"instructions\":{\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\",\"type\":\"string\"},\"density\":{\"description\":\"How many \
   annotations to aim for per 2000 words of the \
   resource.\",\"type\":\"number\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"HttpEndpoint\":{\"description\":\"A \
   knowledge base reached through its gateway, over HTTP. The gateway's origin \
   is the protocol, the host in lowercase and the port; a host that is not a \
   host's name is refused before it is put into a URL \
   (definitions/tables/session/gateway_url_cases.ml).\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant: \
   the endpoint is a gateway reached over \
   HTTP.\",\"type\":\"string\",\"enum\":[\"http\"]},\"host\":{\"description\":\"The \
   gateway's host, as a person or the launcher gave \
   it.\",\"type\":\"string\"},\"port\":{\"description\":\"The gateway's \
   port.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"protocol\":{\"description\":\"What \
   the gateway is reached \
   over.\",\"type\":\"string\",\"enum\":[\"http\",\"https\"]}},\"required\":[\"kind\",\"host\",\"port\",\"protocol\"]},\"IncomingReference\":{\"description\":\"What \
   refers to a resource from elsewhere: an annotation, or a conversation. Tell \
   them apart by \
   `kind`.\",\"oneOf\":[{\"$ref\":\"#/definitions/AnnotationReference\"},{\"$ref\":\"#/definitions/ConversationReference\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"annotation\":\"#/definitions/AnnotationReference\",\"conversation\":\"#/definitions/ConversationReference\"}}},\"InferenceLimits\":{\"description\":\"A \
   model's ceilings as its engine has learned them: from the provider itself \
   where the provider states them (WORKER-SERVICE.md: Ollama's /api/show, M2; \
   Anthropic's Models API, M5; Google's models.get, M6; the window of \
   Together's model list, M8), and otherwise from the model catalogue the \
   service's document names (B4): all of an OpenAI model's (M7), and what a \
   Together model writes and the most input it takes. contextTokens is the \
   most input a model takes, and maxOutputTokens the most it writes. Ollama \
   has one window for both and no separate ceiling on either, so it reports \
   the window as both: maxOutputTokens === contextTokens is read as a shared \
   window.\",\"type\":\"object\",\"properties\":{\"contextTokens\":{\"description\":\"The \
   most input the model takes, in tokens. Ollama: its window, which what it \
   writes shares. OpenAI and Together: the window too, where nothing states \
   that the model takes less input than \
   that.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"maxOutputTokens\":{\"description\":\"Maximum \
   output tokens per generation. Equal to contextTokens when the provider has \
   a single shared \
   window.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"acceptsTemperature\":{\"description\":\"Whether \
   this engine accepts a caller-supplied sampling temperature (Anthropic: \
   false, since under version 2026-10-21 of its API, which every request of an \
   Anthropic engine names, the provider refuses a temperature on every model, \
   WORKER-SERVICE.md M5; Ollama: always true, M2; Google, OpenAI and Together: \
   what the model catalogue says, M6 to M8). Consumers treat only an explicit \
   false as 'hide temperature controls' \226\128\148 absence means no \
   claim.\",\"type\":\"boolean\"}},\"required\":[\"contextTokens\",\"maxOutputTokens\"]},\"InferenceLimitsRequest\":{\"description\":\"Request \
   for the inference limits of the engines one service holds a client for. \
   Answered on job:limits-requested by the worker, and on \
   gather:limits-requested and match:limits-requested by the librarian: each \
   service that holds an inference credential reports for its own engines, so \
   no other service needs \
   one.\",\"type\":\"object\",\"properties\":{}},\"InferenceLimitsResult\":{\"description\":\"The \
   inference limits one service discovered for the engines it holds a client \
   for. An engine whose discovery is currently unavailable is \
   absent.\",\"type\":\"object\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"limits\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/EngineLimits\"}}},\"required\":[\"limits\"]}},\"required\":[\"response\"]},\"InferenceProvider\":{\"description\":\"The \
   inference provider: who serves the model. `anthropic`, `google`, `openai` \
   and `together` are those companies' own APIs. `llamacpp`, `ollama` and \
   `vllm` are servers a deployment runs or reaches, each named for the \
   server's software. Which of them take a key, and what each is called, is \
   definitions/tables/inference/provider_keys.ml's to \
   say.\",\"type\":\"string\",\"enum\":[\"anthropic\",\"google\",\"llamacpp\",\"ollama\",\"openai\",\"together\",\"vllm\"]},\"Instrument\":{\"description\":\"One \
   thing an act was done with: a model, a text extractor, an application, a \
   pen. It is what the one who acted says, recorded as theirs and not checked. \
   Who acted is never said here: that is the event's `userId`, which the \
   gateway \
   verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
   the thing is called. A model's is the identifier its provider gives it \
   (e.g. gemma2:27b, \
   claude-sonnet-5).\",\"type\":\"string\",\"minLength\":1},\"provider\":{\"description\":\"Who \
   serves the thing, where somebody does (e.g. ollama, \
   anthropic).\",\"type\":\"string\",\"minLength\":1},\"version\":{\"description\":\"Which \
   version of the thing it \
   was.\",\"type\":\"string\",\"minLength\":1},\"settings\":{\"description\":\"How \
   the thing was set (e.g. temperature, maxTokens): names of the writer's \
   choosing, each with a number, true or false, or a text of at most 256 code \
   points. A name a credential goes by is refused; a credential under any \
   other name is recorded as any setting \
   is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"minProperties\":1,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"JanusGraphConfig\":{\"description\":\"A \
   graph kept in a JanusGraph server, asked in Gremlin over HTTP, so the \
   server must serve HTTP. No service has been run against \
   one.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"janusgraph\"]},\"host\":{\"description\":\"The \
   server's \
   host.\",\"type\":\"string\",\"minLength\":1},\"port\":{\"description\":\"The \
   port its Gremlin endpoint answers HTTP \
   on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535}},\"required\":[\"type\",\"host\",\"port\"],\"additionalProperties\":false},\"Job\":{\"description\":\"A \
   job as the dispatcher holds it. Its `status` decides which timestamps and \
   outcome fields it carries. It is what the queue stores, inside a JobRecord, \
   what a claim returns (`job:claimed`, always `running`), and what a status \
   and a list answer and an announcement tells (`job:status-result`, \
   `job:list-result`, `job:announce`), a `yield` job's params there without \
   their \
   `context`.\",\"oneOf\":[{\"$ref\":\"#/definitions/JobPending\"},{\"$ref\":\"#/definitions/JobRunning\"},{\"$ref\":\"#/definitions/JobComplete\"},{\"$ref\":\"#/definitions/JobFailed\"},{\"$ref\":\"#/definitions/JobCancelled\"}],\"discriminator\":{\"propertyName\":\"status\",\"mapping\":{\"pending\":\"#/definitions/JobPending\",\"running\":\"#/definitions/JobRunning\",\"complete\":\"#/definitions/JobComplete\",\"failed\":\"#/definitions/JobFailed\",\"cancelled\":\"#/definitions/JobCancelled\"}}},\"JobAnnouncement\":{\"description\":\"How \
   a job stands, which the dispatcher tells every client each time it has \
   written a change of one: created, claimed, its progress recorded, asked to \
   stop, put back to `pending`, or ended; and when the queue lets go of one. \
   It says what a status would. One may be said more than once, and two that \
   carry a job may arrive in either order: the one whose job has the higher \
   `metadata.revision` is the later. That the queue has let go of a job is the \
   last said of \
   it.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job's id, its \
   `metadata.id`.\"},\"job\":{\"$ref\":\"#/definitions/Job\",\"description\":\"The \
   job as `job:status-result` gives it: a `yield` job's params are without \
   their `context`. Absent: the queue has let go of the job, and has it no \
   longer.\"}},\"required\":[\"jobId\"]},\"JobAskCommand\":{\"description\":\"Have \
   the queue hold a job that a rule asks for. Only a service may send it. The \
   job is not the sender's: `requester` is whom it is for, and `rule` says \
   that they did not ask for it. The sender gives the job its id, so an ask \
   that is sent twice is one job: where the queue has a job of that id, \
   however it stands, nothing is \
   changed.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's roles, injected by the \
   gateway when it has any. Clients do not set \
   this.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   id the job is to have, which its sender derives from what is asked for \
   (definitions/tables/steward/id_cases.ml).\"},\"requester\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/definitions/JobRule\",\"description\":\"The \
   rule that asks for the \
   job.\"},\"job\":{\"$ref\":\"#/definitions/JobCreateCommand\",\"description\":\"What \
   is asked for, as the `job:create` for it would say it. What it says of an \
   emitter is not \
   read.\"}},\"required\":[\"jobId\",\"requester\",\"rule\",\"job\"],\"additionalProperties\":false},\"JobAssignCommand\":{\"description\":\"Bus \
   command the dispatcher emits, under its own service identity, immediately \
   after it accepts a job:claim \226\128\148 the correlated job:claimed reply \
   is unchanged. The Stower persists it as job:assigned. It is the one fact \
   only the dispatcher can vouch for: which holder took which job, and whom it \
   is for. A later write citing `jobId` is checked against the holder and its \
   `creator` derived from the requester by reading the resource's own log, \
   with nothing outside the \
   record.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"yields\":{\"$ref\":\"#/definitions/JobYield\",\"description\":\"What \
   the job yields. On a `yield` job, and on no \
   other.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   job's resource \226\128\148 for a generation, the source it generates from. \
   The assignment is persisted on this resource's \
   log.\"},\"holder\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the claimant whose claim was accepted \226\128\148 the `_userId` the \
   gateway stamped on the job:claim, restated by the \
   dispatcher.\"},\"requester\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/definitions/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"holder\",\"requester\"],\"oneOf\":[{\"properties\":{\"jobType\":{\"enum\":[\"mark\"]}},\"not\":{\"required\":[\"yields\"]}},{\"properties\":{\"jobType\":{\"enum\":[\"yield\"]}},\"required\":[\"yields\"]}]},\"JobAssignedPayload\":{\"description\":\"Payload \
   for job:assigned \226\128\148 the dispatcher's own record that it accepted \
   a claim. Emitted by the dispatcher under its service identity after a \
   successful job:claim (the correlated job:claimed reply is unchanged). This \
   is the one fact only the dispatcher can vouch for: which holder took which \
   job, and whom it is for. The Stower persists it beside job:started so that \
   a write citing `jobId` can be checked against the holder and its `creator` \
   derived from the requester with no read outside the event \
   log.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"yields\":{\"$ref\":\"#/definitions/JobYield\",\"description\":\"What \
   the job yields. On a `yield` job, and on no \
   other.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   job's resource \226\128\148 for a generation, the source it generates from. \
   Job events are scoped \
   here.\"},\"holder\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the emitter whose claim the dispatcher accepted. The bus stamped it on \
   the job:claim as `_userId`; the dispatcher restates it here under its own \
   identity.\"},\"requester\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/definitions/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"holder\",\"requester\"],\"oneOf\":[{\"properties\":{\"jobType\":{\"enum\":[\"mark\"]}},\"not\":{\"required\":[\"yields\"]}},{\"properties\":{\"jobType\":{\"enum\":[\"yield\"]}},\"required\":[\"yields\"]}]},\"JobCancelCommand\":{\"description\":\"A \
   worker's settling of a running job it holds whose work it has stopped for a \
   cancellation \226\128\148 the queue moves the job to cancelled/. Distinct \
   from JobCancelRequest (the client\226\134\146worker REQUEST to stop): this \
   is the worker saying it did, so the running job is never yanked to \
   cancelled/ out from under a live worker (the roach-motel \
   race).\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI route cancellation \
   feedback to a specific \
   annotation.\"},\"completedUnits\":{\"description\":\"The units the worker \
   had finished when it stopped. Recorded on the cancelled job's metadata so \
   the work already done stays \
   visible.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/UnitCursor\"}}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"JobCancelRequest\":{\"description\":\"Request \
   to cancel one job, named by its id. A pending job is cancelled immediately \
   by the dispatcher. A running job is cancelled only by the worker that holds \
   it: the worker stops its work and settles the job with `job:cancel` \
   (JobCancelCommand). The queue is never made to yank a running job out from \
   under a live \
   worker.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"}},\"required\":[\"jobId\"]},\"JobCancelResult\":{\"description\":\"What \
   a cancel did, in the `response` of `job:cancel-ok`: whether the queue acted \
   on the job it named. A pending job is cancelled outright; a running one is \
   left to its worker, so for it true means accepted, not \
   stopped.\",\"type\":\"object\",\"properties\":{\"cancelled\":{\"description\":\"True \
   when the queue acted on the job; false when the job is unknown, is over, or \
   left the state it was found in before the queue could \
   act.\",\"type\":\"boolean\"}},\"required\":[\"cancelled\"]},\"JobCancelled\":{\"description\":\"A \
   job cancelled before it \
   concluded.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"cancelled\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"},\"startedAt\":{\"description\":\"When \
   its claim was made; absent when it was cancelled while \
   pending.\",\"type\":\"string\"},\"completedAt\":{\"description\":\"When it \
   was \
   cancelled.\",\"type\":\"string\"},\"cancelledBy\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of the principal who asked for the cancellation: whoever sent the \
   `job:cancel-requested` that cancelled it pending, or whose request its \
   running record held. Absent when the queue has no record of who asked: the \
   worker that stopped it is not named in their \
   place.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\"],\"additionalProperties\":false},\"JobCancelledPayload\":{\"description\":\"Payload \
   for the job:cancelled domain event: the dispatcher's `job:conclude` of a \
   cancellation, recorded in the job's resource's \
   stream.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"requester\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/definitions/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"},\"cancelledBy\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of the principal who asked for the cancellation. Absent when the \
   `job:conclude` names \
   nobody.\"}},\"required\":[\"jobId\",\"jobType\",\"requester\"]},\"JobCheckpointCommand\":{\"description\":\"Command \
   to persist a running job's completed-unit checkpoint AT unit completion. \
   Distinct from JobFailCommand's checkpoint, which lands only on a clean \
   failure: a worker that dies (crash/OOM/kill) never emits job:fail, so this \
   durable, unthrottled write is what lets the janitor's stale-running \
   recovery resume a dead worker's job rather than redo its finished \
   units.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"completedUnits\":{\"description\":\"Entity-type \
   units whose annotations have been fully emitted so far. Unioned into the \
   running job's metadata checkpoint; a retry after recovery skips \
   them.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/UnitCursor\"}}},\"required\":[\"jobId\",\"completedUnits\"]},\"JobClaimCommand\":{\"description\":\"Claim \
   the NEXT pending job that matches one of `accepts` (atomic: pending \
   \226\134\146 running). A job:queued is a WAKE-UP, not a reservation: the \
   claimed job may differ from the one it names, and two claims after one \
   wake-up both succeed on different jobs instead of racing for one. \
   job:claimed carries the claimed job; job:claim-failed reports that nothing \
   matching is \
   pending.\",\"type\":\"object\",\"properties\":{\"accepts\":{\"description\":\"The \
   jobs this claim takes. A job is handed over when it matches any one of \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/JobFilter\"},\"minItems\":1},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   claimant's DID, injected by the /bus/emit gateway. Clients do not set this. \
   The dispatcher records it as the holder on \
   job:assigned.\"},\"_roles\":{\"description\":\"The claimant's capabilities \
   (the token's `roles`), injected by the /bus/emit gateway. Clients do not \
   set this. The dispatcher authorizes the claim by capability \226\128\148 it \
   admits the claim only when this carries the worker role \226\128\148 so a \
   claimant that is not a worker for this knowledge base is refused before the \
   queue is \
   consulted.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"accepts\"]},\"JobClaimedResult\":{\"description\":\"The \
   reply to a successful `job:claim`: the claimed job, now running under the \
   claimant.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/JobRunning\"}},\"required\":[\"response\"],\"additionalProperties\":false},\"JobComplete\":{\"description\":\"A \
   job its worker \
   completed.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"complete\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"},\"startedAt\":{\"description\":\"When \
   the claim that completed it was \
   made.\",\"type\":\"string\"},\"completedAt\":{\"description\":\"When it \
   completed.\",\"type\":\"string\"},\"result\":{\"$ref\":\"#/definitions/JobStoredResult\"}},\"required\":[\"status\",\"metadata\",\"params\",\"startedAt\",\"completedAt\",\"result\"],\"additionalProperties\":false},\"JobCompleteCommand\":{\"description\":\"A \
   job's worker says the job is complete. The result it carries is its verb's: \
   a `mark` job's counts or the resource a `yield` job made, or a decline from \
   either. A completion whose result is the other verb's is refused where the \
   command is \
   admitted.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobCompleteCommand\"},{\"$ref\":\"#/definitions/YieldJobCompleteCommand\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/definitions/MarkJobCompleteCommand\",\"yield\":\"#/definitions/YieldJobCompleteCommand\"}}},\"JobCompletedPayload\":{\"description\":\"Payload \
   for job:completed domain \
   event\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job was attached to, when \
   applicable\"},\"totalSteps\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"foundCount\":{\"description\":\"For \
   detection: total entities \
   found\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resultResourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"For \
   generation: ID of generated \
   resource\"},\"annotationUri\":{\"description\":\"For generation: URI of \
   annotation that triggered \
   generation\",\"type\":\"string\"},\"result\":{\"description\":\"Full result \
   object for \
   extensibility\",\"type\":\"object\",\"additionalProperties\":true}},\"required\":[\"jobId\",\"jobType\"]},\"JobConclusion\":{\"description\":\"What \
   the dispatcher says when it concludes a job itself, where no worker's \
   `job:complete` or `job:fail` says so: a cancellation, or the dead-worker \
   sweep's conclusion. It is emitted once the transition is written, reaches \
   every client, and is recorded in the job's resource's stream, as \
   `job:cancelled` or \
   `job:failed`.\",\"oneOf\":[{\"$ref\":\"#/definitions/CancelledJobConclusion\"},{\"$ref\":\"#/definitions/FailedJobConclusion\"}],\"discriminator\":{\"propertyName\":\"outcome\",\"mapping\":{\"cancelled\":\"#/definitions/CancelledJobConclusion\",\"failed\":\"#/definitions/FailedJobConclusion\"}}},\"JobCreateCommand\":{\"description\":\"Create \
   a job. A job description is its `jobType` and enough parameters to be well \
   formed: a `mark` job names its resource and, in its parameters, its \
   motivation; a `yield` job names its \
   context.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobCreateCommand\"},{\"$ref\":\"#/definitions/YieldJobCreateCommand\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/definitions/MarkJobCreateCommand\",\"yield\":\"#/definitions/YieldJobCreateCommand\"}}},\"JobCreatedResult\":{\"description\":\"Result \
   of a job:create, or of a job:ask: the queue has a job of this \
   id.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/JobCreatedResultResponse\"}},\"required\":[\"response\"]},\"JobCreatedResultResponse\":{\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"}},\"required\":[\"jobId\"]},\"JobDeclined\":{\"description\":\"Result \
   of a job that completed without doing its work because the resource could \
   not be read. Distinct from a failure: nothing went wrong, there was simply \
   no text to work with \226\128\148 an encrypted or damaged PDF, a scan whose \
   text could not be recognized, or a document that yielded nothing. A job \
   that was to add a resource's anchored text completes so when there is none \
   to add, and the decline is added in its place. The reasons are the \
   extraction vocabulary the Smelter reports on `smelt:settled`, MINUS \
   `no-extractor`: a media type that can never yield text (a zip, an image) is \
   a bad request rather than a decline, so a worker asked to detect over one \
   throws and the job reports `job:fail`. Everything here is a \
   resource-specific outcome \226\128\148 the same media type would have \
   succeeded on a different \
   document.\",\"type\":\"object\",\"properties\":{\"declined\":{\"description\":\"Always \
   true. It is what tells a decline from the result of a job that did its \
   work, which never carries \
   it.\",\"type\":\"boolean\",\"enum\":[true]},\"reason\":{\"description\":\"Why \
   the resource could not be read. A CODE, not a sentence: the client owns the \
   wording, so a browser renders it in the user's language and the CLI renders \
   English terminal copy from the same value. A prose `message` composed \
   server-side would be English \
   everywhere.\",\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\",\"empty\"]},\"contentChecksum\":{\"description\":\"The \
   content this is about, on a job that was to add a resource's anchored text: \
   the checksum of the bytes the job read, or, where it read none, of the \
   display's by the record. Absent where the record has none to name, since \
   the resource has no display or its file holds bytes the record does not say \
   it has; and on any other \
   job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"declined\",\"reason\"],\"additionalProperties\":false},\"JobFailCommand\":{\"description\":\"Command \
   to mark a job as \
   failed\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI route failure \
   feedback (error toast, revert state) to a specific \
   annotation.\"},\"error\":{\"type\":\"string\"},\"completedUnits\":{\"description\":\"Entity-type \
   units whose annotations were fully emitted before this failure \
   (checkpointed resume). The queue records them on the retried job's \
   metadata; a retried claim skips them so completed work is neither redone \
   nor \
   duplicated.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/UnitCursor\"}},\"failureClass\":{\"$ref\":\"#/definitions/FailureClass\"},\"willRetry\":{\"description\":\"Whether \
   the queue will re-queue this job for another attempt. Computed by the \
   worker from the SAME rule the queue applies when it takes the failure \
   (definitions/tables/jobs/retry_cases.ml, which every SDK and the dispatcher \
   run) using the retry budget carried on the claimed record. FALSE (or \
   absent) means this failure is TERMINAL: a client's job-watch stream ends \
   here. TRUE means the work continues on a fresh attempt \226\128\148 the \
   failure is an event, not the end, and a stream that terminated on it would \
   report a recovering run as a failed \
   one.\",\"type\":\"boolean\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\",\"error\"]},\"JobFailed\":{\"description\":\"A \
   job that failed and will not be \
   retried.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"failed\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"},\"startedAt\":{\"description\":\"When \
   the last claim was made; absent when it failed without \
   one.\",\"type\":\"string\"},\"completedAt\":{\"description\":\"When it \
   failed.\",\"type\":\"string\"},\"error\":{\"description\":\"The failure's \
   message.\",\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/definitions/FailureClass\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\",\"error\"],\"additionalProperties\":false},\"JobFailedPayload\":{\"description\":\"Payload \
   for the job:failed domain event \226\128\148 a permanent fact of the \
   resource, not operational state. It is recorded of a worker's `job:fail`, \
   and of the dispatcher's `job:conclude` when the dead-worker sweep concluded \
   the job. It carries the judgments the emitter COMPUTED, not just its \
   message: at the log they are otherwise unrecoverable, the only remaining \
   witness being a flattened English \
   string.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job was attached to, when \
   applicable\"},\"error\":{\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/definitions/FailureClass\"},\"willRetry\":{\"description\":\"Whether \
   the worker computed that the queue would re-queue this job (same predicate \
   the queue applies, `willRetryAfter`), or, of the sweep, whether the \
   dispatcher re-queued it. Absent means the worker stated nothing. Without it \
   a reader of the log cannot tell a run recovering across several job:failed \
   events from that many dead \
   jobs.\",\"type\":\"boolean\"}},\"required\":[\"jobId\",\"jobType\",\"error\"]},\"JobFilter\":{\"description\":\"Some \
   jobs, named by fields of the job description: a partial description, at the \
   description's own paths. A job matches when every field stated here equals \
   the job's. A `mark` filter always states its \
   motivation.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobFilter\"},{\"$ref\":\"#/definitions/YieldJobFilter\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/definitions/MarkJobFilter\",\"yield\":\"#/definitions/YieldJobFilter\"}}},\"JobId\":{\"description\":\"A \
   job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
   `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a URL and \
   one name in a file system, and it is held to that wherever it enters: a \
   gateway refuses a payload that carries anything else. How one is made is no \
   part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"JobListRequest\":{\"description\":\"Asks \
   for one page of the jobs the queue has, oldest first: the open ones, and \
   each that ended, for as long as the queue keeps \
   it.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Only \
   the jobs asked for of this resource, their `params.resourceId`. Absent: the \
   whole knowledge \
   base's.\"},\"after\":{\"$ref\":\"#/definitions/JobPosition\",\"description\":\"Where \
   the page begins: with the first job after this place, the `next` of the \
   page before. Absent: with the oldest \
   job.\"},\"limit\":{\"description\":\"The most jobs the page \
   has.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200}},\"required\":[\"limit\"],\"additionalProperties\":false},\"JobListResponse\":{\"description\":\"One \
   page of the jobs the queue \
   has.\",\"type\":\"object\",\"properties\":{\"jobs\":{\"description\":\"The \
   page: each job as `job:status-result` gives it, oldest `metadata.created` \
   first, and by id among \
   equals.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Job\"}},\"total\":{\"description\":\"How \
   many jobs the queue had, of the resource the request names where it names \
   one, when the page was \
   read.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   request's.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200},\"next\":{\"$ref\":\"#/definitions/JobPosition\",\"description\":\"Where \
   the next page begins, for its request's `after`: the place of the last job \
   this page gives or passes over. Absent: no job comes after it. A page with \
   a `next` may have fewer jobs than its `limit`, or \
   none.\"}},\"required\":[\"jobs\",\"total\",\"limit\"],\"additionalProperties\":false},\"JobListResult\":{\"description\":\"The \
   reply to \
   `job:list-requested`.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/JobListResponse\"}},\"required\":[\"response\"]},\"JobMetadata\":{\"description\":\"What \
   the dispatcher records about a job beside its parameters. `completedUnits` \
   and `unitCursors` appear once a worker has checkpointed. `retryCount` \
   counts the times the queue has put the job back to pending after a failure \
   it classes as \
   transient.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job's id: `job-` followed by 32 lowercase hex digits. They are a version 4 \
   UUID's, without dashes, where somebody asked for the job. Where a `rule` \
   did, they are derived from what is asked for \
   (definitions/tables/steward/id_cases.ml).\"},\"type\":{\"$ref\":\"#/definitions/JobType\"},\"userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"rule\":{\"$ref\":\"#/definitions/JobRule\",\"description\":\"The \
   rule that asked for the job. Absent where somebody asked for \
   it.\"},\"created\":{\"description\":\"When the job was created, as an ISO \
   8601 timestamp.\",\"type\":\"string\"},\"revision\":{\"description\":\"How \
   many times the job has been written: 1 when it is created, and one more at \
   every write after. Of two copies of a job, the one with the higher revision \
   is the later, whichever arrived \
   last.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"retryCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxRetries\":{\"description\":\"How \
   many transient failures the queue retries, which \
   definitions/tables/jobs/budgets.ml states for each kind of job: 0 for one \
   that yields a resource, whose re-run makes another; 1 for every \
   other.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedUnits\":{\"description\":\"The \
   units a worker has finished, merged across checkpoints and failures as a \
   set.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted \
   there. A finished unit keeps its cursor: where it ended, and its final \
   counts.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/UnitCursor\"}}},\"required\":[\"id\",\"type\",\"userId\",\"created\",\"revision\",\"retryCount\",\"maxRetries\"],\"additionalProperties\":false},\"JobParams\":{\"description\":\"A \
   job's parameters as the Dispatcher holds them: the `params` of its \
   `job:create`, and what the Dispatcher adds. It adds `resourceId`, the \
   resource the job is about: the one the `job:create` names, or, for a job \
   that yields a resource, the one its context focuses on. For a `yield` job \
   whose context focuses on an annotation it adds `annotationId`, that \
   annotation's id. For a tagging job it adds `schema`, the tag schema its \
   `schemaId` names, so that whoever holds the job needs no registry. Nothing \
   the caller sent is changed or \
   removed.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   annotation a `yield` job's context focuses on: the reference the resource \
   is generated for. Absent when the context focuses on a resource, and from \
   every job that has no \
   context.\"},\"schema\":{\"$ref\":\"#/definitions/TagSchema\",\"description\":\"The \
   tag schema a tagging job's `schemaId` names, as the knowledge base \
   registered it when the job was created. On a tagging job, and on no \
   other.\"}},\"required\":[\"resourceId\"],\"additionalProperties\":true},\"JobPending\":{\"description\":\"A \
   job waiting for a worker to claim \
   it.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"pending\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"}},\"required\":[\"status\",\"metadata\",\"params\"],\"additionalProperties\":false},\"JobPosition\":{\"description\":\"A \
   place in the order jobs are listed in, just after one job: oldest \
   `metadata.created` first, and by id among equals. It stays where it is \
   whatever becomes of that \
   job.\",\"type\":\"object\",\"properties\":{\"created\":{\"description\":\"The \
   job's \
   `metadata.created`.\",\"type\":\"string\"},\"id\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job's \
   `metadata.id`.\"}},\"required\":[\"created\",\"id\"],\"additionalProperties\":false},\"JobProgress\":{\"description\":\"Progress \
   report from a running job. The required field is `percentage`; `message` \
   carries the coded phase and the rest are optional job-shape fields. This is \
   the single progress shape for every job type \226\128\148 annotation \
   workers and generation alike. Terminality is signalled on `job:complete` / \
   `job:fail`, not here. A flow that iterates a user-chosen list (entity types \
   for references, categories for tags) reports its position as one \
   `current`/`processed`/`total` triple, the same shape for both, so a client \
   never needs to know which flow it is \
   drawing.\",\"type\":\"object\",\"properties\":{\"percentage\":{\"description\":\"Completion \
   percentage \
   (0-100)\",\"type\":\"number\"},\"message\":{\"$ref\":\"#/definitions/JobProgressMessage\",\"description\":\"What \
   the job is doing right now, as a code plus typed params; the client renders \
   the sentence. Optional: pure percentage heartbeats carry none, and \
   consumers render nothing message-shaped when it is \
   absent.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Echoed inside JobProgress (in \
   addition to the outer command envelope) so consumers that only see the \
   inner progress object (e.g. what `yield.delegate` returns) can still route \
   visual feedback to a specific \
   annotation.\"},\"current\":{\"description\":\"What the run is working on \
   right now. `kind` is a CODE the client renders a localized name for; \
   `value` is KB data (an entity type, a tag category) shown verbatim \
   \226\128\148 the same split as `requestParams`. Absent on flows that \
   iterate nothing, such as \
   generation.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"What \
   sort of thing `value` is. Adding a variant means adding client copy for it \
   in every \
   locale.\",\"type\":\"string\",\"enum\":[\"entity-type\",\"category\"]},\"value\":{\"description\":\"The \
   item itself, shown verbatim and never \
   translated.\",\"type\":\"string\"}},\"required\":[\"kind\",\"value\"]},\"processed\":{\"description\":\"Items \
   completed so far, zero-based \226\128\148 the item in `current` is the one \
   after these. Paired with \
   `total`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"total\":{\"description\":\"Items \
   this run will process in \
   all.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesFound\":{\"description\":\"Entities \
   found so far (a linking \
   job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesExpected\":{\"description\":\"Cumulative \
   mentions the count-verifier priced across the pieces accepted so far \
   \226\128\148 the denominator for a real progress bar (found of ~expected). \
   Approximate by nature (the count saturates on very large pieces) and \
   monotonically growing within a run. ABSENT when the provider does not \
   verify detection yield, or before any piece has been priced: no claim, \
   never \
   zero.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesEmitted\":{\"description\":\"Annotations \
   emitted so far (a linking \
   job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedItems\":{\"description\":\"Per-item \
   results for the items already finished, for the UI's completed log. Generic \
   across flows for the same reason `current` \
   is.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"value\":{\"description\":\"The \
   item, shown \
   verbatim.\",\"type\":\"string\"},\"foundCount\":{\"description\":\"Annotations \
   found for \
   it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"persistedCount\":{\"description\":\"Annotations \
   actually persisted for it \226\128\148 post-dedupe and \
   post-durability-acknowledgement, so it counts what the event log holds, not \
   what was proposed. Beside foundCount this is the per-unit yield the sizing \
   work is judged by. Present on flows whose units persist as they complete (a \
   linking job); the tagging flow reports the same fact as byCategory on its \
   result, because its annotations are built after the per-category \
   loop.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"underReported\":{\"description\":\"Present \
   only when pieces of this unit were accepted at the subdivision floor while \
   a count call said more was present. The unit completed, but incompletely \
   \226\128\148 this carries the EVIDENCE (found vs counted, over how many \
   pieces), never a judgment against any expected yield. Absent means \
   complete: genuinely absent, not \
   defaulted.\",\"type\":\"object\",\"properties\":{\"pieces\":{\"description\":\"Floor-accepted \
   pieces in this \
   unit.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"found\":{\"description\":\"Annotations \
   extraction did find on those pieces \226\128\148 every span \
   write-time-verified.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"counted\":{\"description\":\"Mentions \
   the count calls reported across those pieces (approximate by \
   nature).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"pieces\",\"found\",\"counted\"]}},\"required\":[\"value\",\"foundCount\"]}},\"requestParams\":{\"description\":\"Echoed \
   job parameters for display in the progress UI. `label` is a CODE, not a \
   sentence \226\128\148 the client owns the wording, same rule as the \
   progress message. `value` is the user's own input (an entity-type list, \
   their instructions) and is deliberately NOT translated: it is their words, \
   not \
   ours.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"label\":{\"description\":\"Which \
   parameter this is. The client renders a localized name for \
   it.\",\"type\":\"string\",\"enum\":[\"entity-types\",\"instructions\",\"tone\",\"density\"]},\"value\":{\"description\":\"The \
   user's own input, shown \
   verbatim.\",\"type\":\"string\"}},\"required\":[\"label\",\"value\"]}}},\"required\":[\"percentage\"]},\"JobProgressAnalyzing\":{\"description\":\"Analyzing \
   the \
   content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing\"]}},\"required\":[\"code\"]},\"JobProgressAnalyzingTags\":{\"description\":\"Analyzing \
   the content against the tag \
   schema.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing-tags\"]}},\"required\":[\"code\"]},\"JobProgressCompleteCreated\":{\"description\":\"Terminal \
   success \
   summary.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-created\"]},\"count\":{\"description\":\"How \
   many annotations were \
   created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"motivation\":{\"$ref\":\"#/definitions/Motivation\",\"description\":\"The \
   motivation of the job, and so of what it created. A client words it in its \
   own \
   language.\"}},\"required\":[\"code\",\"count\",\"motivation\"]},\"JobProgressCompleteGenerated\":{\"description\":\"Generation's \
   terminal success. Deliberately generic \226\128\148 the client already \
   holds the title it typed, and the outcome (name + resource link) travels on \
   job:complete, not on progress. `truncated` qualifies the completion: the \
   same bit `YieldJobDone.truncated` carries, so the two surfaces cannot \
   drift.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-generated\"]},\"truncated\":{\"description\":\"True \
   when the work stopped at its length limit: the resource is cut off, not \
   complete.\",\"type\":\"boolean\"}},\"required\":[\"code\",\"truncated\"]},\"JobProgressCreatingAnnotations\":{\"description\":\"Writing \
   detected annotations back to the \
   resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-annotations\"]},\"count\":{\"description\":\"How \
   many annotations are being \
   created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressCreatingResource\":{\"description\":\"Writing \
   the generated \
   resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-resource\"]}},\"required\":[\"code\"]},\"JobProgressCreatingTagAnnotations\":{\"description\":\"Writing \
   detected tag annotations back to the \
   resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-tag-annotations\"]},\"count\":{\"description\":\"How \
   many annotations are being \
   created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressDetectingEntities\":{\"description\":\"Entity \
   detection, one entity type at a \
   time.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"detecting-entities\"]},\"entityType\":{\"description\":\"Entity \
   type currently being \
   detected\",\"type\":\"string\"}},\"required\":[\"code\",\"entityType\"]},\"JobProgressGeneratingResource\":{\"description\":\"The \
   resource is being \
   generated.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"generating-resource\"]}},\"required\":[\"code\"]},\"JobProgressLoading\":{\"description\":\"Loading \
   the resource \
   content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"loading\"]}},\"required\":[\"code\"]},\"JobProgressMessage\":{\"description\":\"What \
   a running job is doing right now, as a code plus typed params \226\128\148 \
   never a prose sentence. The producer reports what happened; each client \
   renders it in the user's language (react-ui from its translations, the Go \
   launcher from its English map). One named schema per code, discriminated on \
   `code`, so generated clients get typed variants and copy-map completeness \
   is statically checkable. The vocabulary is every report Xynolog's worker \
   makes (contract/WORKER-SERVICE.md, D16 to D19, Y8 and W11); extending it \
   means adding a named variant here and copy in every client, gated by the \
   locale-completeness \
   check.\",\"oneOf\":[{\"$ref\":\"#/definitions/JobProgressLoading\"},{\"$ref\":\"#/definitions/JobProgressAnalyzing\"},{\"$ref\":\"#/definitions/JobProgressAnalyzingTags\"},{\"$ref\":\"#/definitions/JobProgressGeneratingResource\"},{\"$ref\":\"#/definitions/JobProgressCreatingResource\"},{\"$ref\":\"#/definitions/JobProgressCompleteGenerated\"},{\"$ref\":\"#/definitions/JobProgressDetectingEntities\"},{\"$ref\":\"#/definitions/JobProgressCreatingAnnotations\"},{\"$ref\":\"#/definitions/JobProgressCreatingTagAnnotations\"},{\"$ref\":\"#/definitions/JobProgressCompleteCreated\"}],\"discriminator\":{\"propertyName\":\"code\",\"mapping\":{\"loading\":\"#/definitions/JobProgressLoading\",\"analyzing\":\"#/definitions/JobProgressAnalyzing\",\"analyzing-tags\":\"#/definitions/JobProgressAnalyzingTags\",\"generating-resource\":\"#/definitions/JobProgressGeneratingResource\",\"creating-resource\":\"#/definitions/JobProgressCreatingResource\",\"complete-generated\":\"#/definitions/JobProgressCompleteGenerated\",\"detecting-entities\":\"#/definitions/JobProgressDetectingEntities\",\"creating-annotations\":\"#/definitions/JobProgressCreatingAnnotations\",\"creating-tag-annotations\":\"#/definitions/JobProgressCreatingTagAnnotations\",\"complete-created\":\"#/definitions/JobProgressCompleteCreated\"}}},\"JobQueuedEvent\":{\"description\":\"What \
   wakes workers for a pending job: sent when the job is created and again at \
   each tick while it waits. It carries the job description less the job's \
   input, so that a party deciding whether to claim reads here what its claim \
   would be matched against. It is no offer of this job: a claim is answered \
   with the next pending job it \
   matches.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobQueuedEvent\"},{\"$ref\":\"#/definitions/YieldJobQueuedEvent\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/definitions/MarkJobQueuedEvent\",\"yield\":\"#/definitions/YieldJobQueuedEvent\"}}},\"JobRecord\":{\"description\":\"One \
   job as the queue stores it: the job, and when it last showed life. The \
   dead-worker sweep reads `lastProgressAt`: a running job whose worker has \
   reported nothing for the configured interval is presumed dead. Where the \
   queue keeps these records is the job storage layout, \
   definitions/tables/jobs/storage.ml.\",\"type\":\"object\",\"properties\":{\"job\":{\"$ref\":\"#/definitions/Job\"},\"lastProgressAt\":{\"description\":\"When \
   the job was created, claimed, checkpointed or last reported progress, as an \
   ISO 8601 \
   timestamp.\",\"type\":\"string\"}},\"required\":[\"job\",\"lastProgressAt\"],\"additionalProperties\":false},\"JobReportProgressCommand\":{\"description\":\"Command \
   to report progress on a \
   job\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI attach progress \
   visuals to a specific annotation (e.g. a reference whose generation is \
   running).\"},\"percentage\":{\"type\":\"number\"},\"progress\":{\"$ref\":\"#/definitions/JobProgress\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\",\"percentage\"]},\"JobResult\":{\"description\":\"What \
   a job reports when it concludes without failing: a `mark` job's counts, the \
   resource a `yield` job made or what became of the anchored text it was to \
   add, or a decline from any. A result has no discriminant of its own: the \
   job description beside it says which job it answers, and the four share no \
   member, so each is told from the others by what it alone \
   carries.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobDone\"},{\"$ref\":\"#/definitions/YieldJobDone\"},{\"$ref\":\"#/definitions/AnchoredTextJobDone\"},{\"$ref\":\"#/definitions/JobDeclined\"}]},\"JobRule\":{\"description\":\"A \
   rule by which the Steward asks for jobs, by its name in \
   definitions/tables/steward/rules.ml. `resource-text`: every resource that \
   is not archived has its \
   text.\",\"type\":\"string\",\"enum\":[\"resource-text\"]},\"JobRunning\":{\"description\":\"A \
   job a worker has claimed and not yet \
   concluded.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"running\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"},\"startedAt\":{\"description\":\"When \
   the claim that holds it was made, as an ISO 8601 \
   timestamp.\",\"type\":\"string\"},\"progress\":{\"$ref\":\"#/definitions/JobStoredProgress\"},\"cancelRequestedBy\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of the principal whose `job:cancel-requested` the dispatcher accepted \
   for this job, the first such: its worker is asked to stop. Absent while no \
   cancellation has been asked \
   for.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"startedAt\",\"progress\"],\"additionalProperties\":false},\"JobStartCommand\":{\"description\":\"Command \
   to start a \
   job\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"yields\":{\"$ref\":\"#/definitions/JobYield\",\"description\":\"What \
   the job yields. On a `yield` job, and on no \
   other.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Set for annotation-scoped jobs \
   like generation (from a specific reference). Unset for resource-scoped jobs \
   like bulk reference/tag/highlight \
   detection.\"},\"attempt\":{\"description\":\"Which attempt produced this \
   event, 1-based (a first run is 1). ALWAYS present: the queue re-runs a \
   failed job silently, so an operator reading progress or a terminal record \
   has no other way to tell a re-run from a first run \226\128\148 and \
   provider spend, already counted in xynolog_inference_tokens_total, cannot \
   be attributed to a repeated document without it. Stated rather than \
   inferred from absence, because 'attempt 1' is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"],\"oneOf\":[{\"properties\":{\"jobType\":{\"enum\":[\"mark\"]}},\"not\":{\"required\":[\"yields\"]}},{\"properties\":{\"jobType\":{\"enum\":[\"yield\"]}},\"required\":[\"yields\"]}]},\"JobStartedPayload\":{\"description\":\"Payload \
   for job:started domain \
   event\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"yields\":{\"$ref\":\"#/definitions/JobYield\",\"description\":\"What \
   the job yields. On a `yield` job, and on no \
   other.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when \
   applicable\"},\"totalSteps\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"jobId\",\"jobType\"],\"oneOf\":[{\"properties\":{\"jobType\":{\"enum\":[\"mark\"]}},\"not\":{\"required\":[\"yields\"]}},{\"properties\":{\"jobType\":{\"enum\":[\"yield\"]}},\"required\":[\"yields\"]}]},\"JobStatusRequest\":{\"description\":\"Request \
   to check the status of a \
   job\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"}},\"required\":[\"jobId\"]},\"JobStatusResult\":{\"description\":\"The \
   reply to `job:status-requested`: the job as the queue holds it, but that a \
   `yield` job's params are given without their \
   `context`.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/Job\"}},\"required\":[\"response\"]},\"JobStoredProgress\":{\"description\":\"A \
   running job's progress as the dispatcher stores it: the last JobProgress \
   its worker reported with `job:report-progress`, or an empty object before \
   the first \
   report.\",\"anyOf\":[{\"$ref\":\"#/definitions/JobProgress\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobStoredResult\":{\"description\":\"A \
   completed job's result as the dispatcher stores it: the result its worker \
   reported with `job:complete`, or an empty object when it reported \
   none.\",\"anyOf\":[{\"$ref\":\"#/definitions/JobResult\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobType\":{\"description\":\"What \
   a job does, as the verb that asks for it: `mark` annotates a resource, \
   `yield` makes one, or makes the anchored text of one. A job description is \
   its `jobType` and the parameters that verb takes; a `mark` job's parameters \
   state its motivation, and a `yield` job's what it \
   yields.\",\"type\":\"string\",\"enum\":[\"mark\",\"yield\"]},\"JobYield\":{\"description\":\"What \
   a `yield` job yields. `resource`: a new resource, made from a gathered \
   context. `anchored-text`: the text of a resource that is there, with the \
   place of each word, which is added to \
   it.\",\"type\":\"string\",\"enum\":[\"resource\",\"anchored-text\"]},\"KbDescription\":{\"description\":\"What \
   a knowledge base says about itself, answered by the Archivist from the \
   committed .xynolog/config.yaml and the working tree it holds. The only \
   source clients use for a knowledge base's name and \
   domain.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   committed project.name, or the knowledge base directory's name when it \
   commits no \
   .xynolog/config.yaml.\",\"type\":\"string\"},\"domain\":{\"description\":\"The \
   committed site.domain: the knowledge base's permanent identity. Its did is \
   'did:web:' + this domain (kbDid in @xynolog/core). It names WHICH knowledge \
   base this is, not which running copy: a local clone and a codespace of one \
   repo report the same domain, so use it to verify what you connected to, \
   never to select among copies. A knowledge base that commits no \
   .xynolog/config.yaml declares none, and is refused with \
   browse:kb-failed.\",\"type\":\"string\"},\"gitBranch\":{\"description\":\"The \
   working tree's current git branch. Absent when the knowledge base does not \
   sync git (`git.sync` in its committed .xynolog/config.yaml), and when its \
   tree is not a git \
   checkout.\",\"type\":\"string\"}},\"required\":[\"name\",\"domain\"]},\"KbDid\":{\"description\":\"A \
   knowledge base's DID: `did:web:` and its domain, whose parts `:` separates. \
   What a knowledge base reports of itself: the knowledge base a service's \
   health names, and the one a client connected to. It has one spelling. A \
   part is ASCII letters, digits, `.`, `-` and `_`, written as themselves, and \
   any other code point percent-encoded in upper case, but for `~`, which no \
   DID holds; and none is empty, `.` or `..`. So nothing that normalizes a URL \
   changes one, and two are the same knowledge base's only when they are the \
   same code \
   points.\",\"type\":\"string\",\"pattern\":\"^did:web(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+$\"},\"KbEndpoint\":{\"description\":\"How \
   a knowledge base is reached: a gateway over HTTP, or a knowledge base the \
   host process has loaded. Told apart by `kind`. Only what builds a \
   transport, or signs in at an issuer, reads \
   it.\",\"oneOf\":[{\"$ref\":\"#/definitions/HttpEndpoint\"},{\"$ref\":\"#/definitions/LocalEndpoint\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"http\":\"#/definitions/HttpEndpoint\",\"local\":\"#/definitions/LocalEndpoint\"}}},\"KbIdentity\":{\"description\":\"A \
   knowledge base's committed identity (`project.name` and `site.domain` in \
   its .xynolog/config.yaml), as a service's document names the knowledge base \
   it serves. Its telemetry names it by its DID (`xynolog.kb`, \
   definitions/tables/service_telemetry/telemetry.ml).\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"Its \
   name. The gateway publishes it as its resource metadata's \
   `resource_name`.\",\"type\":\"string\",\"minLength\":1},\"domain\":{\"description\":\"Its \
   did:web domain: its permanent identity, the source of the audience its \
   tokens must carry, and the authority its people and agents are named \
   under.\",\"type\":\"string\",\"pattern\":\"^(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)*$\"}},\"required\":[\"name\",\"domain\"],\"additionalProperties\":false},\"KbRead\":{\"description\":\"When \
   a knowledge base last described itself, and what it said beyond its name. A \
   client shows it as current only while a session to the knowledge base is \
   live, and as of `at` \
   otherwise.\",\"type\":\"object\",\"properties\":{\"at\":{\"description\":\"When \
   the description \
   arrived.\",\"type\":\"string\",\"format\":\"date-time\"},\"gitBranch\":{\"description\":\"The \
   branch of the knowledge base's working tree then. Absent when the working \
   tree was not a git \
   checkout.\",\"type\":\"string\"}},\"required\":[\"at\"]},\"KbTarget\":{\"description\":\"Where \
   to connect to a knowledge base: an endpoint, and the labels a client keeps \
   of it. It carries no identity: which knowledge base answers at an address \
   is known only once it has been reached with a token and asked, so a target \
   is what every caller can build before then, and a session's whole input. A \
   client keeps it locally; it is never \
   sent.\",\"type\":\"object\",\"properties\":{\"id\":{\"description\":\"The \
   key the client stores a session's credentials under. Two sessions that \
   share one storage have two ids, or each overwrites the other's tokens. \
   Whoever builds the target chooses it; none is made \
   up.\",\"type\":\"string\"},\"label\":{\"description\":\"What a person reads \
   the knowledge base as. Once the knowledge base has described itself, its \
   own \
   name.\",\"type\":\"string\"},\"endpoint\":{\"$ref\":\"#/definitions/KbEndpoint\"}},\"required\":[\"id\",\"label\",\"endpoint\"]},\"KnowledgeBase\":{\"description\":\"A \
   registered knowledge base: a target, and what registering it took, the \
   identity the knowledge base reported of itself when it was reached (`did`) \
   among it. What a client's list of knowledge bases holds. A did says which \
   knowledge base, not which running copy: a clone and a codespace of one \
   repository are one knowledge base at two addresses and report one did. So \
   an entry is looked up by its endpoint, and its did is what an answer is \
   verified against; nothing selects by did. Its `label` and `lastRead` are \
   written only from an answer that carried its \
   did.\",\"allOf\":[{\"$ref\":\"#/definitions/KbTarget\"},{\"$ref\":\"#/definitions/NewKnowledgeBase\"}]},\"KnowledgeGraph\":{\"description\":\"Knowledge \
   graph gathered for an LLM context \226\128\148 a shared backbone in which \
   resources AND annotations are typed nodes, connected by typed (optionally \
   bidirectional) edges. The flat views the matcher and generation read, \
   KnowledgeGraphViews, are derived from these nodes and \
   edges.\",\"type\":\"object\",\"properties\":{\"nodes\":{\"type\":\"array\",\"items\":{\"oneOf\":[{\"$ref\":\"#/definitions/GraphResourceNode\"},{\"$ref\":\"#/definitions/GraphAnnotationNode\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"resource\":\"#/definitions/GraphResourceNode\",\"annotation\":\"#/definitions/GraphAnnotationNode\"}}},\"maxItems\":500},\"edges\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"source\":{\"type\":\"string\"},\"target\":{\"type\":\"string\"},\"type\":{\"description\":\"Edge \
   kind: `annotation-of` (an annotation \226\134\146 the resource it lives \
   on), `cites` (a citing linking annotation \226\134\146 the focal resource), \
   or `link` (a resource \226\134\146 a resource it links \
   to)\",\"type\":\"string\"},\"bidirectional\":{\"description\":\"Whether the \
   connection goes both ways. Absent on a `link` edge found through what cites \
   a resource, which says nothing of the way \
   back\",\"type\":\"boolean\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"source\",\"target\",\"type\"]},\"maxItems\":1000},\"truncated\":{\"description\":\"Whether \
   one of the graph's bounds kept something within the depth asked for out of \
   it: the most nodes it holds, 500; the most edges, 1000; or, beyond the \
   first link out, the most resource nodes, 200. Present, and true, only \
   then\",\"type\":\"boolean\"}},\"required\":[\"nodes\",\"edges\"]},\"KnowledgeGraphViews\":{\"description\":\"The \
   flat views of a knowledge graph's main resource: what it is connected to, \
   which resources cite it, and the entity types of the other annotations on \
   it. No message carries them: each reader derives them from the graph, as \
   definitions/tables/librarian/derive_views_cases.ml \
   states.\",\"type\":\"object\",\"properties\":{\"connections\":{\"description\":\"One \
   for each edge from the main resource that is no citation, in the order of \
   the \
   edges.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/GraphConnection\"}},\"citedBy\":{\"description\":\"One \
   for each resource that cites the main resource, in the order of its first \
   citation.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/GraphCiter\"}},\"citedByCount\":{\"description\":\"How \
   many resources cite the main \
   resource.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"siblingEntityTypes\":{\"description\":\"The \
   entity types of the annotations on the main resource but the focal one, \
   each once, in the order they are first \
   stated.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"connections\",\"citedBy\",\"citedByCount\",\"siblingEntityTypes\"],\"additionalProperties\":false},\"LibrarianConfig\":{\"description\":\"Everything \
   a Librarian reads at boot: nothing in it is defaulted by the Librarian. \
   Whoever starts a Librarian writes it, from the knowledge base's stack \
   documents, and the Librarian reads it from the path its `--config` flag \
   names. This schema is the contract, and a Librarian needs no launcher. \
   Started without `--config`, or with a path that names no file, the \
   Librarian refuses to start and says which. No secret is a value here: the \
   graph database's password, an embedding provider's key and a model \
   provider's key are each named by the environment variable that holds it, \
   and the Librarian's own service account is `XYNOLOG_OIDC_CLIENT_ID` and \
   `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not \
   this schema's is refused at boot, by its first fault \
   (definitions/tables/service_environment/boot_refusals.ml's \
   `invalid`).\",\"type\":\"object\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"gatewayUrl\":{\"description\":\"The \
   URL the Librarian reaches the gateway at: its route to the \
   bus.\",\"type\":\"string\",\"minLength\":1},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the Librarian's service account signs in \
   at.\"},\"archivist\":{\"$ref\":\"#/definitions/ServiceAddress\",\"description\":\"Where \
   the Archivist listens. The Librarian reads a resource's bytes from it, as \
   its service \
   account.\"},\"graph\":{\"$ref\":\"#/definitions/GraphConfig\"},\"vectors\":{\"$ref\":\"#/definitions/VectorsConfig\"},\"embedding\":{\"$ref\":\"#/definitions/EmbeddingConfig\"},\"matcher\":{\"$ref\":\"#/definitions/LibrarianEngineConfig\"},\"gatherer\":{\"$ref\":\"#/definitions/LibrarianEngineConfig\"},\"modelCatalogue\":{\"description\":\"The \
   path of a model catalogue file: what each model of a provider can take, for \
   the providers whose own APIs do not say (`google`, `openai`, `together`). A \
   Librarian whose matcher or gatherer is of one of those providers refuses to \
   start where the file cannot be read, and where it states nothing of that \
   model. A Librarian with no such model does not read \
   it.\",\"type\":\"string\",\"minLength\":1},\"gather\":{\"description\":\"The \
   bound on a \
   gather.\",\"type\":\"object\",\"properties\":{\"settleTimeoutMs\":{\"description\":\"How \
   long one request waits for the Smelter, in milliseconds: for the text of a \
   resource whose text is derived, and, in a gather around a resource, for its \
   decision on the resource, before the request is answered without the text \
   or the similar \
   passages.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"settleTimeoutMs\"],\"additionalProperties\":false},\"search\":{\"description\":\"The \
   bound on a search by \
   meaning.\",\"type\":\"object\",\"properties\":{\"semanticFloor\":{\"description\":\"The \
   least similarity a hit by meaning must \
   have.\",\"type\":\"number\",\"minimum\":0,\"maximum\":1}},\"required\":[\"semanticFloor\"],\"additionalProperties\":false},\"port\":{\"description\":\"The \
   port the Librarian answers `/health` \
   on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"kb\",\"gatewayUrl\",\"identity\",\"archivist\",\"graph\",\"vectors\",\"embedding\",\"matcher\",\"gatherer\",\"modelCatalogue\",\"gather\",\"search\",\"port\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"LibrarianEngineConfig\":{\"description\":\"The \
   engine a Librarian actor asks: which it is, and where its provider is \
   reached.\",\"type\":\"object\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"baseUrl\":{\"description\":\"The \
   address the provider's API is reached \
   at.\",\"type\":\"string\",\"minLength\":1},\"apiKeyEnv\":{\"description\":\"The \
   environment variable holding the provider's API key, for a provider that \
   takes one (definitions/tables/inference/provider_keys.ml): required for one \
   that always \
   does.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"engine\",\"baseUrl\"],\"additionalProperties\":false},\"LibrarianHealth\":{\"description\":\"The \
   Librarian's health answer (LIBRARIAN.md \194\167 Health): six members, each \
   from what the Librarian holds, for it asks nothing of the gateway, its \
   stores or its models to answer. `status` is `ok` whenever it answers, and \
   says what else is so in the members beside it. Its port opens last, after \
   it has begun to take requests from the bus, so a Librarian whose health \
   answers has begun to \
   answer.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"kb\":{\"$ref\":\"#/definitions/KbDid\",\"description\":\"The \
   DID of the knowledge base it serves: the one its document names, which that \
   knowledge base said it is before the Librarian reached its \
   stores.\"},\"actors\":{\"description\":\"The two actors it runs, `matcher` \
   and \
   `gatherer`.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"matcher\",\"gatherer\"]},\"minItems\":2,\"uniqueItems\":true},\"stream\":{\"$ref\":\"#/definitions/ConnectionState\",\"description\":\"The \
   state of its own stream of the bus, one of \
   definitions/tables/client/connection_states.ml's. Requests reach it while \
   it is `open`.\"},\"stores\":{\"description\":\"How the last thing it asked \
   of each of its stores \
   ended.\",\"type\":\"object\",\"properties\":{\"graph\":{\"$ref\":\"#/definitions/LibrarianStoreAsked\",\"description\":\"Its \
   graph \
   database.\"},\"vectors\":{\"$ref\":\"#/definitions/LibrarianStoreAsked\",\"description\":\"Its \
   vector index. One that says it has no such collection \
   answered.\"}},\"required\":[\"graph\",\"vectors\"],\"additionalProperties\":false},\"models\":{\"description\":\"How \
   the last thing it asked of each of its models \
   ended.\",\"type\":\"object\",\"properties\":{\"embedding\":{\"$ref\":\"#/definitions/LibrarianModelAsked\",\"description\":\"The \
   model that makes the vector of a search's words, by its last \
   embedding.\"},\"matcher\":{\"$ref\":\"#/definitions/LibrarianModelAsked\",\"description\":\"The \
   model that scores the candidates of a reference, by its last \
   generation.\"},\"gatherer\":{\"$ref\":\"#/definitions/LibrarianModelAsked\",\"description\":\"The \
   model that writes what a gather and a summary carry, by its last \
   generation.\"}},\"required\":[\"embedding\",\"matcher\",\"gatherer\"],\"additionalProperties\":false}},\"required\":[\"status\",\"kb\",\"actors\",\"stream\",\"stores\",\"models\"],\"additionalProperties\":false},\"LibrarianModelAsked\":{\"description\":\"How \
   the last thing a Librarian asked of one of its models ended (LIBRARIAN.md \
   \194\167 Health): `unasked` of one it has asked nothing since it \
   started.\",\"type\":\"string\",\"enum\":[\"unasked\",\"answered\",\"failed\"]},\"LibrarianStoreAsked\":{\"description\":\"How \
   the last thing a Librarian asked of one of its stores ended (LIBRARIAN.md \
   \194\167 Health). Reaching a store at its start is such a thing, so none is \
   ever \
   unasked.\",\"type\":\"string\",\"enum\":[\"answered\",\"failed\"]},\"LimitRefusal\":{\"description\":\"An \
   ErrorResponse that names, in `code`, the limit the request \
   met.\",\"allOf\":[{\"$ref\":\"#/definitions/ErrorResponse\"},{\"type\":\"object\",\"properties\":{\"code\":{\"description\":\"`streams`: \
   the principal already holds as many streams as its coefficient of \
   `x-xynolog-limits.streamsPerPrincipal` allows. `emit-rate`: the principal's \
   emits have used its bucket, whose rate and burst are its coefficient of \
   `x-xynolog-limits.emitsPerPrincipal`, per gateway process. \
   `unanswered-requests`: the client already awaits as many replies as \
   `BusSubscribeRequest.pendingReplies` may name. `capacity`: the gateway \
   holds as many queued bytes as it can. `refusal-rate`: the request's \
   credential was refused, and the requests its holder has had refused have \
   used their allowance; it answers only a request whose token has already \
   failed verification, so it says what a 401 says, and a client that can \
   renew its token renews it and sends the request again rather than waiting \
   (contract/TRANSPORT-CONTRACT.md \194\167 A refused \
   credential).\",\"type\":\"string\",\"enum\":[\"streams\",\"emit-rate\",\"unanswered-requests\",\"capacity\",\"refusal-rate\"]}},\"required\":[\"code\"]}]},\"LinkingJobParams\":{\"description\":\"What \
   a linking job takes: mentions of the named entity types are marked as \
   references, each unresolved until it is bound to a \
   resource.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"linking\"]},\"entityTypes\":{\"description\":\"The \
   entity types to find mentions of. Each is one the knowledge base \
   registers.\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},\"includeDescriptiveReferences\":{\"description\":\"Whether \
   a description that stands for an entity (\\\"the wily hero\\\") counts as a \
   mention of it, beside its \
   name.\",\"type\":\"boolean\"},\"language\":{\"description\":\"The language \
   the annotations' own text is written in. BCP \
   47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\",\"entityTypes\"],\"additionalProperties\":false},\"ListConversationsResponse\":{\"description\":\"One \
   page of the knowledge base's \
   conversations.\",\"type\":\"object\",\"properties\":{\"conversations\":{\"description\":\"The \
   conversation with the latest turn first, and by id where two were added to \
   at one \
   moment.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ConversationSummary\"}},\"total\":{\"description\":\"How \
   many conversations the request asks for in all, and not only on this \
   page.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
   many were passed over before this page, as the request \
   stated.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   limit the page was made \
   with.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"conversations\",\"total\",\"offset\",\"limit\"]},\"ListResourcesResponse\":{\"type\":\"object\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceDescriptor\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\"]},\"LocalEndpoint\":{\"description\":\"A \
   knowledge base the host process has loaded and reaches through a transport \
   with no \
   wire.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant: \
   the endpoint is in the host \
   process.\",\"type\":\"string\",\"enum\":[\"local\"]},\"kbId\":{\"description\":\"Which \
   loaded knowledge base, named by an id that means something to the host \
   process \
   alone.\",\"type\":\"string\"}},\"required\":[\"kind\",\"kbId\"]},\"LogFormat\":{\"description\":\"How \
   each log line is written to stdout \
   (definitions/tables/service_telemetry/log_lines.ml): `json`, one JSON \
   object per line; or `simple`, a line of words followed by any metadata as \
   JSON.\",\"type\":\"string\",\"enum\":[\"json\",\"simple\"]},\"LogLevel\":{\"description\":\"How \
   much a service logs: the least severe level it writes, from error, the most \
   severe, to \
   debug.\",\"type\":\"string\",\"enum\":[\"error\",\"warn\",\"info\",\"http\",\"debug\"]},\"MadeAs\":{\"description\":\"What \
   a resource was made as, when it was made for a conversation: a `message` of \
   one, or a text a model was given, its `instructions` or its \
   `tool-definitions`. It is the Archivist's word, written when the resource \
   is made, and names no conversation: which one points to the resource is in \
   the conversation's own \
   log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"MarkArchiveCommand\":{\"description\":\"Bus \
   command to archive a \
   resource.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"MarkCommitCommand\":{\"description\":\"Bus \
   command to persist a detection unit's annotations as one acknowledged \
   batch. It is answered only after every annotation is in the event log, so a \
   worker can gate unit completion on durability rather than on emission. The \
   batch is the unit: a partial commit is reported as a failure, and the \
   worker retries the whole unit, which is safe because annotation ids are \
   deterministic: content-addressed, so re-emitting one is a \
   no-op.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's capabilities (the \
   token's `roles`), injected by the /bus/emit gateway. Clients do not set \
   this. An emitter carrying the worker role must cite the job this batch \
   fulfils in `jobId`; the Stower refuses the batch \
   otherwise.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"instrument\":{\"description\":\"What \
   the emitter does this with, each thing by its name, when they say: a model, \
   an application, a pen. The knowledge base records it on each event this \
   command appends, beside the emitter's DID, as their own word. Unlike \
   `_userId`, which the gateway sets, nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this batch fulfils. Required when the emitter carries the worker role; \
   absent for self-initiated work (a person, or an agent acting on its own). \
   The knowledge base derives who requested these annotations from the cited \
   job's own events \226\128\148 the emitter never says who the work was \
   for.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   every annotation in this batch \
   targets.\"},\"annotations\":{\"description\":\"The unit's annotations, \
   already built with deterministic ids. Re-committing an identical batch is a \
   no-op rather than a \
   duplicate.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Annotation\"}}},\"required\":[\"resourceId\",\"annotations\"]},\"MarkCommitOk\":{\"description\":\"Durability \
   acknowledgement for a mark:commit batch: every annotation named by the \
   command is in the event log at the moment this is \
   emitted.\",\"type\":\"object\",\"properties\":{\"response\":{\"description\":\"What \
   the commit \
   persisted.\",\"type\":\"object\",\"properties\":{\"persisted\":{\"description\":\"Annotations \
   the command named that are durable in the event log. Equals the batch size \
   on success, on a first commit and on a retry alike \226\128\148 the commit \
   appends only what the resource does not already hold and, of a job's batch, \
   what nobody has removed from it since the job was first assigned, so a \
   wholly-redundant retry has still succeeded and says so. Not an append \
   tally: a caller must never have to read a 0 as 'all \
   good'.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationIds\":{\"description\":\"Ids \
   the batch covers, whether appended now, already present, or removed since \
   the job was first \
   assigned.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/AnnotationId\"}}},\"required\":[\"persisted\",\"annotationIds\"]}},\"required\":[\"response\"]},\"MarkCreateOk\":{\"description\":\"Success \
   reply after creating an annotation, matched to the originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/MarkCreateOkResponse\"}},\"required\":[\"response\"]},\"MarkCreateOkResponse\":{\"description\":\"The \
   created annotation's \
   identity.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"annotationId\"]},\"MarkCreateRequest\":{\"description\":\"Raw \
   annotation creation intent \226\128\148 bus handler assembles the W3C \
   annotation\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"request\":{\"$ref\":\"#/definitions/CreateAnnotationRequest\"},\"instrument\":{\"description\":\"What \
   the emitter does this with, each thing by its name, when they say: a model, \
   an application, a pen. The knowledge base records it on each event this \
   command appends, beside the emitter's DID, as their own word. Unlike \
   `_userId`, which the gateway sets, nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"resourceId\",\"request\"]},\"MarkDelegateTimeoutEvent\":{\"description\":\"The \
   payload of `mark:delegate-timeout`, a client-local signal: a delegated job \
   went silent past its deadline, with no progress, no completion and no \
   `job:fail`. A real job failure arrives as `job:fail` and never produces \
   this.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the job was delegated \
   for.\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"}},\"required\":[\"resourceId\",\"motivation\"]},\"MarkDeleteCommand\":{\"description\":\"Bus \
   command to delete an \
   annotation.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"annotationId\"]},\"MarkDeleteOk\":{\"description\":\"Success \
   reply after deleting an annotation, matched to the originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"description\":\"The \
   deleted annotation's \
   identity.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"annotationId\"]}},\"required\":[\"response\"]},\"MarkJobCompleteCommand\":{\"description\":\"A \
   `mark` job's worker says the job is complete, with what a `mark` job \
   reports.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"result\":{\"$ref\":\"#/definitions/MarkJobResult\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"MarkJobCreateCommand\":{\"description\":\"Create \
   a `mark` job: annotate one resource for one \
   motivation.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's roles, injected by the \
   gateway when it has any. Clients do not set \
   this.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource to \
   annotate.\"},\"params\":{\"$ref\":\"#/definitions/MarkJobParams\"}},\"required\":[\"jobType\",\"resourceId\",\"params\"],\"additionalProperties\":false},\"MarkJobDone\":{\"description\":\"What \
   a `mark` job reports when it has done its work, whatever its \
   motivation.\",\"type\":\"object\",\"properties\":{\"found\":{\"description\":\"How \
   many annotations were proposed, before any was checked against the \
   text.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"persisted\":{\"description\":\"What \
   the log holds: the annotations committed, after the ones that could not be \
   anchored were dropped and repeats were \
   collapsed.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"How \
   many of the proposed could not be anchored in the text. Absent means \
   none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"byCategory\":{\"description\":\"The \
   annotations persisted per category. A tagging job's; absent from every \
   other.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"underReportedPieces\":{\"description\":\"Total \
   floor-accepted under-reported pieces across the job's units. Absent means \
   none \226\128\148 the per-unit evidence rides the terminal progress frame's \
   completedItems; this keeps the result self-describing without the progress \
   stream.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"uncheckedPieces\":{\"description\":\"Pieces \
   whose yield was to be checked against a count and was not: the count \
   failed, was cut off, or answered no count. What they found was kept \
   unchecked. Absent means none: every piece that was to be checked was. A job \
   whose provider checks no yield has \
   none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"found\",\"persisted\"],\"additionalProperties\":false},\"MarkJobFilter\":{\"description\":\"`mark` \
   jobs of one \
   motivation.\",\"type\":\"object\",\"properties\":{\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"params\":{\"type\":\"object\",\"properties\":{\"motivation\":{\"$ref\":\"#/definitions/Motivation\"}},\"required\":[\"motivation\"],\"additionalProperties\":false}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false},\"MarkJobParams\":{\"description\":\"The \
   parameters of a `mark` job, told apart by `motivation`. Each motivation \
   takes its own parameters and no others: a parameter a job does not take is \
   refused where the job is \
   created.\",\"oneOf\":[{\"$ref\":\"#/definitions/HighlightingJobParams\"},{\"$ref\":\"#/definitions/CommentingJobParams\"},{\"$ref\":\"#/definitions/AssessingJobParams\"},{\"$ref\":\"#/definitions/LinkingJobParams\"},{\"$ref\":\"#/definitions/TaggingJobParams\"}],\"discriminator\":{\"propertyName\":\"motivation\",\"mapping\":{\"highlighting\":\"#/definitions/HighlightingJobParams\",\"commenting\":\"#/definitions/CommentingJobParams\",\"assessing\":\"#/definitions/AssessingJobParams\",\"linking\":\"#/definitions/LinkingJobParams\",\"tagging\":\"#/definitions/TaggingJobParams\"}}},\"MarkJobQueuedEvent\":{\"description\":\"What \
   wakes workers for a pending `mark` job: its parameters as it was \
   created.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"params\":{\"$ref\":\"#/definitions/MarkJobParams\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"userId\",\"params\"]},\"MarkJobResult\":{\"description\":\"What \
   a `mark` job reports when it concludes without failing: its counts, or a \
   decline. Neither names its kind: a decline is the one with \
   `declined`.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobDone\"},{\"$ref\":\"#/definitions/JobDeclined\"}]},\"MarkNameConversationCommand\":{\"description\":\"Bus \
   command to name a conversation, in place of any name it \
   has.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"name\":{\"description\":\"What \
   the conversation is \
   called.\",\"type\":\"string\",\"minLength\":1},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"name\"]},\"MarkRequestedEvent\":{\"description\":\"Emitted \
   when the user requests a new mark (annotation) on a \
   resource\",\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   '@id' of the resource the mark belongs to (W3C target.source). Routes the \
   event to the right viewer/state unit when a host mounts many viewers on one \
   session.\"},\"selector\":{\"$ref\":\"#/definitions/AnnotationSelector\",\"description\":\"One \
   or more W3C \
   selectors\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"}},\"required\":[\"source\",\"selector\",\"motivation\"]},\"MarkSubmitEvent\":{\"description\":\"Emitted \
   when a mark is submitted with its annotation \
   body\",\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   '@id' of the resource the mark belongs to (W3C target.source). Routes the \
   submit to the state unit bound to that resource \226\128\148 without it, N \
   mounted units each create the annotation (N copies on N \
   resources).\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"},\"selector\":{\"$ref\":\"#/definitions/AnnotationSelector\",\"description\":\"One \
   or more W3C \
   selectors\"},\"body\":{\"$ref\":\"#/definitions/AnnotationBodies\",\"description\":\"Optional \
   body. Omit for annotations whose motivation alone is meaningful (e.g. \
   highlighting) or whose user-supplied content is empty (e.g. an assessing \
   annotation saved without comment text). Shape matches \
   Annotation.body.\"}},\"required\":[\"source\",\"motivation\",\"selector\"]},\"MarkUnarchiveCommand\":{\"description\":\"Bus \
   command to unarchive a previously archived \
   resource.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"MarkUpdateBodyCommand\":{\"description\":\"Bus \
   command to update an annotation's body with patch \
   operations.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/BodyOperation\"}}},\"required\":[\"annotationId\",\"resourceId\",\"operations\"]},\"MarkUpdateEntityTypesCommand\":{\"description\":\"Bus \
   command to replace the entity types on a \
   resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"currentEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"updatedEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"resourceId\",\"currentEntityTypes\",\"updatedEntityTypes\"]},\"MatchResourcesRequest\":{\"description\":\"Request \
   to search the knowledge base's resources by text. The Librarian answers: it \
   matches the text lexically, and when nothing matches, by \
   meaning.\",\"type\":\"object\",\"properties\":{\"search\":{\"description\":\"The \
   text to search \
   for.\",\"type\":\"string\"},\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"offset\":{\"description\":\"How \
   many of the resources the search finds are passed over before the page \
   begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   most resources a page \
   has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":200}},\"required\":[\"search\"]},\"MatchResourcesResponse\":{\"description\":\"One \
   page of the resources a text search found, and which kind of answer it \
   is.\",\"type\":\"object\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceDescriptor\"}},\"total\":{\"description\":\"How \
   many resources the search found in all, and not only on this \
   page.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
   many of the resources the search found were passed over before this page, \
   as the request \
   stated.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
   limit the search was made \
   with.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"matchKind\":{\"description\":\"What \
   kind of answer this is: 'lexical' \226\128\148 the resources matched the \
   query text; 'semantic' \226\128\148 no lexical match existed, and these \
   resources discuss the query per the vector index. Required so every \
   producer labels its answer; a UI can render semantic results as a different \
   kind of page ('no title matches, but these documents discuss \
   it').\",\"type\":\"string\",\"enum\":[\"lexical\",\"semantic\"]}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\",\"matchKind\"]},\"MatchResourcesResult\":{\"description\":\"Result \
   of searching resources by \
   text\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/MatchResourcesResponse\"}},\"required\":[\"response\"]},\"MatchSearchFailed\":{\"description\":\"The \
   payload of `match:search-failed`: a CommandError that names the reference \
   whose candidates could not be searched \
   for.\",\"allOf\":[{\"$ref\":\"#/definitions/CommandError\"},{\"type\":\"object\",\"properties\":{\"referenceId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   reference the search was asked \
   for.\"}},\"required\":[\"referenceId\"]}]},\"MatchSearchRequest\":{\"description\":\"Request \
   payload sent on the match:search-request bus channel to find candidate \
   matches.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   ID the reference annotation belongs to. Used to scope result events on the \
   EventBus so the events-stream delivers them to participants viewing this \
   resource.\"},\"referenceId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   ID of the reference to search candidates \
   for\"},\"context\":{\"$ref\":\"#/definitions/GatheredContext\",\"description\":\"Gathered \
   context for the reference \
   annotation\"},\"limit\":{\"description\":\"Maximum number of candidate \
   results to \
   return\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200},\"useSemanticScoring\":{\"description\":\"Enable \
   semantic similarity scoring in addition to keyword \
   matching\",\"type\":\"boolean\",\"default\":true}},\"required\":[\"resourceId\",\"referenceId\",\"context\"]},\"MatchSearchResult\":{\"description\":\"Search \
   results payload emitted on match:search-results SSE \
   channel.\",\"type\":\"object\",\"properties\":{\"referenceId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"response\":{\"description\":\"The \
   scored candidates, best \
   first.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ScoredResource\"}}},\"required\":[\"referenceId\",\"response\"]},\"MediaTokenRequest\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource whose file the token opens.\"},\"checksum\":{\"description\":\"The \
   one file of it that the token opens: the `checksum` of its Representation. \
   Whether the resource has it is not looked \
   up.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"resourceId\",\"checksum\"]},\"MediaTokenResponse\":{\"type\":\"object\",\"properties\":{\"token\":{\"description\":\"The \
   media token, for the `token` query parameter of `GET /api/resources/{id}`, \
   beside the `checksum` it was asked \
   for.\",\"type\":\"string\"},\"expiresInSeconds\":{\"description\":\"How \
   long the token is good for, from when it was minted: its `exp` less its \
   `iat`.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"token\",\"expiresInSeconds\"]},\"MemoryGraphConfig\":{\"description\":\"A \
   graph held in the memory of the one process that is given it: for a test. \
   It cannot be shared between processes, so a service that writes the graph \
   for another to read, or reads what another wrote, refuses \
   it.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"memory\"]}},\"required\":[\"type\"],\"additionalProperties\":false},\"MemoryVectorsConfig\":{\"description\":\"A \
   vector index held in the memory of the one process that is given it: for a \
   test. It cannot be shared between processes, so a service that writes the \
   index for another to search, or searches what another wrote, refuses \
   it.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"memory\"]}},\"required\":[\"type\"],\"additionalProperties\":false},\"MessageUpload\":{\"description\":\"The \
   multipart upload of a turn with its message. A client sends it to the \
   gateway's `PUT /conversations/{conversationId}/turns/{turnId}`, which \
   forwards it untouched to the Archivist's route of the same path. The \
   Archivist makes the message a resource, chooses where its file goes, and \
   adds the turn. The two ids of the path name the turn, so an upload sent \
   again under them is the same \
   one.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   message's name, as its resource has it. The first turn's is the \
   conversation's title until the conversation is \
   named.\",\"type\":\"string\",\"minLength\":1},\"file\":{\"$ref\":\"#/definitions/Binary\",\"description\":\"The \
   message's bytes, as the part carries \
   them.\"},\"format\":{\"description\":\"Media type of the message (e.g. \
   text/markdown)\",\"type\":\"string\"},\"priorTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"runId\":{\"$ref\":\"#/definitions/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"},\"instrument\":{\"description\":\"What the message was written \
   with, when the uploader says: a JSON-stringified array of Instrument, never \
   empty. The knowledge base records it on the event that makes the resource \
   and on the one that adds the turn, as the uploader's own \
   word.\",\"type\":\"string\"}},\"required\":[\"name\",\"file\",\"format\"]},\"Motivation\":{\"description\":\"Xynolog-supported \
   W3C Web Annotation motivations - \
   https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"Neo4jGraphConfig\":{\"description\":\"A \
   graph kept in a Neo4j \
   database.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"neo4j\"]},\"uri\":{\"$ref\":\"#/definitions/Neo4jUri\"},\"username\":{\"description\":\"The \
   user the service connects \
   as.\",\"type\":\"string\",\"minLength\":1},\"passwordEnv\":{\"description\":\"The \
   environment variable holding that user's password. The password is never a \
   value \
   here.\",\"type\":\"string\",\"minLength\":1},\"database\":{\"description\":\"Which \
   of the server's databases holds the \
   graph.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\",\"uri\",\"username\",\"passwordEnv\",\"database\"],\"additionalProperties\":false},\"Neo4jUri\":{\"description\":\"Where \
   a Neo4j listens, and how it is reached: the scheme picks the connection. \
   `bolt://` is Bolt (`bolt://host:7687`); `bolt+s://` is Bolt encrypted, with \
   the server's certificate verified. There is no `bolt+ssc://`: a server's \
   certificate is verified or the connection is refused, since encryption to a \
   server nobody verified proves nothing about who answers. A private \
   certificate authority is trusted through the system certificates of the \
   container that connects. `http://` or `https://` is the server's Query API \
   (`http://host:7474`). A service that speaks Bolt only refuses an HTTP \
   address when it \
   starts.\",\"type\":\"string\",\"pattern\":\"^(bolt|bolt\\\\+s|http|https)://\\\\S+$\"},\"NewKnowledgeBase\":{\"description\":\"What \
   registering a knowledge base takes: everything a registered one holds but \
   its id, which the client's list makes. It has a did, because registering \
   follows a sign-in: the knowledge base has already said what it \
   is.\",\"type\":\"object\",\"properties\":{\"label\":{\"description\":\"What \
   a person reads the knowledge base as. Once the knowledge base has described \
   itself, its own \
   name.\",\"type\":\"string\"},\"endpoint\":{\"$ref\":\"#/definitions/KbEndpoint\"},\"did\":{\"$ref\":\"#/definitions/KbDid\",\"description\":\"The \
   did the knowledge base reported of \
   itself.\"},\"lastRead\":{\"$ref\":\"#/definitions/KbRead\",\"description\":\"The \
   last time the knowledge base described itself. Absent until it has, in an \
   answer that carried this entry's \
   did.\"}},\"required\":[\"label\",\"endpoint\",\"did\"]},\"OcrConfidence\":{\"description\":\"How \
   well an OCR engine read the \
   pixels.\",\"type\":\"object\",\"properties\":{\"mean\":{\"description\":\"Mean \
   per-word confidence, \
   0-100.\",\"type\":\"number\"},\"lowConfidenceWords\":{\"description\":\"Words \
   the engine was unsure \
   of.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"totalWords\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"mean\",\"lowConfidenceWords\",\"totalWords\"]},\"OllamaEmbeddingConfig\":{\"description\":\"An \
   embedding model served by an \
   Ollama.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"ollama\"]},\"model\":{\"description\":\"The \
   model asked for, by the name the Ollama serves it \
   under.\",\"type\":\"string\",\"minLength\":1},\"baseUrl\":{\"description\":\"The \
   address the Ollama's API is reached at \
   (`http://host:11434`).\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\",\"model\",\"baseUrl\"],\"additionalProperties\":false},\"OneOrMoreAgents\":{\"description\":\"One \
   Agent, or a non-empty list of them: the parties PROV-O and the Web \
   Annotation model let a resource or an annotation name in one place, as one \
   agent or \
   several.\",\"oneOf\":[{\"$ref\":\"#/definitions/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
   string, or a non-empty list of them: a JSON-LD term that may take one value \
   or \
   several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
   URI, or a non-empty list of them: a JSON-LD term that may name one resource \
   or \
   several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
   the address a resource came from was learned, in the word of whoever \
   yielded the resource. 'given': the application the content was in handed \
   the address over with it. 'read': the address was looked for, as in the \
   page a browser had in front, so it may be the wrong one. 'stated': a person \
   typed the address, or corrected it. Never defaulted: an address whose \
   learning is not known is not \
   recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"PageAnchoredText\":{\"description\":\"What \
   the bytes of an anchored text are, as JSON, where its words have places on \
   pages: the text with each word's place, the words packed in lines, or a \
   decline naming why there is no text. \
   definitions/tables/text/unpack_cases.ml states the ExtractionOutcome each \
   unpacks to, and what is refused that no schema can \
   state.\",\"oneOf\":[{\"$ref\":\"#/definitions/PageAnchoredTextExtracted\"},{\"$ref\":\"#/definitions/PageAnchoredTextDeclined\"}]},\"PageAnchoredTextDeclined\":{\"description\":\"A \
   decline: the content was read, and gave no \
   text.\",\"type\":\"object\",\"properties\":{\"declined\":{\"$ref\":\"#/definitions/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"declined\"],\"additionalProperties\":false},\"PageAnchoredTextExtracted\":{\"description\":\"A \
   text, where each of its words is on the pages, and how the text was \
   read.\",\"type\":\"object\",\"properties\":{\"text\":{\"description\":\"Reading-order \
   text of the whole \
   resource.\",\"type\":\"string\"},\"lines\":{\"description\":\"Where each \
   word of `text` is, line by line. The words of a line are packed under what \
   they share, and a line's place in the list says nothing of its place in the \
   text.\",\"type\":\"array\",\"items\":{\"description\":\"Words that share a \
   page, a baseline and a \
   height.\",\"type\":\"object\",\"properties\":{\"p\":{\"description\":\"The \
   page, counted from \
   1.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"y\":{\"description\":\"The \
   words' vertical position in PDF points, from the bottom of the \
   page.\",\"type\":\"number\"},\"h\":{\"description\":\"The words' height in \
   PDF points.\",\"type\":\"number\"},\"words\":{\"description\":\"Each word \
   as `[x, width, start, end]`: its horizontal position and width in PDF \
   points, and the offsets of its text in `text`, which are whole numbers of \
   Unicode code points from the start of \
   `text`.\",\"type\":\"array\",\"items\":{\"type\":\"array\",\"items\":{\"type\":\"number\"},\"minItems\":4,\"maxItems\":4}}},\"required\":[\"p\",\"y\",\"h\",\"words\"],\"additionalProperties\":false}},\"method\":{\"$ref\":\"#/definitions/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/definitions/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/definitions/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"description\":\"1-indexed pages this extraction \
   could not read \226\128\148 present only for partially covered documents \
   (class \
   C).\",\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}},\"required\":[\"text\",\"lines\",\"method\"],\"additionalProperties\":false},\"PdfClass\":{\"description\":\"The \
   class a PDF is sorted into, which decides how its text is read. \
   definitions/tables/worker/extraction_cases.ml states what each class \
   is.\",\"type\":\"string\",\"enum\":[\"A\",\"B\",\"C\",\"D\",\"E\",\"F\",\"G\"]},\"PdfTextItem\":{\"description\":\"One \
   positioned text run. Coordinates are PDF points with the origin at the \
   bottom-left of the page, Y increasing upward; the flip to canvas pixels \
   happens in the \
   browser.\",\"type\":\"object\",\"properties\":{\"start\":{\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   inclusive.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   exclusive.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"page\":{\"description\":\"1-indexed \
   page \
   number.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"x\":{\"type\":\"number\"},\"y\":{\"type\":\"number\"},\"width\":{\"type\":\"number\"},\"height\":{\"type\":\"number\"}},\"required\":[\"start\",\"end\",\"page\",\"x\",\"y\",\"width\",\"height\"]},\"PersistedEventId\":{\"description\":\"`p-<scope>-<sequenceNumber>` \
   \226\128\148 the id of a persisted event delivered on a scoped \
   subscription. Resumable: send it back as that scope's `lastEventId`. Stable \
   across connections, so a client dedups by \
   it.\",\"type\":\"string\",\"pattern\":\"^p-.+-[0-9]+$\"},\"PrincipalDid\":{\"description\":\"A \
   principal's DID, a person's or an agent's: `did:web:`, the domain of the \
   knowledge base that named them, `:users:` or `:agents:`, and their subject, \
   percent-encoded. It is as the gateway writes it \
   (definitions/tables/principals/cases.ml), so it has one spelling, and a \
   link that ends in one has one too. A `UserId` is any DID that did \
   something, and a knowledge base's own is one of those; this is the DID of \
   somebody it has a log \
   of.\",\"type\":\"string\",\"pattern\":\"^did:web(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+:(users|agents):([A-Za-z0-9._!~*'()-]|%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF]))[A-Za-z0-9._!~*'()-]*(%([0189A-F][0-9A-F]|2[02-6BCF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._!~*'()-]*)*$\"},\"PrincipalProfileCommand\":{\"description\":\"Bus \
   command saying what a principal is called. The gateway publishes it when a \
   principal ACTS, carrying the display name it just verified on its token, a \
   person's or an agent's. Nobody else may emit it, so a profile is its \
   issuer's word and never its owner's own. The Stower persists it as \
   principal:profiled, and only when the name differs from the latest one \
   recorded for that DID \226\128\148 so the log holds one line per name a \
   principal has had, not one per act. A name is a fact ABOUT an identity, \
   never part of the record of an act: no artifact carries it, and readers \
   resolve it from the profiles projection. Published for a person and for an \
   agent alike; never for a request that merely \
   reads.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   principal's DID, injected by the /bus/emit gateway from the verified token. \
   Clients do not set this.\"},\"name\":{\"description\":\"The display name: \
   the issuer's `name` claim, as verified on the token that carried an act. A \
   token with no name produces no command: the issuer is where a principal's \
   name is set, and the name last recorded \
   stays.\",\"type\":\"string\"}},\"required\":[\"name\"]},\"PrincipalProfiledPayload\":{\"description\":\"Payload \
   for principal:profiled \226\128\148 what this principal is called, as the \
   issuer's verified `name` claim said, recorded once per change in that \
   principal's own stream. The event's `userId` is the principal's DID; this \
   payload is the fact about it. Provenance never reads it: every artifact \
   joins on the DID alone, and this is projected into profiles.json for \
   readers to resolve against. Two lines for one DID mean the name changed, \
   and the timestamps say when \226\128\148 which is why no artifact ever had \
   to freeze a \
   copy.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   display name as of this event: the issuer's verified `name` \
   claim.\",\"type\":\"string\"}},\"required\":[\"name\"]},\"Profile\":{\"description\":\"What \
   a principal is called, and since when: the profile its latest \
   `principal:profiled` event \
   gives.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
   name its issuer last gave \
   it.\",\"type\":\"string\"},\"since\":{\"description\":\"The timestamp of \
   the event that gave \
   it.\",\"type\":\"string\"}},\"required\":[\"name\",\"since\"],\"additionalProperties\":false},\"ProfilesProjection\":{\"description\":\"What \
   the principals of a knowledge base are called: the file \
   `projections/profiles.json` under the state directory, the sum of the \
   `principal:profiled` events. The Archivist writes it, and reads it to name \
   the principals a reply mentions. Written as JSON indented by two \
   spaces.\",\"type\":\"object\",\"properties\":{\"profiles\":{\"description\":\"Each \
   principal's current profile, keyed by its DID, in the order of the DIDs' \
   bytes, whatever order their streams were read \
   in.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/Profile\"}}},\"required\":[\"profiles\"],\"additionalProperties\":false},\"ProtectedResourceMetadata\":{\"description\":\"OAuth \
   2.0 Protected Resource Metadata (RFC 9728): which authorization server this \
   knowledge base trusts, served at /.well-known/oauth-protected-resource so a \
   client \226\128\148 a desktop app, an MCP client \226\128\148 learns where \
   to send a user to sign in without configuration. A 401 from any protected \
   route points here in its WWW-Authenticate \
   challenge.\",\"type\":\"object\",\"properties\":{\"resource\":{\"description\":\"This \
   knowledge base's resource identifier: its did:web identity resolved to an \
   https URL (did:web:example.github.io:my-kb identifies \
   https://example.github.io/my-kb). This is the exact value a token's aud \
   claim must carry. It is an identifier, not an address \226\128\148 nothing \
   dereferences it, and a knowledge base reached over http in local \
   development still names itself by the https form, which is what makes the \
   value stable across every host, port and proxy it is reached \
   through.\",\"type\":\"string\"},\"authorization_servers\":{\"description\":\"Issuer \
   identifiers whose tokens this resource accepts \226\128\148 the configured \
   identity \
   issuer.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"bearer_methods_supported\":{\"description\":\"How \
   a bearer token reaches this resource: the Authorization header \
   only.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"header\"]}},\"resource_name\":{\"description\":\"The \
   knowledge base's name, for a client's sign-in \
   prompt.\",\"type\":\"string\"}},\"required\":[\"resource\",\"authorization_servers\",\"bearer_methods_supported\"],\"additionalProperties\":false},\"QdrantVectorsConfig\":{\"description\":\"A \
   vector index kept in a Qdrant server, asked over its REST API with a \
   token.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"qdrant\"]},\"host\":{\"description\":\"The \
   server's \
   host.\",\"type\":\"string\",\"minLength\":1},\"port\":{\"description\":\"The \
   port its REST API listens \
   on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"tokenEnv\":{\"description\":\"The \
   environment variable holding the token the service presents to the server \
   on every request, which says what of the index it may read and write. The \
   token is never a value \
   here.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\",\"host\",\"port\",\"tokenEnv\"],\"additionalProperties\":false},\"ReplyEventId\":{\"description\":\"`e-<channel>:<correlationId>` \
   \226\128\148 the id of a frame that carries a correlationId. Deterministic: \
   the same reply has the same id on every connection, so a copy arriving on \
   two connections (a reconnect overlap, or a replay of a retained reply) \
   dedups. Never a resumption \
   watermark.\",\"type\":\"string\",\"pattern\":\"^e-[^:]+:[^:]+:.+$\"},\"Representation\":{\"description\":\"A \
   specific, byte-addressable rendition of a resource \
   (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
   ID for this \
   representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/definitions/OneOrMoreStrings\",\"description\":\"Type(s), \
   e.g., schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
   type (e.g., text/markdown, \
   image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
   URI identifying where this rendition's bytes live. Only file:// is \
   supported (e.g. file://docs/overview.md). The single home of the storage \
   location: maintained across moves (yield:moved relocates it), absent when \
   the rendition has no stored \
   bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
   of the payload in \
   bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
   SHA-256 of the bytes, as 64 lower-case hexadecimal digits with nothing \
   before them. Whatever compares the checksums of two representations \
   compares this \
   text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
   encoding if \
   applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF BCP \
   47 language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
   (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
   (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
   (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/definitions/OneOrMoreUris\",\"description\":\"Profile/shape \
   the bytes conform to (e.g., a JSON profile or SVG \
   profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
   this rendition is for. `display`: what a reader shows and annotations \
   attach to, the resource's content; a resource has one. `source`: what the \
   display was made from, in the form it is edited in (a drawing beside its \
   picture, Markdown beside its PDF). `thumbnail`, `preview`, `optimized`: the \
   display made smaller or quicker to show. `anchored-text`: the content's \
   words and where each is. `other`: none of these. Where a rendition came \
   from is not said \
   here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
   checksum of the content an anchored text was read from, as its upload \
   states. A resource shows the text of its display's present bytes alone. An \
   event that adds one may be of a text read from content the resource had \
   before: where this is not the display's `checksum`, the text is not what \
   the display says. No other rendition has \
   it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   added this rendition to the resource: the verified sender of the upload, a \
   person or software alike. Never accepted from an uploader. The display has \
   none: the resource's `generator` made it. A rendition read from the graph, \
   as a search's may be, does not carry \
   it.\"},\"instrument\":{\"description\":\"What this rendition was made with, \
   each thing by its name, as the upload or command that gave its bytes \
   states: their own word, which nothing checks. New bytes for a resource's \
   display are a new rendition, so the display carries what they were made \
   with, or nothing where nothing was stated. A rendition read from the graph, \
   as a search's may be, does not carry \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"mediaType\"],\"additionalProperties\":true},\"RepresentationAddedPayload\":{\"description\":\"Payload \
   for yield:representation-added domain \
   event\",\"type\":\"object\",\"properties\":{\"representation\":{\"$ref\":\"#/definitions/Representation\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job an anchored text was added for, as its upload cited it. Absent where it \
   cited none, and for any other \
   file.\"}},\"required\":[\"representation\"]},\"RepresentationFields\":{\"description\":\"What \
   an upload states of a file it adds to a resource beside its \
   display.\",\"type\":\"object\",\"properties\":{\"format\":{\"description\":\"Media \
   type of the file (e.g. application/pdf, image/png): one the media-type \
   registry \
   has.\",\"type\":\"string\"},\"rel\":{\"$ref\":\"#/definitions/AddedRepresentationRole\"},\"storageUri\":{\"description\":\"Where \
   the file goes in the working tree (file://...). No part of its path begins \
   with a `.`, unless it is `.` alone. No other file is there, and no resource \
   holds one there, by whatever name of the place, though the file be \
   gone.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF BCP 47 \
   language tag (e.g., en, \
   es-ES).\",\"type\":\"string\"},\"instrument\":{\"description\":\"What this \
   file was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   adds the file, as the uploader's own word, and the representation shows it. \
   The display, and each other file, says its \
   own.\",\"type\":\"string\"}},\"required\":[\"format\",\"rel\",\"storageUri\"]},\"RepresentationNotFound\":{\"description\":\"The \
   Archivist's 404 for a resource's bytes: an ErrorResponse whose `code` says \
   which half of the lookup failed \226\128\148 `resource` when the record \
   holds no such resource, `representation` when it holds the resource but not \
   its bytes, or no representation with the checksum asked for. Each reader \
   answers the two \
   differently.\",\"allOf\":[{\"$ref\":\"#/definitions/ErrorResponse\"},{\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"resource\",\"representation\"]}},\"required\":[\"code\"]}]},\"RepresentationRemovedPayload\":{\"description\":\"Payload \
   for yield:representation-removed domain \
   event\",\"type\":\"object\",\"properties\":{\"checksum\":{\"description\":\"Checksum \
   of the representation to \
   remove\",\"type\":\"string\"}},\"required\":[\"checksum\"]},\"RepresentationUpload\":{\"description\":\"The \
   multipart upload that adds a representation to a resource: the file, and \
   its RepresentationFields. A client sends it to the gateway's `POST \
   /resources/{id}/representations`; the gateway forwards it untouched to the \
   Archivist's, which stores the bytes and records the \
   representation.\",\"allOf\":[{\"$ref\":\"#/definitions/RepresentationFields\"},{\"type\":\"object\",\"properties\":{\"file\":{\"$ref\":\"#/definitions/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"}},\"required\":[\"file\"]}]},\"ResourceAnnotations\":{\"description\":\"The \
   annotations on one resource, as its materialized view holds \
   them.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotations\":{\"description\":\"Each \
   annotation as the `mark:added` event that recorded it carried it, with the \
   body changes recorded since applied. In the order they were first \
   recorded.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Annotation\"}},\"version\":{\"description\":\"How \
   many of the resource's events the view has \
   applied.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"updatedAt\":{\"description\":\"The \
   timestamp of the last event applied; the empty string before \
   any.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"annotations\",\"version\",\"updatedAt\"],\"additionalProperties\":false},\"ResourceArchivedPayload\":{\"description\":\"Payload \
   for mark:archived domain \
   event\",\"type\":\"object\",\"properties\":{\"reason\":{\"type\":\"string\"}}},\"ResourceAtChecksum\":{\"description\":\"A \
   resource, and the content it had when it was pointed to: the checksum of \
   its display, as the Archivist read it from its \
   record.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"contentChecksum\":{\"description\":\"SHA-256 \
   of the \
   content\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"contentChecksum\"],\"additionalProperties\":false},\"ResourceClonedPayload\":{\"description\":\"Payload \
   for yield:cloned domain \
   event\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"contentChecksum\":{\"type\":\"string\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"storageUri\":{\"description\":\"Where \
   the clone's bytes are, on the resource's display Representation \
   \226\128\148 the same single home `yield:created` writes \
   to.\",\"type\":\"string\"},\"parentResourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"language\":{\"type\":\"string\"},\"generator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   made the clone: its verified emitter, a person or software alike. Set by \
   the knowledge base at write time, never sent by the \
   emitter.\"},\"creator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   asked for the clone. A clone fulfils no job, so this is its emitter, as \
   `generator` is. Set by the knowledge base at write time, never sent by the \
   emitter.\"},\"wasAttributedTo\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo, derived at write time: the cloner alone. The value the \
   resource view \
   carries.\"}},\"required\":[\"name\",\"format\",\"contentChecksum\",\"parentResourceId\",\"generator\",\"creator\",\"wasAttributedTo\"]},\"ResourceCreatedPayload\":{\"description\":\"Payload \
   for yield:created domain \
   event\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"contentChecksum\":{\"description\":\"SHA-256 \
   of \
   content\",\"type\":\"string\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"storageUri\":{\"description\":\"The \
   creating instruction's URI, recorded on the event. Append-only, so this \
   value never changes \226\128\148 the LOCATION the projection serves is \
   maintained across moves and lives on the resource's display, relocated by \
   yield:moved. Optional: a resource may have no bytes. Working-tree URI, only \
   file:// is supported (e.g. \
   file://docs/overview.md).\",\"type\":\"string\"},\"language\":{\"type\":\"string\"},\"isDraft\":{\"type\":\"boolean\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this resource was made in fulfilment of, when its create cited one. A \
   write that cites the same job on this resource, by the one who made it, is \
   attributed to that job's requester: the `creator` \
   here.\"},\"generatedFrom\":{\"description\":\"What this resource was \
   generated from: the resource, and the annotation on it when the generation \
   was for one. The resource's descriptor names the resource as \
   `wasDerivedFrom`.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"resourceId\"]},\"generationPrompt\":{\"type\":\"string\"},\"originatedFrom\":{\"$ref\":\"#/definitions/ResourceOrigin\",\"description\":\"The \
   address this resource came from and how it was learned, as the create \
   stated them. The resource's descriptor carries the same. Absent when the \
   create stated \
   none.\"},\"madeAs\":{\"$ref\":\"#/definitions/MadeAs\",\"description\":\"What \
   this resource was made as, when it was made for a conversation. The \
   Archivist's own word, of an upload that only it may make one by: no other \
   command or upload carries it. Absent for any other \
   resource.\"},\"generator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   made this resource: the verified emitter of the create, a person or \
   software alike. Set by the knowledge base at write time, never sent by the \
   emitter.\"},\"creator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   requested this resource \226\128\148 derived by the knowledge base at write \
   time, never sent by the emitter. For a resource created in fulfilment of a \
   job, the requester recorded on that job's job:assigned; otherwise the \
   emitter \
   itself.\"},\"wasAttributedTo\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo, derived at write time from `creator` and the executor: \
   both parties when they differ, one when they are the same. The value the \
   resource view carries; readers do not re-derive \
   it.\"}},\"required\":[\"name\",\"format\",\"contentChecksum\",\"generator\",\"creator\",\"wasAttributedTo\"]},\"ResourceDescriptor\":{\"description\":\"Metadata \
   about a resource (1:1 with its URI). JSON-LD subject is @id. Link to \
   concrete bytes via \
   representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
   context; URI, object, or array of \
   these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   id of the resource being \
   described.\"},\"@type\":{\"$ref\":\"#/definitions/OneOrMoreStrings\",\"description\":\"Type(s) \
   of the resource (IRIs/CURIEs via \
   @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
   identifiers (e.g., DOI, \
   URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/definitions/OneOrMoreStrings\",\"description\":\"Topics \
   (IRIs or \
   strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
   references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
   PROV: the resource, or resources, this one was derived from, each by its \
   id\",\"oneOf\":[{\"$ref\":\"#/definitions/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"W3C \
   PROV \226\128\148 every party responsible for this resource, derived by the \
   knowledge base at creation from verified identities: `[requester, \
   generator]` for a resource a job made, collapsed to the one agent when the \
   requester made it. Never accepted from an \
   emitter.\"},\"generator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   made this resource (W3C Web Annotation model): the verified emitter of the \
   write that created it, a person or software alike. Never accepted from an \
   emitter. What the maker used is `instrument`. A descriptor read from the \
   graph, as a search's may be, does not carry \
   it.\"},\"instrument\":{\"description\":\"What the resource was made with, \
   each thing by its name, as the upload or command that made it states: its \
   maker's own word, which nothing checks. It says how the resource came to \
   be, so new content leaves it as it is; what the new content was made with \
   is on the resource's display. A clone's is its own, and never its source's. \
   A descriptor read from the record carries it when one was stated. One read \
   from the graph, as a search's may be, does not carry \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"conformsTo\":{\"$ref\":\"#/definitions/OneOrMoreUris\",\"description\":\"Profile/shape \
   URI this resource description conforms \
   to.\"},\"availableFormats\":{\"description\":\"Convenience set summarizing \
   media types across \
   representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
   or referenced byte-level renditions of this resource, each with its `rel`. \
   The one whose `rel` is `display` is the resource's \
   content.\",\"oneOf\":[{\"$ref\":\"#/definitions/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
   Whether this resource is \
   archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
   Entity types for this \
   resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
   Whether this resource is a \
   draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/definitions/MadeAs\",\"description\":\"What \
   the resource was made as, when it was made for a conversation, as its \
   `yield:created` records it. Absent for any other: a clone of a message is a \
   document of its own, and a document a turn points to stays \
   one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Application-specific: \
   ID of annotation that triggered \
   generation\"},\"sourceResourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Application-specific: \
   ID of source resource for \
   clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/definitions/ResourceOrigin\",\"description\":\"The \
   address this resource came from and how it was learned, as its \
   `yield:created` records them. It says how the resource came to be, so new \
   content leaves it as it is. A descriptor read from the record carries it \
   when one was stated. One read from the graph, as a search's may be, does \
   not carry it. A clone has none of its own; its source, `sourceResourceId`, \
   may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceErrorEvent\":{\"description\":\"A \
   client-local notice that a command on a resource failed, for a UI to show: \
   the payload of `mark:create-error`, `mark:delete-error` and \
   `bind:body-error`. Emitted by the caller that awaited the command, which \
   knows whose command failed on which resource. The `*-failed` wire replies \
   are correlation plumbing and are not for \
   this.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the command \
   addressed.\"},\"message\":{\"description\":\"Human-readable error \
   message.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"message\"]},\"ResourceId\":{\"description\":\"A \
   resource's id: a name, never the resource's URI or a path. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceMovedPayload\":{\"description\":\"Payload \
   for yield:moved domain \
   event\",\"type\":\"object\",\"properties\":{\"fromUri\":{\"description\":\"Previous \
   file:// URI: the `storageUri` of the representation that \
   moved.\",\"type\":\"string\"},\"toUri\":{\"description\":\"New file:// \
   URI\",\"type\":\"string\"}},\"required\":[\"fromUri\",\"toUri\"]},\"ResourceOrigin\":{\"description\":\"The \
   address a resource came from, and how that address was learned. A whole \
   page and a passage of it have the same one: nothing here says which the \
   resource is. It is the word of whoever yielded the resource: the knowledge \
   base records it and does not check \
   it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
   the content was: any absolute URI, a web page's (`https:`) or a mail \
   message's (`message:`) among them. A reader makes a link of it only when it \
   knows the scheme to be safe to \
   open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/definitions/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false},\"ResourceUnarchivedPayload\":{\"description\":\"Payload \
   for mark:unarchived domain event (empty \
   payload)\",\"type\":\"object\"},\"ResourceUpdatedPayload\":{\"description\":\"Payload \
   for yield:updated domain \
   event\",\"type\":\"object\",\"properties\":{\"contentChecksum\":{\"description\":\"SHA-256 \
   of new \
   content\",\"type\":\"string\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"contentChecksum\"]},\"ResourceUpload\":{\"description\":\"The \
   multipart upload that creates a resource. A client sends it to the \
   gateway's `POST /resources`; the gateway forwards it untouched to the \
   Archivist's `POST /resources`, which stores the bytes and records the \
   resource. One body, two hops. Who made the resource and who asked for it \
   are never sent: the knowledge base derives `generator`, `creator` and \
   `wasAttributedTo` from the verified uploader and the cited \
   job.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"Human-readable \
   resource \
   name\",\"type\":\"string\"},\"file\":{\"$ref\":\"#/definitions/Binary\",\"description\":\"The \
   bytes, as the part carries them: the resource's \
   display.\"},\"representation\":{\"description\":\"Further files of the \
   resource, a part each: its representations beside the display. Each is \
   stored and recorded as `POST /resources/{id}/representations` \
   does.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Binary\"}},\"representationFields\":{\"description\":\"What \
   the `representation` parts are: a JSON-stringified array of \
   RepresentationFields, one for each part, in the parts' order. Absent when \
   there is none.\",\"type\":\"string\"},\"format\":{\"description\":\"Media \
   type of the content (e.g. text/plain, text/markdown, \
   image/png)\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Where \
   the content lives (file://... for local). Required \226\128\148 the client \
   names the location; the server does not derive one. No part of its path \
   begins with a `.`, unless it is `.` alone. No other file is there, and no \
   resource holds one there, by whatever name of the place, though the file be \
   gone.\",\"type\":\"string\"},\"language\":{\"description\":\"ISO 639-1 \
   language \
   code\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"JSON-stringified \
   array of entity type \
   names\",\"type\":\"string\"},\"sourceAnnotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   annotation the content was made for, when it was made for one. Nested into \
   generatedFrom.annotationId on the persisted \
   event.\"},\"sourceResourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the content was made from, which that annotation is on. Nested \
   into generatedFrom.resourceId on the persisted \
   event.\"},\"generationPrompt\":{\"description\":\"What whoever made the \
   content was asked for, in the words they were asked \
   in.\",\"type\":\"string\"},\"originatedFrom\":{\"description\":\"The \
   address the content came from and how it was learned: a JSON-stringified \
   ResourceOrigin. Absent when the uploader knows \
   none.\",\"type\":\"string\"},\"instrument\":{\"description\":\"What the \
   content was made with, when the uploader says: a JSON-stringified array of \
   Instrument, never empty. The knowledge base records it on the event that \
   creates the resource, as the uploader's own word. Each file of \
   `representation` states its own in \
   `representationFields`.\",\"type\":\"string\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this resource fulfils, when a worker is creating it. Forwarded onto \
   yield:create; the knowledge base derives who requested the resource from \
   the cited job's own events, and refuses a worker-role create that cites \
   none. Absent for a person's own \
   upload.\"},\"isDraft\":{\"description\":\"'true' or 'false' \226\128\148 \
   whether the resource is a \
   draft\",\"type\":\"string\"},\"cloneToken\":{\"description\":\"A clone \
   token from `yield:clone-token-requested`. With it, the resource is created \
   as a clone of the token's source, inheriting its entity types; `language`, \
   `entityTypes`, `originatedFrom`, `sourceAnnotationId`, `sourceResourceId` \
   and `generationPrompt` are then not read. `instrument` is: it says what the \
   clone was made \
   with.\",\"type\":\"string\"},\"archiveOriginal\":{\"description\":\"With \
   `cloneToken`: 'true' archives the source once the clone \
   exists.\",\"type\":\"string\"}},\"required\":[\"name\",\"file\",\"format\",\"storageUri\"]},\"ResourceView\":{\"description\":\"A \
   resource's materialized view: the file the Archivist writes at \
   `resources/<ab>/<cd>/<resourceId>.json` under the knowledge base's state \
   directory, and every reader of that file reads. It is what the resource's \
   events add up to, and is rebuilt from the event log whenever it is missing. \
   Written as JSON indented by two spaces, by writing a sibling temporary file \
   and renaming it onto the path, so a reader sees a whole document or \
   none.\",\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"},\"annotations\":{\"$ref\":\"#/definitions/ResourceAnnotations\"},\"lastSequence\":{\"description\":\"The \
   sequence number of the last event applied. A graph read that follows a \
   write waits for the graph projection to reach \
   it.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resource\",\"annotations\",\"lastSequence\"],\"additionalProperties\":false},\"RunEnd\":{\"description\":\"How \
   a run ended without an answer: it `failed`, or somebody `stopped` it. A run \
   that answers is ended by its \
   turn.\",\"type\":\"string\",\"enum\":[\"failed\",\"stopped\"]},\"RunEndedPayload\":{\"description\":\"Payload \
   for conversation:run-ended domain event: a run ended without an \
   answer.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"outcome\":{\"$ref\":\"#/definitions/RunEnd\"},\"reason\":{\"description\":\"Why, \
   in words: a failure's message, or what cut the run off. Absent when there \
   is nothing to \
   say.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"conversationId\",\"runId\",\"outcome\"]},\"RunId\":{\"description\":\"The \
   id of a run of a model, which is its own within its conversation. 1 to 128 \
   of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
   and `-`. Whoever starts the run chooses \
   it.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"RunStartedPayload\":{\"description\":\"Payload \
   for conversation:run-started domain event: a model was given a conversation \
   to answer. With the texts it was given, the turns from the oldest it was \
   shown to the one it answers, and the calls and results of their runs, what \
   it read can be put together \
   again.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"answersTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   turn the run answers.\"},\"given\":{\"description\":\"Each text the model \
   was given beside the conversation, its instructions and its tool \
   definitions, in the order it was given them. Empty when it was given \
   none.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceAtChecksum\"}},\"shownFromTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   oldest turn whose message the model was shown: a turn on the way back from \
   the one it answers, or that \
   one.\"},\"callsShownFromTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   oldest turn from which on the model was also shown the tool calls and \
   results of the runs that made the messages it was shown. Absent when it was \
   shown \
   none.\"}},\"required\":[\"conversationId\",\"runId\",\"answersTurnId\",\"given\",\"shownFromTurnId\"]},\"ScoredResource\":{\"description\":\"A \
   resource returned by a search, carrying its relevance score and the reason \
   it \
   matched.\",\"allOf\":[{\"$ref\":\"#/definitions/ResourceDescriptor\"},{\"type\":\"object\",\"properties\":{\"score\":{\"description\":\"Relevance \
   score assigned by the matcher; higher is a better \
   candidate.\",\"type\":\"number\"},\"matchReason\":{\"description\":\"Human-readable \
   reason for the \
   match.\",\"type\":\"string\"}}}]},\"Selector\":{\"description\":\"One W3C \
   selector: a way of finding a segment of a resource. Tell them apart by \
   `type`, which is required on each and \
   single-valued.\",\"oneOf\":[{\"$ref\":\"#/definitions/TextPositionSelector\"},{\"$ref\":\"#/definitions/TextQuoteSelector\"},{\"$ref\":\"#/definitions/SvgSelector\"},{\"$ref\":\"#/definitions/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/definitions/TextPositionSelector\",\"TextQuoteSelector\":\"#/definitions/TextQuoteSelector\",\"SvgSelector\":\"#/definitions/SvgSelector\",\"FragmentSelector\":\"#/definitions/FragmentSelector\"}}},\"SemanticMatch\":{\"type\":\"object\",\"properties\":{\"text\":{\"description\":\"The \
   chunk text that \
   matched\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Source \
   resource ID\"},\"resourceName\":{\"description\":\"The source resource's \
   display name, resolved from its view at gather time. Required: a match card \
   must name its source, and corpus matches routinely come from outside the \
   graph neighborhood, so there is no node to borrow a name from. A match \
   whose source no longer resolves to a view is dropped by the producer rather \
   than served \
   nameless.\",\"type\":\"string\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Source \
   annotation ID, if the match is from an \
   annotation\"},\"score\":{\"description\":\"Cosine similarity score \
   (0-1)\",\"type\":\"number\"},\"entityTypes\":{\"description\":\"Entity \
   types on the matched \
   passage\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"machineRead\":{\"description\":\"True \
   when this passage's text was recognized from pixels (OCR of a scanned page) \
   rather than read from the document. Absent means read directly \226\128\148 \
   the common case \226\128\148 so the flag is only present where it changes \
   how the text should be trusted. It travels with the passage because a \
   consumer receives the chunk with no document attached and cannot recompute \
   how the text was \
   obtained.\",\"type\":\"boolean\"}},\"required\":[\"text\",\"resourceId\",\"resourceName\",\"score\"]},\"ServiceAddress\":{\"description\":\"The \
   host and port a service listens \
   at.\",\"type\":\"object\",\"properties\":{\"host\":{\"type\":\"string\",\"minLength\":1},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535}},\"required\":[\"host\",\"port\"],\"additionalProperties\":false},\"ServiceIdentity\":{\"description\":\"The \
   identity provider a service's account signs in at, by its \
   issuer.\",\"type\":\"object\",\"properties\":{\"issuer\":{\"description\":\"The \
   issuer URL, exactly as tokens carry it in \
   `iss`.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"issuer\"],\"additionalProperties\":false},\"SessionJoinedEvent\":{\"description\":\"A \
   participant opened a live connection to this KB \226\128\148 an SSE stream \
   on /bus/subscribe. Presence is CONNECTION lifecycle, not login: a token can \
   be minted and sit unused, so what this reports is that someone is WATCHING. \
   One person with two tabs produces two of these, which is why connectionId \
   is required \226\128\148 the DID alone cannot tell two connections apart, \
   and a consumer that counts DIDs will undercount \
   viewers.\",\"type\":\"object\",\"properties\":{\"participant\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the authenticated principal on that connection. A person or a software \
   agent \226\128\148 the bus does not \
   distinguish.\"},\"connectionId\":{\"description\":\"Identifies this \
   connection for its lifetime. The matching session:left carries the same \
   value.\",\"type\":\"string\"}},\"required\":[\"participant\",\"connectionId\"]},\"SessionLeftEvent\":{\"description\":\"A \
   participant's live connection to this KB ended \226\128\148 the SSE stream \
   aborted. Carries the same connectionId as the session:joined that opened \
   it, so a consumer tracking who is present can retire the right connection \
   rather than assuming one per \
   participant.\",\"type\":\"object\",\"properties\":{\"participant\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the authenticated principal on that \
   connection.\"},\"connectionId\":{\"description\":\"The connectionId \
   announced by the matching \
   session:joined.\",\"type\":\"string\"}},\"required\":[\"participant\",\"connectionId\"]},\"SettingsHoverDelayChangedEvent\":{\"description\":\"Emitted \
   when the hover delay setting \
   changes\",\"type\":\"object\",\"properties\":{\"hoverDelayMs\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"hoverDelayMs\"]},\"SettingsLocaleChangedEvent\":{\"description\":\"Emitted \
   when the UI locale setting \
   changes\",\"type\":\"object\",\"properties\":{\"locale\":{\"type\":\"string\"}},\"required\":[\"locale\"]},\"SettingsThemeChangedEvent\":{\"description\":\"Emitted \
   when the UI theme setting \
   changes\",\"type\":\"object\",\"properties\":{\"theme\":{\"type\":\"string\",\"enum\":[\"light\",\"dark\",\"system\"]}},\"required\":[\"theme\"]},\"SmeltSettled\":{\"description\":\"The \
   payload of `smelt:settled`: the Smelter's decision for one resource's \
   content, keyed by the checksum of the bytes it inspected. `indexed`: the \
   content is in the vector index. `skipped`: it declined, and `reason` says \
   why.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource whose content was \
   inspected.\"},\"contentChecksum\":{\"description\":\"The checksum of the \
   bytes \
   inspected.\",\"type\":\"string\"},\"outcome\":{\"type\":\"string\",\"enum\":[\"indexed\",\"skipped\"]},\"reason\":{\"description\":\"Why \
   the content was \
   skipped.\",\"type\":\"string\",\"enum\":[\"no-extractor\",\"empty\",\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"]}},\"required\":[\"resourceId\",\"contentChecksum\",\"outcome\"]},\"SmelterChunking\":{\"description\":\"The \
   two numbers a text is cut by before it is embedded, both in tokens, a token \
   being taken as four code \
   points.\",\"type\":\"object\",\"properties\":{\"chunkSize\":{\"description\":\"The \
   size of a \
   chunk.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"overlap\":{\"description\":\"How \
   much of a chunk the next one \
   repeats.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"chunkSize\",\"overlap\"],\"additionalProperties\":false},\"SmelterConfig\":{\"description\":\"Everything \
   a Smelter reads at boot: nothing in it is defaulted by the Smelter. Whoever \
   starts a Smelter writes it, from the knowledge base's stack documents, and \
   the Smelter reads it from the path its `--config` flag names. This schema \
   is the contract, and a Smelter needs no launcher. Started without \
   `--config`, or with a path that names no file, the Smelter refuses to start \
   and says which. No secret is a value here: an embedding provider's key is \
   named by the environment variable that holds it, and the Smelter's own \
   service account is `XYNOLOG_OIDC_CLIENT_ID` and \
   `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not \
   this schema's is refused at boot, by its first fault \
   (definitions/tables/service_environment/boot_refusals.ml's \
   `invalid`).\",\"type\":\"object\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"gatewayUrl\":{\"description\":\"The \
   URL the Smelter reaches the gateway at: its route to the \
   bus.\",\"type\":\"string\",\"minLength\":1},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the Smelter's service account signs in \
   at.\"},\"archivist\":{\"$ref\":\"#/definitions/ServiceAddress\",\"description\":\"Where \
   the Archivist listens. The Smelter reads a resource's bytes from it, as its \
   service \
   account.\"},\"embedding\":{\"$ref\":\"#/definitions/EmbeddingConfig\"},\"vectors\":{\"$ref\":\"#/definitions/VectorsConfig\"},\"chunking\":{\"$ref\":\"#/definitions/SmelterChunking\"},\"cursorsPath\":{\"$ref\":\"#/definitions/CursorsPath\"},\"port\":{\"description\":\"The \
   port the Smelter answers `/health` \
   on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"kb\",\"gatewayUrl\",\"identity\",\"archivist\",\"embedding\",\"vectors\",\"chunking\",\"cursorsPath\",\"port\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"SmelterHealth\":{\"description\":\"The \
   Smelter's health answer (SMELTER.md \194\167 Health): seven members, each \
   from what the Smelter holds, for it asks nothing of the gateway, its \
   embedding provider or its vector database to answer. `status` is `ok` \
   whenever it answers, and says what else is so in the members beside \
   it.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"kb\":{\"$ref\":\"#/definitions/KbDid\",\"description\":\"The \
   DID of the knowledge base it serves: the one its settings name, which that \
   knowledge base said it is before the Smelter reached its \
   index.\"},\"stream\":{\"$ref\":\"#/definitions/ConnectionState\",\"description\":\"The \
   state of its own stream of the record, one of \
   definitions/tables/client/connection_states.ml's. Events are delivered to \
   it while it is \
   `open`.\"},\"following\":{\"$ref\":\"#/definitions/FollowerFollowing\",\"description\":\"How \
   far it has followed the record. Its sweep is also `due` where its start's \
   reconcile failed.\"},\"eventsProcessed\":{\"description\":\"How many events \
   it has applied since it started: events of the kinds that do something, and \
   not refused. Neither an event taken as nothing nor the work of a reconcile \
   or a rebuild is \
   counted.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"reconcile\":{\"description\":\"How \
   far the latest reconcile has got: the pass's `summary` when it is done, or \
   its `error` when it \
   failed.\",\"type\":\"object\",\"properties\":{\"phase\":{\"type\":\"string\",\"enum\":[\"pending\",\"running\",\"done\",\"failed\"]},\"summary\":{\"$ref\":\"#/definitions/SmelterReconcileSummary\",\"description\":\"What \
   the pass came to.\"},\"error\":{\"description\":\"Why it \
   failed.\",\"type\":\"string\"}},\"required\":[\"phase\"],\"additionalProperties\":false},\"index\":{\"description\":\"What \
   the Smelter holds its index to, and what this start did for \
   that.\",\"type\":\"object\",\"properties\":{\"stamp\":{\"description\":\"The \
   model and the cut it makes an index \
   by.\",\"type\":\"object\",\"properties\":{\"embedding\":{\"description\":\"The \
   embedding provider's kind and \
   model.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1},\"model\":{\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\",\"model\"],\"additionalProperties\":false},\"chunking\":{\"$ref\":\"#/definitions/SmelterChunking\"}},\"required\":[\"embedding\",\"chunking\"],\"additionalProperties\":false},\"madeAnew\":{\"description\":\"Whether \
   this start made the index again, as it does where the index stated another \
   stamp, or \
   none.\",\"type\":\"boolean\"}},\"required\":[\"stamp\",\"madeAnew\"],\"additionalProperties\":false}},\"required\":[\"status\",\"kb\",\"stream\",\"following\",\"eventsProcessed\",\"reconcile\",\"index\"],\"additionalProperties\":false},\"SmelterReconcileSummary\":{\"description\":\"What \
   a Smelter's reconcile came to (SMELTER.md \194\167 Reconcile), as its \
   health reports a pass that is done (SmelterHealth's `reconcile.summary`). \
   The first four add up to how many resources it set out to index, less any \
   whose indexing was no longer wanted when its turn \
   came.\",\"type\":\"object\",\"properties\":{\"resourcesEmbedded\":{\"description\":\"How \
   many resources it set out to index were \
   indexed.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourcesSkipped\":{\"description\":\"How \
   many were skipped, by the reason each was skipped for: a reason \
   `smelt:settled` carries \
   (SmeltSettled).\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"resourcesUnavailable\":{\"description\":\"How \
   many could not be \
   read.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourcesFailed\":{\"description\":\"How \
   many \
   failed.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourcesRestamped\":{\"description\":\"How \
   many resources it planned to rewrite the entity types \
   of.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourceVectorsDeleted\":{\"description\":\"How \
   many resources it planned to take out of the \
   index.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationsEmbedded\":{\"description\":\"How \
   many annotations it planned to \
   index.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationsRestamped\":{\"description\":\"How \
   many annotations it planned to rewrite the entity types \
   of.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationVectorsDeleted\":{\"description\":\"How \
   many annotations it planned to take out of the \
   index.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourcesEligible\":{\"description\":\"How \
   many resources of the catalog are of a media type that has \
   text.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourcesIndexed\":{\"description\":\"How \
   many resources have points when it \
   ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourcesEmbedded\",\"resourcesSkipped\",\"resourcesUnavailable\",\"resourcesFailed\",\"resourcesRestamped\",\"resourceVectorsDeleted\",\"annotationsEmbedded\",\"annotationsRestamped\",\"annotationVectorsDeleted\",\"resourcesEligible\",\"resourcesIndexed\"],\"additionalProperties\":false},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   id of the resource this body leads \
   to\"},\"selector\":{\"$ref\":\"#/definitions/AnnotationSelector\",\"description\":\"The \
   part of `source` this body leads to, where it leads to a part: a generated \
   text's citation names the passage it cites so. Absent where it leads to the \
   resource as a \
   whole.\"},\"purpose\":{\"$ref\":\"#/definitions/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"}},\"required\":[\"type\",\"source\"]},\"StatusResponse\":{\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\"},\"version\":{\"type\":\"string\"},\"features\":{\"type\":\"object\",\"properties\":{\"semanticContent\":{\"type\":\"string\"},\"collaboration\":{\"type\":\"string\"}},\"required\":[\"semanticContent\",\"collaboration\"]},\"message\":{\"type\":\"string\"},\"authenticatedAs\":{\"type\":\"string\"}},\"required\":[\"status\",\"version\",\"features\",\"message\"]},\"StorageUriEntry\":{\"description\":\"One \
   entry of the storage-uri index: the file \
   `projections/storage-uri/<ab>/<cd>/<h>.json` under the state directory, \
   where `<h>` is the SHA-256 of `uri`, its UTF-8 bytes, in lowercase hex. It \
   answers which resource holds the file at a place in the working tree, as \
   its display or as another of its representations. Written as JSON indented \
   by two spaces, `uri` \
   first.\",\"type\":\"object\",\"properties\":{\"uri\":{\"description\":\"The \
   one URI of a path in the working tree: `file://` and the path from the \
   knowledge base's root, with no `/` before it and no empty or `.` part, \
   however the record spells \
   it.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"uri\",\"resourceId\"],\"additionalProperties\":false},\"StoredEventResponse\":{\"description\":\"A \
   persisted domain event with metadata. Flat shape \226\128\148 event fields \
   and metadata are \
   peers.\",\"type\":\"object\",\"properties\":{\"id\":{\"description\":\"Unique \
   event ID (UUID)\",\"type\":\"string\"},\"type\":{\"description\":\"Event \
   type (flow verb name, e.g. \
   mark:added)\",\"type\":\"string\"},\"timestamp\":{\"description\":\"When \
   the event \
   occurred\",\"type\":\"string\",\"format\":\"date-time\"},\"userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the user who triggered the \
   event\"},\"instrument\":{\"description\":\"What the emitter did this with, \
   each thing by its name, as the command or upload that appended this event \
   states it: their own word, which nothing checks. Who they are, `userId`, is \
   verified. Absent when they stated nothing, and on an event no emitter's \
   command \
   appended.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource whose stream the event is in. Absent from an event of any other \
   stream.\"},\"version\":{\"description\":\"Event schema \
   version\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"payload\":{\"description\":\"Event-type-specific \
   payload\",\"type\":\"object\",\"additionalProperties\":true},\"metadata\":{\"$ref\":\"#/definitions/EventMetadata\"}},\"required\":[\"id\",\"type\",\"timestamp\",\"userId\",\"version\",\"payload\",\"metadata\"]},\"SupportedMediaType\":{\"description\":\"Base \
   MIME types (no parameters) admitted by Xynolog. Membership is the \
   create/yield gate \226\128\148 every member is storable, nameable, and \
   uploadable. What more the system can do with a type (render, annotate, \
   extract text, author) is curated per type in @xynolog/core's media-type \
   registry, which is keyed by this \
   enum.\",\"type\":\"string\",\"enum\":[\"text/plain\",\"text/markdown\",\"text/html\",\"text/css\",\"text/csv\",\"text/xml\",\"application/json\",\"application/xml\",\"application/yaml\",\"application/x-yaml\",\"application/pdf\",\"application/msword\",\"application/vnd.openxmlformats-officedocument.wordprocessingml.document\",\"application/vnd.ms-excel\",\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\",\"application/vnd.ms-powerpoint\",\"application/vnd.openxmlformats-officedocument.presentationml.presentation\",\"application/zip\",\"application/gzip\",\"application/x-tar\",\"application/x-7z-compressed\",\"application/octet-stream\",\"application/wasm\",\"image/png\",\"image/jpeg\",\"image/gif\",\"image/webp\",\"image/svg+xml\",\"image/bmp\",\"image/tiff\",\"image/x-icon\",\"application/vnd.apple.drawing\",\"application/vnd.xynolog.anchored-text+json\",\"video/mp4\",\"video/mpeg\",\"video/webm\",\"video/ogg\",\"video/quicktime\",\"video/x-msvideo\",\"audio/mpeg\",\"audio/wav\",\"audio/ogg\",\"audio/webm\",\"audio/aac\",\"audio/flac\",\"audio/mp4\",\"text/javascript\",\"application/javascript\",\"text/x-typescript\",\"application/typescript\",\"text/x-python\",\"text/x-java\",\"text/x-c\",\"text/x-c++\",\"text/x-csharp\",\"text/x-go\",\"text/x-rust\",\"text/x-ruby\",\"text/x-php\",\"text/x-swift\",\"text/x-kotlin\",\"text/x-shell\",\"font/woff\",\"font/woff2\",\"font/ttf\",\"font/otf\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
   markup defining the region (must include xmlns \
   attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TagCategory\":{\"description\":\"A \
   single category within a tag schema (e.g. 'Issue' in IRAC, 'distinguished' \
   in legal-citation-treatment). Each category carries methodology-bound \
   semantics: a name, a description, and examples used in the LLM \
   prompt.\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"description\":\"A \
   structural-analysis schema (e.g. legal-irac, scientific-imrad, \
   argument-toulmin). Defines a methodology framework as an id, name, \
   description, domain hint, and an ordered list of categories. KBs and their \
   skills register schemas with the runtime registry via \
   `frame.addTagSchema(...)` at session \
   start.\",\"type\":\"object\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"description\":\"Free-form \
   domain hint (e.g. 'legal', 'scientific', 'general'). Used in the LLM prompt \
   to tune the model's analysis voice. KB authors \
   choose.\",\"type\":\"string\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]},\"TagSchemaAddedPayload\":{\"description\":\"Payload \
   for frame:tag-schema-added domain event, in the vocabulary's stream: no \
   resourceId, and its fan-out is global to the \
   KB.\",\"type\":\"object\",\"properties\":{\"schema\":{\"$ref\":\"#/definitions/TagSchema\"}},\"required\":[\"schema\"]},\"TagSchemasProjection\":{\"description\":\"The \
   knowledge base's tag schemas: the file `projections/tagschemas.json` under \
   the state directory, the sum of the `frame:tag-schema-added` events. \
   Written as JSON indented by two \
   spaces.\",\"type\":\"object\",\"properties\":{\"tagSchemas\":{\"description\":\"Every \
   tag schema added, sorted by `id`. A schema added again under an `id` \
   replaces the one \
   held.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/TagSchema\"}}},\"required\":[\"tagSchemas\"],\"additionalProperties\":false},\"TaggingJobParams\":{\"description\":\"What \
   a tagging job takes: passages of the resource are marked with categories of \
   one tag \
   schema.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"tagging\"]},\"schemaId\":{\"description\":\"The \
   tag schema to tag by. It is one the knowledge base \
   registers.\",\"type\":\"string\",\"minLength\":1},\"categories\":{\"description\":\"The \
   categories of that schema to tag \
   with.\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},\"language\":{\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
   language of the resource being read. BCP \
   47.\",\"type\":\"string\"}},\"required\":[\"motivation\",\"schemaId\",\"categories\"],\"additionalProperties\":false},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: where the selected text \
   starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: just past where the selected text \
   ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
   text content (e.g., entity type \
   name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/definitions/BodyPurpose\",\"description\":\"Why \
   this body is included\"},\"format\":{\"description\":\"MIME type (defaults \
   to text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
   47 language \
   tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"ToolArgument\":{\"description\":\"A \
   value within a tool call's arguments: any JSON, with no member, at any \
   depth, under a name a credential goes \
   by.\",\"type\":[\"object\",\"array\",\"string\",\"number\",\"boolean\",\"null\"],\"additionalProperties\":{\"$ref\":\"#/definitions/ToolArgument\"},\"propertyNames\":{\"not\":{\"enum\":[\"token\",\"cloneToken\",\"accessToken\",\"access_token\",\"refreshToken\",\"refresh_token\",\"apiKey\",\"api_key\",\"clientSecret\",\"client_secret\",\"secret\",\"password\",\"authorization\",\"Authorization\",\"x-api-key\",\"x-goog-api-key\"]}},\"items\":{\"$ref\":\"#/definitions/ToolArgument\"}},\"ToolArguments\":{\"description\":\"A \
   tool call's arguments, by name, as the model gave them, in no model API's \
   shape. A member under a name a credential goes by is refused, however deep \
   in them it is; a credential under any other name is recorded as any \
   argument \
   is.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/ToolArgument\"},\"propertyNames\":{\"not\":{\"enum\":[\"token\",\"cloneToken\",\"accessToken\",\"access_token\",\"refreshToken\",\"refresh_token\",\"apiKey\",\"api_key\",\"clientSecret\",\"client_secret\",\"secret\",\"password\",\"authorization\",\"Authorization\",\"x-api-key\",\"x-goog-api-key\"]}}},\"ToolCall\":{\"description\":\"A \
   model's call of a tool: which tool, and with \
   what.\",\"type\":\"object\",\"properties\":{\"callId\":{\"$ref\":\"#/definitions/CallId\"},\"tool\":{\"description\":\"The \
   tool's name, as the model was given \
   it.\",\"type\":\"string\",\"minLength\":1},\"arguments\":{\"$ref\":\"#/definitions/ToolArguments\"}},\"required\":[\"callId\",\"tool\",\"arguments\"],\"additionalProperties\":false},\"ToolCallMade\":{\"description\":\"A \
   tool call of a run, with what became of \
   it.\",\"type\":\"object\",\"properties\":{\"callId\":{\"$ref\":\"#/definitions/CallId\"},\"tool\":{\"description\":\"The \
   tool's name, as the model was given \
   it.\",\"type\":\"string\",\"minLength\":1},\"arguments\":{\"$ref\":\"#/definitions/ToolArguments\"},\"result\":{\"$ref\":\"#/definitions/ToolCallResult\",\"description\":\"What \
   became of it. Absent until that is recorded: the call was cut off, or is \
   under \
   way.\"}},\"required\":[\"callId\",\"tool\",\"arguments\"],\"additionalProperties\":false},\"ToolCallOutcome\":{\"description\":\"What \
   became of a tool call: the tool `returned`, it `failed`, or the person \
   `declined` the call, so that it was never \
   made.\",\"type\":\"string\",\"enum\":[\"returned\",\"failed\",\"declined\"]},\"ToolCallResult\":{\"description\":\"What \
   became of a tool call, and what the model was told, as the conversation's \
   log recorded \
   it.\",\"type\":\"object\",\"properties\":{\"outcome\":{\"$ref\":\"#/definitions/ToolCallOutcome\"},\"told\":{\"description\":\"What \
   the model was told of it, word for word: the tool's result, its failure, or \
   that the person \
   declined.\",\"type\":\"string\"},\"by\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   recorded it: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What they recorded it with, \
   by their own account: the application, or the program that ran the tool. \
   Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"returned\":{\"description\":\"When \
   it was \
   recorded.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"outcome\",\"told\",\"by\",\"returned\"],\"additionalProperties\":false},\"ToolCallsMade\":{\"description\":\"The \
   tools a model called at once in a run, and what it said beside \
   them.\",\"type\":\"object\",\"properties\":{\"said\":{\"description\":\"What \
   the model said beside its calls, in its own words. Absent when it said \
   nothing.\",\"type\":\"string\",\"minLength\":1},\"calls\":{\"description\":\"Each \
   call, in the order the model made \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ToolCallMade\"},\"minItems\":1},\"by\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   recorded the calls: the event's \
   `userId`.\"},\"instrument\":{\"description\":\"What the calls were made \
   with, by their own account. Absent when they said \
   nothing.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"called\":{\"description\":\"When \
   the calls were recorded, before any was \
   run.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"calls\",\"by\",\"called\"],\"additionalProperties\":false},\"ToolReturnedPayload\":{\"description\":\"Payload \
   for conversation:tool-returned domain event: what became of one tool call, \
   and what the model was \
   told.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"callId\":{\"$ref\":\"#/definitions/CallId\"},\"outcome\":{\"$ref\":\"#/definitions/ToolCallOutcome\"},\"told\":{\"description\":\"What \
   the model was told of it, word for word: the tool's result, its failure, or \
   that the person \
   declined.\",\"type\":\"string\"}},\"required\":[\"conversationId\",\"runId\",\"callId\",\"outcome\",\"told\"]},\"ToolsCalledPayload\":{\"description\":\"Payload \
   for conversation:tools-called domain event: a model called tools, all at \
   once. It is recorded before any of them is \
   run.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"runId\":{\"$ref\":\"#/definitions/RunId\"},\"said\":{\"description\":\"What \
   the model said beside its calls, in its own words. Absent when it said \
   nothing.\",\"type\":\"string\",\"minLength\":1},\"calls\":{\"description\":\"Each \
   call, in the order the model made \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ToolCall\"},\"minItems\":1}},\"required\":[\"conversationId\",\"runId\",\"calls\"]},\"TurnAddedPayload\":{\"description\":\"Payload \
   for yield:turn-added domain event: a message joined a \
   conversation.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"turnId\":{\"$ref\":\"#/definitions/TurnId\"},\"priorTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"message\":{\"$ref\":\"#/definitions/ResourceAtChecksum\",\"description\":\"The \
   resource that is the turn's message, and the content it then \
   had.\"},\"runId\":{\"$ref\":\"#/definitions/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"}},\"required\":[\"conversationId\",\"turnId\",\"message\"]},\"TurnId\":{\"description\":\"A \
   turn's id, which is its own within its conversation. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   Whoever adds the turn chooses it, and sends it again with every attempt at \
   that \
   turn.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"UnitCursor\":{\"description\":\"The \
   furthest a single unit got, and what it had counted when it got there. A \
   unit left partway is resumed from its cursor rather than redone. A finished \
   unit keeps its cursor: `next` at the length of the text, `size` the size \
   its last piece was cut at, and its final `found`, `emitted` and `errors`, \
   so that an attempt that skips the unit still counts it. A cursor never says \
   a unit is finished, wherever it stands: `completedUnits` does. A unit is an \
   entity type for a linking job, a category for a tagging job, and the job's \
   own motivation for every other \226\128\148 which is why a unit-grain \
   checkpoint alone is too coarse: those three have exactly one unit, so \
   nothing could be recorded until the whole document was done.\\n\\nMERGE IS \
   MONOTONE PER UNIT, not a union. `completedUnits` is a set and converges \
   under concurrent snapshots because a set only grows; a cursor converges \
   only if a stale snapshot can never move it backward.\\n\\nIT CARRIES THE \
   UNIT'S RUNNING TALLIES TOO, and they are required. A resumed unit counts \
   only the chunks it actually runs, so without them a retry's terminal record \
   reports the remainder of the document as if it were the whole \226\128\148 \
   measured at a `found` of 19 where the document yielded 25. The position and \
   the tallies are ONE observation of the same committed chunk; splitting them \
   would let a resume take the saving and still report a number nobody can \
   trust.\",\"type\":\"object\",\"properties\":{\"next\":{\"description\":\"Unicode \
   code points of the text consumed once the last COMMITTED chunk completed \
   \226\128\148 the resume position, and the length of the text for a unit \
   whose last chunk it was. Deliberately the chunk's `next`, never its `at`: \
   the checkpoint must not lead the log, so it records where a chunk that is \
   already durable ended, not where the in-flight one began. Recording `at` \
   would make a resume re-run the chunk it already paid \
   for.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"size\":{\"description\":\"The \
   token size that last committed chunk was cut at \226\128\148 the \
   calibration the attempt paid for over the chunks before it. A resume seeds \
   from this and then takes ONE adaptive step, as if the last outcome were a \
   failure, which it was: the job died. Seeding alone would re-cut the failing \
   piece identically; opening at the default would discard the \
   calibration.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"found\":{\"description\":\"Items \
   detection has returned for this unit through the last committed chunk \
   \226\128\148 the numerator a resumed attempt continues from rather than \
   restarting at zero. Counts what was proposed, before \
   dedupe.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"emitted\":{\"description\":\"Annotations \
   actually committed for this unit through the last committed chunk, after \
   dedupe. With `found` and `errors` it is what the job's terminal result \
   reports, so a resumed unit seeds all three and its record describes the \
   whole document rather than one attempt's \
   share.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"Items \
   detection returned for this unit through the last committed chunk that \
   could not be anchored in the text. Carried with the other two tallies so \
   that a resumed job reports the whole document's, and not only its last \
   attempt's.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"next\",\"size\",\"found\",\"emitted\",\"errors\"]},\"UpdateAnnotationBodyRequest\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   ID containing the annotation (required for O(1) Layer 3 \
   lookup)\"},\"operations\":{\"description\":\"Array of body modification \
   operations to \
   apply\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/BodyOperation\"},\"minItems\":1}},\"required\":[\"resourceId\",\"operations\"]},\"UserId\":{\"description\":\"The \
   identity of whoever did something, a person or a software agent alike: a \
   DID (`did:web:<domain>:users:<subject>`, \
   `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a \
   name, an address, or a row in a table. What follows `did:` is not \
   constrained further: a subject is the issuer's, percent-encoded, and that \
   encoding leaves some punctuation as it \
   is.\",\"type\":\"string\",\"pattern\":\"^did:\\\\S+$\"},\"UserResponse\":{\"description\":\"The \
   authenticated principal, as this knowledge base names it.\\n\\nThe `did` is \
   the identity: it is what the bus stamps on every event, what resource \
   creation is attributed to, and what a client must compare against to \
   recognise its own work in the data. It is the only identifier: a row id \
   would appear nowhere else in the system and correlate with \
   nothing.\\n\\nThe remaining fields exist to be displayed, and all of them \
   come from the token's own \
   claims.\",\"type\":\"object\",\"properties\":{\"did\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   authenticated principal's DID: `did:web:<domain>:agents:<subject>` for an \
   agent, whose token's `kind` claim is `agent`, and \
   `did:web:<domain>:users:<subject>` for a person, where the subject is the \
   issuer claim the knowledge base names its principals by \
   (`identity.subjectClaim`).\"},\"email\":{\"description\":\"The address the \
   token carries, when it carries one: an agent's account need not have \
   one.\",\"type\":[\"string\",\"null\"]},\"name\":{\"type\":[\"string\",\"null\"]},\"image\":{\"type\":[\"string\",\"null\"]},\"domain\":{\"description\":\"The \
   knowledge base's domain: the authority the principal is named \
   under.\",\"type\":\"string\"}},\"required\":[\"did\",\"email\",\"name\",\"image\",\"domain\"]},\"VectorsConfig\":{\"description\":\"The \
   vector index a service writes or searches, and what that kind of index \
   needs to be reached: one of the kinds `xynolog-vectors` has a store for, \
   told apart by \
   `type`.\",\"oneOf\":[{\"$ref\":\"#/definitions/QdrantVectorsConfig\"},{\"$ref\":\"#/definitions/MemoryVectorsConfig\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"qdrant\":\"#/definitions/QdrantVectorsConfig\",\"memory\":\"#/definitions/MemoryVectorsConfig\"}}},\"VoyageEmbeddingConfig\":{\"description\":\"An \
   embedding model served by Voyage AI. No service has been run against Voyage \
   itself.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"voyage\"]},\"model\":{\"description\":\"The \
   model asked for, by Voyage's name for \
   it.\",\"type\":\"string\",\"minLength\":1},\"endpoint\":{\"description\":\"The \
   whole address of Voyage's embeddings call \
   (`https://api.voyageai.com/v1/embeddings`).\",\"type\":\"string\",\"minLength\":1},\"apiKeyEnv\":{\"description\":\"The \
   environment variable holding the Voyage API key. The key is never a value \
   here.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\",\"model\",\"endpoint\",\"apiKeyEnv\"],\"additionalProperties\":false},\"WeaveApplied\":{\"description\":\"The \
   payload of `weave:applied`: the Weaver has applied a resource's events to \
   the graph up to this sequence number. Emitted after applying an event, or a \
   batch's last \
   event.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource whose events were \
   applied.\"},\"sequenceNumber\":{\"description\":\"The resource-stream \
   sequence of the last applied \
   event.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"sequenceNumber\"]},\"WeaveRebuildCommand\":{\"description\":\"Bus \
   command to rebuild the graph projection from the event log \226\128\148 the \
   whole graph when resourceId is absent, one resource when present. Served by \
   the Weaver; replaces direct rebuild access, which does not survive the \
   Weaver's container \
   split.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"When \
   present, rebuild only this resource; otherwise clear and rebuild the entire \
   graph.\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}}},\"WeaverConfig\":{\"description\":\"Everything a Weaver reads at \
   boot: nothing in it is defaulted by the Weaver. The launcher writes it for \
   the Weaver it starts, from the knowledge base's stack documents, and the \
   Weaver reads it from the path its `--config` flag names (its image passes \
   `/etc/xynolog/weaver.json`). Whoever starts a Weaver another way writes the \
   same document: this schema is the contract, and a Weaver needs no launcher. \
   Started without `--config`, or with a path that names no file, the Weaver \
   refuses to start and says which. No secret is a value here: the graph \
   database's password is named by the environment variable that holds it, and \
   the Weaver's own service account is `XYNOLOG_OIDC_CLIENT_ID` and \
   `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that is not \
   this schema's is refused at boot, by its first fault \
   (definitions/tables/service_environment/boot_refusals.ml's \
   `invalid`).\",\"type\":\"object\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"gatewayUrl\":{\"description\":\"The \
   URL the Weaver reaches the gateway at: its route to the \
   bus.\",\"type\":\"string\",\"minLength\":1},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the Weaver's service account signs in \
   at.\"},\"archivist\":{\"$ref\":\"#/definitions/ServiceAddress\",\"description\":\"Where \
   the Archivist listens. The Weaver reads the record by position from it, and \
   a resource's annotations, as its service \
   account.\"},\"graph\":{\"$ref\":\"#/definitions/GraphConfig\"},\"cursorsPath\":{\"$ref\":\"#/definitions/CursorsPath\"},\"port\":{\"description\":\"The \
   port the Weaver answers `/health` \
   on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"kb\",\"gatewayUrl\",\"identity\",\"archivist\",\"graph\",\"cursorsPath\",\"port\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"WeaverHealth\":{\"description\":\"The \
   Weaver's health answer (WEAVER.md \194\167 Health). `status` is `ok` \
   whenever the Weaver answers: it says nothing of whether the Weaver can \
   reach the gateway or the \
   graph.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"kb\":{\"$ref\":\"#/definitions/KbDid\",\"description\":\"The \
   DID of the knowledge base it serves: the one its settings name, which that \
   knowledge base said it is before the Weaver connected to the graph \
   database.\"},\"following\":{\"$ref\":\"#/definitions/FollowerFollowing\"},\"reconcile\":{\"description\":\"How \
   far the reconcile its first sweep is followed by has got (WEAVER.md \
   \194\167 Reconcile): the pass's `summary` when it is done, or its `error` \
   when it \
   failed.\",\"type\":\"object\",\"properties\":{\"phase\":{\"type\":\"string\",\"enum\":[\"pending\",\"running\",\"done\",\"failed\"]},\"summary\":{\"description\":\"What \
   the pass found and \
   did.\",\"type\":\"object\",\"properties\":{\"resourcesChecked\":{\"description\":\"How \
   many resources it \
   checked.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"conversationsChecked\":{\"description\":\"How \
   many conversations it \
   checked.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"divergent\":{\"description\":\"How \
   many of either were divergent: the graph held them otherwise than the \
   record.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"healed\":{\"description\":\"How \
   many of the divergent it \
   rebuilt.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"healFailures\":{\"description\":\"How \
   many it did not heal, because the rebuild stopped at an event it could not \
   apply.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"orphaned\":{\"description\":\"How \
   many orphaned views it found: resources the catalog lists and the record \
   holds no events for. Each is counted, and not \
   healed.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourcesChecked\",\"conversationsChecked\",\"divergent\",\"healed\",\"healFailures\",\"orphaned\"],\"additionalProperties\":false},\"error\":{\"description\":\"Why \
   it \
   failed.\",\"type\":\"string\"}},\"required\":[\"phase\"],\"additionalProperties\":false}},\"required\":[\"status\",\"kb\",\"following\",\"reconcile\"],\"additionalProperties\":false},\"WorkerActiveJob\":{\"description\":\"The \
   job an engine holds: which it is, of what type, and since \
   when.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"type\":{\"$ref\":\"#/definitions/JobType\"},\"since\":{\"description\":\"When \
   it was handed the \
   job.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"jobId\",\"type\",\"since\"],\"additionalProperties\":false},\"WorkerConfig\":{\"description\":\"Everything \
   a worker reads at boot: nothing in it is defaulted by the worker. The \
   launcher writes it for the machine's worker, from the knowledge bases on \
   that worker's list: each local knowledge base as its start places it, from \
   its stack documents, and each added by `xynolog worker kb add`, offered the \
   engines of the local one it was added from. The worker reads it from the \
   path its `--config` flag names (its image passes \
   `/etc/xynolog/worker.json`). Whoever starts a worker another way writes the \
   same document: this schema is the contract, and a worker needs no launcher. \
   Started without `--config`, or with a path that names no file, the worker \
   refuses to start and says which. No secret is a value here: a provider's \
   key is named by the environment variable that holds it, and the key the \
   worker signs in with at every knowledge base is `XYNOLOG_OIDC_CLIENT_KEY` \
   in its environment, an RSA private key; each knowledge base names the \
   client that holds its public half there. A document that is not this \
   schema's is refused at boot, by its first fault \
   (definitions/tables/service_environment/boot_refusals.ml's \
   `invalid`).\",\"type\":\"object\",\"properties\":{\"knowledgeBases\":{\"description\":\"The \
   knowledge bases this worker does jobs for. At each it signs in, confirms \
   which knowledge base it reached and claims for its engines, apart from \
   every other: one knowledge base's trouble stops that knowledge base's work \
   alone (`contract/WORKER-SERVICE.md` \194\167 Knowledge bases). No two name \
   one `domain`, which the worker refuses at \
   boot.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/WorkerKnowledgeBaseConfig\"},\"minItems\":1},\"modelCatalogue\":{\"description\":\"The \
   path of a model catalogue file: what each model of a provider can take, for \
   the providers whose own APIs do not say (`google`, `openai`, `together`). A \
   worker with an engine of one of those providers refuses to start where the \
   file cannot be read, and where it states nothing of that engine's model. A \
   worker with no such engine does not read \
   it.\",\"type\":\"string\",\"minLength\":1},\"port\":{\"description\":\"The \
   port the worker answers `/health` \
   on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"knowledgeBases\",\"modelCatalogue\",\"port\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"WorkerEngineConfig\":{\"description\":\"One \
   engine a worker runs: a model, or the programs that read files for their \
   text. The two share no member: an entry that states `reads` is one that \
   reads files, and any other has a \
   model.\",\"oneOf\":[{\"$ref\":\"#/definitions/WorkerModelEngineConfig\"},{\"$ref\":\"#/definitions/WorkerReaderEngineConfig\"}]},\"WorkerEngineHealth\":{\"description\":\"One \
   engine at one knowledge base: which it is, the jobs it claims, and what its \
   claims can say of themselves (WORKER-CONTRACT \
   V1).\",\"type\":\"object\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\",\"description\":\"The \
   provider and model. Absent for one that reads files for their text, which \
   has none.\"},\"jobs\":{\"description\":\"The jobs it claims, as its claims \
   state \
   them.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/JobFilter\"},\"minItems\":1},\"lastQueuedEventAt\":{\"description\":\"When \
   a `job:queued` last reached it, or \
   null.\",\"type\":[\"string\",\"null\"],\"format\":\"date-time\"},\"lastClaimAt\":{\"description\":\"When \
   it was last handed a job, or null. A claim answered with none pending is \
   not \
   one.\",\"type\":[\"string\",\"null\"],\"format\":\"date-time\"},\"lastFinishedAt\":{\"description\":\"When \
   a job it held last settled, or \
   null.\",\"type\":[\"string\",\"null\"],\"format\":\"date-time\"},\"lastActivityAt\":{\"description\":\"When \
   it was last active, or \
   null.\",\"type\":[\"string\",\"null\"],\"format\":\"date-time\"},\"activeJob\":{\"description\":\"The \
   job it holds, or \
   null.\",\"anyOf\":[{\"$ref\":\"#/definitions/WorkerActiveJob\"},{\"type\":\"null\"}]},\"jobsCompleted\":{\"description\":\"How \
   many jobs it has completed since the service \
   started.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"jobs\",\"lastQueuedEventAt\",\"lastClaimAt\",\"lastFinishedAt\",\"lastActivityAt\",\"activeJob\",\"jobsCompleted\"],\"additionalProperties\":false},\"WorkerHealth\":{\"description\":\"The \
   Worker service's health answer (WORKER-SERVICE H1). It answers only once a \
   knowledge base of its document is confirmed, so a 200 means it is working \
   somewhere.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"knowledgeBases\":{\"description\":\"One \
   entry for each of the document's `knowledgeBases`, in its \
   order.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/WorkerKnowledgeBaseHealth\"},\"minItems\":1}},\"required\":[\"status\",\"knowledgeBases\"],\"additionalProperties\":false},\"WorkerKnowledgeBaseConfig\":{\"description\":\"One \
   knowledge base a worker does jobs for: which it is, where its gateway is, \
   the account the worker signs in as there, and the engines it offers it. The \
   worker signs in, confirms the knowledge base and claims at each knowledge \
   base apart from every \
   other.\",\"type\":\"object\",\"properties\":{\"domain\":{\"description\":\"The \
   knowledge base's did:web domain, as it answers `browse:kb-requested`: which \
   knowledge base this is. The worker confirms it there before it claims, and \
   refuses a knowledge base that answers another domain, or \
   none.\",\"type\":\"string\",\"minLength\":1},\"gatewayUrl\":{\"description\":\"The \
   URL the worker reaches the knowledge base's gateway at: its route to the \
   bus and to a resource's bytes, and the only address of the knowledge base \
   it \
   holds.\",\"type\":\"string\",\"minLength\":1},\"identity\":{\"description\":\"Where \
   the worker signs in for this knowledge base, and as which \
   client.\",\"type\":\"object\",\"properties\":{\"issuer\":{\"description\":\"The \
   issuer URL, exactly as tokens carry it in \
   `iss`.\",\"type\":\"string\",\"minLength\":1},\"clientId\":{\"description\":\"The \
   client the issuer holds the public half of the worker's key on: the \
   worker's account at this knowledge base. What the worker is called there is \
   the `name` the issuer puts in that account's \
   token.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"issuer\",\"clientId\"],\"additionalProperties\":false},\"engines\":{\"description\":\"The \
   engines the worker offers this knowledge base, and the jobs it does with \
   each: its own choice, on its own providers' keys. It claims each engine's \
   jobs there for it, so a job no engine here is used for is not claimed at \
   this knowledge \
   base.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/WorkerEngineConfig\"},\"minItems\":1}},\"required\":[\"domain\",\"gatewayUrl\",\"identity\",\"engines\"],\"additionalProperties\":false},\"WorkerKnowledgeBaseHealth\":{\"description\":\"One \
   knowledge base the worker serves, as its health says it. `did` and \
   `engines` are there while it is `working`, and only \
   then.\",\"type\":\"object\",\"properties\":{\"domain\":{\"description\":\"The \
   entry's \
   `domain`.\",\"type\":\"string\",\"minLength\":1},\"state\":{\"description\":\"`starting`: \
   signing in, opening its stream, confirming it, or waiting to start again. \
   `working`: confirmed, its engines claiming. `refused`: refused, until the \
   service is started \
   again.\",\"type\":\"string\",\"enum\":[\"starting\",\"working\",\"refused\"]},\"did\":{\"description\":\"The \
   agent's DID at this knowledge base, as its gateway named \
   it.\",\"type\":\"string\",\"minLength\":1},\"engines\":{\"description\":\"One \
   entry for each of the entry's engines, in its \
   order.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/WorkerEngineHealth\"},\"minItems\":1}},\"required\":[\"domain\",\"state\"],\"additionalProperties\":false},\"WorkerModelEngineConfig\":{\"description\":\"An \
   engine a worker runs that has a model: which it is, the jobs the worker \
   claims to do with it, and where its provider is \
   reached.\",\"type\":\"object\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"jobs\":{\"description\":\"The \
   jobs the worker claims to do with this engine, as a claim names them \
   (`job:claim`'s `accepts`): it claims with these filters and no other. None \
   is for an anchored text, which the worker refuses at boot \
   (definitions/tables/worker/messages.ml's \
   `text-by-a-model`).\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/JobFilter\"},\"minItems\":1},\"baseUrl\":{\"description\":\"The \
   address the provider's API is reached \
   at.\",\"type\":\"string\",\"minLength\":1},\"apiKeyEnv\":{\"description\":\"The \
   environment variable holding the provider's API key, for a provider that \
   takes one (definitions/tables/inference/provider_keys.ml): required for one \
   that always \
   does.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"engine\",\"jobs\",\"baseUrl\"],\"additionalProperties\":false},\"WorkerReaderEngineConfig\":{\"description\":\"An \
   engine a worker runs that reads files for their text, with the programs its \
   image carries. It has no model, and so no provider, address or key \
   (`contract/WORKER-SERVICE.md` \194\167 Giving a resource its \
   text).\",\"type\":\"object\",\"properties\":{\"reads\":{\"description\":\"The \
   types of file it reads. The worker claims, for each, the jobs that yield \
   the anchored text of a file of that type, and with this engine no other \
   job.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/DerivedTextMediaType\"},\"minItems\":1}},\"required\":[\"reads\"],\"additionalProperties\":false},\"YieldAddTurnCommand\":{\"description\":\"Bus \
   command to add a turn whose message is a resource the knowledge base \
   already holds. A message that is not there yet is uploaded with its turn, \
   at `PUT \
   /conversations/{conversationId}/turns/{turnId}`.\",\"type\":\"object\",\"properties\":{\"conversationId\":{\"$ref\":\"#/definitions/ConversationId\"},\"turnId\":{\"$ref\":\"#/definitions/TurnId\"},\"priorTurnId\":{\"$ref\":\"#/definitions/TurnId\",\"description\":\"The \
   turn this one comes after. Absent for a turn that comes after none: the \
   conversation's first, or a second beginning of \
   it.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource that is the turn's \
   message.\"},\"runId\":{\"$ref\":\"#/definitions/RunId\",\"description\":\"The \
   run of a model that made the message. The turn ends it. Absent when no run \
   did.\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1}},\"required\":[\"conversationId\",\"turnId\",\"resourceId\"]},\"YieldCloneCreateCommand\":{\"description\":\"Bus \
   command to create a cloned resource from a clone token. The copy's bytes \
   are a file of the working tree BEFORE this command is emitted, because \
   bytes never travel over the bus \226\128\148 the command carries the \
   storage coordinates, never content. A copy whose bytes are uploaded is made \
   by the upload, which carries the \
   token.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"token\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"description\":\"Where \
   the caller already wrote the clone's bytes \226\128\148 an instruction, not \
   a copy of the stored fact (that lives on the clone's display). It names a \
   file that is there already and that no resource holds, by whatever name of \
   the place, though the file be gone. Working-tree URI, only file:// is \
   supported.\",\"type\":\"string\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"archiveOriginal\":{\"type\":\"boolean\"}},\"required\":[\"token\",\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\"]},\"YieldCloneCreated\":{\"description\":\"Success \
   response after creating a cloned \
   resource.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/YieldedResource\"}},\"required\":[\"response\"]},\"YieldClonePersistCommand\":{\"description\":\"Command: \
   take a clone's file, which is in the working tree already, into the record \
   and append `yield:cloned`.\\n\\nThe INNER half of the clone flow. \
   `yield:clone-create` reaches the CloneTokenManager, which alone can \
   validate the token and read the source's entity types; it then emits this \
   so the Stower \226\128\148 the only appendEvent caller \226\128\148 writes \
   the domain event.\\n\\nDistinct from `yield:create` because a clone is a \
   distinct operation, not a creation with an extra field. It REQUIRES a \
   parent, and that requirement is what a separate command expresses: an \
   optional `parentResourceId` on the create command could not say that a \
   clone without a parent is not a clone. `ResourceClonedPayload` requires it \
   for the same reason.\\n\\nGenerated resources are NOT clones: they carry \
   provenance in `generatedFrom` and stay on \
   `yield:create`.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Injected \
   by the gateway from the authenticated principal; never supplied by a wire \
   caller.\"},\"instrument\":{\"description\":\"What the emitter does this \
   with, each thing by its name, when they say: a model, an application, a \
   pen. The knowledge base records it on each event this command appends, \
   beside the emitter's DID, as their own word. Unlike `_userId`, which the \
   gateway sets, nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"name\":{\"type\":\"string\"},\"storageUri\":{\"description\":\"The \
   caller's instruction for WHERE the bytes are: a file that is there already \
   and that no resource holds, by whatever name of the place, though the file \
   be gone. The stored location lives on the clone's display, the one home of \
   a storage \
   URI.\",\"type\":\"string\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"language\":{\"type\":\"string\"},\"entityTypes\":{\"description\":\"Inherited \
   from the source resource by the CloneTokenManager, which is the only party \
   that knows the token is \
   valid.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"parentResourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource this one is cloned FROM. Required: it is what makes this a clone \
   rather than a \
   creation.\"}},\"required\":[\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\",\"parentResourceId\"]},\"YieldClonePersistOk\":{\"description\":\"Success \
   reply after cloning a resource, matched to the originating command by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/YieldedResource\",\"description\":\"The \
   clone's identity \226\128\148 a new resource, distinct from its \
   parent.\"}},\"required\":[\"response\"]},\"YieldCloneResourceRequest\":{\"description\":\"Bus \
   command to request cloning a resource using a clone \
   token.\",\"type\":\"object\",\"properties\":{\"token\":{\"type\":\"string\"}},\"required\":[\"token\"]},\"YieldCloneTokenRequest\":{\"description\":\"Bus \
   command to request a clone token for a \
   resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"YieldCreateCommand\":{\"description\":\"Bus \
   command to create a yielded resource in the knowledge base. Who made it and \
   who asked for it are never sent: the knowledge base derives `generator`, \
   `creator` and `wasAttributedTo` from the verified emitter and the cited \
   job.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's capabilities (the \
   token's `roles`), injected by the /bus/emit gateway. Clients do not set \
   this. An emitter carrying the worker role must cite the job this resource \
   fulfils in `jobId`; the Stower refuses the create \
   otherwise.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"instrument\":{\"description\":\"What \
   the emitter does this with, each thing by its name, when they say: a model, \
   an application, a pen. The knowledge base records it on each event this \
   command appends, beside the emitter's DID, as their own word. Unlike \
   `_userId`, which the gateway sets, nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this resource fulfils. Required when the emitter carries the worker \
   role; absent for self-initiated work (a person, or an agent acting on its \
   own). The knowledge base derives who requested this resource from the cited \
   job's own events \226\128\148 the emitter never says who the work was \
   for.\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"description\":\"The \
   caller's instruction for WHERE the bytes are \226\128\148 not a copy of the \
   stored fact. The stored location lives on the resource's display \
   (`Representation.storageUri`), which is its single home; this field is the \
   message that puts it there. It names a file that is there already and that \
   no resource holds, by whatever name of the place, though the file be gone. \
   Working-tree URI, only file:// is supported (e.g. \
   file://docs/overview.md).\",\"type\":\"string\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"language\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"type\":\"boolean\"},\"generatedFrom\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}}},\"generationPrompt\":{\"type\":\"string\"},\"originatedFrom\":{\"$ref\":\"#/definitions/ResourceOrigin\",\"description\":\"The \
   address the content came from and how it was learned. Absent when the \
   emitter knows \
   none.\"}},\"required\":[\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\"]},\"YieldCreateOk\":{\"description\":\"Success \
   reply after creating a yielded resource, matched to the originating command \
   by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/YieldedResource\",\"description\":\"The \
   created resource's \
   identity.\"}},\"required\":[\"response\"]},\"YieldJobCompleteCommand\":{\"description\":\"A \
   `yield` job's worker says the job is complete, with what a `yield` job \
   reports.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"attempt\":{\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   annotation the job's context was focused on, when it was focused on one. \
   Lets a client route the completion to that \
   annotation.\"},\"result\":{\"$ref\":\"#/definitions/YieldJobResult\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"YieldJobCreateCommand\":{\"description\":\"Create \
   a `yield` job, which makes what its `params` say it `yields`. One that \
   yields an anchored text names the resource whose text it is, in \
   `resourceId`. One that yields a resource names none: it is about the \
   resource its context focuses on, which the Dispatcher reads from \
   `params.context.focus`.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"description\":\"The emitter's roles, injected by the \
   gateway when it has any. Clients do not set \
   this.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource whose anchored text is yielded. On a job that yields one, and on \
   no \
   other.\"},\"params\":{\"$ref\":\"#/definitions/YieldJobParams\"}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false,\"oneOf\":[{\"properties\":{\"params\":{\"properties\":{\"yields\":{\"enum\":[\"resource\"]}}}},\"not\":{\"required\":[\"resourceId\"]}},{\"properties\":{\"params\":{\"properties\":{\"yields\":{\"enum\":[\"anchored-text\"]}}}},\"required\":[\"resourceId\"]}]},\"YieldJobDone\":{\"description\":\"What \
   a `yield` job that yields a resource reports when it has made it. The \
   worker creates the resource first (the create round trip returns its id), \
   then emits job:complete carrying it, so resourceId is always present on the \
   wire.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"ID \
   of the generated resource, obtained by the worker from the create \
   round-trip before job:complete is \
   emitted\"},\"resourceName\":{\"description\":\"Name of the generated \
   resource\",\"type\":\"string\"},\"truncated\":{\"description\":\"True when \
   the work stopped at its length limit: the resource is cut off, not \
   complete. Required, because whoever made it always knows: software that a \
   model wrote it for, by the provider's stopReason ('max_tokens' \226\134\146 \
   true).\",\"type\":\"boolean\"},\"citations\":{\"description\":\"The \
   citations made: the annotations committed on the generated resource, each \
   linking a claim to what it cites. 0 when the job did not ask for \
   `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"citationsDropped\":{\"description\":\"The \
   citations written in the document uploaded that were not made, whatever the \
   reason: a source the context did not show, a claim that could not be placed \
   in the document, or a source the claim had named already. 0 when the job \
   did not ask for \
   `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"resourceName\",\"truncated\",\"citations\",\"citationsDropped\"],\"additionalProperties\":false},\"YieldJobFilter\":{\"description\":\"`yield` \
   jobs that yield one thing: a resource, or the anchored text of a file of \
   one media \
   type.\",\"type\":\"object\",\"properties\":{\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"params\":{\"type\":\"object\",\"properties\":{\"yields\":{\"$ref\":\"#/definitions/JobYield\"},\"mediaType\":{\"$ref\":\"#/definitions/DerivedTextMediaType\",\"description\":\"The \
   type of file whose text is yielded. Stated where that is what is yielded, \
   and nowhere \
   else.\"}},\"required\":[\"yields\"],\"additionalProperties\":false,\"oneOf\":[{\"properties\":{\"yields\":{\"enum\":[\"resource\"]}},\"not\":{\"required\":[\"mediaType\"]}},{\"properties\":{\"yields\":{\"enum\":[\"anchored-text\"]}},\"required\":[\"mediaType\"]}]}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false},\"YieldJobParams\":{\"description\":\"The \
   parameters of a `yield` job, told apart by what it \
   `yields`.\",\"oneOf\":[{\"$ref\":\"#/definitions/GenerationJobParams\"},{\"$ref\":\"#/definitions/AnchoredTextJobParams\"}],\"discriminator\":{\"propertyName\":\"yields\",\"mapping\":{\"resource\":\"#/definitions/GenerationJobParams\",\"anchored-text\":\"#/definitions/AnchoredTextJobParams\"}}},\"YieldJobQueuedEvent\":{\"description\":\"What \
   wakes workers for a pending `yield` job: what it is asked to make, without \
   the `context` it is made \
   from.\",\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of whoever the job is for: the principal whose `job:create` created it, \
   or, where a `rule` asked for it, whom that rule says it is \
   for.\"},\"params\":{\"$ref\":\"#/definitions/YieldJobRequest\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"userId\",\"params\"]},\"YieldJobRequest\":{\"description\":\"What \
   `job:queued` carries of a `yield` job's parameters, told apart by what it \
   `yields`: all of them but the `context` a resource is made \
   from.\",\"oneOf\":[{\"$ref\":\"#/definitions/GenerationJobRequest\"},{\"$ref\":\"#/definitions/AnchoredTextJobParams\"}],\"discriminator\":{\"propertyName\":\"yields\",\"mapping\":{\"resource\":\"#/definitions/GenerationJobRequest\",\"anchored-text\":\"#/definitions/AnchoredTextJobParams\"}}},\"YieldJobResult\":{\"description\":\"What \
   a `yield` job reports when it concludes without failing: the resource it \
   made, what became of the anchored text it was to add, or a decline. None \
   names its kind: each is told by what it alone carries, a decline by \
   `declined`.\",\"oneOf\":[{\"$ref\":\"#/definitions/YieldJobDone\"},{\"$ref\":\"#/definitions/AnchoredTextJobDone\"},{\"$ref\":\"#/definitions/JobDeclined\"}]},\"YieldUpdateCommand\":{\"description\":\"Bus \
   command to record new bytes of a resource's \
   display.\",\"type\":\"object\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"instrument\":{\"description\":\"What the emitter does this with, \
   each thing by its name, when they say: a model, an application, a pen. The \
   knowledge base records it on each event this command appends, beside the \
   emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, \
   nothing checks \
   it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Instrument\"},\"minItems\":1},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"storageUri\":{\"description\":\"Where \
   the new bytes are: the place of the resource's display, which an update \
   leaves where it is. Any other is refused. Working-tree URI, only file:// is \
   supported (e.g. \
   file://docs/overview.md).\",\"type\":\"string\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"storageUri\",\"contentChecksum\",\"byteSize\"]},\"YieldUpdateOk\":{\"description\":\"Success \
   reply after updating a yielded resource, matched to the originating command \
   by \
   correlationId.\",\"type\":\"object\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/YieldedResource\",\"description\":\"The \
   updated resource's \
   identity.\"}},\"required\":[\"response\"]},\"YieldedResource\":{\"description\":\"The \
   resource a yield command wrote, by its \
   id.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]}}}"
[@@ocaml.doc
  "The gateway's component schemas and the services' own, as JSON Schema draft \
   7 under definitions, where each reference names its schema: what a service \
   validates a request, a bus payload and its configuration against."]

let control_schemas : (string * string) list =
  [
    ( "https://xynolog.org/protocol/HttpEndpoint.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/HttpEndpoint.json\",\"description\":\"A \
       knowledge base reached through its gateway, over HTTP. The gateway's \
       origin is the protocol, the host in lowercase and the port; a host that \
       is not a host's name is refused before it is put into a URL \
       (definitions/tables/session/gateway_url_cases.ml).\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Discriminant: \
       the endpoint is a gateway reached over \
       HTTP.\",\"type\":\"string\",\"enum\":[\"http\"]},\"host\":{\"description\":\"The \
       gateway's host, as a person or the launcher gave \
       it.\",\"type\":\"string\"},\"port\":{\"description\":\"The gateway's \
       port.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"protocol\":{\"description\":\"What \
       the gateway is reached \
       over.\",\"type\":\"string\",\"enum\":[\"http\",\"https\"]}},\"required\":[\"kind\",\"host\",\"port\",\"protocol\"]}"
    );
    ( "https://xynolog.org/protocol/KbDid.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/KbDid.json\",\"description\":\"A \
       knowledge base's DID: `did:web:` and its domain, whose parts `:` \
       separates. What a knowledge base reports of itself: the knowledge base \
       a service's health names, and the one a client connected to. It has one \
       spelling. A part is ASCII letters, digits, `.`, `-` and `_`, written as \
       themselves, and any other code point percent-encoded in upper case, but \
       for `~`, which no DID holds; and none is empty, `.` or `..`. So nothing \
       that normalizes a URL changes one, and two are the same knowledge \
       base's only when they are the same code \
       points.\",\"type\":\"string\",\"pattern\":\"^did:web(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)+$\"}"
    );
    ( "https://xynolog.org/protocol/AboutParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AboutParams.json\",\"title\":\"AboutParams\",\"description\":\"launcher.about's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/AboutResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AboutResult.json\",\"title\":\"AboutResult\",\"description\":\"What \
       the launcher is. A client asks this first, to learn whether it speaks \
       to the launcher it \
       found.\",\"type\":\"object\",\"properties\":{\"version\":{\"description\":\"The \
       version stamped into the launcher at build. Absent from a development \
       build, which states \
       none.\",\"type\":\"string\"},\"development\":{\"description\":\"Whether \
       this is a development build: one with no version \
       stamped.\",\"type\":\"boolean\"},\"commit\":{\"description\":\"The \
       commit it was built from, when stamped: its full object \
       name.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{40}$\"},\"built\":{\"description\":\"When \
       it was built, when \
       stamped.\",\"type\":\"string\"},\"apiVersions\":{\"description\":\"Each \
       version of the control API it speaks. A client that speaks none of them \
       stops \
       here.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"imageRegistry\":{\"description\":\"The \
       registry its catalog's images come \
       from.\",\"type\":\"string\"}},\"required\":[\"development\",\"apiVersions\",\"imageRegistry\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ApiVersion.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ApiVersion.json\",\"title\":\"ApiVersion\",\"description\":\"The \
       group and version of the control API. Every request's params state it; \
       a launcher refuses a version it does not speak with \
       control.unsupported-api-version, and names the ones it \
       does.\",\"type\":\"string\",\"const\":\"control.xynolog.org/v1alpha1\"}"
    );
    ( "https://xynolog.org/protocol/AuthLoginParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AuthLoginParams.json\",\"title\":\"AuthLoginParams\",\"description\":\"auth.login's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"Keep \
       to the local stacks, as --runtime \
       does.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/AuthLoginResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AuthLoginResult.json\",\"title\":\"AuthLoginResult\",\"description\":\"A \
       completed sign-in, kept in the launcher's sign-in store. No token is in \
       it.\",\"type\":\"object\",\"properties\":{\"key\":{\"description\":\"The \
       stack's key in the sign-in \
       store.\",\"type\":\"string\"},\"who\":{\"description\":\"Who the \
       gateway says is signed in: their email, else their \
       DID.\",\"type\":\"string\"},\"issuer\":{\"description\":\"The issuer \
       the knowledge base named, where the person signed \
       in.\",\"type\":\"string\"}},\"required\":[\"key\",\"who\",\"issuer\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/AuthLogoutParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AuthLogoutParams.json\",\"title\":\"AuthLogoutParams\",\"description\":\"auth.logout's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"Keep \
       to the local stacks, as --runtime \
       does.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/AuthLogoutResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AuthLogoutResult.json\",\"title\":\"AuthLogoutResult\",\"description\":\"The \
       launcher's session for a stack, ended. Desktop's own session is not \
       touched.\",\"type\":\"object\",\"properties\":{\"key\":{\"description\":\"The \
       stack's key in the sign-in store. Absent when no stack is \
       recorded.\",\"type\":\"string\"},\"wasSignedIn\":{\"description\":\"Whether \
       a session was stored. false: nothing was \
       done.\",\"type\":\"boolean\"},\"revoked\":{\"description\":\"Whether \
       the issuer revoked the session's refresh token. false with wasSignedIn: \
       the local token is forgotten, and the refresh token stays valid at the \
       issuer until it \
       expires.\",\"type\":\"boolean\"}},\"required\":[\"wasSignedIn\",\"revoked\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Cancelled.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Cancelled.json\",\"title\":\"Cancelled\",\"description\":\"The \
       client gives up on one of its requests. The launcher answers that \
       request with control.cancelled, unless it has answered it already; a \
       cancellation of a request it does not know is \
       ignored.\",\"type\":\"object\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"reason\":{\"description\":\"Why, \
       for the launcher's \
       diagnostics.\",\"type\":\"string\"}},\"required\":[\"requestId\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/CodespaceRoot.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/CodespaceRoot.json\",\"title\":\"CodespaceRoot\",\"description\":\"A \
       codespace root: a codespace stack recorded on this \
       machine.\",\"type\":\"object\",\"properties\":{\"placement\":{\"description\":\"Its \
       stack runs in a GitHub codespace whose knowledge base is forwarded \
       here.\",\"type\":\"string\",\"enum\":[\"codespace\"]},\"repo\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/repo\"},\"codespace\":{\"description\":\"The \
       codespace's \
       name.\",\"type\":\"string\"},\"registered\":{\"description\":\"Whether \
       the registry (roots.json) records \
       it.\",\"type\":\"boolean\"},\"did\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/did\"},\"siteName\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/siteName\"},\"codespaceState\":{\"description\":\"GitHub's \
       word for the codespace's state (Available, Shutdown), when gh \
       answered.\",\"type\":\"string\"},\"forwardPort\":{\"description\":\"The \
       port on this machine its knowledge base is forwarded to, when one is \
       recorded.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"forwarded\":{\"description\":\"Whether \
       the recorded forward is \
       alive.\",\"type\":\"boolean\"},\"reachable\":{\"description\":\"Whether \
       its knowledge base answers through the \
       forward.\",\"type\":\"boolean\"}},\"required\":[\"placement\",\"repo\",\"codespace\",\"registered\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/DiscoveredKB.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/DiscoveredKB.json\",\"title\":\"DiscoveredKB\",\"description\":\"One \
       knowledge base the Xynolog launcher manages on this machine: the \
       address it is reached at, and which it is. Endpoints and identity only \
       \226\128\148 never credentials; login remains the consumer's per-KB \
       business.\",\"type\":\"object\",\"properties\":{\"host\":{\"description\":\"Hostname \
       the KB is reachable on from this machine (always \\\"localhost\\\" \
       \226\128\148 local stacks bind locally and codespace KBs arrive through \
       a local port \
       forward)\",\"type\":\"string\"},\"port\":{\"$ref\":\"https://xynolog.org/protocol/HttpEndpoint.json#/properties/port\",\"description\":\"Local \
       TCP port of the KB's API (the gateway port for a local stack; the \
       allocated forward port for a codespace \
       stack)\"},\"placement\":{\"$ref\":\"https://xynolog.org/protocol/KbPlacement.json\",\"description\":\"Where \
       the stack actually runs. \\\"local\\\": containers on this machine. \
       \\\"codespace\\\": a GitHub-hosted VM whose KB is port-forwarded \
       here.\"},\"repo\":{\"description\":\"owner/name GitHub slug \
       \226\128\148 present for codespace placements, where the repo is the \
       stack's \
       identity\",\"type\":\"string\"},\"did\":{\"$ref\":\"https://xynolog.org/protocol/KbDid.json\",\"description\":\"The \
       KB's did:web identifier, from its committed .xynolog/config.yaml \
       \226\128\148 \\\"did:web:\\\" + its site.domain, verbatim. REQUIRED: a \
       KB that declares no domain has no identity to publish, and the launcher \
       refuses to start it rather than inventing or defaulting one. NOT unique \
       on a machine: a did names the knowledge base, not a running copy of it, \
       so a local clone and a codespace of the same repo legitimately share \
       one and both are listed. host:port is the unique field (at most one \
       entry per address), so consumers look up by ADDRESS and use the did to \
       VERIFY that the copy they reached is the KB they meant \226\128\148 an \
       address alone cannot say which KB is which, and an identity alone \
       cannot say which \
       copy.\"},\"siteName\":{\"description\":\"Human-readable site name from \
       the KB's .xynolog/config.yaml (site.siteName), for \
       display\",\"type\":\"string\"},\"managedBy\":{\"description\":\"The \
       agent that owns this entry's lifecycle (the launcher writes \
       \\\"xynolog-launcher\\\").\",\"type\":\"string\"}},\"required\":[\"host\",\"port\",\"placement\",\"did\",\"managedBy\"]}"
    );
    ( "https://xynolog.org/protocol/ErrorData.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ErrorData.json\",\"title\":\"ErrorData\",\"description\":\"The \
       data of a control error: the launcher's code for the failure, one of \
       definitions/tables/errors/codes.ml's control group, and what a client \
       can act on. A request's failure is never only a \
       message.\",\"type\":\"object\",\"properties\":{\"code\":{\"description\":\"Why \
       the request failed: a code of the control group of \
       definitions/tables/errors/codes.ml.\",\"type\":\"string\",\"x-xynolog-codes\":[\"control\"]},\"retryable\":{\"description\":\"Whether \
       the same request can succeed sent again unchanged, once something \
       outside it changes: a start finishes, a runtime is installed, a stack \
       comes up.\",\"type\":\"boolean\"},\"fields\":{\"description\":\"For \
       params the contract refuses: each fault, where it \
       is.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/FieldFault.json\"}},\"choices\":{\"description\":\"For \
       control.target-required and control.target-ambiguous: each target the \
       request could have meant, to send again with \
       one.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\"}},\"supported\":{\"description\":\"For \
       control.unsupported-api-version: each version this launcher \
       speaks.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"mayStillRun\":{\"description\":\"For \
       a cancelled stack.start: whether services the start launched may still \
       be running. The launcher stops waiting, and stops \
       nothing.\",\"type\":\"boolean\"}},\"required\":[\"code\",\"retryable\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/FieldFault.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/FieldFault.json\",\"title\":\"FieldFault\",\"description\":\"One \
       fault in a request's params, named where it \
       is.\",\"type\":\"object\",\"properties\":{\"field\":{\"description\":\"Where \
       in the params the fault is, as a JSON pointer (RFC 6901); empty for the \
       params as a \
       whole.\",\"type\":\"string\"},\"message\":{\"description\":\"What is \
       wrong \
       there.\",\"type\":\"string\"}},\"required\":[\"field\",\"message\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/IdentityUser.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUser.json\",\"title\":\"IdentityUser\",\"description\":\"An \
       account in a knowledge base's launcher-managed identity realm. \
       Passwords and tokens are never \
       included.\",\"type\":\"object\",\"properties\":{\"email\":{\"description\":\"The \
       account's sign-in name, normally its email \
       address.\",\"type\":\"string\"},\"identity\":{\"description\":\"The \
       identity the account acts under in \
       Xynolog.\",\"type\":\"string\"},\"enabled\":{\"description\":\"Whether \
       the identity provider currently allows this account to sign \
       in.\",\"type\":\"boolean\"}},\"required\":[\"email\",\"identity\",\"enabled\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/IdentityUseraddParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUseraddParams.json\",\"title\":\"IdentityUseraddParams\",\"description\":\"Create \
       one account in the launcher-managed Keycloak realm for a specific local \
       knowledge \
       base.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/LocalTarget.json\"},\"email\":{\"description\":\"The \
       email address that will sign in to this knowledge \
       base.\",\"type\":\"string\",\"minLength\":3},\"password\":{\"description\":\"The \
       user's password. Secret: carried only in this local control request, \
       never in progress, diagnostics, or persistent \
       state.\",\"type\":\"string\",\"minLength\":1},\"generatePassword\":{\"description\":\"Generate \
       a random password in the launcher and return it once in the \
       result.\",\"type\":\"boolean\"}},\"required\":[\"apiVersion\",\"target\",\"email\",\"generatePassword\"],\"additionalProperties\":false,\"oneOf\":[{\"properties\":{\"generatePassword\":{\"const\":false}},\"required\":[\"password\"]},{\"properties\":{\"generatePassword\":{\"const\":true}},\"not\":{\"required\":[\"password\"]}}]}"
    );
    ( "https://xynolog.org/protocol/IdentityUseraddResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUseraddResult.json\",\"title\":\"IdentityUseraddResult\",\"description\":\"The \
       created account's sign-in identity. A generated password is present \
       only in this one answer and is not stored by the \
       launcher.\",\"type\":\"object\",\"properties\":{\"email\":{\"description\":\"The \
       account's email \
       address.\",\"type\":\"string\"},\"identity\":{\"description\":\"The \
       identity the account acts under in \
       Xynolog.\",\"type\":\"string\"},\"created\":{\"description\":\"Whether \
       a new account was \
       created.\",\"type\":\"boolean\"},\"generatedPassword\":{\"description\":\"The \
       generated password, returned once so the operator can share it with the \
       user. Absent when the operator supplied the \
       password.\",\"type\":\"string\"}},\"required\":[\"email\",\"identity\",\"created\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/IdentityUsersListParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUsersListParams.json\",\"title\":\"IdentityUsersListParams\",\"description\":\"List \
       accounts in one local knowledge base's launcher-managed Keycloak \
       realm.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/LocalTarget.json\"}},\"required\":[\"apiVersion\",\"target\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/IdentityUsersListResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUsersListResult.json\",\"title\":\"IdentityUsersListResult\",\"description\":\"Accounts \
       in the selected knowledge base's launcher-managed identity \
       realm.\",\"type\":\"object\",\"properties\":{\"users\":{\"description\":\"Accounts, \
       sorted by sign-in \
       name.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/IdentityUser.json\"}}},\"required\":[\"users\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/KbPlacement.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/KbPlacement.json\",\"title\":\"KbPlacement\",\"description\":\"Where \
       a knowledge base's stack runs: on this machine (local), or in a GitHub \
       codespace whose knowledge base is forwarded here \
       (codespace).\",\"type\":\"string\",\"enum\":[\"local\",\"codespace\"]}"
    );
    ( "https://xynolog.org/protocol/KnowledgeBaseStatus.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/KnowledgeBaseStatus.json\",\"title\":\"KnowledgeBaseStatus\",\"description\":\"One \
       knowledge base's stack as xynolog status reads it: what it is, where it \
       runs, and each of its own services. The services every knowledge base \
       shares are reported once, in the snapshot's shared \
       list.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
       the snapshot calls the knowledge base: the last segment of its DID, or \
       the whole DID where two would share one, or its \
       key.\",\"type\":\"string\"},\"key\":{\"description\":\"The knowledge \
       base's key on this machine, which names its containers and its \
       state.\",\"type\":\"string\"},\"recorded\":{\"description\":\"Whether a \
       stack of it is recorded. When none is, its services are found by \
       name.\",\"type\":\"boolean\"},\"placement\":{\"$ref\":\"https://xynolog.org/protocol/KbPlacement.json\"},\"root\":{\"description\":\"Its \
       clone, for a local \
       stack.\",\"type\":\"string\"},\"repo\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/repo\"},\"did\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/did\"},\"siteName\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/siteName\"},\"identityError\":{\"description\":\"Why \
       its identity could not be read from its clone, when it could \
       not.\",\"type\":\"string\"},\"kb\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json\",\"description\":\"The \
       knowledge base at its address on this machine. Absent when no stack of \
       it is recorded, when it has no identity, when a codespace's is not \
       forwarded here, and when another stack holds the \
       address.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       runtime its record \
       names.\"},\"startsUnder\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       runtime a start of it that names none would use: the one its record \
       names, else the machine's choice (runtimes.status's chosen). Absent for \
       a codespace's, and when there is \
       none.\"},\"gateway\":{\"description\":\"The base URL of its gateway, \
       from its \
       record.\",\"type\":\"string\"},\"secretStore\":{\"description\":\"Where \
       the values the launcher generates for it are kept, as xynolog settings \
       secret-store describes \
       it.\",\"type\":\"string\"},\"lan\":{\"description\":\"This machine's \
       address on the network, when the stack is started with network \
       lan.\",\"type\":\"string\"},\"starting\":{\"description\":\"Whether a \
       xynolog start of it holds its start lock: its services are not ready, \
       whatever they \
       report.\",\"type\":\"boolean\"},\"session\":{\"$ref\":\"https://xynolog.org/protocol/Session.json\"},\"healthy\":{\"description\":\"Whether \
       each of its counted services, and the issuer it signs in at, \
       answers.\",\"type\":\"boolean\"},\"services\":{\"description\":\"Its \
       own services, group by group, then the issuer it signs in at. Empty for \
       a codespace's, whose services its own launcher \
       reports.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceStatus.json\"}},\"workload\":{\"$ref\":\"https://xynolog.org/protocol/WorkloadStatus.json\",\"description\":\"The \
       ledger and job queue readings the launcher can attribute to this \
       knowledge base. A missing reading means the Collector has not reported \
       that metric, not that its value is \
       zero.\"}},\"required\":[\"name\",\"key\",\"recorded\",\"placement\",\"starting\",\"healthy\",\"services\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LocalRoot.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LocalRoot.json\",\"title\":\"LocalRoot\",\"description\":\"A \
       local root: a clone of a knowledge base on this machine, registered, \
       with a stack recorded, or \
       both.\",\"type\":\"object\",\"properties\":{\"placement\":{\"description\":\"Its \
       stack runs on this \
       machine.\",\"type\":\"string\",\"enum\":[\"local\"]},\"path\":{\"description\":\"The \
       clone's \
       path.\",\"type\":\"string\"},\"present\":{\"description\":\"Whether the \
       directory exists. A registered root whose directory is gone is kept, \
       and says so.\",\"type\":\"boolean\"},\"current\":{\"description\":\"How \
       the control server's own directory selects it, when it does \
       \226\128\148 standing in it (cwd), or \
       XYNOLOG_ROOT.\",\"type\":\"string\",\"enum\":[\"cwd\",\"xynolog-root\"]},\"registered\":{\"description\":\"Whether \
       the registry (roots.json) records \
       it.\",\"type\":\"boolean\"},\"recorded\":{\"description\":\"Whether a \
       stack of it is recorded on this machine, whether or not any of its \
       containers run. status.snapshot says whether it \
       runs.\",\"type\":\"boolean\"},\"lastUsed\":{\"description\":\"When a \
       command last used it, in RFC 3339, as the registry records \
       it.\",\"type\":\"string\"},\"did\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/did\"},\"siteName\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/siteName\"},\"identityError\":{\"description\":\"Why \
       its identity could not be read from its clone, when it could \
       not.\",\"type\":\"string\"},\"config\":{\"description\":\"The Inference \
       document a start of it runs, as the registry records \
       it.\",\"type\":\"string\"},\"configs\":{\"description\":\"When its \
       directory is present: the Inference documents its clone has, as start \
       --config names \
       them.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"placement\",\"path\",\"present\",\"registered\",\"recorded\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LocalTarget.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LocalTarget.json\",\"title\":\"LocalTarget\",\"description\":\"A \
       local knowledge base, named explicitly: the operations that act on one \
       local stack and never resolve one for the caller (identity \
       administration, a service's \
       run).\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"Only \
       a local \
       stack.\",\"type\":\"string\",\"const\":\"local\"},\"root\":{\"description\":\"The \
       knowledge base's clone, by its \
       path.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"kind\",\"root\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LogRecord.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LogRecord.json\",\"title\":\"LogRecord\",\"description\":\"One \
       line one of a stack's services wrote. The launcher removes from it each \
       secret value the launcher generated or read; anything else the service \
       wrote is the client's to handle. The launcher keeps no \
       copy.\",\"type\":\"object\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"service\":{\"$ref\":\"https://xynolog.org/protocol/ServiceRole.json\",\"description\":\"The \
       role whose container wrote the \
       line.\"},\"stream\":{\"$ref\":\"https://xynolog.org/protocol/OutputStream.json\",\"description\":\"Which \
       of the container's streams the line was \
       on.\"},\"line\":{\"description\":\"The line, without its \
       newline.\",\"type\":\"string\"},\"receivedAt\":{\"description\":\"When \
       the launcher read the line, in RFC 3339 with its fraction: a \
       container's own lines carry the time it wrote them, if \
       any.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"requestId\",\"service\",\"stream\",\"line\",\"receivedAt\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LogsFollowParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LogsFollowParams.json\",\"title\":\"LogsFollowParams\",\"description\":\"logs.follow's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"Keep \
       to the local stacks, as --runtime \
       does.\"},\"service\":{\"description\":\"Just this service's container, \
       as --service names it. Absent: each Xynolog service the stack \
       runs.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LogsFollowResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LogsFollowResult.json\",\"title\":\"LogsFollowResult\",\"description\":\"A \
       follow whose every source ended on its own. A follow the client cancels \
       is answered with \
       control.cancelled.\",\"type\":\"object\",\"properties\":{\"services\":{\"description\":\"The \
       roles whose containers were \
       followed.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceRole.json\"}}},\"required\":[\"services\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/OutputStream.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/OutputStream.json\",\"title\":\"OutputStream\",\"description\":\"Which \
       of a container's streams a line was \
       on.\",\"type\":\"string\",\"enum\":[\"stdout\",\"stderr\"]}" );
    ( "https://xynolog.org/protocol/Progress.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Progress.json\",\"title\":\"Progress\",\"description\":\"One \
       line of what an operation is doing, as the command line would tell a \
       person, without colour. A secret value the launcher generated or read \
       never appears in \
       one.\",\"type\":\"object\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"kind\":{\"description\":\"What \
       the line is: narration (log, note), an outcome (ok, warn, fail), a \
       heading (banner, section), a timestamp (stamp), a runtime command about \
       to run (command), or text the operation printed \
       (output).\",\"type\":\"string\",\"enum\":[\"log\",\"note\",\"ok\",\"warn\",\"fail\",\"banner\",\"section\",\"stamp\",\"command\",\"output\"]},\"text\":{\"description\":\"The \
       line.\",\"type\":\"string\"}},\"required\":[\"requestId\",\"kind\",\"text\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RequestId.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RequestId.json\",\"title\":\"RequestId\",\"description\":\"The \
       request a notification is about: the JSON-RPC id its client gave it, as \
       the client gave \
       it.\",\"type\":[\"string\",\"integer\"],\"minimum\":-9007199254740991,\"maximum\":9007199254740991}"
    );
    ( "https://xynolog.org/protocol/Root.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Root.json\",\"title\":\"Root\",\"description\":\"One \
       knowledge base this machine knows: a local clone that is registered or \
       has a stack recorded here, or a codespace stack recorded here. \
       Registration, the directory, the stack and the forward are separate \
       facts, each stated as it is. Told apart by `placement`, a KbPlacement: \
       a local root names its clone's path, and a codespace root its \
       repository and \
       codespace.\",\"oneOf\":[{\"$ref\":\"https://xynolog.org/protocol/LocalRoot.json\"},{\"$ref\":\"https://xynolog.org/protocol/CodespaceRoot.json\"}],\"discriminator\":{\"propertyName\":\"placement\",\"mapping\":{\"local\":\"https://xynolog.org/protocol/LocalRoot.json\",\"codespace\":\"https://xynolog.org/protocol/CodespaceRoot.json\"}}}"
    );
    ( "https://xynolog.org/protocol/RootsForgetParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsForgetParams.json\",\"title\":\"RootsForgetParams\",\"description\":\"roots.forget's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"root\":{\"description\":\"The registered root to forget: its \
       path, or its basename when only one registered root has \
       it.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"apiVersion\",\"root\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RootsForgetResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsForgetResult.json\",\"title\":\"RootsForgetResult\",\"description\":\"A \
       forgotten registry row. Only the row is removed: no file of the clone, \
       and none of its persistent stack \
       state.\",\"type\":\"object\",\"properties\":{\"path\":{\"description\":\"The \
       forgotten root's \
       path.\",\"type\":\"string\"},\"directoryMissing\":{\"description\":\"Whether \
       its directory was already \
       gone.\",\"type\":\"boolean\"},\"persistentState\":{\"description\":\"The \
       key whose persistent stack state remains, when some does and no \
       surviving root shares its DID: xynolog clean --root <key> removes \
       it.\",\"type\":\"string\"}},\"required\":[\"path\",\"directoryMissing\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RootsInitParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsInitParams.json\",\"title\":\"RootsInitParams\",\"description\":\"roots.init's \
       params: the local directory, permanent identity, and optional \
       configuration inputs xynolog init \
       takes.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\"},\"path\":{\"description\":\"Existing \
       local directory in which to create the knowledge \
       base.\",\"type\":\"string\",\"minLength\":1},\"domain\":{\"description\":\"The \
       permanent did:web domain, in colon-path form, such as \
       owner.github.io:repo, spelled as its DID spells it \
       (definitions/schemas/components/schemas/kb_did.ml).\",\"type\":\"string\",\"pattern\":\"^(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)*$\"},\"name\":{\"description\":\"Project \
       name. Absent: the directory \
       basename.\",\"type\":\"string\",\"minLength\":1},\"siteName\":{\"description\":\"Human-readable \
       site name. Absent: the project \
       name.\",\"type\":\"string\",\"minLength\":1},\"inference\":{\"description\":\"Inference \
       provider for the generated local stack \
       documents.\",\"type\":\"string\",\"enum\":[\"anthropic\",\"ollama\"]},\"model\":{\"description\":\"The \
       primary model bound to roles and \
       jobs.\",\"type\":\"string\",\"minLength\":1},\"modelLight\":{\"description\":\"A \
       light model example emitted in the generated \
       config.\",\"type\":\"string\",\"minLength\":1},\"embedding\":{\"description\":\"Ollama \
       embedding model name, without the ollama: \
       prefix.\",\"type\":\"string\",\"minLength\":1},\"configName\":{\"description\":\"Inference \
       document name. Absent: the provider \
       name.\",\"type\":\"string\",\"minLength\":1},\"anthropicEndpoint\":{\"description\":\"Anthropic \
       API base \
       URL.\",\"type\":\"string\",\"minLength\":1},\"ollamaBase\":{\"description\":\"Local \
       Ollama API base \
       URL.\",\"type\":\"string\",\"minLength\":1},\"ollamaRegistry\":{\"description\":\"Ollama \
       registry base \
       URL.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"apiVersion\",\"path\",\"domain\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RootsInitResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsInitResult.json\",\"title\":\"RootsInitResult\",\"description\":\"The \
       local directory where xynolog init created and registered the knowledge \
       base.\",\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\",\"minLength\":1}},\"required\":[\"path\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RootsListParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsListParams.json\",\"title\":\"RootsListParams\",\"description\":\"roots.list's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/RootsListResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsListResult.json\",\"title\":\"RootsListResult\",\"description\":\"Every \
       knowledge base this machine knows, as xynolog roots lists them: the \
       local roots first, then the codespace \
       stacks.\",\"type\":\"object\",\"properties\":{\"roots\":{\"description\":\"Each \
       root.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/Root.json\"}},\"warnings\":{\"description\":\"What \
       xynolog roots warns of without failing: an invalid XYNOLOG_ROOT, a \
       clone whose project file is \
       refused.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"roots\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RunInstance.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RunInstance.json\",\"title\":\"RunInstance\",\"description\":\"A \
       run's instance, by the name its caller gave it: unique among the \
       target's instances that run on this machine. A second dispatcher beside \
       the first is another instance. The launcher names the instance's \
       container from the target's key and this \
       name.\",\"type\":\"string\",\"pattern\":\"^[a-z0-9]+(-[a-z0-9]+)*$\"}" );
    ( "https://xynolog.org/protocol/RunService.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RunService.json\",\"title\":\"RunService\",\"description\":\"One \
       of a knowledge base's own services, which service.run runs: the seven \
       Xynolog services, as definitions/tables/service_telemetry/telemetry.ml \
       names them. The compiler holds the two lists to each \
       other.\",\"type\":\"string\",\"enum\":[\"archivist\",\"dispatcher\",\"gateway\",\"librarian\",\"smelter\",\"weaver\",\"worker\"]}"
    );
    ( "https://xynolog.org/protocol/Runtime.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Runtime.json\",\"title\":\"Runtime\",\"description\":\"A \
       container runtime the launcher drives, as --runtime names it: Apple \
       container, Podman or Docker, listed in the order the launcher prefers \
       them when nothing chooses one, which is the order runtimes.status \
       answers them \
       in.\",\"type\":\"string\",\"enum\":[\"container\",\"podman\",\"docker\"]}"
    );
    ( "https://xynolog.org/protocol/RuntimeStartParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RuntimeStartParams.json\",\"title\":\"RuntimeStartParams\",\"description\":\"runtime.start's \
       params: what xynolog runtime start \
       takes.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to \
       start.\"}},\"required\":[\"apiVersion\",\"runtime\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RuntimeStartResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RuntimeStartResult.json\",\"title\":\"RuntimeStartResult\",\"description\":\"runtime.start's \
       result: the runtime, which answers. A runtime that answered already is \
       answered at \
       once.\",\"type\":\"object\",\"properties\":{\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\"}},\"required\":[\"runtime\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RuntimeState.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RuntimeState.json\",\"title\":\"RuntimeState\",\"description\":\"One \
       container runtime the launcher drives: whether this machine has it, and \
       whether it \
       answers.\",\"type\":\"object\",\"properties\":{\"name\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\"},\"found\":{\"description\":\"Whether \
       it is on the launcher's \
       PATH.\",\"type\":\"boolean\"},\"verdict\":{\"$ref\":\"https://xynolog.org/protocol/RuntimeVerdict.json\"}},\"required\":[\"name\",\"found\",\"verdict\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RuntimeVerdict.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RuntimeVerdict.json\",\"title\":\"RuntimeVerdict\",\"description\":\"Whether \
       a container runtime answers the launcher's check of it: answers: the \
       check succeeded. refuses: the check ran and failed: the runtime's \
       service or daemon is not running. no-verdict: the check did not end \
       within its bound, or could not be run, as for a runtime this machine \
       does not \
       have.\",\"type\":\"string\",\"enum\":[\"answers\",\"refuses\",\"no-verdict\"]}"
    );
    ( "https://xynolog.org/protocol/RuntimesStatusParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RuntimesStatusParams.json\",\"title\":\"RuntimesStatusParams\",\"description\":\"runtimes.status's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/RuntimesStatusResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RuntimesStatusResult.json\",\"title\":\"RuntimesStatusResult\",\"description\":\"The \
       container runtimes the launcher drives, whether each answers, and which \
       one a start that names none would \
       use.\",\"type\":\"object\",\"properties\":{\"runtimes\":{\"description\":\"Each \
       container runtime it drives, in the order it prefers them: whether this \
       machine has it, and whether it \
       answers.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/RuntimeState.json\"}},\"preference\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       machine's saved choice: xynolog settings runtime. Absent when none is \
       saved.\"},\"chosen\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       runtime a start that names none uses for a knowledge base whose record \
       names none, and for a service several knowledge bases share when no \
       knowledge base's start starts it: the preference, else the first of \
       runtimes this machine has. Absent when there is \
       none.\"}},\"required\":[\"runtimes\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/ServiceContainer.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceContainer.json\",\"title\":\"ServiceContainer\",\"description\":\"The \
       container a service runs in, as the launcher recorded it when it \
       started it: not as the stack's documents describe it now, which may \
       have changed since. These four members are all that is said of it. The \
       launcher passes secrets in a container's environment, so no answer \
       holds its environment, its mounts or its \
       arguments.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
       container's name, as its runtime lists \
       it.\",\"type\":\"string\",\"minLength\":1},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\",\"description\":\"The \
       image it was started from, with its digest when the launcher was given \
       one or verified \
       one.\"},\"memory\":{\"$ref\":\"https://xynolog.org/protocol/MemoryLimit.json\",\"description\":\"The \
       most memory it may use.\"},\"startedAt\":{\"description\":\"When the \
       launcher recorded its \
       start.\",\"type\":\"string\",\"format\":\"date-time\"}},\"required\":[\"name\",\"image\",\"memory\",\"startedAt\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceGroup.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceGroup.json\",\"title\":\"ServiceGroup\",\"description\":\"A \
       group of services, as xynolog status reports them and --group names \
       them: a knowledge base's record and its index, the issuer that signs \
       its accounts in, the knowledge workers that do its jobs, the providers \
       of its models, and the telemetry that watches them \
       all.\",\"type\":\"string\",\"enum\":[\"record\",\"index\",\"issuer\",\"knowledge-workers\",\"providers\",\"telemetry\"]}"
    );
    ( "https://xynolog.org/protocol/ServiceHostParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceHostParams.json\",\"title\":\"ServiceHostParams\",\"description\":\"service.host's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the machine's \
       (runtimes.status's \
       chosen).\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceHostResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceHostResult.json\",\"title\":\"ServiceHostResult\",\"description\":\"Where \
       this machine and a run's instance meet, under a runtime: the address \
       the launcher publishes an instance's ports on, and the address the \
       instance reaches this machine's listeners at. A caller writes it into a \
       document before the \
       run.\",\"type\":\"object\",\"properties\":{\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\"},\"address\":{\"description\":\"The \
       host address: an IP address or a host name, as the launcher's own stack \
       dials it under this \
       runtime.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"runtime\",\"address\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceOutput.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceOutput.json\",\"title\":\"ServiceOutput\",\"description\":\"notifications/serviceOutput: \
       one line a run's instance wrote, from its start, every line, in the \
       order of its stream, as the instance wrote it. The launcher gives an \
       instance none of its own secrets (R2), and keeps no \
       copy.\",\"type\":\"object\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"stream\":{\"$ref\":\"https://xynolog.org/protocol/OutputStream.json\"},\"line\":{\"description\":\"The \
       line, without its \
       newline.\",\"type\":\"string\"}},\"required\":[\"requestId\",\"instance\",\"stream\",\"line\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceRole.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceRole.json\",\"title\":\"ServiceRole\",\"description\":\"One \
       service of a stack, as xynolog status names it: its role, whatever \
       product fills it. Each is in one ServiceGroup, as \
       definitions/tables/control/service_groups.ml states, and these are in \
       that table's order. The compiler holds the two to each other, and \
       RunService's to \
       these.\",\"type\":\"string\",\"enum\":[\"gateway\",\"archivist\",\"dispatcher\",\"messaging\",\"librarian\",\"smelter\",\"weaver\",\"graph\",\"vectors\",\"identity\",\"identity-store\",\"worker\",\"inference\",\"embedding\",\"collector\",\"traces\",\"metrics\"]}"
    );
    ( "https://xynolog.org/protocol/ServiceRunParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceRunParams.json\",\"title\":\"ServiceRunParams\",\"description\":\"service.run's \
       params: one instance of one of a knowledge base's own services, run \
       once from the image the target's stack documents name, unsupervised, on \
       the caller's document, arguments and environment. \
       contract/LAUNCHER-CONTROL.md, \
       R1-R8.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/LocalTarget.json\",\"description\":\"The \
       knowledge base whose stack documents name the service's image, and \
       whose stack the instance belongs to: stack.stop of it removes the \
       instance \
       too.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the one the \
       stack's record names, else the first installed \
       one.\"},\"service\":{\"$ref\":\"https://xynolog.org/protocol/RunService.json\",\"description\":\"The \
       service whose image \
       runs.\"},\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"document\":{\"description\":\"The \
       configuration document's text, written as it is, at the path the \
       image's own arguments name: it need not be JSON. Absent: no file is at \
       that path.\",\"type\":\"string\"},\"args\":{\"description\":\"The \
       arguments the image's program is given in place of the image's own \
       (--config and the document's path). Absent: the image's \
       own.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"environment\":{\"description\":\"Every \
       variable the instance is given beside the image's own, by name: nothing \
       of the launcher's is added (R2). Empty: \
       none.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"}},\"mounts\":{\"description\":\"Directories \
       of this machine, each mounted read-write at its own path, so that a \
       path the document names is the same inside the instance and out (R4). \
       Empty: \
       none.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"pattern\":\"^/\"}},\"pathFirst\":{\"description\":\"Directories \
       put before the image's PATH, in order, each mounted at its own path. \
       Empty: the image's PATH as it \
       is.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"pattern\":\"^/\"}},\"ports\":{\"description\":\"The \
       ports the instance listens on, each published at the same number on the \
       host address (R3). Empty: \
       none.\",\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}},\"required\":[\"apiVersion\",\"target\",\"service\",\"instance\",\"environment\",\"mounts\",\"pathFirst\",\"ports\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceRunResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceRunResult.json\",\"title\":\"ServiceRunResult\",\"description\":\"A \
       run that ended: its instance exited. Sent once the instance's container \
       has exited, after all of its \
       output.\",\"type\":\"object\",\"properties\":{\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"exitCode\":{\"description\":\"The \
       instance's exit status: the service's own, since nothing supervises it \
       (R1). An instance a signal ended exits with 128 and the signal's \
       number: 143 for SIGTERM, 137 for \
       SIGKILL.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"ranMs\":{\"description\":\"Milliseconds \
       from its container's start to its \
       exit.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"instance\",\"exitCode\",\"ranMs\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceSignalParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceSignalParams.json\",\"title\":\"ServiceSignalParams\",\"description\":\"service.signal's \
       params: a signal for a run's \
       instance.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/LocalTarget.json\",\"description\":\"The \
       knowledge base whose stack documents name the service's image, and \
       whose stack the instance belongs to: stack.stop of it removes the \
       instance \
       too.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the one the \
       stack's record names, else the first installed \
       one.\"},\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"signal\":{\"description\":\"term: \
       SIGTERM, and SIGKILL 15 seconds later if it has not exited. kill: \
       SIGKILL, so nothing it would settle on the way out is \
       settled.\",\"type\":\"string\",\"enum\":[\"term\",\"kill\"]}},\"required\":[\"apiVersion\",\"target\",\"instance\",\"signal\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceSignalResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceSignalResult.json\",\"title\":\"ServiceSignalResult\",\"description\":\"A \
       signal sent, or not needed. The instance's exit is its run's answer, \
       not this \
       one.\",\"type\":\"object\",\"properties\":{\"delivered\":{\"description\":\"Whether \
       the instance still ran when the signal came. false: it has exited, and \
       its run's answer is on its way; nothing was \
       sent.\",\"type\":\"boolean\"}},\"required\":[\"delivered\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceStarted.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceStarted.json\",\"title\":\"ServiceStarted\",\"description\":\"notifications/serviceStarted: \
       a run's instance is running. Sent once, before any of its \
       output.\",\"type\":\"object\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"container\":{\"description\":\"The \
       runtime's name for the instance's \
       container.\",\"type\":\"string\",\"minLength\":1},\"documentPath\":{\"description\":\"Where \
       the instance reads its document: the path the image's own arguments \
       name. Present when the run gave a \
       document.\",\"type\":\"string\",\"pattern\":\"^/\"},\"address\":{\"description\":\"The \
       host address the instance's ports are published on, as service.host \
       names it for the run's \
       runtime.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"requestId\",\"instance\",\"container\",\"address\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceStatus.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceStatus.json\",\"title\":\"ServiceStatus\",\"description\":\"One \
       service, as xynolog status reads it: where it runs, its state, and \
       whether it answers. Nothing is reported that the launcher did not \
       observe: an endpoint is named only when the stack's record or the \
       descriptor names one, and a page to open only when the service \
       answers.\",\"type\":\"object\",\"properties\":{\"role\":{\"$ref\":\"https://xynolog.org/protocol/ServiceRole.json\",\"description\":\"The \
       service, as xynolog status names \
       it.\"},\"group\":{\"$ref\":\"https://xynolog.org/protocol/ServiceGroup.json\",\"description\":\"The \
       group it belongs to: its role's, as \
       definitions/tables/control/service_groups.ml states \
       it.\"},\"product\":{\"description\":\"The product its driver names \
       (Neo4j, Keycloak), when its record names a \
       driver.\",\"type\":\"string\"},\"runsOn\":{\"description\":\"Where it \
       runs: the runtime its container runs under, external (somebody else \
       runs it), or host (a process on this machine). Absent when nothing runs \
       it.\",\"type\":\"string\"},\"state\":{\"description\":\"running: its \
       container runs. stopped: its container exists and does not run \
       (containerState says how). reachable, unreachable: somebody else runs \
       it, and its endpoint answers or does not. absent: there is no container \
       of it. not-configured: the stack's documents ask for none. unknown: the \
       runtime that would run it did not answer, so nothing of it was \
       inspected.\",\"type\":\"string\",\"enum\":[\"running\",\"stopped\",\"reachable\",\"unreachable\",\"absent\",\"not-configured\",\"unknown\"]},\"containerState\":{\"description\":\"The \
       runtime's own word for a container that is not running (exited, \
       created).\",\"type\":\"string\"},\"container\":{\"$ref\":\"https://xynolog.org/protocol/ServiceContainer.json\",\"description\":\"The \
       container it runs in, when state is running or stopped and the launcher \
       recorded all of this when it started it. Absent where there is no \
       container to describe: somebody else runs the service, a process on \
       this machine does, its container is gone or was never asked for, or the \
       runtime did not answer.\"},\"healthy\":{\"description\":\"Whether its \
       health endpoint \
       answers.\",\"type\":\"boolean\"},\"counted\":{\"description\":\"Whether \
       its health counts toward its knowledge base's: a service the documents \
       ask for none of, and a telemetry backend --no-observe leaves out, do \
       not.\",\"type\":\"boolean\"},\"probe\":{\"description\":\"The endpoint \
       the launcher asks its health of: an http URL, or \
       tcp://host:port.\",\"type\":\"string\"},\"page\":{\"description\":\"The \
       page a person opens: the interfaces of Neo4j, Qdrant, Jaeger and \
       Prometheus, the collector's metrics readout. Present only when the \
       service answers. The collector's OTLP receiver is never one. It carries \
       no secret: a page that asks for a password or a key asks the \
       person.\",\"type\":\"string\"},\"realm\":{\"description\":\"For the \
       issuer the knowledge base signs in at, when it is the machine's: its \
       realm there.\",\"type\":\"string\"},\"serves\":{\"description\":\"For a \
       service several knowledge bases share: the name of each it serves, as \
       knowledgeBases names \
       them.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"role\",\"group\",\"state\",\"healthy\",\"counted\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Session.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Session.json\",\"title\":\"Session\",\"description\":\"The \
       launcher's own stored sign-in for a stack (xynolog login), never \
       Desktop's. No token is in \
       it.\",\"type\":\"object\",\"properties\":{\"state\":{\"description\":\"valid: \
       the stack's gateway accepts the stored token. expired: it refuses it (a \
       refresh, or xynolog login, renews it). unverified: the stack did not \
       answer. none: nothing is \
       stored.\",\"type\":\"string\",\"enum\":[\"valid\",\"expired\",\"unverified\",\"none\"]},\"email\":{\"description\":\"The \
       email the session was signed in as, when the store records \
       one.\",\"type\":\"string\"}},\"required\":[\"state\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Setting.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Setting.json\",\"title\":\"Setting\",\"description\":\"One \
       setting the launcher keeps, as xynolog settings shows \
       it.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"Its \
       name, as xynolog settings takes \
       it.\",\"type\":\"string\"},\"default\":{\"description\":\"Whether this \
       is the machine-wide form of a knowledge-base setting (secret-store \
       --default).\",\"type\":\"boolean\"},\"appliesTo\":{\"description\":\"What \
       it applies to: every knowledge base on this machine, or \
       one.\",\"type\":\"string\",\"enum\":[\"machine\",\"knowledge-base\"]},\"values\":{\"description\":\"The \
       values in effect, one per line xynolog settings \
       shows.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/SettingLine.json\"}},\"settable\":{\"description\":\"Whether \
       settings.set and settings.unset change \
       it.\",\"type\":\"boolean\"},\"changedBy\":{\"description\":\"For one \
       they do not: how it is changed \
       instead.\",\"type\":\"string\"}},\"required\":[\"name\",\"default\",\"appliesTo\",\"values\",\"settable\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingLine.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingLine.json\",\"title\":\"SettingLine\",\"description\":\"One \
       value of a setting, and where it came from, as xynolog settings shows \
       it. A secret's value is never one: a secret setting shows where the \
       value is \
       kept.\",\"type\":\"object\",\"properties\":{\"value\":{\"description\":\"The \
       value in \
       effect.\",\"type\":\"string\"},\"source\":{\"description\":\"Where it \
       came from: a record, a document, the \
       default.\",\"type\":\"string\"}},\"required\":[\"value\",\"source\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsGetParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsGetParams.json\",\"title\":\"SettingsGetParams\",\"description\":\"settings.get's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"name\":{\"description\":\"The setting, as xynolog settings \
       names \
       it.\",\"type\":\"string\",\"minLength\":1},\"default\":{\"description\":\"The \
       machine-wide form of a knowledge-base setting: \
       --default.\",\"type\":\"boolean\"},\"root\":{\"description\":\"A \
       knowledge base's clone, by path or by the basename of a registered \
       root, as --root takes it. Absent: the clone the control server was \
       started \
       in.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"apiVersion\",\"name\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsListParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsListParams.json\",\"title\":\"SettingsListParams\",\"description\":\"settings.list's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"root\":{\"description\":\"A knowledge base's clone, by path or \
       by the basename of a registered root, as --root takes it. Absent: the \
       clone the control server was started \
       in.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsListResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsListResult.json\",\"title\":\"SettingsListResult\",\"description\":\"Every \
       setting the launcher keeps: the machine's, then the knowledge \
       base's.\",\"type\":\"object\",\"properties\":{\"root\":{\"description\":\"The \
       knowledge base whose settings are listed, when one \
       resolved.\",\"type\":\"string\"},\"unresolved\":{\"description\":\"Why \
       no knowledge base resolved, when none did: its settings are not \
       listed.\",\"type\":\"string\"},\"settings\":{\"description\":\"Each \
       setting.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/Setting.json\"}}},\"required\":[\"settings\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsPathParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsPathParams.json\",\"title\":\"SettingsPathParams\",\"description\":\"settings.path's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"document\":{\"description\":\"Whose document: the worker's, \
       the issuer's or the vector \
       store's.\",\"type\":\"string\",\"enum\":[\"worker\",\"issuer\",\"vectors\"]}},\"required\":[\"apiVersion\",\"document\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsPathResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsPathResult.json\",\"title\":\"SettingsPathResult\",\"description\":\"Where \
       a machine document is. When there is none, it is written from the \
       launcher's catalog first, as a start writes it; one that does not hold \
       is refused, as a start refuses \
       it.\",\"type\":\"object\",\"properties\":{\"path\":{\"description\":\"The \
       document's \
       path.\",\"type\":\"string\"}},\"required\":[\"path\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsSetParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsSetParams.json\",\"title\":\"SettingsSetParams\",\"description\":\"settings.set's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"name\":{\"description\":\"The setting, as xynolog settings \
       names \
       it.\",\"type\":\"string\",\"minLength\":1},\"default\":{\"description\":\"The \
       machine-wide form of a knowledge-base setting: \
       --default.\",\"type\":\"boolean\"},\"root\":{\"description\":\"A \
       knowledge base's clone, by path or by the basename of a registered \
       root, as --root takes it. Absent: the clone the control server was \
       started \
       in.\",\"type\":\"string\",\"minLength\":1},\"value\":{\"description\":\"The \
       value, checked as a start would check \
       it.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"apiVersion\",\"name\",\"value\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsUnsetParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsUnsetParams.json\",\"title\":\"SettingsUnsetParams\",\"description\":\"settings.unset's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"name\":{\"description\":\"The setting, as xynolog settings \
       names \
       it.\",\"type\":\"string\",\"minLength\":1},\"default\":{\"description\":\"The \
       machine-wide form of a knowledge-base setting: \
       --default.\",\"type\":\"boolean\"},\"root\":{\"description\":\"A \
       knowledge base's clone, by path or by the basename of a registered \
       root, as --root takes it. Absent: the clone the control server was \
       started \
       in.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"apiVersion\",\"name\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackStartParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackStartParams.json\",\"title\":\"StackStartParams\",\"description\":\"stack.start's \
       params: what xynolog start takes, but its help and its narration \
       switches.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it; a start that succeeds \
       saves it as the machine's choice. Absent: the one the stack's record \
       names, else runtimes.status's \
       chosen.\"},\"config\":{\"description\":\"The Inference document to run, \
       as --config names it. Absent: the knowledge base's recorded preference, \
       else the \
       default.\",\"type\":\"string\",\"minLength\":1},\"service\":{\"description\":\"Just \
       this one service, as --service names \
       it.\",\"type\":\"string\",\"minLength\":1},\"group\":{\"$ref\":\"https://xynolog.org/protocol/ServiceGroup.json\",\"description\":\"Just \
       this one group of services, as --group names \
       it.\"},\"codespaceName\":{\"description\":\"For a codespace target: \
       which of the repository's codespaces, as --codespace names \
       it.\",\"type\":\"string\",\"minLength\":1},\"machine\":{\"description\":\"For \
       a codespace target being created: its VM class, as --machine names \
       it.\",\"type\":\"string\",\"minLength\":1},\"idleTimeout\":{\"description\":\"For \
       a codespace target being created: inactivity before it stops, as \
       --idle-timeout takes \
       it.\",\"type\":\"string\",\"minLength\":1},\"retentionPeriod\":{\"description\":\"For \
       a codespace target being created: how long a stopped codespace is kept, \
       as --retention-period takes \
       it.\",\"type\":\"string\",\"minLength\":1},\"observe\":{\"description\":\"Whether \
       to start the telemetry backends, Jaeger and Prometheus. false is \
       --no-observe. Absent: \
       true.\",\"type\":\"boolean\"},\"ollamaCache\":{\"description\":\"Where \
       a started Ollama keeps its models, as --ollama-cache names it. Absent: \
       the host's ~/.ollama when there is one, else the named volume \
       \226\128\148 what the command line's prompt does when nobody answers \
       it.\",\"type\":\"string\",\"enum\":[\"host\",\"volume\"]},\"dryRun\":{\"description\":\"Whether \
       to run nothing, and report each runtime command a start would run as a \
       command progress \
       line.\",\"type\":\"boolean\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackStartResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackStartResult.json\",\"title\":\"StackStartResult\",\"description\":\"A \
       start that ran to its end: the stack as status reads it afterwards. A \
       start that failed is an error, whatever it started before it did; its \
       progress lines say what it \
       did.\",\"type\":\"object\",\"properties\":{\"dryRun\":{\"description\":\"Whether \
       the start ran \
       nothing.\",\"type\":\"boolean\"},\"knowledgeBase\":{\"$ref\":\"https://xynolog.org/protocol/KnowledgeBaseStatus.json\",\"description\":\"The \
       started knowledge base's stack, as status reads it after the start. \
       Absent from a dry run, and from a start of services no knowledge base \
       owns.\"},\"shared\":{\"description\":\"The shared services, as status \
       reads them after the start. Absent from a dry \
       run.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceStatus.json\"}}},\"required\":[\"dryRun\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackStopParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackStopParams.json\",\"title\":\"StackStopParams\",\"description\":\"stack.stop's \
       params: what xynolog stop takes, but its \
       help.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the one the \
       stack's record names, else every installed \
       one.\"},\"service\":{\"description\":\"Just this one service, as \
       --service names \
       it.\",\"type\":\"string\",\"minLength\":1},\"group\":{\"$ref\":\"https://xynolog.org/protocol/ServiceGroup.json\",\"description\":\"Just \
       this one group of services, as --group names \
       it.\"},\"delete\":{\"description\":\"For a codespace target: destroy \
       the codespace, state and all, and forget its record. The command line's \
       --delete. Refused without \
       deleteConfirmed.\",\"type\":\"boolean\"},\"deleteConfirmed\":{\"description\":\"That \
       the person confirmed the deletion: delete is refused with \
       control.confirmation-required without \
       it.\",\"type\":\"boolean\"},\"dryRun\":{\"description\":\"Whether to \
       stop nothing, and report each runtime command a stop would run as a \
       command progress \
       line.\",\"type\":\"boolean\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackStopResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackStopResult.json\",\"title\":\"StackStopResult\",\"description\":\"A \
       stop that ran to its end: what status reads afterwards. A stop that \
       failed is an \
       error.\",\"type\":\"object\",\"properties\":{\"dryRun\":{\"description\":\"Whether \
       the stop stopped \
       nothing.\",\"type\":\"boolean\"},\"knowledgeBases\":{\"description\":\"The \
       knowledge bases still recorded, as status reads them after the stop. \
       Absent from a dry \
       run.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/KnowledgeBaseStatus.json\"}},\"shared\":{\"description\":\"The \
       shared services, as status reads them after the stop. Absent from a dry \
       run.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceStatus.json\"}}},\"required\":[\"dryRun\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StatusSnapshotParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StatusSnapshotParams.json\",\"title\":\"StatusSnapshotParams\",\"description\":\"status.snapshot's \
       params.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the one the \
       stack's record names, else every installed \
       one.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StatusSnapshotResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StatusSnapshotResult.json\",\"title\":\"StatusSnapshotResult\",\"description\":\"What \
       xynolog status reports: each knowledge base with its own services, and \
       each service the knowledge bases share, once, with the knowledge bases \
       it \
       serves.\",\"type\":\"object\",\"properties\":{\"knowledgeBases\":{\"description\":\"The \
       target's stack; with no target, the stack of the knowledge base the \
       control server stands in, else every recorded \
       one.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/KnowledgeBaseStatus.json\"}},\"shared\":{\"description\":\"The \
       services every knowledge base shares, group by group, and those the \
       machine serves for the knowledge bases that name \
       them.\",\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceStatus.json\"}}},\"required\":[\"knowledgeBases\",\"shared\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Target.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Target.json\",\"title\":\"Target\",\"description\":\"Which \
       knowledge base an operation acts on: a local clone's stack, or a \
       codespace's. The launcher resolves it as the command line resolves \
       --root and --repo, and refuses a choice it would have to \
       guess.\",\"type\":\"object\",\"properties\":{\"kind\":{\"$ref\":\"https://xynolog.org/protocol/KbPlacement.json\",\"description\":\"Where \
       the stack runs: on this machine (local), or on a GitHub codespace whose \
       knowledge base is forwarded here \
       (codespace).\"},\"root\":{\"description\":\"For a local target: the \
       knowledge base's clone, by path or by the basename of a registered \
       root, as --root takes it. Absent: the local stack the command line \
       chooses with --runtime, standing where the control server was \
       started.\",\"type\":\"string\",\"minLength\":1},\"repo\":{\"description\":\"For \
       a codespace target: the GitHub repository, as --repo takes \
       it.\",\"type\":\"string\",\"pattern\":\"^[^/\\\\s]+/[^/\\\\s]+$\"}},\"required\":[\"kind\"],\"additionalProperties\":false,\"oneOf\":[{\"properties\":{\"kind\":{\"const\":\"local\"}},\"not\":{\"required\":[\"repo\"]}},{\"properties\":{\"kind\":{\"const\":\"codespace\"}},\"required\":[\"repo\"],\"not\":{\"required\":[\"root\"]}}]}"
    );
    ( "https://xynolog.org/protocol/UserAction.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/UserAction.json\",\"title\":\"UserAction\",\"description\":\"A \
       sign-in waits for a person: open the verification page and enter the \
       code. The code is sent here and nowhere else \226\128\148 in no \
       progress line, no log record and no \
       diagnostic.\",\"type\":\"object\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"verificationUri\":{\"description\":\"The \
       page where the person enters the \
       code.\",\"type\":\"string\"},\"verificationUriComplete\":{\"description\":\"The \
       page with the code already in it, when the issuer offers \
       one.\",\"type\":\"string\"},\"userCode\":{\"description\":\"The code \
       the person \
       enters.\",\"type\":\"string\"},\"expiresInSeconds\":{\"description\":\"How \
       long the code is good for, from when it was \
       issued.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"requestId\",\"verificationUri\",\"userCode\",\"expiresInSeconds\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/WorkloadStatus.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/WorkloadStatus.json\",\"title\":\"WorkloadStatus\",\"description\":\"A \
       knowledge base's operational readings from Collector metrics. \
       Request-tracking occupancy and queue depth are current gauges; \
       completed and failed are worker counters since that worker process \
       started. Missing readings are unknown, never \
       zero.\",\"type\":\"object\",\"properties\":{\"ledger\":{\"description\":\"The \
       Gateway's request tracking: correlation IDs it currently holds so \
       replies can be routed to the app client that sent each request, and the \
       tracking \
       capacity.\",\"type\":\"object\",\"properties\":{\"claims\":{\"description\":\"Number \
       of request IDs currently held to route replies to their requesting app \
       clients. Includes requests still waiting for a reply and recently \
       answered requests still within the tracking \
       window.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"capacity\":{\"description\":\"The \
       maximum number of IDs held in this Gateway's local tracking \
       projection.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"claims\",\"capacity\"],\"additionalProperties\":false},\"queue\":{\"description\":\"Current \
       Dispatcher depth and, when the worker has emitted counters, completed \
       and failed work since worker start. These are different measurements \
       and time \
       windows.\",\"type\":\"object\",\"properties\":{\"pending\":{\"description\":\"Jobs \
       currently waiting for a \
       worker.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"running\":{\"description\":\"Jobs \
       currently claimed by \
       workers.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completed\":{\"description\":\"Jobs \
       completed since worker \
       start.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"failed\":{\"description\":\"Jobs \
       finally failed since worker \
       start.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"pending\",\"running\"],\"additionalProperties\":false}},\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Image.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Image.json\",\"title\":\"Image\",\"description\":\"The \
       container image a service runs, as a registry names it: \
       `ghcr.io/xynolog/xynolog-gateway:26.12.0`.\",\"type\":\"string\",\"minLength\":1}"
    );
    ( "https://xynolog.org/protocol/MemoryLimit.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/MemoryLimit.json\",\"title\":\"MemoryLimit\",\"description\":\"The \
       memory ceiling: a whole number of gigabytes or megabytes, `8G` or \
       `512M`.\",\"type\":\"string\",\"pattern\":\"^[1-9][0-9]*[GM]$\"}" );
  ]
[@@ocaml.doc
  "The text of every schema a control message is read against, and of every \
   schema those refer to, by its $id."]

let stack_schemas : (string * string) list =
  [
    ( "https://xynolog.org/protocol/ArchivistEngines.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ArchivistEngines.json\",\"description\":\"The \
       engine for each job and each Librarian actor, behind `browse:engines`: \
       a provider and a model, and no credential. It is the knowledge base's \
       Inference document's `engines` as they stand, with no fallback, so a \
       job or an actor absent here has no \
       engine.\",\"type\":\"object\",\"properties\":{\"jobs\":{\"description\":\"The \
       engine each job is done with when software does it, keyed as a job \
       description is: by `jobType`, for `mark` by motivation, and for `yield` \
       by what is \
       yielded.\",\"type\":\"object\",\"properties\":{\"mark\":{\"description\":\"The \
       engine for `mark` jobs of each \
       motivation.\",\"type\":\"object\",\"properties\":{\"highlighting\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"commenting\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"assessing\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"linking\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"tagging\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"}},\"additionalProperties\":false},\"yield\":{\"description\":\"The \
       engine for `yield` jobs of each thing a model \
       yields.\",\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"}},\"additionalProperties\":false}},\"additionalProperties\":false},\"actors\":{\"description\":\"The \
       engine each Librarian actor that calls a model \
       asks.\",\"type\":\"object\",\"properties\":{\"gatherer\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"matcher\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"}},\"additionalProperties\":false}},\"required\":[\"jobs\",\"actors\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Engine.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Engine.json\",\"description\":\"An \
       engine: an inference provider and a model, which software does a job or \
       an actor's step with. An engine is not a principal: the principal that \
       used one names it on each write it produced with it (`instrument`). A \
       person who does a job uses \
       none.\",\"type\":\"object\",\"properties\":{\"provider\":{\"$ref\":\"https://xynolog.org/protocol/InferenceProvider.json\"},\"model\":{\"description\":\"The \
       model identifier, as the provider names \
       it.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"provider\",\"model\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/InferenceProvider.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/InferenceProvider.json\",\"description\":\"The \
       inference provider: who serves the model. `anthropic`, `google`, \
       `openai` and `together` are those companies' own APIs. `llamacpp`, \
       `ollama` and `vllm` are servers a deployment runs or reaches, each \
       named for the server's software. Which of them take a key, and what \
       each is called, is definitions/tables/inference/provider_keys.ml's to \
       say.\",\"type\":\"string\",\"enum\":[\"anthropic\",\"google\",\"llamacpp\",\"ollama\",\"openai\",\"together\",\"vllm\"]}"
    );
    ( "https://xynolog.org/protocol/LogLevel.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LogLevel.json\",\"description\":\"How \
       much a service logs: the least severe level it writes, from error, the \
       most severe, to \
       debug.\",\"type\":\"string\",\"enum\":[\"error\",\"warn\",\"info\",\"http\",\"debug\"]}"
    );
    ( "https://xynolog.org/protocol/Neo4jUri.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Neo4jUri.json\",\"description\":\"Where \
       a Neo4j listens, and how it is reached: the scheme picks the \
       connection. `bolt://` is Bolt (`bolt://host:7687`); `bolt+s://` is Bolt \
       encrypted, with the server's certificate verified. There is no \
       `bolt+ssc://`: a server's certificate is verified or the connection is \
       refused, since encryption to a server nobody verified proves nothing \
       about who answers. A private certificate authority is trusted through \
       the system certificates of the container that connects. `http://` or \
       `https://` is the server's Query API (`http://host:7474`). A service \
       that speaks Bolt only refuses an HTTP address when it \
       starts.\",\"type\":\"string\",\"pattern\":\"^(bolt|bolt\\\\+s|http|https)://\\\\S+$\"}"
    );
    ( "https://xynolog.org/protocol/ProjectConfig.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ProjectConfig.json\",\"title\":\"ProjectConfig\",\"description\":\"A \
       knowledge base's committed `.xynolog/config.yaml`: its name, whether \
       its changes are staged in git, and its permanent identity. A \
       deployment's documents never restate any of \
       it.\",\"type\":\"object\",\"properties\":{\"project\":{\"description\":\"The \
       knowledge base's \
       name.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
       knowledge base's name, which decides where its state is \
       kept.\",\"type\":\"string\",\"minLength\":1},\"version\":{\"description\":\"A \
       version the knowledge base's author gives it. Nothing changes \
       it.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"name\"],\"additionalProperties\":false},\"git\":{\"description\":\"How \
       the knowledge base's changes reach \
       git.\",\"type\":\"object\",\"properties\":{\"sync\":{\"description\":\"Whether \
       changes to the working tree and the event log are staged in git as they \
       are \
       made.\",\"type\":\"boolean\"}},\"required\":[\"sync\"],\"additionalProperties\":false},\"site\":{\"description\":\"The \
       knowledge base's \
       identity.\",\"type\":\"object\",\"properties\":{\"domain\":{\"description\":\"The \
       knowledge base's permanent identity, in did:web's colon-path form \
       (`owner.github.io:repo`): stamped into every event it records, so never \
       a machine's address and never changed. Spelled as its DID spells it \
       (definitions/schemas/components/schemas/kb_did.ml).\",\"type\":\"string\",\"pattern\":\"^(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*(:(\\\\.{0,2}([A-Za-z0-9_-]|%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF]))|\\\\.{3})[A-Za-z0-9._-]*(%([0189A-F][0-9A-F]|2[0-9A-CF]|3[A-F]|40|5[B-E]|60|7[B-DF])[A-Za-z0-9._-]*)*)*$\"},\"siteName\":{\"description\":\"The \
       name people see for the knowledge \
       base.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"domain\",\"siteName\"],\"additionalProperties\":false}},\"required\":[\"project\",\"git\",\"site\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/HostPort.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/HostPort.json\",\"title\":\"HostPort\",\"description\":\"Where \
       somebody else's daemon \
       listens.\",\"type\":\"object\",\"properties\":{\"host\":{\"description\":\"A \
       host name or address the stack's containers can \
       reach.\",\"type\":\"string\",\"minLength\":1},\"port\":{\"description\":\"The \
       port it listens \
       on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535}},\"required\":[\"host\",\"port\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Image.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Image.json\",\"title\":\"Image\",\"description\":\"The \
       container image a service runs, as a registry names it: \
       `ghcr.io/xynolog/xynolog-gateway:26.12.0`.\",\"type\":\"string\",\"minLength\":1}"
    );
    ( "https://xynolog.org/protocol/Inference.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Inference.json\",\"title\":\"Inference\",\"description\":\"The \
       engines a machine uses for a knowledge base: the providers it reaches, \
       and the provider and model each job and each Librarian actor is done \
       with. A knowledge base's repository may carry several, one for each \
       provider, and a machine chooses \
       one.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"Inference\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"description\":\"The \
       providers, and the engine for each job and each Librarian \
       actor.\",\"type\":\"object\",\"properties\":{\"providers\":{\"description\":\"Each \
       provider an engine names, and how it is \
       reached.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"https://xynolog.org/protocol/Provider.json\"},\"propertyNames\":{\"$ref\":\"https://xynolog.org/protocol/InferenceProvider.json\"},\"minProperties\":1},\"engines\":{\"$ref\":\"https://xynolog.org/protocol/ArchivistEngines.json\",\"description\":\"The \
       engine each job is done with when software does it, and the engine each \
       Librarian actor \
       asks.\"}},\"required\":[\"providers\",\"engines\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Issuer.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Issuer.json\",\"title\":\"Issuer\",\"description\":\"The \
       issuer the launcher runs for the knowledge bases on a machine, with a \
       realm for each, and the database it keeps their realms in. It belongs \
       to no knowledge base, so its document is kept in the launcher's state \
       home, in `stack/issuer.yaml`, not in a knowledge base's repository. A \
       knowledge base trusts it by naming `shared`; one trusting somebody \
       else's issuer names it at \
       `external`.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"Issuer\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"description\":\"The \
       issuer, where it is published, and the database it keeps its realms \
       in.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"The \
       issuer's driver: \
       `keycloak`.\",\"type\":\"string\",\"minLength\":1},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"description\":\"The \
       port the issuer is published on, on this machine: the origin of every \
       realm's `iss`, so the one number wherever the issuer is \
       reached.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"database\":{\"description\":\"The \
       database the issuer keeps its realms \
       in.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"The \
       database's driver: \
       `postgres`.\",\"type\":\"string\",\"minLength\":1},\"name\":{\"description\":\"The \
       database the issuer keeps its realms in: a lowercase PostgreSQL \
       identifier, as PostgreSQL itself names an unquoted one. On a PostgreSQL \
       the launcher runs, the launcher creates it; on one somebody else runs \
       (`external`), it must already exist \
       there.\",\"type\":\"string\",\"pattern\":\"^[a-z_][a-z0-9_]{0,62}$\"},\"user\":{\"description\":\"The \
       user the issuer signs in \
       as.\",\"type\":\"string\",\"minLength\":1},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"description\":\"The \
       port a PostgreSQL the launcher runs is published on, on this machine, \
       where the issuer reaches it. One somebody else runs is reached at \
       `external`.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"external\":{\"description\":\"A \
       database somebody else \
       runs.\",\"type\":\"object\",\"properties\":{\"host\":{\"description\":\"A \
       host name or address the issuer can \
       reach.\",\"type\":\"string\",\"minLength\":1},\"port\":{\"description\":\"The \
       port it listens \
       on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"password\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"host\",\"port\",\"password\"],\"additionalProperties\":false}},\"required\":[\"type\",\"name\",\"user\"],\"additionalProperties\":false,\"allOf\":[{\"$ref\":\"https://xynolog.org/protocol/Runner.json\"},{\"oneOf\":[{\"required\":[\"port\"],\"not\":{\"required\":[\"external\"]}},{\"required\":[\"external\"],\"not\":{\"required\":[\"port\"]}}]}]}},\"required\":[\"type\",\"image\",\"resources\",\"port\",\"database\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/KnowledgeIndex.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/KnowledgeIndex.json\",\"title\":\"KnowledgeIndex\",\"description\":\"What \
       a knowledge base's record is indexed into, and the services that keep \
       and read the indexes: the Weaver's graph, the Smelter's vectors, and \
       the Librarian that answers from them. Each can be rebuilt from the \
       record.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"KnowledgeIndex\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"description\":\"The \
       indexes, the services that keep and read them, and the knowledge base \
       they \
       index.\",\"type\":\"object\",\"properties\":{\"knowledgeBase\":{\"description\":\"The \
       name of the KnowledgeBase document whose record this \
       indexes.\",\"type\":\"string\",\"pattern\":\"^[a-z0-9]([-a-z0-9]*[a-z0-9])?$\"},\"logLevel\":{\"$ref\":\"https://xynolog.org/protocol/LogLevel.json\"},\"graph\":{\"description\":\"The \
       graph store the Weaver writes and the Librarian reads. The knowledge \
       base's graph is in the database its DID names \
       (definitions/tables/graph/database_cases.ml): a Neo4j the launcher runs \
       makes it when it first starts, and one somebody else runs must already \
       hold \
       it.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"The \
       graph store's driver: \
       `neo4j`.\",\"type\":\"string\",\"minLength\":1},\"username\":{\"description\":\"The \
       user the services sign in to the store \
       as.\",\"type\":\"string\",\"minLength\":1},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"external\":{\"description\":\"A \
       graph store somebody else \
       runs.\",\"type\":\"object\",\"properties\":{\"uri\":{\"$ref\":\"https://xynolog.org/protocol/Neo4jUri.json\"},\"password\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"uri\",\"password\"],\"additionalProperties\":false}},\"required\":[\"type\",\"username\"],\"additionalProperties\":false,\"allOf\":[{\"$ref\":\"https://xynolog.org/protocol/Runner.json\"}]},\"vectors\":{\"description\":\"The \
       vector store the Smelter writes and the Librarian reads: the one the \
       launcher runs for the knowledge bases on a machine, at `shared`; one of \
       the knowledge base's own the launcher runs, from `image` with \
       `resources`; or somebody else's, at `external`. Exactly one of the \
       three.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"The \
       vector store's driver: \
       `qdrant`.\",\"type\":\"string\",\"minLength\":1},\"shared\":{\"description\":\"The \
       vector store the launcher runs for the knowledge bases on a machine \
       (the state home's VectorStore document). Each knowledge base keeps its \
       index in collections of its own there, so nothing is said of it \
       here.\",\"type\":\"object\",\"properties\":{},\"additionalProperties\":false},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"external\":{\"description\":\"A \
       vector store somebody else runs, with the token each service presents \
       to it: the Smelter's may make, write and delete this knowledge base's \
       collections, and the Librarian's may read \
       them.\",\"type\":\"object\",\"properties\":{\"host\":{\"description\":\"A \
       host name or address the stack's containers can \
       reach.\",\"type\":\"string\",\"minLength\":1},\"port\":{\"description\":\"The \
       port its REST API listens \
       on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"smelterToken\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"},\"librarianToken\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"host\",\"port\",\"smelterToken\",\"librarianToken\"],\"additionalProperties\":false}},\"required\":[\"type\"],\"additionalProperties\":false,\"oneOf\":[{\"required\":[\"shared\"],\"not\":{\"anyOf\":[{\"required\":[\"image\"]},{\"required\":[\"resources\"]},{\"required\":[\"external\"]}]}},{\"required\":[\"image\",\"resources\"],\"not\":{\"anyOf\":[{\"required\":[\"shared\"]},{\"required\":[\"external\"]}]}},{\"required\":[\"external\"],\"not\":{\"anyOf\":[{\"required\":[\"shared\"]},{\"required\":[\"image\"]},{\"required\":[\"resources\"]}]}}]},\"embedding\":{\"description\":\"The \
       model that turns text into vectors. Vectors made by one model are not \
       comparable with another's, so the model is the \
       index's.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Who \
       serves the model: `ollama`, or \
       `voyage`.\",\"type\":\"string\",\"minLength\":1},\"model\":{\"description\":\"The \
       model, as its provider names \
       it.\",\"type\":\"string\",\"minLength\":1},\"chunking\":{\"description\":\"How \
       a text is cut before it is \
       embedded.\",\"type\":\"object\",\"properties\":{\"chunkSize\":{\"description\":\"The \
       size of a \
       piece.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"overlap\":{\"description\":\"How \
       much of one piece the next \
       repeats.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"chunkSize\",\"overlap\"],\"additionalProperties\":false},\"endpoint\":{\"description\":\"Where \
       the provider's API is reached. The shared Ollama is stated by no \
       endpoint.\",\"type\":\"string\",\"minLength\":1},\"apiKey\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"type\",\"model\",\"chunking\"],\"additionalProperties\":false},\"librarian\":{\"description\":\"The \
       Librarian: it answers gathers and searches from the \
       indexes.\",\"type\":\"object\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"gather\":{\"description\":\"How \
       a gather \
       waits.\",\"type\":\"object\",\"properties\":{\"settleTimeoutMs\":{\"description\":\"How \
       long a gather waits for the Smelter to settle a resource, in \
       milliseconds.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"settleTimeoutMs\"],\"additionalProperties\":false},\"search\":{\"description\":\"What \
       a search by meaning \
       keeps.\",\"type\":\"object\",\"properties\":{\"semanticFloor\":{\"description\":\"The \
       least similarity a hit by meaning must \
       have.\",\"type\":\"number\",\"minimum\":0,\"maximum\":1}},\"required\":[\"semanticFloor\"],\"additionalProperties\":false}},\"required\":[\"image\",\"resources\",\"gather\",\"search\"],\"additionalProperties\":false},\"smelter\":{\"description\":\"The \
       Smelter: it writes the \
       vectors.\",\"type\":\"object\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false},\"weaver\":{\"description\":\"The \
       Weaver: it writes the \
       graph.\",\"type\":\"object\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false}},\"required\":[\"knowledgeBase\",\"logLevel\",\"graph\",\"vectors\",\"embedding\",\"librarian\",\"smelter\",\"weaver\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/MemoryLimit.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/MemoryLimit.json\",\"title\":\"MemoryLimit\",\"description\":\"The \
       memory ceiling: a whole number of gigabytes or megabytes, `8G` or \
       `512M`.\",\"type\":\"string\",\"pattern\":\"^[1-9][0-9]*[GM]$\"}" );
    ( "https://xynolog.org/protocol/Metadata.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Metadata.json\",\"title\":\"Metadata\",\"description\":\"What \
       names a document, as Kubernetes names an object. Documents refer to one \
       another by \
       `name`.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"The \
       document's name: lower-case letters, digits and `-`, beginning and \
       ending with a letter or digit. It names the document, never the \
       knowledge \
       base.\",\"type\":\"string\",\"maxLength\":63,\"pattern\":\"^[a-z0-9]([-a-z0-9]*[a-z0-9])?$\"},\"namespace\":{\"description\":\"The \
       Kubernetes namespace the document belongs in. The launcher reads \
       none.\",\"type\":\"string\",\"maxLength\":63,\"pattern\":\"^[a-z0-9]([-a-z0-9]*[a-z0-9])?$\"},\"labels\":{\"description\":\"Kubernetes \
       labels. The launcher reads \
       none.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"}},\"annotations\":{\"description\":\"Kubernetes \
       annotations. The launcher reads \
       none.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"}}},\"required\":[\"name\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Provider.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Provider.json\",\"title\":\"Provider\",\"description\":\"How \
       an inference provider is \
       reached.\",\"type\":\"object\",\"properties\":{\"baseURL\":{\"description\":\"Where \
       the provider's API is reached. Anthropic's own API, and the shared \
       Ollama, are stated by no \
       baseURL.\",\"type\":\"string\",\"minLength\":1},\"apiKey\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Resources.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Resources.json\",\"title\":\"Resources\",\"description\":\"What \
       a container is given, in Kubernetes' \
       spelling.\",\"type\":\"object\",\"properties\":{\"limits\":{\"description\":\"The \
       most a container may \
       use.\",\"type\":\"object\",\"properties\":{\"memory\":{\"$ref\":\"https://xynolog.org/protocol/MemoryLimit.json\"}},\"required\":[\"memory\"],\"additionalProperties\":false}},\"required\":[\"limits\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Runner.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Runner.json\",\"title\":\"Runner\",\"description\":\"Who \
       runs a daemon: the launcher, from `image` with `resources`, or somebody \
       else, reached at `external`. Exactly one of the \
       two.\",\"type\":\"object\",\"oneOf\":[{\"required\":[\"image\",\"resources\"],\"not\":{\"required\":[\"external\"]}},{\"required\":[\"external\"],\"not\":{\"anyOf\":[{\"required\":[\"image\"]},{\"required\":[\"resources\"]}]}}]}"
    );
    ( "https://xynolog.org/protocol/SecretRef.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SecretRef.json\",\"title\":\"SecretRef\",\"description\":\"A \
       secret the document names and does not hold. The launcher hands it to \
       the service that needs it, from where the reference says it \
       is.\",\"type\":\"object\",\"properties\":{\"fromEnv\":{\"description\":\"The \
       environment variable that holds the secret where the launcher runs. \
       Unset, the start that needs it is \
       refused.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z_][A-Za-z0-9_]*$\"}},\"required\":[\"fromEnv\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackApiVersion.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackApiVersion.json\",\"title\":\"StackApiVersion\",\"description\":\"The \
       group and version of Xynolog's kinds. The group names who defines a \
       kind, under the domain the knowledge bases' DIDs use; which knowledge \
       base a document is about is said inside \
       it.\",\"type\":\"string\",\"const\":\"xynolog.org/v1alpha1\"}" );
    ( "https://xynolog.org/protocol/StackKnowledgeBase.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackKnowledgeBase.json\",\"title\":\"StackKnowledgeBase\",\"description\":\"A \
       knowledge base's record and the services that keep it: the Gateway, the \
       Dispatcher, the Archivist, and the broker between them. They live and \
       die with the knowledge \
       base.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"KnowledgeBase\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"description\":\"The \
       knowledge base's services, and how each \
       runs.\",\"type\":\"object\",\"properties\":{\"logLevel\":{\"$ref\":\"https://xynolog.org/protocol/LogLevel.json\"},\"gateway\":{\"description\":\"The \
       Gateway: where every client and every service reaches the knowledge \
       base.\",\"type\":\"object\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"description\":\"The \
       port the Gateway is published \
       on.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535},\"publicURL\":{\"description\":\"Where \
       clients reach the Gateway: the server its API document names. A service \
       of the stack reaches it where the launcher places it, on \
       `port`.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"image\",\"resources\",\"port\",\"publicURL\"],\"additionalProperties\":false},\"dispatcher\":{\"description\":\"The \
       Dispatcher: it hands queued jobs to \
       workers.\",\"type\":\"object\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false},\"archivist\":{\"description\":\"The \
       Archivist: it keeps the knowledge base's record in its working \
       tree.\",\"type\":\"object\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"address\":{\"$ref\":\"https://xynolog.org/protocol/HostPort.json\",\"description\":\"Where \
       the stack's services reach the Archivist, when that is somewhere the \
       launcher cannot see. Absent, they reach it where the launcher places \
       it.\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false},\"messaging\":{\"description\":\"The \
       broker the job queue and the signal plane share: the launcher's, run \
       from `image`, or somebody else's, at \
       `external`.\",\"type\":\"object\",\"properties\":{\"jobs\":{\"description\":\"The \
       Dispatcher's \
       queue.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"The \
       queue's driver: \
       `jetstream`.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\"],\"additionalProperties\":false},\"signal\":{\"description\":\"The \
       Gateway's signal \
       plane.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"`in-process`, \
       one Gateway on its own fabric, or `nats`, on the \
       broker.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\"],\"additionalProperties\":false},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"external\":{\"description\":\"A \
       broker somebody else runs, serving this knowledge base alone: a second \
       knowledge base on it would share the job queue and, on a `nats` signal \
       plane, the frames and the gateway's record of pending replies. The \
       launcher refuses to start a knowledge base whose `servers` another \
       knowledge base on its machine \
       names.\",\"type\":\"object\",\"properties\":{\"servers\":{\"description\":\"Where \
       it listens: \
       `host:port`.\",\"type\":\"string\",\"minLength\":1},\"user\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"},\"password\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"servers\",\"user\",\"password\"],\"additionalProperties\":false}},\"required\":[\"jobs\",\"signal\"],\"additionalProperties\":false,\"allOf\":[{\"$ref\":\"https://xynolog.org/protocol/Runner.json\"}]},\"issuer\":{\"description\":\"The \
       issuer the knowledge base trusts: the one the launcher runs for the \
       knowledge bases on a machine, at `shared`, with the knowledge base's \
       own realm in it, or somebody else's, at \
       `external`.\",\"type\":\"object\",\"properties\":{\"shared\":{\"description\":\"The \
       issuer the launcher runs for the knowledge bases on a machine (the \
       state home's Issuer document). The launcher creates the knowledge \
       base's realm in \
       it.\",\"type\":\"object\",\"properties\":{\"accessTokenLifespan\":{\"description\":\"How \
       long a token the realm mints stays valid, in seconds: the window in \
       which a disabled account can still \
       act.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"accessTokenLifespan\"],\"additionalProperties\":false},\"external\":{\"description\":\"An \
       issuer somebody else \
       runs.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"`oidc`, \
       or \
       `keycloak`.\",\"type\":\"string\",\"minLength\":1},\"url\":{\"description\":\"The \
       URL in its tokens' `iss` \
       claim.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\",\"url\"],\"additionalProperties\":false},\"subjectClaim\":{\"description\":\"The \
       claim a person's DID is built from: did:web:<site domain>:users:<its \
       value>.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"subjectClaim\"],\"additionalProperties\":false,\"oneOf\":[{\"required\":[\"shared\"]},{\"required\":[\"external\"]}]}},\"required\":[\"logLevel\",\"gateway\",\"dispatcher\",\"archivist\",\"messaging\",\"issuer\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/VectorStore.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/VectorStore.json\",\"title\":\"VectorStore\",\"description\":\"The \
       vector store the launcher runs for the knowledge bases on a machine, \
       each knowledge base's index in collections of its own. It belongs to no \
       knowledge base, so its document is kept in the launcher's state home, \
       in `stack/vectors.yaml`, not in a knowledge base's repository. A \
       knowledge base keeps its index in it by naming `shared` at \
       `spec.vectors`.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"VectorStore\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"description\":\"The \
       vector store, and where it is \
       published.\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"The \
       vector store's driver: \
       `qdrant`.\",\"type\":\"string\",\"minLength\":1},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"description\":\"The \
       port the vector store is published on, on this machine, where every \
       knowledge base's Smelter and Librarian reach \
       it.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":65535}},\"required\":[\"type\",\"image\",\"resources\",\"port\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/WorkerPool.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/WorkerPool.json\",\"title\":\"WorkerPool\",\"description\":\"The \
       shared worker that does knowledge bases' jobs: its image, its memory \
       and its log level. They are shared, not any knowledge base's, so its \
       document is kept in the launcher's state home, in `stack/workers.yaml`, \
       not in a knowledge base's repository. A knowledge base's jobs are done \
       when its Inference document gives a job an engine. A worker needs only \
       the Gateway, and an issuer's token with the worker's \
       role.\",\"type\":\"object\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"WorkerPool\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"description\":\"How \
       the worker \
       runs.\",\"type\":\"object\",\"properties\":{\"logLevel\":{\"$ref\":\"https://xynolog.org/protocol/LogLevel.json\"},\"worker\":{\"description\":\"The \
       Worker.\",\"type\":\"object\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false}},\"required\":[\"logLevel\",\"worker\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
  ]
[@@ocaml.doc
  "The text of every schema a stack document is read against, and of every \
   schema those refer to, by its $id."]

let stack_kind_schemas : (string * string) list =
  [
    ("Inference", "https://xynolog.org/protocol/Inference.json");
    ("Issuer", "https://xynolog.org/protocol/Issuer.json");
    ("KnowledgeIndex", "https://xynolog.org/protocol/KnowledgeIndex.json");
    ("KnowledgeBase", "https://xynolog.org/protocol/StackKnowledgeBase.json");
    ("VectorStore", "https://xynolog.org/protocol/VectorStore.json");
    ("WorkerPool", "https://xynolog.org/protocol/WorkerPool.json");
    ("ProjectConfig", "https://xynolog.org/protocol/ProjectConfig.json");
  ]
[@@ocaml.doc
  "The $id of the schema each kind of stack document is read against, by its \
   kind, and the project file's by its title."]
