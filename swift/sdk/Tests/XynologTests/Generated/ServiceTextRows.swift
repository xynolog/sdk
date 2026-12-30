// Generated from the services' tables of protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/service_texts/swift.ml)
import Xynolog

/// A text's function, called as `serviceTextRows` says.
struct ServiceTextRow: Sendable {
  /// The function's name.
  let function: String
  /// The table's file under protocol/specs/src.
  let table: String
  /// The text's place there: each member's name or row's index.
  let place: [String]
  /// What the function answers.
  let filled: String
}

/// A text's function that takes a number, called as `numberedServiceTextRows` says.
struct NumberedServiceTextRow: Sendable {
  /// The function's name.
  let function: String
  /// The table's file under protocol/specs/src.
  let table: String
  /// The text's place there: each member's name or row's index.
  let place: [String]
  /// The digits its number is given.
  let number: String
  /// What the function answers.
  let filled: String
}

/// Every text's function, called with each placeholder its own name and a number in the digits its table states, beside the table and the place of the text it fills. Each that takes no number.
let serviceTextRows: [ServiceTextRow] = [
  ServiceTextRow(
    function: "archivistDerivedFilesViewPath", table: "archivist/derived.json",
    place: ["files", "view", "path"],
    filled: archivistDerivedFilesViewPath(shard: "{shard}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistDerivedFilesStorageUriPath", table: "archivist/derived.json",
    place: ["files", "storageUri", "path"],
    filled: archivistDerivedFilesStorageUriPath(shard: "{shard}", uriHash: "{uriHash}")),
  ServiceTextRow(
    function: "archivistLayoutFilesInferencePath", table: "archivist/layout.json",
    place: ["files", "inference", "path"],
    filled: archivistLayoutFilesInferencePath(inferenceName: "{inferenceName}")),
  ServiceTextRow(
    function: "archivistLayoutFilesResourceEventsPath", table: "archivist/layout.json",
    place: ["files", "resourceEvents", "path"],
    filled: archivistLayoutFilesResourceEventsPath(
      shard: "{shard}", resourceId: "{resourceId}", eventFile: "{eventFile}")),
  ServiceTextRow(
    function: "archivistLayoutFilesVocabularyEventsPath", table: "archivist/layout.json",
    place: ["files", "vocabularyEvents", "path"],
    filled: archivistLayoutFilesVocabularyEventsPath(eventFile: "{eventFile}")),
  ServiceTextRow(
    function: "archivistLayoutFilesPrincipalEventsPath", table: "archivist/layout.json",
    place: ["files", "principalEvents", "path"],
    filled: archivistLayoutFilesPrincipalEventsPath(
      shard: "{shard}", didHash: "{didHash}", eventFile: "{eventFile}")),
  ServiceTextRow(
    function: "archivistLayoutFilesConversationEventsPath", table: "archivist/layout.json",
    place: ["files", "conversationEvents", "path"],
    filled: archivistLayoutFilesConversationEventsPath(
      shard: "{shard}", conversationId: "{conversationId}", eventFile: "{eventFile}")),
  ServiceTextRow(
    function: "archivistLayoutFilesMessagePath", table: "archivist/layout.json",
    place: ["files", "message", "path"],
    filled: archivistLayoutFilesMessagePath(
      shard: "{shard}", conversationId: "{conversationId}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistLayoutFilesGivenTextPath", table: "archivist/layout.json",
    place: ["files", "givenText", "path"],
    filled: archivistLayoutFilesGivenTextPath(contentChecksum: "{contentChecksum}")),
  ServiceTextRow(
    function: "archivistLayoutFilesAnchoredTextPath", table: "archivist/layout.json",
    place: ["files", "anchoredText", "path"],
    filled: archivistLayoutFilesAnchoredTextPath(
      shard: "{shard}", resourceId: "{resourceId}", contentChecksum: "{contentChecksum}")),
  ServiceTextRow(
    function: "archivistLayoutStreamsResourceName", table: "archivist/layout.json",
    place: ["streams", "resource", "name"],
    filled: archivistLayoutStreamsResourceName(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistLayoutStreamsResourceDirectory", table: "archivist/layout.json",
    place: ["streams", "resource", "directory"],
    filled: archivistLayoutStreamsResourceDirectory(shard: "{shard}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistLayoutStreamsPrincipalName", table: "archivist/layout.json",
    place: ["streams", "principal", "name"],
    filled: archivistLayoutStreamsPrincipalName(principalDid: "{principalDid}")),
  ServiceTextRow(
    function: "archivistLayoutStreamsPrincipalDirectory", table: "archivist/layout.json",
    place: ["streams", "principal", "directory"],
    filled: archivistLayoutStreamsPrincipalDirectory(shard: "{shard}", didHash: "{didHash}")),
  ServiceTextRow(
    function: "archivistLayoutStreamsConversationName", table: "archivist/layout.json",
    place: ["streams", "conversation", "name"],
    filled: archivistLayoutStreamsConversationName(conversationId: "{conversationId}")),
  ServiceTextRow(
    function: "archivistLayoutStreamsConversationDirectory", table: "archivist/layout.json",
    place: ["streams", "conversation", "directory"],
    filled: archivistLayoutStreamsConversationDirectory(
      shard: "{shard}", conversationId: "{conversationId}")),
  ServiceTextRow(
    function: "archivistMessagesBootNoProjectFile", table: "archivist/messages.json",
    place: ["boot", "0", "refusal"], filled: archivistMessagesBootNoProjectFile()),
  ServiceTextRow(
    function: "archivistMessagesBootMisplacedEvents", table: "archivist/messages.json",
    place: ["boot", "1", "refusal"],
    filled: archivistMessagesBootMisplacedEvents(root: "{root}", file: "{file}")),
  ServiceTextRow(
    function: "archivistMessagesBootNotACheckout", table: "archivist/messages.json",
    place: ["boot", "2", "refusal"],
    filled: archivistMessagesBootNotACheckout(root: "{root}", why: "{why}")),
  ServiceTextRow(
    function: "archivistMessagesBootGatewaySilent", table: "archivist/messages.json",
    place: ["boot", "3", "refusal"],
    filled: archivistMessagesBootGatewaySilent(gateway: "{gateway}", reason: "{reason}")),
  ServiceTextRow(
    function: "archivistMessagesBootGatewayElsewhere", table: "archivist/messages.json",
    place: ["boot", "4", "refusal"],
    filled: archivistMessagesBootGatewayElsewhere(
      gateway: "{gateway}", served: "{served}", root: "{root}", tree: "{tree}", did: "{did}")),
  ServiceTextRow(
    function: "archivistMessagesUnsentTooLarge", table: "archivist/messages.json",
    place: ["unsent", "0", "message"],
    filled: archivistMessagesUnsentTooLarge(bytes: "{bytes}", maxBodyBytes: "{maxBodyBytes}")),
  ServiceTextRow(
    function: "archivistMessagesUnsentNotSent", table: "archivist/messages.json",
    place: ["unsent", "1", "message"], filled: archivistMessagesUnsentNotSent(why: "{why}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsJobHalfCited", table: "archivist/messages.json",
    place: ["refusals", "0", "message"],
    filled: archivistMessagesRefusalsJobHalfCited(channel: "{channel}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsUnassignedJob", table: "archivist/messages.json",
    place: ["refusals", "1", "message"],
    filled: archivistMessagesRefusalsUnassignedJob(
      channel: "{channel}", jobId: "{jobId}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsNotTheHolder", table: "archivist/messages.json",
    place: ["refusals", "2", "message"],
    filled: archivistMessagesRefusalsNotTheHolder(
      channel: "{channel}", jobId: "{jobId}", holder: "{holder}", writer: "{writer}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsAttemptNotOpen", table: "archivist/messages.json",
    place: ["refusals", "3", "message"],
    filled: archivistMessagesRefusalsAttemptNotOpen(
      channel: "{channel}", attempt: "{attempt}", jobId: "{jobId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsJobNotForThis", table: "archivist/messages.json",
    place: ["refusals", "4", "message"],
    filled: archivistMessagesRefusalsJobNotForThis(
      channel: "{channel}", jobId: "{jobId}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsJobMadeAnother", table: "archivist/messages.json",
    place: ["refusals", "5", "message"],
    filled: archivistMessagesRefusalsJobMadeAnother(
      channel: "{channel}", jobId: "{jobId}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsAnnotationElsewhere", table: "archivist/messages.json",
    place: ["refusals", "6", "message"],
    filled: archivistMessagesRefusalsAnnotationElsewhere(
      channel: "{channel}", source: "{source}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsSourcelessCreate", table: "archivist/messages.json",
    place: ["refusals", "7", "message"], filled: archivistMessagesRefusalsSourcelessCreate()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsAnnotationWithProvenance", table: "archivist/messages.json",
    place: ["refusals", "8", "message"],
    filled: archivistMessagesRefusalsAnnotationWithProvenance(
      channel: "{channel}", member: "{member}", annotationId: "{annotationId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsNotAnnotatable", table: "archivist/messages.json",
    place: ["refusals", "9", "message"],
    filled: archivistMessagesRefusalsNotAnnotatable(mediaType: "{mediaType}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsUpdateNotTheDisplay", table: "archivist/messages.json",
    place: ["refusals", "10", "message"],
    filled: archivistMessagesRefusalsUpdateNotTheDisplay(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsStorageUriScheme", table: "archivist/messages.json",
    place: ["refusals", "11", "message"],
    filled: archivistMessagesRefusalsStorageUriScheme(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsStorageUriOutside", table: "archivist/messages.json",
    place: ["refusals", "12", "message"],
    filled: archivistMessagesRefusalsStorageUriOutside(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsStorageUriHidden", table: "archivist/messages.json",
    place: ["refusals", "13", "message"],
    filled: archivistMessagesRefusalsStorageUriHidden(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsStorageUriTaken", table: "archivist/messages.json",
    place: ["refusals", "14", "message"],
    filled: archivistMessagesRefusalsStorageUriTaken(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsChecksumMismatch", table: "archivist/messages.json",
    place: ["refusals", "15", "message"],
    filled: archivistMessagesRefusalsChecksumMismatch(
      uri: "{uri}", expected: "{expected}", actual: "{actual}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsEntityTypeNotRegistered", table: "archivist/messages.json",
    place: ["refusals", "16", "message"],
    filled: archivistMessagesRefusalsEntityTypeNotRegistered(types: "{types}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsResourceNotFound", table: "archivist/messages.json",
    place: ["refusals", "17", "message"], filled: archivistMessagesRefusalsResourceNotFound()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsAnnotatedResourceNotFound",
    table: "archivist/messages.json", place: ["refusals", "18", "message"],
    filled: archivistMessagesRefusalsAnnotatedResourceNotFound(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsAnnotationNotFound", table: "archivist/messages.json",
    place: ["refusals", "19", "message"], filled: archivistMessagesRefusalsAnnotationNotFound()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsPathEscapes", table: "archivist/messages.json",
    place: ["refusals", "20", "message"], filled: archivistMessagesRefusalsPathEscapes()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsPathNotFound", table: "archivist/messages.json",
    place: ["refusals", "21", "message"], filled: archivistMessagesRefusalsPathNotFound()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsCloneSourceNotFound", table: "archivist/messages.json",
    place: ["refusals", "22", "message"], filled: archivistMessagesRefusalsCloneSourceNotFound()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsCloneContentNotFound", table: "archivist/messages.json",
    place: ["refusals", "23", "message"], filled: archivistMessagesRefusalsCloneContentNotFound()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsInvalidToken", table: "archivist/messages.json",
    place: ["refusals", "24", "message"], filled: archivistMessagesRefusalsInvalidToken()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsTokenExpired", table: "archivist/messages.json",
    place: ["refusals", "25", "message"], filled: archivistMessagesRefusalsTokenExpired()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsTokenSourceNotFound", table: "archivist/messages.json",
    place: ["refusals", "26", "message"], filled: archivistMessagesRefusalsTokenSourceNotFound()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsConversationNotFound", table: "archivist/messages.json",
    place: ["refusals", "27", "message"], filled: archivistMessagesRefusalsConversationNotFound()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsRunNotFound", table: "archivist/messages.json",
    place: ["refusals", "28", "message"],
    filled: archivistMessagesRefusalsRunNotFound(runId: "{runId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsTurnNotFound", table: "archivist/messages.json",
    place: ["refusals", "29", "message"],
    filled: archivistMessagesRefusalsTurnNotFound(turnId: "{turnId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsMessageNotFound", table: "archivist/messages.json",
    place: ["refusals", "30", "message"], filled: archivistMessagesRefusalsMessageNotFound()),
  ServiceTextRow(
    function: "archivistMessagesRefusalsIdTaken", table: "archivist/messages.json",
    place: ["refusals", "31", "message"],
    filled: archivistMessagesRefusalsIdTaken(kind: "{kind}", id: "{id}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsRunOver", table: "archivist/messages.json",
    place: ["refusals", "32", "message"], filled: archivistMessagesRefusalsRunOver(runId: "{runId}")
  ),
  ServiceTextRow(
    function: "archivistMessagesRefusalsAnswerElsewhere", table: "archivist/messages.json",
    place: ["refusals", "33", "message"],
    filled: archivistMessagesRefusalsAnswerElsewhere(turnId: "{turnId}", runId: "{runId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsShownElsewhere", table: "archivist/messages.json",
    place: ["refusals", "34", "message"],
    filled: archivistMessagesRefusalsShownElsewhere(
      turnId: "{turnId}", answersTurnId: "{answersTurnId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsNotAGivenText", table: "archivist/messages.json",
    place: ["refusals", "35", "message"],
    filled: archivistMessagesRefusalsNotAGivenText(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsCallNotFound", table: "archivist/messages.json",
    place: ["refusals", "36", "message"],
    filled: archivistMessagesRefusalsCallNotFound(runId: "{runId}", callId: "{callId}")),
  ServiceTextRow(
    function: "archivistMessagesRefusalsContentFixed", table: "archivist/messages.json",
    place: ["refusals", "37", "message"],
    filled: archivistMessagesRefusalsContentFixed(resourceId: "{resourceId}", madeAs: "{madeAs}")),
  ServiceTextRow(
    function: "archivistMessagesHttpStreamListingFailed", table: "archivist/messages.json",
    place: ["http", "0", "error"], filled: archivistMessagesHttpStreamListingFailed()),
  ServiceTextRow(
    function: "archivistMessagesHttpResourceEventsBadRequest", table: "archivist/messages.json",
    place: ["http", "1", "error"], filled: archivistMessagesHttpResourceEventsBadRequest()),
  ServiceTextRow(
    function: "archivistMessagesHttpResourceEventsReadFailed", table: "archivist/messages.json",
    place: ["http", "2", "error"], filled: archivistMessagesHttpResourceEventsReadFailed()),
  ServiceTextRow(
    function: "archivistMessagesHttpVocabularyEventsBadRequest", table: "archivist/messages.json",
    place: ["http", "3", "error"], filled: archivistMessagesHttpVocabularyEventsBadRequest()),
  ServiceTextRow(
    function: "archivistMessagesHttpVocabularyEventsReadFailed", table: "archivist/messages.json",
    place: ["http", "4", "error"], filled: archivistMessagesHttpVocabularyEventsReadFailed()),
  ServiceTextRow(
    function: "archivistMessagesHttpPrincipalEventsBadRequest", table: "archivist/messages.json",
    place: ["http", "5", "error"], filled: archivistMessagesHttpPrincipalEventsBadRequest()),
  ServiceTextRow(
    function: "archivistMessagesHttpPrincipalEventsReadFailed", table: "archivist/messages.json",
    place: ["http", "6", "error"], filled: archivistMessagesHttpPrincipalEventsReadFailed()),
  ServiceTextRow(
    function: "archivistMessagesHttpConversationEventsBadRequest", table: "archivist/messages.json",
    place: ["http", "7", "error"], filled: archivistMessagesHttpConversationEventsBadRequest()),
  ServiceTextRow(
    function: "archivistMessagesHttpConversationEventsReadFailed", table: "archivist/messages.json",
    place: ["http", "8", "error"], filled: archivistMessagesHttpConversationEventsReadFailed()),
  ServiceTextRow(
    function: "archivistMessagesHttpContentReadFailed", table: "archivist/messages.json",
    place: ["http", "9", "error"], filled: archivistMessagesHttpContentReadFailed()),
  ServiceTextRow(
    function: "archivistMessagesHttpContentNoResource", table: "archivist/messages.json",
    place: ["http", "10", "error"], filled: archivistMessagesHttpContentNoResource(id: "{id}")),
  ServiceTextRow(
    function: "archivistMessagesHttpContentNoRepresentation", table: "archivist/messages.json",
    place: ["http", "11", "error"], filled: archivistMessagesHttpContentNoRepresentation(id: "{id}")
  ),
  ServiceTextRow(
    function: "archivistMessagesHttpContentNoChecksum", table: "archivist/messages.json",
    place: ["http", "12", "error"],
    filled: archivistMessagesHttpContentNoChecksum(id: "{id}", checksum: "{checksum}")),
  ServiceTextRow(
    function: "archivistMessagesHttpContentTextNotYet", table: "archivist/messages.json",
    place: ["http", "13", "error"], filled: archivistMessagesHttpContentTextNotYet(id: "{id}")),
  ServiceTextRow(
    function: "archivistMessagesHttpContentNoSuchType", table: "archivist/messages.json",
    place: ["http", "14", "error"], filled: archivistMessagesHttpContentNoSuchType(id: "{id}")),
  ServiceTextRow(
    function: "archivistMessagesHttpContentRangeNotSatisfiable", table: "archivist/messages.json",
    place: ["http", "15", "error"],
    filled: archivistMessagesHttpContentRangeNotSatisfiable(length: "{length}")),
  ServiceTextRow(
    function: "archivistMessagesHttpAnnotationsNotFound", table: "archivist/messages.json",
    place: ["http", "16", "error"], filled: archivistMessagesHttpAnnotationsNotFound()),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadUnattributed", table: "archivist/messages.json",
    place: ["http", "17", "error"], filled: archivistMessagesHttpUploadUnattributed()),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadNotMultipart", table: "archivist/messages.json",
    place: ["http", "18", "error"], filled: archivistMessagesHttpUploadNotMultipart()),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadUnsupportedMedia", table: "archivist/messages.json",
    place: ["http", "19", "error"],
    filled: archivistMessagesHttpUploadUnsupportedMedia(type: "{type}")),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadKeyReused", table: "archivist/messages.json",
    place: ["http", "20", "error"], filled: archivistMessagesHttpUploadKeyReused()),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadSourceNotFound", table: "archivist/messages.json",
    place: ["http", "21", "error"], filled: archivistMessagesHttpUploadSourceNotFound()),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadJobNotHeld", table: "archivist/messages.json",
    place: ["http", "22", "error"],
    filled: archivistMessagesHttpUploadJobNotHeld(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadJobNotForThis", table: "archivist/messages.json",
    place: ["http", "23", "error"],
    filled: archivistMessagesHttpUploadJobNotForThis(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadJobMadeAnother", table: "archivist/messages.json",
    place: ["http", "24", "error"],
    filled: archivistMessagesHttpUploadJobMadeAnother(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadRefused", table: "archivist/messages.json",
    place: ["http", "25", "error"], filled: archivistMessagesHttpUploadRefused(refusal: "{refusal}")
  ),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationUnattributed", table: "archivist/messages.json",
    place: ["http", "26", "error"], filled: archivistMessagesHttpRepresentationUnattributed()),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationNotMultipart", table: "archivist/messages.json",
    place: ["http", "27", "error"], filled: archivistMessagesHttpRepresentationNotMultipart()),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationUnsupportedMedia",
    table: "archivist/messages.json", place: ["http", "28", "error"],
    filled: archivistMessagesHttpRepresentationUnsupportedMedia(type: "{type}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationNotAnAnchoredText",
    table: "archivist/messages.json", place: ["http", "29", "error"],
    filled: archivistMessagesHttpRepresentationNotAnAnchoredText(why: "{why}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationTextHalfCited", table: "archivist/messages.json",
    place: ["http", "30", "error"], filled: archivistMessagesHttpRepresentationTextHalfCited()),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationTextUnassigned", table: "archivist/messages.json",
    place: ["http", "31", "error"],
    filled: archivistMessagesHttpRepresentationTextUnassigned(
      resourceId: "{resourceId}", jobId: "{jobId}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationTextNotTheHolder",
    table: "archivist/messages.json", place: ["http", "32", "error"],
    filled: archivistMessagesHttpRepresentationTextNotTheHolder(
      jobId: "{jobId}", holder: "{holder}", writer: "{writer}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationTextAttemptNotOpen",
    table: "archivist/messages.json", place: ["http", "33", "error"],
    filled: archivistMessagesHttpRepresentationTextAttemptNotOpen(
      attempt: "{attempt}", jobId: "{jobId}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationTextOfAnotherJob",
    table: "archivist/messages.json", place: ["http", "34", "error"],
    filled: archivistMessagesHttpRepresentationTextOfAnotherJob(
      jobId: "{jobId}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationTextNotDerived", table: "archivist/messages.json",
    place: ["http", "35", "error"],
    filled: archivistMessagesHttpRepresentationTextNotDerived(type: "{type}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationTextOfOtherContent",
    table: "archivist/messages.json", place: ["http", "36", "error"],
    filled: archivistMessagesHttpRepresentationTextOfOtherContent()),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationTextReplaced", table: "archivist/messages.json",
    place: ["http", "37", "error"],
    filled: archivistMessagesHttpRepresentationTextReplaced(checksum: "{checksum}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationNoResource", table: "archivist/messages.json",
    place: ["http", "38", "error"], filled: archivistMessagesHttpRepresentationNoResource()),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationRefused", table: "archivist/messages.json",
    place: ["http", "39", "error"],
    filled: archivistMessagesHttpRepresentationRefused(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpMessageUnattributed", table: "archivist/messages.json",
    place: ["http", "40", "error"], filled: archivistMessagesHttpMessageUnattributed()),
  ServiceTextRow(
    function: "archivistMessagesHttpMessageNotAnId", table: "archivist/messages.json",
    place: ["http", "41", "error"], filled: archivistMessagesHttpMessageNotAnId(name: "{name}")),
  ServiceTextRow(
    function: "archivistMessagesHttpMessageNotMultipart", table: "archivist/messages.json",
    place: ["http", "42", "error"], filled: archivistMessagesHttpMessageNotMultipart()),
  ServiceTextRow(
    function: "archivistMessagesHttpMessageUnsupportedMedia", table: "archivist/messages.json",
    place: ["http", "43", "error"],
    filled: archivistMessagesHttpMessageUnsupportedMedia(type: "{type}")),
  ServiceTextRow(
    function: "archivistMessagesHttpMessageMisplaced", table: "archivist/messages.json",
    place: ["http", "44", "error"],
    filled: archivistMessagesHttpMessageMisplaced(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpMessageAnother", table: "archivist/messages.json",
    place: ["http", "45", "error"], filled: archivistMessagesHttpMessageAnother(turnId: "{turnId}")),
  ServiceTextRow(
    function: "archivistMessagesHttpMessageRefused", table: "archivist/messages.json",
    place: ["http", "46", "error"],
    filled: archivistMessagesHttpMessageRefused(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpGivenUnattributed", table: "archivist/messages.json",
    place: ["http", "47", "error"], filled: archivistMessagesHttpGivenUnattributed()),
  ServiceTextRow(
    function: "archivistMessagesHttpGivenNotMultipart", table: "archivist/messages.json",
    place: ["http", "48", "error"], filled: archivistMessagesHttpGivenNotMultipart()),
  ServiceTextRow(
    function: "archivistMessagesHttpGivenNoText", table: "archivist/messages.json",
    place: ["http", "49", "error"], filled: archivistMessagesHttpGivenNoText()),
  ServiceTextRow(
    function: "archivistMessagesHttpGivenNotJson", table: "archivist/messages.json",
    place: ["http", "50", "error"], filled: archivistMessagesHttpGivenNotJson()),
  ServiceTextRow(
    function: "archivistMessagesHttpGivenMadeOtherwise", table: "archivist/messages.json",
    place: ["http", "51", "error"],
    filled: archivistMessagesHttpGivenMadeOtherwise(madeAs: "{madeAs}")),
  ServiceTextRow(
    function: "archivistMessagesHttpGivenRefused", table: "archivist/messages.json",
    place: ["http", "52", "error"], filled: archivistMessagesHttpGivenRefused(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpConversationReadNotFound", table: "archivist/messages.json",
    place: ["http", "53", "error"], filled: archivistMessagesHttpConversationReadNotFound()),
  ServiceTextRow(
    function: "archivistMessagesHttpRunReadNoConversation", table: "archivist/messages.json",
    place: ["http", "54", "error"], filled: archivistMessagesHttpRunReadNoConversation()),
  ServiceTextRow(
    function: "archivistMessagesHttpRunReadNotFound", table: "archivist/messages.json",
    place: ["http", "55", "error"], filled: archivistMessagesHttpRunReadNotFound()),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadAnchoredTextType", table: "archivist/messages.json",
    place: ["http", "56", "error"],
    filled: archivistMessagesHttpUploadAnchoredTextType(type: "{type}")),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadPlaceInvalid", table: "archivist/messages.json",
    place: ["http", "57", "error"],
    filled: archivistMessagesHttpUploadPlaceInvalid(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadPlaceTaken", table: "archivist/messages.json",
    place: ["http", "58", "error"], filled: archivistMessagesHttpUploadPlaceTaken(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesHttpUploadPlaceEmpty", table: "archivist/messages.json",
    place: ["http", "59", "error"], filled: archivistMessagesHttpUploadPlaceEmpty(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationAnchoredTextType",
    table: "archivist/messages.json", place: ["http", "60", "error"],
    filled: archivistMessagesHttpRepresentationAnchoredTextType(type: "{type}")),
  ServiceTextRow(
    function: "archivistMessagesHttpMessageAnchoredTextType", table: "archivist/messages.json",
    place: ["http", "61", "error"],
    filled: archivistMessagesHttpMessageAnchoredTextType(type: "{type}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationPlaceInvalid", table: "archivist/messages.json",
    place: ["http", "62", "error"],
    filled: archivistMessagesHttpRepresentationPlaceInvalid(refusal: "{refusal}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationPlaceTaken", table: "archivist/messages.json",
    place: ["http", "63", "error"],
    filled: archivistMessagesHttpRepresentationPlaceTaken(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesHttpRepresentationPlaceEmpty", table: "archivist/messages.json",
    place: ["http", "64", "error"],
    filled: archivistMessagesHttpRepresentationPlaceEmpty(uri: "{uri}")),
  ServiceTextRow(
    function: "archivistMessagesLoggedNotAnEventFieldsWhat", table: "archivist/messages.json",
    place: ["logged", "0", "fields", "what"],
    filled: archivistMessagesLoggedNotAnEventFieldsWhat(path: "{path}", line: "{line}")),
  ServiceTextRow(
    function: "archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory",
    table: "archivist/messages.json", place: ["logged", "1", "fields", "directory"],
    filled: archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory(directory: "{directory}")),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsWithoutUser", table: "dispatcher/messages.json",
    place: ["refusals", "0", "message"],
    filled: dispatcherMessagesRefusalsWithoutUser(operation: "{operation}")),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsEntityTypeNotRegistered",
    table: "dispatcher/messages.json", place: ["refusals", "1", "message"],
    filled: dispatcherMessagesRefusalsEntityTypeNotRegistered(types: "{types}")),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsTagSchemaNotRegistered", table: "dispatcher/messages.json",
    place: ["refusals", "2", "message"],
    filled: dispatcherMessagesRefusalsTagSchemaNotRegistered(schemaId: "{schemaId}")),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsYieldParameter", table: "dispatcher/messages.json",
    place: ["refusals", "3", "message"],
    filled: dispatcherMessagesRefusalsYieldParameter(params: "{params}")),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsJobTooLarge", table: "dispatcher/messages.json",
    place: ["refusals", "4", "message"], filled: dispatcherMessagesRefusalsJobTooLarge()),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsNonePending", table: "dispatcher/messages.json",
    place: ["refusals", "5", "message"], filled: dispatcherMessagesRefusalsNonePending()),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsNotRegistered", table: "dispatcher/messages.json",
    place: ["refusals", "6", "message"], filled: dispatcherMessagesRefusalsNotRegistered()),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsJobNotFound", table: "dispatcher/messages.json",
    place: ["refusals", "7", "message"], filled: dispatcherMessagesRefusalsJobNotFound()),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsResultOfAnother", table: "dispatcher/messages.json",
    place: ["refusals", "8", "message"], filled: dispatcherMessagesRefusalsResultOfAnother()),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsNoAnswerInTime", table: "dispatcher/messages.json",
    place: ["refusals", "9", "message"],
    filled: dispatcherMessagesRefusalsNoAnswerInTime(who: "{who}")),
  ServiceTextRow(
    function: "dispatcherMessagesRefusalsListNotSent", table: "dispatcher/messages.json",
    place: ["refusals", "10", "message"],
    filled: dispatcherMessagesRefusalsListNotSent(why: "{why}")),
  ServiceTextRow(
    function: "gatewayMediaTokenClaimsIss", table: "gateway/media-token.json",
    place: ["claims", "iss"], filled: gatewayMediaTokenClaimsIss(domain: "{domain}")),
  ServiceTextRow(
    function: "gatewayMediaTokenClaimsSub", table: "gateway/media-token.json",
    place: ["claims", "sub"], filled: gatewayMediaTokenClaimsSub(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "gatewayMediaTokenClaimsChecksum", table: "gateway/media-token.json",
    place: ["claims", "checksum"], filled: gatewayMediaTokenClaimsChecksum(checksum: "{checksum}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesNoCredential", table: "gateway/messages.json",
    place: ["messages", "0", "error"], filled: gatewayMessagesMessagesNoCredential()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesRefusedToken", table: "gateway/messages.json",
    place: ["messages", "1", "error"], filled: gatewayMessagesMessagesRefusedToken()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesRefusedMediaToken", table: "gateway/messages.json",
    place: ["messages", "2", "error"], filled: gatewayMessagesMessagesRefusedMediaToken()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesRefusalRate", table: "gateway/messages.json",
    place: ["messages", "3", "error"], filled: gatewayMessagesMessagesRefusalRate()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesNotJson", table: "gateway/messages.json",
    place: ["messages", "4", "error"], filled: gatewayMessagesMessagesNotJson()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesNoIdempotencyKey", table: "gateway/messages.json",
    place: ["messages", "5", "error"], filled: gatewayMessagesMessagesNoIdempotencyKey()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesIdempotencyKeyNotText", table: "gateway/messages.json",
    place: ["messages", "6", "error"], filled: gatewayMessagesMessagesIdempotencyKeyNotText()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesIdempotencyKeyLength", table: "gateway/messages.json",
    place: ["messages", "7", "error"],
    filled: gatewayMessagesMessagesIdempotencyKeyLength(
      minLength: "{minLength}", maxLength: "{maxLength}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesNotAnId", table: "gateway/messages.json",
    place: ["messages", "8", "error"], filled: gatewayMessagesMessagesNotAnId(name: "{name}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesUnknownChannel", table: "gateway/messages.json",
    place: ["messages", "9", "error"],
    filled: gatewayMessagesMessagesUnknownChannel(channel: "{channel}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesNotEmitted", table: "gateway/messages.json",
    place: ["messages", "10", "error"],
    filled: gatewayMessagesMessagesNotEmitted(channel: "{channel}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesEmitForbidden", table: "gateway/messages.json",
    place: ["messages", "11", "error"],
    filled: gatewayMessagesMessagesEmitForbidden(role: "{role}", channel: "{channel}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesInvalidPayload", table: "gateway/messages.json",
    place: ["messages", "12", "error"],
    filled: gatewayMessagesMessagesInvalidPayload(channel: "{channel}", problems: "{problems}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesCorrelationWithoutClient", table: "gateway/messages.json",
    place: ["messages", "13", "error"],
    filled: gatewayMessagesMessagesCorrelationWithoutClient(channel: "{channel}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesNoSubscription", table: "gateway/messages.json",
    place: ["messages", "14", "error"], filled: gatewayMessagesMessagesNoSubscription()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesDuplicateScope", table: "gateway/messages.json",
    place: ["messages", "15", "error"],
    filled: gatewayMessagesMessagesDuplicateScope(scope: "{scope}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesNotFound", table: "gateway/messages.json",
    place: ["messages", "16", "error"], filled: gatewayMessagesMessagesNotFound()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesResourceNotFound", table: "gateway/messages.json",
    place: ["messages", "17", "error"], filled: gatewayMessagesMessagesResourceNotFound()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesConversationNotFound", table: "gateway/messages.json",
    place: ["messages", "18", "error"], filled: gatewayMessagesMessagesConversationNotFound()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesRunNotFound", table: "gateway/messages.json",
    place: ["messages", "19", "error"], filled: gatewayMessagesMessagesRunNotFound()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesRepresentationNotFound", table: "gateway/messages.json",
    place: ["messages", "20", "error"], filled: gatewayMessagesMessagesRepresentationNotFound()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesCorrelationClaimed", table: "gateway/messages.json",
    place: ["messages", "21", "error"],
    filled: gatewayMessagesMessagesCorrelationClaimed(correlationId: "{correlationId}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesTooLarge", table: "gateway/messages.json",
    place: ["messages", "22", "error"],
    filled: gatewayMessagesMessagesTooLarge(maxBodyBytes: "{maxBodyBytes}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesIdempotencyKeyReused", table: "gateway/messages.json",
    place: ["messages", "23", "error"], filled: gatewayMessagesMessagesIdempotencyKeyReused()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesEmitRate", table: "gateway/messages.json",
    place: ["messages", "24", "error"], filled: gatewayMessagesMessagesEmitRate()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesUnansweredRequests", table: "gateway/messages.json",
    place: ["messages", "25", "error"],
    filled: gatewayMessagesMessagesUnansweredRequests(max: "{max}")),
  ServiceTextRow(
    function: "gatewayMessagesMessagesStreams", table: "gateway/messages.json",
    place: ["messages", "26", "error"], filled: gatewayMessagesMessagesStreams()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesInternal", table: "gateway/messages.json",
    place: ["messages", "27", "error"], filled: gatewayMessagesMessagesInternal()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesContentStoreUnavailable", table: "gateway/messages.json",
    place: ["messages", "28", "error"], filled: gatewayMessagesMessagesContentStoreUnavailable()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesPlaneUnavailable", table: "gateway/messages.json",
    place: ["messages", "29", "error"], filled: gatewayMessagesMessagesPlaneUnavailable()),
  ServiceTextRow(
    function: "gatewayMessagesMessagesCapacity", table: "gateway/messages.json",
    place: ["messages", "30", "error"], filled: gatewayMessagesMessagesCapacity()),
  ServiceTextRow(
    function: "gatewayMessagesFailuresPeerUnavailable", table: "gateway/messages.json",
    place: ["failures", "0", "message"],
    filled: gatewayMessagesFailuresPeerUnavailable(channel: "{channel}")),
  ServiceTextRow(
    function: "gatewayMessagesChallengesNoCredential", table: "gateway/messages.json",
    place: ["challenges", "noCredential"],
    filled: gatewayMessagesChallengesNoCredential(origin: "{origin}")),
  ServiceTextRow(
    function: "gatewayMessagesChallengesRefused", table: "gateway/messages.json",
    place: ["challenges", "refused"], filled: gatewayMessagesChallengesRefused(origin: "{origin}")),
  ServiceTextRow(
    function: "librarianMessagesBootGraphInMemory", table: "librarian/messages.json",
    place: ["boot", "4", "refusal"], filled: librarianMessagesBootGraphInMemory()),
  ServiceTextRow(
    function: "librarianMessagesBootVectorsInMemory", table: "librarian/messages.json",
    place: ["boot", "5", "refusal"], filled: librarianMessagesBootVectorsInMemory()),
  ServiceTextRow(
    function: "librarianMessagesBootSettleTooLong", table: "librarian/messages.json",
    place: ["boot", "6", "refusal"],
    filled: librarianMessagesBootSettleTooLong(
      bound: "{bound}", graphWaitMs: "{graphWaitMs}", heldJobStallMs: "{heldJobStallMs}")),
  ServiceTextRow(
    function: "librarianMessagesBootServiceAccountUnset", table: "librarian/messages.json",
    place: ["boot", "7", "refusal"],
    filled: librarianMessagesBootServiceAccountUnset(variable: "{variable}")),
  ServiceTextRow(
    function: "librarianMessagesBootSecretUnset", table: "librarian/messages.json",
    place: ["boot", "8", "refusal"], filled: librarianMessagesBootSecretUnset(member: "{member}")),
  ServiceTextRow(
    function: "librarianMessagesBootApiKeyUnnamed", table: "librarian/messages.json",
    place: ["boot", "9", "refusal"],
    filled: librarianMessagesBootApiKeyUnnamed(
      actor: "{actor}", provider: "{provider}", refused: "{refused}")),
  ServiceTextRow(
    function: "librarianMessagesBootCatalogueRefused", table: "librarian/messages.json",
    place: ["boot", "10", "refusal"],
    filled: librarianMessagesBootCatalogueRefused(
      catalogue: "{catalogue}", actor: "{actor}", refused: "{refused}")),
  ServiceTextRow(
    function: "librarianMessagesBootProviderUnmade", table: "librarian/messages.json",
    place: ["boot", "11", "refusal"],
    filled: librarianMessagesBootProviderUnmade(
      actor: "{actor}", provider: "{provider}", refused: "{refused}")),
  ServiceTextRow(
    function: "librarianMessagesBootSchemaUnheld", table: "librarian/messages.json",
    place: ["boot", "12", "refusal"],
    filled: librarianMessagesBootSchemaUnheld(
      actor: "{actor}", model: "{model}", refused: "{refused}")),
  ServiceTextRow(
    function: "librarianMessagesFailuresBusy", table: "librarian/messages.json",
    place: ["failures", "0", "message"],
    filled: librarianMessagesFailuresBusy(waiting: "{waiting}", channel: "{channel}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedSchemaUnansweredFieldsActor",
    table: "librarian/messages.json", place: ["logged", "0", "fields", "actor"],
    filled: librarianMessagesLoggedSchemaUnansweredFieldsActor(actor: "{actor}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedSchemaUnansweredFieldsModel",
    table: "librarian/messages.json", place: ["logged", "0", "fields", "model"],
    filled: librarianMessagesLoggedSchemaUnansweredFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedRequestMalformedFieldsChannel",
    table: "librarian/messages.json", place: ["logged", "1", "fields", "channel"],
    filled: librarianMessagesLoggedRequestMalformedFieldsChannel(channel: "{channel}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedRequestMalformedFieldsFault",
    table: "librarian/messages.json", place: ["logged", "1", "fields", "fault"],
    filled: librarianMessagesLoggedRequestMalformedFieldsFault(fault: "{fault}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedSignalMalformedFieldsChannel",
    table: "librarian/messages.json", place: ["logged", "2", "fields", "channel"],
    filled: librarianMessagesLoggedSignalMalformedFieldsChannel(channel: "{channel}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedSignalMalformedFieldsFault", table: "librarian/messages.json",
    place: ["logged", "2", "fields", "fault"],
    filled: librarianMessagesLoggedSignalMalformedFieldsFault(fault: "{fault}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedViewUnreadFieldsResourceId", table: "librarian/messages.json",
    place: ["logged", "3", "fields", "resourceId"],
    filled: librarianMessagesLoggedViewUnreadFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedPreviewUnreadFieldsResourceId",
    table: "librarian/messages.json", place: ["logged", "5", "fields", "resourceId"],
    filled: librarianMessagesLoggedPreviewUnreadFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedReplyUnsentFieldsChannel", table: "librarian/messages.json",
    place: ["logged", "6", "fields", "channel"],
    filled: librarianMessagesLoggedReplyUnsentFieldsChannel(channel: "{channel}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedFailureUnsentFieldsChannel", table: "librarian/messages.json",
    place: ["logged", "7", "fields", "channel"],
    filled: librarianMessagesLoggedFailureUnsentFieldsChannel(channel: "{channel}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedNeighboursFromViewsFieldsCount",
    table: "librarian/messages.json", place: ["logged", "10", "fields", "count"],
    filled: librarianMessagesLoggedNeighboursFromViewsFieldsCount(count: "{count}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedVectorHitsFromViewsFieldsCount",
    table: "librarian/messages.json", place: ["logged", "11", "fields", "count"],
    filled: librarianMessagesLoggedVectorHitsFromViewsFieldsCount(count: "{count}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedTextHitsFromViewsFieldsCount",
    table: "librarian/messages.json", place: ["logged", "12", "fields", "count"],
    filled: librarianMessagesLoggedTextHitsFromViewsFieldsCount(count: "{count}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedTextScoresFieldsChunkHits", table: "librarian/messages.json",
    place: ["logged", "13", "fields", "chunkHits"],
    filled: librarianMessagesLoggedTextScoresFieldsChunkHits(chunkHits: "{chunkHits}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedTextScoresFieldsResources", table: "librarian/messages.json",
    place: ["logged", "13", "fields", "resources"],
    filled: librarianMessagesLoggedTextScoresFieldsResources(resources: "{resources}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedTextScoresFieldsAboveFloor", table: "librarian/messages.json",
    place: ["logged", "13", "fields", "aboveFloor"],
    filled: librarianMessagesLoggedTextScoresFieldsAboveFloor(aboveFloor: "{aboveFloor}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedTextScoresFieldsBelowFloor", table: "librarian/messages.json",
    place: ["logged", "13", "fields", "belowFloor"],
    filled: librarianMessagesLoggedTextScoresFieldsBelowFloor(belowFloor: "{belowFloor}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedGraphBehindFieldsResourceId",
    table: "librarian/messages.json", place: ["logged", "15", "fields", "resourceId"],
    filled: librarianMessagesLoggedGraphBehindFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedGraphBehindFieldsLastSequence",
    table: "librarian/messages.json", place: ["logged", "15", "fields", "lastSequence"],
    filled: librarianMessagesLoggedGraphBehindFieldsLastSequence(lastSequence: "{lastSequence}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedIndexUnsettledFieldsResourceId",
    table: "librarian/messages.json", place: ["logged", "16", "fields", "resourceId"],
    filled: librarianMessagesLoggedIndexUnsettledFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedCitationsSoughtFieldsResourceId",
    table: "librarian/messages.json", place: ["logged", "17", "fields", "resourceId"],
    filled: librarianMessagesLoggedCitationsSoughtFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedCitationsSoughtFieldsMotivation",
    table: "librarian/messages.json", place: ["logged", "17", "fields", "motivation"],
    filled: librarianMessagesLoggedCitationsSoughtFieldsMotivation(motivation: "{motivation}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedCitingFromViewFieldsResourceId",
    table: "librarian/messages.json", place: ["logged", "18", "fields", "resourceId"],
    filled: librarianMessagesLoggedCitingFromViewFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedCitingUndescribedFieldsResourceId",
    table: "librarian/messages.json", place: ["logged", "19", "fields", "resourceId"],
    filled: librarianMessagesLoggedCitingUndescribedFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "librarianMessagesLoggedConversationsUntitledFieldsResourceId",
    table: "librarian/messages.json", place: ["logged", "20", "fields", "resourceId"],
    filled: librarianMessagesLoggedConversationsUntitledFieldsResourceId(resourceId: "{resourceId}")
  ),
  ServiceTextRow(
    function: "serviceEnvironmentBootRefusalsLine", table: "service-environment/boot-refusals.json",
    place: ["line"], filled: serviceEnvironmentBootRefusalsLine(refusal: "{refusal}")),
  ServiceTextRow(
    function: "serviceEnvironmentBootRefusalsRefusalsUnnamed",
    table: "service-environment/boot-refusals.json", place: ["refusals", "0", "refusal"],
    filled: serviceEnvironmentBootRefusalsRefusalsUnnamed(service: "{service}")),
  ServiceTextRow(
    function: "serviceEnvironmentBootRefusalsRefusalsUnreadable",
    table: "service-environment/boot-refusals.json", place: ["refusals", "1", "refusal"],
    filled: serviceEnvironmentBootRefusalsRefusalsUnreadable(
      service: "{service}", path: "{path}", reason: "{reason}", schema: "{schema}")),
  ServiceTextRow(
    function: "serviceEnvironmentBootRefusalsRefusalsNotJson",
    table: "service-environment/boot-refusals.json", place: ["refusals", "2", "refusal"],
    filled: serviceEnvironmentBootRefusalsRefusalsNotJson(path: "{path}", reason: "{reason}")),
  ServiceTextRow(
    function: "serviceEnvironmentBootRefusalsRefusalsInvalid",
    table: "service-environment/boot-refusals.json", place: ["refusals", "3", "refusal"],
    filled: serviceEnvironmentBootRefusalsRefusalsInvalid(
      path: "{path}", service: "{service}", schema: "{schema}", fault: "{fault}")),
  ServiceTextRow(
    function: "serviceEnvironmentBootRefusalsRefusalsNoServiceAccount",
    table: "service-environment/boot-refusals.json", place: ["refusals", "4", "refusal"],
    filled: serviceEnvironmentBootRefusalsRefusalsNoServiceAccount(
      missing: "{missing}", service: "{service}")),
  ServiceTextRow(
    function: "serviceEnvironmentBootRefusalsRefusalsUnset",
    table: "service-environment/boot-refusals.json", place: ["refusals", "5", "refusal"],
    filled: serviceEnvironmentBootRefusalsRefusalsUnset(field: "{field}", name: "{name}")),
  ServiceTextRow(
    function: "serviceTelemetryLogLinesLoggerSimple", table: "service-telemetry/log-lines.json",
    place: ["logger", "simple"],
    filled: serviceTelemetryLogLinesLoggerSimple(
      timestamp: "{timestamp}", level: "{LEVEL}", message: "{message}")),
  ServiceTextRow(
    function: "serviceTelemetryLogLinesSupervisorLine", table: "service-telemetry/log-lines.json",
    place: ["supervisor", "line"],
    filled: serviceTelemetryLogLinesSupervisorLine(time: "{time}", name: "{name}", count: "{count}")
  ),
  ServiceTextRow(
    function: "serviceTelemetryLogLinesSupervisorCounted",
    table: "service-telemetry/log-lines.json", place: ["supervisor", "counted"],
    filled: serviceTelemetryLogLinesSupervisorCounted(name: "{name}")),
  ServiceTextRow(
    function: "serviceTelemetryMessagesLoggedConfirmedFieldsDomain",
    table: "service-telemetry/messages.json", place: ["logged", "0", "fields", "domain"],
    filled: serviceTelemetryMessagesLoggedConfirmedFieldsDomain(domain: "{domain}")),
  ServiceTextRow(
    function: "serviceTelemetryMessagesLoggedConfirmedFieldsDid",
    table: "service-telemetry/messages.json", place: ["logged", "0", "fields", "did"],
    filled: serviceTelemetryMessagesLoggedConfirmedFieldsDid(did: "{did}")),
  ServiceTextRow(
    function: "serviceTelemetryTelemetryResourceServiceName",
    table: "service-telemetry/telemetry.json", place: ["resource", "0", "default"],
    filled: serviceTelemetryTelemetryResourceServiceName(service: "{service}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedNotIndexedFieldsResourceId", table: "smelter/messages.json",
    place: ["logged", "0", "fields", "resourceId"],
    filled: smelterMessagesLoggedNotIndexedFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedNotIndexedFieldsReason", table: "smelter/messages.json",
    place: ["logged", "0", "fields", "reason"],
    filled: smelterMessagesLoggedNotIndexedFieldsReason(reason: "{reason}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedNotIndexedFieldsContentType", table: "smelter/messages.json",
    place: ["logged", "0", "fields", "contentType"],
    filled: smelterMessagesLoggedNotIndexedFieldsContentType(mediaType: "{mediaType}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedNotIndexedFieldsContentChecksum",
    table: "smelter/messages.json", place: ["logged", "0", "fields", "contentChecksum"],
    filled: smelterMessagesLoggedNotIndexedFieldsContentChecksum(checksum: "{checksum}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedContentUnreadFieldsResourceId", table: "smelter/messages.json",
    place: ["logged", "1", "fields", "resourceId"],
    filled: smelterMessagesLoggedContentUnreadFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedEventFailedFieldsResourceId", table: "smelter/messages.json",
    place: ["logged", "2", "fields", "resourceId"],
    filled: smelterMessagesLoggedEventFailedFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedEventFailedFieldsProvider", table: "smelter/messages.json",
    place: ["logged", "2", "fields", "provider"],
    filled: smelterMessagesLoggedEventFailedFieldsProvider(provider: "{provider}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedEventFailedFieldsModel", table: "smelter/messages.json",
    place: ["logged", "2", "fields", "model"],
    filled: smelterMessagesLoggedEventFailedFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "smelterMessagesLoggedEventFailedFieldsStatus", table: "smelter/messages.json",
    place: ["logged", "2", "fields", "status"],
    filled: smelterMessagesLoggedEventFailedFieldsStatus(status: "{status}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedFrameUnrecordedFieldsChannel", table: "weaver/messages.json",
    place: ["logged", "0", "fields", "channel"],
    filled: weaverMessagesLoggedFrameUnrecordedFieldsChannel(channel: "{channel}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentMissingNodeFieldsResourceId",
    table: "weaver/messages.json", place: ["logged", "1", "fields", "resourceId"],
    filled: weaverMessagesLoggedDivergentMissingNodeFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId",
    table: "weaver/messages.json", place: ["logged", "2", "fields", "resourceId"],
    filled: weaverMessagesLoggedDivergentArchivedMismatchFieldsResourceId(
      resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId",
    table: "weaver/messages.json", place: ["logged", "3", "fields", "resourceId"],
    filled: weaverMessagesLoggedDivergentEntityTypesMismatchFieldsResourceId(
      resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId",
    table: "weaver/messages.json", place: ["logged", "4", "fields", "resourceId"],
    filled: weaverMessagesLoggedDivergentAnnotationSetMismatchFieldsResourceId(
      resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId",
    table: "weaver/messages.json", place: ["logged", "5", "fields", "resourceId"],
    filled: weaverMessagesLoggedDivergentAnnotationCreatorUnrecordedFieldsResourceId(
      resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId",
    table: "weaver/messages.json", place: ["logged", "6", "fields", "resourceId"],
    filled: weaverMessagesLoggedDivergentAnnotationContentMismatchFieldsResourceId(
      resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentMissingConversationFieldsConversationId",
    table: "weaver/messages.json", place: ["logged", "7", "fields", "conversationId"],
    filled: weaverMessagesLoggedDivergentMissingConversationFieldsConversationId(
      conversationId: "{conversationId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentConversationTurnsMismatchFieldsConversationId",
    table: "weaver/messages.json", place: ["logged", "8", "fields", "conversationId"],
    filled: weaverMessagesLoggedDivergentConversationTurnsMismatchFieldsConversationId(
      conversationId: "{conversationId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedDivergentConversationGivenMismatchFieldsConversationId",
    table: "weaver/messages.json", place: ["logged", "9", "fields", "conversationId"],
    filled: weaverMessagesLoggedDivergentConversationGivenMismatchFieldsConversationId(
      conversationId: "{conversationId}")),
  ServiceTextRow(
    function: "weaverMessagesLoggedRebuildMalformedFieldsError", table: "weaver/messages.json",
    place: ["logged", "10", "fields", "error"],
    filled: weaverMessagesLoggedRebuildMalformedFieldsError(fault: "{fault}")),
  ServiceTextRow(
    function: "workerMessagesBootKeyUnset", table: "worker/messages.json",
    place: ["boot", "4", "refusal"], filled: workerMessagesBootKeyUnset()),
  ServiceTextRow(
    function: "workerMessagesBootKeyUnreadable", table: "worker/messages.json",
    place: ["boot", "5", "refusal"], filled: workerMessagesBootKeyUnreadable()),
  ServiceTextRow(
    function: "workerMessagesBootKeyNotRsa", table: "worker/messages.json",
    place: ["boot", "6", "refusal"], filled: workerMessagesBootKeyNotRsa()),
  ServiceTextRow(
    function: "workerMessagesBootApiKeyUnset", table: "worker/messages.json",
    place: ["boot", "7", "refusal"],
    filled: workerMessagesBootApiKeyUnset(knowledgeBase: "{knowledgeBase}", engine: "{engine}")),
  ServiceTextRow(
    function: "workerMessagesBootApiKeyUnnamed", table: "worker/messages.json",
    place: ["boot", "8", "refusal"],
    filled: workerMessagesBootApiKeyUnnamed(
      knowledgeBase: "{knowledgeBase}", engine: "{engine}", provider: "{provider}",
      refused: "{refused}")),
  ServiceTextRow(
    function: "workerMessagesBootCatalogueRefused", table: "worker/messages.json",
    place: ["boot", "9", "refusal"],
    filled: workerMessagesBootCatalogueRefused(
      catalogue: "{catalogue}", knowledgeBase: "{knowledgeBase}", engine: "{engine}",
      refused: "{refused}")),
  ServiceTextRow(
    function: "workerMessagesBootProviderUnmade", table: "worker/messages.json",
    place: ["boot", "10", "refusal"],
    filled: workerMessagesBootProviderUnmade(
      knowledgeBase: "{knowledgeBase}", engine: "{engine}", provider: "{provider}",
      refused: "{refused}")),
  ServiceTextRow(
    function: "workerMessagesBootDomainTwice", table: "worker/messages.json",
    place: ["boot", "11", "refusal"],
    filled: workerMessagesBootDomainTwice(later: "{later}", earlier: "{earlier}")),
  ServiceTextRow(
    function: "workerMessagesBootTextByAModel", table: "worker/messages.json",
    place: ["boot", "12", "refusal"],
    filled: workerMessagesBootTextByAModel(
      knowledgeBase: "{knowledgeBase}", engine: "{engine}", filter: "{filter}")),
  ServiceTextRow(
    function: "workerMessagesBootReaderUnready", table: "worker/messages.json",
    place: ["boot", "13", "refusal"],
    filled: workerMessagesBootReaderUnready(
      knowledgeBase: "{knowledgeBase}", engine: "{engine}", program: "{program}", why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesBootNoneAdmits", table: "worker/messages.json",
    place: ["boot", "14", "refusal"], filled: workerMessagesBootNoneAdmits()),
  ServiceTextRow(
    function: "workerMessagesBootCannotListen", table: "worker/messages.json",
    place: ["boot", "15", "refusal"],
    filled: workerMessagesBootCannotListen(port: "{port}", why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesJobMark", table: "worker/messages.json", place: ["job", "mark"],
    filled: workerMessagesJobMark(motivation: "{motivation}")),
  ServiceTextRow(
    function: "workerMessagesJobYield", table: "worker/messages.json", place: ["job", "yield"],
    filled: workerMessagesJobYield(yields: "{yields}")),
  ServiceTextRow(
    function: "workerMessagesErrorsUnextractable", table: "worker/messages.json",
    place: ["errors", "0", "error"],
    filled: workerMessagesErrorsUnextractable(
      job: "{job}", resourceId: "{resourceId}", mediaType: "{mediaType}")),
  ServiceTextRow(
    function: "workerMessagesErrorsTextNotYet", table: "worker/messages.json",
    place: ["errors", "1", "error"],
    filled: workerMessagesErrorsTextNotYet(job: "{job}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesErrorsTextNotMade", table: "worker/messages.json",
    place: ["errors", "2", "error"],
    filled: workerMessagesErrorsTextNotMade(job: "{job}", resourceId: "{resourceId}", why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesErrorsJobStalled", table: "worker/messages.json",
    place: ["errors", "3", "error"], filled: workerMessagesErrorsJobStalled(minutes: "{minutes}")),
  ServiceTextRow(
    function: "workerMessagesErrorsBaseInTrouble", table: "worker/messages.json",
    place: ["errors", "4", "error"], filled: workerMessagesErrorsBaseInTrouble(why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesErrorsDisplayChanged", table: "worker/messages.json",
    place: ["errors", "5", "error"],
    filled: workerMessagesErrorsDisplayChanged(job: "{job}", resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesErrorsReaderUnstarted", table: "worker/messages.json",
    place: ["errors", "6", "error"],
    filled: workerMessagesErrorsReaderUnstarted(
      job: "{job}", resourceId: "{resourceId}", program: "{program}", why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesErrorsReaderEndedAgain", table: "worker/messages.json",
    place: ["errors", "7", "error"],
    filled: workerMessagesErrorsReaderEndedAgain(
      job: "{job}", resourceId: "{resourceId}", program: "{program}", why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesErrorsDocumentOverdue", table: "worker/messages.json",
    place: ["errors", "8", "error"],
    filled: workerMessagesErrorsDocumentOverdue(
      job: "{job}", resourceId: "{resourceId}", pages: "{pages}")),
  ServiceTextRow(
    function: "workerMessagesErrorsNotServed", table: "worker/messages.json",
    place: ["errors", "9", "error"], filled: workerMessagesErrorsNotServed(job: "{job}")),
  ServiceTextRow(
    function: "workerMessagesErrorsNoProcessor", table: "worker/messages.json",
    place: ["errors", "10", "error"], filled: workerMessagesErrorsNoProcessor(job: "{job}")),
  ServiceTextRow(
    function: "workerMessagesErrorsWindowTooSmall", table: "worker/messages.json",
    place: ["errors", "11", "error"],
    filled: workerMessagesErrorsWindowTooSmall(
      contextTokens: "{contextTokens}", scaffoldTokens: "{scaffoldTokens}",
      inputBudget: "{inputBudget}")),
  ServiceTextRow(
    function: "workerMessagesErrorsRefused", table: "worker/messages.json",
    place: ["errors", "12", "error"],
    filled: workerMessagesErrorsRefused(
      called: "{called}", status: "{status}", message: "{message}")),
  ServiceTextRow(
    function: "workerMessagesErrorsGenerationUnanswered", table: "worker/messages.json",
    place: ["errors", "13", "error"],
    filled: workerMessagesErrorsGenerationUnanswered(model: "{model}", called: "{called}")),
  ServiceTextRow(
    function: "workerMessagesErrorsGenerationFailed", table: "worker/messages.json",
    place: ["errors", "14", "error"],
    filled: workerMessagesErrorsGenerationFailed(called: "{called}", code: "{code}", why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesErrorsUnreadable", table: "worker/messages.json",
    place: ["errors", "15", "error"],
    filled: workerMessagesErrorsUnreadable(detail: "{detail}", stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesErrorsWaitStated", table: "worker/messages.json",
    place: ["errors", "16", "error"],
    filled: workerMessagesErrorsWaitStated(failure: "{failure}", said: "{said}")),
  ServiceTextRow(
    function: "workerMessagesErrorsWithheld", table: "worker/messages.json",
    place: ["errors", "17", "error"],
    filled: workerMessagesErrorsWithheld(reason: "{reason}", why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesErrorsNoStructuredOutputs", table: "worker/messages.json",
    place: ["errors", "18", "error"],
    filled: workerMessagesErrorsNoStructuredOutputs(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesErrorsCatalogueNoStructuredOutputs", table: "worker/messages.json",
    place: ["errors", "19", "error"],
    filled: workerMessagesErrorsCatalogueNoStructuredOutputs(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesErrorsLimitsRefused", table: "worker/messages.json",
    place: ["errors", "20", "error"],
    filled: workerMessagesErrorsLimitsRefused(
      model: "{model}", source: "{source}", status: "{status}", message: "{message}")),
  ServiceTextRow(
    function: "workerMessagesErrorsLimitsUnanswered", table: "worker/messages.json",
    place: ["errors", "21", "error"],
    filled: workerMessagesErrorsLimitsUnanswered(model: "{model}", source: "{source}")),
  ServiceTextRow(
    function: "workerMessagesErrorsLimitsUnstated", table: "worker/messages.json",
    place: ["errors", "22", "error"],
    filled: workerMessagesErrorsLimitsUnstated(model: "{model}", source: "{source}")),
  ServiceTextRow(
    function: "workerMessagesErrorsUnsupportedOutput", table: "worker/messages.json",
    place: ["errors", "23", "error"],
    filled: workerMessagesErrorsUnsupportedOutput(
      mediaType: "{mediaType}", generatable: "{generatable}")),
  ServiceTextRow(
    function: "workerMessagesErrorsOverWindow", table: "worker/messages.json",
    place: ["errors", "24", "error"],
    filled: workerMessagesErrorsOverWindow(
      promptTokens: "{promptTokens}", maxTokens: "{maxTokens}", model: "{model}",
      contextTokens: "{contextTokens}")),
  ServiceTextRow(
    function: "workerMessagesErrorsPdfCutOff", table: "worker/messages.json",
    place: ["errors", "25", "error"],
    filled: workerMessagesErrorsPdfCutOff(maxTokens: "{maxTokens}", said: "{said}")),
  ServiceTextRow(
    function: "workerMessagesErrorsPdfUncompiled", table: "worker/messages.json",
    place: ["errors", "26", "error"], filled: workerMessagesErrorsPdfUncompiled(said: "{said}")),
  ServiceTextRow(
    function: "workerMessagesErrorsOutputTooLarge", table: "worker/messages.json",
    place: ["errors", "27", "error"], filled: workerMessagesErrorsOutputTooLarge(bytes: "{bytes}")),
  ServiceTextRow(
    function: "workerMessagesFactoryKeyRequired", table: "worker/messages.json",
    place: ["factory", "0", "refused"], filled: workerMessagesFactoryKeyRequired(called: "{called}")
  ),
  ServiceTextRow(
    function: "workerMessagesFactoryCatalogueUnreadable", table: "worker/messages.json",
    place: ["factory", "1", "refused"],
    filled: workerMessagesFactoryCatalogueUnreadable(why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesFactoryCatalogueLacksModel", table: "worker/messages.json",
    place: ["factory", "2", "refused"],
    filled: workerMessagesFactoryCatalogueLacksModel(
      generatedAt: "{generatedAt}", model: "{model}", provider: "{provider}")),
  ServiceTextRow(
    function: "workerMessagesFactoryEffortUnsendable", table: "worker/messages.json",
    place: ["factory", "3", "refused"],
    filled: workerMessagesFactoryEffortUnsendable(
      effort: "{effort}", model: "{model}", called: "{called}")),
  ServiceTextRow(
    function: "workerMessagesFactoryNotMade", table: "worker/messages.json",
    place: ["factory", "4", "refused"], filled: workerMessagesFactoryNotMade(provider: "{provider}")
  ),
  ServiceTextRow(
    function: "workerMessagesFactoryUnready", table: "worker/messages.json",
    place: ["factory", "5", "refused"],
    filled: workerMessagesFactoryUnready(called: "{called}", why: "{why}")),
  ServiceTextRow(
    function: "workerMessagesDetailsNotJson", table: "worker/messages.json",
    place: ["details", "0", "detail"], filled: workerMessagesDetailsNotJson()),
  ServiceTextRow(
    function: "workerMessagesDetailsNotArray", table: "worker/messages.json",
    place: ["details", "1", "detail"], filled: workerMessagesDetailsNotArray(kind: "{kind}")),
  ServiceTextRow(
    function: "workerMessagesDetailsEmpty", table: "worker/messages.json",
    place: ["details", "2", "detail"], filled: workerMessagesDetailsEmpty()),
  ServiceTextRow(
    function: "workerMessagesDetailsNotAnObject", table: "worker/messages.json",
    place: ["details", "3", "detail"], filled: workerMessagesDetailsNotAnObject()),
  ServiceTextRow(
    function: "workerMessagesDetailsSeveral", table: "worker/messages.json",
    place: ["details", "4", "detail"], filled: workerMessagesDetailsSeveral(count: "{count}")),
  ServiceTextRow(
    function: "workerMessagesDetailsNoElements", table: "worker/messages.json",
    place: ["details", "5", "detail"], filled: workerMessagesDetailsNoElements()),
  ServiceTextRow(
    function: "workerMessagesWaitsSeconds", table: "worker/messages.json",
    place: ["waits", "0", "said"], filled: workerMessagesWaitsSeconds(seconds: "{seconds}")),
  ServiceTextRow(
    function: "workerMessagesWaitsMilliseconds", table: "worker/messages.json",
    place: ["waits", "1", "said"],
    filled: workerMessagesWaitsMilliseconds(milliseconds: "{milliseconds}")),
  ServiceTextRow(
    function: "workerMessagesWaitsDelay", table: "worker/messages.json",
    place: ["waits", "2", "said"], filled: workerMessagesWaitsDelay(delay: "{delay}")),
  ServiceTextRow(
    function: "workerMessagesSaidLimitsFromOllama", table: "worker/messages.json",
    place: ["said", "0", "said"], filled: workerMessagesSaidLimitsFromOllama()),
  ServiceTextRow(
    function: "workerMessagesSaidLimitsFromAnthropic", table: "worker/messages.json",
    place: ["said", "1", "said"], filled: workerMessagesSaidLimitsFromAnthropic()),
  ServiceTextRow(
    function: "workerMessagesSaidLimitsFromGoogle", table: "worker/messages.json",
    place: ["said", "2", "said"], filled: workerMessagesSaidLimitsFromGoogle()),
  ServiceTextRow(
    function: "workerMessagesSaidLimitsFromTogether", table: "worker/messages.json",
    place: ["said", "3", "said"], filled: workerMessagesSaidLimitsFromTogether()),
  ServiceTextRow(
    function: "workerMessagesSaidCompileTimedOut", table: "worker/messages.json",
    place: ["said", "4", "said"], filled: workerMessagesSaidCompileTimedOut(seconds: "{seconds}")),
  ServiceTextRow(
    function: "workerMessagesSaidCompileOutgrew", table: "worker/messages.json",
    place: ["said", "5", "said"], filled: workerMessagesSaidCompileOutgrew()),
  ServiceTextRow(
    function: "workerMessagesStopDetailsCategory", table: "worker/messages.json",
    place: ["stopDetails", "0", "said"],
    filled: workerMessagesStopDetailsCategory(category: "{category}")),
  ServiceTextRow(
    function: "workerMessagesStopDetailsPromptBlocked", table: "worker/messages.json",
    place: ["stopDetails", "1", "said"], filled: workerMessagesStopDetailsPromptBlocked()),
  ServiceTextRow(
    function: "workerMessagesStopDetailsExplanation", table: "worker/messages.json",
    place: ["stopDetails", "2", "said"],
    filled: workerMessagesStopDetailsExplanation(explanation: "{explanation}")),
  ServiceTextRow(
    function: "workerMessagesLoggedRefusedFieldsDomain", table: "worker/messages.json",
    place: ["logged", "0", "fields", "domain"],
    filled: workerMessagesLoggedRefusedFieldsDomain(domain: "{domain}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTroubleFieldsDomain", table: "worker/messages.json",
    place: ["logged", "1", "fields", "domain"],
    filled: workerMessagesLoggedTroubleFieldsDomain(domain: "{domain}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaAskedFieldsModel", table: "worker/messages.json",
    place: ["logged", "2", "fields", "model"],
    filled: workerMessagesLoggedOllamaAskedFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaAskedFieldsPromptLength", table: "worker/messages.json",
    place: ["logged", "2", "fields", "promptLength"],
    filled: workerMessagesLoggedOllamaAskedFieldsPromptLength(promptLength: "{promptLength}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaAskedFieldsMaxTokens", table: "worker/messages.json",
    place: ["logged", "2", "fields", "maxTokens"],
    filled: workerMessagesLoggedOllamaAskedFieldsMaxTokens(maxTokens: "{maxTokens}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaThinkingFieldsModel", table: "worker/messages.json",
    place: ["logged", "3", "fields", "model"],
    filled: workerMessagesLoggedOllamaThinkingFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaThinkingFieldsThinkingChars",
    table: "worker/messages.json", place: ["logged", "3", "fields", "thinkingChars"],
    filled: workerMessagesLoggedOllamaThinkingFieldsThinkingChars(thinkingChars: "{thinkingChars}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaEmptyFieldsModel", table: "worker/messages.json",
    place: ["logged", "4", "fields", "model"],
    filled: workerMessagesLoggedOllamaEmptyFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaEmptyFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "4", "fields", "stopReason"],
    filled: workerMessagesLoggedOllamaEmptyFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaAnsweredFieldsModel", table: "worker/messages.json",
    place: ["logged", "5", "fields", "model"],
    filled: workerMessagesLoggedOllamaAnsweredFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaAnsweredFieldsTextLength", table: "worker/messages.json",
    place: ["logged", "5", "fields", "textLength"],
    filled: workerMessagesLoggedOllamaAnsweredFieldsTextLength(textLength: "{textLength}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOllamaAnsweredFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "5", "fields", "stopReason"],
    filled: workerMessagesLoggedOllamaAnsweredFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAskedFieldsModel", table: "worker/messages.json",
    place: ["logged", "6", "fields", "model"],
    filled: workerMessagesLoggedAskedFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAskedFieldsPromptLength", table: "worker/messages.json",
    place: ["logged", "6", "fields", "promptLength"],
    filled: workerMessagesLoggedAskedFieldsPromptLength(promptLength: "{promptLength}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAskedFieldsMaxTokens", table: "worker/messages.json",
    place: ["logged", "6", "fields", "maxTokens"],
    filled: workerMessagesLoggedAskedFieldsMaxTokens(maxTokens: "{maxTokens}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAskedStructuredFieldsModel", table: "worker/messages.json",
    place: ["logged", "7", "fields", "model"],
    filled: workerMessagesLoggedAskedStructuredFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAskedStructuredFieldsPromptLength",
    table: "worker/messages.json", place: ["logged", "7", "fields", "promptLength"],
    filled: workerMessagesLoggedAskedStructuredFieldsPromptLength(promptLength: "{promptLength}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAskedStructuredFieldsMaxTokens", table: "worker/messages.json",
    place: ["logged", "7", "fields", "maxTokens"],
    filled: workerMessagesLoggedAskedStructuredFieldsMaxTokens(maxTokens: "{maxTokens}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnsweredFieldsModel", table: "worker/messages.json",
    place: ["logged", "8", "fields", "model"],
    filled: workerMessagesLoggedAnsweredFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnsweredFieldsTextLength", table: "worker/messages.json",
    place: ["logged", "8", "fields", "textLength"],
    filled: workerMessagesLoggedAnsweredFieldsTextLength(textLength: "{textLength}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnsweredFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "8", "fields", "stopReason"],
    filled: workerMessagesLoggedAnsweredFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnsweredStructuredFieldsModel", table: "worker/messages.json",
    place: ["logged", "9", "fields", "model"],
    filled: workerMessagesLoggedAnsweredStructuredFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnsweredStructuredFieldsItems", table: "worker/messages.json",
    place: ["logged", "9", "fields", "items"],
    filled: workerMessagesLoggedAnsweredStructuredFieldsItems(items: "{items}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnsweredStructuredFieldsStopReason",
    table: "worker/messages.json", place: ["logged", "9", "fields", "stopReason"],
    filled: workerMessagesLoggedAnsweredStructuredFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnthropicEmptyFieldsModel", table: "worker/messages.json",
    place: ["logged", "10", "fields", "model"],
    filled: workerMessagesLoggedAnthropicEmptyFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnthropicEmptyFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "10", "fields", "stopReason"],
    filled: workerMessagesLoggedAnthropicEmptyFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGoogleEmptyFieldsModel", table: "worker/messages.json",
    place: ["logged", "11", "fields", "model"],
    filled: workerMessagesLoggedGoogleEmptyFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGoogleEmptyFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "11", "fields", "stopReason"],
    filled: workerMessagesLoggedGoogleEmptyFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOpenaiEmptyFieldsModel", table: "worker/messages.json",
    place: ["logged", "12", "fields", "model"],
    filled: workerMessagesLoggedOpenaiEmptyFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedOpenaiEmptyFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "12", "fields", "stopReason"],
    filled: workerMessagesLoggedOpenaiEmptyFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTogetherEmptyFieldsModel", table: "worker/messages.json",
    place: ["logged", "13", "fields", "model"],
    filled: workerMessagesLoggedTogetherEmptyFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTogetherEmptyFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "13", "fields", "stopReason"],
    filled: workerMessagesLoggedTogetherEmptyFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTogetherThinkingFieldsModel", table: "worker/messages.json",
    place: ["logged", "14", "fields", "model"],
    filled: workerMessagesLoggedTogetherThinkingFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTogetherThinkingFieldsThinkingChars",
    table: "worker/messages.json", place: ["logged", "14", "fields", "thinkingChars"],
    filled: workerMessagesLoggedTogetherThinkingFieldsThinkingChars(
      thinkingChars: "{thinkingChars}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTogetherWindowFieldsModel", table: "worker/messages.json",
    place: ["logged", "15", "fields", "model"],
    filled: workerMessagesLoggedTogetherWindowFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTogetherWindowFieldsContextTokens",
    table: "worker/messages.json", place: ["logged", "15", "fields", "contextTokens"],
    filled: workerMessagesLoggedTogetherWindowFieldsContextTokens(contextTokens: "{contextTokens}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationRefusedFieldsProvider", table: "worker/messages.json",
    place: ["logged", "16", "fields", "provider"],
    filled: workerMessagesLoggedGenerationRefusedFieldsProvider(provider: "{provider}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationRefusedFieldsModel", table: "worker/messages.json",
    place: ["logged", "16", "fields", "model"],
    filled: workerMessagesLoggedGenerationRefusedFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationRefusedFieldsStatus", table: "worker/messages.json",
    place: ["logged", "16", "fields", "status"],
    filled: workerMessagesLoggedGenerationRefusedFieldsStatus(status: "{status}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationRefusedFieldsSaid", table: "worker/messages.json",
    place: ["logged", "16", "fields", "said"],
    filled: workerMessagesLoggedGenerationRefusedFieldsSaid(message: "{message}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationUnansweredFieldsProvider",
    table: "worker/messages.json", place: ["logged", "17", "fields", "provider"],
    filled: workerMessagesLoggedGenerationUnansweredFieldsProvider(provider: "{provider}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationUnansweredFieldsModel", table: "worker/messages.json",
    place: ["logged", "17", "fields", "model"],
    filled: workerMessagesLoggedGenerationUnansweredFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationFailedFieldsProvider", table: "worker/messages.json",
    place: ["logged", "18", "fields", "provider"],
    filled: workerMessagesLoggedGenerationFailedFieldsProvider(provider: "{provider}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationFailedFieldsModel", table: "worker/messages.json",
    place: ["logged", "18", "fields", "model"],
    filled: workerMessagesLoggedGenerationFailedFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationFailedFieldsCode", table: "worker/messages.json",
    place: ["logged", "18", "fields", "code"],
    filled: workerMessagesLoggedGenerationFailedFieldsCode(code: "{code}")),
  ServiceTextRow(
    function: "workerMessagesLoggedNotAnObjectFieldsProvider", table: "worker/messages.json",
    place: ["logged", "19", "fields", "provider"],
    filled: workerMessagesLoggedNotAnObjectFieldsProvider(provider: "{provider}")),
  ServiceTextRow(
    function: "workerMessagesLoggedNotAnObjectFieldsModel", table: "worker/messages.json",
    place: ["logged", "19", "fields", "model"],
    filled: workerMessagesLoggedNotAnObjectFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedSeveralFieldsProvider", table: "worker/messages.json",
    place: ["logged", "20", "fields", "provider"],
    filled: workerMessagesLoggedSeveralFieldsProvider(provider: "{provider}")),
  ServiceTextRow(
    function: "workerMessagesLoggedSeveralFieldsModel", table: "worker/messages.json",
    place: ["logged", "20", "fields", "model"],
    filled: workerMessagesLoggedSeveralFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedSeveralFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "20", "fields", "stopReason"],
    filled: workerMessagesLoggedSeveralFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedSeveralFieldsAnswers", table: "worker/messages.json",
    place: ["logged", "20", "fields", "answers"],
    filled: workerMessagesLoggedSeveralFieldsAnswers(count: "{count}")),
  ServiceTextRow(
    function: "workerMessagesLoggedWithheldFieldsModel", table: "worker/messages.json",
    place: ["logged", "21", "fields", "model"],
    filled: workerMessagesLoggedWithheldFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedWithheldFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "21", "fields", "stopReason"],
    filled: workerMessagesLoggedWithheldFieldsStopReason(reason: "{reason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedUnreadableFieldsModel", table: "worker/messages.json",
    place: ["logged", "22", "fields", "model"],
    filled: workerMessagesLoggedUnreadableFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedUnreadableFieldsTextLength", table: "worker/messages.json",
    place: ["logged", "22", "fields", "textLength"],
    filled: workerMessagesLoggedUnreadableFieldsTextLength(textLength: "{textLength}")),
  ServiceTextRow(
    function: "workerMessagesLoggedUnreadableFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "22", "fields", "stopReason"],
    filled: workerMessagesLoggedUnreadableFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedLimitsUnlearnedFieldsEngine", table: "worker/messages.json",
    place: ["logged", "23", "fields", "engine"],
    filled: workerMessagesLoggedLimitsUnlearnedFieldsEngine(
      provider: "{provider}", model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedLimitsLateFieldsEngine", table: "worker/messages.json",
    place: ["logged", "24", "fields", "engine"],
    filled: workerMessagesLoggedLimitsLateFieldsEngine(provider: "{provider}", model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedLimitsLateFieldsBudgetMs", table: "worker/messages.json",
    place: ["logged", "24", "fields", "budgetMs"],
    filled: workerMessagesLoggedLimitsLateFieldsBudgetMs(budgetMs: "{budgetMs}")),
  ServiceTextRow(
    function: "workerMessagesLoggedLimitsMissedFieldsMissed", table: "worker/messages.json",
    place: ["logged", "25", "fields", "missed"],
    filled: workerMessagesLoggedLimitsMissedFieldsMissed(missed: "{missed}")),
  ServiceTextRow(
    function: "workerMessagesLoggedLimitsUnsentFieldsOperation", table: "worker/messages.json",
    place: ["logged", "26", "fields", "operation"],
    filled: workerMessagesLoggedLimitsUnsentFieldsOperation(operation: "{operation}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPdfRepairedFieldsAttempt", table: "worker/messages.json",
    place: ["logged", "27", "fields", "attempt"],
    filled: workerMessagesLoggedPdfRepairedFieldsAttempt(attempt: "{attempt}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationsUnmarkedFieldsCitations", table: "worker/messages.json",
    place: ["logged", "28", "fields", "citations"],
    filled: workerMessagesLoggedCitationsUnmarkedFieldsCitations(citations: "{citations}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationUnlandedFieldsCitedResourceId",
    table: "worker/messages.json", place: ["logged", "29", "fields", "citedResourceId"],
    filled: workerMessagesLoggedCitationUnlandedFieldsCitedResourceId(
      citedResourceId: "{citedResourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPdfTextAbsentFieldsJobId", table: "worker/messages.json",
    place: ["logged", "30", "fields", "jobId"],
    filled: workerMessagesLoggedPdfTextAbsentFieldsJobId(jobId: "{jobId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPdfTextAbsentFieldsResourceId", table: "worker/messages.json",
    place: ["logged", "30", "fields", "resourceId"],
    filled: workerMessagesLoggedPdfTextAbsentFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPdfTextAbsentFieldsCitations", table: "worker/messages.json",
    place: ["logged", "30", "fields", "citations"],
    filled: workerMessagesLoggedPdfTextAbsentFieldsCitations(citations: "{citations}")),
  ServiceTextRow(
    function: "workerMessagesLoggedReaderEndedFieldsProgram", table: "worker/messages.json",
    place: ["logged", "31", "fields", "program"],
    filled: workerMessagesLoggedReaderEndedFieldsProgram(program: "{program}")),
  ServiceTextRow(
    function: "workerMessagesLoggedReaderEndedFieldsJobId", table: "worker/messages.json",
    place: ["logged", "31", "fields", "jobId"],
    filled: workerMessagesLoggedReaderEndedFieldsJobId(jobId: "{jobId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedReaderEndedFieldsResourceId", table: "worker/messages.json",
    place: ["logged", "31", "fields", "resourceId"],
    filled: workerMessagesLoggedReaderEndedFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationUnfoundFieldsJobId", table: "worker/messages.json",
    place: ["logged", "32", "fields", "jobId"],
    filled: workerMessagesLoggedCitationUnfoundFieldsJobId(jobId: "{jobId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationUnfoundFieldsResourceId", table: "worker/messages.json",
    place: ["logged", "32", "fields", "resourceId"],
    filled: workerMessagesLoggedCitationUnfoundFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationUnfoundFieldsCitedResourceId",
    table: "worker/messages.json", place: ["logged", "32", "fields", "citedResourceId"],
    filled: workerMessagesLoggedCitationUnfoundFieldsCitedResourceId(
      citedResourceId: "{citedResourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationUnfoundFieldsLandedPage", table: "worker/messages.json",
    place: ["logged", "32", "fields", "landedPage"],
    filled: workerMessagesLoggedCitationUnfoundFieldsLandedPage(landedPage: "{landedPage}")),
  ServiceTextRow(
    function: "workerMessagesLoggedClaimDeclinedFieldsDomain", table: "worker/messages.json",
    place: ["logged", "33", "fields", "domain"],
    filled: workerMessagesLoggedClaimDeclinedFieldsDomain(domain: "{domain}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCancelRequestedFieldsJobId", table: "worker/messages.json",
    place: ["logged", "34", "fields", "jobId"],
    filled: workerMessagesLoggedCancelRequestedFieldsJobId(jobId: "{jobId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedJobFailedFieldsJobId", table: "worker/messages.json",
    place: ["logged", "35", "fields", "jobId"],
    filled: workerMessagesLoggedJobFailedFieldsJobId(jobId: "{jobId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedFailureUnsentFieldsJobId", table: "worker/messages.json",
    place: ["logged", "36", "fields", "jobId"],
    filled: workerMessagesLoggedFailureUnsentFieldsJobId(jobId: "{jobId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationOutOfTimeFieldsProvider",
    table: "worker/messages.json", place: ["logged", "37", "fields", "provider"],
    filled: workerMessagesLoggedGenerationOutOfTimeFieldsProvider(provider: "{provider}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationOutOfTimeFieldsModel", table: "worker/messages.json",
    place: ["logged", "37", "fields", "model"],
    filled: workerMessagesLoggedGenerationOutOfTimeFieldsModel(model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationOutOfTimeFieldsLabel", table: "worker/messages.json",
    place: ["logged", "37", "fields", "label"],
    filled: workerMessagesLoggedGenerationOutOfTimeFieldsLabel(
      provider: "{provider}", model: "{model}")),
  ServiceTextRow(
    function: "workerMessagesLoggedGenerationOutOfTimeFieldsBoundMs", table: "worker/messages.json",
    place: ["logged", "37", "fields", "boundMs"],
    filled: workerMessagesLoggedGenerationOutOfTimeFieldsBoundMs(boundMs: "{boundMs}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPieceHalvedFieldsDepth", table: "worker/messages.json",
    place: ["logged", "38", "fields", "depth"],
    filled: workerMessagesLoggedPieceHalvedFieldsDepth(depth: "{depth}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPieceHalvedFieldsPieceChars", table: "worker/messages.json",
    place: ["logged", "38", "fields", "pieceChars"],
    filled: workerMessagesLoggedPieceHalvedFieldsPieceChars(pieceChars: "{pieceChars}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens",
    table: "worker/messages.json", place: ["logged", "38", "fields", "nextChunkSizeTokens"],
    filled: workerMessagesLoggedPieceHalvedFieldsNextChunkSizeTokens(size: "{size}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPieceAskedAgainFieldsPieceChars", table: "worker/messages.json",
    place: ["logged", "39", "fields", "pieceChars"],
    filled: workerMessagesLoggedPieceAskedAgainFieldsPieceChars(pieceChars: "{pieceChars}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPieceAskedAgainFieldsPieceTokens", table: "worker/messages.json",
    place: ["logged", "39", "fields", "pieceTokens"],
    filled: workerMessagesLoggedPieceAskedAgainFieldsPieceTokens(pieceTokens: "{pieceTokens}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPieceKeptFieldsPieceChars", table: "worker/messages.json",
    place: ["logged", "40", "fields", "pieceChars"],
    filled: workerMessagesLoggedPieceKeptFieldsPieceChars(pieceChars: "{pieceChars}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPieceKeptFieldsPieceTokens", table: "worker/messages.json",
    place: ["logged", "40", "fields", "pieceTokens"],
    filled: workerMessagesLoggedPieceKeptFieldsPieceTokens(pieceTokens: "{pieceTokens}")),
  ServiceTextRow(
    function: "workerMessagesLoggedPieceKeptFieldsSalvaged", table: "worker/messages.json",
    place: ["logged", "40", "fields", "salvaged"],
    filled: workerMessagesLoggedPieceKeptFieldsSalvaged(mentions: "{mentions}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAskedFieldsEntityTypes", table: "worker/messages.json",
    place: ["logged", "41", "fields", "entityTypes"],
    filled: workerMessagesLoggedExtractionAskedFieldsEntityTypes(entityType: "{entityType}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAskedFieldsChars", table: "worker/messages.json",
    place: ["logged", "41", "fields", "chars"],
    filled: workerMessagesLoggedExtractionAskedFieldsChars(textLength: "{textLength}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens",
    table: "worker/messages.json", place: ["logged", "41", "fields", "openingChunkSizeTokens"],
    filled: workerMessagesLoggedExtractionAskedFieldsOpeningChunkSizeTokens(size: "{size}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens",
    table: "worker/messages.json", place: ["logged", "41", "fields", "ceilingChunkSizeTokens"],
    filled: workerMessagesLoggedExtractionAskedFieldsCeilingChunkSizeTokens(ceiling: "{ceiling}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAskedFieldsOutputBudget",
    table: "worker/messages.json", place: ["logged", "41", "fields", "outputBudget"],
    filled: workerMessagesLoggedExtractionAskedFieldsOutputBudget(output: "{output}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAnsweredFieldsAt", table: "worker/messages.json",
    place: ["logged", "42", "fields", "at"],
    filled: workerMessagesLoggedExtractionAnsweredFieldsAt(at: "{at}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAnsweredFieldsTotalChars",
    table: "worker/messages.json", place: ["logged", "42", "fields", "totalChars"],
    filled: workerMessagesLoggedExtractionAnsweredFieldsTotalChars(textLength: "{textLength}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens",
    table: "worker/messages.json", place: ["logged", "42", "fields", "chunkSizeTokens"],
    filled: workerMessagesLoggedExtractionAnsweredFieldsChunkSizeTokens(size: "{size}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAnsweredFieldsPieceChars",
    table: "worker/messages.json", place: ["logged", "42", "fields", "pieceChars"],
    filled: workerMessagesLoggedExtractionAnsweredFieldsPieceChars(pieceChars: "{pieceChars}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtractionAnsweredFieldsItems", table: "worker/messages.json",
    place: ["logged", "42", "fields", "items"],
    filled: workerMessagesLoggedExtractionAnsweredFieldsItems(items: "{items}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCountFailedFieldsPieceChars", table: "worker/messages.json",
    place: ["logged", "43", "fields", "pieceChars"],
    filled: workerMessagesLoggedCountFailedFieldsPieceChars(pieceChars: "{pieceChars}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCountUnansweredFieldsPieceChars", table: "worker/messages.json",
    place: ["logged", "44", "fields", "pieceChars"],
    filled: workerMessagesLoggedCountUnansweredFieldsPieceChars(pieceChars: "{pieceChars}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCountUnansweredFieldsStopReason", table: "worker/messages.json",
    place: ["logged", "44", "fields", "stopReason"],
    filled: workerMessagesLoggedCountUnansweredFieldsStopReason(stopReason: "{stopReason}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCountUnansweredFieldsElements", table: "worker/messages.json",
    place: ["logged", "44", "fields", "elements"],
    filled: workerMessagesLoggedCountUnansweredFieldsElements(elements: "{elements}")),
  ServiceTextRow(
    function: "workerMessagesLoggedProposalsReadFieldsMotivation", table: "worker/messages.json",
    place: ["logged", "45", "fields", "motivation"],
    filled: workerMessagesLoggedProposalsReadFieldsMotivation(motivation: "{motivation}")),
  ServiceTextRow(
    function: "workerMessagesLoggedProposalsReadFieldsProposals", table: "worker/messages.json",
    place: ["logged", "45", "fields", "proposals"],
    filled: workerMessagesLoggedProposalsReadFieldsProposals(proposals: "{proposals}")),
  ServiceTextRow(
    function: "workerMessagesLoggedProposalsReadFieldsElements", table: "worker/messages.json",
    place: ["logged", "45", "fields", "elements"],
    filled: workerMessagesLoggedProposalsReadFieldsElements(elements: "{elements}")),
  ServiceTextRow(
    function: "workerMessagesLoggedMentionOfAnotherTypeFieldsText", table: "worker/messages.json",
    place: ["logged", "47", "fields", "text"],
    filled: workerMessagesLoggedMentionOfAnotherTypeFieldsText(exact: "{exact}")),
  ServiceTextRow(
    function: "workerMessagesLoggedMentionOfAnotherTypeFieldsEntityType",
    table: "worker/messages.json", place: ["logged", "47", "fields", "entityType"],
    filled: workerMessagesLoggedMentionOfAnotherTypeFieldsEntityType(entityType: "{entityType}")),
  ServiceTextRow(
    function: "workerMessagesLoggedMentionUnfoundFieldsText", table: "worker/messages.json",
    place: ["logged", "48", "fields", "text"],
    filled: workerMessagesLoggedMentionUnfoundFieldsText(exact: "{exact}")),
  ServiceTextRow(
    function: "workerMessagesLoggedMentionUnfoundFieldsEntityType", table: "worker/messages.json",
    place: ["logged", "48", "fields", "entityType"],
    filled: workerMessagesLoggedMentionUnfoundFieldsEntityType(entityType: "{entityType}")),
  ServiceTextRow(
    function: "workerMessagesLoggedProposalUnfoundFieldsMotivation", table: "worker/messages.json",
    place: ["logged", "49", "fields", "motivation"],
    filled: workerMessagesLoggedProposalUnfoundFieldsMotivation(motivation: "{motivation}")),
  ServiceTextRow(
    function: "workerMessagesLoggedProposalUnfoundFieldsText", table: "worker/messages.json",
    place: ["logged", "49", "fields", "text"],
    filled: workerMessagesLoggedProposalUnfoundFieldsText(exact: "{exact}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTagUnfoundFieldsMotivation", table: "worker/messages.json",
    place: ["logged", "50", "fields", "motivation"],
    filled: workerMessagesLoggedTagUnfoundFieldsMotivation()),
  ServiceTextRow(
    function: "workerMessagesLoggedTagUnfoundFieldsCategory", table: "worker/messages.json",
    place: ["logged", "50", "fields", "category"],
    filled: workerMessagesLoggedTagUnfoundFieldsCategory(category: "{category}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTagUnfoundFieldsText", table: "worker/messages.json",
    place: ["logged", "50", "fields", "text"],
    filled: workerMessagesLoggedTagUnfoundFieldsText(exact: "{exact}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnchoredInDoubtFieldsLabel", table: "worker/messages.json",
    place: ["logged", "51", "fields", "label"],
    filled: workerMessagesLoggedAnchoredInDoubtFieldsLabel(label: "{label}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnchoredInDoubtFieldsText", table: "worker/messages.json",
    place: ["logged", "51", "fields", "text"],
    filled: workerMessagesLoggedAnchoredInDoubtFieldsText(exact: "{exact}")),
  ServiceTextRow(
    function: "workerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod",
    table: "worker/messages.json", place: ["logged", "51", "fields", "anchorMethod"],
    filled: workerMessagesLoggedAnchoredInDoubtFieldsAnchorMethod(anchorMethod: "{anchorMethod}")),
  ServiceTextRow(
    function: "workerMessagesLoggedTaskUnknownFieldsTask", table: "worker/messages.json",
    place: ["logged", "52", "fields", "task"],
    filled: workerMessagesLoggedTaskUnknownFieldsTask(task: "{task}")),
  ServiceTextRow(
    function: "workerMessagesLoggedStructureUnknownFieldsStructure", table: "worker/messages.json",
    place: ["logged", "53", "fields", "structure"],
    filled: workerMessagesLoggedStructureUnknownFieldsStructure(structure: "{structure}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationUnshownFieldsResourceId", table: "worker/messages.json",
    place: ["logged", "54", "fields", "resourceId"],
    filled: workerMessagesLoggedCitationUnshownFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationAnnotationUnshownFieldsResourceId",
    table: "worker/messages.json", place: ["logged", "55", "fields", "resourceId"],
    filled: workerMessagesLoggedCitationAnnotationUnshownFieldsResourceId(
      resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId",
    table: "worker/messages.json", place: ["logged", "55", "fields", "annotationId"],
    filled: workerMessagesLoggedCitationAnnotationUnshownFieldsAnnotationId(
      annotationId: "{annotationId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationUnnamedFieldsResourceId", table: "worker/messages.json",
    place: ["logged", "56", "fields", "resourceId"],
    filled: workerMessagesLoggedCitationUnnamedFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationRepeatedFieldsResourceId", table: "worker/messages.json",
    place: ["logged", "57", "fields", "resourceId"],
    filled: workerMessagesLoggedCitationRepeatedFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationPassageUnreadFieldsResourceId",
    table: "worker/messages.json", place: ["logged", "58", "fields", "resourceId"],
    filled: workerMessagesLoggedCitationPassageUnreadFieldsResourceId(resourceId: "{resourceId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedCitationPassageUnreadFieldsAnnotationId",
    table: "worker/messages.json", place: ["logged", "58", "fields", "annotationId"],
    filled: workerMessagesLoggedCitationPassageUnreadFieldsAnnotationId(
      annotationId: "{annotationId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtensionOfAnotherFormatFieldsJobId",
    table: "worker/messages.json", place: ["logged", "59", "fields", "jobId"],
    filled: workerMessagesLoggedExtensionOfAnotherFormatFieldsJobId(jobId: "{jobId}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri",
    table: "worker/messages.json", place: ["logged", "59", "fields", "storageUri"],
    filled: workerMessagesLoggedExtensionOfAnotherFormatFieldsStorageUri(storageUri: "{storageUri}")
  ),
  ServiceTextRow(
    function: "workerMessagesLoggedExtensionOfAnotherFormatFieldsFormat",
    table: "worker/messages.json", place: ["logged", "59", "fields", "format"],
    filled: workerMessagesLoggedExtensionOfAnotherFormatFieldsFormat(mediaType: "{mediaType}")),
  ServiceTextRow(
    function: "workerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension",
    table: "worker/messages.json", place: ["logged", "59", "fields", "expectedExtension"],
    filled: workerMessagesLoggedExtensionOfAnotherFormatFieldsExpectedExtension(
      extension: "{extension}")),
]

/// Every text's function, called with each placeholder its own name and a number in the digits its table states, beside the table and the place of the text it fills. Each that takes a number.
let numberedServiceTextRows: [NumberedServiceTextRow] = [
  NumberedServiceTextRow(
    function: "archivistLayoutEventFileName", table: "archivist/layout.json",
    place: ["eventFile", "name"], number: "123456",
    filled: archivistLayoutEventFileName(number: 123456))
]
