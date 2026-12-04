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
   check.\",\"tags\":[\"System\"],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"Health \
   status of the \
   API\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/HealthResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}},\"security\":[]}},\"/\":{\"get\":{\"operationId\":\"getHealthAtRoot\",\"summary\":\"Health \
   Check at the root\",\"description\":\"The check GET /api/health makes, \
   served at / so a person who types the host gets an answer rather than a \
   404.\",\"tags\":[\"System\"],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"Health \
   status of the \
   API\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/HealthResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}},\"security\":[]}},\"/api/openapi.json\":{\"get\":{\"operationId\":\"getOpenApiDocument\",\"summary\":\"The \
   OpenAPI document\",\"description\":\"This document, as the running gateway \
   serves it: `info.version` is the running build's version, and `servers` \
   names this gateway's public URL. \
   Public.\",\"tags\":[\"System\"],\"security\":[],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   OpenAPI 3.0 \
   document\",\"content\":{\"application/json\":{\"schema\":{\"type\":\"object\",\"required\":[\"openapi\",\"info\",\"paths\"],\"properties\":{\"openapi\":{\"type\":\"string\"},\"info\":{\"type\":\"object\"},\"paths\":{\"type\":\"object\"}}}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/.well-known/oauth-protected-resource\":{\"get\":{\"operationId\":\"getProtectedResourceMetadata\",\"summary\":\"Protected \
   Resource Metadata\",\"description\":\"OAuth 2.0 Protected Resource Metadata \
   (RFC 9728): the authorization server whose tokens this knowledge base \
   accepts, and how a bearer token reaches it. Public \226\128\148 a client \
   reads it before it has any \
   token.\",\"tags\":[\"System\"],\"security\":[],\"parameters\":[{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   resource's \
   metadata.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ProtectedResourceMetadata\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/api/tokens/media\":{\"post\":{\"operationId\":\"createMediaToken\",\"summary\":\"Generate \
   Media Token\",\"description\":\"A short-lived, resource-scoped media token \
   (see the `mediaToken` scheme) for a `?token=` query parameter on `GET \
   /api/resources/{id}`, where `<img>`, PDF.js and download links cannot send \
   a header. Requires a bearer \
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
   schema its entry names.\\n\\n**Identity.** The verified holder's DID is \
   written to the payload as `_userId` and the token's roles as `_roles`, \
   replacing anything the caller put there. `_userId` is the only identity \
   fact an event carries: who requested a piece of work is derived by the \
   knowledge base from the job a write cites.\\n\\n**Profile.** When the \
   channel is one whose registry `effect` writes, and the holder's token \
   carries `name`, a person's or an agent's, the gateway also publishes \
   `principal:profile` `{_userId, name}`.\\n\\n**A key.** Every emit carries \
   an `Idempotency-Key`: the client's name for it, a new one for each emit and \
   the same on every attempt at it. A key is its principal's: another \
   principal's key of the same text is another key. Once an emit has an \
   outcome another attempt would get again (an acceptance, or a refusal other \
   than 401, 429 and 503), the gateway holds its key for \
   `x-xynolog-limits.idempotencySeconds`, on every replica, and an emit with \
   that key is not carried out again. With the body the key was first sent \
   with, it is answered as the first was, status and body; with another body, \
   it is refused 422. One that arrives while the first is still being carried \
   out waits for it, then is answered the same way; a first attempt that has \
   not settled within `emitTimeoutMs` (specs/src/client/timing.json) is taken \
   as never carried out. A refusal another attempt may not get holds nothing, \
   so the attempt after it is carried out afresh.\\n\\n**Claims.** On a \
   registry operation's request carrying a `correlationId`, the emit claims \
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
   the registry; the payload does not match the channel's schema; a registry \
   operation's request carries a correlationId and no clientId; or the emit \
   carries no `Idempotency-Key`, or one that is not 1 to 255 \
   characters.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"409\":{\"description\":\"The \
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
   bus.\\n\\n**A key.** Every upload carries an `Idempotency-Key`: the \
   uploader's name for it, a new one for each upload and the same on every \
   attempt at it. The gateway passes it to the Archivist with the upload, \
   which holds it as long as the resource it made. An upload with a key the \
   Archivist holds makes nothing new: with the fields and bytes the key was \
   first sent with, it is answered with that resource's id; with others, it is \
   refused 422. One that arrives while the first is still being recorded waits \
   for it. A key is its uploader's: another principal's key of the same text \
   is another key.\\n\\nBytes travel on this HTTP request, never on the \
   bus.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"Idempotency-Key\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   uploader's own name for this upload: a new one for each upload, and the \
   same on every attempt at it, whether its credential was renewed or not. The \
   Archivist answers a repeat by it \
   (above).\",\"schema\":{\"type\":\"string\",\"minLength\":1,\"maxLength\":255}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"requestBody\":{\"required\":true,\"content\":{\"multipart/form-data\":{\"schema\":{\"$ref\":\"#/components/schemas/ResourceUpload\"}}}},\"responses\":{\"202\":{\"description\":\"Resource \
   accepted for \
   creation\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/CreateResourceResponse\"}}}},\"400\":{\"description\":\"The \
   upload is not multipart/form-data, or not a ResourceUpload (a field it \
   requires is missing, or one is not what it must be); the format's base \
   media type is not a SupportedMediaType; `entityTypes` or `generator` is not \
   what it must be; or the upload carries no `Idempotency-Key`, or one that is \
   not 1 to 255 characters. The message names what is \
   wrong.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"422\":{\"description\":\"The \
   `Idempotency-Key` names an upload the Archivist recorded with other fields \
   or other bytes: a key used for two different uploads. Nothing is stored or \
   recorded. \
   Final.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"description\":\"The \
   knowledge base refused to record the resource; the message says \
   why.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/resources/{id}\":{\"get\":{\"operationId\":\"getResourceRepresentation\",\"summary\":\"Get \
   a resource's stored representation (the pipe)\",\"description\":\"Returns \
   the stored representation's bytes, verbatim, with the stored media type in \
   Content-Type (`application/octet-stream` when the stored metadata carries \
   none). The Accept header is never read: there is no content negotiation and \
   no transcoding, so the served bytes always hash to the representation's \
   registered checksum.\\n\\nThe resource's JSON-LD description (descriptor + \
   annotations) lives at GET /resources/{id}/jsonld; every content response \
   advertises it via a `Link: rel=\\\"describedby\\\"` header.\\n\\nContent is \
   immutable (checksum-addressed), and this route is bearer-authenticated, so \
   responses carry `Cache-Control: private, max-age=31536000, \
   immutable`.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   stored representation's bytes, verbatim, with the stored media type as \
   Content-Type (`application/octet-stream` when none is \
   recorded).\",\"headers\":{\"Link\":{\"schema\":{\"type\":\"string\"},\"description\":\"`</resources/{id}/jsonld>; \
   rel=\\\"describedby\\\"; type=\\\"application/ld+json\\\"` \226\128\148 \
   where the resource's JSON-LD description \
   is.\"},\"Cache-Control\":{\"schema\":{\"type\":\"string\",\"enum\":[\"private, \
   max-age=31536000, immutable\"]},\"description\":\"Content is immutable; \
   `private` because this route is bearer-authenticated and a shared cache \
   must not serve it to anyone \
   else.\"}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"`Resource \
   not found` when the knowledge base has no such resource, or the path's \
   `{id}` is not a `ResourceId` and so names none; `Resource representation \
   not found` when it has the resource but not its \
   bytes.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/resources/{id}/jsonld\":{\"get\":{\"operationId\":\"getResourceJsonLd\",\"summary\":\"Get \
   a resource's JSON-LD description\",\"description\":\"The linked-data \
   description of the resource: its descriptor, all its annotations, and the \
   annotations on other resources that reference it \226\128\148 the \
   Archivist's answer, proxied. This is where the `Link: \
   rel=\\\"describedby\\\"` header of every content response \
   points.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   resource's JSON-LD \
   description\",\"headers\":{\"Cache-Control\":{\"schema\":{\"type\":\"string\",\"enum\":[\"no-cache\"]},\"description\":\"Annotations \
   and references change, so a cache must \
   revalidate.\"}},\"content\":{\"application/ld+json\":{\"schema\":{\"$ref\":\"#/components/schemas/GetResourceResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"The \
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
   annotations\",\"headers\":{\"Cache-Control\":{\"schema\":{\"type\":\"string\",\"enum\":[\"no-cache\"]},\"description\":\"Annotations \
   change, so a cache must \
   revalidate.\"}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/GetAnnotationsResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"The \
   knowledge base has no such resource, or the path's `{id}` is not a \
   `ResourceId` and so names \
   none.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/resources/{id}/anchored-text\":{\"get\":{\"operationId\":\"getResourceAnchoredText\",\"summary\":\"Get \
   a resource's anchored text\",\"description\":\"The text extracted from the \
   resource's content, with where each run of it is on a page: the Archivist's \
   answer, passed through as it arrives. It is always one of the members of \
   `AnchoredTextAnswer`, and `kind` says which: the text (`extracted`), a \
   stored decline (`declined`), or why there is none (`not-yet`, `no-map`, \
   `unknown`). An absence is an answer and not an error: `not-yet` says to ask \
   again, and the other two do not.\\n\\nThis is a read of content, so it is \
   here and not on the bus: an anchored text is as large as its document, and \
   bytes do not ride the \
   bus.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   anchored text, a stored decline, or why there is \
   none.\",\"headers\":{\"Cache-Control\":{\"schema\":{\"type\":\"string\",\"enum\":[\"no-cache\"]},\"description\":\"An \
   answer of `not-yet` becomes the text once the Smelter has read the content, \
   so a cache must \
   revalidate.\"}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/AnchoredTextAnswer\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"The \
   path's `{id}` is not a `ResourceId` and so names no resource. A resource \
   the knowledge base does not hold is not a 404 here: it is answered \
   `unknown`.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}},\"/api/resources/{id}\":{\"get\":{\"operationId\":\"getResourceRepresentationWithMediaToken\",\"summary\":\"Get \
   a resource's stored representation (browser-friendly \
   alias)\",\"description\":\"Identical pipe to GET /resources/{id} \
   \226\128\148 verbatim bytes, stored media type in Content-Type, Accept \
   never read. Exists only as the auth affordance for `<img>` / PDF.js / \
   download links, which cannot carry Authorization headers: the `?token=` \
   media token rides along automatically.\\n\\nResponses carry `Cache-Control: \
   public, max-age=31536000, immutable` \226\128\148 `public` is safe here, \
   unlike the bearer-authenticated main route, because the `?token=` is part \
   of the cache \
   key.\",\"tags\":[\"Resources\"],\"security\":[{\"bearerAuth\":[]},{\"mediaToken\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"$ref\":\"#/components/parameters/Traceparent\"},{\"$ref\":\"#/components/parameters/Tracestate\"}],\"responses\":{\"200\":{\"description\":\"The \
   stored representation's bytes, verbatim, with the stored media type as \
   Content-Type (`application/octet-stream` when none is \
   recorded).\",\"headers\":{\"Link\":{\"schema\":{\"type\":\"string\"},\"description\":\"`</resources/{id}/jsonld>; \
   rel=\\\"describedby\\\"; type=\\\"application/ld+json\\\"` \226\128\148 \
   where the resource's JSON-LD description \
   is.\"},\"Cache-Control\":{\"schema\":{\"type\":\"string\",\"enum\":[\"public, \
   max-age=31536000, immutable\"]},\"description\":\"Content is immutable; \
   `public` is safe because the `?token=` is part of the cache \
   key.\"}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"401\":{\"$ref\":\"#/components/responses/Unauthorized\"},\"404\":{\"description\":\"`Resource \
   not found` when the knowledge base has no such resource, or the path's \
   `{id}` is not a `ResourceId` and so names none; `Resource representation \
   not found` when it has the resource but not its \
   bytes.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"429\":{\"$ref\":\"#/components/responses/TooManyRequests\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"},\"503\":{\"$ref\":\"#/components/responses/ServiceUnavailable\"}}}}},\"components\":{\"parameters\":{\"Traceparent\":{\"name\":\"traceparent\",\"in\":\"header\",\"required\":false,\"description\":\"The \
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
   arrived.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"ServiceUnavailable\":{\"description\":\"The \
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
   )?resource_metadata=\\\"[^\\\"]+/\\\\.well-known/oauth-protected-resource\\\"$\"}}},\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"schemas\":{\"Agent\":{\"description\":\"Web \
   Annotation / W3C PROV Agent. Discriminated by @type \226\128\148 Person, \
   Organization, or Software (named member schemas: AgentPerson, \
   AgentOrganization, AgentSoftware). Software peers are first-class \
   participants, not a sub-class of \
   Person.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/AgentPerson\"},{\"$ref\":\"#/components/schemas/AgentOrganization\"},{\"$ref\":\"#/components/schemas/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/components/schemas/AgentPerson\",\"Organization\":\"#/components/schemas/AgentOrganization\",\"Software\":\"#/components/schemas/AgentSoftware\"}}},\"AgentOrganization\":{\"description\":\"An \
   organization \226\128\148 the Organization branch of \
   Agent.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Organization\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"type\":\"string\"},\"homepage\":{\"type\":\"string\"}},\"required\":[\"@type\",\"name\"]},\"AgentPerson\":{\"description\":\"A \
   human participant \226\128\148 the Person branch of \
   Agent.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"DID-shaped \
   identifier (e.g. \
   did:web:host:users:email%40host)\"},\"name\":{\"type\":\"string\",\"description\":\"Display \
   name. ABSENT until resolved: a Person is identified by `@id` and nothing \
   else, and what they are called is recorded once per change on the knowledge \
   base's own log and filled in when a record is read. An artifact therefore \
   never freezes a name, which is what lets a correction reach every artifact \
   its subject ever wrote. Absent also means genuinely unknown \226\128\148 a \
   DID this knowledge base has no profile \
   for.\"},\"nickname\":{\"type\":\"string\"},\"email\":{\"type\":\"string\"},\"email_sha1\":{\"type\":\"string\"},\"homepage\":{\"type\":\"string\"}},\"required\":[\"@type\"]},\"AgentSoftware\":{\"description\":\"A \
   software peer, the Software branch of Agent: an agent, which is an account \
   as a person is. Its `provider` and `model` are what it says of itself, \
   attributed to it and not checked; the knowledge base reads neither from its \
   DID. Its `name` is no part of what it writes: what it last said it is \
   called is its profile, and readers fill it in, as they do a person's. A \
   generator the knowledge base supplies, for an agent that supplied none, \
   carries `@type` and `@id` \
   alone.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"The \
   agent's DID: did:web:<domain>:agents:<subject>, its account at the \
   knowledge base's \
   issuer\"},\"name\":{\"type\":\"string\",\"description\":\"What the agent \
   last said it is called. ABSENT until resolved: filled in from its profile \
   when a record is read, as a Person's name is. Absent also where it has said \
   nothing. Not \
   parsed.\"},\"provider\":{\"type\":\"string\",\"description\":\"Inference \
   provider (e.g. ollama, \
   anthropic)\"},\"model\":{\"type\":\"string\",\"description\":\"Model \
   identifier (e.g. gemma2:27b, \
   claude-3-5-sonnet)\"},\"parameters\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"Inference \
   parameters (temperature, maxTokens, systemPrompt, etc.). Runtime metadata, \
   not part of \
   identity.\"}},\"required\":[\"@type\"]},\"AnchorRect\":{\"type\":\"object\",\"description\":\"Where \
   a clicked annotation's element is on the viewer's screen: its rectangle in \
   viewport pixels, as a DOM rectangle states it. A viewer's own geometry: it \
   rides a viewer's local frames, and a frame another participant's screen \
   receives carries \
   none.\",\"properties\":{\"x\":{\"type\":\"number\",\"description\":\"The \
   rectangle's horizontal \
   origin.\"},\"y\":{\"type\":\"number\",\"description\":\"The rectangle's \
   vertical origin.\"},\"width\":{\"type\":\"number\",\"description\":\"The \
   rectangle's width.\"},\"height\":{\"type\":\"number\",\"description\":\"The \
   rectangle's height.\"},\"top\":{\"type\":\"number\",\"description\":\"The \
   rectangle's top \
   edge.\"},\"right\":{\"type\":\"number\",\"description\":\"The rectangle's \
   right edge.\"},\"bottom\":{\"type\":\"number\",\"description\":\"The \
   rectangle's bottom \
   edge.\"},\"left\":{\"type\":\"number\",\"description\":\"The rectangle's \
   left \
   edge.\"}},\"required\":[\"x\",\"y\",\"width\",\"height\",\"top\",\"right\",\"bottom\",\"left\"]},\"AnchoredText\":{\"type\":\"object\",\"description\":\"Text \
   paired with the geometry that indexes it \226\128\148 the minimum needed to \
   turn a range of the text, two offsets counted in Unicode code points, into \
   a selection, or a rectangle into a quote. Whole-resource: a producer \
   iterates page by page, but every consumer wants one \
   map.\",\"properties\":{\"text\":{\"type\":\"string\",\"description\":\"Reading-order \
   text of the whole \
   resource.\"},\"items\":{\"type\":\"array\",\"description\":\"Positioned \
   runs indexing `text`, roughly one per \
   word.\",\"items\":{\"$ref\":\"#/components/schemas/PdfTextItem\"}}},\"required\":[\"text\",\"items\"]},\"AnchoredTextAbsent\":{\"type\":\"object\",\"description\":\"There \
   is no coordinate map to serve, and WHY \226\128\148 the distinction a bare \
   null could not carry.\\n\\nOne member covers all three absences because \
   none carries a payload; `kind` alone is the fact. Retryability is legible \
   from the name, deliberately: a caller must not need a lookup table to \
   decide whether to come \
   back.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"not-yet\",\"no-map\",\"unknown\"],\"description\":\"Discriminant, \
   sharing the `kind` field with the ExtractedText/ExtractionDeclined members \
   so the whole answer is one flat union.\\n\\n`not-yet` \226\128\148 the \
   resource's media type has text that is derived by reading its content, and \
   the store holds no entry for this content: the Smelter has not read it yet, \
   or the entry was lost (a loss the Smelter's reconcile pass re-derives). \
   RETRY.\\n\\n`no-map` \226\128\148 the resource's media type has no derived \
   text, so no entry exists and none will until the type is given a reader. \
   Decided by the media type alone, and answered at once. \
   TERMINAL.\\n\\n`unknown` \226\128\148 no content identity to look up: the \
   resource is not in the view store, or its primary representation carries no \
   checksum. \
   TERMINAL.\"}},\"required\":[\"kind\"]},\"AnchoredTextAnswer\":{\"description\":\"What \
   a reader gets when it asks for a resource's coordinate map: the map, a \
   stored decline, or a named absence.\\n\\nDistinct from `ExtractionOutcome` \
   on purpose. That type is what the STORE holds and what an extractor RETURNS \
   \226\128\148 neither of which can ever be 'not yet'. This is the read \
   answer, which can, so widening ExtractionOutcome itself would have put an \
   impossible state into the store's own type.\\n\\nFlat, one discriminant: \
   every member carries `kind`, rather than nesting an outcome inside a status \
   envelope and giving the wire two `kind` fields at different \
   depths.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ExtractedText\"},{\"$ref\":\"#/components/schemas/ExtractionDeclined\"},{\"$ref\":\"#/components/schemas/AnchoredTextAbsent\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/components/schemas/ExtractedText\",\"declined\":\"#/components/schemas/ExtractionDeclined\",\"not-yet\":\"#/components/schemas/AnchoredTextAbsent\",\"no-map\":\"#/components/schemas/AnchoredTextAbsent\",\"unknown\":\"#/components/schemas/AnchoredTextAbsent\"}}},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\",\"description\":\"W3C \
   Web Annotation JSON-LD \
   context\"},\"type\":{\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\",\"description\":\"W3C \
   Annotation \
   type\"},\"id\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"target\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/ResourceId\"},{\"$ref\":\"#/components/schemas/AnnotationTarget\"}],\"description\":\"W3C \
   Web Annotation target: the id of the resource annotated, when the whole of \
   it is, or an object with source and optional selector \
   (fragment)\"},\"body\":{\"$ref\":\"#/components/schemas/AnnotationBodies\",\"description\":\"W3C \
   Web Annotation body. Optional per the W3C spec \226\128\148 annotations \
   whose motivation alone is meaningful (highlighting) legitimately omit it. \
   Present values are either a single body or a non-empty array of bodies; \
   there is no empty \
   array.\"},\"creator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Web \
   Annotation creator \226\128\148 who requested the annotation. DERIVED by \
   the knowledge base at write time, never accepted from an emitter (a payload \
   carrying it is refused): the verified emitter of the write, or, when the \
   write cites a job, the verified emitter of the job:create that produced it. \
   A Person for human-requested work; a Software peer for autonomous-agent \
   work.\"},\"created\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   the annotation was MADE \226\128\148 the authoring moment, carried from the \
   event that created it. Not when a projection happened to write it: a store \
   that rebuilds from the log must preserve this value, never restamp \
   it.\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"Web \
   Annotation generator \226\128\148 the Software peer that produced the \
   annotation, when software did. Absent for a person's own annotation. An \
   emitter may supply it to carry the model's parameters, but its identity \
   must be the emitter's own: the knowledge base refuses a generator naming \
   anyone else, and supplies it from the verified emitter when omitted. One \
   producer per write \226\128\148 a write carrying the array form is \
   refused.\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo \226\128\148 every party responsible for this annotation, \
   DERIVED by the knowledge base from `creator` and the verified executor of \
   the write: `[creator, generator]` when one agent requested the work and \
   software produced it; collapsed to the one agent when requester and \
   producer are the same. Never accepted from an \
   emitter.\"}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationAddedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:added domain \
   event\",\"properties\":{\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\"},\"contentChecksum\":{\"type\":\"string\",\"description\":\"SHA-256 \
   of resource content at annotation \
   time\"}},\"required\":[\"annotation\"]},\"AnnotationBodies\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/AnnotationBody\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AnnotationBody\"},\"minItems\":1,\"description\":\"Non-empty \
   array of mixed TextualBody (tagging) and SpecificResource (linking) \
   bodies\"}],\"description\":\"What an annotation's `body` holds: one body, \
   or a non-empty list of them. There is no empty list: an annotation with \
   nothing to say has no \
   `body`.\"},\"AnnotationBody\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/TextualBody\"},{\"$ref\":\"#/components/schemas/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/components/schemas/TextualBody\",\"SpecificResource\":\"#/components/schemas/SpecificResource\"}},\"description\":\"An \
   annotation's body: a TextualBody carries text the annotation states (entity \
   tags, descriptions, comments), a SpecificResource points at what it links \
   to. Tell them apart by `type`, which is required on both and single-valued \
   \226\128\148 a consumer never has to probe for which fields happen to be \
   present.\"},\"AnnotationBodyUpdatedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:body-updated domain \
   event\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/BodyOperation\"}}},\"required\":[\"annotationId\",\"operations\"]},\"AnnotationId\":{\"type\":\"string\",\"description\":\"An \
   annotation's id: a name, never the annotation's URI. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationRemovedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:removed domain \
   event\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"annotationId\"]},\"AnnotationSelector\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/Selector\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Selector\"},\"description\":\"Several \
   selectors of the same segment, each a different way of finding \
   it\"}],\"description\":\"What a target's `selector` holds: one W3C \
   selector, or several of the same \
   segment.\"},\"AnnotationTarget\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"],\"description\":\"Stated \
   by the annotation of a span: the target is a part of its source, which the \
   selector picks out. An annotation of a resource as a whole states \
   none.\"},\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource being \
   annotated\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"Optional \
   selector to identify a specific segment of the source \
   resource\"}},\"required\":[\"source\"],\"description\":\"W3C Web Annotation \
   target object - source is required, selector is \
   optional\"},\"ArchivistEngines\":{\"type\":\"object\",\"description\":\"The \
   engine for each job and each Librarian actor, behind `browse:engines`: a \
   provider and a model, and no credential. It is the knowledge base's \
   Inference document's `engines` as they stand, with no fallback, so a job or \
   an actor absent here has no \
   engine.\",\"properties\":{\"jobs\":{\"type\":\"object\",\"description\":\"The \
   engine each job is done with when software does it, keyed as a job \
   description is: by `jobType`, and for `mark` by \
   motivation.\",\"properties\":{\"mark\":{\"type\":\"object\",\"description\":\"The \
   engine for `mark` jobs of each \
   motivation.\",\"properties\":{\"highlighting\":{\"$ref\":\"#/components/schemas/Engine\"},\"commenting\":{\"$ref\":\"#/components/schemas/Engine\"},\"assessing\":{\"$ref\":\"#/components/schemas/Engine\"},\"linking\":{\"$ref\":\"#/components/schemas/Engine\"},\"tagging\":{\"$ref\":\"#/components/schemas/Engine\"}},\"additionalProperties\":false},\"yield\":{\"$ref\":\"#/components/schemas/Engine\"}},\"additionalProperties\":false},\"actors\":{\"type\":\"object\",\"description\":\"The \
   engine each Librarian actor that calls a model \
   asks.\",\"properties\":{\"gatherer\":{\"$ref\":\"#/components/schemas/Engine\"},\"matcher\":{\"$ref\":\"#/components/schemas/Engine\"}},\"additionalProperties\":false}},\"required\":[\"jobs\",\"actors\"],\"additionalProperties\":false},\"AssessingJobParams\":{\"type\":\"object\",\"description\":\"What \
   an assessing job takes: passages of the resource are marked, each with an \
   assessment the model \
   writes.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"assessing\"]},\"instructions\":{\"type\":\"string\",\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\"},\"tone\":{\"type\":\"string\",\"enum\":[\"analytical\",\"critical\",\"balanced\",\"constructive\"],\"description\":\"The \
   stance the assessments are written \
   from.\"},\"density\":{\"type\":\"number\",\"description\":\"How many \
   annotations to aim for per 2000 words of the \
   resource.\"},\"language\":{\"type\":\"string\",\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"AttributedEvent\":{\"type\":\"object\",\"description\":\"A \
   persisted event as a history reply carries it: the stored event, and the \
   agent its `userId` identifies. The agent is derived when the reply is made \
   \226\128\148 the DID read into a Person or a Software agent, and a Person's \
   name filled in from the knowledge base's profiles \226\128\148 and is \
   stored nowhere. A Person the record does not name carries no \
   `name`.\",\"allOf\":[{\"$ref\":\"#/components/schemas/StoredEventResponse\"},{\"type\":\"object\",\"properties\":{\"agent\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   `userId` \
   is.\"}},\"required\":[\"agent\"]}]},\"BeckonFocusEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   to draw attention to a resource: to one of its annotations, or, with no \
   annotation, to the resource as a whole. The resource is always named. A \
   focus on an annotation scrolls a viewer showing that resource to it, and a \
   viewer showing a different resource ignores it \226\128\148 a deliberate \
   ignore rather than a silent no-op. A focus on the resource as a whole \
   brings that resource forward, opened if it is not open, at its \
   top.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource this focus applies to, always named. With an annotation it is a \
   guard: a viewer showing a different resource ignores the event. With none \
   it is the resource the focus brings \
   forward.\"}},\"required\":[\"resourceId\"]},\"BeckonHoverEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when an annotation is hovered over for \
   beckoning\",\"properties\":{\"annotationId\":{\"anyOf\":[{\"$ref\":\"#/components/schemas/AnnotationId\"},{\"type\":\"null\"}]}},\"required\":[\"annotationId\"]},\"BeckonSparkleEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a sparkle effect is triggered on an \
   annotation\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"annotationId\"]},\"Binary\":{\"type\":\"string\",\"format\":\"binary\",\"description\":\"Bytes \
   held whole: all of them at once, read as often as wanted. In JSON, the \
   standard base64 of the bytes, padded (RFC 4648 section 4), as \
   json/binary-cases.json states \
   it.\"},\"BindBodyOperation\":{\"type\":\"object\",\"description\":\"One \
   edit to a linking annotation's body list: add or remove a body item, or \
   replace an existing \
   one.\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"add\",\"remove\",\"replace\"],\"description\":\"The \
   type of body \
   operation\"},\"item\":{\"$ref\":\"#/components/schemas/AnnotationBody\",\"description\":\"Body \
   item for add \
   operations\"},\"oldItem\":{\"$ref\":\"#/components/schemas/AnnotationBody\",\"description\":\"Previous \
   body item for replace \
   operations\"},\"newItem\":{\"$ref\":\"#/components/schemas/AnnotationBody\",\"description\":\"Replacement \
   body item for replace \
   operations\"}},\"required\":[\"op\"]},\"BindBodyUpdated\":{\"type\":\"object\",\"description\":\"Void \
   success reply emitted on the bind:body-updated channel after \
   bind:update-body has been applied, matched to the originating command by \
   correlationId.\",\"properties\":{}},\"BindInitiateCommand\":{\"type\":\"object\",\"description\":\"Command \
   payload sent on the bind:initiate bus channel to start a bind \
   flow.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation being \
   bound\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource being bound \
   to\"},\"defaultTitle\":{\"type\":\"string\",\"description\":\"Default title \
   for the bound \
   annotation\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types to associate with the \
   annotation\"}},\"required\":[\"annotationId\",\"resourceId\",\"defaultTitle\",\"entityTypes\"]},\"BindUpdateBodyCommand\":{\"type\":\"object\",\"description\":\"Command \
   payload sent on the bind:update-body bus channel to modify annotation \
   bodies.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation whose body is being \
   updated\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource the annotation belongs \
   to\"},\"operations\":{\"type\":\"array\",\"description\":\"Ordered \
   body-list edits to \
   apply.\",\"items\":{\"$ref\":\"#/components/schemas/BindBodyOperation\"}}},\"required\":[\"annotationId\",\"resourceId\",\"operations\"]},\"BodyOperation\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/BodyOperationAdd\"},{\"$ref\":\"#/components/schemas/BodyOperationRemove\"},{\"$ref\":\"#/components/schemas/BodyOperationReplace\"}],\"description\":\"One \
   change to an annotation's bodies: a body added, a body removed, or one body \
   replaced by \
   another.\"},\"BodyOperationAdd\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"add\"]},\"item\":{\"$ref\":\"#/components/schemas/AnnotationBody\"}},\"required\":[\"op\",\"item\"]},\"BodyOperationRemove\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"remove\"]},\"item\":{\"$ref\":\"#/components/schemas/AnnotationBody\"}},\"required\":[\"op\",\"item\"]},\"BodyOperationReplace\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"replace\"]},\"oldItem\":{\"$ref\":\"#/components/schemas/AnnotationBody\"},\"newItem\":{\"$ref\":\"#/components/schemas/AnnotationBody\"}},\"required\":[\"op\",\"oldItem\",\"newItem\"]},\"BodyPurpose\":{\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"],\"description\":\"W3C \
   Web Annotation body purpose vocabulary - \
   https://www.w3.org/TR/annotation-vocab/#motivation\"},\"BrowseAnnotationHistoryRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse the history of an \
   annotation\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"]},\"BrowseAnnotationHistoryResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing annotation \
   history\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetAnnotationHistoryResponse\"}},\"required\":[\"response\"]},\"BrowseAnnotationRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse a single \
   annotation\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"]},\"BrowseAnnotationResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing a single \
   annotation\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetAnnotationResponse\"}},\"required\":[\"response\"]},\"BrowseClickEvent\":{\"type\":\"object\",\"description\":\"An \
   annotation was clicked \226\128\148 open it: the viewer selects its entry \
   in the annotations panel and relays a focus signal to scroll to it. The \
   annotation id is the whole address; it identifies exactly one annotation on \
   exactly one resource, so no resource field is carried and none is needed to \
   scope the event. Motivation is NOT on the wire either: the viewer derives \
   it from the annotation the id names, so the wire states the fact once. A \
   viewer that has not loaded that annotation finds nothing and does nothing. \
   Emitted locally by every clickable annotation surface, and over the wire by \
   a driver opening an annotation on another participant's \
   screen.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"anchorRect\":{\"$ref\":\"#/components/schemas/AnchorRect\"}},\"required\":[\"annotationId\"]},\"BrowseDirectoryFailed\":{\"description\":\"The \
   payload of `browse:directory-failed`: a CommandError that names the \
   directory that could not be \
   read.\",\"allOf\":[{\"$ref\":\"#/components/schemas/CommandError\"},{\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\",\"description\":\"The \
   path the read was asked \
   for.\"}},\"required\":[\"path\"]}]},\"BrowseDirectoryRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse a directory \
   listing\",\"properties\":{\"path\":{\"type\":\"string\"},\"sort\":{\"type\":\"string\",\"enum\":[\"name\",\"mtime\",\"annotationCount\"]}},\"required\":[\"path\"]},\"BrowseDirectoryResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing a directory \
   listing\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/BrowseDirectoryResultResponse\"}},\"required\":[\"response\"]},\"BrowseDirectoryResultResponse\":{\"type\":\"object\",\"description\":\"A \
   listing of a directory of the working tree, as the Archivist answers \
   `browse:directory-requested` with it \
   (contract/ARCHIVIST.md).\",\"properties\":{\"path\":{\"type\":\"string\",\"description\":\"The \
   directory path that was listed, relative to project \
   root\"},\"entries\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/DirectoryEntry\"}}},\"required\":[\"path\",\"entries\"],\"additionalProperties\":false},\"BrowseEnginesRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the knowledge base's engines: those its Inference document \
   names\",\"properties\":{}},\"BrowseEnginesResult\":{\"type\":\"object\",\"description\":\"The \
   knowledge base's engines: those its Inference document names, and the jobs \
   it has each used \
   for\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"engines\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/EngineEntry\"}}},\"required\":[\"engines\"]}},\"required\":[\"response\"]},\"BrowseEntityTypeClickedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when an entity type is clicked in the browse \
   panel\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"BrowseEntityTypesRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse available entity \
   types\",\"properties\":{}},\"BrowseEntityTypesResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing entity \
   types\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetEntityTypesResponse\"}},\"required\":[\"response\"]},\"BrowseEventsRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse events for a \
   resource\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"type\":{\"type\":\"string\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resourceId\"]},\"BrowseEventsResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing events for a \
   resource\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetEventsResponse\"}},\"required\":[\"response\"]},\"BrowseExternalNavigateEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when navigation to an external URL is \
   requested\",\"properties\":{\"url\":{\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"url\"]},\"BrowseKbRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the knowledge base's description of \
   itself\",\"properties\":{}},\"BrowseKbResult\":{\"type\":\"object\",\"description\":\"Result \
   of \
   browse:kb-requested\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/KbDescription\"}},\"required\":[\"response\"]},\"BrowseLinkClickedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a link is clicked in the browse \
   panel\",\"properties\":{\"href\":{\"type\":\"string\"},\"label\":{\"type\":\"string\"}},\"required\":[\"href\"]},\"BrowsePanelOpenEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a browse panel is \
   opened\",\"properties\":{\"panel\":{\"type\":\"string\"},\"scrollToAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"anchorRect\":{\"$ref\":\"#/components/schemas/AnchorRect\"}},\"required\":[\"panel\"]},\"BrowsePanelToggleEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a browse panel is \
   toggled\",\"properties\":{\"panel\":{\"type\":\"string\"}},\"required\":[\"panel\"]},\"BrowseProfilesRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the profiles of some principals: the DIDs a reply mentions. Bounded by \
   the question: a reader that has more asks in \
   parts.\",\"properties\":{\"dids\":{\"type\":\"array\",\"minItems\":1,\"maxItems\":500,\"uniqueItems\":true,\"items\":{\"$ref\":\"#/components/schemas/UserId\"},\"description\":\"The \
   principals asked \
   after.\"}},\"required\":[\"dids\"],\"additionalProperties\":false},\"BrowseProfilesResult\":{\"type\":\"object\",\"description\":\"The \
   profiles of the principals asked after: each that has one, keyed by DID. A \
   DID with no profile is absent, and is named by no \
   one.\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"profiles\":{\"type\":\"object\",\"description\":\"Each \
   profile, keyed by \
   DID.\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/Profile\"}}},\"required\":[\"profiles\"],\"additionalProperties\":false}},\"required\":[\"response\"]},\"BrowseResourceCloseEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a resource is closed in the browse \
   panel\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceOpenEvent\":{\"type\":\"object\",\"description\":\"Domain \
   intent to open a resource in the viewer: emitted locally by in-app link \
   handlers and remotely by the launcher's tour verbs; the viewer translates \
   it to host routing (nav:push), which never crosses the wire. Deliberately \
   not named 'navigate' \226\128\148 that word and the nav:* prefix belong to \
   the host-local framework \
   layer.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceReorderEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when resources are reordered in the browse \
   panel\",\"properties\":{\"oldIndex\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"newIndex\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"oldIndex\",\"newIndex\"]},\"BrowseResourceRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse a single \
   resource\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceResult\":{\"type\":\"object\",\"description\":\"A \
   resource's descriptor, and the sequence number of the last of its events \
   the descriptor reflects. Its annotations are not here: their number follows \
   the document's, so they are read over HTTP (`GET \
   /resources/{id}/annotations`).\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"lastSequence\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   sequence number of the resource's last event. A graph read that follows a \
   write waits for the graph projection to reach \
   it.\"}},\"required\":[\"resource\",\"lastSequence\"],\"additionalProperties\":false}},\"required\":[\"response\"]},\"BrowseResourceViewedEvent\":{\"type\":\"object\",\"description\":\"REPORT \
   that a resource has loaded in a viewer \226\128\148 emitted on arrival by \
   ANY means: a followed cue, an in-app link, the back button, a typed URL. \
   Deliberately distinct from the imperative browse:resource-open: drive and \
   report never share a channel, or the driver hears its own commands and one \
   viewer's arrival steers another's \
   page.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourcesRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse resources with optional filtering and \
   pagination\",\"properties\":{\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"default\":0,\"description\":\"How \
   many of the resources the filters admit are passed over before the page \
   begins.\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"default\":50,\"description\":\"The \
   most resources a page \
   has.\"}}},\"BrowseResourcesResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing \
   resources\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/ListResourcesResponse\"}},\"required\":[\"response\"]},\"BrowseRouterPushEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the browse panel requests a router \
   navigation\",\"properties\":{\"path\":{\"type\":\"string\"},\"reason\":{\"type\":\"string\"}},\"required\":[\"path\"]},\"BrowseTagSchemasRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse registered tag \
   schemas\",\"properties\":{}},\"BrowseTagSchemasResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing tag \
   schemas\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetTagSchemasResponse\"}},\"required\":[\"response\"]},\"BusEmitAccepted\":{\"type\":\"object\",\"description\":\"Result \
   of publishing one event. `subscribers` is the number of observers attached \
   to the target subject at dispatch \226\128\148 the GLOBAL subject for an \
   unscoped emit, the scoped one when `scope` is set. Zero means the signal \
   reached nobody: /bus/subscribe enforces no channel allowlist and the emit \
   handler publishes unconditionally, so a client can emit a channel no \
   participant subscribes to and otherwise receive a clean 202 with no way to \
   tell. Deliberately NOT named `delivered`: this is the count at dispatch, \
   and a subscriber may still drop the frame downstream, so the field is named \
   after what the server can actually \
   observe.\",\"properties\":{\"subscribers\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Observers \
   on the target subject when the event was dispatched. ABSENT means the \
   gateway could not count: under a broker signal plane (the KnowledgeBase \
   document's `spec.messaging.signal.type: nats`) the event is published to a \
   fabric whose observers the gateway cannot see. The one zero a broker plane \
   states is a registry operation's request with a `correlationId` that \
   reached nobody, which the broker itself reports (no responders). Never \
   defaulted: a zero here is the claim that nobody was listening, and a \
   gateway that did not observe that never makes \
   it.\"}}},\"BusEmitRequest\":{\"type\":\"object\",\"description\":\"One \
   event for the bus. `channel` names a channel of the bus registry \
   (specs/src/bus/registry.json) and `payload` must match the schema the \
   registry's `validate` names for it. `scope` publishes a resource-bound \
   broadcast to that resource's subscribers only; everything else is unscoped. \
   `clientId` and `correlationId` are routing facts beside the payload, never \
   inside \
   it.\",\"properties\":{\"channel\":{\"type\":\"string\",\"description\":\"A \
   channel of the bus \
   registry.\",\"minLength\":1},\"payload\":{\"type\":\"object\",\"description\":\"The \
   channel's payload, validated against the schema its registry entry names. \
   `_userId` and `_roles` are the gateway's to write: whatever a caller puts \
   there is \
   replaced.\",\"additionalProperties\":true},\"scope\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource scope of a resource-bound broadcast. Publishers of those \
   broadcasts only; a command or request never carries \
   one.\"},\"clientId\":{\"type\":\"string\",\"description\":\"The address \
   this request's reply is delivered to: the emit claims `correlationId` for \
   this clientId and the verified principal. Required when `channel` is a \
   registry operation's request and a correlationId is present; ignored \
   otherwise. An empty string counts as \
   absent.\"},\"correlationId\":{\"type\":\"string\",\"description\":\"Pairs a \
   reply with its request. On a registry operation's request it claims the id: \
   a second claim of a live id is refused with 409. Replies carry it back on \
   the frame, never in the \
   payload.\",\"minLength\":1}},\"required\":[\"channel\",\"payload\"]},\"BusEventMessage\":{\"type\":\"object\",\"description\":\"A \
   bus frame on the stream: `event: bus-event`, an `id:` line, and one `data:` \
   line holding the JSON-serialised BusFrame. This schema describes the \
   message with `data` already \
   parsed.\",\"properties\":{\"event\":{\"type\":\"string\",\"enum\":[\"bus-event\"]},\"id\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/PersistedEventId\"},{\"$ref\":\"#/components/schemas/ReplyEventId\"},{\"$ref\":\"#/components/schemas/EphemeralEventId\"}]},\"data\":{\"$ref\":\"#/components/schemas/BusFrame\"}},\"required\":[\"event\",\"id\",\"data\"],\"additionalProperties\":false},\"BusFrame\":{\"type\":\"object\",\"description\":\"One \
   frame of the bus stream, as the `data` line of a `bus-event` message \
   carries it (JSON-serialised on one line). `payload` is the channel's \
   payload as its registry entry declares it. A frame on a scoped subscription \
   carries the scope it was published on; a correlated reply carries the \
   `correlationId` of the request it \
   answers.\",\"properties\":{\"channel\":{\"type\":\"string\",\"minLength\":1,\"description\":\"A \
   channel of the bus registry \
   (specs/src/bus/registry.json).\"},\"correlationId\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   request this frame answers. Present on correlated replies; absent \
   otherwise.\"},\"payload\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"The \
   channel's payload. A replayed persisted event is the stored event itself, \
   whose `metadata.sequenceNumber` the message id \
   carries.\"},\"scope\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource scope the frame was published on. Present exactly when it arrived \
   through a `scoped` entry of the \
   subscription.\"}},\"required\":[\"channel\",\"payload\"],\"additionalProperties\":false},\"BusPingMessage\":{\"type\":\"object\",\"description\":\"The \
   heartbeat: `event: ping` with an empty `data:` line. The first is written \
   once the stream has caught up (after any replay), then one every \
   `x-xynolog-limits.heartbeatSeconds`. It carries no id, so it never disturbs \
   a client's last-seen \
   ids.\",\"properties\":{\"event\":{\"type\":\"string\",\"enum\":[\"ping\"]},\"data\":{\"type\":\"string\",\"maxLength\":0}},\"required\":[\"event\",\"data\"],\"additionalProperties\":false},\"BusResumeGap\":{\"type\":\"object\",\"description\":\"The \
   payload of `bus:resume-gap`: a scope's `lastEventId` could not be honoured, \
   so the client cannot trust that it has every persisted event of that scope \
   and must refetch what it caches for it. Written by the gateway, never by a \
   participant.\",\"properties\":{\"scope\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   scope of the subscription entry whose watermark \
   failed.\"},\"lastSeenId\":{\"type\":\"string\",\"description\":\"The \
   watermark the entry \
   carried.\"},\"reason\":{\"type\":\"string\",\"enum\":[\"unparseable-last-event-id\",\"scope-mismatch\",\"retention-exceeded\",\"query-error\"],\"description\":\"`unparseable-last-event-id`: \
   the watermark is not a PersistedEventId. `scope-mismatch`: it names another \
   scope. `retention-exceeded`: the record no longer holds the events after it \
   (what it still holds is replayed first). `query-error`: the record could \
   not be \
   read.\"}},\"required\":[\"scope\",\"lastSeenId\",\"reason\"],\"additionalProperties\":false},\"BusStreamMessage\":{\"description\":\"Every \
   message the bus stream carries. A client ignores an `event` it does not \
   know; the gateway writes no \
   other.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/BusEventMessage\"},{\"$ref\":\"#/components/schemas/BusPingMessage\"}]},\"BusSubscribeRequest\":{\"type\":\"object\",\"description\":\"Subscription \
   matrix for the bus stream. `global` channels are delivered unscoped; each \
   `scoped` entry subscribes the connection to one resource scope's channels, \
   optionally resuming from that scope's last-seen persisted event id. At \
   least one global channel or one scoped entry is required, and no scope may \
   appear in two \
   entries.\",\"properties\":{\"global\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"description\":\"Unscoped \
   channels to subscribe \
   to.\"},\"pendingReplies\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"maxItems\":256,\"description\":\"Correlation \
   ids of requests this client still awaits a reply to. The gateway writes \
   every reply it still retains for them (for \
   `x-xynolog-limits.replyRetentionSeconds` after it was published) as an \
   ordinary frame with its ReplyEventId, so a reply that also arrived live \
   dedups client-side. A client can have no more pending than it may have \
   unanswered requests, so this bound is also the number of unanswered \
   requests `POST /bus/emit` allows a \
   client.\"},\"scoped\":{\"type\":\"array\",\"description\":\"Per-resource-scope \
   subscriptions, at most 512 on one connection. Scopes must be unique across \
   entries.\",\"items\":{\"type\":\"object\",\"required\":[\"scope\",\"channels\"],\"additionalProperties\":false,\"properties\":{\"scope\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   scope (a \
   resourceId).\"},\"channels\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"description\":\"Channels \
   to subscribe within this \
   scope.\",\"minItems\":1},\"lastEventId\":{\"type\":\"string\",\"description\":\"This \
   scope's last-seen PersistedEventId. The gateway replays this scope's \
   persisted events after it \226\128\148 those on the entry's channels \
   \226\128\148 before the live tail, and writes a scoped `bus:resume-gap` \
   (BusResumeGap) when it cannot cover the \
   gap.\"}}},\"maxItems\":512},\"clientId\":{\"type\":\"string\",\"description\":\"Routing \
   address for correlated replies: a UUID minted once per bus-client lifetime \
   \226\128\148 per actor, not per connection, so it survives a reconnect and \
   two overlapping connections share it. A correlated reply is delivered to a \
   connection only when its request was emitted under the same clientId by the \
   same principal. Not authentication \226\128\148 the bearer token stays that \
   \226\128\148 and never echoed into any payload or broadcast \
   frame.\",\"minLength\":1}},\"additionalProperties\":false,\"required\":[\"clientId\"]},\"CloneResourceWithTokenResponse\":{\"type\":\"object\",\"properties\":{\"token\":{\"type\":\"string\",\"description\":\"Generated \
   clone token\"},\"expiresAt\":{\"type\":\"string\",\"description\":\"ISO \
   8601 timestamp when token \
   expires\"},\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"}},\"required\":[\"token\",\"expiresAt\",\"resource\"]},\"CommandError\":{\"type\":\"object\",\"description\":\"Error \
   response for failed bus commands. Replaces native Error objects on the \
   EventBus so payloads are serializable and \
   OpenAPI-typed.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"peer-unavailable\",\"not-found\",\"unauthorized\",\"none-pending\"],\"description\":\"Machine-readable \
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
   `not-found` \226\128\148 the resource this command addressed does not exist \
   in this knowledge base. A verdict, not a symptom: it is emitted only where \
   the answer comes from the event store, which is the system of record, and \
   never from a projection that may merely be lagging. Deterministic, so \
   unlike `peer-unavailable` retrying is pointless \226\128\148 and consumers \
   may act destructively on it (the SDK deletes a restored tab). Absence is \
   not denial: a future 'exists, but not for you' must travel as its own code, \
   never as this one. `unauthorized` \226\128\148 that code: the caller is \
   authenticated but not permitted to do what it asked. A verdict about the \
   CALLER, not the resource, so retrying under the same credential cannot \
   succeed and a consumer must never spin on it; emitted by `job:claim` for a \
   caller whose token carries no worker role. `none-pending` \226\128\148 a \
   declined claim, not an error: the queue holds no pending job of the \
   requested types. Nothing went wrong; the one code a consumer PARKS on, \
   meaning 'nothing to do until a wake-up'. Emitted by `job:claim` only. A \
   `job:claim` refusal carrying neither is unclassified \226\128\148 a \
   malformed record or a missing injection \226\128\148 and a consumer treats \
   it as 'log it, assume \
   nothing'.\"},\"message\":{\"type\":\"string\",\"description\":\"Human-readable \
   error \
   message\"},\"details\":{\"type\":\"string\",\"description\":\"Optional \
   additional context (stack trace, field name, \
   etc.)\"}},\"required\":[\"message\"]},\"CommentingJobParams\":{\"type\":\"object\",\"description\":\"What \
   a commenting job takes: passages of the resource are marked, each with a \
   comment the model \
   writes.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"commenting\"]},\"instructions\":{\"type\":\"string\",\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\"},\"tone\":{\"type\":\"string\",\"enum\":[\"scholarly\",\"explanatory\",\"conversational\",\"technical\"],\"description\":\"The \
   voice the comments are written \
   in.\"},\"density\":{\"type\":\"number\",\"description\":\"How many \
   annotations to aim for per 2000 words of the \
   resource.\"},\"language\":{\"type\":\"string\",\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"ContentFormat\":{\"type\":\"string\",\"description\":\"Content \
   format as a MIME type, optionally with parameters. The base type \
   (everything before the first ';') MUST be a SupportedMediaType; parameters \
   such as charset are preserved as metadata. Semantic validation happens in \
   code at the create/yield boundary \226\128\148 there is deliberately no \
   pattern here, the vocabulary lives in SupportedMediaType. Examples: \
   text/plain, text/plain; charset=iso-8859-1, text/markdown; \
   charset=windows-1252, image/png, \
   application/pdf\",\"examples\":[\"text/plain; \
   charset=utf-8\"]},\"ContextualSummaryResponse\":{\"type\":\"object\",\"properties\":{\"summary\":{\"type\":\"string\"},\"relevantFields\":{\"type\":\"object\",\"description\":\"What \
   the summary is of: the resource the annotation is on, and the annotation's \
   entity \
   types.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"resourceName\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"resourceId\",\"resourceName\",\"entityTypes\"],\"additionalProperties\":false},\"context\":{\"type\":\"object\",\"properties\":{\"before\":{\"type\":\"string\"},\"selected\":{\"type\":\"string\"},\"after\":{\"type\":\"string\"}},\"required\":[\"selected\"]}},\"required\":[\"summary\",\"relevantFields\",\"context\"]},\"CreateAnnotationRequest\":{\"type\":\"object\",\"properties\":{\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"target\":{\"$ref\":\"#/components/schemas/AnnotationTarget\"},\"body\":{\"$ref\":\"#/components/schemas/AnnotationBodies\",\"description\":\"Optional \
   body. Omit for annotations whose motivation alone is meaningful \
   (highlighting) or whose user-supplied content is empty. Shape matches \
   Annotation.body.\"}},\"required\":[\"target\",\"motivation\"]},\"CreateResourceResponse\":{\"type\":\"object\",\"description\":\"The \
   id of the resource an upload created. The Archivist answers it (200) once \
   it has stored the bytes and recorded the resource, and the gateway forwards \
   it (202), so the id is the one the record minted and its creation event is \
   persisted. What remains asynchronous is downstream projection: graph, views \
   and vectors settle \
   afterwards.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the newly created resource, as the record minted \
   it.\"}},\"required\":[\"resourceId\"]},\"CursorsPath\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   file a follower of the record keeps its cursors in: for each log of the \
   record it follows, the sequence number of the last event of it taken \
   (contract/TRANSPORT-CONTRACT.md \194\167 What repairs a passing frame). A \
   file of the service's own disk, never of the knowledge base: a service that \
   finds none starts each log as it starts one with no cursor, so losing it \
   costs time and never \
   correctness.\"},\"DirEntry\":{\"type\":\"object\",\"required\":[\"type\",\"name\",\"path\",\"mtime\"],\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"dir\"]},\"name\":{\"type\":\"string\",\"description\":\"Entry \
   name (basename)\"},\"path\":{\"type\":\"string\",\"description\":\"Path \
   relative to project \
   root\"},\"mtime\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"Last \
   modified time (ISO \
   8601)\"}},\"additionalProperties\":false},\"DirectoryEntry\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/FileEntry\"},{\"$ref\":\"#/components/schemas/DirEntry\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"file\":\"#/components/schemas/FileEntry\",\"dir\":\"#/components/schemas/DirEntry\"}},\"description\":\"One \
   entry in a directory listing: a file, which may carry the resource it was \
   ingested as, or a subdirectory. Tell them apart by `type`, which is \
   required on both and \
   single-valued.\"},\"DiscoveredKB\":{\"title\":\"DiscoveredKB\",\"type\":\"object\",\"description\":\"One \
   knowledge base the Xynolog launcher manages on this machine, as published \
   in the discovery document (see DiscoveryDocument). Endpoints and identity \
   only \226\128\148 never credentials; login remains the consumer's per-KB \
   business.\",\"properties\":{\"host\":{\"type\":\"string\",\"description\":\"Hostname \
   the KB is reachable on from this machine (always \\\"localhost\\\" \
   \226\128\148 local stacks bind locally and codespace KBs arrive through a \
   local port \
   forward)\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"Local \
   TCP port of the KB's API (the gateway port for a local stack; the allocated \
   forward port for a codespace \
   stack)\"},\"placement\":{\"$ref\":\"#/components/schemas/KbPlacement\",\"description\":\"Where \
   the stack actually runs. \\\"local\\\": containers on this machine. \
   \\\"codespace\\\": a GitHub-hosted VM whose KB is port-forwarded \
   here.\"},\"repo\":{\"type\":\"string\",\"description\":\"owner/name GitHub \
   slug \226\128\148 present for codespace placements, where the repo is the \
   stack's identity\"},\"did\":{\"type\":\"string\",\"description\":\"The KB's \
   did:web identifier, from its committed .xynolog/config.yaml \226\128\148 \
   \\\"did:web:\\\" + its site.domain, verbatim. REQUIRED: a KB that declares \
   no domain has no identity to publish, and the launcher refuses to start it \
   rather than inventing or defaulting one. NOT unique within a document: a \
   did names the knowledge base, not a running copy of it, so a local clone \
   and a codespace of the same repo legitimately share one and both are \
   published. host:port is the unique field (at most one entry per address), \
   so consumers look up by ADDRESS and use the did to VERIFY that the copy \
   they reached is the KB they meant \226\128\148 an address alone cannot say \
   which KB is which, and an identity alone cannot say which \
   copy.\"},\"siteName\":{\"type\":\"string\",\"description\":\"Human-readable \
   site name from the KB's .xynolog/config.yaml (site.siteName), for \
   display\"},\"managedBy\":{\"type\":\"string\",\"description\":\"The agent \
   that owns this entry's lifecycle (the launcher writes \
   \\\"xynolog-launcher\\\"). Consumers treat managed entries as authoritative \
   for themselves \226\128\148 upsert on appearance, remove on disappearance \
   \226\128\148 and never touch entries they did not \
   write.\"}},\"required\":[\"host\",\"port\",\"placement\",\"did\",\"managedBy\"]},\"DiscoveryDocument\":{\"title\":\"DiscoveryDocument\",\"type\":\"object\",\"description\":\"The \
   launcher's KB discovery document \226\128\148 the schema authority for \
   <stateDir>/discovery/kbs.json, which the Xynolog CLI (xynolog/cli) \
   regenerates on every stack mutation and the Browser container mounts \
   read-only at /discovery. NOT an API endpoint: a static document fetched \
   same-origin by browsers (via the Browser's static server). An empty kbs \
   list is meaningful (\\\"the launcher manages nothing right now\\\") and \
   distinct from an absent \
   file.\",\"properties\":{\"version\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"enum\":[1],\"description\":\"Document \
   schema version. Consumers MUST check it and ignore documents they do not \
   understand.\"},\"kbs\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/DiscoveredKB\"},\"description\":\"Every \
   KB the launcher currently manages, local and \
   forwarded\"}},\"required\":[\"version\",\"kbs\"]},\"DurabilityEvidence\":{\"type\":\"string\",\"enum\":[\"acknowledged\",\"probe-confirmed\",\"probe-refused\",\"probe-unreachable\"],\"description\":\"How \
   a job's annotations were established as durable \226\128\148 the \
   OBSERVATION, never a conclusion drawn from it. 'acknowledged': the event \
   log confirmed the batch (mark:commit-ok). 'probe-confirmed': the \
   acknowledgement was lost and a later read found the batch's last annotation \
   present \226\128\148 true, but a weaker claim than an ack, since it rests \
   on the log appending a batch in order and stopping at the first failure. \
   'probe-refused': the read returned a failure reply; note this does NOT \
   assert the annotations are absent, because a read that failed for its own \
   reasons answers on the same channel. 'probe-unreachable': no answer came at \
   all, so nothing was established either way. ABSENT means the question never \
   arose \226\128\148 a job that committed no annotations. Never defaulted: a \
   manufactured value here is a claim nobody made, in a log nobody can \
   rewrite.\"},\"Engine\":{\"type\":\"object\",\"description\":\"An engine: an \
   inference provider and a model, which software does a job or an actor's \
   step with. An engine is not a principal: the principal that used one names \
   it on each write it produced with it (`generator`). A person who does a job \
   uses \
   none.\",\"properties\":{\"provider\":{\"$ref\":\"#/components/schemas/InferenceProvider\"},\"model\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   model identifier, as the provider names \
   it.\"}},\"required\":[\"provider\",\"model\"],\"additionalProperties\":false},\"EngineEntry\":{\"type\":\"object\",\"description\":\"One \
   of the knowledge base's engines: a provider and a model its Inference \
   document names, and the jobs the document has it used for. An engine is not \
   a principal: whichever worker claims a job does it, under its own account, \
   and names on each write the engine it used, if any. Carries no inference \
   limits: the services that hold the inference credentials report those \
   (InferenceLimitsResult).\",\"properties\":{\"engine\":{\"$ref\":\"#/components/schemas/Engine\"},\"jobs\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/JobFilter\"},\"description\":\"The \
   jobs the knowledge base's Inference document has this engine used for, as a \
   claim names them. Absent for an engine only Librarian actors \
   ask.\"}},\"required\":[\"engine\"],\"additionalProperties\":false},\"EngineLimits\":{\"type\":\"object\",\"description\":\"The \
   discovered limits of one \
   engine.\",\"properties\":{\"engine\":{\"$ref\":\"#/components/schemas/Engine\"},\"limits\":{\"$ref\":\"#/components/schemas/InferenceLimits\"}},\"required\":[\"engine\",\"limits\"],\"additionalProperties\":false},\"EnrichedResourceEvent\":{\"type\":\"object\",\"description\":\"Wire \
   format for persisted events delivered over the bus SSE stream (GET \
   /bus/subscribe). Extends StoredEventResponse with optional enrichment \
   fields the EventStore populates from the materialized view at publish time \
   (persistence \226\134\146 view \226\134\146 enrich \226\134\146 \
   notification). Subscribers read the enrichment fields directly to update \
   local caches without an additional \
   fetch.\",\"allOf\":[{\"$ref\":\"#/components/schemas/StoredEventResponse\"},{\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\",\"description\":\"Populated \
   for events that mutate an annotation (mark:added, mark:body-updated, \
   mark:removed). Carries the post-materialization annotation as it exists in \
   the view, so subscribers can update local caches in-place without \
   refetching. Absent for events that don't touch \
   annotations.\"}}}]},\"EntityTagChangedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:entity-tag-added and mark:entity-tag-removed domain \
   events\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"EntityTypeAddedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for frame:entity-type-added domain event (system-level, no resourceId \
   \226\128\148 fan-out is \
   global)\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"EntityTypesProjection\":{\"type\":\"object\",\"description\":\"The \
   knowledge base's entity-type vocabulary: the file \
   `projections/__system__/entitytypes.json` under the state directory, the \
   sum of the `frame:entity-type-added` events. Written as JSON indented by \
   two \
   spaces.\",\"properties\":{\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"uniqueItems\":true,\"description\":\"Every \
   entity type added, each once, \
   sorted.\"}},\"required\":[\"entityTypes\"],\"additionalProperties\":false},\"EphemeralEventId\":{\"type\":\"string\",\"description\":\"`e-<publishId>` \
   \226\128\148 the id of any other frame, given once when the frame is \
   published: the same on every connection that carries it, through every \
   replica, so a copy arriving on two connections (a reconnect overlap) \
   dedups. Never a resumption \
   watermark.\",\"pattern\":\"^e-[^:]+$\"},\"ErrorResponse\":{\"type\":\"object\",\"description\":\"The \
   body of every error the gateway answers, whatever the status and whatever \
   the route \226\128\148 including a path it does not \
   serve.\",\"properties\":{\"error\":{\"type\":\"string\",\"description\":\"What \
   went wrong, in a \
   sentence.\"},\"code\":{\"type\":\"string\",\"description\":\"A \
   machine-readable class, when the route defines \
   one.\"},\"hint\":{\"type\":\"string\",\"description\":\"What the caller can \
   do about it, when there is something to \
   say.\"},\"details\":{}},\"required\":[\"error\"]},\"EventMetadata\":{\"type\":\"object\",\"description\":\"Metadata \
   added at persistence time. Part of every StoredEvent. Integrity is provided \
   by git at the commit level (when gitSync is enabled), not by in-event \
   metadata \
   fields.\",\"properties\":{\"sequenceNumber\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Monotonic \
   position in the event log (ordering \
   authority)\"}},\"required\":[\"sequenceNumber\"]},\"ExtractedText\":{\"description\":\"A \
   successful extraction: the anchored text plus its provenance. The \
   'extracted' member of ExtractionOutcome, the record the anchored-text store \
   holds.\",\"allOf\":[{\"$ref\":\"#/components/schemas/AnchoredText\"},{\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"extracted\"],\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `method`.\"},\"method\":{\"$ref\":\"#/components/schemas/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/components/schemas/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/components/schemas/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"description\":\"1-indexed \
   pages this extraction could not read \226\128\148 present only for \
   partially covered documents (class \
   C).\"}},\"required\":[\"kind\",\"method\"]}]},\"ExtractionDeclined\":{\"type\":\"object\",\"description\":\"A \
   named decline: extraction ran and yielded nothing, by class. A first-class, \
   cacheable outcome \226\128\148 'we ran and there was nothing' costs a full \
   recognition pass to \
   discover.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"declined\"],\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `declined`.\"},\"declined\":{\"$ref\":\"#/components/schemas/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"kind\",\"declined\"]},\"ExtractionDeclinedReason\":{\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"],\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"},\"ExtractionMethod\":{\"type\":\"string\",\"enum\":[\"text-passthrough\",\"pdf-text-layer\",\"table\",\"form\",\"ocr\"],\"description\":\"How \
   a text was extracted: a plain text taken as it is, a PDF's text layer read, \
   a grid written as rows, a filled form's values read, or pixels read by \
   OCR.\"},\"ExtractionOutcome\":{\"description\":\"The full outcome of text \
   extraction for one representation \226\128\148 the record the anchored-text \
   store holds and the wire serves. Discriminated on `kind`: 'extracted' \
   \226\128\148 the anchored text with its provenance; 'declined' \226\128\148 \
   a named decline. ocrConfidence is extraction quality for operators, \
   deliberately not anchor \
   confidence.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ExtractedText\"},{\"$ref\":\"#/components/schemas/ExtractionDeclined\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/components/schemas/ExtractedText\",\"declined\":\"#/components/schemas/ExtractionDeclined\"}}},\"FailureClass\":{\"type\":\"string\",\"enum\":[\"transient\",\"deterministic\",\"withheld\"],\"description\":\"The \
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
   attempt.\"},\"FileEntry\":{\"type\":\"object\",\"required\":[\"type\",\"name\",\"path\",\"size\",\"mtime\",\"tracked\"],\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"file\"]},\"name\":{\"type\":\"string\",\"description\":\"Entry \
   name (basename)\"},\"path\":{\"type\":\"string\",\"description\":\"Path \
   relative to project \
   root\"},\"size\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"File \
   size in \
   bytes\"},\"mtime\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"Last \
   modified time (ISO \
   8601)\"},\"tracked\":{\"type\":\"boolean\",\"description\":\"True if this \
   file is a tracked resource in the Knowledge \
   Base\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   ID (only when tracked is \
   true)\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types assigned to this resource (only when tracked is \
   true)\"},\"annotationCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Number \
   of annotations on this resource (only when tracked is \
   true)\"},\"creator\":{\"type\":\"string\",\"description\":\"DID of the \
   resource's creator \226\128\148 the first of its derived `wasAttributedTo`, \
   the requester as the knowledge base recorded it (only when tracked is \
   true)\"}},\"additionalProperties\":false},\"FragmentSelector\":{\"type\":\"object\",\"description\":\"W3C \
   Web Annotation FragmentSelector for media fragment identifiers (RFC 3778 \
   for \
   PDFs)\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"type\":\"string\",\"description\":\"Media \
   fragment identifier (e.g., 'page=1&viewrect=100,200,50,30' for \
   PDF)\",\"examples\":[\"page=1&viewrect=100,200,50,30\"]},\"conformsTo\":{\"type\":\"string\",\"description\":\"URI \
   identifying the fragment syntax \
   specification\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\"]}},\"required\":[\"type\",\"value\"]},\"FrameAddEntityTypeCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to add a new entity type to the KB's vocabulary. Carried on the \
   `frame:add-entity-type` channel \226\128\148 Frame is the schema-layer flow \
   that owns vocabulary \
   writes.\",\"properties\":{\"tag\":{\"type\":\"string\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}},\"required\":[\"tag\"]},\"FrameAddTagSchemaCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to register a tag schema with the KB's runtime registry. Carried on \
   the `frame:add-tag-schema` channel \226\128\148 Frame is the schema-layer \
   flow that owns vocabulary writes. Most-recent registration of a given \
   `schema.id` wins; the projection reflects the latest content. Identical \
   re-registrations are silent; differing content overwrites and logs a \
   warning.\",\"properties\":{\"schema\":{\"$ref\":\"#/components/schemas/TagSchema\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}},\"required\":[\"schema\"]},\"GatherAnnotationComplete\":{\"type\":\"object\",\"description\":\"Completion \
   payload emitted on the gather:annotation-complete bus channel when \
   annotation context gathering \
   finishes.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation whose context was \
   gathered\"},\"response\":{\"$ref\":\"#/components/schemas/GatheredContext\",\"description\":\"The \
   gathered annotation context (unified GatheredContext, \
   focus.kind:'annotation')\"}},\"required\":[\"annotationId\",\"response\"]},\"GatherAnnotationOptions\":{\"type\":\"object\",\"description\":\"Optional \
   configuration for an annotation-focus gather, which windows text around a \
   mark. Distinct from the resource-focus options (depth / maxResources / \
   includeContent / includeSummary), which traverse the resource \
   graph.\",\"properties\":{\"includeSourceContext\":{\"type\":\"boolean\",\"default\":true,\"description\":\"Whether \
   to include source context in the gathered \
   result\"},\"includeTargetContext\":{\"type\":\"boolean\",\"default\":true,\"description\":\"Whether \
   to include target context in the gathered \
   result\"},\"contextWindow\":{\"type\":\"integer\",\"minimum\":100,\"maximum\":5000,\"default\":1000,\"description\":\"How \
   much of the text on each side of the annotation to include, counted in \
   Unicode code \
   points\"}}},\"GatherAnnotationRequest\":{\"type\":\"object\",\"description\":\"Request \
   payload sent on the gather:requested bus channel to gather context for an \
   annotation.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation to gather context \
   for\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource the annotation belongs \
   to\"},\"options\":{\"$ref\":\"#/components/schemas/GatherAnnotationOptions\"}},\"required\":[\"annotationId\",\"resourceId\"]},\"GatherFailed\":{\"description\":\"The \
   payload of `gather:failed`: a CommandError that names the annotation whose \
   context could not be \
   gathered.\",\"allOf\":[{\"$ref\":\"#/components/schemas/CommandError\"},{\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   annotation the gather was asked \
   for.\"}},\"required\":[\"annotationId\"]}]},\"GatherReferencedByRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the annotations elsewhere that refer to a resource. The Librarian \
   answers from the \
   graph.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\",\"description\":\"The \
   one motivation the annotations answered have. Every annotation that refers \
   to the resource is answered where none is \
   stated.\"}},\"required\":[\"resourceId\"]},\"GatherReferencedByResult\":{\"type\":\"object\",\"description\":\"The \
   annotations elsewhere that refer to a \
   resource\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/GetReferencedByResponse\"}},\"required\":[\"response\"]},\"GatherResourceComplete\":{\"type\":\"object\",\"description\":\"Completion \
   payload emitted on the gather:resource-complete bus channel when resource \
   context gathering \
   finishes.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource whose context was \
   gathered\"},\"response\":{\"$ref\":\"#/components/schemas/GatheredContext\",\"description\":\"The \
   gathered resource context (unified GatheredContext, \
   focus.kind:'resource')\"}},\"required\":[\"resourceId\",\"response\"]},\"GatherResourceFailed\":{\"description\":\"The \
   payload of `gather:resource-failed`: a CommandError that names the resource \
   whose context could not be \
   gathered.\",\"allOf\":[{\"$ref\":\"#/components/schemas/CommandError\"},{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the gather was asked \
   for.\"}},\"required\":[\"resourceId\"]}]},\"GatherResourceRequest\":{\"type\":\"object\",\"description\":\"Request \
   payload sent on the gather:resource-requested bus channel to gather context \
   for a \
   resource.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource to gather context \
   for\"},\"options\":{\"$ref\":\"#/components/schemas/GatherResourceRequestOptions\"}},\"required\":[\"resourceId\",\"options\"]},\"GatherResourceRequestOptions\":{\"type\":\"object\",\"properties\":{\"depth\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":3,\"description\":\"How \
   many links out from the resource the knowledge graph reaches, nearest \
   first: 1 is what the resource links to and what cites it, and each further \
   link out adds what those link to and what cites \
   them\"},\"maxResources\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":200,\"description\":\"Maximum \
   number of related resources to \
   include\"},\"includeContent\":{\"type\":\"boolean\",\"description\":\"Whether \
   to include resource content in the gathered \
   result\"},\"includeSummary\":{\"type\":\"boolean\",\"description\":\"Whether \
   to include resource summaries in the gathered \
   result\"},\"excludeEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types to exclude from the semantic recall built into this context \
   (caller-supplied; e.g. a chat consumer passes ['Question'] so prior \
   questions never ground answer generation). Optional; default \
   none.\"}},\"required\":[\"depth\",\"maxResources\",\"includeContent\",\"includeSummary\"],\"description\":\"Gathering \
   configuration\"},\"GatherSummaryRequest\":{\"type\":\"object\",\"description\":\"Request \
   to generate an AI summary of an \
   annotation\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"annotationId\",\"resourceId\"]},\"GatheredContext\":{\"type\":\"object\",\"description\":\"Context \
   gathered for a gather.* call \226\128\148 consumed by yield.* (generation) \
   and the matcher. A shared base (graph, semanticContext, metadata, \
   inferredRelationshipSummary) plus a discriminated `focus` that names the \
   anchor: an annotation or a whole \
   resource.\",\"properties\":{\"focus\":{\"description\":\"The gather anchor. \
   Discriminated on \
   `kind`.\",\"oneOf\":[{\"type\":\"object\",\"description\":\"Annotation-anchored \
   focus.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\",\"description\":\"The \
   annotation this context was gathered \
   for\"},\"sourceResource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\",\"description\":\"The \
   resource containing the \
   annotation\"},\"selected\":{\"type\":\"object\",\"description\":\"Text \
   context around the annotation \
   target\",\"properties\":{\"before\":{\"type\":\"string\",\"description\":\"Text \
   appearing before the selected \
   passage\"},\"text\":{\"type\":\"string\",\"description\":\"The selected \
   text passage (the annotation \
   target)\"},\"after\":{\"type\":\"string\",\"description\":\"Text appearing \
   after the selected \
   passage\"}},\"required\":[\"text\"]},\"userHint\":{\"type\":\"string\",\"description\":\"User-provided \
   hint to supplement or replace the selected text for search and \
   generation\"},\"targetResource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\",\"description\":\"The \
   resource the annotation links to, if it is a resolved reference. Dormant \
   capability \226\128\148 produced/exposed but not yet \
   consumed.\"},\"targetContext\":{\"type\":\"object\",\"description\":\"Context \
   about the annotation's link target. Dormant \226\128\148 produced/exposed \
   but not yet \
   consumed.\",\"properties\":{\"content\":{\"type\":\"string\"},\"summary\":{\"type\":\"string\"}},\"required\":[\"content\"]}},\"required\":[\"kind\",\"annotation\",\"sourceResource\"]},{\"type\":\"object\",\"description\":\"Whole-resource \
   focus.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\",\"description\":\"The \
   resource this context was gathered \
   for\"},\"summary\":{\"type\":\"string\"},\"suggestedReferences\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"content\":{\"type\":\"object\",\"description\":\"Resource \
   content (included when \
   requested)\",\"properties\":{\"main\":{\"type\":\"string\",\"description\":\"Content \
   of the focal \
   resource\"},\"related\":{\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"description\":\"Map \
   of related resource IDs to their \
   content\"}}}},\"required\":[\"kind\",\"resource\"]}]},\"graph\":{\"$ref\":\"#/components/schemas/KnowledgeGraph\",\"description\":\"Knowledge \
   graph backbone \226\128\148 resources AND annotations as typed nodes. The \
   flattened views (connections, citedBy, siblings) are derived from \
   this.\"},\"semanticContext\":{\"type\":\"object\",\"description\":\"Semantically \
   similar passages from across the knowledge base, found via vector \
   search\",\"properties\":{\"similar\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/SemanticMatch\"},\"description\":\"Passages \
   ranked by cosine similarity to the focal \
   text\"},\"excludedEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types excluded from this recall \226\128\148 a record of how `similar` was \
   filtered (e.g. ['Question'] so answer-generation never surfaces prior \
   questions). Absent when no exclusion was \
   applied.\"}},\"required\":[\"similar\"]},\"metadata\":{\"type\":\"object\",\"description\":\"Context \
   metadata about the focal anchor and its \
   source\",\"properties\":{\"resourceType\":{\"type\":\"string\",\"description\":\"Type \
   of source resource (e.g., 'document', 'image', \
   'video')\"},\"language\":{\"type\":\"string\",\"description\":\"BCP 47 \
   language tag of source \
   content\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types associated with the focal \
   anchor\"},\"entityTypeFrequencies\":{\"type\":\"object\",\"description\":\"Global \
   frequency counts for entity types (for IDF-like weighting). A KB-wide \
   statistic, not a neighborhood property \226\128\148 kept here rather than \
   on the \
   graph.\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}}}},\"inferredRelationshipSummary\":{\"type\":\"string\",\"description\":\"LLM-generated \
   summary of the focal anchor's relationships in the knowledge \
   graph\"}},\"required\":[\"focus\",\"graph\",\"metadata\"]},\"GenerationJobParams\":{\"description\":\"The \
   parameters of a `yield` job: what it is asked to make \
   (GenerationJobRequest) and the gathered context it is made from. The job's \
   resource is derived from `context.focus` by the dispatcher (resource focus \
   \226\134\146 focus.resource; annotation focus \226\134\146 \
   focus.sourceResource, with the worker binding to focus.annotation), and the \
   dispatcher refuses a parameter this schema does not \
   name.\",\"allOf\":[{\"$ref\":\"#/components/schemas/GenerationJobRequest\"},{\"type\":\"object\",\"properties\":{\"context\":{\"$ref\":\"#/components/schemas/GatheredContext\",\"description\":\"The \
   gathered context that grounds the generation. Its `focus` names the anchor: \
   the DISPATCHER derives the job's resourceId from it (resource focus \
   \226\134\146 focus.resource; annotation focus \226\134\146 \
   focus.sourceResource, with the worker auto-binding to focus.annotation) and \
   REJECTS a caller-supplied id \226\128\148 the context is authoritative. \
   Under `cite`, the ids its embedding carries are the only valid citation \
   targets.\"}},\"required\":[\"context\"]}]},\"GenerationJobRequest\":{\"type\":\"object\",\"description\":\"What \
   a `yield` job is asked to make: every parameter of GenerationJobParams but \
   its `context`, the input the resource is made from. It is what an \
   announcement of the job \
   carries.\",\"properties\":{\"title\":{\"type\":\"string\",\"description\":\"Title \
   of the generated resource. Not empty: the gateway refuses a `job:create` \
   whose title \
   is.\",\"minLength\":1},\"storageUri\":{\"type\":\"string\",\"description\":\"Storage \
   URI for the generated resource's content \226\128\148 AUTHORITATIVE: the \
   worker writes exactly here and never derives a location from the title. Not \
   empty, and there is no fallback: the gateway refuses a `job:create` whose \
   storageUri \
   is.\",\"minLength\":1},\"prompt\":{\"type\":\"string\",\"description\":\"Refining \
   instruction, composed with `task` (task = what, prompt = \
   how).\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity-type \
   tags to stamp on the synthesized resource. Used both as a prompt bias for \
   the generation worker and as the `entityTypes` set on the resulting \
   resource.\"},\"language\":{\"type\":\"string\",\"description\":\"Annotation/resource \
   body locale \226\128\148 language the generated resource is written in \
   (typically the user's UI locale). \
   BCP-47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"Source-resource \
   locale \226\128\148 language of the resource being referenced, used in the \
   prompt so the LLM understands embedded source-context snippets when source \
   \226\137\160 target language. \
   BCP-47.\"},\"temperature\":{\"type\":\"number\",\"description\":\"Sampling \
   temperature forwarded to the \
   model.\"},\"maxTokens\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Output \
   token budget forwarded to the model. Length never determines \
   structure.\"},\"outputMediaType\":{\"$ref\":\"#/components/schemas/SupportedMediaType\",\"description\":\"Requested \
   media type of the generated resource's content. Default `text/markdown` at \
   the worker, which validates it against its supported output set and FAILS \
   the job for anything it can't write \226\128\148 not a silent \
   fallback.\"},\"task\":{\"type\":\"string\",\"description\":\"What the model \
   is asked to produce \226\128\148 the prompt's framing verb. Canonical \
   values ('resource', 'answer', 'summary') map to the worker's tested \
   framings; any other string is used VERBATIM as the framing instruction \
   (loud degrade: the worker warns, never silently falls back). Unset \
   \226\135\146 'resource' (article \
   framing).\"},\"structure\":{\"type\":\"string\",\"description\":\"How the \
   output is internally segmented \226\128\148 shape for text-bearing media, \
   subordinate to `outputMediaType` (never its peer). Canonical values: \
   'prose' (flowing paragraphs), 'sections' (titled sections + title), 'chat' \
   (speaker-labeled turns); any other string becomes a freeform \\\"organize \
   as: \226\128\166\\\" directive (loud degrade). Unset \226\135\146 NO \
   structure directive at all \226\128\148 the task framing and the model \
   determine shape.\"},\"cite\":{\"type\":\"boolean\",\"description\":\"Ask \
   the model to cite its sources, by the ids the gathered context labels its \
   passages with. The model wraps the words a source supports as `[[<id>: \
   <claim>]]`, the ids of several sources separated by commas; a bare \
   `[[<id>]]` is replaced by the source's name. The worker checks every id \
   against the gathered context (an id it did not show is dropped, with a \
   warning), takes every token out of the stored content, and mints a W3C \
   linking annotation on the new resource over exactly the words each token \
   cites.\"}},\"required\":[\"title\",\"storageUri\"]},\"GetAnnotationHistoryResponse\":{\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AttributedEvent\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"events\",\"total\",\"annotationId\",\"resourceId\"]},\"GetAnnotationResponse\":{\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\"},\"resource\":{\"anyOf\":[{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},{\"type\":\"null\"}]},\"resolvedResource\":{\"anyOf\":[{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},{\"type\":\"null\"}]}},\"required\":[\"annotation\",\"resource\",\"resolvedResource\"]},\"GetAnnotationsResponse\":{\"type\":\"object\",\"properties\":{\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Total \
   number of \
   annotations\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\",\"description\":\"Motivation \
   filter applied (if \
   any)\"}},\"required\":[\"annotations\",\"total\"]},\"GetEntityTypesResponse\":{\"type\":\"object\",\"properties\":{\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"entityTypes\"]},\"GetEventsResponse\":{\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AttributedEvent\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"events\",\"total\",\"resourceId\"]},\"GetReferencedByResponse\":{\"type\":\"object\",\"properties\":{\"referencedBy\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/GetReferencedByResponseReferencedByItem\"}}},\"required\":[\"referencedBy\"]},\"GetReferencedByResponseReferencedByItem\":{\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Reference \
   annotation \
   ID\"},\"resourceName\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Name \
   of the resource containing the reference. Absent where no description of \
   that resource is held, and where its name is \
   empty.\"},\"target\":{\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"ID \
   of resource containing the \
   reference\"},\"selector\":{\"type\":\"object\",\"properties\":{\"exact\":{\"type\":\"string\",\"description\":\"The \
   selected text that references this \
   resource\"}},\"required\":[\"exact\"]}},\"required\":[\"source\",\"selector\"]}},\"required\":[\"id\",\"target\"]},\"GetResourceByTokenResponse\":{\"type\":\"object\",\"properties\":{\"sourceResource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"expiresAt\":{\"type\":\"string\",\"description\":\"ISO \
   8601 timestamp when token \
   expires\"}},\"required\":[\"sourceResource\",\"expiresAt\"]},\"GetResourceResponse\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"},\"description\":\"All \
   annotations for the resource (highlights, references, assessments, \
   etc.)\"}},\"required\":[\"resource\",\"annotations\"]},\"GetTagSchemasResponse\":{\"type\":\"object\",\"properties\":{\"tagSchemas\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/TagSchema\"}}},\"required\":[\"tagSchemas\"]},\"GraphAnnotationNode\":{\"type\":\"object\",\"description\":\"An \
   annotation's graph presence. The node IS the annotation, so the full W3C \
   object is required \226\128\148 selectors and body included, which is what \
   lets a client place context annotations without a second fetch. Citations \
   ride here too: an inbound reference is its linking annotation, anchored by \
   an `annotation-of` edge to the resource it lives on and a `cites` edge to \
   the focal \
   resource.\",\"properties\":{\"id\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   AnnotationId \226\128\148 the same value as \
   annotation.id\"},\"type\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"label\":{\"type\":\"string\",\"description\":\"The \
   annotation's motivation, as a display \
   label\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types carried by the \
   annotation\"},\"annotation\":{\"$ref\":\"#/components/schemas/Annotation\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\",\"annotation\"]},\"GraphResourceNode\":{\"type\":\"object\",\"description\":\"A \
   resource's presence in the gathered knowledge \
   graph.\",\"properties\":{\"id\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource's \
   ResourceId\"},\"type\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"label\":{\"type\":\"string\",\"description\":\"The \
   resource's display name \226\128\148 its raw id when the resource's view \
   was missing at build \
   time\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types on the \
   resource\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\"]},\"HealthResponse\":{\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\"},\"message\":{\"type\":\"string\"},\"version\":{\"type\":\"string\"},\"timestamp\":{\"type\":\"string\"}},\"required\":[\"status\",\"message\",\"version\",\"timestamp\"],\"description\":\"Liveness: \
   the process is up and serving. It asks nothing of the Archivist or the \
   broker \226\128\148 a gateway that cannot reach them refuses to start, so \
   one that answers here got past both at \
   boot.\"},\"HighlightingJobParams\":{\"type\":\"object\",\"description\":\"What \
   a highlighting job takes: passages of the resource worth a reader's \
   attention are marked, with no text of the job's \
   own.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"highlighting\"]},\"instructions\":{\"type\":\"string\",\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\"},\"density\":{\"type\":\"number\",\"description\":\"How many \
   annotations to aim for per 2000 words of the \
   resource.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"HttpEndpoint\":{\"type\":\"object\",\"description\":\"A \
   knowledge base reached through its gateway, over HTTP. The gateway's origin \
   is the protocol, the host in lowercase and the port; a host that is not a \
   host's name is refused before it is put into a URL \
   (specs/src/session/gateway-url-cases.json).\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"http\"],\"description\":\"Discriminant: \
   the endpoint is a gateway reached over \
   HTTP.\"},\"host\":{\"type\":\"string\",\"description\":\"The gateway's \
   host, as a person or a discovery document gave \
   it.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   gateway's \
   port.\"},\"protocol\":{\"type\":\"string\",\"enum\":[\"http\",\"https\"],\"description\":\"What \
   the gateway is reached \
   over.\"}},\"required\":[\"kind\",\"host\",\"port\",\"protocol\"]},\"InferenceLimits\":{\"type\":\"object\",\"description\":\"A \
   provider's actual ceilings for a model, discovered from the provider itself \
   (Anthropic Models API; Ollama /api/show) \226\128\148 never hand-maintained \
   constants. Semantics differ by provider shape: Anthropic reports maximum \
   input tokens in contextTokens with a separate output ceiling in \
   maxOutputTokens; Ollama reports the shared input+output window and mirrors \
   it into both fields (there is no separate output ceiling), so \
   maxOutputTokens === contextTokens signals a shared \
   window.\",\"properties\":{\"contextTokens\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   context window in tokens. Anthropic: maximum input tokens (output has its \
   own ceiling). Ollama: the shared input+output \
   window.\"},\"maxOutputTokens\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Maximum \
   output tokens per generation. Equal to contextTokens when the provider has \
   a single shared \
   window.\"},\"acceptsTemperature\":{\"type\":\"boolean\",\"description\":\"Whether \
   this engine accepts a caller-supplied sampling temperature, measured \
   against the provider (Anthropic: an active probe at discovery, because some \
   models reject the parameter outright and the Models API does not say; \
   Ollama: always true). Consumers treat only an explicit false as 'hide \
   temperature controls' \226\128\148 absence means no \
   claim.\"}},\"required\":[\"contextTokens\",\"maxOutputTokens\"]},\"InferenceLimitsRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the inference limits of the engines one service holds a client for. \
   Answered on job:limits-requested by the worker, and on \
   gather:limits-requested and match:limits-requested by the librarian: each \
   service that holds an inference credential reports for its own engines, so \
   no other service needs \
   one.\",\"properties\":{}},\"InferenceLimitsResult\":{\"type\":\"object\",\"description\":\"The \
   inference limits one service discovered for the engines it holds a client \
   for. An engine whose discovery is currently unavailable is \
   absent.\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"limits\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/EngineLimits\"}}},\"required\":[\"limits\"]}},\"required\":[\"response\"]},\"InferenceProvider\":{\"type\":\"string\",\"description\":\"The \
   inference provider: who serves the model. `anthropic`, `google`, `openai` \
   and `together` are those companies' own APIs. `llamacpp`, `ollama` and \
   `vllm` are servers a deployment runs or reaches, each named for the \
   server's \
   software.\",\"enum\":[\"anthropic\",\"google\",\"llamacpp\",\"ollama\",\"openai\",\"together\",\"vllm\"]},\"Job\":{\"description\":\"A \
   job as the dispatcher holds it. Its `status` decides which timestamps and \
   outcome fields it carries. It is what a claim returns (`job:claimed`, \
   always `running`) and what the queue stores, inside a \
   JobRecord.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/JobPending\"},{\"$ref\":\"#/components/schemas/JobRunning\"},{\"$ref\":\"#/components/schemas/JobComplete\"},{\"$ref\":\"#/components/schemas/JobFailed\"},{\"$ref\":\"#/components/schemas/JobCancelled\"}],\"discriminator\":{\"propertyName\":\"status\",\"mapping\":{\"pending\":\"#/components/schemas/JobPending\",\"running\":\"#/components/schemas/JobRunning\",\"complete\":\"#/components/schemas/JobComplete\",\"failed\":\"#/components/schemas/JobFailed\",\"cancelled\":\"#/components/schemas/JobCancelled\"}}},\"JobAssignCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command the dispatcher emits, under its own service identity, immediately \
   after it accepts a job:claim \226\128\148 the correlated job:claimed reply \
   is unchanged. The Stower persists it as job:assigned. It is the one fact \
   only the dispatcher can vouch for: which holder took which job, and who \
   requested it. A later write citing `jobId` is checked against the holder \
   and its `creator` derived from the requester by reading the resource's own \
   log, with nothing outside the \
   record.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   job's resource \226\128\148 for a generation, the source it generates from. \
   The assignment is persisted on this resource's \
   log.\"},\"holder\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the claimant whose claim was accepted \226\128\148 the `_userId` the \
   gateway stamped on the job:claim, restated by the \
   dispatcher.\"},\"requester\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the emitter of the job:create that produced this job \226\128\148 the \
   `_userId` the gateway stamped on that create, restated by the \
   dispatcher.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"holder\",\"requester\"]},\"JobAssignedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for job:assigned \226\128\148 the dispatcher's own record that it accepted \
   a claim. Emitted by the dispatcher under its service identity after a \
   successful job:claim (the correlated job:claimed reply is unchanged). This \
   is the one fact only the dispatcher can vouch for: which holder took which \
   job, and who requested it. The Stower persists it beside job:started so \
   that a write citing `jobId` can be checked against the holder and its \
   `creator` derived from the requester with no read outside the event \
   log.\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   job's resource \226\128\148 for a generation, the source it generates from. \
   Job events are scoped \
   here.\"},\"holder\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the emitter whose claim the dispatcher accepted. The bus stamped it on \
   the job:claim as `_userId`; the dispatcher restates it here under its own \
   identity.\"},\"requester\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the emitter of the job:create that produced this job. The dispatcher \
   restates the `_userId` the gateway stamped on that \
   create.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"holder\",\"requester\"]},\"JobCancelCommand\":{\"type\":\"object\",\"description\":\"A \
   worker's settling of a running job it holds whose work it has stopped for a \
   cancellation \226\128\148 the queue moves the job to cancelled/. Distinct \
   from JobCancelRequest (the client\226\134\146worker REQUEST to stop): this \
   is the worker announcing it did, so the running job is never yanked to \
   cancelled/ out from under a live worker (the roach-motel \
   race).\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI route cancellation \
   feedback to a specific \
   annotation.\"},\"completedUnits\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   units the worker had finished when it stopped. Recorded on the cancelled \
   job's metadata so the work already done stays \
   visible.\"},\"unitCursors\":{\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/UnitCursor\"},\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"JobCancelRequest\":{\"type\":\"object\",\"description\":\"Request \
   to cancel one job, named by its id. A pending job is cancelled immediately \
   by the dispatcher. A running job is cancelled only by the worker that holds \
   it: the worker stops its work and settles the job with `job:cancel` \
   (JobCancelCommand). The queue is never made to yank a running job out from \
   under a live \
   worker.\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"}},\"required\":[\"jobId\"]},\"JobCancelResult\":{\"type\":\"object\",\"description\":\"What \
   a cancel did, in the `response` of `job:cancel-ok`: whether the queue acted \
   on the job it named. A pending job is cancelled outright; a running one is \
   left to its worker, so for it true means accepted, not \
   stopped.\",\"properties\":{\"cancelled\":{\"type\":\"boolean\",\"description\":\"True \
   when the queue acted on the job; false when the job is unknown or already \
   over.\"}},\"required\":[\"cancelled\"]},\"JobCancelled\":{\"type\":\"object\",\"description\":\"A \
   job cancelled before it \
   concluded.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"cancelled\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"},\"startedAt\":{\"type\":\"string\",\"description\":\"When \
   its claim was made; absent when it was cancelled while \
   pending.\"},\"completedAt\":{\"type\":\"string\",\"description\":\"When it \
   was \
   cancelled.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\"],\"additionalProperties\":false},\"JobCheckpointCommand\":{\"type\":\"object\",\"description\":\"Command \
   to persist a running job's completed-unit checkpoint AT unit completion. \
   Distinct from JobFailCommand's checkpoint, which lands only on a clean \
   failure: a worker that dies (crash/OOM/kill) never emits job:fail, so this \
   durable, unthrottled write is what lets the janitor's stale-running \
   recovery resume a dead worker's job rather than redo its finished \
   units.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"completedUnits\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity-type \
   units whose annotations have been fully emitted so far. Unioned into the \
   running job's metadata checkpoint; a retry after recovery skips \
   them.\"},\"unitCursors\":{\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/UnitCursor\"},\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\"}},\"required\":[\"jobId\",\"completedUnits\"]},\"JobClaimCommand\":{\"type\":\"object\",\"description\":\"Claim \
   the NEXT pending job that matches one of `accepts` (atomic: pending \
   \226\134\146 running). A job:queued announcement is a WAKE-UP, not a \
   reservation: the claimed job may differ from the announced one, and two \
   claims after one announcement both succeed on different jobs instead of \
   racing for one. job:claimed carries the claimed job; job:claim-failed \
   reports that nothing matching is \
   pending.\",\"properties\":{\"accepts\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/JobFilter\"},\"minItems\":1,\"description\":\"The \
   jobs this claim takes. A job is handed over when it matches any one of \
   them.\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   claimant's DID, injected by the /bus/emit gateway. Clients do not set this. \
   The dispatcher records it as the holder on \
   job:assigned.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   claimant's capabilities (the token's `roles`), injected by the /bus/emit \
   gateway. Clients do not set this. The dispatcher authorizes the claim by \
   capability \226\128\148 it admits the claim only when this carries the \
   worker role \226\128\148 so a claimant that is not a worker for this \
   knowledge base is refused before the queue is \
   consulted.\"}},\"required\":[\"accepts\"]},\"JobClaimedResult\":{\"type\":\"object\",\"description\":\"The \
   reply to a successful `job:claim`: the claimed job, now running under the \
   claimant.\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/JobRunning\"}},\"required\":[\"response\"],\"additionalProperties\":false},\"JobComplete\":{\"type\":\"object\",\"description\":\"A \
   job its worker \
   completed.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"complete\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"},\"startedAt\":{\"type\":\"string\",\"description\":\"When \
   the claim that completed it was \
   made.\"},\"completedAt\":{\"type\":\"string\",\"description\":\"When it \
   completed.\"},\"result\":{\"$ref\":\"#/components/schemas/JobStoredResult\"}},\"required\":[\"status\",\"metadata\",\"params\",\"startedAt\",\"completedAt\",\"result\"],\"additionalProperties\":false},\"JobCompleteCommand\":{\"description\":\"A \
   job's worker says the job is complete. The result it carries is its verb's: \
   a `mark` job's counts or the resource a `yield` job made, or a decline from \
   either. A completion whose result is the other verb's is refused where the \
   command is \
   admitted.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobCompleteCommand\"},{\"$ref\":\"#/components/schemas/YieldJobCompleteCommand\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/components/schemas/MarkJobCompleteCommand\",\"yield\":\"#/components/schemas/YieldJobCompleteCommand\"}}},\"JobCompletedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for job:completed domain \
   event\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job was attached to, when \
   applicable\"},\"totalSteps\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"foundCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"For \
   detection: total entities \
   found\"},\"resultResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"For \
   generation: ID of generated \
   resource\"},\"annotationUri\":{\"type\":\"string\",\"description\":\"For \
   generation: URI of annotation that triggered \
   generation\"},\"result\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"Full \
   result object for \
   extensibility\"},\"durability\":{\"$ref\":\"#/components/schemas/DurabilityEvidence\"}},\"required\":[\"jobId\",\"jobType\"]},\"JobCreateCommand\":{\"description\":\"Create \
   a job. A job description is its `jobType` and enough parameters to be well \
   formed: a `mark` job names its resource and, in its parameters, its \
   motivation; a `yield` job names its \
   context.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobCreateCommand\"},{\"$ref\":\"#/components/schemas/YieldJobCreateCommand\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/components/schemas/MarkJobCreateCommand\",\"yield\":\"#/components/schemas/YieldJobCreateCommand\"}}},\"JobCreatedResult\":{\"type\":\"object\",\"description\":\"Result \
   of a job:create \
   command\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/JobCreatedResultResponse\"}},\"required\":[\"response\"]},\"JobCreatedResultResponse\":{\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"}},\"required\":[\"jobId\"]},\"JobDeclined\":{\"type\":\"object\",\"description\":\"Result \
   of a job that completed without doing its work because the resource could \
   not be read. Distinct from a failure: nothing went wrong, there was simply \
   no text to work with \226\128\148 an encrypted or damaged PDF, a scan whose \
   text could not be recognized, or a document that yielded nothing. The \
   reasons are the extraction vocabulary the Smelter reports on \
   `smelt:settled`, MINUS `no-extractor`: a media type that can never yield \
   text (a zip, an image) is a bad request rather than a decline, so a worker \
   asked to detect over one throws and the job reports `job:fail`. Everything \
   here is a resource-specific outcome \226\128\148 the same media type would \
   have succeeded on a different \
   document.\",\"properties\":{\"declined\":{\"type\":\"boolean\",\"enum\":[true],\"description\":\"Always \
   true. It is what tells a decline from the result of a job that did its \
   work, which never carries \
   it.\"},\"reason\":{\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\",\"empty\"],\"description\":\"Why \
   the resource could not be read. A CODE, not a sentence: the client owns the \
   wording, so a browser renders it in the user's language and the CLI renders \
   English terminal copy from the same value. A prose `message` composed \
   server-side would be English \
   everywhere.\"}},\"required\":[\"declined\",\"reason\"],\"additionalProperties\":false},\"JobFailCommand\":{\"type\":\"object\",\"description\":\"Command \
   to mark a job as \
   failed\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI route failure \
   feedback (error toast, revert state) to a specific \
   annotation.\"},\"error\":{\"type\":\"string\"},\"completedUnits\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity-type \
   units whose annotations were fully emitted before this failure \
   (checkpointed resume). The queue records them on the retried job's \
   metadata; a retried claim skips them so completed work is neither redone \
   nor \
   duplicated.\"},\"unitCursors\":{\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/UnitCursor\"},\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\"},\"failureClass\":{\"$ref\":\"#/components/schemas/FailureClass\"},\"willRetry\":{\"type\":\"boolean\",\"description\":\"Whether \
   the queue will re-queue this job for another attempt. Computed by the \
   worker from the SAME rule the queue applies when it takes the failure \
   (specs/src/jobs/retry-cases.json, which every SDK and the dispatcher run) \
   using the retry budget carried on the claimed record. FALSE (or absent) \
   means this failure is TERMINAL: a client's job-watch stream ends here. TRUE \
   means the work continues on a fresh attempt \226\128\148 the failure is an \
   event, not the end, and a stream that terminated on it would report a \
   recovering run as a failed \
   one.\"},\"durability\":{\"$ref\":\"#/components/schemas/DurabilityEvidence\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\",\"error\"]},\"JobFailed\":{\"type\":\"object\",\"description\":\"A \
   job that failed and will not be \
   retried.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"failed\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"},\"startedAt\":{\"type\":\"string\",\"description\":\"When \
   the last claim was made; absent when it failed without \
   one.\"},\"completedAt\":{\"type\":\"string\",\"description\":\"When it \
   failed.\"},\"error\":{\"type\":\"string\",\"description\":\"The failure's \
   message.\"},\"failureClass\":{\"$ref\":\"#/components/schemas/FailureClass\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\",\"error\"],\"additionalProperties\":false},\"JobFailedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for the job:failed domain event \226\128\148 a permanent fact of the \
   resource, not operational state. It carries the judgments the worker \
   COMPUTED, not just its message: at the log they are otherwise \
   unrecoverable, the only remaining witness being a flattened English \
   string.\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job was attached to, when \
   applicable\"},\"error\":{\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/components/schemas/FailureClass\"},\"willRetry\":{\"type\":\"boolean\",\"description\":\"Whether \
   the worker computed that the queue would re-queue this job (same predicate \
   the queue applies, `willRetryAfter`). Absent means the worker stated \
   nothing. Without it a reader of the log cannot tell a run recovering across \
   several job:failed events from that many dead \
   jobs.\"},\"durability\":{\"$ref\":\"#/components/schemas/DurabilityEvidence\"}},\"required\":[\"jobId\",\"jobType\",\"error\"]},\"JobFilter\":{\"description\":\"Some \
   jobs, named by fields of the job description: a partial description, at the \
   description's own paths. A job matches when every field stated here equals \
   the job's. A `mark` filter always states its \
   motivation.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobFilter\"},{\"$ref\":\"#/components/schemas/YieldJobFilter\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/components/schemas/MarkJobFilter\",\"yield\":\"#/components/schemas/YieldJobFilter\"}}},\"JobId\":{\"type\":\"string\",\"description\":\"A \
   job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
   `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a URL and \
   one name in a file system, and it is held to that wherever it enters: a \
   gateway refuses a payload that carries anything else. How one is made is no \
   part of the \
   rule.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"JobMetadata\":{\"type\":\"object\",\"description\":\"What \
   the dispatcher records about a job beside its parameters. `completedUnits` \
   and `unitCursors` appear once a worker has checkpointed. `retryCount` \
   counts the times the queue has put the job back to pending after a failure \
   it classes as \
   transient.\",\"properties\":{\"id\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job's id: `job-` followed by a version 4 UUID written as 32 lowercase hex \
   digits, without \
   dashes.\"},\"type\":{\"$ref\":\"#/components/schemas/JobType\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of the principal whose `job:create` created the \
   job.\"},\"created\":{\"type\":\"string\",\"description\":\"When the job was \
   created, as an ISO 8601 \
   timestamp.\"},\"retryCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxRetries\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many transient failures the queue retries: 0 for generation, whose re-run \
   produces different content; 1 for every other \
   type.\"},\"completedUnits\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   units a worker has finished, merged across checkpoints and failures as a \
   set.\"},\"unitCursors\":{\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/UnitCursor\"},\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted \
   there. A finished unit keeps its cursor: where it ended, and its final \
   counts.\"}},\"required\":[\"id\",\"type\",\"userId\",\"created\",\"retryCount\",\"maxRetries\"],\"additionalProperties\":false},\"JobParams\":{\"type\":\"object\",\"description\":\"A \
   job's parameters as the Dispatcher holds them: the `params` of its \
   `job:create`, and what the Dispatcher adds. It adds `resourceId`, the \
   resource the job is about: a `mark` job's own, and for a `yield` job the \
   one its context focuses on. For a tagging job it adds `schema`, the tag \
   schema its `schemaId` names, so that whoever holds the job needs no \
   registry. Nothing the caller sent is changed or \
   removed.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"schema\":{\"$ref\":\"#/components/schemas/TagSchema\",\"description\":\"The \
   tag schema a tagging job's `schemaId` names, as the knowledge base \
   registered it when the job was created. On a tagging job, and on no \
   other.\"}},\"required\":[\"resourceId\"],\"additionalProperties\":true},\"JobPending\":{\"type\":\"object\",\"description\":\"A \
   job waiting for a worker to claim \
   it.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"pending\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"}},\"required\":[\"status\",\"metadata\",\"params\"],\"additionalProperties\":false},\"JobProgress\":{\"type\":\"object\",\"description\":\"Progress \
   report from a running job. The required field is `percentage`; `message` \
   carries the coded phase and the rest are optional job-shape fields. This is \
   the single progress shape for every job type \226\128\148 annotation \
   workers and generation alike. Terminality is signalled on `job:complete` / \
   `job:fail`, not here. A flow that iterates a user-chosen list (entity types \
   for references, categories for tags) reports its position as one \
   `current`/`processed`/`total` triple, the same shape for both, so a client \
   never needs to know which flow it is \
   drawing.\",\"properties\":{\"percentage\":{\"type\":\"number\",\"description\":\"Completion \
   percentage \
   (0-100)\"},\"message\":{\"$ref\":\"#/components/schemas/JobProgressMessage\",\"description\":\"What \
   the job is doing right now, as a code plus typed params; the client renders \
   the sentence. Optional: pure percentage heartbeats carry none, and \
   consumers render nothing message-shaped when it is \
   absent.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Echoed inside JobProgress (in \
   addition to the outer command envelope) so consumers that only see the \
   inner progress object (e.g. what `yield.delegate` returns) can still route \
   visual feedback to a specific \
   annotation.\"},\"current\":{\"type\":\"object\",\"description\":\"What the \
   run is working on right now. `kind` is a CODE the client renders a \
   localized name for; `value` is KB data (an entity type, a tag category) \
   shown verbatim \226\128\148 the same split as `requestParams`. Absent on \
   flows that iterate nothing, such as \
   generation.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"entity-type\",\"category\"],\"description\":\"What \
   sort of thing `value` is. Adding a variant means adding client copy for it \
   in every locale.\"},\"value\":{\"type\":\"string\",\"description\":\"The \
   item itself, shown verbatim and never \
   translated.\"}},\"required\":[\"kind\",\"value\"]},\"processed\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Items \
   completed so far, zero-based \226\128\148 the item in `current` is the one \
   after these. Paired with \
   `total`.\"},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Items \
   this run will process in \
   all.\"},\"entitiesFound\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Entities \
   found so far (a linking \
   job)\"},\"entitiesExpected\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Cumulative \
   mentions the count-verifier priced across the pieces accepted so far \
   \226\128\148 the denominator for a real progress bar (found of ~expected). \
   Approximate by nature (the count saturates on very large pieces) and \
   monotonically growing within a run. ABSENT when the provider does not \
   verify detection yield, or before any piece has been priced: no claim, \
   never \
   zero.\"},\"entitiesEmitted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   emitted so far (a linking \
   job)\"},\"completedItems\":{\"type\":\"array\",\"description\":\"Per-item \
   results for the items already finished, for the UI's completed log. Generic \
   across flows for the same reason `current` \
   is.\",\"items\":{\"type\":\"object\",\"properties\":{\"value\":{\"type\":\"string\",\"description\":\"The \
   item, shown \
   verbatim.\"},\"foundCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   found for \
   it.\"},\"persistedCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   actually persisted for it \226\128\148 post-dedupe and \
   post-durability-acknowledgement, so it counts what the event log holds, not \
   what the model proposed. Beside foundCount this is the per-unit yield the \
   sizing work is judged by. Present on flows whose units persist as they \
   complete (a linking job); the tagging flow reports the same fact as \
   byCategory on its result, because its annotations are built after the \
   per-category \
   loop.\"},\"underReported\":{\"type\":\"object\",\"description\":\"Present \
   only when pieces of this unit were accepted at the subdivision floor while \
   a count call said more was present. The unit completed, but incompletely \
   \226\128\148 this carries the EVIDENCE (found vs counted, over how many \
   pieces), never a judgment against any expected yield. Absent means \
   complete: genuinely absent, not \
   defaulted.\",\"properties\":{\"pieces\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Floor-accepted \
   pieces in this \
   unit.\"},\"found\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   extraction did find on those pieces \226\128\148 every span \
   write-time-verified.\"},\"counted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Mentions \
   the count calls reported across those pieces (approximate by \
   nature).\"}},\"required\":[\"pieces\",\"found\",\"counted\"]}},\"required\":[\"value\",\"foundCount\"]}},\"requestParams\":{\"type\":\"array\",\"description\":\"Echoed \
   job parameters for display in the progress UI. `label` is a CODE, not a \
   sentence \226\128\148 the client owns the wording, same rule as the \
   progress message. `value` is the user's own input (an entity-type list, \
   their instructions) and is deliberately NOT translated: it is their words, \
   not \
   ours.\",\"items\":{\"type\":\"object\",\"properties\":{\"label\":{\"type\":\"string\",\"enum\":[\"entity-types\",\"instructions\",\"tone\",\"density\"],\"description\":\"Which \
   parameter this is. The client renders a localized name for \
   it.\"},\"value\":{\"type\":\"string\",\"description\":\"The user's own \
   input, shown \
   verbatim.\"}},\"required\":[\"label\",\"value\"]}}},\"required\":[\"percentage\"]},\"JobProgressAnalyzing\":{\"type\":\"object\",\"description\":\"Analyzing \
   the \
   content.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing\"]}},\"required\":[\"code\"]},\"JobProgressAnalyzingTags\":{\"type\":\"object\",\"description\":\"Analyzing \
   the content against the tag \
   schema.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing-tags\"]}},\"required\":[\"code\"]},\"JobProgressCompleteCreated\":{\"type\":\"object\",\"description\":\"Terminal \
   success \
   summary.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-created\"]},\"count\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations were \
   created\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\",\"description\":\"The \
   motivation of the job, and so of what it created. A client words it in its \
   own \
   language.\"}},\"required\":[\"code\",\"count\",\"motivation\"]},\"JobProgressCompleteGenerated\":{\"type\":\"object\",\"description\":\"Generation's \
   terminal success. Deliberately generic \226\128\148 the client already \
   holds the title it typed, and the outcome (name + resource link) travels on \
   job:complete, not on progress. `truncated` qualifies the completion: the \
   same bit `YieldJobDone.truncated` carries, so the two surfaces cannot \
   drift.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-generated\"]},\"truncated\":{\"type\":\"boolean\",\"description\":\"True \
   when the model stopped at the maxTokens ceiling \226\128\148 the artifact \
   is cut off, not \
   complete.\"}},\"required\":[\"code\",\"truncated\"]},\"JobProgressCreatingAnnotations\":{\"type\":\"object\",\"description\":\"Writing \
   detected annotations back to the \
   resource.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-annotations\"]},\"count\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations are being \
   created\"}},\"required\":[\"code\",\"count\"]},\"JobProgressCreatingResource\":{\"type\":\"object\",\"description\":\"Writing \
   the generated \
   resource.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-resource\"]}},\"required\":[\"code\"]},\"JobProgressCreatingTagAnnotations\":{\"type\":\"object\",\"description\":\"Writing \
   detected tag annotations back to the \
   resource.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-tag-annotations\"]},\"count\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations are being \
   created\"}},\"required\":[\"code\",\"count\"]},\"JobProgressDetectingEntities\":{\"type\":\"object\",\"description\":\"Entity \
   detection, one entity type at a \
   time.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"detecting-entities\"]},\"entityType\":{\"type\":\"string\",\"description\":\"Entity \
   type currently being \
   detected\"}},\"required\":[\"code\",\"entityType\"]},\"JobProgressGeneratingResource\":{\"type\":\"object\",\"description\":\"The \
   model is generating the \
   resource.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"generating-resource\"]}},\"required\":[\"code\"]},\"JobProgressLoading\":{\"type\":\"object\",\"description\":\"Loading \
   the resource \
   content.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"loading\"]}},\"required\":[\"code\"]},\"JobProgressMessage\":{\"description\":\"What \
   a running job is doing right now, as a code plus typed params \226\128\148 \
   never a prose sentence. The producer reports what happened; each client \
   renders it in the user's language (react-ui from its translations, the Go \
   launcher from its English map). One named schema per code, discriminated on \
   `code`, so generated clients get typed variants and copy-map completeness \
   is statically checkable. The vocabulary is every report Xynolog's worker \
   makes (contract/WORKER-SERVICE.md, D16 to D19 and Y8); extending it means \
   adding a named variant here and copy in every client, gated by the \
   locale-completeness \
   check.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/JobProgressLoading\"},{\"$ref\":\"#/components/schemas/JobProgressAnalyzing\"},{\"$ref\":\"#/components/schemas/JobProgressAnalyzingTags\"},{\"$ref\":\"#/components/schemas/JobProgressGeneratingResource\"},{\"$ref\":\"#/components/schemas/JobProgressCreatingResource\"},{\"$ref\":\"#/components/schemas/JobProgressCompleteGenerated\"},{\"$ref\":\"#/components/schemas/JobProgressDetectingEntities\"},{\"$ref\":\"#/components/schemas/JobProgressCreatingAnnotations\"},{\"$ref\":\"#/components/schemas/JobProgressCreatingTagAnnotations\"},{\"$ref\":\"#/components/schemas/JobProgressCompleteCreated\"}],\"discriminator\":{\"propertyName\":\"code\",\"mapping\":{\"loading\":\"#/components/schemas/JobProgressLoading\",\"analyzing\":\"#/components/schemas/JobProgressAnalyzing\",\"analyzing-tags\":\"#/components/schemas/JobProgressAnalyzingTags\",\"generating-resource\":\"#/components/schemas/JobProgressGeneratingResource\",\"creating-resource\":\"#/components/schemas/JobProgressCreatingResource\",\"complete-generated\":\"#/components/schemas/JobProgressCompleteGenerated\",\"detecting-entities\":\"#/components/schemas/JobProgressDetectingEntities\",\"creating-annotations\":\"#/components/schemas/JobProgressCreatingAnnotations\",\"creating-tag-annotations\":\"#/components/schemas/JobProgressCreatingTagAnnotations\",\"complete-created\":\"#/components/schemas/JobProgressCompleteCreated\"}}},\"JobQueuedEvent\":{\"description\":\"A \
   pending job, announced when it is created and again at each tick while it \
   waits. It carries the job description less the job's input, so that a party \
   deciding whether to claim reads here what its claim would be matched \
   against. It is a wake-up and not an offer of this job: a claim is answered \
   with the next pending job it \
   matches.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobQueuedEvent\"},{\"$ref\":\"#/components/schemas/YieldJobQueuedEvent\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/components/schemas/MarkJobQueuedEvent\",\"yield\":\"#/components/schemas/YieldJobQueuedEvent\"}}},\"JobRecord\":{\"type\":\"object\",\"description\":\"One \
   job as the queue stores it: the job, and when it last showed life. The \
   dead-worker sweep reads `lastProgressAt`: a running job whose worker has \
   reported nothing for the configured interval is presumed dead. Where the \
   queue keeps these records is the job storage layout, \
   specs/src/jobs/storage.json.\",\"properties\":{\"job\":{\"$ref\":\"#/components/schemas/Job\"},\"lastProgressAt\":{\"type\":\"string\",\"description\":\"When \
   the job was created, claimed, checkpointed or last reported progress, as an \
   ISO 8601 \
   timestamp.\"}},\"required\":[\"job\",\"lastProgressAt\"],\"additionalProperties\":false},\"JobReportProgressCommand\":{\"type\":\"object\",\"description\":\"Command \
   to report progress on a \
   job\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI attach progress \
   visuals to a specific annotation (e.g. a reference whose generation is \
   running).\"},\"percentage\":{\"type\":\"number\"},\"progress\":{\"$ref\":\"#/components/schemas/JobProgress\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\",\"percentage\"]},\"JobResult\":{\"description\":\"What \
   a job reports when it concludes without failing: a `mark` job's counts, the \
   resource a `yield` job made, or a decline from either. A result has no \
   discriminant of its own: the job description beside it says which job it \
   answers, and the three share no member, so each is told from the others by \
   what it alone \
   carries.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobDone\"},{\"$ref\":\"#/components/schemas/YieldJobDone\"},{\"$ref\":\"#/components/schemas/JobDeclined\"}]},\"JobRunning\":{\"type\":\"object\",\"description\":\"A \
   job a worker has claimed and not yet \
   concluded.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"running\"]},\"metadata\":{\"$ref\":\"#/components/schemas/JobMetadata\"},\"params\":{\"$ref\":\"#/components/schemas/JobParams\"},\"startedAt\":{\"type\":\"string\",\"description\":\"When \
   the claim that holds it was made, as an ISO 8601 \
   timestamp.\"},\"progress\":{\"$ref\":\"#/components/schemas/JobStoredProgress\"}},\"required\":[\"status\",\"metadata\",\"params\",\"startedAt\",\"progress\"],\"additionalProperties\":false},\"JobStartCommand\":{\"type\":\"object\",\"description\":\"Command \
   to start a \
   job\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Set for annotation-scoped jobs \
   like generation (from a specific reference). Unset for resource-scoped jobs \
   like bulk reference/tag/highlight \
   detection.\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"JobStartedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for job:started domain \
   event\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"$ref\":\"#/components/schemas/JobType\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when \
   applicable\"},\"totalSteps\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"jobId\",\"jobType\"]},\"JobStatusRequest\":{\"type\":\"object\",\"description\":\"Request \
   to check the status of a \
   job\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"}},\"required\":[\"jobId\"]},\"JobStatusResponse\":{\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"type\":{\"$ref\":\"#/components/schemas/JobType\"},\"status\":{\"type\":\"string\",\"enum\":[\"pending\",\"running\",\"complete\",\"failed\",\"cancelled\"]},\"userId\":{\"$ref\":\"#/components/schemas/UserId\"},\"created\":{\"type\":\"string\"},\"startedAt\":{\"type\":\"string\"},\"completedAt\":{\"type\":\"string\"},\"error\":{\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/components/schemas/FailureClass\"},\"progress\":{\"$ref\":\"#/components/schemas/JobStoredProgress\"},\"result\":{\"$ref\":\"#/components/schemas/JobStoredResult\"}},\"required\":[\"jobId\",\"type\",\"status\",\"userId\",\"created\"]},\"JobStatusResult\":{\"type\":\"object\",\"description\":\"Result \
   of a job status \
   request\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/JobStatusResponse\"}},\"required\":[\"response\"]},\"JobStoredProgress\":{\"description\":\"A \
   running job's progress as the dispatcher stores it: the last JobProgress \
   its worker reported with `job:report-progress`, or an empty object before \
   the first \
   report.\",\"anyOf\":[{\"$ref\":\"#/components/schemas/JobProgress\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobStoredResult\":{\"description\":\"A \
   completed job's result as the dispatcher stores it: the result its worker \
   reported with `job:complete`, or an empty object when it reported \
   none.\",\"anyOf\":[{\"$ref\":\"#/components/schemas/JobResult\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobType\":{\"type\":\"string\",\"description\":\"What \
   a job does, as the verb that asks for it: `mark` annotates a resource, \
   `yield` makes one. A job description is its `jobType` and the parameters \
   that verb takes; a `mark` job's parameters state its \
   motivation.\",\"enum\":[\"mark\",\"yield\"]},\"KbDescription\":{\"type\":\"object\",\"description\":\"What \
   a knowledge base says about itself, answered by the Archivist from the \
   committed .xynolog/config.yaml and the working tree it holds. The only \
   source clients use for a knowledge base's name and \
   domain.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"The \
   committed project.name, or the knowledge base directory's name when it \
   commits no \
   .xynolog/config.yaml.\"},\"domain\":{\"type\":\"string\",\"description\":\"The \
   committed site.domain: the knowledge base's permanent identity. Its did is \
   'did:web:' + this domain (kbDid in @xynolog/core). It names WHICH knowledge \
   base this is, not which running copy: a local clone and a codespace of one \
   repo report the same domain, so use it to verify what you connected to, \
   never to select among copies. A knowledge base that commits no \
   .xynolog/config.yaml declares none, and is refused with \
   browse:kb-failed.\"},\"gitBranch\":{\"type\":\"string\",\"description\":\"The \
   working tree's current git branch. Absent when the knowledge base does not \
   sync git (`git.sync` in its committed .xynolog/config.yaml), and when its \
   tree is not a git \
   checkout.\"}},\"required\":[\"name\",\"domain\"]},\"KbEndpoint\":{\"description\":\"How \
   a knowledge base is reached: a gateway over HTTP, or a knowledge base the \
   host process has loaded. Told apart by `kind`. Only what builds a \
   transport, or signs in at an issuer, reads \
   it.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/HttpEndpoint\"},{\"$ref\":\"#/components/schemas/LocalEndpoint\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"http\":\"#/components/schemas/HttpEndpoint\",\"local\":\"#/components/schemas/LocalEndpoint\"}}},\"KbIdentity\":{\"type\":\"object\",\"description\":\"A \
   knowledge base's committed identity (`project.name` and `site.domain` in \
   its .xynolog/config.yaml), as a service's document names the knowledge base \
   it serves. Its telemetry names it by its DID (`xynolog.kb`, \
   specs/src/service-telemetry/telemetry.json).\",\"properties\":{\"name\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Its \
   name. The gateway publishes it as its resource metadata's \
   `resource_name`.\"},\"domain\":{\"type\":\"string\",\"minLength\":1,\"pattern\":\"^\\\\S+$\",\"description\":\"Its \
   did:web domain: its permanent identity, the source of the audience its \
   tokens must carry, and the authority its people and agents are named \
   under.\"}},\"required\":[\"name\",\"domain\"],\"additionalProperties\":false},\"KbPlacement\":{\"title\":\"KbPlacement\",\"type\":\"string\",\"description\":\"Where \
   a knowledge base's stack runs: on this machine (local), or in a GitHub \
   codespace whose knowledge base is forwarded here \
   (codespace).\",\"enum\":[\"local\",\"codespace\"]},\"KbRead\":{\"type\":\"object\",\"description\":\"When \
   a knowledge base last described itself, and what it said beyond its name. A \
   client shows it as current only while a session to the knowledge base is \
   live, and as of `at` \
   otherwise.\",\"properties\":{\"at\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   the description \
   arrived.\"},\"gitBranch\":{\"type\":\"string\",\"description\":\"The branch \
   of the knowledge base's working tree then. Absent when the working tree was \
   not a git \
   checkout.\"}},\"required\":[\"at\"]},\"KbTarget\":{\"type\":\"object\",\"description\":\"Where \
   to connect to a knowledge base: an endpoint, and the labels a client keeps \
   of it. It carries no identity: which knowledge base answers at an address \
   is known only once it has been reached with a token and asked, so a target \
   is what every caller can build before then, and a session's whole input. A \
   client keeps it locally; it is never \
   sent.\",\"properties\":{\"id\":{\"type\":\"string\",\"description\":\"The \
   key the client stores a session's credentials under. Two sessions that \
   share one storage have two ids, or each overwrites the other's tokens. \
   Whoever builds the target chooses it; none is made \
   up.\"},\"label\":{\"type\":\"string\",\"description\":\"What a person reads \
   the knowledge base as. Once the knowledge base has described itself, its \
   own \
   name.\"},\"endpoint\":{\"$ref\":\"#/components/schemas/KbEndpoint\"}},\"required\":[\"id\",\"label\",\"endpoint\"]},\"KnowledgeBase\":{\"description\":\"A \
   registered knowledge base: a target, and what registering it took, the \
   identity the knowledge base reported of itself when it was reached (`did`) \
   among it. What a client's list of knowledge bases holds. A did says which \
   knowledge base, not which running copy: a clone and a codespace of one \
   repository are one knowledge base at two addresses and report one did. So \
   an entry is looked up by its endpoint, and its did is what an answer is \
   verified against; nothing selects by did. Its `label` and `lastRead` are \
   written only from an answer that carried its \
   did.\",\"allOf\":[{\"$ref\":\"#/components/schemas/KbTarget\"},{\"$ref\":\"#/components/schemas/NewKnowledgeBase\"}]},\"KnowledgeGraph\":{\"type\":\"object\",\"description\":\"Knowledge \
   graph gathered for an LLM context \226\128\148 a shared backbone in which \
   resources AND annotations are typed nodes, connected by typed (optionally \
   bidirectional) edges. Flattened views the matcher/generation read \
   (connections, citedBy, siblings) are derived from these \
   nodes/edges.\",\"properties\":{\"nodes\":{\"type\":\"array\",\"items\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/GraphResourceNode\"},{\"$ref\":\"#/components/schemas/GraphAnnotationNode\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"resource\":\"#/components/schemas/GraphResourceNode\",\"annotation\":\"#/components/schemas/GraphAnnotationNode\"}}}},\"edges\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"source\":{\"type\":\"string\"},\"target\":{\"type\":\"string\"},\"type\":{\"type\":\"string\",\"description\":\"Edge \
   kind: `annotation-of` (an annotation \226\134\146 the resource it lives \
   on), `cites` (a citing linking annotation \226\134\146 the focal resource), \
   or `link` (a resource \226\134\146 a resource it links \
   to)\"},\"bidirectional\":{\"type\":\"boolean\",\"description\":\"Whether \
   the connection goes both ways. Absent on a `link` edge found through what \
   cites a resource, which says nothing of the way \
   back\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"source\",\"target\",\"type\"]}},\"truncated\":{\"type\":\"boolean\",\"description\":\"Whether \
   the graph stopped taking resources at its ceiling of 200 resource nodes, so \
   that a resource within the depth asked for is not in it. Present, and true, \
   only \
   then\"}},\"required\":[\"nodes\",\"edges\"]},\"LimitRefusal\":{\"description\":\"An \
   ErrorResponse that names, in `code`, the limit the request \
   met.\",\"allOf\":[{\"$ref\":\"#/components/schemas/ErrorResponse\"},{\"type\":\"object\",\"required\":[\"code\"],\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"streams\",\"emit-rate\",\"unanswered-requests\",\"capacity\",\"refusal-rate\"],\"description\":\"`streams`: \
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
   credential).\"}}}]},\"LinkingJobParams\":{\"type\":\"object\",\"description\":\"What \
   a linking job takes: mentions of the named entity types are marked as \
   references, each unresolved until it is bound to a \
   resource.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"linking\"]},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1,\"description\":\"The \
   entity types to find mentions of. Each is one the knowledge base \
   registers.\"},\"includeDescriptiveReferences\":{\"type\":\"boolean\",\"description\":\"Whether \
   a description that stands for an entity (\\\"the wily hero\\\") counts as a \
   mention of it, beside its \
   name.\"},\"language\":{\"type\":\"string\",\"description\":\"The language \
   the annotations' own text is written in. BCP \
   47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\",\"entityTypes\"],\"additionalProperties\":false},\"ListResourcesResponse\":{\"type\":\"object\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\"]},\"LocalEndpoint\":{\"type\":\"object\",\"description\":\"A \
   knowledge base the host process has loaded and reaches through a transport \
   with no \
   wire.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"local\"],\"description\":\"Discriminant: \
   the endpoint is in the host \
   process.\"},\"kbId\":{\"type\":\"string\",\"description\":\"Which loaded \
   knowledge base, named by an id that means something to the host process \
   alone.\"}},\"required\":[\"kind\",\"kbId\"]},\"LogFormat\":{\"type\":\"string\",\"enum\":[\"json\",\"simple\"],\"description\":\"How \
   each log line is written to stdout (service-telemetry/log-lines.json): \
   `json`, one JSON object per line; or `simple`, a line of words followed by \
   any metadata as \
   JSON.\"},\"LogLevel\":{\"type\":\"string\",\"enum\":[\"error\",\"warn\",\"info\",\"http\",\"debug\"],\"description\":\"How \
   much a service logs: the least severe level it writes, from error, the most \
   severe, to \
   debug.\"},\"MarkArchiveCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to archive a resource and optionally remove its \
   file.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Optional: \
   where the resource's bytes live, so the archive can act on the file. An \
   instruction to this handler, not a copy of the stored fact (that lives on \
   the primary Representation). Working-tree URI, only file:// is \
   supported.\"},\"keepFile\":{\"type\":\"boolean\"}},\"required\":[\"resourceId\"]},\"MarkCommitCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to persist a detection unit's annotations as one acknowledged \
   batch. It is answered only after every annotation is in the event log, so a \
   worker can gate unit completion on durability rather than on emission. The \
   batch is the unit: a partial commit is reported as a failure, and the \
   worker retries the whole unit, which is safe because annotation ids are \
   deterministic: content-addressed, so re-emitting one is a \
   no-op.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   emitter's capabilities (the token's `roles`), injected by the /bus/emit \
   gateway. Clients do not set this. An emitter carrying the worker role must \
   cite the job this batch fulfils in `jobId`; the Stower refuses the batch \
   otherwise.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this batch fulfils. Required when the emitter carries the worker role; \
   absent for self-initiated work (a person, or an agent acting on its own). \
   The knowledge base derives who requested these annotations from the cited \
   job's own events \226\128\148 the emitter never says who the work was \
   for.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   every annotation in this batch \
   targets.\"},\"annotations\":{\"type\":\"array\",\"description\":\"The \
   unit's annotations, already built with deterministic ids. Re-committing an \
   identical batch is a no-op rather than a \
   duplicate.\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}}},\"required\":[\"resourceId\",\"annotations\"]},\"MarkCommitOk\":{\"type\":\"object\",\"description\":\"Durability \
   acknowledgement for a mark:commit batch: every annotation named by the \
   command is in the event log at the moment this is \
   emitted.\",\"properties\":{\"response\":{\"type\":\"object\",\"description\":\"What \
   the commit \
   persisted.\",\"properties\":{\"persisted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   the command named that are durable in the event log. Equals the batch size \
   on success, on a first commit and on a retry alike \226\128\148 the commit \
   appends only what the resource does not already hold, so a wholly-redundant \
   retry has still succeeded and says so. Not an append tally: a caller must \
   never have to read a 0 as 'all \
   good'.\"},\"annotationIds\":{\"type\":\"array\",\"description\":\"Ids the \
   batch covers, whether appended now or already \
   present.\",\"items\":{\"$ref\":\"#/components/schemas/AnnotationId\"}}},\"required\":[\"persisted\",\"annotationIds\"]}},\"required\":[\"response\"]},\"MarkCreateOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after creating an annotation, matched to the originating command by \
   correlationId.\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/MarkCreateOkResponse\"}},\"required\":[\"response\"]},\"MarkCreateOkResponse\":{\"type\":\"object\",\"description\":\"The \
   created annotation's \
   identity.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"annotationId\"]},\"MarkCreateRequest\":{\"type\":\"object\",\"description\":\"Raw \
   annotation creation intent \226\128\148 bus handler assembles the W3C \
   annotation\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"request\":{\"$ref\":\"#/components/schemas/CreateAnnotationRequest\"}},\"required\":[\"resourceId\",\"request\"]},\"MarkDelegateTimeoutEvent\":{\"type\":\"object\",\"description\":\"The \
   payload of `mark:delegate-timeout`, a client-local signal: a delegated job \
   went silent past its deadline, with no progress, no completion and no \
   `job:fail`. A real job failure arrives as `job:fail` and never produces \
   this.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the job was delegated \
   for.\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"}},\"required\":[\"resourceId\",\"motivation\"]},\"MarkDeleteCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to delete an \
   annotation.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"annotationId\"]},\"MarkDeleteOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after deleting an annotation, matched to the originating command by \
   correlationId.\",\"properties\":{\"response\":{\"type\":\"object\",\"description\":\"The \
   deleted annotation's \
   identity.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"annotationId\"]}},\"required\":[\"response\"]},\"MarkJobCompleteCommand\":{\"type\":\"object\",\"description\":\"A \
   `mark` job's worker says the job is complete, with what a `mark` job \
   reports.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"result\":{\"$ref\":\"#/components/schemas/MarkJobResult\"},\"durability\":{\"$ref\":\"#/components/schemas/DurabilityEvidence\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"MarkJobCreateCommand\":{\"type\":\"object\",\"description\":\"Create \
   a `mark` job: annotate one resource for one \
   motivation.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   emitter's roles, injected by the gateway when it has any. Clients do not \
   set \
   this.\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource to \
   annotate.\"},\"params\":{\"$ref\":\"#/components/schemas/MarkJobParams\"}},\"required\":[\"jobType\",\"resourceId\",\"params\"],\"additionalProperties\":false},\"MarkJobDone\":{\"type\":\"object\",\"description\":\"What \
   a `mark` job reports when it has done its work, whatever its \
   motivation.\",\"properties\":{\"found\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"What \
   the model proposed, before anything was checked against the \
   text.\"},\"persisted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"What \
   the log holds: the annotations committed, after the ones that could not be \
   anchored were dropped and repeats were \
   collapsed.\"},\"errors\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   many of the proposed could not be anchored in the text. Absent means \
   none.\"},\"byCategory\":{\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"description\":\"The \
   annotations persisted per category. A tagging job's; absent from every \
   other.\"},\"underReportedPieces\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Total \
   floor-accepted under-reported pieces across the job's units. Absent means \
   none \226\128\148 the per-unit evidence rides the terminal progress frame's \
   completedItems; this keeps the result self-describing without the progress \
   stream.\"},\"uncheckedPieces\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Pieces \
   whose yield was to be checked against a count and was not: the count \
   failed, was cut off, or answered no count. What they found was kept \
   unchecked. Absent means none: every piece that was to be checked was. A job \
   whose provider checks no yield has \
   none.\"}},\"required\":[\"found\",\"persisted\"],\"additionalProperties\":false},\"MarkJobFilter\":{\"type\":\"object\",\"description\":\"`mark` \
   jobs of one \
   motivation.\",\"properties\":{\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"params\":{\"type\":\"object\",\"properties\":{\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"}},\"required\":[\"motivation\"],\"additionalProperties\":false}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false},\"MarkJobParams\":{\"description\":\"The \
   parameters of a `mark` job, told apart by `motivation`. Each motivation \
   takes its own parameters and no others: a parameter a job does not take is \
   refused where the job is \
   created.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/HighlightingJobParams\"},{\"$ref\":\"#/components/schemas/CommentingJobParams\"},{\"$ref\":\"#/components/schemas/AssessingJobParams\"},{\"$ref\":\"#/components/schemas/LinkingJobParams\"},{\"$ref\":\"#/components/schemas/TaggingJobParams\"}],\"discriminator\":{\"propertyName\":\"motivation\",\"mapping\":{\"highlighting\":\"#/components/schemas/HighlightingJobParams\",\"commenting\":\"#/components/schemas/CommentingJobParams\",\"assessing\":\"#/components/schemas/AssessingJobParams\",\"linking\":\"#/components/schemas/LinkingJobParams\",\"tagging\":\"#/components/schemas/TaggingJobParams\"}}},\"MarkJobQueuedEvent\":{\"type\":\"object\",\"description\":\"A \
   pending `mark` job, announced with its parameters as it was \
   created.\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of the principal whose `job:create` created the \
   job.\"},\"params\":{\"$ref\":\"#/components/schemas/MarkJobParams\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"userId\",\"params\"]},\"MarkJobResult\":{\"description\":\"What \
   a `mark` job reports when it concludes without failing: its counts, or a \
   decline. Neither names its kind: a decline is the one with \
   `declined`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/MarkJobDone\"},{\"$ref\":\"#/components/schemas/JobDeclined\"}]},\"MarkRequestedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the user requests a new mark (annotation) on a \
   resource\",\"properties\":{\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   '@id' of the resource the mark belongs to (W3C target.source). Routes the \
   event to the right viewer/state unit when a host mounts many viewers on one \
   session.\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"One \
   or more W3C \
   selectors\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"}},\"required\":[\"source\",\"selector\",\"motivation\"]},\"MarkSubmitEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a mark is submitted with its annotation \
   body\",\"properties\":{\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   '@id' of the resource the mark belongs to (W3C target.source). Routes the \
   submit to the state unit bound to that resource \226\128\148 without it, N \
   mounted units each create the annotation (N copies on N \
   resources).\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"One \
   or more W3C \
   selectors\"},\"body\":{\"$ref\":\"#/components/schemas/AnnotationBodies\",\"description\":\"Optional \
   body. Omit for annotations whose motivation alone is meaningful (e.g. \
   highlighting) or whose user-supplied content is empty (e.g. an assessing \
   annotation saved without comment text). Shape matches \
   Annotation.body.\"}},\"required\":[\"source\",\"motivation\",\"selector\"]},\"MarkUnarchiveCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to unarchive a previously archived \
   resource.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Optional: \
   where the resource's bytes are expected to be. When present the handler \
   VERIFIES the file exists and fails loudly if it does not, rather than \
   succeeding as a no-op. An instruction, not a copy of the stored fact (that \
   lives on the primary Representation). Working-tree URI, only file:// is \
   supported.\"}},\"required\":[\"resourceId\"]},\"MarkUpdateBodyCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to update an annotation's body with patch \
   operations.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/BodyOperation\"}}},\"required\":[\"annotationId\",\"resourceId\",\"operations\"]},\"MarkUpdateEntityTypesCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to replace the entity types on a \
   resource.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"currentEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"updatedEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"resourceId\",\"currentEntityTypes\",\"updatedEntityTypes\"]},\"MatchResourcesRequest\":{\"type\":\"object\",\"description\":\"Request \
   to search the knowledge base's resources by text. The Librarian answers: it \
   matches the text lexically, and when nothing matches, by \
   meaning.\",\"properties\":{\"search\":{\"type\":\"string\",\"description\":\"The \
   text to search \
   for.\"},\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"default\":0,\"description\":\"How \
   many of the resources the search finds are passed over before the page \
   begins.\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":200,\"default\":50,\"description\":\"The \
   most resources a page \
   has.\"}},\"required\":[\"search\"]},\"MatchResourcesResponse\":{\"type\":\"object\",\"description\":\"One \
   page of the resources a text search found, and which kind of answer it \
   is.\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources the search found in all, and not only on this \
   page.\"},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many of the resources the search found were passed over before this page, \
   as the request \
   stated.\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   limit the search was made \
   with.\"},\"matchKind\":{\"type\":\"string\",\"enum\":[\"lexical\",\"semantic\"],\"description\":\"What \
   kind of answer this is: 'lexical' \226\128\148 the resources matched the \
   query text; 'semantic' \226\128\148 no lexical match existed, and these \
   resources discuss the query per the vector index. Required so every \
   producer labels its answer; a UI can render semantic results as a different \
   kind of page ('no title matches, but these documents discuss \
   it').\"}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\",\"matchKind\"]},\"MatchResourcesResult\":{\"type\":\"object\",\"description\":\"Result \
   of searching resources by \
   text\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/MatchResourcesResponse\"}},\"required\":[\"response\"]},\"MatchSearchFailed\":{\"description\":\"The \
   payload of `match:search-failed`: a CommandError that names the reference \
   whose candidates could not be searched \
   for.\",\"allOf\":[{\"$ref\":\"#/components/schemas/CommandError\"},{\"type\":\"object\",\"properties\":{\"referenceId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   reference the search was asked \
   for.\"}},\"required\":[\"referenceId\"]}]},\"MatchSearchRequest\":{\"type\":\"object\",\"description\":\"Request \
   payload sent on the match:search-request bus channel to find candidate \
   matches.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   ID the reference annotation belongs to. Used to scope result events on the \
   EventBus so the events-stream delivers them to participants viewing this \
   resource.\"},\"referenceId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Annotation \
   ID of the reference to search candidates \
   for\"},\"context\":{\"$ref\":\"#/components/schemas/GatheredContext\",\"description\":\"Gathered \
   context for the reference \
   annotation\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":200,\"description\":\"Maximum \
   number of candidate results to \
   return\"},\"useSemanticScoring\":{\"type\":\"boolean\",\"default\":true,\"description\":\"Enable \
   semantic similarity scoring in addition to keyword \
   matching\"}},\"required\":[\"resourceId\",\"referenceId\",\"context\"]},\"MatchSearchResult\":{\"type\":\"object\",\"description\":\"Search \
   results payload emitted on match:search-results SSE \
   channel.\",\"properties\":{\"referenceId\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"response\":{\"type\":\"array\",\"description\":\"The \
   scored candidates, best \
   first.\",\"items\":{\"$ref\":\"#/components/schemas/ScoredResource\"}}},\"required\":[\"referenceId\",\"response\"]},\"MediaTokenRequest\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource ID to generate a media token \
   for\"}},\"required\":[\"resourceId\"]},\"MediaTokenResponse\":{\"type\":\"object\",\"properties\":{\"token\":{\"type\":\"string\",\"description\":\"Short-lived \
   media token for use as ?token= query parameter on resource \
   URLs\"}},\"required\":[\"token\"]},\"Motivation\":{\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"],\"description\":\"Xynolog-supported \
   W3C Web Annotation motivations - \
   https://www.w3.org/TR/annotation-vocab/#motivation\"},\"NewKnowledgeBase\":{\"type\":\"object\",\"description\":\"What \
   registering a knowledge base takes: everything a registered one holds but \
   its id, which the client's list makes. It has a did, because registering \
   follows a sign-in: the knowledge base has already said what it \
   is.\",\"properties\":{\"label\":{\"type\":\"string\",\"description\":\"What \
   a person reads the knowledge base as. Once the knowledge base has described \
   itself, its own \
   name.\"},\"endpoint\":{\"$ref\":\"#/components/schemas/KbEndpoint\"},\"did\":{\"type\":\"string\",\"description\":\"The \
   did the knowledge base reported of \
   itself.\"},\"lastRead\":{\"$ref\":\"#/components/schemas/KbRead\",\"description\":\"The \
   last time the knowledge base described itself. Absent until it has, in an \
   answer that carried this entry's \
   did.\"}},\"required\":[\"label\",\"endpoint\",\"did\"]},\"OcrConfidence\":{\"type\":\"object\",\"description\":\"How \
   well an OCR engine read the \
   pixels.\",\"properties\":{\"mean\":{\"type\":\"number\",\"description\":\"Mean \
   per-word confidence, \
   0-100.\"},\"lowConfidenceWords\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Words \
   the engine was unsure \
   of.\"},\"totalWords\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"mean\",\"lowConfidenceWords\",\"totalWords\"]},\"OneOrMoreAgents\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Agent\"},\"minItems\":1}],\"description\":\"One \
   Agent, or a non-empty list of them: the parties PROV-O and the Web \
   Annotation model let a resource or an annotation name in one place, as one \
   agent or \
   several.\"},\"OneOrMoreStrings\":{\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}],\"description\":\"One \
   string, or a non-empty list of them: a JSON-LD term that may take one value \
   or \
   several.\"},\"OneOrMoreUris\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}],\"description\":\"One \
   URI, or a non-empty list of them: a JSON-LD term that may name one resource \
   or \
   several.\"},\"PdfClass\":{\"type\":\"string\",\"enum\":[\"A\",\"B\",\"C\",\"D\",\"E\",\"F\",\"G\"],\"description\":\"The \
   class a PDF is sorted into, which decides how its text is read. \
   smelter/extraction-cases.json states what each class \
   is.\"},\"PdfTextItem\":{\"type\":\"object\",\"description\":\"One \
   positioned text run. Coordinates are PDF points with the origin at the \
   bottom-left of the page, Y increasing upward; the flip to canvas pixels \
   happens in the \
   browser.\",\"properties\":{\"start\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   inclusive.\"},\"end\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   exclusive.\"},\"page\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"1-indexed \
   page \
   number.\"},\"x\":{\"type\":\"number\"},\"y\":{\"type\":\"number\"},\"width\":{\"type\":\"number\"},\"height\":{\"type\":\"number\"}},\"required\":[\"start\",\"end\",\"page\",\"x\",\"y\",\"width\",\"height\"]},\"PersistedEventId\":{\"type\":\"string\",\"description\":\"`p-<scope>-<sequenceNumber>` \
   \226\128\148 the id of a persisted event delivered on a scoped \
   subscription. Resumable: send it back as that scope's `lastEventId`. Stable \
   across connections, so a client dedups by \
   it.\",\"pattern\":\"^p-.+-[0-9]+$\"},\"PrincipalProfileCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command saying what a principal is called. The gateway emits it when a \
   principal ACTS, carrying the display name it just verified on its token; a \
   principal may also emit it itself, for itself, which is how an agent, whose \
   token carries no name, says what it is called. Either way the gateway \
   stamps `_userId` with the sender's verified DID, so a principal names only \
   itself. The Stower persists it as principal:profiled, and only when the \
   name differs from the latest one recorded for that DID \226\128\148 so the \
   log holds one line per name a principal has had, not one per act. A name is \
   a fact ABOUT an identity, never part of the record of an act: no artifact \
   carries it, and readers resolve it from the profiles projection. Emitted \
   for a person and for an agent alike; never for a request that merely \
   reads.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   principal's DID, injected by the /bus/emit gateway from the verified token. \
   Clients do not set \
   this.\"},\"name\":{\"type\":\"string\",\"description\":\"The display name: \
   from the issuer's `name` claim, as verified on the token that carried an \
   act, or what the principal said of itself. A token with no name produces no \
   command from the gateway \226\128\148 the issuer is where a person's name \
   is set, and absence is recorded as \
   absence.\"}},\"required\":[\"name\"]},\"PrincipalProfiledPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for principal:profiled \226\128\148 what this principal is called, as the \
   issuer's verified `name` claim said or as the principal said of itself, \
   recorded once per change (system-level, no resourceId). The event's \
   `userId` is the principal's DID; this payload is the fact about it. \
   Provenance never reads it: every artifact joins on the DID alone, and this \
   is projected into profiles.json for readers to resolve against. Two lines \
   for one DID mean the name changed, and the timestamps say when \226\128\148 \
   which is why no artifact ever had to freeze a \
   copy.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"The \
   display name as of this event: from the issuer's verified `name` claim, or \
   what the principal said of \
   itself.\"}},\"required\":[\"name\"]},\"Profile\":{\"type\":\"object\",\"description\":\"What \
   a principal last said it is called, and when: the profile a \
   `principal:profiled` event \
   gives.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"The \
   name the principal last \
   gave.\"},\"since\":{\"type\":\"string\",\"description\":\"The timestamp of \
   the event that gave \
   it.\"}},\"required\":[\"name\",\"since\"],\"additionalProperties\":false},\"ProfilesProjection\":{\"type\":\"object\",\"description\":\"What \
   the principals of a knowledge base are called: the file \
   `projections/__system__/profiles.json` under the state directory, the sum \
   of the `principal:profiled` events. The Archivist writes it; the Archivist \
   and the Librarian read it to name the principals a reply mentions. Written \
   as JSON indented by two \
   spaces.\",\"properties\":{\"profiles\":{\"type\":\"object\",\"description\":\"Each \
   principal's current profile, keyed by its \
   DID.\",\"additionalProperties\":{\"$ref\":\"#/components/schemas/Profile\"}}},\"required\":[\"profiles\"],\"additionalProperties\":false},\"ProtectedResourceMetadata\":{\"type\":\"object\",\"description\":\"OAuth \
   2.0 Protected Resource Metadata (RFC 9728): which authorization server this \
   knowledge base trusts, served at /.well-known/oauth-protected-resource so a \
   client \226\128\148 the Browser, an MCP client \226\128\148 learns where to \
   send a user to sign in without configuration. A 401 from any protected \
   route points here in its WWW-Authenticate \
   challenge.\",\"properties\":{\"resource\":{\"type\":\"string\",\"description\":\"This \
   knowledge base's resource identifier: its did:web identity resolved to an \
   https URL (did:web:example.github.io:my-kb identifies \
   https://example.github.io/my-kb). This is the exact value a token's aud \
   claim must carry. It is an identifier, not an address \226\128\148 nothing \
   dereferences it, and a knowledge base reached over http in local \
   development still names itself by the https form, which is what makes the \
   value stable across every host, port and proxy it is reached \
   through.\"},\"authorization_servers\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Issuer \
   identifiers whose tokens this resource accepts \226\128\148 the configured \
   identity \
   issuer.\"},\"bearer_methods_supported\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"header\"]},\"description\":\"How \
   a bearer token reaches this resource: the Authorization header \
   only.\"},\"resource_name\":{\"type\":\"string\",\"description\":\"The \
   knowledge base's name, for a client's sign-in \
   prompt.\"}},\"required\":[\"resource\",\"authorization_servers\",\"bearer_methods_supported\"],\"additionalProperties\":false},\"ReplyEventId\":{\"type\":\"string\",\"description\":\"`e-<channel>:<correlationId>` \
   \226\128\148 the id of a frame that carries a correlationId. Deterministic: \
   the same reply has the same id on every connection, so a copy arriving on \
   two connections (a reconnect overlap, or a replay of a retained reply) \
   dedups. Never a resumption \
   watermark.\",\"pattern\":\"^e-[^:]+:[^:]+:.+$\"},\"Representation\":{\"type\":\"object\",\"description\":\"A \
   specific, byte-addressable rendition of a resource \
   (file/asset/variant).\",\"required\":[\"mediaType\"],\"additionalProperties\":true,\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"Stable \
   ID for this \
   representation.\"},\"@type\":{\"$ref\":\"#/components/schemas/OneOrMoreStrings\",\"description\":\"Type(s), \
   e.g., \
   schema:MediaObject.\"},\"mediaType\":{\"type\":\"string\",\"description\":\"MIME/media \
   type (e.g., text/markdown, \
   image/png).\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Working-tree \
   URI identifying where this rendition's bytes live. Only file:// is \
   supported (e.g. file://docs/overview.md). The single home of the storage \
   location: maintained across moves (yield:moved relocates it), absent when \
   the resource has no stored \
   bytes.\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
   of the payload in \
   bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
   SHA-256 of the bytes, as 64 lower-case hexadecimal digits with nothing \
   before them. Whatever compares the checksums of two representations \
   compares this \
   text.\",\"type\":\"string\"},\"encoding\":{\"type\":\"string\",\"description\":\"Compression/transfer \
   encoding if \
   applicable.\"},\"language\":{\"type\":\"string\",\"description\":\"IETF BCP \
   47 language tag (e.g., en, \
   es-ES).\"},\"width\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Pixels \
   (images/video).\"},\"height\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Pixels \
   (images/video).\"},\"duration\":{\"type\":\"number\",\"minimum\":0,\"description\":\"Seconds \
   (audio/video).\"},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/components/schemas/OneOrMoreUris\",\"description\":\"Profile/shape \
   the bytes conform to (e.g., a JSON profile or SVG \
   profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"Semantics \
   of this rendition relative to the resource (e.g., original, thumbnail, \
   preview, \
   derived).\",\"type\":\"string\",\"enum\":[\"original\",\"thumbnail\",\"preview\",\"optimized\",\"derived\",\"other\"]}}},\"RepresentationAddedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:representation-added domain \
   event\",\"properties\":{\"representation\":{\"$ref\":\"#/components/schemas/Representation\"}},\"required\":[\"representation\"]},\"RepresentationRemovedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:representation-removed domain \
   event\",\"properties\":{\"checksum\":{\"type\":\"string\",\"description\":\"Checksum \
   of the representation to \
   remove\"}},\"required\":[\"checksum\"]},\"ResourceAnnotations\":{\"type\":\"object\",\"description\":\"The \
   annotations on one resource, as its materialized view holds \
   them.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"},\"description\":\"Each \
   annotation as the `mark:added` event that recorded it carried it, with the \
   body changes recorded since applied. In the order they were first \
   recorded.\"},\"version\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many of the resource's events the view has \
   applied.\"},\"updatedAt\":{\"type\":\"string\",\"description\":\"The \
   timestamp of the last event applied; the empty string before \
   any.\"}},\"required\":[\"resourceId\",\"annotations\",\"version\",\"updatedAt\"],\"additionalProperties\":false},\"ResourceArchivedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:archived domain \
   event\",\"properties\":{\"reason\":{\"type\":\"string\"}}},\"ResourceClonedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:cloned domain \
   event\",\"properties\":{\"name\":{\"type\":\"string\"},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"contentChecksum\":{\"type\":\"string\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"storageUri\":{\"type\":\"string\",\"description\":\"Where \
   the clone's bytes are, on the resource's primary Representation \
   \226\128\148 the same single home `yield:created` writes \
   to.\"},\"parentResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"language\":{\"type\":\"string\"},\"creator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   made the clone \226\128\148 the emitter, derived at write time. A clone is \
   never job-fulfilling. Absent on events written before derivation existed, \
   whose emitter was their only \
   party.\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo, derived at write time: the cloner alone. The value the \
   resource view \
   carries.\"}},\"required\":[\"name\",\"format\",\"contentChecksum\",\"parentResourceId\"]},\"ResourceCreatedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:created domain \
   event\",\"properties\":{\"name\":{\"type\":\"string\"},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"contentChecksum\":{\"type\":\"string\",\"description\":\"SHA-256 \
   of \
   content\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"storageUri\":{\"type\":\"string\",\"description\":\"The \
   creating instruction's URI, recorded on the event. Append-only, so this \
   value never changes \226\128\148 the LOCATION the projection serves is \
   maintained across moves and lives on the resource's primary Representation, \
   relocated by yield:moved. Optional: a resource may have no bytes. \
   Working-tree URI, only file:// is supported (e.g. \
   file://docs/overview.md).\"},\"language\":{\"type\":\"string\"},\"isDraft\":{\"type\":\"boolean\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this resource was made in fulfilment of, when its create cited one. A \
   write that cites the same job on this resource, by the one who made it, is \
   attributed to that job's requester: the `creator` \
   here.\"},\"generatedFrom\":{\"type\":\"object\",\"description\":\"What this \
   resource was generated from: the resource, and the annotation on it when \
   the generation was for one. The resource's descriptor names the resource as \
   `wasDerivedFrom`.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}},\"required\":[\"resourceId\"]},\"generationPrompt\":{\"type\":\"string\"},\"generator\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\"},\"creator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Who \
   requested this resource \226\128\148 derived by the knowledge base at write \
   time, never sent by the emitter. For a resource created in fulfilment of a \
   job, the requester recorded on that job's job:assigned; otherwise the \
   emitter itself. Absent on events written before derivation existed, whose \
   emitter was their only \
   party.\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo, derived at write time from `creator` and the executor: \
   both parties when they differ, one when they are the same. The value the \
   resource view carries; readers do not re-derive \
   it.\"}},\"required\":[\"name\",\"format\",\"contentChecksum\"]},\"ResourceDescriptor\":{\"type\":\"object\",\"description\":\"Metadata \
   about a resource (1:1 with its URI). JSON-LD subject is @id. Link to \
   concrete bytes via \
   representations.\",\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true,\"properties\":{\"@context\":{\"description\":\"JSON-LD \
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
   references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceId\"}}],\"description\":\"W3C \
   PROV: the resource, or resources, this one was derived from, each by its \
   id\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"W3C \
   PROV \226\128\148 every party responsible for this resource, derived by the \
   knowledge base at creation from verified identities: `[requester, \
   generator]` for a resource a job produced, collapsed to the one agent when \
   the requester produced it. Never accepted from an \
   emitter.\"},\"generator\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"Software \
   peer that produced this resource (W3C Web Annotation model). Its identity \
   is the verified emitter of the create; the parameters are the producer's to \
   state.\"},\"conformsTo\":{\"$ref\":\"#/components/schemas/OneOrMoreUris\",\"description\":\"Profile/shape \
   URI this resource description conforms \
   to.\"},\"availableFormats\":{\"description\":\"Convenience set summarizing \
   media types across \
   representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
   or referenced byte-level renditions of this \
   resource.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Representation\"}}]},\"archived\":{\"type\":\"boolean\",\"description\":\"Application-specific: \
   Whether this resource is \
   archived\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Application-specific: \
   Entity types for this \
   resource\"},\"isDraft\":{\"type\":\"boolean\",\"description\":\"Application-specific: \
   Whether this resource is a \
   draft\"},\"sourceAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Application-specific: \
   ID of annotation that triggered \
   generation\"},\"sourceResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Application-specific: \
   ID of source resource for \
   clones/derivatives\"},\"originatedFrom\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"Original \
   URI from a source knowledge base when this resource was \
   imported\"}}},\"ResourceErrorEvent\":{\"type\":\"object\",\"description\":\"A \
   client-local notice that a command on a resource failed, for a UI to show: \
   the payload of `mark:create-error`, `mark:delete-error` and \
   `bind:body-error`. Emitted by the caller that awaited the command, which \
   knows whose command failed on which resource. The `*-failed` wire replies \
   are correlation plumbing and are not for \
   this.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the command \
   addressed.\"},\"message\":{\"type\":\"string\",\"description\":\"Human-readable \
   error \
   message.\"}},\"required\":[\"resourceId\",\"message\"]},\"ResourceId\":{\"type\":\"string\",\"description\":\"A \
   resource's id: a name, never the resource's URI or a path. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the rule. `__system__` is the one that \
   names no resource: the scope events about the knowledge base itself are \
   logged \
   under.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceMovedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:moved domain \
   event\",\"properties\":{\"fromUri\":{\"type\":\"string\",\"description\":\"Previous \
   file:// URI\"},\"toUri\":{\"type\":\"string\",\"description\":\"New file:// \
   URI\"}},\"required\":[\"fromUri\",\"toUri\"]},\"ResourceUnarchivedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:unarchived domain event (empty \
   payload)\"},\"ResourceUpdatedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:updated domain \
   event\",\"properties\":{\"contentChecksum\":{\"type\":\"string\",\"description\":\"SHA-256 \
   of new \
   content\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"contentChecksum\"]},\"ResourceUpload\":{\"type\":\"object\",\"description\":\"The \
   multipart upload that creates a resource. A client sends it to the \
   gateway's `POST /resources`; the gateway forwards it untouched to the \
   Archivist's `POST /resources`, which stores the bytes and records the \
   resource. One body, two \
   hops.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"Human-readable \
   resource \
   name\"},\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"},\"format\":{\"type\":\"string\",\"description\":\"Media type of \
   the content (e.g. text/plain, text/markdown, \
   image/png)\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Where \
   the content lives (file://... for local). Required \226\128\148 the client \
   names the location; the server does not derive \
   one.\"},\"language\":{\"type\":\"string\",\"description\":\"ISO 639-1 \
   language \
   code\"},\"entityTypes\":{\"type\":\"string\",\"description\":\"JSON-stringified \
   array of entity type \
   names\"},\"sourceAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"For \
   AI-generated resources: the annotation that triggered generation. Nested \
   into generatedFrom.annotationId on the persisted \
   event.\"},\"sourceResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"For \
   AI-generated resources: the source resource the generating annotation lives \
   on. Nested into generatedFrom.resourceId on the persisted \
   event.\"},\"generationPrompt\":{\"type\":\"string\",\"description\":\"For \
   AI-generated resources: the prompt that drove \
   generation\"},\"generator\":{\"type\":\"string\",\"description\":\"For \
   AI-generated resources: JSON-stringified Agent naming the model/worker that \
   produced the content. Its identity must be the uploading agent's own \
   \226\128\148 the knowledge base refuses a generator naming anyone else. \
   `creator` and `wasAttributedTo` are never sent; the knowledge base derives \
   them from the cited \
   job.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this resource fulfils, when a worker is creating it. Forwarded onto \
   yield:create; the knowledge base derives who requested the resource from \
   the cited job's own events, and refuses a worker-role create that cites \
   none. Absent for a person's own \
   upload.\"},\"isDraft\":{\"type\":\"string\",\"description\":\"'true' or \
   'false' \226\128\148 whether the resource is a \
   draft\"},\"cloneToken\":{\"type\":\"string\",\"description\":\"A clone \
   token from `yield:clone-token-requested`. With it, the resource is created \
   as a clone of the token's source, inheriting its entity types; `language`, \
   `entityTypes` and the generation fields are then not \
   read.\"},\"archiveOriginal\":{\"type\":\"string\",\"description\":\"With \
   `cloneToken`: 'true' archives the source once the clone \
   exists.\"}},\"required\":[\"name\",\"file\",\"format\",\"storageUri\"]},\"ResourceView\":{\"type\":\"object\",\"description\":\"A \
   resource's materialized view: the file the Archivist writes at \
   `resources/<ab>/<cd>/<resourceId>.json` under the knowledge base's state \
   directory, and every reader of that file reads. It is what the resource's \
   events add up to, and is rebuilt from the event log whenever it is missing. \
   Written as JSON indented by two spaces, by writing a sibling temporary file \
   and renaming it onto the path, so a reader sees a whole document or \
   none.\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"annotations\":{\"$ref\":\"#/components/schemas/ResourceAnnotations\"},\"lastSequence\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   sequence number of the last event applied. A graph read that follows a \
   write waits for the graph projection to reach \
   it.\"}},\"required\":[\"resource\",\"annotations\",\"lastSequence\"],\"additionalProperties\":false},\"ScoredResource\":{\"allOf\":[{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},{\"type\":\"object\",\"properties\":{\"score\":{\"type\":\"number\",\"description\":\"Relevance \
   score assigned by the matcher; higher is a better \
   candidate.\"},\"matchReason\":{\"type\":\"string\",\"description\":\"Human-readable \
   reason for the match.\"}}}],\"description\":\"A resource returned by a \
   search, carrying its relevance score and the reason it \
   matched.\"},\"Selector\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/TextPositionSelector\"},{\"$ref\":\"#/components/schemas/TextQuoteSelector\"},{\"$ref\":\"#/components/schemas/SvgSelector\"},{\"$ref\":\"#/components/schemas/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/components/schemas/TextPositionSelector\",\"TextQuoteSelector\":\"#/components/schemas/TextQuoteSelector\",\"SvgSelector\":\"#/components/schemas/SvgSelector\",\"FragmentSelector\":\"#/components/schemas/FragmentSelector\"}},\"description\":\"One \
   W3C selector: a way of finding a segment of a resource. Tell them apart by \
   `type`, which is required on each and \
   single-valued.\"},\"SemanticMatch\":{\"type\":\"object\",\"properties\":{\"text\":{\"type\":\"string\",\"description\":\"The \
   chunk text that \
   matched\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Source \
   resource ID\"},\"resourceName\":{\"type\":\"string\",\"description\":\"The \
   source resource's display name, resolved from its view at gather time. \
   Required: a match card must name its source, and corpus matches routinely \
   come from outside the graph neighborhood, so there is no node to borrow a \
   name from. A match whose source no longer resolves to a view is dropped by \
   the producer rather than served \
   nameless.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Source \
   annotation ID, if the match is from an \
   annotation\"},\"score\":{\"type\":\"number\",\"description\":\"Cosine \
   similarity score \
   (0-1)\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types on the matched \
   passage\"},\"machineRead\":{\"type\":\"boolean\",\"description\":\"True \
   when this passage's text was recognized from pixels (OCR of a scanned page) \
   rather than read from the document. Absent means read directly \226\128\148 \
   the common case \226\128\148 so the flag is only present where it changes \
   how the text should be trusted. It travels with the passage because a \
   consumer receives the chunk with no document attached and cannot recompute \
   how the text was \
   obtained.\"}},\"required\":[\"text\",\"resourceId\",\"resourceName\",\"score\"]},\"ServiceAddress\":{\"type\":\"object\",\"description\":\"The \
   host and port a service listens \
   at.\",\"properties\":{\"host\":{\"type\":\"string\",\"minLength\":1},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535}},\"required\":[\"host\",\"port\"],\"additionalProperties\":false},\"ServiceIdentity\":{\"type\":\"object\",\"description\":\"The \
   identity provider a service's account signs in at, by its \
   issuer.\",\"properties\":{\"issuer\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   issuer URL, exactly as tokens carry it in \
   `iss`.\"}},\"required\":[\"issuer\"],\"additionalProperties\":false},\"SessionJoinedEvent\":{\"type\":\"object\",\"description\":\"A \
   participant opened a live connection to this KB \226\128\148 an SSE stream \
   on /bus/subscribe. Presence is CONNECTION lifecycle, not login: a token can \
   be minted and sit unused, so what this reports is that someone is WATCHING. \
   One person with two tabs produces two of these, which is why connectionId \
   is required \226\128\148 the DID alone cannot tell two connections apart, \
   and a consumer that counts DIDs will undercount \
   viewers.\",\"properties\":{\"participant\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the authenticated principal on that connection. A person or a software \
   agent \226\128\148 the bus does not \
   distinguish.\"},\"connectionId\":{\"type\":\"string\",\"description\":\"Identifies \
   this connection for its lifetime. The matching session:left carries the \
   same \
   value.\"}},\"required\":[\"participant\",\"connectionId\"]},\"SessionLeftEvent\":{\"type\":\"object\",\"description\":\"A \
   participant's live connection to this KB ended \226\128\148 the SSE stream \
   aborted. Carries the same connectionId as the session:joined that opened \
   it, so a consumer tracking who is present can retire the right connection \
   rather than assuming one per \
   participant.\",\"properties\":{\"participant\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the authenticated principal on that \
   connection.\"},\"connectionId\":{\"type\":\"string\",\"description\":\"The \
   connectionId announced by the matching \
   session:joined.\"}},\"required\":[\"participant\",\"connectionId\"]},\"SettingsHoverDelayChangedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the hover delay setting \
   changes\",\"properties\":{\"hoverDelayMs\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"hoverDelayMs\"]},\"SettingsLocaleChangedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the UI locale setting \
   changes\",\"properties\":{\"locale\":{\"type\":\"string\"}},\"required\":[\"locale\"]},\"SettingsThemeChangedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the UI theme setting \
   changes\",\"properties\":{\"theme\":{\"type\":\"string\",\"enum\":[\"light\",\"dark\",\"system\"]}},\"required\":[\"theme\"]},\"SmeltRebuildAnchorsCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to rebuild anchored-text artifacts by re-running extraction \
   \226\128\148 every geometry-capable resource when resourceId is absent, one \
   resource when present. Served by the Smelter, serialized (each unit can be \
   a multi-second OCR pass), and never destructive: nothing is deleted first, \
   stale entries are simply overwritten. Re-anchoring makes zero embedding \
   calls \226\128\148 the vectors are already correct; only the derived map is \
   re-made. Partial completion replies failed, with counts: a rebuild that \
   quietly skipped resources would present exactly like a document with no \
   text.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"When \
   present, re-anchor only this resource; otherwise every geometry-capable \
   resource in the \
   catalog.\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}}},\"SmeltSettled\":{\"type\":\"object\",\"description\":\"The \
   payload of `smelt:settled`: the Smelter's decision for one resource's \
   content, keyed by the checksum of the bytes it inspected. `indexed`: the \
   content is in the vector index. `skipped`: it declined, and `reason` says \
   why.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource whose content was \
   inspected.\"},\"contentChecksum\":{\"type\":\"string\",\"description\":\"The \
   checksum of the bytes \
   inspected.\"},\"outcome\":{\"type\":\"string\",\"enum\":[\"indexed\",\"skipped\"]},\"reason\":{\"type\":\"string\",\"enum\":[\"no-extractor\",\"empty\",\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"],\"description\":\"Why \
   the content was \
   skipped.\"}},\"required\":[\"resourceId\",\"contentChecksum\",\"outcome\"]},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource this body leads \
   to\"},\"purpose\":{\"$ref\":\"#/components/schemas/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"}},\"required\":[\"type\",\"source\"]},\"StatusResponse\":{\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\"},\"version\":{\"type\":\"string\"},\"features\":{\"type\":\"object\",\"properties\":{\"semanticContent\":{\"type\":\"string\"},\"collaboration\":{\"type\":\"string\"}},\"required\":[\"semanticContent\",\"collaboration\"]},\"message\":{\"type\":\"string\"},\"authenticatedAs\":{\"type\":\"string\"}},\"required\":[\"status\",\"version\",\"features\",\"message\"]},\"StorageUriEntry\":{\"type\":\"object\",\"description\":\"One \
   entry of the storage-uri index: the file \
   `projections/storage-uri/<ab>/<cd>/<sha256 of the URI, hex>.json` under the \
   state directory. It answers which resource's content is at a place in the \
   working tree. Written as JSON indented by two spaces, `uri` \
   first.\",\"properties\":{\"uri\":{\"type\":\"string\",\"description\":\"The \
   `file://` URI of a place in the working tree, relative to the knowledge \
   base's \
   root.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"uri\",\"resourceId\"],\"additionalProperties\":false},\"StoredEventResponse\":{\"type\":\"object\",\"description\":\"A \
   persisted domain event with metadata. Flat shape \226\128\148 event fields \
   and metadata are \
   peers.\",\"properties\":{\"id\":{\"type\":\"string\",\"description\":\"Unique \
   event ID (UUID)\"},\"type\":{\"type\":\"string\",\"description\":\"Event \
   type (flow verb name, e.g. \
   mark:added)\"},\"timestamp\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   the event \
   occurred\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the user who triggered the \
   event\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   this event affects (absent for system \
   events)\"},\"version\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Event \
   schema \
   version\"},\"payload\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"Event-type-specific \
   payload\"},\"metadata\":{\"$ref\":\"#/components/schemas/EventMetadata\"}},\"required\":[\"id\",\"type\",\"timestamp\",\"userId\",\"version\",\"payload\",\"metadata\"]},\"SupportedMediaType\":{\"type\":\"string\",\"description\":\"Base \
   MIME types (no parameters) admitted by Xynolog. Membership is the \
   create/yield gate \226\128\148 every member is storable, nameable, and \
   uploadable. What more the system can do with a type (render, annotate, \
   extract text, author) is curated per type in @xynolog/core's media-type \
   registry, which is keyed by this \
   enum.\",\"enum\":[\"text/plain\",\"text/markdown\",\"text/html\",\"text/css\",\"text/csv\",\"text/xml\",\"application/json\",\"application/xml\",\"application/yaml\",\"application/x-yaml\",\"application/pdf\",\"application/msword\",\"application/vnd.openxmlformats-officedocument.wordprocessingml.document\",\"application/vnd.ms-excel\",\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\",\"application/vnd.ms-powerpoint\",\"application/vnd.openxmlformats-officedocument.presentationml.presentation\",\"application/zip\",\"application/gzip\",\"application/x-tar\",\"application/x-7z-compressed\",\"application/octet-stream\",\"application/wasm\",\"image/png\",\"image/jpeg\",\"image/gif\",\"image/webp\",\"image/svg+xml\",\"image/bmp\",\"image/tiff\",\"image/x-icon\",\"video/mp4\",\"video/mpeg\",\"video/webm\",\"video/ogg\",\"video/quicktime\",\"video/x-msvideo\",\"audio/mpeg\",\"audio/wav\",\"audio/ogg\",\"audio/webm\",\"audio/aac\",\"audio/flac\",\"text/javascript\",\"application/javascript\",\"text/x-typescript\",\"application/typescript\",\"text/x-python\",\"text/x-java\",\"text/x-c\",\"text/x-c++\",\"text/x-csharp\",\"text/x-go\",\"text/x-rust\",\"text/x-ruby\",\"text/x-php\",\"text/x-swift\",\"text/x-kotlin\",\"text/x-shell\",\"font/woff\",\"font/woff2\",\"font/ttf\",\"font/otf\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"type\":\"string\",\"description\":\"SVG \
   markup defining the region (must include xmlns \
   attribute)\"}},\"required\":[\"type\",\"value\"]},\"TagCategory\":{\"type\":\"object\",\"description\":\"A \
   single category within a tag schema (e.g. 'Issue' in IRAC, 'distinguished' \
   in legal-citation-treatment). Each category carries methodology-bound \
   semantics: a name, a description, and examples used in the LLM \
   prompt.\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"type\":\"object\",\"description\":\"A \
   structural-analysis schema (e.g. legal-irac, scientific-imrad, \
   argument-toulmin). Defines a methodology framework as an id, name, \
   description, domain hint, and an ordered list of categories. KBs and their \
   skills register schemas with the runtime registry via \
   `frame.addTagSchema(...)` at session \
   start.\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"type\":\"string\",\"description\":\"Free-form \
   domain hint (e.g. 'legal', 'scientific', 'general'). Used in the LLM prompt \
   to tune the model's analysis voice. KB authors \
   choose.\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]},\"TagSchemaAddedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for frame:tag-schema-added domain event (system-level, no resourceId \
   \226\128\148 fan-out is global to the \
   KB).\",\"properties\":{\"schema\":{\"$ref\":\"#/components/schemas/TagSchema\"}},\"required\":[\"schema\"]},\"TagSchemasProjection\":{\"type\":\"object\",\"description\":\"The \
   knowledge base's tag schemas: the file \
   `projections/__system__/tagschemas.json` under the state directory, the sum \
   of the `frame:tag-schema-added` events. Written as JSON indented by two \
   spaces.\",\"properties\":{\"tagSchemas\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/TagSchema\"},\"description\":\"Every \
   tag schema added, sorted by `id`. A schema added again under an `id` \
   replaces the one \
   held.\"}},\"required\":[\"tagSchemas\"],\"additionalProperties\":false},\"TaggingJobParams\":{\"type\":\"object\",\"description\":\"What \
   a tagging job takes: passages of the resource are marked with categories of \
   one tag \
   schema.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"tagging\"]},\"schemaId\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   tag schema to tag by. It is one the knowledge base \
   registers.\"},\"categories\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1,\"description\":\"The \
   categories of that schema to tag \
   with.\"},\"language\":{\"type\":\"string\",\"description\":\"The language \
   the annotations' own text is written in. BCP \
   47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\",\"schemaId\",\"categories\"],\"additionalProperties\":false},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: where the selected text \
   starts.\"},\"end\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: just past where the selected text \
   ends.\"}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"type\":\"string\",\"description\":\"The \
   text content (e.g., entity type \
   name)\"},\"purpose\":{\"$ref\":\"#/components/schemas/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"},\"format\":{\"type\":\"string\",\"description\":\"MIME type \
   (defaults to \
   text/plain)\"},\"language\":{\"type\":\"string\",\"description\":\"BCP 47 \
   language \
   tag\"}},\"required\":[\"type\",\"value\"]},\"UnitCursor\":{\"type\":\"object\",\"description\":\"The \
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
   trust.\",\"properties\":{\"next\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Unicode \
   code points of the text consumed once the last COMMITTED chunk completed \
   \226\128\148 the resume position, and the length of the text for a unit \
   whose last chunk it was. Deliberately the chunk's `next`, never its `at`: \
   the checkpoint must not lead the log, so it records where a chunk that is \
   already durable ended, not where the in-flight one began. Recording `at` \
   would make a resume re-run the chunk it already paid \
   for.\"},\"size\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   token size that last committed chunk was cut at \226\128\148 the \
   calibration the attempt paid for over the chunks before it. A resume seeds \
   from this and then takes ONE adaptive step, as if the last outcome were a \
   failure, which it was: the job died. Seeding alone would re-cut the failing \
   piece identically; opening at the default would discard the \
   calibration.\"},\"found\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Items \
   detection has returned for this unit through the last committed chunk \
   \226\128\148 the numerator a resumed attempt continues from rather than \
   restarting at zero. Counts what the model reported, before \
   dedupe.\"},\"emitted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   actually committed for this unit through the last committed chunk, after \
   dedupe. With `found` and `errors` it is what the job's terminal result \
   reports, so a resumed unit seeds all three and its record describes the \
   whole document rather than one attempt's \
   share.\"},\"errors\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Items \
   detection returned for this unit through the last committed chunk that \
   could not be anchored in the text. Carried with the other two tallies so \
   that a resumed job reports the whole document's, and not only its last \
   attempt's.\"}},\"required\":[\"next\",\"size\",\"found\",\"emitted\",\"errors\"]},\"UpdateAnnotationBodyRequest\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   ID containing the annotation (required for O(1) Layer 3 \
   lookup)\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/BodyOperation\"},\"minItems\":1,\"description\":\"Array \
   of body modification operations to \
   apply\"}},\"required\":[\"resourceId\",\"operations\"]},\"UserId\":{\"type\":\"string\",\"description\":\"The \
   identity of whoever did something, a person or a software agent alike: a \
   DID (`did:web:<domain>:users:<subject>`, \
   `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a \
   name, an address, or a row in a table. What follows `did:` is not \
   constrained further: a subject is the issuer's, percent-encoded, and that \
   encoding leaves some punctuation as it \
   is.\",\"pattern\":\"^did:\\\\S+$\"},\"UserResponse\":{\"type\":\"object\",\"description\":\"The \
   authenticated principal, as this knowledge base names it.\\n\\nThe `did` is \
   the identity: it is what the bus stamps on every event, what resource \
   creation is attributed to, and what a client must compare against to \
   recognise its own work in the data. It is the only identifier: a row id \
   would appear nowhere else in the system and correlate with \
   nothing.\\n\\nThe remaining fields exist to be displayed, and all of them \
   come from the token's own \
   claims.\",\"properties\":{\"did\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   authenticated principal's DID: `did:web:<domain>:agents:<subject>` for an \
   agent, whose token's `kind` claim is `agent`, and \
   `did:web:<domain>:users:<subject>` for a person, where the subject is the \
   issuer claim the knowledge base names its principals by \
   (`identity.subjectClaim`).\"},\"email\":{\"type\":[\"string\",\"null\"],\"description\":\"The \
   address the token carries, when it carries one: an agent's account need not \
   have \
   one.\"},\"name\":{\"type\":[\"string\",\"null\"]},\"image\":{\"type\":[\"string\",\"null\"]},\"domain\":{\"type\":\"string\",\"description\":\"The \
   knowledge base's domain: the authority the principal is named \
   under.\"}},\"required\":[\"did\",\"email\",\"name\",\"image\",\"domain\"]},\"WeaveApplied\":{\"type\":\"object\",\"description\":\"The \
   payload of `weave:applied`: the Weaver has applied a resource's events to \
   the graph up to this sequence number. Emitted after applying an event, or a \
   batch's last \
   event.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource whose events were \
   applied.\"},\"sequenceNumber\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   resource-stream sequence of the last applied \
   event.\"}},\"required\":[\"resourceId\",\"sequenceNumber\"]},\"WeaveRebuildCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to rebuild the graph projection from the event log \226\128\148 the \
   whole graph when resourceId is absent, one resource when present. Served by \
   the Weaver; replaces direct rebuild access, which does not survive the \
   Weaver's container \
   split.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"When \
   present, rebuild only this resource; otherwise clear and rebuild the entire \
   graph.\"},\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}}},\"YieldCloneCreateCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to create a cloned resource from a clone token. Bytes are stored by \
   the upload path BEFORE this command is emitted, because bytes travel over \
   HTTP and never over the bus \226\128\148 the command carries the storage \
   coordinates, never \
   content.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"token\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Where \
   the caller already wrote the clone's bytes \226\128\148 an instruction, not \
   a copy of the stored fact (that lives on the primary Representation). Bytes \
   are stored through the byte door BEFORE this command is sent, so this names \
   an existing file. Working-tree URI, only file:// is \
   supported.\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"archiveOriginal\":{\"type\":\"boolean\"}},\"required\":[\"token\",\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\"]},\"YieldCloneCreated\":{\"type\":\"object\",\"description\":\"Success \
   response after creating a cloned \
   resource.\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/YieldedResource\"}},\"required\":[\"response\"]},\"YieldClonePersistCommand\":{\"type\":\"object\",\"description\":\"Command: \
   stow an already-uploaded clone's bytes and append `yield:cloned`.\\n\\nThe \
   INNER half of the clone flow. `yield:clone-create` reaches the \
   CloneTokenManager, which alone can validate the token and read the source's \
   entity types; it then emits this so the Stower \226\128\148 the only \
   appendEvent caller \226\128\148 writes the domain event.\\n\\nDistinct from \
   `yield:create` because a clone is a distinct operation, not a creation with \
   an extra field. It REQUIRES a parent, and that requirement is what a \
   separate command expresses: an optional `parentResourceId` on the create \
   command could not say that a clone without a parent is not a clone. \
   `ResourceClonedPayload` requires it for the same reason.\\n\\nGenerated \
   resources are NOT clones: they carry provenance in `generatedFrom` and stay \
   on \
   `yield:create`.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Injected \
   by the gateway from the authenticated principal; never supplied by a wire \
   caller.\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"type\":\"string\",\"description\":\"The \
   caller's instruction for WHERE the bytes are \226\128\148 the uploader \
   wrote them before emitting this. The stored location lives on the clone's \
   primary Representation, the one home of a storage \
   URI.\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"language\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"description\":\"Inherited \
   from the source resource by the CloneTokenManager, which is the only party \
   that knows the token is \
   valid.\",\"items\":{\"type\":\"string\"}},\"parentResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource this one is cloned FROM. Required: it is what makes this a clone \
   rather than a \
   creation.\"}},\"required\":[\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\",\"parentResourceId\"]},\"YieldClonePersistOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after cloning a resource, matched to the originating command by \
   correlationId.\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/YieldedResource\",\"description\":\"The \
   clone's identity \226\128\148 a new resource, distinct from its \
   parent.\"}},\"required\":[\"response\"]},\"YieldCloneResourceRequest\":{\"type\":\"object\",\"description\":\"Bus \
   command to request cloning a resource using a clone \
   token.\",\"properties\":{\"token\":{\"type\":\"string\"}},\"required\":[\"token\"]},\"YieldCloneTokenRequest\":{\"type\":\"object\",\"description\":\"Bus \
   command to request a clone token for a \
   resource.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]},\"YieldCreateCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to create a yielded resource in the knowledge \
   base.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   emitter's capabilities (the token's `roles`), injected by the /bus/emit \
   gateway. Clients do not set this. An emitter carrying the worker role must \
   cite the job this resource fulfils in `jobId`; the Stower refuses the \
   create \
   otherwise.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this resource fulfils. Required when the emitter carries the worker \
   role; absent for self-initiated work (a person, or an agent acting on its \
   own). The knowledge base derives who requested this resource from the cited \
   job's own events \226\128\148 the emitter never says who the work was \
   for.\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"type\":\"string\",\"description\":\"The \
   caller's instruction for WHERE the bytes are \226\128\148 not a copy of the \
   stored fact. The stored location lives on the resource's primary \
   Representation (`Representation.storageUri`), which is its single home; \
   this field is the message that puts it there. Working-tree URI, only \
   file:// is supported (e.g. \
   file://docs/overview.md).\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/components/schemas/ContentFormat\"},\"language\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"type\":\"boolean\"},\"generatedFrom\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\"}}},\"generationPrompt\":{\"type\":\"string\"},\"generator\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"The \
   Software peer that produced the content, when software did. Its identity \
   must be the emitter's own \226\128\148 the knowledge base refuses a \
   generator naming anyone else, and supplies it from the verified emitter \
   when omitted. `creator` and `wasAttributedTo` are never sent; the knowledge \
   base derives them from the emitter and the cited \
   job.\"}},\"required\":[\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\"]},\"YieldCreateOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after creating a yielded resource, matched to the originating command \
   by \
   correlationId.\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/YieldedResource\",\"description\":\"The \
   created resource's \
   identity.\"}},\"required\":[\"response\"]},\"YieldJobCompleteCommand\":{\"type\":\"object\",\"description\":\"A \
   `yield` job's worker says the job is complete, with what a `yield` job \
   reports.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"The \
   annotation the job's context was focused on, when it was focused on one. \
   Lets a client route the completion to that \
   annotation.\"},\"result\":{\"$ref\":\"#/components/schemas/YieldJobResult\"},\"durability\":{\"$ref\":\"#/components/schemas/DurabilityEvidence\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"YieldJobCreateCommand\":{\"type\":\"object\",\"description\":\"Create \
   a `yield` job: make a resource from a gathered context. It names no \
   resource of its own: the job is about the resource its context focuses on, \
   which the Dispatcher reads from \
   `params.context.focus`.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   emitter's roles, injected by the gateway when it has any. Clients do not \
   set \
   this.\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"params\":{\"$ref\":\"#/components/schemas/GenerationJobParams\"}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false},\"YieldJobDone\":{\"type\":\"object\",\"description\":\"What \
   a `yield` job reports when it has made its resource. The worker creates the \
   resource first (the create round trip returns its id), then emits \
   job:complete carrying it, so resourceId is always present on the \
   wire.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"ID \
   of the generated resource, obtained by the worker from the create \
   round-trip before job:complete is \
   emitted\"},\"resourceName\":{\"type\":\"string\",\"description\":\"Name of \
   the generated \
   resource\"},\"truncated\":{\"type\":\"boolean\",\"description\":\"True when \
   the model stopped at the maxTokens ceiling \226\128\148 the artifact is cut \
   off, not complete. Derived at the producer from the provider's stopReason \
   ('max_tokens' \226\134\146 true); required because the worker always \
   knows.\"}},\"required\":[\"resourceId\",\"resourceName\",\"truncated\"],\"additionalProperties\":false},\"YieldJobFilter\":{\"type\":\"object\",\"description\":\"`yield` \
   jobs.\",\"properties\":{\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]}},\"required\":[\"jobType\"],\"additionalProperties\":false},\"YieldJobQueuedEvent\":{\"type\":\"object\",\"description\":\"A \
   pending `yield` job, announced with what it is asked to make and without \
   its \
   `context`.\",\"properties\":{\"jobId\":{\"$ref\":\"#/components/schemas/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"The \
   DID of the principal whose `job:create` created the \
   job.\"},\"params\":{\"$ref\":\"#/components/schemas/GenerationJobRequest\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"userId\",\"params\"]},\"YieldJobResult\":{\"description\":\"What \
   a `yield` job reports when it concludes without failing: the resource it \
   made, or a decline. Neither names its kind: a decline is the one with \
   `declined`.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/YieldJobDone\"},{\"$ref\":\"#/components/schemas/JobDeclined\"}]},\"YieldUpdateCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to update a yielded resource's storage \
   content.\",\"properties\":{\"_userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"storageUri\":{\"type\":\"string\",\"description\":\"The \
   caller's instruction for WHERE the bytes are \226\128\148 not a copy of the \
   stored fact. The stored location lives on the resource's primary \
   Representation (`Representation.storageUri`), which is its single home; \
   this field is the message that puts it there. Working-tree URI, only \
   file:// is supported (e.g. \
   file://docs/overview.md).\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"storageUri\",\"contentChecksum\",\"byteSize\"]},\"YieldUpdateOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after updating a yielded resource, matched to the originating command \
   by \
   correlationId.\",\"properties\":{\"response\":{\"$ref\":\"#/components/schemas/YieldedResource\",\"description\":\"The \
   updated resource's \
   identity.\"}},\"required\":[\"response\"]},\"YieldedResource\":{\"type\":\"object\",\"description\":\"The \
   resource a yield command wrote, by its \
   id.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"}},\"required\":[\"resourceId\"]}},\"securitySchemes\":{\"bearerAuth\":{\"type\":\"http\",\"scheme\":\"bearer\",\"bearerFormat\":\"JWT\",\"x-xynolog-limits\":{\"keySetMaxAgeSeconds\":600,\"keyRefetchCooldownSeconds\":30,\"keyFetchDeadlineSeconds\":5,\"refusalsPerSecond\":10,\"refusalBurst\":100,\"refusalHolders\":1024},\"description\":\"`Authorization: \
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
   displayed when present. Capabilities ride a flat `roles` array: \
   `xynolog-service` marks a service's account, and `xynolog-worker` grants \
   the right to claim jobs. specs/src/principals/roles.json states the claims \
   and the roles. A token whose claims do not make a `UserId` names no \
   principal and is refused. Whatever route it reaches, the verified holder's \
   DID is what `POST /bus/emit` stamps as `_userId`, and the token's `roles` \
   what it stamps as `_roles`. How every name here is formed \226\128\148 the \
   encoding exactly, with cases \226\128\148 is \
   specs/src/principals/cases.json.\\n\\n**Refused requests.** A request whose \
   credential is refused is counted against the holder its token names, read \
   without verifying it: the claim the gateway names a holder by, \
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
   another.\"},\"mediaToken\":{\"type\":\"apiKey\",\"in\":\"query\",\"name\":\"token\",\"description\":\"A \
   media token from `POST /api/tokens/media`, as gateway/media-token.json \
   states it: signed by the gateway's own key ring (`JWT_SECRET`), which signs \
   nothing else, naming the knowledge base whose gateway minted it and one of \
   its resources. Accepted only by `GET /api/resources/{id}` of that knowledge \
   base's gateway, and only for the resource it names: a gateway sharing the \
   ring but serving another knowledge base refuses it \226\128\148 for \
   `<img>`, PDF.js and download links, which cannot send a header.\"}}}}"
[@@ocaml.doc
  "The gateway's OpenAPI document, bundled whole, as the gateway serves it."]

let archivist_openapi =
  "{\"openapi\":\"3.1.1\",\"info\":{\"title\":\"Xynolog \
   Archivist\",\"version\":\"0.1.0\",\"description\":\"The Archivist's HTTP \
   surface: what the gateway (and only the fleet's own services) call to store \
   and read the knowledge base's bytes, read its linked-data descriptions and \
   the text extracted from its content, and read the event log by position, to \
   replay a resource's events and to follow the record; and what the Smelter \
   calls to keep the anchored-text store. Everything else reaches the \
   Archivist over the bus.\\n\\n**How long a caller waits.** A caller gives \
   the Archivist `x-xynolog-limits.connectSeconds` to take its connection, and \
   `readSeconds` for each part of an answer: for the answer to begin once its \
   request is sent whole, and for each next part of an answer that streams. \
   Past either, the call has failed. A connection not taken within \
   `connectSeconds` means the Archivist cannot be reached: that call is not \
   made again. No bound is put on a whole answer, nor on sending a request: a \
   large upload or a large document takes as long as it takes, as long as it \
   keeps coming.\\n\\nThe waits nest, so the one inside ends first and is \
   answered: `readSeconds` is longer than the Archivist holds a read of \
   anchored text for the Smelter (`settleWaitSeconds` of `GET \
   /resources/{id}/anchored-text`), and `connectSeconds` and `readSeconds` \
   together, within which the answer to a read the gateway makes begins from \
   the read's first send, its retry included, are shorter than a client's \
   deadline on a request to the gateway (`httpRequestTimeoutMs`, \
   specs/src/client/timing.json), so a read the gateway makes for a client has \
   failed, and the gateway has answered, before the client stops waiting. The \
   reader's protocol rules (`reader/lib/protocol_rules.ml`) hold the \
   order.\",\"license\":{\"name\":\"Apache-2.0\",\"url\":\"https://www.apache.org/licenses/LICENSE-2.0\"}},\"servers\":[{\"url\":\"http://{host}:{port}\",\"description\":\"The \
   address the gateway's configuration names (`archivist.host`, \
   `archivist.port`).\",\"variables\":{\"host\":{\"default\":\"archivist\"},\"port\":{\"default\":\"24103\"}}}],\"x-xynolog-limits\":{\"connectSeconds\":5,\"readSeconds\":20},\"paths\":{\"/health\":{\"get\":{\"operationId\":\"getHealth\",\"summary\":\"Liveness\",\"description\":\"Answers \
   while the process serves. Public: the launcher probes it before any \
   credential \
   exists.\",\"security\":[],\"responses\":{\"200\":{\"description\":\"The \
   Archivist \
   serves.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistHealth\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/events\":{\"get\":{\"operationId\":\"listStreams\",\"summary\":\"Every \
   stream of the event log, and where each stands\",\"description\":\"Every \
   stream the event log holds, each resource's and `__system__`, with the \
   sequence number of its last event. A service that follows the record reads \
   it as it starts and each time its stream opens again, and reads on only the \
   streams that \
   moved.\",\"security\":[{\"serviceAccount\":[]}],\"responses\":{\"200\":{\"description\":\"The \
   streams.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistStreamsResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"description\":\"The \
   event log could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/events/{resourceId}\":{\"get\":{\"operationId\":\"getResourceEvents\",\"summary\":\"One \
   stream's events from one sequence number, a page at a \
   time\",\"description\":\"The events of one stream whose sequence number is \
   at least `fromSequence`, in log order: at most `x-xynolog-limits.maxEvents` \
   of them, with the sequence number of the stream's last event. A reader that \
   wants every event from there asks again from the sequence after the last \
   one it was given, until it has the last. A stream is a resource's, or \
   `__system__`, the knowledge base's own. The one read of the event log by \
   position this surface serves: the gateway reads it to replay a scope a \
   subscriber resumes, and a service that follows the record reads it to take \
   what its stream did not \
   deliver.\",\"security\":[{\"serviceAccount\":[]}],\"x-xynolog-limits\":{\"maxEvents\":1000},\"parameters\":[{\"name\":\"resourceId\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource whose stream is read, or `__system__` for the knowledge base's \
   own; \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"name\":\"fromSequence\",\"in\":\"query\",\"required\":true,\"description\":\"The \
   first sequence number wanted, \
   inclusive.\",\"schema\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}}],\"responses\":{\"200\":{\"description\":\"The \
   events, possibly none, and the stream's last sequence \
   number.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ArchivistEventsResponse\"}}}},\"400\":{\"description\":\"No \
   resource, or `fromSequence` is not an integer of at least \
   1.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"description\":\"The \
   stream could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/resources\":{\"post\":{\"operationId\":\"storeResource\",\"summary\":\"Store \
   an upload and record the resource\",\"description\":\"The gateway's `POST \
   /resources`, forwarded untouched, with the principal the gateway verified. \
   The Archivist stores the bytes at `storageUri`, outside git, and records \
   the resource \226\128\148 as a clone of the token's source when the upload \
   carries `cloneToken` \226\128\148 attributed to `Xynolog-Principal`. It \
   answers once the resource is recorded. An upload whose `Idempotency-Key` \
   the Archivist holds for the same principal makes nothing new: with the same \
   fields and bytes it is answered with the resource that key made, and with \
   others it is refused 422. One that arrives while the first is still being \
   recorded waits for it. The Archivist holds a key as long as the resource it \
   made.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"Xynolog-Principal\",\"in\":\"header\",\"required\":true,\"description\":\"The \
   DID of the caller the gateway verified. The record attributes the resource \
   to it. Believed because only a service account can call this \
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
   not a ResourceUpload; the base media type is not supported; or \
   `entityTypes` or `generator` is not what it must be. The message names what \
   is \
   wrong.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"422\":{\"description\":\"The \
   `Idempotency-Key` names a resource its principal recorded from other fields \
   or other bytes. Nothing is stored or \
   recorded.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"description\":\"The \
   bytes could not be stored, or the record refused the resource; the message \
   says \
   why.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/resources/{id}/content\":{\"get\":{\"operationId\":\"getResourceContent\",\"summary\":\"A \
   resource's bytes\",\"description\":\"The bytes of the resource's \
   representation, streamed, with the media type the record \
   stores.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource, \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}}],\"responses\":{\"200\":{\"description\":\"The \
   bytes, verbatim. A read that fails after the first byte closes the \
   connection rather than end a truncated body as if it were \
   whole.\",\"headers\":{\"Content-Type\":{\"description\":\"The media type \
   the record \
   stores.\",\"schema\":{\"type\":\"string\"}}},\"content\":{\"*/*\":{\"schema\":{\"type\":\"string\",\"format\":\"binary\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"404\":{\"description\":\"The \
   record holds no such resource, or holds it but not its bytes; `code` says \
   which.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/RepresentationNotFound\"}}}},\"500\":{\"description\":\"The \
   bytes could not be \
   read.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}}}},\"/resources/{id}/jsonld\":{\"get\":{\"operationId\":\"getResourceJsonLd\",\"summary\":\"A \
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
   resource.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/resources/{id}/anchored-text\":{\"get\":{\"operationId\":\"getResourceAnchoredText\",\"summary\":\"A \
   resource's anchored text\",\"description\":\"The text extracted from the \
   resource's content with where each run of it is on a page, as the Smelter \
   stored it under the content's checksum: what the gateway serves at its own \
   `GET /resources/{id}/anchored-text`. The answer is always one of the \
   members of `AnchoredTextAnswer`, and `kind` says which: the text, a stored \
   decline, or why there is none. A resource whose media type has no derived \
   text is answered `no-map` at once, and the store is not read. With no entry \
   stored for one that has, the Archivist waits for the Smelter to say it has \
   settled that content (`smelt:settled`) before it answers, for at most \
   `x-xynolog-limits.settleWaitSeconds`, shorter than the `readSeconds` a \
   caller gives each part of an answer. A resource the record does not hold, \
   and one whose content has no checksum, is answered `unknown`. It never runs \
   an \
   extractor.\",\"security\":[{\"serviceAccount\":[]}],\"x-xynolog-limits\":{\"settleWaitSeconds\":15},\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource, \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}}],\"responses\":{\"200\":{\"description\":\"The \
   anchored text, a stored decline, or why there is \
   none.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/AnchoredTextAnswer\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}},\"put\":{\"operationId\":\"putResourceAnchoredText\",\"summary\":\"Store \
   a resource's anchored text\",\"description\":\"Store what the Smelter \
   derived from the bytes of this resource, under their checksum: every \
   resource whose bytes those are has it then. The entry is written whole, \
   beside its name and moved onto it, and replaces one stored under the same \
   checksum. The resource's first representation must have these bytes: \
   content that changed while it was read is derived again from what it is \
   now. Called by the Smelter only; no client writes anchored \
   text.\",\"security\":[{\"serviceAccount\":[]}],\"x-xynolog-limits\":{\"maxBodyBytes\":268435456},\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource, \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}}],\"requestBody\":{\"required\":true,\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/AnchoredTextWrite\"}}}},\"responses\":{\"204\":{\"description\":\"Stored.\"},\"400\":{\"description\":\"The \
   body is no \
   `AnchoredTextWrite`.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"404\":{\"description\":\"The \
   record holds no such \
   resource.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"409\":{\"description\":\"The \
   resource's first representation has other bytes than the checksum the write \
   states, or none; `error` names the checksum it \
   has.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"413\":{\"$ref\":\"#/components/responses/PayloadTooLarge\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/anchored-text/entries\":{\"get\":{\"operationId\":\"listAnchoredTextEntries\",\"summary\":\"The \
   anchored-text store's keys\",\"description\":\"The checksum of every set of \
   bytes whose anchored text the store holds under the stamp last stated. \
   Entries stored under another stamp are not listed. Read by the Smelter, to \
   plan what it derives when it \
   starts.\",\"security\":[{\"serviceAccount\":[]}],\"responses\":{\"200\":{\"description\":\"The \
   keys.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/AnchoredTextEntries\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/resources/{id}/anchored-text/stored\":{\"get\":{\"operationId\":\"getStoredResourceAnchoredText\",\"summary\":\"The \
   anchored-text entry stored for a resource's content\",\"description\":\"The \
   entry stored for the resource's content, as it is stored, when it is stored \
   under the stamp last stated. The query states the checksum of the content \
   the caller read; content that has changed since is a 409, never another \
   content's entry. Answered at once: unlike `GET \
   /resources/{id}/anchored-text`, it never waits for the Smelter. Read by the \
   Smelter, before it derives a text, to find whether it has \
   already.\",\"security\":[{\"serviceAccount\":[]}],\"parameters\":[{\"name\":\"id\",\"in\":\"path\",\"required\":true,\"description\":\"The \
   resource, \
   percent-encoded.\",\"schema\":{\"$ref\":\"#/components/schemas/ResourceId\"}},{\"name\":\"contentChecksum\",\"in\":\"query\",\"required\":true,\"description\":\"The \
   SHA-256 of the content the caller read, as 64 lower-case hexadecimal \
   digits.\",\"schema\":{\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}}],\"responses\":{\"200\":{\"description\":\"The \
   entry.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/AnchoredTextEntry\"}}}},\"400\":{\"description\":\"The \
   query states no checksum, or one that is not 64 lower-case hexadecimal \
   digits.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"404\":{\"description\":\"The \
   record holds no such resource, or no entry is stored for its content under \
   the stamp last stated; `error` says \
   which.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"409\":{\"description\":\"The \
   resource's first representation has other content than the checksum the \
   query states, or none; `error` names the checksum it \
   has.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}},\"/anchored-text/stamp\":{\"put\":{\"operationId\":\"putAnchoredTextStamp\",\"summary\":\"State \
   the anchored-text store's stamp\",\"description\":\"State the stamp the \
   store's entries are taken under: which PDF reader and which OCR engine \
   derive them. From then on an entry stored under another stamp is answered \
   to no reader and is not listed; nothing is deleted. The stamp is kept \
   across restarts. Stated by the Smelter when it starts, before it reads, \
   lists or writes an \
   entry.\",\"security\":[{\"serviceAccount\":[]}],\"x-xynolog-limits\":{\"maxBodyBytes\":4096},\"requestBody\":{\"required\":true,\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/AnchoredTextStamp\"}}}},\"responses\":{\"204\":{\"description\":\"Stated.\"},\"400\":{\"description\":\"The \
   body is no \
   `AnchoredTextStamp`.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"401\":{\"$ref\":\"#/components/responses/ArchivistUnauthorized\"},\"413\":{\"$ref\":\"#/components/responses/PayloadTooLarge\"},\"500\":{\"$ref\":\"#/components/responses/InternalError\"}}}}},\"components\":{\"responses\":{\"ArchivistUnauthorized\":{\"description\":\"No \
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
   error.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}},\"PayloadTooLarge\":{\"description\":\"The \
   body is larger than the operation's `x-xynolog-limits.maxBodyBytes`. A body \
   whose Content-Length says so is refused before any of it is read; one sent \
   without a length is refused once more than that has \
   arrived.\",\"content\":{\"application/json\":{\"schema\":{\"$ref\":\"#/components/schemas/ErrorResponse\"}}}}},\"schemas\":{\"Agent\":{\"description\":\"Web \
   Annotation / W3C PROV Agent. Discriminated by @type \226\128\148 Person, \
   Organization, or Software (named member schemas: AgentPerson, \
   AgentOrganization, AgentSoftware). Software peers are first-class \
   participants, not a sub-class of \
   Person.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/AgentPerson\"},{\"$ref\":\"#/components/schemas/AgentOrganization\"},{\"$ref\":\"#/components/schemas/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/components/schemas/AgentPerson\",\"Organization\":\"#/components/schemas/AgentOrganization\",\"Software\":\"#/components/schemas/AgentSoftware\"}}},\"AgentOrganization\":{\"description\":\"An \
   organization \226\128\148 the Organization branch of \
   Agent.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Organization\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"type\":\"string\"},\"homepage\":{\"type\":\"string\"}},\"required\":[\"@type\",\"name\"]},\"AgentPerson\":{\"description\":\"A \
   human participant \226\128\148 the Person branch of \
   Agent.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"DID-shaped \
   identifier (e.g. \
   did:web:host:users:email%40host)\"},\"name\":{\"type\":\"string\",\"description\":\"Display \
   name. ABSENT until resolved: a Person is identified by `@id` and nothing \
   else, and what they are called is recorded once per change on the knowledge \
   base's own log and filled in when a record is read. An artifact therefore \
   never freezes a name, which is what lets a correction reach every artifact \
   its subject ever wrote. Absent also means genuinely unknown \226\128\148 a \
   DID this knowledge base has no profile \
   for.\"},\"nickname\":{\"type\":\"string\"},\"email\":{\"type\":\"string\"},\"email_sha1\":{\"type\":\"string\"},\"homepage\":{\"type\":\"string\"}},\"required\":[\"@type\"]},\"AgentSoftware\":{\"description\":\"A \
   software peer, the Software branch of Agent: an agent, which is an account \
   as a person is. Its `provider` and `model` are what it says of itself, \
   attributed to it and not checked; the knowledge base reads neither from its \
   DID. Its `name` is no part of what it writes: what it last said it is \
   called is its profile, and readers fill it in, as they do a person's. A \
   generator the knowledge base supplies, for an agent that supplied none, \
   carries `@type` and `@id` \
   alone.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"The \
   agent's DID: did:web:<domain>:agents:<subject>, its account at the \
   knowledge base's \
   issuer\"},\"name\":{\"type\":\"string\",\"description\":\"What the agent \
   last said it is called. ABSENT until resolved: filled in from its profile \
   when a record is read, as a Person's name is. Absent also where it has said \
   nothing. Not \
   parsed.\"},\"provider\":{\"type\":\"string\",\"description\":\"Inference \
   provider (e.g. ollama, \
   anthropic)\"},\"model\":{\"type\":\"string\",\"description\":\"Model \
   identifier (e.g. gemma2:27b, \
   claude-3-5-sonnet)\"},\"parameters\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"Inference \
   parameters (temperature, maxTokens, systemPrompt, etc.). Runtime metadata, \
   not part of \
   identity.\"}},\"required\":[\"@type\"]},\"AnchoredText\":{\"type\":\"object\",\"description\":\"Text \
   paired with the geometry that indexes it \226\128\148 the minimum needed to \
   turn a range of the text, two offsets counted in Unicode code points, into \
   a selection, or a rectangle into a quote. Whole-resource: a producer \
   iterates page by page, but every consumer wants one \
   map.\",\"properties\":{\"text\":{\"type\":\"string\",\"description\":\"Reading-order \
   text of the whole \
   resource.\"},\"items\":{\"type\":\"array\",\"description\":\"Positioned \
   runs indexing `text`, roughly one per \
   word.\",\"items\":{\"$ref\":\"#/components/schemas/PdfTextItem\"}}},\"required\":[\"text\",\"items\"]},\"AnchoredTextAbsent\":{\"type\":\"object\",\"description\":\"There \
   is no coordinate map to serve, and WHY \226\128\148 the distinction a bare \
   null could not carry.\\n\\nOne member covers all three absences because \
   none carries a payload; `kind` alone is the fact. Retryability is legible \
   from the name, deliberately: a caller must not need a lookup table to \
   decide whether to come \
   back.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"not-yet\",\"no-map\",\"unknown\"],\"description\":\"Discriminant, \
   sharing the `kind` field with the ExtractedText/ExtractionDeclined members \
   so the whole answer is one flat union.\\n\\n`not-yet` \226\128\148 the \
   resource's media type has text that is derived by reading its content, and \
   the store holds no entry for this content: the Smelter has not read it yet, \
   or the entry was lost (a loss the Smelter's reconcile pass re-derives). \
   RETRY.\\n\\n`no-map` \226\128\148 the resource's media type has no derived \
   text, so no entry exists and none will until the type is given a reader. \
   Decided by the media type alone, and answered at once. \
   TERMINAL.\\n\\n`unknown` \226\128\148 no content identity to look up: the \
   resource is not in the view store, or its primary representation carries no \
   checksum. \
   TERMINAL.\"}},\"required\":[\"kind\"]},\"AnchoredTextAnswer\":{\"description\":\"What \
   a reader gets when it asks for a resource's coordinate map: the map, a \
   stored decline, or a named absence.\\n\\nDistinct from `ExtractionOutcome` \
   on purpose. That type is what the STORE holds and what an extractor RETURNS \
   \226\128\148 neither of which can ever be 'not yet'. This is the read \
   answer, which can, so widening ExtractionOutcome itself would have put an \
   impossible state into the store's own type.\\n\\nFlat, one discriminant: \
   every member carries `kind`, rather than nesting an outcome inside a status \
   envelope and giving the wire two `kind` fields at different \
   depths.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/ExtractedText\"},{\"$ref\":\"#/components/schemas/ExtractionDeclined\"},{\"$ref\":\"#/components/schemas/AnchoredTextAbsent\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/components/schemas/ExtractedText\",\"declined\":\"#/components/schemas/ExtractionDeclined\",\"not-yet\":\"#/components/schemas/AnchoredTextAbsent\",\"no-map\":\"#/components/schemas/AnchoredTextAbsent\",\"unknown\":\"#/components/schemas/AnchoredTextAbsent\"}}},\"AnchoredTextDeclinedEntry\":{\"type\":\"object\",\"description\":\"The \
   bytes were declined: no text is extracted from \
   them.\",\"properties\":{\"v\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"enum\":[3],\"description\":\"The \
   entry \
   format.\"},\"stamp\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   stamp the entry was derived under: the PDF reader's and the OCR engine's. A \
   reader takes the entry only when it equals the stamp the Smelter last \
   stated.\"},\"declined\":{\"$ref\":\"#/components/schemas/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"v\",\"stamp\",\"declined\"],\"additionalProperties\":false},\"AnchoredTextEntries\":{\"type\":\"object\",\"description\":\"The \
   keys of the entries the anchored-text store holds under the stamp last \
   stated: one checksum for each set of bytes whose text is stored, in no \
   order.\",\"properties\":{\"checksums\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\",\"description\":\"The \
   SHA-256 of the bytes the text was derived from, as 64 lower-case \
   hexadecimal digits: the key the entry is filed \
   under.\"}}},\"required\":[\"checksums\"],\"additionalProperties\":false},\"AnchoredTextEntry\":{\"description\":\"One \
   entry of the anchored-text store: the file `<ab>/<cd>/<key>.json` under the \
   store's directory, where the key is the SHA-256 of the bytes the text was \
   extracted from, in hex. The Smelter derives it and stores it over the \
   Archivist's HTTP surface (`AnchoredTextWrite`); the Archivist writes it, as \
   compact JSON with `v` and `stamp` first, to a sibling temporary file \
   renamed onto the path. The stamp the Smelter states (`AnchoredTextStamp`) \
   is kept, followed by a newline, in the file `STAMP` at the store's \
   root.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/AnchoredTextExtractedEntry\"},{\"$ref\":\"#/components/schemas/AnchoredTextDeclinedEntry\"}]},\"AnchoredTextExtractedEntry\":{\"type\":\"object\",\"description\":\"The \
   text extracted from the bytes, where each word is on the page, and how it \
   was \
   extracted.\",\"properties\":{\"v\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"enum\":[3],\"description\":\"The \
   entry \
   format.\"},\"stamp\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   stamp the entry was derived under: the PDF reader's and the OCR engine's. A \
   reader takes the entry only when it equals the stamp the Smelter last \
   stated.\"},\"text\":{\"type\":\"string\",\"description\":\"The extracted \
   text.\"},\"lines\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"description\":\"One \
   line of text: the words that share a page, a baseline and a \
   height.\",\"properties\":{\"p\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   page, counted from 1.\"},\"y\":{\"type\":\"number\",\"description\":\"The \
   line's vertical position in PDF points, from the bottom of the \
   page.\"},\"h\":{\"type\":\"number\",\"description\":\"The line's height in \
   PDF points.\"},\"words\":{\"type\":\"array\",\"description\":\"Each word as \
   `[x, width, start, end]`: its horizontal position and width in PDF points, \
   and the offsets of its text in `text`, which are whole numbers of Unicode \
   code points from the start of \
   `text`.\",\"items\":{\"type\":\"array\",\"items\":{\"type\":\"number\"},\"minItems\":4,\"maxItems\":4}}},\"required\":[\"p\",\"y\",\"h\",\"words\"],\"additionalProperties\":false},\"description\":\"Where \
   each word of `text` is, line by line, in reading \
   order.\"},\"method\":{\"$ref\":\"#/components/schemas/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/components/schemas/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/components/schemas/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"description\":\"1-indexed \
   pages this extraction could not read \226\128\148 present only for \
   partially covered documents (class \
   C).\"}},\"required\":[\"v\",\"stamp\",\"text\",\"lines\",\"method\"],\"additionalProperties\":false},\"AnchoredTextStamp\":{\"type\":\"object\",\"description\":\"The \
   stamp an anchored-text store's entries are taken under: which PDF reader \
   and which OCR engine derived them. Its writer states it before it writes or \
   lists an entry; an entry stored under another stamp is answered to no \
   reader.\",\"properties\":{\"stamp\":{\"type\":\"string\",\"minLength\":1,\"pattern\":\"^\\\\S+$\",\"description\":\"The \
   stamp: no white space, since it is held in a file of one \
   line.\"}},\"required\":[\"stamp\"],\"additionalProperties\":false},\"AnchoredTextWrite\":{\"type\":\"object\",\"description\":\"A \
   write of an anchored-text entry for the bytes of one resource: what the \
   Smelter derived from them, and their checksum. The Archivist files the \
   entry under the checksum, so every resource whose bytes those are has it, \
   and refuses the write when the resource's first representation has other \
   bytes.\",\"properties\":{\"contentChecksum\":{\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\",\"description\":\"The \
   SHA-256 of the bytes the text was derived from, as 64 lower-case \
   hexadecimal digits: the key the entry is filed \
   under.\"},\"entry\":{\"$ref\":\"#/components/schemas/AnchoredTextEntry\"}},\"required\":[\"contentChecksum\",\"entry\"],\"additionalProperties\":false},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\",\"description\":\"W3C \
   Web Annotation JSON-LD \
   context\"},\"type\":{\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\",\"description\":\"W3C \
   Annotation \
   type\"},\"id\":{\"$ref\":\"#/components/schemas/AnnotationId\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\"},\"target\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/ResourceId\"},{\"$ref\":\"#/components/schemas/AnnotationTarget\"}],\"description\":\"W3C \
   Web Annotation target: the id of the resource annotated, when the whole of \
   it is, or an object with source and optional selector \
   (fragment)\"},\"body\":{\"$ref\":\"#/components/schemas/AnnotationBodies\",\"description\":\"W3C \
   Web Annotation body. Optional per the W3C spec \226\128\148 annotations \
   whose motivation alone is meaningful (highlighting) legitimately omit it. \
   Present values are either a single body or a non-empty array of bodies; \
   there is no empty \
   array.\"},\"creator\":{\"$ref\":\"#/components/schemas/Agent\",\"description\":\"Web \
   Annotation creator \226\128\148 who requested the annotation. DERIVED by \
   the knowledge base at write time, never accepted from an emitter (a payload \
   carrying it is refused): the verified emitter of the write, or, when the \
   write cites a job, the verified emitter of the job:create that produced it. \
   A Person for human-requested work; a Software peer for autonomous-agent \
   work.\"},\"created\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   the annotation was MADE \226\128\148 the authoring moment, carried from the \
   event that created it. Not when a projection happened to write it: a store \
   that rebuilds from the log must preserve this value, never restamp \
   it.\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"Web \
   Annotation generator \226\128\148 the Software peer that produced the \
   annotation, when software did. Absent for a person's own annotation. An \
   emitter may supply it to carry the model's parameters, but its identity \
   must be the emitter's own: the knowledge base refuses a generator naming \
   anyone else, and supplies it from the verified emitter when omitted. One \
   producer per write \226\128\148 a write carrying the array form is \
   refused.\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo \226\128\148 every party responsible for this annotation, \
   DERIVED by the knowledge base from `creator` and the verified executor of \
   the write: `[creator, generator]` when one agent requested the work and \
   software produced it; collapsed to the one agent when requester and \
   producer are the same. Never accepted from an \
   emitter.\"}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationBodies\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/AnnotationBody\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/AnnotationBody\"},\"minItems\":1,\"description\":\"Non-empty \
   array of mixed TextualBody (tagging) and SpecificResource (linking) \
   bodies\"}],\"description\":\"What an annotation's `body` holds: one body, \
   or a non-empty list of them. There is no empty list: an annotation with \
   nothing to say has no \
   `body`.\"},\"AnnotationBody\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/TextualBody\"},{\"$ref\":\"#/components/schemas/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/components/schemas/TextualBody\",\"SpecificResource\":\"#/components/schemas/SpecificResource\"}},\"description\":\"An \
   annotation's body: a TextualBody carries text the annotation states (entity \
   tags, descriptions, comments), a SpecificResource points at what it links \
   to. Tell them apart by `type`, which is required on both and single-valued \
   \226\128\148 a consumer never has to probe for which fields happen to be \
   present.\"},\"AnnotationId\":{\"type\":\"string\",\"description\":\"An \
   annotation's id: a name, never the annotation's URI. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationSelector\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/Selector\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Selector\"},\"description\":\"Several \
   selectors of the same segment, each a different way of finding \
   it\"}],\"description\":\"What a target's `selector` holds: one W3C \
   selector, or several of the same \
   segment.\"},\"AnnotationTarget\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"],\"description\":\"Stated \
   by the annotation of a span: the target is a part of its source, which the \
   selector picks out. An annotation of a resource as a whole states \
   none.\"},\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource being \
   annotated\"},\"selector\":{\"$ref\":\"#/components/schemas/AnnotationSelector\",\"description\":\"Optional \
   selector to identify a specific segment of the source \
   resource\"}},\"required\":[\"source\"],\"description\":\"W3C Web Annotation \
   target object - source is required, selector is \
   optional\"},\"ArchivistEventsResponse\":{\"type\":\"object\",\"description\":\"A \
   page of one stream's events from one sequence number, inclusive, in log \
   order, and the sequence number of the stream's last event: the Archivist's \
   answer to `GET \
   /events/{resourceId}`.\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/StoredEventResponse\"}},\"lastSequence\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"The \
   sequence number of the stream's last event when it was read: 0 for a stream \
   with none. More events follow the page while its last event's number is \
   below \
   it.\"}},\"required\":[\"events\",\"lastSequence\"]},\"ArchivistHealth\":{\"type\":\"object\",\"description\":\"The \
   Archivist's liveness answer: it serves, and the actors it \
   hosts.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"actors\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"stower\",\"browser\",\"cloneTokenManager\"]},\"minItems\":3,\"maxItems\":3,\"uniqueItems\":true,\"description\":\"The \
   record actors this process hosts: each of the enum's, once, in the order \
   the enum lists \
   them.\"}},\"required\":[\"status\",\"actors\"]},\"ArchivistStream\":{\"type\":\"object\",\"description\":\"One \
   stream of the event log, and where it stands: the resource it is of, or \
   `__system__` for the knowledge base's own, and the sequence number of its \
   last \
   event.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\"},\"lastSequence\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"The \
   sequence number of the stream's last event when it was read: 0 for a stream \
   with \
   none.\"}},\"required\":[\"resourceId\",\"lastSequence\"],\"additionalProperties\":false},\"ArchivistStreamsResponse\":{\"type\":\"object\",\"description\":\"Every \
   stream of the event log, `__system__` among them, each with the sequence \
   number of its last event, in no order: the Archivist's answer to `GET \
   /events`.\",\"properties\":{\"streams\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ArchivistStream\"}}},\"required\":[\"streams\"],\"additionalProperties\":false},\"Binary\":{\"type\":\"string\",\"format\":\"binary\",\"description\":\"Bytes \
   held whole: all of them at once, read as often as wanted. In JSON, the \
   standard base64 of the bytes, padded (RFC 4648 section 4), as \
   json/binary-cases.json states \
   it.\"},\"BodyPurpose\":{\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"],\"description\":\"W3C \
   Web Annotation body purpose vocabulary - \
   https://www.w3.org/TR/annotation-vocab/#motivation\"},\"CreateResourceResponse\":{\"type\":\"object\",\"description\":\"The \
   id of the resource an upload created. The Archivist answers it (200) once \
   it has stored the bytes and recorded the resource, and the gateway forwards \
   it (202), so the id is the one the record minted and its creation event is \
   persisted. What remains asynchronous is downstream projection: graph, views \
   and vectors settle \
   afterwards.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the newly created resource, as the record minted \
   it.\"}},\"required\":[\"resourceId\"]},\"ErrorResponse\":{\"type\":\"object\",\"description\":\"The \
   body of every error the gateway answers, whatever the status and whatever \
   the route \226\128\148 including a path it does not \
   serve.\",\"properties\":{\"error\":{\"type\":\"string\",\"description\":\"What \
   went wrong, in a \
   sentence.\"},\"code\":{\"type\":\"string\",\"description\":\"A \
   machine-readable class, when the route defines \
   one.\"},\"hint\":{\"type\":\"string\",\"description\":\"What the caller can \
   do about it, when there is something to \
   say.\"},\"details\":{}},\"required\":[\"error\"]},\"EventMetadata\":{\"type\":\"object\",\"description\":\"Metadata \
   added at persistence time. Part of every StoredEvent. Integrity is provided \
   by git at the commit level (when gitSync is enabled), not by in-event \
   metadata \
   fields.\",\"properties\":{\"sequenceNumber\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Monotonic \
   position in the event log (ordering \
   authority)\"}},\"required\":[\"sequenceNumber\"]},\"ExtractedText\":{\"description\":\"A \
   successful extraction: the anchored text plus its provenance. The \
   'extracted' member of ExtractionOutcome, the record the anchored-text store \
   holds.\",\"allOf\":[{\"$ref\":\"#/components/schemas/AnchoredText\"},{\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"extracted\"],\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `method`.\"},\"method\":{\"$ref\":\"#/components/schemas/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/components/schemas/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/components/schemas/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"description\":\"1-indexed \
   pages this extraction could not read \226\128\148 present only for \
   partially covered documents (class \
   C).\"}},\"required\":[\"kind\",\"method\"]}]},\"ExtractionDeclined\":{\"type\":\"object\",\"description\":\"A \
   named decline: extraction ran and yielded nothing, by class. A first-class, \
   cacheable outcome \226\128\148 'we ran and there was nothing' costs a full \
   recognition pass to \
   discover.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"declined\"],\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `declined`.\"},\"declined\":{\"$ref\":\"#/components/schemas/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"kind\",\"declined\"]},\"ExtractionDeclinedReason\":{\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"],\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"},\"ExtractionMethod\":{\"type\":\"string\",\"enum\":[\"text-passthrough\",\"pdf-text-layer\",\"table\",\"form\",\"ocr\"],\"description\":\"How \
   a text was extracted: a plain text taken as it is, a PDF's text layer read, \
   a grid written as rows, a filled form's values read, or pixels read by \
   OCR.\"},\"FragmentSelector\":{\"type\":\"object\",\"description\":\"W3C Web \
   Annotation FragmentSelector for media fragment identifiers (RFC 3778 for \
   PDFs)\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"type\":\"string\",\"description\":\"Media \
   fragment identifier (e.g., 'page=1&viewrect=100,200,50,30' for \
   PDF)\",\"examples\":[\"page=1&viewrect=100,200,50,30\"]},\"conformsTo\":{\"type\":\"string\",\"description\":\"URI \
   identifying the fragment syntax \
   specification\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\"]}},\"required\":[\"type\",\"value\"]},\"GetAnnotationsResponse\":{\"type\":\"object\",\"properties\":{\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Total \
   number of \
   annotations\"},\"motivation\":{\"$ref\":\"#/components/schemas/Motivation\",\"description\":\"Motivation \
   filter applied (if \
   any)\"}},\"required\":[\"annotations\",\"total\"]},\"GetResourceResponse\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/components/schemas/ResourceDescriptor\"},\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Annotation\"},\"description\":\"All \
   annotations for the resource (highlights, references, assessments, \
   etc.)\"}},\"required\":[\"resource\",\"annotations\"]},\"JobId\":{\"type\":\"string\",\"description\":\"A \
   job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
   `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a URL and \
   one name in a file system, and it is held to that wherever it enters: a \
   gateway refuses a payload that carries anything else. How one is made is no \
   part of the \
   rule.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Motivation\":{\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"],\"description\":\"Xynolog-supported \
   W3C Web Annotation motivations - \
   https://www.w3.org/TR/annotation-vocab/#motivation\"},\"OcrConfidence\":{\"type\":\"object\",\"description\":\"How \
   well an OCR engine read the \
   pixels.\",\"properties\":{\"mean\":{\"type\":\"number\",\"description\":\"Mean \
   per-word confidence, \
   0-100.\"},\"lowConfidenceWords\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Words \
   the engine was unsure \
   of.\"},\"totalWords\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"mean\",\"lowConfidenceWords\",\"totalWords\"]},\"OneOrMoreAgents\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Agent\"},\"minItems\":1}],\"description\":\"One \
   Agent, or a non-empty list of them: the parties PROV-O and the Web \
   Annotation model let a resource or an annotation name in one place, as one \
   agent or \
   several.\"},\"OneOrMoreStrings\":{\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}],\"description\":\"One \
   string, or a non-empty list of them: a JSON-LD term that may take one value \
   or \
   several.\"},\"OneOrMoreUris\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}],\"description\":\"One \
   URI, or a non-empty list of them: a JSON-LD term that may name one resource \
   or \
   several.\"},\"PdfClass\":{\"type\":\"string\",\"enum\":[\"A\",\"B\",\"C\",\"D\",\"E\",\"F\",\"G\"],\"description\":\"The \
   class a PDF is sorted into, which decides how its text is read. \
   smelter/extraction-cases.json states what each class \
   is.\"},\"PdfTextItem\":{\"type\":\"object\",\"description\":\"One \
   positioned text run. Coordinates are PDF points with the origin at the \
   bottom-left of the page, Y increasing upward; the flip to canvas pixels \
   happens in the \
   browser.\",\"properties\":{\"start\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   inclusive.\"},\"end\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   exclusive.\"},\"page\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"1-indexed \
   page \
   number.\"},\"x\":{\"type\":\"number\"},\"y\":{\"type\":\"number\"},\"width\":{\"type\":\"number\"},\"height\":{\"type\":\"number\"}},\"required\":[\"start\",\"end\",\"page\",\"x\",\"y\",\"width\",\"height\"]},\"Representation\":{\"type\":\"object\",\"description\":\"A \
   specific, byte-addressable rendition of a resource \
   (file/asset/variant).\",\"required\":[\"mediaType\"],\"additionalProperties\":true,\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"Stable \
   ID for this \
   representation.\"},\"@type\":{\"$ref\":\"#/components/schemas/OneOrMoreStrings\",\"description\":\"Type(s), \
   e.g., \
   schema:MediaObject.\"},\"mediaType\":{\"type\":\"string\",\"description\":\"MIME/media \
   type (e.g., text/markdown, \
   image/png).\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Working-tree \
   URI identifying where this rendition's bytes live. Only file:// is \
   supported (e.g. file://docs/overview.md). The single home of the storage \
   location: maintained across moves (yield:moved relocates it), absent when \
   the resource has no stored \
   bytes.\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
   of the payload in \
   bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
   SHA-256 of the bytes, as 64 lower-case hexadecimal digits with nothing \
   before them. Whatever compares the checksums of two representations \
   compares this \
   text.\",\"type\":\"string\"},\"encoding\":{\"type\":\"string\",\"description\":\"Compression/transfer \
   encoding if \
   applicable.\"},\"language\":{\"type\":\"string\",\"description\":\"IETF BCP \
   47 language tag (e.g., en, \
   es-ES).\"},\"width\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Pixels \
   (images/video).\"},\"height\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Pixels \
   (images/video).\"},\"duration\":{\"type\":\"number\",\"minimum\":0,\"description\":\"Seconds \
   (audio/video).\"},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/components/schemas/OneOrMoreUris\",\"description\":\"Profile/shape \
   the bytes conform to (e.g., a JSON profile or SVG \
   profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"Semantics \
   of this rendition relative to the resource (e.g., original, thumbnail, \
   preview, \
   derived).\",\"type\":\"string\",\"enum\":[\"original\",\"thumbnail\",\"preview\",\"optimized\",\"derived\",\"other\"]}}},\"RepresentationNotFound\":{\"description\":\"The \
   Archivist's 404 for a resource's bytes: an ErrorResponse whose `code` says \
   which half of the lookup failed \226\128\148 `resource` when the record \
   holds no such resource, `representation` when it holds the resource but not \
   its bytes. Each reader answers the two \
   differently.\",\"allOf\":[{\"$ref\":\"#/components/schemas/ErrorResponse\"},{\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"resource\",\"representation\"]}},\"required\":[\"code\"]}]},\"ResourceDescriptor\":{\"type\":\"object\",\"description\":\"Metadata \
   about a resource (1:1 with its URI). JSON-LD subject is @id. Link to \
   concrete bytes via \
   representations.\",\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true,\"properties\":{\"@context\":{\"description\":\"JSON-LD \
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
   references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/ResourceId\"}}],\"description\":\"W3C \
   PROV: the resource, or resources, this one was derived from, each by its \
   id\"},\"wasAttributedTo\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"W3C \
   PROV \226\128\148 every party responsible for this resource, derived by the \
   knowledge base at creation from verified identities: `[requester, \
   generator]` for a resource a job produced, collapsed to the one agent when \
   the requester produced it. Never accepted from an \
   emitter.\"},\"generator\":{\"$ref\":\"#/components/schemas/OneOrMoreAgents\",\"description\":\"Software \
   peer that produced this resource (W3C Web Annotation model). Its identity \
   is the verified emitter of the create; the parameters are the producer's to \
   state.\"},\"conformsTo\":{\"$ref\":\"#/components/schemas/OneOrMoreUris\",\"description\":\"Profile/shape \
   URI this resource description conforms \
   to.\"},\"availableFormats\":{\"description\":\"Convenience set summarizing \
   media types across \
   representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
   or referenced byte-level renditions of this \
   resource.\",\"oneOf\":[{\"$ref\":\"#/components/schemas/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/components/schemas/Representation\"}}]},\"archived\":{\"type\":\"boolean\",\"description\":\"Application-specific: \
   Whether this resource is \
   archived\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Application-specific: \
   Entity types for this \
   resource\"},\"isDraft\":{\"type\":\"boolean\",\"description\":\"Application-specific: \
   Whether this resource is a \
   draft\"},\"sourceAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"Application-specific: \
   ID of annotation that triggered \
   generation\"},\"sourceResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Application-specific: \
   ID of source resource for \
   clones/derivatives\"},\"originatedFrom\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"Original \
   URI from a source knowledge base when this resource was \
   imported\"}}},\"ResourceId\":{\"type\":\"string\",\"description\":\"A \
   resource's id: a name, never the resource's URI or a path. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the rule. `__system__` is the one that \
   names no resource: the scope events about the knowledge base itself are \
   logged \
   under.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceUpload\":{\"type\":\"object\",\"description\":\"The \
   multipart upload that creates a resource. A client sends it to the \
   gateway's `POST /resources`; the gateway forwards it untouched to the \
   Archivist's `POST /resources`, which stores the bytes and records the \
   resource. One body, two \
   hops.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"Human-readable \
   resource \
   name\"},\"file\":{\"$ref\":\"#/components/schemas/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"},\"format\":{\"type\":\"string\",\"description\":\"Media type of \
   the content (e.g. text/plain, text/markdown, \
   image/png)\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Where \
   the content lives (file://... for local). Required \226\128\148 the client \
   names the location; the server does not derive \
   one.\"},\"language\":{\"type\":\"string\",\"description\":\"ISO 639-1 \
   language \
   code\"},\"entityTypes\":{\"type\":\"string\",\"description\":\"JSON-stringified \
   array of entity type \
   names\"},\"sourceAnnotationId\":{\"$ref\":\"#/components/schemas/AnnotationId\",\"description\":\"For \
   AI-generated resources: the annotation that triggered generation. Nested \
   into generatedFrom.annotationId on the persisted \
   event.\"},\"sourceResourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"For \
   AI-generated resources: the source resource the generating annotation lives \
   on. Nested into generatedFrom.resourceId on the persisted \
   event.\"},\"generationPrompt\":{\"type\":\"string\",\"description\":\"For \
   AI-generated resources: the prompt that drove \
   generation\"},\"generator\":{\"type\":\"string\",\"description\":\"For \
   AI-generated resources: JSON-stringified Agent naming the model/worker that \
   produced the content. Its identity must be the uploading agent's own \
   \226\128\148 the knowledge base refuses a generator naming anyone else. \
   `creator` and `wasAttributedTo` are never sent; the knowledge base derives \
   them from the cited \
   job.\"},\"jobId\":{\"$ref\":\"#/components/schemas/JobId\",\"description\":\"The \
   job this resource fulfils, when a worker is creating it. Forwarded onto \
   yield:create; the knowledge base derives who requested the resource from \
   the cited job's own events, and refuses a worker-role create that cites \
   none. Absent for a person's own \
   upload.\"},\"isDraft\":{\"type\":\"string\",\"description\":\"'true' or \
   'false' \226\128\148 whether the resource is a \
   draft\"},\"cloneToken\":{\"type\":\"string\",\"description\":\"A clone \
   token from `yield:clone-token-requested`. With it, the resource is created \
   as a clone of the token's source, inheriting its entity types; `language`, \
   `entityTypes` and the generation fields are then not \
   read.\"},\"archiveOriginal\":{\"type\":\"string\",\"description\":\"With \
   `cloneToken`: 'true' archives the source once the clone \
   exists.\"}},\"required\":[\"name\",\"file\",\"format\",\"storageUri\"]},\"Selector\":{\"oneOf\":[{\"$ref\":\"#/components/schemas/TextPositionSelector\"},{\"$ref\":\"#/components/schemas/TextQuoteSelector\"},{\"$ref\":\"#/components/schemas/SvgSelector\"},{\"$ref\":\"#/components/schemas/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/components/schemas/TextPositionSelector\",\"TextQuoteSelector\":\"#/components/schemas/TextQuoteSelector\",\"SvgSelector\":\"#/components/schemas/SvgSelector\",\"FragmentSelector\":\"#/components/schemas/FragmentSelector\"}},\"description\":\"One \
   W3C selector: a way of finding a segment of a resource. Tell them apart by \
   `type`, which is required on each and \
   single-valued.\"},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"The \
   id of the resource this body leads \
   to\"},\"purpose\":{\"$ref\":\"#/components/schemas/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"}},\"required\":[\"type\",\"source\"]},\"StoredEventResponse\":{\"type\":\"object\",\"description\":\"A \
   persisted domain event with metadata. Flat shape \226\128\148 event fields \
   and metadata are \
   peers.\",\"properties\":{\"id\":{\"type\":\"string\",\"description\":\"Unique \
   event ID (UUID)\"},\"type\":{\"type\":\"string\",\"description\":\"Event \
   type (flow verb name, e.g. \
   mark:added)\"},\"timestamp\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   the event \
   occurred\"},\"userId\":{\"$ref\":\"#/components/schemas/UserId\",\"description\":\"DID \
   of the user who triggered the \
   event\"},\"resourceId\":{\"$ref\":\"#/components/schemas/ResourceId\",\"description\":\"Resource \
   this event affects (absent for system \
   events)\"},\"version\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Event \
   schema \
   version\"},\"payload\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"Event-type-specific \
   payload\"},\"metadata\":{\"$ref\":\"#/components/schemas/EventMetadata\"}},\"required\":[\"id\",\"type\",\"timestamp\",\"userId\",\"version\",\"payload\",\"metadata\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"type\":\"string\",\"description\":\"SVG \
   markup defining the region (must include xmlns \
   attribute)\"}},\"required\":[\"type\",\"value\"]},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: where the selected text \
   starts.\"},\"end\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: just past where the selected text \
   ends.\"}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"type\":\"string\",\"description\":\"The \
   text content (e.g., entity type \
   name)\"},\"purpose\":{\"$ref\":\"#/components/schemas/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"},\"format\":{\"type\":\"string\",\"description\":\"MIME type \
   (defaults to \
   text/plain)\"},\"language\":{\"type\":\"string\",\"description\":\"BCP 47 \
   language \
   tag\"}},\"required\":[\"type\",\"value\"]},\"UserId\":{\"type\":\"string\",\"description\":\"The \
   identity of whoever did something, a person or a software agent alike: a \
   DID (`did:web:<domain>:users:<subject>`, \
   `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a \
   name, an address, or a row in a table. What follows `did:` is not \
   constrained further: a subject is the issuer's, percent-encoded, and that \
   encoding leaves some punctuation as it \
   is.\",\"pattern\":\"^did:\\\\S+$\"}},\"securitySchemes\":{\"serviceAccount\":{\"type\":\"http\",\"scheme\":\"bearer\",\"bearerFormat\":\"JWT\",\"description\":\"`Authorization: \
   Bearer <JWT>` from the knowledge base's trusted issuer \226\128\148 the \
   issuer and audience the `bearerAuth` scheme of the gateway's API names \
   \226\128\148 carrying `xynolog-service` in its flat `roles` claim: a \
   service account of this knowledge base. People never call the Archivist; \
   the gateway does, as itself, and so do the stack's own services: the \
   Smelter keeps the anchored-text store here.\"}}}}"
[@@ocaml.doc "The Archivist's OpenAPI document, bundled whole."]

let service_schemas =
  "{\"$schema\":\"http://json-schema.org/draft-07/schema#\",\"definitions\":{\"Agent\":{\"description\":\"Web \
   Annotation / W3C PROV Agent. Discriminated by @type \226\128\148 Person, \
   Organization, or Software (named member schemas: AgentPerson, \
   AgentOrganization, AgentSoftware). Software peers are first-class \
   participants, not a sub-class of \
   Person.\",\"oneOf\":[{\"$ref\":\"#/definitions/AgentPerson\"},{\"$ref\":\"#/definitions/AgentOrganization\"},{\"$ref\":\"#/definitions/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/definitions/AgentPerson\",\"Organization\":\"#/definitions/AgentOrganization\",\"Software\":\"#/definitions/AgentSoftware\"}}},\"AgentOrganization\":{\"description\":\"An \
   organization \226\128\148 the Organization branch of \
   Agent.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Organization\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"type\":\"string\"},\"homepage\":{\"type\":\"string\"}},\"required\":[\"@type\",\"name\"]},\"AgentPerson\":{\"description\":\"A \
   human participant \226\128\148 the Person branch of \
   Agent.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"DID-shaped \
   identifier (e.g. \
   did:web:host:users:email%40host)\"},\"name\":{\"type\":\"string\",\"description\":\"Display \
   name. ABSENT until resolved: a Person is identified by `@id` and nothing \
   else, and what they are called is recorded once per change on the knowledge \
   base's own log and filled in when a record is read. An artifact therefore \
   never freezes a name, which is what lets a correction reach every artifact \
   its subject ever wrote. Absent also means genuinely unknown \226\128\148 a \
   DID this knowledge base has no profile \
   for.\"},\"nickname\":{\"type\":\"string\"},\"email\":{\"type\":\"string\"},\"email_sha1\":{\"type\":\"string\"},\"homepage\":{\"type\":\"string\"}},\"required\":[\"@type\"]},\"AgentSoftware\":{\"description\":\"A \
   software peer, the Software branch of Agent: an agent, which is an account \
   as a person is. Its `provider` and `model` are what it says of itself, \
   attributed to it and not checked; the knowledge base reads neither from its \
   DID. Its `name` is no part of what it writes: what it last said it is \
   called is its profile, and readers fill it in, as they do a person's. A \
   generator the knowledge base supplies, for an agent that supplied none, \
   carries `@type` and `@id` \
   alone.\",\"type\":\"object\",\"additionalProperties\":true,\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"The \
   agent's DID: did:web:<domain>:agents:<subject>, its account at the \
   knowledge base's \
   issuer\"},\"name\":{\"type\":\"string\",\"description\":\"What the agent \
   last said it is called. ABSENT until resolved: filled in from its profile \
   when a record is read, as a Person's name is. Absent also where it has said \
   nothing. Not \
   parsed.\"},\"provider\":{\"type\":\"string\",\"description\":\"Inference \
   provider (e.g. ollama, \
   anthropic)\"},\"model\":{\"type\":\"string\",\"description\":\"Model \
   identifier (e.g. gemma2:27b, \
   claude-3-5-sonnet)\"},\"parameters\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"Inference \
   parameters (temperature, maxTokens, systemPrompt, etc.). Runtime metadata, \
   not part of \
   identity.\"}},\"required\":[\"@type\"]},\"AnchorRect\":{\"type\":\"object\",\"description\":\"Where \
   a clicked annotation's element is on the viewer's screen: its rectangle in \
   viewport pixels, as a DOM rectangle states it. A viewer's own geometry: it \
   rides a viewer's local frames, and a frame another participant's screen \
   receives carries \
   none.\",\"properties\":{\"x\":{\"type\":\"number\",\"description\":\"The \
   rectangle's horizontal \
   origin.\"},\"y\":{\"type\":\"number\",\"description\":\"The rectangle's \
   vertical origin.\"},\"width\":{\"type\":\"number\",\"description\":\"The \
   rectangle's width.\"},\"height\":{\"type\":\"number\",\"description\":\"The \
   rectangle's height.\"},\"top\":{\"type\":\"number\",\"description\":\"The \
   rectangle's top \
   edge.\"},\"right\":{\"type\":\"number\",\"description\":\"The rectangle's \
   right edge.\"},\"bottom\":{\"type\":\"number\",\"description\":\"The \
   rectangle's bottom \
   edge.\"},\"left\":{\"type\":\"number\",\"description\":\"The rectangle's \
   left \
   edge.\"}},\"required\":[\"x\",\"y\",\"width\",\"height\",\"top\",\"right\",\"bottom\",\"left\"]},\"AnchoredText\":{\"type\":\"object\",\"description\":\"Text \
   paired with the geometry that indexes it \226\128\148 the minimum needed to \
   turn a range of the text, two offsets counted in Unicode code points, into \
   a selection, or a rectangle into a quote. Whole-resource: a producer \
   iterates page by page, but every consumer wants one \
   map.\",\"properties\":{\"text\":{\"type\":\"string\",\"description\":\"Reading-order \
   text of the whole \
   resource.\"},\"items\":{\"type\":\"array\",\"description\":\"Positioned \
   runs indexing `text`, roughly one per \
   word.\",\"items\":{\"$ref\":\"#/definitions/PdfTextItem\"}}},\"required\":[\"text\",\"items\"]},\"AnchoredTextAbsent\":{\"type\":\"object\",\"description\":\"There \
   is no coordinate map to serve, and WHY \226\128\148 the distinction a bare \
   null could not carry.\\n\\nOne member covers all three absences because \
   none carries a payload; `kind` alone is the fact. Retryability is legible \
   from the name, deliberately: a caller must not need a lookup table to \
   decide whether to come \
   back.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"not-yet\",\"no-map\",\"unknown\"],\"description\":\"Discriminant, \
   sharing the `kind` field with the ExtractedText/ExtractionDeclined members \
   so the whole answer is one flat union.\\n\\n`not-yet` \226\128\148 the \
   resource's media type has text that is derived by reading its content, and \
   the store holds no entry for this content: the Smelter has not read it yet, \
   or the entry was lost (a loss the Smelter's reconcile pass re-derives). \
   RETRY.\\n\\n`no-map` \226\128\148 the resource's media type has no derived \
   text, so no entry exists and none will until the type is given a reader. \
   Decided by the media type alone, and answered at once. \
   TERMINAL.\\n\\n`unknown` \226\128\148 no content identity to look up: the \
   resource is not in the view store, or its primary representation carries no \
   checksum. \
   TERMINAL.\"}},\"required\":[\"kind\"]},\"AnchoredTextAnswer\":{\"description\":\"What \
   a reader gets when it asks for a resource's coordinate map: the map, a \
   stored decline, or a named absence.\\n\\nDistinct from `ExtractionOutcome` \
   on purpose. That type is what the STORE holds and what an extractor RETURNS \
   \226\128\148 neither of which can ever be 'not yet'. This is the read \
   answer, which can, so widening ExtractionOutcome itself would have put an \
   impossible state into the store's own type.\\n\\nFlat, one discriminant: \
   every member carries `kind`, rather than nesting an outcome inside a status \
   envelope and giving the wire two `kind` fields at different \
   depths.\",\"oneOf\":[{\"$ref\":\"#/definitions/ExtractedText\"},{\"$ref\":\"#/definitions/ExtractionDeclined\"},{\"$ref\":\"#/definitions/AnchoredTextAbsent\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/definitions/ExtractedText\",\"declined\":\"#/definitions/ExtractionDeclined\",\"not-yet\":\"#/definitions/AnchoredTextAbsent\",\"no-map\":\"#/definitions/AnchoredTextAbsent\",\"unknown\":\"#/definitions/AnchoredTextAbsent\"}}},\"AnchoredTextDeclinedEntry\":{\"type\":\"object\",\"description\":\"The \
   bytes were declined: no text is extracted from \
   them.\",\"properties\":{\"v\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"enum\":[3],\"description\":\"The \
   entry \
   format.\"},\"stamp\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   stamp the entry was derived under: the PDF reader's and the OCR engine's. A \
   reader takes the entry only when it equals the stamp the Smelter last \
   stated.\"},\"declined\":{\"$ref\":\"#/definitions/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"v\",\"stamp\",\"declined\"],\"additionalProperties\":false},\"AnchoredTextEntries\":{\"type\":\"object\",\"description\":\"The \
   keys of the entries the anchored-text store holds under the stamp last \
   stated: one checksum for each set of bytes whose text is stored, in no \
   order.\",\"properties\":{\"checksums\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\",\"description\":\"The \
   SHA-256 of the bytes the text was derived from, as 64 lower-case \
   hexadecimal digits: the key the entry is filed \
   under.\"}}},\"required\":[\"checksums\"],\"additionalProperties\":false},\"AnchoredTextEntry\":{\"description\":\"One \
   entry of the anchored-text store: the file `<ab>/<cd>/<key>.json` under the \
   store's directory, where the key is the SHA-256 of the bytes the text was \
   extracted from, in hex. The Smelter derives it and stores it over the \
   Archivist's HTTP surface (`AnchoredTextWrite`); the Archivist writes it, as \
   compact JSON with `v` and `stamp` first, to a sibling temporary file \
   renamed onto the path. The stamp the Smelter states (`AnchoredTextStamp`) \
   is kept, followed by a newline, in the file `STAMP` at the store's \
   root.\",\"oneOf\":[{\"$ref\":\"#/definitions/AnchoredTextExtractedEntry\"},{\"$ref\":\"#/definitions/AnchoredTextDeclinedEntry\"}]},\"AnchoredTextExtractedEntry\":{\"type\":\"object\",\"description\":\"The \
   text extracted from the bytes, where each word is on the page, and how it \
   was \
   extracted.\",\"properties\":{\"v\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"enum\":[3],\"description\":\"The \
   entry \
   format.\"},\"stamp\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   stamp the entry was derived under: the PDF reader's and the OCR engine's. A \
   reader takes the entry only when it equals the stamp the Smelter last \
   stated.\"},\"text\":{\"type\":\"string\",\"description\":\"The extracted \
   text.\"},\"lines\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"description\":\"One \
   line of text: the words that share a page, a baseline and a \
   height.\",\"properties\":{\"p\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   page, counted from 1.\"},\"y\":{\"type\":\"number\",\"description\":\"The \
   line's vertical position in PDF points, from the bottom of the \
   page.\"},\"h\":{\"type\":\"number\",\"description\":\"The line's height in \
   PDF points.\"},\"words\":{\"type\":\"array\",\"description\":\"Each word as \
   `[x, width, start, end]`: its horizontal position and width in PDF points, \
   and the offsets of its text in `text`, which are whole numbers of Unicode \
   code points from the start of \
   `text`.\",\"items\":{\"type\":\"array\",\"items\":{\"type\":\"number\"},\"minItems\":4,\"maxItems\":4}}},\"required\":[\"p\",\"y\",\"h\",\"words\"],\"additionalProperties\":false},\"description\":\"Where \
   each word of `text` is, line by line, in reading \
   order.\"},\"method\":{\"$ref\":\"#/definitions/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/definitions/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/definitions/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"description\":\"1-indexed \
   pages this extraction could not read \226\128\148 present only for \
   partially covered documents (class \
   C).\"}},\"required\":[\"v\",\"stamp\",\"text\",\"lines\",\"method\"],\"additionalProperties\":false},\"AnchoredTextStamp\":{\"type\":\"object\",\"description\":\"The \
   stamp an anchored-text store's entries are taken under: which PDF reader \
   and which OCR engine derived them. Its writer states it before it writes or \
   lists an entry; an entry stored under another stamp is answered to no \
   reader.\",\"properties\":{\"stamp\":{\"type\":\"string\",\"minLength\":1,\"pattern\":\"^\\\\S+$\",\"description\":\"The \
   stamp: no white space, since it is held in a file of one \
   line.\"}},\"required\":[\"stamp\"],\"additionalProperties\":false},\"AnchoredTextWrite\":{\"type\":\"object\",\"description\":\"A \
   write of an anchored-text entry for the bytes of one resource: what the \
   Smelter derived from them, and their checksum. The Archivist files the \
   entry under the checksum, so every resource whose bytes those are has it, \
   and refuses the write when the resource's first representation has other \
   bytes.\",\"properties\":{\"contentChecksum\":{\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\",\"description\":\"The \
   SHA-256 of the bytes the text was derived from, as 64 lower-case \
   hexadecimal digits: the key the entry is filed \
   under.\"},\"entry\":{\"$ref\":\"#/definitions/AnchoredTextEntry\"}},\"required\":[\"contentChecksum\",\"entry\"],\"additionalProperties\":false},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\",\"description\":\"W3C \
   Web Annotation JSON-LD \
   context\"},\"type\":{\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\",\"description\":\"W3C \
   Annotation \
   type\"},\"id\":{\"$ref\":\"#/definitions/AnnotationId\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"},\"target\":{\"oneOf\":[{\"$ref\":\"#/definitions/ResourceId\"},{\"$ref\":\"#/definitions/AnnotationTarget\"}],\"description\":\"W3C \
   Web Annotation target: the id of the resource annotated, when the whole of \
   it is, or an object with source and optional selector \
   (fragment)\"},\"body\":{\"$ref\":\"#/definitions/AnnotationBodies\",\"description\":\"W3C \
   Web Annotation body. Optional per the W3C spec \226\128\148 annotations \
   whose motivation alone is meaningful (highlighting) legitimately omit it. \
   Present values are either a single body or a non-empty array of bodies; \
   there is no empty \
   array.\"},\"creator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Web \
   Annotation creator \226\128\148 who requested the annotation. DERIVED by \
   the knowledge base at write time, never accepted from an emitter (a payload \
   carrying it is refused): the verified emitter of the write, or, when the \
   write cites a job, the verified emitter of the job:create that produced it. \
   A Person for human-requested work; a Software peer for autonomous-agent \
   work.\"},\"created\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   the annotation was MADE \226\128\148 the authoring moment, carried from the \
   event that created it. Not when a projection happened to write it: a store \
   that rebuilds from the log must preserve this value, never restamp \
   it.\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"Web \
   Annotation generator \226\128\148 the Software peer that produced the \
   annotation, when software did. Absent for a person's own annotation. An \
   emitter may supply it to carry the model's parameters, but its identity \
   must be the emitter's own: the knowledge base refuses a generator naming \
   anyone else, and supplies it from the verified emitter when omitted. One \
   producer per write \226\128\148 a write carrying the array form is \
   refused.\"},\"wasAttributedTo\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo \226\128\148 every party responsible for this annotation, \
   DERIVED by the knowledge base from `creator` and the verified executor of \
   the write: `[creator, generator]` when one agent requested the work and \
   software produced it; collapsed to the one agent when requester and \
   producer are the same. Never accepted from an \
   emitter.\"}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationAddedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:added domain \
   event\",\"properties\":{\"annotation\":{\"$ref\":\"#/definitions/Annotation\"},\"contentChecksum\":{\"type\":\"string\",\"description\":\"SHA-256 \
   of resource content at annotation \
   time\"}},\"required\":[\"annotation\"]},\"AnnotationBodies\":{\"oneOf\":[{\"$ref\":\"#/definitions/AnnotationBody\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/AnnotationBody\"},\"minItems\":1,\"description\":\"Non-empty \
   array of mixed TextualBody (tagging) and SpecificResource (linking) \
   bodies\"}],\"description\":\"What an annotation's `body` holds: one body, \
   or a non-empty list of them. There is no empty list: an annotation with \
   nothing to say has no \
   `body`.\"},\"AnnotationBody\":{\"oneOf\":[{\"$ref\":\"#/definitions/TextualBody\"},{\"$ref\":\"#/definitions/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/definitions/TextualBody\",\"SpecificResource\":\"#/definitions/SpecificResource\"}},\"description\":\"An \
   annotation's body: a TextualBody carries text the annotation states (entity \
   tags, descriptions, comments), a SpecificResource points at what it links \
   to. Tell them apart by `type`, which is required on both and single-valued \
   \226\128\148 a consumer never has to probe for which fields happen to be \
   present.\"},\"AnnotationBodyUpdatedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:body-updated domain \
   event\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/BodyOperation\"}}},\"required\":[\"annotationId\",\"operations\"]},\"AnnotationId\":{\"type\":\"string\",\"description\":\"An \
   annotation's id: a name, never the annotation's URI. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the \
   rule.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationRemovedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:removed domain \
   event\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"annotationId\"]},\"AnnotationSelector\":{\"oneOf\":[{\"$ref\":\"#/definitions/Selector\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Selector\"},\"description\":\"Several \
   selectors of the same segment, each a different way of finding \
   it\"}],\"description\":\"What a target's `selector` holds: one W3C \
   selector, or several of the same \
   segment.\"},\"AnnotationTarget\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"],\"description\":\"Stated \
   by the annotation of a span: the target is a part of its source, which the \
   selector picks out. An annotation of a resource as a whole states \
   none.\"},\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   id of the resource being \
   annotated\"},\"selector\":{\"$ref\":\"#/definitions/AnnotationSelector\",\"description\":\"Optional \
   selector to identify a specific segment of the source \
   resource\"}},\"required\":[\"source\"],\"description\":\"W3C Web Annotation \
   target object - source is required, selector is \
   optional\"},\"ArchivistConfig\":{\"type\":\"object\",\"description\":\"Everything \
   the Archivist reads at boot: nothing in it is defaulted by the Archivist. \
   The launcher writes it for the Archivist it starts, from the knowledge \
   base's stack documents, and the Archivist reads it from the path its \
   `--config` flag names (its image passes `/etc/xynolog/archivist.json`). \
   Started without `--config`, or with a path that names no file, the \
   Archivist refuses to start and says which. No secret is a value here. What \
   the knowledge base says of itself is not here either: its name, its \
   `site.domain` and its `git.sync` are read from the committed \
   `.xynolog/config.yaml` of the tree at `root`. The Archivist's other inputs \
   are the environment variables specs/src/service-environment/variables.json \
   lists for it. A document that does not validate is refused at boot, naming \
   each failing \
   field.\",\"properties\":{\"gatewayUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   URL the Archivist reaches the gateway at: its only route to the \
   bus.\"},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the Archivist's service account signs in at, and whose tokens it \
   admits callers of its HTTP surface \
   by.\"},\"root\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   knowledge base's working tree: the directory holding `.xynolog/`. The event \
   log, the content and the committed config are under \
   it.\"},\"stateHome\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   state volume, this knowledge base's alone: the Archivist keeps the \
   knowledge base's views and projections in it, at its \
   top.\"},\"anchoredTextDir\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   anchored-text store, which only the Archivist mounts: the Smelter stores \
   each entry in it over HTTP, and the Archivist serves \
   it.\"},\"engines\":{\"$ref\":\"#/definitions/ArchivistEngines\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port the Archivist's HTTP surface answers on, `/health` \
   included.\"},\"skipRebuild\":{\"type\":\"boolean\",\"description\":\"Whether \
   the Archivist serves the views it finds at boot instead of rebuilding them \
   from the event log \
   first.\"},\"staging\":{\"type\":\"object\",\"description\":\"The bounds on \
   how far the staging driver may run behind the working tree, in \
   milliseconds. A knowledge base that does not sync git stages nothing, and \
   reads \
   neither.\",\"properties\":{\"flushMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   quiet period after the last change before pending changes are \
   staged.\"},\"maxWaitMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   longest a change waits to be staged while others keep arriving, measured \
   from the oldest pending \
   change.\"}},\"required\":[\"flushMs\",\"maxWaitMs\"],\"additionalProperties\":false},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"gatewayUrl\",\"identity\",\"root\",\"stateHome\",\"anchoredTextDir\",\"engines\",\"port\",\"skipRebuild\",\"staging\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"ArchivistEngines\":{\"type\":\"object\",\"description\":\"The \
   engine for each job and each Librarian actor, behind `browse:engines`: a \
   provider and a model, and no credential. It is the knowledge base's \
   Inference document's `engines` as they stand, with no fallback, so a job or \
   an actor absent here has no \
   engine.\",\"properties\":{\"jobs\":{\"type\":\"object\",\"description\":\"The \
   engine each job is done with when software does it, keyed as a job \
   description is: by `jobType`, and for `mark` by \
   motivation.\",\"properties\":{\"mark\":{\"type\":\"object\",\"description\":\"The \
   engine for `mark` jobs of each \
   motivation.\",\"properties\":{\"highlighting\":{\"$ref\":\"#/definitions/Engine\"},\"commenting\":{\"$ref\":\"#/definitions/Engine\"},\"assessing\":{\"$ref\":\"#/definitions/Engine\"},\"linking\":{\"$ref\":\"#/definitions/Engine\"},\"tagging\":{\"$ref\":\"#/definitions/Engine\"}},\"additionalProperties\":false},\"yield\":{\"$ref\":\"#/definitions/Engine\"}},\"additionalProperties\":false},\"actors\":{\"type\":\"object\",\"description\":\"The \
   engine each Librarian actor that calls a model \
   asks.\",\"properties\":{\"gatherer\":{\"$ref\":\"#/definitions/Engine\"},\"matcher\":{\"$ref\":\"#/definitions/Engine\"}},\"additionalProperties\":false}},\"required\":[\"jobs\",\"actors\"],\"additionalProperties\":false},\"ArchivistEventsResponse\":{\"type\":\"object\",\"description\":\"A \
   page of one stream's events from one sequence number, inclusive, in log \
   order, and the sequence number of the stream's last event: the Archivist's \
   answer to `GET \
   /events/{resourceId}`.\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/StoredEventResponse\"}},\"lastSequence\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"The \
   sequence number of the stream's last event when it was read: 0 for a stream \
   with none. More events follow the page while its last event's number is \
   below \
   it.\"}},\"required\":[\"events\",\"lastSequence\"]},\"ArchivistHealth\":{\"type\":\"object\",\"description\":\"The \
   Archivist's liveness answer: it serves, and the actors it \
   hosts.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"actors\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"stower\",\"browser\",\"cloneTokenManager\"]},\"minItems\":3,\"maxItems\":3,\"uniqueItems\":true,\"description\":\"The \
   record actors this process hosts: each of the enum's, once, in the order \
   the enum lists \
   them.\"}},\"required\":[\"status\",\"actors\"]},\"ArchivistStream\":{\"type\":\"object\",\"description\":\"One \
   stream of the event log, and where it stands: the resource it is of, or \
   `__system__` for the knowledge base's own, and the sequence number of its \
   last \
   event.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"lastSequence\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"The \
   sequence number of the stream's last event when it was read: 0 for a stream \
   with \
   none.\"}},\"required\":[\"resourceId\",\"lastSequence\"],\"additionalProperties\":false},\"ArchivistStreamsResponse\":{\"type\":\"object\",\"description\":\"Every \
   stream of the event log, `__system__` among them, each with the sequence \
   number of its last event, in no order: the Archivist's answer to `GET \
   /events`.\",\"properties\":{\"streams\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ArchivistStream\"}}},\"required\":[\"streams\"],\"additionalProperties\":false},\"AssessingJobParams\":{\"type\":\"object\",\"description\":\"What \
   an assessing job takes: passages of the resource are marked, each with an \
   assessment the model \
   writes.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"assessing\"]},\"instructions\":{\"type\":\"string\",\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\"},\"tone\":{\"type\":\"string\",\"enum\":[\"analytical\",\"critical\",\"balanced\",\"constructive\"],\"description\":\"The \
   stance the assessments are written \
   from.\"},\"density\":{\"type\":\"number\",\"description\":\"How many \
   annotations to aim for per 2000 words of the \
   resource.\"},\"language\":{\"type\":\"string\",\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"AttributedEvent\":{\"type\":\"object\",\"description\":\"A \
   persisted event as a history reply carries it: the stored event, and the \
   agent its `userId` identifies. The agent is derived when the reply is made \
   \226\128\148 the DID read into a Person or a Software agent, and a Person's \
   name filled in from the knowledge base's profiles \226\128\148 and is \
   stored nowhere. A Person the record does not name carries no \
   `name`.\",\"allOf\":[{\"$ref\":\"#/definitions/StoredEventResponse\"},{\"type\":\"object\",\"properties\":{\"agent\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   `userId` \
   is.\"}},\"required\":[\"agent\"]}]},\"BeckonFocusEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   to draw attention to a resource: to one of its annotations, or, with no \
   annotation, to the resource as a whole. The resource is always named. A \
   focus on an annotation scrolls a viewer showing that resource to it, and a \
   viewer showing a different resource ignores it \226\128\148 a deliberate \
   ignore rather than a silent no-op. A focus on the resource as a whole \
   brings that resource forward, opened if it is not open, at its \
   top.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource this focus applies to, always named. With an annotation it is a \
   guard: a viewer showing a different resource ignores the event. With none \
   it is the resource the focus brings \
   forward.\"}},\"required\":[\"resourceId\"]},\"BeckonHoverEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when an annotation is hovered over for \
   beckoning\",\"properties\":{\"annotationId\":{\"anyOf\":[{\"$ref\":\"#/definitions/AnnotationId\"},{\"type\":\"null\"}]}},\"required\":[\"annotationId\"]},\"BeckonSparkleEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a sparkle effect is triggered on an \
   annotation\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"annotationId\"]},\"Binary\":{\"type\":\"string\",\"format\":\"binary\",\"description\":\"Bytes \
   held whole: all of them at once, read as often as wanted. In JSON, the \
   standard base64 of the bytes, padded (RFC 4648 section 4), as \
   json/binary-cases.json states \
   it.\"},\"BindBodyOperation\":{\"type\":\"object\",\"description\":\"One \
   edit to a linking annotation's body list: add or remove a body item, or \
   replace an existing \
   one.\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"add\",\"remove\",\"replace\"],\"description\":\"The \
   type of body \
   operation\"},\"item\":{\"$ref\":\"#/definitions/AnnotationBody\",\"description\":\"Body \
   item for add \
   operations\"},\"oldItem\":{\"$ref\":\"#/definitions/AnnotationBody\",\"description\":\"Previous \
   body item for replace \
   operations\"},\"newItem\":{\"$ref\":\"#/definitions/AnnotationBody\",\"description\":\"Replacement \
   body item for replace \
   operations\"}},\"required\":[\"op\"]},\"BindBodyUpdated\":{\"type\":\"object\",\"description\":\"Void \
   success reply emitted on the bind:body-updated channel after \
   bind:update-body has been applied, matched to the originating command by \
   correlationId.\",\"properties\":{}},\"BindInitiateCommand\":{\"type\":\"object\",\"description\":\"Command \
   payload sent on the bind:initiate bus channel to start a bind \
   flow.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation being \
   bound\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource being bound \
   to\"},\"defaultTitle\":{\"type\":\"string\",\"description\":\"Default title \
   for the bound \
   annotation\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types to associate with the \
   annotation\"}},\"required\":[\"annotationId\",\"resourceId\",\"defaultTitle\",\"entityTypes\"]},\"BindUpdateBodyCommand\":{\"type\":\"object\",\"description\":\"Command \
   payload sent on the bind:update-body bus channel to modify annotation \
   bodies.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation whose body is being \
   updated\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource the annotation belongs \
   to\"},\"operations\":{\"type\":\"array\",\"description\":\"Ordered \
   body-list edits to \
   apply.\",\"items\":{\"$ref\":\"#/definitions/BindBodyOperation\"}}},\"required\":[\"annotationId\",\"resourceId\",\"operations\"]},\"BodyOperation\":{\"oneOf\":[{\"$ref\":\"#/definitions/BodyOperationAdd\"},{\"$ref\":\"#/definitions/BodyOperationRemove\"},{\"$ref\":\"#/definitions/BodyOperationReplace\"}],\"description\":\"One \
   change to an annotation's bodies: a body added, a body removed, or one body \
   replaced by \
   another.\"},\"BodyOperationAdd\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"add\"]},\"item\":{\"$ref\":\"#/definitions/AnnotationBody\"}},\"required\":[\"op\",\"item\"]},\"BodyOperationRemove\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"remove\"]},\"item\":{\"$ref\":\"#/definitions/AnnotationBody\"}},\"required\":[\"op\",\"item\"]},\"BodyOperationReplace\":{\"type\":\"object\",\"properties\":{\"op\":{\"type\":\"string\",\"enum\":[\"replace\"]},\"oldItem\":{\"$ref\":\"#/definitions/AnnotationBody\"},\"newItem\":{\"$ref\":\"#/definitions/AnnotationBody\"}},\"required\":[\"op\",\"oldItem\",\"newItem\"]},\"BodyPurpose\":{\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"],\"description\":\"W3C \
   Web Annotation body purpose vocabulary - \
   https://www.w3.org/TR/annotation-vocab/#motivation\"},\"BrowseAnnotationHistoryRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse the history of an \
   annotation\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"]},\"BrowseAnnotationHistoryResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing annotation \
   history\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetAnnotationHistoryResponse\"}},\"required\":[\"response\"]},\"BrowseAnnotationRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse a single \
   annotation\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"]},\"BrowseAnnotationResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing a single \
   annotation\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetAnnotationResponse\"}},\"required\":[\"response\"]},\"BrowseClickEvent\":{\"type\":\"object\",\"description\":\"An \
   annotation was clicked \226\128\148 open it: the viewer selects its entry \
   in the annotations panel and relays a focus signal to scroll to it. The \
   annotation id is the whole address; it identifies exactly one annotation on \
   exactly one resource, so no resource field is carried and none is needed to \
   scope the event. Motivation is NOT on the wire either: the viewer derives \
   it from the annotation the id names, so the wire states the fact once. A \
   viewer that has not loaded that annotation finds nothing and does nothing. \
   Emitted locally by every clickable annotation surface, and over the wire by \
   a driver opening an annotation on another participant's \
   screen.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"anchorRect\":{\"$ref\":\"#/definitions/AnchorRect\"}},\"required\":[\"annotationId\"]},\"BrowseDirectoryFailed\":{\"description\":\"The \
   payload of `browse:directory-failed`: a CommandError that names the \
   directory that could not be \
   read.\",\"allOf\":[{\"$ref\":\"#/definitions/CommandError\"},{\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\",\"description\":\"The \
   path the read was asked \
   for.\"}},\"required\":[\"path\"]}]},\"BrowseDirectoryRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse a directory \
   listing\",\"properties\":{\"path\":{\"type\":\"string\"},\"sort\":{\"type\":\"string\",\"enum\":[\"name\",\"mtime\",\"annotationCount\"]}},\"required\":[\"path\"]},\"BrowseDirectoryResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing a directory \
   listing\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/BrowseDirectoryResultResponse\"}},\"required\":[\"response\"]},\"BrowseDirectoryResultResponse\":{\"type\":\"object\",\"description\":\"A \
   listing of a directory of the working tree, as the Archivist answers \
   `browse:directory-requested` with it \
   (contract/ARCHIVIST.md).\",\"properties\":{\"path\":{\"type\":\"string\",\"description\":\"The \
   directory path that was listed, relative to project \
   root\"},\"entries\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/DirectoryEntry\"}}},\"required\":[\"path\",\"entries\"],\"additionalProperties\":false},\"BrowseEnginesRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the knowledge base's engines: those its Inference document \
   names\",\"properties\":{}},\"BrowseEnginesResult\":{\"type\":\"object\",\"description\":\"The \
   knowledge base's engines: those its Inference document names, and the jobs \
   it has each used \
   for\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"engines\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/EngineEntry\"}}},\"required\":[\"engines\"]}},\"required\":[\"response\"]},\"BrowseEntityTypeClickedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when an entity type is clicked in the browse \
   panel\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"BrowseEntityTypesRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse available entity \
   types\",\"properties\":{}},\"BrowseEntityTypesResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing entity \
   types\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetEntityTypesResponse\"}},\"required\":[\"response\"]},\"BrowseEventsRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse events for a \
   resource\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"type\":{\"type\":\"string\"},\"userId\":{\"$ref\":\"#/definitions/UserId\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resourceId\"]},\"BrowseEventsResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing events for a \
   resource\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetEventsResponse\"}},\"required\":[\"response\"]},\"BrowseExternalNavigateEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when navigation to an external URL is \
   requested\",\"properties\":{\"url\":{\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"url\"]},\"BrowseKbRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the knowledge base's description of \
   itself\",\"properties\":{}},\"BrowseKbResult\":{\"type\":\"object\",\"description\":\"Result \
   of \
   browse:kb-requested\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/KbDescription\"}},\"required\":[\"response\"]},\"BrowseLinkClickedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a link is clicked in the browse \
   panel\",\"properties\":{\"href\":{\"type\":\"string\"},\"label\":{\"type\":\"string\"}},\"required\":[\"href\"]},\"BrowsePanelOpenEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a browse panel is \
   opened\",\"properties\":{\"panel\":{\"type\":\"string\"},\"scrollToAnnotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"},\"anchorRect\":{\"$ref\":\"#/definitions/AnchorRect\"}},\"required\":[\"panel\"]},\"BrowsePanelToggleEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a browse panel is \
   toggled\",\"properties\":{\"panel\":{\"type\":\"string\"}},\"required\":[\"panel\"]},\"BrowseProfilesRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the profiles of some principals: the DIDs a reply mentions. Bounded by \
   the question: a reader that has more asks in \
   parts.\",\"properties\":{\"dids\":{\"type\":\"array\",\"minItems\":1,\"maxItems\":500,\"uniqueItems\":true,\"items\":{\"$ref\":\"#/definitions/UserId\"},\"description\":\"The \
   principals asked \
   after.\"}},\"required\":[\"dids\"],\"additionalProperties\":false},\"BrowseProfilesResult\":{\"type\":\"object\",\"description\":\"The \
   profiles of the principals asked after: each that has one, keyed by DID. A \
   DID with no profile is absent, and is named by no \
   one.\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"profiles\":{\"type\":\"object\",\"description\":\"Each \
   profile, keyed by \
   DID.\",\"additionalProperties\":{\"$ref\":\"#/definitions/Profile\"}}},\"required\":[\"profiles\"],\"additionalProperties\":false}},\"required\":[\"response\"]},\"BrowseResourceCloseEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a resource is closed in the browse \
   panel\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceOpenEvent\":{\"type\":\"object\",\"description\":\"Domain \
   intent to open a resource in the viewer: emitted locally by in-app link \
   handlers and remotely by the launcher's tour verbs; the viewer translates \
   it to host routing (nav:push), which never crosses the wire. Deliberately \
   not named 'navigate' \226\128\148 that word and the nav:* prefix belong to \
   the host-local framework \
   layer.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceReorderEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when resources are reordered in the browse \
   panel\",\"properties\":{\"oldIndex\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"newIndex\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"oldIndex\",\"newIndex\"]},\"BrowseResourceRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse a single \
   resource\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourceResult\":{\"type\":\"object\",\"description\":\"A \
   resource's descriptor, and the sequence number of the last of its events \
   the descriptor reflects. Its annotations are not here: their number follows \
   the document's, so they are read over HTTP (`GET \
   /resources/{id}/annotations`).\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"},\"lastSequence\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   sequence number of the resource's last event. A graph read that follows a \
   write waits for the graph projection to reach \
   it.\"}},\"required\":[\"resource\",\"lastSequence\"],\"additionalProperties\":false}},\"required\":[\"response\"]},\"BrowseResourceViewedEvent\":{\"type\":\"object\",\"description\":\"REPORT \
   that a resource has loaded in a viewer \226\128\148 emitted on arrival by \
   ANY means: a followed cue, an in-app link, the back button, a typed URL. \
   Deliberately distinct from the imperative browse:resource-open: drive and \
   report never share a channel, or the driver hears its own commands and one \
   viewer's arrival steers another's \
   page.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"BrowseResourcesRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse resources with optional filtering and \
   pagination\",\"properties\":{\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"default\":0,\"description\":\"How \
   many of the resources the filters admit are passed over before the page \
   begins.\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"default\":50,\"description\":\"The \
   most resources a page \
   has.\"}}},\"BrowseResourcesResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing \
   resources\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/ListResourcesResponse\"}},\"required\":[\"response\"]},\"BrowseRouterPushEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the browse panel requests a router \
   navigation\",\"properties\":{\"path\":{\"type\":\"string\"},\"reason\":{\"type\":\"string\"}},\"required\":[\"path\"]},\"BrowseTagSchemasRequest\":{\"type\":\"object\",\"description\":\"Request \
   to browse registered tag \
   schemas\",\"properties\":{}},\"BrowseTagSchemasResult\":{\"type\":\"object\",\"description\":\"Result \
   of browsing tag \
   schemas\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetTagSchemasResponse\"}},\"required\":[\"response\"]},\"BusEmitAccepted\":{\"type\":\"object\",\"description\":\"Result \
   of publishing one event. `subscribers` is the number of observers attached \
   to the target subject at dispatch \226\128\148 the GLOBAL subject for an \
   unscoped emit, the scoped one when `scope` is set. Zero means the signal \
   reached nobody: /bus/subscribe enforces no channel allowlist and the emit \
   handler publishes unconditionally, so a client can emit a channel no \
   participant subscribes to and otherwise receive a clean 202 with no way to \
   tell. Deliberately NOT named `delivered`: this is the count at dispatch, \
   and a subscriber may still drop the frame downstream, so the field is named \
   after what the server can actually \
   observe.\",\"properties\":{\"subscribers\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Observers \
   on the target subject when the event was dispatched. ABSENT means the \
   gateway could not count: under a broker signal plane (the KnowledgeBase \
   document's `spec.messaging.signal.type: nats`) the event is published to a \
   fabric whose observers the gateway cannot see. The one zero a broker plane \
   states is a registry operation's request with a `correlationId` that \
   reached nobody, which the broker itself reports (no responders). Never \
   defaulted: a zero here is the claim that nobody was listening, and a \
   gateway that did not observe that never makes \
   it.\"}}},\"BusEmitRequest\":{\"type\":\"object\",\"description\":\"One \
   event for the bus. `channel` names a channel of the bus registry \
   (specs/src/bus/registry.json) and `payload` must match the schema the \
   registry's `validate` names for it. `scope` publishes a resource-bound \
   broadcast to that resource's subscribers only; everything else is unscoped. \
   `clientId` and `correlationId` are routing facts beside the payload, never \
   inside \
   it.\",\"properties\":{\"channel\":{\"type\":\"string\",\"description\":\"A \
   channel of the bus \
   registry.\",\"minLength\":1},\"payload\":{\"type\":\"object\",\"description\":\"The \
   channel's payload, validated against the schema its registry entry names. \
   `_userId` and `_roles` are the gateway's to write: whatever a caller puts \
   there is \
   replaced.\",\"additionalProperties\":true},\"scope\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource scope of a resource-bound broadcast. Publishers of those \
   broadcasts only; a command or request never carries \
   one.\"},\"clientId\":{\"type\":\"string\",\"description\":\"The address \
   this request's reply is delivered to: the emit claims `correlationId` for \
   this clientId and the verified principal. Required when `channel` is a \
   registry operation's request and a correlationId is present; ignored \
   otherwise. An empty string counts as \
   absent.\"},\"correlationId\":{\"type\":\"string\",\"description\":\"Pairs a \
   reply with its request. On a registry operation's request it claims the id: \
   a second claim of a live id is refused with 409. Replies carry it back on \
   the frame, never in the \
   payload.\",\"minLength\":1}},\"required\":[\"channel\",\"payload\"]},\"BusEventMessage\":{\"type\":\"object\",\"description\":\"A \
   bus frame on the stream: `event: bus-event`, an `id:` line, and one `data:` \
   line holding the JSON-serialised BusFrame. This schema describes the \
   message with `data` already \
   parsed.\",\"properties\":{\"event\":{\"type\":\"string\",\"enum\":[\"bus-event\"]},\"id\":{\"oneOf\":[{\"$ref\":\"#/definitions/PersistedEventId\"},{\"$ref\":\"#/definitions/ReplyEventId\"},{\"$ref\":\"#/definitions/EphemeralEventId\"}]},\"data\":{\"$ref\":\"#/definitions/BusFrame\"}},\"required\":[\"event\",\"id\",\"data\"],\"additionalProperties\":false},\"BusFrame\":{\"type\":\"object\",\"description\":\"One \
   frame of the bus stream, as the `data` line of a `bus-event` message \
   carries it (JSON-serialised on one line). `payload` is the channel's \
   payload as its registry entry declares it. A frame on a scoped subscription \
   carries the scope it was published on; a correlated reply carries the \
   `correlationId` of the request it \
   answers.\",\"properties\":{\"channel\":{\"type\":\"string\",\"minLength\":1,\"description\":\"A \
   channel of the bus registry \
   (specs/src/bus/registry.json).\"},\"correlationId\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   request this frame answers. Present on correlated replies; absent \
   otherwise.\"},\"payload\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"The \
   channel's payload. A replayed persisted event is the stored event itself, \
   whose `metadata.sequenceNumber` the message id \
   carries.\"},\"scope\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource scope the frame was published on. Present exactly when it arrived \
   through a `scoped` entry of the \
   subscription.\"}},\"required\":[\"channel\",\"payload\"],\"additionalProperties\":false},\"BusPingMessage\":{\"type\":\"object\",\"description\":\"The \
   heartbeat: `event: ping` with an empty `data:` line. The first is written \
   once the stream has caught up (after any replay), then one every \
   `x-xynolog-limits.heartbeatSeconds`. It carries no id, so it never disturbs \
   a client's last-seen \
   ids.\",\"properties\":{\"event\":{\"type\":\"string\",\"enum\":[\"ping\"]},\"data\":{\"type\":\"string\",\"maxLength\":0}},\"required\":[\"event\",\"data\"],\"additionalProperties\":false},\"BusResumeGap\":{\"type\":\"object\",\"description\":\"The \
   payload of `bus:resume-gap`: a scope's `lastEventId` could not be honoured, \
   so the client cannot trust that it has every persisted event of that scope \
   and must refetch what it caches for it. Written by the gateway, never by a \
   participant.\",\"properties\":{\"scope\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   scope of the subscription entry whose watermark \
   failed.\"},\"lastSeenId\":{\"type\":\"string\",\"description\":\"The \
   watermark the entry \
   carried.\"},\"reason\":{\"type\":\"string\",\"enum\":[\"unparseable-last-event-id\",\"scope-mismatch\",\"retention-exceeded\",\"query-error\"],\"description\":\"`unparseable-last-event-id`: \
   the watermark is not a PersistedEventId. `scope-mismatch`: it names another \
   scope. `retention-exceeded`: the record no longer holds the events after it \
   (what it still holds is replayed first). `query-error`: the record could \
   not be \
   read.\"}},\"required\":[\"scope\",\"lastSeenId\",\"reason\"],\"additionalProperties\":false},\"BusStreamMessage\":{\"description\":\"Every \
   message the bus stream carries. A client ignores an `event` it does not \
   know; the gateway writes no \
   other.\",\"oneOf\":[{\"$ref\":\"#/definitions/BusEventMessage\"},{\"$ref\":\"#/definitions/BusPingMessage\"}]},\"BusSubscribeRequest\":{\"type\":\"object\",\"description\":\"Subscription \
   matrix for the bus stream. `global` channels are delivered unscoped; each \
   `scoped` entry subscribes the connection to one resource scope's channels, \
   optionally resuming from that scope's last-seen persisted event id. At \
   least one global channel or one scoped entry is required, and no scope may \
   appear in two \
   entries.\",\"properties\":{\"global\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"description\":\"Unscoped \
   channels to subscribe \
   to.\"},\"pendingReplies\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"maxItems\":256,\"description\":\"Correlation \
   ids of requests this client still awaits a reply to. The gateway writes \
   every reply it still retains for them (for \
   `x-xynolog-limits.replyRetentionSeconds` after it was published) as an \
   ordinary frame with its ReplyEventId, so a reply that also arrived live \
   dedups client-side. A client can have no more pending than it may have \
   unanswered requests, so this bound is also the number of unanswered \
   requests `POST /bus/emit` allows a \
   client.\"},\"scoped\":{\"type\":\"array\",\"description\":\"Per-resource-scope \
   subscriptions, at most 512 on one connection. Scopes must be unique across \
   entries.\",\"items\":{\"type\":\"object\",\"required\":[\"scope\",\"channels\"],\"additionalProperties\":false,\"properties\":{\"scope\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   scope (a \
   resourceId).\"},\"channels\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"minLength\":1},\"description\":\"Channels \
   to subscribe within this \
   scope.\",\"minItems\":1},\"lastEventId\":{\"type\":\"string\",\"description\":\"This \
   scope's last-seen PersistedEventId. The gateway replays this scope's \
   persisted events after it \226\128\148 those on the entry's channels \
   \226\128\148 before the live tail, and writes a scoped `bus:resume-gap` \
   (BusResumeGap) when it cannot cover the \
   gap.\"}}},\"maxItems\":512},\"clientId\":{\"type\":\"string\",\"description\":\"Routing \
   address for correlated replies: a UUID minted once per bus-client lifetime \
   \226\128\148 per actor, not per connection, so it survives a reconnect and \
   two overlapping connections share it. A correlated reply is delivered to a \
   connection only when its request was emitted under the same clientId by the \
   same principal. Not authentication \226\128\148 the bearer token stays that \
   \226\128\148 and never echoed into any payload or broadcast \
   frame.\",\"minLength\":1}},\"additionalProperties\":false,\"required\":[\"clientId\"]},\"CloneResourceWithTokenResponse\":{\"type\":\"object\",\"properties\":{\"token\":{\"type\":\"string\",\"description\":\"Generated \
   clone token\"},\"expiresAt\":{\"type\":\"string\",\"description\":\"ISO \
   8601 timestamp when token \
   expires\"},\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"}},\"required\":[\"token\",\"expiresAt\",\"resource\"]},\"CommandError\":{\"type\":\"object\",\"description\":\"Error \
   response for failed bus commands. Replaces native Error objects on the \
   EventBus so payloads are serializable and \
   OpenAPI-typed.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"peer-unavailable\",\"not-found\",\"unauthorized\",\"none-pending\"],\"description\":\"Machine-readable \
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
   `not-found` \226\128\148 the resource this command addressed does not exist \
   in this knowledge base. A verdict, not a symptom: it is emitted only where \
   the answer comes from the event store, which is the system of record, and \
   never from a projection that may merely be lagging. Deterministic, so \
   unlike `peer-unavailable` retrying is pointless \226\128\148 and consumers \
   may act destructively on it (the SDK deletes a restored tab). Absence is \
   not denial: a future 'exists, but not for you' must travel as its own code, \
   never as this one. `unauthorized` \226\128\148 that code: the caller is \
   authenticated but not permitted to do what it asked. A verdict about the \
   CALLER, not the resource, so retrying under the same credential cannot \
   succeed and a consumer must never spin on it; emitted by `job:claim` for a \
   caller whose token carries no worker role. `none-pending` \226\128\148 a \
   declined claim, not an error: the queue holds no pending job of the \
   requested types. Nothing went wrong; the one code a consumer PARKS on, \
   meaning 'nothing to do until a wake-up'. Emitted by `job:claim` only. A \
   `job:claim` refusal carrying neither is unclassified \226\128\148 a \
   malformed record or a missing injection \226\128\148 and a consumer treats \
   it as 'log it, assume \
   nothing'.\"},\"message\":{\"type\":\"string\",\"description\":\"Human-readable \
   error \
   message\"},\"details\":{\"type\":\"string\",\"description\":\"Optional \
   additional context (stack trace, field name, \
   etc.)\"}},\"required\":[\"message\"]},\"CommentingJobParams\":{\"type\":\"object\",\"description\":\"What \
   a commenting job takes: passages of the resource are marked, each with a \
   comment the model \
   writes.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"commenting\"]},\"instructions\":{\"type\":\"string\",\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\"},\"tone\":{\"type\":\"string\",\"enum\":[\"scholarly\",\"explanatory\",\"conversational\",\"technical\"],\"description\":\"The \
   voice the comments are written \
   in.\"},\"density\":{\"type\":\"number\",\"description\":\"How many \
   annotations to aim for per 2000 words of the \
   resource.\"},\"language\":{\"type\":\"string\",\"description\":\"The \
   language the annotations' own text is written in. BCP \
   47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"ConnectionState\":{\"title\":\"ConnectionState\",\"type\":\"string\",\"description\":\"Where \
   a client's stream is: one of the states of client/connection-states.json, \
   which says what each means and where it \
   moves.\",\"enum\":[\"initial\",\"connecting\",\"open\",\"reconnecting\",\"degraded\",\"unauthenticated\",\"closed\"]},\"ContentFormat\":{\"type\":\"string\",\"description\":\"Content \
   format as a MIME type, optionally with parameters. The base type \
   (everything before the first ';') MUST be a SupportedMediaType; parameters \
   such as charset are preserved as metadata. Semantic validation happens in \
   code at the create/yield boundary \226\128\148 there is deliberately no \
   pattern here, the vocabulary lives in SupportedMediaType. Examples: \
   text/plain, text/plain; charset=iso-8859-1, text/markdown; \
   charset=windows-1252, image/png, \
   application/pdf\",\"examples\":[\"text/plain; \
   charset=utf-8\"]},\"ContextualSummaryResponse\":{\"type\":\"object\",\"properties\":{\"summary\":{\"type\":\"string\"},\"relevantFields\":{\"type\":\"object\",\"description\":\"What \
   the summary is of: the resource the annotation is on, and the annotation's \
   entity \
   types.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"resourceName\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"resourceId\",\"resourceName\",\"entityTypes\"],\"additionalProperties\":false},\"context\":{\"type\":\"object\",\"properties\":{\"before\":{\"type\":\"string\"},\"selected\":{\"type\":\"string\"},\"after\":{\"type\":\"string\"}},\"required\":[\"selected\"]}},\"required\":[\"summary\",\"relevantFields\",\"context\"]},\"CreateAnnotationRequest\":{\"type\":\"object\",\"properties\":{\"motivation\":{\"$ref\":\"#/definitions/Motivation\"},\"target\":{\"$ref\":\"#/definitions/AnnotationTarget\"},\"body\":{\"$ref\":\"#/definitions/AnnotationBodies\",\"description\":\"Optional \
   body. Omit for annotations whose motivation alone is meaningful \
   (highlighting) or whose user-supplied content is empty. Shape matches \
   Annotation.body.\"}},\"required\":[\"target\",\"motivation\"]},\"CreateResourceResponse\":{\"type\":\"object\",\"description\":\"The \
   id of the resource an upload created. The Archivist answers it (200) once \
   it has stored the bytes and recorded the resource, and the gateway forwards \
   it (202), so the id is the one the record minted and its creation event is \
   persisted. What remains asynchronous is downstream projection: graph, views \
   and vectors settle \
   afterwards.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   id of the newly created resource, as the record minted \
   it.\"}},\"required\":[\"resourceId\"]},\"CursorsPath\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   file a follower of the record keeps its cursors in: for each log of the \
   record it follows, the sequence number of the last event of it taken \
   (contract/TRANSPORT-CONTRACT.md \194\167 What repairs a passing frame). A \
   file of the service's own disk, never of the knowledge base: a service that \
   finds none starts each log as it starts one with no cursor, so losing it \
   costs time and never \
   correctness.\"},\"DirEntry\":{\"type\":\"object\",\"required\":[\"type\",\"name\",\"path\",\"mtime\"],\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"dir\"]},\"name\":{\"type\":\"string\",\"description\":\"Entry \
   name (basename)\"},\"path\":{\"type\":\"string\",\"description\":\"Path \
   relative to project \
   root\"},\"mtime\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"Last \
   modified time (ISO \
   8601)\"}},\"additionalProperties\":false},\"DirectoryEntry\":{\"oneOf\":[{\"$ref\":\"#/definitions/FileEntry\"},{\"$ref\":\"#/definitions/DirEntry\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"file\":\"#/definitions/FileEntry\",\"dir\":\"#/definitions/DirEntry\"}},\"description\":\"One \
   entry in a directory listing: a file, which may carry the resource it was \
   ingested as, or a subdirectory. Tell them apart by `type`, which is \
   required on both and \
   single-valued.\"},\"DiscoveredKB\":{\"title\":\"DiscoveredKB\",\"type\":\"object\",\"description\":\"One \
   knowledge base the Xynolog launcher manages on this machine, as published \
   in the discovery document (see DiscoveryDocument). Endpoints and identity \
   only \226\128\148 never credentials; login remains the consumer's per-KB \
   business.\",\"properties\":{\"host\":{\"type\":\"string\",\"description\":\"Hostname \
   the KB is reachable on from this machine (always \\\"localhost\\\" \
   \226\128\148 local stacks bind locally and codespace KBs arrive through a \
   local port \
   forward)\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"Local \
   TCP port of the KB's API (the gateway port for a local stack; the allocated \
   forward port for a codespace \
   stack)\"},\"placement\":{\"$ref\":\"#/definitions/KbPlacement\",\"description\":\"Where \
   the stack actually runs. \\\"local\\\": containers on this machine. \
   \\\"codespace\\\": a GitHub-hosted VM whose KB is port-forwarded \
   here.\"},\"repo\":{\"type\":\"string\",\"description\":\"owner/name GitHub \
   slug \226\128\148 present for codespace placements, where the repo is the \
   stack's identity\"},\"did\":{\"type\":\"string\",\"description\":\"The KB's \
   did:web identifier, from its committed .xynolog/config.yaml \226\128\148 \
   \\\"did:web:\\\" + its site.domain, verbatim. REQUIRED: a KB that declares \
   no domain has no identity to publish, and the launcher refuses to start it \
   rather than inventing or defaulting one. NOT unique within a document: a \
   did names the knowledge base, not a running copy of it, so a local clone \
   and a codespace of the same repo legitimately share one and both are \
   published. host:port is the unique field (at most one entry per address), \
   so consumers look up by ADDRESS and use the did to VERIFY that the copy \
   they reached is the KB they meant \226\128\148 an address alone cannot say \
   which KB is which, and an identity alone cannot say which \
   copy.\"},\"siteName\":{\"type\":\"string\",\"description\":\"Human-readable \
   site name from the KB's .xynolog/config.yaml (site.siteName), for \
   display\"},\"managedBy\":{\"type\":\"string\",\"description\":\"The agent \
   that owns this entry's lifecycle (the launcher writes \
   \\\"xynolog-launcher\\\"). Consumers treat managed entries as authoritative \
   for themselves \226\128\148 upsert on appearance, remove on disappearance \
   \226\128\148 and never touch entries they did not \
   write.\"}},\"required\":[\"host\",\"port\",\"placement\",\"did\",\"managedBy\"]},\"DiscoveryDocument\":{\"title\":\"DiscoveryDocument\",\"type\":\"object\",\"description\":\"The \
   launcher's KB discovery document \226\128\148 the schema authority for \
   <stateDir>/discovery/kbs.json, which the Xynolog CLI (xynolog/cli) \
   regenerates on every stack mutation and the Browser container mounts \
   read-only at /discovery. NOT an API endpoint: a static document fetched \
   same-origin by browsers (via the Browser's static server). An empty kbs \
   list is meaningful (\\\"the launcher manages nothing right now\\\") and \
   distinct from an absent \
   file.\",\"properties\":{\"version\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"enum\":[1],\"description\":\"Document \
   schema version. Consumers MUST check it and ignore documents they do not \
   understand.\"},\"kbs\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/DiscoveredKB\"},\"description\":\"Every \
   KB the launcher currently manages, local and \
   forwarded\"}},\"required\":[\"version\",\"kbs\"]},\"DispatcherConfig\":{\"type\":\"object\",\"description\":\"Everything \
   the dispatcher reads at boot: nothing in it is defaulted by the dispatcher. \
   The launcher writes it for the dispatcher it starts, from the knowledge \
   base's stack documents, and the dispatcher reads it from the path its \
   `--config` flag names (its image passes `/etc/xynolog/dispatcher.json`). \
   Started without `--config`, or with a path that names no file, the \
   dispatcher refuses to start and says which. Secrets are never values here: \
   a field that needs one names the environment variable holding it. The \
   dispatcher's other inputs are the environment variables \
   specs/src/service-environment/variables.json lists for it, and the ones \
   this document names. A document that does not validate is refused at boot, \
   naming each failing \
   field.\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"gatewayUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   URL the dispatcher reaches the gateway at: its only route to the \
   bus.\"},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the dispatcher's service account signs in \
   at.\"},\"queue\":{\"type\":\"object\",\"description\":\"The JetStream \
   broker holding the job queue, whose layout is \
   specs/src/jobs/storage.json.\",\"properties\":{\"servers\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   broker's address (`host:port`, or several, \
   comma-separated).\"},\"userEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding the broker user, when the broker requires \
   one.\"},\"passwordEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding the broker password, when the broker requires \
   one.\"}},\"required\":[\"servers\"],\"additionalProperties\":false},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port the dispatcher answers `/health` \
   on.\"},\"timing\":{\"type\":\"object\",\"description\":\"The queue's \
   clocks, in milliseconds. The launcher writes the values a deployment runs \
   with; a test harness shrinks \
   them.\",\"properties\":{\"tickMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   often the queue re-announces pending jobs and sweeps for dead workers. The \
   re-announcement is insurance against a lost wake-up, not \
   dispatch.\"},\"staleRunningMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   long a running job may go without progress, a checkpoint or a claim before \
   its worker is presumed \
   dead.\"},\"ackWaitMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   long the broker waits, after this dispatcher stops renewing a job's lease, \
   before redelivering its \
   message.\"},\"retentionMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   long a concluded job is kept before it is \
   deleted.\"},\"retentionSweepMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   often concluded jobs past `retentionMs` are \
   deleted.\"},\"progressWriteIntervalMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   least time between two progress writes for one job; reports closer together \
   than this are not \
   written.\"},\"bootDeadlineMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   long the dispatcher waits at boot for the broker before it exits, so that a \
   restart policy can \
   retry.\"}},\"required\":[\"tickMs\",\"staleRunningMs\",\"ackWaitMs\",\"retentionMs\",\"retentionSweepMs\",\"progressWriteIntervalMs\",\"bootDeadlineMs\"],\"additionalProperties\":false},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"kb\",\"gatewayUrl\",\"identity\",\"queue\",\"port\",\"timing\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"DispatcherHealth\":{\"type\":\"object\",\"description\":\"The \
   dispatcher's liveness answer. It answers only once its queue has connected \
   and its bus pumps are attached, so a 200 means it can take \
   work.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"queue\":{\"type\":\"string\",\"enum\":[\"jetstream\"],\"description\":\"The \
   queue it \
   holds.\"}},\"required\":[\"status\",\"queue\"],\"additionalProperties\":false},\"DurabilityEvidence\":{\"type\":\"string\",\"enum\":[\"acknowledged\",\"probe-confirmed\",\"probe-refused\",\"probe-unreachable\"],\"description\":\"How \
   a job's annotations were established as durable \226\128\148 the \
   OBSERVATION, never a conclusion drawn from it. 'acknowledged': the event \
   log confirmed the batch (mark:commit-ok). 'probe-confirmed': the \
   acknowledgement was lost and a later read found the batch's last annotation \
   present \226\128\148 true, but a weaker claim than an ack, since it rests \
   on the log appending a batch in order and stopping at the first failure. \
   'probe-refused': the read returned a failure reply; note this does NOT \
   assert the annotations are absent, because a read that failed for its own \
   reasons answers on the same channel. 'probe-unreachable': no answer came at \
   all, so nothing was established either way. ABSENT means the question never \
   arose \226\128\148 a job that committed no annotations. Never defaulted: a \
   manufactured value here is a claim nobody made, in a log nobody can \
   rewrite.\"},\"EmbeddingConfig\":{\"description\":\"The embedding provider a \
   service asks for vectors, and what that kind of provider needs to be asked: \
   one of the providers `xynolog-vectors` has, told apart by `type`. Two \
   services that share an index name the same provider and the same model: a \
   vector is compared only with vectors of the model that made it. A secret is \
   never a value here: a provider's key is named by the environment variable \
   that holds \
   it.\",\"oneOf\":[{\"$ref\":\"#/definitions/OllamaEmbeddingConfig\"},{\"$ref\":\"#/definitions/VoyageEmbeddingConfig\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"ollama\":\"#/definitions/OllamaEmbeddingConfig\",\"voyage\":\"#/definitions/VoyageEmbeddingConfig\"}}},\"Engine\":{\"type\":\"object\",\"description\":\"An \
   engine: an inference provider and a model, which software does a job or an \
   actor's step with. An engine is not a principal: the principal that used \
   one names it on each write it produced with it (`generator`). A person who \
   does a job uses \
   none.\",\"properties\":{\"provider\":{\"$ref\":\"#/definitions/InferenceProvider\"},\"model\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   model identifier, as the provider names \
   it.\"}},\"required\":[\"provider\",\"model\"],\"additionalProperties\":false},\"EngineEntry\":{\"type\":\"object\",\"description\":\"One \
   of the knowledge base's engines: a provider and a model its Inference \
   document names, and the jobs the document has it used for. An engine is not \
   a principal: whichever worker claims a job does it, under its own account, \
   and names on each write the engine it used, if any. Carries no inference \
   limits: the services that hold the inference credentials report those \
   (InferenceLimitsResult).\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"jobs\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/JobFilter\"},\"description\":\"The \
   jobs the knowledge base's Inference document has this engine used for, as a \
   claim names them. Absent for an engine only Librarian actors \
   ask.\"}},\"required\":[\"engine\"],\"additionalProperties\":false},\"EngineLimits\":{\"type\":\"object\",\"description\":\"The \
   discovered limits of one \
   engine.\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"limits\":{\"$ref\":\"#/definitions/InferenceLimits\"}},\"required\":[\"engine\",\"limits\"],\"additionalProperties\":false},\"EnrichedResourceEvent\":{\"type\":\"object\",\"description\":\"Wire \
   format for persisted events delivered over the bus SSE stream (GET \
   /bus/subscribe). Extends StoredEventResponse with optional enrichment \
   fields the EventStore populates from the materialized view at publish time \
   (persistence \226\134\146 view \226\134\146 enrich \226\134\146 \
   notification). Subscribers read the enrichment fields directly to update \
   local caches without an additional \
   fetch.\",\"allOf\":[{\"$ref\":\"#/definitions/StoredEventResponse\"},{\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/definitions/Annotation\",\"description\":\"Populated \
   for events that mutate an annotation (mark:added, mark:body-updated, \
   mark:removed). Carries the post-materialization annotation as it exists in \
   the view, so subscribers can update local caches in-place without \
   refetching. Absent for events that don't touch \
   annotations.\"}}}]},\"EntityTagChangedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:entity-tag-added and mark:entity-tag-removed domain \
   events\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"EntityTypeAddedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for frame:entity-type-added domain event (system-level, no resourceId \
   \226\128\148 fan-out is \
   global)\",\"properties\":{\"entityType\":{\"type\":\"string\"}},\"required\":[\"entityType\"]},\"EntityTypesProjection\":{\"type\":\"object\",\"description\":\"The \
   knowledge base's entity-type vocabulary: the file \
   `projections/__system__/entitytypes.json` under the state directory, the \
   sum of the `frame:entity-type-added` events. Written as JSON indented by \
   two \
   spaces.\",\"properties\":{\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"uniqueItems\":true,\"description\":\"Every \
   entity type added, each once, \
   sorted.\"}},\"required\":[\"entityTypes\"],\"additionalProperties\":false},\"EphemeralEventId\":{\"type\":\"string\",\"description\":\"`e-<publishId>` \
   \226\128\148 the id of any other frame, given once when the frame is \
   published: the same on every connection that carries it, through every \
   replica, so a copy arriving on two connections (a reconnect overlap) \
   dedups. Never a resumption \
   watermark.\",\"pattern\":\"^e-[^:]+$\"},\"ErrorResponse\":{\"type\":\"object\",\"description\":\"The \
   body of every error the gateway answers, whatever the status and whatever \
   the route \226\128\148 including a path it does not \
   serve.\",\"properties\":{\"error\":{\"type\":\"string\",\"description\":\"What \
   went wrong, in a \
   sentence.\"},\"code\":{\"type\":\"string\",\"description\":\"A \
   machine-readable class, when the route defines \
   one.\"},\"hint\":{\"type\":\"string\",\"description\":\"What the caller can \
   do about it, when there is something to \
   say.\"},\"details\":{}},\"required\":[\"error\"]},\"EventMetadata\":{\"type\":\"object\",\"description\":\"Metadata \
   added at persistence time. Part of every StoredEvent. Integrity is provided \
   by git at the commit level (when gitSync is enabled), not by in-event \
   metadata \
   fields.\",\"properties\":{\"sequenceNumber\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Monotonic \
   position in the event log (ordering \
   authority)\"}},\"required\":[\"sequenceNumber\"]},\"ExtractedText\":{\"description\":\"A \
   successful extraction: the anchored text plus its provenance. The \
   'extracted' member of ExtractionOutcome, the record the anchored-text store \
   holds.\",\"allOf\":[{\"$ref\":\"#/definitions/AnchoredText\"},{\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"extracted\"],\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `method`.\"},\"method\":{\"$ref\":\"#/definitions/ExtractionMethod\",\"description\":\"How \
   the text was \
   extracted.\"},\"pdfClass\":{\"$ref\":\"#/definitions/PdfClass\",\"description\":\"PDF \
   classification, when the source was a \
   PDF.\"},\"ocrConfidence\":{\"$ref\":\"#/definitions/OcrConfidence\",\"description\":\"How \
   well the engine read the pixels, when any of this text came from \
   OCR.\"},\"unreadPages\":{\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"description\":\"1-indexed \
   pages this extraction could not read \226\128\148 present only for \
   partially covered documents (class \
   C).\"}},\"required\":[\"kind\",\"method\"]}]},\"ExtractionDeclined\":{\"type\":\"object\",\"description\":\"A \
   named decline: extraction ran and yielded nothing, by class. A first-class, \
   cacheable outcome \226\128\148 'we ran and there was nothing' costs a full \
   recognition pass to \
   discover.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"declined\"],\"description\":\"Discriminant \
   \226\128\148 both ExtractionOutcome members carry `kind`, single-valued: \
   the category here, the detail in \
   `declined`.\"},\"declined\":{\"$ref\":\"#/definitions/ExtractionDeclinedReason\",\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"}},\"required\":[\"kind\",\"declined\"]},\"ExtractionDeclinedReason\":{\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"],\"description\":\"Why \
   extraction yielded nothing, by \
   class.\"},\"ExtractionMethod\":{\"type\":\"string\",\"enum\":[\"text-passthrough\",\"pdf-text-layer\",\"table\",\"form\",\"ocr\"],\"description\":\"How \
   a text was extracted: a plain text taken as it is, a PDF's text layer read, \
   a grid written as rows, a filled form's values read, or pixels read by \
   OCR.\"},\"ExtractionOutcome\":{\"description\":\"The full outcome of text \
   extraction for one representation \226\128\148 the record the anchored-text \
   store holds and the wire serves. Discriminated on `kind`: 'extracted' \
   \226\128\148 the anchored text with its provenance; 'declined' \226\128\148 \
   a named decline. ocrConfidence is extraction quality for operators, \
   deliberately not anchor \
   confidence.\",\"oneOf\":[{\"$ref\":\"#/definitions/ExtractedText\"},{\"$ref\":\"#/definitions/ExtractionDeclined\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"extracted\":\"#/definitions/ExtractedText\",\"declined\":\"#/definitions/ExtractionDeclined\"}}},\"FailureClass\":{\"type\":\"string\",\"enum\":[\"transient\",\"deterministic\",\"withheld\"],\"description\":\"The \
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
   attempt.\"},\"FileEntry\":{\"type\":\"object\",\"required\":[\"type\",\"name\",\"path\",\"size\",\"mtime\",\"tracked\"],\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"file\"]},\"name\":{\"type\":\"string\",\"description\":\"Entry \
   name (basename)\"},\"path\":{\"type\":\"string\",\"description\":\"Path \
   relative to project \
   root\"},\"size\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"File \
   size in \
   bytes\"},\"mtime\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"Last \
   modified time (ISO \
   8601)\"},\"tracked\":{\"type\":\"boolean\",\"description\":\"True if this \
   file is a tracked resource in the Knowledge \
   Base\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   ID (only when tracked is \
   true)\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types assigned to this resource (only when tracked is \
   true)\"},\"annotationCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Number \
   of annotations on this resource (only when tracked is \
   true)\"},\"creator\":{\"type\":\"string\",\"description\":\"DID of the \
   resource's creator \226\128\148 the first of its derived `wasAttributedTo`, \
   the requester as the knowledge base recorded it (only when tracked is \
   true)\"}},\"additionalProperties\":false},\"FollowerFollowing\":{\"type\":\"object\",\"description\":\"How \
   far a follower of the record has followed it, as every follower says it at \
   its health port (WEAVER.md \194\167 Health, SMELTER.md \194\167 \
   Health).\",\"properties\":{\"sweep\":{\"type\":\"string\",\"enum\":[\"pending\",\"running\",\"done\",\"due\"],\"description\":\"The \
   latest sweep's phase: `pending` before its stream first opens, `running`, \
   `done`, or `due` where the record could not be listed and the sweep is \
   tried \
   again.\"},\"stopped\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources' logs a failed taking has stopped until the next \
   sweep.\"},\"refused\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many events it refused as recorded since it \
   started.\"},\"streamDrops\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many times its stream has dropped since it \
   started.\"}},\"required\":[\"sweep\",\"stopped\",\"refused\",\"streamDrops\"],\"additionalProperties\":false},\"FragmentSelector\":{\"type\":\"object\",\"description\":\"W3C \
   Web Annotation FragmentSelector for media fragment identifiers (RFC 3778 \
   for \
   PDFs)\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"type\":\"string\",\"description\":\"Media \
   fragment identifier (e.g., 'page=1&viewrect=100,200,50,30' for \
   PDF)\",\"examples\":[\"page=1&viewrect=100,200,50,30\"]},\"conformsTo\":{\"type\":\"string\",\"description\":\"URI \
   identifying the fragment syntax \
   specification\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\"]}},\"required\":[\"type\",\"value\"]},\"FrameAddEntityTypeCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to add a new entity type to the KB's vocabulary. Carried on the \
   `frame:add-entity-type` channel \226\128\148 Frame is the schema-layer flow \
   that owns vocabulary \
   writes.\",\"properties\":{\"tag\":{\"type\":\"string\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}},\"required\":[\"tag\"]},\"FrameAddTagSchemaCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to register a tag schema with the KB's runtime registry. Carried on \
   the `frame:add-tag-schema` channel \226\128\148 Frame is the schema-layer \
   flow that owns vocabulary writes. Most-recent registration of a given \
   `schema.id` wins; the projection reflects the latest content. Identical \
   re-registrations are silent; differing content overwrites and logs a \
   warning.\",\"properties\":{\"schema\":{\"$ref\":\"#/definitions/TagSchema\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}},\"required\":[\"schema\"]},\"GatewayConfig\":{\"type\":\"object\",\"description\":\"Everything \
   the gateway reads at boot: nothing in it is defaulted by the gateway. The \
   launcher writes it for the gateway it starts \226\128\148 from the \
   knowledge base's committed identity and its stack documents \226\128\148 \
   and a gateway started any other way is given the same document at the path \
   its `--config` flag names (the image passes `/etc/xynolog/gateway.json`). \
   Started without `--config`, or with a path that names no file, the gateway \
   refuses to start and says which. Secrets are never values here: a field \
   that needs one names the environment variable holding it. The gateway's \
   other inputs are the environment variables \
   specs/src/service-environment/variables.json lists for it, and the ones \
   this document names. A document that does not validate is refused at boot \
   \226\128\148 the gateway exits without serving \226\128\148 and the refusal \
   names each failing field by its JSON \
   pointer.\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port the gateway listens on, on every address the host has: IPv4 and \
   IPv6.\"},\"publicUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   URL clients reach this gateway at: the `servers` entry of the OpenAPI \
   document it \
   serves.\"},\"identity\":{\"type\":\"object\",\"description\":\"The issuer \
   this knowledge base \
   trusts.\",\"properties\":{\"issuer\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   issuer URL, exactly as tokens carry it in \
   `iss`.\"},\"subjectClaim\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   claim a person's DID is built from: `did:web:<domain>:users:<its \
   value>`.\"}},\"required\":[\"issuer\",\"subjectClaim\"],\"additionalProperties\":false},\"archivist\":{\"$ref\":\"#/definitions/ServiceAddress\",\"description\":\"Where \
   the Archivist \
   listens.\"},\"signal\":{\"type\":\"object\",\"description\":\"The signal \
   plane: `in-process`, one gateway on its own fabric; or `nats`, the fabric \
   every replica on one broker shares, which requires `servers` and a broker \
   with \
   JetStream.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"in-process\",\"nats\"]},\"servers\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   broker's address (`host:port`, or several, comma-separated). Required for \
   `nats`.\"},\"userEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding the broker user, when the broker requires \
   one.\"},\"passwordEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding the broker password, when the broker requires \
   one.\"}},\"required\":[\"type\"],\"additionalProperties\":false},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"},\"capacity\":{\"type\":\"object\",\"description\":\"What \
   this gateway process can hold, from the memory its deployment gives it. \
   `queuedBytes`: the bytes queued for all its streams together; at it, a new \
   stream is refused with 503 (`AtCapacity`, code `capacity`) until the queues \
   drain \226\128\148 each stream's own bound is \
   `x-xynolog-limits.pendingWriteBytes`. `connections`: the connections it \
   holds open at once; one past it is closed unanswered. The launcher derives \
   both from the memory it gives the gateway's \
   container.\",\"properties\":{\"queuedBytes\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"connections\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"queuedBytes\",\"connections\"],\"additionalProperties\":false}},\"required\":[\"kb\",\"port\",\"publicUrl\",\"identity\",\"archivist\",\"signal\",\"logLevel\",\"logFormat\",\"capacity\"],\"additionalProperties\":false},\"GatherAnnotationComplete\":{\"type\":\"object\",\"description\":\"Completion \
   payload emitted on the gather:annotation-complete bus channel when \
   annotation context gathering \
   finishes.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation whose context was \
   gathered\"},\"response\":{\"$ref\":\"#/definitions/GatheredContext\",\"description\":\"The \
   gathered annotation context (unified GatheredContext, \
   focus.kind:'annotation')\"}},\"required\":[\"annotationId\",\"response\"]},\"GatherAnnotationOptions\":{\"type\":\"object\",\"description\":\"Optional \
   configuration for an annotation-focus gather, which windows text around a \
   mark. Distinct from the resource-focus options (depth / maxResources / \
   includeContent / includeSummary), which traverse the resource \
   graph.\",\"properties\":{\"includeSourceContext\":{\"type\":\"boolean\",\"default\":true,\"description\":\"Whether \
   to include source context in the gathered \
   result\"},\"includeTargetContext\":{\"type\":\"boolean\",\"default\":true,\"description\":\"Whether \
   to include target context in the gathered \
   result\"},\"contextWindow\":{\"type\":\"integer\",\"minimum\":100,\"maximum\":5000,\"default\":1000,\"description\":\"How \
   much of the text on each side of the annotation to include, counted in \
   Unicode code \
   points\"}}},\"GatherAnnotationRequest\":{\"type\":\"object\",\"description\":\"Request \
   payload sent on the gather:requested bus channel to gather context for an \
   annotation.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Branded \
   AnnotationId of the annotation to gather context \
   for\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource the annotation belongs \
   to\"},\"options\":{\"$ref\":\"#/definitions/GatherAnnotationOptions\"}},\"required\":[\"annotationId\",\"resourceId\"]},\"GatherFailed\":{\"description\":\"The \
   payload of `gather:failed`: a CommandError that names the annotation whose \
   context could not be \
   gathered.\",\"allOf\":[{\"$ref\":\"#/definitions/CommandError\"},{\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   annotation the gather was asked \
   for.\"}},\"required\":[\"annotationId\"]}]},\"GatherReferencedByRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the annotations elsewhere that refer to a resource. The Librarian \
   answers from the \
   graph.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\",\"description\":\"The \
   one motivation the annotations answered have. Every annotation that refers \
   to the resource is answered where none is \
   stated.\"}},\"required\":[\"resourceId\"]},\"GatherReferencedByResult\":{\"type\":\"object\",\"description\":\"The \
   annotations elsewhere that refer to a \
   resource\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/GetReferencedByResponse\"}},\"required\":[\"response\"]},\"GatherResourceComplete\":{\"type\":\"object\",\"description\":\"Completion \
   payload emitted on the gather:resource-complete bus channel when resource \
   context gathering \
   finishes.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource whose context was \
   gathered\"},\"response\":{\"$ref\":\"#/definitions/GatheredContext\",\"description\":\"The \
   gathered resource context (unified GatheredContext, \
   focus.kind:'resource')\"}},\"required\":[\"resourceId\",\"response\"]},\"GatherResourceFailed\":{\"description\":\"The \
   payload of `gather:resource-failed`: a CommandError that names the resource \
   whose context could not be \
   gathered.\",\"allOf\":[{\"$ref\":\"#/definitions/CommandError\"},{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the gather was asked \
   for.\"}},\"required\":[\"resourceId\"]}]},\"GatherResourceRequest\":{\"type\":\"object\",\"description\":\"Request \
   payload sent on the gather:resource-requested bus channel to gather context \
   for a \
   resource.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Branded \
   ResourceId of the resource to gather context \
   for\"},\"options\":{\"$ref\":\"#/definitions/GatherResourceRequestOptions\"}},\"required\":[\"resourceId\",\"options\"]},\"GatherResourceRequestOptions\":{\"type\":\"object\",\"properties\":{\"depth\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":3,\"description\":\"How \
   many links out from the resource the knowledge graph reaches, nearest \
   first: 1 is what the resource links to and what cites it, and each further \
   link out adds what those link to and what cites \
   them\"},\"maxResources\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":200,\"description\":\"Maximum \
   number of related resources to \
   include\"},\"includeContent\":{\"type\":\"boolean\",\"description\":\"Whether \
   to include resource content in the gathered \
   result\"},\"includeSummary\":{\"type\":\"boolean\",\"description\":\"Whether \
   to include resource summaries in the gathered \
   result\"},\"excludeEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types to exclude from the semantic recall built into this context \
   (caller-supplied; e.g. a chat consumer passes ['Question'] so prior \
   questions never ground answer generation). Optional; default \
   none.\"}},\"required\":[\"depth\",\"maxResources\",\"includeContent\",\"includeSummary\"],\"description\":\"Gathering \
   configuration\"},\"GatherSummaryRequest\":{\"type\":\"object\",\"description\":\"Request \
   to generate an AI summary of an \
   annotation\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"annotationId\",\"resourceId\"]},\"GatheredContext\":{\"type\":\"object\",\"description\":\"Context \
   gathered for a gather.* call \226\128\148 consumed by yield.* (generation) \
   and the matcher. A shared base (graph, semanticContext, metadata, \
   inferredRelationshipSummary) plus a discriminated `focus` that names the \
   anchor: an annotation or a whole \
   resource.\",\"properties\":{\"focus\":{\"description\":\"The gather anchor. \
   Discriminated on \
   `kind`.\",\"oneOf\":[{\"type\":\"object\",\"description\":\"Annotation-anchored \
   focus.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"annotation\":{\"$ref\":\"#/definitions/Annotation\",\"description\":\"The \
   annotation this context was gathered \
   for\"},\"sourceResource\":{\"$ref\":\"#/definitions/ResourceDescriptor\",\"description\":\"The \
   resource containing the \
   annotation\"},\"selected\":{\"type\":\"object\",\"description\":\"Text \
   context around the annotation \
   target\",\"properties\":{\"before\":{\"type\":\"string\",\"description\":\"Text \
   appearing before the selected \
   passage\"},\"text\":{\"type\":\"string\",\"description\":\"The selected \
   text passage (the annotation \
   target)\"},\"after\":{\"type\":\"string\",\"description\":\"Text appearing \
   after the selected \
   passage\"}},\"required\":[\"text\"]},\"userHint\":{\"type\":\"string\",\"description\":\"User-provided \
   hint to supplement or replace the selected text for search and \
   generation\"},\"targetResource\":{\"$ref\":\"#/definitions/ResourceDescriptor\",\"description\":\"The \
   resource the annotation links to, if it is a resolved reference. Dormant \
   capability \226\128\148 produced/exposed but not yet \
   consumed.\"},\"targetContext\":{\"type\":\"object\",\"description\":\"Context \
   about the annotation's link target. Dormant \226\128\148 produced/exposed \
   but not yet \
   consumed.\",\"properties\":{\"content\":{\"type\":\"string\"},\"summary\":{\"type\":\"string\"}},\"required\":[\"content\"]}},\"required\":[\"kind\",\"annotation\",\"sourceResource\"]},{\"type\":\"object\",\"description\":\"Whole-resource \
   focus.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\",\"description\":\"The \
   resource this context was gathered \
   for\"},\"summary\":{\"type\":\"string\"},\"suggestedReferences\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"content\":{\"type\":\"object\",\"description\":\"Resource \
   content (included when \
   requested)\",\"properties\":{\"main\":{\"type\":\"string\",\"description\":\"Content \
   of the focal \
   resource\"},\"related\":{\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"description\":\"Map \
   of related resource IDs to their \
   content\"}}}},\"required\":[\"kind\",\"resource\"]}]},\"graph\":{\"$ref\":\"#/definitions/KnowledgeGraph\",\"description\":\"Knowledge \
   graph backbone \226\128\148 resources AND annotations as typed nodes. The \
   flattened views (connections, citedBy, siblings) are derived from \
   this.\"},\"semanticContext\":{\"type\":\"object\",\"description\":\"Semantically \
   similar passages from across the knowledge base, found via vector \
   search\",\"properties\":{\"similar\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/SemanticMatch\"},\"description\":\"Passages \
   ranked by cosine similarity to the focal \
   text\"},\"excludedEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types excluded from this recall \226\128\148 a record of how `similar` was \
   filtered (e.g. ['Question'] so answer-generation never surfaces prior \
   questions). Absent when no exclusion was \
   applied.\"}},\"required\":[\"similar\"]},\"metadata\":{\"type\":\"object\",\"description\":\"Context \
   metadata about the focal anchor and its \
   source\",\"properties\":{\"resourceType\":{\"type\":\"string\",\"description\":\"Type \
   of source resource (e.g., 'document', 'image', \
   'video')\"},\"language\":{\"type\":\"string\",\"description\":\"BCP 47 \
   language tag of source \
   content\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types associated with the focal \
   anchor\"},\"entityTypeFrequencies\":{\"type\":\"object\",\"description\":\"Global \
   frequency counts for entity types (for IDF-like weighting). A KB-wide \
   statistic, not a neighborhood property \226\128\148 kept here rather than \
   on the \
   graph.\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}}}},\"inferredRelationshipSummary\":{\"type\":\"string\",\"description\":\"LLM-generated \
   summary of the focal anchor's relationships in the knowledge \
   graph\"}},\"required\":[\"focus\",\"graph\",\"metadata\"]},\"GenerationJobParams\":{\"description\":\"The \
   parameters of a `yield` job: what it is asked to make \
   (GenerationJobRequest) and the gathered context it is made from. The job's \
   resource is derived from `context.focus` by the dispatcher (resource focus \
   \226\134\146 focus.resource; annotation focus \226\134\146 \
   focus.sourceResource, with the worker binding to focus.annotation), and the \
   dispatcher refuses a parameter this schema does not \
   name.\",\"allOf\":[{\"$ref\":\"#/definitions/GenerationJobRequest\"},{\"type\":\"object\",\"properties\":{\"context\":{\"$ref\":\"#/definitions/GatheredContext\",\"description\":\"The \
   gathered context that grounds the generation. Its `focus` names the anchor: \
   the DISPATCHER derives the job's resourceId from it (resource focus \
   \226\134\146 focus.resource; annotation focus \226\134\146 \
   focus.sourceResource, with the worker auto-binding to focus.annotation) and \
   REJECTS a caller-supplied id \226\128\148 the context is authoritative. \
   Under `cite`, the ids its embedding carries are the only valid citation \
   targets.\"}},\"required\":[\"context\"]}]},\"GenerationJobRequest\":{\"type\":\"object\",\"description\":\"What \
   a `yield` job is asked to make: every parameter of GenerationJobParams but \
   its `context`, the input the resource is made from. It is what an \
   announcement of the job \
   carries.\",\"properties\":{\"title\":{\"type\":\"string\",\"description\":\"Title \
   of the generated resource. Not empty: the gateway refuses a `job:create` \
   whose title \
   is.\",\"minLength\":1},\"storageUri\":{\"type\":\"string\",\"description\":\"Storage \
   URI for the generated resource's content \226\128\148 AUTHORITATIVE: the \
   worker writes exactly here and never derives a location from the title. Not \
   empty, and there is no fallback: the gateway refuses a `job:create` whose \
   storageUri \
   is.\",\"minLength\":1},\"prompt\":{\"type\":\"string\",\"description\":\"Refining \
   instruction, composed with `task` (task = what, prompt = \
   how).\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity-type \
   tags to stamp on the synthesized resource. Used both as a prompt bias for \
   the generation worker and as the `entityTypes` set on the resulting \
   resource.\"},\"language\":{\"type\":\"string\",\"description\":\"Annotation/resource \
   body locale \226\128\148 language the generated resource is written in \
   (typically the user's UI locale). \
   BCP-47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"Source-resource \
   locale \226\128\148 language of the resource being referenced, used in the \
   prompt so the LLM understands embedded source-context snippets when source \
   \226\137\160 target language. \
   BCP-47.\"},\"temperature\":{\"type\":\"number\",\"description\":\"Sampling \
   temperature forwarded to the \
   model.\"},\"maxTokens\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Output \
   token budget forwarded to the model. Length never determines \
   structure.\"},\"outputMediaType\":{\"$ref\":\"#/definitions/SupportedMediaType\",\"description\":\"Requested \
   media type of the generated resource's content. Default `text/markdown` at \
   the worker, which validates it against its supported output set and FAILS \
   the job for anything it can't write \226\128\148 not a silent \
   fallback.\"},\"task\":{\"type\":\"string\",\"description\":\"What the model \
   is asked to produce \226\128\148 the prompt's framing verb. Canonical \
   values ('resource', 'answer', 'summary') map to the worker's tested \
   framings; any other string is used VERBATIM as the framing instruction \
   (loud degrade: the worker warns, never silently falls back). Unset \
   \226\135\146 'resource' (article \
   framing).\"},\"structure\":{\"type\":\"string\",\"description\":\"How the \
   output is internally segmented \226\128\148 shape for text-bearing media, \
   subordinate to `outputMediaType` (never its peer). Canonical values: \
   'prose' (flowing paragraphs), 'sections' (titled sections + title), 'chat' \
   (speaker-labeled turns); any other string becomes a freeform \\\"organize \
   as: \226\128\166\\\" directive (loud degrade). Unset \226\135\146 NO \
   structure directive at all \226\128\148 the task framing and the model \
   determine shape.\"},\"cite\":{\"type\":\"boolean\",\"description\":\"Ask \
   the model to cite its sources, by the ids the gathered context labels its \
   passages with. The model wraps the words a source supports as `[[<id>: \
   <claim>]]`, the ids of several sources separated by commas; a bare \
   `[[<id>]]` is replaced by the source's name. The worker checks every id \
   against the gathered context (an id it did not show is dropped, with a \
   warning), takes every token out of the stored content, and mints a W3C \
   linking annotation on the new resource over exactly the words each token \
   cites.\"}},\"required\":[\"title\",\"storageUri\"]},\"GetAnnotationHistoryResponse\":{\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/AttributedEvent\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"events\",\"total\",\"annotationId\",\"resourceId\"]},\"GetAnnotationResponse\":{\"type\":\"object\",\"properties\":{\"annotation\":{\"$ref\":\"#/definitions/Annotation\"},\"resource\":{\"anyOf\":[{\"$ref\":\"#/definitions/ResourceDescriptor\"},{\"type\":\"null\"}]},\"resolvedResource\":{\"anyOf\":[{\"$ref\":\"#/definitions/ResourceDescriptor\"},{\"type\":\"null\"}]}},\"required\":[\"annotation\",\"resource\",\"resolvedResource\"]},\"GetAnnotationsResponse\":{\"type\":\"object\",\"properties\":{\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Annotation\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Total \
   number of \
   annotations\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\",\"description\":\"Motivation \
   filter applied (if \
   any)\"}},\"required\":[\"annotations\",\"total\"]},\"GetEntityTypesResponse\":{\"type\":\"object\",\"properties\":{\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"entityTypes\"]},\"GetEventsResponse\":{\"type\":\"object\",\"properties\":{\"events\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/AttributedEvent\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"events\",\"total\",\"resourceId\"]},\"GetReferencedByResponse\":{\"type\":\"object\",\"properties\":{\"referencedBy\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/GetReferencedByResponseReferencedByItem\"}}},\"required\":[\"referencedBy\"]},\"GetReferencedByResponseReferencedByItem\":{\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Reference \
   annotation \
   ID\"},\"resourceName\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Name \
   of the resource containing the reference. Absent where no description of \
   that resource is held, and where its name is \
   empty.\"},\"target\":{\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"ID \
   of resource containing the \
   reference\"},\"selector\":{\"type\":\"object\",\"properties\":{\"exact\":{\"type\":\"string\",\"description\":\"The \
   selected text that references this \
   resource\"}},\"required\":[\"exact\"]}},\"required\":[\"source\",\"selector\"]}},\"required\":[\"id\",\"target\"]},\"GetResourceByTokenResponse\":{\"type\":\"object\",\"properties\":{\"sourceResource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"},\"expiresAt\":{\"type\":\"string\",\"description\":\"ISO \
   8601 timestamp when token \
   expires\"}},\"required\":[\"sourceResource\",\"expiresAt\"]},\"GetResourceResponse\":{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"},\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Annotation\"},\"description\":\"All \
   annotations for the resource (highlights, references, assessments, \
   etc.)\"}},\"required\":[\"resource\",\"annotations\"]},\"GetTagSchemasResponse\":{\"type\":\"object\",\"properties\":{\"tagSchemas\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/TagSchema\"}}},\"required\":[\"tagSchemas\"]},\"GraphAnnotationNode\":{\"type\":\"object\",\"description\":\"An \
   annotation's graph presence. The node IS the annotation, so the full W3C \
   object is required \226\128\148 selectors and body included, which is what \
   lets a client place context annotations without a second fetch. Citations \
   ride here too: an inbound reference is its linking annotation, anchored by \
   an `annotation-of` edge to the resource it lives on and a `cites` edge to \
   the focal \
   resource.\",\"properties\":{\"id\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   AnnotationId \226\128\148 the same value as \
   annotation.id\"},\"type\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"label\":{\"type\":\"string\",\"description\":\"The \
   annotation's motivation, as a display \
   label\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types carried by the \
   annotation\"},\"annotation\":{\"$ref\":\"#/definitions/Annotation\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\",\"annotation\"]},\"GraphConfig\":{\"description\":\"The \
   graph database a service writes or reads, and what that kind of database \
   needs to be reached: one of the kinds `xynolog-graph` has a store for, told \
   apart by `type`. A secret is never a value here: a database's password is \
   named by the environment variable that holds \
   it.\",\"oneOf\":[{\"$ref\":\"#/definitions/Neo4jGraphConfig\"},{\"$ref\":\"#/definitions/JanusGraphConfig\"},{\"$ref\":\"#/definitions/NeptuneGraphConfig\"},{\"$ref\":\"#/definitions/MemoryGraphConfig\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"neo4j\":\"#/definitions/Neo4jGraphConfig\",\"janusgraph\":\"#/definitions/JanusGraphConfig\",\"neptune\":\"#/definitions/NeptuneGraphConfig\",\"memory\":\"#/definitions/MemoryGraphConfig\"}}},\"GraphResourceNode\":{\"type\":\"object\",\"description\":\"A \
   resource's presence in the gathered knowledge \
   graph.\",\"properties\":{\"id\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource's \
   ResourceId\"},\"type\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"label\":{\"type\":\"string\",\"description\":\"The \
   resource's display name \226\128\148 its raw id when the resource's view \
   was missing at build \
   time\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types on the \
   resource\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\"]},\"HealthResponse\":{\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\"},\"message\":{\"type\":\"string\"},\"version\":{\"type\":\"string\"},\"timestamp\":{\"type\":\"string\"}},\"required\":[\"status\",\"message\",\"version\",\"timestamp\"],\"description\":\"Liveness: \
   the process is up and serving. It asks nothing of the Archivist or the \
   broker \226\128\148 a gateway that cannot reach them refuses to start, so \
   one that answers here got past both at \
   boot.\"},\"HighlightingJobParams\":{\"type\":\"object\",\"description\":\"What \
   a highlighting job takes: passages of the resource worth a reader's \
   attention are marked, with no text of the job's \
   own.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"highlighting\"]},\"instructions\":{\"type\":\"string\",\"description\":\"What \
   to look for, in the caller's words. Added to the \
   prompt.\"},\"density\":{\"type\":\"number\",\"description\":\"How many \
   annotations to aim for per 2000 words of the \
   resource.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"HttpEndpoint\":{\"type\":\"object\",\"description\":\"A \
   knowledge base reached through its gateway, over HTTP. The gateway's origin \
   is the protocol, the host in lowercase and the port; a host that is not a \
   host's name is refused before it is put into a URL \
   (specs/src/session/gateway-url-cases.json).\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"http\"],\"description\":\"Discriminant: \
   the endpoint is a gateway reached over \
   HTTP.\"},\"host\":{\"type\":\"string\",\"description\":\"The gateway's \
   host, as a person or a discovery document gave \
   it.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   gateway's \
   port.\"},\"protocol\":{\"type\":\"string\",\"enum\":[\"http\",\"https\"],\"description\":\"What \
   the gateway is reached \
   over.\"}},\"required\":[\"kind\",\"host\",\"port\",\"protocol\"]},\"InferenceLimits\":{\"type\":\"object\",\"description\":\"A \
   provider's actual ceilings for a model, discovered from the provider itself \
   (Anthropic Models API; Ollama /api/show) \226\128\148 never hand-maintained \
   constants. Semantics differ by provider shape: Anthropic reports maximum \
   input tokens in contextTokens with a separate output ceiling in \
   maxOutputTokens; Ollama reports the shared input+output window and mirrors \
   it into both fields (there is no separate output ceiling), so \
   maxOutputTokens === contextTokens signals a shared \
   window.\",\"properties\":{\"contextTokens\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   context window in tokens. Anthropic: maximum input tokens (output has its \
   own ceiling). Ollama: the shared input+output \
   window.\"},\"maxOutputTokens\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Maximum \
   output tokens per generation. Equal to contextTokens when the provider has \
   a single shared \
   window.\"},\"acceptsTemperature\":{\"type\":\"boolean\",\"description\":\"Whether \
   this engine accepts a caller-supplied sampling temperature, measured \
   against the provider (Anthropic: an active probe at discovery, because some \
   models reject the parameter outright and the Models API does not say; \
   Ollama: always true). Consumers treat only an explicit false as 'hide \
   temperature controls' \226\128\148 absence means no \
   claim.\"}},\"required\":[\"contextTokens\",\"maxOutputTokens\"]},\"InferenceLimitsRequest\":{\"type\":\"object\",\"description\":\"Request \
   for the inference limits of the engines one service holds a client for. \
   Answered on job:limits-requested by the worker, and on \
   gather:limits-requested and match:limits-requested by the librarian: each \
   service that holds an inference credential reports for its own engines, so \
   no other service needs \
   one.\",\"properties\":{}},\"InferenceLimitsResult\":{\"type\":\"object\",\"description\":\"The \
   inference limits one service discovered for the engines it holds a client \
   for. An engine whose discovery is currently unavailable is \
   absent.\",\"properties\":{\"response\":{\"type\":\"object\",\"properties\":{\"limits\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/EngineLimits\"}}},\"required\":[\"limits\"]}},\"required\":[\"response\"]},\"InferenceProvider\":{\"type\":\"string\",\"description\":\"The \
   inference provider: who serves the model. `anthropic`, `google`, `openai` \
   and `together` are those companies' own APIs. `llamacpp`, `ollama` and \
   `vllm` are servers a deployment runs or reaches, each named for the \
   server's \
   software.\",\"enum\":[\"anthropic\",\"google\",\"llamacpp\",\"ollama\",\"openai\",\"together\",\"vllm\"]},\"JanusGraphConfig\":{\"type\":\"object\",\"description\":\"A \
   graph kept in a JanusGraph server, asked in Gremlin. No service has been \
   run against \
   one.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"janusgraph\"]},\"host\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   server's \
   host.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port its Gremlin endpoint listens \
   on.\"}},\"required\":[\"type\",\"host\",\"port\"],\"additionalProperties\":false},\"Job\":{\"description\":\"A \
   job as the dispatcher holds it. Its `status` decides which timestamps and \
   outcome fields it carries. It is what a claim returns (`job:claimed`, \
   always `running`) and what the queue stores, inside a \
   JobRecord.\",\"oneOf\":[{\"$ref\":\"#/definitions/JobPending\"},{\"$ref\":\"#/definitions/JobRunning\"},{\"$ref\":\"#/definitions/JobComplete\"},{\"$ref\":\"#/definitions/JobFailed\"},{\"$ref\":\"#/definitions/JobCancelled\"}],\"discriminator\":{\"propertyName\":\"status\",\"mapping\":{\"pending\":\"#/definitions/JobPending\",\"running\":\"#/definitions/JobRunning\",\"complete\":\"#/definitions/JobComplete\",\"failed\":\"#/definitions/JobFailed\",\"cancelled\":\"#/definitions/JobCancelled\"}}},\"JobAssignCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command the dispatcher emits, under its own service identity, immediately \
   after it accepts a job:claim \226\128\148 the correlated job:claimed reply \
   is unchanged. The Stower persists it as job:assigned. It is the one fact \
   only the dispatcher can vouch for: which holder took which job, and who \
   requested it. A later write citing `jobId` is checked against the holder \
   and its `creator` derived from the requester by reading the resource's own \
   log, with nothing outside the \
   record.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   dispatcher's service DID, injected by the /bus/emit gateway. Clients do not \
   set \
   this.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   job's resource \226\128\148 for a generation, the source it generates from. \
   The assignment is persisted on this resource's \
   log.\"},\"holder\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the claimant whose claim was accepted \226\128\148 the `_userId` the \
   gateway stamped on the job:claim, restated by the \
   dispatcher.\"},\"requester\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the emitter of the job:create that produced this job \226\128\148 the \
   `_userId` the gateway stamped on that create, restated by the \
   dispatcher.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"holder\",\"requester\"]},\"JobAssignedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for job:assigned \226\128\148 the dispatcher's own record that it accepted \
   a claim. Emitted by the dispatcher under its service identity after a \
   successful job:claim (the correlated job:claimed reply is unchanged). This \
   is the one fact only the dispatcher can vouch for: which holder took which \
   job, and who requested it. The Stower persists it beside job:started so \
   that a write citing `jobId` can be checked against the holder and its \
   `creator` derived from the requester with no read outside the event \
   log.\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   job's resource \226\128\148 for a generation, the source it generates from. \
   Job events are scoped \
   here.\"},\"holder\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the emitter whose claim the dispatcher accepted. The bus stamped it on \
   the job:claim as `_userId`; the dispatcher restates it here under its own \
   identity.\"},\"requester\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the emitter of the job:create that produced this job. The dispatcher \
   restates the `_userId` the gateway stamped on that \
   create.\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"holder\",\"requester\"]},\"JobCancelCommand\":{\"type\":\"object\",\"description\":\"A \
   worker's settling of a running job it holds whose work it has stopped for a \
   cancellation \226\128\148 the queue moves the job to cancelled/. Distinct \
   from JobCancelRequest (the client\226\134\146worker REQUEST to stop): this \
   is the worker announcing it did, so the running job is never yanked to \
   cancelled/ out from under a live worker (the roach-motel \
   race).\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI route cancellation \
   feedback to a specific \
   annotation.\"},\"completedUnits\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   units the worker had finished when it stopped. Recorded on the cancelled \
   job's metadata so the work already done stays \
   visible.\"},\"unitCursors\":{\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/UnitCursor\"},\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"JobCancelRequest\":{\"type\":\"object\",\"description\":\"Request \
   to cancel one job, named by its id. A pending job is cancelled immediately \
   by the dispatcher. A running job is cancelled only by the worker that holds \
   it: the worker stops its work and settles the job with `job:cancel` \
   (JobCancelCommand). The queue is never made to yank a running job out from \
   under a live \
   worker.\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"}},\"required\":[\"jobId\"]},\"JobCancelResult\":{\"type\":\"object\",\"description\":\"What \
   a cancel did, in the `response` of `job:cancel-ok`: whether the queue acted \
   on the job it named. A pending job is cancelled outright; a running one is \
   left to its worker, so for it true means accepted, not \
   stopped.\",\"properties\":{\"cancelled\":{\"type\":\"boolean\",\"description\":\"True \
   when the queue acted on the job; false when the job is unknown or already \
   over.\"}},\"required\":[\"cancelled\"]},\"JobCancelled\":{\"type\":\"object\",\"description\":\"A \
   job cancelled before it \
   concluded.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"cancelled\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"},\"startedAt\":{\"type\":\"string\",\"description\":\"When \
   its claim was made; absent when it was cancelled while \
   pending.\"},\"completedAt\":{\"type\":\"string\",\"description\":\"When it \
   was \
   cancelled.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\"],\"additionalProperties\":false},\"JobCheckpointCommand\":{\"type\":\"object\",\"description\":\"Command \
   to persist a running job's completed-unit checkpoint AT unit completion. \
   Distinct from JobFailCommand's checkpoint, which lands only on a clean \
   failure: a worker that dies (crash/OOM/kill) never emits job:fail, so this \
   durable, unthrottled write is what lets the janitor's stale-running \
   recovery resume a dead worker's job rather than redo its finished \
   units.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"completedUnits\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity-type \
   units whose annotations have been fully emitted so far. Unioned into the \
   running job's metadata checkpoint; a retry after recovery skips \
   them.\"},\"unitCursors\":{\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/UnitCursor\"},\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\"}},\"required\":[\"jobId\",\"completedUnits\"]},\"JobClaimCommand\":{\"type\":\"object\",\"description\":\"Claim \
   the NEXT pending job that matches one of `accepts` (atomic: pending \
   \226\134\146 running). A job:queued announcement is a WAKE-UP, not a \
   reservation: the claimed job may differ from the announced one, and two \
   claims after one announcement both succeed on different jobs instead of \
   racing for one. job:claimed carries the claimed job; job:claim-failed \
   reports that nothing matching is \
   pending.\",\"properties\":{\"accepts\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/JobFilter\"},\"minItems\":1,\"description\":\"The \
   jobs this claim takes. A job is handed over when it matches any one of \
   them.\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   claimant's DID, injected by the /bus/emit gateway. Clients do not set this. \
   The dispatcher records it as the holder on \
   job:assigned.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   claimant's capabilities (the token's `roles`), injected by the /bus/emit \
   gateway. Clients do not set this. The dispatcher authorizes the claim by \
   capability \226\128\148 it admits the claim only when this carries the \
   worker role \226\128\148 so a claimant that is not a worker for this \
   knowledge base is refused before the queue is \
   consulted.\"}},\"required\":[\"accepts\"]},\"JobClaimedResult\":{\"type\":\"object\",\"description\":\"The \
   reply to a successful `job:claim`: the claimed job, now running under the \
   claimant.\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/JobRunning\"}},\"required\":[\"response\"],\"additionalProperties\":false},\"JobComplete\":{\"type\":\"object\",\"description\":\"A \
   job its worker \
   completed.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"complete\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"},\"startedAt\":{\"type\":\"string\",\"description\":\"When \
   the claim that completed it was \
   made.\"},\"completedAt\":{\"type\":\"string\",\"description\":\"When it \
   completed.\"},\"result\":{\"$ref\":\"#/definitions/JobStoredResult\"}},\"required\":[\"status\",\"metadata\",\"params\",\"startedAt\",\"completedAt\",\"result\"],\"additionalProperties\":false},\"JobCompleteCommand\":{\"description\":\"A \
   job's worker says the job is complete. The result it carries is its verb's: \
   a `mark` job's counts or the resource a `yield` job made, or a decline from \
   either. A completion whose result is the other verb's is refused where the \
   command is \
   admitted.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobCompleteCommand\"},{\"$ref\":\"#/definitions/YieldJobCompleteCommand\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/definitions/MarkJobCompleteCommand\",\"yield\":\"#/definitions/YieldJobCompleteCommand\"}}},\"JobCompletedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for job:completed domain \
   event\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job was attached to, when \
   applicable\"},\"totalSteps\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"foundCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"For \
   detection: total entities \
   found\"},\"resultResourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"For \
   generation: ID of generated \
   resource\"},\"annotationUri\":{\"type\":\"string\",\"description\":\"For \
   generation: URI of annotation that triggered \
   generation\"},\"result\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"Full \
   result object for \
   extensibility\"},\"durability\":{\"$ref\":\"#/definitions/DurabilityEvidence\"}},\"required\":[\"jobId\",\"jobType\"]},\"JobCreateCommand\":{\"description\":\"Create \
   a job. A job description is its `jobType` and enough parameters to be well \
   formed: a `mark` job names its resource and, in its parameters, its \
   motivation; a `yield` job names its \
   context.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobCreateCommand\"},{\"$ref\":\"#/definitions/YieldJobCreateCommand\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/definitions/MarkJobCreateCommand\",\"yield\":\"#/definitions/YieldJobCreateCommand\"}}},\"JobCreatedResult\":{\"type\":\"object\",\"description\":\"Result \
   of a job:create \
   command\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/JobCreatedResultResponse\"}},\"required\":[\"response\"]},\"JobCreatedResultResponse\":{\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"}},\"required\":[\"jobId\"]},\"JobDeclined\":{\"type\":\"object\",\"description\":\"Result \
   of a job that completed without doing its work because the resource could \
   not be read. Distinct from a failure: nothing went wrong, there was simply \
   no text to work with \226\128\148 an encrypted or damaged PDF, a scan whose \
   text could not be recognized, or a document that yielded nothing. The \
   reasons are the extraction vocabulary the Smelter reports on \
   `smelt:settled`, MINUS `no-extractor`: a media type that can never yield \
   text (a zip, an image) is a bad request rather than a decline, so a worker \
   asked to detect over one throws and the job reports `job:fail`. Everything \
   here is a resource-specific outcome \226\128\148 the same media type would \
   have succeeded on a different \
   document.\",\"properties\":{\"declined\":{\"type\":\"boolean\",\"enum\":[true],\"description\":\"Always \
   true. It is what tells a decline from the result of a job that did its \
   work, which never carries \
   it.\"},\"reason\":{\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\",\"empty\"],\"description\":\"Why \
   the resource could not be read. A CODE, not a sentence: the client owns the \
   wording, so a browser renders it in the user's language and the CLI renders \
   English terminal copy from the same value. A prose `message` composed \
   server-side would be English \
   everywhere.\"}},\"required\":[\"declined\",\"reason\"],\"additionalProperties\":false},\"JobFailCommand\":{\"type\":\"object\",\"description\":\"Command \
   to mark a job as \
   failed\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI route failure \
   feedback (error toast, revert state) to a specific \
   annotation.\"},\"error\":{\"type\":\"string\"},\"completedUnits\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity-type \
   units whose annotations were fully emitted before this failure \
   (checkpointed resume). The queue records them on the retried job's \
   metadata; a retried claim skips them so completed work is neither redone \
   nor \
   duplicated.\"},\"unitCursors\":{\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/UnitCursor\"},\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted there \
   \226\128\148 the grain `completedUnits` cannot express. A unit named in \
   `completedUnits` is stated here too, by the cursor it ended at: a later \
   attempt skips it whole and counts it by that cursor. A cursor never says a \
   unit is finished; only `completedUnits` does. Merged monotonically per \
   unit, finished or not: a stale snapshot must never move a cursor \
   backward.\"},\"failureClass\":{\"$ref\":\"#/definitions/FailureClass\"},\"willRetry\":{\"type\":\"boolean\",\"description\":\"Whether \
   the queue will re-queue this job for another attempt. Computed by the \
   worker from the SAME rule the queue applies when it takes the failure \
   (specs/src/jobs/retry-cases.json, which every SDK and the dispatcher run) \
   using the retry budget carried on the claimed record. FALSE (or absent) \
   means this failure is TERMINAL: a client's job-watch stream ends here. TRUE \
   means the work continues on a fresh attempt \226\128\148 the failure is an \
   event, not the end, and a stream that terminated on it would report a \
   recovering run as a failed \
   one.\"},\"durability\":{\"$ref\":\"#/definitions/DurabilityEvidence\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\",\"error\"]},\"JobFailed\":{\"type\":\"object\",\"description\":\"A \
   job that failed and will not be \
   retried.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"failed\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"},\"startedAt\":{\"type\":\"string\",\"description\":\"When \
   the last claim was made; absent when it failed without \
   one.\"},\"completedAt\":{\"type\":\"string\",\"description\":\"When it \
   failed.\"},\"error\":{\"type\":\"string\",\"description\":\"The failure's \
   message.\"},\"failureClass\":{\"$ref\":\"#/definitions/FailureClass\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\",\"error\"],\"additionalProperties\":false},\"JobFailedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for the job:failed domain event \226\128\148 a permanent fact of the \
   resource, not operational state. It carries the judgments the worker \
   COMPUTED, not just its message: at the log they are otherwise \
   unrecoverable, the only remaining witness being a flattened English \
   string.\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job was attached to, when \
   applicable\"},\"error\":{\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/definitions/FailureClass\"},\"willRetry\":{\"type\":\"boolean\",\"description\":\"Whether \
   the worker computed that the queue would re-queue this job (same predicate \
   the queue applies, `willRetryAfter`). Absent means the worker stated \
   nothing. Without it a reader of the log cannot tell a run recovering across \
   several job:failed events from that many dead \
   jobs.\"},\"durability\":{\"$ref\":\"#/definitions/DurabilityEvidence\"}},\"required\":[\"jobId\",\"jobType\",\"error\"]},\"JobFilter\":{\"description\":\"Some \
   jobs, named by fields of the job description: a partial description, at the \
   description's own paths. A job matches when every field stated here equals \
   the job's. A `mark` filter always states its \
   motivation.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobFilter\"},{\"$ref\":\"#/definitions/YieldJobFilter\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/definitions/MarkJobFilter\",\"yield\":\"#/definitions/YieldJobFilter\"}}},\"JobId\":{\"type\":\"string\",\"description\":\"A \
   job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
   `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a URL and \
   one name in a file system, and it is held to that wherever it enters: a \
   gateway refuses a payload that carries anything else. How one is made is no \
   part of the \
   rule.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"JobMetadata\":{\"type\":\"object\",\"description\":\"What \
   the dispatcher records about a job beside its parameters. `completedUnits` \
   and `unitCursors` appear once a worker has checkpointed. `retryCount` \
   counts the times the queue has put the job back to pending after a failure \
   it classes as \
   transient.\",\"properties\":{\"id\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job's id: `job-` followed by a version 4 UUID written as 32 lowercase hex \
   digits, without \
   dashes.\"},\"type\":{\"$ref\":\"#/definitions/JobType\"},\"userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of the principal whose `job:create` created the \
   job.\"},\"created\":{\"type\":\"string\",\"description\":\"When the job was \
   created, as an ISO 8601 \
   timestamp.\"},\"retryCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxRetries\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many transient failures the queue retries: 0 for generation, whose re-run \
   produces different content; 1 for every other \
   type.\"},\"completedUnits\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   units a worker has finished, merged across checkpoints and failures as a \
   set.\"},\"unitCursors\":{\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/definitions/UnitCursor\"},\"description\":\"The \
   furthest each unit begun got, keyed by unit, with what it had counted \
   there. A finished unit keeps its cursor: where it ended, and its final \
   counts.\"}},\"required\":[\"id\",\"type\",\"userId\",\"created\",\"retryCount\",\"maxRetries\"],\"additionalProperties\":false},\"JobParams\":{\"type\":\"object\",\"description\":\"A \
   job's parameters as the Dispatcher holds them: the `params` of its \
   `job:create`, and what the Dispatcher adds. It adds `resourceId`, the \
   resource the job is about: a `mark` job's own, and for a `yield` job the \
   one its context focuses on. For a tagging job it adds `schema`, the tag \
   schema its `schemaId` names, so that whoever holds the job needs no \
   registry. Nothing the caller sent is changed or \
   removed.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"schema\":{\"$ref\":\"#/definitions/TagSchema\",\"description\":\"The \
   tag schema a tagging job's `schemaId` names, as the knowledge base \
   registered it when the job was created. On a tagging job, and on no \
   other.\"}},\"required\":[\"resourceId\"],\"additionalProperties\":true},\"JobPending\":{\"type\":\"object\",\"description\":\"A \
   job waiting for a worker to claim \
   it.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"pending\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"}},\"required\":[\"status\",\"metadata\",\"params\"],\"additionalProperties\":false},\"JobProgress\":{\"type\":\"object\",\"description\":\"Progress \
   report from a running job. The required field is `percentage`; `message` \
   carries the coded phase and the rest are optional job-shape fields. This is \
   the single progress shape for every job type \226\128\148 annotation \
   workers and generation alike. Terminality is signalled on `job:complete` / \
   `job:fail`, not here. A flow that iterates a user-chosen list (entity types \
   for references, categories for tags) reports its position as one \
   `current`/`processed`/`total` triple, the same shape for both, so a client \
   never needs to know which flow it is \
   drawing.\",\"properties\":{\"percentage\":{\"type\":\"number\",\"description\":\"Completion \
   percentage \
   (0-100)\"},\"message\":{\"$ref\":\"#/definitions/JobProgressMessage\",\"description\":\"What \
   the job is doing right now, as a code plus typed params; the client renders \
   the sentence. Optional: pure percentage heartbeats carry none, and \
   consumers render nothing message-shaped when it is \
   absent.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Echoed inside JobProgress (in \
   addition to the outer command envelope) so consumers that only see the \
   inner progress object (e.g. what `yield.delegate` returns) can still route \
   visual feedback to a specific \
   annotation.\"},\"current\":{\"type\":\"object\",\"description\":\"What the \
   run is working on right now. `kind` is a CODE the client renders a \
   localized name for; `value` is KB data (an entity type, a tag category) \
   shown verbatim \226\128\148 the same split as `requestParams`. Absent on \
   flows that iterate nothing, such as \
   generation.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"entity-type\",\"category\"],\"description\":\"What \
   sort of thing `value` is. Adding a variant means adding client copy for it \
   in every locale.\"},\"value\":{\"type\":\"string\",\"description\":\"The \
   item itself, shown verbatim and never \
   translated.\"}},\"required\":[\"kind\",\"value\"]},\"processed\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Items \
   completed so far, zero-based \226\128\148 the item in `current` is the one \
   after these. Paired with \
   `total`.\"},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Items \
   this run will process in \
   all.\"},\"entitiesFound\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Entities \
   found so far (a linking \
   job)\"},\"entitiesExpected\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Cumulative \
   mentions the count-verifier priced across the pieces accepted so far \
   \226\128\148 the denominator for a real progress bar (found of ~expected). \
   Approximate by nature (the count saturates on very large pieces) and \
   monotonically growing within a run. ABSENT when the provider does not \
   verify detection yield, or before any piece has been priced: no claim, \
   never \
   zero.\"},\"entitiesEmitted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   emitted so far (a linking \
   job)\"},\"completedItems\":{\"type\":\"array\",\"description\":\"Per-item \
   results for the items already finished, for the UI's completed log. Generic \
   across flows for the same reason `current` \
   is.\",\"items\":{\"type\":\"object\",\"properties\":{\"value\":{\"type\":\"string\",\"description\":\"The \
   item, shown \
   verbatim.\"},\"foundCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   found for \
   it.\"},\"persistedCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   actually persisted for it \226\128\148 post-dedupe and \
   post-durability-acknowledgement, so it counts what the event log holds, not \
   what the model proposed. Beside foundCount this is the per-unit yield the \
   sizing work is judged by. Present on flows whose units persist as they \
   complete (a linking job); the tagging flow reports the same fact as \
   byCategory on its result, because its annotations are built after the \
   per-category \
   loop.\"},\"underReported\":{\"type\":\"object\",\"description\":\"Present \
   only when pieces of this unit were accepted at the subdivision floor while \
   a count call said more was present. The unit completed, but incompletely \
   \226\128\148 this carries the EVIDENCE (found vs counted, over how many \
   pieces), never a judgment against any expected yield. Absent means \
   complete: genuinely absent, not \
   defaulted.\",\"properties\":{\"pieces\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Floor-accepted \
   pieces in this \
   unit.\"},\"found\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   extraction did find on those pieces \226\128\148 every span \
   write-time-verified.\"},\"counted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Mentions \
   the count calls reported across those pieces (approximate by \
   nature).\"}},\"required\":[\"pieces\",\"found\",\"counted\"]}},\"required\":[\"value\",\"foundCount\"]}},\"requestParams\":{\"type\":\"array\",\"description\":\"Echoed \
   job parameters for display in the progress UI. `label` is a CODE, not a \
   sentence \226\128\148 the client owns the wording, same rule as the \
   progress message. `value` is the user's own input (an entity-type list, \
   their instructions) and is deliberately NOT translated: it is their words, \
   not \
   ours.\",\"items\":{\"type\":\"object\",\"properties\":{\"label\":{\"type\":\"string\",\"enum\":[\"entity-types\",\"instructions\",\"tone\",\"density\"],\"description\":\"Which \
   parameter this is. The client renders a localized name for \
   it.\"},\"value\":{\"type\":\"string\",\"description\":\"The user's own \
   input, shown \
   verbatim.\"}},\"required\":[\"label\",\"value\"]}}},\"required\":[\"percentage\"]},\"JobProgressAnalyzing\":{\"type\":\"object\",\"description\":\"Analyzing \
   the \
   content.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing\"]}},\"required\":[\"code\"]},\"JobProgressAnalyzingTags\":{\"type\":\"object\",\"description\":\"Analyzing \
   the content against the tag \
   schema.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing-tags\"]}},\"required\":[\"code\"]},\"JobProgressCompleteCreated\":{\"type\":\"object\",\"description\":\"Terminal \
   success \
   summary.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-created\"]},\"count\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations were \
   created\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\",\"description\":\"The \
   motivation of the job, and so of what it created. A client words it in its \
   own \
   language.\"}},\"required\":[\"code\",\"count\",\"motivation\"]},\"JobProgressCompleteGenerated\":{\"type\":\"object\",\"description\":\"Generation's \
   terminal success. Deliberately generic \226\128\148 the client already \
   holds the title it typed, and the outcome (name + resource link) travels on \
   job:complete, not on progress. `truncated` qualifies the completion: the \
   same bit `YieldJobDone.truncated` carries, so the two surfaces cannot \
   drift.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-generated\"]},\"truncated\":{\"type\":\"boolean\",\"description\":\"True \
   when the model stopped at the maxTokens ceiling \226\128\148 the artifact \
   is cut off, not \
   complete.\"}},\"required\":[\"code\",\"truncated\"]},\"JobProgressCreatingAnnotations\":{\"type\":\"object\",\"description\":\"Writing \
   detected annotations back to the \
   resource.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-annotations\"]},\"count\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations are being \
   created\"}},\"required\":[\"code\",\"count\"]},\"JobProgressCreatingResource\":{\"type\":\"object\",\"description\":\"Writing \
   the generated \
   resource.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-resource\"]}},\"required\":[\"code\"]},\"JobProgressCreatingTagAnnotations\":{\"type\":\"object\",\"description\":\"Writing \
   detected tag annotations back to the \
   resource.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-tag-annotations\"]},\"count\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations are being \
   created\"}},\"required\":[\"code\",\"count\"]},\"JobProgressDetectingEntities\":{\"type\":\"object\",\"description\":\"Entity \
   detection, one entity type at a \
   time.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"detecting-entities\"]},\"entityType\":{\"type\":\"string\",\"description\":\"Entity \
   type currently being \
   detected\"}},\"required\":[\"code\",\"entityType\"]},\"JobProgressGeneratingResource\":{\"type\":\"object\",\"description\":\"The \
   model is generating the \
   resource.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"generating-resource\"]}},\"required\":[\"code\"]},\"JobProgressLoading\":{\"type\":\"object\",\"description\":\"Loading \
   the resource \
   content.\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"loading\"]}},\"required\":[\"code\"]},\"JobProgressMessage\":{\"description\":\"What \
   a running job is doing right now, as a code plus typed params \226\128\148 \
   never a prose sentence. The producer reports what happened; each client \
   renders it in the user's language (react-ui from its translations, the Go \
   launcher from its English map). One named schema per code, discriminated on \
   `code`, so generated clients get typed variants and copy-map completeness \
   is statically checkable. The vocabulary is every report Xynolog's worker \
   makes (contract/WORKER-SERVICE.md, D16 to D19 and Y8); extending it means \
   adding a named variant here and copy in every client, gated by the \
   locale-completeness \
   check.\",\"oneOf\":[{\"$ref\":\"#/definitions/JobProgressLoading\"},{\"$ref\":\"#/definitions/JobProgressAnalyzing\"},{\"$ref\":\"#/definitions/JobProgressAnalyzingTags\"},{\"$ref\":\"#/definitions/JobProgressGeneratingResource\"},{\"$ref\":\"#/definitions/JobProgressCreatingResource\"},{\"$ref\":\"#/definitions/JobProgressCompleteGenerated\"},{\"$ref\":\"#/definitions/JobProgressDetectingEntities\"},{\"$ref\":\"#/definitions/JobProgressCreatingAnnotations\"},{\"$ref\":\"#/definitions/JobProgressCreatingTagAnnotations\"},{\"$ref\":\"#/definitions/JobProgressCompleteCreated\"}],\"discriminator\":{\"propertyName\":\"code\",\"mapping\":{\"loading\":\"#/definitions/JobProgressLoading\",\"analyzing\":\"#/definitions/JobProgressAnalyzing\",\"analyzing-tags\":\"#/definitions/JobProgressAnalyzingTags\",\"generating-resource\":\"#/definitions/JobProgressGeneratingResource\",\"creating-resource\":\"#/definitions/JobProgressCreatingResource\",\"complete-generated\":\"#/definitions/JobProgressCompleteGenerated\",\"detecting-entities\":\"#/definitions/JobProgressDetectingEntities\",\"creating-annotations\":\"#/definitions/JobProgressCreatingAnnotations\",\"creating-tag-annotations\":\"#/definitions/JobProgressCreatingTagAnnotations\",\"complete-created\":\"#/definitions/JobProgressCompleteCreated\"}}},\"JobQueuedEvent\":{\"description\":\"A \
   pending job, announced when it is created and again at each tick while it \
   waits. It carries the job description less the job's input, so that a party \
   deciding whether to claim reads here what its claim would be matched \
   against. It is a wake-up and not an offer of this job: a claim is answered \
   with the next pending job it \
   matches.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobQueuedEvent\"},{\"$ref\":\"#/definitions/YieldJobQueuedEvent\"}],\"discriminator\":{\"propertyName\":\"jobType\",\"mapping\":{\"mark\":\"#/definitions/MarkJobQueuedEvent\",\"yield\":\"#/definitions/YieldJobQueuedEvent\"}}},\"JobRecord\":{\"type\":\"object\",\"description\":\"One \
   job as the queue stores it: the job, and when it last showed life. The \
   dead-worker sweep reads `lastProgressAt`: a running job whose worker has \
   reported nothing for the configured interval is presumed dead. Where the \
   queue keeps these records is the job storage layout, \
   specs/src/jobs/storage.json.\",\"properties\":{\"job\":{\"$ref\":\"#/definitions/Job\"},\"lastProgressAt\":{\"type\":\"string\",\"description\":\"When \
   the job was created, claimed, checkpointed or last reported progress, as an \
   ISO 8601 \
   timestamp.\"}},\"required\":[\"job\",\"lastProgressAt\"],\"additionalProperties\":false},\"JobReportProgressCommand\":{\"type\":\"object\",\"description\":\"Command \
   to report progress on a \
   job\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Lets the UI attach progress \
   visuals to a specific annotation (e.g. a reference whose generation is \
   running).\"},\"percentage\":{\"type\":\"number\"},\"progress\":{\"$ref\":\"#/definitions/JobProgress\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\",\"percentage\"]},\"JobResult\":{\"description\":\"What \
   a job reports when it concludes without failing: a `mark` job's counts, the \
   resource a `yield` job made, or a decline from either. A result has no \
   discriminant of its own: the job description beside it says which job it \
   answers, and the three share no member, so each is told from the others by \
   what it alone \
   carries.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobDone\"},{\"$ref\":\"#/definitions/YieldJobDone\"},{\"$ref\":\"#/definitions/JobDeclined\"}]},\"JobRunning\":{\"type\":\"object\",\"description\":\"A \
   job a worker has claimed and not yet \
   concluded.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"running\"]},\"metadata\":{\"$ref\":\"#/definitions/JobMetadata\"},\"params\":{\"$ref\":\"#/definitions/JobParams\"},\"startedAt\":{\"type\":\"string\",\"description\":\"When \
   the claim that holds it was made, as an ISO 8601 \
   timestamp.\"},\"progress\":{\"$ref\":\"#/definitions/JobStoredProgress\"}},\"required\":[\"status\",\"metadata\",\"params\",\"startedAt\",\"progress\"],\"additionalProperties\":false},\"JobStartCommand\":{\"type\":\"object\",\"description\":\"Command \
   to start a \
   job\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when applicable. Set for annotation-scoped jobs \
   like generation (from a specific reference). Unset for resource-scoped jobs \
   like bulk reference/tag/highlight \
   detection.\"},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"JobStartedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for job:started domain \
   event\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"$ref\":\"#/definitions/JobType\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   this job is attached to, when \
   applicable\"},\"totalSteps\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"jobId\",\"jobType\"]},\"JobStatusRequest\":{\"type\":\"object\",\"description\":\"Request \
   to check the status of a \
   job\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"}},\"required\":[\"jobId\"]},\"JobStatusResponse\":{\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"type\":{\"$ref\":\"#/definitions/JobType\"},\"status\":{\"type\":\"string\",\"enum\":[\"pending\",\"running\",\"complete\",\"failed\",\"cancelled\"]},\"userId\":{\"$ref\":\"#/definitions/UserId\"},\"created\":{\"type\":\"string\"},\"startedAt\":{\"type\":\"string\"},\"completedAt\":{\"type\":\"string\"},\"error\":{\"type\":\"string\"},\"failureClass\":{\"$ref\":\"#/definitions/FailureClass\"},\"progress\":{\"$ref\":\"#/definitions/JobStoredProgress\"},\"result\":{\"$ref\":\"#/definitions/JobStoredResult\"}},\"required\":[\"jobId\",\"type\",\"status\",\"userId\",\"created\"]},\"JobStatusResult\":{\"type\":\"object\",\"description\":\"Result \
   of a job status \
   request\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/JobStatusResponse\"}},\"required\":[\"response\"]},\"JobStoredProgress\":{\"description\":\"A \
   running job's progress as the dispatcher stores it: the last JobProgress \
   its worker reported with `job:report-progress`, or an empty object before \
   the first \
   report.\",\"anyOf\":[{\"$ref\":\"#/definitions/JobProgress\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobStoredResult\":{\"description\":\"A \
   completed job's result as the dispatcher stores it: the result its worker \
   reported with `job:complete`, or an empty object when it reported \
   none.\",\"anyOf\":[{\"$ref\":\"#/definitions/JobResult\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobType\":{\"type\":\"string\",\"description\":\"What \
   a job does, as the verb that asks for it: `mark` annotates a resource, \
   `yield` makes one. A job description is its `jobType` and the parameters \
   that verb takes; a `mark` job's parameters state its \
   motivation.\",\"enum\":[\"mark\",\"yield\"]},\"KbDescription\":{\"type\":\"object\",\"description\":\"What \
   a knowledge base says about itself, answered by the Archivist from the \
   committed .xynolog/config.yaml and the working tree it holds. The only \
   source clients use for a knowledge base's name and \
   domain.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"The \
   committed project.name, or the knowledge base directory's name when it \
   commits no \
   .xynolog/config.yaml.\"},\"domain\":{\"type\":\"string\",\"description\":\"The \
   committed site.domain: the knowledge base's permanent identity. Its did is \
   'did:web:' + this domain (kbDid in @xynolog/core). It names WHICH knowledge \
   base this is, not which running copy: a local clone and a codespace of one \
   repo report the same domain, so use it to verify what you connected to, \
   never to select among copies. A knowledge base that commits no \
   .xynolog/config.yaml declares none, and is refused with \
   browse:kb-failed.\"},\"gitBranch\":{\"type\":\"string\",\"description\":\"The \
   working tree's current git branch. Absent when the knowledge base does not \
   sync git (`git.sync` in its committed .xynolog/config.yaml), and when its \
   tree is not a git \
   checkout.\"}},\"required\":[\"name\",\"domain\"]},\"KbDid\":{\"type\":\"string\",\"pattern\":\"^did:web:\\\\S+$\",\"description\":\"A \
   knowledge base's DID: `did:web:` and its domain. No API states one as such, \
   so it is no component.\"},\"KbEndpoint\":{\"description\":\"How a knowledge \
   base is reached: a gateway over HTTP, or a knowledge base the host process \
   has loaded. Told apart by `kind`. Only what builds a transport, or signs in \
   at an issuer, reads \
   it.\",\"oneOf\":[{\"$ref\":\"#/definitions/HttpEndpoint\"},{\"$ref\":\"#/definitions/LocalEndpoint\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"http\":\"#/definitions/HttpEndpoint\",\"local\":\"#/definitions/LocalEndpoint\"}}},\"KbIdentity\":{\"type\":\"object\",\"description\":\"A \
   knowledge base's committed identity (`project.name` and `site.domain` in \
   its .xynolog/config.yaml), as a service's document names the knowledge base \
   it serves. Its telemetry names it by its DID (`xynolog.kb`, \
   specs/src/service-telemetry/telemetry.json).\",\"properties\":{\"name\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Its \
   name. The gateway publishes it as its resource metadata's \
   `resource_name`.\"},\"domain\":{\"type\":\"string\",\"minLength\":1,\"pattern\":\"^\\\\S+$\",\"description\":\"Its \
   did:web domain: its permanent identity, the source of the audience its \
   tokens must carry, and the authority its people and agents are named \
   under.\"}},\"required\":[\"name\",\"domain\"],\"additionalProperties\":false},\"KbPlacement\":{\"title\":\"KbPlacement\",\"type\":\"string\",\"description\":\"Where \
   a knowledge base's stack runs: on this machine (local), or in a GitHub \
   codespace whose knowledge base is forwarded here \
   (codespace).\",\"enum\":[\"local\",\"codespace\"]},\"KbRead\":{\"type\":\"object\",\"description\":\"When \
   a knowledge base last described itself, and what it said beyond its name. A \
   client shows it as current only while a session to the knowledge base is \
   live, and as of `at` \
   otherwise.\",\"properties\":{\"at\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   the description \
   arrived.\"},\"gitBranch\":{\"type\":\"string\",\"description\":\"The branch \
   of the knowledge base's working tree then. Absent when the working tree was \
   not a git \
   checkout.\"}},\"required\":[\"at\"]},\"KbTarget\":{\"type\":\"object\",\"description\":\"Where \
   to connect to a knowledge base: an endpoint, and the labels a client keeps \
   of it. It carries no identity: which knowledge base answers at an address \
   is known only once it has been reached with a token and asked, so a target \
   is what every caller can build before then, and a session's whole input. A \
   client keeps it locally; it is never \
   sent.\",\"properties\":{\"id\":{\"type\":\"string\",\"description\":\"The \
   key the client stores a session's credentials under. Two sessions that \
   share one storage have two ids, or each overwrites the other's tokens. \
   Whoever builds the target chooses it; none is made \
   up.\"},\"label\":{\"type\":\"string\",\"description\":\"What a person reads \
   the knowledge base as. Once the knowledge base has described itself, its \
   own \
   name.\"},\"endpoint\":{\"$ref\":\"#/definitions/KbEndpoint\"}},\"required\":[\"id\",\"label\",\"endpoint\"]},\"KnowledgeBase\":{\"description\":\"A \
   registered knowledge base: a target, and what registering it took, the \
   identity the knowledge base reported of itself when it was reached (`did`) \
   among it. What a client's list of knowledge bases holds. A did says which \
   knowledge base, not which running copy: a clone and a codespace of one \
   repository are one knowledge base at two addresses and report one did. So \
   an entry is looked up by its endpoint, and its did is what an answer is \
   verified against; nothing selects by did. Its `label` and `lastRead` are \
   written only from an answer that carried its \
   did.\",\"allOf\":[{\"$ref\":\"#/definitions/KbTarget\"},{\"$ref\":\"#/definitions/NewKnowledgeBase\"}]},\"KnowledgeGraph\":{\"type\":\"object\",\"description\":\"Knowledge \
   graph gathered for an LLM context \226\128\148 a shared backbone in which \
   resources AND annotations are typed nodes, connected by typed (optionally \
   bidirectional) edges. Flattened views the matcher/generation read \
   (connections, citedBy, siblings) are derived from these \
   nodes/edges.\",\"properties\":{\"nodes\":{\"type\":\"array\",\"items\":{\"oneOf\":[{\"$ref\":\"#/definitions/GraphResourceNode\"},{\"$ref\":\"#/definitions/GraphAnnotationNode\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"resource\":\"#/definitions/GraphResourceNode\",\"annotation\":\"#/definitions/GraphAnnotationNode\"}}}},\"edges\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"source\":{\"type\":\"string\"},\"target\":{\"type\":\"string\"},\"type\":{\"type\":\"string\",\"description\":\"Edge \
   kind: `annotation-of` (an annotation \226\134\146 the resource it lives \
   on), `cites` (a citing linking annotation \226\134\146 the focal resource), \
   or `link` (a resource \226\134\146 a resource it links \
   to)\"},\"bidirectional\":{\"type\":\"boolean\",\"description\":\"Whether \
   the connection goes both ways. Absent on a `link` edge found through what \
   cites a resource, which says nothing of the way \
   back\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"source\",\"target\",\"type\"]}},\"truncated\":{\"type\":\"boolean\",\"description\":\"Whether \
   the graph stopped taking resources at its ceiling of 200 resource nodes, so \
   that a resource within the depth asked for is not in it. Present, and true, \
   only \
   then\"}},\"required\":[\"nodes\",\"edges\"]},\"LibrarianConfig\":{\"type\":\"object\",\"description\":\"Everything \
   a Librarian reads at boot: nothing in it is defaulted by the Librarian. \
   Whoever starts a Librarian writes it, from the knowledge base's stack \
   documents, and the Librarian reads it from the path its `--config` flag \
   names. This schema is the contract, and a Librarian needs no launcher. \
   Started without `--config`, or with a path that names no file, the \
   Librarian refuses to start and says which. No secret is a value here: the \
   graph database's password, an embedding provider's key and a model \
   provider's key are each named by the environment variable that holds it, \
   and the Librarian's own service account is `XYNOLOG_OIDC_CLIENT_ID` and \
   `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that does not \
   validate is refused at boot, naming each failing \
   field.\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"gatewayUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   URL the Librarian reaches the gateway at: its route to the \
   bus.\"},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the Librarian's service account signs in \
   at.\"},\"archivist\":{\"$ref\":\"#/definitions/ServiceAddress\",\"description\":\"Where \
   the Archivist listens. The Librarian reads a resource's bytes from it, as \
   its service \
   account.\"},\"graph\":{\"$ref\":\"#/definitions/GraphConfig\"},\"vectors\":{\"$ref\":\"#/definitions/VectorsConfig\"},\"embedding\":{\"$ref\":\"#/definitions/EmbeddingConfig\"},\"matcher\":{\"$ref\":\"#/definitions/LibrarianEngineConfig\"},\"gatherer\":{\"$ref\":\"#/definitions/LibrarianEngineConfig\"},\"modelCatalogue\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   path of a model catalogue file: what each model of a provider can take, for \
   the providers whose own APIs do not say (`google`, `openai`, `together`). A \
   Librarian whose matcher or gatherer is of one of those providers refuses to \
   start where the file cannot be read, and where it states nothing of that \
   model. A Librarian with no such model does not read \
   it.\"},\"gather\":{\"type\":\"object\",\"description\":\"The bound on a \
   gather.\",\"properties\":{\"settleTimeoutMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   long a gather around a resource waits for the Smelter's decision on it \
   before answering without similar passages, in \
   milliseconds.\"}},\"required\":[\"settleTimeoutMs\"],\"additionalProperties\":false},\"search\":{\"type\":\"object\",\"description\":\"The \
   bound on a search by \
   meaning.\",\"properties\":{\"semanticFloor\":{\"type\":\"number\",\"minimum\":0,\"maximum\":1,\"description\":\"The \
   least similarity a hit by meaning must \
   have.\"}},\"required\":[\"semanticFloor\"],\"additionalProperties\":false},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port the Librarian answers `/health` \
   on.\"},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"kb\",\"gatewayUrl\",\"identity\",\"archivist\",\"graph\",\"vectors\",\"embedding\",\"matcher\",\"gatherer\",\"modelCatalogue\",\"gather\",\"search\",\"port\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"LibrarianEngineConfig\":{\"type\":\"object\",\"description\":\"The \
   engine a Librarian actor asks: which it is, and where its provider is \
   reached.\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"baseUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   address the provider's API is reached \
   at.\"},\"apiKeyEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding the provider's API key, when the provider \
   requires \
   one.\"}},\"required\":[\"engine\",\"baseUrl\"],\"additionalProperties\":false},\"LibrarianHealth\":{\"type\":\"object\",\"description\":\"The \
   Librarian's health answer (LIBRARIAN.md \194\167 Health). Its port opens \
   last, after it has begun to take requests from the bus, so a Librarian \
   whose health answers is \
   answering.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"kb\":{\"$ref\":\"#/definitions/KbDid\",\"description\":\"The \
   DID of the knowledge base it serves: the one its document names, which that \
   knowledge base said it is before the Librarian reached its \
   stores.\"},\"actors\":{\"type\":\"array\",\"description\":\"The two actors \
   it runs, `matcher` and \
   `gatherer`.\",\"items\":{\"type\":\"string\",\"enum\":[\"matcher\",\"gatherer\"]},\"uniqueItems\":true,\"minItems\":2}},\"required\":[\"status\",\"kb\",\"actors\"],\"additionalProperties\":false},\"LimitRefusal\":{\"description\":\"An \
   ErrorResponse that names, in `code`, the limit the request \
   met.\",\"allOf\":[{\"$ref\":\"#/definitions/ErrorResponse\"},{\"type\":\"object\",\"required\":[\"code\"],\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"streams\",\"emit-rate\",\"unanswered-requests\",\"capacity\",\"refusal-rate\"],\"description\":\"`streams`: \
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
   credential).\"}}}]},\"LinkingJobParams\":{\"type\":\"object\",\"description\":\"What \
   a linking job takes: mentions of the named entity types are marked as \
   references, each unresolved until it is bound to a \
   resource.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"linking\"]},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1,\"description\":\"The \
   entity types to find mentions of. Each is one the knowledge base \
   registers.\"},\"includeDescriptiveReferences\":{\"type\":\"boolean\",\"description\":\"Whether \
   a description that stands for an entity (\\\"the wily hero\\\") counts as a \
   mention of it, beside its \
   name.\"},\"language\":{\"type\":\"string\",\"description\":\"The language \
   the annotations' own text is written in. BCP \
   47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\",\"entityTypes\"],\"additionalProperties\":false},\"ListResourcesResponse\":{\"type\":\"object\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceDescriptor\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\"]},\"LocalEndpoint\":{\"type\":\"object\",\"description\":\"A \
   knowledge base the host process has loaded and reaches through a transport \
   with no \
   wire.\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"local\"],\"description\":\"Discriminant: \
   the endpoint is in the host \
   process.\"},\"kbId\":{\"type\":\"string\",\"description\":\"Which loaded \
   knowledge base, named by an id that means something to the host process \
   alone.\"}},\"required\":[\"kind\",\"kbId\"]},\"LogFormat\":{\"type\":\"string\",\"enum\":[\"json\",\"simple\"],\"description\":\"How \
   each log line is written to stdout (service-telemetry/log-lines.json): \
   `json`, one JSON object per line; or `simple`, a line of words followed by \
   any metadata as \
   JSON.\"},\"LogLevel\":{\"type\":\"string\",\"enum\":[\"error\",\"warn\",\"info\",\"http\",\"debug\"],\"description\":\"How \
   much a service logs: the least severe level it writes, from error, the most \
   severe, to \
   debug.\"},\"MarkArchiveCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to archive a resource and optionally remove its \
   file.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Optional: \
   where the resource's bytes live, so the archive can act on the file. An \
   instruction to this handler, not a copy of the stored fact (that lives on \
   the primary Representation). Working-tree URI, only file:// is \
   supported.\"},\"keepFile\":{\"type\":\"boolean\"}},\"required\":[\"resourceId\"]},\"MarkCommitCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to persist a detection unit's annotations as one acknowledged \
   batch. It is answered only after every annotation is in the event log, so a \
   worker can gate unit completion on durability rather than on emission. The \
   batch is the unit: a partial commit is reported as a failure, and the \
   worker retries the whole unit, which is safe because annotation ids are \
   deterministic: content-addressed, so re-emitting one is a \
   no-op.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   emitter's capabilities (the token's `roles`), injected by the /bus/emit \
   gateway. Clients do not set this. An emitter carrying the worker role must \
   cite the job this batch fulfils in `jobId`; the Stower refuses the batch \
   otherwise.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this batch fulfils. Required when the emitter carries the worker role; \
   absent for self-initiated work (a person, or an agent acting on its own). \
   The knowledge base derives who requested these annotations from the cited \
   job's own events \226\128\148 the emitter never says who the work was \
   for.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   every annotation in this batch \
   targets.\"},\"annotations\":{\"type\":\"array\",\"description\":\"The \
   unit's annotations, already built with deterministic ids. Re-committing an \
   identical batch is a no-op rather than a \
   duplicate.\",\"items\":{\"$ref\":\"#/definitions/Annotation\"}}},\"required\":[\"resourceId\",\"annotations\"]},\"MarkCommitOk\":{\"type\":\"object\",\"description\":\"Durability \
   acknowledgement for a mark:commit batch: every annotation named by the \
   command is in the event log at the moment this is \
   emitted.\",\"properties\":{\"response\":{\"type\":\"object\",\"description\":\"What \
   the commit \
   persisted.\",\"properties\":{\"persisted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   the command named that are durable in the event log. Equals the batch size \
   on success, on a first commit and on a retry alike \226\128\148 the commit \
   appends only what the resource does not already hold, so a wholly-redundant \
   retry has still succeeded and says so. Not an append tally: a caller must \
   never have to read a 0 as 'all \
   good'.\"},\"annotationIds\":{\"type\":\"array\",\"description\":\"Ids the \
   batch covers, whether appended now or already \
   present.\",\"items\":{\"$ref\":\"#/definitions/AnnotationId\"}}},\"required\":[\"persisted\",\"annotationIds\"]}},\"required\":[\"response\"]},\"MarkCreateOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after creating an annotation, matched to the originating command by \
   correlationId.\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/MarkCreateOkResponse\"}},\"required\":[\"response\"]},\"MarkCreateOkResponse\":{\"type\":\"object\",\"description\":\"The \
   created annotation's \
   identity.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"annotationId\"]},\"MarkCreateRequest\":{\"type\":\"object\",\"description\":\"Raw \
   annotation creation intent \226\128\148 bus handler assembles the W3C \
   annotation\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"request\":{\"$ref\":\"#/definitions/CreateAnnotationRequest\"}},\"required\":[\"resourceId\",\"request\"]},\"MarkDelegateTimeoutEvent\":{\"type\":\"object\",\"description\":\"The \
   payload of `mark:delegate-timeout`, a client-local signal: a delegated job \
   went silent past its deadline, with no progress, no completion and no \
   `job:fail`. A real job failure arrives as `job:fail` and never produces \
   this.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the job was delegated \
   for.\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"}},\"required\":[\"resourceId\",\"motivation\"]},\"MarkDeleteCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to delete an \
   annotation.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"annotationId\"]},\"MarkDeleteOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after deleting an annotation, matched to the originating command by \
   correlationId.\",\"properties\":{\"response\":{\"type\":\"object\",\"description\":\"The \
   deleted annotation's \
   identity.\",\"properties\":{\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"annotationId\"]}},\"required\":[\"response\"]},\"MarkJobCompleteCommand\":{\"type\":\"object\",\"description\":\"A \
   `mark` job's worker says the job is complete, with what a `mark` job \
   reports.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"result\":{\"$ref\":\"#/definitions/MarkJobResult\"},\"durability\":{\"$ref\":\"#/definitions/DurabilityEvidence\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"MarkJobCreateCommand\":{\"type\":\"object\",\"description\":\"Create \
   a `mark` job: annotate one resource for one \
   motivation.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   emitter's roles, injected by the gateway when it has any. Clients do not \
   set \
   this.\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource to \
   annotate.\"},\"params\":{\"$ref\":\"#/definitions/MarkJobParams\"}},\"required\":[\"jobType\",\"resourceId\",\"params\"],\"additionalProperties\":false},\"MarkJobDone\":{\"type\":\"object\",\"description\":\"What \
   a `mark` job reports when it has done its work, whatever its \
   motivation.\",\"properties\":{\"found\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"What \
   the model proposed, before anything was checked against the \
   text.\"},\"persisted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"What \
   the log holds: the annotations committed, after the ones that could not be \
   anchored were dropped and repeats were \
   collapsed.\"},\"errors\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   many of the proposed could not be anchored in the text. Absent means \
   none.\"},\"byCategory\":{\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"description\":\"The \
   annotations persisted per category. A tagging job's; absent from every \
   other.\"},\"underReportedPieces\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Total \
   floor-accepted under-reported pieces across the job's units. Absent means \
   none \226\128\148 the per-unit evidence rides the terminal progress frame's \
   completedItems; this keeps the result self-describing without the progress \
   stream.\"},\"uncheckedPieces\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Pieces \
   whose yield was to be checked against a count and was not: the count \
   failed, was cut off, or answered no count. What they found was kept \
   unchecked. Absent means none: every piece that was to be checked was. A job \
   whose provider checks no yield has \
   none.\"}},\"required\":[\"found\",\"persisted\"],\"additionalProperties\":false},\"MarkJobFilter\":{\"type\":\"object\",\"description\":\"`mark` \
   jobs of one \
   motivation.\",\"properties\":{\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"params\":{\"type\":\"object\",\"properties\":{\"motivation\":{\"$ref\":\"#/definitions/Motivation\"}},\"required\":[\"motivation\"],\"additionalProperties\":false}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false},\"MarkJobParams\":{\"description\":\"The \
   parameters of a `mark` job, told apart by `motivation`. Each motivation \
   takes its own parameters and no others: a parameter a job does not take is \
   refused where the job is \
   created.\",\"oneOf\":[{\"$ref\":\"#/definitions/HighlightingJobParams\"},{\"$ref\":\"#/definitions/CommentingJobParams\"},{\"$ref\":\"#/definitions/AssessingJobParams\"},{\"$ref\":\"#/definitions/LinkingJobParams\"},{\"$ref\":\"#/definitions/TaggingJobParams\"}],\"discriminator\":{\"propertyName\":\"motivation\",\"mapping\":{\"highlighting\":\"#/definitions/HighlightingJobParams\",\"commenting\":\"#/definitions/CommentingJobParams\",\"assessing\":\"#/definitions/AssessingJobParams\",\"linking\":\"#/definitions/LinkingJobParams\",\"tagging\":\"#/definitions/TaggingJobParams\"}}},\"MarkJobQueuedEvent\":{\"type\":\"object\",\"description\":\"A \
   pending `mark` job, announced with its parameters as it was \
   created.\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"mark\"]},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of the principal whose `job:create` created the \
   job.\"},\"params\":{\"$ref\":\"#/definitions/MarkJobParams\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"userId\",\"params\"]},\"MarkJobResult\":{\"description\":\"What \
   a `mark` job reports when it concludes without failing: its counts, or a \
   decline. Neither names its kind: a decline is the one with \
   `declined`.\",\"oneOf\":[{\"$ref\":\"#/definitions/MarkJobDone\"},{\"$ref\":\"#/definitions/JobDeclined\"}]},\"MarkRequestedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the user requests a new mark (annotation) on a \
   resource\",\"properties\":{\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   '@id' of the resource the mark belongs to (W3C target.source). Routes the \
   event to the right viewer/state unit when a host mounts many viewers on one \
   session.\"},\"selector\":{\"$ref\":\"#/definitions/AnnotationSelector\",\"description\":\"One \
   or more W3C \
   selectors\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"}},\"required\":[\"source\",\"selector\",\"motivation\"]},\"MarkSubmitEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when a mark is submitted with its annotation \
   body\",\"properties\":{\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   '@id' of the resource the mark belongs to (W3C target.source). Routes the \
   submit to the state unit bound to that resource \226\128\148 without it, N \
   mounted units each create the annotation (N copies on N \
   resources).\"},\"motivation\":{\"$ref\":\"#/definitions/Motivation\"},\"selector\":{\"$ref\":\"#/definitions/AnnotationSelector\",\"description\":\"One \
   or more W3C \
   selectors\"},\"body\":{\"$ref\":\"#/definitions/AnnotationBodies\",\"description\":\"Optional \
   body. Omit for annotations whose motivation alone is meaningful (e.g. \
   highlighting) or whose user-supplied content is empty (e.g. an assessing \
   annotation saved without comment text). Shape matches \
   Annotation.body.\"}},\"required\":[\"source\",\"motivation\",\"selector\"]},\"MarkUnarchiveCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to unarchive a previously archived \
   resource.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Optional: \
   where the resource's bytes are expected to be. When present the handler \
   VERIFIES the file exists and fails loudly if it does not, rather than \
   succeeding as a no-op. An instruction, not a copy of the stored fact (that \
   lives on the primary Representation). Working-tree URI, only file:// is \
   supported.\"}},\"required\":[\"resourceId\"]},\"MarkUpdateBodyCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to update an annotation's body with patch \
   operations.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/BodyOperation\"}}},\"required\":[\"annotationId\",\"resourceId\",\"operations\"]},\"MarkUpdateEntityTypesCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to replace the entity types on a \
   resource.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"currentEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"updatedEntityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"resourceId\",\"currentEntityTypes\",\"updatedEntityTypes\"]},\"MatchResourcesRequest\":{\"type\":\"object\",\"description\":\"Request \
   to search the knowledge base's resources by text. The Librarian answers: it \
   matches the text lexically, and when nothing matches, by \
   meaning.\",\"properties\":{\"search\":{\"type\":\"string\",\"description\":\"The \
   text to search \
   for.\"},\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"default\":0,\"description\":\"How \
   many of the resources the search finds are passed over before the page \
   begins.\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":200,\"default\":50,\"description\":\"The \
   most resources a page \
   has.\"}},\"required\":[\"search\"]},\"MatchResourcesResponse\":{\"type\":\"object\",\"description\":\"One \
   page of the resources a text search found, and which kind of answer it \
   is.\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceDescriptor\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources the search found in all, and not only on this \
   page.\"},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many of the resources the search found were passed over before this page, \
   as the request \
   stated.\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   limit the search was made \
   with.\"},\"matchKind\":{\"type\":\"string\",\"enum\":[\"lexical\",\"semantic\"],\"description\":\"What \
   kind of answer this is: 'lexical' \226\128\148 the resources matched the \
   query text; 'semantic' \226\128\148 no lexical match existed, and these \
   resources discuss the query per the vector index. Required so every \
   producer labels its answer; a UI can render semantic results as a different \
   kind of page ('no title matches, but these documents discuss \
   it').\"}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\",\"matchKind\"]},\"MatchResourcesResult\":{\"type\":\"object\",\"description\":\"Result \
   of searching resources by \
   text\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/MatchResourcesResponse\"}},\"required\":[\"response\"]},\"MatchSearchFailed\":{\"description\":\"The \
   payload of `match:search-failed`: a CommandError that names the reference \
   whose candidates could not be searched \
   for.\",\"allOf\":[{\"$ref\":\"#/definitions/CommandError\"},{\"type\":\"object\",\"properties\":{\"referenceId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   reference the search was asked \
   for.\"}},\"required\":[\"referenceId\"]}]},\"MatchSearchRequest\":{\"type\":\"object\",\"description\":\"Request \
   payload sent on the match:search-request bus channel to find candidate \
   matches.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   ID the reference annotation belongs to. Used to scope result events on the \
   EventBus so the events-stream delivers them to participants viewing this \
   resource.\"},\"referenceId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Annotation \
   ID of the reference to search candidates \
   for\"},\"context\":{\"$ref\":\"#/definitions/GatheredContext\",\"description\":\"Gathered \
   context for the reference \
   annotation\"},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":200,\"description\":\"Maximum \
   number of candidate results to \
   return\"},\"useSemanticScoring\":{\"type\":\"boolean\",\"default\":true,\"description\":\"Enable \
   semantic similarity scoring in addition to keyword \
   matching\"}},\"required\":[\"resourceId\",\"referenceId\",\"context\"]},\"MatchSearchResult\":{\"type\":\"object\",\"description\":\"Search \
   results payload emitted on match:search-results SSE \
   channel.\",\"properties\":{\"referenceId\":{\"$ref\":\"#/definitions/AnnotationId\"},\"response\":{\"type\":\"array\",\"description\":\"The \
   scored candidates, best \
   first.\",\"items\":{\"$ref\":\"#/definitions/ScoredResource\"}}},\"required\":[\"referenceId\",\"response\"]},\"MediaTokenRequest\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource ID to generate a media token \
   for\"}},\"required\":[\"resourceId\"]},\"MediaTokenResponse\":{\"type\":\"object\",\"properties\":{\"token\":{\"type\":\"string\",\"description\":\"Short-lived \
   media token for use as ?token= query parameter on resource \
   URLs\"}},\"required\":[\"token\"]},\"MemoryGraphConfig\":{\"type\":\"object\",\"description\":\"A \
   graph held in the memory of the one process that is given it: for a test. \
   It cannot be shared between processes, so a service that writes the graph \
   for another to read, or reads what another wrote, refuses \
   it.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"memory\"]}},\"required\":[\"type\"],\"additionalProperties\":false},\"MemoryVectorsConfig\":{\"type\":\"object\",\"description\":\"A \
   vector index held in the memory of the one process that is given it: for a \
   test. It cannot be shared between processes, so a service that writes the \
   index for another to search, or searches what another wrote, refuses \
   it.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"memory\"]}},\"required\":[\"type\"],\"additionalProperties\":false},\"Motivation\":{\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"],\"description\":\"Xynolog-supported \
   W3C Web Annotation motivations - \
   https://www.w3.org/TR/annotation-vocab/#motivation\"},\"Neo4jGraphConfig\":{\"type\":\"object\",\"description\":\"A \
   graph kept in a Neo4j \
   database.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"neo4j\"]},\"uri\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Where \
   the database is reached \
   (`bolt://host:7687`).\"},\"username\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   user the service connects \
   as.\"},\"passwordEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding that user's password. The password is never a \
   value \
   here.\"},\"database\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Which \
   of the server's databases holds the \
   graph.\"}},\"required\":[\"type\",\"uri\",\"username\",\"passwordEnv\",\"database\"],\"additionalProperties\":false},\"NeptuneGraphConfig\":{\"type\":\"object\",\"description\":\"A \
   graph kept in Amazon Neptune, asked in Gremlin. No service has been run \
   against \
   one.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"neptune\"]},\"endpoint\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   cluster's endpoint: its host \
   name.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port its Gremlin endpoint listens \
   on.\"}},\"required\":[\"type\",\"endpoint\",\"port\"],\"additionalProperties\":false},\"NewKnowledgeBase\":{\"type\":\"object\",\"description\":\"What \
   registering a knowledge base takes: everything a registered one holds but \
   its id, which the client's list makes. It has a did, because registering \
   follows a sign-in: the knowledge base has already said what it \
   is.\",\"properties\":{\"label\":{\"type\":\"string\",\"description\":\"What \
   a person reads the knowledge base as. Once the knowledge base has described \
   itself, its own \
   name.\"},\"endpoint\":{\"$ref\":\"#/definitions/KbEndpoint\"},\"did\":{\"type\":\"string\",\"description\":\"The \
   did the knowledge base reported of \
   itself.\"},\"lastRead\":{\"$ref\":\"#/definitions/KbRead\",\"description\":\"The \
   last time the knowledge base described itself. Absent until it has, in an \
   answer that carried this entry's \
   did.\"}},\"required\":[\"label\",\"endpoint\",\"did\"]},\"OcrConfidence\":{\"type\":\"object\",\"description\":\"How \
   well an OCR engine read the \
   pixels.\",\"properties\":{\"mean\":{\"type\":\"number\",\"description\":\"Mean \
   per-word confidence, \
   0-100.\"},\"lowConfidenceWords\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Words \
   the engine was unsure \
   of.\"},\"totalWords\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"mean\",\"lowConfidenceWords\",\"totalWords\"]},\"OllamaEmbeddingConfig\":{\"type\":\"object\",\"description\":\"An \
   embedding model served by an \
   Ollama.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"ollama\"]},\"model\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   model asked for, by the name the Ollama serves it \
   under.\"},\"baseUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   address the Ollama's API is reached at \
   (`http://host:11434`).\"}},\"required\":[\"type\",\"model\",\"baseUrl\"],\"additionalProperties\":false},\"OneOrMoreAgents\":{\"oneOf\":[{\"$ref\":\"#/definitions/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Agent\"},\"minItems\":1}],\"description\":\"One \
   Agent, or a non-empty list of them: the parties PROV-O and the Web \
   Annotation model let a resource or an annotation name in one place, as one \
   agent or \
   several.\"},\"OneOrMoreStrings\":{\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}],\"description\":\"One \
   string, or a non-empty list of them: a JSON-LD term that may take one value \
   or \
   several.\"},\"OneOrMoreUris\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}],\"description\":\"One \
   URI, or a non-empty list of them: a JSON-LD term that may name one resource \
   or \
   several.\"},\"PdfClass\":{\"type\":\"string\",\"enum\":[\"A\",\"B\",\"C\",\"D\",\"E\",\"F\",\"G\"],\"description\":\"The \
   class a PDF is sorted into, which decides how its text is read. \
   smelter/extraction-cases.json states what each class \
   is.\"},\"PdfTextItem\":{\"type\":\"object\",\"description\":\"One \
   positioned text run. Coordinates are PDF points with the origin at the \
   bottom-left of the page, Y increasing upward; the flip to canvas pixels \
   happens in the \
   browser.\",\"properties\":{\"start\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   inclusive.\"},\"end\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into AnchoredText.text, in Unicode code points from its start, \
   exclusive.\"},\"page\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"1-indexed \
   page \
   number.\"},\"x\":{\"type\":\"number\"},\"y\":{\"type\":\"number\"},\"width\":{\"type\":\"number\"},\"height\":{\"type\":\"number\"}},\"required\":[\"start\",\"end\",\"page\",\"x\",\"y\",\"width\",\"height\"]},\"PersistedEventId\":{\"type\":\"string\",\"description\":\"`p-<scope>-<sequenceNumber>` \
   \226\128\148 the id of a persisted event delivered on a scoped \
   subscription. Resumable: send it back as that scope's `lastEventId`. Stable \
   across connections, so a client dedups by \
   it.\",\"pattern\":\"^p-.+-[0-9]+$\"},\"PrincipalProfileCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command saying what a principal is called. The gateway emits it when a \
   principal ACTS, carrying the display name it just verified on its token; a \
   principal may also emit it itself, for itself, which is how an agent, whose \
   token carries no name, says what it is called. Either way the gateway \
   stamps `_userId` with the sender's verified DID, so a principal names only \
   itself. The Stower persists it as principal:profiled, and only when the \
   name differs from the latest one recorded for that DID \226\128\148 so the \
   log holds one line per name a principal has had, not one per act. A name is \
   a fact ABOUT an identity, never part of the record of an act: no artifact \
   carries it, and readers resolve it from the profiles projection. Emitted \
   for a person and for an agent alike; never for a request that merely \
   reads.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   principal's DID, injected by the /bus/emit gateway from the verified token. \
   Clients do not set \
   this.\"},\"name\":{\"type\":\"string\",\"description\":\"The display name: \
   from the issuer's `name` claim, as verified on the token that carried an \
   act, or what the principal said of itself. A token with no name produces no \
   command from the gateway \226\128\148 the issuer is where a person's name \
   is set, and absence is recorded as \
   absence.\"}},\"required\":[\"name\"]},\"PrincipalProfiledPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for principal:profiled \226\128\148 what this principal is called, as the \
   issuer's verified `name` claim said or as the principal said of itself, \
   recorded once per change (system-level, no resourceId). The event's \
   `userId` is the principal's DID; this payload is the fact about it. \
   Provenance never reads it: every artifact joins on the DID alone, and this \
   is projected into profiles.json for readers to resolve against. Two lines \
   for one DID mean the name changed, and the timestamps say when \226\128\148 \
   which is why no artifact ever had to freeze a \
   copy.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"The \
   display name as of this event: from the issuer's verified `name` claim, or \
   what the principal said of \
   itself.\"}},\"required\":[\"name\"]},\"Profile\":{\"type\":\"object\",\"description\":\"What \
   a principal last said it is called, and when: the profile a \
   `principal:profiled` event \
   gives.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"The \
   name the principal last \
   gave.\"},\"since\":{\"type\":\"string\",\"description\":\"The timestamp of \
   the event that gave \
   it.\"}},\"required\":[\"name\",\"since\"],\"additionalProperties\":false},\"ProfilesProjection\":{\"type\":\"object\",\"description\":\"What \
   the principals of a knowledge base are called: the file \
   `projections/__system__/profiles.json` under the state directory, the sum \
   of the `principal:profiled` events. The Archivist writes it; the Archivist \
   and the Librarian read it to name the principals a reply mentions. Written \
   as JSON indented by two \
   spaces.\",\"properties\":{\"profiles\":{\"type\":\"object\",\"description\":\"Each \
   principal's current profile, keyed by its \
   DID.\",\"additionalProperties\":{\"$ref\":\"#/definitions/Profile\"}}},\"required\":[\"profiles\"],\"additionalProperties\":false},\"ProtectedResourceMetadata\":{\"type\":\"object\",\"description\":\"OAuth \
   2.0 Protected Resource Metadata (RFC 9728): which authorization server this \
   knowledge base trusts, served at /.well-known/oauth-protected-resource so a \
   client \226\128\148 the Browser, an MCP client \226\128\148 learns where to \
   send a user to sign in without configuration. A 401 from any protected \
   route points here in its WWW-Authenticate \
   challenge.\",\"properties\":{\"resource\":{\"type\":\"string\",\"description\":\"This \
   knowledge base's resource identifier: its did:web identity resolved to an \
   https URL (did:web:example.github.io:my-kb identifies \
   https://example.github.io/my-kb). This is the exact value a token's aud \
   claim must carry. It is an identifier, not an address \226\128\148 nothing \
   dereferences it, and a knowledge base reached over http in local \
   development still names itself by the https form, which is what makes the \
   value stable across every host, port and proxy it is reached \
   through.\"},\"authorization_servers\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Issuer \
   identifiers whose tokens this resource accepts \226\128\148 the configured \
   identity \
   issuer.\"},\"bearer_methods_supported\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"enum\":[\"header\"]},\"description\":\"How \
   a bearer token reaches this resource: the Authorization header \
   only.\"},\"resource_name\":{\"type\":\"string\",\"description\":\"The \
   knowledge base's name, for a client's sign-in \
   prompt.\"}},\"required\":[\"resource\",\"authorization_servers\",\"bearer_methods_supported\"],\"additionalProperties\":false},\"QdrantVectorsConfig\":{\"type\":\"object\",\"description\":\"A \
   vector index kept in a Qdrant server, asked over its REST API with a \
   token.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"qdrant\"]},\"host\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   server's \
   host.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port its REST API listens \
   on.\"},\"tokenEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding the token the service presents to the server \
   on every request, which says what of the index it may read and write. The \
   token is never a value \
   here.\"}},\"required\":[\"type\",\"host\",\"port\",\"tokenEnv\"],\"additionalProperties\":false},\"ReplyEventId\":{\"type\":\"string\",\"description\":\"`e-<channel>:<correlationId>` \
   \226\128\148 the id of a frame that carries a correlationId. Deterministic: \
   the same reply has the same id on every connection, so a copy arriving on \
   two connections (a reconnect overlap, or a replay of a retained reply) \
   dedups. Never a resumption \
   watermark.\",\"pattern\":\"^e-[^:]+:[^:]+:.+$\"},\"Representation\":{\"type\":\"object\",\"description\":\"A \
   specific, byte-addressable rendition of a resource \
   (file/asset/variant).\",\"required\":[\"mediaType\"],\"additionalProperties\":true,\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"Stable \
   ID for this \
   representation.\"},\"@type\":{\"$ref\":\"#/definitions/OneOrMoreStrings\",\"description\":\"Type(s), \
   e.g., \
   schema:MediaObject.\"},\"mediaType\":{\"type\":\"string\",\"description\":\"MIME/media \
   type (e.g., text/markdown, \
   image/png).\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Working-tree \
   URI identifying where this rendition's bytes live. Only file:// is \
   supported (e.g. file://docs/overview.md). The single home of the storage \
   location: maintained across moves (yield:moved relocates it), absent when \
   the resource has no stored \
   bytes.\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
   of the payload in \
   bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
   SHA-256 of the bytes, as 64 lower-case hexadecimal digits with nothing \
   before them. Whatever compares the checksums of two representations \
   compares this \
   text.\",\"type\":\"string\"},\"encoding\":{\"type\":\"string\",\"description\":\"Compression/transfer \
   encoding if \
   applicable.\"},\"language\":{\"type\":\"string\",\"description\":\"IETF BCP \
   47 language tag (e.g., en, \
   es-ES).\"},\"width\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Pixels \
   (images/video).\"},\"height\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Pixels \
   (images/video).\"},\"duration\":{\"type\":\"number\",\"minimum\":0,\"description\":\"Seconds \
   (audio/video).\"},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/definitions/OneOrMoreUris\",\"description\":\"Profile/shape \
   the bytes conform to (e.g., a JSON profile or SVG \
   profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"Semantics \
   of this rendition relative to the resource (e.g., original, thumbnail, \
   preview, \
   derived).\",\"type\":\"string\",\"enum\":[\"original\",\"thumbnail\",\"preview\",\"optimized\",\"derived\",\"other\"]}}},\"RepresentationAddedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:representation-added domain \
   event\",\"properties\":{\"representation\":{\"$ref\":\"#/definitions/Representation\"}},\"required\":[\"representation\"]},\"RepresentationNotFound\":{\"description\":\"The \
   Archivist's 404 for a resource's bytes: an ErrorResponse whose `code` says \
   which half of the lookup failed \226\128\148 `resource` when the record \
   holds no such resource, `representation` when it holds the resource but not \
   its bytes. Each reader answers the two \
   differently.\",\"allOf\":[{\"$ref\":\"#/definitions/ErrorResponse\"},{\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"resource\",\"representation\"]}},\"required\":[\"code\"]}]},\"RepresentationRemovedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:representation-removed domain \
   event\",\"properties\":{\"checksum\":{\"type\":\"string\",\"description\":\"Checksum \
   of the representation to \
   remove\"}},\"required\":[\"checksum\"]},\"ResourceAnnotations\":{\"type\":\"object\",\"description\":\"The \
   annotations on one resource, as its materialized view holds \
   them.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Annotation\"},\"description\":\"Each \
   annotation as the `mark:added` event that recorded it carried it, with the \
   body changes recorded since applied. In the order they were first \
   recorded.\"},\"version\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many of the resource's events the view has \
   applied.\"},\"updatedAt\":{\"type\":\"string\",\"description\":\"The \
   timestamp of the last event applied; the empty string before \
   any.\"}},\"required\":[\"resourceId\",\"annotations\",\"version\",\"updatedAt\"],\"additionalProperties\":false},\"ResourceArchivedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:archived domain \
   event\",\"properties\":{\"reason\":{\"type\":\"string\"}}},\"ResourceClonedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:cloned domain \
   event\",\"properties\":{\"name\":{\"type\":\"string\"},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"contentChecksum\":{\"type\":\"string\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"storageUri\":{\"type\":\"string\",\"description\":\"Where \
   the clone's bytes are, on the resource's primary Representation \
   \226\128\148 the same single home `yield:created` writes \
   to.\"},\"parentResourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"language\":{\"type\":\"string\"},\"creator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   made the clone \226\128\148 the emitter, derived at write time. A clone is \
   never job-fulfilling. Absent on events written before derivation existed, \
   whose emitter was their only \
   party.\"},\"wasAttributedTo\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo, derived at write time: the cloner alone. The value the \
   resource view \
   carries.\"}},\"required\":[\"name\",\"format\",\"contentChecksum\",\"parentResourceId\"]},\"ResourceCreatedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:created domain \
   event\",\"properties\":{\"name\":{\"type\":\"string\"},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"contentChecksum\":{\"type\":\"string\",\"description\":\"SHA-256 \
   of \
   content\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"storageUri\":{\"type\":\"string\",\"description\":\"The \
   creating instruction's URI, recorded on the event. Append-only, so this \
   value never changes \226\128\148 the LOCATION the projection serves is \
   maintained across moves and lives on the resource's primary Representation, \
   relocated by yield:moved. Optional: a resource may have no bytes. \
   Working-tree URI, only file:// is supported (e.g. \
   file://docs/overview.md).\"},\"language\":{\"type\":\"string\"},\"isDraft\":{\"type\":\"boolean\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this resource was made in fulfilment of, when its create cited one. A \
   write that cites the same job on this resource, by the one who made it, is \
   attributed to that job's requester: the `creator` \
   here.\"},\"generatedFrom\":{\"type\":\"object\",\"description\":\"What this \
   resource was generated from: the resource, and the annotation on it when \
   the generation was for one. The resource's descriptor names the resource as \
   `wasDerivedFrom`.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}},\"required\":[\"resourceId\"]},\"generationPrompt\":{\"type\":\"string\"},\"generator\":{\"$ref\":\"#/definitions/OneOrMoreAgents\"},\"creator\":{\"$ref\":\"#/definitions/Agent\",\"description\":\"Who \
   requested this resource \226\128\148 derived by the knowledge base at write \
   time, never sent by the emitter. For a resource created in fulfilment of a \
   job, the requester recorded on that job's job:assigned; otherwise the \
   emitter itself. Absent on events written before derivation existed, whose \
   emitter was their only \
   party.\"},\"wasAttributedTo\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"PROV-O \
   wasAttributedTo, derived at write time from `creator` and the executor: \
   both parties when they differ, one when they are the same. The value the \
   resource view carries; readers do not re-derive \
   it.\"}},\"required\":[\"name\",\"format\",\"contentChecksum\"]},\"ResourceDescriptor\":{\"type\":\"object\",\"description\":\"Metadata \
   about a resource (1:1 with its URI). JSON-LD subject is @id. Link to \
   concrete bytes via \
   representations.\",\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true,\"properties\":{\"@context\":{\"description\":\"JSON-LD \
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
   references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"oneOf\":[{\"$ref\":\"#/definitions/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/ResourceId\"}}],\"description\":\"W3C \
   PROV: the resource, or resources, this one was derived from, each by its \
   id\"},\"wasAttributedTo\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"W3C \
   PROV \226\128\148 every party responsible for this resource, derived by the \
   knowledge base at creation from verified identities: `[requester, \
   generator]` for a resource a job produced, collapsed to the one agent when \
   the requester produced it. Never accepted from an \
   emitter.\"},\"generator\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"Software \
   peer that produced this resource (W3C Web Annotation model). Its identity \
   is the verified emitter of the create; the parameters are the producer's to \
   state.\"},\"conformsTo\":{\"$ref\":\"#/definitions/OneOrMoreUris\",\"description\":\"Profile/shape \
   URI this resource description conforms \
   to.\"},\"availableFormats\":{\"description\":\"Convenience set summarizing \
   media types across \
   representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
   or referenced byte-level renditions of this \
   resource.\",\"oneOf\":[{\"$ref\":\"#/definitions/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/Representation\"}}]},\"archived\":{\"type\":\"boolean\",\"description\":\"Application-specific: \
   Whether this resource is \
   archived\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Application-specific: \
   Entity types for this \
   resource\"},\"isDraft\":{\"type\":\"boolean\",\"description\":\"Application-specific: \
   Whether this resource is a \
   draft\"},\"sourceAnnotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Application-specific: \
   ID of annotation that triggered \
   generation\"},\"sourceResourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Application-specific: \
   ID of source resource for \
   clones/derivatives\"},\"originatedFrom\":{\"type\":\"string\",\"format\":\"uri\",\"description\":\"Original \
   URI from a source knowledge base when this resource was \
   imported\"}}},\"ResourceErrorEvent\":{\"type\":\"object\",\"description\":\"A \
   client-local notice that a command on a resource failed, for a UI to show: \
   the payload of `mark:create-error`, `mark:delete-error` and \
   `bind:body-error`. Emitted by the caller that awaited the command, which \
   knows whose command failed on which resource. The `*-failed` wire replies \
   are correlation plumbing and are not for \
   this.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the command \
   addressed.\"},\"message\":{\"type\":\"string\",\"description\":\"Human-readable \
   error \
   message.\"}},\"required\":[\"resourceId\",\"message\"]},\"ResourceId\":{\"type\":\"string\",\"description\":\"A \
   resource's id: a name, never the resource's URI or a path. 1 to 128 of the \
   letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` and `-`. \
   It is one segment of a URL and one name in a file system, and it is held to \
   that wherever it enters: a gateway refuses a payload that carries anything \
   else. How one is made is no part of the rule. `__system__` is the one that \
   names no resource: the scope events about the knowledge base itself are \
   logged \
   under.\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceMovedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:moved domain \
   event\",\"properties\":{\"fromUri\":{\"type\":\"string\",\"description\":\"Previous \
   file:// URI\"},\"toUri\":{\"type\":\"string\",\"description\":\"New file:// \
   URI\"}},\"required\":[\"fromUri\",\"toUri\"]},\"ResourceUnarchivedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for mark:unarchived domain event (empty \
   payload)\"},\"ResourceUpdatedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for yield:updated domain \
   event\",\"properties\":{\"contentChecksum\":{\"type\":\"string\",\"description\":\"SHA-256 \
   of new \
   content\"},\"contentByteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"contentChecksum\"]},\"ResourceUpload\":{\"type\":\"object\",\"description\":\"The \
   multipart upload that creates a resource. A client sends it to the \
   gateway's `POST /resources`; the gateway forwards it untouched to the \
   Archivist's `POST /resources`, which stores the bytes and records the \
   resource. One body, two \
   hops.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"Human-readable \
   resource \
   name\"},\"file\":{\"$ref\":\"#/definitions/Binary\",\"description\":\"The \
   bytes, as the part carries \
   them.\"},\"format\":{\"type\":\"string\",\"description\":\"Media type of \
   the content (e.g. text/plain, text/markdown, \
   image/png)\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Where \
   the content lives (file://... for local). Required \226\128\148 the client \
   names the location; the server does not derive \
   one.\"},\"language\":{\"type\":\"string\",\"description\":\"ISO 639-1 \
   language \
   code\"},\"entityTypes\":{\"type\":\"string\",\"description\":\"JSON-stringified \
   array of entity type \
   names\"},\"sourceAnnotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"For \
   AI-generated resources: the annotation that triggered generation. Nested \
   into generatedFrom.annotationId on the persisted \
   event.\"},\"sourceResourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"For \
   AI-generated resources: the source resource the generating annotation lives \
   on. Nested into generatedFrom.resourceId on the persisted \
   event.\"},\"generationPrompt\":{\"type\":\"string\",\"description\":\"For \
   AI-generated resources: the prompt that drove \
   generation\"},\"generator\":{\"type\":\"string\",\"description\":\"For \
   AI-generated resources: JSON-stringified Agent naming the model/worker that \
   produced the content. Its identity must be the uploading agent's own \
   \226\128\148 the knowledge base refuses a generator naming anyone else. \
   `creator` and `wasAttributedTo` are never sent; the knowledge base derives \
   them from the cited \
   job.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this resource fulfils, when a worker is creating it. Forwarded onto \
   yield:create; the knowledge base derives who requested the resource from \
   the cited job's own events, and refuses a worker-role create that cites \
   none. Absent for a person's own \
   upload.\"},\"isDraft\":{\"type\":\"string\",\"description\":\"'true' or \
   'false' \226\128\148 whether the resource is a \
   draft\"},\"cloneToken\":{\"type\":\"string\",\"description\":\"A clone \
   token from `yield:clone-token-requested`. With it, the resource is created \
   as a clone of the token's source, inheriting its entity types; `language`, \
   `entityTypes` and the generation fields are then not \
   read.\"},\"archiveOriginal\":{\"type\":\"string\",\"description\":\"With \
   `cloneToken`: 'true' archives the source once the clone \
   exists.\"}},\"required\":[\"name\",\"file\",\"format\",\"storageUri\"]},\"ResourceView\":{\"type\":\"object\",\"description\":\"A \
   resource's materialized view: the file the Archivist writes at \
   `resources/<ab>/<cd>/<resourceId>.json` under the knowledge base's state \
   directory, and every reader of that file reads. It is what the resource's \
   events add up to, and is rebuilt from the event log whenever it is missing. \
   Written as JSON indented by two spaces, by writing a sibling temporary file \
   and renaming it onto the path, so a reader sees a whole document or \
   none.\",\"properties\":{\"resource\":{\"$ref\":\"#/definitions/ResourceDescriptor\"},\"annotations\":{\"$ref\":\"#/definitions/ResourceAnnotations\"},\"lastSequence\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   sequence number of the last event applied. A graph read that follows a \
   write waits for the graph projection to reach \
   it.\"}},\"required\":[\"resource\",\"annotations\",\"lastSequence\"],\"additionalProperties\":false},\"ScoredResource\":{\"allOf\":[{\"$ref\":\"#/definitions/ResourceDescriptor\"},{\"type\":\"object\",\"properties\":{\"score\":{\"type\":\"number\",\"description\":\"Relevance \
   score assigned by the matcher; higher is a better \
   candidate.\"},\"matchReason\":{\"type\":\"string\",\"description\":\"Human-readable \
   reason for the match.\"}}}],\"description\":\"A resource returned by a \
   search, carrying its relevance score and the reason it \
   matched.\"},\"Selector\":{\"oneOf\":[{\"$ref\":\"#/definitions/TextPositionSelector\"},{\"$ref\":\"#/definitions/TextQuoteSelector\"},{\"$ref\":\"#/definitions/SvgSelector\"},{\"$ref\":\"#/definitions/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/definitions/TextPositionSelector\",\"TextQuoteSelector\":\"#/definitions/TextQuoteSelector\",\"SvgSelector\":\"#/definitions/SvgSelector\",\"FragmentSelector\":\"#/definitions/FragmentSelector\"}},\"description\":\"One \
   W3C selector: a way of finding a segment of a resource. Tell them apart by \
   `type`, which is required on each and \
   single-valued.\"},\"SemanticMatch\":{\"type\":\"object\",\"properties\":{\"text\":{\"type\":\"string\",\"description\":\"The \
   chunk text that \
   matched\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Source \
   resource ID\"},\"resourceName\":{\"type\":\"string\",\"description\":\"The \
   source resource's display name, resolved from its view at gather time. \
   Required: a match card must name its source, and corpus matches routinely \
   come from outside the graph neighborhood, so there is no node to borrow a \
   name from. A match whose source no longer resolves to a view is dropped by \
   the producer rather than served \
   nameless.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"Source \
   annotation ID, if the match is from an \
   annotation\"},\"score\":{\"type\":\"number\",\"description\":\"Cosine \
   similarity score \
   (0-1)\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Entity \
   types on the matched \
   passage\"},\"machineRead\":{\"type\":\"boolean\",\"description\":\"True \
   when this passage's text was recognized from pixels (OCR of a scanned page) \
   rather than read from the document. Absent means read directly \226\128\148 \
   the common case \226\128\148 so the flag is only present where it changes \
   how the text should be trusted. It travels with the passage because a \
   consumer receives the chunk with no document attached and cannot recompute \
   how the text was \
   obtained.\"}},\"required\":[\"text\",\"resourceId\",\"resourceName\",\"score\"]},\"ServiceAddress\":{\"type\":\"object\",\"description\":\"The \
   host and port a service listens \
   at.\",\"properties\":{\"host\":{\"type\":\"string\",\"minLength\":1},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535}},\"required\":[\"host\",\"port\"],\"additionalProperties\":false},\"ServiceIdentity\":{\"type\":\"object\",\"description\":\"The \
   identity provider a service's account signs in at, by its \
   issuer.\",\"properties\":{\"issuer\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   issuer URL, exactly as tokens carry it in \
   `iss`.\"}},\"required\":[\"issuer\"],\"additionalProperties\":false},\"SessionJoinedEvent\":{\"type\":\"object\",\"description\":\"A \
   participant opened a live connection to this KB \226\128\148 an SSE stream \
   on /bus/subscribe. Presence is CONNECTION lifecycle, not login: a token can \
   be minted and sit unused, so what this reports is that someone is WATCHING. \
   One person with two tabs produces two of these, which is why connectionId \
   is required \226\128\148 the DID alone cannot tell two connections apart, \
   and a consumer that counts DIDs will undercount \
   viewers.\",\"properties\":{\"participant\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the authenticated principal on that connection. A person or a software \
   agent \226\128\148 the bus does not \
   distinguish.\"},\"connectionId\":{\"type\":\"string\",\"description\":\"Identifies \
   this connection for its lifetime. The matching session:left carries the \
   same \
   value.\"}},\"required\":[\"participant\",\"connectionId\"]},\"SessionLeftEvent\":{\"type\":\"object\",\"description\":\"A \
   participant's live connection to this KB ended \226\128\148 the SSE stream \
   aborted. Carries the same connectionId as the session:joined that opened \
   it, so a consumer tracking who is present can retire the right connection \
   rather than assuming one per \
   participant.\",\"properties\":{\"participant\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the authenticated principal on that \
   connection.\"},\"connectionId\":{\"type\":\"string\",\"description\":\"The \
   connectionId announced by the matching \
   session:joined.\"}},\"required\":[\"participant\",\"connectionId\"]},\"SettingsHoverDelayChangedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the hover delay setting \
   changes\",\"properties\":{\"hoverDelayMs\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"hoverDelayMs\"]},\"SettingsLocaleChangedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the UI locale setting \
   changes\",\"properties\":{\"locale\":{\"type\":\"string\"}},\"required\":[\"locale\"]},\"SettingsThemeChangedEvent\":{\"type\":\"object\",\"description\":\"Emitted \
   when the UI theme setting \
   changes\",\"properties\":{\"theme\":{\"type\":\"string\",\"enum\":[\"light\",\"dark\",\"system\"]}},\"required\":[\"theme\"]},\"SmeltRebuildAnchorsCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to rebuild anchored-text artifacts by re-running extraction \
   \226\128\148 every geometry-capable resource when resourceId is absent, one \
   resource when present. Served by the Smelter, serialized (each unit can be \
   a multi-second OCR pass), and never destructive: nothing is deleted first, \
   stale entries are simply overwritten. Re-anchoring makes zero embedding \
   calls \226\128\148 the vectors are already correct; only the derived map is \
   re-made. Partial completion replies failed, with counts: a rebuild that \
   quietly skipped resources would present exactly like a document with no \
   text.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"When \
   present, re-anchor only this resource; otherwise every geometry-capable \
   resource in the \
   catalog.\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}}},\"SmeltSettled\":{\"type\":\"object\",\"description\":\"The \
   payload of `smelt:settled`: the Smelter's decision for one resource's \
   content, keyed by the checksum of the bytes it inspected. `indexed`: the \
   content is in the vector index. `skipped`: it declined, and `reason` says \
   why.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource whose content was \
   inspected.\"},\"contentChecksum\":{\"type\":\"string\",\"description\":\"The \
   checksum of the bytes \
   inspected.\"},\"outcome\":{\"type\":\"string\",\"enum\":[\"indexed\",\"skipped\"]},\"reason\":{\"type\":\"string\",\"enum\":[\"no-extractor\",\"empty\",\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\"],\"description\":\"Why \
   the content was \
   skipped.\"}},\"required\":[\"resourceId\",\"contentChecksum\",\"outcome\"]},\"SmelterChunking\":{\"type\":\"object\",\"description\":\"The \
   two numbers a text is cut by before it is embedded, both in tokens, a token \
   being taken as four code \
   points.\",\"properties\":{\"chunkSize\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   size of a \
   chunk.\"},\"overlap\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   much of a chunk the next one \
   repeats.\"}},\"required\":[\"chunkSize\",\"overlap\"],\"additionalProperties\":false},\"SmelterConfig\":{\"type\":\"object\",\"description\":\"Everything \
   a Smelter reads at boot: nothing in it is defaulted by the Smelter. Whoever \
   starts a Smelter writes it, from the knowledge base's stack documents, and \
   the Smelter reads it from the path its `--config` flag names. This schema \
   is the contract, and a Smelter needs no launcher. Started without \
   `--config`, or with a path that names no file, the Smelter refuses to start \
   and says which. No secret is a value here: an embedding provider's key is \
   named by the environment variable that holds it, and the Smelter's own \
   service account is `XYNOLOG_OIDC_CLIENT_ID` and \
   `XYNOLOG_OIDC_CLIENT_SECRET` in its environment. A document that does not \
   validate is refused at boot, naming each failing \
   field.\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"gatewayUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   URL the Smelter reaches the gateway at: its route to the \
   bus.\"},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the Smelter's service account signs in \
   at.\"},\"archivist\":{\"$ref\":\"#/definitions/ServiceAddress\",\"description\":\"Where \
   the Archivist listens. The Smelter reads a resource's bytes from it, and \
   keeps the anchored-text store there, as its service \
   account.\"},\"embedding\":{\"$ref\":\"#/definitions/EmbeddingConfig\"},\"vectors\":{\"$ref\":\"#/definitions/VectorsConfig\"},\"chunking\":{\"$ref\":\"#/definitions/SmelterChunking\"},\"pdfsAtOnce\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
   many PDFs the Smelter works on at once. Each one under way holds its bytes, \
   a page of a scan in pixels beside the OCR process reading it, and its text \
   and vectors, so whoever starts a Smelter sizes this with the memory it \
   gives it. Every other resource is indexed beside \
   them.\"},\"cursorsPath\":{\"$ref\":\"#/definitions/CursorsPath\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port the Smelter answers `/health` \
   on.\"},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"kb\",\"gatewayUrl\",\"identity\",\"archivist\",\"embedding\",\"vectors\",\"chunking\",\"pdfsAtOnce\",\"cursorsPath\",\"port\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"SmelterHealth\":{\"type\":\"object\",\"description\":\"The \
   Smelter's health answer (SMELTER.md \194\167 Health): seven members, each \
   from what the Smelter holds, for it asks nothing of the gateway, its \
   embedding provider or its vector database to answer. `status` is `ok` \
   whenever it answers, and says what else is so in the members beside \
   it.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"kb\":{\"$ref\":\"#/definitions/KbDid\",\"description\":\"The \
   DID of the knowledge base it serves: the one its settings name, which that \
   knowledge base said it is before the Smelter reached its \
   index.\"},\"stream\":{\"$ref\":\"#/definitions/ConnectionState\",\"description\":\"The \
   state of its own stream of the record, one of \
   client/connection-states.json's. Events are delivered to it while it is \
   `open`.\"},\"following\":{\"$ref\":\"#/definitions/FollowerFollowing\",\"description\":\"How \
   far it has followed the record. Its sweep is also `due` where its start's \
   reconcile \
   failed.\"},\"eventsProcessed\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many events it has applied since it started: events of the kinds that do \
   something, and not refused. Neither an event taken as nothing nor the work \
   of a reconcile or a rebuild is \
   counted.\"},\"reconcile\":{\"type\":\"object\",\"description\":\"How far \
   the latest reconcile has got: the pass's `summary` when it is done, or its \
   `error` when it \
   failed.\",\"properties\":{\"phase\":{\"type\":\"string\",\"enum\":[\"pending\",\"running\",\"done\",\"failed\"]},\"summary\":{\"$ref\":\"#/definitions/SmelterReconcileSummary\",\"description\":\"What \
   the pass came to.\"},\"error\":{\"type\":\"string\",\"description\":\"Why \
   it \
   failed.\"}},\"required\":[\"phase\"],\"additionalProperties\":false},\"index\":{\"type\":\"object\",\"description\":\"What \
   the Smelter holds its index to, and what this start did for \
   that.\",\"properties\":{\"stamp\":{\"type\":\"object\",\"description\":\"The \
   model and the cut it makes an index \
   by.\",\"properties\":{\"embedding\":{\"type\":\"object\",\"description\":\"The \
   embedding provider's kind and \
   model.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1},\"model\":{\"type\":\"string\",\"minLength\":1}},\"required\":[\"type\",\"model\"],\"additionalProperties\":false},\"chunking\":{\"$ref\":\"#/definitions/SmelterChunking\"}},\"required\":[\"embedding\",\"chunking\"],\"additionalProperties\":false},\"madeAnew\":{\"type\":\"boolean\",\"description\":\"Whether \
   this start made the index again, as it does where the index stated another \
   stamp, or \
   none.\"}},\"required\":[\"stamp\",\"madeAnew\"],\"additionalProperties\":false}},\"required\":[\"status\",\"kb\",\"stream\",\"following\",\"eventsProcessed\",\"reconcile\",\"index\"],\"additionalProperties\":false},\"SmelterReconcileSummary\":{\"type\":\"object\",\"description\":\"What \
   a Smelter's reconcile came to (SMELTER.md \194\167 Reconcile), as its \
   health reports a pass that is done (SmelterHealth's `reconcile.summary`). \
   The first four add up to how many resources it set out to index, less any \
   whose indexing was no longer wanted when its turn \
   came.\",\"properties\":{\"resourcesEmbedded\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources it set out to index were \
   indexed.\"},\"resourcesSkipped\":{\"type\":\"object\",\"description\":\"How \
   many were skipped, by the reason each was skipped for: a reason \
   `smelt:settled` carries \
   (SmeltSettled).\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"resourcesUnavailable\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many could not be \
   read.\"},\"resourcesFailed\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many \
   failed.\"},\"resourcesRestamped\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources it planned to rewrite the entity types \
   of.\"},\"resourcesReanchored\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources it planned to derive the anchored text of \
   again.\"},\"resourceVectorsDeleted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources it planned to take out of the \
   index.\"},\"annotationsEmbedded\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations it planned to \
   index.\"},\"annotationsRestamped\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations it planned to rewrite the entity types \
   of.\"},\"annotationVectorsDeleted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many annotations it planned to take out of the \
   index.\"},\"resourcesEligible\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources of the catalog have \
   text.\"},\"resourcesIndexed\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources have points when it \
   ends.\"}},\"required\":[\"resourcesEmbedded\",\"resourcesSkipped\",\"resourcesUnavailable\",\"resourcesFailed\",\"resourcesRestamped\",\"resourcesReanchored\",\"resourceVectorsDeleted\",\"annotationsEmbedded\",\"annotationsRestamped\",\"annotationVectorsDeleted\",\"resourcesEligible\",\"resourcesIndexed\"],\"additionalProperties\":false},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   id of the resource this body leads \
   to\"},\"purpose\":{\"$ref\":\"#/definitions/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"}},\"required\":[\"type\",\"source\"]},\"StatusResponse\":{\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\"},\"version\":{\"type\":\"string\"},\"features\":{\"type\":\"object\",\"properties\":{\"semanticContent\":{\"type\":\"string\"},\"collaboration\":{\"type\":\"string\"}},\"required\":[\"semanticContent\",\"collaboration\"]},\"message\":{\"type\":\"string\"},\"authenticatedAs\":{\"type\":\"string\"}},\"required\":[\"status\",\"version\",\"features\",\"message\"]},\"StorageUriEntry\":{\"type\":\"object\",\"description\":\"One \
   entry of the storage-uri index: the file \
   `projections/storage-uri/<ab>/<cd>/<sha256 of the URI, hex>.json` under the \
   state directory. It answers which resource's content is at a place in the \
   working tree. Written as JSON indented by two spaces, `uri` \
   first.\",\"properties\":{\"uri\":{\"type\":\"string\",\"description\":\"The \
   `file://` URI of a place in the working tree, relative to the knowledge \
   base's \
   root.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"uri\",\"resourceId\"],\"additionalProperties\":false},\"StoredEventResponse\":{\"type\":\"object\",\"description\":\"A \
   persisted domain event with metadata. Flat shape \226\128\148 event fields \
   and metadata are \
   peers.\",\"properties\":{\"id\":{\"type\":\"string\",\"description\":\"Unique \
   event ID (UUID)\"},\"type\":{\"type\":\"string\",\"description\":\"Event \
   type (flow verb name, e.g. \
   mark:added)\"},\"timestamp\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   the event \
   occurred\"},\"userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"DID \
   of the user who triggered the \
   event\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   this event affects (absent for system \
   events)\"},\"version\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Event \
   schema \
   version\"},\"payload\":{\"type\":\"object\",\"additionalProperties\":true,\"description\":\"Event-type-specific \
   payload\"},\"metadata\":{\"$ref\":\"#/definitions/EventMetadata\"}},\"required\":[\"id\",\"type\",\"timestamp\",\"userId\",\"version\",\"payload\",\"metadata\"]},\"SupportedMediaType\":{\"type\":\"string\",\"description\":\"Base \
   MIME types (no parameters) admitted by Xynolog. Membership is the \
   create/yield gate \226\128\148 every member is storable, nameable, and \
   uploadable. What more the system can do with a type (render, annotate, \
   extract text, author) is curated per type in @xynolog/core's media-type \
   registry, which is keyed by this \
   enum.\",\"enum\":[\"text/plain\",\"text/markdown\",\"text/html\",\"text/css\",\"text/csv\",\"text/xml\",\"application/json\",\"application/xml\",\"application/yaml\",\"application/x-yaml\",\"application/pdf\",\"application/msword\",\"application/vnd.openxmlformats-officedocument.wordprocessingml.document\",\"application/vnd.ms-excel\",\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\",\"application/vnd.ms-powerpoint\",\"application/vnd.openxmlformats-officedocument.presentationml.presentation\",\"application/zip\",\"application/gzip\",\"application/x-tar\",\"application/x-7z-compressed\",\"application/octet-stream\",\"application/wasm\",\"image/png\",\"image/jpeg\",\"image/gif\",\"image/webp\",\"image/svg+xml\",\"image/bmp\",\"image/tiff\",\"image/x-icon\",\"video/mp4\",\"video/mpeg\",\"video/webm\",\"video/ogg\",\"video/quicktime\",\"video/x-msvideo\",\"audio/mpeg\",\"audio/wav\",\"audio/ogg\",\"audio/webm\",\"audio/aac\",\"audio/flac\",\"text/javascript\",\"application/javascript\",\"text/x-typescript\",\"application/typescript\",\"text/x-python\",\"text/x-java\",\"text/x-c\",\"text/x-c++\",\"text/x-csharp\",\"text/x-go\",\"text/x-rust\",\"text/x-ruby\",\"text/x-php\",\"text/x-swift\",\"text/x-kotlin\",\"text/x-shell\",\"font/woff\",\"font/woff2\",\"font/ttf\",\"font/otf\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"type\":\"string\",\"description\":\"SVG \
   markup defining the region (must include xmlns \
   attribute)\"}},\"required\":[\"type\",\"value\"]},\"TagCategory\":{\"type\":\"object\",\"description\":\"A \
   single category within a tag schema (e.g. 'Issue' in IRAC, 'distinguished' \
   in legal-citation-treatment). Each category carries methodology-bound \
   semantics: a name, a description, and examples used in the LLM \
   prompt.\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"type\":\"object\",\"description\":\"A \
   structural-analysis schema (e.g. legal-irac, scientific-imrad, \
   argument-toulmin). Defines a methodology framework as an id, name, \
   description, domain hint, and an ordered list of categories. KBs and their \
   skills register schemas with the runtime registry via \
   `frame.addTagSchema(...)` at session \
   start.\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"type\":\"string\",\"description\":\"Free-form \
   domain hint (e.g. 'legal', 'scientific', 'general'). Used in the LLM prompt \
   to tune the model's analysis voice. KB authors \
   choose.\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]},\"TagSchemaAddedPayload\":{\"type\":\"object\",\"description\":\"Payload \
   for frame:tag-schema-added domain event (system-level, no resourceId \
   \226\128\148 fan-out is global to the \
   KB).\",\"properties\":{\"schema\":{\"$ref\":\"#/definitions/TagSchema\"}},\"required\":[\"schema\"]},\"TagSchemasProjection\":{\"type\":\"object\",\"description\":\"The \
   knowledge base's tag schemas: the file \
   `projections/__system__/tagschemas.json` under the state directory, the sum \
   of the `frame:tag-schema-added` events. Written as JSON indented by two \
   spaces.\",\"properties\":{\"tagSchemas\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/TagSchema\"},\"description\":\"Every \
   tag schema added, sorted by `id`. A schema added again under an `id` \
   replaces the one \
   held.\"}},\"required\":[\"tagSchemas\"],\"additionalProperties\":false},\"TaggingJobParams\":{\"type\":\"object\",\"description\":\"What \
   a tagging job takes: passages of the resource are marked with categories of \
   one tag \
   schema.\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"tagging\"]},\"schemaId\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   tag schema to tag by. It is one the knowledge base \
   registers.\"},\"categories\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1,\"description\":\"The \
   categories of that schema to tag \
   with.\"},\"language\":{\"type\":\"string\",\"description\":\"The language \
   the annotations' own text is written in. BCP \
   47.\"},\"sourceLanguage\":{\"type\":\"string\",\"description\":\"The \
   language of the resource being read. BCP \
   47.\"}},\"required\":[\"motivation\",\"schemaId\",\"categories\"],\"additionalProperties\":false},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: where the selected text \
   starts.\"},\"end\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Offset \
   into the resource's decoded text, exactly as decoded, in Unicode code \
   points from its start: just past where the selected text \
   ends.\"}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"type\":\"string\",\"description\":\"The \
   text content (e.g., entity type \
   name)\"},\"purpose\":{\"$ref\":\"#/definitions/BodyPurpose\",\"description\":\"Why \
   this body is \
   included\"},\"format\":{\"type\":\"string\",\"description\":\"MIME type \
   (defaults to \
   text/plain)\"},\"language\":{\"type\":\"string\",\"description\":\"BCP 47 \
   language \
   tag\"}},\"required\":[\"type\",\"value\"]},\"UnitCursor\":{\"type\":\"object\",\"description\":\"The \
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
   trust.\",\"properties\":{\"next\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Unicode \
   code points of the text consumed once the last COMMITTED chunk completed \
   \226\128\148 the resume position, and the length of the text for a unit \
   whose last chunk it was. Deliberately the chunk's `next`, never its `at`: \
   the checkpoint must not lead the log, so it records where a chunk that is \
   already durable ended, not where the in-flight one began. Recording `at` \
   would make a resume re-run the chunk it already paid \
   for.\"},\"size\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   token size that last committed chunk was cut at \226\128\148 the \
   calibration the attempt paid for over the chunks before it. A resume seeds \
   from this and then takes ONE adaptive step, as if the last outcome were a \
   failure, which it was: the job died. Seeding alone would re-cut the failing \
   piece identically; opening at the default would discard the \
   calibration.\"},\"found\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Items \
   detection has returned for this unit through the last committed chunk \
   \226\128\148 the numerator a resumed attempt continues from rather than \
   restarting at zero. Counts what the model reported, before \
   dedupe.\"},\"emitted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Annotations \
   actually committed for this unit through the last committed chunk, after \
   dedupe. With `found` and `errors` it is what the job's terminal result \
   reports, so a resumed unit seeds all three and its record describes the \
   whole document rather than one attempt's \
   share.\"},\"errors\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Items \
   detection returned for this unit through the last committed chunk that \
   could not be anchored in the text. Carried with the other two tallies so \
   that a resumed job reports the whole document's, and not only its last \
   attempt's.\"}},\"required\":[\"next\",\"size\",\"found\",\"emitted\",\"errors\"]},\"UpdateAnnotationBodyRequest\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"Resource \
   ID containing the annotation (required for O(1) Layer 3 \
   lookup)\"},\"operations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/definitions/BodyOperation\"},\"minItems\":1,\"description\":\"Array \
   of body modification operations to \
   apply\"}},\"required\":[\"resourceId\",\"operations\"]},\"UserId\":{\"type\":\"string\",\"description\":\"The \
   identity of whoever did something, a person or a software agent alike: a \
   DID (`did:web:<domain>:users:<subject>`, \
   `did:web:<domain>:agents:<subject>`), with no whitespace in it. Never a \
   name, an address, or a row in a table. What follows `did:` is not \
   constrained further: a subject is the issuer's, percent-encoded, and that \
   encoding leaves some punctuation as it \
   is.\",\"pattern\":\"^did:\\\\S+$\"},\"UserResponse\":{\"type\":\"object\",\"description\":\"The \
   authenticated principal, as this knowledge base names it.\\n\\nThe `did` is \
   the identity: it is what the bus stamps on every event, what resource \
   creation is attributed to, and what a client must compare against to \
   recognise its own work in the data. It is the only identifier: a row id \
   would appear nowhere else in the system and correlate with \
   nothing.\\n\\nThe remaining fields exist to be displayed, and all of them \
   come from the token's own \
   claims.\",\"properties\":{\"did\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   authenticated principal's DID: `did:web:<domain>:agents:<subject>` for an \
   agent, whose token's `kind` claim is `agent`, and \
   `did:web:<domain>:users:<subject>` for a person, where the subject is the \
   issuer claim the knowledge base names its principals by \
   (`identity.subjectClaim`).\"},\"email\":{\"type\":[\"string\",\"null\"],\"description\":\"The \
   address the token carries, when it carries one: an agent's account need not \
   have \
   one.\"},\"name\":{\"type\":[\"string\",\"null\"]},\"image\":{\"type\":[\"string\",\"null\"]},\"domain\":{\"type\":\"string\",\"description\":\"The \
   knowledge base's domain: the authority the principal is named \
   under.\"}},\"required\":[\"did\",\"email\",\"name\",\"image\",\"domain\"]},\"VectorsConfig\":{\"description\":\"The \
   vector index a service writes or searches, and what that kind of index \
   needs to be reached: one of the kinds `xynolog-vectors` has a store for, \
   told apart by \
   `type`.\",\"oneOf\":[{\"$ref\":\"#/definitions/QdrantVectorsConfig\"},{\"$ref\":\"#/definitions/MemoryVectorsConfig\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"qdrant\":\"#/definitions/QdrantVectorsConfig\",\"memory\":\"#/definitions/MemoryVectorsConfig\"}}},\"VoyageEmbeddingConfig\":{\"type\":\"object\",\"description\":\"An \
   embedding model served by Voyage AI. No service has been run against Voyage \
   itself.\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"voyage\"]},\"model\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   model asked for, by Voyage's name for \
   it.\"},\"endpoint\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   whole address of Voyage's embeddings call \
   (`https://api.voyageai.com/v1/embeddings`).\"},\"apiKeyEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding the Voyage API key. The key is never a value \
   here.\"}},\"required\":[\"type\",\"model\",\"endpoint\",\"apiKeyEnv\"],\"additionalProperties\":false},\"WeaveApplied\":{\"type\":\"object\",\"description\":\"The \
   payload of `weave:applied`: the Weaver has applied a resource's events to \
   the graph up to this sequence number. Emitted after applying an event, or a \
   batch's last \
   event.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource whose events were \
   applied.\"},\"sequenceNumber\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
   resource-stream sequence of the last applied \
   event.\"}},\"required\":[\"resourceId\",\"sequenceNumber\"]},\"WeaveRebuildCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to rebuild the graph projection from the event log \226\128\148 the \
   whole graph when resourceId is absent, one resource when present. Served by \
   the Weaver; replaces direct rebuild access, which does not survive the \
   Weaver's container \
   split.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"When \
   present, rebuild only this resource; otherwise clear and rebuild the entire \
   graph.\"},\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"}}},\"WeaverConfig\":{\"type\":\"object\",\"description\":\"Everything \
   a Weaver reads at boot: nothing in it is defaulted by the Weaver. The \
   launcher writes it for the Weaver it starts, from the knowledge base's \
   stack documents, and the Weaver reads it from the path its `--config` flag \
   names (its image passes `/etc/xynolog/weaver.json`). Whoever starts a \
   Weaver another way writes the same document: this schema is the contract, \
   and a Weaver needs no launcher. Started without `--config`, or with a path \
   that names no file, the Weaver refuses to start and says which. No secret \
   is a value here: the graph database's password is named by the environment \
   variable that holds it, and the Weaver's own service account is \
   `XYNOLOG_OIDC_CLIENT_ID` and `XYNOLOG_OIDC_CLIENT_SECRET` in its \
   environment. A document that does not validate is refused at boot, naming \
   each failing \
   field.\",\"properties\":{\"kb\":{\"$ref\":\"#/definitions/KbIdentity\"},\"gatewayUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   URL the Weaver reaches the gateway at: its route to the \
   bus.\"},\"identity\":{\"$ref\":\"#/definitions/ServiceIdentity\",\"description\":\"The \
   issuer the Weaver's service account signs in \
   at.\"},\"archivist\":{\"$ref\":\"#/definitions/ServiceAddress\",\"description\":\"Where \
   the Archivist listens. The Weaver reads the record by position from it, and \
   a resource's annotations, as its service \
   account.\"},\"graph\":{\"$ref\":\"#/definitions/GraphConfig\"},\"cursorsPath\":{\"$ref\":\"#/definitions/CursorsPath\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port the Weaver answers `/health` \
   on.\"},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"kb\",\"gatewayUrl\",\"identity\",\"archivist\",\"graph\",\"cursorsPath\",\"port\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"WeaverHealth\":{\"type\":\"object\",\"description\":\"The \
   Weaver's health answer (WEAVER.md \194\167 Health). `status` is `ok` \
   whenever the Weaver answers: it says nothing of whether the Weaver can \
   reach the gateway or the \
   graph.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"kb\":{\"$ref\":\"#/definitions/KbDid\",\"description\":\"The \
   DID of the knowledge base it serves: the one its settings name, which that \
   knowledge base said it is before the Weaver connected to the graph \
   database.\"},\"following\":{\"$ref\":\"#/definitions/FollowerFollowing\"},\"reconcile\":{\"type\":\"object\",\"description\":\"How \
   far the reconcile its first sweep is followed by has got (WEAVER.md \
   \194\167 Reconcile): the pass's `summary` when it is done, or its `error` \
   when it \
   failed.\",\"properties\":{\"phase\":{\"type\":\"string\",\"enum\":[\"pending\",\"running\",\"done\",\"failed\"]},\"summary\":{\"type\":\"object\",\"description\":\"What \
   the pass found and \
   did.\",\"properties\":{\"resourcesChecked\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many resources it \
   checked.\"},\"divergent\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many of them were divergent: the graph held them otherwise than the \
   record.\"},\"healed\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many divergent resources it \
   rebuilt.\"},\"healFailures\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many it did not heal, because the rebuild stopped at an event it could not \
   apply.\"},\"orphaned\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many orphaned views it found: resources the catalog lists and the record \
   holds no events for. Each is counted, and not \
   healed.\"}},\"required\":[\"resourcesChecked\",\"divergent\",\"healed\",\"healFailures\",\"orphaned\"],\"additionalProperties\":false},\"error\":{\"type\":\"string\",\"description\":\"Why \
   it \
   failed.\"}},\"required\":[\"phase\"],\"additionalProperties\":false}},\"required\":[\"status\",\"kb\",\"following\",\"reconcile\"],\"additionalProperties\":false},\"WorkerActiveJob\":{\"type\":\"object\",\"description\":\"The \
   job an engine holds: which it is, of what type, and since \
   when.\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"type\":{\"$ref\":\"#/definitions/JobType\"},\"since\":{\"type\":\"string\",\"format\":\"date-time\",\"description\":\"When \
   it was handed the \
   job.\"}},\"required\":[\"jobId\",\"type\",\"since\"],\"additionalProperties\":false},\"WorkerConfig\":{\"type\":\"object\",\"description\":\"Everything \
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
   client that holds its public half there. A document that does not validate \
   is refused at boot, naming each failing \
   field.\",\"properties\":{\"knowledgeBases\":{\"type\":\"array\",\"minItems\":1,\"description\":\"The \
   knowledge bases this worker does jobs for. At each it signs in, confirms \
   which knowledge base it reached and claims for its engines, apart from \
   every other: one knowledge base's trouble stops that knowledge base's work \
   alone (`contract/WORKER-SERVICE.md` \194\167 Knowledge bases). No two name \
   one `domain`, which the worker refuses at \
   boot.\",\"items\":{\"$ref\":\"#/definitions/WorkerKnowledgeBaseConfig\"}},\"modelCatalogue\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   path of a model catalogue file: what each model of a provider can take, for \
   the providers whose own APIs do not say (`google`, `openai`, `together`). A \
   worker with an engine of one of those providers refuses to start where the \
   file cannot be read, and where it states nothing of that engine's model. A \
   worker with no such engine does not read \
   it.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
   port the worker answers `/health` \
   on.\"},\"logLevel\":{\"$ref\":\"#/definitions/LogLevel\"},\"logFormat\":{\"$ref\":\"#/definitions/LogFormat\"}},\"required\":[\"knowledgeBases\",\"modelCatalogue\",\"port\",\"logLevel\",\"logFormat\"],\"additionalProperties\":false},\"WorkerEngineConfig\":{\"type\":\"object\",\"description\":\"One \
   engine a worker runs: which it is, the jobs the worker claims to do with \
   it, and where its provider is \
   reached.\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"jobs\":{\"type\":\"array\",\"minItems\":1,\"description\":\"The \
   jobs the worker claims to do with this engine, as a claim names them \
   (`job:claim`'s `accepts`): it claims with these filters and no \
   other.\",\"items\":{\"$ref\":\"#/definitions/JobFilter\"}},\"baseUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   address the provider's API is reached \
   at.\"},\"apiKeyEnv\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   environment variable holding the provider's API key, when the provider \
   requires \
   one.\"}},\"required\":[\"engine\",\"jobs\",\"baseUrl\"],\"additionalProperties\":false},\"WorkerEngineHealth\":{\"type\":\"object\",\"description\":\"One \
   engine at one knowledge base: which it is, the jobs it claims, and what its \
   claims can say of themselves (WORKER-CONTRACT \
   V1).\",\"properties\":{\"engine\":{\"$ref\":\"#/definitions/Engine\"},\"jobs\":{\"type\":\"array\",\"minItems\":1,\"description\":\"The \
   jobs it claims, as its claims state \
   them.\",\"items\":{\"$ref\":\"#/definitions/JobFilter\"}},\"lastQueuedEventAt\":{\"type\":[\"string\",\"null\"],\"format\":\"date-time\",\"description\":\"When \
   a `job:queued` last reached it, or \
   null.\"},\"lastClaimAt\":{\"type\":[\"string\",\"null\"],\"format\":\"date-time\",\"description\":\"When \
   it was last handed a job, or null. A claim answered with none pending is \
   not \
   one.\"},\"lastFinishedAt\":{\"type\":[\"string\",\"null\"],\"format\":\"date-time\",\"description\":\"When \
   a job it held last settled, or \
   null.\"},\"lastActivityAt\":{\"type\":[\"string\",\"null\"],\"format\":\"date-time\",\"description\":\"When \
   it was last active, or null.\"},\"activeJob\":{\"description\":\"The job it \
   holds, or \
   null.\",\"anyOf\":[{\"$ref\":\"#/definitions/WorkerActiveJob\"},{\"type\":\"null\"}]},\"jobsCompleted\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
   many jobs it has completed since the service \
   started.\"}},\"required\":[\"engine\",\"jobs\",\"lastQueuedEventAt\",\"lastClaimAt\",\"lastFinishedAt\",\"lastActivityAt\",\"activeJob\",\"jobsCompleted\"],\"additionalProperties\":false},\"WorkerHealth\":{\"type\":\"object\",\"description\":\"The \
   Worker service's health answer (WORKER-SERVICE H1). It answers only once a \
   knowledge base of its document is confirmed, so a 200 means it is working \
   somewhere.\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"ok\"]},\"knowledgeBases\":{\"type\":\"array\",\"minItems\":1,\"description\":\"One \
   entry for each of the document's `knowledgeBases`, in its \
   order.\",\"items\":{\"$ref\":\"#/definitions/WorkerKnowledgeBaseHealth\"}}},\"required\":[\"status\",\"knowledgeBases\"],\"additionalProperties\":false},\"WorkerKnowledgeBaseConfig\":{\"type\":\"object\",\"description\":\"One \
   knowledge base a worker does jobs for: which it is, where its gateway is, \
   the account the worker signs in as there, and the engines it offers it. The \
   worker signs in, confirms the knowledge base and claims at each knowledge \
   base apart from every \
   other.\",\"properties\":{\"domain\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   knowledge base's did:web domain, as it answers `browse:kb-requested`: which \
   knowledge base this is. The worker confirms it there before it claims, and \
   refuses a knowledge base that answers another domain, or \
   none.\"},\"gatewayUrl\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   URL the worker reaches the knowledge base's gateway at: its route to the \
   bus and to a resource's bytes, and the only address of the knowledge base \
   it holds.\"},\"identity\":{\"type\":\"object\",\"description\":\"Where the \
   worker signs in for this knowledge base, and as which \
   client.\",\"properties\":{\"issuer\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   issuer URL, exactly as tokens carry it in \
   `iss`.\"},\"clientId\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   client the issuer holds the public half of the worker's key on: the \
   worker's account at this knowledge base. It is also what the worker says it \
   is called there \
   (`principal:profile`).\"}},\"required\":[\"issuer\",\"clientId\"],\"additionalProperties\":false},\"engines\":{\"type\":\"array\",\"minItems\":1,\"description\":\"The \
   engines the worker offers this knowledge base, and the jobs it does with \
   each: its own choice, on its own providers' keys. It claims each engine's \
   jobs there for it, so a job no engine here is used for is not claimed at \
   this knowledge \
   base.\",\"items\":{\"$ref\":\"#/definitions/WorkerEngineConfig\"}}},\"required\":[\"domain\",\"gatewayUrl\",\"identity\",\"engines\"],\"additionalProperties\":false},\"WorkerKnowledgeBaseHealth\":{\"type\":\"object\",\"description\":\"One \
   knowledge base the worker serves, as its health says it. `did` and \
   `engines` are there while it is `working`, and only \
   then.\",\"properties\":{\"domain\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   entry's \
   `domain`.\"},\"state\":{\"type\":\"string\",\"enum\":[\"starting\",\"working\",\"refused\"],\"description\":\"`starting`: \
   signing in, opening its stream, confirming it, or waiting to start again. \
   `working`: confirmed, its engines claiming. `refused`: refused, until the \
   service is started \
   again.\"},\"did\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
   agent's DID at this knowledge base, as its gateway named \
   it.\"},\"engines\":{\"type\":\"array\",\"minItems\":1,\"description\":\"One \
   entry for each of the entry's engines, in its \
   order.\",\"items\":{\"$ref\":\"#/definitions/WorkerEngineHealth\"}}},\"required\":[\"domain\",\"state\"],\"additionalProperties\":false},\"YieldCloneCreateCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to create a cloned resource from a clone token. Bytes are stored by \
   the upload path BEFORE this command is emitted, because bytes travel over \
   HTTP and never over the bus \226\128\148 the command carries the storage \
   coordinates, never \
   content.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"token\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"type\":\"string\",\"description\":\"Where \
   the caller already wrote the clone's bytes \226\128\148 an instruction, not \
   a copy of the stored fact (that lives on the primary Representation). Bytes \
   are stored through the byte door BEFORE this command is sent, so this names \
   an existing file. Working-tree URI, only file:// is \
   supported.\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"archiveOriginal\":{\"type\":\"boolean\"}},\"required\":[\"token\",\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\"]},\"YieldCloneCreated\":{\"type\":\"object\",\"description\":\"Success \
   response after creating a cloned \
   resource.\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/YieldedResource\"}},\"required\":[\"response\"]},\"YieldClonePersistCommand\":{\"type\":\"object\",\"description\":\"Command: \
   stow an already-uploaded clone's bytes and append `yield:cloned`.\\n\\nThe \
   INNER half of the clone flow. `yield:clone-create` reaches the \
   CloneTokenManager, which alone can validate the token and read the source's \
   entity types; it then emits this so the Stower \226\128\148 the only \
   appendEvent caller \226\128\148 writes the domain event.\\n\\nDistinct from \
   `yield:create` because a clone is a distinct operation, not a creation with \
   an extra field. It REQUIRES a parent, and that requirement is what a \
   separate command expresses: an optional `parentResourceId` on the create \
   command could not say that a clone without a parent is not a clone. \
   `ResourceClonedPayload` requires it for the same reason.\\n\\nGenerated \
   resources are NOT clones: they carry provenance in `generatedFrom` and stay \
   on \
   `yield:create`.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Injected \
   by the gateway from the authenticated principal; never supplied by a wire \
   caller.\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"type\":\"string\",\"description\":\"The \
   caller's instruction for WHERE the bytes are \226\128\148 the uploader \
   wrote them before emitting this. The stored location lives on the clone's \
   primary Representation, the one home of a storage \
   URI.\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"language\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"description\":\"Inherited \
   from the source resource by the CloneTokenManager, which is the only party \
   that knows the token is \
   valid.\",\"items\":{\"type\":\"string\"}},\"parentResourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource this one is cloned FROM. Required: it is what makes this a clone \
   rather than a \
   creation.\"}},\"required\":[\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\",\"parentResourceId\"]},\"YieldClonePersistOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after cloning a resource, matched to the originating command by \
   correlationId.\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/YieldedResource\",\"description\":\"The \
   clone's identity \226\128\148 a new resource, distinct from its \
   parent.\"}},\"required\":[\"response\"]},\"YieldCloneResourceRequest\":{\"type\":\"object\",\"description\":\"Bus \
   command to request cloning a resource using a clone \
   token.\",\"properties\":{\"token\":{\"type\":\"string\"}},\"required\":[\"token\"]},\"YieldCloneTokenRequest\":{\"type\":\"object\",\"description\":\"Bus \
   command to request a clone token for a \
   resource.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]},\"YieldCreateCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to create a yielded resource in the knowledge \
   base.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   emitter's capabilities (the token's `roles`), injected by the /bus/emit \
   gateway. Clients do not set this. An emitter carrying the worker role must \
   cite the job this resource fulfils in `jobId`; the Stower refuses the \
   create \
   otherwise.\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\",\"description\":\"The \
   job this resource fulfils. Required when the emitter carries the worker \
   role; absent for self-initiated work (a person, or an agent acting on its \
   own). The knowledge base derives who requested this resource from the cited \
   job's own events \226\128\148 the emitter never says who the work was \
   for.\"},\"name\":{\"type\":\"string\"},\"storageUri\":{\"type\":\"string\",\"description\":\"The \
   caller's instruction for WHERE the bytes are \226\128\148 not a copy of the \
   stored fact. The stored location lives on the resource's primary \
   Representation (`Representation.storageUri`), which is its single home; \
   this field is the message that puts it there. Working-tree URI, only \
   file:// is supported (e.g. \
   file://docs/overview.md).\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"format\":{\"$ref\":\"#/definitions/ContentFormat\"},\"language\":{\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"type\":\"boolean\"},\"generatedFrom\":{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\"}}},\"generationPrompt\":{\"type\":\"string\"},\"generator\":{\"$ref\":\"#/definitions/OneOrMoreAgents\",\"description\":\"The \
   Software peer that produced the content, when software did. Its identity \
   must be the emitter's own \226\128\148 the knowledge base refuses a \
   generator naming anyone else, and supplies it from the verified emitter \
   when omitted. `creator` and `wasAttributedTo` are never sent; the knowledge \
   base derives them from the emitter and the cited \
   job.\"}},\"required\":[\"name\",\"storageUri\",\"contentChecksum\",\"byteSize\",\"format\"]},\"YieldCreateOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after creating a yielded resource, matched to the originating command \
   by \
   correlationId.\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/YieldedResource\",\"description\":\"The \
   created resource's \
   identity.\"}},\"required\":[\"response\"]},\"YieldJobCompleteCommand\":{\"type\":\"object\",\"description\":\"A \
   `yield` job's worker says the job is complete, with what a `yield` job \
   reports.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"attempt\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"Which \
   attempt produced this event, 1-based (a first run is 1). ALWAYS present: \
   the queue re-runs a failed job silently, so an operator reading progress or \
   a terminal record has no other way to tell a re-run from a first run \
   \226\128\148 and provider spend, already counted in \
   xynolog_inference_tokens_total, cannot be attributed to a repeated document \
   without it. Stated rather than inferred from absence, because 'attempt 1' \
   is a fact the emitter always \
   knows.\"},\"annotationId\":{\"$ref\":\"#/definitions/AnnotationId\",\"description\":\"The \
   annotation the job's context was focused on, when it was focused on one. \
   Lets a client route the completion to that \
   annotation.\"},\"result\":{\"$ref\":\"#/definitions/YieldJobResult\"},\"durability\":{\"$ref\":\"#/definitions/DurabilityEvidence\"}},\"required\":[\"resourceId\",\"jobId\",\"jobType\"]},\"YieldJobCreateCommand\":{\"type\":\"object\",\"description\":\"Create \
   a `yield` job: make a resource from a gathered context. It names no \
   resource of its own: the job is about the resource its context focuses on, \
   which the Dispatcher reads from \
   `params.context.focus`.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   emitter's verified DID, injected by the gateway. Clients do not set \
   this.\"},\"_roles\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
   emitter's roles, injected by the gateway when it has any. Clients do not \
   set \
   this.\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"params\":{\"$ref\":\"#/definitions/GenerationJobParams\"}},\"required\":[\"jobType\",\"params\"],\"additionalProperties\":false},\"YieldJobDone\":{\"type\":\"object\",\"description\":\"What \
   a `yield` job reports when it has made its resource. The worker creates the \
   resource first (the create round trip returns its id), then emits \
   job:complete carrying it, so resourceId is always present on the \
   wire.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"ID \
   of the generated resource, obtained by the worker from the create \
   round-trip before job:complete is \
   emitted\"},\"resourceName\":{\"type\":\"string\",\"description\":\"Name of \
   the generated \
   resource\"},\"truncated\":{\"type\":\"boolean\",\"description\":\"True when \
   the model stopped at the maxTokens ceiling \226\128\148 the artifact is cut \
   off, not complete. Derived at the producer from the provider's stopReason \
   ('max_tokens' \226\134\146 true); required because the worker always \
   knows.\"}},\"required\":[\"resourceId\",\"resourceName\",\"truncated\"],\"additionalProperties\":false},\"YieldJobFilter\":{\"type\":\"object\",\"description\":\"`yield` \
   jobs.\",\"properties\":{\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]}},\"required\":[\"jobType\"],\"additionalProperties\":false},\"YieldJobQueuedEvent\":{\"type\":\"object\",\"description\":\"A \
   pending `yield` job, announced with what it is asked to make and without \
   its \
   `context`.\",\"properties\":{\"jobId\":{\"$ref\":\"#/definitions/JobId\"},\"jobType\":{\"type\":\"string\",\"enum\":[\"yield\"]},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\",\"description\":\"The \
   resource the job is \
   about.\"},\"userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"The \
   DID of the principal whose `job:create` created the \
   job.\"},\"params\":{\"$ref\":\"#/definitions/GenerationJobRequest\"}},\"required\":[\"jobId\",\"jobType\",\"resourceId\",\"userId\",\"params\"]},\"YieldJobResult\":{\"description\":\"What \
   a `yield` job reports when it concludes without failing: the resource it \
   made, or a decline. Neither names its kind: a decline is the one with \
   `declined`.\",\"oneOf\":[{\"$ref\":\"#/definitions/YieldJobDone\"},{\"$ref\":\"#/definitions/JobDeclined\"}]},\"YieldUpdateCommand\":{\"type\":\"object\",\"description\":\"Bus \
   command to update a yielded resource's storage \
   content.\",\"properties\":{\"_userId\":{\"$ref\":\"#/definitions/UserId\",\"description\":\"Authenticated \
   user's DID, injected by the /bus/emit gateway. Clients do not set \
   this.\"},\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"},\"storageUri\":{\"type\":\"string\",\"description\":\"The \
   caller's instruction for WHERE the bytes are \226\128\148 not a copy of the \
   stored fact. The stored location lives on the resource's primary \
   Representation (`Representation.storageUri`), which is its single home; \
   this field is the message that puts it there. Working-tree URI, only \
   file:// is supported (e.g. \
   file://docs/overview.md).\"},\"contentChecksum\":{\"type\":\"string\"},\"byteSize\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourceId\",\"storageUri\",\"contentChecksum\",\"byteSize\"]},\"YieldUpdateOk\":{\"type\":\"object\",\"description\":\"Success \
   reply after updating a yielded resource, matched to the originating command \
   by \
   correlationId.\",\"properties\":{\"response\":{\"$ref\":\"#/definitions/YieldedResource\",\"description\":\"The \
   updated resource's \
   identity.\"}},\"required\":[\"response\"]},\"YieldedResource\":{\"type\":\"object\",\"description\":\"The \
   resource a yield command wrote, by its \
   id.\",\"properties\":{\"resourceId\":{\"$ref\":\"#/definitions/ResourceId\"}},\"required\":[\"resourceId\"]}}}"
[@@ocaml.doc
  "The gateway's component schemas and the services' own, as JSON Schema draft \
   7 under definitions, where each reference names its schema: what a service \
   validates a request, a bus payload and its configuration against."]

let control_schemas : (string * string) list =
  [
    ( "https://xynolog.org/protocol/AboutParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AboutParams.json\",\"title\":\"AboutParams\",\"type\":\"object\",\"description\":\"launcher.about's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/AboutResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AboutResult.json\",\"title\":\"AboutResult\",\"type\":\"object\",\"description\":\"What \
       the launcher is. A client asks this first, to learn whether it speaks \
       to the launcher it \
       found.\",\"properties\":{\"version\":{\"type\":\"string\",\"description\":\"The \
       version stamped into the launcher at build. Absent from a development \
       build, which states \
       none.\"},\"development\":{\"type\":\"boolean\",\"description\":\"Whether \
       this is a development build: one with no version \
       stamped.\"},\"commit\":{\"type\":\"string\",\"description\":\"The \
       commit it was built from, when \
       stamped.\"},\"built\":{\"type\":\"string\",\"description\":\"When it \
       was built, when \
       stamped.\"},\"apiVersions\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"Each \
       version of the control API it speaks. A client that speaks none of them \
       stops \
       here.\"},\"imageRegistry\":{\"type\":\"string\",\"description\":\"The \
       registry its catalog's images come \
       from.\"},\"runtimes\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/RuntimeState.json\"},\"description\":\"Each \
       container runtime it drives, in the order it prefers them, and whether \
       this machine has \
       it.\"}},\"required\":[\"development\",\"apiVersions\",\"imageRegistry\",\"runtimes\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ApiVersion.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ApiVersion.json\",\"title\":\"ApiVersion\",\"type\":\"string\",\"const\":\"control.xynolog.org/v1alpha1\",\"description\":\"The \
       group and version of the control API. Every request's params state it; \
       a launcher refuses a version it does not speak with \
       control.unsupported-api-version, and names the ones it does.\"}" );
    ( "https://xynolog.org/protocol/AuthLoginParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AuthLoginParams.json\",\"title\":\"AuthLoginParams\",\"type\":\"object\",\"description\":\"auth.login's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"Keep \
       to the local stacks, as --runtime \
       does.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/AuthLoginResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AuthLoginResult.json\",\"title\":\"AuthLoginResult\",\"type\":\"object\",\"description\":\"A \
       completed sign-in, kept in the launcher's sign-in store. No token is in \
       it.\",\"properties\":{\"key\":{\"type\":\"string\",\"description\":\"The \
       stack's key in the sign-in \
       store.\"},\"who\":{\"type\":\"string\",\"description\":\"Who the \
       gateway says is signed in: their email, else their \
       DID.\"},\"issuer\":{\"type\":\"string\",\"description\":\"The issuer \
       the knowledge base named, where the person signed \
       in.\"}},\"required\":[\"key\",\"who\",\"issuer\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/AuthLogoutParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AuthLogoutParams.json\",\"title\":\"AuthLogoutParams\",\"type\":\"object\",\"description\":\"auth.logout's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"Keep \
       to the local stacks, as --runtime \
       does.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/AuthLogoutResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/AuthLogoutResult.json\",\"title\":\"AuthLogoutResult\",\"type\":\"object\",\"description\":\"The \
       launcher's session for a stack, ended. Desktop's own session is not \
       touched.\",\"properties\":{\"key\":{\"type\":\"string\",\"description\":\"The \
       stack's key in the sign-in store. Absent when no stack is \
       recorded.\"},\"wasSignedIn\":{\"type\":\"boolean\",\"description\":\"Whether \
       a session was stored. false: nothing was \
       done.\"},\"revoked\":{\"type\":\"boolean\",\"description\":\"Whether \
       the issuer revoked the session's refresh token. false with wasSignedIn: \
       the local token is forgotten, and the refresh token stays valid at the \
       issuer until it \
       expires.\"}},\"required\":[\"wasSignedIn\",\"revoked\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Cancelled.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Cancelled.json\",\"title\":\"Cancelled\",\"type\":\"object\",\"description\":\"The \
       client gives up on one of its requests. The launcher answers that \
       request with control.cancelled, unless it has answered it already; a \
       cancellation of a request it does not know is \
       ignored.\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"reason\":{\"type\":\"string\",\"description\":\"Why, \
       for the launcher's \
       diagnostics.\"}},\"required\":[\"requestId\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/CodespaceRoot.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/CodespaceRoot.json\",\"title\":\"CodespaceRoot\",\"type\":\"object\",\"description\":\"A \
       codespace root: a codespace stack recorded on this \
       machine.\",\"properties\":{\"placement\":{\"type\":\"string\",\"enum\":[\"codespace\"],\"description\":\"Its \
       stack runs in a GitHub codespace whose knowledge base is forwarded \
       here.\"},\"repo\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/repo\"},\"codespace\":{\"type\":\"string\",\"description\":\"The \
       codespace's \
       name.\"},\"registered\":{\"type\":\"boolean\",\"description\":\"Whether \
       the registry (roots.json) records \
       it.\"},\"running\":{\"type\":\"boolean\",\"description\":\"Whether a \
       stack of it is recorded on this \
       machine.\"},\"did\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/did\"},\"siteName\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/siteName\"},\"codespaceState\":{\"type\":\"string\",\"description\":\"GitHub's \
       word for the codespace's state (Available, Shutdown), when gh \
       answered.\"},\"forwardPort\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
       port on this machine its knowledge base is forwarded to, when one is \
       recorded.\"},\"forwarded\":{\"type\":\"boolean\",\"description\":\"Whether \
       the recorded forward is \
       alive.\"},\"reachable\":{\"type\":\"boolean\",\"description\":\"Whether \
       its knowledge base answers through the \
       forward.\"}},\"required\":[\"placement\",\"repo\",\"codespace\",\"registered\",\"running\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ErrorData.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ErrorData.json\",\"title\":\"ErrorData\",\"type\":\"object\",\"description\":\"The \
       data of a control error: the launcher's code for the failure, one of \
       specs/src/errors/codes.json's control group, and what a client can act \
       on. A request's failure is never only a \
       message.\",\"properties\":{\"code\":{\"type\":\"string\",\"x-xynolog-codes\":[\"control\"],\"description\":\"Why \
       the request failed: a code of the control group of \
       specs/src/errors/codes.json.\"},\"retryable\":{\"type\":\"boolean\",\"description\":\"Whether \
       the same request can succeed sent again unchanged, once something \
       outside it changes: a start finishes, a runtime is installed, a stack \
       comes \
       up.\"},\"fields\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/FieldFault.json\"},\"description\":\"For \
       params the contract refuses: each fault, where it \
       is.\"},\"choices\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\"},\"description\":\"For \
       control.target-required and control.target-ambiguous: each target the \
       request could have meant, to send again with \
       one.\"},\"supported\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"For \
       control.unsupported-api-version: each version this launcher \
       speaks.\"},\"mayStillRun\":{\"type\":\"boolean\",\"description\":\"For \
       a cancelled stack.start: whether services the start launched may still \
       be running. The launcher stops waiting, and stops \
       nothing.\"}},\"required\":[\"code\",\"retryable\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/FieldFault.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/FieldFault.json\",\"title\":\"FieldFault\",\"type\":\"object\",\"description\":\"One \
       fault in a request's params, named where it \
       is.\",\"properties\":{\"field\":{\"type\":\"string\",\"description\":\"Where \
       in the params the fault is, as a JSON pointer (RFC 6901); empty for the \
       params as a \
       whole.\"},\"message\":{\"type\":\"string\",\"description\":\"What is \
       wrong \
       there.\"}},\"required\":[\"field\",\"message\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/IdentityUser.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUser.json\",\"title\":\"IdentityUser\",\"type\":\"object\",\"description\":\"An \
       account in a knowledge base's launcher-managed identity realm. \
       Passwords and tokens are never \
       included.\",\"properties\":{\"email\":{\"type\":\"string\",\"description\":\"The \
       account's sign-in name, normally its email \
       address.\"},\"identity\":{\"type\":\"string\",\"description\":\"The \
       identity the account acts under in \
       Xynolog.\"},\"enabled\":{\"type\":\"boolean\",\"description\":\"Whether \
       the identity provider currently allows this account to sign \
       in.\"}},\"required\":[\"email\",\"identity\",\"enabled\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/IdentityUseraddParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUseraddParams.json\",\"title\":\"IdentityUseraddParams\",\"type\":\"object\",\"description\":\"Create \
       one account in the launcher-managed Keycloak realm for a specific local \
       knowledge \
       base.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/LocalTarget.json\"},\"email\":{\"type\":\"string\",\"minLength\":3,\"description\":\"The \
       email address that will sign in to this knowledge \
       base.\"},\"password\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       user's password. Secret: carried only in this local control request, \
       never in progress, diagnostics, or persistent \
       state.\"},\"generatePassword\":{\"type\":\"boolean\",\"description\":\"Generate \
       a random password in the launcher and return it once in the \
       result.\"}},\"required\":[\"apiVersion\",\"target\",\"email\",\"generatePassword\"],\"additionalProperties\":false,\"oneOf\":[{\"required\":[\"password\"],\"properties\":{\"generatePassword\":{\"const\":false}}},{\"properties\":{\"generatePassword\":{\"const\":true}},\"not\":{\"required\":[\"password\"]}}]}"
    );
    ( "https://xynolog.org/protocol/IdentityUseraddResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUseraddResult.json\",\"title\":\"IdentityUseraddResult\",\"type\":\"object\",\"description\":\"The \
       created account's sign-in identity. A generated password is present \
       only in this one answer and is not stored by the \
       launcher.\",\"properties\":{\"email\":{\"type\":\"string\",\"description\":\"The \
       account's email \
       address.\"},\"identity\":{\"type\":\"string\",\"description\":\"The \
       identity the account acts under in \
       Xynolog.\"},\"created\":{\"type\":\"boolean\",\"description\":\"Whether \
       a new account was \
       created.\"},\"generatedPassword\":{\"type\":\"string\",\"description\":\"The \
       generated password, returned once so the operator can share it with the \
       user. Absent when the operator supplied the \
       password.\"}},\"required\":[\"email\",\"identity\",\"created\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/IdentityUsersListParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUsersListParams.json\",\"title\":\"IdentityUsersListParams\",\"type\":\"object\",\"description\":\"List \
       accounts in one local knowledge base's launcher-managed Keycloak \
       realm.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/LocalTarget.json\"}},\"required\":[\"apiVersion\",\"target\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/IdentityUsersListResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/IdentityUsersListResult.json\",\"title\":\"IdentityUsersListResult\",\"type\":\"object\",\"description\":\"Accounts \
       in the selected knowledge base's launcher-managed identity \
       realm.\",\"properties\":{\"users\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/IdentityUser.json\"},\"description\":\"Accounts, \
       sorted by sign-in \
       name.\"}},\"required\":[\"users\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/KnowledgeBaseStatus.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/KnowledgeBaseStatus.json\",\"title\":\"KnowledgeBaseStatus\",\"type\":\"object\",\"description\":\"One \
       knowledge base's stack as xynolog status reads it: what it is, where it \
       runs, and each of its own services. The services every knowledge base \
       shares are reported once, in the snapshot's shared \
       list.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"What \
       the snapshot calls the knowledge base: the last segment of its DID, or \
       the whole DID where two would share one, or its \
       key.\"},\"key\":{\"type\":\"string\",\"description\":\"The knowledge \
       base's key on this machine, which names its containers and its \
       state.\"},\"recorded\":{\"type\":\"boolean\",\"description\":\"Whether \
       a stack of it is recorded. When none is, its services are found by \
       name.\"},\"placement\":{\"$ref\":\"https://xynolog.org/protocol/KbPlacement.json\"},\"root\":{\"type\":\"string\",\"description\":\"Its \
       clone, for a local \
       stack.\"},\"repo\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/repo\"},\"did\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/did\"},\"siteName\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/siteName\"},\"identityError\":{\"type\":\"string\",\"description\":\"Why \
       its identity could not be read from its clone, when it could \
       not.\"},\"kb\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json\",\"description\":\"The \
       knowledge base as the discovery document publishes it, when it \
       does.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       runtime its record \
       names.\"},\"gateway\":{\"type\":\"string\",\"description\":\"The base \
       URL of its gateway, from its \
       record.\"},\"secretStore\":{\"type\":\"string\",\"description\":\"Where \
       the values the launcher generates for it are kept, as xynolog settings \
       secret-store describes \
       it.\"},\"lan\":{\"type\":\"string\",\"description\":\"This machine's \
       address on the network, when the stack is started with network \
       lan.\"},\"starting\":{\"type\":\"boolean\",\"description\":\"Whether a \
       xynolog start of it holds its start lock: its services are not ready, \
       whatever they \
       report.\"},\"session\":{\"$ref\":\"https://xynolog.org/protocol/Session.json\"},\"healthy\":{\"type\":\"boolean\",\"description\":\"Whether \
       each of its counted services, and the issuer it signs in at, \
       answers.\"},\"services\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceStatus.json\"},\"description\":\"Its \
       own services, group by group, then the issuer it signs in at. Empty for \
       a codespace's, whose services its own launcher \
       reports.\"},\"workload\":{\"$ref\":\"https://xynolog.org/protocol/WorkloadStatus.json\",\"description\":\"The \
       ledger and job queue readings the launcher can attribute to this \
       knowledge base. A missing reading means the Collector has not reported \
       that metric, not that its value is \
       zero.\"}},\"required\":[\"name\",\"key\",\"recorded\",\"placement\",\"starting\",\"healthy\",\"services\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LocalRoot.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LocalRoot.json\",\"title\":\"LocalRoot\",\"type\":\"object\",\"description\":\"A \
       local root: a clone of a knowledge base on this machine, registered, \
       running, or \
       both.\",\"properties\":{\"placement\":{\"type\":\"string\",\"enum\":[\"local\"],\"description\":\"Its \
       stack runs on this \
       machine.\"},\"path\":{\"type\":\"string\",\"description\":\"The clone's \
       path.\"},\"present\":{\"type\":\"boolean\",\"description\":\"Whether \
       the directory exists. A registered root whose directory is gone is \
       kept, and says \
       so.\"},\"current\":{\"type\":\"string\",\"description\":\"How the \
       control server's own directory selects it, when it does \226\128\148 \
       standing in it (cwd), or \
       XYNOLOG_ROOT.\",\"enum\":[\"cwd\",\"xynolog-root\"]},\"registered\":{\"type\":\"boolean\",\"description\":\"Whether \
       the registry (roots.json) records \
       it.\"},\"running\":{\"type\":\"boolean\",\"description\":\"Whether a \
       stack of it is recorded on this \
       machine.\"},\"lastUsed\":{\"type\":\"string\",\"description\":\"When a \
       command last used it, in RFC 3339, as the registry records \
       it.\"},\"did\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/did\"},\"siteName\":{\"$ref\":\"https://xynolog.org/protocol/DiscoveredKB.json#/properties/siteName\"},\"identityError\":{\"type\":\"string\",\"description\":\"Why \
       its identity could not be read from its clone, when it could \
       not.\"},\"config\":{\"type\":\"string\",\"description\":\"The Inference \
       document a start of it runs, as the registry records \
       it.\"},\"configs\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"When \
       its directory is present: the Inference documents its clone has, as \
       start --config names \
       them.\"}},\"required\":[\"placement\",\"path\",\"present\",\"registered\",\"running\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LocalTarget.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LocalTarget.json\",\"title\":\"LocalTarget\",\"type\":\"object\",\"description\":\"A \
       local knowledge base, named explicitly: the operations that act on one \
       local stack and never resolve one for the caller (identity \
       administration, a service's \
       run).\",\"properties\":{\"kind\":{\"type\":\"string\",\"const\":\"local\",\"description\":\"Only \
       a local \
       stack.\"},\"root\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       knowledge base's clone, by its \
       path.\"}},\"required\":[\"kind\",\"root\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LogRecord.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LogRecord.json\",\"title\":\"LogRecord\",\"type\":\"object\",\"description\":\"One \
       line one of a stack's services wrote. The launcher removes from it each \
       secret value the launcher generated or read; anything else the service \
       wrote is the client's to handle. The launcher keeps no \
       copy.\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"service\":{\"$ref\":\"https://xynolog.org/protocol/ServiceRole.json\",\"description\":\"The \
       role whose container wrote the \
       line.\"},\"stream\":{\"$ref\":\"https://xynolog.org/protocol/OutputStream.json\",\"description\":\"Which \
       of the container's streams the line was \
       on.\"},\"line\":{\"type\":\"string\",\"description\":\"The line, \
       without its \
       newline.\"},\"receivedAt\":{\"type\":\"string\",\"description\":\"When \
       the launcher read the line, in RFC 3339 with its fraction: a \
       container's own lines carry the time it wrote them, if \
       any.\",\"minLength\":1}},\"required\":[\"requestId\",\"service\",\"stream\",\"line\",\"receivedAt\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LogsFollowParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LogsFollowParams.json\",\"title\":\"LogsFollowParams\",\"type\":\"object\",\"description\":\"logs.follow's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"Keep \
       to the local stacks, as --runtime \
       does.\"},\"service\":{\"type\":\"string\",\"description\":\"Just this \
       service's container, as --service names it. Absent: each Xynolog \
       service the stack \
       runs.\",\"minLength\":1}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/LogsFollowResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LogsFollowResult.json\",\"title\":\"LogsFollowResult\",\"type\":\"object\",\"description\":\"A \
       follow whose every source ended on its own. A follow the client cancels \
       is answered with \
       control.cancelled.\",\"properties\":{\"services\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceRole.json\"},\"description\":\"The \
       roles whose containers were \
       followed.\"}},\"required\":[\"services\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/OutputStream.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/OutputStream.json\",\"title\":\"OutputStream\",\"type\":\"string\",\"enum\":[\"stdout\",\"stderr\"],\"description\":\"Which \
       of a container's streams a line was on.\"}" );
    ( "https://xynolog.org/protocol/Progress.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Progress.json\",\"title\":\"Progress\",\"type\":\"object\",\"description\":\"One \
       line of what an operation is doing, as the command line would tell a \
       person, without colour. A secret value the launcher generated or read \
       never appears in \
       one.\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"kind\":{\"type\":\"string\",\"description\":\"What \
       the line is: narration (log, note), an outcome (ok, warn, fail), a \
       heading (banner, section), a timestamp (stamp), a runtime command about \
       to run (command), or text the operation printed \
       (output).\",\"enum\":[\"log\",\"note\",\"ok\",\"warn\",\"fail\",\"banner\",\"section\",\"stamp\",\"command\",\"output\"]},\"text\":{\"type\":\"string\",\"description\":\"The \
       line.\"}},\"required\":[\"requestId\",\"kind\",\"text\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RequestId.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RequestId.json\",\"title\":\"RequestId\",\"type\":[\"string\",\"integer\"],\"minimum\":-9007199254740991,\"maximum\":9007199254740991,\"description\":\"The \
       request a notification is about: the JSON-RPC id its client gave it, as \
       the client gave it.\"}" );
    ( "https://xynolog.org/protocol/Root.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Root.json\",\"title\":\"Root\",\"description\":\"One \
       knowledge base this machine knows: a registered or running local clone, \
       or a codespace stack recorded here. Registration, the directory, the \
       stack and the forward are separate facts, each stated as it is. Told \
       apart by `placement`, a KbPlacement: a local root names its clone's \
       path, and a codespace root its repository and \
       codespace.\",\"oneOf\":[{\"$ref\":\"https://xynolog.org/protocol/LocalRoot.json\"},{\"$ref\":\"https://xynolog.org/protocol/CodespaceRoot.json\"}],\"discriminator\":{\"propertyName\":\"placement\",\"mapping\":{\"local\":\"https://xynolog.org/protocol/LocalRoot.json\",\"codespace\":\"https://xynolog.org/protocol/CodespaceRoot.json\"}}}"
    );
    ( "https://xynolog.org/protocol/RootsForgetParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsForgetParams.json\",\"title\":\"RootsForgetParams\",\"type\":\"object\",\"description\":\"roots.forget's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"root\":{\"type\":\"string\",\"description\":\"The registered \
       root to forget: its path, or its basename when only one registered root \
       has \
       it.\",\"minLength\":1}},\"required\":[\"apiVersion\",\"root\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RootsForgetResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsForgetResult.json\",\"title\":\"RootsForgetResult\",\"type\":\"object\",\"description\":\"A \
       forgotten registry row. Only the row is removed: no file of the clone, \
       and none of its persistent stack \
       state.\",\"properties\":{\"path\":{\"type\":\"string\",\"description\":\"The \
       forgotten root's \
       path.\"},\"directoryMissing\":{\"type\":\"boolean\",\"description\":\"Whether \
       its directory was already \
       gone.\"},\"persistentState\":{\"type\":\"string\",\"description\":\"The \
       key whose persistent stack state remains, when some does and no \
       surviving root shares its DID: xynolog clean --root <key> removes \
       it.\"}},\"required\":[\"path\",\"directoryMissing\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RootsInitParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsInitParams.json\",\"title\":\"RootsInitParams\",\"type\":\"object\",\"description\":\"roots.init's \
       params: the local directory, permanent identity, and optional \
       configuration inputs xynolog init \
       takes.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\"},\"path\":{\"type\":\"string\",\"description\":\"Existing \
       local directory in which to create the knowledge \
       base.\",\"minLength\":1},\"domain\":{\"type\":\"string\",\"description\":\"The \
       permanent did:web domain, in colon-path form, such as \
       owner.github.io:repo.\",\"minLength\":1},\"name\":{\"type\":\"string\",\"description\":\"Project \
       name. Absent: the directory \
       basename.\",\"minLength\":1},\"siteName\":{\"type\":\"string\",\"description\":\"Human-readable \
       site name. Absent: the project \
       name.\",\"minLength\":1},\"inference\":{\"type\":\"string\",\"description\":\"Inference \
       provider for the generated local stack \
       documents.\",\"enum\":[\"anthropic\",\"ollama\"]},\"model\":{\"type\":\"string\",\"description\":\"The \
       primary model bound to roles and \
       jobs.\",\"minLength\":1},\"modelLight\":{\"type\":\"string\",\"description\":\"A \
       light model example emitted in the generated \
       config.\",\"minLength\":1},\"embedding\":{\"type\":\"string\",\"description\":\"Ollama \
       embedding model name, without the ollama: \
       prefix.\",\"minLength\":1},\"configName\":{\"type\":\"string\",\"description\":\"Inference \
       document name. Absent: the provider \
       name.\",\"minLength\":1},\"anthropicEndpoint\":{\"type\":\"string\",\"description\":\"Anthropic \
       API base \
       URL.\",\"minLength\":1},\"ollamaBase\":{\"type\":\"string\",\"description\":\"Local \
       Ollama API base \
       URL.\",\"minLength\":1},\"ollamaRegistry\":{\"type\":\"string\",\"description\":\"Ollama \
       registry base \
       URL.\",\"minLength\":1}},\"required\":[\"apiVersion\",\"path\",\"domain\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RootsInitResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsInitResult.json\",\"title\":\"RootsInitResult\",\"type\":\"object\",\"description\":\"The \
       local directory where xynolog init created and registered the knowledge \
       base.\",\"properties\":{\"path\":{\"type\":\"string\",\"minLength\":1}},\"required\":[\"path\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/RootsListParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsListParams.json\",\"title\":\"RootsListParams\",\"type\":\"object\",\"description\":\"roots.list's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/RootsListResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RootsListResult.json\",\"title\":\"RootsListResult\",\"type\":\"object\",\"description\":\"Every \
       knowledge base this machine knows, as xynolog roots lists them: the \
       local roots first, then the codespace \
       stacks.\",\"properties\":{\"roots\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/Root.json\"},\"description\":\"Each \
       root.\"},\"warnings\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"What \
       xynolog roots warns of without failing: an invalid XYNOLOG_ROOT, a \
       clone whose project file is \
       refused.\"}},\"required\":[\"roots\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/RunInstance.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RunInstance.json\",\"title\":\"RunInstance\",\"type\":\"string\",\"pattern\":\"^[a-z0-9]+(-[a-z0-9]+)*$\",\"description\":\"A \
       run's instance, by the name its caller gave it: unique among the \
       target's instances that run on this machine. A second dispatcher beside \
       the first is another instance. The launcher names the instance's \
       container from the target's key and this name.\"}" );
    ( "https://xynolog.org/protocol/RunService.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RunService.json\",\"title\":\"RunService\",\"type\":\"string\",\"enum\":[\"archivist\",\"dispatcher\",\"gateway\",\"librarian\",\"smelter\",\"weaver\",\"worker\"],\"description\":\"One \
       of a knowledge base's own services, which service.run runs: the seven \
       Xynolog services, as service-telemetry/telemetry.json names them. The \
       reader holds the two lists to each other.\"}" );
    ( "https://xynolog.org/protocol/Runtime.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Runtime.json\",\"title\":\"Runtime\",\"type\":\"string\",\"enum\":[\"container\",\"docker\",\"podman\"],\"description\":\"A \
       container runtime the launcher drives, as --runtime names it: Apple \
       container, Docker or Podman.\"}" );
    ( "https://xynolog.org/protocol/RuntimeState.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/RuntimeState.json\",\"title\":\"RuntimeState\",\"type\":\"object\",\"description\":\"One \
       container runtime the launcher drives, and whether this machine has \
       it.\",\"properties\":{\"name\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\"},\"found\":{\"type\":\"boolean\",\"description\":\"Whether \
       it is on the launcher's \
       PATH.\"}},\"required\":[\"name\",\"found\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceGroup.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceGroup.json\",\"title\":\"ServiceGroup\",\"type\":\"string\",\"enum\":[\"record\",\"index\",\"issuer\",\"knowledge-workers\",\"providers\",\"telemetry\"],\"description\":\"A \
       group of services, as xynolog status reports them and --group names \
       them: a knowledge base's record and its index, the issuer that signs \
       its accounts in, the knowledge workers where people and agents work on \
       it, the providers of its models, and the telemetry that watches them \
       all.\"}" );
    ( "https://xynolog.org/protocol/ServiceHostParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceHostParams.json\",\"title\":\"ServiceHostParams\",\"type\":\"object\",\"description\":\"service.host's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the one the \
       stack's record names, else the first installed \
       one.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceHostResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceHostResult.json\",\"title\":\"ServiceHostResult\",\"type\":\"object\",\"description\":\"Where \
       this machine and a run's instance meet, under a runtime: the address \
       the launcher publishes an instance's ports on, and the address the \
       instance reaches this machine's listeners at. A caller writes it into a \
       document before the \
       run.\",\"properties\":{\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\"},\"address\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       host address: an IP address or a host name, as the launcher's own stack \
       dials it under this \
       runtime.\"}},\"required\":[\"runtime\",\"address\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceOutput.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceOutput.json\",\"title\":\"ServiceOutput\",\"type\":\"object\",\"description\":\"notifications/serviceOutput: \
       one line a run's instance wrote, from its start, every line, in the \
       order of its stream, as the instance wrote it. The launcher gives an \
       instance none of its own secrets (R2), and keeps no \
       copy.\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"stream\":{\"$ref\":\"https://xynolog.org/protocol/OutputStream.json\"},\"line\":{\"type\":\"string\",\"description\":\"The \
       line, without its \
       newline.\"}},\"required\":[\"requestId\",\"instance\",\"stream\",\"line\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceRole.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceRole.json\",\"title\":\"ServiceRole\",\"type\":\"string\",\"enum\":[\"gateway\",\"archivist\",\"dispatcher\",\"messaging\",\"librarian\",\"smelter\",\"weaver\",\"graph\",\"vectors\",\"identity\",\"identity-store\",\"browser\",\"worker\",\"inference\",\"embedding\",\"collector\",\"traces\",\"metrics\"],\"description\":\"One \
       service of a stack, as xynolog status names it: its role, whatever \
       product fills it. Each is in one ServiceGroup, as \
       control/service-groups.json states, and these are in that table's \
       order. The reader holds the two to each other, and RunService's to \
       these.\"}" );
    ( "https://xynolog.org/protocol/ServiceRunParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceRunParams.json\",\"title\":\"ServiceRunParams\",\"type\":\"object\",\"description\":\"service.run's \
       params: one instance of one of a knowledge base's own services, run \
       once from the image the target's stack documents name, unsupervised, on \
       the caller's document, arguments and environment. \
       contract/LAUNCHER-CONTROL.md, \
       R1-R8.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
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
       runs.\"},\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"document\":{\"type\":\"string\",\"description\":\"The \
       configuration document's text, written as it is, at the path the \
       image's own arguments name: it need not be JSON. Absent: no file is at \
       that \
       path.\"},\"args\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"The \
       arguments the image's program is given in place of the image's own \
       (--config and the document's path). Absent: the image's \
       own.\"},\"environment\":{\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"description\":\"Every \
       variable the instance is given beside the image's own, by name: nothing \
       of the launcher's is added (R2). Empty: \
       none.\"},\"mounts\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"pattern\":\"^/\"},\"description\":\"Directories \
       of this machine, each mounted read-write at its own path, so that a \
       path the document names is the same inside the instance and out (R4). \
       Empty: \
       none.\"},\"pathFirst\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"pattern\":\"^/\"},\"description\":\"Directories \
       put before the image's PATH, in order, each mounted at its own path. \
       Empty: the image's PATH as it \
       is.\"},\"ports\":{\"type\":\"array\",\"items\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"description\":\"The \
       ports the instance listens on, each published at the same number on the \
       host address (R3). Empty: \
       none.\"}},\"required\":[\"apiVersion\",\"target\",\"service\",\"instance\",\"environment\",\"mounts\",\"pathFirst\",\"ports\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceRunResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceRunResult.json\",\"title\":\"ServiceRunResult\",\"type\":\"object\",\"description\":\"A \
       run that ended: its instance exited. Sent once the instance's container \
       has exited, after all of its \
       output.\",\"properties\":{\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"exitCode\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"The \
       instance's exit status: the service's own, since nothing supervises it \
       (R1). An instance a signal ended exits with 128 and the signal's \
       number: 143 for SIGTERM, 137 for \
       SIGKILL.\"},\"ranMs\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Milliseconds \
       from its container's start to its \
       exit.\"}},\"required\":[\"instance\",\"exitCode\",\"ranMs\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceSignalParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceSignalParams.json\",\"title\":\"ServiceSignalParams\",\"type\":\"object\",\"description\":\"service.signal's \
       params: a signal for a run's \
       instance.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/LocalTarget.json\",\"description\":\"The \
       knowledge base whose stack documents name the service's image, and \
       whose stack the instance belongs to: stack.stop of it removes the \
       instance \
       too.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the one the \
       stack's record names, else the first installed \
       one.\"},\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"signal\":{\"type\":\"string\",\"enum\":[\"term\",\"kill\"],\"description\":\"term: \
       SIGTERM, and SIGKILL 15 seconds later if it has not exited. kill: \
       SIGKILL, so nothing it would settle on the way out is \
       settled.\"}},\"required\":[\"apiVersion\",\"target\",\"instance\",\"signal\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceSignalResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceSignalResult.json\",\"title\":\"ServiceSignalResult\",\"type\":\"object\",\"description\":\"A \
       signal sent, or not needed. The instance's exit is its run's answer, \
       not this \
       one.\",\"properties\":{\"delivered\":{\"type\":\"boolean\",\"description\":\"Whether \
       the instance still ran when the signal came. false: it has exited, and \
       its run's answer is on its way; nothing was \
       sent.\"}},\"required\":[\"delivered\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceStarted.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceStarted.json\",\"title\":\"ServiceStarted\",\"type\":\"object\",\"description\":\"notifications/serviceStarted: \
       a run's instance is running. Sent once, before any of its \
       output.\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"instance\":{\"$ref\":\"https://xynolog.org/protocol/RunInstance.json\"},\"container\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       runtime's name for the instance's \
       container.\"},\"documentPath\":{\"type\":\"string\",\"pattern\":\"^/\",\"description\":\"Where \
       the instance reads its document: the path the image's own arguments \
       name. Present when the run gave a \
       document.\"},\"address\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       host address the instance's ports are published on, as service.host \
       names it for the run's \
       runtime.\"}},\"required\":[\"requestId\",\"instance\",\"container\",\"address\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/ServiceStatus.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ServiceStatus.json\",\"title\":\"ServiceStatus\",\"type\":\"object\",\"description\":\"One \
       service, as xynolog status reads it: where it runs, its state, and \
       whether it answers. Nothing is reported that the launcher did not \
       observe: an endpoint is named only when the stack's record or the \
       descriptor names one, and a page to open only when the service \
       answers.\",\"properties\":{\"role\":{\"$ref\":\"https://xynolog.org/protocol/ServiceRole.json\",\"description\":\"The \
       service, as xynolog status names \
       it.\"},\"group\":{\"$ref\":\"https://xynolog.org/protocol/ServiceGroup.json\",\"description\":\"The \
       group it belongs to: its role's, as control/service-groups.json states \
       it.\"},\"product\":{\"type\":\"string\",\"description\":\"The product \
       its driver names (Neo4j, Keycloak), when its record names a \
       driver.\"},\"runsOn\":{\"type\":\"string\",\"description\":\"Where it \
       runs: the runtime its container runs under, external (somebody else \
       runs it), or host (a process on this machine). Absent when nothing runs \
       it.\"},\"state\":{\"type\":\"string\",\"description\":\"running: its \
       container runs. stopped: its container exists and does not run \
       (containerState says how). reachable, unreachable: somebody else runs \
       it, and its endpoint answers or does not. absent: there is no container \
       of it. not-configured: the stack's documents ask for \
       none.\",\"enum\":[\"running\",\"stopped\",\"reachable\",\"unreachable\",\"absent\",\"not-configured\"]},\"containerState\":{\"type\":\"string\",\"description\":\"The \
       runtime's own word for a container that is not running (exited, \
       created).\"},\"healthy\":{\"type\":\"boolean\",\"description\":\"Whether \
       its health endpoint \
       answers.\"},\"counted\":{\"type\":\"boolean\",\"description\":\"Whether \
       its health counts toward its knowledge base's: a service the documents \
       ask for none of, and a telemetry backend --no-observe leaves out, do \
       not.\"},\"probe\":{\"type\":\"string\",\"description\":\"The endpoint \
       the launcher asks its health of: an http URL, or \
       tcp://host:port.\"},\"page\":{\"type\":\"string\",\"description\":\"The \
       page a person opens: the Browser, Jaeger's and Prometheus's interfaces, \
       the collector's metrics readout. Present only when the service answers. \
       The collector's OTLP receiver is never \
       one.\"},\"realm\":{\"type\":\"string\",\"description\":\"For the issuer \
       the knowledge base signs in at, when it is the machine's: its realm \
       there.\"},\"serves\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"description\":\"For \
       a service several knowledge bases share: the name of each it serves, as \
       knowledgeBases names \
       them.\"}},\"required\":[\"role\",\"group\",\"state\",\"healthy\",\"counted\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Session.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Session.json\",\"title\":\"Session\",\"type\":\"object\",\"description\":\"The \
       launcher's own stored sign-in for a stack (xynolog login), never \
       Desktop's. No token is in \
       it.\",\"properties\":{\"state\":{\"type\":\"string\",\"description\":\"valid: \
       the stack's gateway accepts the stored token. expired: it refuses it (a \
       refresh, or xynolog login, renews it). unverified: the stack did not \
       answer. none: nothing is \
       stored.\",\"enum\":[\"valid\",\"expired\",\"unverified\",\"none\"]},\"email\":{\"type\":\"string\",\"description\":\"The \
       email the session was signed in as, when the store records \
       one.\"}},\"required\":[\"state\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/Setting.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Setting.json\",\"title\":\"Setting\",\"type\":\"object\",\"description\":\"One \
       setting the launcher keeps, as xynolog settings shows \
       it.\",\"properties\":{\"name\":{\"type\":\"string\",\"description\":\"Its \
       name, as xynolog settings takes \
       it.\"},\"default\":{\"type\":\"boolean\",\"description\":\"Whether this \
       is the machine-wide form of a knowledge-base setting (secret-store \
       --default).\"},\"appliesTo\":{\"type\":\"string\",\"description\":\"What \
       it applies to: every knowledge base on this machine, or \
       one.\",\"enum\":[\"machine\",\"knowledge-base\"]},\"values\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/SettingLine.json\"},\"description\":\"The \
       values in effect, one per line xynolog settings \
       shows.\"},\"settable\":{\"type\":\"boolean\",\"description\":\"Whether \
       settings.set and settings.unset change \
       it.\"},\"changedBy\":{\"type\":\"string\",\"description\":\"For one \
       they do not: how it is changed \
       instead.\"}},\"required\":[\"name\",\"default\",\"appliesTo\",\"values\",\"settable\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingLine.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingLine.json\",\"title\":\"SettingLine\",\"type\":\"object\",\"description\":\"One \
       value of a setting, and where it came from, as xynolog settings shows \
       it. A secret's value is never one: a secret setting shows where the \
       value is \
       kept.\",\"properties\":{\"value\":{\"type\":\"string\",\"description\":\"The \
       value in \
       effect.\"},\"source\":{\"type\":\"string\",\"description\":\"Where it \
       came from: a record, a document, the \
       default.\"}},\"required\":[\"value\",\"source\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsGetParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsGetParams.json\",\"title\":\"SettingsGetParams\",\"type\":\"object\",\"description\":\"settings.get's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"name\":{\"type\":\"string\",\"description\":\"The setting, as \
       xynolog settings names \
       it.\",\"minLength\":1},\"default\":{\"type\":\"boolean\",\"description\":\"The \
       machine-wide form of a knowledge-base setting: \
       --default.\"},\"root\":{\"type\":\"string\",\"description\":\"A \
       knowledge base's clone, by path or by the basename of a registered \
       root, as --root takes it. Absent: the clone the control server was \
       started \
       in.\",\"minLength\":1}},\"required\":[\"apiVersion\",\"name\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsListParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsListParams.json\",\"title\":\"SettingsListParams\",\"type\":\"object\",\"description\":\"settings.list's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"root\":{\"type\":\"string\",\"description\":\"A knowledge \
       base's clone, by path or by the basename of a registered root, as \
       --root takes it. Absent: the clone the control server was started \
       in.\",\"minLength\":1}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsListResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsListResult.json\",\"title\":\"SettingsListResult\",\"type\":\"object\",\"description\":\"Every \
       setting the launcher keeps: the machine's, then the knowledge \
       base's.\",\"properties\":{\"root\":{\"type\":\"string\",\"description\":\"The \
       knowledge base whose settings are listed, when one \
       resolved.\"},\"unresolved\":{\"type\":\"string\",\"description\":\"Why \
       no knowledge base resolved, when none did: its settings are not \
       listed.\"},\"settings\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/Setting.json\"},\"description\":\"Each \
       setting.\"}},\"required\":[\"settings\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsPathParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsPathParams.json\",\"title\":\"SettingsPathParams\",\"type\":\"object\",\"description\":\"settings.path's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"document\":{\"type\":\"string\",\"description\":\"Whose \
       document: the Browser's, the worker's, the issuer's or the vector \
       store's.\",\"enum\":[\"browser\",\"worker\",\"issuer\",\"vectors\"]}},\"required\":[\"apiVersion\",\"document\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsPathResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsPathResult.json\",\"title\":\"SettingsPathResult\",\"type\":\"object\",\"description\":\"Where \
       a machine document is. When there is none, it is written from the \
       launcher's catalog first, as a start writes it; one that does not hold \
       is refused, as a start refuses \
       it.\",\"properties\":{\"path\":{\"type\":\"string\",\"description\":\"The \
       document's \
       path.\"}},\"required\":[\"path\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/SettingsSetParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsSetParams.json\",\"title\":\"SettingsSetParams\",\"type\":\"object\",\"description\":\"settings.set's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"name\":{\"type\":\"string\",\"description\":\"The setting, as \
       xynolog settings names \
       it.\",\"minLength\":1},\"default\":{\"type\":\"boolean\",\"description\":\"The \
       machine-wide form of a knowledge-base setting: \
       --default.\"},\"root\":{\"type\":\"string\",\"description\":\"A \
       knowledge base's clone, by path or by the basename of a registered \
       root, as --root takes it. Absent: the clone the control server was \
       started \
       in.\",\"minLength\":1},\"value\":{\"type\":\"string\",\"description\":\"The \
       value, checked as a start would check \
       it.\",\"minLength\":1}},\"required\":[\"apiVersion\",\"name\",\"value\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/SettingsUnsetParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SettingsUnsetParams.json\",\"title\":\"SettingsUnsetParams\",\"type\":\"object\",\"description\":\"settings.unset's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"name\":{\"type\":\"string\",\"description\":\"The setting, as \
       xynolog settings names \
       it.\",\"minLength\":1},\"default\":{\"type\":\"boolean\",\"description\":\"The \
       machine-wide form of a knowledge-base setting: \
       --default.\"},\"root\":{\"type\":\"string\",\"description\":\"A \
       knowledge base's clone, by path or by the basename of a registered \
       root, as --root takes it. Absent: the clone the control server was \
       started \
       in.\",\"minLength\":1}},\"required\":[\"apiVersion\",\"name\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackStartParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackStartParams.json\",\"title\":\"StackStartParams\",\"type\":\"object\",\"description\":\"stack.start's \
       params: what xynolog start takes, but its help and its narration \
       switches.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the one the \
       stack's record names, else every installed \
       one.\"},\"config\":{\"type\":\"string\",\"description\":\"The Inference \
       document to run, as --config names it. Absent: the knowledge base's \
       recorded preference, else the \
       default.\",\"minLength\":1},\"service\":{\"type\":\"string\",\"description\":\"Just \
       this one service, as --service names \
       it.\",\"minLength\":1},\"group\":{\"$ref\":\"https://xynolog.org/protocol/ServiceGroup.json\",\"description\":\"Just \
       this one group of services, as --group names \
       it.\"},\"codespaceName\":{\"type\":\"string\",\"description\":\"For a \
       codespace target: which of the repository's codespaces, as --codespace \
       names \
       it.\",\"minLength\":1},\"machine\":{\"type\":\"string\",\"description\":\"For \
       a codespace target being created: its VM class, as --machine names \
       it.\",\"minLength\":1},\"idleTimeout\":{\"type\":\"string\",\"description\":\"For \
       a codespace target being created: inactivity before it stops, as \
       --idle-timeout takes \
       it.\",\"minLength\":1},\"retentionPeriod\":{\"type\":\"string\",\"description\":\"For \
       a codespace target being created: how long a stopped codespace is kept, \
       as --retention-period takes \
       it.\",\"minLength\":1},\"observe\":{\"type\":\"boolean\",\"description\":\"Whether \
       to start the telemetry backends, Jaeger and Prometheus. false is \
       --no-observe. Absent: \
       true.\"},\"ollamaCache\":{\"type\":\"string\",\"description\":\"Where a \
       started Ollama keeps its models, as --ollama-cache names it. Absent: \
       the host's ~/.ollama when there is one, else the named volume \
       \226\128\148 what the command line's prompt does when nobody answers \
       it.\",\"enum\":[\"host\",\"volume\"]},\"dryRun\":{\"type\":\"boolean\",\"description\":\"Whether \
       to run nothing, and report each runtime command a start would run as a \
       command progress \
       line.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackStartResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackStartResult.json\",\"title\":\"StackStartResult\",\"type\":\"object\",\"description\":\"A \
       start that ran to its end: the stack as status reads it afterwards. A \
       start that failed is an error, whatever it started before it did; its \
       progress lines say what it \
       did.\",\"properties\":{\"dryRun\":{\"type\":\"boolean\",\"description\":\"Whether \
       the start ran \
       nothing.\"},\"knowledgeBase\":{\"$ref\":\"https://xynolog.org/protocol/KnowledgeBaseStatus.json\",\"description\":\"The \
       started knowledge base's stack, as status reads it after the start. \
       Absent from a dry run, and from a start of services no knowledge base \
       owns.\"},\"shared\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceStatus.json\"},\"description\":\"The \
       shared services, as status reads them after the start. Absent from a \
       dry run.\"}},\"required\":[\"dryRun\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackStopParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackStopParams.json\",\"title\":\"StackStopParams\",\"type\":\"object\",\"description\":\"stack.stop's \
       params: what xynolog stop takes, but its \
       help.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
       version of the control API the request is written \
       to.\"},\"target\":{\"$ref\":\"https://xynolog.org/protocol/Target.json\",\"description\":\"Which \
       knowledge base's stack. Absent: the one the command line chooses, \
       standing where the control server was \
       started.\"},\"runtime\":{\"$ref\":\"https://xynolog.org/protocol/Runtime.json\",\"description\":\"The \
       container runtime to ask, as --runtime names it. Absent: the one the \
       stack's record names, else every installed \
       one.\"},\"service\":{\"type\":\"string\",\"description\":\"Just this \
       one service, as --service names \
       it.\",\"minLength\":1},\"group\":{\"$ref\":\"https://xynolog.org/protocol/ServiceGroup.json\",\"description\":\"Just \
       this one group of services, as --group names \
       it.\"},\"delete\":{\"type\":\"boolean\",\"description\":\"For a \
       codespace target: destroy the codespace, state and all, and forget its \
       record. The command line's --delete. Refused without \
       deleteConfirmed.\"},\"deleteConfirmed\":{\"type\":\"boolean\",\"description\":\"That \
       the person confirmed the deletion: delete is refused with \
       control.confirmation-required without \
       it.\"},\"dryRun\":{\"type\":\"boolean\",\"description\":\"Whether to \
       stop nothing, and report each runtime command a stop would run as a \
       command progress \
       line.\"}},\"required\":[\"apiVersion\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackStopResult.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackStopResult.json\",\"title\":\"StackStopResult\",\"type\":\"object\",\"description\":\"A \
       stop that ran to its end: what status reads afterwards. A stop that \
       failed is an \
       error.\",\"properties\":{\"dryRun\":{\"type\":\"boolean\",\"description\":\"Whether \
       the stop stopped \
       nothing.\"},\"knowledgeBases\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/KnowledgeBaseStatus.json\"},\"description\":\"The \
       knowledge bases still recorded, as status reads them after the stop. \
       Absent from a dry \
       run.\"},\"shared\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceStatus.json\"},\"description\":\"The \
       shared services, as status reads them after the stop. Absent from a dry \
       run.\"}},\"required\":[\"dryRun\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/StatusSnapshotParams.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StatusSnapshotParams.json\",\"title\":\"StatusSnapshotParams\",\"type\":\"object\",\"description\":\"status.snapshot's \
       params.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/ApiVersion.json\",\"description\":\"The \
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
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StatusSnapshotResult.json\",\"title\":\"StatusSnapshotResult\",\"type\":\"object\",\"description\":\"What \
       xynolog status reports: each knowledge base with its own services, and \
       each service the knowledge bases share, once, with the knowledge bases \
       it \
       serves.\",\"properties\":{\"knowledgeBases\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/KnowledgeBaseStatus.json\"},\"description\":\"The \
       target's stack; with no target, the stack of the knowledge base the \
       control server stands in, else every recorded \
       one.\"},\"shared\":{\"type\":\"array\",\"items\":{\"$ref\":\"https://xynolog.org/protocol/ServiceStatus.json\"},\"description\":\"The \
       services every knowledge base shares, group by group, and those the \
       machine serves for the knowledge bases that name \
       them.\"}},\"required\":[\"knowledgeBases\",\"shared\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Target.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Target.json\",\"title\":\"Target\",\"type\":\"object\",\"description\":\"Which \
       knowledge base an operation acts on: a local clone's stack, or a \
       codespace's. The launcher resolves it as the command line resolves \
       --root and --repo, and refuses a choice it would have to \
       guess.\",\"properties\":{\"kind\":{\"$ref\":\"https://xynolog.org/protocol/KbPlacement.json\",\"description\":\"Where \
       the stack runs: on this machine (local), or on a GitHub codespace whose \
       knowledge base is forwarded here \
       (codespace).\"},\"root\":{\"type\":\"string\",\"description\":\"For a \
       local target: the knowledge base's clone, by path or by the basename of \
       a registered root, as --root takes it. Absent: the local stack the \
       command line chooses with --runtime, standing where the control server \
       was \
       started.\",\"minLength\":1},\"repo\":{\"type\":\"string\",\"description\":\"For \
       a codespace target: the GitHub repository, as --repo takes \
       it.\",\"pattern\":\"^[^/\\\\s]+/[^/\\\\s]+$\"}},\"required\":[\"kind\"],\"additionalProperties\":false,\"oneOf\":[{\"properties\":{\"kind\":{\"const\":\"local\"}},\"not\":{\"required\":[\"repo\"]}},{\"properties\":{\"kind\":{\"const\":\"codespace\"}},\"required\":[\"repo\"],\"not\":{\"required\":[\"root\"]}}]}"
    );
    ( "https://xynolog.org/protocol/UserAction.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/UserAction.json\",\"title\":\"UserAction\",\"type\":\"object\",\"description\":\"A \
       sign-in waits for a person: open the verification page and enter the \
       code. The code is sent here and nowhere else \226\128\148 in no \
       progress line, no log record and no \
       diagnostic.\",\"properties\":{\"requestId\":{\"$ref\":\"https://xynolog.org/protocol/RequestId.json\"},\"verificationUri\":{\"type\":\"string\",\"description\":\"The \
       page where the person enters the \
       code.\"},\"verificationUriComplete\":{\"type\":\"string\",\"description\":\"The \
       page with the code already in it, when the issuer offers \
       one.\"},\"userCode\":{\"type\":\"string\",\"description\":\"The code \
       the person \
       enters.\"},\"expiresInSeconds\":{\"type\":\"integer\",\"description\":\"How \
       long the code is good for, from when it was \
       issued.\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"requestId\",\"verificationUri\",\"userCode\",\"expiresInSeconds\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/WorkloadStatus.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/WorkloadStatus.json\",\"title\":\"WorkloadStatus\",\"type\":\"object\",\"description\":\"A \
       knowledge base's operational readings from Collector metrics. \
       Request-tracking occupancy and queue depth are current gauges; \
       completed and failed are worker counters since that worker process \
       started. Missing readings are unknown, never \
       zero.\",\"properties\":{\"ledger\":{\"type\":\"object\",\"description\":\"The \
       Gateway's request tracking: correlation IDs it currently holds so \
       replies can be routed to the app client that sent each request, and the \
       tracking \
       capacity.\",\"properties\":{\"claims\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Number \
       of request IDs currently held to route replies to their requesting app \
       clients. Includes requests still waiting for a reply and recently \
       answered requests still within the tracking \
       window.\"},\"capacity\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
       maximum number of IDs held in this Gateway's local tracking \
       projection.\"}},\"required\":[\"claims\",\"capacity\"],\"additionalProperties\":false},\"queue\":{\"type\":\"object\",\"description\":\"Current \
       Dispatcher depth and, when the worker has emitted counters, completed \
       and failed work since worker start. These are different measurements \
       and time \
       windows.\",\"properties\":{\"pending\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Jobs \
       currently waiting for a \
       worker.\"},\"running\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Jobs \
       currently claimed by \
       workers.\"},\"completed\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Jobs \
       completed since worker \
       start.\"},\"failed\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"Jobs \
       finally failed since worker \
       start.\"}},\"required\":[\"pending\",\"running\"],\"additionalProperties\":false}},\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/DiscoveredKB.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/DiscoveredKB.json\",\"title\":\"DiscoveredKB\",\"type\":\"object\",\"description\":\"One \
       knowledge base the Xynolog launcher manages on this machine, as \
       published in the discovery document (see DiscoveryDocument). Endpoints \
       and identity only \226\128\148 never credentials; login remains the \
       consumer's per-KB \
       business.\",\"properties\":{\"host\":{\"type\":\"string\",\"description\":\"Hostname \
       the KB is reachable on from this machine (always \\\"localhost\\\" \
       \226\128\148 local stacks bind locally and codespace KBs arrive through \
       a local port \
       forward)\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"Local \
       TCP port of the KB's API (the gateway port for a local stack; the \
       allocated forward port for a codespace \
       stack)\"},\"placement\":{\"$ref\":\"https://xynolog.org/protocol/KbPlacement.json\",\"description\":\"Where \
       the stack actually runs. \\\"local\\\": containers on this machine. \
       \\\"codespace\\\": a GitHub-hosted VM whose KB is port-forwarded \
       here.\"},\"repo\":{\"type\":\"string\",\"description\":\"owner/name \
       GitHub slug \226\128\148 present for codespace placements, where the \
       repo is the stack's \
       identity\"},\"did\":{\"type\":\"string\",\"description\":\"The KB's \
       did:web identifier, from its committed .xynolog/config.yaml \
       \226\128\148 \\\"did:web:\\\" + its site.domain, verbatim. REQUIRED: a \
       KB that declares no domain has no identity to publish, and the launcher \
       refuses to start it rather than inventing or defaulting one. NOT unique \
       within a document: a did names the knowledge base, not a running copy \
       of it, so a local clone and a codespace of the same repo legitimately \
       share one and both are published. host:port is the unique field (at \
       most one entry per address), so consumers look up by ADDRESS and use \
       the did to VERIFY that the copy they reached is the KB they meant \
       \226\128\148 an address alone cannot say which KB is which, and an \
       identity alone cannot say which \
       copy.\"},\"siteName\":{\"type\":\"string\",\"description\":\"Human-readable \
       site name from the KB's .xynolog/config.yaml (site.siteName), for \
       display\"},\"managedBy\":{\"type\":\"string\",\"description\":\"The \
       agent that owns this entry's lifecycle (the launcher writes \
       \\\"xynolog-launcher\\\"). Consumers treat managed entries as \
       authoritative for themselves \226\128\148 upsert on appearance, remove \
       on disappearance \226\128\148 and never touch entries they did not \
       write.\"}},\"required\":[\"host\",\"port\",\"placement\",\"did\",\"managedBy\"]}"
    );
    ( "https://xynolog.org/protocol/KbPlacement.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/KbPlacement.json\",\"title\":\"KbPlacement\",\"type\":\"string\",\"description\":\"Where \
       a knowledge base's stack runs: on this machine (local), or in a GitHub \
       codespace whose knowledge base is forwarded here \
       (codespace).\",\"enum\":[\"local\",\"codespace\"]}" );
  ]
[@@ocaml.doc
  "The text of every schema a control message is read against, and of every \
   schema those refer to, by its $id."]

let stack_schemas : (string * string) list =
  [
    ( "https://xynolog.org/protocol/ArchivistEngines.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ArchivistEngines.json\",\"type\":\"object\",\"description\":\"The \
       engine for each job and each Librarian actor, behind `browse:engines`: \
       a provider and a model, and no credential. It is the knowledge base's \
       Inference document's `engines` as they stand, with no fallback, so a \
       job or an actor absent here has no \
       engine.\",\"properties\":{\"jobs\":{\"type\":\"object\",\"description\":\"The \
       engine each job is done with when software does it, keyed as a job \
       description is: by `jobType`, and for `mark` by \
       motivation.\",\"properties\":{\"mark\":{\"type\":\"object\",\"description\":\"The \
       engine for `mark` jobs of each \
       motivation.\",\"properties\":{\"highlighting\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"commenting\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"assessing\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"linking\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"tagging\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"}},\"additionalProperties\":false},\"yield\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"}},\"additionalProperties\":false},\"actors\":{\"type\":\"object\",\"description\":\"The \
       engine each Librarian actor that calls a model \
       asks.\",\"properties\":{\"gatherer\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"},\"matcher\":{\"$ref\":\"https://xynolog.org/protocol/Engine.json\"}},\"additionalProperties\":false}},\"required\":[\"jobs\",\"actors\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Engine.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Engine.json\",\"type\":\"object\",\"description\":\"An \
       engine: an inference provider and a model, which software does a job or \
       an actor's step with. An engine is not a principal: the principal that \
       used one names it on each write it produced with it (`generator`). A \
       person who does a job uses \
       none.\",\"properties\":{\"provider\":{\"$ref\":\"https://xynolog.org/protocol/InferenceProvider.json\"},\"model\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       model identifier, as the provider names \
       it.\"}},\"required\":[\"provider\",\"model\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/InferenceProvider.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/InferenceProvider.json\",\"type\":\"string\",\"description\":\"The \
       inference provider: who serves the model. `anthropic`, `google`, \
       `openai` and `together` are those companies' own APIs. `llamacpp`, \
       `ollama` and `vllm` are servers a deployment runs or reaches, each \
       named for the server's \
       software.\",\"enum\":[\"anthropic\",\"google\",\"llamacpp\",\"ollama\",\"openai\",\"together\",\"vllm\"]}"
    );
    ( "https://xynolog.org/protocol/LogLevel.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/LogLevel.json\",\"type\":\"string\",\"enum\":[\"error\",\"warn\",\"info\",\"http\",\"debug\"],\"description\":\"How \
       much a service logs: the least severe level it writes, from error, the \
       most severe, to debug.\"}" );
    ( "https://xynolog.org/protocol/ProjectConfig.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/ProjectConfig.json\",\"title\":\"ProjectConfig\",\"type\":\"object\",\"description\":\"A \
       knowledge base's committed `.xynolog/config.yaml`: its name, whether \
       its changes are staged in git, and its permanent identity. A \
       deployment's documents never restate any of \
       it.\",\"properties\":{\"project\":{\"type\":\"object\",\"description\":\"The \
       knowledge base's \
       name.\",\"properties\":{\"name\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       knowledge base's name, which decides where its state is \
       kept.\"},\"version\":{\"type\":\"string\",\"minLength\":1,\"description\":\"A \
       version the knowledge base's author gives it. Nothing changes \
       it.\"}},\"required\":[\"name\"],\"additionalProperties\":false},\"git\":{\"type\":\"object\",\"description\":\"How \
       the knowledge base's changes reach \
       git.\",\"properties\":{\"sync\":{\"type\":\"boolean\",\"description\":\"Whether \
       changes to the working tree and the event log are staged in git as they \
       are \
       made.\"}},\"required\":[\"sync\"],\"additionalProperties\":false},\"site\":{\"type\":\"object\",\"description\":\"The \
       knowledge base's \
       identity.\",\"properties\":{\"domain\":{\"type\":\"string\",\"minLength\":1,\"pattern\":\"^\\\\S+$\",\"description\":\"The \
       knowledge base's permanent identity, in did:web's colon-path form \
       (`owner.github.io:repo`): stamped into every event it records, so never \
       a machine's address and never changed. With no white space in it, which \
       no DID holds \
       (UserId.json).\"},\"siteName\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       name people see for the knowledge \
       base.\"}},\"required\":[\"domain\",\"siteName\"],\"additionalProperties\":false}},\"required\":[\"project\",\"git\",\"site\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Browser.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Browser.json\",\"title\":\"Browser\",\"type\":\"object\",\"description\":\"The \
       shared Browser: one viewer for every knowledge base the machine \
       reaches. It belongs to no knowledge base, so its document is kept in \
       the launcher's state home, in `stack/browser.yaml`, not in a knowledge \
       base's \
       repository.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"Browser\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"type\":\"object\",\"description\":\"How \
       the Browser \
       runs.\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
       port the Browser is published on, on this machine's loopback: where a \
       person opens it, and the origin the issuer's realm allows its sign-in \
       from.\"}},\"required\":[\"image\",\"resources\",\"port\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/HostPort.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/HostPort.json\",\"title\":\"HostPort\",\"type\":\"object\",\"description\":\"Where \
       somebody else's daemon \
       listens.\",\"properties\":{\"host\":{\"type\":\"string\",\"minLength\":1,\"description\":\"A \
       host name or address the stack's containers can \
       reach.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
       port it listens \
       on.\"}},\"required\":[\"host\",\"port\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Image.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Image.json\",\"title\":\"Image\",\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       container image a service runs, as a registry names it: \
       `ghcr.io/xynolog/xynolog-gateway:latest`.\"}" );
    ( "https://xynolog.org/protocol/Inference.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Inference.json\",\"title\":\"Inference\",\"type\":\"object\",\"description\":\"The \
       engines a machine uses for a knowledge base: the providers it reaches, \
       and the provider and model each job and each Librarian actor is done \
       with. A knowledge base's repository may carry several, one for each \
       provider, and a machine chooses \
       one.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"Inference\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"type\":\"object\",\"description\":\"The \
       providers, and the engine for each job and each Librarian \
       actor.\",\"properties\":{\"providers\":{\"type\":\"object\",\"description\":\"Each \
       provider an engine names, and how it is \
       reached.\",\"propertyNames\":{\"$ref\":\"https://xynolog.org/protocol/InferenceProvider.json\"},\"additionalProperties\":{\"$ref\":\"https://xynolog.org/protocol/Provider.json\"},\"minProperties\":1},\"engines\":{\"$ref\":\"https://xynolog.org/protocol/ArchivistEngines.json\",\"description\":\"The \
       engine each job is done with when software does it, and the engine each \
       Librarian actor \
       asks.\"}},\"required\":[\"providers\",\"engines\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Issuer.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Issuer.json\",\"title\":\"Issuer\",\"type\":\"object\",\"description\":\"The \
       issuer the launcher runs for the knowledge bases on a machine, with a \
       realm for each, and the database it keeps their realms in. It belongs \
       to no knowledge base, so its document is kept in the launcher's state \
       home, in `stack/issuer.yaml`, not in a knowledge base's repository. A \
       knowledge base trusts it by naming `shared`; one trusting somebody \
       else's issuer names it at \
       `external`.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"Issuer\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"type\":\"object\",\"description\":\"The \
       issuer, where it is published, and the database it keeps its realms \
       in.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       issuer's driver: \
       `keycloak`.\"},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
       port the issuer is published on, on this machine: the origin of every \
       realm's `iss`, so the one number wherever the issuer is \
       reached.\"},\"database\":{\"type\":\"object\",\"description\":\"The \
       database the issuer keeps its realms \
       in.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       database's driver: \
       `postgres`.\"},\"name\":{\"type\":\"string\",\"pattern\":\"^[a-z_][a-z0-9_]{0,62}$\",\"description\":\"The \
       database the issuer keeps its realms in: a lowercase PostgreSQL \
       identifier, as PostgreSQL itself names an unquoted one. On a PostgreSQL \
       the launcher runs, the launcher creates it; on one somebody else runs \
       (`external`), it must already exist \
       there.\"},\"user\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       user the issuer signs in \
       as.\"},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
       port a PostgreSQL the launcher runs is published on, on this machine, \
       where the issuer reaches it. One somebody else runs is reached at \
       `external`.\"},\"external\":{\"type\":\"object\",\"description\":\"A \
       database somebody else \
       runs.\",\"properties\":{\"host\":{\"type\":\"string\",\"minLength\":1,\"description\":\"A \
       host name or address the issuer can \
       reach.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
       port it listens \
       on.\"},\"password\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"host\",\"port\",\"password\"],\"additionalProperties\":false}},\"required\":[\"type\",\"name\",\"user\"],\"allOf\":[{\"$ref\":\"https://xynolog.org/protocol/Runner.json\"},{\"oneOf\":[{\"required\":[\"port\"],\"not\":{\"required\":[\"external\"]}},{\"required\":[\"external\"],\"not\":{\"required\":[\"port\"]}}]}],\"additionalProperties\":false}},\"required\":[\"type\",\"image\",\"resources\",\"port\",\"database\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/KnowledgeIndex.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/KnowledgeIndex.json\",\"title\":\"KnowledgeIndex\",\"type\":\"object\",\"description\":\"What \
       a knowledge base's record is indexed into, and the services that keep \
       and read the indexes: the Weaver's graph, the Smelter's vectors and \
       anchored text, and the Librarian that answers from them. Each can be \
       rebuilt from the \
       record.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"KnowledgeIndex\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"type\":\"object\",\"description\":\"The \
       indexes, the services that keep and read them, and the knowledge base \
       they \
       index.\",\"properties\":{\"knowledgeBase\":{\"type\":\"string\",\"pattern\":\"^[a-z0-9]([-a-z0-9]*[a-z0-9])?$\",\"description\":\"The \
       name of the KnowledgeBase document whose record this \
       indexes.\"},\"logLevel\":{\"$ref\":\"https://xynolog.org/protocol/LogLevel.json\"},\"graph\":{\"type\":\"object\",\"description\":\"The \
       graph store the Weaver writes and the Librarian reads. The knowledge \
       base's graph is in the database its DID names \
       (specs/src/graph/database-cases.json): a Neo4j the launcher runs makes \
       it when it first starts, and one somebody else runs must already hold \
       it.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       graph store's driver: \
       `neo4j`.\"},\"username\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       user the services sign in to the store \
       as.\"},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"external\":{\"type\":\"object\",\"description\":\"A \
       graph store somebody else \
       runs.\",\"properties\":{\"uri\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Where \
       it listens: \
       `bolt://host:port`.\"},\"password\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"uri\",\"password\"],\"additionalProperties\":false}},\"required\":[\"type\",\"username\"],\"allOf\":[{\"$ref\":\"https://xynolog.org/protocol/Runner.json\"}],\"additionalProperties\":false},\"vectors\":{\"type\":\"object\",\"description\":\"The \
       vector store the Smelter writes and the Librarian reads: the one the \
       launcher runs for the knowledge bases on a machine, at `shared`; one of \
       the knowledge base's own the launcher runs, from `image` with \
       `resources`; or somebody else's, at `external`. Exactly one of the \
       three.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       vector store's driver: \
       `qdrant`.\"},\"shared\":{\"type\":\"object\",\"description\":\"The \
       vector store the launcher runs for the knowledge bases on a machine \
       (the state home's VectorStore document). Each knowledge base keeps its \
       index in collections of its own there, so nothing is said of it \
       here.\",\"properties\":{},\"additionalProperties\":false},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"external\":{\"type\":\"object\",\"description\":\"A \
       vector store somebody else runs, with the token each service presents \
       to it: the Smelter's may make, write and delete this knowledge base's \
       collections, and the Librarian's may read \
       them.\",\"properties\":{\"host\":{\"type\":\"string\",\"minLength\":1,\"description\":\"A \
       host name or address the stack's containers can \
       reach.\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
       port its REST API listens \
       on.\"},\"smelterToken\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"},\"librarianToken\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"host\",\"port\",\"smelterToken\",\"librarianToken\"],\"additionalProperties\":false}},\"required\":[\"type\"],\"oneOf\":[{\"required\":[\"shared\"],\"not\":{\"anyOf\":[{\"required\":[\"image\"]},{\"required\":[\"resources\"]},{\"required\":[\"external\"]}]}},{\"required\":[\"image\",\"resources\"],\"not\":{\"anyOf\":[{\"required\":[\"shared\"]},{\"required\":[\"external\"]}]}},{\"required\":[\"external\"],\"not\":{\"anyOf\":[{\"required\":[\"shared\"]},{\"required\":[\"image\"]},{\"required\":[\"resources\"]}]}}],\"additionalProperties\":false},\"embedding\":{\"type\":\"object\",\"description\":\"The \
       model that turns text into vectors. Vectors made by one model are not \
       comparable with another's, so the model is the \
       index's.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Who \
       serves the model: `ollama`, or \
       `voyage`.\"},\"model\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       model, as its provider names \
       it.\"},\"chunking\":{\"type\":\"object\",\"description\":\"How a text \
       is cut before it is \
       embedded.\",\"properties\":{\"chunkSize\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"The \
       size of a \
       piece.\"},\"overlap\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991,\"description\":\"How \
       much of one piece the next \
       repeats.\"}},\"required\":[\"chunkSize\",\"overlap\"],\"additionalProperties\":false},\"endpoint\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Where \
       the provider's API is reached. The shared Ollama is stated by no \
       endpoint.\"},\"apiKey\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"type\",\"model\",\"chunking\"],\"additionalProperties\":false},\"librarian\":{\"type\":\"object\",\"description\":\"The \
       Librarian: it answers gathers and searches from the \
       indexes.\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"gather\":{\"type\":\"object\",\"description\":\"How \
       a gather \
       waits.\",\"properties\":{\"settleTimeoutMs\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
       long a gather waits for the Smelter to settle a resource, in \
       milliseconds.\"}},\"required\":[\"settleTimeoutMs\"],\"additionalProperties\":false},\"search\":{\"type\":\"object\",\"description\":\"What \
       a search by meaning \
       keeps.\",\"properties\":{\"semanticFloor\":{\"type\":\"number\",\"minimum\":0,\"maximum\":1,\"description\":\"The \
       least similarity a hit by meaning must \
       have.\"}},\"required\":[\"semanticFloor\"],\"additionalProperties\":false}},\"required\":[\"image\",\"resources\",\"gather\",\"search\"],\"additionalProperties\":false},\"smelter\":{\"type\":\"object\",\"description\":\"The \
       Smelter: it writes the vectors and the anchored \
       text.\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"pdfsAtOnce\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
       many PDFs it works on at once. A page of a scan held for OCR is large; \
       one for each 2G of its memory is a reading of what \
       fits.\"}},\"required\":[\"image\",\"resources\",\"pdfsAtOnce\"],\"additionalProperties\":false},\"weaver\":{\"type\":\"object\",\"description\":\"The \
       Weaver: it writes the \
       graph.\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false}},\"required\":[\"knowledgeBase\",\"logLevel\",\"graph\",\"vectors\",\"embedding\",\"librarian\",\"smelter\",\"weaver\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Metadata.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Metadata.json\",\"title\":\"Metadata\",\"type\":\"object\",\"description\":\"What \
       names a document, as Kubernetes names an object. Documents refer to one \
       another by \
       `name`.\",\"properties\":{\"name\":{\"type\":\"string\",\"pattern\":\"^[a-z0-9]([-a-z0-9]*[a-z0-9])?$\",\"maxLength\":63,\"description\":\"The \
       document's name: lower-case letters, digits and `-`, beginning and \
       ending with a letter or digit. It names the document, never the \
       knowledge \
       base.\"},\"namespace\":{\"type\":\"string\",\"pattern\":\"^[a-z0-9]([-a-z0-9]*[a-z0-9])?$\",\"maxLength\":63,\"description\":\"The \
       Kubernetes namespace the document belongs in. The launcher reads \
       none.\"},\"labels\":{\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"description\":\"Kubernetes \
       labels. The launcher reads \
       none.\"},\"annotations\":{\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"description\":\"Kubernetes \
       annotations. The launcher reads \
       none.\"}},\"required\":[\"name\"],\"additionalProperties\":false}" );
    ( "https://xynolog.org/protocol/Provider.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Provider.json\",\"title\":\"Provider\",\"type\":\"object\",\"description\":\"How \
       an inference provider is \
       reached.\",\"properties\":{\"baseURL\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Where \
       the provider's API is reached. Anthropic's own API, and the shared \
       Ollama, are stated by no \
       baseURL.\"},\"apiKey\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Resources.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Resources.json\",\"title\":\"Resources\",\"type\":\"object\",\"description\":\"What \
       a container is given, in Kubernetes' \
       spelling.\",\"properties\":{\"limits\":{\"type\":\"object\",\"description\":\"The \
       most a container may \
       use.\",\"properties\":{\"memory\":{\"type\":\"string\",\"pattern\":\"^[1-9][0-9]*[GM]$\",\"description\":\"The \
       memory ceiling: a whole number of gigabytes or megabytes, `8G` or \
       `512M`.\"}},\"required\":[\"memory\"],\"additionalProperties\":false}},\"required\":[\"limits\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/Runner.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/Runner.json\",\"title\":\"Runner\",\"type\":\"object\",\"description\":\"Who \
       runs a daemon: the launcher, from `image` with `resources`, or somebody \
       else, reached at `external`. Exactly one of the \
       two.\",\"oneOf\":[{\"required\":[\"image\",\"resources\"],\"not\":{\"required\":[\"external\"]}},{\"required\":[\"external\"],\"not\":{\"anyOf\":[{\"required\":[\"image\"]},{\"required\":[\"resources\"]}]}}]}"
    );
    ( "https://xynolog.org/protocol/SecretRef.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/SecretRef.json\",\"title\":\"SecretRef\",\"type\":\"object\",\"description\":\"A \
       secret the document names and does not hold. The launcher hands it to \
       the service that needs it, from where the reference says it \
       is.\",\"properties\":{\"fromEnv\":{\"type\":\"string\",\"pattern\":\"^[A-Za-z_][A-Za-z0-9_]*$\",\"description\":\"The \
       environment variable that holds the secret where the launcher runs. \
       Unset, the start that needs it is \
       refused.\"}},\"required\":[\"fromEnv\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/StackApiVersion.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackApiVersion.json\",\"title\":\"StackApiVersion\",\"type\":\"string\",\"const\":\"xynolog.org/v1alpha1\",\"description\":\"The \
       group and version of Xynolog's kinds. The group names who defines a \
       kind, under the domain the knowledge bases' DIDs use; which knowledge \
       base a document is about is said inside it.\"}" );
    ( "https://xynolog.org/protocol/StackKnowledgeBase.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/StackKnowledgeBase.json\",\"title\":\"StackKnowledgeBase\",\"type\":\"object\",\"description\":\"A \
       knowledge base's record and the services that keep it: the Gateway, the \
       Dispatcher, the Archivist, and the broker between them. They live and \
       die with the knowledge \
       base.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"KnowledgeBase\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"type\":\"object\",\"description\":\"The \
       knowledge base's services, and how each \
       runs.\",\"properties\":{\"logLevel\":{\"$ref\":\"https://xynolog.org/protocol/LogLevel.json\"},\"gateway\":{\"type\":\"object\",\"description\":\"The \
       Gateway: where every client and every service reaches the knowledge \
       base.\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
       port the Gateway is published \
       on.\"},\"publicURL\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Where \
       clients reach the Gateway: the server its API document names. A service \
       of the stack reaches it where the launcher places it, on \
       `port`.\"}},\"required\":[\"image\",\"resources\",\"port\",\"publicURL\"],\"additionalProperties\":false},\"dispatcher\":{\"type\":\"object\",\"description\":\"The \
       Dispatcher: it hands queued jobs to \
       workers.\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false},\"archivist\":{\"type\":\"object\",\"description\":\"The \
       Archivist: it keeps the knowledge base's record in its working \
       tree.\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"address\":{\"$ref\":\"https://xynolog.org/protocol/HostPort.json\",\"description\":\"Where \
       the stack's services reach the Archivist, when that is somewhere the \
       launcher cannot see. Absent, they reach it where the launcher places \
       it.\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false},\"messaging\":{\"type\":\"object\",\"description\":\"The \
       broker the job queue and the signal plane share: the launcher's, run \
       from `image`, or somebody else's, at \
       `external`.\",\"properties\":{\"jobs\":{\"type\":\"object\",\"description\":\"The \
       Dispatcher's \
       queue.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       queue's driver: \
       `jetstream`.\"}},\"required\":[\"type\"],\"additionalProperties\":false},\"signal\":{\"type\":\"object\",\"description\":\"The \
       Gateway's signal \
       plane.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"`in-process`, \
       one Gateway on its own fabric, or `nats`, on the \
       broker.\"}},\"required\":[\"type\"],\"additionalProperties\":false},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"external\":{\"type\":\"object\",\"description\":\"A \
       broker somebody else runs, serving this knowledge base alone: a second \
       knowledge base on it would share the job queue and, on a `nats` signal \
       plane, the frames and the gateway's record of pending replies. The \
       launcher refuses to start a knowledge base whose `servers` another \
       knowledge base on its machine \
       names.\",\"properties\":{\"servers\":{\"type\":\"string\",\"minLength\":1,\"description\":\"Where \
       it listens: \
       `host:port`.\"},\"user\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"},\"password\":{\"$ref\":\"https://xynolog.org/protocol/SecretRef.json\"}},\"required\":[\"servers\",\"user\",\"password\"],\"additionalProperties\":false}},\"required\":[\"jobs\",\"signal\"],\"allOf\":[{\"$ref\":\"https://xynolog.org/protocol/Runner.json\"}],\"additionalProperties\":false},\"issuer\":{\"type\":\"object\",\"description\":\"The \
       issuer the knowledge base trusts: the one the launcher runs for the \
       knowledge bases on a machine, at `shared`, with the knowledge base's \
       own realm in it, or somebody else's, at \
       `external`.\",\"properties\":{\"shared\":{\"type\":\"object\",\"description\":\"The \
       issuer the launcher runs for the knowledge bases on a machine (the \
       state home's Issuer document). The launcher creates the knowledge \
       base's realm in \
       it.\",\"properties\":{\"accessTokenLifespan\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991,\"description\":\"How \
       long a token the realm mints stays valid, in seconds: the window in \
       which a disabled account can still \
       act.\"}},\"required\":[\"accessTokenLifespan\"],\"additionalProperties\":false},\"external\":{\"type\":\"object\",\"description\":\"An \
       issuer somebody else \
       runs.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"`oidc`, \
       or \
       `keycloak`.\"},\"url\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       URL in its tokens' `iss` \
       claim.\"}},\"required\":[\"type\",\"url\"],\"additionalProperties\":false},\"subjectClaim\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       claim a person's DID is built from: did:web:<site domain>:users:<its \
       value>.\"}},\"required\":[\"subjectClaim\"],\"oneOf\":[{\"required\":[\"shared\"]},{\"required\":[\"external\"]}],\"additionalProperties\":false}},\"required\":[\"logLevel\",\"gateway\",\"dispatcher\",\"archivist\",\"messaging\",\"issuer\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/VectorStore.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/VectorStore.json\",\"title\":\"VectorStore\",\"type\":\"object\",\"description\":\"The \
       vector store the launcher runs for the knowledge bases on a machine, \
       each knowledge base's index in collections of its own. It belongs to no \
       knowledge base, so its document is kept in the launcher's state home, \
       in `stack/vectors.yaml`, not in a knowledge base's repository. A \
       knowledge base keeps its index in it by naming `shared` at \
       `spec.vectors`.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"VectorStore\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"type\":\"object\",\"description\":\"The \
       vector store, and where it is \
       published.\",\"properties\":{\"type\":{\"type\":\"string\",\"minLength\":1,\"description\":\"The \
       vector store's driver: \
       `qdrant`.\"},\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"},\"port\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":65535,\"description\":\"The \
       port the vector store is published on, on this machine, where every \
       knowledge base's Smelter and Librarian reach \
       it.\"}},\"required\":[\"type\",\"image\",\"resources\",\"port\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
    ( "https://xynolog.org/protocol/WorkerPool.json",
      "{\"$schema\":\"https://json-schema.org/draft/2020-12/schema\",\"$id\":\"https://xynolog.org/protocol/WorkerPool.json\",\"title\":\"WorkerPool\",\"type\":\"object\",\"description\":\"The \
       shared worker that does knowledge bases' jobs: its image, its memory \
       and its log level. They are shared, not any knowledge base's, so its \
       document is kept in the launcher's state home, in `stack/workers.yaml`, \
       not in a knowledge base's repository. A knowledge base's jobs are done \
       when its Inference document gives a job an engine. A worker needs only \
       the Gateway, and an issuer's token with the worker's \
       role.\",\"properties\":{\"apiVersion\":{\"$ref\":\"https://xynolog.org/protocol/StackApiVersion.json\"},\"kind\":{\"type\":\"string\",\"const\":\"WorkerPool\"},\"metadata\":{\"$ref\":\"https://xynolog.org/protocol/Metadata.json\"},\"spec\":{\"type\":\"object\",\"description\":\"How \
       the worker \
       runs.\",\"properties\":{\"logLevel\":{\"$ref\":\"https://xynolog.org/protocol/LogLevel.json\"},\"worker\":{\"type\":\"object\",\"description\":\"The \
       Worker.\",\"properties\":{\"image\":{\"$ref\":\"https://xynolog.org/protocol/Image.json\"},\"resources\":{\"$ref\":\"https://xynolog.org/protocol/Resources.json\"}},\"required\":[\"image\",\"resources\"],\"additionalProperties\":false}},\"required\":[\"logLevel\",\"worker\"],\"additionalProperties\":false}},\"required\":[\"apiVersion\",\"kind\",\"metadata\",\"spec\"],\"additionalProperties\":false}"
    );
  ]
[@@ocaml.doc
  "The text of every schema a stack document is read against, and of every \
   schema those refer to, by its $id."]

let stack_kind_schemas : (string * string) list =
  [
    ("Browser", "https://xynolog.org/protocol/Browser.json");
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
