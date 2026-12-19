-- Generated from the catalog of Protocol's printed tree; do not edit.
-- Regenerate: make generate (codegen/lib/loaders/haskell.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.ProtocolData (AnnotationsBuilderCasesUnstated (..), AnnotationsBuilderCasesGenerator (..), annotationsBuilderCasesGeneratorType, AnnotationsBuilderCasesMotivation (..), annotationsBuilderCasesMotivationText, AnnotationsBuilderCasesTextBuilt (..), AnnotationsBuilderCasesSpan (..), AnnotationsBuilderCasesTextRefused (..), AnnotationsBuilderCasesPdfBuilt (..), AnnotationsBuilderCasesPdfRefused (..), AnnotationsBuilderCasesCasesItem (..), AnnotationsBuilderCasesResourcesItem (..), AnnotationsBuilderCasesTable (..), AnnotationsIdCasesMotivation (..), annotationsIdCasesMotivationText, AnnotationsIdCasesDerived (..), AnnotationsIdCasesRefused (..), annotationsIdCasesRefusedRefused, AnnotationsIdCasesCasesItem (..), AnnotationsIdCasesTable (..), AnnotationsPdfLocateCasesSpan (..), AnnotationsPdfLocateCasesPdfCoordinate (..), AnnotationsPdfLocateCasesCasesItem (..), AnnotationsPdfLocateCasesClaimsItem (..), AnnotationsPdfLocateCasesLanded (..), AnnotationsPdfLocateCasesLandingItem (..), AnnotationsPdfLocateCasesTable (..), AnnotationsReaderCasesReads (..), AnnotationsReaderCasesCasesItem (..), AnnotationsReaderCasesTable (..), AnnotationsReconcileCasesCasesItem (..), AnnotationsReconcileCasesTable (..), AnnotationsRegionCasesRect (..), AnnotationsRegionCasesCircle (..), AnnotationsRegionCasesPointsItem (..), AnnotationsRegionCasesPolygon (..), AnnotationsRegionCasesShape (..), AnnotationsRegionCasesShapesItem (..), AnnotationsRegionCasesWrittenItem (..), AnnotationsRegionCasesPdfCoordinate (..), AnnotationsRegionCasesFragmentsItem (..), AnnotationsRegionCasesTable (..), ArchivistShardCasesCasesItem (..), ArchivistShardCasesTable (..), BusAnswerCasesOperationName (..), busAnswerCasesOperationNameText, BusAnswerCasesBusFrame (..), BusAnswerCasesAnswers (..), BusAnswerCasesFails (..), BusAnswerCasesRaises (..), BusAnswerCasesHandled (..), BusAnswerCasesCasesItem (..), BusAnswerCasesTable (..), BusEventIdCasesBusFrame (..), BusEventIdCasesPersisted (..), BusEventIdCasesReply (..), BusEventIdCasesEphemeral (..), busEventIdCasesEphemeralEphemeral, BusEventIdCasesId (..), BusEventIdCasesCasesItem (..), BusEventIdCasesTable (..), BusFrameCasesBusFrame (..), BusFrameCasesDelivered (..), BusFrameCasesFrameRefusalReason (..), busFrameCasesFrameRefusalReasonText, BusFrameCasesTold (..), busFrameCasesToldText, BusFrameCasesPayload (..), busFrameCasesPayloadText, BusFrameCasesRequest (..), busFrameCasesRequestText, BusFrameCasesFrameRefused (..), busFrameCasesFrameRefusedRefused, BusFrameCasesLineRefused (..), busFrameCasesLineRefusedRefused, busFrameCasesLineRefusedPayload, BusFrameCasesCasesItem (..), BusFrameCasesTable (..), BusLogCasesCasesItem (..), BusLogCasesTable (..), BusRegistryChannelOrder (..), BusRegistrySection (..), BusRegistryObject (..), BusRegistryEventNameItem (..), BusRegistryComment (..), BusRegistryDoc (..), BusRegistryLeadItem (..), BusRegistryDocs (..), BusRegistrySchema (..), busRegistrySchemaShape, BusRegistryEnvelope (..), busRegistryEnvelopeShape, BusRegistryStoredEvent (..), busRegistryStoredEventShape, BusRegistryVoid (..), busRegistryVoidShape, BusRegistryEmpty (..), busRegistryEmptyShape, BusRegistryChannelsItem (..), BusRegistryServiceTelemetryTelemetryServicesItem (..), busRegistryServiceTelemetryTelemetryServicesItemText, BusRegistryOperationsItem (..), BusRegistryBusRegistryDocs (..), BusRegistryInProcess (..), BusRegistryKind (..), BusRegistryAudience (..), BusRegistryEffect (..), BusRegistryRolesItem (..), BusRegistryMayEmit (..), BusRegistryTrace (..), BusRegistryStamps (..), BusRegistryTable (..), ClientClockCasesSubject (..), clientClockCasesSubjectText, ClientClockCasesCounted (..), ClientClockCasesObject (..), ClientClockCasesPassPass (..), ClientClockCasesPass (..), ClientClockCasesItemStepsItem (..), clientClockCasesItemStepsItemText, ClientClockCasesStepsItem (..), ClientClockCasesGiven (..), ClientClockCasesCasesItem (..), ClientClockCasesTable (..), ClientRegistryTable (..), ClientShapeCasesShapeAccepted (..), ClientShapeCasesFrameRefusalReason (..), clientShapeCasesFrameRefusalReasonText, ClientShapeCasesShapeRefused (..), clientShapeCasesShapeRefusedRefused, ClientShapeCasesCasesItem (..), ClientShapeCasesTable (..), ClientStateUnitsFixtures (..), ClientStateUnitsAnswers (..), clientStateUnitsAnswersText, ClientStateUnitsTransport (..), ClientStateUnitsObject (..), ClientStateUnitsPass (..), ClientStateUnitsMadeValue (..), ClientStateUnitsSay (..), ClientStateUnitsDeliver (..), ClientStateUnitsAnswer (..), ClientStateUnitsQueueReply (..), ClientStateUnitsInvoke (..), ClientStateUnitsStepsItemPass (..), ClientStateUnitsDispose (..), ClientStateUnitsAnswerSearch (..), ClientStateUnitsExpect (..), ClientStateUnitsSentPayloads (..), ClientStateUnitsSentCount (..), ClientStateUnitsNothingSent (..), clientStateUnitsNothingSentNothingSent, ClientStateUnitsCorrelationIdObject (..), ClientStateUnitsCorrelationId (..), ClientStateUnitsHeardItem (..), ClientStateUnitsHeard (..), ClientStateUnitsEnded (..), ClientStateUnitsBusDestroyed (..), ClientStateUnitsSearched (..), ClientStateUnitsStepsItem (..), ClientStateUnitsCasesItem (..), ClientStateUnitsTable (..), ClientSurfaceShapes (..), ClientSurfaceVia (..), ClientSurfaceFixtures (..), ClientSurfaceShape (..), clientSurfaceShapeText, ClientSurfaceRequest (..), ClientSurfaceEmit (..), ClientSurfaceLocal (..), ClientSurfaceContent (..), ClientSurfaceGateway (..), ClientSurfaceObserves (..), ClientSurfaceItemVia (..), ClientSurfaceValueSchema (..), ClientSurfaceByMember (..), ClientSurfaceByParameter (..), ClientSurfaceBy (..), ClientSurfaceIn (..), clientSurfaceInText, ClientSurfaceDecided (..), ClientSurfaceItemValueSchema (..), ClientSurfaceTypeArgumentsValue (..), ClientSurfaceReference (..), ClientSurfaceType (..), clientSurfaceTypeText, ClientSurfaceScalar (..), ClientSurfaceSchema (..), ClientSurfaceValue (..), ClientSurfaceCallback (..), ClientSurfaceParametersItem (..), ClientSurfaceThenItemRequest (..), ClientSurfaceThenItemContent (..), ClientSurfaceThenItem (..), ClientSurfaceCasesItem (..), ClientSurfaceMethodsItem (..), ClientSurfaceNamespacesItem (..), ClientSurfaceNamedValue (..), ClientSurfaceGivesValue (..), clientSurfaceGivesValueForm, ClientSurfaceWatched (..), clientSurfaceWatchedForm, ClientSurfaceStream (..), clientSurfaceStreamForm, ClientSurfaceSettles (..), clientSurfaceSettlesForm, ClientSurfaceCancels (..), clientSurfaceCancelsForm, ClientSurfaceHanded (..), ClientSurfaceReturnsFunction (..), ClientSurfaceReturnsStream (..), ClientSurfaceItems (..), ClientSurfaceReturns (..), ClientSurfaceSignature (..), ClientSurfaceFunction (..), clientSurfaceFunctionForm, ClientSurfaceGives (..), ClientSurfaceMembersItem (..), ClientSurfaceWorkerItem (..), ClientSurfaceTypeParametersItem (..), ClientSurfaceItemMembersItem (..), ClientSurfaceStateUnitsItem (..), ClientSurfaceWireMembersItem (..), ClientSurfaceWire (..), ClientSurfaceStorageMembersItem (..), ClientSurfaceStorage (..), ClientSurfaceReader (..), clientSurfaceReaderKind, ClientSurfaceModulesItemMembersItemFunction (..), clientSurfaceModulesItemMembersItemFunctionKind, ClientSurfaceModulesItemMembersItemType (..), clientSurfaceModulesItemMembersItemTypeKind, ClientSurfaceNames (..), ClientSurfaceConstant (..), clientSurfaceConstantKind, ClientSurfaceModulesItemMembersItem (..), ClientSurfaceModulesItem (..), ClientSurfaceClockItem (..), ClientSurfaceTable (..), ClientTimingRetryBudget (..), ClientTimingItemValue (..), ClientTimingRecord (..), clientTimingRecordText, ClientTimingTimingItem (..), ClientTimingTable (..), ControlMethodsMethodsItem (..), ControlMethodsControlSender (..), controlMethodsControlSenderText, ControlMethodsNotificationsItem (..), ControlMethodsTable (..), ControlRequestCasesResult (..), controlRequestCasesResultResult, ControlRequestCasesData (..), ControlRequestCasesErrorError (..), ControlRequestCasesError (..), ControlRequestCasesAnswer (..), ControlRequestCasesCasesItem (..), ControlRequestCasesTable (..), FollowerFollowCasesRefusesItem (..), FollowerFollowCasesFailsItem (..), FollowerFollowCasesFold (..), FollowerFollowCasesFollowsItem (..), followerFollowCasesFollowsItemText, FollowerFollowCasesWithNoCursor (..), followerFollowCasesWithNoCursorText, FollowerFollowCasesStart (..), followerFollowCasesStartStart, FollowerFollowCasesRecordRecord (..), FollowerFollowCasesRecord (..), FollowerFollowCasesDeliver (..), FollowerFollowCasesDrop (..), followerFollowCasesDropDrop, FollowerFollowCasesReopen (..), followerFollowCasesReopenReopen, FollowerFollowCasesStepsItem (..), FollowerFollowCasesHow (..), followerFollowCasesHowText, FollowerFollowCasesValueItem (..), FollowerFollowCasesCasesItem (..), FollowerFollowCasesTable (..), GraphCodecCasesMotivation (..), graphCodecCasesMotivationText, GraphCodecCasesProperties (..), GraphCodecCasesJson (..), GraphCodecCasesAnnotationStored (..), GraphCodecCasesReadProperties (..), GraphCodecCasesRead (..), GraphCodecCasesRefused (..), GraphCodecCasesAnnotationRead (..), GraphCodecCasesUpdates (..), GraphCodecCasesUpdated (..), GraphCodecCasesAnnotationUpdatedRefused (..), GraphCodecCasesAnnotationUpdated (..), GraphCodecCasesStoredProperties (..), GraphCodecCasesStoredJson (..), GraphCodecCasesStored (..), GraphCodecCasesResourceStoredRefused (..), GraphCodecCasesResourceStored (..), GraphCodecCasesResourceReadReadProperties (..), GraphCodecCasesResourceReadRead (..), GraphCodecCasesResourceReadRefused (..), GraphCodecCasesResourceRead (..), GraphCodecCasesCasesItem (..), GraphCodecCasesTable (..), GraphDatabaseCasesCasesItem (..), GraphDatabaseCasesTable (..), GraphStoreCasesResourceStored (..), graphStoreCasesResourceStoredWrite, GraphStoreCasesResourceChanged (..), graphStoreCasesResourceChangedWrite, GraphStoreCasesResourceDeleted (..), graphStoreCasesResourceDeletedWrite, GraphStoreCasesAnnotationStored (..), graphStoreCasesAnnotationStoredWrite, GraphStoreCasesGraphCodecCasesUpdates (..), GraphStoreCasesAnnotationUpdated (..), graphStoreCasesAnnotationUpdatedWrite, GraphStoreCasesAnnotationDeleted (..), graphStoreCasesAnnotationDeletedWrite, GraphStoreCasesCleared (..), graphStoreCasesClearedWrite, GraphStoreCasesWritesItem (..), GraphStoreCasesResourceRead (..), graphStoreCasesResourceReadRead, GraphStoreCasesAnswers (..), GraphStoreCasesResourcesListed (..), graphStoreCasesResourcesListedRead, GraphStoreCasesAnnotationRead (..), graphStoreCasesAnnotationReadRead, GraphStoreCasesAnnotationsOfResource (..), graphStoreCasesAnnotationsOfResourceRead, GraphStoreCasesMotivation (..), graphStoreCasesMotivationText, GraphStoreCasesReferencedBy (..), graphStoreCasesReferencedByRead, GraphStoreCasesAnswersValue (..), GraphStoreCasesConnections (..), graphStoreCasesConnectionsRead, GraphStoreCasesAnswersItem (..), GraphStoreCasesEntityTypesCounted (..), graphStoreCasesEntityTypesCountedRead, GraphStoreCasesReadsItem (..), GraphStoreCasesCasesItem (..), GraphStoreCasesTable (..), JobsFilterCasesJobType (..), jobsFilterCasesJobTypeText, JobsFilterCasesMotivation (..), jobsFilterCasesMotivationText, JobsFilterCasesParams (..), JobsFilterCasesJob (..), JobsFilterCasesCasesItem (..), JobsFilterCasesTable (..), JobsRetryCasesFailureClass (..), jobsRetryCasesFailureClassText, JobsRetryCasesCasesItem (..), JobsRetryCasesTable (..), JsonBinaryCasesCasesItem (..), JsonBinaryCasesTable (..), JsonNumberCasesCasesItem (..), JsonNumberCasesTable (..), KbIdentityCasesCasesItem (..), KbIdentityCasesTable (..), LibrarianDeriveViewsCasesGraphConnection (..), LibrarianDeriveViewsCasesGraphCiter (..), LibrarianDeriveViewsCasesKnowledgeGraphViews (..), LibrarianDeriveViewsCasesCasesItem (..), LibrarianDeriveViewsCasesTable (..), LibrarianKnowledgeGraphCasesConnectionsItem (..), LibrarianKnowledgeGraphCasesFurtherValue (..), LibrarianKnowledgeGraphCasesGraph (..), LibrarianKnowledgeGraphCasesResourceAnnotations (..), LibrarianKnowledgeGraphCasesResourceView (..), LibrarianKnowledgeGraphCasesAnswers (..), LibrarianKnowledgeGraphCasesFailsFails (..), librarianKnowledgeGraphCasesFailsFailsText, LibrarianKnowledgeGraphCasesFails (..), LibrarianKnowledgeGraphCasesCasesItem (..), LibrarianKnowledgeGraphCasesTable (..), LibrarianPromptCasesElements (..), LibrarianPromptCasesMotivation (..), librarianPromptCasesMotivationText, LibrarianPromptCasesCandidatesItem (..), LibrarianPromptCasesFrom (..), LibrarianPromptCasesObject (..), LibrarianPromptCasesTextItem (..), LibrarianPromptCasesText (..), LibrarianPromptCasesScore (..), librarianPromptCasesScorePrompt, LibrarianPromptCasesRelationshipFrom (..), LibrarianPromptCasesRelationship (..), librarianPromptCasesRelationshipPrompt, LibrarianPromptCasesResourceSummaryFrom (..), LibrarianPromptCasesResourceSummary (..), librarianPromptCasesResourceSummaryPrompt, LibrarianPromptCasesReferenceSuggestionsFrom (..), LibrarianPromptCasesReferenceSuggestions (..), librarianPromptCasesReferenceSuggestionsPrompt, LibrarianPromptCasesAnnotationSummaryFrom (..), LibrarianPromptCasesAnnotationSummary (..), librarianPromptCasesAnnotationSummaryPrompt, LibrarianPromptCasesCasesItem (..), LibrarianPromptCasesTable (..), LibrarianReplyCasesScoresItem (..), LibrarianReplyCasesScores (..), librarianReplyCasesScoresReader, LibrarianReplyCasesSuggestions (..), librarianReplyCasesSuggestionsReader, LibrarianReplyCasesCasesItem (..), LibrarianReplyCasesTable (..), LibrarianScoreCasesObject (..), LibrarianScoreCasesByName (..), LibrarianScoreCasesByIdValue (..), librarianScoreCasesByIdValueText, LibrarianScoreCasesGraph (..), LibrarianScoreCasesHitsItem (..), LibrarianScoreCasesHits (..), LibrarianScoreCasesFails (..), librarianScoreCasesFailsFails, LibrarianScoreCasesVectors (..), LibrarianScoreCasesViewsValue (..), librarianScoreCasesViewsValueText, LibrarianScoreCasesLibrarianPromptScore (..), LibrarianScoreCasesAnswers (..), LibrarianScoreCasesModelFails (..), librarianScoreCasesModelFailsFails, LibrarianScoreCasesModel (..), LibrarianScoreCasesResultsItem (..), LibrarianScoreCasesResults (..), LibrarianScoreCasesFailed (..), LibrarianScoreCasesCasesItem (..), LibrarianScoreCasesTable (..), LibrarianSearchCasesMatchResourcesResponseMatchKind (..), librarianSearchCasesMatchResourcesResponseMatchKindText, LibrarianSearchCasesPagePage (..), LibrarianSearchCasesAsked (..), LibrarianSearchCasesAnswersAnswers (..), LibrarianSearchCasesAnswers (..), LibrarianSearchCasesFails (..), librarianSearchCasesFailsFails, LibrarianSearchCasesGraph (..), LibrarianSearchCasesEmbeddingAnswers (..), LibrarianSearchCasesEmbeddingFails (..), librarianSearchCasesEmbeddingFailsFails, LibrarianSearchCasesEmbedding (..), LibrarianSearchCasesIndexAnswersAsked (..), LibrarianSearchCasesAnswersItem (..), LibrarianSearchCasesIndexAnswers (..), LibrarianSearchCasesIndexFails (..), librarianSearchCasesIndexFailsFails, LibrarianSearchCasesIndex (..), LibrarianSearchCasesItemGraphAnswers (..), LibrarianSearchCasesItemGraphFails (..), librarianSearchCasesItemGraphFailsFails, LibrarianSearchCasesItemGraph (..), LibrarianSearchCasesResourceAnnotations (..), LibrarianSearchCasesResourceView (..), LibrarianSearchCasesViewAnswers (..), LibrarianSearchCasesViewFails (..), librarianSearchCasesViewFailsFails, LibrarianSearchCasesView (..), LibrarianSearchCasesHydratedItem (..), LibrarianSearchCasesPage (..), LibrarianSearchCasesSearchSearchFails (..), librarianSearchCasesSearchSearchFailsFails, LibrarianSearchCasesSearchSearch (..), LibrarianSearchCasesSearch (..), LibrarianSearchCasesServedValueAnswers (..), LibrarianSearchCasesServedValueFails (..), librarianSearchCasesServedValueFailsFails, LibrarianSearchCasesServedValue (..), LibrarianSearchCasesPreviewPreview (..), LibrarianSearchCasesPreview (..), LibrarianSearchCasesCasesItem (..), LibrarianSearchCasesTable (..), LibrarianWindowCasesWindow (..), LibrarianWindowCasesContextContext (..), LibrarianWindowCasesContext (..), LibrarianWindowCasesRefused (..), librarianWindowCasesRefusedRefused, LibrarianWindowCasesAroundAround (..), LibrarianWindowCasesAround (..), LibrarianWindowCasesGatheredGatheredContext (..), LibrarianWindowCasesGatheredGatheredRefused (..), librarianWindowCasesGatheredGatheredRefusedRefused, LibrarianWindowCasesGatheredGathered (..), LibrarianWindowCasesGathered (..), LibrarianWindowCasesCasesItem (..), LibrarianWindowCasesTable (..), MediaTypesCasesCloneFormatItem (..), MediaTypesCasesStorageFileNameItem (..), MediaTypesCasesTextSourceItem (..), MediaTypesCasesTable (..), PrincipalsCasesPeopleItem (..), PrincipalsCasesTable (..), PrincipalsKindCasesKind (..), principalsKindCasesKindText, PrincipalsKindCasesCasesItem (..), PrincipalsKindCasesTable (..), PrincipalsNamingCasesProfile (..), PrincipalsNamingCasesCasesItem (..), PrincipalsNamingCasesTable (..), ResourcesReaderCasesRead (..), ResourcesReaderCasesReason (..), resourcesReaderCasesReasonText, ResourcesReaderCasesRefused (..), resourcesReaderCasesRefusedRefused, ResourcesReaderCasesCasesItem (..), ResourcesReaderCasesTable (..), RetryCasesBoot (..), retryCasesBootRule, RetryCasesJob (..), retryCasesJobRule, RetryCasesTransport (..), retryCasesTransportRule, RetryCasesRefresh (..), retryCasesRefreshRule, RetryCasesFollow (..), retryCasesFollowRule, RetryCasesRulesItem (..), RetryCasesRetryAfterItem (..), RetryCasesTable (..), SessionCacheCasesKeptItem (..), SessionCacheCasesResource (..), sessionCacheCasesResourceQuery, SessionCacheCasesAnnotationsKeptItem (..), SessionCacheCasesAnnotations (..), sessionCacheCasesAnnotationsQuery, SessionCacheCasesAnnotationKeptItem (..), SessionCacheCasesAnnotation (..), sessionCacheCasesAnnotationQuery, SessionCacheCasesEntityTypesKeptItem (..), SessionCacheCasesEntityTypes (..), sessionCacheCasesEntityTypesQuery, SessionCacheCasesTagSchemasKeptItem (..), SessionCacheCasesTagSchemas (..), sessionCacheCasesTagSchemasQuery, SessionCacheCasesCasesItem (..), SessionCacheCasesHeldItem (..), SessionCacheCasesEntriesItem (..), SessionCacheCasesWritten (..), SessionCacheCasesWritesItemResource (..), sessionCacheCasesWritesItemResourceQuery, SessionCacheCasesWritesItemAnnotationsHeldItem (..), SessionCacheCasesWrittenEntriesItem (..), SessionCacheCasesWritesItemAnnotationsWritten (..), SessionCacheCasesWritesItemAnnotations (..), sessionCacheCasesWritesItemAnnotationsQuery, SessionCacheCasesWritesItemAnnotationHeldItem (..), SessionCacheCasesWritesItemAnnotationWrittenEntriesItem (..), SessionCacheCasesWritesItemAnnotationWritten (..), SessionCacheCasesWritesItemAnnotation (..), sessionCacheCasesWritesItemAnnotationQuery, SessionCacheCasesWritesItemEntityTypesHeldItem (..), SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem (..), SessionCacheCasesWritesItemEntityTypesWritten (..), SessionCacheCasesWritesItemEntityTypes (..), sessionCacheCasesWritesItemEntityTypesQuery, SessionCacheCasesWritesItemTagSchemasHeldItem (..), SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem (..), SessionCacheCasesWritesItemTagSchemasWritten (..), SessionCacheCasesWritesItemTagSchemas (..), sessionCacheCasesWritesItemTagSchemasQuery, SessionCacheCasesWritesItem (..), SessionCacheCasesRefusedWritesItemResourceHeldItem (..), SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem (..), SessionCacheCasesRefusedWritesItemResourceWritten (..), SessionCacheCasesRefusedWritesItemResource (..), sessionCacheCasesRefusedWritesItemResourceQuery, SessionCacheCasesRefusedWritesItemAnnotationsHeldItem (..), SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem (..), SessionCacheCasesRefusedWritesItemAnnotationsWritten (..), SessionCacheCasesRefusedWritesItemAnnotations (..), sessionCacheCasesRefusedWritesItemAnnotationsQuery, SessionCacheCasesRefusedWritesItemAnnotationHeldItem (..), SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem (..), SessionCacheCasesRefusedWritesItemAnnotationWritten (..), SessionCacheCasesRefusedWritesItemAnnotation (..), sessionCacheCasesRefusedWritesItemAnnotationQuery, SessionCacheCasesRefusedWritesItemEntityTypesHeldItem (..), SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem (..), SessionCacheCasesRefusedWritesItemEntityTypesWritten (..), SessionCacheCasesRefusedWritesItemEntityTypes (..), sessionCacheCasesRefusedWritesItemEntityTypesQuery, SessionCacheCasesRefusedWritesItemTagSchemasHeldItem (..), SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem (..), SessionCacheCasesRefusedWritesItemTagSchemasWritten (..), SessionCacheCasesRefusedWritesItemTagSchemas (..), sessionCacheCasesRefusedWritesItemTagSchemasQuery, SessionCacheCasesRefusedWritesItem (..), SessionCacheCasesPlacesItem (..), SessionCacheCasesTable (..), SessionCasesClaims (..), SessionCasesRefreshScheduleItem (..), SessionCasesTokenExpiryItem (..), SessionCasesStored (..), sessionCasesStoredText, SessionCasesGatewayItem (..), sessionCasesGatewayItemText, SessionCasesIssuerItem (..), sessionCasesIssuerItemText, SessionCasesEnds (..), sessionCasesEndsText, SessionCasesSessionEndReason (..), sessionCasesSessionEndReasonText, SessionCasesThen (..), SessionCasesStartupItem (..), SessionCasesRefused (..), sessionCasesRefusedText, SessionCasesItemThen (..), SessionCasesRefusalItem (..), SessionCasesTable (..), SessionClientAssertionCasesJwk (..), SessionClientAssertionCasesThumbprintsItem (..), SessionClientAssertionCasesHeader (..), SessionClientAssertionCasesClaims (..), SessionClientAssertionCasesCasesItem (..), SessionClientAssertionCasesTable (..), sessionClientAssertionCasesTableGrantType, SessionGatewayUrlCasesCasesItem (..), SessionGatewayUrlCasesTable (..), SessionOpenResourceCasesKb (..), sessionOpenResourceCasesKbText, SessionOpenResourceCasesResourcesValue (..), sessionOpenResourceCasesResourcesValueText, SessionOpenResourceCasesCasesItem (..), SessionOpenResourceCasesTable (..), SessionPersistedCasesPeopleValue (..), SessionPersistedCasesKeysItem (..), SessionPersistedCasesBy (..), sessionPersistedCasesByText, SessionPersistedCasesStored (..), sessionPersistedCasesStoredText, SessionPersistedCasesSignedIn (..), sessionPersistedCasesSignedInText, SessionPersistedCasesRemoves (..), sessionPersistedCasesRemovesText, SessionPersistedCasesForgetItem (..), SessionPersistedCasesGateway (..), sessionPersistedCasesGatewayText, SessionPersistedCasesFirst (..), sessionPersistedCasesFirstText, SessionPersistedCasesStartupItem (..), SessionPersistedCasesItemStored (..), SessionPersistedCasesCrossTabItem (..), SessionPersistedCasesInProcessItemStored (..), SessionPersistedCasesInProcessItem (..), SessionPersistedCasesResumeFromItem (..), SessionPersistedCasesTable (..), SessionRegistryCasesCasesItem (..), SessionRegistryCasesOpenResourceOrderItem (..), SessionRegistryCasesActivationsItem (..), SessionRegistryCasesBy (..), sessionRegistryCasesByText, SessionRegistryCasesForgetsItem (..), SessionRegistryCasesWrittenElsewhereItem (..), SessionRegistryCasesOpenWrittenElsewhereItem (..), SessionRegistryCasesViewedWrittenElsewhereItem (..), SessionRegistryCasesTable (..), SessionRegistryErrorsCasesWhile (..), sessionRegistryErrorsCasesWhileText, SessionRegistryErrorsCasesOwn (..), SessionRegistryErrorsCasesTransport (..), SessionRegistryErrorsCasesSaidItem (..), SessionRegistryErrorsCasesCasesItem (..), SessionRegistryErrorsCasesClosingItem (..), SessionRegistryErrorsCasesTable (..), SessionStoredKeysItem (..), SessionStoredSessionKeyPrefix (..), SessionStoredExample (..), SessionStoredLastEventIdKeyPrefix (..), SessionStoredCacheKeyPrefixExample (..), SessionStoredCacheKeyPrefix (..), SessionStoredWholeKey (..), SessionStoredTable (..), SignInStoreCasesSystem (..), signInStoreCasesSystemText, SignInStoreCasesCasesItem (..), SignInStoreCasesKept (..), SignInStoreCasesWhen (..), signInStoreCasesWhenText, SignInStoreCasesDoes (..), signInStoreCasesDoesText, SignInStoreCasesMeanwhile (..), SignInStoreCasesIssues (..), SignInStoreCasesRenewalsItem (..), SignInStoreCasesLayoutItem (..), SignInStoreCasesTable (..), SmelterExtractionCasesHeldBeside (..), SmelterExtractionCasesPdfClass (..), smelterExtractionCasesPdfClassText, SmelterExtractionCasesExtractionMethod (..), smelterExtractionCasesExtractionMethodText, SmelterExtractionCasesRead (..), SmelterExtractionCasesExtractionDeclinedReason (..), smelterExtractionCasesExtractionDeclinedReasonText, SmelterExtractionCasesFileDeclined (..), SmelterExtractionCasesUtf8 (..), SmelterExtractionCasesLength (..), SmelterExtractionCasesBytes (..), SmelterExtractionCasesBytesDeclined (..), SmelterExtractionCasesCasesItem (..), SmelterExtractionCasesTable (..), SmelterReconcileCasesResourcesItem (..), SmelterReconcileCasesDeclinedItem (..), SmelterReconcileCasesAnnotationsItem (..), SmelterReconcileCasesIndex (..), SmelterReconcileCasesItemAnnotationsItem (..), SmelterReconcileCasesCatalogItem (..), SmelterReconcileCasesEmbed (..), smelterReconcileCasesEmbedKind, SmelterReconcileCasesRestamp (..), smelterReconcileCasesRestampKind, SmelterReconcileCasesReanchor (..), smelterReconcileCasesReanchorKind, SmelterReconcileCasesPurge (..), smelterReconcileCasesPurgeKind, SmelterReconcileCasesEmbedAnnotation (..), smelterReconcileCasesEmbedAnnotationKind, SmelterReconcileCasesPurgeAnnotation (..), smelterReconcileCasesPurgeAnnotationKind, SmelterReconcileCasesRestampAnnotation (..), smelterReconcileCasesRestampAnnotationKind, SmelterReconcileCasesWorkItem (..), SmelterReconcileCasesCasesItem (..), SmelterReconcileCasesTable (..), StackCasesSchema (..), stackCasesSchemaText, StackCasesPatchAccepted (..), stackCasesPatchAcceptedVerdict, StackCasesReason (..), stackCasesReasonText, StackCasesPatchRefused (..), stackCasesPatchRefusedVerdict, StackCasesDocumentAccepted (..), stackCasesDocumentAcceptedVerdict, StackCasesDocumentRefused (..), stackCasesDocumentRefusedVerdict, StackCasesCasesItem (..), StackCasesTable (..), TextChunkCasesSmelterChunking (..), TextChunkCasesCutsItem (..), TextChunkCasesCasesItem (..), TextChunkCasesChunking (..), TextChunkCasesRefusedItem (..), TextChunkCasesTable (..), TextDecodeCasesText (..), TextDecodeCasesRefused (..), TextDecodeCasesCasesItem (..), TextDecodeCasesTable (..), TextEncodingCasesEveryByte (..), TextEncodingCasesBytes (..), TextEncodingCasesRefused (..), textEncodingCasesRefusedRefused, TextEncodingCasesCasesItem (..), TextEncodingCasesTable (..), TextOffsetCasesSpansItem (..), TextOffsetCasesCasesItem (..), TextOffsetCasesTable (..), VectorsPayloadCasesResources (..), vectorsPayloadCasesResourcesDistance, VectorsPayloadCasesDeclined (..), vectorsPayloadCasesDeclinedDistance, vectorsPayloadCasesDeclinedSize, VectorsPayloadCasesCollections (..), VectorsPayloadCasesChunksItem (..), VectorsPayloadCasesPayload (..), VectorsPayloadCasesResult (..), VectorsPayloadCasesPointsItem (..), VectorsPayloadCasesStamp (..), VectorsPayloadCasesResourceStoredResourceStored (..), VectorsPayloadCasesResourceStored (..), VectorsPayloadCasesMotivation (..), vectorsPayloadCasesMotivationText, VectorsPayloadCasesPointPayload (..), VectorsPayloadCasesPointResult (..), VectorsPayloadCasesPoint (..), VectorsPayloadCasesAnnotationStoredAnnotationStored (..), VectorsPayloadCasesAnnotationStored (..), VectorsPayloadCasesDeclineStoredPointPayload (..), VectorsPayloadCasesDeclineStoredPoint (..), VectorsPayloadCasesDeclineStoredDeclineStored (..), VectorsPayloadCasesDeclineStored (..), VectorsPayloadCasesStampReadPayload (..), VectorsPayloadCasesStampReadStamp (..), VectorsPayloadCasesStampReadStampRead (..), VectorsPayloadCasesStampRead (..), VectorsPayloadCasesAnnotationStampReadPayload (..), VectorsPayloadCasesAnnotationStampReadStamp (..), VectorsPayloadCasesAnnotationStampReadAnnotationStampRead (..), VectorsPayloadCasesAnnotationStampRead (..), VectorsPayloadCasesCollection (..), vectorsPayloadCasesCollectionText, VectorsPayloadCasesResultReadPayload (..), VectorsPayloadCasesResultReadResult (..), VectorsPayloadCasesResultReadResultRead (..), VectorsPayloadCasesResultRead (..), VectorsPayloadCasesNames (..), VectorsPayloadCasesCollectionsNamedCollectionsNamed (..), VectorsPayloadCasesCollectionsNamed (..), VectorsPayloadCasesCasesItem (..), VectorsPayloadCasesTable (..), VectorsStoreCasesChunksItem (..), VectorsStoreCasesResourcePut (..), vectorsStoreCasesResourcePutWrite, VectorsStoreCasesMotivation (..), vectorsStoreCasesMotivationText, VectorsStoreCasesAnnotationPut (..), vectorsStoreCasesAnnotationPutWrite, VectorsStoreCasesEntityTypesRewritten (..), vectorsStoreCasesEntityTypesRewrittenWrite, VectorsStoreCasesAnnotationEntityTypesRewritten (..), vectorsStoreCasesAnnotationEntityTypesRewrittenWrite, VectorsStoreCasesResourceDeleted (..), vectorsStoreCasesResourceDeletedWrite, VectorsStoreCasesAnnotationDeleted (..), vectorsStoreCasesAnnotationDeletedWrite, VectorsStoreCasesAnnotationsOfResourceDeleted (..), vectorsStoreCasesAnnotationsOfResourceDeletedWrite, VectorsStoreCasesResourceDeclined (..), vectorsStoreCasesResourceDeclinedWrite, VectorsStoreCasesMadeAnew (..), vectorsStoreCasesMadeAnewWrite, VectorsStoreCasesWritesItem (..), VectorsStoreCasesFilter (..), VectorsStoreCasesAnswersItem (..), VectorsStoreCasesResourcesSearched (..), vectorsStoreCasesResourcesSearchedRead, VectorsStoreCasesAnnotationsSearchedFilter (..), VectorsStoreCasesAnnotationsSearchedAnswersItem (..), VectorsStoreCasesAnnotationsSearched (..), vectorsStoreCasesAnnotationsSearchedRead, VectorsStoreCasesSearchedByResource (..), vectorsStoreCasesSearchedByResourceRead, VectorsStoreCasesCounted (..), vectorsStoreCasesCountedRead, VectorsStoreCasesAnswersValue (..), VectorsStoreCasesStampsListed (..), vectorsStoreCasesStampsListedRead, VectorsStoreCasesStampRead (..), vectorsStoreCasesStampReadRead, VectorsStoreCasesAnnotationStampsListedAnswersValue (..), VectorsStoreCasesAnnotationStampsListed (..), vectorsStoreCasesAnnotationStampsListedRead, VectorsStoreCasesDeclinedListedAnswersValue (..), VectorsStoreCasesDeclinedListed (..), vectorsStoreCasesDeclinedListedRead, VectorsStoreCasesIndexStampRead (..), vectorsStoreCasesIndexStampReadRead, VectorsStoreCasesReadsItem (..), VectorsStoreCasesCasesItem (..), VectorsStoreCasesTable (..), VectorsTokenCasesSmelter (..), vectorsTokenCasesSmelterAccess, VectorsTokenCasesAccessItem (..), vectorsTokenCasesAccessItemAccess, VectorsTokenCasesLibrarian (..), VectorsTokenCasesClaims (..), VectorsTokenCasesCasesItem (..), VectorsTokenCasesTable (..), WeaverFoldCasesGraph (..), WeaverFoldCasesCasesItem (..), WeaverFoldCasesTable (..), WorkerChunkPlanCasesSizing (..), WorkerChunkPlanCasesLimits (..), WorkerChunkPlanCasesBudgetBudget (..), WorkerChunkPlanCasesBudget (..), workerChunkPlanCasesBudgetKind, WorkerChunkPlanCasesWorkerFailureClassCasesStatus (..), WorkerChunkPlanCasesWorkerFailureClassCasesVerdict (..), WorkerChunkPlanCasesWorkerFailureClassCasesFailure (..), WorkerChunkPlanCasesRefused (..), workerChunkPlanCasesRefusedKind, WorkerChunkPlanCasesRecovered (..), WorkerChunkPlanCasesOutcome (..), WorkerChunkPlanCasesBounds (..), WorkerChunkPlanCasesNextSize (..), workerChunkPlanCasesNextSizeKind, WorkerChunkPlanCasesOutcomesItem (..), WorkerChunkPlanCasesPiecesItem (..), WorkerChunkPlanCasesPieces (..), workerChunkPlanCasesPiecesKind, WorkerChunkPlanCasesItems (..), WorkerChunkPlanCasesFails (..), WorkerChunkPlanCasesRepliesItem (..), WorkerChunkPlanCasesAskedItem (..), WorkerChunkPlanCasesResultResult (..), WorkerChunkPlanCasesResult (..), workerChunkPlanCasesResultKind, WorkerChunkPlanCasesRaises (..), workerChunkPlanCasesRaisesKind, WorkerChunkPlanCasesCasesItem (..), WorkerChunkPlanCasesTable (..), WorkerCitationCasesFormat (..), workerCitationCasesFormatText, WorkerCitationCasesCitationsItem (..), WorkerCitationCasesResolved (..), WorkerCitationCasesCasesItem (..), WorkerCitationCasesContextsItem (..), WorkerCitationCasesTable (..), WorkerFailureClassCasesStatus (..), WorkerFailureClassCasesVerdict (..), WorkerFailureClassCasesObject (..), WorkerFailureClassCasesFailure (..), WorkerFailureClassCasesFailureClass (..), workerFailureClassCasesFailureClassText, WorkerFailureClassCasesCasesItem (..), WorkerFailureClassCasesTable (..), WorkerParserCasesMotivation (..), workerParserCasesMotivationText, WorkerParserCasesElements (..), WorkerParserCasesText (..), WorkerParserCasesReply (..), WorkerParserCasesFails (..), workerParserCasesFailsFails, WorkerParserCasesCount (..), WorkerParserCasesPassage (..), WorkerParserCasesMention (..), WorkerParserCasesItemsItem (..), WorkerParserCasesWorkerFailureClassCasesVerdict (..), WorkerParserCasesReadRead (..), WorkerParserCasesRead (..), WorkerParserCasesWorkerFailureClassCasesStatus (..), WorkerParserCasesWorkerFailureClassCasesFailure (..), WorkerParserCasesRefused (..), WorkerParserCasesCasesItem (..), WorkerParserCasesTable (..), WorkerPromptCasesOptions (..), WorkerPromptCasesOllama (..), workerPromptCasesOllamaProvider, WorkerPromptCasesAnthropic (..), workerPromptCasesAnthropicProvider, WorkerPromptCasesRequestsItem (..), WorkerPromptCasesMark (..), workerPromptCasesMarkJob, WorkerPromptCasesRepair (..), WorkerPromptCasesYield (..), workerPromptCasesYieldJob, WorkerPromptCasesCasesItem (..), WorkerPromptCasesTable (..), Table (..), tables, annotationsBuilderCases, annotationsIdCases, annotationsPdfLocateCases, annotationsReaderCases, annotationsReconcileCases, annotationsRegionCases, archivistDefaultEntityTypes, archivistLayout, archivistMessages, archivistShardCases, busAnswerCases, busEventIdCases, busFrameCases, busLogCases, busRegistry, busReplyBounds, clientClockCases, clientConnectionStates, clientDiscoveryAbsent, clientOptionDefaults, clientRefresh, clientRegistry, clientShapeCases, clientStateUnits, clientSurface, clientTesting, clientTiming, controlCli, controlMethods, controlRequestCases, controlRpcCodes, controlServiceGroups, dispatcherMessages, embeddingRequests, errorsCodes, followerFollowCases, gatewayMediaToken, gatewayMessages, gatewayResponseHeaders, graphCodecCases, graphDatabaseCases, graphSchema, graphStoreCases, identifiersKinds, inferenceProviderKeys, jobsBudgets, jobsFilterCases, jobsRetryCases, jobsStorage, jsonBinaryCases, jsonNumberCases, kbIdentityCases, librarianAnswerFormats, librarianDeriveViewsCases, librarianFollowed, librarianKnowledgeGraphCases, librarianMessages, librarianPromptCases, librarianReplyCases, librarianScoreCases, librarianSearchCases, librarianWindowCases, localesRegistry, mcpTools, mediaTypesCases, mediaTypesRegistry, principalsCases, principalsKindCases, principalsNamingCases, principalsRoles, resourcesReaderCases, retryCases, retryRules, sdkTelemetryTelemetry, serviceEnvironmentBootRefusals, serviceEnvironmentVariables, serviceTelemetryLogLines, serviceTelemetryMessages, serviceTelemetryTelemetry, sessionCacheCases, sessionCases, sessionClientAssertionCases, sessionGatewayUrlCases, sessionOauth, sessionOpenResourceCases, sessionPersistedCases, sessionRegistryCases, sessionRegistryErrorsCases, sessionStored, signInStoreCases, signInStoreNames, signInStoreOwnerOnly, smelterApplied, smelterExtractionCases, smelterMessages, smelterReconcileCases, stackCases, textChunkCases, textDecodeCases, textEncodingCases, textOffsetCases, vectorsPayloadCases, vectorsStoreCases, vectorsTokenCases, weaverFoldCases, weaverFolded, weaverMessages, workerAnswerFormats, workerChunkPlanCases, workerCitationCases, workerFailureClassCases, workerMessages, workerParserCases, workerPromptCases, schemaIds, schema, openapi, archivistOpenapi, CorpusCase (..), sdkSuite, workerSuite) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Map.Strict qualified as Map
import Data.Scientific (Scientific)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.PrintedTree (constant, load, onlyMembers, statedConstant)
import Xynolog.Types qualified as Types

data AnnotationsBuilderCasesUnstated = AnnotationsBuilderCasesUnstated
  { annotationsBuilderCasesUnstatedCases :: [Text],
    annotationsBuilderCasesUnstatedResources :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesUnstated where parseJSON = withObject "AnnotationsBuilderCasesUnstated" (\fields -> AnnotationsBuilderCasesUnstated <$> (fields .: "cases") <*> (fields .: "resources") <* onlyMembers ["cases", "resources"] fields)

instance ToJSON AnnotationsBuilderCasesUnstated where toJSON value = Object (KM.fromList (concat [[("cases", toJSON (annotationsBuilderCasesUnstatedCases value))], [("resources", toJSON (annotationsBuilderCasesUnstatedResources value))]]))

data AnnotationsBuilderCasesGenerator = AnnotationsBuilderCasesGenerator
  { annotationsBuilderCasesGeneratorId :: Maybe Text,
    annotationsBuilderCasesGeneratorProvider :: Maybe Text,
    annotationsBuilderCasesGeneratorModel :: Maybe Text,
    annotationsBuilderCasesGeneratorParameters :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesGenerator where parseJSON = withObject "AnnotationsBuilderCasesGenerator" (\fields -> AnnotationsBuilderCasesGenerator <$> optional fields "@id" <*> optional fields "provider" <*> optional fields "model" <*> optional fields "parameters" <* constant fields "@type" (String "Software") <* onlyMembers ["@type", "@id", "provider", "model", "parameters"] fields)

instance ToJSON AnnotationsBuilderCasesGenerator where toJSON value = Object (KM.fromList (concat [[("@type", String "Software")], optionalPair "@id" (annotationsBuilderCasesGeneratorId value), optionalPair "provider" (annotationsBuilderCasesGeneratorProvider value), optionalPair "model" (annotationsBuilderCasesGeneratorModel value), optionalPair "parameters" (annotationsBuilderCasesGeneratorParameters value)]))

annotationsBuilderCasesGeneratorType :: AnnotationsBuilderCasesGenerator -> Text
annotationsBuilderCasesGeneratorType _ = "Software"

data AnnotationsBuilderCasesMotivation = AnnotationsBuilderCasesMotivationAssessing | AnnotationsBuilderCasesMotivationCommenting | AnnotationsBuilderCasesMotivationHighlighting | AnnotationsBuilderCasesMotivationLinking | AnnotationsBuilderCasesMotivationTagging deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure AnnotationsBuilderCasesMotivationAssessing else if value == String "commenting" then pure AnnotationsBuilderCasesMotivationCommenting else if value == String "highlighting" then pure AnnotationsBuilderCasesMotivationHighlighting else if value == String "linking" then pure AnnotationsBuilderCasesMotivationLinking else if value == String "tagging" then pure AnnotationsBuilderCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON AnnotationsBuilderCasesMotivation where
  toJSON AnnotationsBuilderCasesMotivationAssessing = String "assessing"
  toJSON AnnotationsBuilderCasesMotivationCommenting = String "commenting"
  toJSON AnnotationsBuilderCasesMotivationHighlighting = String "highlighting"
  toJSON AnnotationsBuilderCasesMotivationLinking = String "linking"
  toJSON AnnotationsBuilderCasesMotivationTagging = String "tagging"

annotationsBuilderCasesMotivationText :: AnnotationsBuilderCasesMotivation -> Text
annotationsBuilderCasesMotivationText AnnotationsBuilderCasesMotivationAssessing = "assessing"
annotationsBuilderCasesMotivationText AnnotationsBuilderCasesMotivationCommenting = "commenting"
annotationsBuilderCasesMotivationText AnnotationsBuilderCasesMotivationHighlighting = "highlighting"
annotationsBuilderCasesMotivationText AnnotationsBuilderCasesMotivationLinking = "linking"
annotationsBuilderCasesMotivationText AnnotationsBuilderCasesMotivationTagging = "tagging"

data AnnotationsBuilderCasesTextBuilt = AnnotationsBuilderCasesTextBuilt
  { annotationsBuilderCasesTextBuiltWhy :: Text,
    annotationsBuilderCasesTextBuiltText :: Text,
    annotationsBuilderCasesTextBuiltResourceId :: Text,
    annotationsBuilderCasesTextBuiltGenerator :: AnnotationsBuilderCasesGenerator,
    annotationsBuilderCasesTextBuiltMotivation :: AnnotationsBuilderCasesMotivation,
    annotationsBuilderCasesTextBuiltSpan :: Value,
    annotationsBuilderCasesTextBuiltBody :: Maybe Value,
    annotationsBuilderCasesTextBuiltAnnotation :: Value
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesTextBuilt where parseJSON = withObject "AnnotationsBuilderCasesTextBuilt" (\fields -> AnnotationsBuilderCasesTextBuilt <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "resourceId") <*> (fields .: "generator") <*> (fields .: "motivation") <*> (fields .: "span") <*> optional fields "body" <*> (fields .: "annotation") <* onlyMembers ["why", "text", "resourceId", "generator", "motivation", "span", "body", "annotation"] fields)

instance ToJSON AnnotationsBuilderCasesTextBuilt where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsBuilderCasesTextBuiltWhy value))], [("text", toJSON (annotationsBuilderCasesTextBuiltText value))], [("resourceId", toJSON (annotationsBuilderCasesTextBuiltResourceId value))], [("generator", toJSON (annotationsBuilderCasesTextBuiltGenerator value))], [("motivation", toJSON (annotationsBuilderCasesTextBuiltMotivation value))], [("span", toJSON (annotationsBuilderCasesTextBuiltSpan value))], optionalPair "body" (annotationsBuilderCasesTextBuiltBody value), [("annotation", toJSON (annotationsBuilderCasesTextBuiltAnnotation value))]]))

data AnnotationsBuilderCasesSpan = AnnotationsBuilderCasesSpan
  { annotationsBuilderCasesSpanStart :: Scientific,
    annotationsBuilderCasesSpanEnd :: Scientific,
    annotationsBuilderCasesSpanExact :: Text,
    annotationsBuilderCasesSpanPrefix :: Maybe Text,
    annotationsBuilderCasesSpanSuffix :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesSpan where parseJSON = withObject "AnnotationsBuilderCasesSpan" (\fields -> AnnotationsBuilderCasesSpan <$> (fields .: "start") <*> (fields .: "end") <*> (fields .: "exact") <*> optional fields "prefix" <*> optional fields "suffix" <* onlyMembers ["start", "end", "exact", "prefix", "suffix"] fields)

instance ToJSON AnnotationsBuilderCasesSpan where toJSON value = Object (KM.fromList (concat [[("start", toJSON (annotationsBuilderCasesSpanStart value))], [("end", toJSON (annotationsBuilderCasesSpanEnd value))], [("exact", toJSON (annotationsBuilderCasesSpanExact value))], optionalPair "prefix" (annotationsBuilderCasesSpanPrefix value), optionalPair "suffix" (annotationsBuilderCasesSpanSuffix value)]))

data AnnotationsBuilderCasesTextRefused = AnnotationsBuilderCasesTextRefused
  { annotationsBuilderCasesTextRefusedWhy :: Text,
    annotationsBuilderCasesTextRefusedText :: Text,
    annotationsBuilderCasesTextRefusedResourceId :: Text,
    annotationsBuilderCasesTextRefusedGenerator :: AnnotationsBuilderCasesGenerator,
    annotationsBuilderCasesTextRefusedMotivation :: AnnotationsBuilderCasesMotivation,
    annotationsBuilderCasesTextRefusedSpan :: AnnotationsBuilderCasesSpan,
    annotationsBuilderCasesTextRefusedBody :: Maybe Value,
    annotationsBuilderCasesTextRefusedRefused :: Text
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesTextRefused where parseJSON = withObject "AnnotationsBuilderCasesTextRefused" (\fields -> AnnotationsBuilderCasesTextRefused <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "resourceId") <*> (fields .: "generator") <*> (fields .: "motivation") <*> (fields .: "span") <*> optional fields "body" <*> (fields .: "refused") <* onlyMembers ["why", "text", "resourceId", "generator", "motivation", "span", "body", "refused"] fields)

instance ToJSON AnnotationsBuilderCasesTextRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsBuilderCasesTextRefusedWhy value))], [("text", toJSON (annotationsBuilderCasesTextRefusedText value))], [("resourceId", toJSON (annotationsBuilderCasesTextRefusedResourceId value))], [("generator", toJSON (annotationsBuilderCasesTextRefusedGenerator value))], [("motivation", toJSON (annotationsBuilderCasesTextRefusedMotivation value))], [("span", toJSON (annotationsBuilderCasesTextRefusedSpan value))], optionalPair "body" (annotationsBuilderCasesTextRefusedBody value), [("refused", toJSON (annotationsBuilderCasesTextRefusedRefused value))]]))

data AnnotationsBuilderCasesPdfBuilt = AnnotationsBuilderCasesPdfBuilt
  { annotationsBuilderCasesPdfBuiltWhy :: Text,
    annotationsBuilderCasesPdfBuiltAnchored :: Value,
    annotationsBuilderCasesPdfBuiltResourceId :: Text,
    annotationsBuilderCasesPdfBuiltGenerator :: AnnotationsBuilderCasesGenerator,
    annotationsBuilderCasesPdfBuiltMotivation :: AnnotationsBuilderCasesMotivation,
    annotationsBuilderCasesPdfBuiltSpan :: Value,
    annotationsBuilderCasesPdfBuiltBody :: Maybe Value,
    annotationsBuilderCasesPdfBuiltAnnotation :: Value
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesPdfBuilt where parseJSON = withObject "AnnotationsBuilderCasesPdfBuilt" (\fields -> AnnotationsBuilderCasesPdfBuilt <$> (fields .: "why") <*> (fields .: "anchored") <*> (fields .: "resourceId") <*> (fields .: "generator") <*> (fields .: "motivation") <*> (fields .: "span") <*> optional fields "body" <*> (fields .: "annotation") <* onlyMembers ["why", "anchored", "resourceId", "generator", "motivation", "span", "body", "annotation"] fields)

instance ToJSON AnnotationsBuilderCasesPdfBuilt where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsBuilderCasesPdfBuiltWhy value))], [("anchored", toJSON (annotationsBuilderCasesPdfBuiltAnchored value))], [("resourceId", toJSON (annotationsBuilderCasesPdfBuiltResourceId value))], [("generator", toJSON (annotationsBuilderCasesPdfBuiltGenerator value))], [("motivation", toJSON (annotationsBuilderCasesPdfBuiltMotivation value))], [("span", toJSON (annotationsBuilderCasesPdfBuiltSpan value))], optionalPair "body" (annotationsBuilderCasesPdfBuiltBody value), [("annotation", toJSON (annotationsBuilderCasesPdfBuiltAnnotation value))]]))

data AnnotationsBuilderCasesPdfRefused = AnnotationsBuilderCasesPdfRefused
  { annotationsBuilderCasesPdfRefusedWhy :: Text,
    annotationsBuilderCasesPdfRefusedAnchored :: Value,
    annotationsBuilderCasesPdfRefusedResourceId :: Text,
    annotationsBuilderCasesPdfRefusedGenerator :: AnnotationsBuilderCasesGenerator,
    annotationsBuilderCasesPdfRefusedMotivation :: AnnotationsBuilderCasesMotivation,
    annotationsBuilderCasesPdfRefusedSpan :: AnnotationsBuilderCasesSpan,
    annotationsBuilderCasesPdfRefusedBody :: Maybe Value,
    annotationsBuilderCasesPdfRefusedRefused :: Text
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesPdfRefused where parseJSON = withObject "AnnotationsBuilderCasesPdfRefused" (\fields -> AnnotationsBuilderCasesPdfRefused <$> (fields .: "why") <*> (fields .: "anchored") <*> (fields .: "resourceId") <*> (fields .: "generator") <*> (fields .: "motivation") <*> (fields .: "span") <*> optional fields "body" <*> (fields .: "refused") <* onlyMembers ["why", "anchored", "resourceId", "generator", "motivation", "span", "body", "refused"] fields)

instance ToJSON AnnotationsBuilderCasesPdfRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsBuilderCasesPdfRefusedWhy value))], [("anchored", toJSON (annotationsBuilderCasesPdfRefusedAnchored value))], [("resourceId", toJSON (annotationsBuilderCasesPdfRefusedResourceId value))], [("generator", toJSON (annotationsBuilderCasesPdfRefusedGenerator value))], [("motivation", toJSON (annotationsBuilderCasesPdfRefusedMotivation value))], [("span", toJSON (annotationsBuilderCasesPdfRefusedSpan value))], optionalPair "body" (annotationsBuilderCasesPdfRefusedBody value), [("refused", toJSON (annotationsBuilderCasesPdfRefusedRefused value))]]))

data AnnotationsBuilderCasesCasesItem = AnnotationsBuilderCasesCasesItemTextBuilt AnnotationsBuilderCasesTextBuilt | AnnotationsBuilderCasesCasesItemTextRefused AnnotationsBuilderCasesTextRefused | AnnotationsBuilderCasesCasesItemPdfBuilt AnnotationsBuilderCasesPdfBuilt | AnnotationsBuilderCasesCasesItemPdfRefused AnnotationsBuilderCasesPdfRefused deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesCasesItem where parseJSON = \value -> readMember "AnnotationsBuilderCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "text", "resourceId", "generator", "motivation", "span", "annotation"], signatureAllowed = Just ["why", "text", "resourceId", "generator", "motivation", "span", "body", "annotation"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsBuilderCasesCasesItemTextBuilt <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "text", "resourceId", "generator", "motivation", "span", "refused"], signatureAllowed = Just ["why", "text", "resourceId", "generator", "motivation", "span", "body", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsBuilderCasesCasesItemTextRefused <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "anchored", "resourceId", "generator", "motivation", "span", "annotation"], signatureAllowed = Just ["why", "anchored", "resourceId", "generator", "motivation", "span", "body", "annotation"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsBuilderCasesCasesItemPdfBuilt <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "anchored", "resourceId", "generator", "motivation", "span", "refused"], signatureAllowed = Just ["why", "anchored", "resourceId", "generator", "motivation", "span", "body", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsBuilderCasesCasesItemPdfRefused <$> parseJSON value)] value

instance ToJSON AnnotationsBuilderCasesCasesItem where
  toJSON (AnnotationsBuilderCasesCasesItemTextBuilt value) = toJSON value
  toJSON (AnnotationsBuilderCasesCasesItemTextRefused value) = toJSON value
  toJSON (AnnotationsBuilderCasesCasesItemPdfBuilt value) = toJSON value
  toJSON (AnnotationsBuilderCasesCasesItemPdfRefused value) = toJSON value

data AnnotationsBuilderCasesResourcesItem = AnnotationsBuilderCasesResourcesItem
  { annotationsBuilderCasesResourcesItemWhy :: Text,
    annotationsBuilderCasesResourcesItemResourceId :: Text,
    annotationsBuilderCasesResourcesItemMotivation :: AnnotationsBuilderCasesMotivation,
    annotationsBuilderCasesResourcesItemGenerator :: Maybe AnnotationsBuilderCasesGenerator,
    annotationsBuilderCasesResourcesItemBody :: Maybe Value,
    annotationsBuilderCasesResourcesItemAnnotation :: Value
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesResourcesItem where parseJSON = withObject "AnnotationsBuilderCasesResourcesItem" (\fields -> AnnotationsBuilderCasesResourcesItem <$> (fields .: "why") <*> (fields .: "resourceId") <*> (fields .: "motivation") <*> optional fields "generator" <*> optional fields "body" <*> (fields .: "annotation") <* onlyMembers ["why", "resourceId", "motivation", "generator", "body", "annotation"] fields)

instance ToJSON AnnotationsBuilderCasesResourcesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsBuilderCasesResourcesItemWhy value))], [("resourceId", toJSON (annotationsBuilderCasesResourcesItemResourceId value))], [("motivation", toJSON (annotationsBuilderCasesResourcesItemMotivation value))], optionalPair "generator" (annotationsBuilderCasesResourcesItemGenerator value), optionalPair "body" (annotationsBuilderCasesResourcesItemBody value), [("annotation", toJSON (annotationsBuilderCasesResourcesItemAnnotation value))]]))

data AnnotationsBuilderCasesTable = AnnotationsBuilderCasesTable
  { annotationsBuilderCasesTableComment :: Text,
    annotationsBuilderCasesTableUnstated :: AnnotationsBuilderCasesUnstated,
    annotationsBuilderCasesTableBuilders :: [Text],
    annotationsBuilderCasesTableCases :: [AnnotationsBuilderCasesCasesItem],
    annotationsBuilderCasesTableResources :: [AnnotationsBuilderCasesResourcesItem]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsBuilderCasesTable where parseJSON = withObject "AnnotationsBuilderCasesTable" (\fields -> AnnotationsBuilderCasesTable <$> (fields .: "$comment") <*> (fields .: "unstated") <*> (fields .: "builders") <*> (fields .: "cases") <*> (fields .: "resources") <* onlyMembers ["$comment", "unstated", "builders", "cases", "resources"] fields)

instance ToJSON AnnotationsBuilderCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (annotationsBuilderCasesTableComment value))], [("unstated", toJSON (annotationsBuilderCasesTableUnstated value))], [("builders", toJSON (annotationsBuilderCasesTableBuilders value))], [("cases", toJSON (annotationsBuilderCasesTableCases value))], [("resources", toJSON (annotationsBuilderCasesTableResources value))]]))

data AnnotationsIdCasesMotivation = AnnotationsIdCasesMotivationAssessing | AnnotationsIdCasesMotivationCommenting | AnnotationsIdCasesMotivationHighlighting | AnnotationsIdCasesMotivationLinking | AnnotationsIdCasesMotivationTagging deriving (Eq, Show)

instance FromJSON AnnotationsIdCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure AnnotationsIdCasesMotivationAssessing else if value == String "commenting" then pure AnnotationsIdCasesMotivationCommenting else if value == String "highlighting" then pure AnnotationsIdCasesMotivationHighlighting else if value == String "linking" then pure AnnotationsIdCasesMotivationLinking else if value == String "tagging" then pure AnnotationsIdCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON AnnotationsIdCasesMotivation where
  toJSON AnnotationsIdCasesMotivationAssessing = String "assessing"
  toJSON AnnotationsIdCasesMotivationCommenting = String "commenting"
  toJSON AnnotationsIdCasesMotivationHighlighting = String "highlighting"
  toJSON AnnotationsIdCasesMotivationLinking = String "linking"
  toJSON AnnotationsIdCasesMotivationTagging = String "tagging"

annotationsIdCasesMotivationText :: AnnotationsIdCasesMotivation -> Text
annotationsIdCasesMotivationText AnnotationsIdCasesMotivationAssessing = "assessing"
annotationsIdCasesMotivationText AnnotationsIdCasesMotivationCommenting = "commenting"
annotationsIdCasesMotivationText AnnotationsIdCasesMotivationHighlighting = "highlighting"
annotationsIdCasesMotivationText AnnotationsIdCasesMotivationLinking = "linking"
annotationsIdCasesMotivationText AnnotationsIdCasesMotivationTagging = "tagging"

data AnnotationsIdCasesDerived = AnnotationsIdCasesDerived
  { annotationsIdCasesDerivedWhy :: Text,
    annotationsIdCasesDerivedResourceId :: Text,
    annotationsIdCasesDerivedMotivation :: AnnotationsIdCasesMotivation,
    annotationsIdCasesDerivedAnchor :: Text,
    annotationsIdCasesDerivedBody :: Maybe Value,
    annotationsIdCasesDerivedId :: Text
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsIdCasesDerived where parseJSON = withObject "AnnotationsIdCasesDerived" (\fields -> AnnotationsIdCasesDerived <$> (fields .: "why") <*> (fields .: "resourceId") <*> (fields .: "motivation") <*> (fields .: "anchor") <*> optional fields "body" <*> (fields .: "id") <* onlyMembers ["why", "resourceId", "motivation", "anchor", "body", "id"] fields)

instance ToJSON AnnotationsIdCasesDerived where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsIdCasesDerivedWhy value))], [("resourceId", toJSON (annotationsIdCasesDerivedResourceId value))], [("motivation", toJSON (annotationsIdCasesDerivedMotivation value))], [("anchor", toJSON (annotationsIdCasesDerivedAnchor value))], optionalPair "body" (annotationsIdCasesDerivedBody value), [("id", toJSON (annotationsIdCasesDerivedId value))]]))

data AnnotationsIdCasesRefused = AnnotationsIdCasesRefused
  { annotationsIdCasesRefusedWhy :: Text,
    annotationsIdCasesRefusedResourceId :: Text,
    annotationsIdCasesRefusedMotivation :: AnnotationsIdCasesMotivation,
    annotationsIdCasesRefusedAnchor :: Text,
    annotationsIdCasesRefusedBody :: Value
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsIdCasesRefused where parseJSON = withObject "AnnotationsIdCasesRefused" (\fields -> AnnotationsIdCasesRefused <$> (fields .: "why") <*> (fields .: "resourceId") <*> (fields .: "motivation") <*> (fields .: "anchor") <*> (fields .: "body") <* constant fields "refused" (Bool True) <* onlyMembers ["why", "resourceId", "motivation", "anchor", "body", "refused"] fields)

instance ToJSON AnnotationsIdCasesRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsIdCasesRefusedWhy value))], [("resourceId", toJSON (annotationsIdCasesRefusedResourceId value))], [("motivation", toJSON (annotationsIdCasesRefusedMotivation value))], [("anchor", toJSON (annotationsIdCasesRefusedAnchor value))], [("body", toJSON (annotationsIdCasesRefusedBody value))], [("refused", Bool True)]]))

annotationsIdCasesRefusedRefused :: AnnotationsIdCasesRefused -> Bool
annotationsIdCasesRefusedRefused _ = True

data AnnotationsIdCasesCasesItem = AnnotationsIdCasesCasesItemDerived AnnotationsIdCasesDerived | AnnotationsIdCasesCasesItemRefused AnnotationsIdCasesRefused deriving (Eq, Show)

instance FromJSON AnnotationsIdCasesCasesItem where parseJSON = \value -> readMember "AnnotationsIdCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "resourceId", "motivation", "anchor", "id"], signatureAllowed = Just ["why", "resourceId", "motivation", "anchor", "body", "id"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsIdCasesCasesItemDerived <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "resourceId", "motivation", "anchor", "body", "refused"], signatureAllowed = Just ["why", "resourceId", "motivation", "anchor", "body", "refused"], signatureFixed = [("refused", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsIdCasesCasesItemRefused <$> parseJSON value)] value

instance ToJSON AnnotationsIdCasesCasesItem where
  toJSON (AnnotationsIdCasesCasesItemDerived value) = toJSON value
  toJSON (AnnotationsIdCasesCasesItemRefused value) = toJSON value

data AnnotationsIdCasesTable = AnnotationsIdCasesTable
  { annotationsIdCasesTableComment :: Text,
    annotationsIdCasesTableCases :: [AnnotationsIdCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsIdCasesTable where parseJSON = withObject "AnnotationsIdCasesTable" (\fields -> AnnotationsIdCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON AnnotationsIdCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (annotationsIdCasesTableComment value))], [("cases", toJSON (annotationsIdCasesTableCases value))]]))

data AnnotationsPdfLocateCasesSpan = AnnotationsPdfLocateCasesSpan
  { annotationsPdfLocateCasesSpanStart :: Integer,
    annotationsPdfLocateCasesSpanEnd :: Integer
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsPdfLocateCasesSpan where parseJSON = withObject "AnnotationsPdfLocateCasesSpan" (\fields -> AnnotationsPdfLocateCasesSpan <$> (fields .: "start") <*> (fields .: "end") <* onlyMembers ["start", "end"] fields)

instance ToJSON AnnotationsPdfLocateCasesSpan where toJSON value = Object (KM.fromList (concat [[("start", toJSON (annotationsPdfLocateCasesSpanStart value))], [("end", toJSON (annotationsPdfLocateCasesSpanEnd value))]]))

data AnnotationsPdfLocateCasesPdfCoordinate = AnnotationsPdfLocateCasesPdfCoordinate
  { annotationsPdfLocateCasesPdfCoordinatePage :: Integer,
    annotationsPdfLocateCasesPdfCoordinateX :: Scientific,
    annotationsPdfLocateCasesPdfCoordinateY :: Scientific,
    annotationsPdfLocateCasesPdfCoordinateWidth :: Scientific,
    annotationsPdfLocateCasesPdfCoordinateHeight :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsPdfLocateCasesPdfCoordinate where parseJSON = withObject "AnnotationsPdfLocateCasesPdfCoordinate" (\fields -> AnnotationsPdfLocateCasesPdfCoordinate <$> (fields .: "page") <*> (fields .: "x") <*> (fields .: "y") <*> (fields .: "width") <*> (fields .: "height") <* onlyMembers ["page", "x", "y", "width", "height"] fields)

instance ToJSON AnnotationsPdfLocateCasesPdfCoordinate where toJSON value = Object (KM.fromList (concat [[("page", toJSON (annotationsPdfLocateCasesPdfCoordinatePage value))], [("x", toJSON (annotationsPdfLocateCasesPdfCoordinateX value))], [("y", toJSON (annotationsPdfLocateCasesPdfCoordinateY value))], [("width", toJSON (annotationsPdfLocateCasesPdfCoordinateWidth value))], [("height", toJSON (annotationsPdfLocateCasesPdfCoordinateHeight value))]]))

data AnnotationsPdfLocateCasesCasesItem = AnnotationsPdfLocateCasesCasesItem
  { annotationsPdfLocateCasesCasesItemWhy :: Text,
    annotationsPdfLocateCasesCasesItemAnchored :: Value,
    annotationsPdfLocateCasesCasesItemSpan :: AnnotationsPdfLocateCasesSpan,
    annotationsPdfLocateCasesCasesItemOverlapping :: [Value],
    annotationsPdfLocateCasesCasesItemRects :: [AnnotationsPdfLocateCasesPdfCoordinate],
    annotationsPdfLocateCasesCasesItemFragments :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsPdfLocateCasesCasesItem where parseJSON = withObject "AnnotationsPdfLocateCasesCasesItem" (\fields -> AnnotationsPdfLocateCasesCasesItem <$> (fields .: "why") <*> (fields .: "anchored") <*> (fields .: "span") <*> (fields .: "overlapping") <*> (fields .: "rects") <*> (fields .: "fragments") <* onlyMembers ["why", "anchored", "span", "overlapping", "rects", "fragments"] fields)

instance ToJSON AnnotationsPdfLocateCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsPdfLocateCasesCasesItemWhy value))], [("anchored", toJSON (annotationsPdfLocateCasesCasesItemAnchored value))], [("span", toJSON (annotationsPdfLocateCasesCasesItemSpan value))], [("overlapping", toJSON (annotationsPdfLocateCasesCasesItemOverlapping value))], [("rects", toJSON (annotationsPdfLocateCasesCasesItemRects value))], [("fragments", toJSON (annotationsPdfLocateCasesCasesItemFragments value))]]))

data AnnotationsPdfLocateCasesClaimsItem = AnnotationsPdfLocateCasesClaimsItem
  { annotationsPdfLocateCasesClaimsItemWhy :: Text,
    annotationsPdfLocateCasesClaimsItemText :: Text,
    annotationsPdfLocateCasesClaimsItemClaim :: Text,
    annotationsPdfLocateCasesClaimsItemSpans :: [AnnotationsPdfLocateCasesSpan]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsPdfLocateCasesClaimsItem where parseJSON = withObject "AnnotationsPdfLocateCasesClaimsItem" (\fields -> AnnotationsPdfLocateCasesClaimsItem <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "claim") <*> (fields .: "spans") <* onlyMembers ["why", "text", "claim", "spans"] fields)

instance ToJSON AnnotationsPdfLocateCasesClaimsItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsPdfLocateCasesClaimsItemWhy value))], [("text", toJSON (annotationsPdfLocateCasesClaimsItemText value))], [("claim", toJSON (annotationsPdfLocateCasesClaimsItemClaim value))], [("spans", toJSON (annotationsPdfLocateCasesClaimsItemSpans value))]]))

data AnnotationsPdfLocateCasesLanded = AnnotationsPdfLocateCasesLanded
  { annotationsPdfLocateCasesLandedPage :: Integer,
    annotationsPdfLocateCasesLandedX :: Scientific,
    annotationsPdfLocateCasesLandedY :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsPdfLocateCasesLanded where parseJSON = withObject "AnnotationsPdfLocateCasesLanded" (\fields -> AnnotationsPdfLocateCasesLanded <$> (fields .: "page") <*> (fields .: "x") <*> (fields .: "y") <* onlyMembers ["page", "x", "y"] fields)

instance ToJSON AnnotationsPdfLocateCasesLanded where toJSON value = Object (KM.fromList (concat [[("page", toJSON (annotationsPdfLocateCasesLandedPage value))], [("x", toJSON (annotationsPdfLocateCasesLandedX value))], [("y", toJSON (annotationsPdfLocateCasesLandedY value))]]))

data AnnotationsPdfLocateCasesLandingItem = AnnotationsPdfLocateCasesLandingItem
  { annotationsPdfLocateCasesLandingItemWhy :: Text,
    annotationsPdfLocateCasesLandingItemText :: Text,
    annotationsPdfLocateCasesLandingItemItems :: [Value],
    annotationsPdfLocateCasesLandingItemClaim :: Text,
    annotationsPdfLocateCasesLandingItemLanded :: AnnotationsPdfLocateCasesLanded,
    annotationsPdfLocateCasesLandingItemSpan :: Maybe AnnotationsPdfLocateCasesSpan
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsPdfLocateCasesLandingItem where parseJSON = withObject "AnnotationsPdfLocateCasesLandingItem" (\fields -> AnnotationsPdfLocateCasesLandingItem <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "items") <*> (fields .: "claim") <*> (fields .: "landed") <*> (fields .: "span") <* onlyMembers ["why", "text", "items", "claim", "landed", "span"] fields)

instance ToJSON AnnotationsPdfLocateCasesLandingItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsPdfLocateCasesLandingItemWhy value))], [("text", toJSON (annotationsPdfLocateCasesLandingItemText value))], [("items", toJSON (annotationsPdfLocateCasesLandingItemItems value))], [("claim", toJSON (annotationsPdfLocateCasesLandingItemClaim value))], [("landed", toJSON (annotationsPdfLocateCasesLandingItemLanded value))], [("span", toJSON (annotationsPdfLocateCasesLandingItemSpan value))]]))

data AnnotationsPdfLocateCasesTable = AnnotationsPdfLocateCasesTable
  { annotationsPdfLocateCasesTableComment :: Text,
    annotationsPdfLocateCasesTableCases :: [AnnotationsPdfLocateCasesCasesItem],
    annotationsPdfLocateCasesTableClaims :: [AnnotationsPdfLocateCasesClaimsItem],
    annotationsPdfLocateCasesTableLanding :: [AnnotationsPdfLocateCasesLandingItem]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsPdfLocateCasesTable where parseJSON = withObject "AnnotationsPdfLocateCasesTable" (\fields -> AnnotationsPdfLocateCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <*> (fields .: "claims") <*> (fields .: "landing") <* onlyMembers ["$comment", "cases", "claims", "landing"] fields)

instance ToJSON AnnotationsPdfLocateCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (annotationsPdfLocateCasesTableComment value))], [("cases", toJSON (annotationsPdfLocateCasesTableCases value))], [("claims", toJSON (annotationsPdfLocateCasesTableClaims value))], [("landing", toJSON (annotationsPdfLocateCasesTableLanding value))]]))

data AnnotationsReaderCasesReads = AnnotationsReaderCasesReads
  { annotationsReaderCasesReadsBodySource :: Maybe Text,
    annotationsReaderCasesReadsIsBodyResolved :: Bool,
    annotationsReaderCasesReadsTargetSource :: Text,
    annotationsReaderCasesReadsTargetSelector :: Maybe Value,
    annotationsReaderCasesReadsIsHighlight :: Bool,
    annotationsReaderCasesReadsIsReference :: Bool,
    annotationsReaderCasesReadsIsAssessment :: Bool,
    annotationsReaderCasesReadsIsComment :: Bool,
    annotationsReaderCasesReadsIsTag :: Bool,
    annotationsReaderCasesReadsCommentText :: Maybe Text,
    annotationsReaderCasesReadsIsStubReference :: Bool,
    annotationsReaderCasesReadsIsResolvedReference :: Bool,
    annotationsReaderCasesReadsExactText :: Text,
    annotationsReaderCasesReadsAnnotationExactText :: Text,
    annotationsReaderCasesReadsTextQuoteSelector :: Maybe Value,
    annotationsReaderCasesReadsEntityTypes :: [Text],
    annotationsReaderCasesReadsTagCategory :: Maybe Text,
    annotationsReaderCasesReadsTagSchemaId :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsReaderCasesReads where parseJSON = withObject "AnnotationsReaderCasesReads" (\fields -> AnnotationsReaderCasesReads <$> (fields .: "bodySource") <*> (fields .: "isBodyResolved") <*> (fields .: "targetSource") <*> (fields .: "targetSelector") <*> (fields .: "isHighlight") <*> (fields .: "isReference") <*> (fields .: "isAssessment") <*> (fields .: "isComment") <*> (fields .: "isTag") <*> (fields .: "commentText") <*> (fields .: "isStubReference") <*> (fields .: "isResolvedReference") <*> (fields .: "exactText") <*> (fields .: "annotationExactText") <*> (fields .: "textQuoteSelector") <*> (fields .: "entityTypes") <*> (fields .: "tagCategory") <*> (fields .: "tagSchemaId") <* onlyMembers ["bodySource", "isBodyResolved", "targetSource", "targetSelector", "isHighlight", "isReference", "isAssessment", "isComment", "isTag", "commentText", "isStubReference", "isResolvedReference", "exactText", "annotationExactText", "textQuoteSelector", "entityTypes", "tagCategory", "tagSchemaId"] fields)

instance ToJSON AnnotationsReaderCasesReads where toJSON value = Object (KM.fromList (concat [[("bodySource", toJSON (annotationsReaderCasesReadsBodySource value))], [("isBodyResolved", toJSON (annotationsReaderCasesReadsIsBodyResolved value))], [("targetSource", toJSON (annotationsReaderCasesReadsTargetSource value))], [("targetSelector", toJSON (annotationsReaderCasesReadsTargetSelector value))], [("isHighlight", toJSON (annotationsReaderCasesReadsIsHighlight value))], [("isReference", toJSON (annotationsReaderCasesReadsIsReference value))], [("isAssessment", toJSON (annotationsReaderCasesReadsIsAssessment value))], [("isComment", toJSON (annotationsReaderCasesReadsIsComment value))], [("isTag", toJSON (annotationsReaderCasesReadsIsTag value))], [("commentText", toJSON (annotationsReaderCasesReadsCommentText value))], [("isStubReference", toJSON (annotationsReaderCasesReadsIsStubReference value))], [("isResolvedReference", toJSON (annotationsReaderCasesReadsIsResolvedReference value))], [("exactText", toJSON (annotationsReaderCasesReadsExactText value))], [("annotationExactText", toJSON (annotationsReaderCasesReadsAnnotationExactText value))], [("textQuoteSelector", toJSON (annotationsReaderCasesReadsTextQuoteSelector value))], [("entityTypes", toJSON (annotationsReaderCasesReadsEntityTypes value))], [("tagCategory", toJSON (annotationsReaderCasesReadsTagCategory value))], [("tagSchemaId", toJSON (annotationsReaderCasesReadsTagSchemaId value))]]))

data AnnotationsReaderCasesCasesItem = AnnotationsReaderCasesCasesItem
  { annotationsReaderCasesCasesItemWhy :: Text,
    annotationsReaderCasesCasesItemAnnotation :: Value,
    annotationsReaderCasesCasesItemReads :: AnnotationsReaderCasesReads
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsReaderCasesCasesItem where parseJSON = withObject "AnnotationsReaderCasesCasesItem" (\fields -> AnnotationsReaderCasesCasesItem <$> (fields .: "why") <*> (fields .: "annotation") <*> (fields .: "reads") <* onlyMembers ["why", "annotation", "reads"] fields)

instance ToJSON AnnotationsReaderCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsReaderCasesCasesItemWhy value))], [("annotation", toJSON (annotationsReaderCasesCasesItemAnnotation value))], [("reads", toJSON (annotationsReaderCasesCasesItemReads value))]]))

data AnnotationsReaderCasesTable = AnnotationsReaderCasesTable
  { annotationsReaderCasesTableComment :: Text,
    annotationsReaderCasesTableReaders :: [Text],
    annotationsReaderCasesTableCases :: [AnnotationsReaderCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsReaderCasesTable where parseJSON = withObject "AnnotationsReaderCasesTable" (\fields -> AnnotationsReaderCasesTable <$> (fields .: "$comment") <*> (fields .: "readers") <*> (fields .: "cases") <* onlyMembers ["$comment", "readers", "cases"] fields)

instance ToJSON AnnotationsReaderCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (annotationsReaderCasesTableComment value))], [("readers", toJSON (annotationsReaderCasesTableReaders value))], [("cases", toJSON (annotationsReaderCasesTableCases value))]]))

data AnnotationsReconcileCasesCasesItem = AnnotationsReconcileCasesCasesItem
  { annotationsReconcileCasesCasesItemWhy :: Text,
    annotationsReconcileCasesCasesItemText :: Text,
    annotationsReconcileCasesCasesItemQuoted :: Value,
    annotationsReconcileCasesCasesItemReconciled :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsReconcileCasesCasesItem where parseJSON = withObject "AnnotationsReconcileCasesCasesItem" (\fields -> AnnotationsReconcileCasesCasesItem <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "quoted") <*> (fields .: "reconciled") <* onlyMembers ["why", "text", "quoted", "reconciled"] fields)

instance ToJSON AnnotationsReconcileCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsReconcileCasesCasesItemWhy value))], [("text", toJSON (annotationsReconcileCasesCasesItemText value))], [("quoted", toJSON (annotationsReconcileCasesCasesItemQuoted value))], [("reconciled", toJSON (annotationsReconcileCasesCasesItemReconciled value))]]))

data AnnotationsReconcileCasesTable = AnnotationsReconcileCasesTable
  { annotationsReconcileCasesTableComment :: Text,
    annotationsReconcileCasesTableCases :: [AnnotationsReconcileCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsReconcileCasesTable where parseJSON = withObject "AnnotationsReconcileCasesTable" (\fields -> AnnotationsReconcileCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON AnnotationsReconcileCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (annotationsReconcileCasesTableComment value))], [("cases", toJSON (annotationsReconcileCasesTableCases value))]]))

data AnnotationsRegionCasesRect = AnnotationsRegionCasesRect
  { annotationsRegionCasesRectX :: Scientific,
    annotationsRegionCasesRectY :: Scientific,
    annotationsRegionCasesRectWidth :: Scientific,
    annotationsRegionCasesRectHeight :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesRect where parseJSON = withObject "AnnotationsRegionCasesRect" (\fields -> AnnotationsRegionCasesRect <$> (fields .: "x") <*> (fields .: "y") <*> (fields .: "width") <*> (fields .: "height") <* onlyMembers ["x", "y", "width", "height"] fields)

instance ToJSON AnnotationsRegionCasesRect where toJSON value = Object (KM.fromList (concat [[("x", toJSON (annotationsRegionCasesRectX value))], [("y", toJSON (annotationsRegionCasesRectY value))], [("width", toJSON (annotationsRegionCasesRectWidth value))], [("height", toJSON (annotationsRegionCasesRectHeight value))]]))

data AnnotationsRegionCasesCircle = AnnotationsRegionCasesCircle
  { annotationsRegionCasesCircleCx :: Scientific,
    annotationsRegionCasesCircleCy :: Scientific,
    annotationsRegionCasesCircleR :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesCircle where parseJSON = withObject "AnnotationsRegionCasesCircle" (\fields -> AnnotationsRegionCasesCircle <$> (fields .: "cx") <*> (fields .: "cy") <*> (fields .: "r") <* onlyMembers ["cx", "cy", "r"] fields)

instance ToJSON AnnotationsRegionCasesCircle where toJSON value = Object (KM.fromList (concat [[("cx", toJSON (annotationsRegionCasesCircleCx value))], [("cy", toJSON (annotationsRegionCasesCircleCy value))], [("r", toJSON (annotationsRegionCasesCircleR value))]]))

data AnnotationsRegionCasesPointsItem = AnnotationsRegionCasesPointsItem
  { annotationsRegionCasesPointsItemX :: Scientific,
    annotationsRegionCasesPointsItemY :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesPointsItem where parseJSON = withObject "AnnotationsRegionCasesPointsItem" (\fields -> AnnotationsRegionCasesPointsItem <$> (fields .: "x") <*> (fields .: "y") <* onlyMembers ["x", "y"] fields)

instance ToJSON AnnotationsRegionCasesPointsItem where toJSON value = Object (KM.fromList (concat [[("x", toJSON (annotationsRegionCasesPointsItemX value))], [("y", toJSON (annotationsRegionCasesPointsItemY value))]]))

data AnnotationsRegionCasesPolygon = AnnotationsRegionCasesPolygon
  { annotationsRegionCasesPolygonPoints :: [AnnotationsRegionCasesPointsItem]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesPolygon where parseJSON = withObject "AnnotationsRegionCasesPolygon" (\fields -> AnnotationsRegionCasesPolygon <$> (fields .: "points") <* onlyMembers ["points"] fields)

instance ToJSON AnnotationsRegionCasesPolygon where toJSON value = Object (KM.fromList (concat [[("points", toJSON (annotationsRegionCasesPolygonPoints value))]]))

data AnnotationsRegionCasesShape = AnnotationsRegionCasesShapeRect AnnotationsRegionCasesRect | AnnotationsRegionCasesShapeCircle AnnotationsRegionCasesCircle | AnnotationsRegionCasesShapePolygon AnnotationsRegionCasesPolygon deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesShape where parseJSON = \value -> readMember "AnnotationsRegionCasesShape" [([Signature {signatureKind = ObjectKind, signatureRequired = ["x", "y", "width", "height"], signatureAllowed = Just ["x", "y", "width", "height"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsRegionCasesShapeRect <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["cx", "cy", "r"], signatureAllowed = Just ["cx", "cy", "r"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsRegionCasesShapeCircle <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["points"], signatureAllowed = Just ["points"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], AnnotationsRegionCasesShapePolygon <$> parseJSON value)] value

instance ToJSON AnnotationsRegionCasesShape where
  toJSON (AnnotationsRegionCasesShapeRect value) = toJSON value
  toJSON (AnnotationsRegionCasesShapeCircle value) = toJSON value
  toJSON (AnnotationsRegionCasesShapePolygon value) = toJSON value

data AnnotationsRegionCasesShapesItem = AnnotationsRegionCasesShapesItem
  { annotationsRegionCasesShapesItemWhy :: Text,
    annotationsRegionCasesShapesItemSvg :: Text,
    annotationsRegionCasesShapesItemShape :: Maybe AnnotationsRegionCasesShape
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesShapesItem where parseJSON = withObject "AnnotationsRegionCasesShapesItem" (\fields -> AnnotationsRegionCasesShapesItem <$> (fields .: "why") <*> (fields .: "svg") <*> (fields .: "shape") <* onlyMembers ["why", "svg", "shape"] fields)

instance ToJSON AnnotationsRegionCasesShapesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsRegionCasesShapesItemWhy value))], [("svg", toJSON (annotationsRegionCasesShapesItemSvg value))], [("shape", toJSON (annotationsRegionCasesShapesItemShape value))]]))

data AnnotationsRegionCasesWrittenItem = AnnotationsRegionCasesWrittenItem
  { annotationsRegionCasesWrittenItemWhy :: Text,
    annotationsRegionCasesWrittenItemShape :: AnnotationsRegionCasesShape,
    annotationsRegionCasesWrittenItemSvg :: Text
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesWrittenItem where parseJSON = withObject "AnnotationsRegionCasesWrittenItem" (\fields -> AnnotationsRegionCasesWrittenItem <$> (fields .: "why") <*> (fields .: "shape") <*> (fields .: "svg") <* onlyMembers ["why", "shape", "svg"] fields)

instance ToJSON AnnotationsRegionCasesWrittenItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsRegionCasesWrittenItemWhy value))], [("shape", toJSON (annotationsRegionCasesWrittenItemShape value))], [("svg", toJSON (annotationsRegionCasesWrittenItemSvg value))]]))

data AnnotationsRegionCasesPdfCoordinate = AnnotationsRegionCasesPdfCoordinate
  { annotationsRegionCasesPdfCoordinatePage :: Integer,
    annotationsRegionCasesPdfCoordinateX :: Scientific,
    annotationsRegionCasesPdfCoordinateY :: Scientific,
    annotationsRegionCasesPdfCoordinateWidth :: Scientific,
    annotationsRegionCasesPdfCoordinateHeight :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesPdfCoordinate where parseJSON = withObject "AnnotationsRegionCasesPdfCoordinate" (\fields -> AnnotationsRegionCasesPdfCoordinate <$> (fields .: "page") <*> (fields .: "x") <*> (fields .: "y") <*> (fields .: "width") <*> (fields .: "height") <* onlyMembers ["page", "x", "y", "width", "height"] fields)

instance ToJSON AnnotationsRegionCasesPdfCoordinate where toJSON value = Object (KM.fromList (concat [[("page", toJSON (annotationsRegionCasesPdfCoordinatePage value))], [("x", toJSON (annotationsRegionCasesPdfCoordinateX value))], [("y", toJSON (annotationsRegionCasesPdfCoordinateY value))], [("width", toJSON (annotationsRegionCasesPdfCoordinateWidth value))], [("height", toJSON (annotationsRegionCasesPdfCoordinateHeight value))]]))

data AnnotationsRegionCasesFragmentsItem = AnnotationsRegionCasesFragmentsItem
  { annotationsRegionCasesFragmentsItemWhy :: Text,
    annotationsRegionCasesFragmentsItemFragment :: Text,
    annotationsRegionCasesFragmentsItemRegion :: Maybe AnnotationsRegionCasesPdfCoordinate
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesFragmentsItem where parseJSON = withObject "AnnotationsRegionCasesFragmentsItem" (\fields -> AnnotationsRegionCasesFragmentsItem <$> (fields .: "why") <*> (fields .: "fragment") <*> (fields .: "region") <* onlyMembers ["why", "fragment", "region"] fields)

instance ToJSON AnnotationsRegionCasesFragmentsItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (annotationsRegionCasesFragmentsItemWhy value))], [("fragment", toJSON (annotationsRegionCasesFragmentsItemFragment value))], [("region", toJSON (annotationsRegionCasesFragmentsItemRegion value))]]))

data AnnotationsRegionCasesTable = AnnotationsRegionCasesTable
  { annotationsRegionCasesTableComment :: Text,
    annotationsRegionCasesTableShapes :: [AnnotationsRegionCasesShapesItem],
    annotationsRegionCasesTableWritten :: [AnnotationsRegionCasesWrittenItem],
    annotationsRegionCasesTableFragments :: [AnnotationsRegionCasesFragmentsItem]
  }
  deriving (Eq, Show)

instance FromJSON AnnotationsRegionCasesTable where parseJSON = withObject "AnnotationsRegionCasesTable" (\fields -> AnnotationsRegionCasesTable <$> (fields .: "$comment") <*> (fields .: "shapes") <*> (fields .: "written") <*> (fields .: "fragments") <* onlyMembers ["$comment", "shapes", "written", "fragments"] fields)

instance ToJSON AnnotationsRegionCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (annotationsRegionCasesTableComment value))], [("shapes", toJSON (annotationsRegionCasesTableShapes value))], [("written", toJSON (annotationsRegionCasesTableWritten value))], [("fragments", toJSON (annotationsRegionCasesTableFragments value))]]))

data ArchivistShardCasesCasesItem = ArchivistShardCasesCasesItem
  { archivistShardCasesCasesItemWhy :: Text,
    archivistShardCasesCasesItemKey :: Text,
    archivistShardCasesCasesItemShard :: Text
  }
  deriving (Eq, Show)

instance FromJSON ArchivistShardCasesCasesItem where parseJSON = withObject "ArchivistShardCasesCasesItem" (\fields -> ArchivistShardCasesCasesItem <$> (fields .: "why") <*> (fields .: "key") <*> (fields .: "shard") <* onlyMembers ["why", "key", "shard"] fields)

instance ToJSON ArchivistShardCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (archivistShardCasesCasesItemWhy value))], [("key", toJSON (archivistShardCasesCasesItemKey value))], [("shard", toJSON (archivistShardCasesCasesItemShard value))]]))

data ArchivistShardCasesTable = ArchivistShardCasesTable
  { archivistShardCasesTableComment :: Text,
    archivistShardCasesTableCases :: [ArchivistShardCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON ArchivistShardCasesTable where parseJSON = withObject "ArchivistShardCasesTable" (\fields -> ArchivistShardCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON ArchivistShardCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (archivistShardCasesTableComment value))], [("cases", toJSON (archivistShardCasesTableCases value))]]))

data BusAnswerCasesOperationName = BusAnswerCasesOperationNameBindUpdateBody | BusAnswerCasesOperationNameBrowseResourceRequested | BusAnswerCasesOperationNameBrowseResourcesRequested | BusAnswerCasesOperationNameBrowseAnnotationRequested | BusAnswerCasesOperationNameBrowseAnnotationHistoryRequested | BusAnswerCasesOperationNameBrowseEventsRequested | BusAnswerCasesOperationNameBrowseEntityTypesRequested | BusAnswerCasesOperationNameBrowseTagSchemasRequested | BusAnswerCasesOperationNameBrowseEnginesRequested | BusAnswerCasesOperationNameBrowseProfilesRequested | BusAnswerCasesOperationNameBrowseKbRequested | BusAnswerCasesOperationNameBrowseDirectoryRequested | BusAnswerCasesOperationNameFrameAddEntityType | BusAnswerCasesOperationNameFrameAddTagSchema | BusAnswerCasesOperationNameGatherRequested | BusAnswerCasesOperationNameGatherResourceRequested | BusAnswerCasesOperationNameGatherSummaryRequested | BusAnswerCasesOperationNameGatherReferencedByRequested | BusAnswerCasesOperationNameGatherLimitsRequested | BusAnswerCasesOperationNameJobCreate | BusAnswerCasesOperationNameJobStatusRequested | BusAnswerCasesOperationNameJobLimitsRequested | BusAnswerCasesOperationNameJobCancelRequested | BusAnswerCasesOperationNameJobClaim | BusAnswerCasesOperationNameMarkCreateRequest | BusAnswerCasesOperationNameMarkCommit | BusAnswerCasesOperationNameMarkDelete | BusAnswerCasesOperationNameMarkArchive | BusAnswerCasesOperationNameMarkUnarchive | BusAnswerCasesOperationNameMarkUpdateEntityTypes | BusAnswerCasesOperationNameMatchSearchRequested | BusAnswerCasesOperationNameMatchResourcesRequested | BusAnswerCasesOperationNameMatchLimitsRequested | BusAnswerCasesOperationNameWeaveRebuild | BusAnswerCasesOperationNameSmeltRebuildAnchors | BusAnswerCasesOperationNameYieldCreate | BusAnswerCasesOperationNameYieldClonePersist | BusAnswerCasesOperationNameYieldUpdate | BusAnswerCasesOperationNameYieldCloneCreate | BusAnswerCasesOperationNameYieldCloneResourceRequested | BusAnswerCasesOperationNameYieldCloneTokenRequested deriving (Eq, Show)

instance FromJSON BusAnswerCasesOperationName where parseJSON = \value -> if value == String "bind:update-body" then pure BusAnswerCasesOperationNameBindUpdateBody else if value == String "browse:resource-requested" then pure BusAnswerCasesOperationNameBrowseResourceRequested else if value == String "browse:resources-requested" then pure BusAnswerCasesOperationNameBrowseResourcesRequested else if value == String "browse:annotation-requested" then pure BusAnswerCasesOperationNameBrowseAnnotationRequested else if value == String "browse:annotation-history-requested" then pure BusAnswerCasesOperationNameBrowseAnnotationHistoryRequested else if value == String "browse:events-requested" then pure BusAnswerCasesOperationNameBrowseEventsRequested else if value == String "browse:entity-types-requested" then pure BusAnswerCasesOperationNameBrowseEntityTypesRequested else if value == String "browse:tag-schemas-requested" then pure BusAnswerCasesOperationNameBrowseTagSchemasRequested else if value == String "browse:engines-requested" then pure BusAnswerCasesOperationNameBrowseEnginesRequested else if value == String "browse:profiles-requested" then pure BusAnswerCasesOperationNameBrowseProfilesRequested else if value == String "browse:kb-requested" then pure BusAnswerCasesOperationNameBrowseKbRequested else if value == String "browse:directory-requested" then pure BusAnswerCasesOperationNameBrowseDirectoryRequested else if value == String "frame:add-entity-type" then pure BusAnswerCasesOperationNameFrameAddEntityType else if value == String "frame:add-tag-schema" then pure BusAnswerCasesOperationNameFrameAddTagSchema else if value == String "gather:requested" then pure BusAnswerCasesOperationNameGatherRequested else if value == String "gather:resource-requested" then pure BusAnswerCasesOperationNameGatherResourceRequested else if value == String "gather:summary-requested" then pure BusAnswerCasesOperationNameGatherSummaryRequested else if value == String "gather:referenced-by-requested" then pure BusAnswerCasesOperationNameGatherReferencedByRequested else if value == String "gather:limits-requested" then pure BusAnswerCasesOperationNameGatherLimitsRequested else if value == String "job:create" then pure BusAnswerCasesOperationNameJobCreate else if value == String "job:status-requested" then pure BusAnswerCasesOperationNameJobStatusRequested else if value == String "job:limits-requested" then pure BusAnswerCasesOperationNameJobLimitsRequested else if value == String "job:cancel-requested" then pure BusAnswerCasesOperationNameJobCancelRequested else if value == String "job:claim" then pure BusAnswerCasesOperationNameJobClaim else if value == String "mark:create-request" then pure BusAnswerCasesOperationNameMarkCreateRequest else if value == String "mark:commit" then pure BusAnswerCasesOperationNameMarkCommit else if value == String "mark:delete" then pure BusAnswerCasesOperationNameMarkDelete else if value == String "mark:archive" then pure BusAnswerCasesOperationNameMarkArchive else if value == String "mark:unarchive" then pure BusAnswerCasesOperationNameMarkUnarchive else if value == String "mark:update-entity-types" then pure BusAnswerCasesOperationNameMarkUpdateEntityTypes else if value == String "match:search-requested" then pure BusAnswerCasesOperationNameMatchSearchRequested else if value == String "match:resources-requested" then pure BusAnswerCasesOperationNameMatchResourcesRequested else if value == String "match:limits-requested" then pure BusAnswerCasesOperationNameMatchLimitsRequested else if value == String "weave:rebuild" then pure BusAnswerCasesOperationNameWeaveRebuild else if value == String "smelt:rebuild-anchors" then pure BusAnswerCasesOperationNameSmeltRebuildAnchors else if value == String "yield:create" then pure BusAnswerCasesOperationNameYieldCreate else if value == String "yield:clone-persist" then pure BusAnswerCasesOperationNameYieldClonePersist else if value == String "yield:update" then pure BusAnswerCasesOperationNameYieldUpdate else if value == String "yield:clone-create" then pure BusAnswerCasesOperationNameYieldCloneCreate else if value == String "yield:clone-resource-requested" then pure BusAnswerCasesOperationNameYieldCloneResourceRequested else if value == String "yield:clone-token-requested" then pure BusAnswerCasesOperationNameYieldCloneTokenRequested else fail "unknown enumeration member"

instance ToJSON BusAnswerCasesOperationName where
  toJSON BusAnswerCasesOperationNameBindUpdateBody = String "bind:update-body"
  toJSON BusAnswerCasesOperationNameBrowseResourceRequested = String "browse:resource-requested"
  toJSON BusAnswerCasesOperationNameBrowseResourcesRequested = String "browse:resources-requested"
  toJSON BusAnswerCasesOperationNameBrowseAnnotationRequested = String "browse:annotation-requested"
  toJSON BusAnswerCasesOperationNameBrowseAnnotationHistoryRequested = String "browse:annotation-history-requested"
  toJSON BusAnswerCasesOperationNameBrowseEventsRequested = String "browse:events-requested"
  toJSON BusAnswerCasesOperationNameBrowseEntityTypesRequested = String "browse:entity-types-requested"
  toJSON BusAnswerCasesOperationNameBrowseTagSchemasRequested = String "browse:tag-schemas-requested"
  toJSON BusAnswerCasesOperationNameBrowseEnginesRequested = String "browse:engines-requested"
  toJSON BusAnswerCasesOperationNameBrowseProfilesRequested = String "browse:profiles-requested"
  toJSON BusAnswerCasesOperationNameBrowseKbRequested = String "browse:kb-requested"
  toJSON BusAnswerCasesOperationNameBrowseDirectoryRequested = String "browse:directory-requested"
  toJSON BusAnswerCasesOperationNameFrameAddEntityType = String "frame:add-entity-type"
  toJSON BusAnswerCasesOperationNameFrameAddTagSchema = String "frame:add-tag-schema"
  toJSON BusAnswerCasesOperationNameGatherRequested = String "gather:requested"
  toJSON BusAnswerCasesOperationNameGatherResourceRequested = String "gather:resource-requested"
  toJSON BusAnswerCasesOperationNameGatherSummaryRequested = String "gather:summary-requested"
  toJSON BusAnswerCasesOperationNameGatherReferencedByRequested = String "gather:referenced-by-requested"
  toJSON BusAnswerCasesOperationNameGatherLimitsRequested = String "gather:limits-requested"
  toJSON BusAnswerCasesOperationNameJobCreate = String "job:create"
  toJSON BusAnswerCasesOperationNameJobStatusRequested = String "job:status-requested"
  toJSON BusAnswerCasesOperationNameJobLimitsRequested = String "job:limits-requested"
  toJSON BusAnswerCasesOperationNameJobCancelRequested = String "job:cancel-requested"
  toJSON BusAnswerCasesOperationNameJobClaim = String "job:claim"
  toJSON BusAnswerCasesOperationNameMarkCreateRequest = String "mark:create-request"
  toJSON BusAnswerCasesOperationNameMarkCommit = String "mark:commit"
  toJSON BusAnswerCasesOperationNameMarkDelete = String "mark:delete"
  toJSON BusAnswerCasesOperationNameMarkArchive = String "mark:archive"
  toJSON BusAnswerCasesOperationNameMarkUnarchive = String "mark:unarchive"
  toJSON BusAnswerCasesOperationNameMarkUpdateEntityTypes = String "mark:update-entity-types"
  toJSON BusAnswerCasesOperationNameMatchSearchRequested = String "match:search-requested"
  toJSON BusAnswerCasesOperationNameMatchResourcesRequested = String "match:resources-requested"
  toJSON BusAnswerCasesOperationNameMatchLimitsRequested = String "match:limits-requested"
  toJSON BusAnswerCasesOperationNameWeaveRebuild = String "weave:rebuild"
  toJSON BusAnswerCasesOperationNameSmeltRebuildAnchors = String "smelt:rebuild-anchors"
  toJSON BusAnswerCasesOperationNameYieldCreate = String "yield:create"
  toJSON BusAnswerCasesOperationNameYieldClonePersist = String "yield:clone-persist"
  toJSON BusAnswerCasesOperationNameYieldUpdate = String "yield:update"
  toJSON BusAnswerCasesOperationNameYieldCloneCreate = String "yield:clone-create"
  toJSON BusAnswerCasesOperationNameYieldCloneResourceRequested = String "yield:clone-resource-requested"
  toJSON BusAnswerCasesOperationNameYieldCloneTokenRequested = String "yield:clone-token-requested"

busAnswerCasesOperationNameText :: BusAnswerCasesOperationName -> Text
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBindUpdateBody = "bind:update-body"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseResourceRequested = "browse:resource-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseResourcesRequested = "browse:resources-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseAnnotationRequested = "browse:annotation-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseAnnotationHistoryRequested = "browse:annotation-history-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseEventsRequested = "browse:events-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseEntityTypesRequested = "browse:entity-types-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseTagSchemasRequested = "browse:tag-schemas-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseEnginesRequested = "browse:engines-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseProfilesRequested = "browse:profiles-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseKbRequested = "browse:kb-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameBrowseDirectoryRequested = "browse:directory-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameFrameAddEntityType = "frame:add-entity-type"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameFrameAddTagSchema = "frame:add-tag-schema"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameGatherRequested = "gather:requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameGatherResourceRequested = "gather:resource-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameGatherSummaryRequested = "gather:summary-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameGatherReferencedByRequested = "gather:referenced-by-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameGatherLimitsRequested = "gather:limits-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameJobCreate = "job:create"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameJobStatusRequested = "job:status-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameJobLimitsRequested = "job:limits-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameJobCancelRequested = "job:cancel-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameJobClaim = "job:claim"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMarkCreateRequest = "mark:create-request"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMarkCommit = "mark:commit"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMarkDelete = "mark:delete"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMarkArchive = "mark:archive"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMarkUnarchive = "mark:unarchive"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMarkUpdateEntityTypes = "mark:update-entity-types"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMatchSearchRequested = "match:search-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMatchResourcesRequested = "match:resources-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameMatchLimitsRequested = "match:limits-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameWeaveRebuild = "weave:rebuild"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameSmeltRebuildAnchors = "smelt:rebuild-anchors"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameYieldCreate = "yield:create"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameYieldClonePersist = "yield:clone-persist"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameYieldUpdate = "yield:update"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameYieldCloneCreate = "yield:clone-create"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameYieldCloneResourceRequested = "yield:clone-resource-requested"
busAnswerCasesOperationNameText BusAnswerCasesOperationNameYieldCloneTokenRequested = "yield:clone-token-requested"

data BusAnswerCasesBusFrame = BusAnswerCasesBusFrame
  { busAnswerCasesBusFrameChannel :: Text,
    busAnswerCasesBusFrameCorrelationId :: Maybe Text,
    busAnswerCasesBusFramePayload :: Value,
    busAnswerCasesBusFrameScope :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON BusAnswerCasesBusFrame where parseJSON = withObject "BusAnswerCasesBusFrame" (\fields -> BusAnswerCasesBusFrame <$> (fields .: "channel") <*> optional fields "correlationId" <*> (fields .: "payload") <*> optional fields "scope" <* onlyMembers ["channel", "correlationId", "payload", "scope"] fields)

instance ToJSON BusAnswerCasesBusFrame where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (busAnswerCasesBusFrameChannel value))], optionalPair "correlationId" (busAnswerCasesBusFrameCorrelationId value), [("payload", toJSON (busAnswerCasesBusFramePayload value))], optionalPair "scope" (busAnswerCasesBusFrameScope value)]))

data BusAnswerCasesAnswers = BusAnswerCasesAnswers
  { busAnswerCasesAnswersAnswers :: Value
  }
  deriving (Eq, Show)

instance FromJSON BusAnswerCasesAnswers where parseJSON = withObject "BusAnswerCasesAnswers" (\fields -> BusAnswerCasesAnswers <$> (fields .: "answers") <* onlyMembers ["answers"] fields)

instance ToJSON BusAnswerCasesAnswers where toJSON value = Object (KM.fromList (concat [[("answers", toJSON (busAnswerCasesAnswersAnswers value))]]))

data BusAnswerCasesFails = BusAnswerCasesFails
  { busAnswerCasesFailsFails :: Value
  }
  deriving (Eq, Show)

instance FromJSON BusAnswerCasesFails where parseJSON = withObject "BusAnswerCasesFails" (\fields -> BusAnswerCasesFails <$> (fields .: "fails") <* onlyMembers ["fails"] fields)

instance ToJSON BusAnswerCasesFails where toJSON value = Object (KM.fromList (concat [[("fails", toJSON (busAnswerCasesFailsFails value))]]))

data BusAnswerCasesRaises = BusAnswerCasesRaises
  { busAnswerCasesRaisesRaises :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusAnswerCasesRaises where parseJSON = withObject "BusAnswerCasesRaises" (\fields -> BusAnswerCasesRaises <$> (fields .: "raises") <* onlyMembers ["raises"] fields)

instance ToJSON BusAnswerCasesRaises where toJSON value = Object (KM.fromList (concat [[("raises", toJSON (busAnswerCasesRaisesRaises value))]]))

data BusAnswerCasesHandled = BusAnswerCasesHandledAnswers BusAnswerCasesAnswers | BusAnswerCasesHandledFails BusAnswerCasesFails | BusAnswerCasesHandledRaises BusAnswerCasesRaises deriving (Eq, Show)

instance FromJSON BusAnswerCasesHandled where parseJSON = \value -> readMember "BusAnswerCasesHandled" [([Signature {signatureKind = ObjectKind, signatureRequired = ["answers"], signatureAllowed = Just ["answers"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusAnswerCasesHandledAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fails"], signatureAllowed = Just ["fails"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusAnswerCasesHandledFails <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["raises"], signatureAllowed = Just ["raises"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusAnswerCasesHandledRaises <$> parseJSON value)] value

instance ToJSON BusAnswerCasesHandled where
  toJSON (BusAnswerCasesHandledAnswers value) = toJSON value
  toJSON (BusAnswerCasesHandledFails value) = toJSON value
  toJSON (BusAnswerCasesHandledRaises value) = toJSON value

data BusAnswerCasesCasesItem = BusAnswerCasesCasesItem
  { busAnswerCasesCasesItemWhy :: Text,
    busAnswerCasesCasesItemOperation :: BusAnswerCasesOperationName,
    busAnswerCasesCasesItemFrame :: BusAnswerCasesBusFrame,
    busAnswerCasesCasesItemHandled :: Maybe BusAnswerCasesHandled,
    busAnswerCasesCasesItemSends :: Maybe BusAnswerCasesBusFrame
  }
  deriving (Eq, Show)

instance FromJSON BusAnswerCasesCasesItem where parseJSON = withObject "BusAnswerCasesCasesItem" (\fields -> BusAnswerCasesCasesItem <$> (fields .: "why") <*> (fields .: "operation") <*> (fields .: "frame") <*> optional fields "handled" <*> (fields .: "sends") <* onlyMembers ["why", "operation", "frame", "handled", "sends"] fields)

instance ToJSON BusAnswerCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (busAnswerCasesCasesItemWhy value))], [("operation", toJSON (busAnswerCasesCasesItemOperation value))], [("frame", toJSON (busAnswerCasesCasesItemFrame value))], optionalPair "handled" (busAnswerCasesCasesItemHandled value), [("sends", toJSON (busAnswerCasesCasesItemSends value))]]))

data BusAnswerCasesTable = BusAnswerCasesTable
  { busAnswerCasesTableComment :: Text,
    busAnswerCasesTableCases :: [BusAnswerCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON BusAnswerCasesTable where parseJSON = withObject "BusAnswerCasesTable" (\fields -> BusAnswerCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON BusAnswerCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (busAnswerCasesTableComment value))], [("cases", toJSON (busAnswerCasesTableCases value))]]))

data BusEventIdCasesBusFrame = BusEventIdCasesBusFrame
  { busEventIdCasesBusFrameChannel :: Text,
    busEventIdCasesBusFrameCorrelationId :: Maybe Text,
    busEventIdCasesBusFramePayload :: Value,
    busEventIdCasesBusFrameScope :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON BusEventIdCasesBusFrame where parseJSON = withObject "BusEventIdCasesBusFrame" (\fields -> BusEventIdCasesBusFrame <$> (fields .: "channel") <*> optional fields "correlationId" <*> (fields .: "payload") <*> optional fields "scope" <* onlyMembers ["channel", "correlationId", "payload", "scope"] fields)

instance ToJSON BusEventIdCasesBusFrame where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (busEventIdCasesBusFrameChannel value))], optionalPair "correlationId" (busEventIdCasesBusFrameCorrelationId value), [("payload", toJSON (busEventIdCasesBusFramePayload value))], optionalPair "scope" (busEventIdCasesBusFrameScope value)]))

data BusEventIdCasesPersisted = BusEventIdCasesPersisted
  { busEventIdCasesPersistedPersisted :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusEventIdCasesPersisted where parseJSON = withObject "BusEventIdCasesPersisted" (\fields -> BusEventIdCasesPersisted <$> (fields .: "persisted") <* onlyMembers ["persisted"] fields)

instance ToJSON BusEventIdCasesPersisted where toJSON value = Object (KM.fromList (concat [[("persisted", toJSON (busEventIdCasesPersistedPersisted value))]]))

data BusEventIdCasesReply = BusEventIdCasesReply
  { busEventIdCasesReplyReply :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusEventIdCasesReply where parseJSON = withObject "BusEventIdCasesReply" (\fields -> BusEventIdCasesReply <$> (fields .: "reply") <* onlyMembers ["reply"] fields)

instance ToJSON BusEventIdCasesReply where toJSON value = Object (KM.fromList (concat [[("reply", toJSON (busEventIdCasesReplyReply value))]]))

data BusEventIdCasesEphemeral = BusEventIdCasesEphemeral deriving (Eq, Show)

instance FromJSON BusEventIdCasesEphemeral where parseJSON = withObject "BusEventIdCasesEphemeral" (\fields -> pure BusEventIdCasesEphemeral <* constant fields "ephemeral" (Bool True) <* onlyMembers ["ephemeral"] fields)

instance ToJSON BusEventIdCasesEphemeral where toJSON _ = Object (KM.fromList (concat [[("ephemeral", Bool True)]]))

busEventIdCasesEphemeralEphemeral :: BusEventIdCasesEphemeral -> Bool
busEventIdCasesEphemeralEphemeral _ = True

data BusEventIdCasesId = BusEventIdCasesIdPersisted BusEventIdCasesPersisted | BusEventIdCasesIdReply BusEventIdCasesReply | BusEventIdCasesIdEphemeral BusEventIdCasesEphemeral deriving (Eq, Show)

instance FromJSON BusEventIdCasesId where parseJSON = \value -> readMember "BusEventIdCasesId" [([Signature {signatureKind = ObjectKind, signatureRequired = ["persisted"], signatureAllowed = Just ["persisted"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusEventIdCasesIdPersisted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["reply"], signatureAllowed = Just ["reply"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusEventIdCasesIdReply <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["ephemeral"], signatureAllowed = Just ["ephemeral"], signatureFixed = [("ephemeral", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], BusEventIdCasesIdEphemeral <$> parseJSON value)] value

instance ToJSON BusEventIdCasesId where
  toJSON (BusEventIdCasesIdPersisted value) = toJSON value
  toJSON (BusEventIdCasesIdReply value) = toJSON value
  toJSON (BusEventIdCasesIdEphemeral value) = toJSON value

data BusEventIdCasesCasesItem = BusEventIdCasesCasesItem
  { busEventIdCasesCasesItemWhy :: Text,
    busEventIdCasesCasesItemFrame :: BusEventIdCasesBusFrame,
    busEventIdCasesCasesItemId :: BusEventIdCasesId
  }
  deriving (Eq, Show)

instance FromJSON BusEventIdCasesCasesItem where parseJSON = withObject "BusEventIdCasesCasesItem" (\fields -> BusEventIdCasesCasesItem <$> (fields .: "why") <*> (fields .: "frame") <*> (fields .: "id") <* onlyMembers ["why", "frame", "id"] fields)

instance ToJSON BusEventIdCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (busEventIdCasesCasesItemWhy value))], [("frame", toJSON (busEventIdCasesCasesItemFrame value))], [("id", toJSON (busEventIdCasesCasesItemId value))]]))

data BusEventIdCasesTable = BusEventIdCasesTable
  { busEventIdCasesTableComment :: Text,
    busEventIdCasesTableCases :: [BusEventIdCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON BusEventIdCasesTable where parseJSON = withObject "BusEventIdCasesTable" (\fields -> BusEventIdCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON BusEventIdCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (busEventIdCasesTableComment value))], [("cases", toJSON (busEventIdCasesTableCases value))]]))

data BusFrameCasesBusFrame = BusFrameCasesBusFrame
  { busFrameCasesBusFrameChannel :: Text,
    busFrameCasesBusFrameCorrelationId :: Maybe Text,
    busFrameCasesBusFramePayload :: Value,
    busFrameCasesBusFrameScope :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON BusFrameCasesBusFrame where parseJSON = withObject "BusFrameCasesBusFrame" (\fields -> BusFrameCasesBusFrame <$> (fields .: "channel") <*> optional fields "correlationId" <*> (fields .: "payload") <*> optional fields "scope" <* onlyMembers ["channel", "correlationId", "payload", "scope"] fields)

instance ToJSON BusFrameCasesBusFrame where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (busFrameCasesBusFrameChannel value))], optionalPair "correlationId" (busFrameCasesBusFrameCorrelationId value), [("payload", toJSON (busFrameCasesBusFramePayload value))], optionalPair "scope" (busFrameCasesBusFrameScope value)]))

data BusFrameCasesDelivered = BusFrameCasesDelivered
  { busFrameCasesDeliveredWhy :: Text,
    busFrameCasesDeliveredFrame :: BusFrameCasesBusFrame,
    busFrameCasesDeliveredRead :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON BusFrameCasesDelivered where parseJSON = withObject "BusFrameCasesDelivered" (\fields -> BusFrameCasesDelivered <$> (fields .: "why") <*> (fields .: "frame") <*> optional fields "read" <* onlyMembers ["why", "frame", "read"] fields)

instance ToJSON BusFrameCasesDelivered where toJSON value = Object (KM.fromList (concat [[("why", toJSON (busFrameCasesDeliveredWhy value))], [("frame", toJSON (busFrameCasesDeliveredFrame value))], optionalPair "read" (busFrameCasesDeliveredRead value)]))

data BusFrameCasesFrameRefusalReason = BusFrameCasesFrameRefusalReasonLacks | BusFrameCasesFrameRefusalReasonMalformed deriving (Eq, Show)

instance FromJSON BusFrameCasesFrameRefusalReason where parseJSON = \value -> if value == String "lacks" then pure BusFrameCasesFrameRefusalReasonLacks else if value == String "malformed" then pure BusFrameCasesFrameRefusalReasonMalformed else fail "unknown enumeration member"

instance ToJSON BusFrameCasesFrameRefusalReason where
  toJSON BusFrameCasesFrameRefusalReasonLacks = String "lacks"
  toJSON BusFrameCasesFrameRefusalReasonMalformed = String "malformed"

busFrameCasesFrameRefusalReasonText :: BusFrameCasesFrameRefusalReason -> Text
busFrameCasesFrameRefusalReasonText BusFrameCasesFrameRefusalReasonLacks = "lacks"
busFrameCasesFrameRefusalReasonText BusFrameCasesFrameRefusalReasonMalformed = "malformed"

data BusFrameCasesTold = BusFrameCasesToldReaders | BusFrameCasesToldFailureReport deriving (Eq, Show)

instance FromJSON BusFrameCasesTold where parseJSON = \value -> if value == String "readers" then pure BusFrameCasesToldReaders else if value == String "failure-report" then pure BusFrameCasesToldFailureReport else fail "unknown enumeration member"

instance ToJSON BusFrameCasesTold where
  toJSON BusFrameCasesToldReaders = String "readers"
  toJSON BusFrameCasesToldFailureReport = String "failure-report"

busFrameCasesToldText :: BusFrameCasesTold -> Text
busFrameCasesToldText BusFrameCasesToldReaders = "readers"
busFrameCasesToldText BusFrameCasesToldFailureReport = "failure-report"

data BusFrameCasesPayload = BusFrameCasesPayloadAsItCame | BusFrameCasesPayloadNone deriving (Eq, Show)

instance FromJSON BusFrameCasesPayload where parseJSON = \value -> if value == String "as it came" then pure BusFrameCasesPayloadAsItCame else if value == String "none" then pure BusFrameCasesPayloadNone else fail "unknown enumeration member"

instance ToJSON BusFrameCasesPayload where
  toJSON BusFrameCasesPayloadAsItCame = String "as it came"
  toJSON BusFrameCasesPayloadNone = String "none"

busFrameCasesPayloadText :: BusFrameCasesPayload -> Text
busFrameCasesPayloadText BusFrameCasesPayloadAsItCame = "as it came"
busFrameCasesPayloadText BusFrameCasesPayloadNone = "none"

data BusFrameCasesRequest = BusFrameCasesRequestFails | BusFrameCasesRequestWaits deriving (Eq, Show)

instance FromJSON BusFrameCasesRequest where parseJSON = \value -> if value == String "fails" then pure BusFrameCasesRequestFails else if value == String "waits" then pure BusFrameCasesRequestWaits else fail "unknown enumeration member"

instance ToJSON BusFrameCasesRequest where
  toJSON BusFrameCasesRequestFails = String "fails"
  toJSON BusFrameCasesRequestWaits = String "waits"

busFrameCasesRequestText :: BusFrameCasesRequest -> Text
busFrameCasesRequestText BusFrameCasesRequestFails = "fails"
busFrameCasesRequestText BusFrameCasesRequestWaits = "waits"

data BusFrameCasesFrameRefused = BusFrameCasesFrameRefused
  { busFrameCasesFrameRefusedWhy :: Text,
    busFrameCasesFrameRefusedFrame :: Value,
    busFrameCasesFrameRefusedMember :: Text,
    busFrameCasesFrameRefusedReason :: BusFrameCasesFrameRefusalReason,
    busFrameCasesFrameRefusedTold :: BusFrameCasesTold,
    busFrameCasesFrameRefusedPayload :: BusFrameCasesPayload,
    busFrameCasesFrameRefusedCorrelationId :: Maybe Text,
    busFrameCasesFrameRefusedRequest :: Maybe BusFrameCasesRequest
  }
  deriving (Eq, Show)

instance FromJSON BusFrameCasesFrameRefused where parseJSON = withObject "BusFrameCasesFrameRefused" (\fields -> BusFrameCasesFrameRefused <$> (fields .: "why") <*> (fields .: "frame") <*> (fields .: "member") <*> (fields .: "reason") <*> (fields .: "told") <*> (fields .: "payload") <*> optional fields "correlationId" <*> optional fields "request" <* constant fields "refused" (Bool True) <* onlyMembers ["why", "frame", "refused", "member", "reason", "told", "payload", "correlationId", "request"] fields)

instance ToJSON BusFrameCasesFrameRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (busFrameCasesFrameRefusedWhy value))], [("frame", toJSON (busFrameCasesFrameRefusedFrame value))], [("refused", Bool True)], [("member", toJSON (busFrameCasesFrameRefusedMember value))], [("reason", toJSON (busFrameCasesFrameRefusedReason value))], [("told", toJSON (busFrameCasesFrameRefusedTold value))], [("payload", toJSON (busFrameCasesFrameRefusedPayload value))], optionalPair "correlationId" (busFrameCasesFrameRefusedCorrelationId value), optionalPair "request" (busFrameCasesFrameRefusedRequest value)]))

busFrameCasesFrameRefusedRefused :: BusFrameCasesFrameRefused -> Bool
busFrameCasesFrameRefusedRefused _ = True

data BusFrameCasesLineRefused = BusFrameCasesLineRefused
  { busFrameCasesLineRefusedWhy :: Text,
    busFrameCasesLineRefusedData :: Text,
    busFrameCasesLineRefusedMember :: Text,
    busFrameCasesLineRefusedReason :: BusFrameCasesFrameRefusalReason,
    busFrameCasesLineRefusedTold :: BusFrameCasesTold,
    busFrameCasesLineRefusedCorrelationId :: Maybe Text,
    busFrameCasesLineRefusedRequest :: Maybe BusFrameCasesRequest
  }
  deriving (Eq, Show)

instance FromJSON BusFrameCasesLineRefused where parseJSON = withObject "BusFrameCasesLineRefused" (\fields -> BusFrameCasesLineRefused <$> (fields .: "why") <*> (fields .: "data") <*> (fields .: "member") <*> (fields .: "reason") <*> (fields .: "told") <*> optional fields "correlationId" <*> optional fields "request" <* constant fields "refused" (Bool True) <* constant fields "payload" (String "none") <* onlyMembers ["why", "data", "refused", "member", "reason", "told", "payload", "correlationId", "request"] fields)

instance ToJSON BusFrameCasesLineRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (busFrameCasesLineRefusedWhy value))], [("data", toJSON (busFrameCasesLineRefusedData value))], [("refused", Bool True)], [("member", toJSON (busFrameCasesLineRefusedMember value))], [("reason", toJSON (busFrameCasesLineRefusedReason value))], [("told", toJSON (busFrameCasesLineRefusedTold value))], [("payload", String "none")], optionalPair "correlationId" (busFrameCasesLineRefusedCorrelationId value), optionalPair "request" (busFrameCasesLineRefusedRequest value)]))

busFrameCasesLineRefusedRefused :: BusFrameCasesLineRefused -> Bool
busFrameCasesLineRefusedRefused _ = True

busFrameCasesLineRefusedPayload :: BusFrameCasesLineRefused -> Text
busFrameCasesLineRefusedPayload _ = "none"

data BusFrameCasesCasesItem = BusFrameCasesCasesItemDelivered BusFrameCasesDelivered | BusFrameCasesCasesItemFrameRefused BusFrameCasesFrameRefused | BusFrameCasesCasesItemLineRefused BusFrameCasesLineRefused deriving (Eq, Show)

instance FromJSON BusFrameCasesCasesItem where parseJSON = \value -> readMember "BusFrameCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "frame"], signatureAllowed = Just ["why", "frame", "read"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusFrameCasesCasesItemDelivered <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "frame", "refused", "member", "reason", "told", "payload"], signatureAllowed = Just ["why", "frame", "refused", "member", "reason", "told", "payload", "correlationId", "request"], signatureFixed = [("refused", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], BusFrameCasesCasesItemFrameRefused <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "data", "refused", "member", "reason", "told", "payload"], signatureAllowed = Just ["why", "data", "refused", "member", "reason", "told", "payload", "correlationId", "request"], signatureFixed = [("refused", [Bool True]), ("payload", [String "none"])], signatureShape = Nothing, signatureValues = Nothing}], BusFrameCasesCasesItemLineRefused <$> parseJSON value)] value

instance ToJSON BusFrameCasesCasesItem where
  toJSON (BusFrameCasesCasesItemDelivered value) = toJSON value
  toJSON (BusFrameCasesCasesItemFrameRefused value) = toJSON value
  toJSON (BusFrameCasesCasesItemLineRefused value) = toJSON value

data BusFrameCasesTable = BusFrameCasesTable
  { busFrameCasesTableComment :: Text,
    busFrameCasesTableCases :: [BusFrameCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON BusFrameCasesTable where parseJSON = withObject "BusFrameCasesTable" (\fields -> BusFrameCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON BusFrameCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (busFrameCasesTableComment value))], [("cases", toJSON (busFrameCasesTableCases value))]]))

data BusLogCasesCasesItem = BusLogCasesCasesItem
  { busLogCasesCasesItemWhy :: Text,
    busLogCasesCasesItemChannel :: Maybe Text,
    busLogCasesCasesItemPayload :: KM.KeyMap Value,
    busLogCasesCasesItemShown :: KM.KeyMap Value
  }
  deriving (Eq, Show)

instance FromJSON BusLogCasesCasesItem where parseJSON = withObject "BusLogCasesCasesItem" (\fields -> BusLogCasesCasesItem <$> (fields .: "why") <*> optional fields "channel" <*> (fields .: "payload") <*> (fields .: "shown") <* onlyMembers ["why", "channel", "payload", "shown"] fields)

instance ToJSON BusLogCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (busLogCasesCasesItemWhy value))], optionalPair "channel" (busLogCasesCasesItemChannel value), [("payload", toJSON (busLogCasesCasesItemPayload value))], [("shown", toJSON (busLogCasesCasesItemShown value))]]))

data BusLogCasesTable = BusLogCasesTable
  { busLogCasesTableComment :: Text,
    busLogCasesTableNames :: [Text],
    busLogCasesTableCases :: [BusLogCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON BusLogCasesTable where parseJSON = withObject "BusLogCasesTable" (\fields -> BusLogCasesTable <$> (fields .: "$comment") <*> (fields .: "names") <*> (fields .: "cases") <* onlyMembers ["$comment", "names", "cases"] fields)

instance ToJSON BusLogCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (busLogCasesTableComment value))], [("names", toJSON (busLogCasesTableNames value))], [("cases", toJSON (busLogCasesTableCases value))]]))

data BusRegistryChannelOrder = BusRegistryChannelOrder
  { busRegistryChannelOrderEventMap :: [Text],
    busRegistryChannelOrderSchemas :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryChannelOrder where parseJSON = withObject "BusRegistryChannelOrder" (\fields -> BusRegistryChannelOrder <$> (fields .: "eventMap") <*> (fields .: "schemas") <* onlyMembers ["eventMap", "schemas"] fields)

instance ToJSON BusRegistryChannelOrder where toJSON value = Object (KM.fromList (concat [[("eventMap", toJSON (busRegistryChannelOrderEventMap value))], [("schemas", toJSON (busRegistryChannelOrderSchemas value))]]))

data BusRegistrySection = BusRegistrySection
  { busRegistrySectionSection :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusRegistrySection where parseJSON = withObject "BusRegistrySection" (\fields -> BusRegistrySection <$> (fields .: "section") <* onlyMembers ["section"] fields)

instance ToJSON BusRegistrySection where toJSON value = Object (KM.fromList (concat [[("section", toJSON (busRegistrySectionSection value))]]))

data BusRegistryObject = BusRegistryObject
  { busRegistryObjectItems :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryObject where parseJSON = withObject "BusRegistryObject" (\fields -> BusRegistryObject <$> (fields .: "items") <* onlyMembers ["items"] fields)

instance ToJSON BusRegistryObject where toJSON value = Object (KM.fromList (concat [[("items", toJSON (busRegistryObjectItems value))]]))

data BusRegistryEventNameItem = BusRegistryEventNameItemString Text | BusRegistryEventNameItemObject BusRegistryObject deriving (Eq, Show)

instance FromJSON BusRegistryEventNameItem where parseJSON = \value -> readMember "BusRegistryEventNameItem" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryEventNameItemString <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["items"], signatureAllowed = Just ["items"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryEventNameItemObject <$> parseJSON value)] value

instance ToJSON BusRegistryEventNameItem where
  toJSON (BusRegistryEventNameItemString value) = toJSON value
  toJSON (BusRegistryEventNameItemObject value) = toJSON value

data BusRegistryComment = BusRegistryComment
  { busRegistryCommentComment :: [BusRegistryEventNameItem]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryComment where parseJSON = withObject "BusRegistryComment" (\fields -> BusRegistryComment <$> (fields .: "comment") <* onlyMembers ["comment"] fields)

instance ToJSON BusRegistryComment where toJSON value = Object (KM.fromList (concat [[("comment", toJSON (busRegistryCommentComment value))]]))

data BusRegistryDoc = BusRegistryDoc
  { busRegistryDocDoc :: [BusRegistryEventNameItem]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryDoc where parseJSON = withObject "BusRegistryDoc" (\fields -> BusRegistryDoc <$> (fields .: "doc") <* onlyMembers ["doc"] fields)

instance ToJSON BusRegistryDoc where toJSON value = Object (KM.fromList (concat [[("doc", toJSON (busRegistryDocDoc value))]]))

data BusRegistryLeadItem = BusRegistryLeadItemString | BusRegistryLeadItemSection BusRegistrySection | BusRegistryLeadItemComment BusRegistryComment | BusRegistryLeadItemDoc BusRegistryDoc deriving (Eq, Show)

instance FromJSON BusRegistryLeadItem where parseJSON = \value -> readMember "BusRegistryLeadItem" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Just [String ""]}], pure BusRegistryLeadItemString), ([Signature {signatureKind = ObjectKind, signatureRequired = ["section"], signatureAllowed = Just ["section"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryLeadItemSection <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["comment"], signatureAllowed = Just ["comment"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryLeadItemComment <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["doc"], signatureAllowed = Just ["doc"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryLeadItemDoc <$> parseJSON value)] value

instance ToJSON BusRegistryLeadItem where
  toJSON BusRegistryLeadItemString = String ""
  toJSON (BusRegistryLeadItemSection value) = toJSON value
  toJSON (BusRegistryLeadItemComment value) = toJSON value
  toJSON (BusRegistryLeadItemDoc value) = toJSON value

data BusRegistryDocs = BusRegistryDocs
  { busRegistryDocsLead :: [BusRegistryLeadItem],
    busRegistryDocsTrailing :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryDocs where parseJSON = withObject "BusRegistryDocs" (\fields -> BusRegistryDocs <$> (fields .: "lead") <*> (fields .: "trailing") <* onlyMembers ["lead", "trailing"] fields)

instance ToJSON BusRegistryDocs where toJSON value = Object (KM.fromList (concat [[("lead", toJSON (busRegistryDocsLead value))], [("trailing", toJSON (busRegistryDocsTrailing value))]]))

data BusRegistrySchema = BusRegistrySchema
  { busRegistrySchemaChannel :: Text,
    busRegistrySchemaSchema :: Text,
    busRegistrySchemaValidate :: Maybe Text,
    busRegistrySchemaDocs :: BusRegistryDocs,
    busRegistrySchemaSchemaDocs :: BusRegistryDocs
  }
  deriving (Eq, Show)

instance FromJSON BusRegistrySchema where parseJSON = withObject "BusRegistrySchema" (\fields -> BusRegistrySchema <$> (fields .: "channel") <*> (fields .: "schema") <*> (fields .: "validate") <*> (fields .: "docs") <*> (fields .: "schemaDocs") <* constant fields "shape" (String "schema") <* onlyMembers ["channel", "shape", "schema", "validate", "docs", "schemaDocs"] fields)

instance ToJSON BusRegistrySchema where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (busRegistrySchemaChannel value))], [("shape", String "schema")], [("schema", toJSON (busRegistrySchemaSchema value))], [("validate", toJSON (busRegistrySchemaValidate value))], [("docs", toJSON (busRegistrySchemaDocs value))], [("schemaDocs", toJSON (busRegistrySchemaSchemaDocs value))]]))

busRegistrySchemaShape :: BusRegistrySchema -> Text
busRegistrySchemaShape _ = "schema"

data BusRegistryEnvelope = BusRegistryEnvelope
  { busRegistryEnvelopeChannel :: Text,
    busRegistryEnvelopeSchema :: Text,
    busRegistryEnvelopeValidate :: Maybe Text,
    busRegistryEnvelopeDocs :: BusRegistryDocs,
    busRegistryEnvelopeSchemaDocs :: BusRegistryDocs
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryEnvelope where parseJSON = withObject "BusRegistryEnvelope" (\fields -> BusRegistryEnvelope <$> (fields .: "channel") <*> (fields .: "schema") <*> (fields .: "validate") <*> (fields .: "docs") <*> (fields .: "schemaDocs") <* constant fields "shape" (String "envelope") <* onlyMembers ["channel", "shape", "schema", "validate", "docs", "schemaDocs"] fields)

instance ToJSON BusRegistryEnvelope where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (busRegistryEnvelopeChannel value))], [("shape", String "envelope")], [("schema", toJSON (busRegistryEnvelopeSchema value))], [("validate", toJSON (busRegistryEnvelopeValidate value))], [("docs", toJSON (busRegistryEnvelopeDocs value))], [("schemaDocs", toJSON (busRegistryEnvelopeSchemaDocs value))]]))

busRegistryEnvelopeShape :: BusRegistryEnvelope -> Text
busRegistryEnvelopeShape _ = "envelope"

data BusRegistryStoredEvent = BusRegistryStoredEvent
  { busRegistryStoredEventChannel :: Text,
    busRegistryStoredEventEvent :: Text,
    busRegistryStoredEventPayload :: Text,
    busRegistryStoredEventEnriched :: Bool,
    busRegistryStoredEventSystem :: Bool,
    busRegistryStoredEventValidate :: Maybe Text,
    busRegistryStoredEventDocs :: BusRegistryDocs,
    busRegistryStoredEventSchemaDocs :: BusRegistryDocs
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryStoredEvent where parseJSON = withObject "BusRegistryStoredEvent" (\fields -> BusRegistryStoredEvent <$> (fields .: "channel") <*> (fields .: "event") <*> (fields .: "payload") <*> statedConstant fields "enriched" (Bool True) <*> statedConstant fields "system" (Bool True) <*> (fields .: "validate") <*> (fields .: "docs") <*> (fields .: "schemaDocs") <* constant fields "shape" (String "storedEvent") <* onlyMembers ["channel", "shape", "event", "payload", "enriched", "system", "validate", "docs", "schemaDocs"] fields)

instance ToJSON BusRegistryStoredEvent where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (busRegistryStoredEventChannel value))], [("shape", String "storedEvent")], [("event", toJSON (busRegistryStoredEventEvent value))], [("payload", toJSON (busRegistryStoredEventPayload value))], if busRegistryStoredEventEnriched value then [("enriched", Bool True)] else [], if busRegistryStoredEventSystem value then [("system", Bool True)] else [], [("validate", toJSON (busRegistryStoredEventValidate value))], [("docs", toJSON (busRegistryStoredEventDocs value))], [("schemaDocs", toJSON (busRegistryStoredEventSchemaDocs value))]]))

busRegistryStoredEventShape :: BusRegistryStoredEvent -> Text
busRegistryStoredEventShape _ = "storedEvent"

data BusRegistryVoid = BusRegistryVoid
  { busRegistryVoidChannel :: Text,
    busRegistryVoidValidate :: Maybe Text,
    busRegistryVoidDocs :: BusRegistryDocs,
    busRegistryVoidSchemaDocs :: BusRegistryDocs
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryVoid where parseJSON = withObject "BusRegistryVoid" (\fields -> BusRegistryVoid <$> (fields .: "channel") <*> (fields .: "validate") <*> (fields .: "docs") <*> (fields .: "schemaDocs") <* constant fields "shape" (String "void") <* onlyMembers ["channel", "shape", "validate", "docs", "schemaDocs"] fields)

instance ToJSON BusRegistryVoid where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (busRegistryVoidChannel value))], [("shape", String "void")], [("validate", toJSON (busRegistryVoidValidate value))], [("docs", toJSON (busRegistryVoidDocs value))], [("schemaDocs", toJSON (busRegistryVoidSchemaDocs value))]]))

busRegistryVoidShape :: BusRegistryVoid -> Text
busRegistryVoidShape _ = "void"

data BusRegistryEmpty = BusRegistryEmpty
  { busRegistryEmptyChannel :: Text,
    busRegistryEmptyValidate :: Maybe Text,
    busRegistryEmptyDocs :: BusRegistryDocs,
    busRegistryEmptySchemaDocs :: BusRegistryDocs
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryEmpty where parseJSON = withObject "BusRegistryEmpty" (\fields -> BusRegistryEmpty <$> (fields .: "channel") <*> (fields .: "validate") <*> (fields .: "docs") <*> (fields .: "schemaDocs") <* constant fields "shape" (String "empty") <* onlyMembers ["channel", "shape", "validate", "docs", "schemaDocs"] fields)

instance ToJSON BusRegistryEmpty where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (busRegistryEmptyChannel value))], [("shape", String "empty")], [("validate", toJSON (busRegistryEmptyValidate value))], [("docs", toJSON (busRegistryEmptyDocs value))], [("schemaDocs", toJSON (busRegistryEmptySchemaDocs value))]]))

busRegistryEmptyShape :: BusRegistryEmpty -> Text
busRegistryEmptyShape _ = "empty"

data BusRegistryChannelsItem = BusRegistryChannelsItemSchema BusRegistrySchema | BusRegistryChannelsItemEnvelope BusRegistryEnvelope | BusRegistryChannelsItemStoredEvent BusRegistryStoredEvent | BusRegistryChannelsItemVoid BusRegistryVoid | BusRegistryChannelsItemEmpty BusRegistryEmpty deriving (Eq, Show)

instance FromJSON BusRegistryChannelsItem where parseJSON = \value -> readMember "BusRegistryChannelsItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["channel", "shape", "schema", "validate", "docs", "schemaDocs"], signatureAllowed = Just ["channel", "shape", "schema", "validate", "docs", "schemaDocs"], signatureFixed = [("shape", [String "schema"])], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryChannelsItemSchema <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["channel", "shape", "schema", "validate", "docs", "schemaDocs"], signatureAllowed = Just ["channel", "shape", "schema", "validate", "docs", "schemaDocs"], signatureFixed = [("shape", [String "envelope"])], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryChannelsItemEnvelope <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["channel", "shape", "event", "payload", "validate", "docs", "schemaDocs"], signatureAllowed = Just ["channel", "shape", "event", "payload", "enriched", "system", "validate", "docs", "schemaDocs"], signatureFixed = [("shape", [String "storedEvent"]), ("enriched", [Bool True]), ("system", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryChannelsItemStoredEvent <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["channel", "shape", "validate", "docs", "schemaDocs"], signatureAllowed = Just ["channel", "shape", "validate", "docs", "schemaDocs"], signatureFixed = [("shape", [String "void"])], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryChannelsItemVoid <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["channel", "shape", "validate", "docs", "schemaDocs"], signatureAllowed = Just ["channel", "shape", "validate", "docs", "schemaDocs"], signatureFixed = [("shape", [String "empty"])], signatureShape = Nothing, signatureValues = Nothing}], BusRegistryChannelsItemEmpty <$> parseJSON value)] value

instance ToJSON BusRegistryChannelsItem where
  toJSON (BusRegistryChannelsItemSchema value) = toJSON value
  toJSON (BusRegistryChannelsItemEnvelope value) = toJSON value
  toJSON (BusRegistryChannelsItemStoredEvent value) = toJSON value
  toJSON (BusRegistryChannelsItemVoid value) = toJSON value
  toJSON (BusRegistryChannelsItemEmpty value) = toJSON value

data BusRegistryServiceTelemetryTelemetryServicesItem = BusRegistryServiceTelemetryTelemetryServicesItemArchivist | BusRegistryServiceTelemetryTelemetryServicesItemDispatcher | BusRegistryServiceTelemetryTelemetryServicesItemGateway | BusRegistryServiceTelemetryTelemetryServicesItemLibrarian | BusRegistryServiceTelemetryTelemetryServicesItemSmelter | BusRegistryServiceTelemetryTelemetryServicesItemWeaver | BusRegistryServiceTelemetryTelemetryServicesItemWorker deriving (Eq, Show)

instance FromJSON BusRegistryServiceTelemetryTelemetryServicesItem where parseJSON = \value -> if value == String "archivist" then pure BusRegistryServiceTelemetryTelemetryServicesItemArchivist else if value == String "dispatcher" then pure BusRegistryServiceTelemetryTelemetryServicesItemDispatcher else if value == String "gateway" then pure BusRegistryServiceTelemetryTelemetryServicesItemGateway else if value == String "librarian" then pure BusRegistryServiceTelemetryTelemetryServicesItemLibrarian else if value == String "smelter" then pure BusRegistryServiceTelemetryTelemetryServicesItemSmelter else if value == String "weaver" then pure BusRegistryServiceTelemetryTelemetryServicesItemWeaver else if value == String "worker" then pure BusRegistryServiceTelemetryTelemetryServicesItemWorker else fail "unknown enumeration member"

instance ToJSON BusRegistryServiceTelemetryTelemetryServicesItem where
  toJSON BusRegistryServiceTelemetryTelemetryServicesItemArchivist = String "archivist"
  toJSON BusRegistryServiceTelemetryTelemetryServicesItemDispatcher = String "dispatcher"
  toJSON BusRegistryServiceTelemetryTelemetryServicesItemGateway = String "gateway"
  toJSON BusRegistryServiceTelemetryTelemetryServicesItemLibrarian = String "librarian"
  toJSON BusRegistryServiceTelemetryTelemetryServicesItemSmelter = String "smelter"
  toJSON BusRegistryServiceTelemetryTelemetryServicesItemWeaver = String "weaver"
  toJSON BusRegistryServiceTelemetryTelemetryServicesItemWorker = String "worker"

busRegistryServiceTelemetryTelemetryServicesItemText :: BusRegistryServiceTelemetryTelemetryServicesItem -> Text
busRegistryServiceTelemetryTelemetryServicesItemText BusRegistryServiceTelemetryTelemetryServicesItemArchivist = "archivist"
busRegistryServiceTelemetryTelemetryServicesItemText BusRegistryServiceTelemetryTelemetryServicesItemDispatcher = "dispatcher"
busRegistryServiceTelemetryTelemetryServicesItemText BusRegistryServiceTelemetryTelemetryServicesItemGateway = "gateway"
busRegistryServiceTelemetryTelemetryServicesItemText BusRegistryServiceTelemetryTelemetryServicesItemLibrarian = "librarian"
busRegistryServiceTelemetryTelemetryServicesItemText BusRegistryServiceTelemetryTelemetryServicesItemSmelter = "smelter"
busRegistryServiceTelemetryTelemetryServicesItemText BusRegistryServiceTelemetryTelemetryServicesItemWeaver = "weaver"
busRegistryServiceTelemetryTelemetryServicesItemText BusRegistryServiceTelemetryTelemetryServicesItemWorker = "worker"

data BusRegistryOperationsItem = BusRegistryOperationsItem
  { busRegistryOperationsItemRequest :: Text,
    busRegistryOperationsItemResult :: Text,
    busRegistryOperationsItemFailure :: Text,
    busRegistryOperationsItemAnsweredBy :: BusRegistryServiceTelemetryTelemetryServicesItem,
    busRegistryOperationsItemDocs :: BusRegistryDocs
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryOperationsItem where parseJSON = withObject "BusRegistryOperationsItem" (\fields -> BusRegistryOperationsItem <$> (fields .: "request") <*> (fields .: "result") <*> (fields .: "failure") <*> (fields .: "answeredBy") <*> (fields .: "docs") <* onlyMembers ["request", "result", "failure", "answeredBy", "docs"] fields)

instance ToJSON BusRegistryOperationsItem where toJSON value = Object (KM.fromList (concat [[("request", toJSON (busRegistryOperationsItemRequest value))], [("result", toJSON (busRegistryOperationsItemResult value))], [("failure", toJSON (busRegistryOperationsItemFailure value))], [("answeredBy", toJSON (busRegistryOperationsItemAnsweredBy value))], [("docs", toJSON (busRegistryOperationsItemDocs value))]]))

data BusRegistryBusRegistryDocs = BusRegistryBusRegistryDocs
  { busRegistryBusRegistryDocsEventName :: [BusRegistryEventNameItem],
    busRegistryBusRegistryDocsEnrichedEvents :: [BusRegistryEventNameItem],
    busRegistryBusRegistryDocsChannelSchemas :: [BusRegistryEventNameItem],
    busRegistryBusRegistryDocsEmittableChannel :: [BusRegistryEventNameItem]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryBusRegistryDocs where parseJSON = withObject "BusRegistryBusRegistryDocs" (\fields -> BusRegistryBusRegistryDocs <$> (fields .: "eventName") <*> (fields .: "enrichedEvents") <*> (fields .: "channelSchemas") <*> (fields .: "emittableChannel") <* onlyMembers ["eventName", "enrichedEvents", "channelSchemas", "emittableChannel"] fields)

instance ToJSON BusRegistryBusRegistryDocs where toJSON value = Object (KM.fromList (concat [[("eventName", toJSON (busRegistryBusRegistryDocsEventName value))], [("enrichedEvents", toJSON (busRegistryBusRegistryDocsEnrichedEvents value))], [("channelSchemas", toJSON (busRegistryBusRegistryDocsChannelSchemas value))], [("emittableChannel", toJSON (busRegistryBusRegistryDocsEmittableChannel value))]]))

data BusRegistryInProcess = BusRegistryInProcess
  { busRegistryInProcessDoc :: [BusRegistryEventNameItem],
    busRegistryInProcessChannels :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryInProcess where parseJSON = withObject "BusRegistryInProcess" (\fields -> BusRegistryInProcess <$> (fields .: "doc") <*> (fields .: "channels") <* onlyMembers ["doc", "channels"] fields)

instance ToJSON BusRegistryInProcess where toJSON value = Object (KM.fromList (concat [[("doc", toJSON (busRegistryInProcessDoc value))], [("channels", toJSON (busRegistryInProcessChannels value))]]))

data BusRegistryKind = BusRegistryKind
  { busRegistryKindDoc :: [BusRegistryEventNameItem],
    busRegistryKindCommand :: [Text],
    busRegistryKindEvent :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryKind where parseJSON = withObject "BusRegistryKind" (\fields -> BusRegistryKind <$> (fields .: "doc") <*> (fields .: "command") <*> (fields .: "event") <* onlyMembers ["doc", "command", "event"] fields)

instance ToJSON BusRegistryKind where toJSON value = Object (KM.fromList (concat [[("doc", toJSON (busRegistryKindDoc value))], [("command", toJSON (busRegistryKindCommand value))], [("event", toJSON (busRegistryKindEvent value))]]))

data BusRegistryAudience = BusRegistryAudience
  { busRegistryAudienceDoc :: [BusRegistryEventNameItem],
    busRegistryAudienceEveryone :: [Text],
    busRegistryAudienceScoped :: [Text],
    busRegistryAudienceDeclared :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryAudience where parseJSON = withObject "BusRegistryAudience" (\fields -> BusRegistryAudience <$> (fields .: "doc") <*> (fields .: "everyone") <*> (fields .: "scoped") <*> (fields .: "declared") <* onlyMembers ["doc", "everyone", "scoped", "declared"] fields)

instance ToJSON BusRegistryAudience where toJSON value = Object (KM.fromList (concat [[("doc", toJSON (busRegistryAudienceDoc value))], [("everyone", toJSON (busRegistryAudienceEveryone value))], [("scoped", toJSON (busRegistryAudienceScoped value))], [("declared", toJSON (busRegistryAudienceDeclared value))]]))

data BusRegistryEffect = BusRegistryEffect
  { busRegistryEffectDoc :: [BusRegistryEventNameItem],
    busRegistryEffectWrites :: [Text],
    busRegistryEffectReads :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryEffect where parseJSON = withObject "BusRegistryEffect" (\fields -> BusRegistryEffect <$> (fields .: "doc") <*> (fields .: "writes") <*> (fields .: "reads") <* onlyMembers ["doc", "writes", "reads"] fields)

instance ToJSON BusRegistryEffect where toJSON value = Object (KM.fromList (concat [[("doc", toJSON (busRegistryEffectDoc value))], [("writes", toJSON (busRegistryEffectWrites value))], [("reads", toJSON (busRegistryEffectReads value))]]))

data BusRegistryRolesItem = BusRegistryRolesItem
  { busRegistryRolesItemRole :: Text,
    busRegistryRolesItemChannels :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryRolesItem where parseJSON = withObject "BusRegistryRolesItem" (\fields -> BusRegistryRolesItem <$> (fields .: "role") <*> (fields .: "channels") <* onlyMembers ["role", "channels"] fields)

instance ToJSON BusRegistryRolesItem where toJSON value = Object (KM.fromList (concat [[("role", toJSON (busRegistryRolesItemRole value))], [("channels", toJSON (busRegistryRolesItemChannels value))]]))

data BusRegistryMayEmit = BusRegistryMayEmit
  { busRegistryMayEmitDoc :: [BusRegistryEventNameItem],
    busRegistryMayEmitAnyone :: [Text],
    busRegistryMayEmitRoles :: [BusRegistryRolesItem],
    busRegistryMayEmitNobody :: [Text],
    busRegistryMayEmitReplies :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryMayEmit where parseJSON = withObject "BusRegistryMayEmit" (\fields -> BusRegistryMayEmit <$> (fields .: "doc") <*> (fields .: "anyone") <*> (fields .: "roles") <*> (fields .: "nobody") <*> (fields .: "replies") <* onlyMembers ["doc", "anyone", "roles", "nobody", "replies"] fields)

instance ToJSON BusRegistryMayEmit where toJSON value = Object (KM.fromList (concat [[("doc", toJSON (busRegistryMayEmitDoc value))], [("anyone", toJSON (busRegistryMayEmitAnyone value))], [("roles", toJSON (busRegistryMayEmitRoles value))], [("nobody", toJSON (busRegistryMayEmitNobody value))], [("replies", toJSON (busRegistryMayEmitReplies value))]]))

data BusRegistryTrace = BusRegistryTrace
  { busRegistryTraceMeaning :: Text,
    busRegistryTraceField :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryTrace where parseJSON = withObject "BusRegistryTrace" (\fields -> BusRegistryTrace <$> (fields .: "meaning") <*> (fields .: "field") <* onlyMembers ["meaning", "field"] fields)

instance ToJSON BusRegistryTrace where toJSON value = Object (KM.fromList (concat [[("meaning", toJSON (busRegistryTraceMeaning value))], [("field", toJSON (busRegistryTraceField value))]]))

data BusRegistryStamps = BusRegistryStamps
  { busRegistryStampsMeaning :: Text,
    busRegistryStampsEmitter :: Text,
    busRegistryStampsRoles :: Text
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryStamps where parseJSON = withObject "BusRegistryStamps" (\fields -> BusRegistryStamps <$> (fields .: "meaning") <*> (fields .: "emitter") <*> (fields .: "roles") <* onlyMembers ["meaning", "emitter", "roles"] fields)

instance ToJSON BusRegistryStamps where toJSON value = Object (KM.fromList (concat [[("meaning", toJSON (busRegistryStampsMeaning value))], [("emitter", toJSON (busRegistryStampsEmitter value))], [("roles", toJSON (busRegistryStampsRoles value))]]))

data BusRegistryTable = BusRegistryTable
  { busRegistryTableComment :: Text,
    busRegistryTableChannelOrder :: BusRegistryChannelOrder,
    busRegistryTableChannels :: [BusRegistryChannelsItem],
    busRegistryTableOperations :: [BusRegistryOperationsItem],
    busRegistryTableDocs :: BusRegistryBusRegistryDocs,
    busRegistryTableInProcess :: BusRegistryInProcess,
    busRegistryTableKind :: BusRegistryKind,
    busRegistryTableAudience :: BusRegistryAudience,
    busRegistryTableEffect :: BusRegistryEffect,
    busRegistryTableMayEmit :: BusRegistryMayEmit,
    busRegistryTableTrace :: BusRegistryTrace,
    busRegistryTableStamps :: BusRegistryStamps
  }
  deriving (Eq, Show)

instance FromJSON BusRegistryTable where parseJSON = withObject "BusRegistryTable" (\fields -> BusRegistryTable <$> (fields .: "$comment") <*> (fields .: "channelOrder") <*> (fields .: "channels") <*> (fields .: "operations") <*> (fields .: "docs") <*> (fields .: "inProcess") <*> (fields .: "kind") <*> (fields .: "audience") <*> (fields .: "effect") <*> (fields .: "mayEmit") <*> (fields .: "trace") <*> (fields .: "stamps") <* onlyMembers ["$comment", "channelOrder", "channels", "operations", "docs", "inProcess", "kind", "audience", "effect", "mayEmit", "trace", "stamps"] fields)

instance ToJSON BusRegistryTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (busRegistryTableComment value))], [("channelOrder", toJSON (busRegistryTableChannelOrder value))], [("channels", toJSON (busRegistryTableChannels value))], [("operations", toJSON (busRegistryTableOperations value))], [("docs", toJSON (busRegistryTableDocs value))], [("inProcess", toJSON (busRegistryTableInProcess value))], [("kind", toJSON (busRegistryTableKind value))], [("audience", toJSON (busRegistryTableAudience value))], [("effect", toJSON (busRegistryTableEffect value))], [("mayEmit", toJSON (busRegistryTableMayEmit value))], [("trace", toJSON (busRegistryTableTrace value))], [("stamps", toJSON (busRegistryTableStamps value))]]))

data ClientClockCasesSubject = ClientClockCasesSubjectDegradedStream | ClientClockCasesSubjectDeviceGrant | ClientClockCasesSubjectDiscovery | ClientClockCasesSubjectHandoffLinger | ClientClockCasesSubjectHeldJobStall | ClientClockCasesSubjectInvalidationWindow | ClientClockCasesSubjectJobFollower | ClientClockCasesSubjectJobPoll | ClientClockCasesSubjectJobPollTimeout | ClientClockCasesSubjectRefusedAccountToken | ClientClockCasesSubjectRefusedAgentGrant | ClientClockCasesSubjectRefusedAgentSignIn | ClientClockCasesSubjectRefusedBusRequest | ClientClockCasesSubjectRefusedStream | ClientClockCasesSubjectRenewal | ClientClockCasesSubjectSaveDebounce | ClientClockCasesSubjectScopeLetGo | ClientClockCasesSubjectScopeTaken | ClientClockCasesSubjectSharedAccountToken | ClientClockCasesSubjectTimedOutBusRequest | ClientClockCasesSubjectUnansweredEmit | ClientClockCasesSubjectUnansweredRequest | ClientClockCasesSubjectUnansweredStream | ClientClockCasesSubjectUnreachableAgentSignIn deriving (Eq, Show)

instance FromJSON ClientClockCasesSubject where parseJSON = \value -> if value == String "degradedStream" then pure ClientClockCasesSubjectDegradedStream else if value == String "deviceGrant" then pure ClientClockCasesSubjectDeviceGrant else if value == String "discovery" then pure ClientClockCasesSubjectDiscovery else if value == String "handoffLinger" then pure ClientClockCasesSubjectHandoffLinger else if value == String "heldJobStall" then pure ClientClockCasesSubjectHeldJobStall else if value == String "invalidationWindow" then pure ClientClockCasesSubjectInvalidationWindow else if value == String "jobFollower" then pure ClientClockCasesSubjectJobFollower else if value == String "jobPoll" then pure ClientClockCasesSubjectJobPoll else if value == String "jobPollTimeout" then pure ClientClockCasesSubjectJobPollTimeout else if value == String "refusedAccountToken" then pure ClientClockCasesSubjectRefusedAccountToken else if value == String "refusedAgentGrant" then pure ClientClockCasesSubjectRefusedAgentGrant else if value == String "refusedAgentSignIn" then pure ClientClockCasesSubjectRefusedAgentSignIn else if value == String "refusedBusRequest" then pure ClientClockCasesSubjectRefusedBusRequest else if value == String "refusedStream" then pure ClientClockCasesSubjectRefusedStream else if value == String "renewal" then pure ClientClockCasesSubjectRenewal else if value == String "saveDebounce" then pure ClientClockCasesSubjectSaveDebounce else if value == String "scopeLetGo" then pure ClientClockCasesSubjectScopeLetGo else if value == String "scopeTaken" then pure ClientClockCasesSubjectScopeTaken else if value == String "sharedAccountToken" then pure ClientClockCasesSubjectSharedAccountToken else if value == String "timedOutBusRequest" then pure ClientClockCasesSubjectTimedOutBusRequest else if value == String "unansweredEmit" then pure ClientClockCasesSubjectUnansweredEmit else if value == String "unansweredRequest" then pure ClientClockCasesSubjectUnansweredRequest else if value == String "unansweredStream" then pure ClientClockCasesSubjectUnansweredStream else if value == String "unreachableAgentSignIn" then pure ClientClockCasesSubjectUnreachableAgentSignIn else fail "unknown enumeration member"

instance ToJSON ClientClockCasesSubject where
  toJSON ClientClockCasesSubjectDegradedStream = String "degradedStream"
  toJSON ClientClockCasesSubjectDeviceGrant = String "deviceGrant"
  toJSON ClientClockCasesSubjectDiscovery = String "discovery"
  toJSON ClientClockCasesSubjectHandoffLinger = String "handoffLinger"
  toJSON ClientClockCasesSubjectHeldJobStall = String "heldJobStall"
  toJSON ClientClockCasesSubjectInvalidationWindow = String "invalidationWindow"
  toJSON ClientClockCasesSubjectJobFollower = String "jobFollower"
  toJSON ClientClockCasesSubjectJobPoll = String "jobPoll"
  toJSON ClientClockCasesSubjectJobPollTimeout = String "jobPollTimeout"
  toJSON ClientClockCasesSubjectRefusedAccountToken = String "refusedAccountToken"
  toJSON ClientClockCasesSubjectRefusedAgentGrant = String "refusedAgentGrant"
  toJSON ClientClockCasesSubjectRefusedAgentSignIn = String "refusedAgentSignIn"
  toJSON ClientClockCasesSubjectRefusedBusRequest = String "refusedBusRequest"
  toJSON ClientClockCasesSubjectRefusedStream = String "refusedStream"
  toJSON ClientClockCasesSubjectRenewal = String "renewal"
  toJSON ClientClockCasesSubjectSaveDebounce = String "saveDebounce"
  toJSON ClientClockCasesSubjectScopeLetGo = String "scopeLetGo"
  toJSON ClientClockCasesSubjectScopeTaken = String "scopeTaken"
  toJSON ClientClockCasesSubjectSharedAccountToken = String "sharedAccountToken"
  toJSON ClientClockCasesSubjectTimedOutBusRequest = String "timedOutBusRequest"
  toJSON ClientClockCasesSubjectUnansweredEmit = String "unansweredEmit"
  toJSON ClientClockCasesSubjectUnansweredRequest = String "unansweredRequest"
  toJSON ClientClockCasesSubjectUnansweredStream = String "unansweredStream"
  toJSON ClientClockCasesSubjectUnreachableAgentSignIn = String "unreachableAgentSignIn"

clientClockCasesSubjectText :: ClientClockCasesSubject -> Text
clientClockCasesSubjectText ClientClockCasesSubjectDegradedStream = "degradedStream"
clientClockCasesSubjectText ClientClockCasesSubjectDeviceGrant = "deviceGrant"
clientClockCasesSubjectText ClientClockCasesSubjectDiscovery = "discovery"
clientClockCasesSubjectText ClientClockCasesSubjectHandoffLinger = "handoffLinger"
clientClockCasesSubjectText ClientClockCasesSubjectHeldJobStall = "heldJobStall"
clientClockCasesSubjectText ClientClockCasesSubjectInvalidationWindow = "invalidationWindow"
clientClockCasesSubjectText ClientClockCasesSubjectJobFollower = "jobFollower"
clientClockCasesSubjectText ClientClockCasesSubjectJobPoll = "jobPoll"
clientClockCasesSubjectText ClientClockCasesSubjectJobPollTimeout = "jobPollTimeout"
clientClockCasesSubjectText ClientClockCasesSubjectRefusedAccountToken = "refusedAccountToken"
clientClockCasesSubjectText ClientClockCasesSubjectRefusedAgentGrant = "refusedAgentGrant"
clientClockCasesSubjectText ClientClockCasesSubjectRefusedAgentSignIn = "refusedAgentSignIn"
clientClockCasesSubjectText ClientClockCasesSubjectRefusedBusRequest = "refusedBusRequest"
clientClockCasesSubjectText ClientClockCasesSubjectRefusedStream = "refusedStream"
clientClockCasesSubjectText ClientClockCasesSubjectRenewal = "renewal"
clientClockCasesSubjectText ClientClockCasesSubjectSaveDebounce = "saveDebounce"
clientClockCasesSubjectText ClientClockCasesSubjectScopeLetGo = "scopeLetGo"
clientClockCasesSubjectText ClientClockCasesSubjectScopeTaken = "scopeTaken"
clientClockCasesSubjectText ClientClockCasesSubjectSharedAccountToken = "sharedAccountToken"
clientClockCasesSubjectText ClientClockCasesSubjectTimedOutBusRequest = "timedOutBusRequest"
clientClockCasesSubjectText ClientClockCasesSubjectUnansweredEmit = "unansweredEmit"
clientClockCasesSubjectText ClientClockCasesSubjectUnansweredRequest = "unansweredRequest"
clientClockCasesSubjectText ClientClockCasesSubjectUnansweredStream = "unansweredStream"
clientClockCasesSubjectText ClientClockCasesSubjectUnreachableAgentSignIn = "unreachableAgentSignIn"

data ClientClockCasesCounted = ClientClockCasesCounted
  { clientClockCasesCountedCounted :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ClientClockCasesCounted where parseJSON = withObject "ClientClockCasesCounted" (\fields -> ClientClockCasesCounted <$> (fields .: "counted") <* onlyMembers ["counted"] fields)

instance ToJSON ClientClockCasesCounted where toJSON value = Object (KM.fromList (concat [[("counted", toJSON (clientClockCasesCountedCounted value))]]))

data ClientClockCasesObject = ClientClockCasesObject
  { clientClockCasesObjectTiming :: Text,
    clientClockCasesObjectTimes :: Maybe Scientific,
    clientClockCasesObjectPlusMs :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON ClientClockCasesObject where parseJSON = withObject "ClientClockCasesObject" (\fields -> ClientClockCasesObject <$> (fields .: "timing") <*> optional fields "times" <*> optional fields "plusMs" <* onlyMembers ["timing", "times", "plusMs"] fields)

instance ToJSON ClientClockCasesObject where toJSON value = Object (KM.fromList (concat [[("timing", toJSON (clientClockCasesObjectTiming value))], optionalPair "times" (clientClockCasesObjectTimes value), optionalPair "plusMs" (clientClockCasesObjectPlusMs value)]))

data ClientClockCasesPassPass = ClientClockCasesPassPassInteger Integer | ClientClockCasesPassPassObject ClientClockCasesObject deriving (Eq, Show)

instance FromJSON ClientClockCasesPassPass where parseJSON = \value -> readMember "ClientClockCasesPassPass" [([Signature {signatureKind = IntegerKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientClockCasesPassPassInteger <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["timing"], signatureAllowed = Just ["timing", "times", "plusMs"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientClockCasesPassPassObject <$> parseJSON value)] value

instance ToJSON ClientClockCasesPassPass where
  toJSON (ClientClockCasesPassPassInteger value) = toJSON value
  toJSON (ClientClockCasesPassPassObject value) = toJSON value

data ClientClockCasesPass = ClientClockCasesPass
  { clientClockCasesPassPass :: ClientClockCasesPassPass
  }
  deriving (Eq, Show)

instance FromJSON ClientClockCasesPass where parseJSON = withObject "ClientClockCasesPass" (\fields -> ClientClockCasesPass <$> (fields .: "pass") <* onlyMembers ["pass"] fields)

instance ToJSON ClientClockCasesPass where toJSON value = Object (KM.fromList (concat [[("pass", toJSON (clientClockCasesPassPass value))]]))

data ClientClockCasesItemStepsItem = ClientClockCasesItemStepsItemSettle | ClientClockCasesItemStepsItemAct deriving (Eq, Show)

instance FromJSON ClientClockCasesItemStepsItem where parseJSON = \value -> if value == String "settle" then pure ClientClockCasesItemStepsItemSettle else if value == String "act" then pure ClientClockCasesItemStepsItemAct else fail "unknown enumeration member"

instance ToJSON ClientClockCasesItemStepsItem where
  toJSON ClientClockCasesItemStepsItemSettle = String "settle"
  toJSON ClientClockCasesItemStepsItemAct = String "act"

clientClockCasesItemStepsItemText :: ClientClockCasesItemStepsItem -> Text
clientClockCasesItemStepsItemText ClientClockCasesItemStepsItemSettle = "settle"
clientClockCasesItemStepsItemText ClientClockCasesItemStepsItemAct = "act"

data ClientClockCasesStepsItem = ClientClockCasesStepsItemString ClientClockCasesItemStepsItem | ClientClockCasesStepsItemCounted ClientClockCasesCounted | ClientClockCasesStepsItemPass ClientClockCasesPass deriving (Eq, Show)

instance FromJSON ClientClockCasesStepsItem where parseJSON = \value -> readMember "ClientClockCasesStepsItem" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientClockCasesStepsItemString <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["counted"], signatureAllowed = Just ["counted"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientClockCasesStepsItemCounted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["pass"], signatureAllowed = Just ["pass"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientClockCasesStepsItemPass <$> parseJSON value)] value

instance ToJSON ClientClockCasesStepsItem where
  toJSON (ClientClockCasesStepsItemString value) = toJSON value
  toJSON (ClientClockCasesStepsItemCounted value) = toJSON value
  toJSON (ClientClockCasesStepsItemPass value) = toJSON value

data ClientClockCasesGiven = ClientClockCasesGiven
  { clientClockCasesGivenRetryAfterSeconds :: Maybe Integer,
    clientClockCasesGivenLifetimeSeconds :: Maybe Integer,
    clientClockCasesGivenIntervalSeconds :: Maybe Integer,
    clientClockCasesGivenAnswers :: Maybe [Text],
    clientClockCasesGivenStatus :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON ClientClockCasesGiven where parseJSON = withObject "ClientClockCasesGiven" (\fields -> ClientClockCasesGiven <$> optional fields "retryAfterSeconds" <*> optional fields "lifetimeSeconds" <*> optional fields "intervalSeconds" <*> optional fields "answers" <*> optional fields "status" <* onlyMembers ["retryAfterSeconds", "lifetimeSeconds", "intervalSeconds", "answers", "status"] fields)

instance ToJSON ClientClockCasesGiven where toJSON value = Object (KM.fromList (concat [optionalPair "retryAfterSeconds" (clientClockCasesGivenRetryAfterSeconds value), optionalPair "lifetimeSeconds" (clientClockCasesGivenLifetimeSeconds value), optionalPair "intervalSeconds" (clientClockCasesGivenIntervalSeconds value), optionalPair "answers" (clientClockCasesGivenAnswers value), optionalPair "status" (clientClockCasesGivenStatus value)]))

data ClientClockCasesCasesItem = ClientClockCasesCasesItem
  { clientClockCasesCasesItemSubject :: ClientClockCasesSubject,
    clientClockCasesCasesItemCase :: Text,
    clientClockCasesCasesItemSteps :: [ClientClockCasesStepsItem],
    clientClockCasesCasesItemGiven :: Maybe ClientClockCasesGiven
  }
  deriving (Eq, Show)

instance FromJSON ClientClockCasesCasesItem where parseJSON = withObject "ClientClockCasesCasesItem" (\fields -> ClientClockCasesCasesItem <$> (fields .: "subject") <*> (fields .: "case") <*> (fields .: "steps") <*> optional fields "given" <* onlyMembers ["subject", "case", "steps", "given"] fields)

instance ToJSON ClientClockCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("subject", toJSON (clientClockCasesCasesItemSubject value))], [("case", toJSON (clientClockCasesCasesItemCase value))], [("steps", toJSON (clientClockCasesCasesItemSteps value))], optionalPair "given" (clientClockCasesCasesItemGiven value)]))

data ClientClockCasesTable = ClientClockCasesTable
  { clientClockCasesTableComment :: Text,
    clientClockCasesTableCases :: [ClientClockCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientClockCasesTable where parseJSON = withObject "ClientClockCasesTable" (\fields -> ClientClockCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON ClientClockCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (clientClockCasesTableComment value))], [("cases", toJSON (clientClockCasesTableCases value))]]))

data ClientRegistryTable = ClientRegistryTable
  { clientRegistryTableComment :: Text,
    clientRegistryTableTypes :: KM.KeyMap Value
  }
  deriving (Eq, Show)

instance FromJSON ClientRegistryTable where parseJSON = withObject "ClientRegistryTable" (\fields -> ClientRegistryTable <$> (fields .: "$comment") <*> (fields .: "types") <* onlyMembers ["$comment", "types"] fields)

instance ToJSON ClientRegistryTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (clientRegistryTableComment value))], [("types", toJSON (clientRegistryTableTypes value))]]))

data ClientShapeCasesShapeAccepted = ClientShapeCasesShapeAccepted
  { clientShapeCasesShapeAcceptedWhy :: Text,
    clientShapeCasesShapeAcceptedSchema :: Text,
    clientShapeCasesShapeAcceptedValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientShapeCasesShapeAccepted where parseJSON = withObject "ClientShapeCasesShapeAccepted" (\fields -> ClientShapeCasesShapeAccepted <$> (fields .: "why") <*> (fields .: "schema") <*> (fields .: "value") <* onlyMembers ["why", "schema", "value"] fields)

instance ToJSON ClientShapeCasesShapeAccepted where toJSON value = Object (KM.fromList (concat [[("why", toJSON (clientShapeCasesShapeAcceptedWhy value))], [("schema", toJSON (clientShapeCasesShapeAcceptedSchema value))], [("value", toJSON (clientShapeCasesShapeAcceptedValue value))]]))

data ClientShapeCasesFrameRefusalReason = ClientShapeCasesFrameRefusalReasonLacks | ClientShapeCasesFrameRefusalReasonMalformed deriving (Eq, Show)

instance FromJSON ClientShapeCasesFrameRefusalReason where parseJSON = \value -> if value == String "lacks" then pure ClientShapeCasesFrameRefusalReasonLacks else if value == String "malformed" then pure ClientShapeCasesFrameRefusalReasonMalformed else fail "unknown enumeration member"

instance ToJSON ClientShapeCasesFrameRefusalReason where
  toJSON ClientShapeCasesFrameRefusalReasonLacks = String "lacks"
  toJSON ClientShapeCasesFrameRefusalReasonMalformed = String "malformed"

clientShapeCasesFrameRefusalReasonText :: ClientShapeCasesFrameRefusalReason -> Text
clientShapeCasesFrameRefusalReasonText ClientShapeCasesFrameRefusalReasonLacks = "lacks"
clientShapeCasesFrameRefusalReasonText ClientShapeCasesFrameRefusalReasonMalformed = "malformed"

data ClientShapeCasesShapeRefused = ClientShapeCasesShapeRefused
  { clientShapeCasesShapeRefusedWhy :: Text,
    clientShapeCasesShapeRefusedSchema :: Text,
    clientShapeCasesShapeRefusedValue :: Value,
    clientShapeCasesShapeRefusedMember :: Text,
    clientShapeCasesShapeRefusedReason :: ClientShapeCasesFrameRefusalReason
  }
  deriving (Eq, Show)

instance FromJSON ClientShapeCasesShapeRefused where parseJSON = withObject "ClientShapeCasesShapeRefused" (\fields -> ClientShapeCasesShapeRefused <$> (fields .: "why") <*> (fields .: "schema") <*> (fields .: "value") <*> (fields .: "member") <*> (fields .: "reason") <* constant fields "refused" (Bool True) <* onlyMembers ["why", "schema", "value", "refused", "member", "reason"] fields)

instance ToJSON ClientShapeCasesShapeRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (clientShapeCasesShapeRefusedWhy value))], [("schema", toJSON (clientShapeCasesShapeRefusedSchema value))], [("value", toJSON (clientShapeCasesShapeRefusedValue value))], [("refused", Bool True)], [("member", toJSON (clientShapeCasesShapeRefusedMember value))], [("reason", toJSON (clientShapeCasesShapeRefusedReason value))]]))

clientShapeCasesShapeRefusedRefused :: ClientShapeCasesShapeRefused -> Bool
clientShapeCasesShapeRefusedRefused _ = True

data ClientShapeCasesCasesItem = ClientShapeCasesCasesItemShapeAccepted ClientShapeCasesShapeAccepted | ClientShapeCasesCasesItemShapeRefused ClientShapeCasesShapeRefused deriving (Eq, Show)

instance FromJSON ClientShapeCasesCasesItem where parseJSON = \value -> readMember "ClientShapeCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "schema", "value"], signatureAllowed = Just ["why", "schema", "value"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientShapeCasesCasesItemShapeAccepted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "schema", "value", "refused", "member", "reason"], signatureAllowed = Just ["why", "schema", "value", "refused", "member", "reason"], signatureFixed = [("refused", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], ClientShapeCasesCasesItemShapeRefused <$> parseJSON value)] value

instance ToJSON ClientShapeCasesCasesItem where
  toJSON (ClientShapeCasesCasesItemShapeAccepted value) = toJSON value
  toJSON (ClientShapeCasesCasesItemShapeRefused value) = toJSON value

data ClientShapeCasesTable = ClientShapeCasesTable
  { clientShapeCasesTableComment :: Text,
    clientShapeCasesTableCases :: [ClientShapeCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientShapeCasesTable where parseJSON = withObject "ClientShapeCasesTable" (\fields -> ClientShapeCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON ClientShapeCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (clientShapeCasesTableComment value))], [("cases", toJSON (clientShapeCasesTableCases value))]]))

data ClientStateUnitsFixtures = ClientStateUnitsFixtures
  { clientStateUnitsFixturesContext :: Value,
    clientStateUnitsFixturesGeneration :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsFixtures where parseJSON = withObject "ClientStateUnitsFixtures" (\fields -> ClientStateUnitsFixtures <$> (fields .: "context") <*> (fields .: "generation") <* onlyMembers ["context", "generation"] fields)

instance ToJSON ClientStateUnitsFixtures where toJSON value = Object (KM.fromList (concat [[("context", toJSON (clientStateUnitsFixturesContext value))], [("generation", toJSON (clientStateUnitsFixturesGeneration value))]]))

data ClientStateUnitsAnswers = ClientStateUnitsAnswersRefuses | ClientStateUnitsAnswersNever | ClientStateUnitsAnswersJobs deriving (Eq, Show)

instance FromJSON ClientStateUnitsAnswers where parseJSON = \value -> if value == String "refuses" then pure ClientStateUnitsAnswersRefuses else if value == String "never" then pure ClientStateUnitsAnswersNever else if value == String "jobs" then pure ClientStateUnitsAnswersJobs else fail "unknown enumeration member"

instance ToJSON ClientStateUnitsAnswers where
  toJSON ClientStateUnitsAnswersRefuses = String "refuses"
  toJSON ClientStateUnitsAnswersNever = String "never"
  toJSON ClientStateUnitsAnswersJobs = String "jobs"

clientStateUnitsAnswersText :: ClientStateUnitsAnswers -> Text
clientStateUnitsAnswersText ClientStateUnitsAnswersRefuses = "refuses"
clientStateUnitsAnswersText ClientStateUnitsAnswersNever = "never"
clientStateUnitsAnswersText ClientStateUnitsAnswersJobs = "jobs"

data ClientStateUnitsTransport = ClientStateUnitsTransport
  { clientStateUnitsTransportAnswers :: ClientStateUnitsAnswers,
    clientStateUnitsTransportReplies :: Maybe (KM.KeyMap [Value]),
    clientStateUnitsTransportDelayMs :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsTransport where parseJSON = withObject "ClientStateUnitsTransport" (\fields -> ClientStateUnitsTransport <$> (fields .: "answers") <*> optional fields "replies" <*> optional fields "delayMs" <* onlyMembers ["answers", "replies", "delayMs"] fields)

instance ToJSON ClientStateUnitsTransport where toJSON value = Object (KM.fromList (concat [[("answers", toJSON (clientStateUnitsTransportAnswers value))], optionalPair "replies" (clientStateUnitsTransportReplies value), optionalPair "delayMs" (clientStateUnitsTransportDelayMs value)]))

data ClientStateUnitsObject = ClientStateUnitsObject
  { clientStateUnitsObjectTiming :: Text,
    clientStateUnitsObjectTimes :: Maybe Scientific,
    clientStateUnitsObjectPlusMs :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsObject where parseJSON = withObject "ClientStateUnitsObject" (\fields -> ClientStateUnitsObject <$> (fields .: "timing") <*> optional fields "times" <*> optional fields "plusMs" <* onlyMembers ["timing", "times", "plusMs"] fields)

instance ToJSON ClientStateUnitsObject where toJSON value = Object (KM.fromList (concat [[("timing", toJSON (clientStateUnitsObjectTiming value))], optionalPair "times" (clientStateUnitsObjectTimes value), optionalPair "plusMs" (clientStateUnitsObjectPlusMs value)]))

data ClientStateUnitsPass = ClientStateUnitsPassInteger Integer | ClientStateUnitsPassObject ClientStateUnitsObject deriving (Eq, Show)

instance FromJSON ClientStateUnitsPass where parseJSON = \value -> readMember "ClientStateUnitsPass" [([Signature {signatureKind = IntegerKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsPassInteger <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["timing"], signatureAllowed = Just ["timing", "times", "plusMs"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsPassObject <$> parseJSON value)] value

instance ToJSON ClientStateUnitsPass where
  toJSON (ClientStateUnitsPassInteger value) = toJSON value
  toJSON (ClientStateUnitsPassObject value) = toJSON value

data ClientStateUnitsMadeValue = ClientStateUnitsMadeValue
  { clientStateUnitsMadeValueResourceId :: Maybe Text,
    clientStateUnitsMadeValueLocale :: Maybe Text,
    clientStateUnitsMadeValueDelayMs :: Maybe ClientStateUnitsPass,
    clientStateUnitsMadeValueDebounceMs :: Maybe Integer,
    clientStateUnitsMadeValueInitialQuery :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsMadeValue where parseJSON = withObject "ClientStateUnitsMadeValue" (\fields -> ClientStateUnitsMadeValue <$> optional fields "resourceId" <*> optional fields "locale" <*> optional fields "delayMs" <*> optional fields "debounceMs" <*> optional fields "initialQuery" <* onlyMembers ["resourceId", "locale", "delayMs", "debounceMs", "initialQuery"] fields)

instance ToJSON ClientStateUnitsMadeValue where toJSON value = Object (KM.fromList (concat [optionalPair "resourceId" (clientStateUnitsMadeValueResourceId value), optionalPair "locale" (clientStateUnitsMadeValueLocale value), optionalPair "delayMs" (clientStateUnitsMadeValueDelayMs value), optionalPair "debounceMs" (clientStateUnitsMadeValueDebounceMs value), optionalPair "initialQuery" (clientStateUnitsMadeValueInitialQuery value)]))

data ClientStateUnitsSay = ClientStateUnitsSay
  { clientStateUnitsSaySay :: Text,
    clientStateUnitsSayCorrelationId :: Maybe Text,
    clientStateUnitsSayPayload :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsSay where parseJSON = withObject "ClientStateUnitsSay" (\fields -> ClientStateUnitsSay <$> (fields .: "say") <*> optional fields "correlationId" <*> (fields .: "payload") <* onlyMembers ["say", "correlationId", "payload"] fields)

instance ToJSON ClientStateUnitsSay where toJSON value = Object (KM.fromList (concat [[("say", toJSON (clientStateUnitsSaySay value))], optionalPair "correlationId" (clientStateUnitsSayCorrelationId value), [("payload", toJSON (clientStateUnitsSayPayload value))]]))

data ClientStateUnitsDeliver = ClientStateUnitsDeliver
  { clientStateUnitsDeliverDeliver :: Text,
    clientStateUnitsDeliverCorrelationId :: Maybe Text,
    clientStateUnitsDeliverPayload :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsDeliver where parseJSON = withObject "ClientStateUnitsDeliver" (\fields -> ClientStateUnitsDeliver <$> (fields .: "deliver") <*> optional fields "correlationId" <*> (fields .: "payload") <* onlyMembers ["deliver", "correlationId", "payload"] fields)

instance ToJSON ClientStateUnitsDeliver where toJSON value = Object (KM.fromList (concat [[("deliver", toJSON (clientStateUnitsDeliverDeliver value))], optionalPair "correlationId" (clientStateUnitsDeliverCorrelationId value), [("payload", toJSON (clientStateUnitsDeliverPayload value))]]))

data ClientStateUnitsAnswer = ClientStateUnitsAnswer
  { clientStateUnitsAnswerAnswer :: Text,
    clientStateUnitsAnswerNth :: Integer,
    clientStateUnitsAnswerReply :: Text,
    clientStateUnitsAnswerPayload :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsAnswer where parseJSON = withObject "ClientStateUnitsAnswer" (\fields -> ClientStateUnitsAnswer <$> (fields .: "answer") <*> (fields .: "nth") <*> (fields .: "reply") <*> (fields .: "payload") <* onlyMembers ["answer", "nth", "reply", "payload"] fields)

instance ToJSON ClientStateUnitsAnswer where toJSON value = Object (KM.fromList (concat [[("answer", toJSON (clientStateUnitsAnswerAnswer value))], [("nth", toJSON (clientStateUnitsAnswerNth value))], [("reply", toJSON (clientStateUnitsAnswerReply value))], [("payload", toJSON (clientStateUnitsAnswerPayload value))]]))

data ClientStateUnitsQueueReply = ClientStateUnitsQueueReply
  { clientStateUnitsQueueReplyQueueReply :: Text,
    clientStateUnitsQueueReplyResponse :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsQueueReply where parseJSON = withObject "ClientStateUnitsQueueReply" (\fields -> ClientStateUnitsQueueReply <$> (fields .: "queueReply") <*> (fields .: "response") <* onlyMembers ["queueReply", "response"] fields)

instance ToJSON ClientStateUnitsQueueReply where toJSON value = Object (KM.fromList (concat [[("queueReply", toJSON (clientStateUnitsQueueReplyQueueReply value))], [("response", toJSON (clientStateUnitsQueueReplyResponse value))]]))

data ClientStateUnitsInvoke = ClientStateUnitsInvoke
  { clientStateUnitsInvokeInvoke :: Text,
    clientStateUnitsInvokeOf :: Text,
    clientStateUnitsInvokeArgs :: KM.KeyMap Value
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsInvoke where parseJSON = withObject "ClientStateUnitsInvoke" (\fields -> ClientStateUnitsInvoke <$> (fields .: "invoke") <*> (fields .: "of") <*> (fields .: "args") <* onlyMembers ["invoke", "of", "args"] fields)

instance ToJSON ClientStateUnitsInvoke where toJSON value = Object (KM.fromList (concat [[("invoke", toJSON (clientStateUnitsInvokeInvoke value))], [("of", toJSON (clientStateUnitsInvokeOf value))], [("args", toJSON (clientStateUnitsInvokeArgs value))]]))

data ClientStateUnitsStepsItemPass = MkClientStateUnitsStepsItemPass
  { clientStateUnitsStepsItemPassPass :: ClientStateUnitsPass
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsStepsItemPass where parseJSON = withObject "ClientStateUnitsStepsItemPass" (\fields -> MkClientStateUnitsStepsItemPass <$> (fields .: "pass") <* onlyMembers ["pass"] fields)

instance ToJSON ClientStateUnitsStepsItemPass where toJSON value = Object (KM.fromList (concat [[("pass", toJSON (clientStateUnitsStepsItemPassPass value))]]))

data ClientStateUnitsDispose = ClientStateUnitsDispose
  { clientStateUnitsDisposeDispose :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsDispose where parseJSON = withObject "ClientStateUnitsDispose" (\fields -> ClientStateUnitsDispose <$> (fields .: "dispose") <* onlyMembers ["dispose"] fields)

instance ToJSON ClientStateUnitsDispose where toJSON value = Object (KM.fromList (concat [[("dispose", toJSON (clientStateUnitsDisposeDispose value))]]))

data ClientStateUnitsAnswerSearch = ClientStateUnitsAnswerSearch
  { clientStateUnitsAnswerSearchAnswerSearch :: Integer,
    clientStateUnitsAnswerSearchResults :: Maybe [Text]
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsAnswerSearch where parseJSON = withObject "ClientStateUnitsAnswerSearch" (\fields -> ClientStateUnitsAnswerSearch <$> (fields .: "answerSearch") <*> (fields .: "results") <* onlyMembers ["answerSearch", "results"] fields)

instance ToJSON ClientStateUnitsAnswerSearch where toJSON value = Object (KM.fromList (concat [[("answerSearch", toJSON (clientStateUnitsAnswerSearchAnswerSearch value))], [("results", toJSON (clientStateUnitsAnswerSearchResults value))]]))

data ClientStateUnitsExpect = ClientStateUnitsExpect
  { clientStateUnitsExpectExpect :: KM.KeyMap (KM.KeyMap Value)
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsExpect where parseJSON = withObject "ClientStateUnitsExpect" (\fields -> ClientStateUnitsExpect <$> (fields .: "expect") <* onlyMembers ["expect"] fields)

instance ToJSON ClientStateUnitsExpect where toJSON value = Object (KM.fromList (concat [[("expect", toJSON (clientStateUnitsExpectExpect value))]]))

data ClientStateUnitsSentPayloads = ClientStateUnitsSentPayloads
  { clientStateUnitsSentPayloadsSent :: Text,
    clientStateUnitsSentPayloadsPayloads :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsSentPayloads where parseJSON = withObject "ClientStateUnitsSentPayloads" (\fields -> ClientStateUnitsSentPayloads <$> (fields .: "sent") <*> (fields .: "payloads") <* onlyMembers ["sent", "payloads"] fields)

instance ToJSON ClientStateUnitsSentPayloads where toJSON value = Object (KM.fromList (concat [[("sent", toJSON (clientStateUnitsSentPayloadsSent value))], [("payloads", toJSON (clientStateUnitsSentPayloadsPayloads value))]]))

data ClientStateUnitsSentCount = ClientStateUnitsSentCount
  { clientStateUnitsSentCountSent :: Text,
    clientStateUnitsSentCountCount :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsSentCount where parseJSON = withObject "ClientStateUnitsSentCount" (\fields -> ClientStateUnitsSentCount <$> (fields .: "sent") <*> (fields .: "count") <* onlyMembers ["sent", "count"] fields)

instance ToJSON ClientStateUnitsSentCount where toJSON value = Object (KM.fromList (concat [[("sent", toJSON (clientStateUnitsSentCountSent value))], [("count", toJSON (clientStateUnitsSentCountCount value))]]))

data ClientStateUnitsNothingSent = ClientStateUnitsNothingSent deriving (Eq, Show)

instance FromJSON ClientStateUnitsNothingSent where parseJSON = withObject "ClientStateUnitsNothingSent" (\fields -> pure ClientStateUnitsNothingSent <* constant fields "nothingSent" (Bool True) <* onlyMembers ["nothingSent"] fields)

instance ToJSON ClientStateUnitsNothingSent where toJSON _ = Object (KM.fromList (concat [[("nothingSent", Bool True)]]))

clientStateUnitsNothingSentNothingSent :: ClientStateUnitsNothingSent -> Bool
clientStateUnitsNothingSentNothingSent _ = True

data ClientStateUnitsCorrelationIdObject = MkClientStateUnitsCorrelationIdObject
  { clientStateUnitsCorrelationIdObjectSent :: Text,
    clientStateUnitsCorrelationIdObjectNth :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsCorrelationIdObject where parseJSON = withObject "ClientStateUnitsCorrelationIdObject" (\fields -> MkClientStateUnitsCorrelationIdObject <$> (fields .: "sent") <*> (fields .: "nth") <* onlyMembers ["sent", "nth"] fields)

instance ToJSON ClientStateUnitsCorrelationIdObject where toJSON value = Object (KM.fromList (concat [[("sent", toJSON (clientStateUnitsCorrelationIdObjectSent value))], [("nth", toJSON (clientStateUnitsCorrelationIdObjectNth value))]]))

data ClientStateUnitsCorrelationId = ClientStateUnitsCorrelationIdString Text | ClientStateUnitsCorrelationIdObject ClientStateUnitsCorrelationIdObject deriving (Eq, Show)

instance FromJSON ClientStateUnitsCorrelationId where parseJSON = \value -> readMember "ClientStateUnitsCorrelationId" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsCorrelationIdString <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["sent", "nth"], signatureAllowed = Just ["sent", "nth"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsCorrelationIdObject <$> parseJSON value)] value

instance ToJSON ClientStateUnitsCorrelationId where
  toJSON (ClientStateUnitsCorrelationIdString value) = toJSON value
  toJSON (ClientStateUnitsCorrelationIdObject value) = toJSON value

data ClientStateUnitsHeardItem = ClientStateUnitsHeardItem
  { clientStateUnitsHeardItemChannel :: Text,
    clientStateUnitsHeardItemCorrelationId :: Maybe ClientStateUnitsCorrelationId,
    clientStateUnitsHeardItemPayload :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsHeardItem where parseJSON = withObject "ClientStateUnitsHeardItem" (\fields -> ClientStateUnitsHeardItem <$> (fields .: "channel") <*> optional fields "correlationId" <*> (fields .: "payload") <* onlyMembers ["channel", "correlationId", "payload"] fields)

instance ToJSON ClientStateUnitsHeardItem where toJSON value = Object (KM.fromList (concat [[("channel", toJSON (clientStateUnitsHeardItemChannel value))], optionalPair "correlationId" (clientStateUnitsHeardItemCorrelationId value), [("payload", toJSON (clientStateUnitsHeardItemPayload value))]]))

data ClientStateUnitsHeard = ClientStateUnitsHeard
  { clientStateUnitsHeardHeard :: [ClientStateUnitsHeardItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsHeard where parseJSON = withObject "ClientStateUnitsHeard" (\fields -> ClientStateUnitsHeard <$> (fields .: "heard") <* onlyMembers ["heard"] fields)

instance ToJSON ClientStateUnitsHeard where toJSON value = Object (KM.fromList (concat [[("heard", toJSON (clientStateUnitsHeardHeard value))]]))

data ClientStateUnitsEnded = ClientStateUnitsEnded
  { clientStateUnitsEndedEnded :: KM.KeyMap [Text]
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsEnded where parseJSON = withObject "ClientStateUnitsEnded" (\fields -> ClientStateUnitsEnded <$> (fields .: "ended") <* onlyMembers ["ended"] fields)

instance ToJSON ClientStateUnitsEnded where toJSON value = Object (KM.fromList (concat [[("ended", toJSON (clientStateUnitsEndedEnded value))]]))

data ClientStateUnitsBusDestroyed = ClientStateUnitsBusDestroyed
  { clientStateUnitsBusDestroyedBusDestroyed :: Bool
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsBusDestroyed where parseJSON = withObject "ClientStateUnitsBusDestroyed" (\fields -> ClientStateUnitsBusDestroyed <$> (fields .: "busDestroyed") <* onlyMembers ["busDestroyed"] fields)

instance ToJSON ClientStateUnitsBusDestroyed where toJSON value = Object (KM.fromList (concat [[("busDestroyed", toJSON (clientStateUnitsBusDestroyedBusDestroyed value))]]))

data ClientStateUnitsSearched = ClientStateUnitsSearched
  { clientStateUnitsSearchedSearched :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsSearched where parseJSON = withObject "ClientStateUnitsSearched" (\fields -> ClientStateUnitsSearched <$> (fields .: "searched") <* onlyMembers ["searched"] fields)

instance ToJSON ClientStateUnitsSearched where toJSON value = Object (KM.fromList (concat [[("searched", toJSON (clientStateUnitsSearchedSearched value))]]))

data ClientStateUnitsStepsItem = ClientStateUnitsStepsItemString | ClientStateUnitsStepsItemSay ClientStateUnitsSay | ClientStateUnitsStepsItemDeliver ClientStateUnitsDeliver | ClientStateUnitsStepsItemAnswer ClientStateUnitsAnswer | ClientStateUnitsStepsItemQueueReply ClientStateUnitsQueueReply | ClientStateUnitsStepsItemInvoke ClientStateUnitsInvoke | ClientStateUnitsStepsItemPass ClientStateUnitsStepsItemPass | ClientStateUnitsStepsItemDispose ClientStateUnitsDispose | ClientStateUnitsStepsItemAnswerSearch ClientStateUnitsAnswerSearch | ClientStateUnitsStepsItemExpect ClientStateUnitsExpect | ClientStateUnitsStepsItemSentPayloads ClientStateUnitsSentPayloads | ClientStateUnitsStepsItemSentCount ClientStateUnitsSentCount | ClientStateUnitsStepsItemNothingSent ClientStateUnitsNothingSent | ClientStateUnitsStepsItemHeard ClientStateUnitsHeard | ClientStateUnitsStepsItemEnded ClientStateUnitsEnded | ClientStateUnitsStepsItemBusDestroyed ClientStateUnitsBusDestroyed | ClientStateUnitsStepsItemSearched ClientStateUnitsSearched deriving (Eq, Show)

instance FromJSON ClientStateUnitsStepsItem where parseJSON = \value -> readMember "ClientStateUnitsStepsItem" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Just [String "settle"]}], pure ClientStateUnitsStepsItemString), ([Signature {signatureKind = ObjectKind, signatureRequired = ["say", "payload"], signatureAllowed = Just ["say", "correlationId", "payload"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemSay <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["deliver", "payload"], signatureAllowed = Just ["deliver", "correlationId", "payload"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemDeliver <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["answer", "nth", "reply", "payload"], signatureAllowed = Just ["answer", "nth", "reply", "payload"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemAnswer <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["queueReply", "response"], signatureAllowed = Just ["queueReply", "response"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemQueueReply <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["invoke", "of", "args"], signatureAllowed = Just ["invoke", "of", "args"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemInvoke <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["pass"], signatureAllowed = Just ["pass"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemPass <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["dispose"], signatureAllowed = Just ["dispose"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemDispose <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["answerSearch", "results"], signatureAllowed = Just ["answerSearch", "results"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemAnswerSearch <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["expect"], signatureAllowed = Just ["expect"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemExpect <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["sent", "payloads"], signatureAllowed = Just ["sent", "payloads"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemSentPayloads <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["sent", "count"], signatureAllowed = Just ["sent", "count"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemSentCount <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["nothingSent"], signatureAllowed = Just ["nothingSent"], signatureFixed = [("nothingSent", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemNothingSent <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["heard"], signatureAllowed = Just ["heard"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemHeard <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["ended"], signatureAllowed = Just ["ended"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemEnded <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["busDestroyed"], signatureAllowed = Just ["busDestroyed"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemBusDestroyed <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["searched"], signatureAllowed = Just ["searched"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientStateUnitsStepsItemSearched <$> parseJSON value)] value

instance ToJSON ClientStateUnitsStepsItem where
  toJSON ClientStateUnitsStepsItemString = String "settle"
  toJSON (ClientStateUnitsStepsItemSay value) = toJSON value
  toJSON (ClientStateUnitsStepsItemDeliver value) = toJSON value
  toJSON (ClientStateUnitsStepsItemAnswer value) = toJSON value
  toJSON (ClientStateUnitsStepsItemQueueReply value) = toJSON value
  toJSON (ClientStateUnitsStepsItemInvoke value) = toJSON value
  toJSON (ClientStateUnitsStepsItemPass value) = toJSON value
  toJSON (ClientStateUnitsStepsItemDispose value) = toJSON value
  toJSON (ClientStateUnitsStepsItemAnswerSearch value) = toJSON value
  toJSON (ClientStateUnitsStepsItemExpect value) = toJSON value
  toJSON (ClientStateUnitsStepsItemSentPayloads value) = toJSON value
  toJSON (ClientStateUnitsStepsItemSentCount value) = toJSON value
  toJSON (ClientStateUnitsStepsItemNothingSent value) = toJSON value
  toJSON (ClientStateUnitsStepsItemHeard value) = toJSON value
  toJSON (ClientStateUnitsStepsItemEnded value) = toJSON value
  toJSON (ClientStateUnitsStepsItemBusDestroyed value) = toJSON value
  toJSON (ClientStateUnitsStepsItemSearched value) = toJSON value

data ClientStateUnitsCasesItem = ClientStateUnitsCasesItem
  { clientStateUnitsCasesItemUnit :: Text,
    clientStateUnitsCasesItemCase :: Text,
    clientStateUnitsCasesItemTransport :: ClientStateUnitsTransport,
    clientStateUnitsCasesItemMade :: KM.KeyMap ClientStateUnitsMadeValue,
    clientStateUnitsCasesItemListen :: Maybe [Text],
    clientStateUnitsCasesItemSteps :: [ClientStateUnitsStepsItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsCasesItem where parseJSON = withObject "ClientStateUnitsCasesItem" (\fields -> ClientStateUnitsCasesItem <$> (fields .: "unit") <*> (fields .: "case") <*> (fields .: "transport") <*> (fields .: "made") <*> optional fields "listen" <*> (fields .: "steps") <* onlyMembers ["unit", "case", "transport", "made", "listen", "steps"] fields)

instance ToJSON ClientStateUnitsCasesItem where toJSON value = Object (KM.fromList (concat [[("unit", toJSON (clientStateUnitsCasesItemUnit value))], [("case", toJSON (clientStateUnitsCasesItemCase value))], [("transport", toJSON (clientStateUnitsCasesItemTransport value))], [("made", toJSON (clientStateUnitsCasesItemMade value))], optionalPair "listen" (clientStateUnitsCasesItemListen value), [("steps", toJSON (clientStateUnitsCasesItemSteps value))]]))

data ClientStateUnitsTable = ClientStateUnitsTable
  { clientStateUnitsTableComment :: Text,
    clientStateUnitsTableFixtures :: ClientStateUnitsFixtures,
    clientStateUnitsTableCases :: [ClientStateUnitsCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientStateUnitsTable where parseJSON = withObject "ClientStateUnitsTable" (\fields -> ClientStateUnitsTable <$> (fields .: "$comment") <*> (fields .: "fixtures") <*> (fields .: "cases") <* onlyMembers ["$comment", "fixtures", "cases"] fields)

instance ToJSON ClientStateUnitsTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (clientStateUnitsTableComment value))], [("fixtures", toJSON (clientStateUnitsTableFixtures value))], [("cases", toJSON (clientStateUnitsTableCases value))]]))

data ClientSurfaceShapes = ClientSurfaceShapes
  { clientSurfaceShapesPromise :: Text,
    clientSurfaceShapesStream :: Text,
    clientSurfaceShapesDelegation :: Text,
    clientSurfaceShapesUpload :: Text,
    clientSurfaceShapesCache :: Text,
    clientSurfaceShapesSignal :: Text,
    clientSurfaceShapesCount :: Text,
    clientSurfaceShapesEvents :: Text,
    clientSurfaceShapesClaims :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceShapes where parseJSON = withObject "ClientSurfaceShapes" (\fields -> ClientSurfaceShapes <$> (fields .: "promise") <*> (fields .: "stream") <*> (fields .: "delegation") <*> (fields .: "upload") <*> (fields .: "cache") <*> (fields .: "signal") <*> (fields .: "count") <*> (fields .: "events") <*> (fields .: "claims") <* onlyMembers ["promise", "stream", "delegation", "upload", "cache", "signal", "count", "events", "claims"] fields)

instance ToJSON ClientSurfaceShapes where toJSON value = Object (KM.fromList (concat [[("promise", toJSON (clientSurfaceShapesPromise value))], [("stream", toJSON (clientSurfaceShapesStream value))], [("delegation", toJSON (clientSurfaceShapesDelegation value))], [("upload", toJSON (clientSurfaceShapesUpload value))], [("cache", toJSON (clientSurfaceShapesCache value))], [("signal", toJSON (clientSurfaceShapesSignal value))], [("count", toJSON (clientSurfaceShapesCount value))], [("events", toJSON (clientSurfaceShapesEvents value))], [("claims", toJSON (clientSurfaceShapesClaims value))]]))

data ClientSurfaceVia = ClientSurfaceVia
  { clientSurfaceViaRequest :: Text,
    clientSurfaceViaEmit :: Text,
    clientSurfaceViaLocal :: Text,
    clientSurfaceViaContent :: Text,
    clientSurfaceViaGateway :: Text,
    clientSurfaceViaObserves :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceVia where parseJSON = withObject "ClientSurfaceVia" (\fields -> ClientSurfaceVia <$> (fields .: "request") <*> (fields .: "emit") <*> (fields .: "local") <*> (fields .: "content") <*> (fields .: "gateway") <*> (fields .: "observes") <* onlyMembers ["request", "emit", "local", "content", "gateway", "observes"] fields)

instance ToJSON ClientSurfaceVia where toJSON value = Object (KM.fromList (concat [[("request", toJSON (clientSurfaceViaRequest value))], [("emit", toJSON (clientSurfaceViaEmit value))], [("local", toJSON (clientSurfaceViaLocal value))], [("content", toJSON (clientSurfaceViaContent value))], [("gateway", toJSON (clientSurfaceViaGateway value))], [("observes", toJSON (clientSurfaceViaObserves value))]]))

data ClientSurfaceFixtures = ClientSurfaceFixtures
  { clientSurfaceFixturesContext :: Value,
    clientSurfaceFixturesSelector :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceFixtures where parseJSON = withObject "ClientSurfaceFixtures" (\fields -> ClientSurfaceFixtures <$> (fields .: "context") <*> (fields .: "selector") <* onlyMembers ["context", "selector"] fields)

instance ToJSON ClientSurfaceFixtures where toJSON value = Object (KM.fromList (concat [[("context", toJSON (clientSurfaceFixturesContext value))], [("selector", toJSON (clientSurfaceFixturesSelector value))]]))

data ClientSurfaceShape = ClientSurfaceShapePromise | ClientSurfaceShapeStream | ClientSurfaceShapeDelegation | ClientSurfaceShapeUpload | ClientSurfaceShapeCache | ClientSurfaceShapeSignal | ClientSurfaceShapeCount | ClientSurfaceShapeEvents | ClientSurfaceShapeClaims deriving (Eq, Show)

instance FromJSON ClientSurfaceShape where parseJSON = \value -> if value == String "promise" then pure ClientSurfaceShapePromise else if value == String "stream" then pure ClientSurfaceShapeStream else if value == String "delegation" then pure ClientSurfaceShapeDelegation else if value == String "upload" then pure ClientSurfaceShapeUpload else if value == String "cache" then pure ClientSurfaceShapeCache else if value == String "signal" then pure ClientSurfaceShapeSignal else if value == String "count" then pure ClientSurfaceShapeCount else if value == String "events" then pure ClientSurfaceShapeEvents else if value == String "claims" then pure ClientSurfaceShapeClaims else fail "unknown enumeration member"

instance ToJSON ClientSurfaceShape where
  toJSON ClientSurfaceShapePromise = String "promise"
  toJSON ClientSurfaceShapeStream = String "stream"
  toJSON ClientSurfaceShapeDelegation = String "delegation"
  toJSON ClientSurfaceShapeUpload = String "upload"
  toJSON ClientSurfaceShapeCache = String "cache"
  toJSON ClientSurfaceShapeSignal = String "signal"
  toJSON ClientSurfaceShapeCount = String "count"
  toJSON ClientSurfaceShapeEvents = String "events"
  toJSON ClientSurfaceShapeClaims = String "claims"

clientSurfaceShapeText :: ClientSurfaceShape -> Text
clientSurfaceShapeText ClientSurfaceShapePromise = "promise"
clientSurfaceShapeText ClientSurfaceShapeStream = "stream"
clientSurfaceShapeText ClientSurfaceShapeDelegation = "delegation"
clientSurfaceShapeText ClientSurfaceShapeUpload = "upload"
clientSurfaceShapeText ClientSurfaceShapeCache = "cache"
clientSurfaceShapeText ClientSurfaceShapeSignal = "signal"
clientSurfaceShapeText ClientSurfaceShapeCount = "count"
clientSurfaceShapeText ClientSurfaceShapeEvents = "events"
clientSurfaceShapeText ClientSurfaceShapeClaims = "claims"

data ClientSurfaceRequest = ClientSurfaceRequest
  { clientSurfaceRequestRequest :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceRequest where parseJSON = withObject "ClientSurfaceRequest" (\fields -> ClientSurfaceRequest <$> (fields .: "request") <* onlyMembers ["request"] fields)

instance ToJSON ClientSurfaceRequest where toJSON value = Object (KM.fromList (concat [[("request", toJSON (clientSurfaceRequestRequest value))]]))

data ClientSurfaceEmit = ClientSurfaceEmit
  { clientSurfaceEmitEmit :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceEmit where parseJSON = withObject "ClientSurfaceEmit" (\fields -> ClientSurfaceEmit <$> (fields .: "emit") <* onlyMembers ["emit"] fields)

instance ToJSON ClientSurfaceEmit where toJSON value = Object (KM.fromList (concat [[("emit", toJSON (clientSurfaceEmitEmit value))]]))

data ClientSurfaceLocal = ClientSurfaceLocal
  { clientSurfaceLocalLocal :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceLocal where parseJSON = withObject "ClientSurfaceLocal" (\fields -> ClientSurfaceLocal <$> (fields .: "local") <* onlyMembers ["local"] fields)

instance ToJSON ClientSurfaceLocal where toJSON value = Object (KM.fromList (concat [[("local", toJSON (clientSurfaceLocalLocal value))]]))

data ClientSurfaceContent = ClientSurfaceContent
  { clientSurfaceContentContent :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceContent where parseJSON = withObject "ClientSurfaceContent" (\fields -> ClientSurfaceContent <$> (fields .: "content") <* onlyMembers ["content"] fields)

instance ToJSON ClientSurfaceContent where toJSON value = Object (KM.fromList (concat [[("content", toJSON (clientSurfaceContentContent value))]]))

data ClientSurfaceGateway = ClientSurfaceGateway
  { clientSurfaceGatewayGateway :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceGateway where parseJSON = withObject "ClientSurfaceGateway" (\fields -> ClientSurfaceGateway <$> (fields .: "gateway") <* onlyMembers ["gateway"] fields)

instance ToJSON ClientSurfaceGateway where toJSON value = Object (KM.fromList (concat [[("gateway", toJSON (clientSurfaceGatewayGateway value))]]))

data ClientSurfaceObserves = ClientSurfaceObserves
  { clientSurfaceObservesObserves :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceObserves where parseJSON = withObject "ClientSurfaceObserves" (\fields -> ClientSurfaceObserves <$> (fields .: "observes") <* onlyMembers ["observes"] fields)

instance ToJSON ClientSurfaceObserves where toJSON value = Object (KM.fromList (concat [[("observes", toJSON (clientSurfaceObservesObserves value))]]))

data ClientSurfaceItemVia = ClientSurfaceItemViaRequest ClientSurfaceRequest | ClientSurfaceItemViaEmit ClientSurfaceEmit | ClientSurfaceItemViaLocal ClientSurfaceLocal | ClientSurfaceItemViaContent ClientSurfaceContent | ClientSurfaceItemViaGateway ClientSurfaceGateway | ClientSurfaceItemViaObserves ClientSurfaceObserves deriving (Eq, Show)

instance FromJSON ClientSurfaceItemVia where parseJSON = \value -> readMember "ClientSurfaceItemVia" [([Signature {signatureKind = ObjectKind, signatureRequired = ["request"], signatureAllowed = Just ["request"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceItemViaRequest <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["emit"], signatureAllowed = Just ["emit"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceItemViaEmit <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["local"], signatureAllowed = Just ["local"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceItemViaLocal <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["content"], signatureAllowed = Just ["content"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceItemViaContent <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["gateway"], signatureAllowed = Just ["gateway"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceItemViaGateway <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["observes"], signatureAllowed = Just ["observes"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceItemViaObserves <$> parseJSON value)] value

instance ToJSON ClientSurfaceItemVia where
  toJSON (ClientSurfaceItemViaRequest value) = toJSON value
  toJSON (ClientSurfaceItemViaEmit value) = toJSON value
  toJSON (ClientSurfaceItemViaLocal value) = toJSON value
  toJSON (ClientSurfaceItemViaContent value) = toJSON value
  toJSON (ClientSurfaceItemViaGateway value) = toJSON value
  toJSON (ClientSurfaceItemViaObserves value) = toJSON value

data ClientSurfaceValueSchema = ClientSurfaceValueSchema
  { clientSurfaceValueSchemaTypeParameter :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceValueSchema where parseJSON = withObject "ClientSurfaceValueSchema" (\fields -> ClientSurfaceValueSchema <$> (fields .: "typeParameter") <* onlyMembers ["typeParameter"] fields)

instance ToJSON ClientSurfaceValueSchema where toJSON value = Object (KM.fromList (concat [[("typeParameter", toJSON (clientSurfaceValueSchemaTypeParameter value))]]))

data ClientSurfaceByMember = ClientSurfaceByMember
  { clientSurfaceByMemberMember :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceByMember where parseJSON = withObject "ClientSurfaceByMember" (\fields -> ClientSurfaceByMember <$> (fields .: "member") <* onlyMembers ["member"] fields)

instance ToJSON ClientSurfaceByMember where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceByMemberMember value))]]))

data ClientSurfaceByParameter = ClientSurfaceByParameter
  { clientSurfaceByParameterParameter :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceByParameter where parseJSON = withObject "ClientSurfaceByParameter" (\fields -> ClientSurfaceByParameter <$> (fields .: "parameter") <* onlyMembers ["parameter"] fields)

instance ToJSON ClientSurfaceByParameter where toJSON value = Object (KM.fromList (concat [[("parameter", toJSON (clientSurfaceByParameterParameter value))]]))

data ClientSurfaceBy = ClientSurfaceByByMember ClientSurfaceByMember | ClientSurfaceByByParameter ClientSurfaceByParameter deriving (Eq, Show)

instance FromJSON ClientSurfaceBy where parseJSON = \value -> readMember "ClientSurfaceBy" [([Signature {signatureKind = ObjectKind, signatureRequired = ["member"], signatureAllowed = Just ["member"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceByByMember <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["parameter"], signatureAllowed = Just ["parameter"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceByByParameter <$> parseJSON value)] value

instance ToJSON ClientSurfaceBy where
  toJSON (ClientSurfaceByByMember value) = toJSON value
  toJSON (ClientSurfaceByByParameter value) = toJSON value

data ClientSurfaceIn = ClientSurfaceInTakes | ClientSurfaceInChannels | ClientSurfaceInRequest | ClientSurfaceInResult deriving (Eq, Show)

instance FromJSON ClientSurfaceIn where parseJSON = \value -> if value == String "takes" then pure ClientSurfaceInTakes else if value == String "channels" then pure ClientSurfaceInChannels else if value == String "request" then pure ClientSurfaceInRequest else if value == String "result" then pure ClientSurfaceInResult else fail "unknown enumeration member"

instance ToJSON ClientSurfaceIn where
  toJSON ClientSurfaceInTakes = String "takes"
  toJSON ClientSurfaceInChannels = String "channels"
  toJSON ClientSurfaceInRequest = String "request"
  toJSON ClientSurfaceInResult = String "result"

clientSurfaceInText :: ClientSurfaceIn -> Text
clientSurfaceInText ClientSurfaceInTakes = "takes"
clientSurfaceInText ClientSurfaceInChannels = "channels"
clientSurfaceInText ClientSurfaceInRequest = "request"
clientSurfaceInText ClientSurfaceInResult = "result"

data ClientSurfaceDecided = ClientSurfaceDecided
  { clientSurfaceDecidedBy :: ClientSurfaceBy,
    clientSurfaceDecidedIn :: ClientSurfaceIn
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceDecided where parseJSON = withObject "ClientSurfaceDecided" (\fields -> ClientSurfaceDecided <$> (fields .: "by") <*> (fields .: "in") <* onlyMembers ["by", "in"] fields)

instance ToJSON ClientSurfaceDecided where toJSON value = Object (KM.fromList (concat [[("by", toJSON (clientSurfaceDecidedBy value))], [("in", toJSON (clientSurfaceDecidedIn value))]]))

data ClientSurfaceItemValueSchema = ClientSurfaceItemValueSchema
  { clientSurfaceItemValueSchemaDecided :: ClientSurfaceDecided
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceItemValueSchema where parseJSON = withObject "ClientSurfaceItemValueSchema" (\fields -> ClientSurfaceItemValueSchema <$> (fields .: "decided") <* onlyMembers ["decided"] fields)

instance ToJSON ClientSurfaceItemValueSchema where toJSON value = Object (KM.fromList (concat [[("decided", toJSON (clientSurfaceItemValueSchemaDecided value))]]))

data ClientSurfaceTypeArgumentsValue = ClientSurfaceTypeArgumentsValueTypeParameter ClientSurfaceValueSchema | ClientSurfaceTypeArgumentsValueDecided ClientSurfaceItemValueSchema deriving (Eq, Show)

instance FromJSON ClientSurfaceTypeArgumentsValue where parseJSON = \value -> readMember "ClientSurfaceTypeArgumentsValue" [([Signature {signatureKind = ObjectKind, signatureRequired = ["typeParameter"], signatureAllowed = Just ["typeParameter"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceTypeArgumentsValueTypeParameter <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["decided"], signatureAllowed = Just ["decided"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceTypeArgumentsValueDecided <$> parseJSON value)] value

instance ToJSON ClientSurfaceTypeArgumentsValue where
  toJSON (ClientSurfaceTypeArgumentsValueTypeParameter value) = toJSON value
  toJSON (ClientSurfaceTypeArgumentsValueDecided value) = toJSON value

data ClientSurfaceReference = ClientSurfaceReference
  { clientSurfaceReferenceRef :: Text,
    clientSurfaceReferenceTypeArguments :: Maybe (KM.KeyMap ClientSurfaceTypeArgumentsValue)
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceReference where parseJSON = withObject "ClientSurfaceReference" (\fields -> ClientSurfaceReference <$> (fields .: "$ref") <*> optional fields "typeArguments" <* onlyMembers ["$ref", "typeArguments"] fields)

instance ToJSON ClientSurfaceReference where toJSON value = Object (KM.fromList (concat [[("$ref", toJSON (clientSurfaceReferenceRef value))], optionalPair "typeArguments" (clientSurfaceReferenceTypeArguments value)]))

data ClientSurfaceType = ClientSurfaceTypeInteger | ClientSurfaceTypeString | ClientSurfaceTypeBoolean deriving (Eq, Show)

instance FromJSON ClientSurfaceType where parseJSON = \value -> if value == String "integer" then pure ClientSurfaceTypeInteger else if value == String "string" then pure ClientSurfaceTypeString else if value == String "boolean" then pure ClientSurfaceTypeBoolean else fail "unknown enumeration member"

instance ToJSON ClientSurfaceType where
  toJSON ClientSurfaceTypeInteger = String "integer"
  toJSON ClientSurfaceTypeString = String "string"
  toJSON ClientSurfaceTypeBoolean = String "boolean"

clientSurfaceTypeText :: ClientSurfaceType -> Text
clientSurfaceTypeText ClientSurfaceTypeInteger = "integer"
clientSurfaceTypeText ClientSurfaceTypeString = "string"
clientSurfaceTypeText ClientSurfaceTypeBoolean = "boolean"

data ClientSurfaceScalar = ClientSurfaceScalar
  { clientSurfaceScalarType :: ClientSurfaceType,
    clientSurfaceScalarMinimum :: Maybe Integer,
    clientSurfaceScalarMaximum :: Maybe Integer,
    clientSurfaceScalarFormat :: Bool,
    clientSurfaceScalarDescription :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceScalar where parseJSON = withObject "ClientSurfaceScalar" (\fields -> ClientSurfaceScalar <$> (fields .: "type") <*> optional fields "minimum" <*> optional fields "maximum" <*> statedConstant fields "format" (String "date-time") <*> (fields .: "description") <* onlyMembers ["type", "minimum", "maximum", "format", "description"] fields)

instance ToJSON ClientSurfaceScalar where toJSON value = Object (KM.fromList (concat [[("type", toJSON (clientSurfaceScalarType value))], optionalPair "minimum" (clientSurfaceScalarMinimum value), optionalPair "maximum" (clientSurfaceScalarMaximum value), if clientSurfaceScalarFormat value then [("format", String "date-time")] else [], [("description", toJSON (clientSurfaceScalarDescription value))]]))

data ClientSurfaceSchema = ClientSurfaceSchemaReference ClientSurfaceReference | ClientSurfaceSchemaScalar ClientSurfaceScalar | ClientSurfaceSchemaTypeParameter ClientSurfaceValueSchema | ClientSurfaceSchemaDecided ClientSurfaceItemValueSchema deriving (Eq, Show)

instance FromJSON ClientSurfaceSchema where parseJSON = \value -> readMember "ClientSurfaceSchema" [([Signature {signatureKind = ObjectKind, signatureRequired = ["$ref"], signatureAllowed = Just ["$ref", "typeArguments"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceSchemaReference <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "description"], signatureAllowed = Just ["type", "minimum", "maximum", "format", "description"], signatureFixed = [("format", [String "date-time"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceSchemaScalar <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["typeParameter"], signatureAllowed = Just ["typeParameter"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceSchemaTypeParameter <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["decided"], signatureAllowed = Just ["decided"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceSchemaDecided <$> parseJSON value)] value

instance ToJSON ClientSurfaceSchema where
  toJSON (ClientSurfaceSchemaReference value) = toJSON value
  toJSON (ClientSurfaceSchemaScalar value) = toJSON value
  toJSON (ClientSurfaceSchemaTypeParameter value) = toJSON value
  toJSON (ClientSurfaceSchemaDecided value) = toJSON value

data ClientSurfaceValue = ClientSurfaceValue
  { clientSurfaceValueParameter :: Text,
    clientSurfaceValueSchema :: Maybe ClientSurfaceSchema,
    clientSurfaceValueRequired :: Bool,
    clientSurfaceValueAbsent :: Maybe Bool,
    clientSurfaceValueRefused :: Maybe ClientSurfaceReference
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceValue where parseJSON = withObject "ClientSurfaceValue" (\fields -> ClientSurfaceValue <$> (fields .: "parameter") <*> optional fields "schema" <*> (fields .: "required") <*> optional fields "absent" <*> optional fields "refused" <* onlyMembers ["parameter", "schema", "required", "absent", "refused"] fields)

instance ToJSON ClientSurfaceValue where toJSON value = Object (KM.fromList (concat [[("parameter", toJSON (clientSurfaceValueParameter value))], optionalPair "schema" (clientSurfaceValueSchema value), [("required", toJSON (clientSurfaceValueRequired value))], optionalPair "absent" (clientSurfaceValueAbsent value), optionalPair "refused" (clientSurfaceValueRefused value)]))

data ClientSurfaceCallback = ClientSurfaceCallback
  { clientSurfaceCallbackParameter :: Text,
    clientSurfaceCallbackCalls :: ClientSurfaceSchema,
    clientSurfaceCallbackRequired :: Bool,
    clientSurfaceCallbackReturns :: Maybe ClientSurfaceSchema
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceCallback where parseJSON = withObject "ClientSurfaceCallback" (\fields -> ClientSurfaceCallback <$> (fields .: "parameter") <*> (fields .: "calls") <*> (fields .: "required") <*> (fields .: "returns") <* onlyMembers ["parameter", "calls", "required", "returns"] fields)

instance ToJSON ClientSurfaceCallback where toJSON value = Object (KM.fromList (concat [[("parameter", toJSON (clientSurfaceCallbackParameter value))], [("calls", toJSON (clientSurfaceCallbackCalls value))], [("required", toJSON (clientSurfaceCallbackRequired value))], [("returns", toJSON (clientSurfaceCallbackReturns value))]]))

data ClientSurfaceParametersItem = ClientSurfaceParametersItemValue ClientSurfaceValue | ClientSurfaceParametersItemCallback ClientSurfaceCallback deriving (Eq, Show)

instance FromJSON ClientSurfaceParametersItem where parseJSON = \value -> readMember "ClientSurfaceParametersItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["parameter", "required"], signatureAllowed = Just ["parameter", "schema", "required", "absent", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceParametersItemValue <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["parameter", "calls", "returns", "required"], signatureAllowed = Just ["parameter", "calls", "required", "returns"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceParametersItemCallback <$> parseJSON value)] value

instance ToJSON ClientSurfaceParametersItem where
  toJSON (ClientSurfaceParametersItemValue value) = toJSON value
  toJSON (ClientSurfaceParametersItemCallback value) = toJSON value

data ClientSurfaceThenItemRequest = MkClientSurfaceThenItemRequest
  { clientSurfaceThenItemRequestRequest :: Text,
    clientSurfaceThenItemRequestSends :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceThenItemRequest where parseJSON = withObject "ClientSurfaceThenItemRequest" (\fields -> MkClientSurfaceThenItemRequest <$> (fields .: "request") <*> (fields .: "sends") <* onlyMembers ["request", "sends"] fields)

instance ToJSON ClientSurfaceThenItemRequest where toJSON value = Object (KM.fromList (concat [[("request", toJSON (clientSurfaceThenItemRequestRequest value))], [("sends", toJSON (clientSurfaceThenItemRequestSends value))]]))

data ClientSurfaceThenItemContent = MkClientSurfaceThenItemContent
  { clientSurfaceThenItemContentContent :: Text,
    clientSurfaceThenItemContentSends :: Value
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceThenItemContent where parseJSON = withObject "ClientSurfaceThenItemContent" (\fields -> MkClientSurfaceThenItemContent <$> (fields .: "content") <*> (fields .: "sends") <* onlyMembers ["content", "sends"] fields)

instance ToJSON ClientSurfaceThenItemContent where toJSON value = Object (KM.fromList (concat [[("content", toJSON (clientSurfaceThenItemContentContent value))], [("sends", toJSON (clientSurfaceThenItemContentSends value))]]))

data ClientSurfaceThenItem = ClientSurfaceThenItemRequest ClientSurfaceThenItemRequest | ClientSurfaceThenItemContent ClientSurfaceThenItemContent deriving (Eq, Show)

instance FromJSON ClientSurfaceThenItem where parseJSON = \value -> readMember "ClientSurfaceThenItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["request", "sends"], signatureAllowed = Just ["request", "sends"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceThenItemRequest <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["content", "sends"], signatureAllowed = Just ["content", "sends"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceThenItemContent <$> parseJSON value)] value

instance ToJSON ClientSurfaceThenItem where
  toJSON (ClientSurfaceThenItemRequest value) = toJSON value
  toJSON (ClientSurfaceThenItemContent value) = toJSON value

data ClientSurfaceCasesItem = ClientSurfaceCasesItem
  { clientSurfaceCasesItemWhy :: Maybe Text,
    clientSurfaceCasesItemArgs :: Value,
    clientSurfaceCasesItemSends :: Value,
    clientSurfaceCasesItemAnswers :: Maybe Value,
    clientSurfaceCasesItemThen :: Maybe [ClientSurfaceThenItem],
    clientSurfaceCasesItemCorrelationId :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceCasesItem where parseJSON = withObject "ClientSurfaceCasesItem" (\fields -> ClientSurfaceCasesItem <$> optional fields "why" <*> (fields .: "args") <*> (fields .: "sends") <*> optional fields "answers" <*> optional fields "then" <*> optional fields "correlationId" <* onlyMembers ["why", "args", "sends", "answers", "then", "correlationId"] fields)

instance ToJSON ClientSurfaceCasesItem where toJSON value = Object (KM.fromList (concat [optionalPair "why" (clientSurfaceCasesItemWhy value), [("args", toJSON (clientSurfaceCasesItemArgs value))], [("sends", toJSON (clientSurfaceCasesItemSends value))], optionalPair "answers" (clientSurfaceCasesItemAnswers value), optionalPair "then" (clientSurfaceCasesItemThen value), optionalPair "correlationId" (clientSurfaceCasesItemCorrelationId value)]))

data ClientSurfaceMethodsItem = ClientSurfaceMethodsItem
  { clientSurfaceMethodsItemMethod :: Text,
    clientSurfaceMethodsItemShape :: ClientSurfaceShape,
    clientSurfaceMethodsItemVia :: ClientSurfaceItemVia,
    clientSurfaceMethodsItemParameters :: [ClientSurfaceParametersItem],
    clientSurfaceMethodsItemReturns :: Maybe ClientSurfaceSchema,
    clientSurfaceMethodsItemCases :: [ClientSurfaceCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceMethodsItem where parseJSON = withObject "ClientSurfaceMethodsItem" (\fields -> ClientSurfaceMethodsItem <$> (fields .: "method") <*> (fields .: "shape") <*> (fields .: "via") <*> (fields .: "parameters") <*> (fields .: "returns") <*> (fields .: "cases") <* onlyMembers ["method", "shape", "via", "parameters", "returns", "cases"] fields)

instance ToJSON ClientSurfaceMethodsItem where toJSON value = Object (KM.fromList (concat [[("method", toJSON (clientSurfaceMethodsItemMethod value))], [("shape", toJSON (clientSurfaceMethodsItemShape value))], [("via", toJSON (clientSurfaceMethodsItemVia value))], [("parameters", toJSON (clientSurfaceMethodsItemParameters value))], [("returns", toJSON (clientSurfaceMethodsItemReturns value))], [("cases", toJSON (clientSurfaceMethodsItemCases value))]]))

data ClientSurfaceNamespacesItem = ClientSurfaceNamespacesItem
  { clientSurfaceNamespacesItemNamespace :: Text,
    clientSurfaceNamespacesItemDocs :: Text,
    clientSurfaceNamespacesItemMethods :: [ClientSurfaceMethodsItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceNamespacesItem where parseJSON = withObject "ClientSurfaceNamespacesItem" (\fields -> ClientSurfaceNamespacesItem <$> (fields .: "namespace") <*> (fields .: "docs") <*> (fields .: "methods") <* onlyMembers ["namespace", "docs", "methods"] fields)

instance ToJSON ClientSurfaceNamespacesItem where toJSON value = Object (KM.fromList (concat [[("namespace", toJSON (clientSurfaceNamespacesItemNamespace value))], [("docs", toJSON (clientSurfaceNamespacesItemDocs value))], [("methods", toJSON (clientSurfaceNamespacesItemMethods value))]]))

data ClientSurfaceNamedValue = ClientSurfaceNamedValue
  { clientSurfaceNamedValueName :: Text,
    clientSurfaceNamedValueWhy :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceNamedValue where parseJSON = withObject "ClientSurfaceNamedValue" (\fields -> ClientSurfaceNamedValue <$> (fields .: "name") <*> (fields .: "why") <* onlyMembers ["name", "why"] fields)

instance ToJSON ClientSurfaceNamedValue where toJSON value = Object (KM.fromList (concat [[("name", toJSON (clientSurfaceNamedValueName value))], [("why", toJSON (clientSurfaceNamedValueWhy value))]]))

data ClientSurfaceGivesValue = MkClientSurfaceGivesValue
  { clientSurfaceGivesValueSchema :: Maybe ClientSurfaceSchema,
    clientSurfaceGivesValueAbsent :: Maybe Bool
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceGivesValue where parseJSON = withObject "ClientSurfaceGivesValue" (\fields -> MkClientSurfaceGivesValue <$> optional fields "schema" <*> optional fields "absent" <* constant fields "form" (String "value") <* onlyMembers ["form", "schema", "absent"] fields)

instance ToJSON ClientSurfaceGivesValue where toJSON value = Object (KM.fromList (concat [[("form", String "value")], optionalPair "schema" (clientSurfaceGivesValueSchema value), optionalPair "absent" (clientSurfaceGivesValueAbsent value)]))

clientSurfaceGivesValueForm :: ClientSurfaceGivesValue -> Text
clientSurfaceGivesValueForm _ = "value"

data ClientSurfaceWatched = ClientSurfaceWatched
  { clientSurfaceWatchedSchema :: Maybe ClientSurfaceSchema,
    clientSurfaceWatchedAbsent :: Maybe Bool
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceWatched where parseJSON = withObject "ClientSurfaceWatched" (\fields -> ClientSurfaceWatched <$> optional fields "schema" <*> optional fields "absent" <* constant fields "form" (String "watched") <* onlyMembers ["form", "schema", "absent"] fields)

instance ToJSON ClientSurfaceWatched where toJSON value = Object (KM.fromList (concat [[("form", String "watched")], optionalPair "schema" (clientSurfaceWatchedSchema value), optionalPair "absent" (clientSurfaceWatchedAbsent value)]))

clientSurfaceWatchedForm :: ClientSurfaceWatched -> Text
clientSurfaceWatchedForm _ = "watched"

data ClientSurfaceStream = ClientSurfaceStream
  { clientSurfaceStreamSchema :: Maybe ClientSurfaceSchema
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceStream where parseJSON = withObject "ClientSurfaceStream" (\fields -> ClientSurfaceStream <$> optional fields "schema" <* constant fields "form" (String "stream") <* onlyMembers ["form", "schema"] fields)

instance ToJSON ClientSurfaceStream where toJSON value = Object (KM.fromList (concat [[("form", String "stream")], optionalPair "schema" (clientSurfaceStreamSchema value)]))

clientSurfaceStreamForm :: ClientSurfaceStream -> Text
clientSurfaceStreamForm _ = "stream"

data ClientSurfaceSettles = ClientSurfaceSettles deriving (Eq, Show)

instance FromJSON ClientSurfaceSettles where parseJSON = withObject "ClientSurfaceSettles" (\fields -> pure ClientSurfaceSettles <* constant fields "form" (String "settles") <* onlyMembers ["form"] fields)

instance ToJSON ClientSurfaceSettles where toJSON _ = Object (KM.fromList (concat [[("form", String "settles")]]))

clientSurfaceSettlesForm :: ClientSurfaceSettles -> Text
clientSurfaceSettlesForm _ = "settles"

data ClientSurfaceCancels = ClientSurfaceCancels deriving (Eq, Show)

instance FromJSON ClientSurfaceCancels where parseJSON = withObject "ClientSurfaceCancels" (\fields -> pure ClientSurfaceCancels <* constant fields "form" (String "cancels") <* onlyMembers ["form"] fields)

instance ToJSON ClientSurfaceCancels where toJSON _ = Object (KM.fromList (concat [[("form", String "cancels")]]))

clientSurfaceCancelsForm :: ClientSurfaceCancels -> Text
clientSurfaceCancelsForm _ = "cancels"

data ClientSurfaceHanded = ClientSurfaceHanded
  { clientSurfaceHandedHanded :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceHanded where parseJSON = withObject "ClientSurfaceHanded" (\fields -> ClientSurfaceHanded <$> (fields .: "handed") <* onlyMembers ["handed"] fields)

instance ToJSON ClientSurfaceHanded where toJSON value = Object (KM.fromList (concat [[("handed", toJSON (clientSurfaceHandedHanded value))]]))

data ClientSurfaceReturnsFunction = MkClientSurfaceReturnsFunction
  { clientSurfaceReturnsFunctionFunction :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceReturnsFunction where parseJSON = withObject "ClientSurfaceReturnsFunction" (\fields -> MkClientSurfaceReturnsFunction <$> (fields .: "function") <* onlyMembers ["function"] fields)

instance ToJSON ClientSurfaceReturnsFunction where toJSON value = Object (KM.fromList (concat [[("function", toJSON (clientSurfaceReturnsFunctionFunction value))]]))

data ClientSurfaceReturnsStream = MkClientSurfaceReturnsStream
  { clientSurfaceReturnsStreamStream :: ClientSurfaceSchema,
    clientSurfaceReturnsStreamRefused :: Maybe ClientSurfaceReference
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceReturnsStream where parseJSON = withObject "ClientSurfaceReturnsStream" (\fields -> MkClientSurfaceReturnsStream <$> (fields .: "stream") <*> optional fields "refused" <* onlyMembers ["stream", "refused"] fields)

instance ToJSON ClientSurfaceReturnsStream where toJSON value = Object (KM.fromList (concat [[("stream", toJSON (clientSurfaceReturnsStreamStream value))], optionalPair "refused" (clientSurfaceReturnsStreamRefused value)]))

data ClientSurfaceItems = ClientSurfaceItems
  { clientSurfaceItemsList :: ClientSurfaceSchema
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceItems where parseJSON = withObject "ClientSurfaceItems" (\fields -> ClientSurfaceItems <$> (fields .: "list") <* onlyMembers ["list"] fields)

instance ToJSON ClientSurfaceItems where toJSON value = Object (KM.fromList (concat [[("list", toJSON (clientSurfaceItemsList value))]]))

data ClientSurfaceReturns = ClientSurfaceReturnsReference ClientSurfaceReference | ClientSurfaceReturnsScalar ClientSurfaceScalar | ClientSurfaceReturnsTypeParameter ClientSurfaceValueSchema | ClientSurfaceReturnsDecided ClientSurfaceItemValueSchema | ClientSurfaceReturnsHanded ClientSurfaceHanded | ClientSurfaceReturnsFunction ClientSurfaceReturnsFunction | ClientSurfaceReturnsStream ClientSurfaceReturnsStream | ClientSurfaceReturnsItems ClientSurfaceItems deriving (Eq, Show)

instance FromJSON ClientSurfaceReturns where parseJSON = \value -> readMember "ClientSurfaceReturns" [([Signature {signatureKind = ObjectKind, signatureRequired = ["$ref"], signatureAllowed = Just ["$ref", "typeArguments"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceReturnsReference <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["type", "description"], signatureAllowed = Just ["type", "minimum", "maximum", "format", "description"], signatureFixed = [("format", [String "date-time"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceReturnsScalar <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["typeParameter"], signatureAllowed = Just ["typeParameter"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceReturnsTypeParameter <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["decided"], signatureAllowed = Just ["decided"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceReturnsDecided <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["handed"], signatureAllowed = Just ["handed"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceReturnsHanded <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["function"], signatureAllowed = Just ["function"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceReturnsFunction <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["stream"], signatureAllowed = Just ["stream", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceReturnsStream <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["list"], signatureAllowed = Just ["list"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceReturnsItems <$> parseJSON value)] value

instance ToJSON ClientSurfaceReturns where
  toJSON (ClientSurfaceReturnsReference value) = toJSON value
  toJSON (ClientSurfaceReturnsScalar value) = toJSON value
  toJSON (ClientSurfaceReturnsTypeParameter value) = toJSON value
  toJSON (ClientSurfaceReturnsDecided value) = toJSON value
  toJSON (ClientSurfaceReturnsHanded value) = toJSON value
  toJSON (ClientSurfaceReturnsFunction value) = toJSON value
  toJSON (ClientSurfaceReturnsStream value) = toJSON value
  toJSON (ClientSurfaceReturnsItems value) = toJSON value

data ClientSurfaceSignature = ClientSurfaceSignature
  { clientSurfaceSignatureParameters :: [ClientSurfaceParametersItem],
    clientSurfaceSignatureReturns :: Maybe ClientSurfaceReturns,
    clientSurfaceSignatureAbsent :: Maybe Bool
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceSignature where parseJSON = withObject "ClientSurfaceSignature" (\fields -> ClientSurfaceSignature <$> (fields .: "parameters") <*> (fields .: "returns") <*> optional fields "absent" <* onlyMembers ["parameters", "returns", "absent"] fields)

instance ToJSON ClientSurfaceSignature where toJSON value = Object (KM.fromList (concat [[("parameters", toJSON (clientSurfaceSignatureParameters value))], [("returns", toJSON (clientSurfaceSignatureReturns value))], optionalPair "absent" (clientSurfaceSignatureAbsent value)]))

data ClientSurfaceFunction = ClientSurfaceFunction
  { clientSurfaceFunctionSignature :: Maybe ClientSurfaceSignature
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceFunction where parseJSON = withObject "ClientSurfaceFunction" (\fields -> ClientSurfaceFunction <$> optional fields "signature" <* constant fields "form" (String "function") <* onlyMembers ["form", "signature"] fields)

instance ToJSON ClientSurfaceFunction where toJSON value = Object (KM.fromList (concat [[("form", String "function")], optionalPair "signature" (clientSurfaceFunctionSignature value)]))

clientSurfaceFunctionForm :: ClientSurfaceFunction -> Text
clientSurfaceFunctionForm _ = "function"

data ClientSurfaceGives = ClientSurfaceGivesValue ClientSurfaceGivesValue | ClientSurfaceGivesWatched ClientSurfaceWatched | ClientSurfaceGivesStream ClientSurfaceStream | ClientSurfaceGivesSettles ClientSurfaceSettles | ClientSurfaceGivesCancels ClientSurfaceCancels | ClientSurfaceGivesFunction ClientSurfaceFunction deriving (Eq, Show)

instance FromJSON ClientSurfaceGives where parseJSON = \value -> readMember "ClientSurfaceGives" [([Signature {signatureKind = ObjectKind, signatureRequired = ["form"], signatureAllowed = Just ["form", "schema", "absent"], signatureFixed = [("form", [String "value"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceGivesValue <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["form"], signatureAllowed = Just ["form", "schema", "absent"], signatureFixed = [("form", [String "watched"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceGivesWatched <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["form"], signatureAllowed = Just ["form", "schema"], signatureFixed = [("form", [String "stream"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceGivesStream <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["form"], signatureAllowed = Just ["form"], signatureFixed = [("form", [String "settles"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceGivesSettles <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["form"], signatureAllowed = Just ["form"], signatureFixed = [("form", [String "cancels"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceGivesCancels <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["form"], signatureAllowed = Just ["form", "signature"], signatureFixed = [("form", [String "function"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceGivesFunction <$> parseJSON value)] value

instance ToJSON ClientSurfaceGives where
  toJSON (ClientSurfaceGivesValue value) = toJSON value
  toJSON (ClientSurfaceGivesWatched value) = toJSON value
  toJSON (ClientSurfaceGivesStream value) = toJSON value
  toJSON (ClientSurfaceGivesSettles value) = toJSON value
  toJSON (ClientSurfaceGivesCancels value) = toJSON value
  toJSON (ClientSurfaceGivesFunction value) = toJSON value

data ClientSurfaceMembersItem = ClientSurfaceMembersItem
  { clientSurfaceMembersItemMember :: Text,
    clientSurfaceMembersItemNamed :: Maybe (KM.KeyMap ClientSurfaceNamedValue),
    clientSurfaceMembersItemTakes :: Maybe (KM.KeyMap Text),
    clientSurfaceMembersItemGives :: ClientSurfaceGives
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceMembersItem where parseJSON = withObject "ClientSurfaceMembersItem" (\fields -> ClientSurfaceMembersItem <$> (fields .: "member") <*> optional fields "named" <*> optional fields "takes" <*> (fields .: "gives") <* onlyMembers ["member", "named", "takes", "gives"] fields)

instance ToJSON ClientSurfaceMembersItem where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceMembersItemMember value))], optionalPair "named" (clientSurfaceMembersItemNamed value), optionalPair "takes" (clientSurfaceMembersItemTakes value), [("gives", toJSON (clientSurfaceMembersItemGives value))]]))

data ClientSurfaceWorkerItem = ClientSurfaceWorkerItem
  { clientSurfaceWorkerItemHanded :: Text,
    clientSurfaceWorkerItemDocs :: Text,
    clientSurfaceWorkerItemRecord :: Maybe Text,
    clientSurfaceWorkerItemMembers :: [ClientSurfaceMembersItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceWorkerItem where parseJSON = withObject "ClientSurfaceWorkerItem" (\fields -> ClientSurfaceWorkerItem <$> (fields .: "handed") <*> (fields .: "docs") <*> optional fields "record" <*> (fields .: "members") <* onlyMembers ["handed", "docs", "record", "members"] fields)

instance ToJSON ClientSurfaceWorkerItem where toJSON value = Object (KM.fromList (concat [[("handed", toJSON (clientSurfaceWorkerItemHanded value))], [("docs", toJSON (clientSurfaceWorkerItemDocs value))], optionalPair "record" (clientSurfaceWorkerItemRecord value), [("members", toJSON (clientSurfaceWorkerItemMembers value))]]))

data ClientSurfaceTypeParametersItem = ClientSurfaceTypeParametersItem
  { clientSurfaceTypeParametersItemName :: Text,
    clientSurfaceTypeParametersItemDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceTypeParametersItem where parseJSON = withObject "ClientSurfaceTypeParametersItem" (\fields -> ClientSurfaceTypeParametersItem <$> (fields .: "name") <*> (fields .: "docs") <* onlyMembers ["name", "docs"] fields)

instance ToJSON ClientSurfaceTypeParametersItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (clientSurfaceTypeParametersItemName value))], [("docs", toJSON (clientSurfaceTypeParametersItemDocs value))]]))

data ClientSurfaceItemMembersItem = ClientSurfaceItemMembersItem
  { clientSurfaceItemMembersItemMember :: Text,
    clientSurfaceItemMembersItemGives :: ClientSurfaceGives
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceItemMembersItem where parseJSON = withObject "ClientSurfaceItemMembersItem" (\fields -> ClientSurfaceItemMembersItem <$> (fields .: "member") <*> (fields .: "gives") <* onlyMembers ["member", "gives"] fields)

instance ToJSON ClientSurfaceItemMembersItem where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceItemMembersItemMember value))], [("gives", toJSON (clientSurfaceItemMembersItemGives value))]]))

data ClientSurfaceStateUnitsItem = ClientSurfaceStateUnitsItem
  { clientSurfaceStateUnitsItemUnit :: Text,
    clientSurfaceStateUnitsItemDocs :: Text,
    clientSurfaceStateUnitsItemMade :: KM.KeyMap Text,
    clientSurfaceStateUnitsItemMadeBy :: KM.KeyMap Text,
    clientSurfaceStateUnitsItemTypeParameters :: Maybe [ClientSurfaceTypeParametersItem],
    clientSurfaceStateUnitsItemMembers :: [ClientSurfaceItemMembersItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceStateUnitsItem where parseJSON = withObject "ClientSurfaceStateUnitsItem" (\fields -> ClientSurfaceStateUnitsItem <$> (fields .: "unit") <*> (fields .: "docs") <*> (fields .: "made") <*> (fields .: "madeBy") <*> optional fields "typeParameters" <*> (fields .: "members") <* onlyMembers ["unit", "docs", "made", "madeBy", "typeParameters", "members"] fields)

instance ToJSON ClientSurfaceStateUnitsItem where toJSON value = Object (KM.fromList (concat [[("unit", toJSON (clientSurfaceStateUnitsItemUnit value))], [("docs", toJSON (clientSurfaceStateUnitsItemDocs value))], [("made", toJSON (clientSurfaceStateUnitsItemMade value))], [("madeBy", toJSON (clientSurfaceStateUnitsItemMadeBy value))], optionalPair "typeParameters" (clientSurfaceStateUnitsItemTypeParameters value), [("members", toJSON (clientSurfaceStateUnitsItemMembers value))]]))

data ClientSurfaceWireMembersItem = ClientSurfaceWireMembersItem
  { clientSurfaceWireMembersItemMember :: Text,
    clientSurfaceWireMembersItemGives :: ClientSurfaceGives
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceWireMembersItem where parseJSON = withObject "ClientSurfaceWireMembersItem" (\fields -> ClientSurfaceWireMembersItem <$> (fields .: "member") <*> (fields .: "gives") <* onlyMembers ["member", "gives"] fields)

instance ToJSON ClientSurfaceWireMembersItem where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceWireMembersItemMember value))], [("gives", toJSON (clientSurfaceWireMembersItemGives value))]]))

data ClientSurfaceWire = ClientSurfaceWire
  { clientSurfaceWireDocs :: Text,
    clientSurfaceWireMade :: KM.KeyMap Text,
    clientSurfaceWireMembers :: [ClientSurfaceWireMembersItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceWire where parseJSON = withObject "ClientSurfaceWire" (\fields -> ClientSurfaceWire <$> (fields .: "docs") <*> (fields .: "made") <*> (fields .: "members") <* onlyMembers ["docs", "made", "members"] fields)

instance ToJSON ClientSurfaceWire where toJSON value = Object (KM.fromList (concat [[("docs", toJSON (clientSurfaceWireDocs value))], [("made", toJSON (clientSurfaceWireMade value))], [("members", toJSON (clientSurfaceWireMembers value))]]))

data ClientSurfaceStorageMembersItem = ClientSurfaceStorageMembersItem
  { clientSurfaceStorageMembersItemMember :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceStorageMembersItem where parseJSON = withObject "ClientSurfaceStorageMembersItem" (\fields -> ClientSurfaceStorageMembersItem <$> (fields .: "member") <* onlyMembers ["member"] fields)

instance ToJSON ClientSurfaceStorageMembersItem where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceStorageMembersItemMember value))]]))

data ClientSurfaceStorage = ClientSurfaceStorage
  { clientSurfaceStorageDocs :: Text,
    clientSurfaceStorageMade :: KM.KeyMap Text,
    clientSurfaceStorageMembers :: [ClientSurfaceStorageMembersItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceStorage where parseJSON = withObject "ClientSurfaceStorage" (\fields -> ClientSurfaceStorage <$> (fields .: "docs") <*> (fields .: "made") <*> (fields .: "members") <* onlyMembers ["docs", "made", "members"] fields)

instance ToJSON ClientSurfaceStorage where toJSON value = Object (KM.fromList (concat [[("docs", toJSON (clientSurfaceStorageDocs value))], [("made", toJSON (clientSurfaceStorageMade value))], [("members", toJSON (clientSurfaceStorageMembers value))]]))

data ClientSurfaceReader = ClientSurfaceReader
  { clientSurfaceReaderMember :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceReader where parseJSON = withObject "ClientSurfaceReader" (\fields -> ClientSurfaceReader <$> (fields .: "member") <* constant fields "kind" (String "reader") <* onlyMembers ["member", "kind"] fields)

instance ToJSON ClientSurfaceReader where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceReaderMember value))], [("kind", String "reader")]]))

clientSurfaceReaderKind :: ClientSurfaceReader -> Text
clientSurfaceReaderKind _ = "reader"

data ClientSurfaceModulesItemMembersItemFunction = MkClientSurfaceModulesItemMembersItemFunction
  { clientSurfaceModulesItemMembersItemFunctionMember :: Text,
    clientSurfaceModulesItemMembersItemFunctionNamed :: Maybe (KM.KeyMap Text)
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceModulesItemMembersItemFunction where parseJSON = withObject "ClientSurfaceModulesItemMembersItemFunction" (\fields -> MkClientSurfaceModulesItemMembersItemFunction <$> (fields .: "member") <*> optional fields "named" <* constant fields "kind" (String "function") <* onlyMembers ["member", "kind", "named"] fields)

instance ToJSON ClientSurfaceModulesItemMembersItemFunction where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceModulesItemMembersItemFunctionMember value))], [("kind", String "function")], optionalPair "named" (clientSurfaceModulesItemMembersItemFunctionNamed value)]))

clientSurfaceModulesItemMembersItemFunctionKind :: ClientSurfaceModulesItemMembersItemFunction -> Text
clientSurfaceModulesItemMembersItemFunctionKind _ = "function"

data ClientSurfaceModulesItemMembersItemType = MkClientSurfaceModulesItemMembersItemType
  { clientSurfaceModulesItemMembersItemTypeMember :: Text,
    clientSurfaceModulesItemMembersItemTypeNamed :: Maybe (KM.KeyMap Text),
    clientSurfaceModulesItemMembersItemTypeFieldsNamed :: Maybe (KM.KeyMap (KM.KeyMap Text)),
    clientSurfaceModulesItemMembersItemTypeFields :: Maybe [Text]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceModulesItemMembersItemType where parseJSON = withObject "ClientSurfaceModulesItemMembersItemType" (\fields -> MkClientSurfaceModulesItemMembersItemType <$> (fields .: "member") <*> optional fields "named" <*> optional fields "fieldsNamed" <*> optional fields "fields" <* constant fields "kind" (String "type") <* onlyMembers ["member", "kind", "named", "fieldsNamed", "fields"] fields)

instance ToJSON ClientSurfaceModulesItemMembersItemType where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceModulesItemMembersItemTypeMember value))], [("kind", String "type")], optionalPair "named" (clientSurfaceModulesItemMembersItemTypeNamed value), optionalPair "fieldsNamed" (clientSurfaceModulesItemMembersItemTypeFieldsNamed value), optionalPair "fields" (clientSurfaceModulesItemMembersItemTypeFields value)]))

clientSurfaceModulesItemMembersItemTypeKind :: ClientSurfaceModulesItemMembersItemType -> Text
clientSurfaceModulesItemMembersItemTypeKind _ = "type"

data ClientSurfaceNames = ClientSurfaceNames
  { clientSurfaceNamesRepliesOf :: [Text],
    clientSurfaceNamesChannels :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceNames where parseJSON = withObject "ClientSurfaceNames" (\fields -> ClientSurfaceNames <$> (fields .: "repliesOf") <*> (fields .: "channels") <* onlyMembers ["repliesOf", "channels"] fields)

instance ToJSON ClientSurfaceNames where toJSON value = Object (KM.fromList (concat [[("repliesOf", toJSON (clientSurfaceNamesRepliesOf value))], [("channels", toJSON (clientSurfaceNamesChannels value))]]))

data ClientSurfaceConstant = ClientSurfaceConstant
  { clientSurfaceConstantMember :: Text,
    clientSurfaceConstantNamed :: Maybe (KM.KeyMap Text),
    clientSurfaceConstantNames :: Maybe ClientSurfaceNames,
    clientSurfaceConstantValue :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceConstant where parseJSON = withObject "ClientSurfaceConstant" (\fields -> ClientSurfaceConstant <$> (fields .: "member") <*> optional fields "named" <*> optional fields "names" <*> optional fields "value" <* constant fields "kind" (String "constant") <* onlyMembers ["member", "kind", "named", "names", "value"] fields)

instance ToJSON ClientSurfaceConstant where toJSON value = Object (KM.fromList (concat [[("member", toJSON (clientSurfaceConstantMember value))], [("kind", String "constant")], optionalPair "named" (clientSurfaceConstantNamed value), optionalPair "names" (clientSurfaceConstantNames value), optionalPair "value" (clientSurfaceConstantValue value)]))

clientSurfaceConstantKind :: ClientSurfaceConstant -> Text
clientSurfaceConstantKind _ = "constant"

data ClientSurfaceModulesItemMembersItem = ClientSurfaceModulesItemMembersItemReader ClientSurfaceReader | ClientSurfaceModulesItemMembersItemFunction ClientSurfaceModulesItemMembersItemFunction | ClientSurfaceModulesItemMembersItemType ClientSurfaceModulesItemMembersItemType | ClientSurfaceModulesItemMembersItemConstant ClientSurfaceConstant deriving (Eq, Show)

instance FromJSON ClientSurfaceModulesItemMembersItem where parseJSON = \value -> readMember "ClientSurfaceModulesItemMembersItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["member", "kind"], signatureAllowed = Just ["member", "kind"], signatureFixed = [("kind", [String "reader"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceModulesItemMembersItemReader <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["member", "kind"], signatureAllowed = Just ["member", "kind", "named"], signatureFixed = [("kind", [String "function"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceModulesItemMembersItemFunction <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["member", "kind"], signatureAllowed = Just ["member", "kind", "named", "fieldsNamed", "fields"], signatureFixed = [("kind", [String "type"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceModulesItemMembersItemType <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["member", "kind"], signatureAllowed = Just ["member", "kind", "named", "names", "value"], signatureFixed = [("kind", [String "constant"])], signatureShape = Nothing, signatureValues = Nothing}], ClientSurfaceModulesItemMembersItemConstant <$> parseJSON value)] value

instance ToJSON ClientSurfaceModulesItemMembersItem where
  toJSON (ClientSurfaceModulesItemMembersItemReader value) = toJSON value
  toJSON (ClientSurfaceModulesItemMembersItemFunction value) = toJSON value
  toJSON (ClientSurfaceModulesItemMembersItemType value) = toJSON value
  toJSON (ClientSurfaceModulesItemMembersItemConstant value) = toJSON value

data ClientSurfaceModulesItem = ClientSurfaceModulesItem
  { clientSurfaceModulesItemModule :: Text,
    clientSurfaceModulesItemDocs :: Text,
    clientSurfaceModulesItemMembers :: [ClientSurfaceModulesItemMembersItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceModulesItem where parseJSON = withObject "ClientSurfaceModulesItem" (\fields -> ClientSurfaceModulesItem <$> (fields .: "module") <*> (fields .: "docs") <*> (fields .: "members") <* onlyMembers ["module", "docs", "members"] fields)

instance ToJSON ClientSurfaceModulesItem where toJSON value = Object (KM.fromList (concat [[("module", toJSON (clientSurfaceModulesItemModule value))], [("docs", toJSON (clientSurfaceModulesItemDocs value))], [("members", toJSON (clientSurfaceModulesItemMembers value))]]))

data ClientSurfaceClockItem = ClientSurfaceClockItem
  { clientSurfaceClockItemSource :: Text,
    clientSurfaceClockItemDocs :: Text,
    clientSurfaceClockItemTypeWords :: [Text],
    clientSurfaceClockItemOutside :: KM.KeyMap Text,
    clientSurfaceClockItemTakes :: KM.KeyMap (KM.KeyMap [Text])
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceClockItem where parseJSON = withObject "ClientSurfaceClockItem" (\fields -> ClientSurfaceClockItem <$> (fields .: "source") <*> (fields .: "docs") <*> (fields .: "typeWords") <*> (fields .: "outside") <*> (fields .: "takes") <* onlyMembers ["source", "docs", "typeWords", "outside", "takes"] fields)

instance ToJSON ClientSurfaceClockItem where toJSON value = Object (KM.fromList (concat [[("source", toJSON (clientSurfaceClockItemSource value))], [("docs", toJSON (clientSurfaceClockItemDocs value))], [("typeWords", toJSON (clientSurfaceClockItemTypeWords value))], [("outside", toJSON (clientSurfaceClockItemOutside value))], [("takes", toJSON (clientSurfaceClockItemTakes value))]]))

data ClientSurfaceTable = ClientSurfaceTable
  { clientSurfaceTableComment :: Text,
    clientSurfaceTableShapes :: ClientSurfaceShapes,
    clientSurfaceTableVia :: ClientSurfaceVia,
    clientSurfaceTableFixtures :: ClientSurfaceFixtures,
    clientSurfaceTableNamespaces :: [ClientSurfaceNamespacesItem],
    clientSurfaceTableWorker :: [ClientSurfaceWorkerItem],
    clientSurfaceTableStateUnits :: [ClientSurfaceStateUnitsItem],
    clientSurfaceTableWire :: ClientSurfaceWire,
    clientSurfaceTableStorage :: ClientSurfaceStorage,
    clientSurfaceTableModules :: [ClientSurfaceModulesItem],
    clientSurfaceTableClock :: [ClientSurfaceClockItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientSurfaceTable where parseJSON = withObject "ClientSurfaceTable" (\fields -> ClientSurfaceTable <$> (fields .: "$comment") <*> (fields .: "shapes") <*> (fields .: "via") <*> (fields .: "fixtures") <*> (fields .: "namespaces") <*> (fields .: "worker") <*> (fields .: "stateUnits") <*> (fields .: "wire") <*> (fields .: "storage") <*> (fields .: "modules") <*> (fields .: "clock") <* onlyMembers ["$comment", "shapes", "via", "fixtures", "namespaces", "worker", "stateUnits", "wire", "storage", "modules", "clock"] fields)

instance ToJSON ClientSurfaceTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (clientSurfaceTableComment value))], [("shapes", toJSON (clientSurfaceTableShapes value))], [("via", toJSON (clientSurfaceTableVia value))], [("fixtures", toJSON (clientSurfaceTableFixtures value))], [("namespaces", toJSON (clientSurfaceTableNamespaces value))], [("worker", toJSON (clientSurfaceTableWorker value))], [("stateUnits", toJSON (clientSurfaceTableStateUnits value))], [("wire", toJSON (clientSurfaceTableWire value))], [("storage", toJSON (clientSurfaceTableStorage value))], [("modules", toJSON (clientSurfaceTableModules value))], [("clock", toJSON (clientSurfaceTableClock value))]]))

data ClientTimingRetryBudget = ClientTimingRetryBudget
  { clientTimingRetryBudgetAttempts :: Integer,
    clientTimingRetryBudgetInitialDelayMs :: Integer,
    clientTimingRetryBudgetMaxDelayMs :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ClientTimingRetryBudget where parseJSON = withObject "ClientTimingRetryBudget" (\fields -> ClientTimingRetryBudget <$> (fields .: "attempts") <*> (fields .: "initialDelayMs") <*> (fields .: "maxDelayMs") <* onlyMembers ["attempts", "initialDelayMs", "maxDelayMs"] fields)

instance ToJSON ClientTimingRetryBudget where toJSON value = Object (KM.fromList (concat [[("attempts", toJSON (clientTimingRetryBudgetAttempts value))], [("initialDelayMs", toJSON (clientTimingRetryBudgetInitialDelayMs value))], [("maxDelayMs", toJSON (clientTimingRetryBudgetMaxDelayMs value))]]))

data ClientTimingItemValue = ClientTimingItemValueInteger Integer | ClientTimingItemValueObject ClientTimingRetryBudget deriving (Eq, Show)

instance FromJSON ClientTimingItemValue where parseJSON = \value -> readMember "ClientTimingItemValue" [([Signature {signatureKind = IntegerKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientTimingItemValueInteger <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["attempts", "initialDelayMs", "maxDelayMs"], signatureAllowed = Just ["attempts", "initialDelayMs", "maxDelayMs"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ClientTimingItemValueObject <$> parseJSON value)] value

instance ToJSON ClientTimingItemValue where
  toJSON (ClientTimingItemValueInteger value) = toJSON value
  toJSON (ClientTimingItemValueObject value) = toJSON value

data ClientTimingRecord = ClientTimingRecordClient | ClientTimingRecordTransport deriving (Eq, Show)

instance FromJSON ClientTimingRecord where parseJSON = \value -> if value == String "client" then pure ClientTimingRecordClient else if value == String "transport" then pure ClientTimingRecordTransport else fail "unknown enumeration member"

instance ToJSON ClientTimingRecord where
  toJSON ClientTimingRecordClient = String "client"
  toJSON ClientTimingRecordTransport = String "transport"

clientTimingRecordText :: ClientTimingRecord -> Text
clientTimingRecordText ClientTimingRecordClient = "client"
clientTimingRecordText ClientTimingRecordTransport = "transport"

data ClientTimingTimingItem = ClientTimingTimingItem
  { clientTimingTimingItemName :: Text,
    clientTimingTimingItemValue :: ClientTimingItemValue,
    clientTimingTimingItemRecord :: Maybe ClientTimingRecord,
    clientTimingTimingItemMember :: Maybe Text,
    clientTimingTimingItemDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON ClientTimingTimingItem where parseJSON = withObject "ClientTimingTimingItem" (\fields -> ClientTimingTimingItem <$> (fields .: "name") <*> (fields .: "value") <*> optional fields "record" <*> optional fields "member" <*> (fields .: "docs") <* onlyMembers ["name", "value", "record", "member", "docs"] fields)

instance ToJSON ClientTimingTimingItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (clientTimingTimingItemName value))], [("value", toJSON (clientTimingTimingItemValue value))], optionalPair "record" (clientTimingTimingItemRecord value), optionalPair "member" (clientTimingTimingItemMember value), [("docs", toJSON (clientTimingTimingItemDocs value))]]))

data ClientTimingTable = ClientTimingTable
  { clientTimingTableComment :: Text,
    clientTimingTableTiming :: [ClientTimingTimingItem]
  }
  deriving (Eq, Show)

instance FromJSON ClientTimingTable where parseJSON = withObject "ClientTimingTable" (\fields -> ClientTimingTable <$> (fields .: "$comment") <*> (fields .: "timing") <* onlyMembers ["$comment", "timing"] fields)

instance ToJSON ClientTimingTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (clientTimingTableComment value))], [("timing", toJSON (clientTimingTableTiming value))]]))

data ControlMethodsMethodsItem = ControlMethodsMethodsItem
  { controlMethodsMethodsItemName :: Text,
    controlMethodsMethodsItemParams :: Text,
    controlMethodsMethodsItemResult :: Text,
    controlMethodsMethodsItemExclusive :: Bool,
    controlMethodsMethodsItemSends :: [Text],
    controlMethodsMethodsItemDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON ControlMethodsMethodsItem where parseJSON = withObject "ControlMethodsMethodsItem" (\fields -> ControlMethodsMethodsItem <$> (fields .: "name") <*> (fields .: "params") <*> (fields .: "result") <*> (fields .: "exclusive") <*> (fields .: "sends") <*> (fields .: "docs") <* onlyMembers ["name", "params", "result", "exclusive", "sends", "docs"] fields)

instance ToJSON ControlMethodsMethodsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (controlMethodsMethodsItemName value))], [("params", toJSON (controlMethodsMethodsItemParams value))], [("result", toJSON (controlMethodsMethodsItemResult value))], [("exclusive", toJSON (controlMethodsMethodsItemExclusive value))], [("sends", toJSON (controlMethodsMethodsItemSends value))], [("docs", toJSON (controlMethodsMethodsItemDocs value))]]))

data ControlMethodsControlSender = ControlMethodsControlSenderClient | ControlMethodsControlSenderLauncher deriving (Eq, Show)

instance FromJSON ControlMethodsControlSender where parseJSON = \value -> if value == String "client" then pure ControlMethodsControlSenderClient else if value == String "launcher" then pure ControlMethodsControlSenderLauncher else fail "unknown enumeration member"

instance ToJSON ControlMethodsControlSender where
  toJSON ControlMethodsControlSenderClient = String "client"
  toJSON ControlMethodsControlSenderLauncher = String "launcher"

controlMethodsControlSenderText :: ControlMethodsControlSender -> Text
controlMethodsControlSenderText ControlMethodsControlSenderClient = "client"
controlMethodsControlSenderText ControlMethodsControlSenderLauncher = "launcher"

data ControlMethodsNotificationsItem = ControlMethodsNotificationsItem
  { controlMethodsNotificationsItemName :: Text,
    controlMethodsNotificationsItemFrom :: ControlMethodsControlSender,
    controlMethodsNotificationsItemParams :: Text,
    controlMethodsNotificationsItemDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON ControlMethodsNotificationsItem where parseJSON = withObject "ControlMethodsNotificationsItem" (\fields -> ControlMethodsNotificationsItem <$> (fields .: "name") <*> (fields .: "from") <*> (fields .: "params") <*> (fields .: "docs") <* onlyMembers ["name", "from", "params", "docs"] fields)

instance ToJSON ControlMethodsNotificationsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (controlMethodsNotificationsItemName value))], [("from", toJSON (controlMethodsNotificationsItemFrom value))], [("params", toJSON (controlMethodsNotificationsItemParams value))], [("docs", toJSON (controlMethodsNotificationsItemDocs value))]]))

data ControlMethodsTable = ControlMethodsTable
  { controlMethodsTableComment :: Text,
    controlMethodsTableApiVersion :: Text,
    controlMethodsTableErrorData :: Text,
    controlMethodsTableMethods :: [ControlMethodsMethodsItem],
    controlMethodsTableNotifications :: [ControlMethodsNotificationsItem]
  }
  deriving (Eq, Show)

instance FromJSON ControlMethodsTable where parseJSON = withObject "ControlMethodsTable" (\fields -> ControlMethodsTable <$> (fields .: "$comment") <*> (fields .: "apiVersion") <*> (fields .: "errorData") <*> (fields .: "methods") <*> (fields .: "notifications") <* onlyMembers ["$comment", "apiVersion", "errorData", "methods", "notifications"] fields)

instance ToJSON ControlMethodsTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (controlMethodsTableComment value))], [("apiVersion", toJSON (controlMethodsTableApiVersion value))], [("errorData", toJSON (controlMethodsTableErrorData value))], [("methods", toJSON (controlMethodsTableMethods value))], [("notifications", toJSON (controlMethodsTableNotifications value))]]))

data ControlRequestCasesResult = ControlRequestCasesResult
  { controlRequestCasesResultId :: Value
  }
  deriving (Eq, Show)

instance FromJSON ControlRequestCasesResult where parseJSON = withObject "ControlRequestCasesResult" (\fields -> ControlRequestCasesResult <$> (fields .: "id") <* constant fields "result" (Bool True) <* onlyMembers ["id", "result"] fields)

instance ToJSON ControlRequestCasesResult where toJSON value = Object (KM.fromList (concat [[("id", toJSON (controlRequestCasesResultId value))], [("result", Bool True)]]))

controlRequestCasesResultResult :: ControlRequestCasesResult -> Bool
controlRequestCasesResultResult _ = True

data ControlRequestCasesData = ControlRequestCasesData
  { controlRequestCasesDataCode :: Text,
    controlRequestCasesDataRetryable :: Bool,
    controlRequestCasesDataFields :: Maybe [Text],
    controlRequestCasesDataSupported :: Maybe [Text]
  }
  deriving (Eq, Show)

instance FromJSON ControlRequestCasesData where parseJSON = withObject "ControlRequestCasesData" (\fields -> ControlRequestCasesData <$> (fields .: "code") <*> (fields .: "retryable") <*> optional fields "fields" <*> optional fields "supported" <* onlyMembers ["code", "retryable", "fields", "supported"] fields)

instance ToJSON ControlRequestCasesData where toJSON value = Object (KM.fromList (concat [[("code", toJSON (controlRequestCasesDataCode value))], [("retryable", toJSON (controlRequestCasesDataRetryable value))], optionalPair "fields" (controlRequestCasesDataFields value), optionalPair "supported" (controlRequestCasesDataSupported value)]))

data ControlRequestCasesErrorError = ControlRequestCasesErrorError
  { controlRequestCasesErrorErrorCode :: Integer,
    controlRequestCasesErrorErrorData :: Maybe ControlRequestCasesData
  }
  deriving (Eq, Show)

instance FromJSON ControlRequestCasesErrorError where parseJSON = withObject "ControlRequestCasesErrorError" (\fields -> ControlRequestCasesErrorError <$> (fields .: "code") <*> optional fields "data" <* onlyMembers ["code", "data"] fields)

instance ToJSON ControlRequestCasesErrorError where toJSON value = Object (KM.fromList (concat [[("code", toJSON (controlRequestCasesErrorErrorCode value))], optionalPair "data" (controlRequestCasesErrorErrorData value)]))

data ControlRequestCasesError = ControlRequestCasesError
  { controlRequestCasesErrorId :: Maybe Value,
    controlRequestCasesErrorError :: ControlRequestCasesErrorError
  }
  deriving (Eq, Show)

instance FromJSON ControlRequestCasesError where parseJSON = withObject "ControlRequestCasesError" (\fields -> ControlRequestCasesError <$> (fields .: "id") <*> (fields .: "error") <* onlyMembers ["id", "error"] fields)

instance ToJSON ControlRequestCasesError where toJSON value = Object (KM.fromList (concat [[("id", toJSON (controlRequestCasesErrorId value))], [("error", toJSON (controlRequestCasesErrorError value))]]))

data ControlRequestCasesAnswer = ControlRequestCasesAnswerResult ControlRequestCasesResult | ControlRequestCasesAnswerError ControlRequestCasesError deriving (Eq, Show)

instance FromJSON ControlRequestCasesAnswer where parseJSON = \value -> readMember "ControlRequestCasesAnswer" [([Signature {signatureKind = ObjectKind, signatureRequired = ["id", "result"], signatureAllowed = Just ["id", "result"], signatureFixed = [("result", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], ControlRequestCasesAnswerResult <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["id", "error"], signatureAllowed = Just ["id", "error"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ControlRequestCasesAnswerError <$> parseJSON value)] value

instance ToJSON ControlRequestCasesAnswer where
  toJSON (ControlRequestCasesAnswerResult value) = toJSON value
  toJSON (ControlRequestCasesAnswerError value) = toJSON value

data ControlRequestCasesCasesItem = ControlRequestCasesCasesItem
  { controlRequestCasesCasesItemName :: Text,
    controlRequestCasesCasesItemLine :: Text,
    controlRequestCasesCasesItemAnswer :: Maybe ControlRequestCasesAnswer
  }
  deriving (Eq, Show)

instance FromJSON ControlRequestCasesCasesItem where parseJSON = withObject "ControlRequestCasesCasesItem" (\fields -> ControlRequestCasesCasesItem <$> (fields .: "name") <*> (fields .: "line") <*> (fields .: "answer") <* onlyMembers ["name", "line", "answer"] fields)

instance ToJSON ControlRequestCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (controlRequestCasesCasesItemName value))], [("line", toJSON (controlRequestCasesCasesItemLine value))], [("answer", toJSON (controlRequestCasesCasesItemAnswer value))]]))

data ControlRequestCasesTable = ControlRequestCasesTable
  { controlRequestCasesTableComment :: Text,
    controlRequestCasesTableCases :: [ControlRequestCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON ControlRequestCasesTable where parseJSON = withObject "ControlRequestCasesTable" (\fields -> ControlRequestCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON ControlRequestCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (controlRequestCasesTableComment value))], [("cases", toJSON (controlRequestCasesTableCases value))]]))

data FollowerFollowCasesRefusesItem = FollowerFollowCasesRefusesItem
  { followerFollowCasesRefusesItemLog :: Text,
    followerFollowCasesRefusesItemSequence :: Integer
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesRefusesItem where parseJSON = withObject "FollowerFollowCasesRefusesItem" (\fields -> FollowerFollowCasesRefusesItem <$> (fields .: "log") <*> (fields .: "sequence") <* onlyMembers ["log", "sequence"] fields)

instance ToJSON FollowerFollowCasesRefusesItem where toJSON value = Object (KM.fromList (concat [[("log", toJSON (followerFollowCasesRefusesItemLog value))], [("sequence", toJSON (followerFollowCasesRefusesItemSequence value))]]))

data FollowerFollowCasesFailsItem = FollowerFollowCasesFailsItem
  { followerFollowCasesFailsItemLog :: Text,
    followerFollowCasesFailsItemSequence :: Integer,
    followerFollowCasesFailsItemTimes :: Integer
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesFailsItem where parseJSON = withObject "FollowerFollowCasesFailsItem" (\fields -> FollowerFollowCasesFailsItem <$> (fields .: "log") <*> (fields .: "sequence") <*> (fields .: "times") <* onlyMembers ["log", "sequence", "times"] fields)

instance ToJSON FollowerFollowCasesFailsItem where toJSON value = Object (KM.fromList (concat [[("log", toJSON (followerFollowCasesFailsItemLog value))], [("sequence", toJSON (followerFollowCasesFailsItemSequence value))], [("times", toJSON (followerFollowCasesFailsItemTimes value))]]))

data FollowerFollowCasesFold = FollowerFollowCasesFold
  { followerFollowCasesFoldUses :: [Text],
    followerFollowCasesFoldRefuses :: [FollowerFollowCasesRefusesItem],
    followerFollowCasesFoldFails :: [FollowerFollowCasesFailsItem]
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesFold where parseJSON = withObject "FollowerFollowCasesFold" (\fields -> FollowerFollowCasesFold <$> (fields .: "uses") <*> (fields .: "refuses") <*> (fields .: "fails") <* onlyMembers ["uses", "refuses", "fails"] fields)

instance ToJSON FollowerFollowCasesFold where toJSON value = Object (KM.fromList (concat [[("uses", toJSON (followerFollowCasesFoldUses value))], [("refuses", toJSON (followerFollowCasesFoldRefuses value))], [("fails", toJSON (followerFollowCasesFoldFails value))]]))

data FollowerFollowCasesFollowsItem = FollowerFollowCasesFollowsItemResources | FollowerFollowCasesFollowsItemSystem deriving (Eq, Show)

instance FromJSON FollowerFollowCasesFollowsItem where parseJSON = \value -> if value == String "resources" then pure FollowerFollowCasesFollowsItemResources else if value == String "__system__" then pure FollowerFollowCasesFollowsItemSystem else fail "unknown enumeration member"

instance ToJSON FollowerFollowCasesFollowsItem where
  toJSON FollowerFollowCasesFollowsItemResources = String "resources"
  toJSON FollowerFollowCasesFollowsItemSystem = String "__system__"

followerFollowCasesFollowsItemText :: FollowerFollowCasesFollowsItem -> Text
followerFollowCasesFollowsItemText FollowerFollowCasesFollowsItemResources = "resources"
followerFollowCasesFollowsItemText FollowerFollowCasesFollowsItemSystem = "__system__"

data FollowerFollowCasesWithNoCursor = FollowerFollowCasesWithNoCursorFromTheFirst | FollowerFollowCasesWithNoCursorOwnStart deriving (Eq, Show)

instance FromJSON FollowerFollowCasesWithNoCursor where parseJSON = \value -> if value == String "from-the-first" then pure FollowerFollowCasesWithNoCursorFromTheFirst else if value == String "own-start" then pure FollowerFollowCasesWithNoCursorOwnStart else fail "unknown enumeration member"

instance ToJSON FollowerFollowCasesWithNoCursor where
  toJSON FollowerFollowCasesWithNoCursorFromTheFirst = String "from-the-first"
  toJSON FollowerFollowCasesWithNoCursorOwnStart = String "own-start"

followerFollowCasesWithNoCursorText :: FollowerFollowCasesWithNoCursor -> Text
followerFollowCasesWithNoCursorText FollowerFollowCasesWithNoCursorFromTheFirst = "from-the-first"
followerFollowCasesWithNoCursorText FollowerFollowCasesWithNoCursorOwnStart = "own-start"

data FollowerFollowCasesStart = FollowerFollowCasesStart deriving (Eq, Show)

instance FromJSON FollowerFollowCasesStart where parseJSON = withObject "FollowerFollowCasesStart" (\fields -> pure FollowerFollowCasesStart <* constant fields "start" (Bool True) <* onlyMembers ["start"] fields)

instance ToJSON FollowerFollowCasesStart where toJSON _ = Object (KM.fromList (concat [[("start", Bool True)]]))

followerFollowCasesStartStart :: FollowerFollowCasesStart -> Bool
followerFollowCasesStartStart _ = True

data FollowerFollowCasesRecordRecord = FollowerFollowCasesRecordRecord
  { followerFollowCasesRecordRecordLog :: Text,
    followerFollowCasesRecordRecordType :: Text
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesRecordRecord where parseJSON = withObject "FollowerFollowCasesRecordRecord" (\fields -> FollowerFollowCasesRecordRecord <$> (fields .: "log") <*> (fields .: "type") <* onlyMembers ["log", "type"] fields)

instance ToJSON FollowerFollowCasesRecordRecord where toJSON value = Object (KM.fromList (concat [[("log", toJSON (followerFollowCasesRecordRecordLog value))], [("type", toJSON (followerFollowCasesRecordRecordType value))]]))

data FollowerFollowCasesRecord = FollowerFollowCasesRecord
  { followerFollowCasesRecordRecord :: FollowerFollowCasesRecordRecord
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesRecord where parseJSON = withObject "FollowerFollowCasesRecord" (\fields -> FollowerFollowCasesRecord <$> (fields .: "record") <* onlyMembers ["record"] fields)

instance ToJSON FollowerFollowCasesRecord where toJSON value = Object (KM.fromList (concat [[("record", toJSON (followerFollowCasesRecordRecord value))]]))

data FollowerFollowCasesDeliver = FollowerFollowCasesDeliver
  { followerFollowCasesDeliverDeliver :: FollowerFollowCasesRefusesItem
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesDeliver where parseJSON = withObject "FollowerFollowCasesDeliver" (\fields -> FollowerFollowCasesDeliver <$> (fields .: "deliver") <* onlyMembers ["deliver"] fields)

instance ToJSON FollowerFollowCasesDeliver where toJSON value = Object (KM.fromList (concat [[("deliver", toJSON (followerFollowCasesDeliverDeliver value))]]))

data FollowerFollowCasesDrop = FollowerFollowCasesDrop deriving (Eq, Show)

instance FromJSON FollowerFollowCasesDrop where parseJSON = withObject "FollowerFollowCasesDrop" (\fields -> pure FollowerFollowCasesDrop <* constant fields "drop" (Bool True) <* onlyMembers ["drop"] fields)

instance ToJSON FollowerFollowCasesDrop where toJSON _ = Object (KM.fromList (concat [[("drop", Bool True)]]))

followerFollowCasesDropDrop :: FollowerFollowCasesDrop -> Bool
followerFollowCasesDropDrop _ = True

data FollowerFollowCasesReopen = FollowerFollowCasesReopen deriving (Eq, Show)

instance FromJSON FollowerFollowCasesReopen where parseJSON = withObject "FollowerFollowCasesReopen" (\fields -> pure FollowerFollowCasesReopen <* constant fields "reopen" (Bool True) <* onlyMembers ["reopen"] fields)

instance ToJSON FollowerFollowCasesReopen where toJSON _ = Object (KM.fromList (concat [[("reopen", Bool True)]]))

followerFollowCasesReopenReopen :: FollowerFollowCasesReopen -> Bool
followerFollowCasesReopenReopen _ = True

data FollowerFollowCasesStepsItem = FollowerFollowCasesStepsItemStart FollowerFollowCasesStart | FollowerFollowCasesStepsItemRecord FollowerFollowCasesRecord | FollowerFollowCasesStepsItemDeliver FollowerFollowCasesDeliver | FollowerFollowCasesStepsItemDrop FollowerFollowCasesDrop | FollowerFollowCasesStepsItemReopen FollowerFollowCasesReopen deriving (Eq, Show)

instance FromJSON FollowerFollowCasesStepsItem where parseJSON = \value -> readMember "FollowerFollowCasesStepsItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["start"], signatureAllowed = Just ["start"], signatureFixed = [("start", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], FollowerFollowCasesStepsItemStart <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["record"], signatureAllowed = Just ["record"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], FollowerFollowCasesStepsItemRecord <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["deliver"], signatureAllowed = Just ["deliver"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], FollowerFollowCasesStepsItemDeliver <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["drop"], signatureAllowed = Just ["drop"], signatureFixed = [("drop", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], FollowerFollowCasesStepsItemDrop <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["reopen"], signatureAllowed = Just ["reopen"], signatureFixed = [("reopen", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], FollowerFollowCasesStepsItemReopen <$> parseJSON value)] value

instance ToJSON FollowerFollowCasesStepsItem where
  toJSON (FollowerFollowCasesStepsItemStart value) = toJSON value
  toJSON (FollowerFollowCasesStepsItemRecord value) = toJSON value
  toJSON (FollowerFollowCasesStepsItemDeliver value) = toJSON value
  toJSON (FollowerFollowCasesStepsItemDrop value) = toJSON value
  toJSON (FollowerFollowCasesStepsItemReopen value) = toJSON value

data FollowerFollowCasesHow = FollowerFollowCasesHowApplied | FollowerFollowCasesHowNothing | FollowerFollowCasesHowRefused deriving (Eq, Show)

instance FromJSON FollowerFollowCasesHow where parseJSON = \value -> if value == String "applied" then pure FollowerFollowCasesHowApplied else if value == String "nothing" then pure FollowerFollowCasesHowNothing else if value == String "refused" then pure FollowerFollowCasesHowRefused else fail "unknown enumeration member"

instance ToJSON FollowerFollowCasesHow where
  toJSON FollowerFollowCasesHowApplied = String "applied"
  toJSON FollowerFollowCasesHowNothing = String "nothing"
  toJSON FollowerFollowCasesHowRefused = String "refused"

followerFollowCasesHowText :: FollowerFollowCasesHow -> Text
followerFollowCasesHowText FollowerFollowCasesHowApplied = "applied"
followerFollowCasesHowText FollowerFollowCasesHowNothing = "nothing"
followerFollowCasesHowText FollowerFollowCasesHowRefused = "refused"

data FollowerFollowCasesValueItem = FollowerFollowCasesValueItem
  { followerFollowCasesValueItemSequence :: Integer,
    followerFollowCasesValueItemHow :: FollowerFollowCasesHow
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesValueItem where parseJSON = withObject "FollowerFollowCasesValueItem" (\fields -> FollowerFollowCasesValueItem <$> (fields .: "sequence") <*> (fields .: "how") <* onlyMembers ["sequence", "how"] fields)

instance ToJSON FollowerFollowCasesValueItem where toJSON value = Object (KM.fromList (concat [[("sequence", toJSON (followerFollowCasesValueItemSequence value))], [("how", toJSON (followerFollowCasesValueItemHow value))]]))

data FollowerFollowCasesCasesItem = FollowerFollowCasesCasesItem
  { followerFollowCasesCasesItemWhy :: Text,
    followerFollowCasesCasesItemRecord :: KM.KeyMap [Text],
    followerFollowCasesCasesItemFold :: FollowerFollowCasesFold,
    followerFollowCasesCasesItemFollows :: [FollowerFollowCasesFollowsItem],
    followerFollowCasesCasesItemCursors :: KM.KeyMap Integer,
    followerFollowCasesCasesItemWithNoCursor :: FollowerFollowCasesWithNoCursor,
    followerFollowCasesCasesItemSteps :: [FollowerFollowCasesStepsItem],
    followerFollowCasesCasesItemTaken :: KM.KeyMap [FollowerFollowCasesValueItem],
    followerFollowCasesCasesItemCursorsAfter :: KM.KeyMap Integer,
    followerFollowCasesCasesItemStopped :: [Text],
    followerFollowCasesCasesItemStartedOwnWay :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesCasesItem where parseJSON = withObject "FollowerFollowCasesCasesItem" (\fields -> FollowerFollowCasesCasesItem <$> (fields .: "why") <*> (fields .: "record") <*> (fields .: "fold") <*> (fields .: "follows") <*> (fields .: "cursors") <*> (fields .: "withNoCursor") <*> (fields .: "steps") <*> (fields .: "taken") <*> (fields .: "cursorsAfter") <*> (fields .: "stopped") <*> (fields .: "startedOwnWay") <* onlyMembers ["why", "record", "fold", "follows", "cursors", "withNoCursor", "steps", "taken", "cursorsAfter", "stopped", "startedOwnWay"] fields)

instance ToJSON FollowerFollowCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (followerFollowCasesCasesItemWhy value))], [("record", toJSON (followerFollowCasesCasesItemRecord value))], [("fold", toJSON (followerFollowCasesCasesItemFold value))], [("follows", toJSON (followerFollowCasesCasesItemFollows value))], [("cursors", toJSON (followerFollowCasesCasesItemCursors value))], [("withNoCursor", toJSON (followerFollowCasesCasesItemWithNoCursor value))], [("steps", toJSON (followerFollowCasesCasesItemSteps value))], [("taken", toJSON (followerFollowCasesCasesItemTaken value))], [("cursorsAfter", toJSON (followerFollowCasesCasesItemCursorsAfter value))], [("stopped", toJSON (followerFollowCasesCasesItemStopped value))], [("startedOwnWay", toJSON (followerFollowCasesCasesItemStartedOwnWay value))]]))

data FollowerFollowCasesTable = FollowerFollowCasesTable
  { followerFollowCasesTableComment :: Text,
    followerFollowCasesTableCases :: [FollowerFollowCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON FollowerFollowCasesTable where parseJSON = withObject "FollowerFollowCasesTable" (\fields -> FollowerFollowCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON FollowerFollowCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (followerFollowCasesTableComment value))], [("cases", toJSON (followerFollowCasesTableCases value))]]))

data GraphCodecCasesMotivation = GraphCodecCasesMotivationAssessing | GraphCodecCasesMotivationCommenting | GraphCodecCasesMotivationHighlighting | GraphCodecCasesMotivationLinking | GraphCodecCasesMotivationTagging deriving (Eq, Show)

instance FromJSON GraphCodecCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure GraphCodecCasesMotivationAssessing else if value == String "commenting" then pure GraphCodecCasesMotivationCommenting else if value == String "highlighting" then pure GraphCodecCasesMotivationHighlighting else if value == String "linking" then pure GraphCodecCasesMotivationLinking else if value == String "tagging" then pure GraphCodecCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON GraphCodecCasesMotivation where
  toJSON GraphCodecCasesMotivationAssessing = String "assessing"
  toJSON GraphCodecCasesMotivationCommenting = String "commenting"
  toJSON GraphCodecCasesMotivationHighlighting = String "highlighting"
  toJSON GraphCodecCasesMotivationLinking = String "linking"
  toJSON GraphCodecCasesMotivationTagging = String "tagging"

graphCodecCasesMotivationText :: GraphCodecCasesMotivation -> Text
graphCodecCasesMotivationText GraphCodecCasesMotivationAssessing = "assessing"
graphCodecCasesMotivationText GraphCodecCasesMotivationCommenting = "commenting"
graphCodecCasesMotivationText GraphCodecCasesMotivationHighlighting = "highlighting"
graphCodecCasesMotivationText GraphCodecCasesMotivationLinking = "linking"
graphCodecCasesMotivationText GraphCodecCasesMotivationTagging = "tagging"

data GraphCodecCasesProperties = GraphCodecCasesProperties
  { graphCodecCasesPropertiesId :: Text,
    graphCodecCasesPropertiesResourceId :: Text,
    graphCodecCasesPropertiesType :: Text,
    graphCodecCasesPropertiesMotivation :: GraphCodecCasesMotivation,
    graphCodecCasesPropertiesCreated :: Text,
    graphCodecCasesPropertiesModified :: Maybe Text,
    graphCodecCasesPropertiesExact :: Maybe Text,
    graphCodecCasesPropertiesSource :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesProperties where parseJSON = withObject "GraphCodecCasesProperties" (\fields -> GraphCodecCasesProperties <$> (fields .: "id") <*> (fields .: "resourceId") <*> (fields .: "type") <*> (fields .: "motivation") <*> (fields .: "created") <*> optional fields "modified" <*> optional fields "exact" <*> optional fields "source" <* onlyMembers ["id", "resourceId", "type", "motivation", "created", "modified", "exact", "source"] fields)

instance ToJSON GraphCodecCasesProperties where toJSON value = Object (KM.fromList (concat [[("id", toJSON (graphCodecCasesPropertiesId value))], [("resourceId", toJSON (graphCodecCasesPropertiesResourceId value))], [("type", toJSON (graphCodecCasesPropertiesType value))], [("motivation", toJSON (graphCodecCasesPropertiesMotivation value))], [("created", toJSON (graphCodecCasesPropertiesCreated value))], optionalPair "modified" (graphCodecCasesPropertiesModified value), optionalPair "exact" (graphCodecCasesPropertiesExact value), optionalPair "source" (graphCodecCasesPropertiesSource value)]))

data GraphCodecCasesJson = GraphCodecCasesJson
  { graphCodecCasesJsonCreator :: Value,
    graphCodecCasesJsonSelector :: Maybe Value,
    graphCodecCasesJsonGenerator :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesJson where parseJSON = withObject "GraphCodecCasesJson" (\fields -> GraphCodecCasesJson <$> (fields .: "creator") <*> optional fields "selector" <*> optional fields "generator" <* onlyMembers ["creator", "selector", "generator"] fields)

instance ToJSON GraphCodecCasesJson where toJSON value = Object (KM.fromList (concat [[("creator", toJSON (graphCodecCasesJsonCreator value))], optionalPair "selector" (graphCodecCasesJsonSelector value), optionalPair "generator" (graphCodecCasesJsonGenerator value)]))

data GraphCodecCasesAnnotationStored = GraphCodecCasesAnnotationStored
  { graphCodecCasesAnnotationStoredAnnotation :: Value,
    graphCodecCasesAnnotationStoredProperties :: GraphCodecCasesProperties,
    graphCodecCasesAnnotationStoredJson :: GraphCodecCasesJson,
    graphCodecCasesAnnotationStoredTags :: [Text],
    graphCodecCasesAnnotationStoredLinksTo :: Maybe Text,
    graphCodecCasesAnnotationStoredHolds :: Value
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesAnnotationStored where parseJSON = withObject "GraphCodecCasesAnnotationStored" (\fields -> GraphCodecCasesAnnotationStored <$> (fields .: "annotation") <*> (fields .: "properties") <*> (fields .: "json") <*> (fields .: "tags") <*> (fields .: "linksTo") <*> (fields .: "holds") <* onlyMembers ["annotation", "properties", "json", "tags", "linksTo", "holds"] fields)

instance ToJSON GraphCodecCasesAnnotationStored where toJSON value = Object (KM.fromList (concat [[("annotation", toJSON (graphCodecCasesAnnotationStoredAnnotation value))], [("properties", toJSON (graphCodecCasesAnnotationStoredProperties value))], [("json", toJSON (graphCodecCasesAnnotationStoredJson value))], [("tags", toJSON (graphCodecCasesAnnotationStoredTags value))], [("linksTo", toJSON (graphCodecCasesAnnotationStoredLinksTo value))], [("holds", toJSON (graphCodecCasesAnnotationStoredHolds value))]]))

data GraphCodecCasesReadProperties = GraphCodecCasesReadProperties
  { graphCodecCasesReadPropertiesId :: Maybe Text,
    graphCodecCasesReadPropertiesResourceId :: Maybe Text,
    graphCodecCasesReadPropertiesType :: Text,
    graphCodecCasesReadPropertiesMotivation :: Maybe GraphCodecCasesMotivation,
    graphCodecCasesReadPropertiesCreated :: Maybe Text,
    graphCodecCasesReadPropertiesSource :: Maybe Text,
    graphCodecCasesReadPropertiesExact :: Maybe Text,
    graphCodecCasesReadPropertiesSelector :: Maybe Text,
    graphCodecCasesReadPropertiesCreator :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesReadProperties where parseJSON = withObject "GraphCodecCasesReadProperties" (\fields -> GraphCodecCasesReadProperties <$> optional fields "id" <*> optional fields "resourceId" <*> (fields .: "type") <*> optional fields "motivation" <*> optional fields "created" <*> optional fields "source" <*> optional fields "exact" <*> optional fields "selector" <*> optional fields "creator" <* onlyMembers ["id", "resourceId", "type", "motivation", "created", "source", "exact", "selector", "creator"] fields)

instance ToJSON GraphCodecCasesReadProperties where toJSON value = Object (KM.fromList (concat [optionalPair "id" (graphCodecCasesReadPropertiesId value), optionalPair "resourceId" (graphCodecCasesReadPropertiesResourceId value), [("type", toJSON (graphCodecCasesReadPropertiesType value))], optionalPair "motivation" (graphCodecCasesReadPropertiesMotivation value), optionalPair "created" (graphCodecCasesReadPropertiesCreated value), optionalPair "source" (graphCodecCasesReadPropertiesSource value), optionalPair "exact" (graphCodecCasesReadPropertiesExact value), optionalPair "selector" (graphCodecCasesReadPropertiesSelector value), optionalPair "creator" (graphCodecCasesReadPropertiesCreator value)]))

data GraphCodecCasesRead = GraphCodecCasesRead
  { graphCodecCasesReadProperties :: GraphCodecCasesReadProperties,
    graphCodecCasesReadTags :: [Text],
    graphCodecCasesReadAnnotation :: Value
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesRead where parseJSON = withObject "GraphCodecCasesRead" (\fields -> GraphCodecCasesRead <$> (fields .: "properties") <*> (fields .: "tags") <*> (fields .: "annotation") <* onlyMembers ["properties", "tags", "annotation"] fields)

instance ToJSON GraphCodecCasesRead where toJSON value = Object (KM.fromList (concat [[("properties", toJSON (graphCodecCasesReadProperties value))], [("tags", toJSON (graphCodecCasesReadTags value))], [("annotation", toJSON (graphCodecCasesReadAnnotation value))]]))

data GraphCodecCasesRefused = GraphCodecCasesRefused
  { graphCodecCasesRefusedProperties :: GraphCodecCasesReadProperties,
    graphCodecCasesRefusedTags :: [Text],
    graphCodecCasesRefusedRefused :: Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesRefused where parseJSON = withObject "GraphCodecCasesRefused" (\fields -> GraphCodecCasesRefused <$> (fields .: "properties") <*> (fields .: "tags") <*> (fields .: "refused") <* onlyMembers ["properties", "tags", "refused"] fields)

instance ToJSON GraphCodecCasesRefused where toJSON value = Object (KM.fromList (concat [[("properties", toJSON (graphCodecCasesRefusedProperties value))], [("tags", toJSON (graphCodecCasesRefusedTags value))], [("refused", toJSON (graphCodecCasesRefusedRefused value))]]))

data GraphCodecCasesAnnotationRead = GraphCodecCasesAnnotationReadRead GraphCodecCasesRead | GraphCodecCasesAnnotationReadRefused GraphCodecCasesRefused deriving (Eq, Show)

instance FromJSON GraphCodecCasesAnnotationRead where parseJSON = \value -> readMember "GraphCodecCasesAnnotationRead" [([Signature {signatureKind = ObjectKind, signatureRequired = ["properties", "tags", "annotation"], signatureAllowed = Just ["properties", "tags", "annotation"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], GraphCodecCasesAnnotationReadRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["properties", "tags", "refused"], signatureAllowed = Just ["properties", "tags", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], GraphCodecCasesAnnotationReadRefused <$> parseJSON value)] value

instance ToJSON GraphCodecCasesAnnotationRead where
  toJSON (GraphCodecCasesAnnotationReadRead value) = toJSON value
  toJSON (GraphCodecCasesAnnotationReadRefused value) = toJSON value

data GraphCodecCasesUpdates = GraphCodecCasesUpdates
  { graphCodecCasesUpdatesBody :: Maybe [Value],
    graphCodecCasesUpdatesModified :: Maybe Text,
    graphCodecCasesUpdatesTarget :: Maybe Value,
    graphCodecCasesUpdatesId :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesUpdates where parseJSON = withObject "GraphCodecCasesUpdates" (\fields -> GraphCodecCasesUpdates <$> optional fields "body" <*> optional fields "modified" <*> optional fields "target" <*> optional fields "id" <* onlyMembers ["body", "modified", "target", "id"] fields)

instance ToJSON GraphCodecCasesUpdates where toJSON value = Object (KM.fromList (concat [optionalPair "body" (graphCodecCasesUpdatesBody value), optionalPair "modified" (graphCodecCasesUpdatesModified value), optionalPair "target" (graphCodecCasesUpdatesTarget value), optionalPair "id" (graphCodecCasesUpdatesId value)]))

data GraphCodecCasesUpdated = GraphCodecCasesUpdated
  { graphCodecCasesUpdatedCurrent :: Value,
    graphCodecCasesUpdatedUpdates :: GraphCodecCasesUpdates,
    graphCodecCasesUpdatedAnnotation :: Value
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesUpdated where parseJSON = withObject "GraphCodecCasesUpdated" (\fields -> GraphCodecCasesUpdated <$> (fields .: "current") <*> (fields .: "updates") <*> (fields .: "annotation") <* onlyMembers ["current", "updates", "annotation"] fields)

instance ToJSON GraphCodecCasesUpdated where toJSON value = Object (KM.fromList (concat [[("current", toJSON (graphCodecCasesUpdatedCurrent value))], [("updates", toJSON (graphCodecCasesUpdatedUpdates value))], [("annotation", toJSON (graphCodecCasesUpdatedAnnotation value))]]))

data GraphCodecCasesAnnotationUpdatedRefused = MkGraphCodecCasesAnnotationUpdatedRefused
  { graphCodecCasesAnnotationUpdatedRefusedCurrent :: Value,
    graphCodecCasesAnnotationUpdatedRefusedUpdates :: GraphCodecCasesUpdates,
    graphCodecCasesAnnotationUpdatedRefusedRefused :: Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesAnnotationUpdatedRefused where parseJSON = withObject "GraphCodecCasesAnnotationUpdatedRefused" (\fields -> MkGraphCodecCasesAnnotationUpdatedRefused <$> (fields .: "current") <*> (fields .: "updates") <*> (fields .: "refused") <* onlyMembers ["current", "updates", "refused"] fields)

instance ToJSON GraphCodecCasesAnnotationUpdatedRefused where toJSON value = Object (KM.fromList (concat [[("current", toJSON (graphCodecCasesAnnotationUpdatedRefusedCurrent value))], [("updates", toJSON (graphCodecCasesAnnotationUpdatedRefusedUpdates value))], [("refused", toJSON (graphCodecCasesAnnotationUpdatedRefusedRefused value))]]))

data GraphCodecCasesAnnotationUpdated = GraphCodecCasesAnnotationUpdatedUpdated GraphCodecCasesUpdated | GraphCodecCasesAnnotationUpdatedRefused GraphCodecCasesAnnotationUpdatedRefused deriving (Eq, Show)

instance FromJSON GraphCodecCasesAnnotationUpdated where parseJSON = \value -> readMember "GraphCodecCasesAnnotationUpdated" [([Signature {signatureKind = ObjectKind, signatureRequired = ["current", "updates", "annotation"], signatureAllowed = Just ["current", "updates", "annotation"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], GraphCodecCasesAnnotationUpdatedUpdated <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["current", "updates", "refused"], signatureAllowed = Just ["current", "updates", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], GraphCodecCasesAnnotationUpdatedRefused <$> parseJSON value)] value

instance ToJSON GraphCodecCasesAnnotationUpdated where
  toJSON (GraphCodecCasesAnnotationUpdatedUpdated value) = toJSON value
  toJSON (GraphCodecCasesAnnotationUpdatedRefused value) = toJSON value

data GraphCodecCasesStoredProperties = GraphCodecCasesStoredProperties
  { graphCodecCasesStoredPropertiesId :: Text,
    graphCodecCasesStoredPropertiesName :: Text,
    graphCodecCasesStoredPropertiesEntityTypes :: [Text],
    graphCodecCasesStoredPropertiesFormat :: Text,
    graphCodecCasesStoredPropertiesArchived :: Bool,
    graphCodecCasesStoredPropertiesCreated :: Text,
    graphCodecCasesStoredPropertiesContentChecksum :: Text,
    graphCodecCasesStoredPropertiesStorageUri :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesStoredProperties where parseJSON = withObject "GraphCodecCasesStoredProperties" (\fields -> GraphCodecCasesStoredProperties <$> (fields .: "id") <*> (fields .: "name") <*> (fields .: "entityTypes") <*> (fields .: "format") <*> (fields .: "archived") <*> (fields .: "created") <*> (fields .: "contentChecksum") <*> optional fields "storageUri" <* onlyMembers ["id", "name", "entityTypes", "format", "archived", "created", "contentChecksum", "storageUri"] fields)

instance ToJSON GraphCodecCasesStoredProperties where toJSON value = Object (KM.fromList (concat [[("id", toJSON (graphCodecCasesStoredPropertiesId value))], [("name", toJSON (graphCodecCasesStoredPropertiesName value))], [("entityTypes", toJSON (graphCodecCasesStoredPropertiesEntityTypes value))], [("format", toJSON (graphCodecCasesStoredPropertiesFormat value))], [("archived", toJSON (graphCodecCasesStoredPropertiesArchived value))], [("created", toJSON (graphCodecCasesStoredPropertiesCreated value))], [("contentChecksum", toJSON (graphCodecCasesStoredPropertiesContentChecksum value))], optionalPair "storageUri" (graphCodecCasesStoredPropertiesStorageUri value)]))

data GraphCodecCasesStoredJson = GraphCodecCasesStoredJson
  { graphCodecCasesStoredJsonCreator :: Value
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesStoredJson where parseJSON = withObject "GraphCodecCasesStoredJson" (\fields -> GraphCodecCasesStoredJson <$> (fields .: "creator") <* onlyMembers ["creator"] fields)

instance ToJSON GraphCodecCasesStoredJson where toJSON value = Object (KM.fromList (concat [[("creator", toJSON (graphCodecCasesStoredJsonCreator value))]]))

data GraphCodecCasesStored = GraphCodecCasesStored
  { graphCodecCasesStoredResource :: Value,
    graphCodecCasesStoredProperties :: GraphCodecCasesStoredProperties,
    graphCodecCasesStoredJson :: GraphCodecCasesStoredJson,
    graphCodecCasesStoredHolds :: Value
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesStored where parseJSON = withObject "GraphCodecCasesStored" (\fields -> GraphCodecCasesStored <$> (fields .: "resource") <*> (fields .: "properties") <*> (fields .: "json") <*> (fields .: "holds") <* onlyMembers ["resource", "properties", "json", "holds"] fields)

instance ToJSON GraphCodecCasesStored where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (graphCodecCasesStoredResource value))], [("properties", toJSON (graphCodecCasesStoredProperties value))], [("json", toJSON (graphCodecCasesStoredJson value))], [("holds", toJSON (graphCodecCasesStoredHolds value))]]))

data GraphCodecCasesResourceStoredRefused = MkGraphCodecCasesResourceStoredRefused
  { graphCodecCasesResourceStoredRefusedResource :: Value,
    graphCodecCasesResourceStoredRefusedRefused :: Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesResourceStoredRefused where parseJSON = withObject "GraphCodecCasesResourceStoredRefused" (\fields -> MkGraphCodecCasesResourceStoredRefused <$> (fields .: "resource") <*> (fields .: "refused") <* onlyMembers ["resource", "refused"] fields)

instance ToJSON GraphCodecCasesResourceStoredRefused where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (graphCodecCasesResourceStoredRefusedResource value))], [("refused", toJSON (graphCodecCasesResourceStoredRefusedRefused value))]]))

data GraphCodecCasesResourceStored = GraphCodecCasesResourceStoredStored GraphCodecCasesStored | GraphCodecCasesResourceStoredRefused GraphCodecCasesResourceStoredRefused deriving (Eq, Show)

instance FromJSON GraphCodecCasesResourceStored where parseJSON = \value -> readMember "GraphCodecCasesResourceStored" [([Signature {signatureKind = ObjectKind, signatureRequired = ["resource", "properties", "json", "holds"], signatureAllowed = Just ["resource", "properties", "json", "holds"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], GraphCodecCasesResourceStoredStored <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["resource", "refused"], signatureAllowed = Just ["resource", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], GraphCodecCasesResourceStoredRefused <$> parseJSON value)] value

instance ToJSON GraphCodecCasesResourceStored where
  toJSON (GraphCodecCasesResourceStoredStored value) = toJSON value
  toJSON (GraphCodecCasesResourceStoredRefused value) = toJSON value

data GraphCodecCasesResourceReadReadProperties = GraphCodecCasesResourceReadReadProperties
  { graphCodecCasesResourceReadReadPropertiesId :: Maybe Text,
    graphCodecCasesResourceReadReadPropertiesName :: Maybe Text,
    graphCodecCasesResourceReadReadPropertiesEntityTypes :: Maybe [Text],
    graphCodecCasesResourceReadReadPropertiesFormat :: Maybe Text,
    graphCodecCasesResourceReadReadPropertiesArchived :: Maybe Bool,
    graphCodecCasesResourceReadReadPropertiesCreated :: Maybe Text,
    graphCodecCasesResourceReadReadPropertiesContentChecksum :: Maybe Text,
    graphCodecCasesResourceReadReadPropertiesStorageUri :: Text,
    graphCodecCasesResourceReadReadPropertiesCreator :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesResourceReadReadProperties where parseJSON = withObject "GraphCodecCasesResourceReadReadProperties" (\fields -> GraphCodecCasesResourceReadReadProperties <$> optional fields "id" <*> optional fields "name" <*> optional fields "entityTypes" <*> optional fields "format" <*> optional fields "archived" <*> optional fields "created" <*> optional fields "contentChecksum" <*> (fields .: "storageUri") <*> optional fields "creator" <* onlyMembers ["id", "name", "entityTypes", "format", "archived", "created", "contentChecksum", "storageUri", "creator"] fields)

instance ToJSON GraphCodecCasesResourceReadReadProperties where toJSON value = Object (KM.fromList (concat [optionalPair "id" (graphCodecCasesResourceReadReadPropertiesId value), optionalPair "name" (graphCodecCasesResourceReadReadPropertiesName value), optionalPair "entityTypes" (graphCodecCasesResourceReadReadPropertiesEntityTypes value), optionalPair "format" (graphCodecCasesResourceReadReadPropertiesFormat value), optionalPair "archived" (graphCodecCasesResourceReadReadPropertiesArchived value), optionalPair "created" (graphCodecCasesResourceReadReadPropertiesCreated value), optionalPair "contentChecksum" (graphCodecCasesResourceReadReadPropertiesContentChecksum value), [("storageUri", toJSON (graphCodecCasesResourceReadReadPropertiesStorageUri value))], optionalPair "creator" (graphCodecCasesResourceReadReadPropertiesCreator value)]))

data GraphCodecCasesResourceReadRead = MkGraphCodecCasesResourceReadRead
  { graphCodecCasesResourceReadReadProperties :: GraphCodecCasesResourceReadReadProperties,
    graphCodecCasesResourceReadReadResource :: Value
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesResourceReadRead where parseJSON = withObject "GraphCodecCasesResourceReadRead" (\fields -> MkGraphCodecCasesResourceReadRead <$> (fields .: "properties") <*> (fields .: "resource") <* onlyMembers ["properties", "resource"] fields)

instance ToJSON GraphCodecCasesResourceReadRead where toJSON value = Object (KM.fromList (concat [[("properties", toJSON (graphCodecCasesResourceReadReadProperties value))], [("resource", toJSON (graphCodecCasesResourceReadReadResource value))]]))

data GraphCodecCasesResourceReadRefused = MkGraphCodecCasesResourceReadRefused
  { graphCodecCasesResourceReadRefusedProperties :: GraphCodecCasesResourceReadReadProperties,
    graphCodecCasesResourceReadRefusedRefused :: Text
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesResourceReadRefused where parseJSON = withObject "GraphCodecCasesResourceReadRefused" (\fields -> MkGraphCodecCasesResourceReadRefused <$> (fields .: "properties") <*> (fields .: "refused") <* onlyMembers ["properties", "refused"] fields)

instance ToJSON GraphCodecCasesResourceReadRefused where toJSON value = Object (KM.fromList (concat [[("properties", toJSON (graphCodecCasesResourceReadRefusedProperties value))], [("refused", toJSON (graphCodecCasesResourceReadRefusedRefused value))]]))

data GraphCodecCasesResourceRead = GraphCodecCasesResourceReadRead GraphCodecCasesResourceReadRead | GraphCodecCasesResourceReadRefused GraphCodecCasesResourceReadRefused deriving (Eq, Show)

instance FromJSON GraphCodecCasesResourceRead where parseJSON = \value -> readMember "GraphCodecCasesResourceRead" [([Signature {signatureKind = ObjectKind, signatureRequired = ["properties", "resource"], signatureAllowed = Just ["properties", "resource"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], GraphCodecCasesResourceReadRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["properties", "refused"], signatureAllowed = Just ["properties", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], GraphCodecCasesResourceReadRefused <$> parseJSON value)] value

instance ToJSON GraphCodecCasesResourceRead where
  toJSON (GraphCodecCasesResourceReadRead value) = toJSON value
  toJSON (GraphCodecCasesResourceReadRefused value) = toJSON value

data GraphCodecCasesCasesItem = GraphCodecCasesCasesItem
  { graphCodecCasesCasesItemWhy :: Text,
    graphCodecCasesCasesItemAnnotationStored :: Maybe GraphCodecCasesAnnotationStored,
    graphCodecCasesCasesItemAnnotationRead :: Maybe GraphCodecCasesAnnotationRead,
    graphCodecCasesCasesItemAnnotationUpdated :: Maybe GraphCodecCasesAnnotationUpdated,
    graphCodecCasesCasesItemResourceStored :: Maybe GraphCodecCasesResourceStored,
    graphCodecCasesCasesItemResourceRead :: Maybe GraphCodecCasesResourceRead
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesCasesItem where parseJSON = withObject "GraphCodecCasesCasesItem" (\fields -> GraphCodecCasesCasesItem <$> (fields .: "why") <*> optional fields "annotationStored" <*> optional fields "annotationRead" <*> optional fields "annotationUpdated" <*> optional fields "resourceStored" <*> optional fields "resourceRead" <* onlyMembers ["why", "annotationStored", "annotationRead", "annotationUpdated", "resourceStored", "resourceRead"] fields)

instance ToJSON GraphCodecCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (graphCodecCasesCasesItemWhy value))], optionalPair "annotationStored" (graphCodecCasesCasesItemAnnotationStored value), optionalPair "annotationRead" (graphCodecCasesCasesItemAnnotationRead value), optionalPair "annotationUpdated" (graphCodecCasesCasesItemAnnotationUpdated value), optionalPair "resourceStored" (graphCodecCasesCasesItemResourceStored value), optionalPair "resourceRead" (graphCodecCasesCasesItemResourceRead value)]))

data GraphCodecCasesTable = GraphCodecCasesTable
  { graphCodecCasesTableComment :: Text,
    graphCodecCasesTableCases :: [GraphCodecCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON GraphCodecCasesTable where parseJSON = withObject "GraphCodecCasesTable" (\fields -> GraphCodecCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON GraphCodecCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (graphCodecCasesTableComment value))], [("cases", toJSON (graphCodecCasesTableCases value))]]))

data GraphDatabaseCasesCasesItem = GraphDatabaseCasesCasesItem
  { graphDatabaseCasesCasesItemWhy :: Text,
    graphDatabaseCasesCasesItemKb :: Text,
    graphDatabaseCasesCasesItemDatabase :: Text
  }
  deriving (Eq, Show)

instance FromJSON GraphDatabaseCasesCasesItem where parseJSON = withObject "GraphDatabaseCasesCasesItem" (\fields -> GraphDatabaseCasesCasesItem <$> (fields .: "why") <*> (fields .: "kb") <*> (fields .: "database") <* onlyMembers ["why", "kb", "database"] fields)

instance ToJSON GraphDatabaseCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (graphDatabaseCasesCasesItemWhy value))], [("kb", toJSON (graphDatabaseCasesCasesItemKb value))], [("database", toJSON (graphDatabaseCasesCasesItemDatabase value))]]))

data GraphDatabaseCasesTable = GraphDatabaseCasesTable
  { graphDatabaseCasesTableComment :: Text,
    graphDatabaseCasesTableCases :: [GraphDatabaseCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON GraphDatabaseCasesTable where parseJSON = withObject "GraphDatabaseCasesTable" (\fields -> GraphDatabaseCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON GraphDatabaseCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (graphDatabaseCasesTableComment value))], [("cases", toJSON (graphDatabaseCasesTableCases value))]]))

data GraphStoreCasesResourceStored = GraphStoreCasesResourceStored
  { graphStoreCasesResourceStoredResource :: Value,
    graphStoreCasesResourceStoredRefused :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesResourceStored where parseJSON = withObject "GraphStoreCasesResourceStored" (\fields -> GraphStoreCasesResourceStored <$> (fields .: "resource") <*> optional fields "refused" <* constant fields "write" (String "resourceStored") <* onlyMembers ["write", "resource", "refused"] fields)

instance ToJSON GraphStoreCasesResourceStored where toJSON value = Object (KM.fromList (concat [[("write", String "resourceStored")], [("resource", toJSON (graphStoreCasesResourceStoredResource value))], optionalPair "refused" (graphStoreCasesResourceStoredRefused value)]))

graphStoreCasesResourceStoredWrite :: GraphStoreCasesResourceStored -> Text
graphStoreCasesResourceStoredWrite _ = "resourceStored"

data GraphStoreCasesResourceChanged = GraphStoreCasesResourceChanged
  { graphStoreCasesResourceChangedResourceId :: Text,
    graphStoreCasesResourceChangedArchived :: Maybe Bool,
    graphStoreCasesResourceChangedEntityTypes :: Maybe [Text],
    graphStoreCasesResourceChangedRefused :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesResourceChanged where parseJSON = withObject "GraphStoreCasesResourceChanged" (\fields -> GraphStoreCasesResourceChanged <$> (fields .: "resourceId") <*> optional fields "archived" <*> optional fields "entityTypes" <*> optional fields "refused" <* constant fields "write" (String "resourceChanged") <* onlyMembers ["write", "resourceId", "archived", "entityTypes", "refused"] fields)

instance ToJSON GraphStoreCasesResourceChanged where toJSON value = Object (KM.fromList (concat [[("write", String "resourceChanged")], [("resourceId", toJSON (graphStoreCasesResourceChangedResourceId value))], optionalPair "archived" (graphStoreCasesResourceChangedArchived value), optionalPair "entityTypes" (graphStoreCasesResourceChangedEntityTypes value), optionalPair "refused" (graphStoreCasesResourceChangedRefused value)]))

graphStoreCasesResourceChangedWrite :: GraphStoreCasesResourceChanged -> Text
graphStoreCasesResourceChangedWrite _ = "resourceChanged"

data GraphStoreCasesResourceDeleted = GraphStoreCasesResourceDeleted
  { graphStoreCasesResourceDeletedResourceId :: Text
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesResourceDeleted where parseJSON = withObject "GraphStoreCasesResourceDeleted" (\fields -> GraphStoreCasesResourceDeleted <$> (fields .: "resourceId") <* constant fields "write" (String "resourceDeleted") <* onlyMembers ["write", "resourceId"] fields)

instance ToJSON GraphStoreCasesResourceDeleted where toJSON value = Object (KM.fromList (concat [[("write", String "resourceDeleted")], [("resourceId", toJSON (graphStoreCasesResourceDeletedResourceId value))]]))

graphStoreCasesResourceDeletedWrite :: GraphStoreCasesResourceDeleted -> Text
graphStoreCasesResourceDeletedWrite _ = "resourceDeleted"

data GraphStoreCasesAnnotationStored = GraphStoreCasesAnnotationStored
  { graphStoreCasesAnnotationStoredAnnotation :: Value,
    graphStoreCasesAnnotationStoredRefused :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesAnnotationStored where parseJSON = withObject "GraphStoreCasesAnnotationStored" (\fields -> GraphStoreCasesAnnotationStored <$> (fields .: "annotation") <*> optional fields "refused" <* constant fields "write" (String "annotationStored") <* onlyMembers ["write", "annotation", "refused"] fields)

instance ToJSON GraphStoreCasesAnnotationStored where toJSON value = Object (KM.fromList (concat [[("write", String "annotationStored")], [("annotation", toJSON (graphStoreCasesAnnotationStoredAnnotation value))], optionalPair "refused" (graphStoreCasesAnnotationStoredRefused value)]))

graphStoreCasesAnnotationStoredWrite :: GraphStoreCasesAnnotationStored -> Text
graphStoreCasesAnnotationStoredWrite _ = "annotationStored"

data GraphStoreCasesGraphCodecCasesUpdates = GraphStoreCasesGraphCodecCasesUpdates
  { graphStoreCasesGraphCodecCasesUpdatesBody :: Maybe [Value],
    graphStoreCasesGraphCodecCasesUpdatesModified :: Maybe Text,
    graphStoreCasesGraphCodecCasesUpdatesTarget :: Maybe Value,
    graphStoreCasesGraphCodecCasesUpdatesId :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesGraphCodecCasesUpdates where parseJSON = withObject "GraphStoreCasesGraphCodecCasesUpdates" (\fields -> GraphStoreCasesGraphCodecCasesUpdates <$> optional fields "body" <*> optional fields "modified" <*> optional fields "target" <*> optional fields "id" <* onlyMembers ["body", "modified", "target", "id"] fields)

instance ToJSON GraphStoreCasesGraphCodecCasesUpdates where toJSON value = Object (KM.fromList (concat [optionalPair "body" (graphStoreCasesGraphCodecCasesUpdatesBody value), optionalPair "modified" (graphStoreCasesGraphCodecCasesUpdatesModified value), optionalPair "target" (graphStoreCasesGraphCodecCasesUpdatesTarget value), optionalPair "id" (graphStoreCasesGraphCodecCasesUpdatesId value)]))

data GraphStoreCasesAnnotationUpdated = GraphStoreCasesAnnotationUpdated
  { graphStoreCasesAnnotationUpdatedAnnotationId :: Text,
    graphStoreCasesAnnotationUpdatedUpdates :: GraphStoreCasesGraphCodecCasesUpdates,
    graphStoreCasesAnnotationUpdatedRefused :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesAnnotationUpdated where parseJSON = withObject "GraphStoreCasesAnnotationUpdated" (\fields -> GraphStoreCasesAnnotationUpdated <$> (fields .: "annotationId") <*> (fields .: "updates") <*> optional fields "refused" <* constant fields "write" (String "annotationUpdated") <* onlyMembers ["write", "annotationId", "updates", "refused"] fields)

instance ToJSON GraphStoreCasesAnnotationUpdated where toJSON value = Object (KM.fromList (concat [[("write", String "annotationUpdated")], [("annotationId", toJSON (graphStoreCasesAnnotationUpdatedAnnotationId value))], [("updates", toJSON (graphStoreCasesAnnotationUpdatedUpdates value))], optionalPair "refused" (graphStoreCasesAnnotationUpdatedRefused value)]))

graphStoreCasesAnnotationUpdatedWrite :: GraphStoreCasesAnnotationUpdated -> Text
graphStoreCasesAnnotationUpdatedWrite _ = "annotationUpdated"

data GraphStoreCasesAnnotationDeleted = GraphStoreCasesAnnotationDeleted
  { graphStoreCasesAnnotationDeletedAnnotationId :: Text
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesAnnotationDeleted where parseJSON = withObject "GraphStoreCasesAnnotationDeleted" (\fields -> GraphStoreCasesAnnotationDeleted <$> (fields .: "annotationId") <* constant fields "write" (String "annotationDeleted") <* onlyMembers ["write", "annotationId"] fields)

instance ToJSON GraphStoreCasesAnnotationDeleted where toJSON value = Object (KM.fromList (concat [[("write", String "annotationDeleted")], [("annotationId", toJSON (graphStoreCasesAnnotationDeletedAnnotationId value))]]))

graphStoreCasesAnnotationDeletedWrite :: GraphStoreCasesAnnotationDeleted -> Text
graphStoreCasesAnnotationDeletedWrite _ = "annotationDeleted"

data GraphStoreCasesCleared = GraphStoreCasesCleared deriving (Eq, Show)

instance FromJSON GraphStoreCasesCleared where parseJSON = withObject "GraphStoreCasesCleared" (\fields -> pure GraphStoreCasesCleared <* constant fields "write" (String "cleared") <* onlyMembers ["write"] fields)

instance ToJSON GraphStoreCasesCleared where toJSON _ = Object (KM.fromList (concat [[("write", String "cleared")]]))

graphStoreCasesClearedWrite :: GraphStoreCasesCleared -> Text
graphStoreCasesClearedWrite _ = "cleared"

data GraphStoreCasesWritesItem = GraphStoreCasesWritesItemResourceStored GraphStoreCasesResourceStored | GraphStoreCasesWritesItemResourceChanged GraphStoreCasesResourceChanged | GraphStoreCasesWritesItemResourceDeleted GraphStoreCasesResourceDeleted | GraphStoreCasesWritesItemAnnotationStored GraphStoreCasesAnnotationStored | GraphStoreCasesWritesItemAnnotationUpdated GraphStoreCasesAnnotationUpdated | GraphStoreCasesWritesItemAnnotationDeleted GraphStoreCasesAnnotationDeleted | GraphStoreCasesWritesItemCleared GraphStoreCasesCleared deriving (Eq, Show)

instance FromJSON GraphStoreCasesWritesItem where parseJSON = \value -> readMember "GraphStoreCasesWritesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "resource"], signatureAllowed = Just ["write", "resource", "refused"], signatureFixed = [("write", [String "resourceStored"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesWritesItemResourceStored <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "resourceId"], signatureAllowed = Just ["write", "resourceId", "archived", "entityTypes", "refused"], signatureFixed = [("write", [String "resourceChanged"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesWritesItemResourceChanged <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "resourceId"], signatureAllowed = Just ["write", "resourceId"], signatureFixed = [("write", [String "resourceDeleted"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesWritesItemResourceDeleted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "annotation"], signatureAllowed = Just ["write", "annotation", "refused"], signatureFixed = [("write", [String "annotationStored"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesWritesItemAnnotationStored <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "annotationId", "updates"], signatureAllowed = Just ["write", "annotationId", "updates", "refused"], signatureFixed = [("write", [String "annotationUpdated"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesWritesItemAnnotationUpdated <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "annotationId"], signatureAllowed = Just ["write", "annotationId"], signatureFixed = [("write", [String "annotationDeleted"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesWritesItemAnnotationDeleted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write"], signatureAllowed = Just ["write"], signatureFixed = [("write", [String "cleared"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesWritesItemCleared <$> parseJSON value)] value

instance ToJSON GraphStoreCasesWritesItem where
  toJSON (GraphStoreCasesWritesItemResourceStored value) = toJSON value
  toJSON (GraphStoreCasesWritesItemResourceChanged value) = toJSON value
  toJSON (GraphStoreCasesWritesItemResourceDeleted value) = toJSON value
  toJSON (GraphStoreCasesWritesItemAnnotationStored value) = toJSON value
  toJSON (GraphStoreCasesWritesItemAnnotationUpdated value) = toJSON value
  toJSON (GraphStoreCasesWritesItemAnnotationDeleted value) = toJSON value
  toJSON (GraphStoreCasesWritesItemCleared value) = toJSON value

data GraphStoreCasesResourceRead = GraphStoreCasesResourceRead
  { graphStoreCasesResourceReadResourceId :: Text,
    graphStoreCasesResourceReadAnswers :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesResourceRead where parseJSON = withObject "GraphStoreCasesResourceRead" (\fields -> GraphStoreCasesResourceRead <$> (fields .: "resourceId") <*> optional fields "answers" <* constant fields "read" (String "resourceRead") <* onlyMembers ["read", "resourceId", "answers"] fields)

instance ToJSON GraphStoreCasesResourceRead where toJSON value = Object (KM.fromList (concat [[("read", String "resourceRead")], [("resourceId", toJSON (graphStoreCasesResourceReadResourceId value))], optionalPair "answers" (graphStoreCasesResourceReadAnswers value)]))

graphStoreCasesResourceReadRead :: GraphStoreCasesResourceRead -> Text
graphStoreCasesResourceReadRead _ = "resourceRead"

data GraphStoreCasesAnswers = GraphStoreCasesAnswers
  { graphStoreCasesAnswersResources :: [Text],
    graphStoreCasesAnswersTotal :: Integer
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesAnswers where parseJSON = withObject "GraphStoreCasesAnswers" (\fields -> GraphStoreCasesAnswers <$> (fields .: "resources") <*> (fields .: "total") <* onlyMembers ["resources", "total"] fields)

instance ToJSON GraphStoreCasesAnswers where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (graphStoreCasesAnswersResources value))], [("total", toJSON (graphStoreCasesAnswersTotal value))]]))

data GraphStoreCasesResourcesListed = GraphStoreCasesResourcesListed
  { graphStoreCasesResourcesListedEntityTypes :: [Text],
    graphStoreCasesResourcesListedSearch :: Maybe Text,
    graphStoreCasesResourcesListedArchived :: Maybe Bool,
    graphStoreCasesResourcesListedOffset :: Integer,
    graphStoreCasesResourcesListedLimit :: Integer,
    graphStoreCasesResourcesListedAnswers :: GraphStoreCasesAnswers
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesResourcesListed where parseJSON = withObject "GraphStoreCasesResourcesListed" (\fields -> GraphStoreCasesResourcesListed <$> (fields .: "entityTypes") <*> optional fields "search" <*> optional fields "archived" <*> (fields .: "offset") <*> (fields .: "limit") <*> (fields .: "answers") <* constant fields "read" (String "resourcesListed") <* onlyMembers ["read", "entityTypes", "search", "archived", "offset", "limit", "answers"] fields)

instance ToJSON GraphStoreCasesResourcesListed where toJSON value = Object (KM.fromList (concat [[("read", String "resourcesListed")], [("entityTypes", toJSON (graphStoreCasesResourcesListedEntityTypes value))], optionalPair "search" (graphStoreCasesResourcesListedSearch value), optionalPair "archived" (graphStoreCasesResourcesListedArchived value), [("offset", toJSON (graphStoreCasesResourcesListedOffset value))], [("limit", toJSON (graphStoreCasesResourcesListedLimit value))], [("answers", toJSON (graphStoreCasesResourcesListedAnswers value))]]))

graphStoreCasesResourcesListedRead :: GraphStoreCasesResourcesListed -> Text
graphStoreCasesResourcesListedRead _ = "resourcesListed"

data GraphStoreCasesAnnotationRead = GraphStoreCasesAnnotationRead
  { graphStoreCasesAnnotationReadAnnotationId :: Text,
    graphStoreCasesAnnotationReadAnswers :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesAnnotationRead where parseJSON = withObject "GraphStoreCasesAnnotationRead" (\fields -> GraphStoreCasesAnnotationRead <$> (fields .: "annotationId") <*> optional fields "answers" <* constant fields "read" (String "annotationRead") <* onlyMembers ["read", "annotationId", "answers"] fields)

instance ToJSON GraphStoreCasesAnnotationRead where toJSON value = Object (KM.fromList (concat [[("read", String "annotationRead")], [("annotationId", toJSON (graphStoreCasesAnnotationReadAnnotationId value))], optionalPair "answers" (graphStoreCasesAnnotationReadAnswers value)]))

graphStoreCasesAnnotationReadRead :: GraphStoreCasesAnnotationRead -> Text
graphStoreCasesAnnotationReadRead _ = "annotationRead"

data GraphStoreCasesAnnotationsOfResource = GraphStoreCasesAnnotationsOfResource
  { graphStoreCasesAnnotationsOfResourceResourceId :: Text,
    graphStoreCasesAnnotationsOfResourceAnswers :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesAnnotationsOfResource where parseJSON = withObject "GraphStoreCasesAnnotationsOfResource" (\fields -> GraphStoreCasesAnnotationsOfResource <$> (fields .: "resourceId") <*> (fields .: "answers") <* constant fields "read" (String "annotationsOfResource") <* onlyMembers ["read", "resourceId", "answers"] fields)

instance ToJSON GraphStoreCasesAnnotationsOfResource where toJSON value = Object (KM.fromList (concat [[("read", String "annotationsOfResource")], [("resourceId", toJSON (graphStoreCasesAnnotationsOfResourceResourceId value))], [("answers", toJSON (graphStoreCasesAnnotationsOfResourceAnswers value))]]))

graphStoreCasesAnnotationsOfResourceRead :: GraphStoreCasesAnnotationsOfResource -> Text
graphStoreCasesAnnotationsOfResourceRead _ = "annotationsOfResource"

data GraphStoreCasesMotivation = GraphStoreCasesMotivationAssessing | GraphStoreCasesMotivationCommenting | GraphStoreCasesMotivationHighlighting | GraphStoreCasesMotivationLinking | GraphStoreCasesMotivationTagging deriving (Eq, Show)

instance FromJSON GraphStoreCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure GraphStoreCasesMotivationAssessing else if value == String "commenting" then pure GraphStoreCasesMotivationCommenting else if value == String "highlighting" then pure GraphStoreCasesMotivationHighlighting else if value == String "linking" then pure GraphStoreCasesMotivationLinking else if value == String "tagging" then pure GraphStoreCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON GraphStoreCasesMotivation where
  toJSON GraphStoreCasesMotivationAssessing = String "assessing"
  toJSON GraphStoreCasesMotivationCommenting = String "commenting"
  toJSON GraphStoreCasesMotivationHighlighting = String "highlighting"
  toJSON GraphStoreCasesMotivationLinking = String "linking"
  toJSON GraphStoreCasesMotivationTagging = String "tagging"

graphStoreCasesMotivationText :: GraphStoreCasesMotivation -> Text
graphStoreCasesMotivationText GraphStoreCasesMotivationAssessing = "assessing"
graphStoreCasesMotivationText GraphStoreCasesMotivationCommenting = "commenting"
graphStoreCasesMotivationText GraphStoreCasesMotivationHighlighting = "highlighting"
graphStoreCasesMotivationText GraphStoreCasesMotivationLinking = "linking"
graphStoreCasesMotivationText GraphStoreCasesMotivationTagging = "tagging"

data GraphStoreCasesReferencedBy = GraphStoreCasesReferencedBy
  { graphStoreCasesReferencedByResourceId :: Text,
    graphStoreCasesReferencedByMotivation :: Maybe GraphStoreCasesMotivation,
    graphStoreCasesReferencedByAnswers :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesReferencedBy where parseJSON = withObject "GraphStoreCasesReferencedBy" (\fields -> GraphStoreCasesReferencedBy <$> (fields .: "resourceId") <*> optional fields "motivation" <*> (fields .: "answers") <* constant fields "read" (String "referencedBy") <* onlyMembers ["read", "resourceId", "motivation", "answers"] fields)

instance ToJSON GraphStoreCasesReferencedBy where toJSON value = Object (KM.fromList (concat [[("read", String "referencedBy")], [("resourceId", toJSON (graphStoreCasesReferencedByResourceId value))], optionalPair "motivation" (graphStoreCasesReferencedByMotivation value), [("answers", toJSON (graphStoreCasesReferencedByAnswers value))]]))

graphStoreCasesReferencedByRead :: GraphStoreCasesReferencedBy -> Text
graphStoreCasesReferencedByRead _ = "referencedBy"

data GraphStoreCasesAnswersValue = GraphStoreCasesAnswersValue
  { graphStoreCasesAnswersValueAnnotations :: [Text],
    graphStoreCasesAnswersValueBidirectional :: Bool
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesAnswersValue where parseJSON = withObject "GraphStoreCasesAnswersValue" (\fields -> GraphStoreCasesAnswersValue <$> (fields .: "annotations") <*> (fields .: "bidirectional") <* onlyMembers ["annotations", "bidirectional"] fields)

instance ToJSON GraphStoreCasesAnswersValue where toJSON value = Object (KM.fromList (concat [[("annotations", toJSON (graphStoreCasesAnswersValueAnnotations value))], [("bidirectional", toJSON (graphStoreCasesAnswersValueBidirectional value))]]))

data GraphStoreCasesConnections = GraphStoreCasesConnections
  { graphStoreCasesConnectionsResourceId :: Text,
    graphStoreCasesConnectionsAnswers :: KM.KeyMap GraphStoreCasesAnswersValue
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesConnections where parseJSON = withObject "GraphStoreCasesConnections" (\fields -> GraphStoreCasesConnections <$> (fields .: "resourceId") <*> (fields .: "answers") <* constant fields "read" (String "connections") <* onlyMembers ["read", "resourceId", "answers"] fields)

instance ToJSON GraphStoreCasesConnections where toJSON value = Object (KM.fromList (concat [[("read", String "connections")], [("resourceId", toJSON (graphStoreCasesConnectionsResourceId value))], [("answers", toJSON (graphStoreCasesConnectionsAnswers value))]]))

graphStoreCasesConnectionsRead :: GraphStoreCasesConnections -> Text
graphStoreCasesConnectionsRead _ = "connections"

data GraphStoreCasesAnswersItem = GraphStoreCasesAnswersItem
  { graphStoreCasesAnswersItemType :: Text,
    graphStoreCasesAnswersItemCount :: Integer
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesAnswersItem where parseJSON = withObject "GraphStoreCasesAnswersItem" (\fields -> GraphStoreCasesAnswersItem <$> (fields .: "type") <*> (fields .: "count") <* onlyMembers ["type", "count"] fields)

instance ToJSON GraphStoreCasesAnswersItem where toJSON value = Object (KM.fromList (concat [[("type", toJSON (graphStoreCasesAnswersItemType value))], [("count", toJSON (graphStoreCasesAnswersItemCount value))]]))

data GraphStoreCasesEntityTypesCounted = GraphStoreCasesEntityTypesCounted
  { graphStoreCasesEntityTypesCountedAnswers :: [GraphStoreCasesAnswersItem]
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesEntityTypesCounted where parseJSON = withObject "GraphStoreCasesEntityTypesCounted" (\fields -> GraphStoreCasesEntityTypesCounted <$> (fields .: "answers") <* constant fields "read" (String "entityTypesCounted") <* onlyMembers ["read", "answers"] fields)

instance ToJSON GraphStoreCasesEntityTypesCounted where toJSON value = Object (KM.fromList (concat [[("read", String "entityTypesCounted")], [("answers", toJSON (graphStoreCasesEntityTypesCountedAnswers value))]]))

graphStoreCasesEntityTypesCountedRead :: GraphStoreCasesEntityTypesCounted -> Text
graphStoreCasesEntityTypesCountedRead _ = "entityTypesCounted"

data GraphStoreCasesReadsItem = GraphStoreCasesReadsItemResourceRead GraphStoreCasesResourceRead | GraphStoreCasesReadsItemResourcesListed GraphStoreCasesResourcesListed | GraphStoreCasesReadsItemAnnotationRead GraphStoreCasesAnnotationRead | GraphStoreCasesReadsItemAnnotationsOfResource GraphStoreCasesAnnotationsOfResource | GraphStoreCasesReadsItemReferencedBy GraphStoreCasesReferencedBy | GraphStoreCasesReadsItemConnections GraphStoreCasesConnections | GraphStoreCasesReadsItemEntityTypesCounted GraphStoreCasesEntityTypesCounted deriving (Eq, Show)

instance FromJSON GraphStoreCasesReadsItem where parseJSON = \value -> readMember "GraphStoreCasesReadsItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "resourceId"], signatureAllowed = Just ["read", "resourceId", "answers"], signatureFixed = [("read", [String "resourceRead"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesReadsItemResourceRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "entityTypes", "offset", "limit", "answers"], signatureAllowed = Just ["read", "entityTypes", "search", "archived", "offset", "limit", "answers"], signatureFixed = [("read", [String "resourcesListed"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesReadsItemResourcesListed <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "annotationId"], signatureAllowed = Just ["read", "annotationId", "answers"], signatureFixed = [("read", [String "annotationRead"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesReadsItemAnnotationRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "resourceId", "answers"], signatureAllowed = Just ["read", "resourceId", "answers"], signatureFixed = [("read", [String "annotationsOfResource"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesReadsItemAnnotationsOfResource <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "resourceId", "answers"], signatureAllowed = Just ["read", "resourceId", "motivation", "answers"], signatureFixed = [("read", [String "referencedBy"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesReadsItemReferencedBy <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "resourceId", "answers"], signatureAllowed = Just ["read", "resourceId", "answers"], signatureFixed = [("read", [String "connections"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesReadsItemConnections <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "answers"], signatureAllowed = Just ["read", "answers"], signatureFixed = [("read", [String "entityTypesCounted"])], signatureShape = Nothing, signatureValues = Nothing}], GraphStoreCasesReadsItemEntityTypesCounted <$> parseJSON value)] value

instance ToJSON GraphStoreCasesReadsItem where
  toJSON (GraphStoreCasesReadsItemResourceRead value) = toJSON value
  toJSON (GraphStoreCasesReadsItemResourcesListed value) = toJSON value
  toJSON (GraphStoreCasesReadsItemAnnotationRead value) = toJSON value
  toJSON (GraphStoreCasesReadsItemAnnotationsOfResource value) = toJSON value
  toJSON (GraphStoreCasesReadsItemReferencedBy value) = toJSON value
  toJSON (GraphStoreCasesReadsItemConnections value) = toJSON value
  toJSON (GraphStoreCasesReadsItemEntityTypesCounted value) = toJSON value

data GraphStoreCasesCasesItem = GraphStoreCasesCasesItem
  { graphStoreCasesCasesItemWhy :: Text,
    graphStoreCasesCasesItemWrites :: [GraphStoreCasesWritesItem],
    graphStoreCasesCasesItemReads :: [GraphStoreCasesReadsItem]
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesCasesItem where parseJSON = withObject "GraphStoreCasesCasesItem" (\fields -> GraphStoreCasesCasesItem <$> (fields .: "why") <*> (fields .: "writes") <*> (fields .: "reads") <* onlyMembers ["why", "writes", "reads"] fields)

instance ToJSON GraphStoreCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (graphStoreCasesCasesItemWhy value))], [("writes", toJSON (graphStoreCasesCasesItemWrites value))], [("reads", toJSON (graphStoreCasesCasesItemReads value))]]))

data GraphStoreCasesTable = GraphStoreCasesTable
  { graphStoreCasesTableComment :: Text,
    graphStoreCasesTableCases :: [GraphStoreCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON GraphStoreCasesTable where parseJSON = withObject "GraphStoreCasesTable" (\fields -> GraphStoreCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON GraphStoreCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (graphStoreCasesTableComment value))], [("cases", toJSON (graphStoreCasesTableCases value))]]))

data JobsFilterCasesJobType = JobsFilterCasesJobTypeMark | JobsFilterCasesJobTypeYield deriving (Eq, Show)

instance FromJSON JobsFilterCasesJobType where parseJSON = \value -> if value == String "mark" then pure JobsFilterCasesJobTypeMark else if value == String "yield" then pure JobsFilterCasesJobTypeYield else fail "unknown enumeration member"

instance ToJSON JobsFilterCasesJobType where
  toJSON JobsFilterCasesJobTypeMark = String "mark"
  toJSON JobsFilterCasesJobTypeYield = String "yield"

jobsFilterCasesJobTypeText :: JobsFilterCasesJobType -> Text
jobsFilterCasesJobTypeText JobsFilterCasesJobTypeMark = "mark"
jobsFilterCasesJobTypeText JobsFilterCasesJobTypeYield = "yield"

data JobsFilterCasesMotivation = JobsFilterCasesMotivationAssessing | JobsFilterCasesMotivationCommenting | JobsFilterCasesMotivationHighlighting | JobsFilterCasesMotivationLinking | JobsFilterCasesMotivationTagging deriving (Eq, Show)

instance FromJSON JobsFilterCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure JobsFilterCasesMotivationAssessing else if value == String "commenting" then pure JobsFilterCasesMotivationCommenting else if value == String "highlighting" then pure JobsFilterCasesMotivationHighlighting else if value == String "linking" then pure JobsFilterCasesMotivationLinking else if value == String "tagging" then pure JobsFilterCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON JobsFilterCasesMotivation where
  toJSON JobsFilterCasesMotivationAssessing = String "assessing"
  toJSON JobsFilterCasesMotivationCommenting = String "commenting"
  toJSON JobsFilterCasesMotivationHighlighting = String "highlighting"
  toJSON JobsFilterCasesMotivationLinking = String "linking"
  toJSON JobsFilterCasesMotivationTagging = String "tagging"

jobsFilterCasesMotivationText :: JobsFilterCasesMotivation -> Text
jobsFilterCasesMotivationText JobsFilterCasesMotivationAssessing = "assessing"
jobsFilterCasesMotivationText JobsFilterCasesMotivationCommenting = "commenting"
jobsFilterCasesMotivationText JobsFilterCasesMotivationHighlighting = "highlighting"
jobsFilterCasesMotivationText JobsFilterCasesMotivationLinking = "linking"
jobsFilterCasesMotivationText JobsFilterCasesMotivationTagging = "tagging"

data JobsFilterCasesParams = JobsFilterCasesParams
  { jobsFilterCasesParamsMotivation :: Maybe JobsFilterCasesMotivation,
    jobsFilterCasesParamsSchemaId :: Maybe Text,
    jobsFilterCasesParamsCategories :: Maybe [Text],
    jobsFilterCasesParamsTitle :: Maybe Text,
    jobsFilterCasesParamsStorageUri :: Maybe Text,
    jobsFilterCasesParamsOutputMediaType :: Maybe Text,
    jobsFilterCasesParamsTone :: Maybe Text,
    jobsFilterCasesParamsLanguage :: Maybe Text,
    jobsFilterCasesParamsEntityTypes :: Maybe [Text],
    jobsFilterCasesParamsResourceId :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON JobsFilterCasesParams where parseJSON = withObject "JobsFilterCasesParams" (\fields -> JobsFilterCasesParams <$> optional fields "motivation" <*> optional fields "schemaId" <*> optional fields "categories" <*> optional fields "title" <*> optional fields "storageUri" <*> optional fields "outputMediaType" <*> optional fields "tone" <*> optional fields "language" <*> optional fields "entityTypes" <*> optional fields "resourceId" <* onlyMembers ["motivation", "schemaId", "categories", "title", "storageUri", "outputMediaType", "tone", "language", "entityTypes", "resourceId"] fields)

instance ToJSON JobsFilterCasesParams where toJSON value = Object (KM.fromList (concat [optionalPair "motivation" (jobsFilterCasesParamsMotivation value), optionalPair "schemaId" (jobsFilterCasesParamsSchemaId value), optionalPair "categories" (jobsFilterCasesParamsCategories value), optionalPair "title" (jobsFilterCasesParamsTitle value), optionalPair "storageUri" (jobsFilterCasesParamsStorageUri value), optionalPair "outputMediaType" (jobsFilterCasesParamsOutputMediaType value), optionalPair "tone" (jobsFilterCasesParamsTone value), optionalPair "language" (jobsFilterCasesParamsLanguage value), optionalPair "entityTypes" (jobsFilterCasesParamsEntityTypes value), optionalPair "resourceId" (jobsFilterCasesParamsResourceId value)]))

data JobsFilterCasesJob = JobsFilterCasesJob
  { jobsFilterCasesJobJobType :: JobsFilterCasesJobType,
    jobsFilterCasesJobParams :: JobsFilterCasesParams
  }
  deriving (Eq, Show)

instance FromJSON JobsFilterCasesJob where parseJSON = withObject "JobsFilterCasesJob" (\fields -> JobsFilterCasesJob <$> (fields .: "jobType") <*> (fields .: "params") <* onlyMembers ["jobType", "params"] fields)

instance ToJSON JobsFilterCasesJob where toJSON value = Object (KM.fromList (concat [[("jobType", toJSON (jobsFilterCasesJobJobType value))], [("params", toJSON (jobsFilterCasesJobParams value))]]))

data JobsFilterCasesCasesItem = JobsFilterCasesCasesItem
  { jobsFilterCasesCasesItemWhy :: Text,
    jobsFilterCasesCasesItemFilter :: Value,
    jobsFilterCasesCasesItemJob :: JobsFilterCasesJob,
    jobsFilterCasesCasesItemMatches :: Bool
  }
  deriving (Eq, Show)

instance FromJSON JobsFilterCasesCasesItem where parseJSON = withObject "JobsFilterCasesCasesItem" (\fields -> JobsFilterCasesCasesItem <$> (fields .: "why") <*> (fields .: "filter") <*> (fields .: "job") <*> (fields .: "matches") <* onlyMembers ["why", "filter", "job", "matches"] fields)

instance ToJSON JobsFilterCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (jobsFilterCasesCasesItemWhy value))], [("filter", toJSON (jobsFilterCasesCasesItemFilter value))], [("job", toJSON (jobsFilterCasesCasesItemJob value))], [("matches", toJSON (jobsFilterCasesCasesItemMatches value))]]))

data JobsFilterCasesTable = JobsFilterCasesTable
  { jobsFilterCasesTableComment :: Text,
    jobsFilterCasesTableCases :: [JobsFilterCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON JobsFilterCasesTable where parseJSON = withObject "JobsFilterCasesTable" (\fields -> JobsFilterCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON JobsFilterCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (jobsFilterCasesTableComment value))], [("cases", toJSON (jobsFilterCasesTableCases value))]]))

data JobsRetryCasesFailureClass = JobsRetryCasesFailureClassTransient | JobsRetryCasesFailureClassDeterministic | JobsRetryCasesFailureClassWithheld deriving (Eq, Show)

instance FromJSON JobsRetryCasesFailureClass where parseJSON = \value -> if value == String "transient" then pure JobsRetryCasesFailureClassTransient else if value == String "deterministic" then pure JobsRetryCasesFailureClassDeterministic else if value == String "withheld" then pure JobsRetryCasesFailureClassWithheld else fail "unknown enumeration member"

instance ToJSON JobsRetryCasesFailureClass where
  toJSON JobsRetryCasesFailureClassTransient = String "transient"
  toJSON JobsRetryCasesFailureClassDeterministic = String "deterministic"
  toJSON JobsRetryCasesFailureClassWithheld = String "withheld"

jobsRetryCasesFailureClassText :: JobsRetryCasesFailureClass -> Text
jobsRetryCasesFailureClassText JobsRetryCasesFailureClassTransient = "transient"
jobsRetryCasesFailureClassText JobsRetryCasesFailureClassDeterministic = "deterministic"
jobsRetryCasesFailureClassText JobsRetryCasesFailureClassWithheld = "withheld"

data JobsRetryCasesCasesItem = JobsRetryCasesCasesItem
  { jobsRetryCasesCasesItemWhy :: Text,
    jobsRetryCasesCasesItemRetryCount :: Integer,
    jobsRetryCasesCasesItemMaxRetries :: Integer,
    jobsRetryCasesCasesItemFailureClass :: Maybe JobsRetryCasesFailureClass,
    jobsRetryCasesCasesItemRetries :: Bool
  }
  deriving (Eq, Show)

instance FromJSON JobsRetryCasesCasesItem where parseJSON = withObject "JobsRetryCasesCasesItem" (\fields -> JobsRetryCasesCasesItem <$> (fields .: "why") <*> (fields .: "retryCount") <*> (fields .: "maxRetries") <*> optional fields "failureClass" <*> (fields .: "retries") <* onlyMembers ["why", "retryCount", "maxRetries", "failureClass", "retries"] fields)

instance ToJSON JobsRetryCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (jobsRetryCasesCasesItemWhy value))], [("retryCount", toJSON (jobsRetryCasesCasesItemRetryCount value))], [("maxRetries", toJSON (jobsRetryCasesCasesItemMaxRetries value))], optionalPair "failureClass" (jobsRetryCasesCasesItemFailureClass value), [("retries", toJSON (jobsRetryCasesCasesItemRetries value))]]))

data JobsRetryCasesTable = JobsRetryCasesTable
  { jobsRetryCasesTableComment :: Text,
    jobsRetryCasesTableCases :: [JobsRetryCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON JobsRetryCasesTable where parseJSON = withObject "JobsRetryCasesTable" (\fields -> JobsRetryCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON JobsRetryCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (jobsRetryCasesTableComment value))], [("cases", toJSON (jobsRetryCasesTableCases value))]]))

data JsonBinaryCasesCasesItem = JsonBinaryCasesCasesItem
  { jsonBinaryCasesCasesItemWhy :: Text,
    jsonBinaryCasesCasesItemText :: Text,
    jsonBinaryCasesCasesItemBytes :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON JsonBinaryCasesCasesItem where parseJSON = withObject "JsonBinaryCasesCasesItem" (\fields -> JsonBinaryCasesCasesItem <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "bytes") <* onlyMembers ["why", "text", "bytes"] fields)

instance ToJSON JsonBinaryCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (jsonBinaryCasesCasesItemWhy value))], [("text", toJSON (jsonBinaryCasesCasesItemText value))], [("bytes", toJSON (jsonBinaryCasesCasesItemBytes value))]]))

data JsonBinaryCasesTable = JsonBinaryCasesTable
  { jsonBinaryCasesTableComment :: Text,
    jsonBinaryCasesTableCases :: [JsonBinaryCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON JsonBinaryCasesTable where parseJSON = withObject "JsonBinaryCasesTable" (\fields -> JsonBinaryCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON JsonBinaryCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (jsonBinaryCasesTableComment value))], [("cases", toJSON (jsonBinaryCasesTableCases value))]]))

data JsonNumberCasesCasesItem = JsonNumberCasesCasesItem
  { jsonNumberCasesCasesItemWhy :: Text,
    jsonNumberCasesCasesItemRead :: Text,
    jsonNumberCasesCasesItemWritten :: Text
  }
  deriving (Eq, Show)

instance FromJSON JsonNumberCasesCasesItem where parseJSON = withObject "JsonNumberCasesCasesItem" (\fields -> JsonNumberCasesCasesItem <$> (fields .: "why") <*> (fields .: "read") <*> (fields .: "written") <* onlyMembers ["why", "read", "written"] fields)

instance ToJSON JsonNumberCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (jsonNumberCasesCasesItemWhy value))], [("read", toJSON (jsonNumberCasesCasesItemRead value))], [("written", toJSON (jsonNumberCasesCasesItemWritten value))]]))

data JsonNumberCasesTable = JsonNumberCasesTable
  { jsonNumberCasesTableComment :: Text,
    jsonNumberCasesTableCases :: [JsonNumberCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON JsonNumberCasesTable where parseJSON = withObject "JsonNumberCasesTable" (\fields -> JsonNumberCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON JsonNumberCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (jsonNumberCasesTableComment value))], [("cases", toJSON (jsonNumberCasesTableCases value))]]))

data KbIdentityCasesCasesItem = KbIdentityCasesCasesItem
  { kbIdentityCasesCasesItemWhy :: Text,
    kbIdentityCasesCasesItemDir :: Text,
    kbIdentityCasesCasesItemConfig :: Maybe Text,
    kbIdentityCasesCasesItemRefused :: Bool,
    kbIdentityCasesCasesItemName :: Maybe Text,
    kbIdentityCasesCasesItemDomain :: Maybe Text,
    kbIdentityCasesCasesItemDid :: Maybe Text,
    kbIdentityCasesCasesItemResource :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON KbIdentityCasesCasesItem where parseJSON = withObject "KbIdentityCasesCasesItem" (\fields -> KbIdentityCasesCasesItem <$> (fields .: "why") <*> (fields .: "dir") <*> (fields .: "config") <*> (fields .: "refused") <*> (fields .: "name") <*> (fields .: "domain") <*> (fields .: "did") <*> (fields .: "resource") <* onlyMembers ["why", "dir", "config", "refused", "name", "domain", "did", "resource"] fields)

instance ToJSON KbIdentityCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (kbIdentityCasesCasesItemWhy value))], [("dir", toJSON (kbIdentityCasesCasesItemDir value))], [("config", toJSON (kbIdentityCasesCasesItemConfig value))], [("refused", toJSON (kbIdentityCasesCasesItemRefused value))], [("name", toJSON (kbIdentityCasesCasesItemName value))], [("domain", toJSON (kbIdentityCasesCasesItemDomain value))], [("did", toJSON (kbIdentityCasesCasesItemDid value))], [("resource", toJSON (kbIdentityCasesCasesItemResource value))]]))

data KbIdentityCasesTable = KbIdentityCasesTable
  { kbIdentityCasesTableComment :: Text,
    kbIdentityCasesTableCases :: [KbIdentityCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON KbIdentityCasesTable where parseJSON = withObject "KbIdentityCasesTable" (\fields -> KbIdentityCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON KbIdentityCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (kbIdentityCasesTableComment value))], [("cases", toJSON (kbIdentityCasesTableCases value))]]))

data LibrarianDeriveViewsCasesGraphConnection = LibrarianDeriveViewsCasesGraphConnection
  { librarianDeriveViewsCasesGraphConnectionResourceId :: Text,
    librarianDeriveViewsCasesGraphConnectionResourceName :: Text,
    librarianDeriveViewsCasesGraphConnectionEntityTypes :: [Text],
    librarianDeriveViewsCasesGraphConnectionBidirectional :: Bool
  }
  deriving (Eq, Show)

instance FromJSON LibrarianDeriveViewsCasesGraphConnection where parseJSON = withObject "LibrarianDeriveViewsCasesGraphConnection" (\fields -> LibrarianDeriveViewsCasesGraphConnection <$> (fields .: "resourceId") <*> (fields .: "resourceName") <*> (fields .: "entityTypes") <*> (fields .: "bidirectional") <* onlyMembers ["resourceId", "resourceName", "entityTypes", "bidirectional"] fields)

instance ToJSON LibrarianDeriveViewsCasesGraphConnection where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (librarianDeriveViewsCasesGraphConnectionResourceId value))], [("resourceName", toJSON (librarianDeriveViewsCasesGraphConnectionResourceName value))], [("entityTypes", toJSON (librarianDeriveViewsCasesGraphConnectionEntityTypes value))], [("bidirectional", toJSON (librarianDeriveViewsCasesGraphConnectionBidirectional value))]]))

data LibrarianDeriveViewsCasesGraphCiter = LibrarianDeriveViewsCasesGraphCiter
  { librarianDeriveViewsCasesGraphCiterResourceId :: Text,
    librarianDeriveViewsCasesGraphCiterResourceName :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianDeriveViewsCasesGraphCiter where parseJSON = withObject "LibrarianDeriveViewsCasesGraphCiter" (\fields -> LibrarianDeriveViewsCasesGraphCiter <$> (fields .: "resourceId") <*> (fields .: "resourceName") <* onlyMembers ["resourceId", "resourceName"] fields)

instance ToJSON LibrarianDeriveViewsCasesGraphCiter where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (librarianDeriveViewsCasesGraphCiterResourceId value))], [("resourceName", toJSON (librarianDeriveViewsCasesGraphCiterResourceName value))]]))

data LibrarianDeriveViewsCasesKnowledgeGraphViews = LibrarianDeriveViewsCasesKnowledgeGraphViews
  { librarianDeriveViewsCasesKnowledgeGraphViewsConnections :: [LibrarianDeriveViewsCasesGraphConnection],
    librarianDeriveViewsCasesKnowledgeGraphViewsCitedBy :: [LibrarianDeriveViewsCasesGraphCiter],
    librarianDeriveViewsCasesKnowledgeGraphViewsCitedByCount :: Integer,
    librarianDeriveViewsCasesKnowledgeGraphViewsSiblingEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianDeriveViewsCasesKnowledgeGraphViews where parseJSON = withObject "LibrarianDeriveViewsCasesKnowledgeGraphViews" (\fields -> LibrarianDeriveViewsCasesKnowledgeGraphViews <$> (fields .: "connections") <*> (fields .: "citedBy") <*> (fields .: "citedByCount") <*> (fields .: "siblingEntityTypes") <* onlyMembers ["connections", "citedBy", "citedByCount", "siblingEntityTypes"] fields)

instance ToJSON LibrarianDeriveViewsCasesKnowledgeGraphViews where toJSON value = Object (KM.fromList (concat [[("connections", toJSON (librarianDeriveViewsCasesKnowledgeGraphViewsConnections value))], [("citedBy", toJSON (librarianDeriveViewsCasesKnowledgeGraphViewsCitedBy value))], [("citedByCount", toJSON (librarianDeriveViewsCasesKnowledgeGraphViewsCitedByCount value))], [("siblingEntityTypes", toJSON (librarianDeriveViewsCasesKnowledgeGraphViewsSiblingEntityTypes value))]]))

data LibrarianDeriveViewsCasesCasesItem = LibrarianDeriveViewsCasesCasesItem
  { librarianDeriveViewsCasesCasesItemWhy :: Text,
    librarianDeriveViewsCasesCasesItemGraph :: Value,
    librarianDeriveViewsCasesCasesItemResource :: Text,
    librarianDeriveViewsCasesCasesItemAnnotation :: Maybe Text,
    librarianDeriveViewsCasesCasesItemViews :: LibrarianDeriveViewsCasesKnowledgeGraphViews
  }
  deriving (Eq, Show)

instance FromJSON LibrarianDeriveViewsCasesCasesItem where parseJSON = withObject "LibrarianDeriveViewsCasesCasesItem" (\fields -> LibrarianDeriveViewsCasesCasesItem <$> (fields .: "why") <*> (fields .: "graph") <*> (fields .: "resource") <*> optional fields "annotation" <*> (fields .: "views") <* onlyMembers ["why", "graph", "resource", "annotation", "views"] fields)

instance ToJSON LibrarianDeriveViewsCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianDeriveViewsCasesCasesItemWhy value))], [("graph", toJSON (librarianDeriveViewsCasesCasesItemGraph value))], [("resource", toJSON (librarianDeriveViewsCasesCasesItemResource value))], optionalPair "annotation" (librarianDeriveViewsCasesCasesItemAnnotation value), [("views", toJSON (librarianDeriveViewsCasesCasesItemViews value))]]))

data LibrarianDeriveViewsCasesTable = LibrarianDeriveViewsCasesTable
  { librarianDeriveViewsCasesTableComment :: Text,
    librarianDeriveViewsCasesTableCases :: [LibrarianDeriveViewsCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianDeriveViewsCasesTable where parseJSON = withObject "LibrarianDeriveViewsCasesTable" (\fields -> LibrarianDeriveViewsCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON LibrarianDeriveViewsCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianDeriveViewsCasesTableComment value))], [("cases", toJSON (librarianDeriveViewsCasesTableCases value))]]))

data LibrarianKnowledgeGraphCasesConnectionsItem = LibrarianKnowledgeGraphCasesConnectionsItem
  { librarianKnowledgeGraphCasesConnectionsItemResource :: Value,
    librarianKnowledgeGraphCasesConnectionsItemBidirectional :: Bool
  }
  deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesConnectionsItem where parseJSON = withObject "LibrarianKnowledgeGraphCasesConnectionsItem" (\fields -> LibrarianKnowledgeGraphCasesConnectionsItem <$> (fields .: "resource") <*> (fields .: "bidirectional") <* onlyMembers ["resource", "bidirectional"] fields)

instance ToJSON LibrarianKnowledgeGraphCasesConnectionsItem where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (librarianKnowledgeGraphCasesConnectionsItemResource value))], [("bidirectional", toJSON (librarianKnowledgeGraphCasesConnectionsItemBidirectional value))]]))

data LibrarianKnowledgeGraphCasesFurtherValue = LibrarianKnowledgeGraphCasesFurtherValue
  { librarianKnowledgeGraphCasesFurtherValueConnections :: [LibrarianKnowledgeGraphCasesConnectionsItem],
    librarianKnowledgeGraphCasesFurtherValueReferencedBy :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesFurtherValue where parseJSON = withObject "LibrarianKnowledgeGraphCasesFurtherValue" (\fields -> LibrarianKnowledgeGraphCasesFurtherValue <$> (fields .: "connections") <*> (fields .: "referencedBy") <* onlyMembers ["connections", "referencedBy"] fields)

instance ToJSON LibrarianKnowledgeGraphCasesFurtherValue where toJSON value = Object (KM.fromList (concat [[("connections", toJSON (librarianKnowledgeGraphCasesFurtherValueConnections value))], [("referencedBy", toJSON (librarianKnowledgeGraphCasesFurtherValueReferencedBy value))]]))

data LibrarianKnowledgeGraphCasesGraph = LibrarianKnowledgeGraphCasesGraph
  { librarianKnowledgeGraphCasesGraphResource :: [Maybe Value],
    librarianKnowledgeGraphCasesGraphConnections :: [LibrarianKnowledgeGraphCasesConnectionsItem],
    librarianKnowledgeGraphCasesGraphReferencedBy :: [Value],
    librarianKnowledgeGraphCasesGraphAnnotations :: [Value],
    librarianKnowledgeGraphCasesGraphFurther :: Maybe (KM.KeyMap LibrarianKnowledgeGraphCasesFurtherValue)
  }
  deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesGraph where parseJSON = withObject "LibrarianKnowledgeGraphCasesGraph" (\fields -> LibrarianKnowledgeGraphCasesGraph <$> (fields .: "resource") <*> (fields .: "connections") <*> (fields .: "referencedBy") <*> (fields .: "annotations") <*> optional fields "further" <* onlyMembers ["resource", "connections", "referencedBy", "annotations", "further"] fields)

instance ToJSON LibrarianKnowledgeGraphCasesGraph where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (librarianKnowledgeGraphCasesGraphResource value))], [("connections", toJSON (librarianKnowledgeGraphCasesGraphConnections value))], [("referencedBy", toJSON (librarianKnowledgeGraphCasesGraphReferencedBy value))], [("annotations", toJSON (librarianKnowledgeGraphCasesGraphAnnotations value))], optionalPair "further" (librarianKnowledgeGraphCasesGraphFurther value)]))

data LibrarianKnowledgeGraphCasesResourceAnnotations = LibrarianKnowledgeGraphCasesResourceAnnotations
  { librarianKnowledgeGraphCasesResourceAnnotationsResourceId :: Text,
    librarianKnowledgeGraphCasesResourceAnnotationsAnnotations :: [Value],
    librarianKnowledgeGraphCasesResourceAnnotationsVersion :: Integer,
    librarianKnowledgeGraphCasesResourceAnnotationsUpdatedAt :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesResourceAnnotations where parseJSON = withObject "LibrarianKnowledgeGraphCasesResourceAnnotations" (\fields -> LibrarianKnowledgeGraphCasesResourceAnnotations <$> (fields .: "resourceId") <*> (fields .: "annotations") <*> (fields .: "version") <*> (fields .: "updatedAt") <* onlyMembers ["resourceId", "annotations", "version", "updatedAt"] fields)

instance ToJSON LibrarianKnowledgeGraphCasesResourceAnnotations where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (librarianKnowledgeGraphCasesResourceAnnotationsResourceId value))], [("annotations", toJSON (librarianKnowledgeGraphCasesResourceAnnotationsAnnotations value))], [("version", toJSON (librarianKnowledgeGraphCasesResourceAnnotationsVersion value))], [("updatedAt", toJSON (librarianKnowledgeGraphCasesResourceAnnotationsUpdatedAt value))]]))

data LibrarianKnowledgeGraphCasesResourceView = LibrarianKnowledgeGraphCasesResourceView
  { librarianKnowledgeGraphCasesResourceViewResource :: Value,
    librarianKnowledgeGraphCasesResourceViewAnnotations :: LibrarianKnowledgeGraphCasesResourceAnnotations,
    librarianKnowledgeGraphCasesResourceViewLastSequence :: Integer
  }
  deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesResourceView where parseJSON = withObject "LibrarianKnowledgeGraphCasesResourceView" (\fields -> LibrarianKnowledgeGraphCasesResourceView <$> (fields .: "resource") <*> (fields .: "annotations") <*> (fields .: "lastSequence") <* onlyMembers ["resource", "annotations", "lastSequence"] fields)

instance ToJSON LibrarianKnowledgeGraphCasesResourceView where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (librarianKnowledgeGraphCasesResourceViewResource value))], [("annotations", toJSON (librarianKnowledgeGraphCasesResourceViewAnnotations value))], [("lastSequence", toJSON (librarianKnowledgeGraphCasesResourceViewLastSequence value))]]))

data LibrarianKnowledgeGraphCasesAnswers = LibrarianKnowledgeGraphCasesAnswers
  { librarianKnowledgeGraphCasesAnswersWhy :: Text,
    librarianKnowledgeGraphCasesAnswersResource :: Text,
    librarianKnowledgeGraphCasesAnswersDepth :: Maybe Integer,
    librarianKnowledgeGraphCasesAnswersGraph :: LibrarianKnowledgeGraphCasesGraph,
    librarianKnowledgeGraphCasesAnswersViews :: KM.KeyMap LibrarianKnowledgeGraphCasesResourceView,
    librarianKnowledgeGraphCasesAnswersApplied :: Bool,
    librarianKnowledgeGraphCasesAnswersWaited :: Integer,
    librarianKnowledgeGraphCasesAnswersKnowledgeGraph :: Value
  }
  deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesAnswers where parseJSON = withObject "LibrarianKnowledgeGraphCasesAnswers" (\fields -> LibrarianKnowledgeGraphCasesAnswers <$> (fields .: "why") <*> (fields .: "resource") <*> optional fields "depth" <*> (fields .: "graph") <*> (fields .: "views") <*> (fields .: "applied") <*> (fields .: "waited") <*> (fields .: "knowledgeGraph") <* onlyMembers ["why", "resource", "depth", "graph", "views", "applied", "waited", "knowledgeGraph"] fields)

instance ToJSON LibrarianKnowledgeGraphCasesAnswers where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianKnowledgeGraphCasesAnswersWhy value))], [("resource", toJSON (librarianKnowledgeGraphCasesAnswersResource value))], optionalPair "depth" (librarianKnowledgeGraphCasesAnswersDepth value), [("graph", toJSON (librarianKnowledgeGraphCasesAnswersGraph value))], [("views", toJSON (librarianKnowledgeGraphCasesAnswersViews value))], [("applied", toJSON (librarianKnowledgeGraphCasesAnswersApplied value))], [("waited", toJSON (librarianKnowledgeGraphCasesAnswersWaited value))], [("knowledgeGraph", toJSON (librarianKnowledgeGraphCasesAnswersKnowledgeGraph value))]]))

data LibrarianKnowledgeGraphCasesFailsFails = LibrarianKnowledgeGraphCasesFailsFailsUnknown | LibrarianKnowledgeGraphCasesFailsFailsBehind deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesFailsFails where parseJSON = \value -> if value == String "unknown" then pure LibrarianKnowledgeGraphCasesFailsFailsUnknown else if value == String "behind" then pure LibrarianKnowledgeGraphCasesFailsFailsBehind else fail "unknown enumeration member"

instance ToJSON LibrarianKnowledgeGraphCasesFailsFails where
  toJSON LibrarianKnowledgeGraphCasesFailsFailsUnknown = String "unknown"
  toJSON LibrarianKnowledgeGraphCasesFailsFailsBehind = String "behind"

librarianKnowledgeGraphCasesFailsFailsText :: LibrarianKnowledgeGraphCasesFailsFails -> Text
librarianKnowledgeGraphCasesFailsFailsText LibrarianKnowledgeGraphCasesFailsFailsUnknown = "unknown"
librarianKnowledgeGraphCasesFailsFailsText LibrarianKnowledgeGraphCasesFailsFailsBehind = "behind"

data LibrarianKnowledgeGraphCasesFails = LibrarianKnowledgeGraphCasesFails
  { librarianKnowledgeGraphCasesFailsWhy :: Text,
    librarianKnowledgeGraphCasesFailsResource :: Text,
    librarianKnowledgeGraphCasesFailsDepth :: Maybe Integer,
    librarianKnowledgeGraphCasesFailsGraph :: LibrarianKnowledgeGraphCasesGraph,
    librarianKnowledgeGraphCasesFailsViews :: KM.KeyMap LibrarianKnowledgeGraphCasesResourceView,
    librarianKnowledgeGraphCasesFailsApplied :: Bool,
    librarianKnowledgeGraphCasesFailsWaited :: Integer,
    librarianKnowledgeGraphCasesFailsFails :: LibrarianKnowledgeGraphCasesFailsFails
  }
  deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesFails where parseJSON = withObject "LibrarianKnowledgeGraphCasesFails" (\fields -> LibrarianKnowledgeGraphCasesFails <$> (fields .: "why") <*> (fields .: "resource") <*> optional fields "depth" <*> (fields .: "graph") <*> (fields .: "views") <*> (fields .: "applied") <*> (fields .: "waited") <*> (fields .: "fails") <* onlyMembers ["why", "resource", "depth", "graph", "views", "applied", "waited", "fails"] fields)

instance ToJSON LibrarianKnowledgeGraphCasesFails where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianKnowledgeGraphCasesFailsWhy value))], [("resource", toJSON (librarianKnowledgeGraphCasesFailsResource value))], optionalPair "depth" (librarianKnowledgeGraphCasesFailsDepth value), [("graph", toJSON (librarianKnowledgeGraphCasesFailsGraph value))], [("views", toJSON (librarianKnowledgeGraphCasesFailsViews value))], [("applied", toJSON (librarianKnowledgeGraphCasesFailsApplied value))], [("waited", toJSON (librarianKnowledgeGraphCasesFailsWaited value))], [("fails", toJSON (librarianKnowledgeGraphCasesFailsFails value))]]))

data LibrarianKnowledgeGraphCasesCasesItem = LibrarianKnowledgeGraphCasesCasesItemAnswers LibrarianKnowledgeGraphCasesAnswers | LibrarianKnowledgeGraphCasesCasesItemFails LibrarianKnowledgeGraphCasesFails deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesCasesItem where parseJSON = \value -> readMember "LibrarianKnowledgeGraphCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "resource", "graph", "views", "applied", "waited", "knowledgeGraph"], signatureAllowed = Just ["why", "resource", "depth", "graph", "views", "applied", "waited", "knowledgeGraph"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianKnowledgeGraphCasesCasesItemAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "resource", "graph", "views", "applied", "waited", "fails"], signatureAllowed = Just ["why", "resource", "depth", "graph", "views", "applied", "waited", "fails"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianKnowledgeGraphCasesCasesItemFails <$> parseJSON value)] value

instance ToJSON LibrarianKnowledgeGraphCasesCasesItem where
  toJSON (LibrarianKnowledgeGraphCasesCasesItemAnswers value) = toJSON value
  toJSON (LibrarianKnowledgeGraphCasesCasesItemFails value) = toJSON value

data LibrarianKnowledgeGraphCasesTable = LibrarianKnowledgeGraphCasesTable
  { librarianKnowledgeGraphCasesTableComment :: Text,
    librarianKnowledgeGraphCasesTableCases :: [LibrarianKnowledgeGraphCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianKnowledgeGraphCasesTable where parseJSON = withObject "LibrarianKnowledgeGraphCasesTable" (\fields -> LibrarianKnowledgeGraphCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON LibrarianKnowledgeGraphCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianKnowledgeGraphCasesTableComment value))], [("cases", toJSON (librarianKnowledgeGraphCasesTableCases value))]]))

data LibrarianPromptCasesElements = LibrarianPromptCasesElements
  { librarianPromptCasesElementsScore :: Value,
    librarianPromptCasesElementsReferenceSuggestions :: Value
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesElements where parseJSON = withObject "LibrarianPromptCasesElements" (\fields -> LibrarianPromptCasesElements <$> (fields .: "score") <*> (fields .: "reference-suggestions") <* onlyMembers ["score", "reference-suggestions"] fields)

instance ToJSON LibrarianPromptCasesElements where toJSON value = Object (KM.fromList (concat [[("score", toJSON (librarianPromptCasesElementsScore value))], [("reference-suggestions", toJSON (librarianPromptCasesElementsReferenceSuggestions value))]]))

data LibrarianPromptCasesMotivation = LibrarianPromptCasesMotivationAssessing | LibrarianPromptCasesMotivationCommenting | LibrarianPromptCasesMotivationHighlighting | LibrarianPromptCasesMotivationLinking | LibrarianPromptCasesMotivationTagging deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure LibrarianPromptCasesMotivationAssessing else if value == String "commenting" then pure LibrarianPromptCasesMotivationCommenting else if value == String "highlighting" then pure LibrarianPromptCasesMotivationHighlighting else if value == String "linking" then pure LibrarianPromptCasesMotivationLinking else if value == String "tagging" then pure LibrarianPromptCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON LibrarianPromptCasesMotivation where
  toJSON LibrarianPromptCasesMotivationAssessing = String "assessing"
  toJSON LibrarianPromptCasesMotivationCommenting = String "commenting"
  toJSON LibrarianPromptCasesMotivationHighlighting = String "highlighting"
  toJSON LibrarianPromptCasesMotivationLinking = String "linking"
  toJSON LibrarianPromptCasesMotivationTagging = String "tagging"

librarianPromptCasesMotivationText :: LibrarianPromptCasesMotivation -> Text
librarianPromptCasesMotivationText LibrarianPromptCasesMotivationAssessing = "assessing"
librarianPromptCasesMotivationText LibrarianPromptCasesMotivationCommenting = "commenting"
librarianPromptCasesMotivationText LibrarianPromptCasesMotivationHighlighting = "highlighting"
librarianPromptCasesMotivationText LibrarianPromptCasesMotivationLinking = "linking"
librarianPromptCasesMotivationText LibrarianPromptCasesMotivationTagging = "tagging"

data LibrarianPromptCasesCandidatesItem = LibrarianPromptCasesCandidatesItem
  { librarianPromptCasesCandidatesItemId :: Text,
    librarianPromptCasesCandidatesItemName :: Text,
    librarianPromptCasesCandidatesItemEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesCandidatesItem where parseJSON = withObject "LibrarianPromptCasesCandidatesItem" (\fields -> LibrarianPromptCasesCandidatesItem <$> (fields .: "id") <*> (fields .: "name") <*> (fields .: "entityTypes") <* onlyMembers ["id", "name", "entityTypes"] fields)

instance ToJSON LibrarianPromptCasesCandidatesItem where toJSON value = Object (KM.fromList (concat [[("id", toJSON (librarianPromptCasesCandidatesItemId value))], [("name", toJSON (librarianPromptCasesCandidatesItemName value))], [("entityTypes", toJSON (librarianPromptCasesCandidatesItemEntityTypes value))]]))

data LibrarianPromptCasesFrom = LibrarianPromptCasesFrom
  { librarianPromptCasesFromSelected :: Maybe Text,
    librarianPromptCasesFromHint :: Maybe Text,
    librarianPromptCasesFromMotivation :: LibrarianPromptCasesMotivation,
    librarianPromptCasesFromSource :: Text,
    librarianPromptCasesFromBody :: Maybe Text,
    librarianPromptCasesFromEntityTypes :: [Text],
    librarianPromptCasesFromConnected :: [Text],
    librarianPromptCasesFromRelationship :: Maybe Text,
    librarianPromptCasesFromCandidates :: [LibrarianPromptCasesCandidatesItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesFrom where parseJSON = withObject "LibrarianPromptCasesFrom" (\fields -> LibrarianPromptCasesFrom <$> optional fields "selected" <*> optional fields "hint" <*> (fields .: "motivation") <*> (fields .: "source") <*> optional fields "body" <*> (fields .: "entityTypes") <*> (fields .: "connected") <*> optional fields "relationship" <*> (fields .: "candidates") <* onlyMembers ["selected", "hint", "motivation", "source", "body", "entityTypes", "connected", "relationship", "candidates"] fields)

instance ToJSON LibrarianPromptCasesFrom where toJSON value = Object (KM.fromList (concat [optionalPair "selected" (librarianPromptCasesFromSelected value), optionalPair "hint" (librarianPromptCasesFromHint value), [("motivation", toJSON (librarianPromptCasesFromMotivation value))], [("source", toJSON (librarianPromptCasesFromSource value))], optionalPair "body" (librarianPromptCasesFromBody value), [("entityTypes", toJSON (librarianPromptCasesFromEntityTypes value))], [("connected", toJSON (librarianPromptCasesFromConnected value))], optionalPair "relationship" (librarianPromptCasesFromRelationship value), [("candidates", toJSON (librarianPromptCasesFromCandidates value))]]))

data LibrarianPromptCasesObject = LibrarianPromptCasesObject
  { librarianPromptCasesObjectRepeat :: Text,
    librarianPromptCasesObjectTimes :: Integer
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesObject where parseJSON = withObject "LibrarianPromptCasesObject" (\fields -> LibrarianPromptCasesObject <$> (fields .: "repeat") <*> (fields .: "times") <* onlyMembers ["repeat", "times"] fields)

instance ToJSON LibrarianPromptCasesObject where toJSON value = Object (KM.fromList (concat [[("repeat", toJSON (librarianPromptCasesObjectRepeat value))], [("times", toJSON (librarianPromptCasesObjectTimes value))]]))

data LibrarianPromptCasesTextItem = LibrarianPromptCasesTextItemString Text | LibrarianPromptCasesTextItemObject LibrarianPromptCasesObject deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesTextItem where parseJSON = \value -> readMember "LibrarianPromptCasesTextItem" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesTextItemString <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["repeat", "times"], signatureAllowed = Just ["repeat", "times"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesTextItemObject <$> parseJSON value)] value

instance ToJSON LibrarianPromptCasesTextItem where
  toJSON (LibrarianPromptCasesTextItemString value) = toJSON value
  toJSON (LibrarianPromptCasesTextItemObject value) = toJSON value

data LibrarianPromptCasesText = LibrarianPromptCasesTextString Text | LibrarianPromptCasesTextArray [LibrarianPromptCasesTextItem] deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesText where parseJSON = \value -> readMember "LibrarianPromptCasesText" [([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesTextString <$> parseJSON value), ([Signature {signatureKind = ListKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesTextArray <$> parseJSON value)] value

instance ToJSON LibrarianPromptCasesText where
  toJSON (LibrarianPromptCasesTextString value) = toJSON value
  toJSON (LibrarianPromptCasesTextArray value) = toJSON value

data LibrarianPromptCasesScore = LibrarianPromptCasesScore
  { librarianPromptCasesScoreWhy :: Text,
    librarianPromptCasesScoreFrom :: LibrarianPromptCasesFrom,
    librarianPromptCasesScoreText :: LibrarianPromptCasesText,
    librarianPromptCasesScoreMaxTokens :: Integer,
    librarianPromptCasesScoreTemperature :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesScore where parseJSON = withObject "LibrarianPromptCasesScore" (\fields -> LibrarianPromptCasesScore <$> (fields .: "why") <*> (fields .: "from") <*> (fields .: "text") <*> (fields .: "maxTokens") <*> (fields .: "temperature") <* constant fields "prompt" (String "score") <* onlyMembers ["why", "prompt", "from", "text", "maxTokens", "temperature"] fields)

instance ToJSON LibrarianPromptCasesScore where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianPromptCasesScoreWhy value))], [("prompt", String "score")], [("from", toJSON (librarianPromptCasesScoreFrom value))], [("text", toJSON (librarianPromptCasesScoreText value))], [("maxTokens", toJSON (librarianPromptCasesScoreMaxTokens value))], [("temperature", toJSON (librarianPromptCasesScoreTemperature value))]]))

librarianPromptCasesScorePrompt :: LibrarianPromptCasesScore -> Text
librarianPromptCasesScorePrompt _ = "score"

data LibrarianPromptCasesRelationshipFrom = LibrarianPromptCasesRelationshipFrom
  { librarianPromptCasesRelationshipFromPassage :: Text,
    librarianPromptCasesRelationshipFromConnected :: [Text],
    librarianPromptCasesRelationshipFromCitedBy :: [Text],
    librarianPromptCasesRelationshipFromSiblingEntityTypes :: [Text],
    librarianPromptCasesRelationshipFromEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesRelationshipFrom where parseJSON = withObject "LibrarianPromptCasesRelationshipFrom" (\fields -> LibrarianPromptCasesRelationshipFrom <$> (fields .: "passage") <*> (fields .: "connected") <*> (fields .: "citedBy") <*> (fields .: "siblingEntityTypes") <*> (fields .: "entityTypes") <* onlyMembers ["passage", "connected", "citedBy", "siblingEntityTypes", "entityTypes"] fields)

instance ToJSON LibrarianPromptCasesRelationshipFrom where toJSON value = Object (KM.fromList (concat [[("passage", toJSON (librarianPromptCasesRelationshipFromPassage value))], [("connected", toJSON (librarianPromptCasesRelationshipFromConnected value))], [("citedBy", toJSON (librarianPromptCasesRelationshipFromCitedBy value))], [("siblingEntityTypes", toJSON (librarianPromptCasesRelationshipFromSiblingEntityTypes value))], [("entityTypes", toJSON (librarianPromptCasesRelationshipFromEntityTypes value))]]))

data LibrarianPromptCasesRelationship = LibrarianPromptCasesRelationship
  { librarianPromptCasesRelationshipWhy :: Text,
    librarianPromptCasesRelationshipFrom :: LibrarianPromptCasesRelationshipFrom,
    librarianPromptCasesRelationshipText :: LibrarianPromptCasesText,
    librarianPromptCasesRelationshipMaxTokens :: Integer,
    librarianPromptCasesRelationshipTemperature :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesRelationship where parseJSON = withObject "LibrarianPromptCasesRelationship" (\fields -> LibrarianPromptCasesRelationship <$> (fields .: "why") <*> (fields .: "from") <*> (fields .: "text") <*> (fields .: "maxTokens") <*> (fields .: "temperature") <* constant fields "prompt" (String "relationship") <* onlyMembers ["why", "prompt", "from", "text", "maxTokens", "temperature"] fields)

instance ToJSON LibrarianPromptCasesRelationship where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianPromptCasesRelationshipWhy value))], [("prompt", String "relationship")], [("from", toJSON (librarianPromptCasesRelationshipFrom value))], [("text", toJSON (librarianPromptCasesRelationshipText value))], [("maxTokens", toJSON (librarianPromptCasesRelationshipMaxTokens value))], [("temperature", toJSON (librarianPromptCasesRelationshipTemperature value))]]))

librarianPromptCasesRelationshipPrompt :: LibrarianPromptCasesRelationship -> Text
librarianPromptCasesRelationshipPrompt _ = "relationship"

data LibrarianPromptCasesResourceSummaryFrom = LibrarianPromptCasesResourceSummaryFrom
  { librarianPromptCasesResourceSummaryFromName :: Text,
    librarianPromptCasesResourceSummaryFromContent :: LibrarianPromptCasesText,
    librarianPromptCasesResourceSummaryFromEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesResourceSummaryFrom where parseJSON = withObject "LibrarianPromptCasesResourceSummaryFrom" (\fields -> LibrarianPromptCasesResourceSummaryFrom <$> (fields .: "name") <*> (fields .: "content") <*> (fields .: "entityTypes") <* onlyMembers ["name", "content", "entityTypes"] fields)

instance ToJSON LibrarianPromptCasesResourceSummaryFrom where toJSON value = Object (KM.fromList (concat [[("name", toJSON (librarianPromptCasesResourceSummaryFromName value))], [("content", toJSON (librarianPromptCasesResourceSummaryFromContent value))], [("entityTypes", toJSON (librarianPromptCasesResourceSummaryFromEntityTypes value))]]))

data LibrarianPromptCasesResourceSummary = LibrarianPromptCasesResourceSummary
  { librarianPromptCasesResourceSummaryWhy :: Text,
    librarianPromptCasesResourceSummaryFrom :: LibrarianPromptCasesResourceSummaryFrom,
    librarianPromptCasesResourceSummaryText :: LibrarianPromptCasesText,
    librarianPromptCasesResourceSummaryMaxTokens :: Integer,
    librarianPromptCasesResourceSummaryTemperature :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesResourceSummary where parseJSON = withObject "LibrarianPromptCasesResourceSummary" (\fields -> LibrarianPromptCasesResourceSummary <$> (fields .: "why") <*> (fields .: "from") <*> (fields .: "text") <*> (fields .: "maxTokens") <*> (fields .: "temperature") <* constant fields "prompt" (String "resource-summary") <* onlyMembers ["why", "prompt", "from", "text", "maxTokens", "temperature"] fields)

instance ToJSON LibrarianPromptCasesResourceSummary where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianPromptCasesResourceSummaryWhy value))], [("prompt", String "resource-summary")], [("from", toJSON (librarianPromptCasesResourceSummaryFrom value))], [("text", toJSON (librarianPromptCasesResourceSummaryText value))], [("maxTokens", toJSON (librarianPromptCasesResourceSummaryMaxTokens value))], [("temperature", toJSON (librarianPromptCasesResourceSummaryTemperature value))]]))

librarianPromptCasesResourceSummaryPrompt :: LibrarianPromptCasesResourceSummary -> Text
librarianPromptCasesResourceSummaryPrompt _ = "resource-summary"

data LibrarianPromptCasesReferenceSuggestionsFrom = LibrarianPromptCasesReferenceSuggestionsFrom
  { librarianPromptCasesReferenceSuggestionsFromTitle :: Text,
    librarianPromptCasesReferenceSuggestionsFromEntityType :: Maybe Text,
    librarianPromptCasesReferenceSuggestionsFromStub :: Maybe LibrarianPromptCasesText
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesReferenceSuggestionsFrom where parseJSON = withObject "LibrarianPromptCasesReferenceSuggestionsFrom" (\fields -> LibrarianPromptCasesReferenceSuggestionsFrom <$> (fields .: "title") <*> optional fields "entityType" <*> optional fields "stub" <* onlyMembers ["title", "entityType", "stub"] fields)

instance ToJSON LibrarianPromptCasesReferenceSuggestionsFrom where toJSON value = Object (KM.fromList (concat [[("title", toJSON (librarianPromptCasesReferenceSuggestionsFromTitle value))], optionalPair "entityType" (librarianPromptCasesReferenceSuggestionsFromEntityType value), optionalPair "stub" (librarianPromptCasesReferenceSuggestionsFromStub value)]))

data LibrarianPromptCasesReferenceSuggestions = LibrarianPromptCasesReferenceSuggestions
  { librarianPromptCasesReferenceSuggestionsWhy :: Text,
    librarianPromptCasesReferenceSuggestionsFrom :: LibrarianPromptCasesReferenceSuggestionsFrom,
    librarianPromptCasesReferenceSuggestionsText :: LibrarianPromptCasesText,
    librarianPromptCasesReferenceSuggestionsMaxTokens :: Integer,
    librarianPromptCasesReferenceSuggestionsTemperature :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesReferenceSuggestions where parseJSON = withObject "LibrarianPromptCasesReferenceSuggestions" (\fields -> LibrarianPromptCasesReferenceSuggestions <$> (fields .: "why") <*> (fields .: "from") <*> (fields .: "text") <*> (fields .: "maxTokens") <*> (fields .: "temperature") <* constant fields "prompt" (String "reference-suggestions") <* onlyMembers ["why", "prompt", "from", "text", "maxTokens", "temperature"] fields)

instance ToJSON LibrarianPromptCasesReferenceSuggestions where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianPromptCasesReferenceSuggestionsWhy value))], [("prompt", String "reference-suggestions")], [("from", toJSON (librarianPromptCasesReferenceSuggestionsFrom value))], [("text", toJSON (librarianPromptCasesReferenceSuggestionsText value))], [("maxTokens", toJSON (librarianPromptCasesReferenceSuggestionsMaxTokens value))], [("temperature", toJSON (librarianPromptCasesReferenceSuggestionsTemperature value))]]))

librarianPromptCasesReferenceSuggestionsPrompt :: LibrarianPromptCasesReferenceSuggestions -> Text
librarianPromptCasesReferenceSuggestionsPrompt _ = "reference-suggestions"

data LibrarianPromptCasesAnnotationSummaryFrom = LibrarianPromptCasesAnnotationSummaryFrom
  { librarianPromptCasesAnnotationSummaryFromResource :: Text,
    librarianPromptCasesAnnotationSummaryFromBefore :: LibrarianPromptCasesText,
    librarianPromptCasesAnnotationSummaryFromSelected :: Text,
    librarianPromptCasesAnnotationSummaryFromAfter :: LibrarianPromptCasesText,
    librarianPromptCasesAnnotationSummaryFromEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesAnnotationSummaryFrom where parseJSON = withObject "LibrarianPromptCasesAnnotationSummaryFrom" (\fields -> LibrarianPromptCasesAnnotationSummaryFrom <$> (fields .: "resource") <*> (fields .: "before") <*> (fields .: "selected") <*> (fields .: "after") <*> (fields .: "entityTypes") <* onlyMembers ["resource", "before", "selected", "after", "entityTypes"] fields)

instance ToJSON LibrarianPromptCasesAnnotationSummaryFrom where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (librarianPromptCasesAnnotationSummaryFromResource value))], [("before", toJSON (librarianPromptCasesAnnotationSummaryFromBefore value))], [("selected", toJSON (librarianPromptCasesAnnotationSummaryFromSelected value))], [("after", toJSON (librarianPromptCasesAnnotationSummaryFromAfter value))], [("entityTypes", toJSON (librarianPromptCasesAnnotationSummaryFromEntityTypes value))]]))

data LibrarianPromptCasesAnnotationSummary = LibrarianPromptCasesAnnotationSummary
  { librarianPromptCasesAnnotationSummaryWhy :: Text,
    librarianPromptCasesAnnotationSummaryFrom :: LibrarianPromptCasesAnnotationSummaryFrom,
    librarianPromptCasesAnnotationSummaryText :: LibrarianPromptCasesText,
    librarianPromptCasesAnnotationSummaryMaxTokens :: Integer,
    librarianPromptCasesAnnotationSummaryTemperature :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesAnnotationSummary where parseJSON = withObject "LibrarianPromptCasesAnnotationSummary" (\fields -> LibrarianPromptCasesAnnotationSummary <$> (fields .: "why") <*> (fields .: "from") <*> (fields .: "text") <*> (fields .: "maxTokens") <*> (fields .: "temperature") <* constant fields "prompt" (String "annotation-summary") <* onlyMembers ["why", "prompt", "from", "text", "maxTokens", "temperature"] fields)

instance ToJSON LibrarianPromptCasesAnnotationSummary where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianPromptCasesAnnotationSummaryWhy value))], [("prompt", String "annotation-summary")], [("from", toJSON (librarianPromptCasesAnnotationSummaryFrom value))], [("text", toJSON (librarianPromptCasesAnnotationSummaryText value))], [("maxTokens", toJSON (librarianPromptCasesAnnotationSummaryMaxTokens value))], [("temperature", toJSON (librarianPromptCasesAnnotationSummaryTemperature value))]]))

librarianPromptCasesAnnotationSummaryPrompt :: LibrarianPromptCasesAnnotationSummary -> Text
librarianPromptCasesAnnotationSummaryPrompt _ = "annotation-summary"

data LibrarianPromptCasesCasesItem = LibrarianPromptCasesCasesItemScore LibrarianPromptCasesScore | LibrarianPromptCasesCasesItemRelationship LibrarianPromptCasesRelationship | LibrarianPromptCasesCasesItemResourceSummary LibrarianPromptCasesResourceSummary | LibrarianPromptCasesCasesItemReferenceSuggestions LibrarianPromptCasesReferenceSuggestions | LibrarianPromptCasesCasesItemAnnotationSummary LibrarianPromptCasesAnnotationSummary deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesCasesItem where parseJSON = \value -> readMember "LibrarianPromptCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureAllowed = Just ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureFixed = [("prompt", [String "score"])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesCasesItemScore <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureAllowed = Just ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureFixed = [("prompt", [String "relationship"])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesCasesItemRelationship <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureAllowed = Just ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureFixed = [("prompt", [String "resource-summary"])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesCasesItemResourceSummary <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureAllowed = Just ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureFixed = [("prompt", [String "reference-suggestions"])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesCasesItemReferenceSuggestions <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureAllowed = Just ["why", "prompt", "from", "text", "maxTokens", "temperature"], signatureFixed = [("prompt", [String "annotation-summary"])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianPromptCasesCasesItemAnnotationSummary <$> parseJSON value)] value

instance ToJSON LibrarianPromptCasesCasesItem where
  toJSON (LibrarianPromptCasesCasesItemScore value) = toJSON value
  toJSON (LibrarianPromptCasesCasesItemRelationship value) = toJSON value
  toJSON (LibrarianPromptCasesCasesItemResourceSummary value) = toJSON value
  toJSON (LibrarianPromptCasesCasesItemReferenceSuggestions value) = toJSON value
  toJSON (LibrarianPromptCasesCasesItemAnnotationSummary value) = toJSON value

data LibrarianPromptCasesTable = LibrarianPromptCasesTable
  { librarianPromptCasesTableComment :: Text,
    librarianPromptCasesTableElements :: LibrarianPromptCasesElements,
    librarianPromptCasesTableCases :: [LibrarianPromptCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptCasesTable where parseJSON = withObject "LibrarianPromptCasesTable" (\fields -> LibrarianPromptCasesTable <$> (fields .: "$comment") <*> (fields .: "elements") <*> (fields .: "cases") <* onlyMembers ["$comment", "elements", "cases"] fields)

instance ToJSON LibrarianPromptCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianPromptCasesTableComment value))], [("elements", toJSON (librarianPromptCasesTableElements value))], [("cases", toJSON (librarianPromptCasesTableCases value))]]))

data LibrarianReplyCasesScoresItem = LibrarianReplyCasesScoresItem
  { librarianReplyCasesScoresItemCandidate :: Integer,
    librarianReplyCasesScoresItemScore :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON LibrarianReplyCasesScoresItem where parseJSON = withObject "LibrarianReplyCasesScoresItem" (\fields -> LibrarianReplyCasesScoresItem <$> (fields .: "candidate") <*> (fields .: "score") <* onlyMembers ["candidate", "score"] fields)

instance ToJSON LibrarianReplyCasesScoresItem where toJSON value = Object (KM.fromList (concat [[("candidate", toJSON (librarianReplyCasesScoresItemCandidate value))], [("score", toJSON (librarianReplyCasesScoresItemScore value))]]))

data LibrarianReplyCasesScores = LibrarianReplyCasesScores
  { librarianReplyCasesScoresWhy :: Text,
    librarianReplyCasesScoresElements :: [Value],
    librarianReplyCasesScoresCandidates :: Integer,
    librarianReplyCasesScoresScores :: [LibrarianReplyCasesScoresItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianReplyCasesScores where parseJSON = withObject "LibrarianReplyCasesScores" (\fields -> LibrarianReplyCasesScores <$> (fields .: "why") <*> (fields .: "elements") <*> (fields .: "candidates") <*> (fields .: "scores") <* constant fields "reader" (String "scores") <* onlyMembers ["why", "reader", "elements", "candidates", "scores"] fields)

instance ToJSON LibrarianReplyCasesScores where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianReplyCasesScoresWhy value))], [("reader", String "scores")], [("elements", toJSON (librarianReplyCasesScoresElements value))], [("candidates", toJSON (librarianReplyCasesScoresCandidates value))], [("scores", toJSON (librarianReplyCasesScoresScores value))]]))

librarianReplyCasesScoresReader :: LibrarianReplyCasesScores -> Text
librarianReplyCasesScoresReader _ = "scores"

data LibrarianReplyCasesSuggestions = LibrarianReplyCasesSuggestions
  { librarianReplyCasesSuggestionsWhy :: Text,
    librarianReplyCasesSuggestionsElements :: [Value],
    librarianReplyCasesSuggestionsSuggestions :: Maybe [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianReplyCasesSuggestions where parseJSON = withObject "LibrarianReplyCasesSuggestions" (\fields -> LibrarianReplyCasesSuggestions <$> (fields .: "why") <*> (fields .: "elements") <*> (fields .: "suggestions") <* constant fields "reader" (String "suggestions") <* onlyMembers ["why", "reader", "elements", "suggestions"] fields)

instance ToJSON LibrarianReplyCasesSuggestions where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianReplyCasesSuggestionsWhy value))], [("reader", String "suggestions")], [("elements", toJSON (librarianReplyCasesSuggestionsElements value))], [("suggestions", toJSON (librarianReplyCasesSuggestionsSuggestions value))]]))

librarianReplyCasesSuggestionsReader :: LibrarianReplyCasesSuggestions -> Text
librarianReplyCasesSuggestionsReader _ = "suggestions"

data LibrarianReplyCasesCasesItem = LibrarianReplyCasesCasesItemScores LibrarianReplyCasesScores | LibrarianReplyCasesCasesItemSuggestions LibrarianReplyCasesSuggestions deriving (Eq, Show)

instance FromJSON LibrarianReplyCasesCasesItem where parseJSON = \value -> readMember "LibrarianReplyCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "reader", "elements", "candidates", "scores"], signatureAllowed = Just ["why", "reader", "elements", "candidates", "scores"], signatureFixed = [("reader", [String "scores"])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianReplyCasesCasesItemScores <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "reader", "elements", "suggestions"], signatureAllowed = Just ["why", "reader", "elements", "suggestions"], signatureFixed = [("reader", [String "suggestions"])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianReplyCasesCasesItemSuggestions <$> parseJSON value)] value

instance ToJSON LibrarianReplyCasesCasesItem where
  toJSON (LibrarianReplyCasesCasesItemScores value) = toJSON value
  toJSON (LibrarianReplyCasesCasesItemSuggestions value) = toJSON value

data LibrarianReplyCasesTable = LibrarianReplyCasesTable
  { librarianReplyCasesTableComment :: Text,
    librarianReplyCasesTableCases :: [LibrarianReplyCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianReplyCasesTable where parseJSON = withObject "LibrarianReplyCasesTable" (\fields -> LibrarianReplyCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON LibrarianReplyCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianReplyCasesTableComment value))], [("cases", toJSON (librarianReplyCasesTableCases value))]]))

data LibrarianScoreCasesObject = LibrarianScoreCasesObject
  { librarianScoreCasesObjectFails :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesObject where parseJSON = withObject "LibrarianScoreCasesObject" (\fields -> LibrarianScoreCasesObject <$> (fields .: "fails") <* onlyMembers ["fails"] fields)

instance ToJSON LibrarianScoreCasesObject where toJSON value = Object (KM.fromList (concat [[("fails", toJSON (librarianScoreCasesObjectFails value))]]))

data LibrarianScoreCasesByName = LibrarianScoreCasesByNameArray [Text] | LibrarianScoreCasesByNameObject LibrarianScoreCasesObject deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesByName where parseJSON = \value -> readMember "LibrarianScoreCasesByName" [([Signature {signatureKind = ListKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianScoreCasesByNameArray <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fails"], signatureAllowed = Just ["fails"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianScoreCasesByNameObject <$> parseJSON value)] value

instance ToJSON LibrarianScoreCasesByName where
  toJSON (LibrarianScoreCasesByNameArray value) = toJSON value
  toJSON (LibrarianScoreCasesByNameObject value) = toJSON value

data LibrarianScoreCasesByIdValue = LibrarianScoreCasesByIdValueHeld | LibrarianScoreCasesByIdValueAbsent | LibrarianScoreCasesByIdValueFails deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesByIdValue where parseJSON = \value -> if value == String "held" then pure LibrarianScoreCasesByIdValueHeld else if value == String "absent" then pure LibrarianScoreCasesByIdValueAbsent else if value == String "fails" then pure LibrarianScoreCasesByIdValueFails else fail "unknown enumeration member"

instance ToJSON LibrarianScoreCasesByIdValue where
  toJSON LibrarianScoreCasesByIdValueHeld = String "held"
  toJSON LibrarianScoreCasesByIdValueAbsent = String "absent"
  toJSON LibrarianScoreCasesByIdValueFails = String "fails"

librarianScoreCasesByIdValueText :: LibrarianScoreCasesByIdValue -> Text
librarianScoreCasesByIdValueText LibrarianScoreCasesByIdValueHeld = "held"
librarianScoreCasesByIdValueText LibrarianScoreCasesByIdValueAbsent = "absent"
librarianScoreCasesByIdValueText LibrarianScoreCasesByIdValueFails = "fails"

data LibrarianScoreCasesGraph = LibrarianScoreCasesGraph
  { librarianScoreCasesGraphByName :: Maybe LibrarianScoreCasesByName,
    librarianScoreCasesGraphByEntityType :: Maybe [Text],
    librarianScoreCasesGraphById :: Maybe (KM.KeyMap LibrarianScoreCasesByIdValue)
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesGraph where parseJSON = withObject "LibrarianScoreCasesGraph" (\fields -> LibrarianScoreCasesGraph <$> optional fields "byName" <*> optional fields "byEntityType" <*> optional fields "byId" <* onlyMembers ["byName", "byEntityType", "byId"] fields)

instance ToJSON LibrarianScoreCasesGraph where toJSON value = Object (KM.fromList (concat [optionalPair "byName" (librarianScoreCasesGraphByName value), optionalPair "byEntityType" (librarianScoreCasesGraphByEntityType value), optionalPair "byId" (librarianScoreCasesGraphById value)]))

data LibrarianScoreCasesHitsItem = LibrarianScoreCasesHitsItem
  { librarianScoreCasesHitsItemResourceId :: Text,
    librarianScoreCasesHitsItemScore :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesHitsItem where parseJSON = withObject "LibrarianScoreCasesHitsItem" (\fields -> LibrarianScoreCasesHitsItem <$> (fields .: "resourceId") <*> (fields .: "score") <* onlyMembers ["resourceId", "score"] fields)

instance ToJSON LibrarianScoreCasesHitsItem where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (librarianScoreCasesHitsItemResourceId value))], [("score", toJSON (librarianScoreCasesHitsItemScore value))]]))

data LibrarianScoreCasesHits = LibrarianScoreCasesHits
  { librarianScoreCasesHitsHits :: [LibrarianScoreCasesHitsItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesHits where parseJSON = withObject "LibrarianScoreCasesHits" (\fields -> LibrarianScoreCasesHits <$> (fields .: "hits") <* onlyMembers ["hits"] fields)

instance ToJSON LibrarianScoreCasesHits where toJSON value = Object (KM.fromList (concat [[("hits", toJSON (librarianScoreCasesHitsHits value))]]))

data LibrarianScoreCasesFails = LibrarianScoreCasesFails deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesFails where parseJSON = withObject "LibrarianScoreCasesFails" (\fields -> pure LibrarianScoreCasesFails <* constant fields "fails" (Bool True) <* onlyMembers ["fails"] fields)

instance ToJSON LibrarianScoreCasesFails where toJSON _ = Object (KM.fromList (concat [[("fails", Bool True)]]))

librarianScoreCasesFailsFails :: LibrarianScoreCasesFails -> Bool
librarianScoreCasesFailsFails _ = True

data LibrarianScoreCasesVectors = LibrarianScoreCasesVectorsHits LibrarianScoreCasesHits | LibrarianScoreCasesVectorsFails LibrarianScoreCasesFails deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesVectors where parseJSON = \value -> readMember "LibrarianScoreCasesVectors" [([Signature {signatureKind = ObjectKind, signatureRequired = ["hits"], signatureAllowed = Just ["hits"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianScoreCasesVectorsHits <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fails"], signatureAllowed = Just ["fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianScoreCasesVectorsFails <$> parseJSON value)] value

instance ToJSON LibrarianScoreCasesVectors where
  toJSON (LibrarianScoreCasesVectorsHits value) = toJSON value
  toJSON (LibrarianScoreCasesVectorsFails value) = toJSON value

data LibrarianScoreCasesViewsValue = LibrarianScoreCasesViewsValueHeld | LibrarianScoreCasesViewsValueAbsent deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesViewsValue where parseJSON = \value -> if value == String "held" then pure LibrarianScoreCasesViewsValueHeld else if value == String "absent" then pure LibrarianScoreCasesViewsValueAbsent else fail "unknown enumeration member"

instance ToJSON LibrarianScoreCasesViewsValue where
  toJSON LibrarianScoreCasesViewsValueHeld = String "held"
  toJSON LibrarianScoreCasesViewsValueAbsent = String "absent"

librarianScoreCasesViewsValueText :: LibrarianScoreCasesViewsValue -> Text
librarianScoreCasesViewsValueText LibrarianScoreCasesViewsValueHeld = "held"
librarianScoreCasesViewsValueText LibrarianScoreCasesViewsValueAbsent = "absent"

data LibrarianScoreCasesLibrarianPromptScore = LibrarianScoreCasesLibrarianPromptScore
  { librarianScoreCasesLibrarianPromptScoreCandidate :: Scientific,
    librarianScoreCasesLibrarianPromptScoreScore :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesLibrarianPromptScore where parseJSON = withObject "LibrarianScoreCasesLibrarianPromptScore" (\fields -> LibrarianScoreCasesLibrarianPromptScore <$> (fields .: "candidate") <*> (fields .: "score") <* onlyMembers ["candidate", "score"] fields)

instance ToJSON LibrarianScoreCasesLibrarianPromptScore where toJSON value = Object (KM.fromList (concat [[("candidate", toJSON (librarianScoreCasesLibrarianPromptScoreCandidate value))], [("score", toJSON (librarianScoreCasesLibrarianPromptScoreScore value))]]))

data LibrarianScoreCasesAnswers = LibrarianScoreCasesAnswers
  { librarianScoreCasesAnswersShown :: [Text],
    librarianScoreCasesAnswersAnswers :: [LibrarianScoreCasesLibrarianPromptScore]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesAnswers where parseJSON = withObject "LibrarianScoreCasesAnswers" (\fields -> LibrarianScoreCasesAnswers <$> (fields .: "shown") <*> (fields .: "answers") <* onlyMembers ["shown", "answers"] fields)

instance ToJSON LibrarianScoreCasesAnswers where toJSON value = Object (KM.fromList (concat [[("shown", toJSON (librarianScoreCasesAnswersShown value))], [("answers", toJSON (librarianScoreCasesAnswersAnswers value))]]))

data LibrarianScoreCasesModelFails = MkLibrarianScoreCasesModelFails
  { librarianScoreCasesModelFailsShown :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesModelFails where parseJSON = withObject "LibrarianScoreCasesModelFails" (\fields -> MkLibrarianScoreCasesModelFails <$> (fields .: "shown") <* constant fields "fails" (Bool True) <* onlyMembers ["shown", "fails"] fields)

instance ToJSON LibrarianScoreCasesModelFails where toJSON value = Object (KM.fromList (concat [[("shown", toJSON (librarianScoreCasesModelFailsShown value))], [("fails", Bool True)]]))

librarianScoreCasesModelFailsFails :: LibrarianScoreCasesModelFails -> Bool
librarianScoreCasesModelFailsFails _ = True

data LibrarianScoreCasesModel = LibrarianScoreCasesModelAnswers LibrarianScoreCasesAnswers | LibrarianScoreCasesModelFails LibrarianScoreCasesModelFails deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesModel where parseJSON = \value -> readMember "LibrarianScoreCasesModel" [([Signature {signatureKind = ObjectKind, signatureRequired = ["shown", "answers"], signatureAllowed = Just ["shown", "answers"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianScoreCasesModelAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["shown", "fails"], signatureAllowed = Just ["shown", "fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianScoreCasesModelFails <$> parseJSON value)] value

instance ToJSON LibrarianScoreCasesModel where
  toJSON (LibrarianScoreCasesModelAnswers value) = toJSON value
  toJSON (LibrarianScoreCasesModelFails value) = toJSON value

data LibrarianScoreCasesResultsItem = LibrarianScoreCasesResultsItem
  { librarianScoreCasesResultsItemId :: Text,
    librarianScoreCasesResultsItemScore :: Scientific,
    librarianScoreCasesResultsItemMatchReason :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesResultsItem where parseJSON = withObject "LibrarianScoreCasesResultsItem" (\fields -> LibrarianScoreCasesResultsItem <$> (fields .: "id") <*> (fields .: "score") <*> (fields .: "matchReason") <* onlyMembers ["id", "score", "matchReason"] fields)

instance ToJSON LibrarianScoreCasesResultsItem where toJSON value = Object (KM.fromList (concat [[("id", toJSON (librarianScoreCasesResultsItemId value))], [("score", toJSON (librarianScoreCasesResultsItemScore value))], [("matchReason", toJSON (librarianScoreCasesResultsItemMatchReason value))]]))

data LibrarianScoreCasesResults = LibrarianScoreCasesResults
  { librarianScoreCasesResultsWhy :: Text,
    librarianScoreCasesResultsNow :: Text,
    librarianScoreCasesResultsRequest :: Value,
    librarianScoreCasesResultsResources :: [Value],
    librarianScoreCasesResultsGraph :: LibrarianScoreCasesGraph,
    librarianScoreCasesResultsVectors :: Maybe LibrarianScoreCasesVectors,
    librarianScoreCasesResultsTerm :: Text,
    librarianScoreCasesResultsViews :: Maybe (KM.KeyMap LibrarianScoreCasesViewsValue),
    librarianScoreCasesResultsModel :: Maybe LibrarianScoreCasesModel,
    librarianScoreCasesResultsResults :: [LibrarianScoreCasesResultsItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesResults where parseJSON = withObject "LibrarianScoreCasesResults" (\fields -> LibrarianScoreCasesResults <$> (fields .: "why") <*> (fields .: "now") <*> (fields .: "request") <*> (fields .: "resources") <*> (fields .: "graph") <*> optional fields "vectors" <*> (fields .: "term") <*> optional fields "views" <*> optional fields "model" <*> (fields .: "results") <* onlyMembers ["why", "now", "request", "resources", "graph", "vectors", "term", "views", "model", "results"] fields)

instance ToJSON LibrarianScoreCasesResults where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianScoreCasesResultsWhy value))], [("now", toJSON (librarianScoreCasesResultsNow value))], [("request", toJSON (librarianScoreCasesResultsRequest value))], [("resources", toJSON (librarianScoreCasesResultsResources value))], [("graph", toJSON (librarianScoreCasesResultsGraph value))], optionalPair "vectors" (librarianScoreCasesResultsVectors value), [("term", toJSON (librarianScoreCasesResultsTerm value))], optionalPair "views" (librarianScoreCasesResultsViews value), optionalPair "model" (librarianScoreCasesResultsModel value), [("results", toJSON (librarianScoreCasesResultsResults value))]]))

data LibrarianScoreCasesFailed = LibrarianScoreCasesFailed
  { librarianScoreCasesFailedWhy :: Text,
    librarianScoreCasesFailedNow :: Text,
    librarianScoreCasesFailedRequest :: Value,
    librarianScoreCasesFailedResources :: [Value],
    librarianScoreCasesFailedGraph :: LibrarianScoreCasesGraph,
    librarianScoreCasesFailedVectors :: Maybe LibrarianScoreCasesVectors,
    librarianScoreCasesFailedFailed :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesFailed where parseJSON = withObject "LibrarianScoreCasesFailed" (\fields -> LibrarianScoreCasesFailed <$> (fields .: "why") <*> (fields .: "now") <*> (fields .: "request") <*> (fields .: "resources") <*> (fields .: "graph") <*> optional fields "vectors" <*> (fields .: "failed") <* onlyMembers ["why", "now", "request", "resources", "graph", "vectors", "failed"] fields)

instance ToJSON LibrarianScoreCasesFailed where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianScoreCasesFailedWhy value))], [("now", toJSON (librarianScoreCasesFailedNow value))], [("request", toJSON (librarianScoreCasesFailedRequest value))], [("resources", toJSON (librarianScoreCasesFailedResources value))], [("graph", toJSON (librarianScoreCasesFailedGraph value))], optionalPair "vectors" (librarianScoreCasesFailedVectors value), [("failed", toJSON (librarianScoreCasesFailedFailed value))]]))

data LibrarianScoreCasesCasesItem = LibrarianScoreCasesCasesItemResults LibrarianScoreCasesResults | LibrarianScoreCasesCasesItemFailed LibrarianScoreCasesFailed deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesCasesItem where parseJSON = \value -> readMember "LibrarianScoreCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "now", "request", "resources", "graph", "term", "results"], signatureAllowed = Just ["why", "now", "request", "resources", "graph", "vectors", "term", "views", "model", "results"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianScoreCasesCasesItemResults <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "now", "request", "resources", "graph", "failed"], signatureAllowed = Just ["why", "now", "request", "resources", "graph", "vectors", "failed"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianScoreCasesCasesItemFailed <$> parseJSON value)] value

instance ToJSON LibrarianScoreCasesCasesItem where
  toJSON (LibrarianScoreCasesCasesItemResults value) = toJSON value
  toJSON (LibrarianScoreCasesCasesItemFailed value) = toJSON value

data LibrarianScoreCasesTable = LibrarianScoreCasesTable
  { librarianScoreCasesTableComment :: Text,
    librarianScoreCasesTableCases :: [LibrarianScoreCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianScoreCasesTable where parseJSON = withObject "LibrarianScoreCasesTable" (\fields -> LibrarianScoreCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON LibrarianScoreCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianScoreCasesTableComment value))], [("cases", toJSON (librarianScoreCasesTableCases value))]]))

data LibrarianSearchCasesMatchResourcesResponseMatchKind = LibrarianSearchCasesMatchResourcesResponseMatchKindLexical | LibrarianSearchCasesMatchResourcesResponseMatchKindSemantic deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesMatchResourcesResponseMatchKind where parseJSON = \value -> if value == String "lexical" then pure LibrarianSearchCasesMatchResourcesResponseMatchKindLexical else if value == String "semantic" then pure LibrarianSearchCasesMatchResourcesResponseMatchKindSemantic else fail "unknown enumeration member"

instance ToJSON LibrarianSearchCasesMatchResourcesResponseMatchKind where
  toJSON LibrarianSearchCasesMatchResourcesResponseMatchKindLexical = String "lexical"
  toJSON LibrarianSearchCasesMatchResourcesResponseMatchKindSemantic = String "semantic"

librarianSearchCasesMatchResourcesResponseMatchKindText :: LibrarianSearchCasesMatchResourcesResponseMatchKind -> Text
librarianSearchCasesMatchResourcesResponseMatchKindText LibrarianSearchCasesMatchResourcesResponseMatchKindLexical = "lexical"
librarianSearchCasesMatchResourcesResponseMatchKindText LibrarianSearchCasesMatchResourcesResponseMatchKindSemantic = "semantic"

data LibrarianSearchCasesPagePage = LibrarianSearchCasesPagePage
  { librarianSearchCasesPagePageResources :: [Value],
    librarianSearchCasesPagePageTotal :: Integer,
    librarianSearchCasesPagePageMatchKind :: LibrarianSearchCasesMatchResourcesResponseMatchKind
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesPagePage where parseJSON = withObject "LibrarianSearchCasesPagePage" (\fields -> LibrarianSearchCasesPagePage <$> (fields .: "resources") <*> (fields .: "total") <*> (fields .: "matchKind") <* onlyMembers ["resources", "total", "matchKind"] fields)

instance ToJSON LibrarianSearchCasesPagePage where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (librarianSearchCasesPagePageResources value))], [("total", toJSON (librarianSearchCasesPagePageTotal value))], [("matchKind", toJSON (librarianSearchCasesPagePageMatchKind value))]]))

data LibrarianSearchCasesAsked = LibrarianSearchCasesAsked
  { librarianSearchCasesAskedSearch :: Text,
    librarianSearchCasesAskedOffset :: Integer,
    librarianSearchCasesAskedLimit :: Integer,
    librarianSearchCasesAskedArchived :: Maybe Bool,
    librarianSearchCasesAskedEntityTypes :: Maybe [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesAsked where parseJSON = withObject "LibrarianSearchCasesAsked" (\fields -> LibrarianSearchCasesAsked <$> (fields .: "search") <*> (fields .: "offset") <*> (fields .: "limit") <*> optional fields "archived" <*> optional fields "entityTypes" <* onlyMembers ["search", "offset", "limit", "archived", "entityTypes"] fields)

instance ToJSON LibrarianSearchCasesAsked where toJSON value = Object (KM.fromList (concat [[("search", toJSON (librarianSearchCasesAskedSearch value))], [("offset", toJSON (librarianSearchCasesAskedOffset value))], [("limit", toJSON (librarianSearchCasesAskedLimit value))], optionalPair "archived" (librarianSearchCasesAskedArchived value), optionalPair "entityTypes" (librarianSearchCasesAskedEntityTypes value)]))

data LibrarianSearchCasesAnswersAnswers = LibrarianSearchCasesAnswersAnswers
  { librarianSearchCasesAnswersAnswersResources :: [Value],
    librarianSearchCasesAnswersAnswersTotal :: Integer
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesAnswersAnswers where parseJSON = withObject "LibrarianSearchCasesAnswersAnswers" (\fields -> LibrarianSearchCasesAnswersAnswers <$> (fields .: "resources") <*> (fields .: "total") <* onlyMembers ["resources", "total"] fields)

instance ToJSON LibrarianSearchCasesAnswersAnswers where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (librarianSearchCasesAnswersAnswersResources value))], [("total", toJSON (librarianSearchCasesAnswersAnswersTotal value))]]))

data LibrarianSearchCasesAnswers = LibrarianSearchCasesAnswers
  { librarianSearchCasesAnswersAsked :: LibrarianSearchCasesAsked,
    librarianSearchCasesAnswersAnswers :: LibrarianSearchCasesAnswersAnswers
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesAnswers where parseJSON = withObject "LibrarianSearchCasesAnswers" (\fields -> LibrarianSearchCasesAnswers <$> (fields .: "asked") <*> (fields .: "answers") <* onlyMembers ["asked", "answers"] fields)

instance ToJSON LibrarianSearchCasesAnswers where toJSON value = Object (KM.fromList (concat [[("asked", toJSON (librarianSearchCasesAnswersAsked value))], [("answers", toJSON (librarianSearchCasesAnswersAnswers value))]]))

data LibrarianSearchCasesFails = LibrarianSearchCasesFails
  { librarianSearchCasesFailsAsked :: LibrarianSearchCasesAsked
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesFails where parseJSON = withObject "LibrarianSearchCasesFails" (\fields -> LibrarianSearchCasesFails <$> (fields .: "asked") <* constant fields "fails" (Bool True) <* onlyMembers ["asked", "fails"] fields)

instance ToJSON LibrarianSearchCasesFails where toJSON value = Object (KM.fromList (concat [[("asked", toJSON (librarianSearchCasesFailsAsked value))], [("fails", Bool True)]]))

librarianSearchCasesFailsFails :: LibrarianSearchCasesFails -> Bool
librarianSearchCasesFailsFails _ = True

data LibrarianSearchCasesGraph = LibrarianSearchCasesGraphAnswers LibrarianSearchCasesAnswers | LibrarianSearchCasesGraphFails LibrarianSearchCasesFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesGraph where parseJSON = \value -> readMember "LibrarianSearchCasesGraph" [([Signature {signatureKind = ObjectKind, signatureRequired = ["asked", "answers"], signatureAllowed = Just ["asked", "answers"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesGraphAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["asked", "fails"], signatureAllowed = Just ["asked", "fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesGraphFails <$> parseJSON value)] value

instance ToJSON LibrarianSearchCasesGraph where
  toJSON (LibrarianSearchCasesGraphAnswers value) = toJSON value
  toJSON (LibrarianSearchCasesGraphFails value) = toJSON value

data LibrarianSearchCasesEmbeddingAnswers = MkLibrarianSearchCasesEmbeddingAnswers
  { librarianSearchCasesEmbeddingAnswersAsked :: Text,
    librarianSearchCasesEmbeddingAnswersAnswers :: [Scientific]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesEmbeddingAnswers where parseJSON = withObject "LibrarianSearchCasesEmbeddingAnswers" (\fields -> MkLibrarianSearchCasesEmbeddingAnswers <$> (fields .: "asked") <*> (fields .: "answers") <* onlyMembers ["asked", "answers"] fields)

instance ToJSON LibrarianSearchCasesEmbeddingAnswers where toJSON value = Object (KM.fromList (concat [[("asked", toJSON (librarianSearchCasesEmbeddingAnswersAsked value))], [("answers", toJSON (librarianSearchCasesEmbeddingAnswersAnswers value))]]))

data LibrarianSearchCasesEmbeddingFails = MkLibrarianSearchCasesEmbeddingFails
  { librarianSearchCasesEmbeddingFailsAsked :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesEmbeddingFails where parseJSON = withObject "LibrarianSearchCasesEmbeddingFails" (\fields -> MkLibrarianSearchCasesEmbeddingFails <$> (fields .: "asked") <* constant fields "fails" (Bool True) <* onlyMembers ["asked", "fails"] fields)

instance ToJSON LibrarianSearchCasesEmbeddingFails where toJSON value = Object (KM.fromList (concat [[("asked", toJSON (librarianSearchCasesEmbeddingFailsAsked value))], [("fails", Bool True)]]))

librarianSearchCasesEmbeddingFailsFails :: LibrarianSearchCasesEmbeddingFails -> Bool
librarianSearchCasesEmbeddingFailsFails _ = True

data LibrarianSearchCasesEmbedding = LibrarianSearchCasesEmbeddingAnswers LibrarianSearchCasesEmbeddingAnswers | LibrarianSearchCasesEmbeddingFails LibrarianSearchCasesEmbeddingFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesEmbedding where parseJSON = \value -> readMember "LibrarianSearchCasesEmbedding" [([Signature {signatureKind = ObjectKind, signatureRequired = ["asked", "answers"], signatureAllowed = Just ["asked", "answers"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesEmbeddingAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["asked", "fails"], signatureAllowed = Just ["asked", "fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesEmbeddingFails <$> parseJSON value)] value

instance ToJSON LibrarianSearchCasesEmbedding where
  toJSON (LibrarianSearchCasesEmbeddingAnswers value) = toJSON value
  toJSON (LibrarianSearchCasesEmbeddingFails value) = toJSON value

data LibrarianSearchCasesIndexAnswersAsked = LibrarianSearchCasesIndexAnswersAsked
  { librarianSearchCasesIndexAnswersAskedEmbedding :: [Scientific],
    librarianSearchCasesIndexAnswersAskedLimit :: Integer,
    librarianSearchCasesIndexAnswersAskedEntityTypes :: Maybe [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesIndexAnswersAsked where parseJSON = withObject "LibrarianSearchCasesIndexAnswersAsked" (\fields -> LibrarianSearchCasesIndexAnswersAsked <$> (fields .: "embedding") <*> (fields .: "limit") <*> optional fields "entityTypes" <* onlyMembers ["embedding", "limit", "entityTypes"] fields)

instance ToJSON LibrarianSearchCasesIndexAnswersAsked where toJSON value = Object (KM.fromList (concat [[("embedding", toJSON (librarianSearchCasesIndexAnswersAskedEmbedding value))], [("limit", toJSON (librarianSearchCasesIndexAnswersAskedLimit value))], optionalPair "entityTypes" (librarianSearchCasesIndexAnswersAskedEntityTypes value)]))

data LibrarianSearchCasesAnswersItem = LibrarianSearchCasesAnswersItem
  { librarianSearchCasesAnswersItemId :: Text,
    librarianSearchCasesAnswersItemResourceId :: Text,
    librarianSearchCasesAnswersItemScore :: Scientific,
    librarianSearchCasesAnswersItemText :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesAnswersItem where parseJSON = withObject "LibrarianSearchCasesAnswersItem" (\fields -> LibrarianSearchCasesAnswersItem <$> (fields .: "id") <*> (fields .: "resourceId") <*> (fields .: "score") <*> (fields .: "text") <* onlyMembers ["id", "resourceId", "score", "text"] fields)

instance ToJSON LibrarianSearchCasesAnswersItem where toJSON value = Object (KM.fromList (concat [[("id", toJSON (librarianSearchCasesAnswersItemId value))], [("resourceId", toJSON (librarianSearchCasesAnswersItemResourceId value))], [("score", toJSON (librarianSearchCasesAnswersItemScore value))], [("text", toJSON (librarianSearchCasesAnswersItemText value))]]))

data LibrarianSearchCasesIndexAnswers = MkLibrarianSearchCasesIndexAnswers
  { librarianSearchCasesIndexAnswersAsked :: LibrarianSearchCasesIndexAnswersAsked,
    librarianSearchCasesIndexAnswersAnswers :: [LibrarianSearchCasesAnswersItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesIndexAnswers where parseJSON = withObject "LibrarianSearchCasesIndexAnswers" (\fields -> MkLibrarianSearchCasesIndexAnswers <$> (fields .: "asked") <*> (fields .: "answers") <* onlyMembers ["asked", "answers"] fields)

instance ToJSON LibrarianSearchCasesIndexAnswers where toJSON value = Object (KM.fromList (concat [[("asked", toJSON (librarianSearchCasesIndexAnswersAsked value))], [("answers", toJSON (librarianSearchCasesIndexAnswersAnswers value))]]))

data LibrarianSearchCasesIndexFails = MkLibrarianSearchCasesIndexFails
  { librarianSearchCasesIndexFailsAsked :: LibrarianSearchCasesIndexAnswersAsked
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesIndexFails where parseJSON = withObject "LibrarianSearchCasesIndexFails" (\fields -> MkLibrarianSearchCasesIndexFails <$> (fields .: "asked") <* constant fields "fails" (Bool True) <* onlyMembers ["asked", "fails"] fields)

instance ToJSON LibrarianSearchCasesIndexFails where toJSON value = Object (KM.fromList (concat [[("asked", toJSON (librarianSearchCasesIndexFailsAsked value))], [("fails", Bool True)]]))

librarianSearchCasesIndexFailsFails :: LibrarianSearchCasesIndexFails -> Bool
librarianSearchCasesIndexFailsFails _ = True

data LibrarianSearchCasesIndex = LibrarianSearchCasesIndexAnswers LibrarianSearchCasesIndexAnswers | LibrarianSearchCasesIndexFails LibrarianSearchCasesIndexFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesIndex where parseJSON = \value -> readMember "LibrarianSearchCasesIndex" [([Signature {signatureKind = ObjectKind, signatureRequired = ["asked", "answers"], signatureAllowed = Just ["asked", "answers"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesIndexAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["asked", "fails"], signatureAllowed = Just ["asked", "fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesIndexFails <$> parseJSON value)] value

instance ToJSON LibrarianSearchCasesIndex where
  toJSON (LibrarianSearchCasesIndexAnswers value) = toJSON value
  toJSON (LibrarianSearchCasesIndexFails value) = toJSON value

data LibrarianSearchCasesItemGraphAnswers = MkLibrarianSearchCasesItemGraphAnswers
  { librarianSearchCasesItemGraphAnswersAnswers :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesItemGraphAnswers where parseJSON = withObject "LibrarianSearchCasesItemGraphAnswers" (\fields -> MkLibrarianSearchCasesItemGraphAnswers <$> (fields .: "answers") <* onlyMembers ["answers"] fields)

instance ToJSON LibrarianSearchCasesItemGraphAnswers where toJSON value = Object (KM.fromList (concat [[("answers", toJSON (librarianSearchCasesItemGraphAnswersAnswers value))]]))

data LibrarianSearchCasesItemGraphFails = MkLibrarianSearchCasesItemGraphFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesItemGraphFails where parseJSON = withObject "LibrarianSearchCasesItemGraphFails" (\fields -> pure MkLibrarianSearchCasesItemGraphFails <* constant fields "fails" (Bool True) <* onlyMembers ["fails"] fields)

instance ToJSON LibrarianSearchCasesItemGraphFails where toJSON _ = Object (KM.fromList (concat [[("fails", Bool True)]]))

librarianSearchCasesItemGraphFailsFails :: LibrarianSearchCasesItemGraphFails -> Bool
librarianSearchCasesItemGraphFailsFails _ = True

data LibrarianSearchCasesItemGraph = LibrarianSearchCasesItemGraphAnswers LibrarianSearchCasesItemGraphAnswers | LibrarianSearchCasesItemGraphFails LibrarianSearchCasesItemGraphFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesItemGraph where parseJSON = \value -> readMember "LibrarianSearchCasesItemGraph" [([Signature {signatureKind = ObjectKind, signatureRequired = ["answers"], signatureAllowed = Just ["answers"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesItemGraphAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fails"], signatureAllowed = Just ["fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesItemGraphFails <$> parseJSON value)] value

instance ToJSON LibrarianSearchCasesItemGraph where
  toJSON (LibrarianSearchCasesItemGraphAnswers value) = toJSON value
  toJSON (LibrarianSearchCasesItemGraphFails value) = toJSON value

data LibrarianSearchCasesResourceAnnotations = LibrarianSearchCasesResourceAnnotations
  { librarianSearchCasesResourceAnnotationsResourceId :: Text,
    librarianSearchCasesResourceAnnotationsAnnotations :: [Value],
    librarianSearchCasesResourceAnnotationsVersion :: Integer,
    librarianSearchCasesResourceAnnotationsUpdatedAt :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesResourceAnnotations where parseJSON = withObject "LibrarianSearchCasesResourceAnnotations" (\fields -> LibrarianSearchCasesResourceAnnotations <$> (fields .: "resourceId") <*> (fields .: "annotations") <*> (fields .: "version") <*> (fields .: "updatedAt") <* onlyMembers ["resourceId", "annotations", "version", "updatedAt"] fields)

instance ToJSON LibrarianSearchCasesResourceAnnotations where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (librarianSearchCasesResourceAnnotationsResourceId value))], [("annotations", toJSON (librarianSearchCasesResourceAnnotationsAnnotations value))], [("version", toJSON (librarianSearchCasesResourceAnnotationsVersion value))], [("updatedAt", toJSON (librarianSearchCasesResourceAnnotationsUpdatedAt value))]]))

data LibrarianSearchCasesResourceView = LibrarianSearchCasesResourceView
  { librarianSearchCasesResourceViewResource :: Value,
    librarianSearchCasesResourceViewAnnotations :: LibrarianSearchCasesResourceAnnotations,
    librarianSearchCasesResourceViewLastSequence :: Integer
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesResourceView where parseJSON = withObject "LibrarianSearchCasesResourceView" (\fields -> LibrarianSearchCasesResourceView <$> (fields .: "resource") <*> (fields .: "annotations") <*> (fields .: "lastSequence") <* onlyMembers ["resource", "annotations", "lastSequence"] fields)

instance ToJSON LibrarianSearchCasesResourceView where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (librarianSearchCasesResourceViewResource value))], [("annotations", toJSON (librarianSearchCasesResourceViewAnnotations value))], [("lastSequence", toJSON (librarianSearchCasesResourceViewLastSequence value))]]))

data LibrarianSearchCasesViewAnswers = MkLibrarianSearchCasesViewAnswers
  { librarianSearchCasesViewAnswersAnswers :: Maybe LibrarianSearchCasesResourceView
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesViewAnswers where parseJSON = withObject "LibrarianSearchCasesViewAnswers" (\fields -> MkLibrarianSearchCasesViewAnswers <$> (fields .: "answers") <* onlyMembers ["answers"] fields)

instance ToJSON LibrarianSearchCasesViewAnswers where toJSON value = Object (KM.fromList (concat [[("answers", toJSON (librarianSearchCasesViewAnswersAnswers value))]]))

data LibrarianSearchCasesViewFails = MkLibrarianSearchCasesViewFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesViewFails where parseJSON = withObject "LibrarianSearchCasesViewFails" (\fields -> pure MkLibrarianSearchCasesViewFails <* constant fields "fails" (Bool True) <* onlyMembers ["fails"] fields)

instance ToJSON LibrarianSearchCasesViewFails where toJSON _ = Object (KM.fromList (concat [[("fails", Bool True)]]))

librarianSearchCasesViewFailsFails :: LibrarianSearchCasesViewFails -> Bool
librarianSearchCasesViewFailsFails _ = True

data LibrarianSearchCasesView = LibrarianSearchCasesViewAnswers LibrarianSearchCasesViewAnswers | LibrarianSearchCasesViewFails LibrarianSearchCasesViewFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesView where parseJSON = \value -> readMember "LibrarianSearchCasesView" [([Signature {signatureKind = ObjectKind, signatureRequired = ["answers"], signatureAllowed = Just ["answers"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesViewAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fails"], signatureAllowed = Just ["fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesViewFails <$> parseJSON value)] value

instance ToJSON LibrarianSearchCasesView where
  toJSON (LibrarianSearchCasesViewAnswers value) = toJSON value
  toJSON (LibrarianSearchCasesViewFails value) = toJSON value

data LibrarianSearchCasesHydratedItem = LibrarianSearchCasesHydratedItem
  { librarianSearchCasesHydratedItemResource :: Text,
    librarianSearchCasesHydratedItemGraph :: LibrarianSearchCasesItemGraph,
    librarianSearchCasesHydratedItemView :: Maybe LibrarianSearchCasesView
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesHydratedItem where parseJSON = withObject "LibrarianSearchCasesHydratedItem" (\fields -> LibrarianSearchCasesHydratedItem <$> (fields .: "resource") <*> (fields .: "graph") <*> optional fields "view" <* onlyMembers ["resource", "graph", "view"] fields)

instance ToJSON LibrarianSearchCasesHydratedItem where toJSON value = Object (KM.fromList (concat [[("resource", toJSON (librarianSearchCasesHydratedItemResource value))], [("graph", toJSON (librarianSearchCasesHydratedItemGraph value))], optionalPair "view" (librarianSearchCasesHydratedItemView value)]))

data LibrarianSearchCasesPage = LibrarianSearchCasesPage
  { librarianSearchCasesPageFilters :: Value,
    librarianSearchCasesPageSemanticFloor :: Scientific,
    librarianSearchCasesPagePage :: LibrarianSearchCasesPagePage,
    librarianSearchCasesPageGraph :: Maybe LibrarianSearchCasesGraph,
    librarianSearchCasesPageEmbedding :: Maybe LibrarianSearchCasesEmbedding,
    librarianSearchCasesPageIndex :: Maybe LibrarianSearchCasesIndex,
    librarianSearchCasesPageHydrated :: Maybe [LibrarianSearchCasesHydratedItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesPage where parseJSON = withObject "LibrarianSearchCasesPage" (\fields -> LibrarianSearchCasesPage <$> (fields .: "filters") <*> (fields .: "semanticFloor") <*> (fields .: "page") <*> optional fields "graph" <*> optional fields "embedding" <*> optional fields "index" <*> optional fields "hydrated" <* onlyMembers ["filters", "semanticFloor", "page", "graph", "embedding", "index", "hydrated"] fields)

instance ToJSON LibrarianSearchCasesPage where toJSON value = Object (KM.fromList (concat [[("filters", toJSON (librarianSearchCasesPageFilters value))], [("semanticFloor", toJSON (librarianSearchCasesPageSemanticFloor value))], [("page", toJSON (librarianSearchCasesPagePage value))], optionalPair "graph" (librarianSearchCasesPageGraph value), optionalPair "embedding" (librarianSearchCasesPageEmbedding value), optionalPair "index" (librarianSearchCasesPageIndex value), optionalPair "hydrated" (librarianSearchCasesPageHydrated value)]))

data LibrarianSearchCasesSearchSearchFails = MkLibrarianSearchCasesSearchSearchFails
  { librarianSearchCasesSearchSearchFailsFilters :: Value,
    librarianSearchCasesSearchSearchFailsSemanticFloor :: Scientific,
    librarianSearchCasesSearchSearchFailsGraph :: Maybe LibrarianSearchCasesGraph,
    librarianSearchCasesSearchSearchFailsEmbedding :: Maybe LibrarianSearchCasesEmbedding,
    librarianSearchCasesSearchSearchFailsIndex :: Maybe LibrarianSearchCasesIndex,
    librarianSearchCasesSearchSearchFailsHydrated :: Maybe [LibrarianSearchCasesHydratedItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesSearchSearchFails where parseJSON = withObject "LibrarianSearchCasesSearchSearchFails" (\fields -> MkLibrarianSearchCasesSearchSearchFails <$> (fields .: "filters") <*> (fields .: "semanticFloor") <*> optional fields "graph" <*> optional fields "embedding" <*> optional fields "index" <*> optional fields "hydrated" <* constant fields "fails" (Bool True) <* onlyMembers ["filters", "semanticFloor", "graph", "embedding", "index", "hydrated", "fails"] fields)

instance ToJSON LibrarianSearchCasesSearchSearchFails where toJSON value = Object (KM.fromList (concat [[("filters", toJSON (librarianSearchCasesSearchSearchFailsFilters value))], [("semanticFloor", toJSON (librarianSearchCasesSearchSearchFailsSemanticFloor value))], optionalPair "graph" (librarianSearchCasesSearchSearchFailsGraph value), optionalPair "embedding" (librarianSearchCasesSearchSearchFailsEmbedding value), optionalPair "index" (librarianSearchCasesSearchSearchFailsIndex value), optionalPair "hydrated" (librarianSearchCasesSearchSearchFailsHydrated value), [("fails", Bool True)]]))

librarianSearchCasesSearchSearchFailsFails :: LibrarianSearchCasesSearchSearchFails -> Bool
librarianSearchCasesSearchSearchFailsFails _ = True

data LibrarianSearchCasesSearchSearch = LibrarianSearchCasesSearchSearchPage LibrarianSearchCasesPage | LibrarianSearchCasesSearchSearchFails LibrarianSearchCasesSearchSearchFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesSearchSearch where parseJSON = \value -> readMember "LibrarianSearchCasesSearchSearch" [([Signature {signatureKind = ObjectKind, signatureRequired = ["filters", "semanticFloor", "page"], signatureAllowed = Just ["filters", "semanticFloor", "page", "graph", "embedding", "index", "hydrated"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesSearchSearchPage <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["filters", "semanticFloor", "fails"], signatureAllowed = Just ["filters", "semanticFloor", "graph", "embedding", "index", "hydrated", "fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesSearchSearchFails <$> parseJSON value)] value

instance ToJSON LibrarianSearchCasesSearchSearch where
  toJSON (LibrarianSearchCasesSearchSearchPage value) = toJSON value
  toJSON (LibrarianSearchCasesSearchSearchFails value) = toJSON value

data LibrarianSearchCasesSearch = LibrarianSearchCasesSearch
  { librarianSearchCasesSearchWhy :: Text,
    librarianSearchCasesSearchSearch :: LibrarianSearchCasesSearchSearch
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesSearch where parseJSON = withObject "LibrarianSearchCasesSearch" (\fields -> LibrarianSearchCasesSearch <$> (fields .: "why") <*> (fields .: "search") <* onlyMembers ["why", "search"] fields)

instance ToJSON LibrarianSearchCasesSearch where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianSearchCasesSearchWhy value))], [("search", toJSON (librarianSearchCasesSearchSearch value))]]))

data LibrarianSearchCasesServedValueAnswers = MkLibrarianSearchCasesServedValueAnswers
  { librarianSearchCasesServedValueAnswersText :: Text,
    librarianSearchCasesServedValueAnswersContentType :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesServedValueAnswers where parseJSON = withObject "LibrarianSearchCasesServedValueAnswers" (\fields -> MkLibrarianSearchCasesServedValueAnswers <$> (fields .: "text") <*> (fields .: "contentType") <* onlyMembers ["text", "contentType"] fields)

instance ToJSON LibrarianSearchCasesServedValueAnswers where toJSON value = Object (KM.fromList (concat [[("text", toJSON (librarianSearchCasesServedValueAnswersText value))], [("contentType", toJSON (librarianSearchCasesServedValueAnswersContentType value))]]))

data LibrarianSearchCasesServedValueFails = MkLibrarianSearchCasesServedValueFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesServedValueFails where parseJSON = withObject "LibrarianSearchCasesServedValueFails" (\fields -> pure MkLibrarianSearchCasesServedValueFails <* constant fields "fails" (Bool True) <* onlyMembers ["fails"] fields)

instance ToJSON LibrarianSearchCasesServedValueFails where toJSON _ = Object (KM.fromList (concat [[("fails", Bool True)]]))

librarianSearchCasesServedValueFailsFails :: LibrarianSearchCasesServedValueFails -> Bool
librarianSearchCasesServedValueFailsFails _ = True

data LibrarianSearchCasesServedValue = LibrarianSearchCasesServedValueAnswers LibrarianSearchCasesServedValueAnswers | LibrarianSearchCasesServedValueFails LibrarianSearchCasesServedValueFails deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesServedValue where parseJSON = \value -> readMember "LibrarianSearchCasesServedValue" [([Signature {signatureKind = ObjectKind, signatureRequired = ["text", "contentType"], signatureAllowed = Just ["text", "contentType"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesServedValueAnswers <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fails"], signatureAllowed = Just ["fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesServedValueFails <$> parseJSON value)] value

instance ToJSON LibrarianSearchCasesServedValue where
  toJSON (LibrarianSearchCasesServedValueAnswers value) = toJSON value
  toJSON (LibrarianSearchCasesServedValueFails value) = toJSON value

data LibrarianSearchCasesPreviewPreview = LibrarianSearchCasesPreviewPreview
  { librarianSearchCasesPreviewPreviewResources :: [Value],
    librarianSearchCasesPreviewPreviewServed :: KM.KeyMap LibrarianSearchCasesServedValue,
    librarianSearchCasesPreviewPreviewPreviews :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesPreviewPreview where parseJSON = withObject "LibrarianSearchCasesPreviewPreview" (\fields -> LibrarianSearchCasesPreviewPreview <$> (fields .: "resources") <*> (fields .: "served") <*> (fields .: "previews") <* onlyMembers ["resources", "served", "previews"] fields)

instance ToJSON LibrarianSearchCasesPreviewPreview where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (librarianSearchCasesPreviewPreviewResources value))], [("served", toJSON (librarianSearchCasesPreviewPreviewServed value))], [("previews", toJSON (librarianSearchCasesPreviewPreviewPreviews value))]]))

data LibrarianSearchCasesPreview = LibrarianSearchCasesPreview
  { librarianSearchCasesPreviewWhy :: Text,
    librarianSearchCasesPreviewPreview :: LibrarianSearchCasesPreviewPreview
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesPreview where parseJSON = withObject "LibrarianSearchCasesPreview" (\fields -> LibrarianSearchCasesPreview <$> (fields .: "why") <*> (fields .: "preview") <* onlyMembers ["why", "preview"] fields)

instance ToJSON LibrarianSearchCasesPreview where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianSearchCasesPreviewWhy value))], [("preview", toJSON (librarianSearchCasesPreviewPreview value))]]))

data LibrarianSearchCasesCasesItem = LibrarianSearchCasesCasesItemSearch LibrarianSearchCasesSearch | LibrarianSearchCasesCasesItemPreview LibrarianSearchCasesPreview deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesCasesItem where parseJSON = \value -> readMember "LibrarianSearchCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "search"], signatureAllowed = Just ["why", "search"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesCasesItemSearch <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "preview"], signatureAllowed = Just ["why", "preview"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianSearchCasesCasesItemPreview <$> parseJSON value)] value

instance ToJSON LibrarianSearchCasesCasesItem where
  toJSON (LibrarianSearchCasesCasesItemSearch value) = toJSON value
  toJSON (LibrarianSearchCasesCasesItemPreview value) = toJSON value

data LibrarianSearchCasesTable = LibrarianSearchCasesTable
  { librarianSearchCasesTableComment :: Text,
    librarianSearchCasesTableCases :: [LibrarianSearchCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianSearchCasesTable where parseJSON = withObject "LibrarianSearchCasesTable" (\fields -> LibrarianSearchCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON LibrarianSearchCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianSearchCasesTableComment value))], [("cases", toJSON (librarianSearchCasesTableCases value))]]))

data LibrarianWindowCasesWindow = LibrarianWindowCasesWindow
  { librarianWindowCasesWindowBefore :: Integer,
    librarianWindowCasesWindowAfter :: Integer
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesWindow where parseJSON = withObject "LibrarianWindowCasesWindow" (\fields -> LibrarianWindowCasesWindow <$> (fields .: "before") <*> (fields .: "after") <* onlyMembers ["before", "after"] fields)

instance ToJSON LibrarianWindowCasesWindow where toJSON value = Object (KM.fromList (concat [[("before", toJSON (librarianWindowCasesWindowBefore value))], [("after", toJSON (librarianWindowCasesWindowAfter value))]]))

data LibrarianWindowCasesContextContext = LibrarianWindowCasesContextContext
  { librarianWindowCasesContextContextBefore :: Text,
    librarianWindowCasesContextContextSelected :: Text,
    librarianWindowCasesContextContextAfter :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesContextContext where parseJSON = withObject "LibrarianWindowCasesContextContext" (\fields -> LibrarianWindowCasesContextContext <$> (fields .: "before") <*> (fields .: "selected") <*> (fields .: "after") <* onlyMembers ["before", "selected", "after"] fields)

instance ToJSON LibrarianWindowCasesContextContext where toJSON value = Object (KM.fromList (concat [[("before", toJSON (librarianWindowCasesContextContextBefore value))], [("selected", toJSON (librarianWindowCasesContextContextSelected value))], [("after", toJSON (librarianWindowCasesContextContextAfter value))]]))

data LibrarianWindowCasesContext = LibrarianWindowCasesContext
  { librarianWindowCasesContextText :: Text,
    librarianWindowCasesContextSelector :: Maybe Value,
    librarianWindowCasesContextWindow :: LibrarianWindowCasesWindow,
    librarianWindowCasesContextContext :: LibrarianWindowCasesContextContext
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesContext where parseJSON = withObject "LibrarianWindowCasesContext" (\fields -> LibrarianWindowCasesContext <$> (fields .: "text") <*> optional fields "selector" <*> (fields .: "window") <*> (fields .: "context") <* onlyMembers ["text", "selector", "window", "context"] fields)

instance ToJSON LibrarianWindowCasesContext where toJSON value = Object (KM.fromList (concat [[("text", toJSON (librarianWindowCasesContextText value))], optionalPair "selector" (librarianWindowCasesContextSelector value), [("window", toJSON (librarianWindowCasesContextWindow value))], [("context", toJSON (librarianWindowCasesContextContext value))]]))

data LibrarianWindowCasesRefused = LibrarianWindowCasesRefused
  { librarianWindowCasesRefusedText :: Text,
    librarianWindowCasesRefusedSelector :: Maybe Value,
    librarianWindowCasesRefusedWindow :: LibrarianWindowCasesWindow
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesRefused where parseJSON = withObject "LibrarianWindowCasesRefused" (\fields -> LibrarianWindowCasesRefused <$> (fields .: "text") <*> optional fields "selector" <*> (fields .: "window") <* constant fields "refused" (Bool True) <* onlyMembers ["text", "selector", "window", "refused"] fields)

instance ToJSON LibrarianWindowCasesRefused where toJSON value = Object (KM.fromList (concat [[("text", toJSON (librarianWindowCasesRefusedText value))], optionalPair "selector" (librarianWindowCasesRefusedSelector value), [("window", toJSON (librarianWindowCasesRefusedWindow value))], [("refused", Bool True)]]))

librarianWindowCasesRefusedRefused :: LibrarianWindowCasesRefused -> Bool
librarianWindowCasesRefusedRefused _ = True

data LibrarianWindowCasesAroundAround = LibrarianWindowCasesAroundAroundContext LibrarianWindowCasesContext | LibrarianWindowCasesAroundAroundRefused LibrarianWindowCasesRefused deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesAroundAround where parseJSON = \value -> readMember "LibrarianWindowCasesAroundAround" [([Signature {signatureKind = ObjectKind, signatureRequired = ["text", "window", "context"], signatureAllowed = Just ["text", "selector", "window", "context"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianWindowCasesAroundAroundContext <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["text", "window", "refused"], signatureAllowed = Just ["text", "selector", "window", "refused"], signatureFixed = [("refused", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianWindowCasesAroundAroundRefused <$> parseJSON value)] value

instance ToJSON LibrarianWindowCasesAroundAround where
  toJSON (LibrarianWindowCasesAroundAroundContext value) = toJSON value
  toJSON (LibrarianWindowCasesAroundAroundRefused value) = toJSON value

data LibrarianWindowCasesAround = LibrarianWindowCasesAround
  { librarianWindowCasesAroundWhy :: Text,
    librarianWindowCasesAroundAround :: LibrarianWindowCasesAroundAround
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesAround where parseJSON = withObject "LibrarianWindowCasesAround" (\fields -> LibrarianWindowCasesAround <$> (fields .: "why") <*> (fields .: "around") <* onlyMembers ["why", "around"] fields)

instance ToJSON LibrarianWindowCasesAround where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianWindowCasesAroundWhy value))], [("around", toJSON (librarianWindowCasesAroundAround value))]]))

data LibrarianWindowCasesGatheredGatheredContext = MkLibrarianWindowCasesGatheredGatheredContext
  { librarianWindowCasesGatheredGatheredContextText :: Text,
    librarianWindowCasesGatheredGatheredContextSelector :: Maybe Value,
    librarianWindowCasesGatheredGatheredContextWindow :: Integer,
    librarianWindowCasesGatheredGatheredContextContext :: Maybe LibrarianWindowCasesContextContext
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesGatheredGatheredContext where parseJSON = withObject "LibrarianWindowCasesGatheredGatheredContext" (\fields -> MkLibrarianWindowCasesGatheredGatheredContext <$> (fields .: "text") <*> optional fields "selector" <*> (fields .: "window") <*> (fields .: "context") <* onlyMembers ["text", "selector", "window", "context"] fields)

instance ToJSON LibrarianWindowCasesGatheredGatheredContext where toJSON value = Object (KM.fromList (concat [[("text", toJSON (librarianWindowCasesGatheredGatheredContextText value))], optionalPair "selector" (librarianWindowCasesGatheredGatheredContextSelector value), [("window", toJSON (librarianWindowCasesGatheredGatheredContextWindow value))], [("context", toJSON (librarianWindowCasesGatheredGatheredContextContext value))]]))

data LibrarianWindowCasesGatheredGatheredRefused = MkLibrarianWindowCasesGatheredGatheredRefused
  { librarianWindowCasesGatheredGatheredRefusedText :: Text,
    librarianWindowCasesGatheredGatheredRefusedSelector :: Maybe Value,
    librarianWindowCasesGatheredGatheredRefusedWindow :: Integer
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesGatheredGatheredRefused where parseJSON = withObject "LibrarianWindowCasesGatheredGatheredRefused" (\fields -> MkLibrarianWindowCasesGatheredGatheredRefused <$> (fields .: "text") <*> optional fields "selector" <*> (fields .: "window") <* constant fields "refused" (Bool True) <* onlyMembers ["text", "selector", "window", "refused"] fields)

instance ToJSON LibrarianWindowCasesGatheredGatheredRefused where toJSON value = Object (KM.fromList (concat [[("text", toJSON (librarianWindowCasesGatheredGatheredRefusedText value))], optionalPair "selector" (librarianWindowCasesGatheredGatheredRefusedSelector value), [("window", toJSON (librarianWindowCasesGatheredGatheredRefusedWindow value))], [("refused", Bool True)]]))

librarianWindowCasesGatheredGatheredRefusedRefused :: LibrarianWindowCasesGatheredGatheredRefused -> Bool
librarianWindowCasesGatheredGatheredRefusedRefused _ = True

data LibrarianWindowCasesGatheredGathered = LibrarianWindowCasesGatheredGatheredContext LibrarianWindowCasesGatheredGatheredContext | LibrarianWindowCasesGatheredGatheredRefused LibrarianWindowCasesGatheredGatheredRefused deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesGatheredGathered where parseJSON = \value -> readMember "LibrarianWindowCasesGatheredGathered" [([Signature {signatureKind = ObjectKind, signatureRequired = ["text", "window", "context"], signatureAllowed = Just ["text", "selector", "window", "context"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianWindowCasesGatheredGatheredContext <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["text", "window", "refused"], signatureAllowed = Just ["text", "selector", "window", "refused"], signatureFixed = [("refused", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], LibrarianWindowCasesGatheredGatheredRefused <$> parseJSON value)] value

instance ToJSON LibrarianWindowCasesGatheredGathered where
  toJSON (LibrarianWindowCasesGatheredGatheredContext value) = toJSON value
  toJSON (LibrarianWindowCasesGatheredGatheredRefused value) = toJSON value

data LibrarianWindowCasesGathered = LibrarianWindowCasesGathered
  { librarianWindowCasesGatheredWhy :: Text,
    librarianWindowCasesGatheredGathered :: LibrarianWindowCasesGatheredGathered
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesGathered where parseJSON = withObject "LibrarianWindowCasesGathered" (\fields -> LibrarianWindowCasesGathered <$> (fields .: "why") <*> (fields .: "gathered") <* onlyMembers ["why", "gathered"] fields)

instance ToJSON LibrarianWindowCasesGathered where toJSON value = Object (KM.fromList (concat [[("why", toJSON (librarianWindowCasesGatheredWhy value))], [("gathered", toJSON (librarianWindowCasesGatheredGathered value))]]))

data LibrarianWindowCasesCasesItem = LibrarianWindowCasesCasesItemAround LibrarianWindowCasesAround | LibrarianWindowCasesCasesItemGathered LibrarianWindowCasesGathered deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesCasesItem where parseJSON = \value -> readMember "LibrarianWindowCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "around"], signatureAllowed = Just ["why", "around"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianWindowCasesCasesItemAround <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "gathered"], signatureAllowed = Just ["why", "gathered"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], LibrarianWindowCasesCasesItemGathered <$> parseJSON value)] value

instance ToJSON LibrarianWindowCasesCasesItem where
  toJSON (LibrarianWindowCasesCasesItemAround value) = toJSON value
  toJSON (LibrarianWindowCasesCasesItemGathered value) = toJSON value

data LibrarianWindowCasesTable = LibrarianWindowCasesTable
  { librarianWindowCasesTableComment :: Text,
    librarianWindowCasesTableCases :: [LibrarianWindowCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianWindowCasesTable where parseJSON = withObject "LibrarianWindowCasesTable" (\fields -> LibrarianWindowCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON LibrarianWindowCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianWindowCasesTableComment value))], [("cases", toJSON (librarianWindowCasesTableCases value))]]))

data MediaTypesCasesCloneFormatItem = MediaTypesCasesCloneFormatItem
  { mediaTypesCasesCloneFormatItemWhy :: Text,
    mediaTypesCasesCloneFormatItemSource :: Maybe Text,
    mediaTypesCasesCloneFormatItemFormat :: Text
  }
  deriving (Eq, Show)

instance FromJSON MediaTypesCasesCloneFormatItem where parseJSON = withObject "MediaTypesCasesCloneFormatItem" (\fields -> MediaTypesCasesCloneFormatItem <$> (fields .: "why") <*> (fields .: "source") <*> (fields .: "format") <* onlyMembers ["why", "source", "format"] fields)

instance ToJSON MediaTypesCasesCloneFormatItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (mediaTypesCasesCloneFormatItemWhy value))], [("source", toJSON (mediaTypesCasesCloneFormatItemSource value))], [("format", toJSON (mediaTypesCasesCloneFormatItemFormat value))]]))

data MediaTypesCasesStorageFileNameItem = MediaTypesCasesStorageFileNameItem
  { mediaTypesCasesStorageFileNameItemWhy :: Text,
    mediaTypesCasesStorageFileNameItemName :: Text,
    mediaTypesCasesStorageFileNameItemFormat :: Text,
    mediaTypesCasesStorageFileNameItemFileName :: Text
  }
  deriving (Eq, Show)

instance FromJSON MediaTypesCasesStorageFileNameItem where parseJSON = withObject "MediaTypesCasesStorageFileNameItem" (\fields -> MediaTypesCasesStorageFileNameItem <$> (fields .: "why") <*> (fields .: "name") <*> (fields .: "format") <*> (fields .: "fileName") <* onlyMembers ["why", "name", "format", "fileName"] fields)

instance ToJSON MediaTypesCasesStorageFileNameItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (mediaTypesCasesStorageFileNameItemWhy value))], [("name", toJSON (mediaTypesCasesStorageFileNameItemName value))], [("format", toJSON (mediaTypesCasesStorageFileNameItemFormat value))], [("fileName", toJSON (mediaTypesCasesStorageFileNameItemFileName value))]]))

data MediaTypesCasesTextSourceItem = MediaTypesCasesTextSourceItem
  { mediaTypesCasesTextSourceItemWhy :: Text,
    mediaTypesCasesTextSourceItemFormat :: Text,
    mediaTypesCasesTextSourceItemTextSource :: Text,
    mediaTypesCasesTextSourceItemYieldsGeometry :: Bool,
    mediaTypesCasesTextSourceItemDerivesText :: Bool
  }
  deriving (Eq, Show)

instance FromJSON MediaTypesCasesTextSourceItem where parseJSON = withObject "MediaTypesCasesTextSourceItem" (\fields -> MediaTypesCasesTextSourceItem <$> (fields .: "why") <*> (fields .: "format") <*> (fields .: "textSource") <*> (fields .: "yieldsGeometry") <*> (fields .: "derivesText") <* onlyMembers ["why", "format", "textSource", "yieldsGeometry", "derivesText"] fields)

instance ToJSON MediaTypesCasesTextSourceItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (mediaTypesCasesTextSourceItemWhy value))], [("format", toJSON (mediaTypesCasesTextSourceItemFormat value))], [("textSource", toJSON (mediaTypesCasesTextSourceItemTextSource value))], [("yieldsGeometry", toJSON (mediaTypesCasesTextSourceItemYieldsGeometry value))], [("derivesText", toJSON (mediaTypesCasesTextSourceItemDerivesText value))]]))

data MediaTypesCasesTable = MediaTypesCasesTable
  { mediaTypesCasesTableComment :: Text,
    mediaTypesCasesTableCloneFormat :: [MediaTypesCasesCloneFormatItem],
    mediaTypesCasesTableStorageFileName :: [MediaTypesCasesStorageFileNameItem],
    mediaTypesCasesTableTextSource :: [MediaTypesCasesTextSourceItem]
  }
  deriving (Eq, Show)

instance FromJSON MediaTypesCasesTable where parseJSON = withObject "MediaTypesCasesTable" (\fields -> MediaTypesCasesTable <$> (fields .: "$comment") <*> (fields .: "cloneFormat") <*> (fields .: "storageFileName") <*> (fields .: "textSource") <* onlyMembers ["$comment", "cloneFormat", "storageFileName", "textSource"] fields)

instance ToJSON MediaTypesCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (mediaTypesCasesTableComment value))], [("cloneFormat", toJSON (mediaTypesCasesTableCloneFormat value))], [("storageFileName", toJSON (mediaTypesCasesTableStorageFileName value))], [("textSource", toJSON (mediaTypesCasesTableTextSource value))]]))

data PrincipalsCasesPeopleItem = PrincipalsCasesPeopleItem
  { principalsCasesPeopleItemWhy :: Text,
    principalsCasesPeopleItemDomain :: Text,
    principalsCasesPeopleItemSubject :: Text,
    principalsCasesPeopleItemDid :: Text
  }
  deriving (Eq, Show)

instance FromJSON PrincipalsCasesPeopleItem where parseJSON = withObject "PrincipalsCasesPeopleItem" (\fields -> PrincipalsCasesPeopleItem <$> (fields .: "why") <*> (fields .: "domain") <*> (fields .: "subject") <*> (fields .: "did") <* onlyMembers ["why", "domain", "subject", "did"] fields)

instance ToJSON PrincipalsCasesPeopleItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (principalsCasesPeopleItemWhy value))], [("domain", toJSON (principalsCasesPeopleItemDomain value))], [("subject", toJSON (principalsCasesPeopleItemSubject value))], [("did", toJSON (principalsCasesPeopleItemDid value))]]))

data PrincipalsCasesTable = PrincipalsCasesTable
  { principalsCasesTableComment :: Text,
    principalsCasesTablePerson :: Text,
    principalsCasesTablePeople :: [PrincipalsCasesPeopleItem],
    principalsCasesTableAgent :: Text,
    principalsCasesTableAgents :: [PrincipalsCasesPeopleItem]
  }
  deriving (Eq, Show)

instance FromJSON PrincipalsCasesTable where parseJSON = withObject "PrincipalsCasesTable" (\fields -> PrincipalsCasesTable <$> (fields .: "$comment") <*> (fields .: "person") <*> (fields .: "people") <*> (fields .: "agent") <*> (fields .: "agents") <* onlyMembers ["$comment", "person", "people", "agent", "agents"] fields)

instance ToJSON PrincipalsCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (principalsCasesTableComment value))], [("person", toJSON (principalsCasesTablePerson value))], [("people", toJSON (principalsCasesTablePeople value))], [("agent", toJSON (principalsCasesTableAgent value))], [("agents", toJSON (principalsCasesTableAgents value))]]))

data PrincipalsKindCasesKind = PrincipalsKindCasesKindPerson | PrincipalsKindCasesKindSoftware deriving (Eq, Show)

instance FromJSON PrincipalsKindCasesKind where parseJSON = \value -> if value == String "person" then pure PrincipalsKindCasesKindPerson else if value == String "software" then pure PrincipalsKindCasesKindSoftware else fail "unknown enumeration member"

instance ToJSON PrincipalsKindCasesKind where
  toJSON PrincipalsKindCasesKindPerson = String "person"
  toJSON PrincipalsKindCasesKindSoftware = String "software"

principalsKindCasesKindText :: PrincipalsKindCasesKind -> Text
principalsKindCasesKindText PrincipalsKindCasesKindPerson = "person"
principalsKindCasesKindText PrincipalsKindCasesKindSoftware = "software"

data PrincipalsKindCasesCasesItem = PrincipalsKindCasesCasesItem
  { principalsKindCasesCasesItemWhy :: Text,
    principalsKindCasesCasesItemDid :: Text,
    principalsKindCasesCasesItemKind :: PrincipalsKindCasesKind
  }
  deriving (Eq, Show)

instance FromJSON PrincipalsKindCasesCasesItem where parseJSON = withObject "PrincipalsKindCasesCasesItem" (\fields -> PrincipalsKindCasesCasesItem <$> (fields .: "why") <*> (fields .: "did") <*> (fields .: "kind") <* onlyMembers ["why", "did", "kind"] fields)

instance ToJSON PrincipalsKindCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (principalsKindCasesCasesItemWhy value))], [("did", toJSON (principalsKindCasesCasesItemDid value))], [("kind", toJSON (principalsKindCasesCasesItemKind value))]]))

data PrincipalsKindCasesTable = PrincipalsKindCasesTable
  { principalsKindCasesTableComment :: Text,
    principalsKindCasesTableCases :: [PrincipalsKindCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON PrincipalsKindCasesTable where parseJSON = withObject "PrincipalsKindCasesTable" (\fields -> PrincipalsKindCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON PrincipalsKindCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (principalsKindCasesTableComment value))], [("cases", toJSON (principalsKindCasesTableCases value))]]))

data PrincipalsNamingCasesProfile = PrincipalsNamingCasesProfile
  { principalsNamingCasesProfileName :: Text,
    principalsNamingCasesProfileSince :: Text
  }
  deriving (Eq, Show)

instance FromJSON PrincipalsNamingCasesProfile where parseJSON = withObject "PrincipalsNamingCasesProfile" (\fields -> PrincipalsNamingCasesProfile <$> (fields .: "name") <*> (fields .: "since") <* onlyMembers ["name", "since"] fields)

instance ToJSON PrincipalsNamingCasesProfile where toJSON value = Object (KM.fromList (concat [[("name", toJSON (principalsNamingCasesProfileName value))], [("since", toJSON (principalsNamingCasesProfileSince value))]]))

data PrincipalsNamingCasesCasesItem = PrincipalsNamingCasesCasesItem
  { principalsNamingCasesCasesItemWhy :: Text,
    principalsNamingCasesCasesItemReply :: Value,
    principalsNamingCasesCasesItemProfiles :: KM.KeyMap PrincipalsNamingCasesProfile,
    principalsNamingCasesCasesItemNamed :: Value
  }
  deriving (Eq, Show)

instance FromJSON PrincipalsNamingCasesCasesItem where parseJSON = withObject "PrincipalsNamingCasesCasesItem" (\fields -> PrincipalsNamingCasesCasesItem <$> (fields .: "why") <*> (fields .: "reply") <*> (fields .: "profiles") <*> (fields .: "named") <* onlyMembers ["why", "reply", "profiles", "named"] fields)

instance ToJSON PrincipalsNamingCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (principalsNamingCasesCasesItemWhy value))], [("reply", toJSON (principalsNamingCasesCasesItemReply value))], [("profiles", toJSON (principalsNamingCasesCasesItemProfiles value))], [("named", toJSON (principalsNamingCasesCasesItemNamed value))]]))

data PrincipalsNamingCasesTable = PrincipalsNamingCasesTable
  { principalsNamingCasesTableComment :: Text,
    principalsNamingCasesTableCases :: [PrincipalsNamingCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON PrincipalsNamingCasesTable where parseJSON = withObject "PrincipalsNamingCasesTable" (\fields -> PrincipalsNamingCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON PrincipalsNamingCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (principalsNamingCasesTableComment value))], [("cases", toJSON (principalsNamingCasesTableCases value))]]))

data ResourcesReaderCasesRead = ResourcesReaderCasesRead
  { resourcesReaderCasesReadWhy :: Text,
    resourcesReaderCasesReadResource :: Value,
    resourcesReaderCasesReadPrimaryRepresentation :: Maybe Value,
    resourcesReaderCasesReadPrimaryMediaType :: Maybe Text,
    resourcesReaderCasesReadEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON ResourcesReaderCasesRead where parseJSON = withObject "ResourcesReaderCasesRead" (\fields -> ResourcesReaderCasesRead <$> (fields .: "why") <*> (fields .: "resource") <*> optional fields "primaryRepresentation" <*> optional fields "primaryMediaType" <*> (fields .: "entityTypes") <* onlyMembers ["why", "resource", "primaryRepresentation", "primaryMediaType", "entityTypes"] fields)

instance ToJSON ResourcesReaderCasesRead where toJSON value = Object (KM.fromList (concat [[("why", toJSON (resourcesReaderCasesReadWhy value))], [("resource", toJSON (resourcesReaderCasesReadResource value))], optionalPair "primaryRepresentation" (resourcesReaderCasesReadPrimaryRepresentation value), optionalPair "primaryMediaType" (resourcesReaderCasesReadPrimaryMediaType value), [("entityTypes", toJSON (resourcesReaderCasesReadEntityTypes value))]]))

data ResourcesReaderCasesReason = ResourcesReaderCasesReasonLacks | ResourcesReaderCasesReasonMalformed deriving (Eq, Show)

instance FromJSON ResourcesReaderCasesReason where parseJSON = \value -> if value == String "lacks" then pure ResourcesReaderCasesReasonLacks else if value == String "malformed" then pure ResourcesReaderCasesReasonMalformed else fail "unknown enumeration member"

instance ToJSON ResourcesReaderCasesReason where
  toJSON ResourcesReaderCasesReasonLacks = String "lacks"
  toJSON ResourcesReaderCasesReasonMalformed = String "malformed"

resourcesReaderCasesReasonText :: ResourcesReaderCasesReason -> Text
resourcesReaderCasesReasonText ResourcesReaderCasesReasonLacks = "lacks"
resourcesReaderCasesReasonText ResourcesReaderCasesReasonMalformed = "malformed"

data ResourcesReaderCasesRefused = ResourcesReaderCasesRefused
  { resourcesReaderCasesRefusedWhy :: Text,
    resourcesReaderCasesRefusedResource :: Value,
    resourcesReaderCasesRefusedMember :: Text,
    resourcesReaderCasesRefusedReason :: ResourcesReaderCasesReason
  }
  deriving (Eq, Show)

instance FromJSON ResourcesReaderCasesRefused where parseJSON = withObject "ResourcesReaderCasesRefused" (\fields -> ResourcesReaderCasesRefused <$> (fields .: "why") <*> (fields .: "resource") <*> (fields .: "member") <*> (fields .: "reason") <* constant fields "refused" (Bool True) <* onlyMembers ["why", "resource", "refused", "member", "reason"] fields)

instance ToJSON ResourcesReaderCasesRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (resourcesReaderCasesRefusedWhy value))], [("resource", toJSON (resourcesReaderCasesRefusedResource value))], [("refused", Bool True)], [("member", toJSON (resourcesReaderCasesRefusedMember value))], [("reason", toJSON (resourcesReaderCasesRefusedReason value))]]))

resourcesReaderCasesRefusedRefused :: ResourcesReaderCasesRefused -> Bool
resourcesReaderCasesRefusedRefused _ = True

data ResourcesReaderCasesCasesItem = ResourcesReaderCasesCasesItemRead ResourcesReaderCasesRead | ResourcesReaderCasesCasesItemRefused ResourcesReaderCasesRefused deriving (Eq, Show)

instance FromJSON ResourcesReaderCasesCasesItem where parseJSON = \value -> readMember "ResourcesReaderCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "resource", "entityTypes"], signatureAllowed = Just ["why", "resource", "primaryRepresentation", "primaryMediaType", "entityTypes"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], ResourcesReaderCasesCasesItemRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "resource", "refused", "member", "reason"], signatureAllowed = Just ["why", "resource", "refused", "member", "reason"], signatureFixed = [("refused", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], ResourcesReaderCasesCasesItemRefused <$> parseJSON value)] value

instance ToJSON ResourcesReaderCasesCasesItem where
  toJSON (ResourcesReaderCasesCasesItemRead value) = toJSON value
  toJSON (ResourcesReaderCasesCasesItemRefused value) = toJSON value

data ResourcesReaderCasesTable = ResourcesReaderCasesTable
  { resourcesReaderCasesTableComment :: Text,
    resourcesReaderCasesTableCases :: [ResourcesReaderCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON ResourcesReaderCasesTable where parseJSON = withObject "ResourcesReaderCasesTable" (\fields -> ResourcesReaderCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON ResourcesReaderCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (resourcesReaderCasesTableComment value))], [("cases", toJSON (resourcesReaderCasesTableCases value))]]))

data RetryCasesBoot = RetryCasesBoot
  { retryCasesBootWhy :: Text,
    retryCasesBootStatus :: Integer,
    retryCasesBootRetries :: Bool
  }
  deriving (Eq, Show)

instance FromJSON RetryCasesBoot where parseJSON = withObject "RetryCasesBoot" (\fields -> RetryCasesBoot <$> (fields .: "why") <*> (fields .: "status") <*> (fields .: "retries") <* constant fields "rule" (String "boot") <* onlyMembers ["why", "rule", "status", "retries"] fields)

instance ToJSON RetryCasesBoot where toJSON value = Object (KM.fromList (concat [[("why", toJSON (retryCasesBootWhy value))], [("rule", String "boot")], [("status", toJSON (retryCasesBootStatus value))], [("retries", toJSON (retryCasesBootRetries value))]]))

retryCasesBootRule :: RetryCasesBoot -> Text
retryCasesBootRule _ = "boot"

data RetryCasesJob = RetryCasesJob
  { retryCasesJobWhy :: Text,
    retryCasesJobStatus :: Integer,
    retryCasesJobRetries :: Bool
  }
  deriving (Eq, Show)

instance FromJSON RetryCasesJob where parseJSON = withObject "RetryCasesJob" (\fields -> RetryCasesJob <$> (fields .: "why") <*> (fields .: "status") <*> (fields .: "retries") <* constant fields "rule" (String "job") <* onlyMembers ["why", "rule", "status", "retries"] fields)

instance ToJSON RetryCasesJob where toJSON value = Object (KM.fromList (concat [[("why", toJSON (retryCasesJobWhy value))], [("rule", String "job")], [("status", toJSON (retryCasesJobStatus value))], [("retries", toJSON (retryCasesJobRetries value))]]))

retryCasesJobRule :: RetryCasesJob -> Text
retryCasesJobRule _ = "job"

data RetryCasesTransport = RetryCasesTransport
  { retryCasesTransportWhy :: Text,
    retryCasesTransportStatus :: Maybe Integer,
    retryCasesTransportMethod :: Maybe Text,
    retryCasesTransportKeyed :: Maybe Bool,
    retryCasesTransportRetries :: Bool
  }
  deriving (Eq, Show)

instance FromJSON RetryCasesTransport where parseJSON = withObject "RetryCasesTransport" (\fields -> RetryCasesTransport <$> (fields .: "why") <*> optional fields "status" <*> optional fields "method" <*> optional fields "keyed" <*> (fields .: "retries") <* constant fields "rule" (String "transport") <* onlyMembers ["why", "rule", "status", "method", "keyed", "retries"] fields)

instance ToJSON RetryCasesTransport where toJSON value = Object (KM.fromList (concat [[("why", toJSON (retryCasesTransportWhy value))], [("rule", String "transport")], optionalPair "status" (retryCasesTransportStatus value), optionalPair "method" (retryCasesTransportMethod value), optionalPair "keyed" (retryCasesTransportKeyed value), [("retries", toJSON (retryCasesTransportRetries value))]]))

retryCasesTransportRule :: RetryCasesTransport -> Text
retryCasesTransportRule _ = "transport"

data RetryCasesRefresh = RetryCasesRefresh
  { retryCasesRefreshWhy :: Text,
    retryCasesRefreshStatus :: Maybe Integer,
    retryCasesRefreshRetries :: Bool
  }
  deriving (Eq, Show)

instance FromJSON RetryCasesRefresh where parseJSON = withObject "RetryCasesRefresh" (\fields -> RetryCasesRefresh <$> (fields .: "why") <*> optional fields "status" <*> (fields .: "retries") <* constant fields "rule" (String "refresh") <* onlyMembers ["why", "rule", "status", "retries"] fields)

instance ToJSON RetryCasesRefresh where toJSON value = Object (KM.fromList (concat [[("why", toJSON (retryCasesRefreshWhy value))], [("rule", String "refresh")], optionalPair "status" (retryCasesRefreshStatus value), [("retries", toJSON (retryCasesRefreshRetries value))]]))

retryCasesRefreshRule :: RetryCasesRefresh -> Text
retryCasesRefreshRule _ = "refresh"

data RetryCasesFollow = RetryCasesFollow
  { retryCasesFollowWhy :: Text,
    retryCasesFollowCode :: Text,
    retryCasesFollowRetries :: Bool
  }
  deriving (Eq, Show)

instance FromJSON RetryCasesFollow where parseJSON = withObject "RetryCasesFollow" (\fields -> RetryCasesFollow <$> (fields .: "why") <*> (fields .: "code") <*> (fields .: "retries") <* constant fields "rule" (String "follow") <* onlyMembers ["why", "rule", "code", "retries"] fields)

instance ToJSON RetryCasesFollow where toJSON value = Object (KM.fromList (concat [[("why", toJSON (retryCasesFollowWhy value))], [("rule", String "follow")], [("code", toJSON (retryCasesFollowCode value))], [("retries", toJSON (retryCasesFollowRetries value))]]))

retryCasesFollowRule :: RetryCasesFollow -> Text
retryCasesFollowRule _ = "follow"

data RetryCasesRulesItem = RetryCasesRulesItemBoot RetryCasesBoot | RetryCasesRulesItemJob RetryCasesJob | RetryCasesRulesItemTransport RetryCasesTransport | RetryCasesRulesItemRefresh RetryCasesRefresh | RetryCasesRulesItemFollow RetryCasesFollow deriving (Eq, Show)

instance FromJSON RetryCasesRulesItem where parseJSON = \value -> readMember "RetryCasesRulesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "rule", "status", "retries"], signatureAllowed = Just ["why", "rule", "status", "retries"], signatureFixed = [("rule", [String "boot"])], signatureShape = Nothing, signatureValues = Nothing}], RetryCasesRulesItemBoot <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "rule", "status", "retries"], signatureAllowed = Just ["why", "rule", "status", "retries"], signatureFixed = [("rule", [String "job"])], signatureShape = Nothing, signatureValues = Nothing}], RetryCasesRulesItemJob <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "rule", "retries"], signatureAllowed = Just ["why", "rule", "status", "method", "keyed", "retries"], signatureFixed = [("rule", [String "transport"])], signatureShape = Nothing, signatureValues = Nothing}], RetryCasesRulesItemTransport <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "rule", "retries"], signatureAllowed = Just ["why", "rule", "status", "retries"], signatureFixed = [("rule", [String "refresh"])], signatureShape = Nothing, signatureValues = Nothing}], RetryCasesRulesItemRefresh <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "rule", "code", "retries"], signatureAllowed = Just ["why", "rule", "code", "retries"], signatureFixed = [("rule", [String "follow"])], signatureShape = Nothing, signatureValues = Nothing}], RetryCasesRulesItemFollow <$> parseJSON value)] value

instance ToJSON RetryCasesRulesItem where
  toJSON (RetryCasesRulesItemBoot value) = toJSON value
  toJSON (RetryCasesRulesItemJob value) = toJSON value
  toJSON (RetryCasesRulesItemTransport value) = toJSON value
  toJSON (RetryCasesRulesItemRefresh value) = toJSON value
  toJSON (RetryCasesRulesItemFollow value) = toJSON value

data RetryCasesRetryAfterItem = RetryCasesRetryAfterItem
  { retryCasesRetryAfterItemWhy :: Text,
    retryCasesRetryAfterItemHeader :: Maybe Text,
    retryCasesRetryAfterItemMs :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON RetryCasesRetryAfterItem where parseJSON = withObject "RetryCasesRetryAfterItem" (\fields -> RetryCasesRetryAfterItem <$> (fields .: "why") <*> (fields .: "header") <*> (fields .: "ms") <* onlyMembers ["why", "header", "ms"] fields)

instance ToJSON RetryCasesRetryAfterItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (retryCasesRetryAfterItemWhy value))], [("header", toJSON (retryCasesRetryAfterItemHeader value))], [("ms", toJSON (retryCasesRetryAfterItemMs value))]]))

data RetryCasesTable = RetryCasesTable
  { retryCasesTableComment :: Text,
    retryCasesTableRules :: [RetryCasesRulesItem],
    retryCasesTableRetryAfter :: [RetryCasesRetryAfterItem]
  }
  deriving (Eq, Show)

instance FromJSON RetryCasesTable where parseJSON = withObject "RetryCasesTable" (\fields -> RetryCasesTable <$> (fields .: "$comment") <*> (fields .: "rules") <*> (fields .: "retryAfter") <* onlyMembers ["$comment", "rules", "retryAfter"] fields)

instance ToJSON RetryCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (retryCasesTableComment value))], [("rules", toJSON (retryCasesTableRules value))], [("retryAfter", toJSON (retryCasesTableRetryAfter value))]]))

data SessionCacheCasesKeptItem = SessionCacheCasesKeptItem
  { sessionCacheCasesKeptItemKey :: Text,
    sessionCacheCasesKeptItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesKeptItem where parseJSON = withObject "SessionCacheCasesKeptItem" (\fields -> SessionCacheCasesKeptItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesKeptItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesKeptItemKey value))], [("value", toJSON (sessionCacheCasesKeptItemValue value))]]))

data SessionCacheCasesResource = SessionCacheCasesResource
  { sessionCacheCasesResourceName :: Text,
    sessionCacheCasesResourceStored :: Maybe Value,
    sessionCacheCasesResourceStoredText :: Maybe Text,
    sessionCacheCasesResourceKept :: [SessionCacheCasesKeptItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesResource where parseJSON = withObject "SessionCacheCasesResource" (\fields -> SessionCacheCasesResource <$> (fields .: "name") <*> optional fields "stored" <*> optional fields "storedText" <*> (fields .: "kept") <* constant fields "query" (String "resource") <* onlyMembers ["name", "query", "stored", "storedText", "kept"] fields)

instance ToJSON SessionCacheCasesResource where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesResourceName value))], [("query", String "resource")], optionalPair "stored" (sessionCacheCasesResourceStored value), optionalPair "storedText" (sessionCacheCasesResourceStoredText value), [("kept", toJSON (sessionCacheCasesResourceKept value))]]))

sessionCacheCasesResourceQuery :: SessionCacheCasesResource -> Text
sessionCacheCasesResourceQuery _ = "resource"

data SessionCacheCasesAnnotationsKeptItem = SessionCacheCasesAnnotationsKeptItem
  { sessionCacheCasesAnnotationsKeptItemKey :: Text,
    sessionCacheCasesAnnotationsKeptItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesAnnotationsKeptItem where parseJSON = withObject "SessionCacheCasesAnnotationsKeptItem" (\fields -> SessionCacheCasesAnnotationsKeptItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesAnnotationsKeptItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesAnnotationsKeptItemKey value))], [("value", toJSON (sessionCacheCasesAnnotationsKeptItemValue value))]]))

data SessionCacheCasesAnnotations = SessionCacheCasesAnnotations
  { sessionCacheCasesAnnotationsName :: Text,
    sessionCacheCasesAnnotationsStored :: Maybe Value,
    sessionCacheCasesAnnotationsStoredText :: Maybe Text,
    sessionCacheCasesAnnotationsKept :: [SessionCacheCasesAnnotationsKeptItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesAnnotations where parseJSON = withObject "SessionCacheCasesAnnotations" (\fields -> SessionCacheCasesAnnotations <$> (fields .: "name") <*> optional fields "stored" <*> optional fields "storedText" <*> (fields .: "kept") <* constant fields "query" (String "annotations") <* onlyMembers ["name", "query", "stored", "storedText", "kept"] fields)

instance ToJSON SessionCacheCasesAnnotations where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesAnnotationsName value))], [("query", String "annotations")], optionalPair "stored" (sessionCacheCasesAnnotationsStored value), optionalPair "storedText" (sessionCacheCasesAnnotationsStoredText value), [("kept", toJSON (sessionCacheCasesAnnotationsKept value))]]))

sessionCacheCasesAnnotationsQuery :: SessionCacheCasesAnnotations -> Text
sessionCacheCasesAnnotationsQuery _ = "annotations"

data SessionCacheCasesAnnotationKeptItem = SessionCacheCasesAnnotationKeptItem
  { sessionCacheCasesAnnotationKeptItemKey :: Text,
    sessionCacheCasesAnnotationKeptItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesAnnotationKeptItem where parseJSON = withObject "SessionCacheCasesAnnotationKeptItem" (\fields -> SessionCacheCasesAnnotationKeptItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesAnnotationKeptItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesAnnotationKeptItemKey value))], [("value", toJSON (sessionCacheCasesAnnotationKeptItemValue value))]]))

data SessionCacheCasesAnnotation = SessionCacheCasesAnnotation
  { sessionCacheCasesAnnotationName :: Text,
    sessionCacheCasesAnnotationStored :: Maybe Value,
    sessionCacheCasesAnnotationStoredText :: Maybe Text,
    sessionCacheCasesAnnotationKept :: [SessionCacheCasesAnnotationKeptItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesAnnotation where parseJSON = withObject "SessionCacheCasesAnnotation" (\fields -> SessionCacheCasesAnnotation <$> (fields .: "name") <*> optional fields "stored" <*> optional fields "storedText" <*> (fields .: "kept") <* constant fields "query" (String "annotation") <* onlyMembers ["name", "query", "stored", "storedText", "kept"] fields)

instance ToJSON SessionCacheCasesAnnotation where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesAnnotationName value))], [("query", String "annotation")], optionalPair "stored" (sessionCacheCasesAnnotationStored value), optionalPair "storedText" (sessionCacheCasesAnnotationStoredText value), [("kept", toJSON (sessionCacheCasesAnnotationKept value))]]))

sessionCacheCasesAnnotationQuery :: SessionCacheCasesAnnotation -> Text
sessionCacheCasesAnnotationQuery _ = "annotation"

data SessionCacheCasesEntityTypesKeptItem = SessionCacheCasesEntityTypesKeptItem
  { sessionCacheCasesEntityTypesKeptItemKey :: Text,
    sessionCacheCasesEntityTypesKeptItemValue :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesEntityTypesKeptItem where parseJSON = withObject "SessionCacheCasesEntityTypesKeptItem" (\fields -> SessionCacheCasesEntityTypesKeptItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesEntityTypesKeptItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesEntityTypesKeptItemKey value))], [("value", toJSON (sessionCacheCasesEntityTypesKeptItemValue value))]]))

data SessionCacheCasesEntityTypes = SessionCacheCasesEntityTypes
  { sessionCacheCasesEntityTypesName :: Text,
    sessionCacheCasesEntityTypesStored :: Maybe Value,
    sessionCacheCasesEntityTypesStoredText :: Maybe Text,
    sessionCacheCasesEntityTypesKept :: [SessionCacheCasesEntityTypesKeptItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesEntityTypes where parseJSON = withObject "SessionCacheCasesEntityTypes" (\fields -> SessionCacheCasesEntityTypes <$> (fields .: "name") <*> optional fields "stored" <*> optional fields "storedText" <*> (fields .: "kept") <* constant fields "query" (String "entityTypes") <* onlyMembers ["name", "query", "stored", "storedText", "kept"] fields)

instance ToJSON SessionCacheCasesEntityTypes where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesEntityTypesName value))], [("query", String "entityTypes")], optionalPair "stored" (sessionCacheCasesEntityTypesStored value), optionalPair "storedText" (sessionCacheCasesEntityTypesStoredText value), [("kept", toJSON (sessionCacheCasesEntityTypesKept value))]]))

sessionCacheCasesEntityTypesQuery :: SessionCacheCasesEntityTypes -> Text
sessionCacheCasesEntityTypesQuery _ = "entityTypes"

data SessionCacheCasesTagSchemasKeptItem = SessionCacheCasesTagSchemasKeptItem
  { sessionCacheCasesTagSchemasKeptItemKey :: Text,
    sessionCacheCasesTagSchemasKeptItemValue :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesTagSchemasKeptItem where parseJSON = withObject "SessionCacheCasesTagSchemasKeptItem" (\fields -> SessionCacheCasesTagSchemasKeptItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesTagSchemasKeptItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesTagSchemasKeptItemKey value))], [("value", toJSON (sessionCacheCasesTagSchemasKeptItemValue value))]]))

data SessionCacheCasesTagSchemas = SessionCacheCasesTagSchemas
  { sessionCacheCasesTagSchemasName :: Text,
    sessionCacheCasesTagSchemasStored :: Maybe Value,
    sessionCacheCasesTagSchemasStoredText :: Maybe Text,
    sessionCacheCasesTagSchemasKept :: [SessionCacheCasesTagSchemasKeptItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesTagSchemas where parseJSON = withObject "SessionCacheCasesTagSchemas" (\fields -> SessionCacheCasesTagSchemas <$> (fields .: "name") <*> optional fields "stored" <*> optional fields "storedText" <*> (fields .: "kept") <* constant fields "query" (String "tagSchemas") <* onlyMembers ["name", "query", "stored", "storedText", "kept"] fields)

instance ToJSON SessionCacheCasesTagSchemas where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesTagSchemasName value))], [("query", String "tagSchemas")], optionalPair "stored" (sessionCacheCasesTagSchemasStored value), optionalPair "storedText" (sessionCacheCasesTagSchemasStoredText value), [("kept", toJSON (sessionCacheCasesTagSchemasKept value))]]))

sessionCacheCasesTagSchemasQuery :: SessionCacheCasesTagSchemas -> Text
sessionCacheCasesTagSchemasQuery _ = "tagSchemas"

data SessionCacheCasesCasesItem = SessionCacheCasesCasesItemResource SessionCacheCasesResource | SessionCacheCasesCasesItemAnnotations SessionCacheCasesAnnotations | SessionCacheCasesCasesItemAnnotation SessionCacheCasesAnnotation | SessionCacheCasesCasesItemEntityTypes SessionCacheCasesEntityTypes | SessionCacheCasesCasesItemTagSchemas SessionCacheCasesTagSchemas deriving (Eq, Show)

instance FromJSON SessionCacheCasesCasesItem where parseJSON = \value -> readMember "SessionCacheCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "kept"], signatureAllowed = Just ["name", "query", "stored", "storedText", "kept"], signatureFixed = [("query", [String "resource"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesCasesItemResource <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "kept"], signatureAllowed = Just ["name", "query", "stored", "storedText", "kept"], signatureFixed = [("query", [String "annotations"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesCasesItemAnnotations <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "kept"], signatureAllowed = Just ["name", "query", "stored", "storedText", "kept"], signatureFixed = [("query", [String "annotation"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesCasesItemAnnotation <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "kept"], signatureAllowed = Just ["name", "query", "stored", "storedText", "kept"], signatureFixed = [("query", [String "entityTypes"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesCasesItemEntityTypes <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "kept"], signatureAllowed = Just ["name", "query", "stored", "storedText", "kept"], signatureFixed = [("query", [String "tagSchemas"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesCasesItemTagSchemas <$> parseJSON value)] value

instance ToJSON SessionCacheCasesCasesItem where
  toJSON (SessionCacheCasesCasesItemResource value) = toJSON value
  toJSON (SessionCacheCasesCasesItemAnnotations value) = toJSON value
  toJSON (SessionCacheCasesCasesItemAnnotation value) = toJSON value
  toJSON (SessionCacheCasesCasesItemEntityTypes value) = toJSON value
  toJSON (SessionCacheCasesCasesItemTagSchemas value) = toJSON value

data SessionCacheCasesHeldItem = SessionCacheCasesHeldItem
  { sessionCacheCasesHeldItemKey :: Text,
    sessionCacheCasesHeldItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesHeldItem where parseJSON = withObject "SessionCacheCasesHeldItem" (\fields -> SessionCacheCasesHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesHeldItemKey value))], [("value", toJSON (sessionCacheCasesHeldItemValue value))]]))

data SessionCacheCasesEntriesItem = SessionCacheCasesEntriesItem
  { sessionCacheCasesEntriesItemKey :: Text,
    sessionCacheCasesEntriesItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesEntriesItem where parseJSON = withObject "SessionCacheCasesEntriesItem" (\fields -> SessionCacheCasesEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesEntriesItemKey value))], [("value", toJSON (sessionCacheCasesEntriesItemValue value))]]))

data SessionCacheCasesWritten = SessionCacheCasesWritten
  { sessionCacheCasesWrittenVersion :: Integer,
    sessionCacheCasesWrittenEntries :: [SessionCacheCasesEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritten where parseJSON = withObject "SessionCacheCasesWritten" (\fields -> SessionCacheCasesWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesWrittenVersion value))], [("entries", toJSON (sessionCacheCasesWrittenEntries value))]]))

data SessionCacheCasesWritesItemResource = MkSessionCacheCasesWritesItemResource
  { sessionCacheCasesWritesItemResourceName :: Text,
    sessionCacheCasesWritesItemResourceHeld :: [SessionCacheCasesHeldItem],
    sessionCacheCasesWritesItemResourceWritten :: SessionCacheCasesWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemResource where parseJSON = withObject "SessionCacheCasesWritesItemResource" (\fields -> MkSessionCacheCasesWritesItemResource <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "resource") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesWritesItemResource where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesWritesItemResourceName value))], [("query", String "resource")], [("held", toJSON (sessionCacheCasesWritesItemResourceHeld value))], [("written", toJSON (sessionCacheCasesWritesItemResourceWritten value))]]))

sessionCacheCasesWritesItemResourceQuery :: SessionCacheCasesWritesItemResource -> Text
sessionCacheCasesWritesItemResourceQuery _ = "resource"

data SessionCacheCasesWritesItemAnnotationsHeldItem = SessionCacheCasesWritesItemAnnotationsHeldItem
  { sessionCacheCasesWritesItemAnnotationsHeldItemKey :: Text,
    sessionCacheCasesWritesItemAnnotationsHeldItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemAnnotationsHeldItem where parseJSON = withObject "SessionCacheCasesWritesItemAnnotationsHeldItem" (\fields -> SessionCacheCasesWritesItemAnnotationsHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesWritesItemAnnotationsHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesWritesItemAnnotationsHeldItemKey value))], [("value", toJSON (sessionCacheCasesWritesItemAnnotationsHeldItemValue value))]]))

data SessionCacheCasesWrittenEntriesItem = SessionCacheCasesWrittenEntriesItem
  { sessionCacheCasesWrittenEntriesItemKey :: Text,
    sessionCacheCasesWrittenEntriesItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesWrittenEntriesItem" (\fields -> SessionCacheCasesWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesWrittenEntriesItemValue value))]]))

data SessionCacheCasesWritesItemAnnotationsWritten = SessionCacheCasesWritesItemAnnotationsWritten
  { sessionCacheCasesWritesItemAnnotationsWrittenVersion :: Integer,
    sessionCacheCasesWritesItemAnnotationsWrittenEntries :: [SessionCacheCasesWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemAnnotationsWritten where parseJSON = withObject "SessionCacheCasesWritesItemAnnotationsWritten" (\fields -> SessionCacheCasesWritesItemAnnotationsWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesWritesItemAnnotationsWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesWritesItemAnnotationsWrittenVersion value))], [("entries", toJSON (sessionCacheCasesWritesItemAnnotationsWrittenEntries value))]]))

data SessionCacheCasesWritesItemAnnotations = MkSessionCacheCasesWritesItemAnnotations
  { sessionCacheCasesWritesItemAnnotationsName :: Text,
    sessionCacheCasesWritesItemAnnotationsHeld :: [SessionCacheCasesWritesItemAnnotationsHeldItem],
    sessionCacheCasesWritesItemAnnotationsWritten :: SessionCacheCasesWritesItemAnnotationsWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemAnnotations where parseJSON = withObject "SessionCacheCasesWritesItemAnnotations" (\fields -> MkSessionCacheCasesWritesItemAnnotations <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "annotations") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesWritesItemAnnotations where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesWritesItemAnnotationsName value))], [("query", String "annotations")], [("held", toJSON (sessionCacheCasesWritesItemAnnotationsHeld value))], [("written", toJSON (sessionCacheCasesWritesItemAnnotationsWritten value))]]))

sessionCacheCasesWritesItemAnnotationsQuery :: SessionCacheCasesWritesItemAnnotations -> Text
sessionCacheCasesWritesItemAnnotationsQuery _ = "annotations"

data SessionCacheCasesWritesItemAnnotationHeldItem = SessionCacheCasesWritesItemAnnotationHeldItem
  { sessionCacheCasesWritesItemAnnotationHeldItemKey :: Text,
    sessionCacheCasesWritesItemAnnotationHeldItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemAnnotationHeldItem where parseJSON = withObject "SessionCacheCasesWritesItemAnnotationHeldItem" (\fields -> SessionCacheCasesWritesItemAnnotationHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesWritesItemAnnotationHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesWritesItemAnnotationHeldItemKey value))], [("value", toJSON (sessionCacheCasesWritesItemAnnotationHeldItemValue value))]]))

data SessionCacheCasesWritesItemAnnotationWrittenEntriesItem = SessionCacheCasesWritesItemAnnotationWrittenEntriesItem
  { sessionCacheCasesWritesItemAnnotationWrittenEntriesItemKey :: Text,
    sessionCacheCasesWritesItemAnnotationWrittenEntriesItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemAnnotationWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesWritesItemAnnotationWrittenEntriesItem" (\fields -> SessionCacheCasesWritesItemAnnotationWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesWritesItemAnnotationWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesWritesItemAnnotationWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesWritesItemAnnotationWrittenEntriesItemValue value))]]))

data SessionCacheCasesWritesItemAnnotationWritten = SessionCacheCasesWritesItemAnnotationWritten
  { sessionCacheCasesWritesItemAnnotationWrittenVersion :: Integer,
    sessionCacheCasesWritesItemAnnotationWrittenEntries :: [SessionCacheCasesWritesItemAnnotationWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemAnnotationWritten where parseJSON = withObject "SessionCacheCasesWritesItemAnnotationWritten" (\fields -> SessionCacheCasesWritesItemAnnotationWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesWritesItemAnnotationWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesWritesItemAnnotationWrittenVersion value))], [("entries", toJSON (sessionCacheCasesWritesItemAnnotationWrittenEntries value))]]))

data SessionCacheCasesWritesItemAnnotation = MkSessionCacheCasesWritesItemAnnotation
  { sessionCacheCasesWritesItemAnnotationName :: Text,
    sessionCacheCasesWritesItemAnnotationHeld :: [SessionCacheCasesWritesItemAnnotationHeldItem],
    sessionCacheCasesWritesItemAnnotationWritten :: SessionCacheCasesWritesItemAnnotationWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemAnnotation where parseJSON = withObject "SessionCacheCasesWritesItemAnnotation" (\fields -> MkSessionCacheCasesWritesItemAnnotation <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "annotation") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesWritesItemAnnotation where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesWritesItemAnnotationName value))], [("query", String "annotation")], [("held", toJSON (sessionCacheCasesWritesItemAnnotationHeld value))], [("written", toJSON (sessionCacheCasesWritesItemAnnotationWritten value))]]))

sessionCacheCasesWritesItemAnnotationQuery :: SessionCacheCasesWritesItemAnnotation -> Text
sessionCacheCasesWritesItemAnnotationQuery _ = "annotation"

data SessionCacheCasesWritesItemEntityTypesHeldItem = SessionCacheCasesWritesItemEntityTypesHeldItem
  { sessionCacheCasesWritesItemEntityTypesHeldItemKey :: Text,
    sessionCacheCasesWritesItemEntityTypesHeldItemValue :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemEntityTypesHeldItem where parseJSON = withObject "SessionCacheCasesWritesItemEntityTypesHeldItem" (\fields -> SessionCacheCasesWritesItemEntityTypesHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesWritesItemEntityTypesHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesWritesItemEntityTypesHeldItemKey value))], [("value", toJSON (sessionCacheCasesWritesItemEntityTypesHeldItemValue value))]]))

data SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem = SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem
  { sessionCacheCasesWritesItemEntityTypesWrittenEntriesItemKey :: Text,
    sessionCacheCasesWritesItemEntityTypesWrittenEntriesItemValue :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem" (\fields -> SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesWritesItemEntityTypesWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesWritesItemEntityTypesWrittenEntriesItemValue value))]]))

data SessionCacheCasesWritesItemEntityTypesWritten = SessionCacheCasesWritesItemEntityTypesWritten
  { sessionCacheCasesWritesItemEntityTypesWrittenVersion :: Integer,
    sessionCacheCasesWritesItemEntityTypesWrittenEntries :: [SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemEntityTypesWritten where parseJSON = withObject "SessionCacheCasesWritesItemEntityTypesWritten" (\fields -> SessionCacheCasesWritesItemEntityTypesWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesWritesItemEntityTypesWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesWritesItemEntityTypesWrittenVersion value))], [("entries", toJSON (sessionCacheCasesWritesItemEntityTypesWrittenEntries value))]]))

data SessionCacheCasesWritesItemEntityTypes = MkSessionCacheCasesWritesItemEntityTypes
  { sessionCacheCasesWritesItemEntityTypesName :: Text,
    sessionCacheCasesWritesItemEntityTypesHeld :: [SessionCacheCasesWritesItemEntityTypesHeldItem],
    sessionCacheCasesWritesItemEntityTypesWritten :: SessionCacheCasesWritesItemEntityTypesWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemEntityTypes where parseJSON = withObject "SessionCacheCasesWritesItemEntityTypes" (\fields -> MkSessionCacheCasesWritesItemEntityTypes <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "entityTypes") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesWritesItemEntityTypes where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesWritesItemEntityTypesName value))], [("query", String "entityTypes")], [("held", toJSON (sessionCacheCasesWritesItemEntityTypesHeld value))], [("written", toJSON (sessionCacheCasesWritesItemEntityTypesWritten value))]]))

sessionCacheCasesWritesItemEntityTypesQuery :: SessionCacheCasesWritesItemEntityTypes -> Text
sessionCacheCasesWritesItemEntityTypesQuery _ = "entityTypes"

data SessionCacheCasesWritesItemTagSchemasHeldItem = SessionCacheCasesWritesItemTagSchemasHeldItem
  { sessionCacheCasesWritesItemTagSchemasHeldItemKey :: Text,
    sessionCacheCasesWritesItemTagSchemasHeldItemValue :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemTagSchemasHeldItem where parseJSON = withObject "SessionCacheCasesWritesItemTagSchemasHeldItem" (\fields -> SessionCacheCasesWritesItemTagSchemasHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesWritesItemTagSchemasHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesWritesItemTagSchemasHeldItemKey value))], [("value", toJSON (sessionCacheCasesWritesItemTagSchemasHeldItemValue value))]]))

data SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem = SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem
  { sessionCacheCasesWritesItemTagSchemasWrittenEntriesItemKey :: Text,
    sessionCacheCasesWritesItemTagSchemasWrittenEntriesItemValue :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem" (\fields -> SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesWritesItemTagSchemasWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesWritesItemTagSchemasWrittenEntriesItemValue value))]]))

data SessionCacheCasesWritesItemTagSchemasWritten = SessionCacheCasesWritesItemTagSchemasWritten
  { sessionCacheCasesWritesItemTagSchemasWrittenVersion :: Integer,
    sessionCacheCasesWritesItemTagSchemasWrittenEntries :: [SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemTagSchemasWritten where parseJSON = withObject "SessionCacheCasesWritesItemTagSchemasWritten" (\fields -> SessionCacheCasesWritesItemTagSchemasWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesWritesItemTagSchemasWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesWritesItemTagSchemasWrittenVersion value))], [("entries", toJSON (sessionCacheCasesWritesItemTagSchemasWrittenEntries value))]]))

data SessionCacheCasesWritesItemTagSchemas = MkSessionCacheCasesWritesItemTagSchemas
  { sessionCacheCasesWritesItemTagSchemasName :: Text,
    sessionCacheCasesWritesItemTagSchemasHeld :: [SessionCacheCasesWritesItemTagSchemasHeldItem],
    sessionCacheCasesWritesItemTagSchemasWritten :: SessionCacheCasesWritesItemTagSchemasWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItemTagSchemas where parseJSON = withObject "SessionCacheCasesWritesItemTagSchemas" (\fields -> MkSessionCacheCasesWritesItemTagSchemas <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "tagSchemas") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesWritesItemTagSchemas where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesWritesItemTagSchemasName value))], [("query", String "tagSchemas")], [("held", toJSON (sessionCacheCasesWritesItemTagSchemasHeld value))], [("written", toJSON (sessionCacheCasesWritesItemTagSchemasWritten value))]]))

sessionCacheCasesWritesItemTagSchemasQuery :: SessionCacheCasesWritesItemTagSchemas -> Text
sessionCacheCasesWritesItemTagSchemasQuery _ = "tagSchemas"

data SessionCacheCasesWritesItem = SessionCacheCasesWritesItemResource SessionCacheCasesWritesItemResource | SessionCacheCasesWritesItemAnnotations SessionCacheCasesWritesItemAnnotations | SessionCacheCasesWritesItemAnnotation SessionCacheCasesWritesItemAnnotation | SessionCacheCasesWritesItemEntityTypes SessionCacheCasesWritesItemEntityTypes | SessionCacheCasesWritesItemTagSchemas SessionCacheCasesWritesItemTagSchemas deriving (Eq, Show)

instance FromJSON SessionCacheCasesWritesItem where parseJSON = \value -> readMember "SessionCacheCasesWritesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "resource"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesWritesItemResource <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "annotations"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesWritesItemAnnotations <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "annotation"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesWritesItemAnnotation <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "entityTypes"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesWritesItemEntityTypes <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "tagSchemas"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesWritesItemTagSchemas <$> parseJSON value)] value

instance ToJSON SessionCacheCasesWritesItem where
  toJSON (SessionCacheCasesWritesItemResource value) = toJSON value
  toJSON (SessionCacheCasesWritesItemAnnotations value) = toJSON value
  toJSON (SessionCacheCasesWritesItemAnnotation value) = toJSON value
  toJSON (SessionCacheCasesWritesItemEntityTypes value) = toJSON value
  toJSON (SessionCacheCasesWritesItemTagSchemas value) = toJSON value

data SessionCacheCasesRefusedWritesItemResourceHeldItem = SessionCacheCasesRefusedWritesItemResourceHeldItem
  { sessionCacheCasesRefusedWritesItemResourceHeldItemKey :: Text,
    sessionCacheCasesRefusedWritesItemResourceHeldItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemResourceHeldItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemResourceHeldItem" (\fields -> SessionCacheCasesRefusedWritesItemResourceHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemResourceHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemResourceHeldItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemResourceHeldItemValue value))]]))

data SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem = SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem
  { sessionCacheCasesRefusedWritesItemResourceWrittenEntriesItemKey :: Text,
    sessionCacheCasesRefusedWritesItemResourceWrittenEntriesItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem" (\fields -> SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemResourceWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemResourceWrittenEntriesItemValue value))]]))

data SessionCacheCasesRefusedWritesItemResourceWritten = SessionCacheCasesRefusedWritesItemResourceWritten
  { sessionCacheCasesRefusedWritesItemResourceWrittenVersion :: Integer,
    sessionCacheCasesRefusedWritesItemResourceWrittenEntries :: [SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemResourceWritten where parseJSON = withObject "SessionCacheCasesRefusedWritesItemResourceWritten" (\fields -> SessionCacheCasesRefusedWritesItemResourceWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemResourceWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesRefusedWritesItemResourceWrittenVersion value))], [("entries", toJSON (sessionCacheCasesRefusedWritesItemResourceWrittenEntries value))]]))

data SessionCacheCasesRefusedWritesItemResource = MkSessionCacheCasesRefusedWritesItemResource
  { sessionCacheCasesRefusedWritesItemResourceName :: Text,
    sessionCacheCasesRefusedWritesItemResourceHeld :: [SessionCacheCasesRefusedWritesItemResourceHeldItem],
    sessionCacheCasesRefusedWritesItemResourceWritten :: SessionCacheCasesRefusedWritesItemResourceWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemResource where parseJSON = withObject "SessionCacheCasesRefusedWritesItemResource" (\fields -> MkSessionCacheCasesRefusedWritesItemResource <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "resource") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemResource where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesRefusedWritesItemResourceName value))], [("query", String "resource")], [("held", toJSON (sessionCacheCasesRefusedWritesItemResourceHeld value))], [("written", toJSON (sessionCacheCasesRefusedWritesItemResourceWritten value))]]))

sessionCacheCasesRefusedWritesItemResourceQuery :: SessionCacheCasesRefusedWritesItemResource -> Text
sessionCacheCasesRefusedWritesItemResourceQuery _ = "resource"

data SessionCacheCasesRefusedWritesItemAnnotationsHeldItem = SessionCacheCasesRefusedWritesItemAnnotationsHeldItem
  { sessionCacheCasesRefusedWritesItemAnnotationsHeldItemKey :: Text,
    sessionCacheCasesRefusedWritesItemAnnotationsHeldItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemAnnotationsHeldItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemAnnotationsHeldItem" (\fields -> SessionCacheCasesRefusedWritesItemAnnotationsHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemAnnotationsHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsHeldItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsHeldItemValue value))]]))

data SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem = SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem
  { sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItemKey :: Text,
    sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem" (\fields -> SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItemValue value))]]))

data SessionCacheCasesRefusedWritesItemAnnotationsWritten = SessionCacheCasesRefusedWritesItemAnnotationsWritten
  { sessionCacheCasesRefusedWritesItemAnnotationsWrittenVersion :: Integer,
    sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntries :: [SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemAnnotationsWritten where parseJSON = withObject "SessionCacheCasesRefusedWritesItemAnnotationsWritten" (\fields -> SessionCacheCasesRefusedWritesItemAnnotationsWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemAnnotationsWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsWrittenVersion value))], [("entries", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntries value))]]))

data SessionCacheCasesRefusedWritesItemAnnotations = MkSessionCacheCasesRefusedWritesItemAnnotations
  { sessionCacheCasesRefusedWritesItemAnnotationsName :: Text,
    sessionCacheCasesRefusedWritesItemAnnotationsHeld :: [SessionCacheCasesRefusedWritesItemAnnotationsHeldItem],
    sessionCacheCasesRefusedWritesItemAnnotationsWritten :: SessionCacheCasesRefusedWritesItemAnnotationsWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemAnnotations where parseJSON = withObject "SessionCacheCasesRefusedWritesItemAnnotations" (\fields -> MkSessionCacheCasesRefusedWritesItemAnnotations <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "annotations") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemAnnotations where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsName value))], [("query", String "annotations")], [("held", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsHeld value))], [("written", toJSON (sessionCacheCasesRefusedWritesItemAnnotationsWritten value))]]))

sessionCacheCasesRefusedWritesItemAnnotationsQuery :: SessionCacheCasesRefusedWritesItemAnnotations -> Text
sessionCacheCasesRefusedWritesItemAnnotationsQuery _ = "annotations"

data SessionCacheCasesRefusedWritesItemAnnotationHeldItem = SessionCacheCasesRefusedWritesItemAnnotationHeldItem
  { sessionCacheCasesRefusedWritesItemAnnotationHeldItemKey :: Text,
    sessionCacheCasesRefusedWritesItemAnnotationHeldItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemAnnotationHeldItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemAnnotationHeldItem" (\fields -> SessionCacheCasesRefusedWritesItemAnnotationHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemAnnotationHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemAnnotationHeldItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemAnnotationHeldItemValue value))]]))

data SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem = SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem
  { sessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItemKey :: Text,
    sessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItemValue :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem" (\fields -> SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItemValue value))]]))

data SessionCacheCasesRefusedWritesItemAnnotationWritten = SessionCacheCasesRefusedWritesItemAnnotationWritten
  { sessionCacheCasesRefusedWritesItemAnnotationWrittenVersion :: Integer,
    sessionCacheCasesRefusedWritesItemAnnotationWrittenEntries :: [SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemAnnotationWritten where parseJSON = withObject "SessionCacheCasesRefusedWritesItemAnnotationWritten" (\fields -> SessionCacheCasesRefusedWritesItemAnnotationWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemAnnotationWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesRefusedWritesItemAnnotationWrittenVersion value))], [("entries", toJSON (sessionCacheCasesRefusedWritesItemAnnotationWrittenEntries value))]]))

data SessionCacheCasesRefusedWritesItemAnnotation = MkSessionCacheCasesRefusedWritesItemAnnotation
  { sessionCacheCasesRefusedWritesItemAnnotationName :: Text,
    sessionCacheCasesRefusedWritesItemAnnotationHeld :: [SessionCacheCasesRefusedWritesItemAnnotationHeldItem],
    sessionCacheCasesRefusedWritesItemAnnotationWritten :: SessionCacheCasesRefusedWritesItemAnnotationWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemAnnotation where parseJSON = withObject "SessionCacheCasesRefusedWritesItemAnnotation" (\fields -> MkSessionCacheCasesRefusedWritesItemAnnotation <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "annotation") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemAnnotation where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesRefusedWritesItemAnnotationName value))], [("query", String "annotation")], [("held", toJSON (sessionCacheCasesRefusedWritesItemAnnotationHeld value))], [("written", toJSON (sessionCacheCasesRefusedWritesItemAnnotationWritten value))]]))

sessionCacheCasesRefusedWritesItemAnnotationQuery :: SessionCacheCasesRefusedWritesItemAnnotation -> Text
sessionCacheCasesRefusedWritesItemAnnotationQuery _ = "annotation"

data SessionCacheCasesRefusedWritesItemEntityTypesHeldItem = SessionCacheCasesRefusedWritesItemEntityTypesHeldItem
  { sessionCacheCasesRefusedWritesItemEntityTypesHeldItemKey :: Text,
    sessionCacheCasesRefusedWritesItemEntityTypesHeldItemValue :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemEntityTypesHeldItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemEntityTypesHeldItem" (\fields -> SessionCacheCasesRefusedWritesItemEntityTypesHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemEntityTypesHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesHeldItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesHeldItemValue value))]]))

data SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem = SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem
  { sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItemKey :: Text,
    sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItemValue :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem" (\fields -> SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItemValue value))]]))

data SessionCacheCasesRefusedWritesItemEntityTypesWritten = SessionCacheCasesRefusedWritesItemEntityTypesWritten
  { sessionCacheCasesRefusedWritesItemEntityTypesWrittenVersion :: Integer,
    sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntries :: [SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemEntityTypesWritten where parseJSON = withObject "SessionCacheCasesRefusedWritesItemEntityTypesWritten" (\fields -> SessionCacheCasesRefusedWritesItemEntityTypesWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemEntityTypesWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesWrittenVersion value))], [("entries", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntries value))]]))

data SessionCacheCasesRefusedWritesItemEntityTypes = MkSessionCacheCasesRefusedWritesItemEntityTypes
  { sessionCacheCasesRefusedWritesItemEntityTypesName :: Text,
    sessionCacheCasesRefusedWritesItemEntityTypesHeld :: [SessionCacheCasesRefusedWritesItemEntityTypesHeldItem],
    sessionCacheCasesRefusedWritesItemEntityTypesWritten :: SessionCacheCasesRefusedWritesItemEntityTypesWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemEntityTypes where parseJSON = withObject "SessionCacheCasesRefusedWritesItemEntityTypes" (\fields -> MkSessionCacheCasesRefusedWritesItemEntityTypes <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "entityTypes") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemEntityTypes where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesName value))], [("query", String "entityTypes")], [("held", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesHeld value))], [("written", toJSON (sessionCacheCasesRefusedWritesItemEntityTypesWritten value))]]))

sessionCacheCasesRefusedWritesItemEntityTypesQuery :: SessionCacheCasesRefusedWritesItemEntityTypes -> Text
sessionCacheCasesRefusedWritesItemEntityTypesQuery _ = "entityTypes"

data SessionCacheCasesRefusedWritesItemTagSchemasHeldItem = SessionCacheCasesRefusedWritesItemTagSchemasHeldItem
  { sessionCacheCasesRefusedWritesItemTagSchemasHeldItemKey :: Text,
    sessionCacheCasesRefusedWritesItemTagSchemasHeldItemValue :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemTagSchemasHeldItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemTagSchemasHeldItem" (\fields -> SessionCacheCasesRefusedWritesItemTagSchemasHeldItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemTagSchemasHeldItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasHeldItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasHeldItemValue value))]]))

data SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem = SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem
  { sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItemKey :: Text,
    sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItemValue :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem where parseJSON = withObject "SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem" (\fields -> SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem <$> (fields .: "key") <*> (fields .: "value") <* onlyMembers ["key", "value"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItemKey value))], [("value", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItemValue value))]]))

data SessionCacheCasesRefusedWritesItemTagSchemasWritten = SessionCacheCasesRefusedWritesItemTagSchemasWritten
  { sessionCacheCasesRefusedWritesItemTagSchemasWrittenVersion :: Integer,
    sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntries :: [SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemTagSchemasWritten where parseJSON = withObject "SessionCacheCasesRefusedWritesItemTagSchemasWritten" (\fields -> SessionCacheCasesRefusedWritesItemTagSchemasWritten <$> (fields .: "version") <*> (fields .: "entries") <* onlyMembers ["version", "entries"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemTagSchemasWritten where toJSON value = Object (KM.fromList (concat [[("version", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasWrittenVersion value))], [("entries", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntries value))]]))

data SessionCacheCasesRefusedWritesItemTagSchemas = MkSessionCacheCasesRefusedWritesItemTagSchemas
  { sessionCacheCasesRefusedWritesItemTagSchemasName :: Text,
    sessionCacheCasesRefusedWritesItemTagSchemasHeld :: [SessionCacheCasesRefusedWritesItemTagSchemasHeldItem],
    sessionCacheCasesRefusedWritesItemTagSchemasWritten :: SessionCacheCasesRefusedWritesItemTagSchemasWritten
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItemTagSchemas where parseJSON = withObject "SessionCacheCasesRefusedWritesItemTagSchemas" (\fields -> MkSessionCacheCasesRefusedWritesItemTagSchemas <$> (fields .: "name") <*> (fields .: "held") <*> (fields .: "written") <* constant fields "query" (String "tagSchemas") <* onlyMembers ["name", "query", "held", "written"] fields)

instance ToJSON SessionCacheCasesRefusedWritesItemTagSchemas where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasName value))], [("query", String "tagSchemas")], [("held", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasHeld value))], [("written", toJSON (sessionCacheCasesRefusedWritesItemTagSchemasWritten value))]]))

sessionCacheCasesRefusedWritesItemTagSchemasQuery :: SessionCacheCasesRefusedWritesItemTagSchemas -> Text
sessionCacheCasesRefusedWritesItemTagSchemasQuery _ = "tagSchemas"

data SessionCacheCasesRefusedWritesItem = SessionCacheCasesRefusedWritesItemResource SessionCacheCasesRefusedWritesItemResource | SessionCacheCasesRefusedWritesItemAnnotations SessionCacheCasesRefusedWritesItemAnnotations | SessionCacheCasesRefusedWritesItemAnnotation SessionCacheCasesRefusedWritesItemAnnotation | SessionCacheCasesRefusedWritesItemEntityTypes SessionCacheCasesRefusedWritesItemEntityTypes | SessionCacheCasesRefusedWritesItemTagSchemas SessionCacheCasesRefusedWritesItemTagSchemas deriving (Eq, Show)

instance FromJSON SessionCacheCasesRefusedWritesItem where parseJSON = \value -> readMember "SessionCacheCasesRefusedWritesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "resource"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesRefusedWritesItemResource <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "annotations"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesRefusedWritesItemAnnotations <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "annotation"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesRefusedWritesItemAnnotation <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "entityTypes"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesRefusedWritesItemEntityTypes <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "query", "held", "written"], signatureAllowed = Just ["name", "query", "held", "written"], signatureFixed = [("query", [String "tagSchemas"])], signatureShape = Nothing, signatureValues = Nothing}], SessionCacheCasesRefusedWritesItemTagSchemas <$> parseJSON value)] value

instance ToJSON SessionCacheCasesRefusedWritesItem where
  toJSON (SessionCacheCasesRefusedWritesItemResource value) = toJSON value
  toJSON (SessionCacheCasesRefusedWritesItemAnnotations value) = toJSON value
  toJSON (SessionCacheCasesRefusedWritesItemAnnotation value) = toJSON value
  toJSON (SessionCacheCasesRefusedWritesItemEntityTypes value) = toJSON value
  toJSON (SessionCacheCasesRefusedWritesItemTagSchemas value) = toJSON value

data SessionCacheCasesPlacesItem = SessionCacheCasesPlacesItem
  { sessionCacheCasesPlacesItemName :: Text,
    sessionCacheCasesPlacesItemStored :: Maybe Value,
    sessionCacheCasesPlacesItemStoredText :: Maybe Text,
    sessionCacheCasesPlacesItemKept :: KM.KeyMap Text
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesPlacesItem where parseJSON = withObject "SessionCacheCasesPlacesItem" (\fields -> SessionCacheCasesPlacesItem <$> (fields .: "name") <*> optional fields "stored" <*> optional fields "storedText" <*> (fields .: "kept") <* onlyMembers ["name", "stored", "storedText", "kept"] fields)

instance ToJSON SessionCacheCasesPlacesItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (sessionCacheCasesPlacesItemName value))], optionalPair "stored" (sessionCacheCasesPlacesItemStored value), optionalPair "storedText" (sessionCacheCasesPlacesItemStoredText value), [("kept", toJSON (sessionCacheCasesPlacesItemKept value))]]))

data SessionCacheCasesTable = SessionCacheCasesTable
  { sessionCacheCasesTableComment :: Text,
    sessionCacheCasesTableCases :: [SessionCacheCasesCasesItem],
    sessionCacheCasesTableWrites :: [SessionCacheCasesWritesItem],
    sessionCacheCasesTableRefusedWrites :: [SessionCacheCasesRefusedWritesItem],
    sessionCacheCasesTablePlaces :: [SessionCacheCasesPlacesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCacheCasesTable where parseJSON = withObject "SessionCacheCasesTable" (\fields -> SessionCacheCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <*> (fields .: "writes") <*> (fields .: "refusedWrites") <*> (fields .: "places") <* onlyMembers ["$comment", "cases", "writes", "refusedWrites", "places"] fields)

instance ToJSON SessionCacheCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionCacheCasesTableComment value))], [("cases", toJSON (sessionCacheCasesTableCases value))], [("writes", toJSON (sessionCacheCasesTableWrites value))], [("refusedWrites", toJSON (sessionCacheCasesTableRefusedWrites value))], [("places", toJSON (sessionCacheCasesTablePlaces value))]]))

data SessionCasesClaims = SessionCasesClaims
  { sessionCasesClaimsIat :: Maybe Integer,
    sessionCasesClaimsExp :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON SessionCasesClaims where parseJSON = withObject "SessionCasesClaims" (\fields -> SessionCasesClaims <$> optional fields "iat" <*> optional fields "exp" <* onlyMembers ["iat", "exp"] fields)

instance ToJSON SessionCasesClaims where toJSON value = Object (KM.fromList (concat [optionalPair "iat" (sessionCasesClaimsIat value), optionalPair "exp" (sessionCasesClaimsExp value)]))

data SessionCasesRefreshScheduleItem = SessionCasesRefreshScheduleItem
  { sessionCasesRefreshScheduleItemWhy :: Text,
    sessionCasesRefreshScheduleItemClaims :: Maybe SessionCasesClaims,
    sessionCasesRefreshScheduleItemToken :: Maybe Text,
    sessionCasesRefreshScheduleItemNow :: Integer,
    sessionCasesRefreshScheduleItemDelay :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON SessionCasesRefreshScheduleItem where parseJSON = withObject "SessionCasesRefreshScheduleItem" (\fields -> SessionCasesRefreshScheduleItem <$> (fields .: "why") <*> optional fields "claims" <*> optional fields "token" <*> (fields .: "now") <*> (fields .: "delay") <* onlyMembers ["why", "claims", "token", "now", "delay"] fields)

instance ToJSON SessionCasesRefreshScheduleItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionCasesRefreshScheduleItemWhy value))], optionalPair "claims" (sessionCasesRefreshScheduleItemClaims value), optionalPair "token" (sessionCasesRefreshScheduleItemToken value), [("now", toJSON (sessionCasesRefreshScheduleItemNow value))], [("delay", toJSON (sessionCasesRefreshScheduleItemDelay value))]]))

data SessionCasesTokenExpiryItem = SessionCasesTokenExpiryItem
  { sessionCasesTokenExpiryItemWhy :: Text,
    sessionCasesTokenExpiryItemToken :: Text,
    sessionCasesTokenExpiryItemExp :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON SessionCasesTokenExpiryItem where parseJSON = withObject "SessionCasesTokenExpiryItem" (\fields -> SessionCasesTokenExpiryItem <$> (fields .: "why") <*> (fields .: "token") <*> (fields .: "exp") <* onlyMembers ["why", "token", "exp"] fields)

instance ToJSON SessionCasesTokenExpiryItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionCasesTokenExpiryItemWhy value))], [("token", toJSON (sessionCasesTokenExpiryItemToken value))], [("exp", toJSON (sessionCasesTokenExpiryItemExp value))]]))

data SessionCasesStored = SessionCasesStoredUnexpired | SessionCasesStoredExpired | SessionCasesStoredNone deriving (Eq, Show)

instance FromJSON SessionCasesStored where parseJSON = \value -> if value == String "unexpired" then pure SessionCasesStoredUnexpired else if value == String "expired" then pure SessionCasesStoredExpired else if value == String "none" then pure SessionCasesStoredNone else fail "unknown enumeration member"

instance ToJSON SessionCasesStored where
  toJSON SessionCasesStoredUnexpired = String "unexpired"
  toJSON SessionCasesStoredExpired = String "expired"
  toJSON SessionCasesStoredNone = String "none"

sessionCasesStoredText :: SessionCasesStored -> Text
sessionCasesStoredText SessionCasesStoredUnexpired = "unexpired"
sessionCasesStoredText SessionCasesStoredExpired = "expired"
sessionCasesStoredText SessionCasesStoredNone = "none"

data SessionCasesGatewayItem = SessionCasesGatewayItemAccepts | SessionCasesGatewayItemRefuses | SessionCasesGatewayItemUnreachable deriving (Eq, Show)

instance FromJSON SessionCasesGatewayItem where parseJSON = \value -> if value == String "accepts" then pure SessionCasesGatewayItemAccepts else if value == String "refuses" then pure SessionCasesGatewayItemRefuses else if value == String "unreachable" then pure SessionCasesGatewayItemUnreachable else fail "unknown enumeration member"

instance ToJSON SessionCasesGatewayItem where
  toJSON SessionCasesGatewayItemAccepts = String "accepts"
  toJSON SessionCasesGatewayItemRefuses = String "refuses"
  toJSON SessionCasesGatewayItemUnreachable = String "unreachable"

sessionCasesGatewayItemText :: SessionCasesGatewayItem -> Text
sessionCasesGatewayItemText SessionCasesGatewayItemAccepts = "accepts"
sessionCasesGatewayItemText SessionCasesGatewayItemRefuses = "refuses"
sessionCasesGatewayItemText SessionCasesGatewayItemUnreachable = "unreachable"

data SessionCasesIssuerItem = SessionCasesIssuerItemRenews | SessionCasesIssuerItemRefuses | SessionCasesIssuerItemUnreachable deriving (Eq, Show)

instance FromJSON SessionCasesIssuerItem where parseJSON = \value -> if value == String "renews" then pure SessionCasesIssuerItemRenews else if value == String "refuses" then pure SessionCasesIssuerItemRefuses else if value == String "unreachable" then pure SessionCasesIssuerItemUnreachable else fail "unknown enumeration member"

instance ToJSON SessionCasesIssuerItem where
  toJSON SessionCasesIssuerItemRenews = String "renews"
  toJSON SessionCasesIssuerItemRefuses = String "refuses"
  toJSON SessionCasesIssuerItemUnreachable = String "unreachable"

sessionCasesIssuerItemText :: SessionCasesIssuerItem -> Text
sessionCasesIssuerItemText SessionCasesIssuerItemRenews = "renews"
sessionCasesIssuerItemText SessionCasesIssuerItemRefuses = "refuses"
sessionCasesIssuerItemText SessionCasesIssuerItemUnreachable = "unreachable"

data SessionCasesEnds = SessionCasesEndsSignedIn | SessionCasesEndsSignedOut | SessionCasesEndsUnconfirmed deriving (Eq, Show)

instance FromJSON SessionCasesEnds where parseJSON = \value -> if value == String "signed-in" then pure SessionCasesEndsSignedIn else if value == String "signed-out" then pure SessionCasesEndsSignedOut else if value == String "unconfirmed" then pure SessionCasesEndsUnconfirmed else fail "unknown enumeration member"

instance ToJSON SessionCasesEnds where
  toJSON SessionCasesEndsSignedIn = String "signed-in"
  toJSON SessionCasesEndsSignedOut = String "signed-out"
  toJSON SessionCasesEndsUnconfirmed = String "unconfirmed"

sessionCasesEndsText :: SessionCasesEnds -> Text
sessionCasesEndsText SessionCasesEndsSignedIn = "signed-in"
sessionCasesEndsText SessionCasesEndsSignedOut = "signed-out"
sessionCasesEndsText SessionCasesEndsUnconfirmed = "unconfirmed"

data SessionCasesSessionEndReason = SessionCasesSessionEndReasonExpired | SessionCasesSessionEndReasonRefused deriving (Eq, Show)

instance FromJSON SessionCasesSessionEndReason where parseJSON = \value -> if value == String "expired" then pure SessionCasesSessionEndReasonExpired else if value == String "refused" then pure SessionCasesSessionEndReasonRefused else fail "unknown enumeration member"

instance ToJSON SessionCasesSessionEndReason where
  toJSON SessionCasesSessionEndReasonExpired = String "expired"
  toJSON SessionCasesSessionEndReasonRefused = String "refused"

sessionCasesSessionEndReasonText :: SessionCasesSessionEndReason -> Text
sessionCasesSessionEndReasonText SessionCasesSessionEndReasonExpired = "expired"
sessionCasesSessionEndReasonText SessionCasesSessionEndReasonRefused = "refused"

data SessionCasesThen = SessionCasesThen
  { sessionCasesThenAsks :: Integer,
    sessionCasesThenRenewals :: Integer,
    sessionCasesThenEnds :: SessionCasesEnds
  }
  deriving (Eq, Show)

instance FromJSON SessionCasesThen where parseJSON = withObject "SessionCasesThen" (\fields -> SessionCasesThen <$> (fields .: "asks") <*> (fields .: "renewals") <*> (fields .: "ends") <* onlyMembers ["asks", "renewals", "ends"] fields)

instance ToJSON SessionCasesThen where toJSON value = Object (KM.fromList (concat [[("asks", toJSON (sessionCasesThenAsks value))], [("renewals", toJSON (sessionCasesThenRenewals value))], [("ends", toJSON (sessionCasesThenEnds value))]]))

data SessionCasesStartupItem = SessionCasesStartupItem
  { sessionCasesStartupItemWhy :: Text,
    sessionCasesStartupItemStored :: SessionCasesStored,
    sessionCasesStartupItemGateway :: [SessionCasesGatewayItem],
    sessionCasesStartupItemIssuer :: [SessionCasesIssuerItem],
    sessionCasesStartupItemAsks :: Integer,
    sessionCasesStartupItemRenewals :: Integer,
    sessionCasesStartupItemEnds :: SessionCasesEnds,
    sessionCasesStartupItemTold :: Maybe SessionCasesSessionEndReason,
    sessionCasesStartupItemError :: Maybe Text,
    sessionCasesStartupItemKept :: Bool,
    sessionCasesStartupItemThen :: Maybe SessionCasesThen
  }
  deriving (Eq, Show)

instance FromJSON SessionCasesStartupItem where parseJSON = withObject "SessionCasesStartupItem" (\fields -> SessionCasesStartupItem <$> (fields .: "why") <*> (fields .: "stored") <*> (fields .: "gateway") <*> (fields .: "issuer") <*> (fields .: "asks") <*> (fields .: "renewals") <*> (fields .: "ends") <*> (fields .: "told") <*> (fields .: "error") <*> (fields .: "kept") <*> optional fields "then" <* onlyMembers ["why", "stored", "gateway", "issuer", "asks", "renewals", "ends", "told", "error", "kept", "then"] fields)

instance ToJSON SessionCasesStartupItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionCasesStartupItemWhy value))], [("stored", toJSON (sessionCasesStartupItemStored value))], [("gateway", toJSON (sessionCasesStartupItemGateway value))], [("issuer", toJSON (sessionCasesStartupItemIssuer value))], [("asks", toJSON (sessionCasesStartupItemAsks value))], [("renewals", toJSON (sessionCasesStartupItemRenewals value))], [("ends", toJSON (sessionCasesStartupItemEnds value))], [("told", toJSON (sessionCasesStartupItemTold value))], [("error", toJSON (sessionCasesStartupItemError value))], [("kept", toJSON (sessionCasesStartupItemKept value))], optionalPair "then" (sessionCasesStartupItemThen value)]))

data SessionCasesRefused = SessionCasesRefusedHeld | SessionCasesRefusedReplaced deriving (Eq, Show)

instance FromJSON SessionCasesRefused where parseJSON = \value -> if value == String "held" then pure SessionCasesRefusedHeld else if value == String "replaced" then pure SessionCasesRefusedReplaced else fail "unknown enumeration member"

instance ToJSON SessionCasesRefused where
  toJSON SessionCasesRefusedHeld = String "held"
  toJSON SessionCasesRefusedReplaced = String "replaced"

sessionCasesRefusedText :: SessionCasesRefused -> Text
sessionCasesRefusedText SessionCasesRefusedHeld = "held"
sessionCasesRefusedText SessionCasesRefusedReplaced = "replaced"

data SessionCasesItemThen = SessionCasesItemThen
  { sessionCasesItemThenAsks :: Integer,
    sessionCasesItemThenRenewals :: Integer,
    sessionCasesItemThenEnds :: SessionCasesEnds
  }
  deriving (Eq, Show)

instance FromJSON SessionCasesItemThen where parseJSON = withObject "SessionCasesItemThen" (\fields -> SessionCasesItemThen <$> (fields .: "asks") <*> (fields .: "renewals") <*> (fields .: "ends") <* onlyMembers ["asks", "renewals", "ends"] fields)

instance ToJSON SessionCasesItemThen where toJSON value = Object (KM.fromList (concat [[("asks", toJSON (sessionCasesItemThenAsks value))], [("renewals", toJSON (sessionCasesItemThenRenewals value))], [("ends", toJSON (sessionCasesItemThenEnds value))]]))

data SessionCasesRefusalItem = SessionCasesRefusalItem
  { sessionCasesRefusalItemWhy :: Text,
    sessionCasesRefusalItemRefused :: SessionCasesRefused,
    sessionCasesRefusalItemIssuer :: [SessionCasesIssuerItem],
    sessionCasesRefusalItemGateway :: [SessionCasesGatewayItem],
    sessionCasesRefusalItemAsks :: Integer,
    sessionCasesRefusalItemRenewals :: Integer,
    sessionCasesRefusalItemGiven :: Bool,
    sessionCasesRefusalItemEnds :: SessionCasesEnds,
    sessionCasesRefusalItemTold :: Maybe SessionCasesSessionEndReason,
    sessionCasesRefusalItemError :: Maybe Text,
    sessionCasesRefusalItemKept :: Bool,
    sessionCasesRefusalItemThen :: Maybe SessionCasesItemThen
  }
  deriving (Eq, Show)

instance FromJSON SessionCasesRefusalItem where parseJSON = withObject "SessionCasesRefusalItem" (\fields -> SessionCasesRefusalItem <$> (fields .: "why") <*> (fields .: "refused") <*> (fields .: "issuer") <*> (fields .: "gateway") <*> (fields .: "asks") <*> (fields .: "renewals") <*> (fields .: "given") <*> (fields .: "ends") <*> (fields .: "told") <*> (fields .: "error") <*> (fields .: "kept") <*> optional fields "then" <* onlyMembers ["why", "refused", "issuer", "gateway", "asks", "renewals", "given", "ends", "told", "error", "kept", "then"] fields)

instance ToJSON SessionCasesRefusalItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionCasesRefusalItemWhy value))], [("refused", toJSON (sessionCasesRefusalItemRefused value))], [("issuer", toJSON (sessionCasesRefusalItemIssuer value))], [("gateway", toJSON (sessionCasesRefusalItemGateway value))], [("asks", toJSON (sessionCasesRefusalItemAsks value))], [("renewals", toJSON (sessionCasesRefusalItemRenewals value))], [("given", toJSON (sessionCasesRefusalItemGiven value))], [("ends", toJSON (sessionCasesRefusalItemEnds value))], [("told", toJSON (sessionCasesRefusalItemTold value))], [("error", toJSON (sessionCasesRefusalItemError value))], [("kept", toJSON (sessionCasesRefusalItemKept value))], optionalPair "then" (sessionCasesRefusalItemThen value)]))

data SessionCasesTable = SessionCasesTable
  { sessionCasesTableComment :: Text,
    sessionCasesTableTold :: Value,
    sessionCasesTableRefreshSchedule :: [SessionCasesRefreshScheduleItem],
    sessionCasesTableTokenExpiry :: [SessionCasesTokenExpiryItem],
    sessionCasesTableStartup :: [SessionCasesStartupItem],
    sessionCasesTableRefusal :: [SessionCasesRefusalItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionCasesTable where parseJSON = withObject "SessionCasesTable" (\fields -> SessionCasesTable <$> (fields .: "$comment") <*> (fields .: "told") <*> (fields .: "refreshSchedule") <*> (fields .: "tokenExpiry") <*> (fields .: "startup") <*> (fields .: "refusal") <* onlyMembers ["$comment", "told", "refreshSchedule", "tokenExpiry", "startup", "refusal"] fields)

instance ToJSON SessionCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionCasesTableComment value))], [("told", toJSON (sessionCasesTableTold value))], [("refreshSchedule", toJSON (sessionCasesTableRefreshSchedule value))], [("tokenExpiry", toJSON (sessionCasesTableTokenExpiry value))], [("startup", toJSON (sessionCasesTableStartup value))], [("refusal", toJSON (sessionCasesTableRefusal value))]]))

data SessionClientAssertionCasesJwk = SessionClientAssertionCasesJwk
  { sessionClientAssertionCasesJwkKty :: Text,
    sessionClientAssertionCasesJwkN :: Text,
    sessionClientAssertionCasesJwkE :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionClientAssertionCasesJwk where parseJSON = withObject "SessionClientAssertionCasesJwk" (\fields -> SessionClientAssertionCasesJwk <$> (fields .: "kty") <*> (fields .: "n") <*> (fields .: "e") <* onlyMembers ["kty", "n", "e"] fields)

instance ToJSON SessionClientAssertionCasesJwk where toJSON value = Object (KM.fromList (concat [[("kty", toJSON (sessionClientAssertionCasesJwkKty value))], [("n", toJSON (sessionClientAssertionCasesJwkN value))], [("e", toJSON (sessionClientAssertionCasesJwkE value))]]))

data SessionClientAssertionCasesThumbprintsItem = SessionClientAssertionCasesThumbprintsItem
  { sessionClientAssertionCasesThumbprintsItemWhy :: Text,
    sessionClientAssertionCasesThumbprintsItemJwk :: SessionClientAssertionCasesJwk,
    sessionClientAssertionCasesThumbprintsItemThumbprint :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionClientAssertionCasesThumbprintsItem where parseJSON = withObject "SessionClientAssertionCasesThumbprintsItem" (\fields -> SessionClientAssertionCasesThumbprintsItem <$> (fields .: "why") <*> (fields .: "jwk") <*> (fields .: "thumbprint") <* onlyMembers ["why", "jwk", "thumbprint"] fields)

instance ToJSON SessionClientAssertionCasesThumbprintsItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionClientAssertionCasesThumbprintsItemWhy value))], [("jwk", toJSON (sessionClientAssertionCasesThumbprintsItemJwk value))], [("thumbprint", toJSON (sessionClientAssertionCasesThumbprintsItemThumbprint value))]]))

data SessionClientAssertionCasesHeader = SessionClientAssertionCasesHeader
  { sessionClientAssertionCasesHeaderAlg :: Text,
    sessionClientAssertionCasesHeaderKid :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionClientAssertionCasesHeader where parseJSON = withObject "SessionClientAssertionCasesHeader" (\fields -> SessionClientAssertionCasesHeader <$> (fields .: "alg") <*> (fields .: "kid") <* onlyMembers ["alg", "kid"] fields)

instance ToJSON SessionClientAssertionCasesHeader where toJSON value = Object (KM.fromList (concat [[("alg", toJSON (sessionClientAssertionCasesHeaderAlg value))], [("kid", toJSON (sessionClientAssertionCasesHeaderKid value))]]))

data SessionClientAssertionCasesClaims = SessionClientAssertionCasesClaims
  { sessionClientAssertionCasesClaimsIss :: Text,
    sessionClientAssertionCasesClaimsSub :: Text,
    sessionClientAssertionCasesClaimsAud :: Text,
    sessionClientAssertionCasesClaimsJti :: Text,
    sessionClientAssertionCasesClaimsIat :: Integer,
    sessionClientAssertionCasesClaimsExp :: Integer
  }
  deriving (Eq, Show)

instance FromJSON SessionClientAssertionCasesClaims where parseJSON = withObject "SessionClientAssertionCasesClaims" (\fields -> SessionClientAssertionCasesClaims <$> (fields .: "iss") <*> (fields .: "sub") <*> (fields .: "aud") <*> (fields .: "jti") <*> (fields .: "iat") <*> (fields .: "exp") <* onlyMembers ["iss", "sub", "aud", "jti", "iat", "exp"] fields)

instance ToJSON SessionClientAssertionCasesClaims where toJSON value = Object (KM.fromList (concat [[("iss", toJSON (sessionClientAssertionCasesClaimsIss value))], [("sub", toJSON (sessionClientAssertionCasesClaimsSub value))], [("aud", toJSON (sessionClientAssertionCasesClaimsAud value))], [("jti", toJSON (sessionClientAssertionCasesClaimsJti value))], [("iat", toJSON (sessionClientAssertionCasesClaimsIat value))], [("exp", toJSON (sessionClientAssertionCasesClaimsExp value))]]))

data SessionClientAssertionCasesCasesItem = SessionClientAssertionCasesCasesItem
  { sessionClientAssertionCasesCasesItemWhy :: Text,
    sessionClientAssertionCasesCasesItemJwk :: SessionClientAssertionCasesJwk,
    sessionClientAssertionCasesCasesItemClientId :: Text,
    sessionClientAssertionCasesCasesItemTokenEndpoint :: Text,
    sessionClientAssertionCasesCasesItemIssuedAt :: Integer,
    sessionClientAssertionCasesCasesItemJti :: Text,
    sessionClientAssertionCasesCasesItemHeader :: SessionClientAssertionCasesHeader,
    sessionClientAssertionCasesCasesItemClaims :: SessionClientAssertionCasesClaims
  }
  deriving (Eq, Show)

instance FromJSON SessionClientAssertionCasesCasesItem where parseJSON = withObject "SessionClientAssertionCasesCasesItem" (\fields -> SessionClientAssertionCasesCasesItem <$> (fields .: "why") <*> (fields .: "jwk") <*> (fields .: "clientId") <*> (fields .: "tokenEndpoint") <*> (fields .: "issuedAt") <*> (fields .: "jti") <*> (fields .: "header") <*> (fields .: "claims") <* onlyMembers ["why", "jwk", "clientId", "tokenEndpoint", "issuedAt", "jti", "header", "claims"] fields)

instance ToJSON SessionClientAssertionCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionClientAssertionCasesCasesItemWhy value))], [("jwk", toJSON (sessionClientAssertionCasesCasesItemJwk value))], [("clientId", toJSON (sessionClientAssertionCasesCasesItemClientId value))], [("tokenEndpoint", toJSON (sessionClientAssertionCasesCasesItemTokenEndpoint value))], [("issuedAt", toJSON (sessionClientAssertionCasesCasesItemIssuedAt value))], [("jti", toJSON (sessionClientAssertionCasesCasesItemJti value))], [("header", toJSON (sessionClientAssertionCasesCasesItemHeader value))], [("claims", toJSON (sessionClientAssertionCasesCasesItemClaims value))]]))

data SessionClientAssertionCasesTable = SessionClientAssertionCasesTable
  { sessionClientAssertionCasesTableComment :: Text,
    sessionClientAssertionCasesTableForm :: [Text],
    sessionClientAssertionCasesTableAssertionType :: Text,
    sessionClientAssertionCasesTableLifetimeSeconds :: Integer,
    sessionClientAssertionCasesTableThumbprints :: [SessionClientAssertionCasesThumbprintsItem],
    sessionClientAssertionCasesTableCases :: [SessionClientAssertionCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionClientAssertionCasesTable where parseJSON = withObject "SessionClientAssertionCasesTable" (\fields -> SessionClientAssertionCasesTable <$> (fields .: "$comment") <*> (fields .: "form") <*> (fields .: "assertionType") <*> (fields .: "lifetimeSeconds") <*> (fields .: "thumbprints") <*> (fields .: "cases") <* constant fields "grantType" (String "client_credentials") <* onlyMembers ["$comment", "form", "grantType", "assertionType", "lifetimeSeconds", "thumbprints", "cases"] fields)

instance ToJSON SessionClientAssertionCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionClientAssertionCasesTableComment value))], [("form", toJSON (sessionClientAssertionCasesTableForm value))], [("grantType", String "client_credentials")], [("assertionType", toJSON (sessionClientAssertionCasesTableAssertionType value))], [("lifetimeSeconds", toJSON (sessionClientAssertionCasesTableLifetimeSeconds value))], [("thumbprints", toJSON (sessionClientAssertionCasesTableThumbprints value))], [("cases", toJSON (sessionClientAssertionCasesTableCases value))]]))

sessionClientAssertionCasesTableGrantType :: SessionClientAssertionCasesTable -> Text
sessionClientAssertionCasesTableGrantType _ = "client_credentials"

data SessionGatewayUrlCasesCasesItem = SessionGatewayUrlCasesCasesItem
  { sessionGatewayUrlCasesCasesItemWhy :: Text,
    sessionGatewayUrlCasesCasesItemEndpoint :: Value,
    sessionGatewayUrlCasesCasesItemOrigin :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SessionGatewayUrlCasesCasesItem where parseJSON = withObject "SessionGatewayUrlCasesCasesItem" (\fields -> SessionGatewayUrlCasesCasesItem <$> (fields .: "why") <*> (fields .: "endpoint") <*> (fields .: "origin") <* onlyMembers ["why", "endpoint", "origin"] fields)

instance ToJSON SessionGatewayUrlCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionGatewayUrlCasesCasesItemWhy value))], [("endpoint", toJSON (sessionGatewayUrlCasesCasesItemEndpoint value))], [("origin", toJSON (sessionGatewayUrlCasesCasesItemOrigin value))]]))

data SessionGatewayUrlCasesTable = SessionGatewayUrlCasesTable
  { sessionGatewayUrlCasesTableComment :: Text,
    sessionGatewayUrlCasesTableCases :: [SessionGatewayUrlCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionGatewayUrlCasesTable where parseJSON = withObject "SessionGatewayUrlCasesTable" (\fields -> SessionGatewayUrlCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON SessionGatewayUrlCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionGatewayUrlCasesTableComment value))], [("cases", toJSON (sessionGatewayUrlCasesTableCases value))]]))

data SessionOpenResourceCasesKb = SessionOpenResourceCasesKbItself | SessionOpenResourceCasesKbUnanswered deriving (Eq, Show)

instance FromJSON SessionOpenResourceCasesKb where parseJSON = \value -> if value == String "itself" then pure SessionOpenResourceCasesKbItself else if value == String "unanswered" then pure SessionOpenResourceCasesKbUnanswered else fail "unknown enumeration member"

instance ToJSON SessionOpenResourceCasesKb where
  toJSON SessionOpenResourceCasesKbItself = String "itself"
  toJSON SessionOpenResourceCasesKbUnanswered = String "unanswered"

sessionOpenResourceCasesKbText :: SessionOpenResourceCasesKb -> Text
sessionOpenResourceCasesKbText SessionOpenResourceCasesKbItself = "itself"
sessionOpenResourceCasesKbText SessionOpenResourceCasesKbUnanswered = "unanswered"

data SessionOpenResourceCasesResourcesValue = SessionOpenResourceCasesResourcesValueReady | SessionOpenResourceCasesResourcesValueGone | SessionOpenResourceCasesResourcesValueUnanswered deriving (Eq, Show)

instance FromJSON SessionOpenResourceCasesResourcesValue where parseJSON = \value -> if value == String "ready" then pure SessionOpenResourceCasesResourcesValueReady else if value == String "gone" then pure SessionOpenResourceCasesResourcesValueGone else if value == String "unanswered" then pure SessionOpenResourceCasesResourcesValueUnanswered else fail "unknown enumeration member"

instance ToJSON SessionOpenResourceCasesResourcesValue where
  toJSON SessionOpenResourceCasesResourcesValueReady = String "ready"
  toJSON SessionOpenResourceCasesResourcesValueGone = String "gone"
  toJSON SessionOpenResourceCasesResourcesValueUnanswered = String "unanswered"

sessionOpenResourceCasesResourcesValueText :: SessionOpenResourceCasesResourcesValue -> Text
sessionOpenResourceCasesResourcesValueText SessionOpenResourceCasesResourcesValueReady = "ready"
sessionOpenResourceCasesResourcesValueText SessionOpenResourceCasesResourcesValueGone = "gone"
sessionOpenResourceCasesResourcesValueText SessionOpenResourceCasesResourcesValueUnanswered = "unanswered"

data SessionOpenResourceCasesCasesItem = SessionOpenResourceCasesCasesItem
  { sessionOpenResourceCasesCasesItemWhy :: Text,
    sessionOpenResourceCasesCasesItemKb :: SessionOpenResourceCasesKb,
    sessionOpenResourceCasesCasesItemOpen :: [Text],
    sessionOpenResourceCasesCasesItemResources :: KM.KeyMap SessionOpenResourceCasesResourcesValue,
    sessionOpenResourceCasesCasesItemAsked :: [Text],
    sessionOpenResourceCasesCasesItemStillOpen :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionOpenResourceCasesCasesItem where parseJSON = withObject "SessionOpenResourceCasesCasesItem" (\fields -> SessionOpenResourceCasesCasesItem <$> (fields .: "why") <*> (fields .: "kb") <*> (fields .: "open") <*> (fields .: "resources") <*> (fields .: "asked") <*> (fields .: "stillOpen") <* onlyMembers ["why", "kb", "open", "resources", "asked", "stillOpen"] fields)

instance ToJSON SessionOpenResourceCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionOpenResourceCasesCasesItemWhy value))], [("kb", toJSON (sessionOpenResourceCasesCasesItemKb value))], [("open", toJSON (sessionOpenResourceCasesCasesItemOpen value))], [("resources", toJSON (sessionOpenResourceCasesCasesItemResources value))], [("asked", toJSON (sessionOpenResourceCasesCasesItemAsked value))], [("stillOpen", toJSON (sessionOpenResourceCasesCasesItemStillOpen value))]]))

data SessionOpenResourceCasesTable = SessionOpenResourceCasesTable
  { sessionOpenResourceCasesTableComment :: Text,
    sessionOpenResourceCasesTableCases :: [SessionOpenResourceCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionOpenResourceCasesTable where parseJSON = withObject "SessionOpenResourceCasesTable" (\fields -> SessionOpenResourceCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON SessionOpenResourceCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionOpenResourceCasesTableComment value))], [("cases", toJSON (sessionOpenResourceCasesTableCases value))]]))

data SessionPersistedCasesPeopleValue = SessionPersistedCasesPeopleValue
  { sessionPersistedCasesPeopleValueDid :: Text,
    sessionPersistedCasesPeopleValuePersonKey :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesPeopleValue where parseJSON = withObject "SessionPersistedCasesPeopleValue" (\fields -> SessionPersistedCasesPeopleValue <$> (fields .: "did") <*> (fields .: "personKey") <* onlyMembers ["did", "personKey"] fields)

instance ToJSON SessionPersistedCasesPeopleValue where toJSON value = Object (KM.fromList (concat [[("did", toJSON (sessionPersistedCasesPeopleValueDid value))], [("personKey", toJSON (sessionPersistedCasesPeopleValuePersonKey value))]]))

data SessionPersistedCasesKeysItem = SessionPersistedCasesKeysItem
  { sessionPersistedCasesKeysItemWhy :: Text,
    sessionPersistedCasesKeysItemKbId :: Text,
    sessionPersistedCasesKeysItemDid :: Text,
    sessionPersistedCasesKeysItemPersonKey :: Text,
    sessionPersistedCasesKeysItemLastEventIdKey :: Text,
    sessionPersistedCasesKeysItemCacheKeys :: KM.KeyMap Text
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesKeysItem where parseJSON = withObject "SessionPersistedCasesKeysItem" (\fields -> SessionPersistedCasesKeysItem <$> (fields .: "why") <*> (fields .: "kbId") <*> (fields .: "did") <*> (fields .: "personKey") <*> (fields .: "lastEventIdKey") <*> (fields .: "cacheKeys") <* onlyMembers ["why", "kbId", "did", "personKey", "lastEventIdKey", "cacheKeys"] fields)

instance ToJSON SessionPersistedCasesKeysItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionPersistedCasesKeysItemWhy value))], [("kbId", toJSON (sessionPersistedCasesKeysItemKbId value))], [("did", toJSON (sessionPersistedCasesKeysItemDid value))], [("personKey", toJSON (sessionPersistedCasesKeysItemPersonKey value))], [("lastEventIdKey", toJSON (sessionPersistedCasesKeysItemLastEventIdKey value))], [("cacheKeys", toJSON (sessionPersistedCasesKeysItemCacheKeys value))]]))

data SessionPersistedCasesBy = SessionPersistedCasesBySignOut | SessionPersistedCasesByRemoval | SessionPersistedCasesBySignIn | SessionPersistedCasesByExpiry | SessionPersistedCasesByRefusal deriving (Eq, Show)

instance FromJSON SessionPersistedCasesBy where parseJSON = \value -> if value == String "signOut" then pure SessionPersistedCasesBySignOut else if value == String "removal" then pure SessionPersistedCasesByRemoval else if value == String "signIn" then pure SessionPersistedCasesBySignIn else if value == String "expiry" then pure SessionPersistedCasesByExpiry else if value == String "refusal" then pure SessionPersistedCasesByRefusal else fail "unknown enumeration member"

instance ToJSON SessionPersistedCasesBy where
  toJSON SessionPersistedCasesBySignOut = String "signOut"
  toJSON SessionPersistedCasesByRemoval = String "removal"
  toJSON SessionPersistedCasesBySignIn = String "signIn"
  toJSON SessionPersistedCasesByExpiry = String "expiry"
  toJSON SessionPersistedCasesByRefusal = String "refusal"

sessionPersistedCasesByText :: SessionPersistedCasesBy -> Text
sessionPersistedCasesByText SessionPersistedCasesBySignOut = "signOut"
sessionPersistedCasesByText SessionPersistedCasesByRemoval = "removal"
sessionPersistedCasesByText SessionPersistedCasesBySignIn = "signIn"
sessionPersistedCasesByText SessionPersistedCasesByExpiry = "expiry"
sessionPersistedCasesByText SessionPersistedCasesByRefusal = "refusal"

data SessionPersistedCasesStored = SessionPersistedCasesStoredExpired | SessionPersistedCasesStoredUnexpired deriving (Eq, Show)

instance FromJSON SessionPersistedCasesStored where parseJSON = \value -> if value == String "expired" then pure SessionPersistedCasesStoredExpired else if value == String "unexpired" then pure SessionPersistedCasesStoredUnexpired else fail "unknown enumeration member"

instance ToJSON SessionPersistedCasesStored where
  toJSON SessionPersistedCasesStoredExpired = String "expired"
  toJSON SessionPersistedCasesStoredUnexpired = String "unexpired"

sessionPersistedCasesStoredText :: SessionPersistedCasesStored -> Text
sessionPersistedCasesStoredText SessionPersistedCasesStoredExpired = "expired"
sessionPersistedCasesStoredText SessionPersistedCasesStoredUnexpired = "unexpired"

data SessionPersistedCasesSignedIn = SessionPersistedCasesSignedInNamed | SessionPersistedCasesSignedInUnnamed | SessionPersistedCasesSignedInNone deriving (Eq, Show)

instance FromJSON SessionPersistedCasesSignedIn where parseJSON = \value -> if value == String "named" then pure SessionPersistedCasesSignedInNamed else if value == String "unnamed" then pure SessionPersistedCasesSignedInUnnamed else if value == String "none" then pure SessionPersistedCasesSignedInNone else fail "unknown enumeration member"

instance ToJSON SessionPersistedCasesSignedIn where
  toJSON SessionPersistedCasesSignedInNamed = String "named"
  toJSON SessionPersistedCasesSignedInUnnamed = String "unnamed"
  toJSON SessionPersistedCasesSignedInNone = String "none"

sessionPersistedCasesSignedInText :: SessionPersistedCasesSignedIn -> Text
sessionPersistedCasesSignedInText SessionPersistedCasesSignedInNamed = "named"
sessionPersistedCasesSignedInText SessionPersistedCasesSignedInUnnamed = "unnamed"
sessionPersistedCasesSignedInText SessionPersistedCasesSignedInNone = "none"

data SessionPersistedCasesRemoves = SessionPersistedCasesRemovesPerson | SessionPersistedCasesRemovesNothing deriving (Eq, Show)

instance FromJSON SessionPersistedCasesRemoves where parseJSON = \value -> if value == String "person" then pure SessionPersistedCasesRemovesPerson else if value == String "nothing" then pure SessionPersistedCasesRemovesNothing else fail "unknown enumeration member"

instance ToJSON SessionPersistedCasesRemoves where
  toJSON SessionPersistedCasesRemovesPerson = String "person"
  toJSON SessionPersistedCasesRemovesNothing = String "nothing"

sessionPersistedCasesRemovesText :: SessionPersistedCasesRemoves -> Text
sessionPersistedCasesRemovesText SessionPersistedCasesRemovesPerson = "person"
sessionPersistedCasesRemovesText SessionPersistedCasesRemovesNothing = "nothing"

data SessionPersistedCasesForgetItem = SessionPersistedCasesForgetItem
  { sessionPersistedCasesForgetItemWhy :: Text,
    sessionPersistedCasesForgetItemBy :: SessionPersistedCasesBy,
    sessionPersistedCasesForgetItemStored :: Maybe SessionPersistedCasesStored,
    sessionPersistedCasesForgetItemSignedIn :: SessionPersistedCasesSignedIn,
    sessionPersistedCasesForgetItemOpen :: Bool,
    sessionPersistedCasesForgetItemRemoves :: SessionPersistedCasesRemoves
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesForgetItem where parseJSON = withObject "SessionPersistedCasesForgetItem" (\fields -> SessionPersistedCasesForgetItem <$> (fields .: "why") <*> (fields .: "by") <*> optional fields "stored" <*> (fields .: "signedIn") <*> (fields .: "open") <*> (fields .: "removes") <* onlyMembers ["why", "by", "stored", "signedIn", "open", "removes"] fields)

instance ToJSON SessionPersistedCasesForgetItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionPersistedCasesForgetItemWhy value))], [("by", toJSON (sessionPersistedCasesForgetItemBy value))], optionalPair "stored" (sessionPersistedCasesForgetItemStored value), [("signedIn", toJSON (sessionPersistedCasesForgetItemSignedIn value))], [("open", toJSON (sessionPersistedCasesForgetItemOpen value))], [("removes", toJSON (sessionPersistedCasesForgetItemRemoves value))]]))

data SessionPersistedCasesGateway = SessionPersistedCasesGatewayNames | SessionPersistedCasesGatewayUnreachable deriving (Eq, Show)

instance FromJSON SessionPersistedCasesGateway where parseJSON = \value -> if value == String "names" then pure SessionPersistedCasesGatewayNames else if value == String "unreachable" then pure SessionPersistedCasesGatewayUnreachable else fail "unknown enumeration member"

instance ToJSON SessionPersistedCasesGateway where
  toJSON SessionPersistedCasesGatewayNames = String "names"
  toJSON SessionPersistedCasesGatewayUnreachable = String "unreachable"

sessionPersistedCasesGatewayText :: SessionPersistedCasesGateway -> Text
sessionPersistedCasesGatewayText SessionPersistedCasesGatewayNames = "names"
sessionPersistedCasesGatewayText SessionPersistedCasesGatewayUnreachable = "unreachable"

data SessionPersistedCasesFirst = SessionPersistedCasesFirstKept | SessionPersistedCasesFirstFresh deriving (Eq, Show)

instance FromJSON SessionPersistedCasesFirst where parseJSON = \value -> if value == String "kept" then pure SessionPersistedCasesFirstKept else if value == String "fresh" then pure SessionPersistedCasesFirstFresh else fail "unknown enumeration member"

instance ToJSON SessionPersistedCasesFirst where
  toJSON SessionPersistedCasesFirstKept = String "kept"
  toJSON SessionPersistedCasesFirstFresh = String "fresh"

sessionPersistedCasesFirstText :: SessionPersistedCasesFirst -> Text
sessionPersistedCasesFirstText SessionPersistedCasesFirstKept = "kept"
sessionPersistedCasesFirstText SessionPersistedCasesFirstFresh = "fresh"

data SessionPersistedCasesStartupItem = SessionPersistedCasesStartupItem
  { sessionPersistedCasesStartupItemWhy :: Text,
    sessionPersistedCasesStartupItemSignedIn :: SessionPersistedCasesSignedIn,
    sessionPersistedCasesStartupItemGateway :: SessionPersistedCasesGateway,
    sessionPersistedCasesStartupItemFirst :: SessionPersistedCasesFirst,
    sessionPersistedCasesStartupItemThen :: SessionPersistedCasesFirst,
    sessionPersistedCasesStartupItemRecorded :: Maybe Text,
    sessionPersistedCasesStartupItemPlace :: Maybe Text,
    sessionPersistedCasesStartupItemUntouched :: Maybe Bool
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesStartupItem where parseJSON = withObject "SessionPersistedCasesStartupItem" (\fields -> SessionPersistedCasesStartupItem <$> (fields .: "why") <*> (fields .: "signedIn") <*> (fields .: "gateway") <*> (fields .: "first") <*> (fields .: "then") <*> (fields .: "recorded") <*> (fields .: "place") <*> optional fields "untouched" <* onlyMembers ["why", "signedIn", "gateway", "first", "then", "recorded", "place", "untouched"] fields)

instance ToJSON SessionPersistedCasesStartupItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionPersistedCasesStartupItemWhy value))], [("signedIn", toJSON (sessionPersistedCasesStartupItemSignedIn value))], [("gateway", toJSON (sessionPersistedCasesStartupItemGateway value))], [("first", toJSON (sessionPersistedCasesStartupItemFirst value))], [("then", toJSON (sessionPersistedCasesStartupItemThen value))], [("recorded", toJSON (sessionPersistedCasesStartupItemRecorded value))], [("place", toJSON (sessionPersistedCasesStartupItemPlace value))], optionalPair "untouched" (sessionPersistedCasesStartupItemUntouched value)]))

data SessionPersistedCasesItemStored = SessionPersistedCasesItemStored
  { sessionPersistedCasesItemStoredPersonKey :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesItemStored where parseJSON = withObject "SessionPersistedCasesItemStored" (\fields -> SessionPersistedCasesItemStored <$> (fields .: "personKey") <* onlyMembers ["personKey"] fields)

instance ToJSON SessionPersistedCasesItemStored where toJSON value = Object (KM.fromList (concat [[("personKey", toJSON (sessionPersistedCasesItemStoredPersonKey value))]]))

data SessionPersistedCasesCrossTabItem = SessionPersistedCasesCrossTabItem
  { sessionPersistedCasesCrossTabItemWhy :: Text,
    sessionPersistedCasesCrossTabItemStored :: Maybe SessionPersistedCasesItemStored,
    sessionPersistedCasesCrossTabItemSaved :: Bool
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesCrossTabItem where parseJSON = withObject "SessionPersistedCasesCrossTabItem" (\fields -> SessionPersistedCasesCrossTabItem <$> (fields .: "why") <*> (fields .: "stored") <*> (fields .: "saved") <* onlyMembers ["why", "stored", "saved"] fields)

instance ToJSON SessionPersistedCasesCrossTabItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionPersistedCasesCrossTabItemWhy value))], [("stored", toJSON (sessionPersistedCasesCrossTabItemStored value))], [("saved", toJSON (sessionPersistedCasesCrossTabItemSaved value))]]))

data SessionPersistedCasesInProcessItemStored = SessionPersistedCasesInProcessItemStored
  { sessionPersistedCasesInProcessItemStoredPersonKey :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesInProcessItemStored where parseJSON = withObject "SessionPersistedCasesInProcessItemStored" (\fields -> SessionPersistedCasesInProcessItemStored <$> (fields .: "personKey") <* onlyMembers ["personKey"] fields)

instance ToJSON SessionPersistedCasesInProcessItemStored where toJSON value = Object (KM.fromList (concat [[("personKey", toJSON (sessionPersistedCasesInProcessItemStoredPersonKey value))]]))

data SessionPersistedCasesInProcessItem = SessionPersistedCasesInProcessItem
  { sessionPersistedCasesInProcessItemWhy :: Text,
    sessionPersistedCasesInProcessItemStored :: Maybe SessionPersistedCasesInProcessItemStored,
    sessionPersistedCasesInProcessItemSaved :: Bool
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesInProcessItem where parseJSON = withObject "SessionPersistedCasesInProcessItem" (\fields -> SessionPersistedCasesInProcessItem <$> (fields .: "why") <*> (fields .: "stored") <*> (fields .: "saved") <* onlyMembers ["why", "stored", "saved"] fields)

instance ToJSON SessionPersistedCasesInProcessItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionPersistedCasesInProcessItemWhy value))], [("stored", toJSON (sessionPersistedCasesInProcessItemStored value))], [("saved", toJSON (sessionPersistedCasesInProcessItemSaved value))]]))

data SessionPersistedCasesResumeFromItem = SessionPersistedCasesResumeFromItem
  { sessionPersistedCasesResumeFromItemWhy :: Text,
    sessionPersistedCasesResumeFromItemFrames :: [Text],
    sessionPersistedCasesResumeFromItemResumes :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesResumeFromItem where parseJSON = withObject "SessionPersistedCasesResumeFromItem" (\fields -> SessionPersistedCasesResumeFromItem <$> (fields .: "why") <*> (fields .: "frames") <*> (fields .: "resumes") <* onlyMembers ["why", "frames", "resumes"] fields)

instance ToJSON SessionPersistedCasesResumeFromItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionPersistedCasesResumeFromItemWhy value))], [("frames", toJSON (sessionPersistedCasesResumeFromItemFrames value))], [("resumes", toJSON (sessionPersistedCasesResumeFromItemResumes value))]]))

data SessionPersistedCasesTable = SessionPersistedCasesTable
  { sessionPersistedCasesTableComment :: Text,
    sessionPersistedCasesTablePeople :: KM.KeyMap SessionPersistedCasesPeopleValue,
    sessionPersistedCasesTableKeys :: [SessionPersistedCasesKeysItem],
    sessionPersistedCasesTableForgetStorage :: KM.KeyMap Text,
    sessionPersistedCasesTableForget :: [SessionPersistedCasesForgetItem],
    sessionPersistedCasesTableWhoAmI :: Value,
    sessionPersistedCasesTableStartupStorage :: KM.KeyMap Text,
    sessionPersistedCasesTableStartup :: [SessionPersistedCasesStartupItem],
    sessionPersistedCasesTableCrossTab :: [SessionPersistedCasesCrossTabItem],
    sessionPersistedCasesTableInProcess :: [SessionPersistedCasesInProcessItem],
    sessionPersistedCasesTableResumeFrom :: [SessionPersistedCasesResumeFromItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionPersistedCasesTable where parseJSON = withObject "SessionPersistedCasesTable" (\fields -> SessionPersistedCasesTable <$> (fields .: "$comment") <*> (fields .: "people") <*> (fields .: "keys") <*> (fields .: "forgetStorage") <*> (fields .: "forget") <*> (fields .: "whoAmI") <*> (fields .: "startupStorage") <*> (fields .: "startup") <*> (fields .: "crossTab") <*> (fields .: "inProcess") <*> (fields .: "resumeFrom") <* onlyMembers ["$comment", "people", "keys", "forgetStorage", "forget", "whoAmI", "startupStorage", "startup", "crossTab", "inProcess", "resumeFrom"] fields)

instance ToJSON SessionPersistedCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionPersistedCasesTableComment value))], [("people", toJSON (sessionPersistedCasesTablePeople value))], [("keys", toJSON (sessionPersistedCasesTableKeys value))], [("forgetStorage", toJSON (sessionPersistedCasesTableForgetStorage value))], [("forget", toJSON (sessionPersistedCasesTableForget value))], [("whoAmI", toJSON (sessionPersistedCasesTableWhoAmI value))], [("startupStorage", toJSON (sessionPersistedCasesTableStartupStorage value))], [("startup", toJSON (sessionPersistedCasesTableStartup value))], [("crossTab", toJSON (sessionPersistedCasesTableCrossTab value))], [("inProcess", toJSON (sessionPersistedCasesTableInProcess value))], [("resumeFrom", toJSON (sessionPersistedCasesTableResumeFrom value))]]))

data SessionRegistryCasesCasesItem = SessionRegistryCasesCasesItem
  { sessionRegistryCasesCasesItemWhy :: Text,
    sessionRegistryCasesCasesItemOne :: Value,
    sessionRegistryCasesCasesItemOther :: Value,
    sessionRegistryCasesCasesItemSamePlace :: Bool
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryCasesCasesItem where parseJSON = withObject "SessionRegistryCasesCasesItem" (\fields -> SessionRegistryCasesCasesItem <$> (fields .: "why") <*> (fields .: "one") <*> (fields .: "other") <*> (fields .: "samePlace") <* onlyMembers ["why", "one", "other", "samePlace"] fields)

instance ToJSON SessionRegistryCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryCasesCasesItemWhy value))], [("one", toJSON (sessionRegistryCasesCasesItemOne value))], [("other", toJSON (sessionRegistryCasesCasesItemOther value))], [("samePlace", toJSON (sessionRegistryCasesCasesItemSamePlace value))]]))

data SessionRegistryCasesOpenResourceOrderItem = SessionRegistryCasesOpenResourceOrderItem
  { sessionRegistryCasesOpenResourceOrderItemWhy :: Text,
    sessionRegistryCasesOpenResourceOrderItemOpen :: [Value],
    sessionRegistryCasesOpenResourceOrderItemShown :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryCasesOpenResourceOrderItem where parseJSON = withObject "SessionRegistryCasesOpenResourceOrderItem" (\fields -> SessionRegistryCasesOpenResourceOrderItem <$> (fields .: "why") <*> (fields .: "open") <*> (fields .: "shown") <* onlyMembers ["why", "open", "shown"] fields)

instance ToJSON SessionRegistryCasesOpenResourceOrderItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryCasesOpenResourceOrderItemWhy value))], [("open", toJSON (sessionRegistryCasesOpenResourceOrderItemOpen value))], [("shown", toJSON (sessionRegistryCasesOpenResourceOrderItemShown value))]]))

data SessionRegistryCasesActivationsItem = SessionRegistryCasesActivationsItem
  { sessionRegistryCasesActivationsItemWhy :: Text,
    sessionRegistryCasesActivationsItemRegistered :: [Text],
    sessionRegistryCasesActivationsItemActive :: Maybe Text,
    sessionRegistryCasesActivationsItemActivates :: Text,
    sessionRegistryCasesActivationsItemRefused :: Bool,
    sessionRegistryCasesActivationsItemActiveAfter :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryCasesActivationsItem where parseJSON = withObject "SessionRegistryCasesActivationsItem" (\fields -> SessionRegistryCasesActivationsItem <$> (fields .: "why") <*> (fields .: "registered") <*> (fields .: "active") <*> (fields .: "activates") <*> (fields .: "refused") <*> (fields .: "activeAfter") <* onlyMembers ["why", "registered", "active", "activates", "refused", "activeAfter"] fields)

instance ToJSON SessionRegistryCasesActivationsItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryCasesActivationsItemWhy value))], [("registered", toJSON (sessionRegistryCasesActivationsItemRegistered value))], [("active", toJSON (sessionRegistryCasesActivationsItemActive value))], [("activates", toJSON (sessionRegistryCasesActivationsItemActivates value))], [("refused", toJSON (sessionRegistryCasesActivationsItemRefused value))], [("activeAfter", toJSON (sessionRegistryCasesActivationsItemActiveAfter value))]]))

data SessionRegistryCasesBy = SessionRegistryCasesBySignOut | SessionRegistryCasesByRemoval deriving (Eq, Show)

instance FromJSON SessionRegistryCasesBy where parseJSON = \value -> if value == String "signOut" then pure SessionRegistryCasesBySignOut else if value == String "removal" then pure SessionRegistryCasesByRemoval else fail "unknown enumeration member"

instance ToJSON SessionRegistryCasesBy where
  toJSON SessionRegistryCasesBySignOut = String "signOut"
  toJSON SessionRegistryCasesByRemoval = String "removal"

sessionRegistryCasesByText :: SessionRegistryCasesBy -> Text
sessionRegistryCasesByText SessionRegistryCasesBySignOut = "signOut"
sessionRegistryCasesByText SessionRegistryCasesByRemoval = "removal"

data SessionRegistryCasesForgetsItem = SessionRegistryCasesForgetsItem
  { sessionRegistryCasesForgetsItemWhy :: Text,
    sessionRegistryCasesForgetsItemBy :: SessionRegistryCasesBy,
    sessionRegistryCasesForgetsItemRegistered :: [Text],
    sessionRegistryCasesForgetsItemStored :: [Text],
    sessionRegistryCasesForgetsItemActive :: Maybe Text,
    sessionRegistryCasesForgetsItemForgets :: Text,
    sessionRegistryCasesForgetsItemRefused :: Bool,
    sessionRegistryCasesForgetsItemRegisteredAfter :: [Text],
    sessionRegistryCasesForgetsItemStoredAfter :: [Text],
    sessionRegistryCasesForgetsItemActiveAfter :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryCasesForgetsItem where parseJSON = withObject "SessionRegistryCasesForgetsItem" (\fields -> SessionRegistryCasesForgetsItem <$> (fields .: "why") <*> (fields .: "by") <*> (fields .: "registered") <*> (fields .: "stored") <*> (fields .: "active") <*> (fields .: "forgets") <*> (fields .: "refused") <*> (fields .: "registeredAfter") <*> (fields .: "storedAfter") <*> (fields .: "activeAfter") <* onlyMembers ["why", "by", "registered", "stored", "active", "forgets", "refused", "registeredAfter", "storedAfter", "activeAfter"] fields)

instance ToJSON SessionRegistryCasesForgetsItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryCasesForgetsItemWhy value))], [("by", toJSON (sessionRegistryCasesForgetsItemBy value))], [("registered", toJSON (sessionRegistryCasesForgetsItemRegistered value))], [("stored", toJSON (sessionRegistryCasesForgetsItemStored value))], [("active", toJSON (sessionRegistryCasesForgetsItemActive value))], [("forgets", toJSON (sessionRegistryCasesForgetsItemForgets value))], [("refused", toJSON (sessionRegistryCasesForgetsItemRefused value))], [("registeredAfter", toJSON (sessionRegistryCasesForgetsItemRegisteredAfter value))], [("storedAfter", toJSON (sessionRegistryCasesForgetsItemStoredAfter value))], [("activeAfter", toJSON (sessionRegistryCasesForgetsItemActiveAfter value))]]))

data SessionRegistryCasesWrittenElsewhereItem = SessionRegistryCasesWrittenElsewhereItem
  { sessionRegistryCasesWrittenElsewhereItemWhy :: Text,
    sessionRegistryCasesWrittenElsewhereItemRegistered :: [Text],
    sessionRegistryCasesWrittenElsewhereItemStored :: [Text],
    sessionRegistryCasesWrittenElsewhereItemActive :: Maybe Text,
    sessionRegistryCasesWrittenElsewhereItemRegisteredThen :: [Text],
    sessionRegistryCasesWrittenElsewhereItemStoredThen :: [Text],
    sessionRegistryCasesWrittenElsewhereItemActiveThen :: Maybe Text,
    sessionRegistryCasesWrittenElsewhereItemRewritten :: [Text],
    sessionRegistryCasesWrittenElsewhereItemRegisteredAfter :: [Text],
    sessionRegistryCasesWrittenElsewhereItemActiveAfter :: Maybe Text,
    sessionRegistryCasesWrittenElsewhereItemSessionAfter :: Bool
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryCasesWrittenElsewhereItem where parseJSON = withObject "SessionRegistryCasesWrittenElsewhereItem" (\fields -> SessionRegistryCasesWrittenElsewhereItem <$> (fields .: "why") <*> (fields .: "registered") <*> (fields .: "stored") <*> (fields .: "active") <*> (fields .: "registeredThen") <*> (fields .: "storedThen") <*> (fields .: "activeThen") <*> (fields .: "rewritten") <*> (fields .: "registeredAfter") <*> (fields .: "activeAfter") <*> (fields .: "sessionAfter") <* onlyMembers ["why", "registered", "stored", "active", "registeredThen", "storedThen", "activeThen", "rewritten", "registeredAfter", "activeAfter", "sessionAfter"] fields)

instance ToJSON SessionRegistryCasesWrittenElsewhereItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryCasesWrittenElsewhereItemWhy value))], [("registered", toJSON (sessionRegistryCasesWrittenElsewhereItemRegistered value))], [("stored", toJSON (sessionRegistryCasesWrittenElsewhereItemStored value))], [("active", toJSON (sessionRegistryCasesWrittenElsewhereItemActive value))], [("registeredThen", toJSON (sessionRegistryCasesWrittenElsewhereItemRegisteredThen value))], [("storedThen", toJSON (sessionRegistryCasesWrittenElsewhereItemStoredThen value))], [("activeThen", toJSON (sessionRegistryCasesWrittenElsewhereItemActiveThen value))], [("rewritten", toJSON (sessionRegistryCasesWrittenElsewhereItemRewritten value))], [("registeredAfter", toJSON (sessionRegistryCasesWrittenElsewhereItemRegisteredAfter value))], [("activeAfter", toJSON (sessionRegistryCasesWrittenElsewhereItemActiveAfter value))], [("sessionAfter", toJSON (sessionRegistryCasesWrittenElsewhereItemSessionAfter value))]]))

data SessionRegistryCasesOpenWrittenElsewhereItem = SessionRegistryCasesOpenWrittenElsewhereItem
  { sessionRegistryCasesOpenWrittenElsewhereItemWhy :: Text,
    sessionRegistryCasesOpenWrittenElsewhereItemOpen :: [Value],
    sessionRegistryCasesOpenWrittenElsewhereItemWritten :: Maybe Text,
    sessionRegistryCasesOpenWrittenElsewhereItemShown :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryCasesOpenWrittenElsewhereItem where parseJSON = withObject "SessionRegistryCasesOpenWrittenElsewhereItem" (\fields -> SessionRegistryCasesOpenWrittenElsewhereItem <$> (fields .: "why") <*> (fields .: "open") <*> (fields .: "written") <*> (fields .: "shown") <* onlyMembers ["why", "open", "written", "shown"] fields)

instance ToJSON SessionRegistryCasesOpenWrittenElsewhereItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryCasesOpenWrittenElsewhereItemWhy value))], [("open", toJSON (sessionRegistryCasesOpenWrittenElsewhereItemOpen value))], [("written", toJSON (sessionRegistryCasesOpenWrittenElsewhereItemWritten value))], [("shown", toJSON (sessionRegistryCasesOpenWrittenElsewhereItemShown value))]]))

data SessionRegistryCasesViewedWrittenElsewhereItem = SessionRegistryCasesViewedWrittenElsewhereItem
  { sessionRegistryCasesViewedWrittenElsewhereItemWhy :: Text,
    sessionRegistryCasesViewedWrittenElsewhereItemViewed :: Maybe Text,
    sessionRegistryCasesViewedWrittenElsewhereItemWritten :: Maybe Text,
    sessionRegistryCasesViewedWrittenElsewhereItemViewedAfter :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryCasesViewedWrittenElsewhereItem where parseJSON = withObject "SessionRegistryCasesViewedWrittenElsewhereItem" (\fields -> SessionRegistryCasesViewedWrittenElsewhereItem <$> (fields .: "why") <*> (fields .: "viewed") <*> (fields .: "written") <*> (fields .: "viewedAfter") <* onlyMembers ["why", "viewed", "written", "viewedAfter"] fields)

instance ToJSON SessionRegistryCasesViewedWrittenElsewhereItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryCasesViewedWrittenElsewhereItemWhy value))], [("viewed", toJSON (sessionRegistryCasesViewedWrittenElsewhereItemViewed value))], [("written", toJSON (sessionRegistryCasesViewedWrittenElsewhereItemWritten value))], [("viewedAfter", toJSON (sessionRegistryCasesViewedWrittenElsewhereItemViewedAfter value))]]))

data SessionRegistryCasesTable = SessionRegistryCasesTable
  { sessionRegistryCasesTableComment :: Text,
    sessionRegistryCasesTableCases :: [SessionRegistryCasesCasesItem],
    sessionRegistryCasesTableOpenResourceOrder :: [SessionRegistryCasesOpenResourceOrderItem],
    sessionRegistryCasesTableActivations :: [SessionRegistryCasesActivationsItem],
    sessionRegistryCasesTableForgets :: [SessionRegistryCasesForgetsItem],
    sessionRegistryCasesTableWrittenElsewhere :: [SessionRegistryCasesWrittenElsewhereItem],
    sessionRegistryCasesTableOpenWrittenElsewhere :: [SessionRegistryCasesOpenWrittenElsewhereItem],
    sessionRegistryCasesTableViewedWrittenElsewhere :: [SessionRegistryCasesViewedWrittenElsewhereItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryCasesTable where parseJSON = withObject "SessionRegistryCasesTable" (\fields -> SessionRegistryCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <*> (fields .: "openResourceOrder") <*> (fields .: "activations") <*> (fields .: "forgets") <*> (fields .: "writtenElsewhere") <*> (fields .: "openWrittenElsewhere") <*> (fields .: "viewedWrittenElsewhere") <* onlyMembers ["$comment", "cases", "openResourceOrder", "activations", "forgets", "writtenElsewhere", "openWrittenElsewhere", "viewedWrittenElsewhere"] fields)

instance ToJSON SessionRegistryCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionRegistryCasesTableComment value))], [("cases", toJSON (sessionRegistryCasesTableCases value))], [("openResourceOrder", toJSON (sessionRegistryCasesTableOpenResourceOrder value))], [("activations", toJSON (sessionRegistryCasesTableActivations value))], [("forgets", toJSON (sessionRegistryCasesTableForgets value))], [("writtenElsewhere", toJSON (sessionRegistryCasesTableWrittenElsewhere value))], [("openWrittenElsewhere", toJSON (sessionRegistryCasesTableOpenWrittenElsewhere value))], [("viewedWrittenElsewhere", toJSON (sessionRegistryCasesTableViewedWrittenElsewhere value))]]))

data SessionRegistryErrorsCasesWhile = SessionRegistryErrorsCasesWhileOpening | SessionRegistryErrorsCasesWhileActive deriving (Eq, Show)

instance FromJSON SessionRegistryErrorsCasesWhile where parseJSON = \value -> if value == String "opening" then pure SessionRegistryErrorsCasesWhileOpening else if value == String "active" then pure SessionRegistryErrorsCasesWhileActive else fail "unknown enumeration member"

instance ToJSON SessionRegistryErrorsCasesWhile where
  toJSON SessionRegistryErrorsCasesWhileOpening = String "opening"
  toJSON SessionRegistryErrorsCasesWhileActive = String "active"

sessionRegistryErrorsCasesWhileText :: SessionRegistryErrorsCasesWhile -> Text
sessionRegistryErrorsCasesWhileText SessionRegistryErrorsCasesWhileOpening = "opening"
sessionRegistryErrorsCasesWhileText SessionRegistryErrorsCasesWhileActive = "active"

data SessionRegistryErrorsCasesOwn = SessionRegistryErrorsCasesOwn
  { sessionRegistryErrorsCasesOwnOwn :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryErrorsCasesOwn where parseJSON = withObject "SessionRegistryErrorsCasesOwn" (\fields -> SessionRegistryErrorsCasesOwn <$> (fields .: "own") <* onlyMembers ["own"] fields)

instance ToJSON SessionRegistryErrorsCasesOwn where toJSON value = Object (KM.fromList (concat [[("own", toJSON (sessionRegistryErrorsCasesOwnOwn value))]]))

data SessionRegistryErrorsCasesTransport = SessionRegistryErrorsCasesTransport
  { sessionRegistryErrorsCasesTransportTransport :: Text,
    sessionRegistryErrorsCasesTransportMessage :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryErrorsCasesTransport where parseJSON = withObject "SessionRegistryErrorsCasesTransport" (\fields -> SessionRegistryErrorsCasesTransport <$> (fields .: "transport") <*> (fields .: "message") <* onlyMembers ["transport", "message"] fields)

instance ToJSON SessionRegistryErrorsCasesTransport where toJSON value = Object (KM.fromList (concat [[("transport", toJSON (sessionRegistryErrorsCasesTransportTransport value))], [("message", toJSON (sessionRegistryErrorsCasesTransportMessage value))]]))

data SessionRegistryErrorsCasesSaidItem = SessionRegistryErrorsCasesSaidItemOwn SessionRegistryErrorsCasesOwn | SessionRegistryErrorsCasesSaidItemTransport SessionRegistryErrorsCasesTransport deriving (Eq, Show)

instance FromJSON SessionRegistryErrorsCasesSaidItem where parseJSON = \value -> readMember "SessionRegistryErrorsCasesSaidItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["own"], signatureAllowed = Just ["own"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], SessionRegistryErrorsCasesSaidItemOwn <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["transport", "message"], signatureAllowed = Just ["transport", "message"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], SessionRegistryErrorsCasesSaidItemTransport <$> parseJSON value)] value

instance ToJSON SessionRegistryErrorsCasesSaidItem where
  toJSON (SessionRegistryErrorsCasesSaidItemOwn value) = toJSON value
  toJSON (SessionRegistryErrorsCasesSaidItemTransport value) = toJSON value

data SessionRegistryErrorsCasesCasesItem = SessionRegistryErrorsCasesCasesItem
  { sessionRegistryErrorsCasesCasesItemWhy :: Text,
    sessionRegistryErrorsCasesCasesItemWhile :: SessionRegistryErrorsCasesWhile,
    sessionRegistryErrorsCasesCasesItemSaid :: [SessionRegistryErrorsCasesSaidItem],
    sessionRegistryErrorsCasesCasesItemRegistryErrors :: [Text],
    sessionRegistryErrorsCasesCasesItemPermissionDenied :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryErrorsCasesCasesItem where parseJSON = withObject "SessionRegistryErrorsCasesCasesItem" (\fields -> SessionRegistryErrorsCasesCasesItem <$> (fields .: "why") <*> (fields .: "while") <*> (fields .: "said") <*> (fields .: "registryErrors") <*> optional fields "permissionDenied" <* onlyMembers ["why", "while", "said", "registryErrors", "permissionDenied"] fields)

instance ToJSON SessionRegistryErrorsCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryErrorsCasesCasesItemWhy value))], [("while", toJSON (sessionRegistryErrorsCasesCasesItemWhile value))], [("said", toJSON (sessionRegistryErrorsCasesCasesItemSaid value))], [("registryErrors", toJSON (sessionRegistryErrorsCasesCasesItemRegistryErrors value))], optionalPair "permissionDenied" (sessionRegistryErrorsCasesCasesItemPermissionDenied value)]))

data SessionRegistryErrorsCasesClosingItem = SessionRegistryErrorsCasesClosingItem
  { sessionRegistryErrorsCasesClosingItemWhy :: Text,
    sessionRegistryErrorsCasesClosingItemOwed :: Bool,
    sessionRegistryErrorsCasesClosingItemRegistryErrors :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryErrorsCasesClosingItem where parseJSON = withObject "SessionRegistryErrorsCasesClosingItem" (\fields -> SessionRegistryErrorsCasesClosingItem <$> (fields .: "why") <*> (fields .: "owed") <*> (fields .: "registryErrors") <* onlyMembers ["why", "owed", "registryErrors"] fields)

instance ToJSON SessionRegistryErrorsCasesClosingItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (sessionRegistryErrorsCasesClosingItemWhy value))], [("owed", toJSON (sessionRegistryErrorsCasesClosingItemOwed value))], [("registryErrors", toJSON (sessionRegistryErrorsCasesClosingItemRegistryErrors value))]]))

data SessionRegistryErrorsCasesTable = SessionRegistryErrorsCasesTable
  { sessionRegistryErrorsCasesTableComment :: Text,
    sessionRegistryErrorsCasesTableCases :: [SessionRegistryErrorsCasesCasesItem],
    sessionRegistryErrorsCasesTableClosing :: [SessionRegistryErrorsCasesClosingItem]
  }
  deriving (Eq, Show)

instance FromJSON SessionRegistryErrorsCasesTable where parseJSON = withObject "SessionRegistryErrorsCasesTable" (\fields -> SessionRegistryErrorsCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <*> (fields .: "closing") <* onlyMembers ["$comment", "cases", "closing"] fields)

instance ToJSON SessionRegistryErrorsCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionRegistryErrorsCasesTableComment value))], [("cases", toJSON (sessionRegistryErrorsCasesTableCases value))], [("closing", toJSON (sessionRegistryErrorsCasesTableClosing value))]]))

data SessionStoredKeysItem = SessionStoredKeysItem
  { sessionStoredKeysItemMember :: Text,
    sessionStoredKeysItemKey :: Text,
    sessionStoredKeysItemDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionStoredKeysItem where parseJSON = withObject "SessionStoredKeysItem" (\fields -> SessionStoredKeysItem <$> (fields .: "member") <*> (fields .: "key") <*> (fields .: "docs") <* onlyMembers ["member", "key", "docs"] fields)

instance ToJSON SessionStoredKeysItem where toJSON value = Object (KM.fromList (concat [[("member", toJSON (sessionStoredKeysItemMember value))], [("key", toJSON (sessionStoredKeysItemKey value))], [("docs", toJSON (sessionStoredKeysItemDocs value))]]))

data SessionStoredSessionKeyPrefix = SessionStoredSessionKeyPrefix
  { sessionStoredSessionKeyPrefixPrefix :: Text,
    sessionStoredSessionKeyPrefixDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionStoredSessionKeyPrefix where parseJSON = withObject "SessionStoredSessionKeyPrefix" (\fields -> SessionStoredSessionKeyPrefix <$> (fields .: "prefix") <*> (fields .: "docs") <* onlyMembers ["prefix", "docs"] fields)

instance ToJSON SessionStoredSessionKeyPrefix where toJSON value = Object (KM.fromList (concat [[("prefix", toJSON (sessionStoredSessionKeyPrefixPrefix value))], [("docs", toJSON (sessionStoredSessionKeyPrefixDocs value))]]))

data SessionStoredExample = SessionStoredExample
  { sessionStoredExampleKbId :: Text,
    sessionStoredExampleDid :: Text,
    sessionStoredExampleKey :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionStoredExample where parseJSON = withObject "SessionStoredExample" (\fields -> SessionStoredExample <$> (fields .: "kbId") <*> (fields .: "did") <*> (fields .: "key") <* onlyMembers ["kbId", "did", "key"] fields)

instance ToJSON SessionStoredExample where toJSON value = Object (KM.fromList (concat [[("kbId", toJSON (sessionStoredExampleKbId value))], [("did", toJSON (sessionStoredExampleDid value))], [("key", toJSON (sessionStoredExampleKey value))]]))

data SessionStoredLastEventIdKeyPrefix = SessionStoredLastEventIdKeyPrefix
  { sessionStoredLastEventIdKeyPrefixPrefix :: Text,
    sessionStoredLastEventIdKeyPrefixDocs :: Text,
    sessionStoredLastEventIdKeyPrefixExample :: SessionStoredExample
  }
  deriving (Eq, Show)

instance FromJSON SessionStoredLastEventIdKeyPrefix where parseJSON = withObject "SessionStoredLastEventIdKeyPrefix" (\fields -> SessionStoredLastEventIdKeyPrefix <$> (fields .: "prefix") <*> (fields .: "docs") <*> (fields .: "example") <* onlyMembers ["prefix", "docs", "example"] fields)

instance ToJSON SessionStoredLastEventIdKeyPrefix where toJSON value = Object (KM.fromList (concat [[("prefix", toJSON (sessionStoredLastEventIdKeyPrefixPrefix value))], [("docs", toJSON (sessionStoredLastEventIdKeyPrefixDocs value))], [("example", toJSON (sessionStoredLastEventIdKeyPrefixExample value))]]))

data SessionStoredCacheKeyPrefixExample = SessionStoredCacheKeyPrefixExample
  { sessionStoredCacheKeyPrefixExampleKbId :: Text,
    sessionStoredCacheKeyPrefixExampleDid :: Text,
    sessionStoredCacheKeyPrefixExampleQuery :: Text,
    sessionStoredCacheKeyPrefixExampleKey :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionStoredCacheKeyPrefixExample where parseJSON = withObject "SessionStoredCacheKeyPrefixExample" (\fields -> SessionStoredCacheKeyPrefixExample <$> (fields .: "kbId") <*> (fields .: "did") <*> (fields .: "query") <*> (fields .: "key") <* onlyMembers ["kbId", "did", "query", "key"] fields)

instance ToJSON SessionStoredCacheKeyPrefixExample where toJSON value = Object (KM.fromList (concat [[("kbId", toJSON (sessionStoredCacheKeyPrefixExampleKbId value))], [("did", toJSON (sessionStoredCacheKeyPrefixExampleDid value))], [("query", toJSON (sessionStoredCacheKeyPrefixExampleQuery value))], [("key", toJSON (sessionStoredCacheKeyPrefixExampleKey value))]]))

data SessionStoredCacheKeyPrefix = SessionStoredCacheKeyPrefix
  { sessionStoredCacheKeyPrefixPrefix :: Text,
    sessionStoredCacheKeyPrefixDocs :: Text,
    sessionStoredCacheKeyPrefixExample :: SessionStoredCacheKeyPrefixExample
  }
  deriving (Eq, Show)

instance FromJSON SessionStoredCacheKeyPrefix where parseJSON = withObject "SessionStoredCacheKeyPrefix" (\fields -> SessionStoredCacheKeyPrefix <$> (fields .: "prefix") <*> (fields .: "docs") <*> (fields .: "example") <* onlyMembers ["prefix", "docs", "example"] fields)

instance ToJSON SessionStoredCacheKeyPrefix where toJSON value = Object (KM.fromList (concat [[("prefix", toJSON (sessionStoredCacheKeyPrefixPrefix value))], [("docs", toJSON (sessionStoredCacheKeyPrefixDocs value))], [("example", toJSON (sessionStoredCacheKeyPrefixExample value))]]))

data SessionStoredWholeKey = SessionStoredWholeKey
  { sessionStoredWholeKeyKey :: Text,
    sessionStoredWholeKeyDocs :: Text
  }
  deriving (Eq, Show)

instance FromJSON SessionStoredWholeKey where parseJSON = withObject "SessionStoredWholeKey" (\fields -> SessionStoredWholeKey <$> (fields .: "key") <*> (fields .: "docs") <* onlyMembers ["key", "docs"] fields)

instance ToJSON SessionStoredWholeKey where toJSON value = Object (KM.fromList (concat [[("key", toJSON (sessionStoredWholeKeyKey value))], [("docs", toJSON (sessionStoredWholeKeyDocs value))]]))

data SessionStoredTable = SessionStoredTable
  { sessionStoredTableComment :: Text,
    sessionStoredTableKeys :: [SessionStoredKeysItem],
    sessionStoredTableSessionKeyPrefix :: SessionStoredSessionKeyPrefix,
    sessionStoredTableLastEventIdKeyPrefix :: SessionStoredLastEventIdKeyPrefix,
    sessionStoredTableCacheKeyPrefix :: SessionStoredCacheKeyPrefix,
    sessionStoredTableWholeKey :: SessionStoredWholeKey,
    sessionStoredTableStoredSession :: Value,
    sessionStoredTablePendingAuthorization :: Value,
    sessionStoredTableOpenResource :: Value,
    sessionStoredTableCacheDocument :: Value,
    sessionStoredTableLastEventIds :: Value
  }
  deriving (Eq, Show)

instance FromJSON SessionStoredTable where parseJSON = withObject "SessionStoredTable" (\fields -> SessionStoredTable <$> (fields .: "$comment") <*> (fields .: "keys") <*> (fields .: "sessionKeyPrefix") <*> (fields .: "lastEventIdKeyPrefix") <*> (fields .: "cacheKeyPrefix") <*> (fields .: "wholeKey") <*> (fields .: "storedSession") <*> (fields .: "pendingAuthorization") <*> (fields .: "openResource") <*> (fields .: "cacheDocument") <*> (fields .: "lastEventIds") <* onlyMembers ["$comment", "keys", "sessionKeyPrefix", "lastEventIdKeyPrefix", "cacheKeyPrefix", "wholeKey", "storedSession", "pendingAuthorization", "openResource", "cacheDocument", "lastEventIds"] fields)

instance ToJSON SessionStoredTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (sessionStoredTableComment value))], [("keys", toJSON (sessionStoredTableKeys value))], [("sessionKeyPrefix", toJSON (sessionStoredTableSessionKeyPrefix value))], [("lastEventIdKeyPrefix", toJSON (sessionStoredTableLastEventIdKeyPrefix value))], [("cacheKeyPrefix", toJSON (sessionStoredTableCacheKeyPrefix value))], [("wholeKey", toJSON (sessionStoredTableWholeKey value))], [("storedSession", toJSON (sessionStoredTableStoredSession value))], [("pendingAuthorization", toJSON (sessionStoredTablePendingAuthorization value))], [("openResource", toJSON (sessionStoredTableOpenResource value))], [("cacheDocument", toJSON (sessionStoredTableCacheDocument value))], [("lastEventIds", toJSON (sessionStoredTableLastEventIds value))]]))

data SignInStoreCasesSystem = SignInStoreCasesSystemMacos | SignInStoreCasesSystemWindows | SignInStoreCasesSystemOther deriving (Eq, Show)

instance FromJSON SignInStoreCasesSystem where parseJSON = \value -> if value == String "macos" then pure SignInStoreCasesSystemMacos else if value == String "windows" then pure SignInStoreCasesSystemWindows else if value == String "other" then pure SignInStoreCasesSystemOther else fail "unknown enumeration member"

instance ToJSON SignInStoreCasesSystem where
  toJSON SignInStoreCasesSystemMacos = String "macos"
  toJSON SignInStoreCasesSystemWindows = String "windows"
  toJSON SignInStoreCasesSystemOther = String "other"

signInStoreCasesSystemText :: SignInStoreCasesSystem -> Text
signInStoreCasesSystemText SignInStoreCasesSystemMacos = "macos"
signInStoreCasesSystemText SignInStoreCasesSystemWindows = "windows"
signInStoreCasesSystemText SignInStoreCasesSystemOther = "other"

data SignInStoreCasesCasesItem = SignInStoreCasesCasesItem
  { signInStoreCasesCasesItemWhy :: Text,
    signInStoreCasesCasesItemOs :: SignInStoreCasesSystem,
    signInStoreCasesCasesItemHome :: Maybe Text,
    signInStoreCasesCasesItemXdgStateHome :: Maybe Text,
    signInStoreCasesCasesItemLocalAppData :: Maybe Text,
    signInStoreCasesCasesItemDir :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreCasesCasesItem where parseJSON = withObject "SignInStoreCasesCasesItem" (\fields -> SignInStoreCasesCasesItem <$> (fields .: "why") <*> (fields .: "os") <*> (fields .: "home") <*> (fields .: "xdgStateHome") <*> optional fields "localAppData" <*> (fields .: "dir") <* onlyMembers ["why", "os", "home", "xdgStateHome", "localAppData", "dir"] fields)

instance ToJSON SignInStoreCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (signInStoreCasesCasesItemWhy value))], [("os", toJSON (signInStoreCasesCasesItemOs value))], [("home", toJSON (signInStoreCasesCasesItemHome value))], [("xdgStateHome", toJSON (signInStoreCasesCasesItemXdgStateHome value))], optionalPair "localAppData" (signInStoreCasesCasesItemLocalAppData value), [("dir", toJSON (signInStoreCasesCasesItemDir value))]]))

data SignInStoreCasesKept = SignInStoreCasesKept
  { signInStoreCasesKeptToken :: Text,
    signInStoreCasesKeptRefreshToken :: Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreCasesKept where parseJSON = withObject "SignInStoreCasesKept" (\fields -> SignInStoreCasesKept <$> (fields .: "token") <*> (fields .: "refreshToken") <* onlyMembers ["token", "refreshToken"] fields)

instance ToJSON SignInStoreCasesKept where toJSON value = Object (KM.fromList (concat [[("token", toJSON (signInStoreCasesKeptToken value))], [("refreshToken", toJSON (signInStoreCasesKeptRefreshToken value))]]))

data SignInStoreCasesWhen = SignInStoreCasesWhenBefore | SignInStoreCasesWhenDuring deriving (Eq, Show)

instance FromJSON SignInStoreCasesWhen where parseJSON = \value -> if value == String "before" then pure SignInStoreCasesWhenBefore else if value == String "during" then pure SignInStoreCasesWhenDuring else fail "unknown enumeration member"

instance ToJSON SignInStoreCasesWhen where
  toJSON SignInStoreCasesWhenBefore = String "before"
  toJSON SignInStoreCasesWhenDuring = String "during"

signInStoreCasesWhenText :: SignInStoreCasesWhen -> Text
signInStoreCasesWhenText SignInStoreCasesWhenBefore = "before"
signInStoreCasesWhenText SignInStoreCasesWhenDuring = "during"

data SignInStoreCasesDoes = SignInStoreCasesDoesRenews | SignInStoreCasesDoesSignsOut deriving (Eq, Show)

instance FromJSON SignInStoreCasesDoes where parseJSON = \value -> if value == String "renews" then pure SignInStoreCasesDoesRenews else if value == String "signs-out" then pure SignInStoreCasesDoesSignsOut else fail "unknown enumeration member"

instance ToJSON SignInStoreCasesDoes where
  toJSON SignInStoreCasesDoesRenews = String "renews"
  toJSON SignInStoreCasesDoesSignsOut = String "signs-out"

signInStoreCasesDoesText :: SignInStoreCasesDoes -> Text
signInStoreCasesDoesText SignInStoreCasesDoesRenews = "renews"
signInStoreCasesDoesText SignInStoreCasesDoesSignsOut = "signs-out"

data SignInStoreCasesMeanwhile = SignInStoreCasesMeanwhile
  { signInStoreCasesMeanwhileWhen :: SignInStoreCasesWhen,
    signInStoreCasesMeanwhileDoes :: SignInStoreCasesDoes,
    signInStoreCasesMeanwhileTheirs :: Maybe SignInStoreCasesKept
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreCasesMeanwhile where parseJSON = withObject "SignInStoreCasesMeanwhile" (\fields -> SignInStoreCasesMeanwhile <$> (fields .: "when") <*> (fields .: "does") <*> optional fields "theirs" <* onlyMembers ["when", "does", "theirs"] fields)

instance ToJSON SignInStoreCasesMeanwhile where toJSON value = Object (KM.fromList (concat [[("when", toJSON (signInStoreCasesMeanwhileWhen value))], [("does", toJSON (signInStoreCasesMeanwhileDoes value))], optionalPair "theirs" (signInStoreCasesMeanwhileTheirs value)]))

data SignInStoreCasesIssues = SignInStoreCasesIssues
  { signInStoreCasesIssuesToken :: Text,
    signInStoreCasesIssuesRefreshToken :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreCasesIssues where parseJSON = withObject "SignInStoreCasesIssues" (\fields -> SignInStoreCasesIssues <$> (fields .: "token") <*> optional fields "refreshToken" <* onlyMembers ["token", "refreshToken"] fields)

instance ToJSON SignInStoreCasesIssues where toJSON value = Object (KM.fromList (concat [[("token", toJSON (signInStoreCasesIssuesToken value))], optionalPair "refreshToken" (signInStoreCasesIssuesRefreshToken value)]))

data SignInStoreCasesRenewalsItem = SignInStoreCasesRenewalsItem
  { signInStoreCasesRenewalsItemWhy :: Text,
    signInStoreCasesRenewalsItemKept :: SignInStoreCasesKept,
    signInStoreCasesRenewalsItemHolding :: Maybe Text,
    signInStoreCasesRenewalsItemMeanwhile :: Maybe SignInStoreCasesMeanwhile,
    signInStoreCasesRenewalsItemExpired :: [Text],
    signInStoreCasesRenewalsItemIssues :: SignInStoreCasesIssues,
    signInStoreCasesRenewalsItemSpends :: Maybe Text,
    signInStoreCasesRenewalsItemLeaves :: Maybe SignInStoreCasesKept,
    signInStoreCasesRenewalsItemGives :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreCasesRenewalsItem where parseJSON = withObject "SignInStoreCasesRenewalsItem" (\fields -> SignInStoreCasesRenewalsItem <$> (fields .: "why") <*> (fields .: "kept") <*> (fields .: "holding") <*> (fields .: "meanwhile") <*> (fields .: "expired") <*> (fields .: "issues") <*> (fields .: "spends") <*> (fields .: "leaves") <*> (fields .: "gives") <* onlyMembers ["why", "kept", "holding", "meanwhile", "expired", "issues", "spends", "leaves", "gives"] fields)

instance ToJSON SignInStoreCasesRenewalsItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (signInStoreCasesRenewalsItemWhy value))], [("kept", toJSON (signInStoreCasesRenewalsItemKept value))], [("holding", toJSON (signInStoreCasesRenewalsItemHolding value))], [("meanwhile", toJSON (signInStoreCasesRenewalsItemMeanwhile value))], [("expired", toJSON (signInStoreCasesRenewalsItemExpired value))], [("issues", toJSON (signInStoreCasesRenewalsItemIssues value))], [("spends", toJSON (signInStoreCasesRenewalsItemSpends value))], [("leaves", toJSON (signInStoreCasesRenewalsItemLeaves value))], [("gives", toJSON (signInStoreCasesRenewalsItemGives value))]]))

data SignInStoreCasesLayoutItem = SignInStoreCasesLayoutItem
  { signInStoreCasesLayoutItemWhy :: Text,
    signInStoreCasesLayoutItemRead :: Text,
    signInStoreCasesLayoutItemWritten :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreCasesLayoutItem where parseJSON = withObject "SignInStoreCasesLayoutItem" (\fields -> SignInStoreCasesLayoutItem <$> (fields .: "why") <*> (fields .: "read") <*> (fields .: "written") <* onlyMembers ["why", "read", "written"] fields)

instance ToJSON SignInStoreCasesLayoutItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (signInStoreCasesLayoutItemWhy value))], [("read", toJSON (signInStoreCasesLayoutItemRead value))], [("written", toJSON (signInStoreCasesLayoutItemWritten value))]]))

data SignInStoreCasesTable = SignInStoreCasesTable
  { signInStoreCasesTableComment :: Text,
    signInStoreCasesTableCases :: [SignInStoreCasesCasesItem],
    signInStoreCasesTableRenewals :: [SignInStoreCasesRenewalsItem],
    signInStoreCasesTableLayout :: [SignInStoreCasesLayoutItem]
  }
  deriving (Eq, Show)

instance FromJSON SignInStoreCasesTable where parseJSON = withObject "SignInStoreCasesTable" (\fields -> SignInStoreCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <*> (fields .: "renewals") <*> (fields .: "layout") <* onlyMembers ["$comment", "cases", "renewals", "layout"] fields)

instance ToJSON SignInStoreCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (signInStoreCasesTableComment value))], [("cases", toJSON (signInStoreCasesTableCases value))], [("renewals", toJSON (signInStoreCasesTableRenewals value))], [("layout", toJSON (signInStoreCasesTableLayout value))]]))

data SmelterExtractionCasesHeldBeside = SmelterExtractionCasesHeldBeside
  { smelterExtractionCasesHeldBesideEncrypted :: Text,
    smelterExtractionCasesHeldBesideLegibleScan :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesHeldBeside where parseJSON = withObject "SmelterExtractionCasesHeldBeside" (\fields -> SmelterExtractionCasesHeldBeside <$> (fields .: "encrypted") <*> (fields .: "legibleScan") <* onlyMembers ["encrypted", "legibleScan"] fields)

instance ToJSON SmelterExtractionCasesHeldBeside where toJSON value = Object (KM.fromList (concat [[("encrypted", toJSON (smelterExtractionCasesHeldBesideEncrypted value))], [("legibleScan", toJSON (smelterExtractionCasesHeldBesideLegibleScan value))]]))

data SmelterExtractionCasesPdfClass = SmelterExtractionCasesPdfClassA | SmelterExtractionCasesPdfClassB | SmelterExtractionCasesPdfClassC | SmelterExtractionCasesPdfClassD | SmelterExtractionCasesPdfClassE deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesPdfClass where parseJSON = \value -> if value == String "A" then pure SmelterExtractionCasesPdfClassA else if value == String "B" then pure SmelterExtractionCasesPdfClassB else if value == String "C" then pure SmelterExtractionCasesPdfClassC else if value == String "D" then pure SmelterExtractionCasesPdfClassD else if value == String "E" then pure SmelterExtractionCasesPdfClassE else fail "unknown enumeration member"

instance ToJSON SmelterExtractionCasesPdfClass where
  toJSON SmelterExtractionCasesPdfClassA = String "A"
  toJSON SmelterExtractionCasesPdfClassB = String "B"
  toJSON SmelterExtractionCasesPdfClassC = String "C"
  toJSON SmelterExtractionCasesPdfClassD = String "D"
  toJSON SmelterExtractionCasesPdfClassE = String "E"

smelterExtractionCasesPdfClassText :: SmelterExtractionCasesPdfClass -> Text
smelterExtractionCasesPdfClassText SmelterExtractionCasesPdfClassA = "A"
smelterExtractionCasesPdfClassText SmelterExtractionCasesPdfClassB = "B"
smelterExtractionCasesPdfClassText SmelterExtractionCasesPdfClassC = "C"
smelterExtractionCasesPdfClassText SmelterExtractionCasesPdfClassD = "D"
smelterExtractionCasesPdfClassText SmelterExtractionCasesPdfClassE = "E"

data SmelterExtractionCasesExtractionMethod = SmelterExtractionCasesExtractionMethodTextPassthrough | SmelterExtractionCasesExtractionMethodPdfTextLayer | SmelterExtractionCasesExtractionMethodTable | SmelterExtractionCasesExtractionMethodForm | SmelterExtractionCasesExtractionMethodOcr deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesExtractionMethod where parseJSON = \value -> if value == String "text-passthrough" then pure SmelterExtractionCasesExtractionMethodTextPassthrough else if value == String "pdf-text-layer" then pure SmelterExtractionCasesExtractionMethodPdfTextLayer else if value == String "table" then pure SmelterExtractionCasesExtractionMethodTable else if value == String "form" then pure SmelterExtractionCasesExtractionMethodForm else if value == String "ocr" then pure SmelterExtractionCasesExtractionMethodOcr else fail "unknown enumeration member"

instance ToJSON SmelterExtractionCasesExtractionMethod where
  toJSON SmelterExtractionCasesExtractionMethodTextPassthrough = String "text-passthrough"
  toJSON SmelterExtractionCasesExtractionMethodPdfTextLayer = String "pdf-text-layer"
  toJSON SmelterExtractionCasesExtractionMethodTable = String "table"
  toJSON SmelterExtractionCasesExtractionMethodForm = String "form"
  toJSON SmelterExtractionCasesExtractionMethodOcr = String "ocr"

smelterExtractionCasesExtractionMethodText :: SmelterExtractionCasesExtractionMethod -> Text
smelterExtractionCasesExtractionMethodText SmelterExtractionCasesExtractionMethodTextPassthrough = "text-passthrough"
smelterExtractionCasesExtractionMethodText SmelterExtractionCasesExtractionMethodPdfTextLayer = "pdf-text-layer"
smelterExtractionCasesExtractionMethodText SmelterExtractionCasesExtractionMethodTable = "table"
smelterExtractionCasesExtractionMethodText SmelterExtractionCasesExtractionMethodForm = "form"
smelterExtractionCasesExtractionMethodText SmelterExtractionCasesExtractionMethodOcr = "ocr"

data SmelterExtractionCasesRead = SmelterExtractionCasesRead
  { smelterExtractionCasesReadWhy :: Text,
    smelterExtractionCasesReadFixture :: Text,
    smelterExtractionCasesReadPdfClass :: SmelterExtractionCasesPdfClass,
    smelterExtractionCasesReadMethod :: SmelterExtractionCasesExtractionMethod,
    smelterExtractionCasesReadPagesWithItems :: Integer,
    smelterExtractionCasesReadWords :: [Text],
    smelterExtractionCasesReadOnPage :: Maybe (KM.KeyMap Integer),
    smelterExtractionCasesReadAbsent :: Maybe [Text],
    smelterExtractionCasesReadRows :: Maybe [[Text]],
    smelterExtractionCasesReadUnreadPages :: Maybe [Integer]
  }
  deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesRead where parseJSON = withObject "SmelterExtractionCasesRead" (\fields -> SmelterExtractionCasesRead <$> (fields .: "why") <*> (fields .: "fixture") <*> (fields .: "pdfClass") <*> (fields .: "method") <*> (fields .: "pagesWithItems") <*> (fields .: "words") <*> optional fields "onPage" <*> optional fields "absent" <*> optional fields "rows" <*> optional fields "unreadPages" <* onlyMembers ["why", "fixture", "pdfClass", "method", "pagesWithItems", "words", "onPage", "absent", "rows", "unreadPages"] fields)

instance ToJSON SmelterExtractionCasesRead where toJSON value = Object (KM.fromList (concat [[("why", toJSON (smelterExtractionCasesReadWhy value))], [("fixture", toJSON (smelterExtractionCasesReadFixture value))], [("pdfClass", toJSON (smelterExtractionCasesReadPdfClass value))], [("method", toJSON (smelterExtractionCasesReadMethod value))], [("pagesWithItems", toJSON (smelterExtractionCasesReadPagesWithItems value))], [("words", toJSON (smelterExtractionCasesReadWords value))], optionalPair "onPage" (smelterExtractionCasesReadOnPage value), optionalPair "absent" (smelterExtractionCasesReadAbsent value), optionalPair "rows" (smelterExtractionCasesReadRows value), optionalPair "unreadPages" (smelterExtractionCasesReadUnreadPages value)]))

data SmelterExtractionCasesExtractionDeclinedReason = SmelterExtractionCasesExtractionDeclinedReasonNoTextLayer | SmelterExtractionCasesExtractionDeclinedReasonEncrypted | SmelterExtractionCasesExtractionDeclinedReasonCorrupt | SmelterExtractionCasesExtractionDeclinedReasonTooLarge deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesExtractionDeclinedReason where parseJSON = \value -> if value == String "no-text-layer" then pure SmelterExtractionCasesExtractionDeclinedReasonNoTextLayer else if value == String "encrypted" then pure SmelterExtractionCasesExtractionDeclinedReasonEncrypted else if value == String "corrupt" then pure SmelterExtractionCasesExtractionDeclinedReasonCorrupt else if value == String "too-large" then pure SmelterExtractionCasesExtractionDeclinedReasonTooLarge else fail "unknown enumeration member"

instance ToJSON SmelterExtractionCasesExtractionDeclinedReason where
  toJSON SmelterExtractionCasesExtractionDeclinedReasonNoTextLayer = String "no-text-layer"
  toJSON SmelterExtractionCasesExtractionDeclinedReasonEncrypted = String "encrypted"
  toJSON SmelterExtractionCasesExtractionDeclinedReasonCorrupt = String "corrupt"
  toJSON SmelterExtractionCasesExtractionDeclinedReasonTooLarge = String "too-large"

smelterExtractionCasesExtractionDeclinedReasonText :: SmelterExtractionCasesExtractionDeclinedReason -> Text
smelterExtractionCasesExtractionDeclinedReasonText SmelterExtractionCasesExtractionDeclinedReasonNoTextLayer = "no-text-layer"
smelterExtractionCasesExtractionDeclinedReasonText SmelterExtractionCasesExtractionDeclinedReasonEncrypted = "encrypted"
smelterExtractionCasesExtractionDeclinedReasonText SmelterExtractionCasesExtractionDeclinedReasonCorrupt = "corrupt"
smelterExtractionCasesExtractionDeclinedReasonText SmelterExtractionCasesExtractionDeclinedReasonTooLarge = "too-large"

data SmelterExtractionCasesFileDeclined = SmelterExtractionCasesFileDeclined
  { smelterExtractionCasesFileDeclinedWhy :: Text,
    smelterExtractionCasesFileDeclinedFixture :: Text,
    smelterExtractionCasesFileDeclinedDeclined :: SmelterExtractionCasesExtractionDeclinedReason
  }
  deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesFileDeclined where parseJSON = withObject "SmelterExtractionCasesFileDeclined" (\fields -> SmelterExtractionCasesFileDeclined <$> (fields .: "why") <*> (fields .: "fixture") <*> (fields .: "declined") <* onlyMembers ["why", "fixture", "declined"] fields)

instance ToJSON SmelterExtractionCasesFileDeclined where toJSON value = Object (KM.fromList (concat [[("why", toJSON (smelterExtractionCasesFileDeclinedWhy value))], [("fixture", toJSON (smelterExtractionCasesFileDeclinedFixture value))], [("declined", toJSON (smelterExtractionCasesFileDeclinedDeclined value))]]))

data SmelterExtractionCasesUtf8 = SmelterExtractionCasesUtf8
  { smelterExtractionCasesUtf8Utf8 :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesUtf8 where parseJSON = withObject "SmelterExtractionCasesUtf8" (\fields -> SmelterExtractionCasesUtf8 <$> (fields .: "utf8") <* onlyMembers ["utf8"] fields)

instance ToJSON SmelterExtractionCasesUtf8 where toJSON value = Object (KM.fromList (concat [[("utf8", toJSON (smelterExtractionCasesUtf8Utf8 value))]]))

data SmelterExtractionCasesLength = SmelterExtractionCasesLength
  { smelterExtractionCasesLengthLength :: Integer
  }
  deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesLength where parseJSON = withObject "SmelterExtractionCasesLength" (\fields -> SmelterExtractionCasesLength <$> (fields .: "length") <* onlyMembers ["length"] fields)

instance ToJSON SmelterExtractionCasesLength where toJSON value = Object (KM.fromList (concat [[("length", toJSON (smelterExtractionCasesLengthLength value))]]))

data SmelterExtractionCasesBytes = SmelterExtractionCasesBytesUtf8 SmelterExtractionCasesUtf8 | SmelterExtractionCasesBytesLength SmelterExtractionCasesLength deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesBytes where parseJSON = \value -> readMember "SmelterExtractionCasesBytes" [([Signature {signatureKind = ObjectKind, signatureRequired = ["utf8"], signatureAllowed = Just ["utf8"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], SmelterExtractionCasesBytesUtf8 <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["length"], signatureAllowed = Just ["length"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], SmelterExtractionCasesBytesLength <$> parseJSON value)] value

instance ToJSON SmelterExtractionCasesBytes where
  toJSON (SmelterExtractionCasesBytesUtf8 value) = toJSON value
  toJSON (SmelterExtractionCasesBytesLength value) = toJSON value

data SmelterExtractionCasesBytesDeclined = SmelterExtractionCasesBytesDeclined
  { smelterExtractionCasesBytesDeclinedWhy :: Text,
    smelterExtractionCasesBytesDeclinedBytes :: SmelterExtractionCasesBytes,
    smelterExtractionCasesBytesDeclinedDeclined :: SmelterExtractionCasesExtractionDeclinedReason
  }
  deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesBytesDeclined where parseJSON = withObject "SmelterExtractionCasesBytesDeclined" (\fields -> SmelterExtractionCasesBytesDeclined <$> (fields .: "why") <*> (fields .: "bytes") <*> (fields .: "declined") <* onlyMembers ["why", "bytes", "declined"] fields)

instance ToJSON SmelterExtractionCasesBytesDeclined where toJSON value = Object (KM.fromList (concat [[("why", toJSON (smelterExtractionCasesBytesDeclinedWhy value))], [("bytes", toJSON (smelterExtractionCasesBytesDeclinedBytes value))], [("declined", toJSON (smelterExtractionCasesBytesDeclinedDeclined value))]]))

data SmelterExtractionCasesCasesItem = SmelterExtractionCasesCasesItemRead SmelterExtractionCasesRead | SmelterExtractionCasesCasesItemFileDeclined SmelterExtractionCasesFileDeclined | SmelterExtractionCasesCasesItemBytesDeclined SmelterExtractionCasesBytesDeclined deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesCasesItem where parseJSON = \value -> readMember "SmelterExtractionCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "fixture", "pdfClass", "method", "pagesWithItems", "words"], signatureAllowed = Just ["why", "fixture", "pdfClass", "method", "pagesWithItems", "words", "onPage", "absent", "rows", "unreadPages"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], SmelterExtractionCasesCasesItemRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "fixture", "declined"], signatureAllowed = Just ["why", "fixture", "declined"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], SmelterExtractionCasesCasesItemFileDeclined <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "bytes", "declined"], signatureAllowed = Just ["why", "bytes", "declined"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], SmelterExtractionCasesCasesItemBytesDeclined <$> parseJSON value)] value

instance ToJSON SmelterExtractionCasesCasesItem where
  toJSON (SmelterExtractionCasesCasesItemRead value) = toJSON value
  toJSON (SmelterExtractionCasesCasesItemFileDeclined value) = toJSON value
  toJSON (SmelterExtractionCasesCasesItemBytesDeclined value) = toJSON value

data SmelterExtractionCasesTable = SmelterExtractionCasesTable
  { smelterExtractionCasesTableComment :: Text,
    smelterExtractionCasesTableFixtures :: Text,
    smelterExtractionCasesTableHeldBeside :: SmelterExtractionCasesHeldBeside,
    smelterExtractionCasesTableLargestPdfBytes :: Integer,
    smelterExtractionCasesTableCases :: [SmelterExtractionCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON SmelterExtractionCasesTable where parseJSON = withObject "SmelterExtractionCasesTable" (\fields -> SmelterExtractionCasesTable <$> (fields .: "$comment") <*> (fields .: "fixtures") <*> (fields .: "heldBeside") <*> (fields .: "largestPdfBytes") <*> (fields .: "cases") <* onlyMembers ["$comment", "fixtures", "heldBeside", "largestPdfBytes", "cases"] fields)

instance ToJSON SmelterExtractionCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (smelterExtractionCasesTableComment value))], [("fixtures", toJSON (smelterExtractionCasesTableFixtures value))], [("heldBeside", toJSON (smelterExtractionCasesTableHeldBeside value))], [("largestPdfBytes", toJSON (smelterExtractionCasesTableLargestPdfBytes value))], [("cases", toJSON (smelterExtractionCasesTableCases value))]]))

data SmelterReconcileCasesResourcesItem = SmelterReconcileCasesResourcesItem
  { smelterReconcileCasesResourcesItemId :: Text,
    smelterReconcileCasesResourcesItemChecksum :: Maybe Text,
    smelterReconcileCasesResourcesItemMediaType :: Maybe Text,
    smelterReconcileCasesResourcesItemEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesResourcesItem where parseJSON = withObject "SmelterReconcileCasesResourcesItem" (\fields -> SmelterReconcileCasesResourcesItem <$> (fields .: "id") <*> optional fields "checksum" <*> optional fields "mediaType" <*> (fields .: "entityTypes") <* onlyMembers ["id", "checksum", "mediaType", "entityTypes"] fields)

instance ToJSON SmelterReconcileCasesResourcesItem where toJSON value = Object (KM.fromList (concat [[("id", toJSON (smelterReconcileCasesResourcesItemId value))], optionalPair "checksum" (smelterReconcileCasesResourcesItemChecksum value), optionalPair "mediaType" (smelterReconcileCasesResourcesItemMediaType value), [("entityTypes", toJSON (smelterReconcileCasesResourcesItemEntityTypes value))]]))

data SmelterReconcileCasesDeclinedItem = SmelterReconcileCasesDeclinedItem
  { smelterReconcileCasesDeclinedItemId :: Text,
    smelterReconcileCasesDeclinedItemChecksum :: Text,
    smelterReconcileCasesDeclinedItemMediaType :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesDeclinedItem where parseJSON = withObject "SmelterReconcileCasesDeclinedItem" (\fields -> SmelterReconcileCasesDeclinedItem <$> (fields .: "id") <*> (fields .: "checksum") <*> (fields .: "mediaType") <* onlyMembers ["id", "checksum", "mediaType"] fields)

instance ToJSON SmelterReconcileCasesDeclinedItem where toJSON value = Object (KM.fromList (concat [[("id", toJSON (smelterReconcileCasesDeclinedItemId value))], [("checksum", toJSON (smelterReconcileCasesDeclinedItemChecksum value))], [("mediaType", toJSON (smelterReconcileCasesDeclinedItemMediaType value))]]))

data SmelterReconcileCasesAnnotationsItem = SmelterReconcileCasesAnnotationsItem
  { smelterReconcileCasesAnnotationsItemId :: Text,
    smelterReconcileCasesAnnotationsItemEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesAnnotationsItem where parseJSON = withObject "SmelterReconcileCasesAnnotationsItem" (\fields -> SmelterReconcileCasesAnnotationsItem <$> (fields .: "id") <*> (fields .: "entityTypes") <* onlyMembers ["id", "entityTypes"] fields)

instance ToJSON SmelterReconcileCasesAnnotationsItem where toJSON value = Object (KM.fromList (concat [[("id", toJSON (smelterReconcileCasesAnnotationsItemId value))], [("entityTypes", toJSON (smelterReconcileCasesAnnotationsItemEntityTypes value))]]))

data SmelterReconcileCasesIndex = SmelterReconcileCasesIndex
  { smelterReconcileCasesIndexResources :: [SmelterReconcileCasesResourcesItem],
    smelterReconcileCasesIndexDeclined :: [SmelterReconcileCasesDeclinedItem],
    smelterReconcileCasesIndexAnnotations :: [SmelterReconcileCasesAnnotationsItem]
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesIndex where parseJSON = withObject "SmelterReconcileCasesIndex" (\fields -> SmelterReconcileCasesIndex <$> (fields .: "resources") <*> (fields .: "declined") <*> (fields .: "annotations") <* onlyMembers ["resources", "declined", "annotations"] fields)

instance ToJSON SmelterReconcileCasesIndex where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (smelterReconcileCasesIndexResources value))], [("declined", toJSON (smelterReconcileCasesIndexDeclined value))], [("annotations", toJSON (smelterReconcileCasesIndexAnnotations value))]]))

data SmelterReconcileCasesItemAnnotationsItem = SmelterReconcileCasesItemAnnotationsItem
  { smelterReconcileCasesItemAnnotationsItemId :: Text,
    smelterReconcileCasesItemAnnotationsItemQuote :: Text,
    smelterReconcileCasesItemAnnotationsItemEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesItemAnnotationsItem where parseJSON = withObject "SmelterReconcileCasesItemAnnotationsItem" (\fields -> SmelterReconcileCasesItemAnnotationsItem <$> (fields .: "id") <*> (fields .: "quote") <*> (fields .: "entityTypes") <* onlyMembers ["id", "quote", "entityTypes"] fields)

instance ToJSON SmelterReconcileCasesItemAnnotationsItem where toJSON value = Object (KM.fromList (concat [[("id", toJSON (smelterReconcileCasesItemAnnotationsItemId value))], [("quote", toJSON (smelterReconcileCasesItemAnnotationsItemQuote value))], [("entityTypes", toJSON (smelterReconcileCasesItemAnnotationsItemEntityTypes value))]]))

data SmelterReconcileCasesCatalogItem = SmelterReconcileCasesCatalogItem
  { smelterReconcileCasesCatalogItemId :: Text,
    smelterReconcileCasesCatalogItemMediaType :: Maybe Text,
    smelterReconcileCasesCatalogItemChecksum :: Maybe Text,
    smelterReconcileCasesCatalogItemEntityTypes :: [Text],
    smelterReconcileCasesCatalogItemAnnotations :: [SmelterReconcileCasesItemAnnotationsItem]
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesCatalogItem where parseJSON = withObject "SmelterReconcileCasesCatalogItem" (\fields -> SmelterReconcileCasesCatalogItem <$> (fields .: "id") <*> optional fields "mediaType" <*> optional fields "checksum" <*> (fields .: "entityTypes") <*> (fields .: "annotations") <* onlyMembers ["id", "mediaType", "checksum", "entityTypes", "annotations"] fields)

instance ToJSON SmelterReconcileCasesCatalogItem where toJSON value = Object (KM.fromList (concat [[("id", toJSON (smelterReconcileCasesCatalogItemId value))], optionalPair "mediaType" (smelterReconcileCasesCatalogItemMediaType value), optionalPair "checksum" (smelterReconcileCasesCatalogItemChecksum value), [("entityTypes", toJSON (smelterReconcileCasesCatalogItemEntityTypes value))], [("annotations", toJSON (smelterReconcileCasesCatalogItemAnnotations value))]]))

data SmelterReconcileCasesEmbed = SmelterReconcileCasesEmbed
  { smelterReconcileCasesEmbedResource :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesEmbed where parseJSON = withObject "SmelterReconcileCasesEmbed" (\fields -> SmelterReconcileCasesEmbed <$> (fields .: "resource") <* constant fields "kind" (String "embed") <* onlyMembers ["kind", "resource"] fields)

instance ToJSON SmelterReconcileCasesEmbed where toJSON value = Object (KM.fromList (concat [[("kind", String "embed")], [("resource", toJSON (smelterReconcileCasesEmbedResource value))]]))

smelterReconcileCasesEmbedKind :: SmelterReconcileCasesEmbed -> Text
smelterReconcileCasesEmbedKind _ = "embed"

data SmelterReconcileCasesRestamp = SmelterReconcileCasesRestamp
  { smelterReconcileCasesRestampResource :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesRestamp where parseJSON = withObject "SmelterReconcileCasesRestamp" (\fields -> SmelterReconcileCasesRestamp <$> (fields .: "resource") <* constant fields "kind" (String "restamp") <* onlyMembers ["kind", "resource"] fields)

instance ToJSON SmelterReconcileCasesRestamp where toJSON value = Object (KM.fromList (concat [[("kind", String "restamp")], [("resource", toJSON (smelterReconcileCasesRestampResource value))]]))

smelterReconcileCasesRestampKind :: SmelterReconcileCasesRestamp -> Text
smelterReconcileCasesRestampKind _ = "restamp"

data SmelterReconcileCasesReanchor = SmelterReconcileCasesReanchor
  { smelterReconcileCasesReanchorResource :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesReanchor where parseJSON = withObject "SmelterReconcileCasesReanchor" (\fields -> SmelterReconcileCasesReanchor <$> (fields .: "resource") <* constant fields "kind" (String "reanchor") <* onlyMembers ["kind", "resource"] fields)

instance ToJSON SmelterReconcileCasesReanchor where toJSON value = Object (KM.fromList (concat [[("kind", String "reanchor")], [("resource", toJSON (smelterReconcileCasesReanchorResource value))]]))

smelterReconcileCasesReanchorKind :: SmelterReconcileCasesReanchor -> Text
smelterReconcileCasesReanchorKind _ = "reanchor"

data SmelterReconcileCasesPurge = SmelterReconcileCasesPurge
  { smelterReconcileCasesPurgeResource :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesPurge where parseJSON = withObject "SmelterReconcileCasesPurge" (\fields -> SmelterReconcileCasesPurge <$> (fields .: "resource") <* constant fields "kind" (String "purge") <* onlyMembers ["kind", "resource"] fields)

instance ToJSON SmelterReconcileCasesPurge where toJSON value = Object (KM.fromList (concat [[("kind", String "purge")], [("resource", toJSON (smelterReconcileCasesPurgeResource value))]]))

smelterReconcileCasesPurgeKind :: SmelterReconcileCasesPurge -> Text
smelterReconcileCasesPurgeKind _ = "purge"

data SmelterReconcileCasesEmbedAnnotation = SmelterReconcileCasesEmbedAnnotation
  { smelterReconcileCasesEmbedAnnotationAnnotation :: Text,
    smelterReconcileCasesEmbedAnnotationResource :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesEmbedAnnotation where parseJSON = withObject "SmelterReconcileCasesEmbedAnnotation" (\fields -> SmelterReconcileCasesEmbedAnnotation <$> (fields .: "annotation") <*> (fields .: "resource") <* constant fields "kind" (String "embed-annotation") <* onlyMembers ["kind", "annotation", "resource"] fields)

instance ToJSON SmelterReconcileCasesEmbedAnnotation where toJSON value = Object (KM.fromList (concat [[("kind", String "embed-annotation")], [("annotation", toJSON (smelterReconcileCasesEmbedAnnotationAnnotation value))], [("resource", toJSON (smelterReconcileCasesEmbedAnnotationResource value))]]))

smelterReconcileCasesEmbedAnnotationKind :: SmelterReconcileCasesEmbedAnnotation -> Text
smelterReconcileCasesEmbedAnnotationKind _ = "embed-annotation"

data SmelterReconcileCasesPurgeAnnotation = SmelterReconcileCasesPurgeAnnotation
  { smelterReconcileCasesPurgeAnnotationAnnotation :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesPurgeAnnotation where parseJSON = withObject "SmelterReconcileCasesPurgeAnnotation" (\fields -> SmelterReconcileCasesPurgeAnnotation <$> (fields .: "annotation") <* constant fields "kind" (String "purge-annotation") <* onlyMembers ["kind", "annotation"] fields)

instance ToJSON SmelterReconcileCasesPurgeAnnotation where toJSON value = Object (KM.fromList (concat [[("kind", String "purge-annotation")], [("annotation", toJSON (smelterReconcileCasesPurgeAnnotationAnnotation value))]]))

smelterReconcileCasesPurgeAnnotationKind :: SmelterReconcileCasesPurgeAnnotation -> Text
smelterReconcileCasesPurgeAnnotationKind _ = "purge-annotation"

data SmelterReconcileCasesRestampAnnotation = SmelterReconcileCasesRestampAnnotation
  { smelterReconcileCasesRestampAnnotationAnnotation :: Text,
    smelterReconcileCasesRestampAnnotationResource :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesRestampAnnotation where parseJSON = withObject "SmelterReconcileCasesRestampAnnotation" (\fields -> SmelterReconcileCasesRestampAnnotation <$> (fields .: "annotation") <*> (fields .: "resource") <* constant fields "kind" (String "restamp-annotation") <* onlyMembers ["kind", "annotation", "resource"] fields)

instance ToJSON SmelterReconcileCasesRestampAnnotation where toJSON value = Object (KM.fromList (concat [[("kind", String "restamp-annotation")], [("annotation", toJSON (smelterReconcileCasesRestampAnnotationAnnotation value))], [("resource", toJSON (smelterReconcileCasesRestampAnnotationResource value))]]))

smelterReconcileCasesRestampAnnotationKind :: SmelterReconcileCasesRestampAnnotation -> Text
smelterReconcileCasesRestampAnnotationKind _ = "restamp-annotation"

data SmelterReconcileCasesWorkItem = SmelterReconcileCasesWorkItemEmbed SmelterReconcileCasesEmbed | SmelterReconcileCasesWorkItemRestamp SmelterReconcileCasesRestamp | SmelterReconcileCasesWorkItemReanchor SmelterReconcileCasesReanchor | SmelterReconcileCasesWorkItemPurge SmelterReconcileCasesPurge | SmelterReconcileCasesWorkItemEmbedAnnotation SmelterReconcileCasesEmbedAnnotation | SmelterReconcileCasesWorkItemPurgeAnnotation SmelterReconcileCasesPurgeAnnotation | SmelterReconcileCasesWorkItemRestampAnnotation SmelterReconcileCasesRestampAnnotation deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesWorkItem where parseJSON = \value -> readMember "SmelterReconcileCasesWorkItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "resource"], signatureAllowed = Just ["kind", "resource"], signatureFixed = [("kind", [String "embed"])], signatureShape = Nothing, signatureValues = Nothing}], SmelterReconcileCasesWorkItemEmbed <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "resource"], signatureAllowed = Just ["kind", "resource"], signatureFixed = [("kind", [String "restamp"])], signatureShape = Nothing, signatureValues = Nothing}], SmelterReconcileCasesWorkItemRestamp <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "resource"], signatureAllowed = Just ["kind", "resource"], signatureFixed = [("kind", [String "reanchor"])], signatureShape = Nothing, signatureValues = Nothing}], SmelterReconcileCasesWorkItemReanchor <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "resource"], signatureAllowed = Just ["kind", "resource"], signatureFixed = [("kind", [String "purge"])], signatureShape = Nothing, signatureValues = Nothing}], SmelterReconcileCasesWorkItemPurge <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "annotation", "resource"], signatureAllowed = Just ["kind", "annotation", "resource"], signatureFixed = [("kind", [String "embed-annotation"])], signatureShape = Nothing, signatureValues = Nothing}], SmelterReconcileCasesWorkItemEmbedAnnotation <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "annotation"], signatureAllowed = Just ["kind", "annotation"], signatureFixed = [("kind", [String "purge-annotation"])], signatureShape = Nothing, signatureValues = Nothing}], SmelterReconcileCasesWorkItemPurgeAnnotation <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "annotation", "resource"], signatureAllowed = Just ["kind", "annotation", "resource"], signatureFixed = [("kind", [String "restamp-annotation"])], signatureShape = Nothing, signatureValues = Nothing}], SmelterReconcileCasesWorkItemRestampAnnotation <$> parseJSON value)] value

instance ToJSON SmelterReconcileCasesWorkItem where
  toJSON (SmelterReconcileCasesWorkItemEmbed value) = toJSON value
  toJSON (SmelterReconcileCasesWorkItemRestamp value) = toJSON value
  toJSON (SmelterReconcileCasesWorkItemReanchor value) = toJSON value
  toJSON (SmelterReconcileCasesWorkItemPurge value) = toJSON value
  toJSON (SmelterReconcileCasesWorkItemEmbedAnnotation value) = toJSON value
  toJSON (SmelterReconcileCasesWorkItemPurgeAnnotation value) = toJSON value
  toJSON (SmelterReconcileCasesWorkItemRestampAnnotation value) = toJSON value

data SmelterReconcileCasesCasesItem = SmelterReconcileCasesCasesItem
  { smelterReconcileCasesCasesItemWhy :: Text,
    smelterReconcileCasesCasesItemIndex :: SmelterReconcileCasesIndex,
    smelterReconcileCasesCasesItemAnchored :: [Text],
    smelterReconcileCasesCasesItemCatalog :: [SmelterReconcileCasesCatalogItem],
    smelterReconcileCasesCasesItemWork :: [SmelterReconcileCasesWorkItem]
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesCasesItem where parseJSON = withObject "SmelterReconcileCasesCasesItem" (\fields -> SmelterReconcileCasesCasesItem <$> (fields .: "why") <*> (fields .: "index") <*> (fields .: "anchored") <*> (fields .: "catalog") <*> (fields .: "work") <* onlyMembers ["why", "index", "anchored", "catalog", "work"] fields)

instance ToJSON SmelterReconcileCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (smelterReconcileCasesCasesItemWhy value))], [("index", toJSON (smelterReconcileCasesCasesItemIndex value))], [("anchored", toJSON (smelterReconcileCasesCasesItemAnchored value))], [("catalog", toJSON (smelterReconcileCasesCasesItemCatalog value))], [("work", toJSON (smelterReconcileCasesCasesItemWork value))]]))

data SmelterReconcileCasesTable = SmelterReconcileCasesTable
  { smelterReconcileCasesTableComment :: Text,
    smelterReconcileCasesTableCases :: [SmelterReconcileCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON SmelterReconcileCasesTable where parseJSON = withObject "SmelterReconcileCasesTable" (\fields -> SmelterReconcileCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON SmelterReconcileCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (smelterReconcileCasesTableComment value))], [("cases", toJSON (smelterReconcileCasesTableCases value))]]))

data StackCasesSchema = StackCasesSchemaBrowser | StackCasesSchemaInference | StackCasesSchemaIssuer | StackCasesSchemaKnowledgeIndex | StackCasesSchemaProjectConfig | StackCasesSchemaStackKnowledgeBase | StackCasesSchemaVectorStore | StackCasesSchemaWorkerPool deriving (Eq, Show)

instance FromJSON StackCasesSchema where parseJSON = \value -> if value == String "Browser" then pure StackCasesSchemaBrowser else if value == String "Inference" then pure StackCasesSchemaInference else if value == String "Issuer" then pure StackCasesSchemaIssuer else if value == String "KnowledgeIndex" then pure StackCasesSchemaKnowledgeIndex else if value == String "ProjectConfig" then pure StackCasesSchemaProjectConfig else if value == String "StackKnowledgeBase" then pure StackCasesSchemaStackKnowledgeBase else if value == String "VectorStore" then pure StackCasesSchemaVectorStore else if value == String "WorkerPool" then pure StackCasesSchemaWorkerPool else fail "unknown enumeration member"

instance ToJSON StackCasesSchema where
  toJSON StackCasesSchemaBrowser = String "Browser"
  toJSON StackCasesSchemaInference = String "Inference"
  toJSON StackCasesSchemaIssuer = String "Issuer"
  toJSON StackCasesSchemaKnowledgeIndex = String "KnowledgeIndex"
  toJSON StackCasesSchemaProjectConfig = String "ProjectConfig"
  toJSON StackCasesSchemaStackKnowledgeBase = String "StackKnowledgeBase"
  toJSON StackCasesSchemaVectorStore = String "VectorStore"
  toJSON StackCasesSchemaWorkerPool = String "WorkerPool"

stackCasesSchemaText :: StackCasesSchema -> Text
stackCasesSchemaText StackCasesSchemaBrowser = "Browser"
stackCasesSchemaText StackCasesSchemaInference = "Inference"
stackCasesSchemaText StackCasesSchemaIssuer = "Issuer"
stackCasesSchemaText StackCasesSchemaKnowledgeIndex = "KnowledgeIndex"
stackCasesSchemaText StackCasesSchemaProjectConfig = "ProjectConfig"
stackCasesSchemaText StackCasesSchemaStackKnowledgeBase = "StackKnowledgeBase"
stackCasesSchemaText StackCasesSchemaVectorStore = "VectorStore"
stackCasesSchemaText StackCasesSchemaWorkerPool = "WorkerPool"

data StackCasesPatchAccepted = StackCasesPatchAccepted
  { stackCasesPatchAcceptedWhy :: Text,
    stackCasesPatchAcceptedSchema :: StackCasesSchema,
    stackCasesPatchAcceptedBase :: Text,
    stackCasesPatchAcceptedPatch :: Value
  }
  deriving (Eq, Show)

instance FromJSON StackCasesPatchAccepted where parseJSON = withObject "StackCasesPatchAccepted" (\fields -> StackCasesPatchAccepted <$> (fields .: "why") <*> (fields .: "schema") <*> (fields .: "base") <*> (fields .: "patch") <* constant fields "verdict" (String "accepted") <* onlyMembers ["why", "schema", "base", "patch", "verdict"] fields)

instance ToJSON StackCasesPatchAccepted where toJSON value = Object (KM.fromList (concat [[("why", toJSON (stackCasesPatchAcceptedWhy value))], [("schema", toJSON (stackCasesPatchAcceptedSchema value))], [("base", toJSON (stackCasesPatchAcceptedBase value))], [("patch", toJSON (stackCasesPatchAcceptedPatch value))], [("verdict", String "accepted")]]))

stackCasesPatchAcceptedVerdict :: StackCasesPatchAccepted -> Text
stackCasesPatchAcceptedVerdict _ = "accepted"

data StackCasesReason = StackCasesReasonUnknownField | StackCasesReasonMissingRequired | StackCasesReasonWrongType | StackCasesReasonNotAllowed | StackCasesReasonExactlyOne deriving (Eq, Show)

instance FromJSON StackCasesReason where parseJSON = \value -> if value == String "unknown-field" then pure StackCasesReasonUnknownField else if value == String "missing-required" then pure StackCasesReasonMissingRequired else if value == String "wrong-type" then pure StackCasesReasonWrongType else if value == String "not-allowed" then pure StackCasesReasonNotAllowed else if value == String "exactly-one" then pure StackCasesReasonExactlyOne else fail "unknown enumeration member"

instance ToJSON StackCasesReason where
  toJSON StackCasesReasonUnknownField = String "unknown-field"
  toJSON StackCasesReasonMissingRequired = String "missing-required"
  toJSON StackCasesReasonWrongType = String "wrong-type"
  toJSON StackCasesReasonNotAllowed = String "not-allowed"
  toJSON StackCasesReasonExactlyOne = String "exactly-one"

stackCasesReasonText :: StackCasesReason -> Text
stackCasesReasonText StackCasesReasonUnknownField = "unknown-field"
stackCasesReasonText StackCasesReasonMissingRequired = "missing-required"
stackCasesReasonText StackCasesReasonWrongType = "wrong-type"
stackCasesReasonText StackCasesReasonNotAllowed = "not-allowed"
stackCasesReasonText StackCasesReasonExactlyOne = "exactly-one"

data StackCasesPatchRefused = StackCasesPatchRefused
  { stackCasesPatchRefusedWhy :: Text,
    stackCasesPatchRefusedSchema :: StackCasesSchema,
    stackCasesPatchRefusedBase :: Text,
    stackCasesPatchRefusedPatch :: Value,
    stackCasesPatchRefusedAt :: Text,
    stackCasesPatchRefusedReason :: StackCasesReason
  }
  deriving (Eq, Show)

instance FromJSON StackCasesPatchRefused where parseJSON = withObject "StackCasesPatchRefused" (\fields -> StackCasesPatchRefused <$> (fields .: "why") <*> (fields .: "schema") <*> (fields .: "base") <*> (fields .: "patch") <*> (fields .: "at") <*> (fields .: "reason") <* constant fields "verdict" (String "refused") <* onlyMembers ["why", "schema", "base", "patch", "verdict", "at", "reason"] fields)

instance ToJSON StackCasesPatchRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (stackCasesPatchRefusedWhy value))], [("schema", toJSON (stackCasesPatchRefusedSchema value))], [("base", toJSON (stackCasesPatchRefusedBase value))], [("patch", toJSON (stackCasesPatchRefusedPatch value))], [("verdict", String "refused")], [("at", toJSON (stackCasesPatchRefusedAt value))], [("reason", toJSON (stackCasesPatchRefusedReason value))]]))

stackCasesPatchRefusedVerdict :: StackCasesPatchRefused -> Text
stackCasesPatchRefusedVerdict _ = "refused"

data StackCasesDocumentAccepted = StackCasesDocumentAccepted
  { stackCasesDocumentAcceptedWhy :: Text,
    stackCasesDocumentAcceptedSchema :: StackCasesSchema,
    stackCasesDocumentAcceptedDocument :: Text
  }
  deriving (Eq, Show)

instance FromJSON StackCasesDocumentAccepted where parseJSON = withObject "StackCasesDocumentAccepted" (\fields -> StackCasesDocumentAccepted <$> (fields .: "why") <*> (fields .: "schema") <*> (fields .: "document") <* constant fields "verdict" (String "accepted") <* onlyMembers ["why", "schema", "document", "verdict"] fields)

instance ToJSON StackCasesDocumentAccepted where toJSON value = Object (KM.fromList (concat [[("why", toJSON (stackCasesDocumentAcceptedWhy value))], [("schema", toJSON (stackCasesDocumentAcceptedSchema value))], [("document", toJSON (stackCasesDocumentAcceptedDocument value))], [("verdict", String "accepted")]]))

stackCasesDocumentAcceptedVerdict :: StackCasesDocumentAccepted -> Text
stackCasesDocumentAcceptedVerdict _ = "accepted"

data StackCasesDocumentRefused = StackCasesDocumentRefused
  { stackCasesDocumentRefusedWhy :: Text,
    stackCasesDocumentRefusedSchema :: StackCasesSchema,
    stackCasesDocumentRefusedDocument :: Text,
    stackCasesDocumentRefusedAt :: Text,
    stackCasesDocumentRefusedReason :: StackCasesReason
  }
  deriving (Eq, Show)

instance FromJSON StackCasesDocumentRefused where parseJSON = withObject "StackCasesDocumentRefused" (\fields -> StackCasesDocumentRefused <$> (fields .: "why") <*> (fields .: "schema") <*> (fields .: "document") <*> (fields .: "at") <*> (fields .: "reason") <* constant fields "verdict" (String "refused") <* onlyMembers ["why", "schema", "document", "verdict", "at", "reason"] fields)

instance ToJSON StackCasesDocumentRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (stackCasesDocumentRefusedWhy value))], [("schema", toJSON (stackCasesDocumentRefusedSchema value))], [("document", toJSON (stackCasesDocumentRefusedDocument value))], [("verdict", String "refused")], [("at", toJSON (stackCasesDocumentRefusedAt value))], [("reason", toJSON (stackCasesDocumentRefusedReason value))]]))

stackCasesDocumentRefusedVerdict :: StackCasesDocumentRefused -> Text
stackCasesDocumentRefusedVerdict _ = "refused"

data StackCasesCasesItem = StackCasesCasesItemPatchAccepted StackCasesPatchAccepted | StackCasesCasesItemPatchRefused StackCasesPatchRefused | StackCasesCasesItemDocumentAccepted StackCasesDocumentAccepted | StackCasesCasesItemDocumentRefused StackCasesDocumentRefused deriving (Eq, Show)

instance FromJSON StackCasesCasesItem where parseJSON = \value -> readMember "StackCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "schema", "base", "patch", "verdict"], signatureAllowed = Just ["why", "schema", "base", "patch", "verdict"], signatureFixed = [("verdict", [String "accepted"])], signatureShape = Nothing, signatureValues = Nothing}], StackCasesCasesItemPatchAccepted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "schema", "base", "patch", "verdict", "at", "reason"], signatureAllowed = Just ["why", "schema", "base", "patch", "verdict", "at", "reason"], signatureFixed = [("verdict", [String "refused"])], signatureShape = Nothing, signatureValues = Nothing}], StackCasesCasesItemPatchRefused <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "schema", "document", "verdict"], signatureAllowed = Just ["why", "schema", "document", "verdict"], signatureFixed = [("verdict", [String "accepted"])], signatureShape = Nothing, signatureValues = Nothing}], StackCasesCasesItemDocumentAccepted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "schema", "document", "verdict", "at", "reason"], signatureAllowed = Just ["why", "schema", "document", "verdict", "at", "reason"], signatureFixed = [("verdict", [String "refused"])], signatureShape = Nothing, signatureValues = Nothing}], StackCasesCasesItemDocumentRefused <$> parseJSON value)] value

instance ToJSON StackCasesCasesItem where
  toJSON (StackCasesCasesItemPatchAccepted value) = toJSON value
  toJSON (StackCasesCasesItemPatchRefused value) = toJSON value
  toJSON (StackCasesCasesItemDocumentAccepted value) = toJSON value
  toJSON (StackCasesCasesItemDocumentRefused value) = toJSON value

data StackCasesTable = StackCasesTable
  { stackCasesTableComment :: Text,
    stackCasesTableCases :: [StackCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON StackCasesTable where parseJSON = withObject "StackCasesTable" (\fields -> StackCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON StackCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (stackCasesTableComment value))], [("cases", toJSON (stackCasesTableCases value))]]))

data TextChunkCasesSmelterChunking = TextChunkCasesSmelterChunking
  { textChunkCasesSmelterChunkingChunkSize :: Integer,
    textChunkCasesSmelterChunkingOverlap :: Integer
  }
  deriving (Eq, Show)

instance FromJSON TextChunkCasesSmelterChunking where parseJSON = withObject "TextChunkCasesSmelterChunking" (\fields -> TextChunkCasesSmelterChunking <$> (fields .: "chunkSize") <*> (fields .: "overlap") <* onlyMembers ["chunkSize", "overlap"] fields)

instance ToJSON TextChunkCasesSmelterChunking where toJSON value = Object (KM.fromList (concat [[("chunkSize", toJSON (textChunkCasesSmelterChunkingChunkSize value))], [("overlap", toJSON (textChunkCasesSmelterChunkingOverlap value))]]))

data TextChunkCasesCutsItem = TextChunkCasesCutsItem
  { textChunkCasesCutsItemAt :: Integer,
    textChunkCasesCutsItemPiece :: Text,
    textChunkCasesCutsItemNext :: Integer
  }
  deriving (Eq, Show)

instance FromJSON TextChunkCasesCutsItem where parseJSON = withObject "TextChunkCasesCutsItem" (\fields -> TextChunkCasesCutsItem <$> (fields .: "at") <*> (fields .: "piece") <*> (fields .: "next") <* onlyMembers ["at", "piece", "next"] fields)

instance ToJSON TextChunkCasesCutsItem where toJSON value = Object (KM.fromList (concat [[("at", toJSON (textChunkCasesCutsItemAt value))], [("piece", toJSON (textChunkCasesCutsItemPiece value))], [("next", toJSON (textChunkCasesCutsItemNext value))]]))

data TextChunkCasesCasesItem = TextChunkCasesCasesItem
  { textChunkCasesCasesItemWhy :: Text,
    textChunkCasesCasesItemText :: Text,
    textChunkCasesCasesItemEstimatedTokens :: Integer,
    textChunkCasesCasesItemChunking :: TextChunkCasesSmelterChunking,
    textChunkCasesCasesItemChunks :: [Text],
    textChunkCasesCasesItemCuts :: [TextChunkCasesCutsItem]
  }
  deriving (Eq, Show)

instance FromJSON TextChunkCasesCasesItem where parseJSON = withObject "TextChunkCasesCasesItem" (\fields -> TextChunkCasesCasesItem <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "estimatedTokens") <*> (fields .: "chunking") <*> (fields .: "chunks") <*> (fields .: "cuts") <* onlyMembers ["why", "text", "estimatedTokens", "chunking", "chunks", "cuts"] fields)

instance ToJSON TextChunkCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (textChunkCasesCasesItemWhy value))], [("text", toJSON (textChunkCasesCasesItemText value))], [("estimatedTokens", toJSON (textChunkCasesCasesItemEstimatedTokens value))], [("chunking", toJSON (textChunkCasesCasesItemChunking value))], [("chunks", toJSON (textChunkCasesCasesItemChunks value))], [("cuts", toJSON (textChunkCasesCasesItemCuts value))]]))

data TextChunkCasesChunking = TextChunkCasesChunking
  { textChunkCasesChunkingChunkSize :: Integer,
    textChunkCasesChunkingOverlap :: Integer
  }
  deriving (Eq, Show)

instance FromJSON TextChunkCasesChunking where parseJSON = withObject "TextChunkCasesChunking" (\fields -> TextChunkCasesChunking <$> (fields .: "chunkSize") <*> (fields .: "overlap") <* onlyMembers ["chunkSize", "overlap"] fields)

instance ToJSON TextChunkCasesChunking where toJSON value = Object (KM.fromList (concat [[("chunkSize", toJSON (textChunkCasesChunkingChunkSize value))], [("overlap", toJSON (textChunkCasesChunkingOverlap value))]]))

data TextChunkCasesRefusedItem = TextChunkCasesRefusedItem
  { textChunkCasesRefusedItemWhy :: Text,
    textChunkCasesRefusedItemChunking :: TextChunkCasesChunking
  }
  deriving (Eq, Show)

instance FromJSON TextChunkCasesRefusedItem where parseJSON = withObject "TextChunkCasesRefusedItem" (\fields -> TextChunkCasesRefusedItem <$> (fields .: "why") <*> (fields .: "chunking") <* onlyMembers ["why", "chunking"] fields)

instance ToJSON TextChunkCasesRefusedItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (textChunkCasesRefusedItemWhy value))], [("chunking", toJSON (textChunkCasesRefusedItemChunking value))]]))

data TextChunkCasesTable = TextChunkCasesTable
  { textChunkCasesTableComment :: Text,
    textChunkCasesTableDefaults :: TextChunkCasesSmelterChunking,
    textChunkCasesTableCases :: [TextChunkCasesCasesItem],
    textChunkCasesTableRefused :: [TextChunkCasesRefusedItem]
  }
  deriving (Eq, Show)

instance FromJSON TextChunkCasesTable where parseJSON = withObject "TextChunkCasesTable" (\fields -> TextChunkCasesTable <$> (fields .: "$comment") <*> (fields .: "defaults") <*> (fields .: "cases") <*> (fields .: "refused") <* onlyMembers ["$comment", "defaults", "cases", "refused"] fields)

instance ToJSON TextChunkCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (textChunkCasesTableComment value))], [("defaults", toJSON (textChunkCasesTableDefaults value))], [("cases", toJSON (textChunkCasesTableCases value))], [("refused", toJSON (textChunkCasesTableRefused value))]]))

data TextDecodeCasesText = TextDecodeCasesText
  { textDecodeCasesTextWhy :: Text,
    textDecodeCasesTextContentType :: Text,
    textDecodeCasesTextBytes :: Text,
    textDecodeCasesTextText :: Text
  }
  deriving (Eq, Show)

instance FromJSON TextDecodeCasesText where parseJSON = withObject "TextDecodeCasesText" (\fields -> TextDecodeCasesText <$> (fields .: "why") <*> (fields .: "contentType") <*> (fields .: "bytes") <*> (fields .: "text") <* onlyMembers ["why", "contentType", "bytes", "text"] fields)

instance ToJSON TextDecodeCasesText where toJSON value = Object (KM.fromList (concat [[("why", toJSON (textDecodeCasesTextWhy value))], [("contentType", toJSON (textDecodeCasesTextContentType value))], [("bytes", toJSON (textDecodeCasesTextBytes value))], [("text", toJSON (textDecodeCasesTextText value))]]))

data TextDecodeCasesRefused = TextDecodeCasesRefused
  { textDecodeCasesRefusedWhy :: Text,
    textDecodeCasesRefusedContentType :: Text,
    textDecodeCasesRefusedBytes :: Text,
    textDecodeCasesRefusedRefused :: Text
  }
  deriving (Eq, Show)

instance FromJSON TextDecodeCasesRefused where parseJSON = withObject "TextDecodeCasesRefused" (\fields -> TextDecodeCasesRefused <$> (fields .: "why") <*> (fields .: "contentType") <*> (fields .: "bytes") <*> (fields .: "refused") <* onlyMembers ["why", "contentType", "bytes", "refused"] fields)

instance ToJSON TextDecodeCasesRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (textDecodeCasesRefusedWhy value))], [("contentType", toJSON (textDecodeCasesRefusedContentType value))], [("bytes", toJSON (textDecodeCasesRefusedBytes value))], [("refused", toJSON (textDecodeCasesRefusedRefused value))]]))

data TextDecodeCasesCasesItem = TextDecodeCasesCasesItemText TextDecodeCasesText | TextDecodeCasesCasesItemRefused TextDecodeCasesRefused deriving (Eq, Show)

instance FromJSON TextDecodeCasesCasesItem where parseJSON = \value -> readMember "TextDecodeCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "contentType", "bytes", "text"], signatureAllowed = Just ["why", "contentType", "bytes", "text"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], TextDecodeCasesCasesItemText <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "contentType", "bytes", "refused"], signatureAllowed = Just ["why", "contentType", "bytes", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], TextDecodeCasesCasesItemRefused <$> parseJSON value)] value

instance ToJSON TextDecodeCasesCasesItem where
  toJSON (TextDecodeCasesCasesItemText value) = toJSON value
  toJSON (TextDecodeCasesCasesItemRefused value) = toJSON value

data TextDecodeCasesTable = TextDecodeCasesTable
  { textDecodeCasesTableComment :: Text,
    textDecodeCasesTableCases :: [TextDecodeCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON TextDecodeCasesTable where parseJSON = withObject "TextDecodeCasesTable" (\fields -> TextDecodeCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON TextDecodeCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (textDecodeCasesTableComment value))], [("cases", toJSON (textDecodeCasesTableCases value))]]))

data TextEncodingCasesEveryByte = TextEncodingCasesEveryByte
  { textEncodingCasesEveryByteEncoding :: Text,
    textEncodingCasesEveryByteLabels :: [Text],
    textEncodingCasesEveryByteEveryByte :: Text
  }
  deriving (Eq, Show)

instance FromJSON TextEncodingCasesEveryByte where parseJSON = withObject "TextEncodingCasesEveryByte" (\fields -> TextEncodingCasesEveryByte <$> (fields .: "encoding") <*> (fields .: "labels") <*> (fields .: "everyByte") <* onlyMembers ["encoding", "labels", "everyByte"] fields)

instance ToJSON TextEncodingCasesEveryByte where toJSON value = Object (KM.fromList (concat [[("encoding", toJSON (textEncodingCasesEveryByteEncoding value))], [("labels", toJSON (textEncodingCasesEveryByteLabels value))], [("everyByte", toJSON (textEncodingCasesEveryByteEveryByte value))]]))

data TextEncodingCasesBytes = TextEncodingCasesBytes
  { textEncodingCasesBytesEncoding :: Text,
    textEncodingCasesBytesLabels :: [Text],
    textEncodingCasesBytesBytes :: Text,
    textEncodingCasesBytesText :: Text
  }
  deriving (Eq, Show)

instance FromJSON TextEncodingCasesBytes where parseJSON = withObject "TextEncodingCasesBytes" (\fields -> TextEncodingCasesBytes <$> (fields .: "encoding") <*> (fields .: "labels") <*> (fields .: "bytes") <*> (fields .: "text") <* onlyMembers ["encoding", "labels", "bytes", "text"] fields)

instance ToJSON TextEncodingCasesBytes where toJSON value = Object (KM.fromList (concat [[("encoding", toJSON (textEncodingCasesBytesEncoding value))], [("labels", toJSON (textEncodingCasesBytesLabels value))], [("bytes", toJSON (textEncodingCasesBytesBytes value))], [("text", toJSON (textEncodingCasesBytesText value))]]))

data TextEncodingCasesRefused = TextEncodingCasesRefused
  { textEncodingCasesRefusedEncoding :: Text,
    textEncodingCasesRefusedLabels :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON TextEncodingCasesRefused where parseJSON = withObject "TextEncodingCasesRefused" (\fields -> TextEncodingCasesRefused <$> (fields .: "encoding") <*> (fields .: "labels") <* constant fields "refused" (Bool True) <* onlyMembers ["encoding", "labels", "refused"] fields)

instance ToJSON TextEncodingCasesRefused where toJSON value = Object (KM.fromList (concat [[("encoding", toJSON (textEncodingCasesRefusedEncoding value))], [("labels", toJSON (textEncodingCasesRefusedLabels value))], [("refused", Bool True)]]))

textEncodingCasesRefusedRefused :: TextEncodingCasesRefused -> Bool
textEncodingCasesRefusedRefused _ = True

data TextEncodingCasesCasesItem = TextEncodingCasesCasesItemEveryByte TextEncodingCasesEveryByte | TextEncodingCasesCasesItemBytes TextEncodingCasesBytes | TextEncodingCasesCasesItemRefused TextEncodingCasesRefused deriving (Eq, Show)

instance FromJSON TextEncodingCasesCasesItem where parseJSON = \value -> readMember "TextEncodingCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["encoding", "labels", "everyByte"], signatureAllowed = Just ["encoding", "labels", "everyByte"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], TextEncodingCasesCasesItemEveryByte <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["encoding", "labels", "bytes", "text"], signatureAllowed = Just ["encoding", "labels", "bytes", "text"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], TextEncodingCasesCasesItemBytes <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["encoding", "labels", "refused"], signatureAllowed = Just ["encoding", "labels", "refused"], signatureFixed = [("refused", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], TextEncodingCasesCasesItemRefused <$> parseJSON value)] value

instance ToJSON TextEncodingCasesCasesItem where
  toJSON (TextEncodingCasesCasesItemEveryByte value) = toJSON value
  toJSON (TextEncodingCasesCasesItemBytes value) = toJSON value
  toJSON (TextEncodingCasesCasesItemRefused value) = toJSON value

data TextEncodingCasesTable = TextEncodingCasesTable
  { textEncodingCasesTableComment :: Text,
    textEncodingCasesTableCases :: [TextEncodingCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON TextEncodingCasesTable where parseJSON = withObject "TextEncodingCasesTable" (\fields -> TextEncodingCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON TextEncodingCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (textEncodingCasesTableComment value))], [("cases", toJSON (textEncodingCasesTableCases value))]]))

data TextOffsetCasesSpansItem = TextOffsetCasesSpansItem
  { textOffsetCasesSpansItemExact :: Text,
    textOffsetCasesSpansItemOccurrence :: Integer,
    textOffsetCasesSpansItemStart :: Integer,
    textOffsetCasesSpansItemEnd :: Integer
  }
  deriving (Eq, Show)

instance FromJSON TextOffsetCasesSpansItem where parseJSON = withObject "TextOffsetCasesSpansItem" (\fields -> TextOffsetCasesSpansItem <$> (fields .: "exact") <*> (fields .: "occurrence") <*> (fields .: "start") <*> (fields .: "end") <* onlyMembers ["exact", "occurrence", "start", "end"] fields)

instance ToJSON TextOffsetCasesSpansItem where toJSON value = Object (KM.fromList (concat [[("exact", toJSON (textOffsetCasesSpansItemExact value))], [("occurrence", toJSON (textOffsetCasesSpansItemOccurrence value))], [("start", toJSON (textOffsetCasesSpansItemStart value))], [("end", toJSON (textOffsetCasesSpansItemEnd value))]]))

data TextOffsetCasesCasesItem = TextOffsetCasesCasesItem
  { textOffsetCasesCasesItemWhy :: Text,
    textOffsetCasesCasesItemText :: Text,
    textOffsetCasesCasesItemCodePoints :: Integer,
    textOffsetCasesCasesItemSpans :: [TextOffsetCasesSpansItem]
  }
  deriving (Eq, Show)

instance FromJSON TextOffsetCasesCasesItem where parseJSON = withObject "TextOffsetCasesCasesItem" (\fields -> TextOffsetCasesCasesItem <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "codePoints") <*> (fields .: "spans") <* onlyMembers ["why", "text", "codePoints", "spans"] fields)

instance ToJSON TextOffsetCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (textOffsetCasesCasesItemWhy value))], [("text", toJSON (textOffsetCasesCasesItemText value))], [("codePoints", toJSON (textOffsetCasesCasesItemCodePoints value))], [("spans", toJSON (textOffsetCasesCasesItemSpans value))]]))

data TextOffsetCasesTable = TextOffsetCasesTable
  { textOffsetCasesTableComment :: Text,
    textOffsetCasesTableCases :: [TextOffsetCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON TextOffsetCasesTable where parseJSON = withObject "TextOffsetCasesTable" (\fields -> TextOffsetCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON TextOffsetCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (textOffsetCasesTableComment value))], [("cases", toJSON (textOffsetCasesTableCases value))]]))

data VectorsPayloadCasesResources = VectorsPayloadCasesResources
  { vectorsPayloadCasesResourcesIndexes :: KM.KeyMap Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesResources where parseJSON = withObject "VectorsPayloadCasesResources" (\fields -> VectorsPayloadCasesResources <$> (fields .: "indexes") <* constant fields "distance" (String "Cosine") <* onlyMembers ["distance", "indexes"] fields)

instance ToJSON VectorsPayloadCasesResources where toJSON value = Object (KM.fromList (concat [[("distance", String "Cosine")], [("indexes", toJSON (vectorsPayloadCasesResourcesIndexes value))]]))

vectorsPayloadCasesResourcesDistance :: VectorsPayloadCasesResources -> Text
vectorsPayloadCasesResourcesDistance _ = "Cosine"

data VectorsPayloadCasesDeclined = VectorsPayloadCasesDeclined
  { vectorsPayloadCasesDeclinedIndexes :: KM.KeyMap Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesDeclined where parseJSON = withObject "VectorsPayloadCasesDeclined" (\fields -> VectorsPayloadCasesDeclined <$> (fields .: "indexes") <* constant fields "distance" (String "Dot") <* constant fields "size" (Number (read "1.0")) <* onlyMembers ["distance", "size", "indexes"] fields)

instance ToJSON VectorsPayloadCasesDeclined where toJSON value = Object (KM.fromList (concat [[("distance", String "Dot")], [("size", Number (read "1.0"))], [("indexes", toJSON (vectorsPayloadCasesDeclinedIndexes value))]]))

vectorsPayloadCasesDeclinedDistance :: VectorsPayloadCasesDeclined -> Text
vectorsPayloadCasesDeclinedDistance _ = "Dot"

vectorsPayloadCasesDeclinedSize :: VectorsPayloadCasesDeclined -> Integer
vectorsPayloadCasesDeclinedSize _ = 1

data VectorsPayloadCasesCollections = VectorsPayloadCasesCollections
  { vectorsPayloadCasesCollectionsResources :: VectorsPayloadCasesResources,
    vectorsPayloadCasesCollectionsAnnotations :: VectorsPayloadCasesResources,
    vectorsPayloadCasesCollectionsDeclined :: VectorsPayloadCasesDeclined
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesCollections where parseJSON = withObject "VectorsPayloadCasesCollections" (\fields -> VectorsPayloadCasesCollections <$> (fields .: "resources") <*> (fields .: "annotations") <*> (fields .: "declined") <* onlyMembers ["resources", "annotations", "declined"] fields)

instance ToJSON VectorsPayloadCasesCollections where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (vectorsPayloadCasesCollectionsResources value))], [("annotations", toJSON (vectorsPayloadCasesCollectionsAnnotations value))], [("declined", toJSON (vectorsPayloadCasesCollectionsDeclined value))]]))

data VectorsPayloadCasesChunksItem = VectorsPayloadCasesChunksItem
  { vectorsPayloadCasesChunksItemIndex :: Integer,
    vectorsPayloadCasesChunksItemText :: Text,
    vectorsPayloadCasesChunksItemEmbedding :: [Scientific]
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesChunksItem where parseJSON = withObject "VectorsPayloadCasesChunksItem" (\fields -> VectorsPayloadCasesChunksItem <$> (fields .: "index") <*> (fields .: "text") <*> (fields .: "embedding") <* onlyMembers ["index", "text", "embedding"] fields)

instance ToJSON VectorsPayloadCasesChunksItem where toJSON value = Object (KM.fromList (concat [[("index", toJSON (vectorsPayloadCasesChunksItemIndex value))], [("text", toJSON (vectorsPayloadCasesChunksItemText value))], [("embedding", toJSON (vectorsPayloadCasesChunksItemEmbedding value))]]))

data VectorsPayloadCasesPayload = VectorsPayloadCasesPayload
  { vectorsPayloadCasesPayloadResourceId :: Text,
    vectorsPayloadCasesPayloadChunkIndex :: Integer,
    vectorsPayloadCasesPayloadText :: Text,
    vectorsPayloadCasesPayloadContentChecksum :: Text,
    vectorsPayloadCasesPayloadMediaType :: Text,
    vectorsPayloadCasesPayloadEntityTypes :: [Text],
    vectorsPayloadCasesPayloadMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesPayload where parseJSON = withObject "VectorsPayloadCasesPayload" (\fields -> VectorsPayloadCasesPayload <$> (fields .: "resourceId") <*> (fields .: "chunkIndex") <*> (fields .: "text") <*> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["resourceId", "chunkIndex", "text", "contentChecksum", "mediaType", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesPayload where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (vectorsPayloadCasesPayloadResourceId value))], [("chunkIndex", toJSON (vectorsPayloadCasesPayloadChunkIndex value))], [("text", toJSON (vectorsPayloadCasesPayloadText value))], [("contentChecksum", toJSON (vectorsPayloadCasesPayloadContentChecksum value))], [("mediaType", toJSON (vectorsPayloadCasesPayloadMediaType value))], [("entityTypes", toJSON (vectorsPayloadCasesPayloadEntityTypes value))], if vectorsPayloadCasesPayloadMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesResult = VectorsPayloadCasesResult
  { vectorsPayloadCasesResultScore :: Scientific,
    vectorsPayloadCasesResultResourceId :: Text,
    vectorsPayloadCasesResultText :: Text,
    vectorsPayloadCasesResultEntityTypes :: [Text],
    vectorsPayloadCasesResultMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesResult where parseJSON = withObject "VectorsPayloadCasesResult" (\fields -> VectorsPayloadCasesResult <$> (fields .: "score") <*> (fields .: "resourceId") <*> (fields .: "text") <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["score", "resourceId", "text", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesResult where toJSON value = Object (KM.fromList (concat [[("score", toJSON (vectorsPayloadCasesResultScore value))], [("resourceId", toJSON (vectorsPayloadCasesResultResourceId value))], [("text", toJSON (vectorsPayloadCasesResultText value))], [("entityTypes", toJSON (vectorsPayloadCasesResultEntityTypes value))], if vectorsPayloadCasesResultMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesPointsItem = VectorsPayloadCasesPointsItem
  { vectorsPayloadCasesPointsItemQdrantId :: Text,
    vectorsPayloadCasesPointsItemPayload :: VectorsPayloadCasesPayload,
    vectorsPayloadCasesPointsItemResult :: VectorsPayloadCasesResult
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesPointsItem where parseJSON = withObject "VectorsPayloadCasesPointsItem" (\fields -> VectorsPayloadCasesPointsItem <$> (fields .: "qdrantId") <*> (fields .: "payload") <*> (fields .: "result") <* onlyMembers ["qdrantId", "payload", "result"] fields)

instance ToJSON VectorsPayloadCasesPointsItem where toJSON value = Object (KM.fromList (concat [[("qdrantId", toJSON (vectorsPayloadCasesPointsItemQdrantId value))], [("payload", toJSON (vectorsPayloadCasesPointsItemPayload value))], [("result", toJSON (vectorsPayloadCasesPointsItemResult value))]]))

data VectorsPayloadCasesStamp = VectorsPayloadCasesStamp
  { vectorsPayloadCasesStampContentChecksum :: Text,
    vectorsPayloadCasesStampMediaType :: Text,
    vectorsPayloadCasesStampEntityTypes :: [Text],
    vectorsPayloadCasesStampMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesStamp where parseJSON = withObject "VectorsPayloadCasesStamp" (\fields -> VectorsPayloadCasesStamp <$> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["contentChecksum", "mediaType", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesStamp where toJSON value = Object (KM.fromList (concat [[("contentChecksum", toJSON (vectorsPayloadCasesStampContentChecksum value))], [("mediaType", toJSON (vectorsPayloadCasesStampMediaType value))], [("entityTypes", toJSON (vectorsPayloadCasesStampEntityTypes value))], if vectorsPayloadCasesStampMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesResourceStoredResourceStored = VectorsPayloadCasesResourceStoredResourceStored
  { vectorsPayloadCasesResourceStoredResourceStoredResourceId :: Text,
    vectorsPayloadCasesResourceStoredResourceStoredChunks :: [VectorsPayloadCasesChunksItem],
    vectorsPayloadCasesResourceStoredResourceStoredContentChecksum :: Text,
    vectorsPayloadCasesResourceStoredResourceStoredMediaType :: Text,
    vectorsPayloadCasesResourceStoredResourceStoredEntityTypes :: [Text],
    vectorsPayloadCasesResourceStoredResourceStoredMachineRead :: Maybe Bool,
    vectorsPayloadCasesResourceStoredResourceStoredPoints :: [VectorsPayloadCasesPointsItem],
    vectorsPayloadCasesResourceStoredResourceStoredStamp :: VectorsPayloadCasesStamp
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesResourceStoredResourceStored where parseJSON = withObject "VectorsPayloadCasesResourceStoredResourceStored" (\fields -> VectorsPayloadCasesResourceStoredResourceStored <$> (fields .: "resourceId") <*> (fields .: "chunks") <*> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "entityTypes") <*> optional fields "machineRead" <*> (fields .: "points") <*> (fields .: "stamp") <* onlyMembers ["resourceId", "chunks", "contentChecksum", "mediaType", "entityTypes", "machineRead", "points", "stamp"] fields)

instance ToJSON VectorsPayloadCasesResourceStoredResourceStored where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (vectorsPayloadCasesResourceStoredResourceStoredResourceId value))], [("chunks", toJSON (vectorsPayloadCasesResourceStoredResourceStoredChunks value))], [("contentChecksum", toJSON (vectorsPayloadCasesResourceStoredResourceStoredContentChecksum value))], [("mediaType", toJSON (vectorsPayloadCasesResourceStoredResourceStoredMediaType value))], [("entityTypes", toJSON (vectorsPayloadCasesResourceStoredResourceStoredEntityTypes value))], optionalPair "machineRead" (vectorsPayloadCasesResourceStoredResourceStoredMachineRead value), [("points", toJSON (vectorsPayloadCasesResourceStoredResourceStoredPoints value))], [("stamp", toJSON (vectorsPayloadCasesResourceStoredResourceStoredStamp value))]]))

data VectorsPayloadCasesResourceStored = VectorsPayloadCasesResourceStored
  { vectorsPayloadCasesResourceStoredWhy :: Text,
    vectorsPayloadCasesResourceStoredResourceStored :: VectorsPayloadCasesResourceStoredResourceStored
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesResourceStored where parseJSON = withObject "VectorsPayloadCasesResourceStored" (\fields -> VectorsPayloadCasesResourceStored <$> (fields .: "why") <*> (fields .: "resourceStored") <* onlyMembers ["why", "resourceStored"] fields)

instance ToJSON VectorsPayloadCasesResourceStored where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsPayloadCasesResourceStoredWhy value))], [("resourceStored", toJSON (vectorsPayloadCasesResourceStoredResourceStored value))]]))

data VectorsPayloadCasesMotivation = VectorsPayloadCasesMotivationAssessing | VectorsPayloadCasesMotivationCommenting | VectorsPayloadCasesMotivationHighlighting | VectorsPayloadCasesMotivationLinking | VectorsPayloadCasesMotivationTagging deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure VectorsPayloadCasesMotivationAssessing else if value == String "commenting" then pure VectorsPayloadCasesMotivationCommenting else if value == String "highlighting" then pure VectorsPayloadCasesMotivationHighlighting else if value == String "linking" then pure VectorsPayloadCasesMotivationLinking else if value == String "tagging" then pure VectorsPayloadCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON VectorsPayloadCasesMotivation where
  toJSON VectorsPayloadCasesMotivationAssessing = String "assessing"
  toJSON VectorsPayloadCasesMotivationCommenting = String "commenting"
  toJSON VectorsPayloadCasesMotivationHighlighting = String "highlighting"
  toJSON VectorsPayloadCasesMotivationLinking = String "linking"
  toJSON VectorsPayloadCasesMotivationTagging = String "tagging"

vectorsPayloadCasesMotivationText :: VectorsPayloadCasesMotivation -> Text
vectorsPayloadCasesMotivationText VectorsPayloadCasesMotivationAssessing = "assessing"
vectorsPayloadCasesMotivationText VectorsPayloadCasesMotivationCommenting = "commenting"
vectorsPayloadCasesMotivationText VectorsPayloadCasesMotivationHighlighting = "highlighting"
vectorsPayloadCasesMotivationText VectorsPayloadCasesMotivationLinking = "linking"
vectorsPayloadCasesMotivationText VectorsPayloadCasesMotivationTagging = "tagging"

data VectorsPayloadCasesPointPayload = VectorsPayloadCasesPointPayload
  { vectorsPayloadCasesPointPayloadAnnotationId :: Text,
    vectorsPayloadCasesPointPayloadResourceId :: Text,
    vectorsPayloadCasesPointPayloadMotivation :: VectorsPayloadCasesMotivation,
    vectorsPayloadCasesPointPayloadEntityTypes :: [Text],
    vectorsPayloadCasesPointPayloadText :: Text,
    vectorsPayloadCasesPointPayloadMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesPointPayload where parseJSON = withObject "VectorsPayloadCasesPointPayload" (\fields -> VectorsPayloadCasesPointPayload <$> (fields .: "annotationId") <*> (fields .: "resourceId") <*> (fields .: "motivation") <*> (fields .: "entityTypes") <*> (fields .: "text") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["annotationId", "resourceId", "motivation", "entityTypes", "text", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesPointPayload where toJSON value = Object (KM.fromList (concat [[("annotationId", toJSON (vectorsPayloadCasesPointPayloadAnnotationId value))], [("resourceId", toJSON (vectorsPayloadCasesPointPayloadResourceId value))], [("motivation", toJSON (vectorsPayloadCasesPointPayloadMotivation value))], [("entityTypes", toJSON (vectorsPayloadCasesPointPayloadEntityTypes value))], [("text", toJSON (vectorsPayloadCasesPointPayloadText value))], if vectorsPayloadCasesPointPayloadMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesPointResult = VectorsPayloadCasesPointResult
  { vectorsPayloadCasesPointResultScore :: Scientific,
    vectorsPayloadCasesPointResultResourceId :: Text,
    vectorsPayloadCasesPointResultAnnotationId :: Text,
    vectorsPayloadCasesPointResultText :: Text,
    vectorsPayloadCasesPointResultEntityTypes :: [Text],
    vectorsPayloadCasesPointResultMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesPointResult where parseJSON = withObject "VectorsPayloadCasesPointResult" (\fields -> VectorsPayloadCasesPointResult <$> (fields .: "score") <*> (fields .: "resourceId") <*> (fields .: "annotationId") <*> (fields .: "text") <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["score", "resourceId", "annotationId", "text", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesPointResult where toJSON value = Object (KM.fromList (concat [[("score", toJSON (vectorsPayloadCasesPointResultScore value))], [("resourceId", toJSON (vectorsPayloadCasesPointResultResourceId value))], [("annotationId", toJSON (vectorsPayloadCasesPointResultAnnotationId value))], [("text", toJSON (vectorsPayloadCasesPointResultText value))], [("entityTypes", toJSON (vectorsPayloadCasesPointResultEntityTypes value))], if vectorsPayloadCasesPointResultMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesPoint = VectorsPayloadCasesPoint
  { vectorsPayloadCasesPointQdrantId :: Text,
    vectorsPayloadCasesPointPayload :: VectorsPayloadCasesPointPayload,
    vectorsPayloadCasesPointResult :: VectorsPayloadCasesPointResult
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesPoint where parseJSON = withObject "VectorsPayloadCasesPoint" (\fields -> VectorsPayloadCasesPoint <$> (fields .: "qdrantId") <*> (fields .: "payload") <*> (fields .: "result") <* onlyMembers ["qdrantId", "payload", "result"] fields)

instance ToJSON VectorsPayloadCasesPoint where toJSON value = Object (KM.fromList (concat [[("qdrantId", toJSON (vectorsPayloadCasesPointQdrantId value))], [("payload", toJSON (vectorsPayloadCasesPointPayload value))], [("result", toJSON (vectorsPayloadCasesPointResult value))]]))

data VectorsPayloadCasesAnnotationStoredAnnotationStored = VectorsPayloadCasesAnnotationStoredAnnotationStored
  { vectorsPayloadCasesAnnotationStoredAnnotationStoredAnnotationId :: Text,
    vectorsPayloadCasesAnnotationStoredAnnotationStoredResourceId :: Text,
    vectorsPayloadCasesAnnotationStoredAnnotationStoredMotivation :: VectorsPayloadCasesMotivation,
    vectorsPayloadCasesAnnotationStoredAnnotationStoredEntityTypes :: [Text],
    vectorsPayloadCasesAnnotationStoredAnnotationStoredText :: Text,
    vectorsPayloadCasesAnnotationStoredAnnotationStoredEmbedding :: [Scientific],
    vectorsPayloadCasesAnnotationStoredAnnotationStoredMachineRead :: Maybe Bool,
    vectorsPayloadCasesAnnotationStoredAnnotationStoredPoint :: VectorsPayloadCasesPoint
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesAnnotationStoredAnnotationStored where parseJSON = withObject "VectorsPayloadCasesAnnotationStoredAnnotationStored" (\fields -> VectorsPayloadCasesAnnotationStoredAnnotationStored <$> (fields .: "annotationId") <*> (fields .: "resourceId") <*> (fields .: "motivation") <*> (fields .: "entityTypes") <*> (fields .: "text") <*> (fields .: "embedding") <*> optional fields "machineRead" <*> (fields .: "point") <* onlyMembers ["annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding", "machineRead", "point"] fields)

instance ToJSON VectorsPayloadCasesAnnotationStoredAnnotationStored where toJSON value = Object (KM.fromList (concat [[("annotationId", toJSON (vectorsPayloadCasesAnnotationStoredAnnotationStoredAnnotationId value))], [("resourceId", toJSON (vectorsPayloadCasesAnnotationStoredAnnotationStoredResourceId value))], [("motivation", toJSON (vectorsPayloadCasesAnnotationStoredAnnotationStoredMotivation value))], [("entityTypes", toJSON (vectorsPayloadCasesAnnotationStoredAnnotationStoredEntityTypes value))], [("text", toJSON (vectorsPayloadCasesAnnotationStoredAnnotationStoredText value))], [("embedding", toJSON (vectorsPayloadCasesAnnotationStoredAnnotationStoredEmbedding value))], optionalPair "machineRead" (vectorsPayloadCasesAnnotationStoredAnnotationStoredMachineRead value), [("point", toJSON (vectorsPayloadCasesAnnotationStoredAnnotationStoredPoint value))]]))

data VectorsPayloadCasesAnnotationStored = VectorsPayloadCasesAnnotationStored
  { vectorsPayloadCasesAnnotationStoredWhy :: Text,
    vectorsPayloadCasesAnnotationStoredAnnotationStored :: VectorsPayloadCasesAnnotationStoredAnnotationStored
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesAnnotationStored where parseJSON = withObject "VectorsPayloadCasesAnnotationStored" (\fields -> VectorsPayloadCasesAnnotationStored <$> (fields .: "why") <*> (fields .: "annotationStored") <* onlyMembers ["why", "annotationStored"] fields)

instance ToJSON VectorsPayloadCasesAnnotationStored where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsPayloadCasesAnnotationStoredWhy value))], [("annotationStored", toJSON (vectorsPayloadCasesAnnotationStoredAnnotationStored value))]]))

data VectorsPayloadCasesDeclineStoredPointPayload = VectorsPayloadCasesDeclineStoredPointPayload
  { vectorsPayloadCasesDeclineStoredPointPayloadResourceId :: Text,
    vectorsPayloadCasesDeclineStoredPointPayloadContentChecksum :: Text,
    vectorsPayloadCasesDeclineStoredPointPayloadMediaType :: Text,
    vectorsPayloadCasesDeclineStoredPointPayloadReason :: Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesDeclineStoredPointPayload where parseJSON = withObject "VectorsPayloadCasesDeclineStoredPointPayload" (\fields -> VectorsPayloadCasesDeclineStoredPointPayload <$> (fields .: "resourceId") <*> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "reason") <* onlyMembers ["resourceId", "contentChecksum", "mediaType", "reason"] fields)

instance ToJSON VectorsPayloadCasesDeclineStoredPointPayload where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (vectorsPayloadCasesDeclineStoredPointPayloadResourceId value))], [("contentChecksum", toJSON (vectorsPayloadCasesDeclineStoredPointPayloadContentChecksum value))], [("mediaType", toJSON (vectorsPayloadCasesDeclineStoredPointPayloadMediaType value))], [("reason", toJSON (vectorsPayloadCasesDeclineStoredPointPayloadReason value))]]))

data VectorsPayloadCasesDeclineStoredPoint = VectorsPayloadCasesDeclineStoredPoint
  { vectorsPayloadCasesDeclineStoredPointQdrantId :: Text,
    vectorsPayloadCasesDeclineStoredPointPayload :: VectorsPayloadCasesDeclineStoredPointPayload
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesDeclineStoredPoint where parseJSON = withObject "VectorsPayloadCasesDeclineStoredPoint" (\fields -> VectorsPayloadCasesDeclineStoredPoint <$> (fields .: "qdrantId") <*> (fields .: "payload") <* onlyMembers ["qdrantId", "payload"] fields)

instance ToJSON VectorsPayloadCasesDeclineStoredPoint where toJSON value = Object (KM.fromList (concat [[("qdrantId", toJSON (vectorsPayloadCasesDeclineStoredPointQdrantId value))], [("payload", toJSON (vectorsPayloadCasesDeclineStoredPointPayload value))]]))

data VectorsPayloadCasesDeclineStoredDeclineStored = VectorsPayloadCasesDeclineStoredDeclineStored
  { vectorsPayloadCasesDeclineStoredDeclineStoredResourceId :: Text,
    vectorsPayloadCasesDeclineStoredDeclineStoredContentChecksum :: Text,
    vectorsPayloadCasesDeclineStoredDeclineStoredMediaType :: Text,
    vectorsPayloadCasesDeclineStoredDeclineStoredReason :: Text,
    vectorsPayloadCasesDeclineStoredDeclineStoredPoint :: VectorsPayloadCasesDeclineStoredPoint
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesDeclineStoredDeclineStored where parseJSON = withObject "VectorsPayloadCasesDeclineStoredDeclineStored" (\fields -> VectorsPayloadCasesDeclineStoredDeclineStored <$> (fields .: "resourceId") <*> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "reason") <*> (fields .: "point") <* onlyMembers ["resourceId", "contentChecksum", "mediaType", "reason", "point"] fields)

instance ToJSON VectorsPayloadCasesDeclineStoredDeclineStored where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (vectorsPayloadCasesDeclineStoredDeclineStoredResourceId value))], [("contentChecksum", toJSON (vectorsPayloadCasesDeclineStoredDeclineStoredContentChecksum value))], [("mediaType", toJSON (vectorsPayloadCasesDeclineStoredDeclineStoredMediaType value))], [("reason", toJSON (vectorsPayloadCasesDeclineStoredDeclineStoredReason value))], [("point", toJSON (vectorsPayloadCasesDeclineStoredDeclineStoredPoint value))]]))

data VectorsPayloadCasesDeclineStored = VectorsPayloadCasesDeclineStored
  { vectorsPayloadCasesDeclineStoredWhy :: Text,
    vectorsPayloadCasesDeclineStoredDeclineStored :: VectorsPayloadCasesDeclineStoredDeclineStored
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesDeclineStored where parseJSON = withObject "VectorsPayloadCasesDeclineStored" (\fields -> VectorsPayloadCasesDeclineStored <$> (fields .: "why") <*> (fields .: "declineStored") <* onlyMembers ["why", "declineStored"] fields)

instance ToJSON VectorsPayloadCasesDeclineStored where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsPayloadCasesDeclineStoredWhy value))], [("declineStored", toJSON (vectorsPayloadCasesDeclineStoredDeclineStored value))]]))

data VectorsPayloadCasesStampReadPayload = VectorsPayloadCasesStampReadPayload
  { vectorsPayloadCasesStampReadPayloadResourceId :: Maybe Text,
    vectorsPayloadCasesStampReadPayloadChunkIndex :: Integer,
    vectorsPayloadCasesStampReadPayloadText :: Text,
    vectorsPayloadCasesStampReadPayloadContentChecksum :: Maybe Text,
    vectorsPayloadCasesStampReadPayloadMediaType :: Maybe Text,
    vectorsPayloadCasesStampReadPayloadEntityTypes :: Maybe [Text],
    vectorsPayloadCasesStampReadPayloadMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesStampReadPayload where parseJSON = withObject "VectorsPayloadCasesStampReadPayload" (\fields -> VectorsPayloadCasesStampReadPayload <$> optional fields "resourceId" <*> (fields .: "chunkIndex") <*> (fields .: "text") <*> optional fields "contentChecksum" <*> optional fields "mediaType" <*> optional fields "entityTypes" <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["resourceId", "chunkIndex", "text", "contentChecksum", "mediaType", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesStampReadPayload where toJSON value = Object (KM.fromList (concat [optionalPair "resourceId" (vectorsPayloadCasesStampReadPayloadResourceId value), [("chunkIndex", toJSON (vectorsPayloadCasesStampReadPayloadChunkIndex value))], [("text", toJSON (vectorsPayloadCasesStampReadPayloadText value))], optionalPair "contentChecksum" (vectorsPayloadCasesStampReadPayloadContentChecksum value), optionalPair "mediaType" (vectorsPayloadCasesStampReadPayloadMediaType value), optionalPair "entityTypes" (vectorsPayloadCasesStampReadPayloadEntityTypes value), if vectorsPayloadCasesStampReadPayloadMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesStampReadStamp = VectorsPayloadCasesStampReadStamp
  { vectorsPayloadCasesStampReadStampContentChecksum :: Maybe Text,
    vectorsPayloadCasesStampReadStampMediaType :: Maybe Text,
    vectorsPayloadCasesStampReadStampEntityTypes :: [Text],
    vectorsPayloadCasesStampReadStampMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesStampReadStamp where parseJSON = withObject "VectorsPayloadCasesStampReadStamp" (\fields -> VectorsPayloadCasesStampReadStamp <$> optional fields "contentChecksum" <*> optional fields "mediaType" <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["contentChecksum", "mediaType", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesStampReadStamp where toJSON value = Object (KM.fromList (concat [optionalPair "contentChecksum" (vectorsPayloadCasesStampReadStampContentChecksum value), optionalPair "mediaType" (vectorsPayloadCasesStampReadStampMediaType value), [("entityTypes", toJSON (vectorsPayloadCasesStampReadStampEntityTypes value))], if vectorsPayloadCasesStampReadStampMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesStampReadStampRead = VectorsPayloadCasesStampReadStampRead
  { vectorsPayloadCasesStampReadStampReadPayload :: VectorsPayloadCasesStampReadPayload,
    vectorsPayloadCasesStampReadStampReadStamp :: Maybe VectorsPayloadCasesStampReadStamp
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesStampReadStampRead where parseJSON = withObject "VectorsPayloadCasesStampReadStampRead" (\fields -> VectorsPayloadCasesStampReadStampRead <$> (fields .: "payload") <*> optional fields "stamp" <* onlyMembers ["payload", "stamp"] fields)

instance ToJSON VectorsPayloadCasesStampReadStampRead where toJSON value = Object (KM.fromList (concat [[("payload", toJSON (vectorsPayloadCasesStampReadStampReadPayload value))], optionalPair "stamp" (vectorsPayloadCasesStampReadStampReadStamp value)]))

data VectorsPayloadCasesStampRead = VectorsPayloadCasesStampRead
  { vectorsPayloadCasesStampReadWhy :: Text,
    vectorsPayloadCasesStampReadStampRead :: VectorsPayloadCasesStampReadStampRead
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesStampRead where parseJSON = withObject "VectorsPayloadCasesStampRead" (\fields -> VectorsPayloadCasesStampRead <$> (fields .: "why") <*> (fields .: "stampRead") <* onlyMembers ["why", "stampRead"] fields)

instance ToJSON VectorsPayloadCasesStampRead where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsPayloadCasesStampReadWhy value))], [("stampRead", toJSON (vectorsPayloadCasesStampReadStampRead value))]]))

data VectorsPayloadCasesAnnotationStampReadPayload = VectorsPayloadCasesAnnotationStampReadPayload
  { vectorsPayloadCasesAnnotationStampReadPayloadAnnotationId :: Maybe Text,
    vectorsPayloadCasesAnnotationStampReadPayloadResourceId :: Maybe Text,
    vectorsPayloadCasesAnnotationStampReadPayloadMotivation :: VectorsPayloadCasesMotivation,
    vectorsPayloadCasesAnnotationStampReadPayloadEntityTypes :: Maybe [Text],
    vectorsPayloadCasesAnnotationStampReadPayloadText :: Text,
    vectorsPayloadCasesAnnotationStampReadPayloadMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesAnnotationStampReadPayload where parseJSON = withObject "VectorsPayloadCasesAnnotationStampReadPayload" (\fields -> VectorsPayloadCasesAnnotationStampReadPayload <$> optional fields "annotationId" <*> optional fields "resourceId" <*> (fields .: "motivation") <*> optional fields "entityTypes" <*> (fields .: "text") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["annotationId", "resourceId", "motivation", "entityTypes", "text", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesAnnotationStampReadPayload where toJSON value = Object (KM.fromList (concat [optionalPair "annotationId" (vectorsPayloadCasesAnnotationStampReadPayloadAnnotationId value), optionalPair "resourceId" (vectorsPayloadCasesAnnotationStampReadPayloadResourceId value), [("motivation", toJSON (vectorsPayloadCasesAnnotationStampReadPayloadMotivation value))], optionalPair "entityTypes" (vectorsPayloadCasesAnnotationStampReadPayloadEntityTypes value), [("text", toJSON (vectorsPayloadCasesAnnotationStampReadPayloadText value))], if vectorsPayloadCasesAnnotationStampReadPayloadMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesAnnotationStampReadStamp = VectorsPayloadCasesAnnotationStampReadStamp
  { vectorsPayloadCasesAnnotationStampReadStampResourceId :: Maybe Text,
    vectorsPayloadCasesAnnotationStampReadStampEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesAnnotationStampReadStamp where parseJSON = withObject "VectorsPayloadCasesAnnotationStampReadStamp" (\fields -> VectorsPayloadCasesAnnotationStampReadStamp <$> optional fields "resourceId" <*> (fields .: "entityTypes") <* onlyMembers ["resourceId", "entityTypes"] fields)

instance ToJSON VectorsPayloadCasesAnnotationStampReadStamp where toJSON value = Object (KM.fromList (concat [optionalPair "resourceId" (vectorsPayloadCasesAnnotationStampReadStampResourceId value), [("entityTypes", toJSON (vectorsPayloadCasesAnnotationStampReadStampEntityTypes value))]]))

data VectorsPayloadCasesAnnotationStampReadAnnotationStampRead = VectorsPayloadCasesAnnotationStampReadAnnotationStampRead
  { vectorsPayloadCasesAnnotationStampReadAnnotationStampReadPayload :: VectorsPayloadCasesAnnotationStampReadPayload,
    vectorsPayloadCasesAnnotationStampReadAnnotationStampReadStamp :: Maybe VectorsPayloadCasesAnnotationStampReadStamp
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesAnnotationStampReadAnnotationStampRead where parseJSON = withObject "VectorsPayloadCasesAnnotationStampReadAnnotationStampRead" (\fields -> VectorsPayloadCasesAnnotationStampReadAnnotationStampRead <$> (fields .: "payload") <*> optional fields "stamp" <* onlyMembers ["payload", "stamp"] fields)

instance ToJSON VectorsPayloadCasesAnnotationStampReadAnnotationStampRead where toJSON value = Object (KM.fromList (concat [[("payload", toJSON (vectorsPayloadCasesAnnotationStampReadAnnotationStampReadPayload value))], optionalPair "stamp" (vectorsPayloadCasesAnnotationStampReadAnnotationStampReadStamp value)]))

data VectorsPayloadCasesAnnotationStampRead = VectorsPayloadCasesAnnotationStampRead
  { vectorsPayloadCasesAnnotationStampReadWhy :: Text,
    vectorsPayloadCasesAnnotationStampReadAnnotationStampRead :: VectorsPayloadCasesAnnotationStampReadAnnotationStampRead
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesAnnotationStampRead where parseJSON = withObject "VectorsPayloadCasesAnnotationStampRead" (\fields -> VectorsPayloadCasesAnnotationStampRead <$> (fields .: "why") <*> (fields .: "annotationStampRead") <* onlyMembers ["why", "annotationStampRead"] fields)

instance ToJSON VectorsPayloadCasesAnnotationStampRead where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsPayloadCasesAnnotationStampReadWhy value))], [("annotationStampRead", toJSON (vectorsPayloadCasesAnnotationStampReadAnnotationStampRead value))]]))

data VectorsPayloadCasesCollection = VectorsPayloadCasesCollectionResources | VectorsPayloadCasesCollectionAnnotations deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesCollection where parseJSON = \value -> if value == String "resources" then pure VectorsPayloadCasesCollectionResources else if value == String "annotations" then pure VectorsPayloadCasesCollectionAnnotations else fail "unknown enumeration member"

instance ToJSON VectorsPayloadCasesCollection where
  toJSON VectorsPayloadCasesCollectionResources = String "resources"
  toJSON VectorsPayloadCasesCollectionAnnotations = String "annotations"

vectorsPayloadCasesCollectionText :: VectorsPayloadCasesCollection -> Text
vectorsPayloadCasesCollectionText VectorsPayloadCasesCollectionResources = "resources"
vectorsPayloadCasesCollectionText VectorsPayloadCasesCollectionAnnotations = "annotations"

data VectorsPayloadCasesResultReadPayload = VectorsPayloadCasesResultReadPayload
  { vectorsPayloadCasesResultReadPayloadResourceId :: Text,
    vectorsPayloadCasesResultReadPayloadChunkIndex :: Maybe Integer,
    vectorsPayloadCasesResultReadPayloadText :: Text,
    vectorsPayloadCasesResultReadPayloadContentChecksum :: Maybe Text,
    vectorsPayloadCasesResultReadPayloadMediaType :: Maybe Text,
    vectorsPayloadCasesResultReadPayloadEntityTypes :: [Text],
    vectorsPayloadCasesResultReadPayloadAnnotationId :: Maybe Text,
    vectorsPayloadCasesResultReadPayloadMotivation :: Maybe VectorsPayloadCasesMotivation,
    vectorsPayloadCasesResultReadPayloadMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesResultReadPayload where parseJSON = withObject "VectorsPayloadCasesResultReadPayload" (\fields -> VectorsPayloadCasesResultReadPayload <$> (fields .: "resourceId") <*> optional fields "chunkIndex" <*> (fields .: "text") <*> optional fields "contentChecksum" <*> optional fields "mediaType" <*> (fields .: "entityTypes") <*> optional fields "annotationId" <*> optional fields "motivation" <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["resourceId", "chunkIndex", "text", "contentChecksum", "mediaType", "entityTypes", "annotationId", "motivation", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesResultReadPayload where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (vectorsPayloadCasesResultReadPayloadResourceId value))], optionalPair "chunkIndex" (vectorsPayloadCasesResultReadPayloadChunkIndex value), [("text", toJSON (vectorsPayloadCasesResultReadPayloadText value))], optionalPair "contentChecksum" (vectorsPayloadCasesResultReadPayloadContentChecksum value), optionalPair "mediaType" (vectorsPayloadCasesResultReadPayloadMediaType value), [("entityTypes", toJSON (vectorsPayloadCasesResultReadPayloadEntityTypes value))], optionalPair "annotationId" (vectorsPayloadCasesResultReadPayloadAnnotationId value), optionalPair "motivation" (vectorsPayloadCasesResultReadPayloadMotivation value), if vectorsPayloadCasesResultReadPayloadMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesResultReadResult = VectorsPayloadCasesResultReadResult
  { vectorsPayloadCasesResultReadResultScore :: Scientific,
    vectorsPayloadCasesResultReadResultResourceId :: Text,
    vectorsPayloadCasesResultReadResultText :: Text,
    vectorsPayloadCasesResultReadResultEntityTypes :: [Text],
    vectorsPayloadCasesResultReadResultAnnotationId :: Maybe Text,
    vectorsPayloadCasesResultReadResultMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesResultReadResult where parseJSON = withObject "VectorsPayloadCasesResultReadResult" (\fields -> VectorsPayloadCasesResultReadResult <$> (fields .: "score") <*> (fields .: "resourceId") <*> (fields .: "text") <*> (fields .: "entityTypes") <*> optional fields "annotationId" <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["score", "resourceId", "text", "entityTypes", "annotationId", "machineRead"] fields)

instance ToJSON VectorsPayloadCasesResultReadResult where toJSON value = Object (KM.fromList (concat [[("score", toJSON (vectorsPayloadCasesResultReadResultScore value))], [("resourceId", toJSON (vectorsPayloadCasesResultReadResultResourceId value))], [("text", toJSON (vectorsPayloadCasesResultReadResultText value))], [("entityTypes", toJSON (vectorsPayloadCasesResultReadResultEntityTypes value))], optionalPair "annotationId" (vectorsPayloadCasesResultReadResultAnnotationId value), if vectorsPayloadCasesResultReadResultMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsPayloadCasesResultReadResultRead = VectorsPayloadCasesResultReadResultRead
  { vectorsPayloadCasesResultReadResultReadCollection :: VectorsPayloadCasesCollection,
    vectorsPayloadCasesResultReadResultReadPayload :: VectorsPayloadCasesResultReadPayload,
    vectorsPayloadCasesResultReadResultReadScore :: Scientific,
    vectorsPayloadCasesResultReadResultReadResult :: VectorsPayloadCasesResultReadResult
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesResultReadResultRead where parseJSON = withObject "VectorsPayloadCasesResultReadResultRead" (\fields -> VectorsPayloadCasesResultReadResultRead <$> (fields .: "collection") <*> (fields .: "payload") <*> (fields .: "score") <*> (fields .: "result") <* onlyMembers ["collection", "payload", "score", "result"] fields)

instance ToJSON VectorsPayloadCasesResultReadResultRead where toJSON value = Object (KM.fromList (concat [[("collection", toJSON (vectorsPayloadCasesResultReadResultReadCollection value))], [("payload", toJSON (vectorsPayloadCasesResultReadResultReadPayload value))], [("score", toJSON (vectorsPayloadCasesResultReadResultReadScore value))], [("result", toJSON (vectorsPayloadCasesResultReadResultReadResult value))]]))

data VectorsPayloadCasesResultRead = VectorsPayloadCasesResultRead
  { vectorsPayloadCasesResultReadWhy :: Text,
    vectorsPayloadCasesResultReadResultRead :: VectorsPayloadCasesResultReadResultRead
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesResultRead where parseJSON = withObject "VectorsPayloadCasesResultRead" (\fields -> VectorsPayloadCasesResultRead <$> (fields .: "why") <*> (fields .: "resultRead") <* onlyMembers ["why", "resultRead"] fields)

instance ToJSON VectorsPayloadCasesResultRead where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsPayloadCasesResultReadWhy value))], [("resultRead", toJSON (vectorsPayloadCasesResultReadResultRead value))]]))

data VectorsPayloadCasesNames = VectorsPayloadCasesNames
  { vectorsPayloadCasesNamesResources :: Text,
    vectorsPayloadCasesNamesAnnotations :: Text,
    vectorsPayloadCasesNamesDeclined :: Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesNames where parseJSON = withObject "VectorsPayloadCasesNames" (\fields -> VectorsPayloadCasesNames <$> (fields .: "resources") <*> (fields .: "annotations") <*> (fields .: "declined") <* onlyMembers ["resources", "annotations", "declined"] fields)

instance ToJSON VectorsPayloadCasesNames where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (vectorsPayloadCasesNamesResources value))], [("annotations", toJSON (vectorsPayloadCasesNamesAnnotations value))], [("declined", toJSON (vectorsPayloadCasesNamesDeclined value))]]))

data VectorsPayloadCasesCollectionsNamedCollectionsNamed = VectorsPayloadCasesCollectionsNamedCollectionsNamed
  { vectorsPayloadCasesCollectionsNamedCollectionsNamedKb :: Text,
    vectorsPayloadCasesCollectionsNamedCollectionsNamedNames :: VectorsPayloadCasesNames
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesCollectionsNamedCollectionsNamed where parseJSON = withObject "VectorsPayloadCasesCollectionsNamedCollectionsNamed" (\fields -> VectorsPayloadCasesCollectionsNamedCollectionsNamed <$> (fields .: "kb") <*> (fields .: "names") <* onlyMembers ["kb", "names"] fields)

instance ToJSON VectorsPayloadCasesCollectionsNamedCollectionsNamed where toJSON value = Object (KM.fromList (concat [[("kb", toJSON (vectorsPayloadCasesCollectionsNamedCollectionsNamedKb value))], [("names", toJSON (vectorsPayloadCasesCollectionsNamedCollectionsNamedNames value))]]))

data VectorsPayloadCasesCollectionsNamed = VectorsPayloadCasesCollectionsNamed
  { vectorsPayloadCasesCollectionsNamedWhy :: Text,
    vectorsPayloadCasesCollectionsNamedCollectionsNamed :: VectorsPayloadCasesCollectionsNamedCollectionsNamed
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesCollectionsNamed where parseJSON = withObject "VectorsPayloadCasesCollectionsNamed" (\fields -> VectorsPayloadCasesCollectionsNamed <$> (fields .: "why") <*> (fields .: "collectionsNamed") <* onlyMembers ["why", "collectionsNamed"] fields)

instance ToJSON VectorsPayloadCasesCollectionsNamed where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsPayloadCasesCollectionsNamedWhy value))], [("collectionsNamed", toJSON (vectorsPayloadCasesCollectionsNamedCollectionsNamed value))]]))

data VectorsPayloadCasesCasesItem = VectorsPayloadCasesCasesItemResourceStored VectorsPayloadCasesResourceStored | VectorsPayloadCasesCasesItemAnnotationStored VectorsPayloadCasesAnnotationStored | VectorsPayloadCasesCasesItemDeclineStored VectorsPayloadCasesDeclineStored | VectorsPayloadCasesCasesItemStampRead VectorsPayloadCasesStampRead | VectorsPayloadCasesCasesItemAnnotationStampRead VectorsPayloadCasesAnnotationStampRead | VectorsPayloadCasesCasesItemResultRead VectorsPayloadCasesResultRead | VectorsPayloadCasesCasesItemCollectionsNamed VectorsPayloadCasesCollectionsNamed deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesCasesItem where parseJSON = \value -> readMember "VectorsPayloadCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "resourceStored"], signatureAllowed = Just ["why", "resourceStored"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], VectorsPayloadCasesCasesItemResourceStored <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "annotationStored"], signatureAllowed = Just ["why", "annotationStored"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], VectorsPayloadCasesCasesItemAnnotationStored <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "declineStored"], signatureAllowed = Just ["why", "declineStored"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], VectorsPayloadCasesCasesItemDeclineStored <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "stampRead"], signatureAllowed = Just ["why", "stampRead"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], VectorsPayloadCasesCasesItemStampRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "annotationStampRead"], signatureAllowed = Just ["why", "annotationStampRead"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], VectorsPayloadCasesCasesItemAnnotationStampRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "resultRead"], signatureAllowed = Just ["why", "resultRead"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], VectorsPayloadCasesCasesItemResultRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "collectionsNamed"], signatureAllowed = Just ["why", "collectionsNamed"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], VectorsPayloadCasesCasesItemCollectionsNamed <$> parseJSON value)] value

instance ToJSON VectorsPayloadCasesCasesItem where
  toJSON (VectorsPayloadCasesCasesItemResourceStored value) = toJSON value
  toJSON (VectorsPayloadCasesCasesItemAnnotationStored value) = toJSON value
  toJSON (VectorsPayloadCasesCasesItemDeclineStored value) = toJSON value
  toJSON (VectorsPayloadCasesCasesItemStampRead value) = toJSON value
  toJSON (VectorsPayloadCasesCasesItemAnnotationStampRead value) = toJSON value
  toJSON (VectorsPayloadCasesCasesItemResultRead value) = toJSON value
  toJSON (VectorsPayloadCasesCasesItemCollectionsNamed value) = toJSON value

data VectorsPayloadCasesTable = VectorsPayloadCasesTable
  { vectorsPayloadCasesTableComment :: Text,
    vectorsPayloadCasesTableCollections :: VectorsPayloadCasesCollections,
    vectorsPayloadCasesTableCases :: [VectorsPayloadCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON VectorsPayloadCasesTable where parseJSON = withObject "VectorsPayloadCasesTable" (\fields -> VectorsPayloadCasesTable <$> (fields .: "$comment") <*> (fields .: "collections") <*> (fields .: "cases") <* onlyMembers ["$comment", "collections", "cases"] fields)

instance ToJSON VectorsPayloadCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (vectorsPayloadCasesTableComment value))], [("collections", toJSON (vectorsPayloadCasesTableCollections value))], [("cases", toJSON (vectorsPayloadCasesTableCases value))]]))

data VectorsStoreCasesChunksItem = VectorsStoreCasesChunksItem
  { vectorsStoreCasesChunksItemIndex :: Integer,
    vectorsStoreCasesChunksItemText :: Text,
    vectorsStoreCasesChunksItemEmbedding :: [Scientific]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesChunksItem where parseJSON = withObject "VectorsStoreCasesChunksItem" (\fields -> VectorsStoreCasesChunksItem <$> (fields .: "index") <*> (fields .: "text") <*> (fields .: "embedding") <* onlyMembers ["index", "text", "embedding"] fields)

instance ToJSON VectorsStoreCasesChunksItem where toJSON value = Object (KM.fromList (concat [[("index", toJSON (vectorsStoreCasesChunksItemIndex value))], [("text", toJSON (vectorsStoreCasesChunksItemText value))], [("embedding", toJSON (vectorsStoreCasesChunksItemEmbedding value))]]))

data VectorsStoreCasesResourcePut = VectorsStoreCasesResourcePut
  { vectorsStoreCasesResourcePutResourceId :: Text,
    vectorsStoreCasesResourcePutChunks :: [VectorsStoreCasesChunksItem],
    vectorsStoreCasesResourcePutContentChecksum :: Text,
    vectorsStoreCasesResourcePutMediaType :: Text,
    vectorsStoreCasesResourcePutEntityTypes :: [Text],
    vectorsStoreCasesResourcePutMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesResourcePut where parseJSON = withObject "VectorsStoreCasesResourcePut" (\fields -> VectorsStoreCasesResourcePut <$> (fields .: "resourceId") <*> (fields .: "chunks") <*> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* constant fields "write" (String "resourcePut") <* onlyMembers ["write", "resourceId", "chunks", "contentChecksum", "mediaType", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsStoreCasesResourcePut where toJSON value = Object (KM.fromList (concat [[("write", String "resourcePut")], [("resourceId", toJSON (vectorsStoreCasesResourcePutResourceId value))], [("chunks", toJSON (vectorsStoreCasesResourcePutChunks value))], [("contentChecksum", toJSON (vectorsStoreCasesResourcePutContentChecksum value))], [("mediaType", toJSON (vectorsStoreCasesResourcePutMediaType value))], [("entityTypes", toJSON (vectorsStoreCasesResourcePutEntityTypes value))], if vectorsStoreCasesResourcePutMachineRead value then [("machineRead", Bool True)] else []]))

vectorsStoreCasesResourcePutWrite :: VectorsStoreCasesResourcePut -> Text
vectorsStoreCasesResourcePutWrite _ = "resourcePut"

data VectorsStoreCasesMotivation = VectorsStoreCasesMotivationAssessing | VectorsStoreCasesMotivationCommenting | VectorsStoreCasesMotivationHighlighting | VectorsStoreCasesMotivationLinking | VectorsStoreCasesMotivationTagging deriving (Eq, Show)

instance FromJSON VectorsStoreCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure VectorsStoreCasesMotivationAssessing else if value == String "commenting" then pure VectorsStoreCasesMotivationCommenting else if value == String "highlighting" then pure VectorsStoreCasesMotivationHighlighting else if value == String "linking" then pure VectorsStoreCasesMotivationLinking else if value == String "tagging" then pure VectorsStoreCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON VectorsStoreCasesMotivation where
  toJSON VectorsStoreCasesMotivationAssessing = String "assessing"
  toJSON VectorsStoreCasesMotivationCommenting = String "commenting"
  toJSON VectorsStoreCasesMotivationHighlighting = String "highlighting"
  toJSON VectorsStoreCasesMotivationLinking = String "linking"
  toJSON VectorsStoreCasesMotivationTagging = String "tagging"

vectorsStoreCasesMotivationText :: VectorsStoreCasesMotivation -> Text
vectorsStoreCasesMotivationText VectorsStoreCasesMotivationAssessing = "assessing"
vectorsStoreCasesMotivationText VectorsStoreCasesMotivationCommenting = "commenting"
vectorsStoreCasesMotivationText VectorsStoreCasesMotivationHighlighting = "highlighting"
vectorsStoreCasesMotivationText VectorsStoreCasesMotivationLinking = "linking"
vectorsStoreCasesMotivationText VectorsStoreCasesMotivationTagging = "tagging"

data VectorsStoreCasesAnnotationPut = VectorsStoreCasesAnnotationPut
  { vectorsStoreCasesAnnotationPutAnnotationId :: Text,
    vectorsStoreCasesAnnotationPutResourceId :: Text,
    vectorsStoreCasesAnnotationPutMotivation :: VectorsStoreCasesMotivation,
    vectorsStoreCasesAnnotationPutEntityTypes :: [Text],
    vectorsStoreCasesAnnotationPutText :: Text,
    vectorsStoreCasesAnnotationPutEmbedding :: [Scientific],
    vectorsStoreCasesAnnotationPutMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationPut where parseJSON = withObject "VectorsStoreCasesAnnotationPut" (\fields -> VectorsStoreCasesAnnotationPut <$> (fields .: "annotationId") <*> (fields .: "resourceId") <*> (fields .: "motivation") <*> (fields .: "entityTypes") <*> (fields .: "text") <*> (fields .: "embedding") <*> statedConstant fields "machineRead" (Bool True) <* constant fields "write" (String "annotationPut") <* onlyMembers ["write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding", "machineRead"] fields)

instance ToJSON VectorsStoreCasesAnnotationPut where toJSON value = Object (KM.fromList (concat [[("write", String "annotationPut")], [("annotationId", toJSON (vectorsStoreCasesAnnotationPutAnnotationId value))], [("resourceId", toJSON (vectorsStoreCasesAnnotationPutResourceId value))], [("motivation", toJSON (vectorsStoreCasesAnnotationPutMotivation value))], [("entityTypes", toJSON (vectorsStoreCasesAnnotationPutEntityTypes value))], [("text", toJSON (vectorsStoreCasesAnnotationPutText value))], [("embedding", toJSON (vectorsStoreCasesAnnotationPutEmbedding value))], if vectorsStoreCasesAnnotationPutMachineRead value then [("machineRead", Bool True)] else []]))

vectorsStoreCasesAnnotationPutWrite :: VectorsStoreCasesAnnotationPut -> Text
vectorsStoreCasesAnnotationPutWrite _ = "annotationPut"

data VectorsStoreCasesEntityTypesRewritten = VectorsStoreCasesEntityTypesRewritten
  { vectorsStoreCasesEntityTypesRewrittenResourceId :: Text,
    vectorsStoreCasesEntityTypesRewrittenEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesEntityTypesRewritten where parseJSON = withObject "VectorsStoreCasesEntityTypesRewritten" (\fields -> VectorsStoreCasesEntityTypesRewritten <$> (fields .: "resourceId") <*> (fields .: "entityTypes") <* constant fields "write" (String "entityTypesRewritten") <* onlyMembers ["write", "resourceId", "entityTypes"] fields)

instance ToJSON VectorsStoreCasesEntityTypesRewritten where toJSON value = Object (KM.fromList (concat [[("write", String "entityTypesRewritten")], [("resourceId", toJSON (vectorsStoreCasesEntityTypesRewrittenResourceId value))], [("entityTypes", toJSON (vectorsStoreCasesEntityTypesRewrittenEntityTypes value))]]))

vectorsStoreCasesEntityTypesRewrittenWrite :: VectorsStoreCasesEntityTypesRewritten -> Text
vectorsStoreCasesEntityTypesRewrittenWrite _ = "entityTypesRewritten"

data VectorsStoreCasesAnnotationEntityTypesRewritten = VectorsStoreCasesAnnotationEntityTypesRewritten
  { vectorsStoreCasesAnnotationEntityTypesRewrittenAnnotationId :: Text,
    vectorsStoreCasesAnnotationEntityTypesRewrittenEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationEntityTypesRewritten where parseJSON = withObject "VectorsStoreCasesAnnotationEntityTypesRewritten" (\fields -> VectorsStoreCasesAnnotationEntityTypesRewritten <$> (fields .: "annotationId") <*> (fields .: "entityTypes") <* constant fields "write" (String "annotationEntityTypesRewritten") <* onlyMembers ["write", "annotationId", "entityTypes"] fields)

instance ToJSON VectorsStoreCasesAnnotationEntityTypesRewritten where toJSON value = Object (KM.fromList (concat [[("write", String "annotationEntityTypesRewritten")], [("annotationId", toJSON (vectorsStoreCasesAnnotationEntityTypesRewrittenAnnotationId value))], [("entityTypes", toJSON (vectorsStoreCasesAnnotationEntityTypesRewrittenEntityTypes value))]]))

vectorsStoreCasesAnnotationEntityTypesRewrittenWrite :: VectorsStoreCasesAnnotationEntityTypesRewritten -> Text
vectorsStoreCasesAnnotationEntityTypesRewrittenWrite _ = "annotationEntityTypesRewritten"

data VectorsStoreCasesResourceDeleted = VectorsStoreCasesResourceDeleted
  { vectorsStoreCasesResourceDeletedResourceId :: Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesResourceDeleted where parseJSON = withObject "VectorsStoreCasesResourceDeleted" (\fields -> VectorsStoreCasesResourceDeleted <$> (fields .: "resourceId") <* constant fields "write" (String "resourceDeleted") <* onlyMembers ["write", "resourceId"] fields)

instance ToJSON VectorsStoreCasesResourceDeleted where toJSON value = Object (KM.fromList (concat [[("write", String "resourceDeleted")], [("resourceId", toJSON (vectorsStoreCasesResourceDeletedResourceId value))]]))

vectorsStoreCasesResourceDeletedWrite :: VectorsStoreCasesResourceDeleted -> Text
vectorsStoreCasesResourceDeletedWrite _ = "resourceDeleted"

data VectorsStoreCasesAnnotationDeleted = VectorsStoreCasesAnnotationDeleted
  { vectorsStoreCasesAnnotationDeletedAnnotationId :: Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationDeleted where parseJSON = withObject "VectorsStoreCasesAnnotationDeleted" (\fields -> VectorsStoreCasesAnnotationDeleted <$> (fields .: "annotationId") <* constant fields "write" (String "annotationDeleted") <* onlyMembers ["write", "annotationId"] fields)

instance ToJSON VectorsStoreCasesAnnotationDeleted where toJSON value = Object (KM.fromList (concat [[("write", String "annotationDeleted")], [("annotationId", toJSON (vectorsStoreCasesAnnotationDeletedAnnotationId value))]]))

vectorsStoreCasesAnnotationDeletedWrite :: VectorsStoreCasesAnnotationDeleted -> Text
vectorsStoreCasesAnnotationDeletedWrite _ = "annotationDeleted"

data VectorsStoreCasesAnnotationsOfResourceDeleted = VectorsStoreCasesAnnotationsOfResourceDeleted
  { vectorsStoreCasesAnnotationsOfResourceDeletedResourceId :: Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationsOfResourceDeleted where parseJSON = withObject "VectorsStoreCasesAnnotationsOfResourceDeleted" (\fields -> VectorsStoreCasesAnnotationsOfResourceDeleted <$> (fields .: "resourceId") <* constant fields "write" (String "annotationsOfResourceDeleted") <* onlyMembers ["write", "resourceId"] fields)

instance ToJSON VectorsStoreCasesAnnotationsOfResourceDeleted where toJSON value = Object (KM.fromList (concat [[("write", String "annotationsOfResourceDeleted")], [("resourceId", toJSON (vectorsStoreCasesAnnotationsOfResourceDeletedResourceId value))]]))

vectorsStoreCasesAnnotationsOfResourceDeletedWrite :: VectorsStoreCasesAnnotationsOfResourceDeleted -> Text
vectorsStoreCasesAnnotationsOfResourceDeletedWrite _ = "annotationsOfResourceDeleted"

data VectorsStoreCasesResourceDeclined = VectorsStoreCasesResourceDeclined
  { vectorsStoreCasesResourceDeclinedResourceId :: Text,
    vectorsStoreCasesResourceDeclinedContentChecksum :: Text,
    vectorsStoreCasesResourceDeclinedMediaType :: Text,
    vectorsStoreCasesResourceDeclinedReason :: Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesResourceDeclined where parseJSON = withObject "VectorsStoreCasesResourceDeclined" (\fields -> VectorsStoreCasesResourceDeclined <$> (fields .: "resourceId") <*> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "reason") <* constant fields "write" (String "resourceDeclined") <* onlyMembers ["write", "resourceId", "contentChecksum", "mediaType", "reason"] fields)

instance ToJSON VectorsStoreCasesResourceDeclined where toJSON value = Object (KM.fromList (concat [[("write", String "resourceDeclined")], [("resourceId", toJSON (vectorsStoreCasesResourceDeclinedResourceId value))], [("contentChecksum", toJSON (vectorsStoreCasesResourceDeclinedContentChecksum value))], [("mediaType", toJSON (vectorsStoreCasesResourceDeclinedMediaType value))], [("reason", toJSON (vectorsStoreCasesResourceDeclinedReason value))]]))

vectorsStoreCasesResourceDeclinedWrite :: VectorsStoreCasesResourceDeclined -> Text
vectorsStoreCasesResourceDeclinedWrite _ = "resourceDeclined"

data VectorsStoreCasesMadeAnew = VectorsStoreCasesMadeAnew
  { vectorsStoreCasesMadeAnewStamp :: KM.KeyMap Value
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesMadeAnew where parseJSON = withObject "VectorsStoreCasesMadeAnew" (\fields -> VectorsStoreCasesMadeAnew <$> (fields .: "stamp") <* constant fields "write" (String "madeAnew") <* onlyMembers ["write", "stamp"] fields)

instance ToJSON VectorsStoreCasesMadeAnew where toJSON value = Object (KM.fromList (concat [[("write", String "madeAnew")], [("stamp", toJSON (vectorsStoreCasesMadeAnewStamp value))]]))

vectorsStoreCasesMadeAnewWrite :: VectorsStoreCasesMadeAnew -> Text
vectorsStoreCasesMadeAnewWrite _ = "madeAnew"

data VectorsStoreCasesWritesItem = VectorsStoreCasesWritesItemResourcePut VectorsStoreCasesResourcePut | VectorsStoreCasesWritesItemAnnotationPut VectorsStoreCasesAnnotationPut | VectorsStoreCasesWritesItemEntityTypesRewritten VectorsStoreCasesEntityTypesRewritten | VectorsStoreCasesWritesItemAnnotationEntityTypesRewritten VectorsStoreCasesAnnotationEntityTypesRewritten | VectorsStoreCasesWritesItemResourceDeleted VectorsStoreCasesResourceDeleted | VectorsStoreCasesWritesItemAnnotationDeleted VectorsStoreCasesAnnotationDeleted | VectorsStoreCasesWritesItemAnnotationsOfResourceDeleted VectorsStoreCasesAnnotationsOfResourceDeleted | VectorsStoreCasesWritesItemResourceDeclined VectorsStoreCasesResourceDeclined | VectorsStoreCasesWritesItemMadeAnew VectorsStoreCasesMadeAnew deriving (Eq, Show)

instance FromJSON VectorsStoreCasesWritesItem where parseJSON = \value -> readMember "VectorsStoreCasesWritesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "resourceId", "chunks", "contentChecksum", "mediaType", "entityTypes"], signatureAllowed = Just ["write", "resourceId", "chunks", "contentChecksum", "mediaType", "entityTypes", "machineRead"], signatureFixed = [("write", [String "resourcePut"]), ("machineRead", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemResourcePut <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding"], signatureAllowed = Just ["write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding", "machineRead"], signatureFixed = [("write", [String "annotationPut"]), ("machineRead", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemAnnotationPut <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "resourceId", "entityTypes"], signatureAllowed = Just ["write", "resourceId", "entityTypes"], signatureFixed = [("write", [String "entityTypesRewritten"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemEntityTypesRewritten <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "annotationId", "entityTypes"], signatureAllowed = Just ["write", "annotationId", "entityTypes"], signatureFixed = [("write", [String "annotationEntityTypesRewritten"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemAnnotationEntityTypesRewritten <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "resourceId"], signatureAllowed = Just ["write", "resourceId"], signatureFixed = [("write", [String "resourceDeleted"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemResourceDeleted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "annotationId"], signatureAllowed = Just ["write", "annotationId"], signatureFixed = [("write", [String "annotationDeleted"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemAnnotationDeleted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "resourceId"], signatureAllowed = Just ["write", "resourceId"], signatureFixed = [("write", [String "annotationsOfResourceDeleted"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemAnnotationsOfResourceDeleted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "resourceId", "contentChecksum", "mediaType", "reason"], signatureAllowed = Just ["write", "resourceId", "contentChecksum", "mediaType", "reason"], signatureFixed = [("write", [String "resourceDeclined"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemResourceDeclined <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["write", "stamp"], signatureAllowed = Just ["write", "stamp"], signatureFixed = [("write", [String "madeAnew"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesWritesItemMadeAnew <$> parseJSON value)] value

instance ToJSON VectorsStoreCasesWritesItem where
  toJSON (VectorsStoreCasesWritesItemResourcePut value) = toJSON value
  toJSON (VectorsStoreCasesWritesItemAnnotationPut value) = toJSON value
  toJSON (VectorsStoreCasesWritesItemEntityTypesRewritten value) = toJSON value
  toJSON (VectorsStoreCasesWritesItemAnnotationEntityTypesRewritten value) = toJSON value
  toJSON (VectorsStoreCasesWritesItemResourceDeleted value) = toJSON value
  toJSON (VectorsStoreCasesWritesItemAnnotationDeleted value) = toJSON value
  toJSON (VectorsStoreCasesWritesItemAnnotationsOfResourceDeleted value) = toJSON value
  toJSON (VectorsStoreCasesWritesItemResourceDeclined value) = toJSON value
  toJSON (VectorsStoreCasesWritesItemMadeAnew value) = toJSON value

data VectorsStoreCasesFilter = VectorsStoreCasesFilter
  { vectorsStoreCasesFilterEntityTypes :: Maybe [Text],
    vectorsStoreCasesFilterExcludeEntityTypes :: Maybe [Text],
    vectorsStoreCasesFilterResourceId :: Maybe Text,
    vectorsStoreCasesFilterExcludeResourceId :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesFilter where parseJSON = withObject "VectorsStoreCasesFilter" (\fields -> VectorsStoreCasesFilter <$> optional fields "entityTypes" <*> optional fields "excludeEntityTypes" <*> optional fields "resourceId" <*> optional fields "excludeResourceId" <* onlyMembers ["entityTypes", "excludeEntityTypes", "resourceId", "excludeResourceId"] fields)

instance ToJSON VectorsStoreCasesFilter where toJSON value = Object (KM.fromList (concat [optionalPair "entityTypes" (vectorsStoreCasesFilterEntityTypes value), optionalPair "excludeEntityTypes" (vectorsStoreCasesFilterExcludeEntityTypes value), optionalPair "resourceId" (vectorsStoreCasesFilterResourceId value), optionalPair "excludeResourceId" (vectorsStoreCasesFilterExcludeResourceId value)]))

data VectorsStoreCasesAnswersItem = VectorsStoreCasesAnswersItem
  { vectorsStoreCasesAnswersItemScore :: Scientific,
    vectorsStoreCasesAnswersItemResourceId :: Text,
    vectorsStoreCasesAnswersItemText :: Text,
    vectorsStoreCasesAnswersItemEntityTypes :: [Text],
    vectorsStoreCasesAnswersItemMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnswersItem where parseJSON = withObject "VectorsStoreCasesAnswersItem" (\fields -> VectorsStoreCasesAnswersItem <$> (fields .: "score") <*> (fields .: "resourceId") <*> (fields .: "text") <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["score", "resourceId", "text", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsStoreCasesAnswersItem where toJSON value = Object (KM.fromList (concat [[("score", toJSON (vectorsStoreCasesAnswersItemScore value))], [("resourceId", toJSON (vectorsStoreCasesAnswersItemResourceId value))], [("text", toJSON (vectorsStoreCasesAnswersItemText value))], [("entityTypes", toJSON (vectorsStoreCasesAnswersItemEntityTypes value))], if vectorsStoreCasesAnswersItemMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsStoreCasesResourcesSearched = VectorsStoreCasesResourcesSearched
  { vectorsStoreCasesResourcesSearchedEmbedding :: [Scientific],
    vectorsStoreCasesResourcesSearchedLimit :: Integer,
    vectorsStoreCasesResourcesSearchedScoreThreshold :: Maybe Scientific,
    vectorsStoreCasesResourcesSearchedFilter :: Maybe VectorsStoreCasesFilter,
    vectorsStoreCasesResourcesSearchedAnswers :: [VectorsStoreCasesAnswersItem]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesResourcesSearched where parseJSON = withObject "VectorsStoreCasesResourcesSearched" (\fields -> VectorsStoreCasesResourcesSearched <$> (fields .: "embedding") <*> (fields .: "limit") <*> optional fields "scoreThreshold" <*> optional fields "filter" <*> (fields .: "answers") <* constant fields "read" (String "resourcesSearched") <* onlyMembers ["read", "embedding", "limit", "scoreThreshold", "filter", "answers"] fields)

instance ToJSON VectorsStoreCasesResourcesSearched where toJSON value = Object (KM.fromList (concat [[("read", String "resourcesSearched")], [("embedding", toJSON (vectorsStoreCasesResourcesSearchedEmbedding value))], [("limit", toJSON (vectorsStoreCasesResourcesSearchedLimit value))], optionalPair "scoreThreshold" (vectorsStoreCasesResourcesSearchedScoreThreshold value), optionalPair "filter" (vectorsStoreCasesResourcesSearchedFilter value), [("answers", toJSON (vectorsStoreCasesResourcesSearchedAnswers value))]]))

vectorsStoreCasesResourcesSearchedRead :: VectorsStoreCasesResourcesSearched -> Text
vectorsStoreCasesResourcesSearchedRead _ = "resourcesSearched"

data VectorsStoreCasesAnnotationsSearchedFilter = VectorsStoreCasesAnnotationsSearchedFilter
  { vectorsStoreCasesAnnotationsSearchedFilterMotivation :: Maybe VectorsStoreCasesMotivation,
    vectorsStoreCasesAnnotationsSearchedFilterEntityTypes :: Maybe [Text],
    vectorsStoreCasesAnnotationsSearchedFilterExcludeEntityTypes :: Maybe [Text],
    vectorsStoreCasesAnnotationsSearchedFilterResourceId :: Maybe Text,
    vectorsStoreCasesAnnotationsSearchedFilterExcludeResourceId :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationsSearchedFilter where parseJSON = withObject "VectorsStoreCasesAnnotationsSearchedFilter" (\fields -> VectorsStoreCasesAnnotationsSearchedFilter <$> optional fields "motivation" <*> optional fields "entityTypes" <*> optional fields "excludeEntityTypes" <*> optional fields "resourceId" <*> optional fields "excludeResourceId" <* onlyMembers ["motivation", "entityTypes", "excludeEntityTypes", "resourceId", "excludeResourceId"] fields)

instance ToJSON VectorsStoreCasesAnnotationsSearchedFilter where toJSON value = Object (KM.fromList (concat [optionalPair "motivation" (vectorsStoreCasesAnnotationsSearchedFilterMotivation value), optionalPair "entityTypes" (vectorsStoreCasesAnnotationsSearchedFilterEntityTypes value), optionalPair "excludeEntityTypes" (vectorsStoreCasesAnnotationsSearchedFilterExcludeEntityTypes value), optionalPair "resourceId" (vectorsStoreCasesAnnotationsSearchedFilterResourceId value), optionalPair "excludeResourceId" (vectorsStoreCasesAnnotationsSearchedFilterExcludeResourceId value)]))

data VectorsStoreCasesAnnotationsSearchedAnswersItem = VectorsStoreCasesAnnotationsSearchedAnswersItem
  { vectorsStoreCasesAnnotationsSearchedAnswersItemScore :: Scientific,
    vectorsStoreCasesAnnotationsSearchedAnswersItemResourceId :: Text,
    vectorsStoreCasesAnnotationsSearchedAnswersItemAnnotationId :: Text,
    vectorsStoreCasesAnnotationsSearchedAnswersItemText :: Text,
    vectorsStoreCasesAnnotationsSearchedAnswersItemEntityTypes :: [Text],
    vectorsStoreCasesAnnotationsSearchedAnswersItemMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationsSearchedAnswersItem where parseJSON = withObject "VectorsStoreCasesAnnotationsSearchedAnswersItem" (\fields -> VectorsStoreCasesAnnotationsSearchedAnswersItem <$> (fields .: "score") <*> (fields .: "resourceId") <*> (fields .: "annotationId") <*> (fields .: "text") <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["score", "resourceId", "annotationId", "text", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsStoreCasesAnnotationsSearchedAnswersItem where toJSON value = Object (KM.fromList (concat [[("score", toJSON (vectorsStoreCasesAnnotationsSearchedAnswersItemScore value))], [("resourceId", toJSON (vectorsStoreCasesAnnotationsSearchedAnswersItemResourceId value))], [("annotationId", toJSON (vectorsStoreCasesAnnotationsSearchedAnswersItemAnnotationId value))], [("text", toJSON (vectorsStoreCasesAnnotationsSearchedAnswersItemText value))], [("entityTypes", toJSON (vectorsStoreCasesAnnotationsSearchedAnswersItemEntityTypes value))], if vectorsStoreCasesAnnotationsSearchedAnswersItemMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsStoreCasesAnnotationsSearched = VectorsStoreCasesAnnotationsSearched
  { vectorsStoreCasesAnnotationsSearchedEmbedding :: [Scientific],
    vectorsStoreCasesAnnotationsSearchedLimit :: Integer,
    vectorsStoreCasesAnnotationsSearchedScoreThreshold :: Maybe Scientific,
    vectorsStoreCasesAnnotationsSearchedFilter :: Maybe VectorsStoreCasesAnnotationsSearchedFilter,
    vectorsStoreCasesAnnotationsSearchedAnswers :: [VectorsStoreCasesAnnotationsSearchedAnswersItem]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationsSearched where parseJSON = withObject "VectorsStoreCasesAnnotationsSearched" (\fields -> VectorsStoreCasesAnnotationsSearched <$> (fields .: "embedding") <*> (fields .: "limit") <*> optional fields "scoreThreshold" <*> optional fields "filter" <*> (fields .: "answers") <* constant fields "read" (String "annotationsSearched") <* onlyMembers ["read", "embedding", "limit", "scoreThreshold", "filter", "answers"] fields)

instance ToJSON VectorsStoreCasesAnnotationsSearched where toJSON value = Object (KM.fromList (concat [[("read", String "annotationsSearched")], [("embedding", toJSON (vectorsStoreCasesAnnotationsSearchedEmbedding value))], [("limit", toJSON (vectorsStoreCasesAnnotationsSearchedLimit value))], optionalPair "scoreThreshold" (vectorsStoreCasesAnnotationsSearchedScoreThreshold value), optionalPair "filter" (vectorsStoreCasesAnnotationsSearchedFilter value), [("answers", toJSON (vectorsStoreCasesAnnotationsSearchedAnswers value))]]))

vectorsStoreCasesAnnotationsSearchedRead :: VectorsStoreCasesAnnotationsSearched -> Text
vectorsStoreCasesAnnotationsSearchedRead _ = "annotationsSearched"

data VectorsStoreCasesSearchedByResource = VectorsStoreCasesSearchedByResource
  { vectorsStoreCasesSearchedByResourceResourceId :: Text,
    vectorsStoreCasesSearchedByResourceLimit :: Integer,
    vectorsStoreCasesSearchedByResourceScoreThreshold :: Maybe Scientific,
    vectorsStoreCasesSearchedByResourceFilter :: Maybe VectorsStoreCasesFilter,
    vectorsStoreCasesSearchedByResourceAnswers :: [VectorsStoreCasesAnswersItem]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesSearchedByResource where parseJSON = withObject "VectorsStoreCasesSearchedByResource" (\fields -> VectorsStoreCasesSearchedByResource <$> (fields .: "resourceId") <*> (fields .: "limit") <*> optional fields "scoreThreshold" <*> optional fields "filter" <*> (fields .: "answers") <* constant fields "read" (String "searchedByResource") <* onlyMembers ["read", "resourceId", "limit", "scoreThreshold", "filter", "answers"] fields)

instance ToJSON VectorsStoreCasesSearchedByResource where toJSON value = Object (KM.fromList (concat [[("read", String "searchedByResource")], [("resourceId", toJSON (vectorsStoreCasesSearchedByResourceResourceId value))], [("limit", toJSON (vectorsStoreCasesSearchedByResourceLimit value))], optionalPair "scoreThreshold" (vectorsStoreCasesSearchedByResourceScoreThreshold value), optionalPair "filter" (vectorsStoreCasesSearchedByResourceFilter value), [("answers", toJSON (vectorsStoreCasesSearchedByResourceAnswers value))]]))

vectorsStoreCasesSearchedByResourceRead :: VectorsStoreCasesSearchedByResource -> Text
vectorsStoreCasesSearchedByResourceRead _ = "searchedByResource"

data VectorsStoreCasesCounted = VectorsStoreCasesCounted
  { vectorsStoreCasesCountedAnswers :: Integer
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesCounted where parseJSON = withObject "VectorsStoreCasesCounted" (\fields -> VectorsStoreCasesCounted <$> (fields .: "answers") <* constant fields "read" (String "counted") <* onlyMembers ["read", "answers"] fields)

instance ToJSON VectorsStoreCasesCounted where toJSON value = Object (KM.fromList (concat [[("read", String "counted")], [("answers", toJSON (vectorsStoreCasesCountedAnswers value))]]))

vectorsStoreCasesCountedRead :: VectorsStoreCasesCounted -> Text
vectorsStoreCasesCountedRead _ = "counted"

data VectorsStoreCasesAnswersValue = VectorsStoreCasesAnswersValue
  { vectorsStoreCasesAnswersValueContentChecksum :: Text,
    vectorsStoreCasesAnswersValueMediaType :: Text,
    vectorsStoreCasesAnswersValueEntityTypes :: [Text],
    vectorsStoreCasesAnswersValueMachineRead :: Bool
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnswersValue where parseJSON = withObject "VectorsStoreCasesAnswersValue" (\fields -> VectorsStoreCasesAnswersValue <$> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "entityTypes") <*> statedConstant fields "machineRead" (Bool True) <* onlyMembers ["contentChecksum", "mediaType", "entityTypes", "machineRead"] fields)

instance ToJSON VectorsStoreCasesAnswersValue where toJSON value = Object (KM.fromList (concat [[("contentChecksum", toJSON (vectorsStoreCasesAnswersValueContentChecksum value))], [("mediaType", toJSON (vectorsStoreCasesAnswersValueMediaType value))], [("entityTypes", toJSON (vectorsStoreCasesAnswersValueEntityTypes value))], if vectorsStoreCasesAnswersValueMachineRead value then [("machineRead", Bool True)] else []]))

data VectorsStoreCasesStampsListed = VectorsStoreCasesStampsListed
  { vectorsStoreCasesStampsListedAnswers :: KM.KeyMap VectorsStoreCasesAnswersValue
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesStampsListed where parseJSON = withObject "VectorsStoreCasesStampsListed" (\fields -> VectorsStoreCasesStampsListed <$> (fields .: "answers") <* constant fields "read" (String "stampsListed") <* onlyMembers ["read", "answers"] fields)

instance ToJSON VectorsStoreCasesStampsListed where toJSON value = Object (KM.fromList (concat [[("read", String "stampsListed")], [("answers", toJSON (vectorsStoreCasesStampsListedAnswers value))]]))

vectorsStoreCasesStampsListedRead :: VectorsStoreCasesStampsListed -> Text
vectorsStoreCasesStampsListedRead _ = "stampsListed"

data VectorsStoreCasesStampRead = VectorsStoreCasesStampRead
  { vectorsStoreCasesStampReadResourceId :: Text,
    vectorsStoreCasesStampReadAnswers :: Maybe VectorsStoreCasesAnswersValue
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesStampRead where parseJSON = withObject "VectorsStoreCasesStampRead" (\fields -> VectorsStoreCasesStampRead <$> (fields .: "resourceId") <*> optional fields "answers" <* constant fields "read" (String "stampRead") <* onlyMembers ["read", "resourceId", "answers"] fields)

instance ToJSON VectorsStoreCasesStampRead where toJSON value = Object (KM.fromList (concat [[("read", String "stampRead")], [("resourceId", toJSON (vectorsStoreCasesStampReadResourceId value))], optionalPair "answers" (vectorsStoreCasesStampReadAnswers value)]))

vectorsStoreCasesStampReadRead :: VectorsStoreCasesStampRead -> Text
vectorsStoreCasesStampReadRead _ = "stampRead"

data VectorsStoreCasesAnnotationStampsListedAnswersValue = VectorsStoreCasesAnnotationStampsListedAnswersValue
  { vectorsStoreCasesAnnotationStampsListedAnswersValueResourceId :: Text,
    vectorsStoreCasesAnnotationStampsListedAnswersValueEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationStampsListedAnswersValue where parseJSON = withObject "VectorsStoreCasesAnnotationStampsListedAnswersValue" (\fields -> VectorsStoreCasesAnnotationStampsListedAnswersValue <$> (fields .: "resourceId") <*> (fields .: "entityTypes") <* onlyMembers ["resourceId", "entityTypes"] fields)

instance ToJSON VectorsStoreCasesAnnotationStampsListedAnswersValue where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (vectorsStoreCasesAnnotationStampsListedAnswersValueResourceId value))], [("entityTypes", toJSON (vectorsStoreCasesAnnotationStampsListedAnswersValueEntityTypes value))]]))

data VectorsStoreCasesAnnotationStampsListed = VectorsStoreCasesAnnotationStampsListed
  { vectorsStoreCasesAnnotationStampsListedAnswers :: KM.KeyMap VectorsStoreCasesAnnotationStampsListedAnswersValue
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesAnnotationStampsListed where parseJSON = withObject "VectorsStoreCasesAnnotationStampsListed" (\fields -> VectorsStoreCasesAnnotationStampsListed <$> (fields .: "answers") <* constant fields "read" (String "annotationStampsListed") <* onlyMembers ["read", "answers"] fields)

instance ToJSON VectorsStoreCasesAnnotationStampsListed where toJSON value = Object (KM.fromList (concat [[("read", String "annotationStampsListed")], [("answers", toJSON (vectorsStoreCasesAnnotationStampsListedAnswers value))]]))

vectorsStoreCasesAnnotationStampsListedRead :: VectorsStoreCasesAnnotationStampsListed -> Text
vectorsStoreCasesAnnotationStampsListedRead _ = "annotationStampsListed"

data VectorsStoreCasesDeclinedListedAnswersValue = VectorsStoreCasesDeclinedListedAnswersValue
  { vectorsStoreCasesDeclinedListedAnswersValueContentChecksum :: Text,
    vectorsStoreCasesDeclinedListedAnswersValueMediaType :: Text,
    vectorsStoreCasesDeclinedListedAnswersValueReason :: Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesDeclinedListedAnswersValue where parseJSON = withObject "VectorsStoreCasesDeclinedListedAnswersValue" (\fields -> VectorsStoreCasesDeclinedListedAnswersValue <$> (fields .: "contentChecksum") <*> (fields .: "mediaType") <*> (fields .: "reason") <* onlyMembers ["contentChecksum", "mediaType", "reason"] fields)

instance ToJSON VectorsStoreCasesDeclinedListedAnswersValue where toJSON value = Object (KM.fromList (concat [[("contentChecksum", toJSON (vectorsStoreCasesDeclinedListedAnswersValueContentChecksum value))], [("mediaType", toJSON (vectorsStoreCasesDeclinedListedAnswersValueMediaType value))], [("reason", toJSON (vectorsStoreCasesDeclinedListedAnswersValueReason value))]]))

data VectorsStoreCasesDeclinedListed = VectorsStoreCasesDeclinedListed
  { vectorsStoreCasesDeclinedListedAnswers :: KM.KeyMap VectorsStoreCasesDeclinedListedAnswersValue
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesDeclinedListed where parseJSON = withObject "VectorsStoreCasesDeclinedListed" (\fields -> VectorsStoreCasesDeclinedListed <$> (fields .: "answers") <* constant fields "read" (String "declinedListed") <* onlyMembers ["read", "answers"] fields)

instance ToJSON VectorsStoreCasesDeclinedListed where toJSON value = Object (KM.fromList (concat [[("read", String "declinedListed")], [("answers", toJSON (vectorsStoreCasesDeclinedListedAnswers value))]]))

vectorsStoreCasesDeclinedListedRead :: VectorsStoreCasesDeclinedListed -> Text
vectorsStoreCasesDeclinedListedRead _ = "declinedListed"

data VectorsStoreCasesIndexStampRead = VectorsStoreCasesIndexStampRead
  { vectorsStoreCasesIndexStampReadAnswers :: Maybe (KM.KeyMap Value)
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesIndexStampRead where parseJSON = withObject "VectorsStoreCasesIndexStampRead" (\fields -> VectorsStoreCasesIndexStampRead <$> optional fields "answers" <* constant fields "read" (String "indexStampRead") <* onlyMembers ["read", "answers"] fields)

instance ToJSON VectorsStoreCasesIndexStampRead where toJSON value = Object (KM.fromList (concat [[("read", String "indexStampRead")], optionalPair "answers" (vectorsStoreCasesIndexStampReadAnswers value)]))

vectorsStoreCasesIndexStampReadRead :: VectorsStoreCasesIndexStampRead -> Text
vectorsStoreCasesIndexStampReadRead _ = "indexStampRead"

data VectorsStoreCasesReadsItem = VectorsStoreCasesReadsItemResourcesSearched VectorsStoreCasesResourcesSearched | VectorsStoreCasesReadsItemAnnotationsSearched VectorsStoreCasesAnnotationsSearched | VectorsStoreCasesReadsItemSearchedByResource VectorsStoreCasesSearchedByResource | VectorsStoreCasesReadsItemCounted VectorsStoreCasesCounted | VectorsStoreCasesReadsItemStampsListed VectorsStoreCasesStampsListed | VectorsStoreCasesReadsItemStampRead VectorsStoreCasesStampRead | VectorsStoreCasesReadsItemAnnotationStampsListed VectorsStoreCasesAnnotationStampsListed | VectorsStoreCasesReadsItemDeclinedListed VectorsStoreCasesDeclinedListed | VectorsStoreCasesReadsItemIndexStampRead VectorsStoreCasesIndexStampRead deriving (Eq, Show)

instance FromJSON VectorsStoreCasesReadsItem where parseJSON = \value -> readMember "VectorsStoreCasesReadsItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "embedding", "limit", "answers"], signatureAllowed = Just ["read", "embedding", "limit", "scoreThreshold", "filter", "answers"], signatureFixed = [("read", [String "resourcesSearched"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemResourcesSearched <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "embedding", "limit", "answers"], signatureAllowed = Just ["read", "embedding", "limit", "scoreThreshold", "filter", "answers"], signatureFixed = [("read", [String "annotationsSearched"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemAnnotationsSearched <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "resourceId", "limit", "answers"], signatureAllowed = Just ["read", "resourceId", "limit", "scoreThreshold", "filter", "answers"], signatureFixed = [("read", [String "searchedByResource"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemSearchedByResource <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "answers"], signatureAllowed = Just ["read", "answers"], signatureFixed = [("read", [String "counted"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemCounted <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "answers"], signatureAllowed = Just ["read", "answers"], signatureFixed = [("read", [String "stampsListed"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemStampsListed <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "resourceId"], signatureAllowed = Just ["read", "resourceId", "answers"], signatureFixed = [("read", [String "stampRead"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemStampRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "answers"], signatureAllowed = Just ["read", "answers"], signatureFixed = [("read", [String "annotationStampsListed"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemAnnotationStampsListed <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read", "answers"], signatureAllowed = Just ["read", "answers"], signatureFixed = [("read", [String "declinedListed"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemDeclinedListed <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["read"], signatureAllowed = Just ["read", "answers"], signatureFixed = [("read", [String "indexStampRead"])], signatureShape = Nothing, signatureValues = Nothing}], VectorsStoreCasesReadsItemIndexStampRead <$> parseJSON value)] value

instance ToJSON VectorsStoreCasesReadsItem where
  toJSON (VectorsStoreCasesReadsItemResourcesSearched value) = toJSON value
  toJSON (VectorsStoreCasesReadsItemAnnotationsSearched value) = toJSON value
  toJSON (VectorsStoreCasesReadsItemSearchedByResource value) = toJSON value
  toJSON (VectorsStoreCasesReadsItemCounted value) = toJSON value
  toJSON (VectorsStoreCasesReadsItemStampsListed value) = toJSON value
  toJSON (VectorsStoreCasesReadsItemStampRead value) = toJSON value
  toJSON (VectorsStoreCasesReadsItemAnnotationStampsListed value) = toJSON value
  toJSON (VectorsStoreCasesReadsItemDeclinedListed value) = toJSON value
  toJSON (VectorsStoreCasesReadsItemIndexStampRead value) = toJSON value

data VectorsStoreCasesCasesItem = VectorsStoreCasesCasesItem
  { vectorsStoreCasesCasesItemWhy :: Text,
    vectorsStoreCasesCasesItemWrites :: [VectorsStoreCasesWritesItem],
    vectorsStoreCasesCasesItemReads :: [VectorsStoreCasesReadsItem]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesCasesItem where parseJSON = withObject "VectorsStoreCasesCasesItem" (\fields -> VectorsStoreCasesCasesItem <$> (fields .: "why") <*> (fields .: "writes") <*> (fields .: "reads") <* onlyMembers ["why", "writes", "reads"] fields)

instance ToJSON VectorsStoreCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsStoreCasesCasesItemWhy value))], [("writes", toJSON (vectorsStoreCasesCasesItemWrites value))], [("reads", toJSON (vectorsStoreCasesCasesItemReads value))]]))

data VectorsStoreCasesTable = VectorsStoreCasesTable
  { vectorsStoreCasesTableComment :: Text,
    vectorsStoreCasesTableCases :: [VectorsStoreCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON VectorsStoreCasesTable where parseJSON = withObject "VectorsStoreCasesTable" (\fields -> VectorsStoreCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON VectorsStoreCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (vectorsStoreCasesTableComment value))], [("cases", toJSON (vectorsStoreCasesTableCases value))]]))

data VectorsTokenCasesSmelter = VectorsTokenCasesSmelter deriving (Eq, Show)

instance FromJSON VectorsTokenCasesSmelter where parseJSON = withObject "VectorsTokenCasesSmelter" (\fields -> pure VectorsTokenCasesSmelter <* constant fields "access" (String "m") <* onlyMembers ["access"] fields)

instance ToJSON VectorsTokenCasesSmelter where toJSON _ = Object (KM.fromList (concat [[("access", String "m")]]))

vectorsTokenCasesSmelterAccess :: VectorsTokenCasesSmelter -> Text
vectorsTokenCasesSmelterAccess _ = "m"

data VectorsTokenCasesAccessItem = VectorsTokenCasesAccessItem
  { vectorsTokenCasesAccessItemCollection :: Text
  }
  deriving (Eq, Show)

instance FromJSON VectorsTokenCasesAccessItem where parseJSON = withObject "VectorsTokenCasesAccessItem" (\fields -> VectorsTokenCasesAccessItem <$> (fields .: "collection") <* constant fields "access" (String "r") <* onlyMembers ["collection", "access"] fields)

instance ToJSON VectorsTokenCasesAccessItem where toJSON value = Object (KM.fromList (concat [[("collection", toJSON (vectorsTokenCasesAccessItemCollection value))], [("access", String "r")]]))

vectorsTokenCasesAccessItemAccess :: VectorsTokenCasesAccessItem -> Text
vectorsTokenCasesAccessItemAccess _ = "r"

data VectorsTokenCasesLibrarian = VectorsTokenCasesLibrarian
  { vectorsTokenCasesLibrarianAccess :: [VectorsTokenCasesAccessItem]
  }
  deriving (Eq, Show)

instance FromJSON VectorsTokenCasesLibrarian where parseJSON = withObject "VectorsTokenCasesLibrarian" (\fields -> VectorsTokenCasesLibrarian <$> (fields .: "access") <* onlyMembers ["access"] fields)

instance ToJSON VectorsTokenCasesLibrarian where toJSON value = Object (KM.fromList (concat [[("access", toJSON (vectorsTokenCasesLibrarianAccess value))]]))

data VectorsTokenCasesClaims = VectorsTokenCasesClaims
  { vectorsTokenCasesClaimsSmelter :: VectorsTokenCasesSmelter,
    vectorsTokenCasesClaimsLibrarian :: VectorsTokenCasesLibrarian
  }
  deriving (Eq, Show)

instance FromJSON VectorsTokenCasesClaims where parseJSON = withObject "VectorsTokenCasesClaims" (\fields -> VectorsTokenCasesClaims <$> (fields .: "smelter") <*> (fields .: "librarian") <* onlyMembers ["smelter", "librarian"] fields)

instance ToJSON VectorsTokenCasesClaims where toJSON value = Object (KM.fromList (concat [[("smelter", toJSON (vectorsTokenCasesClaimsSmelter value))], [("librarian", toJSON (vectorsTokenCasesClaimsLibrarian value))]]))

data VectorsTokenCasesCasesItem = VectorsTokenCasesCasesItem
  { vectorsTokenCasesCasesItemWhy :: Text,
    vectorsTokenCasesCasesItemKb :: Text,
    vectorsTokenCasesCasesItemClaims :: VectorsTokenCasesClaims
  }
  deriving (Eq, Show)

instance FromJSON VectorsTokenCasesCasesItem where parseJSON = withObject "VectorsTokenCasesCasesItem" (\fields -> VectorsTokenCasesCasesItem <$> (fields .: "why") <*> (fields .: "kb") <*> (fields .: "claims") <* onlyMembers ["why", "kb", "claims"] fields)

instance ToJSON VectorsTokenCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (vectorsTokenCasesCasesItemWhy value))], [("kb", toJSON (vectorsTokenCasesCasesItemKb value))], [("claims", toJSON (vectorsTokenCasesCasesItemClaims value))]]))

data VectorsTokenCasesTable = VectorsTokenCasesTable
  { vectorsTokenCasesTableComment :: Text,
    vectorsTokenCasesTableCases :: [VectorsTokenCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON VectorsTokenCasesTable where parseJSON = withObject "VectorsTokenCasesTable" (\fields -> VectorsTokenCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON VectorsTokenCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (vectorsTokenCasesTableComment value))], [("cases", toJSON (vectorsTokenCasesTableCases value))]]))

data WeaverFoldCasesGraph = WeaverFoldCasesGraph
  { weaverFoldCasesGraphResources :: [Value],
    weaverFoldCasesGraphAnnotations :: [Value]
  }
  deriving (Eq, Show)

instance FromJSON WeaverFoldCasesGraph where parseJSON = withObject "WeaverFoldCasesGraph" (\fields -> WeaverFoldCasesGraph <$> (fields .: "resources") <*> (fields .: "annotations") <* onlyMembers ["resources", "annotations"] fields)

instance ToJSON WeaverFoldCasesGraph where toJSON value = Object (KM.fromList (concat [[("resources", toJSON (weaverFoldCasesGraphResources value))], [("annotations", toJSON (weaverFoldCasesGraphAnnotations value))]]))

data WeaverFoldCasesCasesItem = WeaverFoldCasesCasesItem
  { weaverFoldCasesCasesItemWhy :: Text,
    weaverFoldCasesCasesItemHistory :: [Value],
    weaverFoldCasesCasesItemGraph :: WeaverFoldCasesGraph,
    weaverFoldCasesCasesItemApplied :: KM.KeyMap Integer,
    weaverFoldCasesCasesItemRefused :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON WeaverFoldCasesCasesItem where parseJSON = withObject "WeaverFoldCasesCasesItem" (\fields -> WeaverFoldCasesCasesItem <$> (fields .: "why") <*> (fields .: "history") <*> (fields .: "graph") <*> (fields .: "applied") <*> optional fields "refused" <* onlyMembers ["why", "history", "graph", "applied", "refused"] fields)

instance ToJSON WeaverFoldCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (weaverFoldCasesCasesItemWhy value))], [("history", toJSON (weaverFoldCasesCasesItemHistory value))], [("graph", toJSON (weaverFoldCasesCasesItemGraph value))], [("applied", toJSON (weaverFoldCasesCasesItemApplied value))], optionalPair "refused" (weaverFoldCasesCasesItemRefused value)]))

data WeaverFoldCasesTable = WeaverFoldCasesTable
  { weaverFoldCasesTableComment :: Text,
    weaverFoldCasesTableCases :: [WeaverFoldCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON WeaverFoldCasesTable where parseJSON = withObject "WeaverFoldCasesTable" (\fields -> WeaverFoldCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON WeaverFoldCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (weaverFoldCasesTableComment value))], [("cases", toJSON (weaverFoldCasesTableCases value))]]))

data WorkerChunkPlanCasesSizing = WorkerChunkPlanCasesSizing
  { workerChunkPlanCasesSizingGrowBelow :: Scientific,
    workerChunkPlanCasesSizingShrinkAbove :: Scientific,
    workerChunkPlanCasesSizingGrowFactor :: Scientific,
    workerChunkPlanCasesSizingShrinkFactor :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesSizing where parseJSON = withObject "WorkerChunkPlanCasesSizing" (\fields -> WorkerChunkPlanCasesSizing <$> (fields .: "growBelow") <*> (fields .: "shrinkAbove") <*> (fields .: "growFactor") <*> (fields .: "shrinkFactor") <* onlyMembers ["growBelow", "shrinkAbove", "growFactor", "shrinkFactor"] fields)

instance ToJSON WorkerChunkPlanCasesSizing where toJSON value = Object (KM.fromList (concat [[("growBelow", toJSON (workerChunkPlanCasesSizingGrowBelow value))], [("shrinkAbove", toJSON (workerChunkPlanCasesSizingShrinkAbove value))], [("growFactor", toJSON (workerChunkPlanCasesSizingGrowFactor value))], [("shrinkFactor", toJSON (workerChunkPlanCasesSizingShrinkFactor value))]]))

data WorkerChunkPlanCasesLimits = WorkerChunkPlanCasesLimits
  { workerChunkPlanCasesLimitsContextTokens :: Integer,
    workerChunkPlanCasesLimitsMaxOutputTokens :: Integer,
    workerChunkPlanCasesLimitsOutputTokensPerHour :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesLimits where parseJSON = withObject "WorkerChunkPlanCasesLimits" (\fields -> WorkerChunkPlanCasesLimits <$> (fields .: "contextTokens") <*> (fields .: "maxOutputTokens") <*> optional fields "outputTokensPerHour" <* onlyMembers ["contextTokens", "maxOutputTokens", "outputTokensPerHour"] fields)

instance ToJSON WorkerChunkPlanCasesLimits where toJSON value = Object (KM.fromList (concat [[("contextTokens", toJSON (workerChunkPlanCasesLimitsContextTokens value))], [("maxOutputTokens", toJSON (workerChunkPlanCasesLimitsMaxOutputTokens value))], optionalPair "outputTokensPerHour" (workerChunkPlanCasesLimitsOutputTokensPerHour value)]))

data WorkerChunkPlanCasesBudgetBudget = WorkerChunkPlanCasesBudgetBudget
  { workerChunkPlanCasesBudgetBudgetSize :: Integer,
    workerChunkPlanCasesBudgetBudgetOverlap :: Integer,
    workerChunkPlanCasesBudgetBudgetFloor :: Integer,
    workerChunkPlanCasesBudgetBudgetCeiling :: Integer,
    workerChunkPlanCasesBudgetBudgetOutputBudget :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesBudgetBudget where parseJSON = withObject "WorkerChunkPlanCasesBudgetBudget" (\fields -> WorkerChunkPlanCasesBudgetBudget <$> (fields .: "size") <*> (fields .: "overlap") <*> (fields .: "floor") <*> (fields .: "ceiling") <*> (fields .: "outputBudget") <* onlyMembers ["size", "overlap", "floor", "ceiling", "outputBudget"] fields)

instance ToJSON WorkerChunkPlanCasesBudgetBudget where toJSON value = Object (KM.fromList (concat [[("size", toJSON (workerChunkPlanCasesBudgetBudgetSize value))], [("overlap", toJSON (workerChunkPlanCasesBudgetBudgetOverlap value))], [("floor", toJSON (workerChunkPlanCasesBudgetBudgetFloor value))], [("ceiling", toJSON (workerChunkPlanCasesBudgetBudgetCeiling value))], [("outputBudget", toJSON (workerChunkPlanCasesBudgetBudgetOutputBudget value))]]))

data WorkerChunkPlanCasesBudget = WorkerChunkPlanCasesBudget
  { workerChunkPlanCasesBudgetWhy :: Text,
    workerChunkPlanCasesBudgetLimits :: WorkerChunkPlanCasesLimits,
    workerChunkPlanCasesBudgetScaffoldTokens :: Integer,
    workerChunkPlanCasesBudgetTypesPerCall :: Integer,
    workerChunkPlanCasesBudgetBudget :: WorkerChunkPlanCasesBudgetBudget
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesBudget where parseJSON = withObject "WorkerChunkPlanCasesBudget" (\fields -> WorkerChunkPlanCasesBudget <$> (fields .: "why") <*> (fields .: "limits") <*> (fields .: "scaffoldTokens") <*> (fields .: "typesPerCall") <*> (fields .: "budget") <* constant fields "kind" (String "budget") <* onlyMembers ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"] fields)

instance ToJSON WorkerChunkPlanCasesBudget where toJSON value = Object (KM.fromList (concat [[("kind", String "budget")], [("why", toJSON (workerChunkPlanCasesBudgetWhy value))], [("limits", toJSON (workerChunkPlanCasesBudgetLimits value))], [("scaffoldTokens", toJSON (workerChunkPlanCasesBudgetScaffoldTokens value))], [("typesPerCall", toJSON (workerChunkPlanCasesBudgetTypesPerCall value))], [("budget", toJSON (workerChunkPlanCasesBudgetBudget value))]]))

workerChunkPlanCasesBudgetKind :: WorkerChunkPlanCasesBudget -> Text
workerChunkPlanCasesBudgetKind _ = "budget"

data WorkerChunkPlanCasesWorkerFailureClassCasesStatus = WorkerChunkPlanCasesWorkerFailureClassCasesStatusInteger Integer | WorkerChunkPlanCasesWorkerFailureClassCasesStatusString Text deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesWorkerFailureClassCasesStatus where parseJSON = \value -> readMember "WorkerChunkPlanCasesWorkerFailureClassCasesStatus" [([Signature {signatureKind = IntegerKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesWorkerFailureClassCasesStatusInteger <$> parseJSON value), ([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesWorkerFailureClassCasesStatusString <$> parseJSON value)] value

instance ToJSON WorkerChunkPlanCasesWorkerFailureClassCasesStatus where
  toJSON (WorkerChunkPlanCasesWorkerFailureClassCasesStatusInteger value) = toJSON value
  toJSON (WorkerChunkPlanCasesWorkerFailureClassCasesStatusString value) = toJSON value

data WorkerChunkPlanCasesWorkerFailureClassCasesVerdict = WorkerChunkPlanCasesWorkerFailureClassCasesVerdict
  { workerChunkPlanCasesWorkerFailureClassCasesVerdictFound :: Integer,
    workerChunkPlanCasesWorkerFailureClassCasesVerdictCounted :: Integer,
    workerChunkPlanCasesWorkerFailureClassCasesVerdictPieceChars :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesWorkerFailureClassCasesVerdict where parseJSON = withObject "WorkerChunkPlanCasesWorkerFailureClassCasesVerdict" (\fields -> WorkerChunkPlanCasesWorkerFailureClassCasesVerdict <$> (fields .: "found") <*> (fields .: "counted") <*> (fields .: "pieceChars") <* onlyMembers ["found", "counted", "pieceChars"] fields)

instance ToJSON WorkerChunkPlanCasesWorkerFailureClassCasesVerdict where toJSON value = Object (KM.fromList (concat [[("found", toJSON (workerChunkPlanCasesWorkerFailureClassCasesVerdictFound value))], [("counted", toJSON (workerChunkPlanCasesWorkerFailureClassCasesVerdictCounted value))], [("pieceChars", toJSON (workerChunkPlanCasesWorkerFailureClassCasesVerdictPieceChars value))]]))

data WorkerChunkPlanCasesWorkerFailureClassCasesFailure = WorkerChunkPlanCasesWorkerFailureClassCasesFailure
  { workerChunkPlanCasesWorkerFailureClassCasesFailureName :: Maybe Text,
    workerChunkPlanCasesWorkerFailureClassCasesFailureStopReason :: Maybe Text,
    workerChunkPlanCasesWorkerFailureClassCasesFailureAborted :: Bool,
    workerChunkPlanCasesWorkerFailureClassCasesFailureStatus :: Maybe WorkerChunkPlanCasesWorkerFailureClassCasesStatus,
    workerChunkPlanCasesWorkerFailureClassCasesFailureSalvage :: Maybe [Text],
    workerChunkPlanCasesWorkerFailureClassCasesFailureVerdict :: Maybe WorkerChunkPlanCasesWorkerFailureClassCasesVerdict
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesWorkerFailureClassCasesFailure where parseJSON = withObject "WorkerChunkPlanCasesWorkerFailureClassCasesFailure" (\fields -> WorkerChunkPlanCasesWorkerFailureClassCasesFailure <$> optional fields "name" <*> optional fields "stopReason" <*> statedConstant fields "aborted" (Bool True) <*> optional fields "status" <*> optional fields "salvage" <*> optional fields "verdict" <* onlyMembers ["name", "stopReason", "aborted", "status", "salvage", "verdict"] fields)

instance ToJSON WorkerChunkPlanCasesWorkerFailureClassCasesFailure where toJSON value = Object (KM.fromList (concat [optionalPair "name" (workerChunkPlanCasesWorkerFailureClassCasesFailureName value), optionalPair "stopReason" (workerChunkPlanCasesWorkerFailureClassCasesFailureStopReason value), if workerChunkPlanCasesWorkerFailureClassCasesFailureAborted value then [("aborted", Bool True)] else [], optionalPair "status" (workerChunkPlanCasesWorkerFailureClassCasesFailureStatus value), optionalPair "salvage" (workerChunkPlanCasesWorkerFailureClassCasesFailureSalvage value), optionalPair "verdict" (workerChunkPlanCasesWorkerFailureClassCasesFailureVerdict value)]))

data WorkerChunkPlanCasesRefused = WorkerChunkPlanCasesRefused
  { workerChunkPlanCasesRefusedWhy :: Text,
    workerChunkPlanCasesRefusedLimits :: WorkerChunkPlanCasesLimits,
    workerChunkPlanCasesRefusedScaffoldTokens :: Integer,
    workerChunkPlanCasesRefusedTypesPerCall :: Integer,
    workerChunkPlanCasesRefusedRefused :: WorkerChunkPlanCasesWorkerFailureClassCasesFailure
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesRefused where parseJSON = withObject "WorkerChunkPlanCasesRefused" (\fields -> WorkerChunkPlanCasesRefused <$> (fields .: "why") <*> (fields .: "limits") <*> (fields .: "scaffoldTokens") <*> (fields .: "typesPerCall") <*> (fields .: "refused") <* constant fields "kind" (String "budget") <* onlyMembers ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"] fields)

instance ToJSON WorkerChunkPlanCasesRefused where toJSON value = Object (KM.fromList (concat [[("kind", String "budget")], [("why", toJSON (workerChunkPlanCasesRefusedWhy value))], [("limits", toJSON (workerChunkPlanCasesRefusedLimits value))], [("scaffoldTokens", toJSON (workerChunkPlanCasesRefusedScaffoldTokens value))], [("typesPerCall", toJSON (workerChunkPlanCasesRefusedTypesPerCall value))], [("refused", toJSON (workerChunkPlanCasesRefusedRefused value))]]))

workerChunkPlanCasesRefusedKind :: WorkerChunkPlanCasesRefused -> Text
workerChunkPlanCasesRefusedKind _ = "budget"

data WorkerChunkPlanCasesRecovered = WorkerChunkPlanCasesRecoveredInteger Integer | WorkerChunkPlanCasesRecoveredString deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesRecovered where parseJSON = \value -> readMember "WorkerChunkPlanCasesRecovered" [([Signature {signatureKind = IntegerKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesRecoveredInteger <$> parseJSON value), ([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Just [String "uncut"]}], pure WorkerChunkPlanCasesRecoveredString)] value

instance ToJSON WorkerChunkPlanCasesRecovered where
  toJSON (WorkerChunkPlanCasesRecoveredInteger value) = toJSON value
  toJSON WorkerChunkPlanCasesRecoveredString = String "uncut"

data WorkerChunkPlanCasesOutcome = WorkerChunkPlanCasesOutcome
  { workerChunkPlanCasesOutcomeRecovered :: Maybe WorkerChunkPlanCasesRecovered,
    workerChunkPlanCasesOutcomeOutputTokens :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesOutcome where parseJSON = withObject "WorkerChunkPlanCasesOutcome" (\fields -> WorkerChunkPlanCasesOutcome <$> optional fields "recovered" <*> optional fields "outputTokens" <* onlyMembers ["recovered", "outputTokens"] fields)

instance ToJSON WorkerChunkPlanCasesOutcome where toJSON value = Object (KM.fromList (concat [optionalPair "recovered" (workerChunkPlanCasesOutcomeRecovered value), optionalPair "outputTokens" (workerChunkPlanCasesOutcomeOutputTokens value)]))

data WorkerChunkPlanCasesBounds = WorkerChunkPlanCasesBounds
  { workerChunkPlanCasesBoundsFloor :: Integer,
    workerChunkPlanCasesBoundsCeiling :: Integer,
    workerChunkPlanCasesBoundsOutputBudget :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesBounds where parseJSON = withObject "WorkerChunkPlanCasesBounds" (\fields -> WorkerChunkPlanCasesBounds <$> (fields .: "floor") <*> (fields .: "ceiling") <*> (fields .: "outputBudget") <* onlyMembers ["floor", "ceiling", "outputBudget"] fields)

instance ToJSON WorkerChunkPlanCasesBounds where toJSON value = Object (KM.fromList (concat [[("floor", toJSON (workerChunkPlanCasesBoundsFloor value))], [("ceiling", toJSON (workerChunkPlanCasesBoundsCeiling value))], [("outputBudget", toJSON (workerChunkPlanCasesBoundsOutputBudget value))]]))

data WorkerChunkPlanCasesNextSize = WorkerChunkPlanCasesNextSize
  { workerChunkPlanCasesNextSizeWhy :: Text,
    workerChunkPlanCasesNextSizeSize :: Integer,
    workerChunkPlanCasesNextSizeOutcome :: WorkerChunkPlanCasesOutcome,
    workerChunkPlanCasesNextSizeBounds :: WorkerChunkPlanCasesBounds,
    workerChunkPlanCasesNextSizeNextSize :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesNextSize where parseJSON = withObject "WorkerChunkPlanCasesNextSize" (\fields -> WorkerChunkPlanCasesNextSize <$> (fields .: "why") <*> (fields .: "size") <*> (fields .: "outcome") <*> (fields .: "bounds") <*> (fields .: "nextSize") <* constant fields "kind" (String "step") <* onlyMembers ["kind", "why", "size", "outcome", "bounds", "nextSize"] fields)

instance ToJSON WorkerChunkPlanCasesNextSize where toJSON value = Object (KM.fromList (concat [[("kind", String "step")], [("why", toJSON (workerChunkPlanCasesNextSizeWhy value))], [("size", toJSON (workerChunkPlanCasesNextSizeSize value))], [("outcome", toJSON (workerChunkPlanCasesNextSizeOutcome value))], [("bounds", toJSON (workerChunkPlanCasesNextSizeBounds value))], [("nextSize", toJSON (workerChunkPlanCasesNextSizeNextSize value))]]))

workerChunkPlanCasesNextSizeKind :: WorkerChunkPlanCasesNextSize -> Text
workerChunkPlanCasesNextSizeKind _ = "step"

data WorkerChunkPlanCasesOutcomesItem = WorkerChunkPlanCasesOutcomesItem
  { workerChunkPlanCasesOutcomesItemRecovered :: Maybe WorkerChunkPlanCasesRecovered,
    workerChunkPlanCasesOutcomesItemOutputTokens :: Maybe Integer,
    workerChunkPlanCasesOutcomesItemFails :: Bool
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesOutcomesItem where parseJSON = withObject "WorkerChunkPlanCasesOutcomesItem" (\fields -> WorkerChunkPlanCasesOutcomesItem <$> optional fields "recovered" <*> optional fields "outputTokens" <*> statedConstant fields "fails" (Bool True) <* onlyMembers ["recovered", "outputTokens", "fails"] fields)

instance ToJSON WorkerChunkPlanCasesOutcomesItem where toJSON value = Object (KM.fromList (concat [optionalPair "recovered" (workerChunkPlanCasesOutcomesItemRecovered value), optionalPair "outputTokens" (workerChunkPlanCasesOutcomesItemOutputTokens value), if workerChunkPlanCasesOutcomesItemFails value then [("fails", Bool True)] else []]))

data WorkerChunkPlanCasesPiecesItem = WorkerChunkPlanCasesPiecesItem
  { workerChunkPlanCasesPiecesItemAt :: Integer,
    workerChunkPlanCasesPiecesItemTo :: Integer,
    workerChunkPlanCasesPiecesItemSize :: Integer,
    workerChunkPlanCasesPiecesItemNext :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesPiecesItem where parseJSON = withObject "WorkerChunkPlanCasesPiecesItem" (\fields -> WorkerChunkPlanCasesPiecesItem <$> (fields .: "at") <*> (fields .: "to") <*> (fields .: "size") <*> (fields .: "next") <* onlyMembers ["at", "to", "size", "next"] fields)

instance ToJSON WorkerChunkPlanCasesPiecesItem where toJSON value = Object (KM.fromList (concat [[("at", toJSON (workerChunkPlanCasesPiecesItemAt value))], [("to", toJSON (workerChunkPlanCasesPiecesItemTo value))], [("size", toJSON (workerChunkPlanCasesPiecesItemSize value))], [("next", toJSON (workerChunkPlanCasesPiecesItemNext value))]]))

data WorkerChunkPlanCasesPieces = WorkerChunkPlanCasesPieces
  { workerChunkPlanCasesPiecesWhy :: Text,
    workerChunkPlanCasesPiecesText :: Text,
    workerChunkPlanCasesPiecesBudget :: WorkerChunkPlanCasesBudgetBudget,
    workerChunkPlanCasesPiecesOutcomes :: [WorkerChunkPlanCasesOutcomesItem],
    workerChunkPlanCasesPiecesPieces :: [WorkerChunkPlanCasesPiecesItem],
    workerChunkPlanCasesPiecesCompletes :: Bool,
    workerChunkPlanCasesPiecesResume :: Maybe Value
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesPieces where parseJSON = withObject "WorkerChunkPlanCasesPieces" (\fields -> WorkerChunkPlanCasesPieces <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "budget") <*> (fields .: "outcomes") <*> (fields .: "pieces") <*> (fields .: "completes") <*> optional fields "resume" <* constant fields "kind" (String "walk") <* onlyMembers ["kind", "why", "text", "budget", "outcomes", "pieces", "completes", "resume"] fields)

instance ToJSON WorkerChunkPlanCasesPieces where toJSON value = Object (KM.fromList (concat [[("kind", String "walk")], [("why", toJSON (workerChunkPlanCasesPiecesWhy value))], [("text", toJSON (workerChunkPlanCasesPiecesText value))], [("budget", toJSON (workerChunkPlanCasesPiecesBudget value))], [("outcomes", toJSON (workerChunkPlanCasesPiecesOutcomes value))], [("pieces", toJSON (workerChunkPlanCasesPiecesPieces value))], [("completes", toJSON (workerChunkPlanCasesPiecesCompletes value))], optionalPair "resume" (workerChunkPlanCasesPiecesResume value)]))

workerChunkPlanCasesPiecesKind :: WorkerChunkPlanCasesPieces -> Text
workerChunkPlanCasesPiecesKind _ = "walk"

data WorkerChunkPlanCasesItems = WorkerChunkPlanCasesItems
  { workerChunkPlanCasesItemsItems :: [Text],
    workerChunkPlanCasesItemsOutputTokens :: Maybe Integer,
    workerChunkPlanCasesItemsCounted :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesItems where parseJSON = withObject "WorkerChunkPlanCasesItems" (\fields -> WorkerChunkPlanCasesItems <$> (fields .: "items") <*> optional fields "outputTokens" <*> optional fields "counted" <* onlyMembers ["items", "outputTokens", "counted"] fields)

instance ToJSON WorkerChunkPlanCasesItems where toJSON value = Object (KM.fromList (concat [[("items", toJSON (workerChunkPlanCasesItemsItems value))], optionalPair "outputTokens" (workerChunkPlanCasesItemsOutputTokens value), optionalPair "counted" (workerChunkPlanCasesItemsCounted value)]))

data WorkerChunkPlanCasesFails = WorkerChunkPlanCasesFails
  { workerChunkPlanCasesFailsFails :: WorkerChunkPlanCasesWorkerFailureClassCasesFailure
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesFails where parseJSON = withObject "WorkerChunkPlanCasesFails" (\fields -> WorkerChunkPlanCasesFails <$> (fields .: "fails") <* onlyMembers ["fails"] fields)

instance ToJSON WorkerChunkPlanCasesFails where toJSON value = Object (KM.fromList (concat [[("fails", toJSON (workerChunkPlanCasesFailsFails value))]]))

data WorkerChunkPlanCasesRepliesItem = WorkerChunkPlanCasesRepliesItemItems WorkerChunkPlanCasesItems | WorkerChunkPlanCasesRepliesItemFails WorkerChunkPlanCasesFails deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesRepliesItem where parseJSON = \value -> readMember "WorkerChunkPlanCasesRepliesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["items"], signatureAllowed = Just ["items", "outputTokens", "counted"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesRepliesItemItems <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fails"], signatureAllowed = Just ["fails"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesRepliesItemFails <$> parseJSON value)] value

instance ToJSON WorkerChunkPlanCasesRepliesItem where
  toJSON (WorkerChunkPlanCasesRepliesItemItems value) = toJSON value
  toJSON (WorkerChunkPlanCasesRepliesItemFails value) = toJSON value

data WorkerChunkPlanCasesAskedItem = WorkerChunkPlanCasesAskedItem
  { workerChunkPlanCasesAskedItemFrom :: Integer,
    workerChunkPlanCasesAskedItemTo :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesAskedItem where parseJSON = withObject "WorkerChunkPlanCasesAskedItem" (\fields -> WorkerChunkPlanCasesAskedItem <$> (fields .: "from") <*> (fields .: "to") <* onlyMembers ["from", "to"] fields)

instance ToJSON WorkerChunkPlanCasesAskedItem where toJSON value = Object (KM.fromList (concat [[("from", toJSON (workerChunkPlanCasesAskedItemFrom value))], [("to", toJSON (workerChunkPlanCasesAskedItemTo value))]]))

data WorkerChunkPlanCasesResultResult = WorkerChunkPlanCasesResultResult
  { workerChunkPlanCasesResultResultItems :: [Text],
    workerChunkPlanCasesResultResultRecovered :: Maybe WorkerChunkPlanCasesRecovered,
    workerChunkPlanCasesResultResultOutputTokens :: Maybe Integer,
    workerChunkPlanCasesResultResultCounted :: [Integer],
    workerChunkPlanCasesResultResultUnderReported :: [WorkerChunkPlanCasesWorkerFailureClassCasesVerdict]
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesResultResult where parseJSON = withObject "WorkerChunkPlanCasesResultResult" (\fields -> WorkerChunkPlanCasesResultResult <$> (fields .: "items") <*> optional fields "recovered" <*> optional fields "outputTokens" <*> (fields .: "counted") <*> (fields .: "underReported") <* onlyMembers ["items", "recovered", "outputTokens", "counted", "underReported"] fields)

instance ToJSON WorkerChunkPlanCasesResultResult where toJSON value = Object (KM.fromList (concat [[("items", toJSON (workerChunkPlanCasesResultResultItems value))], optionalPair "recovered" (workerChunkPlanCasesResultResultRecovered value), optionalPair "outputTokens" (workerChunkPlanCasesResultResultOutputTokens value), [("counted", toJSON (workerChunkPlanCasesResultResultCounted value))], [("underReported", toJSON (workerChunkPlanCasesResultResultUnderReported value))]]))

data WorkerChunkPlanCasesResult = WorkerChunkPlanCasesResult
  { workerChunkPlanCasesResultWhy :: Text,
    workerChunkPlanCasesResultPiece :: Text,
    workerChunkPlanCasesResultOverlap :: Integer,
    workerChunkPlanCasesResultReplies :: [WorkerChunkPlanCasesRepliesItem],
    workerChunkPlanCasesResultAsked :: [WorkerChunkPlanCasesAskedItem],
    workerChunkPlanCasesResultResult :: WorkerChunkPlanCasesResultResult
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesResult where parseJSON = withObject "WorkerChunkPlanCasesResult" (\fields -> WorkerChunkPlanCasesResult <$> (fields .: "why") <*> (fields .: "piece") <*> (fields .: "overlap") <*> (fields .: "replies") <*> (fields .: "asked") <*> (fields .: "result") <* constant fields "kind" (String "descent") <* onlyMembers ["kind", "why", "piece", "overlap", "replies", "asked", "result"] fields)

instance ToJSON WorkerChunkPlanCasesResult where toJSON value = Object (KM.fromList (concat [[("kind", String "descent")], [("why", toJSON (workerChunkPlanCasesResultWhy value))], [("piece", toJSON (workerChunkPlanCasesResultPiece value))], [("overlap", toJSON (workerChunkPlanCasesResultOverlap value))], [("replies", toJSON (workerChunkPlanCasesResultReplies value))], [("asked", toJSON (workerChunkPlanCasesResultAsked value))], [("result", toJSON (workerChunkPlanCasesResultResult value))]]))

workerChunkPlanCasesResultKind :: WorkerChunkPlanCasesResult -> Text
workerChunkPlanCasesResultKind _ = "descent"

data WorkerChunkPlanCasesRaises = WorkerChunkPlanCasesRaises
  { workerChunkPlanCasesRaisesWhy :: Text,
    workerChunkPlanCasesRaisesPiece :: Text,
    workerChunkPlanCasesRaisesOverlap :: Integer,
    workerChunkPlanCasesRaisesReplies :: [WorkerChunkPlanCasesRepliesItem],
    workerChunkPlanCasesRaisesAsked :: [WorkerChunkPlanCasesAskedItem],
    workerChunkPlanCasesRaisesRaises :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesRaises where parseJSON = withObject "WorkerChunkPlanCasesRaises" (\fields -> WorkerChunkPlanCasesRaises <$> (fields .: "why") <*> (fields .: "piece") <*> (fields .: "overlap") <*> (fields .: "replies") <*> (fields .: "asked") <*> (fields .: "raises") <* constant fields "kind" (String "descent") <* onlyMembers ["kind", "why", "piece", "overlap", "replies", "asked", "raises"] fields)

instance ToJSON WorkerChunkPlanCasesRaises where toJSON value = Object (KM.fromList (concat [[("kind", String "descent")], [("why", toJSON (workerChunkPlanCasesRaisesWhy value))], [("piece", toJSON (workerChunkPlanCasesRaisesPiece value))], [("overlap", toJSON (workerChunkPlanCasesRaisesOverlap value))], [("replies", toJSON (workerChunkPlanCasesRaisesReplies value))], [("asked", toJSON (workerChunkPlanCasesRaisesAsked value))], [("raises", toJSON (workerChunkPlanCasesRaisesRaises value))]]))

workerChunkPlanCasesRaisesKind :: WorkerChunkPlanCasesRaises -> Text
workerChunkPlanCasesRaisesKind _ = "descent"

data WorkerChunkPlanCasesCasesItem = WorkerChunkPlanCasesCasesItemBudget WorkerChunkPlanCasesBudget | WorkerChunkPlanCasesCasesItemRefused WorkerChunkPlanCasesRefused | WorkerChunkPlanCasesCasesItemNextSize WorkerChunkPlanCasesNextSize | WorkerChunkPlanCasesCasesItemPieces WorkerChunkPlanCasesPieces | WorkerChunkPlanCasesCasesItemResult WorkerChunkPlanCasesResult | WorkerChunkPlanCasesCasesItemRaises WorkerChunkPlanCasesRaises deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesCasesItem where parseJSON = \value -> readMember "WorkerChunkPlanCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"], signatureAllowed = Just ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"], signatureFixed = [("kind", [String "budget"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesCasesItemBudget <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"], signatureAllowed = Just ["kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"], signatureFixed = [("kind", [String "budget"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesCasesItemRefused <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "why", "size", "outcome", "bounds", "nextSize"], signatureAllowed = Just ["kind", "why", "size", "outcome", "bounds", "nextSize"], signatureFixed = [("kind", [String "step"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesCasesItemNextSize <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "why", "text", "budget", "outcomes", "pieces", "completes"], signatureAllowed = Just ["kind", "why", "text", "budget", "outcomes", "pieces", "completes", "resume"], signatureFixed = [("kind", [String "walk"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesCasesItemPieces <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "why", "piece", "overlap", "replies", "asked", "result"], signatureAllowed = Just ["kind", "why", "piece", "overlap", "replies", "asked", "result"], signatureFixed = [("kind", [String "descent"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesCasesItemResult <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["kind", "why", "piece", "overlap", "replies", "asked", "raises"], signatureAllowed = Just ["kind", "why", "piece", "overlap", "replies", "asked", "raises"], signatureFixed = [("kind", [String "descent"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerChunkPlanCasesCasesItemRaises <$> parseJSON value)] value

instance ToJSON WorkerChunkPlanCasesCasesItem where
  toJSON (WorkerChunkPlanCasesCasesItemBudget value) = toJSON value
  toJSON (WorkerChunkPlanCasesCasesItemRefused value) = toJSON value
  toJSON (WorkerChunkPlanCasesCasesItemNextSize value) = toJSON value
  toJSON (WorkerChunkPlanCasesCasesItemPieces value) = toJSON value
  toJSON (WorkerChunkPlanCasesCasesItemResult value) = toJSON value
  toJSON (WorkerChunkPlanCasesCasesItemRaises value) = toJSON value

data WorkerChunkPlanCasesTable = WorkerChunkPlanCasesTable
  { workerChunkPlanCasesTableComment :: Text,
    workerChunkPlanCasesTableSizing :: WorkerChunkPlanCasesSizing,
    workerChunkPlanCasesTableCases :: [WorkerChunkPlanCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerChunkPlanCasesTable where parseJSON = withObject "WorkerChunkPlanCasesTable" (\fields -> WorkerChunkPlanCasesTable <$> (fields .: "$comment") <*> (fields .: "sizing") <*> (fields .: "cases") <* onlyMembers ["$comment", "sizing", "cases"] fields)

instance ToJSON WorkerChunkPlanCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (workerChunkPlanCasesTableComment value))], [("sizing", toJSON (workerChunkPlanCasesTableSizing value))], [("cases", toJSON (workerChunkPlanCasesTableCases value))]]))

data WorkerCitationCasesFormat = WorkerCitationCasesFormatTextPlain | WorkerCitationCasesFormatTextMarkdown | WorkerCitationCasesFormatApplicationPdf deriving (Eq, Show)

instance FromJSON WorkerCitationCasesFormat where parseJSON = \value -> if value == String "text/plain" then pure WorkerCitationCasesFormatTextPlain else if value == String "text/markdown" then pure WorkerCitationCasesFormatTextMarkdown else if value == String "application/pdf" then pure WorkerCitationCasesFormatApplicationPdf else fail "unknown enumeration member"

instance ToJSON WorkerCitationCasesFormat where
  toJSON WorkerCitationCasesFormatTextPlain = String "text/plain"
  toJSON WorkerCitationCasesFormatTextMarkdown = String "text/markdown"
  toJSON WorkerCitationCasesFormatApplicationPdf = String "application/pdf"

workerCitationCasesFormatText :: WorkerCitationCasesFormat -> Text
workerCitationCasesFormatText WorkerCitationCasesFormatTextPlain = "text/plain"
workerCitationCasesFormatText WorkerCitationCasesFormatTextMarkdown = "text/markdown"
workerCitationCasesFormatText WorkerCitationCasesFormatApplicationPdf = "application/pdf"

data WorkerCitationCasesCitationsItem = WorkerCitationCasesCitationsItem
  { workerCitationCasesCitationsItemResourceId :: Text,
    workerCitationCasesCitationsItemAnnotationId :: Maybe Text,
    workerCitationCasesCitationsItemStart :: Integer,
    workerCitationCasesCitationsItemEnd :: Integer,
    workerCitationCasesCitationsItemExact :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerCitationCasesCitationsItem where parseJSON = withObject "WorkerCitationCasesCitationsItem" (\fields -> WorkerCitationCasesCitationsItem <$> (fields .: "resourceId") <*> optional fields "annotationId" <*> (fields .: "start") <*> (fields .: "end") <*> (fields .: "exact") <* onlyMembers ["resourceId", "annotationId", "start", "end", "exact"] fields)

instance ToJSON WorkerCitationCasesCitationsItem where toJSON value = Object (KM.fromList (concat [[("resourceId", toJSON (workerCitationCasesCitationsItemResourceId value))], optionalPair "annotationId" (workerCitationCasesCitationsItemAnnotationId value), [("start", toJSON (workerCitationCasesCitationsItemStart value))], [("end", toJSON (workerCitationCasesCitationsItemEnd value))], [("exact", toJSON (workerCitationCasesCitationsItemExact value))]]))

data WorkerCitationCasesResolved = WorkerCitationCasesResolved
  { workerCitationCasesResolvedText :: Text,
    workerCitationCasesResolvedCitations :: [WorkerCitationCasesCitationsItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerCitationCasesResolved where parseJSON = withObject "WorkerCitationCasesResolved" (\fields -> WorkerCitationCasesResolved <$> (fields .: "text") <*> (fields .: "citations") <* onlyMembers ["text", "citations"] fields)

instance ToJSON WorkerCitationCasesResolved where toJSON value = Object (KM.fromList (concat [[("text", toJSON (workerCitationCasesResolvedText value))], [("citations", toJSON (workerCitationCasesResolvedCitations value))]]))

data WorkerCitationCasesCasesItem = WorkerCitationCasesCasesItem
  { workerCitationCasesCasesItemWhy :: Text,
    workerCitationCasesCasesItemText :: Text,
    workerCitationCasesCasesItemFormat :: WorkerCitationCasesFormat,
    workerCitationCasesCasesItemContextResourceIds :: [Text],
    workerCitationCasesCasesItemContextAnnotationIds :: [Text],
    workerCitationCasesCasesItemContextNames :: KM.KeyMap Text,
    workerCitationCasesCasesItemResolved :: WorkerCitationCasesResolved,
    workerCitationCasesCasesItemDropped :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON WorkerCitationCasesCasesItem where parseJSON = withObject "WorkerCitationCasesCasesItem" (\fields -> WorkerCitationCasesCasesItem <$> (fields .: "why") <*> (fields .: "text") <*> (fields .: "format") <*> (fields .: "contextResourceIds") <*> (fields .: "contextAnnotationIds") <*> (fields .: "contextNames") <*> (fields .: "resolved") <*> (fields .: "dropped") <* onlyMembers ["why", "text", "format", "contextResourceIds", "contextAnnotationIds", "contextNames", "resolved", "dropped"] fields)

instance ToJSON WorkerCitationCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (workerCitationCasesCasesItemWhy value))], [("text", toJSON (workerCitationCasesCasesItemText value))], [("format", toJSON (workerCitationCasesCasesItemFormat value))], [("contextResourceIds", toJSON (workerCitationCasesCasesItemContextResourceIds value))], [("contextAnnotationIds", toJSON (workerCitationCasesCasesItemContextAnnotationIds value))], [("contextNames", toJSON (workerCitationCasesCasesItemContextNames value))], [("resolved", toJSON (workerCitationCasesCasesItemResolved value))], [("dropped", toJSON (workerCitationCasesCasesItemDropped value))]]))

data WorkerCitationCasesContextsItem = WorkerCitationCasesContextsItem
  { workerCitationCasesContextsItemWhy :: Text,
    workerCitationCasesContextsItemContext :: Maybe Value,
    workerCitationCasesContextsItemResourceIds :: [Text],
    workerCitationCasesContextsItemAnnotationIds :: [Text],
    workerCitationCasesContextsItemNames :: KM.KeyMap Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerCitationCasesContextsItem where parseJSON = withObject "WorkerCitationCasesContextsItem" (\fields -> WorkerCitationCasesContextsItem <$> (fields .: "why") <*> (fields .: "context") <*> (fields .: "resourceIds") <*> (fields .: "annotationIds") <*> (fields .: "names") <* onlyMembers ["why", "context", "resourceIds", "annotationIds", "names"] fields)

instance ToJSON WorkerCitationCasesContextsItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (workerCitationCasesContextsItemWhy value))], [("context", toJSON (workerCitationCasesContextsItemContext value))], [("resourceIds", toJSON (workerCitationCasesContextsItemResourceIds value))], [("annotationIds", toJSON (workerCitationCasesContextsItemAnnotationIds value))], [("names", toJSON (workerCitationCasesContextsItemNames value))]]))

data WorkerCitationCasesTable = WorkerCitationCasesTable
  { workerCitationCasesTableComment :: Text,
    workerCitationCasesTableCases :: [WorkerCitationCasesCasesItem],
    workerCitationCasesTableContexts :: [WorkerCitationCasesContextsItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerCitationCasesTable where parseJSON = withObject "WorkerCitationCasesTable" (\fields -> WorkerCitationCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <*> (fields .: "contexts") <* onlyMembers ["$comment", "cases", "contexts"] fields)

instance ToJSON WorkerCitationCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (workerCitationCasesTableComment value))], [("cases", toJSON (workerCitationCasesTableCases value))], [("contexts", toJSON (workerCitationCasesTableContexts value))]]))

data WorkerFailureClassCasesStatus = WorkerFailureClassCasesStatusInteger Integer | WorkerFailureClassCasesStatusString Text deriving (Eq, Show)

instance FromJSON WorkerFailureClassCasesStatus where parseJSON = \value -> readMember "WorkerFailureClassCasesStatus" [([Signature {signatureKind = IntegerKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerFailureClassCasesStatusInteger <$> parseJSON value), ([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerFailureClassCasesStatusString <$> parseJSON value)] value

instance ToJSON WorkerFailureClassCasesStatus where
  toJSON (WorkerFailureClassCasesStatusInteger value) = toJSON value
  toJSON (WorkerFailureClassCasesStatusString value) = toJSON value

data WorkerFailureClassCasesVerdict = WorkerFailureClassCasesVerdict
  { workerFailureClassCasesVerdictFound :: Integer,
    workerFailureClassCasesVerdictCounted :: Integer,
    workerFailureClassCasesVerdictPieceChars :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerFailureClassCasesVerdict where parseJSON = withObject "WorkerFailureClassCasesVerdict" (\fields -> WorkerFailureClassCasesVerdict <$> (fields .: "found") <*> (fields .: "counted") <*> (fields .: "pieceChars") <* onlyMembers ["found", "counted", "pieceChars"] fields)

instance ToJSON WorkerFailureClassCasesVerdict where toJSON value = Object (KM.fromList (concat [[("found", toJSON (workerFailureClassCasesVerdictFound value))], [("counted", toJSON (workerFailureClassCasesVerdictCounted value))], [("pieceChars", toJSON (workerFailureClassCasesVerdictPieceChars value))]]))

data WorkerFailureClassCasesObject = WorkerFailureClassCasesObject
  { workerFailureClassCasesObjectName :: Maybe Text,
    workerFailureClassCasesObjectStopReason :: Maybe Text,
    workerFailureClassCasesObjectAborted :: Bool,
    workerFailureClassCasesObjectStatus :: Maybe WorkerFailureClassCasesStatus,
    workerFailureClassCasesObjectSalvage :: Maybe [Text],
    workerFailureClassCasesObjectVerdict :: Maybe WorkerFailureClassCasesVerdict
  }
  deriving (Eq, Show)

instance FromJSON WorkerFailureClassCasesObject where parseJSON = withObject "WorkerFailureClassCasesObject" (\fields -> WorkerFailureClassCasesObject <$> optional fields "name" <*> optional fields "stopReason" <*> statedConstant fields "aborted" (Bool True) <*> optional fields "status" <*> optional fields "salvage" <*> optional fields "verdict" <* onlyMembers ["name", "stopReason", "aborted", "status", "salvage", "verdict"] fields)

instance ToJSON WorkerFailureClassCasesObject where toJSON value = Object (KM.fromList (concat [optionalPair "name" (workerFailureClassCasesObjectName value), optionalPair "stopReason" (workerFailureClassCasesObjectStopReason value), if workerFailureClassCasesObjectAborted value then [("aborted", Bool True)] else [], optionalPair "status" (workerFailureClassCasesObjectStatus value), optionalPair "salvage" (workerFailureClassCasesObjectSalvage value), optionalPair "verdict" (workerFailureClassCasesObjectVerdict value)]))

data WorkerFailureClassCasesFailure = WorkerFailureClassCasesFailureObject WorkerFailureClassCasesObject | WorkerFailureClassCasesFailureString Text deriving (Eq, Show)

instance FromJSON WorkerFailureClassCasesFailure where parseJSON = \value -> readMember "WorkerFailureClassCasesFailure" [([Signature {signatureKind = ObjectKind, signatureRequired = [], signatureAllowed = Just ["name", "stopReason", "aborted", "status", "salvage", "verdict"], signatureFixed = [("aborted", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], WorkerFailureClassCasesFailureObject <$> parseJSON value), ([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerFailureClassCasesFailureString <$> parseJSON value)] value

instance ToJSON WorkerFailureClassCasesFailure where
  toJSON (WorkerFailureClassCasesFailureObject value) = toJSON value
  toJSON (WorkerFailureClassCasesFailureString value) = toJSON value

data WorkerFailureClassCasesFailureClass = WorkerFailureClassCasesFailureClassTransient | WorkerFailureClassCasesFailureClassDeterministic | WorkerFailureClassCasesFailureClassWithheld deriving (Eq, Show)

instance FromJSON WorkerFailureClassCasesFailureClass where parseJSON = \value -> if value == String "transient" then pure WorkerFailureClassCasesFailureClassTransient else if value == String "deterministic" then pure WorkerFailureClassCasesFailureClassDeterministic else if value == String "withheld" then pure WorkerFailureClassCasesFailureClassWithheld else fail "unknown enumeration member"

instance ToJSON WorkerFailureClassCasesFailureClass where
  toJSON WorkerFailureClassCasesFailureClassTransient = String "transient"
  toJSON WorkerFailureClassCasesFailureClassDeterministic = String "deterministic"
  toJSON WorkerFailureClassCasesFailureClassWithheld = String "withheld"

workerFailureClassCasesFailureClassText :: WorkerFailureClassCasesFailureClass -> Text
workerFailureClassCasesFailureClassText WorkerFailureClassCasesFailureClassTransient = "transient"
workerFailureClassCasesFailureClassText WorkerFailureClassCasesFailureClassDeterministic = "deterministic"
workerFailureClassCasesFailureClassText WorkerFailureClassCasesFailureClassWithheld = "withheld"

data WorkerFailureClassCasesCasesItem = WorkerFailureClassCasesCasesItem
  { workerFailureClassCasesCasesItemWhy :: Text,
    workerFailureClassCasesCasesItemFailure :: Maybe WorkerFailureClassCasesFailure,
    workerFailureClassCasesCasesItemFailureClass :: Maybe WorkerFailureClassCasesFailureClass
  }
  deriving (Eq, Show)

instance FromJSON WorkerFailureClassCasesCasesItem where parseJSON = withObject "WorkerFailureClassCasesCasesItem" (\fields -> WorkerFailureClassCasesCasesItem <$> (fields .: "why") <*> (fields .: "failure") <*> (fields .: "failureClass") <* onlyMembers ["why", "failure", "failureClass"] fields)

instance ToJSON WorkerFailureClassCasesCasesItem where toJSON value = Object (KM.fromList (concat [[("why", toJSON (workerFailureClassCasesCasesItemWhy value))], [("failure", toJSON (workerFailureClassCasesCasesItemFailure value))], [("failureClass", toJSON (workerFailureClassCasesCasesItemFailureClass value))]]))

data WorkerFailureClassCasesTable = WorkerFailureClassCasesTable
  { workerFailureClassCasesTableComment :: Text,
    workerFailureClassCasesTableCases :: [WorkerFailureClassCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerFailureClassCasesTable where parseJSON = withObject "WorkerFailureClassCasesTable" (\fields -> WorkerFailureClassCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON WorkerFailureClassCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (workerFailureClassCasesTableComment value))], [("cases", toJSON (workerFailureClassCasesTableCases value))]]))

data WorkerParserCasesMotivation = WorkerParserCasesMotivationAssessing | WorkerParserCasesMotivationCommenting | WorkerParserCasesMotivationHighlighting | WorkerParserCasesMotivationLinking | WorkerParserCasesMotivationTagging deriving (Eq, Show)

instance FromJSON WorkerParserCasesMotivation where parseJSON = \value -> if value == String "assessing" then pure WorkerParserCasesMotivationAssessing else if value == String "commenting" then pure WorkerParserCasesMotivationCommenting else if value == String "highlighting" then pure WorkerParserCasesMotivationHighlighting else if value == String "linking" then pure WorkerParserCasesMotivationLinking else if value == String "tagging" then pure WorkerParserCasesMotivationTagging else fail "unknown enumeration member"

instance ToJSON WorkerParserCasesMotivation where
  toJSON WorkerParserCasesMotivationAssessing = String "assessing"
  toJSON WorkerParserCasesMotivationCommenting = String "commenting"
  toJSON WorkerParserCasesMotivationHighlighting = String "highlighting"
  toJSON WorkerParserCasesMotivationLinking = String "linking"
  toJSON WorkerParserCasesMotivationTagging = String "tagging"

workerParserCasesMotivationText :: WorkerParserCasesMotivation -> Text
workerParserCasesMotivationText WorkerParserCasesMotivationAssessing = "assessing"
workerParserCasesMotivationText WorkerParserCasesMotivationCommenting = "commenting"
workerParserCasesMotivationText WorkerParserCasesMotivationHighlighting = "highlighting"
workerParserCasesMotivationText WorkerParserCasesMotivationLinking = "linking"
workerParserCasesMotivationText WorkerParserCasesMotivationTagging = "tagging"

data WorkerParserCasesElements = WorkerParserCasesElements
  { workerParserCasesElementsElements :: [Value],
    workerParserCasesElementsStopReason :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesElements where parseJSON = withObject "WorkerParserCasesElements" (\fields -> WorkerParserCasesElements <$> (fields .: "elements") <*> (fields .: "stopReason") <* onlyMembers ["elements", "stopReason"] fields)

instance ToJSON WorkerParserCasesElements where toJSON value = Object (KM.fromList (concat [[("elements", toJSON (workerParserCasesElementsElements value))], [("stopReason", toJSON (workerParserCasesElementsStopReason value))]]))

data WorkerParserCasesText = WorkerParserCasesText
  { workerParserCasesTextText :: Text,
    workerParserCasesTextStopReason :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesText where parseJSON = withObject "WorkerParserCasesText" (\fields -> WorkerParserCasesText <$> (fields .: "text") <*> (fields .: "stopReason") <* onlyMembers ["text", "stopReason"] fields)

instance ToJSON WorkerParserCasesText where toJSON value = Object (KM.fromList (concat [[("text", toJSON (workerParserCasesTextText value))], [("stopReason", toJSON (workerParserCasesTextStopReason value))]]))

data WorkerParserCasesReply = WorkerParserCasesReplyElements WorkerParserCasesElements | WorkerParserCasesReplyText WorkerParserCasesText deriving (Eq, Show)

instance FromJSON WorkerParserCasesReply where parseJSON = \value -> readMember "WorkerParserCasesReply" [([Signature {signatureKind = ObjectKind, signatureRequired = ["elements", "stopReason"], signatureAllowed = Just ["elements", "stopReason"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesReplyElements <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["text", "stopReason"], signatureAllowed = Just ["text", "stopReason"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesReplyText <$> parseJSON value)] value

instance ToJSON WorkerParserCasesReply where
  toJSON (WorkerParserCasesReplyElements value) = toJSON value
  toJSON (WorkerParserCasesReplyText value) = toJSON value

data WorkerParserCasesFails = WorkerParserCasesFails deriving (Eq, Show)

instance FromJSON WorkerParserCasesFails where parseJSON = withObject "WorkerParserCasesFails" (\fields -> pure WorkerParserCasesFails <* constant fields "fails" (Bool True) <* onlyMembers ["fails"] fields)

instance ToJSON WorkerParserCasesFails where toJSON _ = Object (KM.fromList (concat [[("fails", Bool True)]]))

workerParserCasesFailsFails :: WorkerParserCasesFails -> Bool
workerParserCasesFailsFails _ = True

data WorkerParserCasesCount = WorkerParserCasesCountElements WorkerParserCasesElements | WorkerParserCasesCountText WorkerParserCasesText | WorkerParserCasesCountFails WorkerParserCasesFails deriving (Eq, Show)

instance FromJSON WorkerParserCasesCount where parseJSON = \value -> readMember "WorkerParserCasesCount" [([Signature {signatureKind = ObjectKind, signatureRequired = ["elements", "stopReason"], signatureAllowed = Just ["elements", "stopReason"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesCountElements <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["text", "stopReason"], signatureAllowed = Just ["text", "stopReason"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesCountText <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["fails"], signatureAllowed = Just ["fails"], signatureFixed = [("fails", [Bool True])], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesCountFails <$> parseJSON value)] value

instance ToJSON WorkerParserCasesCount where
  toJSON (WorkerParserCasesCountElements value) = toJSON value
  toJSON (WorkerParserCasesCountText value) = toJSON value
  toJSON (WorkerParserCasesCountFails value) = toJSON value

data WorkerParserCasesPassage = WorkerParserCasesPassage
  { workerParserCasesPassageExact :: Text,
    workerParserCasesPassageStart :: Integer,
    workerParserCasesPassageEnd :: Integer,
    workerParserCasesPassagePrefix :: Maybe Text,
    workerParserCasesPassageSuffix :: Maybe Text,
    workerParserCasesPassageComment :: Maybe Text,
    workerParserCasesPassageAssessment :: Maybe Text,
    workerParserCasesPassageCategory :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesPassage where parseJSON = withObject "WorkerParserCasesPassage" (\fields -> WorkerParserCasesPassage <$> (fields .: "exact") <*> (fields .: "start") <*> (fields .: "end") <*> optional fields "prefix" <*> optional fields "suffix" <*> optional fields "comment" <*> optional fields "assessment" <*> optional fields "category" <* onlyMembers ["exact", "start", "end", "prefix", "suffix", "comment", "assessment", "category"] fields)

instance ToJSON WorkerParserCasesPassage where toJSON value = Object (KM.fromList (concat [[("exact", toJSON (workerParserCasesPassageExact value))], [("start", toJSON (workerParserCasesPassageStart value))], [("end", toJSON (workerParserCasesPassageEnd value))], optionalPair "prefix" (workerParserCasesPassagePrefix value), optionalPair "suffix" (workerParserCasesPassageSuffix value), optionalPair "comment" (workerParserCasesPassageComment value), optionalPair "assessment" (workerParserCasesPassageAssessment value), optionalPair "category" (workerParserCasesPassageCategory value)]))

data WorkerParserCasesMention = WorkerParserCasesMention
  { workerParserCasesMentionExact :: Text,
    workerParserCasesMentionEntityType :: Text,
    workerParserCasesMentionPrefix :: Maybe Text,
    workerParserCasesMentionSuffix :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesMention where parseJSON = withObject "WorkerParserCasesMention" (\fields -> WorkerParserCasesMention <$> (fields .: "exact") <*> (fields .: "entityType") <*> optional fields "prefix" <*> optional fields "suffix" <* onlyMembers ["exact", "entityType", "prefix", "suffix"] fields)

instance ToJSON WorkerParserCasesMention where toJSON value = Object (KM.fromList (concat [[("exact", toJSON (workerParserCasesMentionExact value))], [("entityType", toJSON (workerParserCasesMentionEntityType value))], optionalPair "prefix" (workerParserCasesMentionPrefix value), optionalPair "suffix" (workerParserCasesMentionSuffix value)]))

data WorkerParserCasesItemsItem = WorkerParserCasesItemsItemPassage WorkerParserCasesPassage | WorkerParserCasesItemsItemMention WorkerParserCasesMention deriving (Eq, Show)

instance FromJSON WorkerParserCasesItemsItem where parseJSON = \value -> readMember "WorkerParserCasesItemsItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["exact", "start", "end"], signatureAllowed = Just ["exact", "start", "end", "prefix", "suffix", "comment", "assessment", "category"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesItemsItemPassage <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["exact", "entityType"], signatureAllowed = Just ["exact", "entityType", "prefix", "suffix"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesItemsItemMention <$> parseJSON value)] value

instance ToJSON WorkerParserCasesItemsItem where
  toJSON (WorkerParserCasesItemsItemPassage value) = toJSON value
  toJSON (WorkerParserCasesItemsItemMention value) = toJSON value

data WorkerParserCasesWorkerFailureClassCasesVerdict = WorkerParserCasesWorkerFailureClassCasesVerdict
  { workerParserCasesWorkerFailureClassCasesVerdictFound :: Integer,
    workerParserCasesWorkerFailureClassCasesVerdictCounted :: Integer,
    workerParserCasesWorkerFailureClassCasesVerdictPieceChars :: Integer
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesWorkerFailureClassCasesVerdict where parseJSON = withObject "WorkerParserCasesWorkerFailureClassCasesVerdict" (\fields -> WorkerParserCasesWorkerFailureClassCasesVerdict <$> (fields .: "found") <*> (fields .: "counted") <*> (fields .: "pieceChars") <* onlyMembers ["found", "counted", "pieceChars"] fields)

instance ToJSON WorkerParserCasesWorkerFailureClassCasesVerdict where toJSON value = Object (KM.fromList (concat [[("found", toJSON (workerParserCasesWorkerFailureClassCasesVerdictFound value))], [("counted", toJSON (workerParserCasesWorkerFailureClassCasesVerdictCounted value))], [("pieceChars", toJSON (workerParserCasesWorkerFailureClassCasesVerdictPieceChars value))]]))

data WorkerParserCasesReadRead = WorkerParserCasesReadRead
  { workerParserCasesReadReadItems :: [WorkerParserCasesItemsItem],
    workerParserCasesReadReadDropped :: Integer,
    workerParserCasesReadReadCounted :: Maybe [Integer],
    workerParserCasesReadReadUnchecked :: Maybe Integer,
    workerParserCasesReadReadUnderReported :: Maybe [WorkerParserCasesWorkerFailureClassCasesVerdict]
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesReadRead where parseJSON = withObject "WorkerParserCasesReadRead" (\fields -> WorkerParserCasesReadRead <$> (fields .: "items") <*> (fields .: "dropped") <*> optional fields "counted" <*> optional fields "unchecked" <*> optional fields "underReported" <* onlyMembers ["items", "dropped", "counted", "unchecked", "underReported"] fields)

instance ToJSON WorkerParserCasesReadRead where toJSON value = Object (KM.fromList (concat [[("items", toJSON (workerParserCasesReadReadItems value))], [("dropped", toJSON (workerParserCasesReadReadDropped value))], optionalPair "counted" (workerParserCasesReadReadCounted value), optionalPair "unchecked" (workerParserCasesReadReadUnchecked value), optionalPair "underReported" (workerParserCasesReadReadUnderReported value)]))

data WorkerParserCasesRead = WorkerParserCasesRead
  { workerParserCasesReadWhy :: Text,
    workerParserCasesReadMotivation :: WorkerParserCasesMotivation,
    workerParserCasesReadText :: Text,
    workerParserCasesReadCategory :: Maybe Text,
    workerParserCasesReadEntityType :: Maybe Text,
    workerParserCasesReadReply :: WorkerParserCasesReply,
    workerParserCasesReadCount :: Maybe WorkerParserCasesCount,
    workerParserCasesReadCountCalls :: Maybe Integer,
    workerParserCasesReadCalls :: Integer,
    workerParserCasesReadRead :: WorkerParserCasesReadRead
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesRead where parseJSON = withObject "WorkerParserCasesRead" (\fields -> WorkerParserCasesRead <$> (fields .: "why") <*> (fields .: "motivation") <*> (fields .: "text") <*> optional fields "category" <*> optional fields "entityType" <*> (fields .: "reply") <*> optional fields "count" <*> optional fields "countCalls" <*> (fields .: "calls") <*> (fields .: "read") <* onlyMembers ["why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls", "calls", "read"] fields)

instance ToJSON WorkerParserCasesRead where toJSON value = Object (KM.fromList (concat [[("why", toJSON (workerParserCasesReadWhy value))], [("motivation", toJSON (workerParserCasesReadMotivation value))], [("text", toJSON (workerParserCasesReadText value))], optionalPair "category" (workerParserCasesReadCategory value), optionalPair "entityType" (workerParserCasesReadEntityType value), [("reply", toJSON (workerParserCasesReadReply value))], optionalPair "count" (workerParserCasesReadCount value), optionalPair "countCalls" (workerParserCasesReadCountCalls value), [("calls", toJSON (workerParserCasesReadCalls value))], [("read", toJSON (workerParserCasesReadRead value))]]))

data WorkerParserCasesWorkerFailureClassCasesStatus = WorkerParserCasesWorkerFailureClassCasesStatusInteger Integer | WorkerParserCasesWorkerFailureClassCasesStatusString Text deriving (Eq, Show)

instance FromJSON WorkerParserCasesWorkerFailureClassCasesStatus where parseJSON = \value -> readMember "WorkerParserCasesWorkerFailureClassCasesStatus" [([Signature {signatureKind = IntegerKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesWorkerFailureClassCasesStatusInteger <$> parseJSON value), ([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesWorkerFailureClassCasesStatusString <$> parseJSON value)] value

instance ToJSON WorkerParserCasesWorkerFailureClassCasesStatus where
  toJSON (WorkerParserCasesWorkerFailureClassCasesStatusInteger value) = toJSON value
  toJSON (WorkerParserCasesWorkerFailureClassCasesStatusString value) = toJSON value

data WorkerParserCasesWorkerFailureClassCasesFailure = WorkerParserCasesWorkerFailureClassCasesFailure
  { workerParserCasesWorkerFailureClassCasesFailureName :: Maybe Text,
    workerParserCasesWorkerFailureClassCasesFailureStopReason :: Maybe Text,
    workerParserCasesWorkerFailureClassCasesFailureAborted :: Bool,
    workerParserCasesWorkerFailureClassCasesFailureStatus :: Maybe WorkerParserCasesWorkerFailureClassCasesStatus,
    workerParserCasesWorkerFailureClassCasesFailureSalvage :: Maybe [Text],
    workerParserCasesWorkerFailureClassCasesFailureVerdict :: Maybe WorkerParserCasesWorkerFailureClassCasesVerdict
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesWorkerFailureClassCasesFailure where parseJSON = withObject "WorkerParserCasesWorkerFailureClassCasesFailure" (\fields -> WorkerParserCasesWorkerFailureClassCasesFailure <$> optional fields "name" <*> optional fields "stopReason" <*> statedConstant fields "aborted" (Bool True) <*> optional fields "status" <*> optional fields "salvage" <*> optional fields "verdict" <* onlyMembers ["name", "stopReason", "aborted", "status", "salvage", "verdict"] fields)

instance ToJSON WorkerParserCasesWorkerFailureClassCasesFailure where toJSON value = Object (KM.fromList (concat [optionalPair "name" (workerParserCasesWorkerFailureClassCasesFailureName value), optionalPair "stopReason" (workerParserCasesWorkerFailureClassCasesFailureStopReason value), if workerParserCasesWorkerFailureClassCasesFailureAborted value then [("aborted", Bool True)] else [], optionalPair "status" (workerParserCasesWorkerFailureClassCasesFailureStatus value), optionalPair "salvage" (workerParserCasesWorkerFailureClassCasesFailureSalvage value), optionalPair "verdict" (workerParserCasesWorkerFailureClassCasesFailureVerdict value)]))

data WorkerParserCasesRefused = WorkerParserCasesRefused
  { workerParserCasesRefusedWhy :: Text,
    workerParserCasesRefusedMotivation :: WorkerParserCasesMotivation,
    workerParserCasesRefusedText :: Text,
    workerParserCasesRefusedCategory :: Maybe Text,
    workerParserCasesRefusedEntityType :: Maybe Text,
    workerParserCasesRefusedReply :: WorkerParserCasesReply,
    workerParserCasesRefusedCount :: Maybe WorkerParserCasesCount,
    workerParserCasesRefusedCountCalls :: Maybe Integer,
    workerParserCasesRefusedCalls :: Integer,
    workerParserCasesRefusedRefused :: WorkerParserCasesWorkerFailureClassCasesFailure
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesRefused where parseJSON = withObject "WorkerParserCasesRefused" (\fields -> WorkerParserCasesRefused <$> (fields .: "why") <*> (fields .: "motivation") <*> (fields .: "text") <*> optional fields "category" <*> optional fields "entityType" <*> (fields .: "reply") <*> optional fields "count" <*> optional fields "countCalls" <*> (fields .: "calls") <*> (fields .: "refused") <* onlyMembers ["why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls", "calls", "refused"] fields)

instance ToJSON WorkerParserCasesRefused where toJSON value = Object (KM.fromList (concat [[("why", toJSON (workerParserCasesRefusedWhy value))], [("motivation", toJSON (workerParserCasesRefusedMotivation value))], [("text", toJSON (workerParserCasesRefusedText value))], optionalPair "category" (workerParserCasesRefusedCategory value), optionalPair "entityType" (workerParserCasesRefusedEntityType value), [("reply", toJSON (workerParserCasesRefusedReply value))], optionalPair "count" (workerParserCasesRefusedCount value), optionalPair "countCalls" (workerParserCasesRefusedCountCalls value), [("calls", toJSON (workerParserCasesRefusedCalls value))], [("refused", toJSON (workerParserCasesRefusedRefused value))]]))

data WorkerParserCasesCasesItem = WorkerParserCasesCasesItemRead WorkerParserCasesRead | WorkerParserCasesCasesItemRefused WorkerParserCasesRefused deriving (Eq, Show)

instance FromJSON WorkerParserCasesCasesItem where parseJSON = \value -> readMember "WorkerParserCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "motivation", "text", "reply", "calls", "read"], signatureAllowed = Just ["why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls", "calls", "read"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesCasesItemRead <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "motivation", "text", "reply", "calls", "refused"], signatureAllowed = Just ["why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls", "calls", "refused"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerParserCasesCasesItemRefused <$> parseJSON value)] value

instance ToJSON WorkerParserCasesCasesItem where
  toJSON (WorkerParserCasesCasesItemRead value) = toJSON value
  toJSON (WorkerParserCasesCasesItemRefused value) = toJSON value

data WorkerParserCasesTable = WorkerParserCasesTable
  { workerParserCasesTableComment :: Text,
    workerParserCasesTableCases :: [WorkerParserCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerParserCasesTable where parseJSON = withObject "WorkerParserCasesTable" (\fields -> WorkerParserCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON WorkerParserCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (workerParserCasesTableComment value))], [("cases", toJSON (workerParserCasesTableCases value))]]))

data WorkerPromptCasesOptions = WorkerPromptCasesOptions
  { workerPromptCasesOptionsNumPredict :: Integer,
    workerPromptCasesOptionsNumCtx :: Integer,
    workerPromptCasesOptionsTemperature :: Scientific
  }
  deriving (Eq, Show)

instance FromJSON WorkerPromptCasesOptions where parseJSON = withObject "WorkerPromptCasesOptions" (\fields -> WorkerPromptCasesOptions <$> (fields .: "num_predict") <*> (fields .: "num_ctx") <*> (fields .: "temperature") <* onlyMembers ["num_predict", "num_ctx", "temperature"] fields)

instance ToJSON WorkerPromptCasesOptions where toJSON value = Object (KM.fromList (concat [[("num_predict", toJSON (workerPromptCasesOptionsNumPredict value))], [("num_ctx", toJSON (workerPromptCasesOptionsNumCtx value))], [("temperature", toJSON (workerPromptCasesOptionsTemperature value))]]))

data WorkerPromptCasesOllama = WorkerPromptCasesOllama
  { workerPromptCasesOllamaContextLength :: Integer,
    workerPromptCasesOllamaOptions :: WorkerPromptCasesOptions
  }
  deriving (Eq, Show)

instance FromJSON WorkerPromptCasesOllama where parseJSON = withObject "WorkerPromptCasesOllama" (\fields -> WorkerPromptCasesOllama <$> (fields .: "contextLength") <*> (fields .: "options") <* constant fields "provider" (String "ollama") <* onlyMembers ["provider", "contextLength", "options"] fields)

instance ToJSON WorkerPromptCasesOllama where toJSON value = Object (KM.fromList (concat [[("provider", String "ollama")], [("contextLength", toJSON (workerPromptCasesOllamaContextLength value))], [("options", toJSON (workerPromptCasesOllamaOptions value))]]))

workerPromptCasesOllamaProvider :: WorkerPromptCasesOllama -> Text
workerPromptCasesOllamaProvider _ = "ollama"

data WorkerPromptCasesAnthropic = WorkerPromptCasesAnthropic
  { workerPromptCasesAnthropicMaxInputTokens :: Integer,
    workerPromptCasesAnthropicMaxOutputTokens :: Integer,
    workerPromptCasesAnthropicMaxTokens :: Integer,
    workerPromptCasesAnthropicStream :: Bool
  }
  deriving (Eq, Show)

instance FromJSON WorkerPromptCasesAnthropic where parseJSON = withObject "WorkerPromptCasesAnthropic" (\fields -> WorkerPromptCasesAnthropic <$> (fields .: "maxInputTokens") <*> (fields .: "maxOutputTokens") <*> (fields .: "maxTokens") <*> (fields .: "stream") <* constant fields "provider" (String "anthropic") <* onlyMembers ["provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"] fields)

instance ToJSON WorkerPromptCasesAnthropic where toJSON value = Object (KM.fromList (concat [[("provider", String "anthropic")], [("maxInputTokens", toJSON (workerPromptCasesAnthropicMaxInputTokens value))], [("maxOutputTokens", toJSON (workerPromptCasesAnthropicMaxOutputTokens value))], [("maxTokens", toJSON (workerPromptCasesAnthropicMaxTokens value))], [("stream", toJSON (workerPromptCasesAnthropicStream value))]]))

workerPromptCasesAnthropicProvider :: WorkerPromptCasesAnthropic -> Text
workerPromptCasesAnthropicProvider _ = "anthropic"

data WorkerPromptCasesRequestsItem = WorkerPromptCasesRequestsItemOllama WorkerPromptCasesOllama | WorkerPromptCasesRequestsItemAnthropic WorkerPromptCasesAnthropic deriving (Eq, Show)

instance FromJSON WorkerPromptCasesRequestsItem where parseJSON = \value -> readMember "WorkerPromptCasesRequestsItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["provider", "contextLength", "options"], signatureAllowed = Just ["provider", "contextLength", "options"], signatureFixed = [("provider", [String "ollama"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerPromptCasesRequestsItemOllama <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"], signatureAllowed = Just ["provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"], signatureFixed = [("provider", [String "anthropic"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerPromptCasesRequestsItemAnthropic <$> parseJSON value)] value

instance ToJSON WorkerPromptCasesRequestsItem where
  toJSON (WorkerPromptCasesRequestsItemOllama value) = toJSON value
  toJSON (WorkerPromptCasesRequestsItemAnthropic value) = toJSON value

data WorkerPromptCasesMark = WorkerPromptCasesMark
  { workerPromptCasesMarkWhy :: Text,
    workerPromptCasesMarkName :: Text,
    workerPromptCasesMarkParams :: Value,
    workerPromptCasesMarkSchema :: Maybe Value,
    workerPromptCasesMarkAsks :: Text,
    workerPromptCasesMarkAbout :: Maybe Text,
    workerPromptCasesMarkPiece :: Text,
    workerPromptCasesMarkPrompt :: Text,
    workerPromptCasesMarkRequests :: [WorkerPromptCasesRequestsItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerPromptCasesMark where parseJSON = withObject "WorkerPromptCasesMark" (\fields -> WorkerPromptCasesMark <$> (fields .: "why") <*> (fields .: "name") <*> (fields .: "params") <*> optional fields "schema" <*> (fields .: "asks") <*> optional fields "about" <*> (fields .: "piece") <*> (fields .: "prompt") <*> (fields .: "requests") <* constant fields "job" (String "mark") <* onlyMembers ["why", "name", "job", "params", "schema", "asks", "about", "piece", "prompt", "requests"] fields)

instance ToJSON WorkerPromptCasesMark where toJSON value = Object (KM.fromList (concat [[("why", toJSON (workerPromptCasesMarkWhy value))], [("name", toJSON (workerPromptCasesMarkName value))], [("job", String "mark")], [("params", toJSON (workerPromptCasesMarkParams value))], optionalPair "schema" (workerPromptCasesMarkSchema value), [("asks", toJSON (workerPromptCasesMarkAsks value))], optionalPair "about" (workerPromptCasesMarkAbout value), [("piece", toJSON (workerPromptCasesMarkPiece value))], [("prompt", toJSON (workerPromptCasesMarkPrompt value))], [("requests", toJSON (workerPromptCasesMarkRequests value))]]))

workerPromptCasesMarkJob :: WorkerPromptCasesMark -> Text
workerPromptCasesMarkJob _ = "mark"

data WorkerPromptCasesRepair = WorkerPromptCasesRepair
  { workerPromptCasesRepairError :: Text,
    workerPromptCasesRepairSource :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerPromptCasesRepair where parseJSON = withObject "WorkerPromptCasesRepair" (\fields -> WorkerPromptCasesRepair <$> (fields .: "error") <*> (fields .: "source") <* onlyMembers ["error", "source"] fields)

instance ToJSON WorkerPromptCasesRepair where toJSON value = Object (KM.fromList (concat [[("error", toJSON (workerPromptCasesRepairError value))], [("source", toJSON (workerPromptCasesRepairSource value))]]))

data WorkerPromptCasesYield = WorkerPromptCasesYield
  { workerPromptCasesYieldWhy :: Text,
    workerPromptCasesYieldName :: Text,
    workerPromptCasesYieldParams :: Value,
    workerPromptCasesYieldRepair :: Maybe WorkerPromptCasesRepair,
    workerPromptCasesYieldPiece :: Text,
    workerPromptCasesYieldPrompt :: Text,
    workerPromptCasesYieldRequests :: [WorkerPromptCasesRequestsItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerPromptCasesYield where parseJSON = withObject "WorkerPromptCasesYield" (\fields -> WorkerPromptCasesYield <$> (fields .: "why") <*> (fields .: "name") <*> (fields .: "params") <*> optional fields "repair" <*> (fields .: "piece") <*> (fields .: "prompt") <*> (fields .: "requests") <* constant fields "job" (String "yield") <* onlyMembers ["why", "name", "job", "params", "repair", "piece", "prompt", "requests"] fields)

instance ToJSON WorkerPromptCasesYield where toJSON value = Object (KM.fromList (concat [[("why", toJSON (workerPromptCasesYieldWhy value))], [("name", toJSON (workerPromptCasesYieldName value))], [("job", String "yield")], [("params", toJSON (workerPromptCasesYieldParams value))], optionalPair "repair" (workerPromptCasesYieldRepair value), [("piece", toJSON (workerPromptCasesYieldPiece value))], [("prompt", toJSON (workerPromptCasesYieldPrompt value))], [("requests", toJSON (workerPromptCasesYieldRequests value))]]))

workerPromptCasesYieldJob :: WorkerPromptCasesYield -> Text
workerPromptCasesYieldJob _ = "yield"

data WorkerPromptCasesCasesItem = WorkerPromptCasesCasesItemMark WorkerPromptCasesMark | WorkerPromptCasesCasesItemYield WorkerPromptCasesYield deriving (Eq, Show)

instance FromJSON WorkerPromptCasesCasesItem where parseJSON = \value -> readMember "WorkerPromptCasesCasesItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "name", "job", "params", "asks", "piece", "prompt", "requests"], signatureAllowed = Just ["why", "name", "job", "params", "schema", "asks", "about", "piece", "prompt", "requests"], signatureFixed = [("job", [String "mark"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerPromptCasesCasesItemMark <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["why", "name", "job", "params", "piece", "prompt", "requests"], signatureAllowed = Just ["why", "name", "job", "params", "repair", "piece", "prompt", "requests"], signatureFixed = [("job", [String "yield"])], signatureShape = Nothing, signatureValues = Nothing}], WorkerPromptCasesCasesItemYield <$> parseJSON value)] value

instance ToJSON WorkerPromptCasesCasesItem where
  toJSON (WorkerPromptCasesCasesItemMark value) = toJSON value
  toJSON (WorkerPromptCasesCasesItemYield value) = toJSON value

data WorkerPromptCasesTable = WorkerPromptCasesTable
  { workerPromptCasesTableComment :: Text,
    workerPromptCasesTableCases :: [WorkerPromptCasesCasesItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerPromptCasesTable where parseJSON = withObject "WorkerPromptCasesTable" (\fields -> WorkerPromptCasesTable <$> (fields .: "$comment") <*> (fields .: "cases") <* onlyMembers ["$comment", "cases"] fields)

instance ToJSON WorkerPromptCasesTable where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (workerPromptCasesTableComment value))], [("cases", toJSON (workerPromptCasesTableCases value))]]))

-- | A table of Protocol's: its file in the tree; its loader's read of it from the tree laid at a root, written back as JSON; and the file as JSON, as the tree states it.
data Table = Table
  { tablePath :: FilePath,
    tableRead :: FilePath -> IO Value,
    tableStated :: FilePath -> IO Value
  }

-- | Every table of Protocol's, in its model's order.
tables :: [Table]
tables = [Table "specs/src/annotations/builder-cases.json" (fmap toJSON . annotationsBuilderCases) (flip load "specs/src/annotations/builder-cases.json"), Table "specs/src/annotations/id-cases.json" (fmap toJSON . annotationsIdCases) (flip load "specs/src/annotations/id-cases.json"), Table "specs/src/annotations/pdf-locate-cases.json" (fmap toJSON . annotationsPdfLocateCases) (flip load "specs/src/annotations/pdf-locate-cases.json"), Table "specs/src/annotations/reader-cases.json" (fmap toJSON . annotationsReaderCases) (flip load "specs/src/annotations/reader-cases.json"), Table "specs/src/annotations/reconcile-cases.json" (fmap toJSON . annotationsReconcileCases) (flip load "specs/src/annotations/reconcile-cases.json"), Table "specs/src/annotations/region-cases.json" (fmap toJSON . annotationsRegionCases) (flip load "specs/src/annotations/region-cases.json"), Table "specs/src/archivist/default-entity-types.json" (fmap toJSON . archivistDefaultEntityTypes) (flip load "specs/src/archivist/default-entity-types.json"), Table "specs/src/archivist/layout.json" (fmap toJSON . archivistLayout) (flip load "specs/src/archivist/layout.json"), Table "specs/src/archivist/messages.json" (fmap toJSON . archivistMessages) (flip load "specs/src/archivist/messages.json"), Table "specs/src/archivist/shard-cases.json" (fmap toJSON . archivistShardCases) (flip load "specs/src/archivist/shard-cases.json"), Table "specs/src/bus/answer-cases.json" (fmap toJSON . busAnswerCases) (flip load "specs/src/bus/answer-cases.json"), Table "specs/src/bus/event-id-cases.json" (fmap toJSON . busEventIdCases) (flip load "specs/src/bus/event-id-cases.json"), Table "specs/src/bus/frame-cases.json" (fmap toJSON . busFrameCases) (flip load "specs/src/bus/frame-cases.json"), Table "specs/src/bus/log-cases.json" (fmap toJSON . busLogCases) (flip load "specs/src/bus/log-cases.json"), Table "specs/src/bus/registry.json" (fmap toJSON . busRegistry) (flip load "specs/src/bus/registry.json"), Table "specs/src/bus/reply-bounds.json" (fmap toJSON . busReplyBounds) (flip load "specs/src/bus/reply-bounds.json"), Table "specs/src/client/clock-cases.json" (fmap toJSON . clientClockCases) (flip load "specs/src/client/clock-cases.json"), Table "specs/src/client/connection-states.json" (fmap toJSON . clientConnectionStates) (flip load "specs/src/client/connection-states.json"), Table "specs/src/client/discovery-absent.json" (fmap toJSON . clientDiscoveryAbsent) (flip load "specs/src/client/discovery-absent.json"), Table "specs/src/client/option-defaults.json" (fmap toJSON . clientOptionDefaults) (flip load "specs/src/client/option-defaults.json"), Table "specs/src/client/refresh.json" (fmap toJSON . clientRefresh) (flip load "specs/src/client/refresh.json"), Table "specs/src/client/registry.json" (fmap toJSON . clientRegistry) (flip load "specs/src/client/registry.json"), Table "specs/src/client/shape-cases.json" (fmap toJSON . clientShapeCases) (flip load "specs/src/client/shape-cases.json"), Table "specs/src/client/state-units.json" (fmap toJSON . clientStateUnits) (flip load "specs/src/client/state-units.json"), Table "specs/src/client/surface.json" (fmap toJSON . clientSurface) (flip load "specs/src/client/surface.json"), Table "specs/src/client/testing.json" (fmap toJSON . clientTesting) (flip load "specs/src/client/testing.json"), Table "specs/src/client/timing.json" (fmap toJSON . clientTiming) (flip load "specs/src/client/timing.json"), Table "specs/src/control/cli.json" (fmap toJSON . controlCli) (flip load "specs/src/control/cli.json"), Table "specs/src/control/methods.json" (fmap toJSON . controlMethods) (flip load "specs/src/control/methods.json"), Table "specs/src/control/request-cases.json" (fmap toJSON . controlRequestCases) (flip load "specs/src/control/request-cases.json"), Table "specs/src/control/rpc-codes.json" (fmap toJSON . controlRpcCodes) (flip load "specs/src/control/rpc-codes.json"), Table "specs/src/control/service-groups.json" (fmap toJSON . controlServiceGroups) (flip load "specs/src/control/service-groups.json"), Table "specs/src/dispatcher/messages.json" (fmap toJSON . dispatcherMessages) (flip load "specs/src/dispatcher/messages.json"), Table "specs/src/embedding/requests.json" (fmap toJSON . embeddingRequests) (flip load "specs/src/embedding/requests.json"), Table "specs/src/errors/codes.json" (fmap toJSON . errorsCodes) (flip load "specs/src/errors/codes.json"), Table "specs/src/follower/follow-cases.json" (fmap toJSON . followerFollowCases) (flip load "specs/src/follower/follow-cases.json"), Table "specs/src/gateway/media-token.json" (fmap toJSON . gatewayMediaToken) (flip load "specs/src/gateway/media-token.json"), Table "specs/src/gateway/messages.json" (fmap toJSON . gatewayMessages) (flip load "specs/src/gateway/messages.json"), Table "specs/src/gateway/response-headers.json" (fmap toJSON . gatewayResponseHeaders) (flip load "specs/src/gateway/response-headers.json"), Table "specs/src/graph/codec-cases.json" (fmap toJSON . graphCodecCases) (flip load "specs/src/graph/codec-cases.json"), Table "specs/src/graph/database-cases.json" (fmap toJSON . graphDatabaseCases) (flip load "specs/src/graph/database-cases.json"), Table "specs/src/graph/schema.json" (fmap toJSON . graphSchema) (flip load "specs/src/graph/schema.json"), Table "specs/src/graph/store-cases.json" (fmap toJSON . graphStoreCases) (flip load "specs/src/graph/store-cases.json"), Table "specs/src/identifiers/kinds.json" (fmap toJSON . identifiersKinds) (flip load "specs/src/identifiers/kinds.json"), Table "specs/src/inference/provider-keys.json" (fmap toJSON . inferenceProviderKeys) (flip load "specs/src/inference/provider-keys.json"), Table "specs/src/jobs/budgets.json" (fmap toJSON . jobsBudgets) (flip load "specs/src/jobs/budgets.json"), Table "specs/src/jobs/filter-cases.json" (fmap toJSON . jobsFilterCases) (flip load "specs/src/jobs/filter-cases.json"), Table "specs/src/jobs/retry-cases.json" (fmap toJSON . jobsRetryCases) (flip load "specs/src/jobs/retry-cases.json"), Table "specs/src/jobs/storage.json" (fmap toJSON . jobsStorage) (flip load "specs/src/jobs/storage.json"), Table "specs/src/json/binary-cases.json" (fmap toJSON . jsonBinaryCases) (flip load "specs/src/json/binary-cases.json"), Table "specs/src/json/number-cases.json" (fmap toJSON . jsonNumberCases) (flip load "specs/src/json/number-cases.json"), Table "specs/src/kb-identity/cases.json" (fmap toJSON . kbIdentityCases) (flip load "specs/src/kb-identity/cases.json"), Table "specs/src/librarian/answer-formats.json" (fmap toJSON . librarianAnswerFormats) (flip load "specs/src/librarian/answer-formats.json"), Table "specs/src/librarian/derive-views-cases.json" (fmap toJSON . librarianDeriveViewsCases) (flip load "specs/src/librarian/derive-views-cases.json"), Table "specs/src/librarian/followed.json" (fmap toJSON . librarianFollowed) (flip load "specs/src/librarian/followed.json"), Table "specs/src/librarian/knowledge-graph-cases.json" (fmap toJSON . librarianKnowledgeGraphCases) (flip load "specs/src/librarian/knowledge-graph-cases.json"), Table "specs/src/librarian/messages.json" (fmap toJSON . librarianMessages) (flip load "specs/src/librarian/messages.json"), Table "specs/src/librarian/prompt-cases.json" (fmap toJSON . librarianPromptCases) (flip load "specs/src/librarian/prompt-cases.json"), Table "specs/src/librarian/reply-cases.json" (fmap toJSON . librarianReplyCases) (flip load "specs/src/librarian/reply-cases.json"), Table "specs/src/librarian/score-cases.json" (fmap toJSON . librarianScoreCases) (flip load "specs/src/librarian/score-cases.json"), Table "specs/src/librarian/search-cases.json" (fmap toJSON . librarianSearchCases) (flip load "specs/src/librarian/search-cases.json"), Table "specs/src/librarian/window-cases.json" (fmap toJSON . librarianWindowCases) (flip load "specs/src/librarian/window-cases.json"), Table "specs/src/locales/registry.json" (fmap toJSON . localesRegistry) (flip load "specs/src/locales/registry.json"), Table "specs/src/mcp/tools.json" (fmap toJSON . mcpTools) (flip load "specs/src/mcp/tools.json"), Table "specs/src/media-types/cases.json" (fmap toJSON . mediaTypesCases) (flip load "specs/src/media-types/cases.json"), Table "specs/src/media-types/registry.json" (fmap toJSON . mediaTypesRegistry) (flip load "specs/src/media-types/registry.json"), Table "specs/src/principals/cases.json" (fmap toJSON . principalsCases) (flip load "specs/src/principals/cases.json"), Table "specs/src/principals/kind-cases.json" (fmap toJSON . principalsKindCases) (flip load "specs/src/principals/kind-cases.json"), Table "specs/src/principals/naming-cases.json" (fmap toJSON . principalsNamingCases) (flip load "specs/src/principals/naming-cases.json"), Table "specs/src/principals/roles.json" (fmap toJSON . principalsRoles) (flip load "specs/src/principals/roles.json"), Table "specs/src/resources/reader-cases.json" (fmap toJSON . resourcesReaderCases) (flip load "specs/src/resources/reader-cases.json"), Table "specs/src/retry/cases.json" (fmap toJSON . retryCases) (flip load "specs/src/retry/cases.json"), Table "specs/src/retry/rules.json" (fmap toJSON . retryRules) (flip load "specs/src/retry/rules.json"), Table "specs/src/sdk-telemetry/telemetry.json" (fmap toJSON . sdkTelemetryTelemetry) (flip load "specs/src/sdk-telemetry/telemetry.json"), Table "specs/src/service-environment/boot-refusals.json" (fmap toJSON . serviceEnvironmentBootRefusals) (flip load "specs/src/service-environment/boot-refusals.json"), Table "specs/src/service-environment/variables.json" (fmap toJSON . serviceEnvironmentVariables) (flip load "specs/src/service-environment/variables.json"), Table "specs/src/service-telemetry/log-lines.json" (fmap toJSON . serviceTelemetryLogLines) (flip load "specs/src/service-telemetry/log-lines.json"), Table "specs/src/service-telemetry/messages.json" (fmap toJSON . serviceTelemetryMessages) (flip load "specs/src/service-telemetry/messages.json"), Table "specs/src/service-telemetry/telemetry.json" (fmap toJSON . serviceTelemetryTelemetry) (flip load "specs/src/service-telemetry/telemetry.json"), Table "specs/src/session/cache-cases.json" (fmap toJSON . sessionCacheCases) (flip load "specs/src/session/cache-cases.json"), Table "specs/src/session/cases.json" (fmap toJSON . sessionCases) (flip load "specs/src/session/cases.json"), Table "specs/src/session/client-assertion-cases.json" (fmap toJSON . sessionClientAssertionCases) (flip load "specs/src/session/client-assertion-cases.json"), Table "specs/src/session/gateway-url-cases.json" (fmap toJSON . sessionGatewayUrlCases) (flip load "specs/src/session/gateway-url-cases.json"), Table "specs/src/session/oauth.json" (fmap toJSON . sessionOauth) (flip load "specs/src/session/oauth.json"), Table "specs/src/session/open-resource-cases.json" (fmap toJSON . sessionOpenResourceCases) (flip load "specs/src/session/open-resource-cases.json"), Table "specs/src/session/persisted-cases.json" (fmap toJSON . sessionPersistedCases) (flip load "specs/src/session/persisted-cases.json"), Table "specs/src/session/registry-cases.json" (fmap toJSON . sessionRegistryCases) (flip load "specs/src/session/registry-cases.json"), Table "specs/src/session/registry-errors-cases.json" (fmap toJSON . sessionRegistryErrorsCases) (flip load "specs/src/session/registry-errors-cases.json"), Table "specs/src/session/stored.json" (fmap toJSON . sessionStored) (flip load "specs/src/session/stored.json"), Table "specs/src/sign-in-store/cases.json" (fmap toJSON . signInStoreCases) (flip load "specs/src/sign-in-store/cases.json"), Table "specs/src/sign-in-store/names.json" (fmap toJSON . signInStoreNames) (flip load "specs/src/sign-in-store/names.json"), Table "specs/src/sign-in-store/owner-only.json" (fmap toJSON . signInStoreOwnerOnly) (flip load "specs/src/sign-in-store/owner-only.json"), Table "specs/src/smelter/applied.json" (fmap toJSON . smelterApplied) (flip load "specs/src/smelter/applied.json"), Table "specs/src/smelter/extraction-cases.json" (fmap toJSON . smelterExtractionCases) (flip load "specs/src/smelter/extraction-cases.json"), Table "specs/src/smelter/messages.json" (fmap toJSON . smelterMessages) (flip load "specs/src/smelter/messages.json"), Table "specs/src/smelter/reconcile-cases.json" (fmap toJSON . smelterReconcileCases) (flip load "specs/src/smelter/reconcile-cases.json"), Table "specs/src/stack/cases.json" (fmap toJSON . stackCases) (flip load "specs/src/stack/cases.json"), Table "specs/src/text/chunk-cases.json" (fmap toJSON . textChunkCases) (flip load "specs/src/text/chunk-cases.json"), Table "specs/src/text/decode-cases.json" (fmap toJSON . textDecodeCases) (flip load "specs/src/text/decode-cases.json"), Table "specs/src/text/encoding-cases.json" (fmap toJSON . textEncodingCases) (flip load "specs/src/text/encoding-cases.json"), Table "specs/src/text/offset-cases.json" (fmap toJSON . textOffsetCases) (flip load "specs/src/text/offset-cases.json"), Table "specs/src/vectors/payload-cases.json" (fmap toJSON . vectorsPayloadCases) (flip load "specs/src/vectors/payload-cases.json"), Table "specs/src/vectors/store-cases.json" (fmap toJSON . vectorsStoreCases) (flip load "specs/src/vectors/store-cases.json"), Table "specs/src/vectors/token-cases.json" (fmap toJSON . vectorsTokenCases) (flip load "specs/src/vectors/token-cases.json"), Table "specs/src/weaver/fold-cases.json" (fmap toJSON . weaverFoldCases) (flip load "specs/src/weaver/fold-cases.json"), Table "specs/src/weaver/folded.json" (fmap toJSON . weaverFolded) (flip load "specs/src/weaver/folded.json"), Table "specs/src/weaver/messages.json" (fmap toJSON . weaverMessages) (flip load "specs/src/weaver/messages.json"), Table "specs/src/worker/answer-formats.json" (fmap toJSON . workerAnswerFormats) (flip load "specs/src/worker/answer-formats.json"), Table "specs/src/worker/chunk-plan-cases.json" (fmap toJSON . workerChunkPlanCases) (flip load "specs/src/worker/chunk-plan-cases.json"), Table "specs/src/worker/citation-cases.json" (fmap toJSON . workerCitationCases) (flip load "specs/src/worker/citation-cases.json"), Table "specs/src/worker/failure-class-cases.json" (fmap toJSON . workerFailureClassCases) (flip load "specs/src/worker/failure-class-cases.json"), Table "specs/src/worker/messages.json" (fmap toJSON . workerMessages) (flip load "specs/src/worker/messages.json"), Table "specs/src/worker/parser-cases.json" (fmap toJSON . workerParserCases) (flip load "specs/src/worker/parser-cases.json"), Table "specs/src/worker/prompt-cases.json" (fmap toJSON . workerPromptCases) (flip load "specs/src/worker/prompt-cases.json")]

-- | The table specs\/src\/annotations\/builder-cases.json of the tree laid at root.
annotationsBuilderCases :: FilePath -> IO AnnotationsBuilderCasesTable
annotationsBuilderCases root = load root "specs/src/annotations/builder-cases.json"

-- | The table specs\/src\/annotations\/id-cases.json of the tree laid at root.
annotationsIdCases :: FilePath -> IO AnnotationsIdCasesTable
annotationsIdCases root = load root "specs/src/annotations/id-cases.json"

-- | The table specs\/src\/annotations\/pdf-locate-cases.json of the tree laid at root.
annotationsPdfLocateCases :: FilePath -> IO AnnotationsPdfLocateCasesTable
annotationsPdfLocateCases root = load root "specs/src/annotations/pdf-locate-cases.json"

-- | The table specs\/src\/annotations\/reader-cases.json of the tree laid at root.
annotationsReaderCases :: FilePath -> IO AnnotationsReaderCasesTable
annotationsReaderCases root = load root "specs/src/annotations/reader-cases.json"

-- | The table specs\/src\/annotations\/reconcile-cases.json of the tree laid at root.
annotationsReconcileCases :: FilePath -> IO AnnotationsReconcileCasesTable
annotationsReconcileCases root = load root "specs/src/annotations/reconcile-cases.json"

-- | The table specs\/src\/annotations\/region-cases.json of the tree laid at root.
annotationsRegionCases :: FilePath -> IO AnnotationsRegionCasesTable
annotationsRegionCases root = load root "specs/src/annotations/region-cases.json"

-- | The table specs\/src\/archivist\/default-entity-types.json of the tree laid at root.
archivistDefaultEntityTypes :: FilePath -> IO Types.ArchivistDefaultEntityTypes
archivistDefaultEntityTypes root = load root "specs/src/archivist/default-entity-types.json"

-- | The table specs\/src\/archivist\/layout.json of the tree laid at root.
archivistLayout :: FilePath -> IO Types.ArchivistLayout
archivistLayout root = load root "specs/src/archivist/layout.json"

-- | The table specs\/src\/archivist\/messages.json of the tree laid at root.
archivistMessages :: FilePath -> IO Types.ArchivistMessages
archivistMessages root = load root "specs/src/archivist/messages.json"

-- | The table specs\/src\/archivist\/shard-cases.json of the tree laid at root.
archivistShardCases :: FilePath -> IO ArchivistShardCasesTable
archivistShardCases root = load root "specs/src/archivist/shard-cases.json"

-- | The table specs\/src\/bus\/answer-cases.json of the tree laid at root.
busAnswerCases :: FilePath -> IO BusAnswerCasesTable
busAnswerCases root = load root "specs/src/bus/answer-cases.json"

-- | The table specs\/src\/bus\/event-id-cases.json of the tree laid at root.
busEventIdCases :: FilePath -> IO BusEventIdCasesTable
busEventIdCases root = load root "specs/src/bus/event-id-cases.json"

-- | The table specs\/src\/bus\/frame-cases.json of the tree laid at root.
busFrameCases :: FilePath -> IO BusFrameCasesTable
busFrameCases root = load root "specs/src/bus/frame-cases.json"

-- | The table specs\/src\/bus\/log-cases.json of the tree laid at root.
busLogCases :: FilePath -> IO BusLogCasesTable
busLogCases root = load root "specs/src/bus/log-cases.json"

-- | The table specs\/src\/bus\/registry.json of the tree laid at root.
busRegistry :: FilePath -> IO BusRegistryTable
busRegistry root = load root "specs/src/bus/registry.json"

-- | The table specs\/src\/bus\/reply-bounds.json of the tree laid at root.
busReplyBounds :: FilePath -> IO Types.BusReplyBounds
busReplyBounds root = load root "specs/src/bus/reply-bounds.json"

-- | The table specs\/src\/client\/clock-cases.json of the tree laid at root.
clientClockCases :: FilePath -> IO ClientClockCasesTable
clientClockCases root = load root "specs/src/client/clock-cases.json"

-- | The table specs\/src\/client\/connection-states.json of the tree laid at root.
clientConnectionStates :: FilePath -> IO Types.ClientConnectionStates
clientConnectionStates root = load root "specs/src/client/connection-states.json"

-- | The table specs\/src\/client\/discovery-absent.json of the tree laid at root.
clientDiscoveryAbsent :: FilePath -> IO Types.ClientDiscoveryAbsent
clientDiscoveryAbsent root = load root "specs/src/client/discovery-absent.json"

-- | The table specs\/src\/client\/option-defaults.json of the tree laid at root.
clientOptionDefaults :: FilePath -> IO Types.ClientOptionDefaults
clientOptionDefaults root = load root "specs/src/client/option-defaults.json"

-- | The table specs\/src\/client\/refresh.json of the tree laid at root.
clientRefresh :: FilePath -> IO Types.ClientRefresh
clientRefresh root = load root "specs/src/client/refresh.json"

-- | The table specs\/src\/client\/registry.json of the tree laid at root.
clientRegistry :: FilePath -> IO ClientRegistryTable
clientRegistry root = load root "specs/src/client/registry.json"

-- | The table specs\/src\/client\/shape-cases.json of the tree laid at root.
clientShapeCases :: FilePath -> IO ClientShapeCasesTable
clientShapeCases root = load root "specs/src/client/shape-cases.json"

-- | The table specs\/src\/client\/state-units.json of the tree laid at root.
clientStateUnits :: FilePath -> IO ClientStateUnitsTable
clientStateUnits root = load root "specs/src/client/state-units.json"

-- | The table specs\/src\/client\/surface.json of the tree laid at root.
clientSurface :: FilePath -> IO ClientSurfaceTable
clientSurface root = load root "specs/src/client/surface.json"

-- | The table specs\/src\/client\/testing.json of the tree laid at root.
clientTesting :: FilePath -> IO Types.ClientTesting
clientTesting root = load root "specs/src/client/testing.json"

-- | The table specs\/src\/client\/timing.json of the tree laid at root.
clientTiming :: FilePath -> IO ClientTimingTable
clientTiming root = load root "specs/src/client/timing.json"

-- | The table specs\/src\/control\/cli.json of the tree laid at root.
controlCli :: FilePath -> IO Types.ControlCli
controlCli root = load root "specs/src/control/cli.json"

-- | The table specs\/src\/control\/methods.json of the tree laid at root.
controlMethods :: FilePath -> IO ControlMethodsTable
controlMethods root = load root "specs/src/control/methods.json"

-- | The table specs\/src\/control\/request-cases.json of the tree laid at root.
controlRequestCases :: FilePath -> IO ControlRequestCasesTable
controlRequestCases root = load root "specs/src/control/request-cases.json"

-- | The table specs\/src\/control\/rpc-codes.json of the tree laid at root.
controlRpcCodes :: FilePath -> IO Types.ControlRpcCodes
controlRpcCodes root = load root "specs/src/control/rpc-codes.json"

-- | The table specs\/src\/control\/service-groups.json of the tree laid at root.
controlServiceGroups :: FilePath -> IO Types.ControlServiceGroups
controlServiceGroups root = load root "specs/src/control/service-groups.json"

-- | The table specs\/src\/dispatcher\/messages.json of the tree laid at root.
dispatcherMessages :: FilePath -> IO Types.DispatcherMessages
dispatcherMessages root = load root "specs/src/dispatcher/messages.json"

-- | The table specs\/src\/embedding\/requests.json of the tree laid at root.
embeddingRequests :: FilePath -> IO Types.EmbeddingRequests
embeddingRequests root = load root "specs/src/embedding/requests.json"

-- | The table specs\/src\/errors\/codes.json of the tree laid at root.
errorsCodes :: FilePath -> IO Types.ErrorsCodes
errorsCodes root = load root "specs/src/errors/codes.json"

-- | The table specs\/src\/follower\/follow-cases.json of the tree laid at root.
followerFollowCases :: FilePath -> IO FollowerFollowCasesTable
followerFollowCases root = load root "specs/src/follower/follow-cases.json"

-- | The table specs\/src\/gateway\/media-token.json of the tree laid at root.
gatewayMediaToken :: FilePath -> IO Types.GatewayMediaToken
gatewayMediaToken root = load root "specs/src/gateway/media-token.json"

-- | The table specs\/src\/gateway\/messages.json of the tree laid at root.
gatewayMessages :: FilePath -> IO Types.GatewayMessages
gatewayMessages root = load root "specs/src/gateway/messages.json"

-- | The table specs\/src\/gateway\/response-headers.json of the tree laid at root.
gatewayResponseHeaders :: FilePath -> IO Types.GatewayResponseHeaders
gatewayResponseHeaders root = load root "specs/src/gateway/response-headers.json"

-- | The table specs\/src\/graph\/codec-cases.json of the tree laid at root.
graphCodecCases :: FilePath -> IO GraphCodecCasesTable
graphCodecCases root = load root "specs/src/graph/codec-cases.json"

-- | The table specs\/src\/graph\/database-cases.json of the tree laid at root.
graphDatabaseCases :: FilePath -> IO GraphDatabaseCasesTable
graphDatabaseCases root = load root "specs/src/graph/database-cases.json"

-- | The table specs\/src\/graph\/schema.json of the tree laid at root.
graphSchema :: FilePath -> IO Types.GraphSchema
graphSchema root = load root "specs/src/graph/schema.json"

-- | The table specs\/src\/graph\/store-cases.json of the tree laid at root.
graphStoreCases :: FilePath -> IO GraphStoreCasesTable
graphStoreCases root = load root "specs/src/graph/store-cases.json"

-- | The table specs\/src\/identifiers\/kinds.json of the tree laid at root.
identifiersKinds :: FilePath -> IO Types.IdentifiersKinds
identifiersKinds root = load root "specs/src/identifiers/kinds.json"

-- | The table specs\/src\/inference\/provider-keys.json of the tree laid at root.
inferenceProviderKeys :: FilePath -> IO Types.InferenceProviderKeys
inferenceProviderKeys root = load root "specs/src/inference/provider-keys.json"

-- | The table specs\/src\/jobs\/budgets.json of the tree laid at root.
jobsBudgets :: FilePath -> IO Types.JobsBudgets
jobsBudgets root = load root "specs/src/jobs/budgets.json"

-- | The table specs\/src\/jobs\/filter-cases.json of the tree laid at root.
jobsFilterCases :: FilePath -> IO JobsFilterCasesTable
jobsFilterCases root = load root "specs/src/jobs/filter-cases.json"

-- | The table specs\/src\/jobs\/retry-cases.json of the tree laid at root.
jobsRetryCases :: FilePath -> IO JobsRetryCasesTable
jobsRetryCases root = load root "specs/src/jobs/retry-cases.json"

-- | The table specs\/src\/jobs\/storage.json of the tree laid at root.
jobsStorage :: FilePath -> IO Types.JobsStorage
jobsStorage root = load root "specs/src/jobs/storage.json"

-- | The table specs\/src\/json\/binary-cases.json of the tree laid at root.
jsonBinaryCases :: FilePath -> IO JsonBinaryCasesTable
jsonBinaryCases root = load root "specs/src/json/binary-cases.json"

-- | The table specs\/src\/json\/number-cases.json of the tree laid at root.
jsonNumberCases :: FilePath -> IO JsonNumberCasesTable
jsonNumberCases root = load root "specs/src/json/number-cases.json"

-- | The table specs\/src\/kb-identity\/cases.json of the tree laid at root.
kbIdentityCases :: FilePath -> IO KbIdentityCasesTable
kbIdentityCases root = load root "specs/src/kb-identity/cases.json"

-- | The table specs\/src\/librarian\/answer-formats.json of the tree laid at root.
librarianAnswerFormats :: FilePath -> IO Types.LibrarianAnswerFormats
librarianAnswerFormats root = load root "specs/src/librarian/answer-formats.json"

-- | The table specs\/src\/librarian\/derive-views-cases.json of the tree laid at root.
librarianDeriveViewsCases :: FilePath -> IO LibrarianDeriveViewsCasesTable
librarianDeriveViewsCases root = load root "specs/src/librarian/derive-views-cases.json"

-- | The table specs\/src\/librarian\/followed.json of the tree laid at root.
librarianFollowed :: FilePath -> IO Types.LibrarianFollowed
librarianFollowed root = load root "specs/src/librarian/followed.json"

-- | The table specs\/src\/librarian\/knowledge-graph-cases.json of the tree laid at root.
librarianKnowledgeGraphCases :: FilePath -> IO LibrarianKnowledgeGraphCasesTable
librarianKnowledgeGraphCases root = load root "specs/src/librarian/knowledge-graph-cases.json"

-- | The table specs\/src\/librarian\/messages.json of the tree laid at root.
librarianMessages :: FilePath -> IO Types.LibrarianMessages
librarianMessages root = load root "specs/src/librarian/messages.json"

-- | The table specs\/src\/librarian\/prompt-cases.json of the tree laid at root.
librarianPromptCases :: FilePath -> IO LibrarianPromptCasesTable
librarianPromptCases root = load root "specs/src/librarian/prompt-cases.json"

-- | The table specs\/src\/librarian\/reply-cases.json of the tree laid at root.
librarianReplyCases :: FilePath -> IO LibrarianReplyCasesTable
librarianReplyCases root = load root "specs/src/librarian/reply-cases.json"

-- | The table specs\/src\/librarian\/score-cases.json of the tree laid at root.
librarianScoreCases :: FilePath -> IO LibrarianScoreCasesTable
librarianScoreCases root = load root "specs/src/librarian/score-cases.json"

-- | The table specs\/src\/librarian\/search-cases.json of the tree laid at root.
librarianSearchCases :: FilePath -> IO LibrarianSearchCasesTable
librarianSearchCases root = load root "specs/src/librarian/search-cases.json"

-- | The table specs\/src\/librarian\/window-cases.json of the tree laid at root.
librarianWindowCases :: FilePath -> IO LibrarianWindowCasesTable
librarianWindowCases root = load root "specs/src/librarian/window-cases.json"

-- | The table specs\/src\/locales\/registry.json of the tree laid at root.
localesRegistry :: FilePath -> IO Types.LocalesRegistry
localesRegistry root = load root "specs/src/locales/registry.json"

-- | The table specs\/src\/mcp\/tools.json of the tree laid at root.
mcpTools :: FilePath -> IO Types.McpTools
mcpTools root = load root "specs/src/mcp/tools.json"

-- | The table specs\/src\/media-types\/cases.json of the tree laid at root.
mediaTypesCases :: FilePath -> IO MediaTypesCasesTable
mediaTypesCases root = load root "specs/src/media-types/cases.json"

-- | The table specs\/src\/media-types\/registry.json of the tree laid at root.
mediaTypesRegistry :: FilePath -> IO Types.MediaTypesRegistry
mediaTypesRegistry root = load root "specs/src/media-types/registry.json"

-- | The table specs\/src\/principals\/cases.json of the tree laid at root.
principalsCases :: FilePath -> IO PrincipalsCasesTable
principalsCases root = load root "specs/src/principals/cases.json"

-- | The table specs\/src\/principals\/kind-cases.json of the tree laid at root.
principalsKindCases :: FilePath -> IO PrincipalsKindCasesTable
principalsKindCases root = load root "specs/src/principals/kind-cases.json"

-- | The table specs\/src\/principals\/naming-cases.json of the tree laid at root.
principalsNamingCases :: FilePath -> IO PrincipalsNamingCasesTable
principalsNamingCases root = load root "specs/src/principals/naming-cases.json"

-- | The table specs\/src\/principals\/roles.json of the tree laid at root.
principalsRoles :: FilePath -> IO Types.PrincipalsRoles
principalsRoles root = load root "specs/src/principals/roles.json"

-- | The table specs\/src\/resources\/reader-cases.json of the tree laid at root.
resourcesReaderCases :: FilePath -> IO ResourcesReaderCasesTable
resourcesReaderCases root = load root "specs/src/resources/reader-cases.json"

-- | The table specs\/src\/retry\/cases.json of the tree laid at root.
retryCases :: FilePath -> IO RetryCasesTable
retryCases root = load root "specs/src/retry/cases.json"

-- | The table specs\/src\/retry\/rules.json of the tree laid at root.
retryRules :: FilePath -> IO Types.RetryRules
retryRules root = load root "specs/src/retry/rules.json"

-- | The table specs\/src\/sdk-telemetry\/telemetry.json of the tree laid at root.
sdkTelemetryTelemetry :: FilePath -> IO Types.SdkTelemetryTelemetry
sdkTelemetryTelemetry root = load root "specs/src/sdk-telemetry/telemetry.json"

-- | The table specs\/src\/service-environment\/boot-refusals.json of the tree laid at root.
serviceEnvironmentBootRefusals :: FilePath -> IO Types.ServiceEnvironmentBootRefusals
serviceEnvironmentBootRefusals root = load root "specs/src/service-environment/boot-refusals.json"

-- | The table specs\/src\/service-environment\/variables.json of the tree laid at root.
serviceEnvironmentVariables :: FilePath -> IO Types.ServiceEnvironmentVariables
serviceEnvironmentVariables root = load root "specs/src/service-environment/variables.json"

-- | The table specs\/src\/service-telemetry\/log-lines.json of the tree laid at root.
serviceTelemetryLogLines :: FilePath -> IO Types.ServiceTelemetryLogLines
serviceTelemetryLogLines root = load root "specs/src/service-telemetry/log-lines.json"

-- | The table specs\/src\/service-telemetry\/messages.json of the tree laid at root.
serviceTelemetryMessages :: FilePath -> IO Types.ServiceTelemetryMessages
serviceTelemetryMessages root = load root "specs/src/service-telemetry/messages.json"

-- | The table specs\/src\/service-telemetry\/telemetry.json of the tree laid at root.
serviceTelemetryTelemetry :: FilePath -> IO Types.ServiceTelemetryTelemetry
serviceTelemetryTelemetry root = load root "specs/src/service-telemetry/telemetry.json"

-- | The table specs\/src\/session\/cache-cases.json of the tree laid at root.
sessionCacheCases :: FilePath -> IO SessionCacheCasesTable
sessionCacheCases root = load root "specs/src/session/cache-cases.json"

-- | The table specs\/src\/session\/cases.json of the tree laid at root.
sessionCases :: FilePath -> IO SessionCasesTable
sessionCases root = load root "specs/src/session/cases.json"

-- | The table specs\/src\/session\/client-assertion-cases.json of the tree laid at root.
sessionClientAssertionCases :: FilePath -> IO SessionClientAssertionCasesTable
sessionClientAssertionCases root = load root "specs/src/session/client-assertion-cases.json"

-- | The table specs\/src\/session\/gateway-url-cases.json of the tree laid at root.
sessionGatewayUrlCases :: FilePath -> IO SessionGatewayUrlCasesTable
sessionGatewayUrlCases root = load root "specs/src/session/gateway-url-cases.json"

-- | The table specs\/src\/session\/oauth.json of the tree laid at root.
sessionOauth :: FilePath -> IO Types.SessionOauth
sessionOauth root = load root "specs/src/session/oauth.json"

-- | The table specs\/src\/session\/open-resource-cases.json of the tree laid at root.
sessionOpenResourceCases :: FilePath -> IO SessionOpenResourceCasesTable
sessionOpenResourceCases root = load root "specs/src/session/open-resource-cases.json"

-- | The table specs\/src\/session\/persisted-cases.json of the tree laid at root.
sessionPersistedCases :: FilePath -> IO SessionPersistedCasesTable
sessionPersistedCases root = load root "specs/src/session/persisted-cases.json"

-- | The table specs\/src\/session\/registry-cases.json of the tree laid at root.
sessionRegistryCases :: FilePath -> IO SessionRegistryCasesTable
sessionRegistryCases root = load root "specs/src/session/registry-cases.json"

-- | The table specs\/src\/session\/registry-errors-cases.json of the tree laid at root.
sessionRegistryErrorsCases :: FilePath -> IO SessionRegistryErrorsCasesTable
sessionRegistryErrorsCases root = load root "specs/src/session/registry-errors-cases.json"

-- | The table specs\/src\/session\/stored.json of the tree laid at root.
sessionStored :: FilePath -> IO SessionStoredTable
sessionStored root = load root "specs/src/session/stored.json"

-- | The table specs\/src\/sign-in-store\/cases.json of the tree laid at root.
signInStoreCases :: FilePath -> IO SignInStoreCasesTable
signInStoreCases root = load root "specs/src/sign-in-store/cases.json"

-- | The table specs\/src\/sign-in-store\/names.json of the tree laid at root.
signInStoreNames :: FilePath -> IO Types.SignInStoreNames
signInStoreNames root = load root "specs/src/sign-in-store/names.json"

-- | The table specs\/src\/sign-in-store\/owner-only.json of the tree laid at root.
signInStoreOwnerOnly :: FilePath -> IO Types.SignInStoreOwnerOnly
signInStoreOwnerOnly root = load root "specs/src/sign-in-store/owner-only.json"

-- | The table specs\/src\/smelter\/applied.json of the tree laid at root.
smelterApplied :: FilePath -> IO Types.SmelterApplied
smelterApplied root = load root "specs/src/smelter/applied.json"

-- | The table specs\/src\/smelter\/extraction-cases.json of the tree laid at root.
smelterExtractionCases :: FilePath -> IO SmelterExtractionCasesTable
smelterExtractionCases root = load root "specs/src/smelter/extraction-cases.json"

-- | The table specs\/src\/smelter\/messages.json of the tree laid at root.
smelterMessages :: FilePath -> IO Types.SmelterMessages
smelterMessages root = load root "specs/src/smelter/messages.json"

-- | The table specs\/src\/smelter\/reconcile-cases.json of the tree laid at root.
smelterReconcileCases :: FilePath -> IO SmelterReconcileCasesTable
smelterReconcileCases root = load root "specs/src/smelter/reconcile-cases.json"

-- | The table specs\/src\/stack\/cases.json of the tree laid at root.
stackCases :: FilePath -> IO StackCasesTable
stackCases root = load root "specs/src/stack/cases.json"

-- | The table specs\/src\/text\/chunk-cases.json of the tree laid at root.
textChunkCases :: FilePath -> IO TextChunkCasesTable
textChunkCases root = load root "specs/src/text/chunk-cases.json"

-- | The table specs\/src\/text\/decode-cases.json of the tree laid at root.
textDecodeCases :: FilePath -> IO TextDecodeCasesTable
textDecodeCases root = load root "specs/src/text/decode-cases.json"

-- | The table specs\/src\/text\/encoding-cases.json of the tree laid at root.
textEncodingCases :: FilePath -> IO TextEncodingCasesTable
textEncodingCases root = load root "specs/src/text/encoding-cases.json"

-- | The table specs\/src\/text\/offset-cases.json of the tree laid at root.
textOffsetCases :: FilePath -> IO TextOffsetCasesTable
textOffsetCases root = load root "specs/src/text/offset-cases.json"

-- | The table specs\/src\/vectors\/payload-cases.json of the tree laid at root.
vectorsPayloadCases :: FilePath -> IO VectorsPayloadCasesTable
vectorsPayloadCases root = load root "specs/src/vectors/payload-cases.json"

-- | The table specs\/src\/vectors\/store-cases.json of the tree laid at root.
vectorsStoreCases :: FilePath -> IO VectorsStoreCasesTable
vectorsStoreCases root = load root "specs/src/vectors/store-cases.json"

-- | The table specs\/src\/vectors\/token-cases.json of the tree laid at root.
vectorsTokenCases :: FilePath -> IO VectorsTokenCasesTable
vectorsTokenCases root = load root "specs/src/vectors/token-cases.json"

-- | The table specs\/src\/weaver\/fold-cases.json of the tree laid at root.
weaverFoldCases :: FilePath -> IO WeaverFoldCasesTable
weaverFoldCases root = load root "specs/src/weaver/fold-cases.json"

-- | The table specs\/src\/weaver\/folded.json of the tree laid at root.
weaverFolded :: FilePath -> IO Types.WeaverFolded
weaverFolded root = load root "specs/src/weaver/folded.json"

-- | The table specs\/src\/weaver\/messages.json of the tree laid at root.
weaverMessages :: FilePath -> IO Types.WeaverMessages
weaverMessages root = load root "specs/src/weaver/messages.json"

-- | The table specs\/src\/worker\/answer-formats.json of the tree laid at root.
workerAnswerFormats :: FilePath -> IO Types.WorkerAnswerFormats
workerAnswerFormats root = load root "specs/src/worker/answer-formats.json"

-- | The table specs\/src\/worker\/chunk-plan-cases.json of the tree laid at root.
workerChunkPlanCases :: FilePath -> IO WorkerChunkPlanCasesTable
workerChunkPlanCases root = load root "specs/src/worker/chunk-plan-cases.json"

-- | The table specs\/src\/worker\/citation-cases.json of the tree laid at root.
workerCitationCases :: FilePath -> IO WorkerCitationCasesTable
workerCitationCases root = load root "specs/src/worker/citation-cases.json"

-- | The table specs\/src\/worker\/failure-class-cases.json of the tree laid at root.
workerFailureClassCases :: FilePath -> IO WorkerFailureClassCasesTable
workerFailureClassCases root = load root "specs/src/worker/failure-class-cases.json"

-- | The table specs\/src\/worker\/messages.json of the tree laid at root.
workerMessages :: FilePath -> IO Types.WorkerMessages
workerMessages root = load root "specs/src/worker/messages.json"

-- | The table specs\/src\/worker\/parser-cases.json of the tree laid at root.
workerParserCases :: FilePath -> IO WorkerParserCasesTable
workerParserCases root = load root "specs/src/worker/parser-cases.json"

-- | The table specs\/src\/worker\/prompt-cases.json of the tree laid at root.
workerPromptCases :: FilePath -> IO WorkerPromptCasesTable
workerPromptCases root = load root "specs/src/worker/prompt-cases.json"

-- | Every schema's \$id, in its files' order.
schemaIds :: [Text]
schemaIds = ["https://xynolog.org/protocol/CaseTable.json", "https://xynolog.org/protocol/HttpStatus.json", "https://xynolog.org/protocol/JsonSchema.json", "https://xynolog.org/protocol/AnnotationsBuilderCases.json", "https://xynolog.org/protocol/AnnotationsIdCases.json", "https://xynolog.org/protocol/AnnotationsPdfLocateCases.json", "https://xynolog.org/protocol/AnnotationsReaderCases.json", "https://xynolog.org/protocol/AnnotationsReconcileCases.json", "https://xynolog.org/protocol/AnnotationsRegionCases.json", "https://xynolog.org/protocol/AnchoredTextDeclinedEntry.json", "https://xynolog.org/protocol/AnchoredTextEntries.json", "https://xynolog.org/protocol/AnchoredTextEntry.json", "https://xynolog.org/protocol/AnchoredTextExtractedEntry.json", "https://xynolog.org/protocol/AnchoredTextStamp.json", "https://xynolog.org/protocol/AnchoredTextWrite.json", "https://xynolog.org/protocol/ArchivistConfig.json", "https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json", "https://xynolog.org/protocol/ArchivistEventsResponse.json", "https://xynolog.org/protocol/ArchivistHealth.json", "https://xynolog.org/protocol/ArchivistLayout.json", "https://xynolog.org/protocol/ArchivistMessages.json", "https://xynolog.org/protocol/ArchivistShardCases.json", "https://xynolog.org/protocol/ArchivistStream.json", "https://xynolog.org/protocol/ArchivistStreamsResponse.json", "https://xynolog.org/protocol/RepresentationNotFound.json", "https://xynolog.org/protocol/BusAnswerCases.json", "https://xynolog.org/protocol/BusEventIdCases.json", "https://xynolog.org/protocol/BusFrameCases.json", "https://xynolog.org/protocol/BusLogCases.json", "https://xynolog.org/protocol/BusRegistry.json", "https://xynolog.org/protocol/BusReplyBounds.json", "https://xynolog.org/protocol/ClientClockCases.json", "https://xynolog.org/protocol/ClientConnectionStates.json", "https://xynolog.org/protocol/ClientDiscoveryAbsent.json", "https://xynolog.org/protocol/ClientFaultWords.json", "https://xynolog.org/protocol/ClientOptionDefaults.json", "https://xynolog.org/protocol/ClientRefresh.json", "https://xynolog.org/protocol/ClientRegistry.json", "https://xynolog.org/protocol/ClientShapeCases.json", "https://xynolog.org/protocol/ClientStateUnits.json", "https://xynolog.org/protocol/ClientSurface.json", "https://xynolog.org/protocol/ClientTesting.json", "https://xynolog.org/protocol/ClientTiming.json", "https://xynolog.org/protocol/Expected.json", "https://xynolog.org/protocol/KbReadKind.json", "https://xynolog.org/protocol/RetryBudget.json", "https://xynolog.org/protocol/TabVerdict.json", "https://xynolog.org/protocol/AccessToken.json", "https://xynolog.org/protocol/AnchorMethod.json", "https://xynolog.org/protocol/BeginAuthorizationOptions.json", "https://xynolog.org/protocol/ByteSource.json", "https://xynolog.org/protocol/ByteStream.json", "https://xynolog.org/protocol/CacheState.json", "https://xynolog.org/protocol/CacheStatus.json", "https://xynolog.org/protocol/ChannelName.json", "https://xynolog.org/protocol/ClaimOptions.json", "https://xynolog.org/protocol/ClaimRefusal.json", "https://xynolog.org/protocol/ConnectionState.json", "https://xynolog.org/protocol/CreateFromTokenOptions.json", "https://xynolog.org/protocol/DelegationFailureCode.json", "https://xynolog.org/protocol/Delivered.json", "https://xynolog.org/protocol/DeviceCode.json", "https://xynolog.org/protocol/DiscoveryAbsent.json", "https://xynolog.org/protocol/DiscoveryAbsentReason.json", "https://xynolog.org/protocol/DiscoveryDiff.json", "https://xynolog.org/protocol/DiscoveryManaged.json", "https://xynolog.org/protocol/DiscoveryRead.json", "https://xynolog.org/protocol/DiscoveryState.json", "https://xynolog.org/protocol/DiscoveryUnchanged.json", "https://xynolog.org/protocol/EngineWithLimits.json", "https://xynolog.org/protocol/EnginesWithLimits.json", "https://xynolog.org/protocol/Envelope.json", "https://xynolog.org/protocol/Fault.json", "https://xynolog.org/protocol/FrameRefusal.json", "https://xynolog.org/protocol/FrameRefusalReason.json", "https://xynolog.org/protocol/GatherResourceOptions.json", "https://xynolog.org/protocol/HeldJobRecord.json", "https://xynolog.org/protocol/HeldJobStall.json", "https://xynolog.org/protocol/IssuedTokens.json", "https://xynolog.org/protocol/JobCheckpoint.json", "https://xynolog.org/protocol/JobEvent.json", "https://xynolog.org/protocol/JobEventKind.json", "https://xynolog.org/protocol/JobFailure.json", "https://xynolog.org/protocol/JobPollOptions.json", "https://xynolog.org/protocol/JobReached.json", "https://xynolog.org/protocol/KbIdentityConflict.json", "https://xynolog.org/protocol/MatchQuality.json", "https://xynolog.org/protocol/MatchSearchOptions.json", "https://xynolog.org/protocol/OperationName.json", "https://xynolog.org/protocol/PdfCoordinate.json", "https://xynolog.org/protocol/PendingAnnotation.json", "https://xynolog.org/protocol/PermissionDenied.json", "https://xynolog.org/protocol/PutBinaryRequest.json", "https://xynolog.org/protocol/QuotedText.json", "https://xynolog.org/protocol/ReconciledSpan.json", "https://xynolog.org/protocol/ReferencedByFilters.json", "https://xynolog.org/protocol/RequestFailureCode.json", "https://xynolog.org/protocol/ResourceRepresentation.json", "https://xynolog.org/protocol/ResourceRepresentationStream.json", "https://xynolog.org/protocol/ResourceSearchFilters.json", "https://xynolog.org/protocol/ScopedChannelName.json", "https://xynolog.org/protocol/SearchState.json", "https://xynolog.org/protocol/SessionEnded.json", "https://xynolog.org/protocol/TextSpan.json", "https://xynolog.org/protocol/TraceCarrier.json", "https://xynolog.org/protocol/UnscopedChannelName.json", "https://xynolog.org/protocol/UploadProgress.json", "https://xynolog.org/protocol/WorkerVitals.json", "https://xynolog.org/protocol/Agent.json", "https://xynolog.org/protocol/AgentOrganization.json", "https://xynolog.org/protocol/AgentPerson.json", "https://xynolog.org/protocol/AgentSoftware.json", "https://xynolog.org/protocol/AnchorRect.json", "https://xynolog.org/protocol/AnchoredText.json", "https://xynolog.org/protocol/AnchoredTextAbsent.json", "https://xynolog.org/protocol/AnchoredTextAnswer.json", "https://xynolog.org/protocol/Annotation.json", "https://xynolog.org/protocol/AnnotationAddedPayload.json", "https://xynolog.org/protocol/AnnotationBodies.json", "https://xynolog.org/protocol/AnnotationBody.json", "https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json", "https://xynolog.org/protocol/AnnotationId.json", "https://xynolog.org/protocol/AnnotationRemovedPayload.json", "https://xynolog.org/protocol/AnnotationSelector.json", "https://xynolog.org/protocol/AnnotationTarget.json", "https://xynolog.org/protocol/ArchivistEngines.json", "https://xynolog.org/protocol/AssessingJobParams.json", "https://xynolog.org/protocol/AttributedEvent.json", "https://xynolog.org/protocol/BeckonFocusEvent.json", "https://xynolog.org/protocol/BeckonHoverEvent.json", "https://xynolog.org/protocol/BeckonSparkleEvent.json", "https://xynolog.org/protocol/Binary.json", "https://xynolog.org/protocol/BindBodyOperation.json", "https://xynolog.org/protocol/BindBodyUpdated.json", "https://xynolog.org/protocol/BindInitiateCommand.json", "https://xynolog.org/protocol/BindUpdateBodyCommand.json", "https://xynolog.org/protocol/BodyOperation.json", "https://xynolog.org/protocol/BodyOperationAdd.json", "https://xynolog.org/protocol/BodyOperationRemove.json", "https://xynolog.org/protocol/BodyOperationReplace.json", "https://xynolog.org/protocol/BodyPurpose.json", "https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json", "https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json", "https://xynolog.org/protocol/BrowseAnnotationRequest.json", "https://xynolog.org/protocol/BrowseAnnotationResult.json", "https://xynolog.org/protocol/BrowseClickEvent.json", "https://xynolog.org/protocol/BrowseDirectoryFailed.json", "https://xynolog.org/protocol/BrowseDirectoryRequest.json", "https://xynolog.org/protocol/BrowseDirectoryResult.json", "https://xynolog.org/protocol/BrowseDirectoryResultResponse.json", "https://xynolog.org/protocol/BrowseEnginesRequest.json", "https://xynolog.org/protocol/BrowseEnginesResult.json", "https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json", "https://xynolog.org/protocol/BrowseEntityTypesRequest.json", "https://xynolog.org/protocol/BrowseEntityTypesResult.json", "https://xynolog.org/protocol/BrowseEventsRequest.json", "https://xynolog.org/protocol/BrowseEventsResult.json", "https://xynolog.org/protocol/BrowseExternalNavigateEvent.json", "https://xynolog.org/protocol/BrowseKbRequest.json", "https://xynolog.org/protocol/BrowseKbResult.json", "https://xynolog.org/protocol/BrowseLinkClickedEvent.json", "https://xynolog.org/protocol/BrowsePanelOpenEvent.json", "https://xynolog.org/protocol/BrowsePanelToggleEvent.json", "https://xynolog.org/protocol/BrowseProfilesRequest.json", "https://xynolog.org/protocol/BrowseProfilesResult.json", "https://xynolog.org/protocol/BrowseResourceCloseEvent.json", "https://xynolog.org/protocol/BrowseResourceOpenEvent.json", "https://xynolog.org/protocol/BrowseResourceReorderEvent.json", "https://xynolog.org/protocol/BrowseResourceRequest.json", "https://xynolog.org/protocol/BrowseResourceResult.json", "https://xynolog.org/protocol/BrowseResourceViewedEvent.json", "https://xynolog.org/protocol/BrowseResourcesRequest.json", "https://xynolog.org/protocol/BrowseResourcesResult.json", "https://xynolog.org/protocol/BrowseRouterPushEvent.json", "https://xynolog.org/protocol/BrowseTagSchemasRequest.json", "https://xynolog.org/protocol/BrowseTagSchemasResult.json", "https://xynolog.org/protocol/BusEmitAccepted.json", "https://xynolog.org/protocol/BusEmitRequest.json", "https://xynolog.org/protocol/BusEventMessage.json", "https://xynolog.org/protocol/BusFrame.json", "https://xynolog.org/protocol/BusPingMessage.json", "https://xynolog.org/protocol/BusResumeGap.json", "https://xynolog.org/protocol/BusStreamMessage.json", "https://xynolog.org/protocol/BusSubscribeRequest.json", "https://xynolog.org/protocol/CloneResourceWithTokenResponse.json", "https://xynolog.org/protocol/CommandError.json", "https://xynolog.org/protocol/CommentingJobParams.json", "https://xynolog.org/protocol/ContentFormat.json", "https://xynolog.org/protocol/ContextualSummaryResponse.json", "https://xynolog.org/protocol/CreateAnnotationRequest.json", "https://xynolog.org/protocol/CreateResourceResponse.json", "https://xynolog.org/protocol/CursorsPath.json", "https://xynolog.org/protocol/DirEntry.json", "https://xynolog.org/protocol/DirectoryEntry.json", "https://xynolog.org/protocol/DurabilityEvidence.json", "https://xynolog.org/protocol/Engine.json", "https://xynolog.org/protocol/EngineEntry.json", "https://xynolog.org/protocol/EngineLimits.json", "https://xynolog.org/protocol/EnrichedResourceEvent.json", "https://xynolog.org/protocol/EntityTagChangedPayload.json", "https://xynolog.org/protocol/EntityTypeAddedPayload.json", "https://xynolog.org/protocol/EntityTypesProjection.json", "https://xynolog.org/protocol/EphemeralEventId.json", "https://xynolog.org/protocol/ErrorResponse.json", "https://xynolog.org/protocol/EventMetadata.json", "https://xynolog.org/protocol/ExtractedText.json", "https://xynolog.org/protocol/ExtractionDeclined.json", "https://xynolog.org/protocol/ExtractionDeclinedReason.json", "https://xynolog.org/protocol/ExtractionMethod.json", "https://xynolog.org/protocol/ExtractionOutcome.json", "https://xynolog.org/protocol/FailureClass.json", "https://xynolog.org/protocol/FileEntry.json", "https://xynolog.org/protocol/FragmentSelector.json", "https://xynolog.org/protocol/FrameAddEntityTypeCommand.json", "https://xynolog.org/protocol/FrameAddTagSchemaCommand.json", "https://xynolog.org/protocol/GatherAnnotationComplete.json", "https://xynolog.org/protocol/GatherAnnotationOptions.json", "https://xynolog.org/protocol/GatherAnnotationRequest.json", "https://xynolog.org/protocol/GatherFailed.json", "https://xynolog.org/protocol/GatherReferencedByRequest.json", "https://xynolog.org/protocol/GatherReferencedByResult.json", "https://xynolog.org/protocol/GatherResourceComplete.json", "https://xynolog.org/protocol/GatherResourceFailed.json", "https://xynolog.org/protocol/GatherResourceRequest.json", "https://xynolog.org/protocol/GatherResourceRequestOptions.json", "https://xynolog.org/protocol/GatherSummaryRequest.json", "https://xynolog.org/protocol/GatheredContext.json", "https://xynolog.org/protocol/GenerationJobParams.json", "https://xynolog.org/protocol/GenerationJobRequest.json", "https://xynolog.org/protocol/GetAnnotationHistoryResponse.json", "https://xynolog.org/protocol/GetAnnotationResponse.json", "https://xynolog.org/protocol/GetAnnotationsResponse.json", "https://xynolog.org/protocol/GetEntityTypesResponse.json", "https://xynolog.org/protocol/GetEventsResponse.json", "https://xynolog.org/protocol/GetReferencedByResponse.json", "https://xynolog.org/protocol/GetReferencedByResponseReferencedByItem.json", "https://xynolog.org/protocol/GetResourceByTokenResponse.json", "https://xynolog.org/protocol/GetResourceResponse.json", "https://xynolog.org/protocol/GetTagSchemasResponse.json", "https://xynolog.org/protocol/GraphAnnotationNode.json", "https://xynolog.org/protocol/GraphCiter.json", "https://xynolog.org/protocol/GraphConnection.json", "https://xynolog.org/protocol/GraphResourceNode.json", "https://xynolog.org/protocol/HealthResponse.json", "https://xynolog.org/protocol/HighlightingJobParams.json", "https://xynolog.org/protocol/HttpEndpoint.json", "https://xynolog.org/protocol/InferenceLimits.json", "https://xynolog.org/protocol/InferenceLimitsRequest.json", "https://xynolog.org/protocol/InferenceLimitsResult.json", "https://xynolog.org/protocol/InferenceProvider.json", "https://xynolog.org/protocol/Job.json", "https://xynolog.org/protocol/JobAssignCommand.json", "https://xynolog.org/protocol/JobAssignedPayload.json", "https://xynolog.org/protocol/JobCancelCommand.json", "https://xynolog.org/protocol/JobCancelRequest.json", "https://xynolog.org/protocol/JobCancelResult.json", "https://xynolog.org/protocol/JobCancelled.json", "https://xynolog.org/protocol/JobCheckpointCommand.json", "https://xynolog.org/protocol/JobClaimCommand.json", "https://xynolog.org/protocol/JobClaimedResult.json", "https://xynolog.org/protocol/JobComplete.json", "https://xynolog.org/protocol/JobCompleteCommand.json", "https://xynolog.org/protocol/JobCompletedPayload.json", "https://xynolog.org/protocol/JobCreateCommand.json", "https://xynolog.org/protocol/JobCreatedResult.json", "https://xynolog.org/protocol/JobCreatedResultResponse.json", "https://xynolog.org/protocol/JobDeclined.json", "https://xynolog.org/protocol/JobFailCommand.json", "https://xynolog.org/protocol/JobFailed.json", "https://xynolog.org/protocol/JobFailedPayload.json", "https://xynolog.org/protocol/JobFilter.json", "https://xynolog.org/protocol/JobId.json", "https://xynolog.org/protocol/JobMetadata.json", "https://xynolog.org/protocol/JobParams.json", "https://xynolog.org/protocol/JobPending.json", "https://xynolog.org/protocol/JobProgress.json", "https://xynolog.org/protocol/JobProgressAnalyzing.json", "https://xynolog.org/protocol/JobProgressAnalyzingTags.json", "https://xynolog.org/protocol/JobProgressCompleteCreated.json", "https://xynolog.org/protocol/JobProgressCompleteGenerated.json", "https://xynolog.org/protocol/JobProgressCreatingAnnotations.json", "https://xynolog.org/protocol/JobProgressCreatingResource.json", "https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json", "https://xynolog.org/protocol/JobProgressDetectingEntities.json", "https://xynolog.org/protocol/JobProgressGeneratingResource.json", "https://xynolog.org/protocol/JobProgressLoading.json", "https://xynolog.org/protocol/JobProgressMessage.json", "https://xynolog.org/protocol/JobQueuedEvent.json", "https://xynolog.org/protocol/JobRecord.json", "https://xynolog.org/protocol/JobReportProgressCommand.json", "https://xynolog.org/protocol/JobResult.json", "https://xynolog.org/protocol/JobRunning.json", "https://xynolog.org/protocol/JobStartCommand.json", "https://xynolog.org/protocol/JobStartedPayload.json", "https://xynolog.org/protocol/JobStatusRequest.json", "https://xynolog.org/protocol/JobStatusResponse.json", "https://xynolog.org/protocol/JobStatusResult.json", "https://xynolog.org/protocol/JobStoredProgress.json", "https://xynolog.org/protocol/JobStoredResult.json", "https://xynolog.org/protocol/JobType.json", "https://xynolog.org/protocol/KbDescription.json", "https://xynolog.org/protocol/KbDid.json", "https://xynolog.org/protocol/KbEndpoint.json", "https://xynolog.org/protocol/KbIdentity.json", "https://xynolog.org/protocol/KbRead.json", "https://xynolog.org/protocol/KbTarget.json", "https://xynolog.org/protocol/KnowledgeBase.json", "https://xynolog.org/protocol/KnowledgeGraph.json", "https://xynolog.org/protocol/KnowledgeGraphViews.json", "https://xynolog.org/protocol/LimitRefusal.json", "https://xynolog.org/protocol/LinkingJobParams.json", "https://xynolog.org/protocol/ListResourcesResponse.json", "https://xynolog.org/protocol/LocalEndpoint.json", "https://xynolog.org/protocol/LogFormat.json", "https://xynolog.org/protocol/LogLevel.json", "https://xynolog.org/protocol/MarkArchiveCommand.json", "https://xynolog.org/protocol/MarkCommitCommand.json", "https://xynolog.org/protocol/MarkCommitOk.json", "https://xynolog.org/protocol/MarkCreateOk.json", "https://xynolog.org/protocol/MarkCreateOkResponse.json", "https://xynolog.org/protocol/MarkCreateRequest.json", "https://xynolog.org/protocol/MarkDelegateTimeoutEvent.json", "https://xynolog.org/protocol/MarkDeleteCommand.json", "https://xynolog.org/protocol/MarkDeleteOk.json", "https://xynolog.org/protocol/MarkJobCompleteCommand.json", "https://xynolog.org/protocol/MarkJobCreateCommand.json", "https://xynolog.org/protocol/MarkJobDone.json", "https://xynolog.org/protocol/MarkJobFilter.json", "https://xynolog.org/protocol/MarkJobParams.json", "https://xynolog.org/protocol/MarkJobQueuedEvent.json", "https://xynolog.org/protocol/MarkJobResult.json", "https://xynolog.org/protocol/MarkRequestedEvent.json", "https://xynolog.org/protocol/MarkSubmitEvent.json", "https://xynolog.org/protocol/MarkUnarchiveCommand.json", "https://xynolog.org/protocol/MarkUpdateBodyCommand.json", "https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json", "https://xynolog.org/protocol/MatchResourcesRequest.json", "https://xynolog.org/protocol/MatchResourcesResponse.json", "https://xynolog.org/protocol/MatchResourcesResult.json", "https://xynolog.org/protocol/MatchSearchFailed.json", "https://xynolog.org/protocol/MatchSearchRequest.json", "https://xynolog.org/protocol/MatchSearchResult.json", "https://xynolog.org/protocol/MediaTokenRequest.json", "https://xynolog.org/protocol/MediaTokenResponse.json", "https://xynolog.org/protocol/Motivation.json", "https://xynolog.org/protocol/NewKnowledgeBase.json", "https://xynolog.org/protocol/OcrConfidence.json", "https://xynolog.org/protocol/OneOrMoreAgents.json", "https://xynolog.org/protocol/OneOrMoreStrings.json", "https://xynolog.org/protocol/OneOrMoreUris.json", "https://xynolog.org/protocol/PdfClass.json", "https://xynolog.org/protocol/PdfTextItem.json", "https://xynolog.org/protocol/PersistedEventId.json", "https://xynolog.org/protocol/PrincipalProfileCommand.json", "https://xynolog.org/protocol/PrincipalProfiledPayload.json", "https://xynolog.org/protocol/Profile.json", "https://xynolog.org/protocol/ProfilesProjection.json", "https://xynolog.org/protocol/ProtectedResourceMetadata.json", "https://xynolog.org/protocol/ReplyEventId.json", "https://xynolog.org/protocol/Representation.json", "https://xynolog.org/protocol/RepresentationAddedPayload.json", "https://xynolog.org/protocol/RepresentationRemovedPayload.json", "https://xynolog.org/protocol/ResourceAnnotations.json", "https://xynolog.org/protocol/ResourceArchivedPayload.json", "https://xynolog.org/protocol/ResourceClonedPayload.json", "https://xynolog.org/protocol/ResourceCreatedPayload.json", "https://xynolog.org/protocol/ResourceDescriptor.json", "https://xynolog.org/protocol/ResourceErrorEvent.json", "https://xynolog.org/protocol/ResourceId.json", "https://xynolog.org/protocol/ResourceMovedPayload.json", "https://xynolog.org/protocol/ResourceUnarchivedPayload.json", "https://xynolog.org/protocol/ResourceUpdatedPayload.json", "https://xynolog.org/protocol/ResourceUpload.json", "https://xynolog.org/protocol/ResourceView.json", "https://xynolog.org/protocol/ScoredResource.json", "https://xynolog.org/protocol/Selector.json", "https://xynolog.org/protocol/SemanticMatch.json", "https://xynolog.org/protocol/ServiceAddress.json", "https://xynolog.org/protocol/ServiceIdentity.json", "https://xynolog.org/protocol/SessionJoinedEvent.json", "https://xynolog.org/protocol/SessionLeftEvent.json", "https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json", "https://xynolog.org/protocol/SettingsLocaleChangedEvent.json", "https://xynolog.org/protocol/SettingsThemeChangedEvent.json", "https://xynolog.org/protocol/SmeltRebuildAnchorsCommand.json", "https://xynolog.org/protocol/SmeltSettled.json", "https://xynolog.org/protocol/SpecificResource.json", "https://xynolog.org/protocol/StatusResponse.json", "https://xynolog.org/protocol/StorageUriEntry.json", "https://xynolog.org/protocol/StoredEventResponse.json", "https://xynolog.org/protocol/SupportedMediaType.json", "https://xynolog.org/protocol/SvgSelector.json", "https://xynolog.org/protocol/TagCategory.json", "https://xynolog.org/protocol/TagSchema.json", "https://xynolog.org/protocol/TagSchemaAddedPayload.json", "https://xynolog.org/protocol/TagSchemasProjection.json", "https://xynolog.org/protocol/TaggingJobParams.json", "https://xynolog.org/protocol/TextPositionSelector.json", "https://xynolog.org/protocol/TextQuoteSelector.json", "https://xynolog.org/protocol/TextualBody.json", "https://xynolog.org/protocol/UnitCursor.json", "https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json", "https://xynolog.org/protocol/UserId.json", "https://xynolog.org/protocol/UserResponse.json", "https://xynolog.org/protocol/WeaveApplied.json", "https://xynolog.org/protocol/WeaveRebuildCommand.json", "https://xynolog.org/protocol/YieldCloneCreateCommand.json", "https://xynolog.org/protocol/YieldCloneCreated.json", "https://xynolog.org/protocol/YieldClonePersistCommand.json", "https://xynolog.org/protocol/YieldClonePersistOk.json", "https://xynolog.org/protocol/YieldCloneResourceRequest.json", "https://xynolog.org/protocol/YieldCloneTokenRequest.json", "https://xynolog.org/protocol/YieldCreateCommand.json", "https://xynolog.org/protocol/YieldCreateOk.json", "https://xynolog.org/protocol/YieldJobCompleteCommand.json", "https://xynolog.org/protocol/YieldJobCreateCommand.json", "https://xynolog.org/protocol/YieldJobDone.json", "https://xynolog.org/protocol/YieldJobFilter.json", "https://xynolog.org/protocol/YieldJobQueuedEvent.json", "https://xynolog.org/protocol/YieldJobResult.json", "https://xynolog.org/protocol/YieldUpdateCommand.json", "https://xynolog.org/protocol/YieldUpdateOk.json", "https://xynolog.org/protocol/YieldedResource.json", "https://xynolog.org/protocol/ConformanceBusFetch.json", "https://xynolog.org/protocol/ConformanceCase.json", "https://xynolog.org/protocol/ConformanceDriverLine.json", "https://xynolog.org/protocol/ConformanceFailure.json", "https://xynolog.org/protocol/ConformanceHeldJob.json", "https://xynolog.org/protocol/ConformanceHttpFetch.json", "https://xynolog.org/protocol/ConformanceImplementations.json", "https://xynolog.org/protocol/ConformanceStep.json", "https://xynolog.org/protocol/AboutParams.json", "https://xynolog.org/protocol/AboutResult.json", "https://xynolog.org/protocol/ApiVersion.json", "https://xynolog.org/protocol/AuthLoginParams.json", "https://xynolog.org/protocol/AuthLoginResult.json", "https://xynolog.org/protocol/AuthLogoutParams.json", "https://xynolog.org/protocol/AuthLogoutResult.json", "https://xynolog.org/protocol/Cancelled.json", "https://xynolog.org/protocol/CodespaceRoot.json", "https://xynolog.org/protocol/ControlCli.json", "https://xynolog.org/protocol/ControlMethods.json", "https://xynolog.org/protocol/ControlRequestCases.json", "https://xynolog.org/protocol/ControlRpcCodes.json", "https://xynolog.org/protocol/ControlSender.json", "https://xynolog.org/protocol/ControlServiceGroups.json", "https://xynolog.org/protocol/ErrorData.json", "https://xynolog.org/protocol/FieldFault.json", "https://xynolog.org/protocol/IdentityUser.json", "https://xynolog.org/protocol/IdentityUseraddParams.json", "https://xynolog.org/protocol/IdentityUseraddResult.json", "https://xynolog.org/protocol/IdentityUsersListParams.json", "https://xynolog.org/protocol/IdentityUsersListResult.json", "https://xynolog.org/protocol/KnowledgeBaseStatus.json", "https://xynolog.org/protocol/LocalRoot.json", "https://xynolog.org/protocol/LocalTarget.json", "https://xynolog.org/protocol/LogRecord.json", "https://xynolog.org/protocol/LogsFollowParams.json", "https://xynolog.org/protocol/LogsFollowResult.json", "https://xynolog.org/protocol/OutputStream.json", "https://xynolog.org/protocol/Progress.json", "https://xynolog.org/protocol/RequestId.json", "https://xynolog.org/protocol/Root.json", "https://xynolog.org/protocol/RootsForgetParams.json", "https://xynolog.org/protocol/RootsForgetResult.json", "https://xynolog.org/protocol/RootsInitParams.json", "https://xynolog.org/protocol/RootsInitResult.json", "https://xynolog.org/protocol/RootsListParams.json", "https://xynolog.org/protocol/RootsListResult.json", "https://xynolog.org/protocol/RunInstance.json", "https://xynolog.org/protocol/RunService.json", "https://xynolog.org/protocol/Runtime.json", "https://xynolog.org/protocol/RuntimeStartParams.json", "https://xynolog.org/protocol/RuntimeStartResult.json", "https://xynolog.org/protocol/RuntimeState.json", "https://xynolog.org/protocol/RuntimeVerdict.json", "https://xynolog.org/protocol/RuntimesStatusParams.json", "https://xynolog.org/protocol/RuntimesStatusResult.json", "https://xynolog.org/protocol/ServiceGroup.json", "https://xynolog.org/protocol/ServiceHostParams.json", "https://xynolog.org/protocol/ServiceHostResult.json", "https://xynolog.org/protocol/ServiceOutput.json", "https://xynolog.org/protocol/ServiceRole.json", "https://xynolog.org/protocol/ServiceRunParams.json", "https://xynolog.org/protocol/ServiceRunResult.json", "https://xynolog.org/protocol/ServiceSignalParams.json", "https://xynolog.org/protocol/ServiceSignalResult.json", "https://xynolog.org/protocol/ServiceStarted.json", "https://xynolog.org/protocol/ServiceStatus.json", "https://xynolog.org/protocol/Session.json", "https://xynolog.org/protocol/Setting.json", "https://xynolog.org/protocol/SettingLine.json", "https://xynolog.org/protocol/SettingsGetParams.json", "https://xynolog.org/protocol/SettingsListParams.json", "https://xynolog.org/protocol/SettingsListResult.json", "https://xynolog.org/protocol/SettingsPathParams.json", "https://xynolog.org/protocol/SettingsPathResult.json", "https://xynolog.org/protocol/SettingsSetParams.json", "https://xynolog.org/protocol/SettingsUnsetParams.json", "https://xynolog.org/protocol/StackStartParams.json", "https://xynolog.org/protocol/StackStartResult.json", "https://xynolog.org/protocol/StackStopParams.json", "https://xynolog.org/protocol/StackStopResult.json", "https://xynolog.org/protocol/StatusSnapshotParams.json", "https://xynolog.org/protocol/StatusSnapshotResult.json", "https://xynolog.org/protocol/Target.json", "https://xynolog.org/protocol/UserAction.json", "https://xynolog.org/protocol/WorkloadStatus.json", "https://xynolog.org/protocol/DiscoveredKB.json", "https://xynolog.org/protocol/DiscoveryDocument.json", "https://xynolog.org/protocol/KbPlacement.json", "https://xynolog.org/protocol/DispatcherConfig.json", "https://xynolog.org/protocol/DispatcherHealth.json", "https://xynolog.org/protocol/DispatcherMessages.json", "https://xynolog.org/protocol/EmbeddingConfig.json", "https://xynolog.org/protocol/EmbeddingRequests.json", "https://xynolog.org/protocol/OllamaEmbeddingConfig.json", "https://xynolog.org/protocol/VoyageEmbeddingConfig.json", "https://xynolog.org/protocol/ErrorsCodes.json", "https://xynolog.org/protocol/FollowerFollowCases.json", "https://xynolog.org/protocol/FollowerFollowing.json", "https://xynolog.org/protocol/GatewayConfig.json", "https://xynolog.org/protocol/GatewayMediaToken.json", "https://xynolog.org/protocol/GatewayMessages.json", "https://xynolog.org/protocol/GatewayResponseHeaders.json", "https://xynolog.org/protocol/GraphCodecCases.json", "https://xynolog.org/protocol/GraphConfig.json", "https://xynolog.org/protocol/GraphDatabaseCases.json", "https://xynolog.org/protocol/GraphSchema.json", "https://xynolog.org/protocol/GraphStoreCases.json", "https://xynolog.org/protocol/JanusGraphConfig.json", "https://xynolog.org/protocol/MemoryGraphConfig.json", "https://xynolog.org/protocol/Neo4jGraphConfig.json", "https://xynolog.org/protocol/Neo4jUri.json", "https://xynolog.org/protocol/IdentifiersKinds.json", "https://xynolog.org/protocol/InferenceProviderKeys.json", "https://xynolog.org/protocol/JobsBudgets.json", "https://xynolog.org/protocol/JobsFilterCases.json", "https://xynolog.org/protocol/JobsRetryCases.json", "https://xynolog.org/protocol/JobsStorage.json", "https://xynolog.org/protocol/JsonBinaryCases.json", "https://xynolog.org/protocol/JsonNumberCases.json", "https://xynolog.org/protocol/KbIdentityCases.json", "https://xynolog.org/protocol/ProjectConfig.json", "https://xynolog.org/protocol/LibrarianAnswerFormats.json", "https://xynolog.org/protocol/LibrarianConfig.json", "https://xynolog.org/protocol/LibrarianDeriveViewsCases.json", "https://xynolog.org/protocol/LibrarianEngineConfig.json", "https://xynolog.org/protocol/LibrarianFollowed.json", "https://xynolog.org/protocol/LibrarianHealth.json", "https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json", "https://xynolog.org/protocol/LibrarianMessages.json", "https://xynolog.org/protocol/LibrarianPromptCases.json", "https://xynolog.org/protocol/LibrarianReplyCases.json", "https://xynolog.org/protocol/LibrarianScoreCases.json", "https://xynolog.org/protocol/LibrarianSearchCases.json", "https://xynolog.org/protocol/LibrarianWindowCases.json", "https://xynolog.org/protocol/LibrarianPromptScore.json", "https://xynolog.org/protocol/LibrarianPromptSuggestion.json", "https://xynolog.org/protocol/LocalesRegistry.json", "https://xynolog.org/protocol/McpTools.json", "https://xynolog.org/protocol/MediaTypesCases.json", "https://xynolog.org/protocol/MediaTypesRegistry.json", "https://xynolog.org/protocol/PrincipalsCases.json", "https://xynolog.org/protocol/PrincipalsKindCases.json", "https://xynolog.org/protocol/PrincipalsNamingCases.json", "https://xynolog.org/protocol/PrincipalsRoles.json", "https://xynolog.org/protocol/ResourcesReaderCases.json", "https://xynolog.org/protocol/RetryCases.json", "https://xynolog.org/protocol/RetryRules.json", "https://xynolog.org/protocol/SdkTelemetryTelemetry.json", "https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json", "https://xynolog.org/protocol/ServiceEnvironmentVariables.json", "https://xynolog.org/protocol/ServiceTelemetryLogLines.json", "https://xynolog.org/protocol/ServiceTelemetryMessages.json", "https://xynolog.org/protocol/ServiceTelemetryTelemetry.json", "https://xynolog.org/protocol/ClientSecretForm.json", "https://xynolog.org/protocol/OpenResource.json", "https://xynolog.org/protocol/SessionCacheCases.json", "https://xynolog.org/protocol/SessionCases.json", "https://xynolog.org/protocol/SessionClientAssertionCases.json", "https://xynolog.org/protocol/SessionEndReason.json", "https://xynolog.org/protocol/SessionGatewayUrlCases.json", "https://xynolog.org/protocol/SessionOauth.json", "https://xynolog.org/protocol/SessionOpenResourceCases.json", "https://xynolog.org/protocol/SessionPersistedCases.json", "https://xynolog.org/protocol/SessionRegistryCases.json", "https://xynolog.org/protocol/SessionRegistryErrorsCases.json", "https://xynolog.org/protocol/SessionStored.json", "https://xynolog.org/protocol/StoredSession.json", "https://xynolog.org/protocol/SignIn.json", "https://xynolog.org/protocol/SignInStoreCases.json", "https://xynolog.org/protocol/SignInStoreNames.json", "https://xynolog.org/protocol/SignInStoreOwnerOnly.json", "https://xynolog.org/protocol/System.json", "https://xynolog.org/protocol/SmelterApplied.json", "https://xynolog.org/protocol/SmelterChunking.json", "https://xynolog.org/protocol/SmelterConfig.json", "https://xynolog.org/protocol/SmelterExtractionCases.json", "https://xynolog.org/protocol/SmelterHealth.json", "https://xynolog.org/protocol/SmelterMessages.json", "https://xynolog.org/protocol/SmelterReconcileCases.json", "https://xynolog.org/protocol/SmelterReconcileSummary.json", "https://xynolog.org/protocol/Browser.json", "https://xynolog.org/protocol/HostPort.json", "https://xynolog.org/protocol/Image.json", "https://xynolog.org/protocol/Inference.json", "https://xynolog.org/protocol/Issuer.json", "https://xynolog.org/protocol/KnowledgeIndex.json", "https://xynolog.org/protocol/Metadata.json", "https://xynolog.org/protocol/Provider.json", "https://xynolog.org/protocol/Resources.json", "https://xynolog.org/protocol/Runner.json", "https://xynolog.org/protocol/SecretRef.json", "https://xynolog.org/protocol/StackApiVersion.json", "https://xynolog.org/protocol/StackCases.json", "https://xynolog.org/protocol/StackKnowledgeBase.json", "https://xynolog.org/protocol/VectorStore.json", "https://xynolog.org/protocol/WorkerPool.json", "https://xynolog.org/protocol/TextChunkCases.json", "https://xynolog.org/protocol/TextDecodeCases.json", "https://xynolog.org/protocol/TextEncodingCases.json", "https://xynolog.org/protocol/TextOffsetCases.json", "https://xynolog.org/protocol/MemoryVectorsConfig.json", "https://xynolog.org/protocol/QdrantVectorsConfig.json", "https://xynolog.org/protocol/VectorsConfig.json", "https://xynolog.org/protocol/VectorsPayloadCases.json", "https://xynolog.org/protocol/VectorsStoreCases.json", "https://xynolog.org/protocol/VectorsTokenCases.json", "https://xynolog.org/protocol/WeaverConfig.json", "https://xynolog.org/protocol/WeaverFoldCases.json", "https://xynolog.org/protocol/WeaverFolded.json", "https://xynolog.org/protocol/WeaverHealth.json", "https://xynolog.org/protocol/WeaverMessages.json", "https://xynolog.org/protocol/WorkerActiveJob.json", "https://xynolog.org/protocol/WorkerAnswerFormats.json", "https://xynolog.org/protocol/WorkerChunkPlanCases.json", "https://xynolog.org/protocol/WorkerCitationCases.json", "https://xynolog.org/protocol/WorkerConfig.json", "https://xynolog.org/protocol/WorkerEngineConfig.json", "https://xynolog.org/protocol/WorkerEngineHealth.json", "https://xynolog.org/protocol/WorkerFailureClassCases.json", "https://xynolog.org/protocol/WorkerHealth.json", "https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json", "https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json", "https://xynolog.org/protocol/WorkerMessages.json", "https://xynolog.org/protocol/WorkerParserCases.json", "https://xynolog.org/protocol/WorkerPromptCases.json"]

schemaFiles :: Map.Map Text FilePath
schemaFiles = Map.fromList [("https://xynolog.org/protocol/CaseTable.json", "specs/src/CaseTable.json"), ("https://xynolog.org/protocol/HttpStatus.json", "specs/src/HttpStatus.json"), ("https://xynolog.org/protocol/JsonSchema.json", "specs/src/JsonSchema.json"), ("https://xynolog.org/protocol/AnnotationsBuilderCases.json", "specs/src/annotations/AnnotationsBuilderCases.json"), ("https://xynolog.org/protocol/AnnotationsIdCases.json", "specs/src/annotations/AnnotationsIdCases.json"), ("https://xynolog.org/protocol/AnnotationsPdfLocateCases.json", "specs/src/annotations/AnnotationsPdfLocateCases.json"), ("https://xynolog.org/protocol/AnnotationsReaderCases.json", "specs/src/annotations/AnnotationsReaderCases.json"), ("https://xynolog.org/protocol/AnnotationsReconcileCases.json", "specs/src/annotations/AnnotationsReconcileCases.json"), ("https://xynolog.org/protocol/AnnotationsRegionCases.json", "specs/src/annotations/AnnotationsRegionCases.json"), ("https://xynolog.org/protocol/AnchoredTextDeclinedEntry.json", "specs/src/archivist/AnchoredTextDeclinedEntry.json"), ("https://xynolog.org/protocol/AnchoredTextEntries.json", "specs/src/archivist/AnchoredTextEntries.json"), ("https://xynolog.org/protocol/AnchoredTextEntry.json", "specs/src/archivist/AnchoredTextEntry.json"), ("https://xynolog.org/protocol/AnchoredTextExtractedEntry.json", "specs/src/archivist/AnchoredTextExtractedEntry.json"), ("https://xynolog.org/protocol/AnchoredTextStamp.json", "specs/src/archivist/AnchoredTextStamp.json"), ("https://xynolog.org/protocol/AnchoredTextWrite.json", "specs/src/archivist/AnchoredTextWrite.json"), ("https://xynolog.org/protocol/ArchivistConfig.json", "specs/src/archivist/ArchivistConfig.json"), ("https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json", "specs/src/archivist/ArchivistDefaultEntityTypes.json"), ("https://xynolog.org/protocol/ArchivistEventsResponse.json", "specs/src/archivist/ArchivistEventsResponse.json"), ("https://xynolog.org/protocol/ArchivistHealth.json", "specs/src/archivist/ArchivistHealth.json"), ("https://xynolog.org/protocol/ArchivistLayout.json", "specs/src/archivist/ArchivistLayout.json"), ("https://xynolog.org/protocol/ArchivistMessages.json", "specs/src/archivist/ArchivistMessages.json"), ("https://xynolog.org/protocol/ArchivistShardCases.json", "specs/src/archivist/ArchivistShardCases.json"), ("https://xynolog.org/protocol/ArchivistStream.json", "specs/src/archivist/ArchivistStream.json"), ("https://xynolog.org/protocol/ArchivistStreamsResponse.json", "specs/src/archivist/ArchivistStreamsResponse.json"), ("https://xynolog.org/protocol/RepresentationNotFound.json", "specs/src/archivist/RepresentationNotFound.json"), ("https://xynolog.org/protocol/BusAnswerCases.json", "specs/src/bus/BusAnswerCases.json"), ("https://xynolog.org/protocol/BusEventIdCases.json", "specs/src/bus/BusEventIdCases.json"), ("https://xynolog.org/protocol/BusFrameCases.json", "specs/src/bus/BusFrameCases.json"), ("https://xynolog.org/protocol/BusLogCases.json", "specs/src/bus/BusLogCases.json"), ("https://xynolog.org/protocol/BusRegistry.json", "specs/src/bus/BusRegistry.json"), ("https://xynolog.org/protocol/BusReplyBounds.json", "specs/src/bus/BusReplyBounds.json"), ("https://xynolog.org/protocol/ClientClockCases.json", "specs/src/client/ClientClockCases.json"), ("https://xynolog.org/protocol/ClientConnectionStates.json", "specs/src/client/ClientConnectionStates.json"), ("https://xynolog.org/protocol/ClientDiscoveryAbsent.json", "specs/src/client/ClientDiscoveryAbsent.json"), ("https://xynolog.org/protocol/ClientFaultWords.json", "specs/src/client/ClientFaultWords.json"), ("https://xynolog.org/protocol/ClientOptionDefaults.json", "specs/src/client/ClientOptionDefaults.json"), ("https://xynolog.org/protocol/ClientRefresh.json", "specs/src/client/ClientRefresh.json"), ("https://xynolog.org/protocol/ClientRegistry.json", "specs/src/client/ClientRegistry.json"), ("https://xynolog.org/protocol/ClientShapeCases.json", "specs/src/client/ClientShapeCases.json"), ("https://xynolog.org/protocol/ClientStateUnits.json", "specs/src/client/ClientStateUnits.json"), ("https://xynolog.org/protocol/ClientSurface.json", "specs/src/client/ClientSurface.json"), ("https://xynolog.org/protocol/ClientTesting.json", "specs/src/client/ClientTesting.json"), ("https://xynolog.org/protocol/ClientTiming.json", "specs/src/client/ClientTiming.json"), ("https://xynolog.org/protocol/Expected.json", "specs/src/client/Expected.json"), ("https://xynolog.org/protocol/KbReadKind.json", "specs/src/client/KbReadKind.json"), ("https://xynolog.org/protocol/RetryBudget.json", "specs/src/client/RetryBudget.json"), ("https://xynolog.org/protocol/TabVerdict.json", "specs/src/client/TabVerdict.json"), ("https://xynolog.org/protocol/AccessToken.json", "specs/src/client/types/AccessToken.json"), ("https://xynolog.org/protocol/AnchorMethod.json", "specs/src/client/types/AnchorMethod.json"), ("https://xynolog.org/protocol/BeginAuthorizationOptions.json", "specs/src/client/types/BeginAuthorizationOptions.json"), ("https://xynolog.org/protocol/ByteSource.json", "specs/src/client/types/ByteSource.json"), ("https://xynolog.org/protocol/ByteStream.json", "specs/src/client/types/ByteStream.json"), ("https://xynolog.org/protocol/CacheState.json", "specs/src/client/types/CacheState.json"), ("https://xynolog.org/protocol/CacheStatus.json", "specs/src/client/types/CacheStatus.json"), ("https://xynolog.org/protocol/ChannelName.json", "specs/src/client/types/ChannelName.json"), ("https://xynolog.org/protocol/ClaimOptions.json", "specs/src/client/types/ClaimOptions.json"), ("https://xynolog.org/protocol/ClaimRefusal.json", "specs/src/client/types/ClaimRefusal.json"), ("https://xynolog.org/protocol/ConnectionState.json", "specs/src/client/types/ConnectionState.json"), ("https://xynolog.org/protocol/CreateFromTokenOptions.json", "specs/src/client/types/CreateFromTokenOptions.json"), ("https://xynolog.org/protocol/DelegationFailureCode.json", "specs/src/client/types/DelegationFailureCode.json"), ("https://xynolog.org/protocol/Delivered.json", "specs/src/client/types/Delivered.json"), ("https://xynolog.org/protocol/DeviceCode.json", "specs/src/client/types/DeviceCode.json"), ("https://xynolog.org/protocol/DiscoveryAbsent.json", "specs/src/client/types/DiscoveryAbsent.json"), ("https://xynolog.org/protocol/DiscoveryAbsentReason.json", "specs/src/client/types/DiscoveryAbsentReason.json"), ("https://xynolog.org/protocol/DiscoveryDiff.json", "specs/src/client/types/DiscoveryDiff.json"), ("https://xynolog.org/protocol/DiscoveryManaged.json", "specs/src/client/types/DiscoveryManaged.json"), ("https://xynolog.org/protocol/DiscoveryRead.json", "specs/src/client/types/DiscoveryRead.json"), ("https://xynolog.org/protocol/DiscoveryState.json", "specs/src/client/types/DiscoveryState.json"), ("https://xynolog.org/protocol/DiscoveryUnchanged.json", "specs/src/client/types/DiscoveryUnchanged.json"), ("https://xynolog.org/protocol/EngineWithLimits.json", "specs/src/client/types/EngineWithLimits.json"), ("https://xynolog.org/protocol/EnginesWithLimits.json", "specs/src/client/types/EnginesWithLimits.json"), ("https://xynolog.org/protocol/Envelope.json", "specs/src/client/types/Envelope.json"), ("https://xynolog.org/protocol/Fault.json", "specs/src/client/types/Fault.json"), ("https://xynolog.org/protocol/FrameRefusal.json", "specs/src/client/types/FrameRefusal.json"), ("https://xynolog.org/protocol/FrameRefusalReason.json", "specs/src/client/types/FrameRefusalReason.json"), ("https://xynolog.org/protocol/GatherResourceOptions.json", "specs/src/client/types/GatherResourceOptions.json"), ("https://xynolog.org/protocol/HeldJobRecord.json", "specs/src/client/types/HeldJobRecord.json"), ("https://xynolog.org/protocol/HeldJobStall.json", "specs/src/client/types/HeldJobStall.json"), ("https://xynolog.org/protocol/IssuedTokens.json", "specs/src/client/types/IssuedTokens.json"), ("https://xynolog.org/protocol/JobCheckpoint.json", "specs/src/client/types/JobCheckpoint.json"), ("https://xynolog.org/protocol/JobEvent.json", "specs/src/client/types/JobEvent.json"), ("https://xynolog.org/protocol/JobEventKind.json", "specs/src/client/types/JobEventKind.json"), ("https://xynolog.org/protocol/JobFailure.json", "specs/src/client/types/JobFailure.json"), ("https://xynolog.org/protocol/JobPollOptions.json", "specs/src/client/types/JobPollOptions.json"), ("https://xynolog.org/protocol/JobReached.json", "specs/src/client/types/JobReached.json"), ("https://xynolog.org/protocol/KbIdentityConflict.json", "specs/src/client/types/KbIdentityConflict.json"), ("https://xynolog.org/protocol/MatchQuality.json", "specs/src/client/types/MatchQuality.json"), ("https://xynolog.org/protocol/MatchSearchOptions.json", "specs/src/client/types/MatchSearchOptions.json"), ("https://xynolog.org/protocol/OperationName.json", "specs/src/client/types/OperationName.json"), ("https://xynolog.org/protocol/PdfCoordinate.json", "specs/src/client/types/PdfCoordinate.json"), ("https://xynolog.org/protocol/PendingAnnotation.json", "specs/src/client/types/PendingAnnotation.json"), ("https://xynolog.org/protocol/PermissionDenied.json", "specs/src/client/types/PermissionDenied.json"), ("https://xynolog.org/protocol/PutBinaryRequest.json", "specs/src/client/types/PutBinaryRequest.json"), ("https://xynolog.org/protocol/QuotedText.json", "specs/src/client/types/QuotedText.json"), ("https://xynolog.org/protocol/ReconciledSpan.json", "specs/src/client/types/ReconciledSpan.json"), ("https://xynolog.org/protocol/ReferencedByFilters.json", "specs/src/client/types/ReferencedByFilters.json"), ("https://xynolog.org/protocol/RequestFailureCode.json", "specs/src/client/types/RequestFailureCode.json"), ("https://xynolog.org/protocol/ResourceRepresentation.json", "specs/src/client/types/ResourceRepresentation.json"), ("https://xynolog.org/protocol/ResourceRepresentationStream.json", "specs/src/client/types/ResourceRepresentationStream.json"), ("https://xynolog.org/protocol/ResourceSearchFilters.json", "specs/src/client/types/ResourceSearchFilters.json"), ("https://xynolog.org/protocol/ScopedChannelName.json", "specs/src/client/types/ScopedChannelName.json"), ("https://xynolog.org/protocol/SearchState.json", "specs/src/client/types/SearchState.json"), ("https://xynolog.org/protocol/SessionEnded.json", "specs/src/client/types/SessionEnded.json"), ("https://xynolog.org/protocol/TextSpan.json", "specs/src/client/types/TextSpan.json"), ("https://xynolog.org/protocol/TraceCarrier.json", "specs/src/client/types/TraceCarrier.json"), ("https://xynolog.org/protocol/UnscopedChannelName.json", "specs/src/client/types/UnscopedChannelName.json"), ("https://xynolog.org/protocol/UploadProgress.json", "specs/src/client/types/UploadProgress.json"), ("https://xynolog.org/protocol/WorkerVitals.json", "specs/src/client/types/WorkerVitals.json"), ("https://xynolog.org/protocol/Agent.json", "specs/src/components/schemas/Agent.json"), ("https://xynolog.org/protocol/AgentOrganization.json", "specs/src/components/schemas/AgentOrganization.json"), ("https://xynolog.org/protocol/AgentPerson.json", "specs/src/components/schemas/AgentPerson.json"), ("https://xynolog.org/protocol/AgentSoftware.json", "specs/src/components/schemas/AgentSoftware.json"), ("https://xynolog.org/protocol/AnchorRect.json", "specs/src/components/schemas/AnchorRect.json"), ("https://xynolog.org/protocol/AnchoredText.json", "specs/src/components/schemas/AnchoredText.json"), ("https://xynolog.org/protocol/AnchoredTextAbsent.json", "specs/src/components/schemas/AnchoredTextAbsent.json"), ("https://xynolog.org/protocol/AnchoredTextAnswer.json", "specs/src/components/schemas/AnchoredTextAnswer.json"), ("https://xynolog.org/protocol/Annotation.json", "specs/src/components/schemas/Annotation.json"), ("https://xynolog.org/protocol/AnnotationAddedPayload.json", "specs/src/components/schemas/AnnotationAddedPayload.json"), ("https://xynolog.org/protocol/AnnotationBodies.json", "specs/src/components/schemas/AnnotationBodies.json"), ("https://xynolog.org/protocol/AnnotationBody.json", "specs/src/components/schemas/AnnotationBody.json"), ("https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json", "specs/src/components/schemas/AnnotationBodyUpdatedPayload.json"), ("https://xynolog.org/protocol/AnnotationId.json", "specs/src/components/schemas/AnnotationId.json"), ("https://xynolog.org/protocol/AnnotationRemovedPayload.json", "specs/src/components/schemas/AnnotationRemovedPayload.json"), ("https://xynolog.org/protocol/AnnotationSelector.json", "specs/src/components/schemas/AnnotationSelector.json"), ("https://xynolog.org/protocol/AnnotationTarget.json", "specs/src/components/schemas/AnnotationTarget.json"), ("https://xynolog.org/protocol/ArchivistEngines.json", "specs/src/components/schemas/ArchivistEngines.json"), ("https://xynolog.org/protocol/AssessingJobParams.json", "specs/src/components/schemas/AssessingJobParams.json"), ("https://xynolog.org/protocol/AttributedEvent.json", "specs/src/components/schemas/AttributedEvent.json"), ("https://xynolog.org/protocol/BeckonFocusEvent.json", "specs/src/components/schemas/BeckonFocusEvent.json"), ("https://xynolog.org/protocol/BeckonHoverEvent.json", "specs/src/components/schemas/BeckonHoverEvent.json"), ("https://xynolog.org/protocol/BeckonSparkleEvent.json", "specs/src/components/schemas/BeckonSparkleEvent.json"), ("https://xynolog.org/protocol/Binary.json", "specs/src/components/schemas/Binary.json"), ("https://xynolog.org/protocol/BindBodyOperation.json", "specs/src/components/schemas/BindBodyOperation.json"), ("https://xynolog.org/protocol/BindBodyUpdated.json", "specs/src/components/schemas/BindBodyUpdated.json"), ("https://xynolog.org/protocol/BindInitiateCommand.json", "specs/src/components/schemas/BindInitiateCommand.json"), ("https://xynolog.org/protocol/BindUpdateBodyCommand.json", "specs/src/components/schemas/BindUpdateBodyCommand.json"), ("https://xynolog.org/protocol/BodyOperation.json", "specs/src/components/schemas/BodyOperation.json"), ("https://xynolog.org/protocol/BodyOperationAdd.json", "specs/src/components/schemas/BodyOperationAdd.json"), ("https://xynolog.org/protocol/BodyOperationRemove.json", "specs/src/components/schemas/BodyOperationRemove.json"), ("https://xynolog.org/protocol/BodyOperationReplace.json", "specs/src/components/schemas/BodyOperationReplace.json"), ("https://xynolog.org/protocol/BodyPurpose.json", "specs/src/components/schemas/BodyPurpose.json"), ("https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json", "specs/src/components/schemas/BrowseAnnotationHistoryRequest.json"), ("https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json", "specs/src/components/schemas/BrowseAnnotationHistoryResult.json"), ("https://xynolog.org/protocol/BrowseAnnotationRequest.json", "specs/src/components/schemas/BrowseAnnotationRequest.json"), ("https://xynolog.org/protocol/BrowseAnnotationResult.json", "specs/src/components/schemas/BrowseAnnotationResult.json"), ("https://xynolog.org/protocol/BrowseClickEvent.json", "specs/src/components/schemas/BrowseClickEvent.json"), ("https://xynolog.org/protocol/BrowseDirectoryFailed.json", "specs/src/components/schemas/BrowseDirectoryFailed.json"), ("https://xynolog.org/protocol/BrowseDirectoryRequest.json", "specs/src/components/schemas/BrowseDirectoryRequest.json"), ("https://xynolog.org/protocol/BrowseDirectoryResult.json", "specs/src/components/schemas/BrowseDirectoryResult.json"), ("https://xynolog.org/protocol/BrowseDirectoryResultResponse.json", "specs/src/components/schemas/BrowseDirectoryResultResponse.json"), ("https://xynolog.org/protocol/BrowseEnginesRequest.json", "specs/src/components/schemas/BrowseEnginesRequest.json"), ("https://xynolog.org/protocol/BrowseEnginesResult.json", "specs/src/components/schemas/BrowseEnginesResult.json"), ("https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json", "specs/src/components/schemas/BrowseEntityTypeClickedEvent.json"), ("https://xynolog.org/protocol/BrowseEntityTypesRequest.json", "specs/src/components/schemas/BrowseEntityTypesRequest.json"), ("https://xynolog.org/protocol/BrowseEntityTypesResult.json", "specs/src/components/schemas/BrowseEntityTypesResult.json"), ("https://xynolog.org/protocol/BrowseEventsRequest.json", "specs/src/components/schemas/BrowseEventsRequest.json"), ("https://xynolog.org/protocol/BrowseEventsResult.json", "specs/src/components/schemas/BrowseEventsResult.json"), ("https://xynolog.org/protocol/BrowseExternalNavigateEvent.json", "specs/src/components/schemas/BrowseExternalNavigateEvent.json"), ("https://xynolog.org/protocol/BrowseKbRequest.json", "specs/src/components/schemas/BrowseKbRequest.json"), ("https://xynolog.org/protocol/BrowseKbResult.json", "specs/src/components/schemas/BrowseKbResult.json"), ("https://xynolog.org/protocol/BrowseLinkClickedEvent.json", "specs/src/components/schemas/BrowseLinkClickedEvent.json"), ("https://xynolog.org/protocol/BrowsePanelOpenEvent.json", "specs/src/components/schemas/BrowsePanelOpenEvent.json"), ("https://xynolog.org/protocol/BrowsePanelToggleEvent.json", "specs/src/components/schemas/BrowsePanelToggleEvent.json"), ("https://xynolog.org/protocol/BrowseProfilesRequest.json", "specs/src/components/schemas/BrowseProfilesRequest.json"), ("https://xynolog.org/protocol/BrowseProfilesResult.json", "specs/src/components/schemas/BrowseProfilesResult.json"), ("https://xynolog.org/protocol/BrowseResourceCloseEvent.json", "specs/src/components/schemas/BrowseResourceCloseEvent.json"), ("https://xynolog.org/protocol/BrowseResourceOpenEvent.json", "specs/src/components/schemas/BrowseResourceOpenEvent.json"), ("https://xynolog.org/protocol/BrowseResourceReorderEvent.json", "specs/src/components/schemas/BrowseResourceReorderEvent.json"), ("https://xynolog.org/protocol/BrowseResourceRequest.json", "specs/src/components/schemas/BrowseResourceRequest.json"), ("https://xynolog.org/protocol/BrowseResourceResult.json", "specs/src/components/schemas/BrowseResourceResult.json"), ("https://xynolog.org/protocol/BrowseResourceViewedEvent.json", "specs/src/components/schemas/BrowseResourceViewedEvent.json"), ("https://xynolog.org/protocol/BrowseResourcesRequest.json", "specs/src/components/schemas/BrowseResourcesRequest.json"), ("https://xynolog.org/protocol/BrowseResourcesResult.json", "specs/src/components/schemas/BrowseResourcesResult.json"), ("https://xynolog.org/protocol/BrowseRouterPushEvent.json", "specs/src/components/schemas/BrowseRouterPushEvent.json"), ("https://xynolog.org/protocol/BrowseTagSchemasRequest.json", "specs/src/components/schemas/BrowseTagSchemasRequest.json"), ("https://xynolog.org/protocol/BrowseTagSchemasResult.json", "specs/src/components/schemas/BrowseTagSchemasResult.json"), ("https://xynolog.org/protocol/BusEmitAccepted.json", "specs/src/components/schemas/BusEmitAccepted.json"), ("https://xynolog.org/protocol/BusEmitRequest.json", "specs/src/components/schemas/BusEmitRequest.json"), ("https://xynolog.org/protocol/BusEventMessage.json", "specs/src/components/schemas/BusEventMessage.json"), ("https://xynolog.org/protocol/BusFrame.json", "specs/src/components/schemas/BusFrame.json"), ("https://xynolog.org/protocol/BusPingMessage.json", "specs/src/components/schemas/BusPingMessage.json"), ("https://xynolog.org/protocol/BusResumeGap.json", "specs/src/components/schemas/BusResumeGap.json"), ("https://xynolog.org/protocol/BusStreamMessage.json", "specs/src/components/schemas/BusStreamMessage.json"), ("https://xynolog.org/protocol/BusSubscribeRequest.json", "specs/src/components/schemas/BusSubscribeRequest.json"), ("https://xynolog.org/protocol/CloneResourceWithTokenResponse.json", "specs/src/components/schemas/CloneResourceWithTokenResponse.json"), ("https://xynolog.org/protocol/CommandError.json", "specs/src/components/schemas/CommandError.json"), ("https://xynolog.org/protocol/CommentingJobParams.json", "specs/src/components/schemas/CommentingJobParams.json"), ("https://xynolog.org/protocol/ContentFormat.json", "specs/src/components/schemas/ContentFormat.json"), ("https://xynolog.org/protocol/ContextualSummaryResponse.json", "specs/src/components/schemas/ContextualSummaryResponse.json"), ("https://xynolog.org/protocol/CreateAnnotationRequest.json", "specs/src/components/schemas/CreateAnnotationRequest.json"), ("https://xynolog.org/protocol/CreateResourceResponse.json", "specs/src/components/schemas/CreateResourceResponse.json"), ("https://xynolog.org/protocol/CursorsPath.json", "specs/src/components/schemas/CursorsPath.json"), ("https://xynolog.org/protocol/DirEntry.json", "specs/src/components/schemas/DirEntry.json"), ("https://xynolog.org/protocol/DirectoryEntry.json", "specs/src/components/schemas/DirectoryEntry.json"), ("https://xynolog.org/protocol/DurabilityEvidence.json", "specs/src/components/schemas/DurabilityEvidence.json"), ("https://xynolog.org/protocol/Engine.json", "specs/src/components/schemas/Engine.json"), ("https://xynolog.org/protocol/EngineEntry.json", "specs/src/components/schemas/EngineEntry.json"), ("https://xynolog.org/protocol/EngineLimits.json", "specs/src/components/schemas/EngineLimits.json"), ("https://xynolog.org/protocol/EnrichedResourceEvent.json", "specs/src/components/schemas/EnrichedResourceEvent.json"), ("https://xynolog.org/protocol/EntityTagChangedPayload.json", "specs/src/components/schemas/EntityTagChangedPayload.json"), ("https://xynolog.org/protocol/EntityTypeAddedPayload.json", "specs/src/components/schemas/EntityTypeAddedPayload.json"), ("https://xynolog.org/protocol/EntityTypesProjection.json", "specs/src/components/schemas/EntityTypesProjection.json"), ("https://xynolog.org/protocol/EphemeralEventId.json", "specs/src/components/schemas/EphemeralEventId.json"), ("https://xynolog.org/protocol/ErrorResponse.json", "specs/src/components/schemas/ErrorResponse.json"), ("https://xynolog.org/protocol/EventMetadata.json", "specs/src/components/schemas/EventMetadata.json"), ("https://xynolog.org/protocol/ExtractedText.json", "specs/src/components/schemas/ExtractedText.json"), ("https://xynolog.org/protocol/ExtractionDeclined.json", "specs/src/components/schemas/ExtractionDeclined.json"), ("https://xynolog.org/protocol/ExtractionDeclinedReason.json", "specs/src/components/schemas/ExtractionDeclinedReason.json"), ("https://xynolog.org/protocol/ExtractionMethod.json", "specs/src/components/schemas/ExtractionMethod.json"), ("https://xynolog.org/protocol/ExtractionOutcome.json", "specs/src/components/schemas/ExtractionOutcome.json"), ("https://xynolog.org/protocol/FailureClass.json", "specs/src/components/schemas/FailureClass.json"), ("https://xynolog.org/protocol/FileEntry.json", "specs/src/components/schemas/FileEntry.json"), ("https://xynolog.org/protocol/FragmentSelector.json", "specs/src/components/schemas/FragmentSelector.json"), ("https://xynolog.org/protocol/FrameAddEntityTypeCommand.json", "specs/src/components/schemas/FrameAddEntityTypeCommand.json"), ("https://xynolog.org/protocol/FrameAddTagSchemaCommand.json", "specs/src/components/schemas/FrameAddTagSchemaCommand.json"), ("https://xynolog.org/protocol/GatherAnnotationComplete.json", "specs/src/components/schemas/GatherAnnotationComplete.json"), ("https://xynolog.org/protocol/GatherAnnotationOptions.json", "specs/src/components/schemas/GatherAnnotationOptions.json"), ("https://xynolog.org/protocol/GatherAnnotationRequest.json", "specs/src/components/schemas/GatherAnnotationRequest.json"), ("https://xynolog.org/protocol/GatherFailed.json", "specs/src/components/schemas/GatherFailed.json"), ("https://xynolog.org/protocol/GatherReferencedByRequest.json", "specs/src/components/schemas/GatherReferencedByRequest.json"), ("https://xynolog.org/protocol/GatherReferencedByResult.json", "specs/src/components/schemas/GatherReferencedByResult.json"), ("https://xynolog.org/protocol/GatherResourceComplete.json", "specs/src/components/schemas/GatherResourceComplete.json"), ("https://xynolog.org/protocol/GatherResourceFailed.json", "specs/src/components/schemas/GatherResourceFailed.json"), ("https://xynolog.org/protocol/GatherResourceRequest.json", "specs/src/components/schemas/GatherResourceRequest.json"), ("https://xynolog.org/protocol/GatherResourceRequestOptions.json", "specs/src/components/schemas/GatherResourceRequestOptions.json"), ("https://xynolog.org/protocol/GatherSummaryRequest.json", "specs/src/components/schemas/GatherSummaryRequest.json"), ("https://xynolog.org/protocol/GatheredContext.json", "specs/src/components/schemas/GatheredContext.json"), ("https://xynolog.org/protocol/GenerationJobParams.json", "specs/src/components/schemas/GenerationJobParams.json"), ("https://xynolog.org/protocol/GenerationJobRequest.json", "specs/src/components/schemas/GenerationJobRequest.json"), ("https://xynolog.org/protocol/GetAnnotationHistoryResponse.json", "specs/src/components/schemas/GetAnnotationHistoryResponse.json"), ("https://xynolog.org/protocol/GetAnnotationResponse.json", "specs/src/components/schemas/GetAnnotationResponse.json"), ("https://xynolog.org/protocol/GetAnnotationsResponse.json", "specs/src/components/schemas/GetAnnotationsResponse.json"), ("https://xynolog.org/protocol/GetEntityTypesResponse.json", "specs/src/components/schemas/GetEntityTypesResponse.json"), ("https://xynolog.org/protocol/GetEventsResponse.json", "specs/src/components/schemas/GetEventsResponse.json"), ("https://xynolog.org/protocol/GetReferencedByResponse.json", "specs/src/components/schemas/GetReferencedByResponse.json"), ("https://xynolog.org/protocol/GetReferencedByResponseReferencedByItem.json", "specs/src/components/schemas/GetReferencedByResponseReferencedByItem.json"), ("https://xynolog.org/protocol/GetResourceByTokenResponse.json", "specs/src/components/schemas/GetResourceByTokenResponse.json"), ("https://xynolog.org/protocol/GetResourceResponse.json", "specs/src/components/schemas/GetResourceResponse.json"), ("https://xynolog.org/protocol/GetTagSchemasResponse.json", "specs/src/components/schemas/GetTagSchemasResponse.json"), ("https://xynolog.org/protocol/GraphAnnotationNode.json", "specs/src/components/schemas/GraphAnnotationNode.json"), ("https://xynolog.org/protocol/GraphCiter.json", "specs/src/components/schemas/GraphCiter.json"), ("https://xynolog.org/protocol/GraphConnection.json", "specs/src/components/schemas/GraphConnection.json"), ("https://xynolog.org/protocol/GraphResourceNode.json", "specs/src/components/schemas/GraphResourceNode.json"), ("https://xynolog.org/protocol/HealthResponse.json", "specs/src/components/schemas/HealthResponse.json"), ("https://xynolog.org/protocol/HighlightingJobParams.json", "specs/src/components/schemas/HighlightingJobParams.json"), ("https://xynolog.org/protocol/HttpEndpoint.json", "specs/src/components/schemas/HttpEndpoint.json"), ("https://xynolog.org/protocol/InferenceLimits.json", "specs/src/components/schemas/InferenceLimits.json"), ("https://xynolog.org/protocol/InferenceLimitsRequest.json", "specs/src/components/schemas/InferenceLimitsRequest.json"), ("https://xynolog.org/protocol/InferenceLimitsResult.json", "specs/src/components/schemas/InferenceLimitsResult.json"), ("https://xynolog.org/protocol/InferenceProvider.json", "specs/src/components/schemas/InferenceProvider.json"), ("https://xynolog.org/protocol/Job.json", "specs/src/components/schemas/Job.json"), ("https://xynolog.org/protocol/JobAssignCommand.json", "specs/src/components/schemas/JobAssignCommand.json"), ("https://xynolog.org/protocol/JobAssignedPayload.json", "specs/src/components/schemas/JobAssignedPayload.json"), ("https://xynolog.org/protocol/JobCancelCommand.json", "specs/src/components/schemas/JobCancelCommand.json"), ("https://xynolog.org/protocol/JobCancelRequest.json", "specs/src/components/schemas/JobCancelRequest.json"), ("https://xynolog.org/protocol/JobCancelResult.json", "specs/src/components/schemas/JobCancelResult.json"), ("https://xynolog.org/protocol/JobCancelled.json", "specs/src/components/schemas/JobCancelled.json"), ("https://xynolog.org/protocol/JobCheckpointCommand.json", "specs/src/components/schemas/JobCheckpointCommand.json"), ("https://xynolog.org/protocol/JobClaimCommand.json", "specs/src/components/schemas/JobClaimCommand.json"), ("https://xynolog.org/protocol/JobClaimedResult.json", "specs/src/components/schemas/JobClaimedResult.json"), ("https://xynolog.org/protocol/JobComplete.json", "specs/src/components/schemas/JobComplete.json"), ("https://xynolog.org/protocol/JobCompleteCommand.json", "specs/src/components/schemas/JobCompleteCommand.json"), ("https://xynolog.org/protocol/JobCompletedPayload.json", "specs/src/components/schemas/JobCompletedPayload.json"), ("https://xynolog.org/protocol/JobCreateCommand.json", "specs/src/components/schemas/JobCreateCommand.json"), ("https://xynolog.org/protocol/JobCreatedResult.json", "specs/src/components/schemas/JobCreatedResult.json"), ("https://xynolog.org/protocol/JobCreatedResultResponse.json", "specs/src/components/schemas/JobCreatedResultResponse.json"), ("https://xynolog.org/protocol/JobDeclined.json", "specs/src/components/schemas/JobDeclined.json"), ("https://xynolog.org/protocol/JobFailCommand.json", "specs/src/components/schemas/JobFailCommand.json"), ("https://xynolog.org/protocol/JobFailed.json", "specs/src/components/schemas/JobFailed.json"), ("https://xynolog.org/protocol/JobFailedPayload.json", "specs/src/components/schemas/JobFailedPayload.json"), ("https://xynolog.org/protocol/JobFilter.json", "specs/src/components/schemas/JobFilter.json"), ("https://xynolog.org/protocol/JobId.json", "specs/src/components/schemas/JobId.json"), ("https://xynolog.org/protocol/JobMetadata.json", "specs/src/components/schemas/JobMetadata.json"), ("https://xynolog.org/protocol/JobParams.json", "specs/src/components/schemas/JobParams.json"), ("https://xynolog.org/protocol/JobPending.json", "specs/src/components/schemas/JobPending.json"), ("https://xynolog.org/protocol/JobProgress.json", "specs/src/components/schemas/JobProgress.json"), ("https://xynolog.org/protocol/JobProgressAnalyzing.json", "specs/src/components/schemas/JobProgressAnalyzing.json"), ("https://xynolog.org/protocol/JobProgressAnalyzingTags.json", "specs/src/components/schemas/JobProgressAnalyzingTags.json"), ("https://xynolog.org/protocol/JobProgressCompleteCreated.json", "specs/src/components/schemas/JobProgressCompleteCreated.json"), ("https://xynolog.org/protocol/JobProgressCompleteGenerated.json", "specs/src/components/schemas/JobProgressCompleteGenerated.json"), ("https://xynolog.org/protocol/JobProgressCreatingAnnotations.json", "specs/src/components/schemas/JobProgressCreatingAnnotations.json"), ("https://xynolog.org/protocol/JobProgressCreatingResource.json", "specs/src/components/schemas/JobProgressCreatingResource.json"), ("https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json", "specs/src/components/schemas/JobProgressCreatingTagAnnotations.json"), ("https://xynolog.org/protocol/JobProgressDetectingEntities.json", "specs/src/components/schemas/JobProgressDetectingEntities.json"), ("https://xynolog.org/protocol/JobProgressGeneratingResource.json", "specs/src/components/schemas/JobProgressGeneratingResource.json"), ("https://xynolog.org/protocol/JobProgressLoading.json", "specs/src/components/schemas/JobProgressLoading.json"), ("https://xynolog.org/protocol/JobProgressMessage.json", "specs/src/components/schemas/JobProgressMessage.json"), ("https://xynolog.org/protocol/JobQueuedEvent.json", "specs/src/components/schemas/JobQueuedEvent.json"), ("https://xynolog.org/protocol/JobRecord.json", "specs/src/components/schemas/JobRecord.json"), ("https://xynolog.org/protocol/JobReportProgressCommand.json", "specs/src/components/schemas/JobReportProgressCommand.json"), ("https://xynolog.org/protocol/JobResult.json", "specs/src/components/schemas/JobResult.json"), ("https://xynolog.org/protocol/JobRunning.json", "specs/src/components/schemas/JobRunning.json"), ("https://xynolog.org/protocol/JobStartCommand.json", "specs/src/components/schemas/JobStartCommand.json"), ("https://xynolog.org/protocol/JobStartedPayload.json", "specs/src/components/schemas/JobStartedPayload.json"), ("https://xynolog.org/protocol/JobStatusRequest.json", "specs/src/components/schemas/JobStatusRequest.json"), ("https://xynolog.org/protocol/JobStatusResponse.json", "specs/src/components/schemas/JobStatusResponse.json"), ("https://xynolog.org/protocol/JobStatusResult.json", "specs/src/components/schemas/JobStatusResult.json"), ("https://xynolog.org/protocol/JobStoredProgress.json", "specs/src/components/schemas/JobStoredProgress.json"), ("https://xynolog.org/protocol/JobStoredResult.json", "specs/src/components/schemas/JobStoredResult.json"), ("https://xynolog.org/protocol/JobType.json", "specs/src/components/schemas/JobType.json"), ("https://xynolog.org/protocol/KbDescription.json", "specs/src/components/schemas/KbDescription.json"), ("https://xynolog.org/protocol/KbDid.json", "specs/src/components/schemas/KbDid.json"), ("https://xynolog.org/protocol/KbEndpoint.json", "specs/src/components/schemas/KbEndpoint.json"), ("https://xynolog.org/protocol/KbIdentity.json", "specs/src/components/schemas/KbIdentity.json"), ("https://xynolog.org/protocol/KbRead.json", "specs/src/components/schemas/KbRead.json"), ("https://xynolog.org/protocol/KbTarget.json", "specs/src/components/schemas/KbTarget.json"), ("https://xynolog.org/protocol/KnowledgeBase.json", "specs/src/components/schemas/KnowledgeBase.json"), ("https://xynolog.org/protocol/KnowledgeGraph.json", "specs/src/components/schemas/KnowledgeGraph.json"), ("https://xynolog.org/protocol/KnowledgeGraphViews.json", "specs/src/components/schemas/KnowledgeGraphViews.json"), ("https://xynolog.org/protocol/LimitRefusal.json", "specs/src/components/schemas/LimitRefusal.json"), ("https://xynolog.org/protocol/LinkingJobParams.json", "specs/src/components/schemas/LinkingJobParams.json"), ("https://xynolog.org/protocol/ListResourcesResponse.json", "specs/src/components/schemas/ListResourcesResponse.json"), ("https://xynolog.org/protocol/LocalEndpoint.json", "specs/src/components/schemas/LocalEndpoint.json"), ("https://xynolog.org/protocol/LogFormat.json", "specs/src/components/schemas/LogFormat.json"), ("https://xynolog.org/protocol/LogLevel.json", "specs/src/components/schemas/LogLevel.json"), ("https://xynolog.org/protocol/MarkArchiveCommand.json", "specs/src/components/schemas/MarkArchiveCommand.json"), ("https://xynolog.org/protocol/MarkCommitCommand.json", "specs/src/components/schemas/MarkCommitCommand.json"), ("https://xynolog.org/protocol/MarkCommitOk.json", "specs/src/components/schemas/MarkCommitOk.json"), ("https://xynolog.org/protocol/MarkCreateOk.json", "specs/src/components/schemas/MarkCreateOk.json"), ("https://xynolog.org/protocol/MarkCreateOkResponse.json", "specs/src/components/schemas/MarkCreateOkResponse.json"), ("https://xynolog.org/protocol/MarkCreateRequest.json", "specs/src/components/schemas/MarkCreateRequest.json"), ("https://xynolog.org/protocol/MarkDelegateTimeoutEvent.json", "specs/src/components/schemas/MarkDelegateTimeoutEvent.json"), ("https://xynolog.org/protocol/MarkDeleteCommand.json", "specs/src/components/schemas/MarkDeleteCommand.json"), ("https://xynolog.org/protocol/MarkDeleteOk.json", "specs/src/components/schemas/MarkDeleteOk.json"), ("https://xynolog.org/protocol/MarkJobCompleteCommand.json", "specs/src/components/schemas/MarkJobCompleteCommand.json"), ("https://xynolog.org/protocol/MarkJobCreateCommand.json", "specs/src/components/schemas/MarkJobCreateCommand.json"), ("https://xynolog.org/protocol/MarkJobDone.json", "specs/src/components/schemas/MarkJobDone.json"), ("https://xynolog.org/protocol/MarkJobFilter.json", "specs/src/components/schemas/MarkJobFilter.json"), ("https://xynolog.org/protocol/MarkJobParams.json", "specs/src/components/schemas/MarkJobParams.json"), ("https://xynolog.org/protocol/MarkJobQueuedEvent.json", "specs/src/components/schemas/MarkJobQueuedEvent.json"), ("https://xynolog.org/protocol/MarkJobResult.json", "specs/src/components/schemas/MarkJobResult.json"), ("https://xynolog.org/protocol/MarkRequestedEvent.json", "specs/src/components/schemas/MarkRequestedEvent.json"), ("https://xynolog.org/protocol/MarkSubmitEvent.json", "specs/src/components/schemas/MarkSubmitEvent.json"), ("https://xynolog.org/protocol/MarkUnarchiveCommand.json", "specs/src/components/schemas/MarkUnarchiveCommand.json"), ("https://xynolog.org/protocol/MarkUpdateBodyCommand.json", "specs/src/components/schemas/MarkUpdateBodyCommand.json"), ("https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json", "specs/src/components/schemas/MarkUpdateEntityTypesCommand.json"), ("https://xynolog.org/protocol/MatchResourcesRequest.json", "specs/src/components/schemas/MatchResourcesRequest.json"), ("https://xynolog.org/protocol/MatchResourcesResponse.json", "specs/src/components/schemas/MatchResourcesResponse.json"), ("https://xynolog.org/protocol/MatchResourcesResult.json", "specs/src/components/schemas/MatchResourcesResult.json"), ("https://xynolog.org/protocol/MatchSearchFailed.json", "specs/src/components/schemas/MatchSearchFailed.json"), ("https://xynolog.org/protocol/MatchSearchRequest.json", "specs/src/components/schemas/MatchSearchRequest.json"), ("https://xynolog.org/protocol/MatchSearchResult.json", "specs/src/components/schemas/MatchSearchResult.json"), ("https://xynolog.org/protocol/MediaTokenRequest.json", "specs/src/components/schemas/MediaTokenRequest.json"), ("https://xynolog.org/protocol/MediaTokenResponse.json", "specs/src/components/schemas/MediaTokenResponse.json"), ("https://xynolog.org/protocol/Motivation.json", "specs/src/components/schemas/Motivation.json"), ("https://xynolog.org/protocol/NewKnowledgeBase.json", "specs/src/components/schemas/NewKnowledgeBase.json"), ("https://xynolog.org/protocol/OcrConfidence.json", "specs/src/components/schemas/OcrConfidence.json"), ("https://xynolog.org/protocol/OneOrMoreAgents.json", "specs/src/components/schemas/OneOrMoreAgents.json"), ("https://xynolog.org/protocol/OneOrMoreStrings.json", "specs/src/components/schemas/OneOrMoreStrings.json"), ("https://xynolog.org/protocol/OneOrMoreUris.json", "specs/src/components/schemas/OneOrMoreUris.json"), ("https://xynolog.org/protocol/PdfClass.json", "specs/src/components/schemas/PdfClass.json"), ("https://xynolog.org/protocol/PdfTextItem.json", "specs/src/components/schemas/PdfTextItem.json"), ("https://xynolog.org/protocol/PersistedEventId.json", "specs/src/components/schemas/PersistedEventId.json"), ("https://xynolog.org/protocol/PrincipalProfileCommand.json", "specs/src/components/schemas/PrincipalProfileCommand.json"), ("https://xynolog.org/protocol/PrincipalProfiledPayload.json", "specs/src/components/schemas/PrincipalProfiledPayload.json"), ("https://xynolog.org/protocol/Profile.json", "specs/src/components/schemas/Profile.json"), ("https://xynolog.org/protocol/ProfilesProjection.json", "specs/src/components/schemas/ProfilesProjection.json"), ("https://xynolog.org/protocol/ProtectedResourceMetadata.json", "specs/src/components/schemas/ProtectedResourceMetadata.json"), ("https://xynolog.org/protocol/ReplyEventId.json", "specs/src/components/schemas/ReplyEventId.json"), ("https://xynolog.org/protocol/Representation.json", "specs/src/components/schemas/Representation.json"), ("https://xynolog.org/protocol/RepresentationAddedPayload.json", "specs/src/components/schemas/RepresentationAddedPayload.json"), ("https://xynolog.org/protocol/RepresentationRemovedPayload.json", "specs/src/components/schemas/RepresentationRemovedPayload.json"), ("https://xynolog.org/protocol/ResourceAnnotations.json", "specs/src/components/schemas/ResourceAnnotations.json"), ("https://xynolog.org/protocol/ResourceArchivedPayload.json", "specs/src/components/schemas/ResourceArchivedPayload.json"), ("https://xynolog.org/protocol/ResourceClonedPayload.json", "specs/src/components/schemas/ResourceClonedPayload.json"), ("https://xynolog.org/protocol/ResourceCreatedPayload.json", "specs/src/components/schemas/ResourceCreatedPayload.json"), ("https://xynolog.org/protocol/ResourceDescriptor.json", "specs/src/components/schemas/ResourceDescriptor.json"), ("https://xynolog.org/protocol/ResourceErrorEvent.json", "specs/src/components/schemas/ResourceErrorEvent.json"), ("https://xynolog.org/protocol/ResourceId.json", "specs/src/components/schemas/ResourceId.json"), ("https://xynolog.org/protocol/ResourceMovedPayload.json", "specs/src/components/schemas/ResourceMovedPayload.json"), ("https://xynolog.org/protocol/ResourceUnarchivedPayload.json", "specs/src/components/schemas/ResourceUnarchivedPayload.json"), ("https://xynolog.org/protocol/ResourceUpdatedPayload.json", "specs/src/components/schemas/ResourceUpdatedPayload.json"), ("https://xynolog.org/protocol/ResourceUpload.json", "specs/src/components/schemas/ResourceUpload.json"), ("https://xynolog.org/protocol/ResourceView.json", "specs/src/components/schemas/ResourceView.json"), ("https://xynolog.org/protocol/ScoredResource.json", "specs/src/components/schemas/ScoredResource.json"), ("https://xynolog.org/protocol/Selector.json", "specs/src/components/schemas/Selector.json"), ("https://xynolog.org/protocol/SemanticMatch.json", "specs/src/components/schemas/SemanticMatch.json"), ("https://xynolog.org/protocol/ServiceAddress.json", "specs/src/components/schemas/ServiceAddress.json"), ("https://xynolog.org/protocol/ServiceIdentity.json", "specs/src/components/schemas/ServiceIdentity.json"), ("https://xynolog.org/protocol/SessionJoinedEvent.json", "specs/src/components/schemas/SessionJoinedEvent.json"), ("https://xynolog.org/protocol/SessionLeftEvent.json", "specs/src/components/schemas/SessionLeftEvent.json"), ("https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json", "specs/src/components/schemas/SettingsHoverDelayChangedEvent.json"), ("https://xynolog.org/protocol/SettingsLocaleChangedEvent.json", "specs/src/components/schemas/SettingsLocaleChangedEvent.json"), ("https://xynolog.org/protocol/SettingsThemeChangedEvent.json", "specs/src/components/schemas/SettingsThemeChangedEvent.json"), ("https://xynolog.org/protocol/SmeltRebuildAnchorsCommand.json", "specs/src/components/schemas/SmeltRebuildAnchorsCommand.json"), ("https://xynolog.org/protocol/SmeltSettled.json", "specs/src/components/schemas/SmeltSettled.json"), ("https://xynolog.org/protocol/SpecificResource.json", "specs/src/components/schemas/SpecificResource.json"), ("https://xynolog.org/protocol/StatusResponse.json", "specs/src/components/schemas/StatusResponse.json"), ("https://xynolog.org/protocol/StorageUriEntry.json", "specs/src/components/schemas/StorageUriEntry.json"), ("https://xynolog.org/protocol/StoredEventResponse.json", "specs/src/components/schemas/StoredEventResponse.json"), ("https://xynolog.org/protocol/SupportedMediaType.json", "specs/src/components/schemas/SupportedMediaType.json"), ("https://xynolog.org/protocol/SvgSelector.json", "specs/src/components/schemas/SvgSelector.json"), ("https://xynolog.org/protocol/TagCategory.json", "specs/src/components/schemas/TagCategory.json"), ("https://xynolog.org/protocol/TagSchema.json", "specs/src/components/schemas/TagSchema.json"), ("https://xynolog.org/protocol/TagSchemaAddedPayload.json", "specs/src/components/schemas/TagSchemaAddedPayload.json"), ("https://xynolog.org/protocol/TagSchemasProjection.json", "specs/src/components/schemas/TagSchemasProjection.json"), ("https://xynolog.org/protocol/TaggingJobParams.json", "specs/src/components/schemas/TaggingJobParams.json"), ("https://xynolog.org/protocol/TextPositionSelector.json", "specs/src/components/schemas/TextPositionSelector.json"), ("https://xynolog.org/protocol/TextQuoteSelector.json", "specs/src/components/schemas/TextQuoteSelector.json"), ("https://xynolog.org/protocol/TextualBody.json", "specs/src/components/schemas/TextualBody.json"), ("https://xynolog.org/protocol/UnitCursor.json", "specs/src/components/schemas/UnitCursor.json"), ("https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json", "specs/src/components/schemas/UpdateAnnotationBodyRequest.json"), ("https://xynolog.org/protocol/UserId.json", "specs/src/components/schemas/UserId.json"), ("https://xynolog.org/protocol/UserResponse.json", "specs/src/components/schemas/UserResponse.json"), ("https://xynolog.org/protocol/WeaveApplied.json", "specs/src/components/schemas/WeaveApplied.json"), ("https://xynolog.org/protocol/WeaveRebuildCommand.json", "specs/src/components/schemas/WeaveRebuildCommand.json"), ("https://xynolog.org/protocol/YieldCloneCreateCommand.json", "specs/src/components/schemas/YieldCloneCreateCommand.json"), ("https://xynolog.org/protocol/YieldCloneCreated.json", "specs/src/components/schemas/YieldCloneCreated.json"), ("https://xynolog.org/protocol/YieldClonePersistCommand.json", "specs/src/components/schemas/YieldClonePersistCommand.json"), ("https://xynolog.org/protocol/YieldClonePersistOk.json", "specs/src/components/schemas/YieldClonePersistOk.json"), ("https://xynolog.org/protocol/YieldCloneResourceRequest.json", "specs/src/components/schemas/YieldCloneResourceRequest.json"), ("https://xynolog.org/protocol/YieldCloneTokenRequest.json", "specs/src/components/schemas/YieldCloneTokenRequest.json"), ("https://xynolog.org/protocol/YieldCreateCommand.json", "specs/src/components/schemas/YieldCreateCommand.json"), ("https://xynolog.org/protocol/YieldCreateOk.json", "specs/src/components/schemas/YieldCreateOk.json"), ("https://xynolog.org/protocol/YieldJobCompleteCommand.json", "specs/src/components/schemas/YieldJobCompleteCommand.json"), ("https://xynolog.org/protocol/YieldJobCreateCommand.json", "specs/src/components/schemas/YieldJobCreateCommand.json"), ("https://xynolog.org/protocol/YieldJobDone.json", "specs/src/components/schemas/YieldJobDone.json"), ("https://xynolog.org/protocol/YieldJobFilter.json", "specs/src/components/schemas/YieldJobFilter.json"), ("https://xynolog.org/protocol/YieldJobQueuedEvent.json", "specs/src/components/schemas/YieldJobQueuedEvent.json"), ("https://xynolog.org/protocol/YieldJobResult.json", "specs/src/components/schemas/YieldJobResult.json"), ("https://xynolog.org/protocol/YieldUpdateCommand.json", "specs/src/components/schemas/YieldUpdateCommand.json"), ("https://xynolog.org/protocol/YieldUpdateOk.json", "specs/src/components/schemas/YieldUpdateOk.json"), ("https://xynolog.org/protocol/YieldedResource.json", "specs/src/components/schemas/YieldedResource.json"), ("https://xynolog.org/protocol/ConformanceBusFetch.json", "specs/src/conformance/ConformanceBusFetch.json"), ("https://xynolog.org/protocol/ConformanceCase.json", "specs/src/conformance/ConformanceCase.json"), ("https://xynolog.org/protocol/ConformanceDriverLine.json", "specs/src/conformance/ConformanceDriverLine.json"), ("https://xynolog.org/protocol/ConformanceFailure.json", "specs/src/conformance/ConformanceFailure.json"), ("https://xynolog.org/protocol/ConformanceHeldJob.json", "specs/src/conformance/ConformanceHeldJob.json"), ("https://xynolog.org/protocol/ConformanceHttpFetch.json", "specs/src/conformance/ConformanceHttpFetch.json"), ("https://xynolog.org/protocol/ConformanceImplementations.json", "specs/src/conformance/ConformanceImplementations.json"), ("https://xynolog.org/protocol/ConformanceStep.json", "specs/src/conformance/ConformanceStep.json"), ("https://xynolog.org/protocol/AboutParams.json", "specs/src/control/AboutParams.json"), ("https://xynolog.org/protocol/AboutResult.json", "specs/src/control/AboutResult.json"), ("https://xynolog.org/protocol/ApiVersion.json", "specs/src/control/ApiVersion.json"), ("https://xynolog.org/protocol/AuthLoginParams.json", "specs/src/control/AuthLoginParams.json"), ("https://xynolog.org/protocol/AuthLoginResult.json", "specs/src/control/AuthLoginResult.json"), ("https://xynolog.org/protocol/AuthLogoutParams.json", "specs/src/control/AuthLogoutParams.json"), ("https://xynolog.org/protocol/AuthLogoutResult.json", "specs/src/control/AuthLogoutResult.json"), ("https://xynolog.org/protocol/Cancelled.json", "specs/src/control/Cancelled.json"), ("https://xynolog.org/protocol/CodespaceRoot.json", "specs/src/control/CodespaceRoot.json"), ("https://xynolog.org/protocol/ControlCli.json", "specs/src/control/ControlCli.json"), ("https://xynolog.org/protocol/ControlMethods.json", "specs/src/control/ControlMethods.json"), ("https://xynolog.org/protocol/ControlRequestCases.json", "specs/src/control/ControlRequestCases.json"), ("https://xynolog.org/protocol/ControlRpcCodes.json", "specs/src/control/ControlRpcCodes.json"), ("https://xynolog.org/protocol/ControlSender.json", "specs/src/control/ControlSender.json"), ("https://xynolog.org/protocol/ControlServiceGroups.json", "specs/src/control/ControlServiceGroups.json"), ("https://xynolog.org/protocol/ErrorData.json", "specs/src/control/ErrorData.json"), ("https://xynolog.org/protocol/FieldFault.json", "specs/src/control/FieldFault.json"), ("https://xynolog.org/protocol/IdentityUser.json", "specs/src/control/IdentityUser.json"), ("https://xynolog.org/protocol/IdentityUseraddParams.json", "specs/src/control/IdentityUseraddParams.json"), ("https://xynolog.org/protocol/IdentityUseraddResult.json", "specs/src/control/IdentityUseraddResult.json"), ("https://xynolog.org/protocol/IdentityUsersListParams.json", "specs/src/control/IdentityUsersListParams.json"), ("https://xynolog.org/protocol/IdentityUsersListResult.json", "specs/src/control/IdentityUsersListResult.json"), ("https://xynolog.org/protocol/KnowledgeBaseStatus.json", "specs/src/control/KnowledgeBaseStatus.json"), ("https://xynolog.org/protocol/LocalRoot.json", "specs/src/control/LocalRoot.json"), ("https://xynolog.org/protocol/LocalTarget.json", "specs/src/control/LocalTarget.json"), ("https://xynolog.org/protocol/LogRecord.json", "specs/src/control/LogRecord.json"), ("https://xynolog.org/protocol/LogsFollowParams.json", "specs/src/control/LogsFollowParams.json"), ("https://xynolog.org/protocol/LogsFollowResult.json", "specs/src/control/LogsFollowResult.json"), ("https://xynolog.org/protocol/OutputStream.json", "specs/src/control/OutputStream.json"), ("https://xynolog.org/protocol/Progress.json", "specs/src/control/Progress.json"), ("https://xynolog.org/protocol/RequestId.json", "specs/src/control/RequestId.json"), ("https://xynolog.org/protocol/Root.json", "specs/src/control/Root.json"), ("https://xynolog.org/protocol/RootsForgetParams.json", "specs/src/control/RootsForgetParams.json"), ("https://xynolog.org/protocol/RootsForgetResult.json", "specs/src/control/RootsForgetResult.json"), ("https://xynolog.org/protocol/RootsInitParams.json", "specs/src/control/RootsInitParams.json"), ("https://xynolog.org/protocol/RootsInitResult.json", "specs/src/control/RootsInitResult.json"), ("https://xynolog.org/protocol/RootsListParams.json", "specs/src/control/RootsListParams.json"), ("https://xynolog.org/protocol/RootsListResult.json", "specs/src/control/RootsListResult.json"), ("https://xynolog.org/protocol/RunInstance.json", "specs/src/control/RunInstance.json"), ("https://xynolog.org/protocol/RunService.json", "specs/src/control/RunService.json"), ("https://xynolog.org/protocol/Runtime.json", "specs/src/control/Runtime.json"), ("https://xynolog.org/protocol/RuntimeStartParams.json", "specs/src/control/RuntimeStartParams.json"), ("https://xynolog.org/protocol/RuntimeStartResult.json", "specs/src/control/RuntimeStartResult.json"), ("https://xynolog.org/protocol/RuntimeState.json", "specs/src/control/RuntimeState.json"), ("https://xynolog.org/protocol/RuntimeVerdict.json", "specs/src/control/RuntimeVerdict.json"), ("https://xynolog.org/protocol/RuntimesStatusParams.json", "specs/src/control/RuntimesStatusParams.json"), ("https://xynolog.org/protocol/RuntimesStatusResult.json", "specs/src/control/RuntimesStatusResult.json"), ("https://xynolog.org/protocol/ServiceGroup.json", "specs/src/control/ServiceGroup.json"), ("https://xynolog.org/protocol/ServiceHostParams.json", "specs/src/control/ServiceHostParams.json"), ("https://xynolog.org/protocol/ServiceHostResult.json", "specs/src/control/ServiceHostResult.json"), ("https://xynolog.org/protocol/ServiceOutput.json", "specs/src/control/ServiceOutput.json"), ("https://xynolog.org/protocol/ServiceRole.json", "specs/src/control/ServiceRole.json"), ("https://xynolog.org/protocol/ServiceRunParams.json", "specs/src/control/ServiceRunParams.json"), ("https://xynolog.org/protocol/ServiceRunResult.json", "specs/src/control/ServiceRunResult.json"), ("https://xynolog.org/protocol/ServiceSignalParams.json", "specs/src/control/ServiceSignalParams.json"), ("https://xynolog.org/protocol/ServiceSignalResult.json", "specs/src/control/ServiceSignalResult.json"), ("https://xynolog.org/protocol/ServiceStarted.json", "specs/src/control/ServiceStarted.json"), ("https://xynolog.org/protocol/ServiceStatus.json", "specs/src/control/ServiceStatus.json"), ("https://xynolog.org/protocol/Session.json", "specs/src/control/Session.json"), ("https://xynolog.org/protocol/Setting.json", "specs/src/control/Setting.json"), ("https://xynolog.org/protocol/SettingLine.json", "specs/src/control/SettingLine.json"), ("https://xynolog.org/protocol/SettingsGetParams.json", "specs/src/control/SettingsGetParams.json"), ("https://xynolog.org/protocol/SettingsListParams.json", "specs/src/control/SettingsListParams.json"), ("https://xynolog.org/protocol/SettingsListResult.json", "specs/src/control/SettingsListResult.json"), ("https://xynolog.org/protocol/SettingsPathParams.json", "specs/src/control/SettingsPathParams.json"), ("https://xynolog.org/protocol/SettingsPathResult.json", "specs/src/control/SettingsPathResult.json"), ("https://xynolog.org/protocol/SettingsSetParams.json", "specs/src/control/SettingsSetParams.json"), ("https://xynolog.org/protocol/SettingsUnsetParams.json", "specs/src/control/SettingsUnsetParams.json"), ("https://xynolog.org/protocol/StackStartParams.json", "specs/src/control/StackStartParams.json"), ("https://xynolog.org/protocol/StackStartResult.json", "specs/src/control/StackStartResult.json"), ("https://xynolog.org/protocol/StackStopParams.json", "specs/src/control/StackStopParams.json"), ("https://xynolog.org/protocol/StackStopResult.json", "specs/src/control/StackStopResult.json"), ("https://xynolog.org/protocol/StatusSnapshotParams.json", "specs/src/control/StatusSnapshotParams.json"), ("https://xynolog.org/protocol/StatusSnapshotResult.json", "specs/src/control/StatusSnapshotResult.json"), ("https://xynolog.org/protocol/Target.json", "specs/src/control/Target.json"), ("https://xynolog.org/protocol/UserAction.json", "specs/src/control/UserAction.json"), ("https://xynolog.org/protocol/WorkloadStatus.json", "specs/src/control/WorkloadStatus.json"), ("https://xynolog.org/protocol/DiscoveredKB.json", "specs/src/discovery/DiscoveredKB.json"), ("https://xynolog.org/protocol/DiscoveryDocument.json", "specs/src/discovery/DiscoveryDocument.json"), ("https://xynolog.org/protocol/KbPlacement.json", "specs/src/discovery/KbPlacement.json"), ("https://xynolog.org/protocol/DispatcherConfig.json", "specs/src/dispatcher/DispatcherConfig.json"), ("https://xynolog.org/protocol/DispatcherHealth.json", "specs/src/dispatcher/DispatcherHealth.json"), ("https://xynolog.org/protocol/DispatcherMessages.json", "specs/src/dispatcher/DispatcherMessages.json"), ("https://xynolog.org/protocol/EmbeddingConfig.json", "specs/src/embedding/EmbeddingConfig.json"), ("https://xynolog.org/protocol/EmbeddingRequests.json", "specs/src/embedding/EmbeddingRequests.json"), ("https://xynolog.org/protocol/OllamaEmbeddingConfig.json", "specs/src/embedding/OllamaEmbeddingConfig.json"), ("https://xynolog.org/protocol/VoyageEmbeddingConfig.json", "specs/src/embedding/VoyageEmbeddingConfig.json"), ("https://xynolog.org/protocol/ErrorsCodes.json", "specs/src/errors/ErrorsCodes.json"), ("https://xynolog.org/protocol/FollowerFollowCases.json", "specs/src/follower/FollowerFollowCases.json"), ("https://xynolog.org/protocol/FollowerFollowing.json", "specs/src/follower/FollowerFollowing.json"), ("https://xynolog.org/protocol/GatewayConfig.json", "specs/src/gateway/GatewayConfig.json"), ("https://xynolog.org/protocol/GatewayMediaToken.json", "specs/src/gateway/GatewayMediaToken.json"), ("https://xynolog.org/protocol/GatewayMessages.json", "specs/src/gateway/GatewayMessages.json"), ("https://xynolog.org/protocol/GatewayResponseHeaders.json", "specs/src/gateway/GatewayResponseHeaders.json"), ("https://xynolog.org/protocol/GraphCodecCases.json", "specs/src/graph/GraphCodecCases.json"), ("https://xynolog.org/protocol/GraphConfig.json", "specs/src/graph/GraphConfig.json"), ("https://xynolog.org/protocol/GraphDatabaseCases.json", "specs/src/graph/GraphDatabaseCases.json"), ("https://xynolog.org/protocol/GraphSchema.json", "specs/src/graph/GraphSchema.json"), ("https://xynolog.org/protocol/GraphStoreCases.json", "specs/src/graph/GraphStoreCases.json"), ("https://xynolog.org/protocol/JanusGraphConfig.json", "specs/src/graph/JanusGraphConfig.json"), ("https://xynolog.org/protocol/MemoryGraphConfig.json", "specs/src/graph/MemoryGraphConfig.json"), ("https://xynolog.org/protocol/Neo4jGraphConfig.json", "specs/src/graph/Neo4jGraphConfig.json"), ("https://xynolog.org/protocol/Neo4jUri.json", "specs/src/graph/Neo4jUri.json"), ("https://xynolog.org/protocol/IdentifiersKinds.json", "specs/src/identifiers/IdentifiersKinds.json"), ("https://xynolog.org/protocol/InferenceProviderKeys.json", "specs/src/inference/InferenceProviderKeys.json"), ("https://xynolog.org/protocol/JobsBudgets.json", "specs/src/jobs/JobsBudgets.json"), ("https://xynolog.org/protocol/JobsFilterCases.json", "specs/src/jobs/JobsFilterCases.json"), ("https://xynolog.org/protocol/JobsRetryCases.json", "specs/src/jobs/JobsRetryCases.json"), ("https://xynolog.org/protocol/JobsStorage.json", "specs/src/jobs/JobsStorage.json"), ("https://xynolog.org/protocol/JsonBinaryCases.json", "specs/src/json/JsonBinaryCases.json"), ("https://xynolog.org/protocol/JsonNumberCases.json", "specs/src/json/JsonNumberCases.json"), ("https://xynolog.org/protocol/KbIdentityCases.json", "specs/src/kb-identity/KbIdentityCases.json"), ("https://xynolog.org/protocol/ProjectConfig.json", "specs/src/kb-identity/ProjectConfig.json"), ("https://xynolog.org/protocol/LibrarianAnswerFormats.json", "specs/src/librarian/LibrarianAnswerFormats.json"), ("https://xynolog.org/protocol/LibrarianConfig.json", "specs/src/librarian/LibrarianConfig.json"), ("https://xynolog.org/protocol/LibrarianDeriveViewsCases.json", "specs/src/librarian/LibrarianDeriveViewsCases.json"), ("https://xynolog.org/protocol/LibrarianEngineConfig.json", "specs/src/librarian/LibrarianEngineConfig.json"), ("https://xynolog.org/protocol/LibrarianFollowed.json", "specs/src/librarian/LibrarianFollowed.json"), ("https://xynolog.org/protocol/LibrarianHealth.json", "specs/src/librarian/LibrarianHealth.json"), ("https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json", "specs/src/librarian/LibrarianKnowledgeGraphCases.json"), ("https://xynolog.org/protocol/LibrarianMessages.json", "specs/src/librarian/LibrarianMessages.json"), ("https://xynolog.org/protocol/LibrarianPromptCases.json", "specs/src/librarian/LibrarianPromptCases.json"), ("https://xynolog.org/protocol/LibrarianReplyCases.json", "specs/src/librarian/LibrarianReplyCases.json"), ("https://xynolog.org/protocol/LibrarianScoreCases.json", "specs/src/librarian/LibrarianScoreCases.json"), ("https://xynolog.org/protocol/LibrarianSearchCases.json", "specs/src/librarian/LibrarianSearchCases.json"), ("https://xynolog.org/protocol/LibrarianWindowCases.json", "specs/src/librarian/LibrarianWindowCases.json"), ("https://xynolog.org/protocol/LibrarianPromptScore.json", "specs/src/librarian/elements/LibrarianPromptScore.json"), ("https://xynolog.org/protocol/LibrarianPromptSuggestion.json", "specs/src/librarian/elements/LibrarianPromptSuggestion.json"), ("https://xynolog.org/protocol/LocalesRegistry.json", "specs/src/locales/LocalesRegistry.json"), ("https://xynolog.org/protocol/McpTools.json", "specs/src/mcp/McpTools.json"), ("https://xynolog.org/protocol/MediaTypesCases.json", "specs/src/media-types/MediaTypesCases.json"), ("https://xynolog.org/protocol/MediaTypesRegistry.json", "specs/src/media-types/MediaTypesRegistry.json"), ("https://xynolog.org/protocol/PrincipalsCases.json", "specs/src/principals/PrincipalsCases.json"), ("https://xynolog.org/protocol/PrincipalsKindCases.json", "specs/src/principals/PrincipalsKindCases.json"), ("https://xynolog.org/protocol/PrincipalsNamingCases.json", "specs/src/principals/PrincipalsNamingCases.json"), ("https://xynolog.org/protocol/PrincipalsRoles.json", "specs/src/principals/PrincipalsRoles.json"), ("https://xynolog.org/protocol/ResourcesReaderCases.json", "specs/src/resources/ResourcesReaderCases.json"), ("https://xynolog.org/protocol/RetryCases.json", "specs/src/retry/RetryCases.json"), ("https://xynolog.org/protocol/RetryRules.json", "specs/src/retry/RetryRules.json"), ("https://xynolog.org/protocol/SdkTelemetryTelemetry.json", "specs/src/sdk-telemetry/SdkTelemetryTelemetry.json"), ("https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json", "specs/src/service-environment/ServiceEnvironmentBootRefusals.json"), ("https://xynolog.org/protocol/ServiceEnvironmentVariables.json", "specs/src/service-environment/ServiceEnvironmentVariables.json"), ("https://xynolog.org/protocol/ServiceTelemetryLogLines.json", "specs/src/service-telemetry/ServiceTelemetryLogLines.json"), ("https://xynolog.org/protocol/ServiceTelemetryMessages.json", "specs/src/service-telemetry/ServiceTelemetryMessages.json"), ("https://xynolog.org/protocol/ServiceTelemetryTelemetry.json", "specs/src/service-telemetry/ServiceTelemetryTelemetry.json"), ("https://xynolog.org/protocol/ClientSecretForm.json", "specs/src/session/ClientSecretForm.json"), ("https://xynolog.org/protocol/OpenResource.json", "specs/src/session/OpenResource.json"), ("https://xynolog.org/protocol/SessionCacheCases.json", "specs/src/session/SessionCacheCases.json"), ("https://xynolog.org/protocol/SessionCases.json", "specs/src/session/SessionCases.json"), ("https://xynolog.org/protocol/SessionClientAssertionCases.json", "specs/src/session/SessionClientAssertionCases.json"), ("https://xynolog.org/protocol/SessionEndReason.json", "specs/src/session/SessionEndReason.json"), ("https://xynolog.org/protocol/SessionGatewayUrlCases.json", "specs/src/session/SessionGatewayUrlCases.json"), ("https://xynolog.org/protocol/SessionOauth.json", "specs/src/session/SessionOauth.json"), ("https://xynolog.org/protocol/SessionOpenResourceCases.json", "specs/src/session/SessionOpenResourceCases.json"), ("https://xynolog.org/protocol/SessionPersistedCases.json", "specs/src/session/SessionPersistedCases.json"), ("https://xynolog.org/protocol/SessionRegistryCases.json", "specs/src/session/SessionRegistryCases.json"), ("https://xynolog.org/protocol/SessionRegistryErrorsCases.json", "specs/src/session/SessionRegistryErrorsCases.json"), ("https://xynolog.org/protocol/SessionStored.json", "specs/src/session/SessionStored.json"), ("https://xynolog.org/protocol/StoredSession.json", "specs/src/session/StoredSession.json"), ("https://xynolog.org/protocol/SignIn.json", "specs/src/sign-in-store/SignIn.json"), ("https://xynolog.org/protocol/SignInStoreCases.json", "specs/src/sign-in-store/SignInStoreCases.json"), ("https://xynolog.org/protocol/SignInStoreNames.json", "specs/src/sign-in-store/SignInStoreNames.json"), ("https://xynolog.org/protocol/SignInStoreOwnerOnly.json", "specs/src/sign-in-store/SignInStoreOwnerOnly.json"), ("https://xynolog.org/protocol/System.json", "specs/src/sign-in-store/System.json"), ("https://xynolog.org/protocol/SmelterApplied.json", "specs/src/smelter/SmelterApplied.json"), ("https://xynolog.org/protocol/SmelterChunking.json", "specs/src/smelter/SmelterChunking.json"), ("https://xynolog.org/protocol/SmelterConfig.json", "specs/src/smelter/SmelterConfig.json"), ("https://xynolog.org/protocol/SmelterExtractionCases.json", "specs/src/smelter/SmelterExtractionCases.json"), ("https://xynolog.org/protocol/SmelterHealth.json", "specs/src/smelter/SmelterHealth.json"), ("https://xynolog.org/protocol/SmelterMessages.json", "specs/src/smelter/SmelterMessages.json"), ("https://xynolog.org/protocol/SmelterReconcileCases.json", "specs/src/smelter/SmelterReconcileCases.json"), ("https://xynolog.org/protocol/SmelterReconcileSummary.json", "specs/src/smelter/SmelterReconcileSummary.json"), ("https://xynolog.org/protocol/Browser.json", "specs/src/stack/Browser.json"), ("https://xynolog.org/protocol/HostPort.json", "specs/src/stack/HostPort.json"), ("https://xynolog.org/protocol/Image.json", "specs/src/stack/Image.json"), ("https://xynolog.org/protocol/Inference.json", "specs/src/stack/Inference.json"), ("https://xynolog.org/protocol/Issuer.json", "specs/src/stack/Issuer.json"), ("https://xynolog.org/protocol/KnowledgeIndex.json", "specs/src/stack/KnowledgeIndex.json"), ("https://xynolog.org/protocol/Metadata.json", "specs/src/stack/Metadata.json"), ("https://xynolog.org/protocol/Provider.json", "specs/src/stack/Provider.json"), ("https://xynolog.org/protocol/Resources.json", "specs/src/stack/Resources.json"), ("https://xynolog.org/protocol/Runner.json", "specs/src/stack/Runner.json"), ("https://xynolog.org/protocol/SecretRef.json", "specs/src/stack/SecretRef.json"), ("https://xynolog.org/protocol/StackApiVersion.json", "specs/src/stack/StackApiVersion.json"), ("https://xynolog.org/protocol/StackCases.json", "specs/src/stack/StackCases.json"), ("https://xynolog.org/protocol/StackKnowledgeBase.json", "specs/src/stack/StackKnowledgeBase.json"), ("https://xynolog.org/protocol/VectorStore.json", "specs/src/stack/VectorStore.json"), ("https://xynolog.org/protocol/WorkerPool.json", "specs/src/stack/WorkerPool.json"), ("https://xynolog.org/protocol/TextChunkCases.json", "specs/src/text/TextChunkCases.json"), ("https://xynolog.org/protocol/TextDecodeCases.json", "specs/src/text/TextDecodeCases.json"), ("https://xynolog.org/protocol/TextEncodingCases.json", "specs/src/text/TextEncodingCases.json"), ("https://xynolog.org/protocol/TextOffsetCases.json", "specs/src/text/TextOffsetCases.json"), ("https://xynolog.org/protocol/MemoryVectorsConfig.json", "specs/src/vectors/MemoryVectorsConfig.json"), ("https://xynolog.org/protocol/QdrantVectorsConfig.json", "specs/src/vectors/QdrantVectorsConfig.json"), ("https://xynolog.org/protocol/VectorsConfig.json", "specs/src/vectors/VectorsConfig.json"), ("https://xynolog.org/protocol/VectorsPayloadCases.json", "specs/src/vectors/VectorsPayloadCases.json"), ("https://xynolog.org/protocol/VectorsStoreCases.json", "specs/src/vectors/VectorsStoreCases.json"), ("https://xynolog.org/protocol/VectorsTokenCases.json", "specs/src/vectors/VectorsTokenCases.json"), ("https://xynolog.org/protocol/WeaverConfig.json", "specs/src/weaver/WeaverConfig.json"), ("https://xynolog.org/protocol/WeaverFoldCases.json", "specs/src/weaver/WeaverFoldCases.json"), ("https://xynolog.org/protocol/WeaverFolded.json", "specs/src/weaver/WeaverFolded.json"), ("https://xynolog.org/protocol/WeaverHealth.json", "specs/src/weaver/WeaverHealth.json"), ("https://xynolog.org/protocol/WeaverMessages.json", "specs/src/weaver/WeaverMessages.json"), ("https://xynolog.org/protocol/WorkerActiveJob.json", "specs/src/worker/WorkerActiveJob.json"), ("https://xynolog.org/protocol/WorkerAnswerFormats.json", "specs/src/worker/WorkerAnswerFormats.json"), ("https://xynolog.org/protocol/WorkerChunkPlanCases.json", "specs/src/worker/WorkerChunkPlanCases.json"), ("https://xynolog.org/protocol/WorkerCitationCases.json", "specs/src/worker/WorkerCitationCases.json"), ("https://xynolog.org/protocol/WorkerConfig.json", "specs/src/worker/WorkerConfig.json"), ("https://xynolog.org/protocol/WorkerEngineConfig.json", "specs/src/worker/WorkerEngineConfig.json"), ("https://xynolog.org/protocol/WorkerEngineHealth.json", "specs/src/worker/WorkerEngineHealth.json"), ("https://xynolog.org/protocol/WorkerFailureClassCases.json", "specs/src/worker/WorkerFailureClassCases.json"), ("https://xynolog.org/protocol/WorkerHealth.json", "specs/src/worker/WorkerHealth.json"), ("https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json", "specs/src/worker/WorkerKnowledgeBaseConfig.json"), ("https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json", "specs/src/worker/WorkerKnowledgeBaseHealth.json"), ("https://xynolog.org/protocol/WorkerMessages.json", "specs/src/worker/WorkerMessages.json"), ("https://xynolog.org/protocol/WorkerParserCases.json", "specs/src/worker/WorkerParserCases.json"), ("https://xynolog.org/protocol/WorkerPromptCases.json", "specs/src/worker/WorkerPromptCases.json")]

-- | The schema whose \$id is schemaId, of the tree laid at root, as its JSON. Protocol states no schema of any other \$id than schemaIds names.
schema :: FilePath -> Text -> IO Value
schema root schemaId = maybe (ioError (userError ("no schema's $id is " ++ show schemaId))) (load root) (Map.lookup schemaId schemaFiles)

-- | The OpenAPI document specs\/src\/openapi.json, bundled as one file, specs\/openapi.json, of the tree laid at root, as its JSON.
openapi :: FilePath -> IO Value
openapi root = load root "specs/openapi.json"

-- | The OpenAPI document specs\/src\/archivist\/openapi.json, bundled as one file, specs\/archivist.openapi.json, of the tree laid at root, as its JSON.
archivistOpenapi :: FilePath -> IO Value
archivistOpenapi root = load root "specs/archivist.openapi.json"

-- | A case of a suite of the conformance corpus: its name, and its JSON.
data CorpusCase = CorpusCase
  { corpusCaseName :: Text,
    corpusCaseJson :: Value
  }
  deriving (Eq, Show)

-- | Every case of the corpus's sdk suite, of the tree laid at root: its layers' in their order, each layer's by name.
sdkSuite :: FilePath -> IO [CorpusCase]
sdkSuite root = sequence [CorpusCase "attach-gate" <$> load root "conformance/sdk/wire/attach-gate.json", CorpusCase "chunked-stream" <$> load root "conformance/sdk/wire/chunked-stream.json", CorpusCase "content-read" <$> load root "conformance/sdk/wire/content-read.json", CorpusCase "content-upload" <$> load root "conformance/sdk/wire/content-upload.json", CorpusCase "dedup-window" <$> load root "conformance/sdk/wire/dedup-window.json", CorpusCase "emit-answer-lost" <$> load root "conformance/sdk/wire/emit-answer-lost.json", CorpusCase "emit-budget-renewed" <$> load root "conformance/sdk/wire/emit-budget-renewed.json", CorpusCase "emit-budget-spent" <$> load root "conformance/sdk/wire/emit-budget-spent.json", CorpusCase "emit-counted" <$> load root "conformance/sdk/wire/emit-counted.json", CorpusCase "emit-credential-limit-renewed" <$> load root "conformance/sdk/wire/emit-credential-limit-renewed.json", CorpusCase "emit-credential-refused-twice" <$> load root "conformance/sdk/wire/emit-credential-refused-twice.json", CorpusCase "emit-credential-renewed" <$> load root "conformance/sdk/wire/emit-credential-renewed.json", CorpusCase "emit-keyed" <$> load root "conformance/sdk/wire/emit-keyed.json", CorpusCase "emit-rate-limited" <$> load root "conformance/sdk/wire/emit-rate-limited.json", CorpusCase "emit-refused" <$> load root "conformance/sdk/wire/emit-refused.json", CorpusCase "emit-trace-dropped" <$> load root "conformance/sdk/wire/emit-trace-dropped.json", CorpusCase "emit-uncounted" <$> load root "conformance/sdk/wire/emit-uncounted.json", CorpusCase "failure-codes" <$> load root "conformance/sdk/wire/failure-codes.json", CorpusCase "frame-trace" <$> load root "conformance/sdk/wire/frame-trace.json", CorpusCase "frame-trace-dropped" <$> load root "conformance/sdk/wire/frame-trace-dropped.json", CorpusCase "gateway-operations" <$> load root "conformance/sdk/wire/gateway-operations.json", CorpusCase "job-cancel-outcomes" <$> load root "conformance/sdk/wire/job-cancel-outcomes.json", CorpusCase "job-create" <$> load root "conformance/sdk/wire/job-create.json", CorpusCase "number-written" <$> load root "conformance/sdk/wire/number-written.json", CorpusCase "outage" <$> load root "conformance/sdk/wire/outage.json", CorpusCase "overlap-dedup" <$> load root "conformance/sdk/wire/overlap-dedup.json", CorpusCase "passing-across-drop" <$> load root "conformance/sdk/wire/passing-across-drop.json", CorpusCase "passing-across-handoff" <$> load root "conformance/sdk/wire/passing-across-handoff.json", CorpusCase "pending-replies" <$> load root "conformance/sdk/wire/pending-replies.json", CorpusCase "read-unanswered" <$> load root "conformance/sdk/wire/read-unanswered.json", CorpusCase "request-abandoned" <$> load root "conformance/sdk/wire/request-abandoned.json", CorpusCase "request-abandoned-waiting" <$> load root "conformance/sdk/wire/request-abandoned-waiting.json", CorpusCase "request-closed" <$> load root "conformance/sdk/wire/request-closed.json", CorpusCase "request-credential-limit-refused-twice" <$> load root "conformance/sdk/wire/request-credential-limit-refused-twice.json", CorpusCase "request-credential-renewed" <$> load root "conformance/sdk/wire/request-credential-renewed.json", CorpusCase "request-reply" <$> load root "conformance/sdk/wire/request-reply.json", CorpusCase "request-timeout" <$> load root "conformance/sdk/wire/request-timeout.json", CorpusCase "request-unanswerable" <$> load root "conformance/sdk/wire/request-unanswerable.json", CorpusCase "request-unsubscribed" <$> load root "conformance/sdk/wire/request-unsubscribed.json", CorpusCase "resumption" <$> load root "conformance/sdk/wire/resumption.json", CorpusCase "stream-credential-limit-renewed" <$> load root "conformance/sdk/wire/stream-credential-limit-renewed.json", CorpusCase "stream-credential-renewed" <$> load root "conformance/sdk/wire/stream-credential-renewed.json", CorpusCase "stream-rate-limited" <$> load root "conformance/sdk/wire/stream-rate-limited.json", CorpusCase "subscribe-matrix" <$> load root "conformance/sdk/wire/subscribe-matrix.json", CorpusCase "telemetry" <$> load root "conformance/sdk/wire/telemetry.json", CorpusCase "unauthenticated" <$> load root "conformance/sdk/wire/unauthenticated.json", CorpusCase "unreachable" <$> load root "conformance/sdk/wire/unreachable.json", CorpusCase "upload-answer-lost" <$> load root "conformance/sdk/wire/upload-answer-lost.json", CorpusCase "upload-cancelled" <$> load root "conformance/sdk/wire/upload-cancelled.json", CorpusCase "upload-credential-renewed" <$> load root "conformance/sdk/wire/upload-credential-renewed.json", CorpusCase "upload-held-resized" <$> load root "conformance/sdk/wire/upload-held-resized.json", CorpusCase "upload-keyed" <$> load root "conformance/sdk/wire/upload-keyed.json", CorpusCase "upload-progress" <$> load root "conformance/sdk/wire/upload-progress.json", CorpusCase "upload-unanswered" <$> load root "conformance/sdk/wire/upload-unanswered.json", CorpusCase "upload-unsized-progress" <$> load root "conformance/sdk/wire/upload-unsized-progress.json", CorpusCase "upload-unsized-unanswered" <$> load root "conformance/sdk/wire/upload-unsized-unanswered.json", CorpusCase "body-updated-appends" <$> load root "conformance/sdk/live/body-updated-appends.json", CorpusCase "closed-read" <$> load root "conformance/sdk/live/closed-read.json", CorpusCase "closed-while-fetching" <$> load root "conformance/sdk/live/closed-while-fetching.json", CorpusCase "coalescing" <$> load root "conformance/sdk/live/coalescing.json", CorpusCase "concurrent-observations" <$> load root "conformance/sdk/live/concurrent-observations.json", CorpusCase "disposal" <$> load root "conformance/sdk/live/disposal.json", CorpusCase "failed-is-a-state" <$> load root "conformance/sdk/live/failed-is-a-state.json", CorpusCase "first-observation" <$> load root "conformance/sdk/live/first-observation.json", CorpusCase "first-open" <$> load root "conformance/sdk/live/first-open.json", CorpusCase "fresh" <$> load root "conformance/sdk/live/fresh.json", CorpusCase "generation-retried" <$> load root "conformance/sdk/live/generation-retried.json", CorpusCase "invalidate-empty-key" <$> load root "conformance/sdk/live/invalidate-empty-key.json", CorpusCase "invalidate-while-fetching" <$> load root "conformance/sdk/live/invalidate-while-fetching.json", CorpusCase "invalidation" <$> load root "conformance/sdk/live/invalidation.json", CorpusCase "job-across-drop" <$> load root "conformance/sdk/live/job-across-drop.json", CorpusCase "job-cancelled" <$> load root "conformance/sdk/live/job-cancelled.json", CorpusCase "job-created" <$> load root "conformance/sdk/live/job-created.json", CorpusCase "job-failed" <$> load root "conformance/sdk/live/job-failed.json", CorpusCase "job-failed-unheard" <$> load root "conformance/sdk/live/job-failed-unheard.json", CorpusCase "job-refused-completion" <$> load root "conformance/sdk/live/job-refused-completion.json", CorpusCase "job-refused-progress" <$> load root "conformance/sdk/live/job-refused-progress.json", CorpusCase "job-stalled" <$> load root "conformance/sdk/live/job-stalled.json", CorpusCase "keys-are-independent" <$> load root "conformance/sdk/live/keys-are-independent.json", CorpusCase "missed-while-down" <$> load root "conformance/sdk/live/missed-while-down.json", CorpusCase "patch-while-fetching" <$> load root "conformance/sdk/live/patch-while-fetching.json", CorpusCase "reconnect" <$> load root "conformance/sdk/live/reconnect.json", CorpusCase "refresh-failure-keeps-value" <$> load root "conformance/sdk/live/refresh-failure-keeps-value.json", CorpusCase "rehydration" <$> load root "conformance/sdk/live/rehydration.json", CorpusCase "removed" <$> load root "conformance/sdk/live/removed.json", CorpusCase "retry-once" <$> load root "conformance/sdk/live/retry-once.json", CorpusCase "scope-by-observation" <$> load root "conformance/sdk/live/scope-by-observation.json", CorpusCase "second-observation" <$> load root "conformance/sdk/live/second-observation.json", CorpusCase "write-while-fetching" <$> load root "conformance/sdk/live/write-while-fetching.json"]

-- | Every case of the corpus's worker suite, of the tree laid at root: its layers' in their order, each layer's by name.
workerSuite :: FilePath -> IO [CorpusCase]
workerSuite root = sequence [CorpusCase "anchored-job" <$> load root "conformance/worker/cases/anchored-job.json", CorpusCase "announcement-while-held" <$> load root "conformance/worker/cases/announcement-while-held.json", CorpusCase "cancel" <$> load root "conformance/worker/cases/cancel.json", CorpusCase "checkpoint-read" <$> load root "conformance/worker/cases/checkpoint-read.json", CorpusCase "claim-on-announcement" <$> load root "conformance/worker/cases/claim-on-announcement.json", CorpusCase "claim-on-refused-announcement" <$> load root "conformance/worker/cases/claim-on-refused-announcement.json", CorpusCase "claim-on-reopen" <$> load root "conformance/worker/cases/claim-on-reopen.json", CorpusCase "claim-on-start" <$> load root "conformance/worker/cases/claim-on-start.json", CorpusCase "claim-timeout" <$> load root "conformance/worker/cases/claim-timeout.json", CorpusCase "commit-ack-lost" <$> load root "conformance/worker/cases/commit-ack-lost.json", CorpusCase "commit-acknowledged" <$> load root "conformance/worker/cases/commit-acknowledged.json", CorpusCase "commit-empty" <$> load root "conformance/worker/cases/commit-empty.json", CorpusCase "commit-probe-refused" <$> load root "conformance/worker/cases/commit-probe-refused.json", CorpusCase "commit-probe-unreachable" <$> load root "conformance/worker/cases/commit-probe-unreachable.json", CorpusCase "commit-refused" <$> load root "conformance/worker/cases/commit-refused.json", CorpusCase "fail-final" <$> load root "conformance/worker/cases/fail-final.json", CorpusCase "fail-will-retry" <$> load root "conformance/worker/cases/fail-will-retry.json", CorpusCase "handover" <$> load root "conformance/worker/cases/handover.json", CorpusCase "job-trace" <$> load root "conformance/worker/cases/job-trace.json", CorpusCase "job-trace-dropped" <$> load root "conformance/worker/cases/job-trace-dropped.json", CorpusCase "job-trace-elsewhere" <$> load root "conformance/worker/cases/job-trace-elsewhere.json", CorpusCase "job-trace-traceless" <$> load root "conformance/worker/cases/job-trace-traceless.json", CorpusCase "job-trace-untraced" <$> load root "conformance/worker/cases/job-trace-untraced.json", CorpusCase "lifecycle" <$> load root "conformance/worker/cases/lifecycle.json", CorpusCase "malformed-params" <$> load root "conformance/worker/cases/malformed-params.json", CorpusCase "malformed-reply" <$> load root "conformance/worker/cases/malformed-reply.json", CorpusCase "none-pending" <$> load root "conformance/worker/cases/none-pending.json", CorpusCase "one-claim-in-flight" <$> load root "conformance/worker/cases/one-claim-in-flight.json", CorpusCase "refusal" <$> load root "conformance/worker/cases/refusal.json", CorpusCase "stall" <$> load root "conformance/worker/cases/stall.json", CorpusCase "stop-while-held" <$> load root "conformance/worker/cases/stop-while-held.json", CorpusCase "vitals" <$> load root "conformance/worker/cases/vitals.json"]
