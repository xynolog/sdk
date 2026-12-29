-- Generated from protocol/specs/src/client/surface.json; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
module Xynolog.Internal.Generated.NamespaceMethods (frameAddEntityType, frameAddEntityTypes, frameAddTagSchema, browseResource, browseResources, browseAnnotations, browseAnnotation, browseConversations, browseConversation, browseConversationRun, browseEntityTypes, browseTagSchemas, browseEngines, browseProfiles, browseEvents, browseResourceContent, browseResourceGraph, browseResourceAnchoredText, browseResourceRepresentation, browseResourceRepresentationStream, browseResourceEvents, browseAnnotationHistory, browseFiles, browseKb, browseClick, browseOpenResource, browseResourceViewed, markAnnotation, markDelete, markArchive, markUnarchive, markUpdateEntityTypes, markNameConversation, markDelegate, markRequest, markSubmit, markReportDeleteError, bindBody, bindInitiate, bindReportBodyError, gatherAnnotation, gatherResource, gatherReferencedBy, matchSearch, matchRequestSearch, matchResources, yieldResource, yieldRepresentation, yieldAnchoredText, yieldMessage, yieldTurn, yieldGivenText, yieldDelegate, yieldDelegateAnchoredText, yieldCloneToken, yieldFromToken, yieldCreateFromToken, yieldClone, beckonAttention, beckonClick, beckonOpenResource, beckonSparkleAll, beckonHover, beckonSparkle, jobAnnounce, jobStatus, jobList, jobCreate, jobTake, jobComplete, jobRelease, jobCancel, jobWorkers, jobClaim, conversationStartRun, conversationCallTools, conversationReturnTool, conversationEndRun, authMe, authMediaUrl, authProtectedResourceMetadata, systemHealthCheck, systemStatus) where

import Xynolog.Auth qualified as Auth
import Xynolog.Beckon qualified as Beckon
import Xynolog.Bind qualified as Bind
import Xynolog.Browse qualified as Browse
import Xynolog.Conversation qualified as Conversation
import Xynolog.Frame qualified as Frame
import Xynolog.Gather qualified as Gather
import Xynolog.Job qualified as Job
import Xynolog.Mark qualified as Mark
import Xynolog.Match qualified as Match
import Xynolog.System qualified as System
import Xynolog.Yield qualified as Yield

frameAddEntityType :: Frame.FrameNamespace -> Frame.FrameNamespaceAddEntityType
frameAddEntityType = Frame.addEntityType

frameAddEntityTypes :: Frame.FrameNamespace -> Frame.FrameNamespaceAddEntityTypes
frameAddEntityTypes = Frame.addEntityTypes

frameAddTagSchema :: Frame.FrameNamespace -> Frame.FrameNamespaceAddTagSchema
frameAddTagSchema = Frame.addTagSchema

browseResource :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResource
browseResource = Browse.resource

browseResources :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResources
browseResources = Browse.resources

browseAnnotations :: Browse.BrowseNamespace -> Browse.BrowseNamespaceAnnotations
browseAnnotations = Browse.annotations

browseAnnotation :: Browse.BrowseNamespace -> Browse.BrowseNamespaceAnnotation
browseAnnotation = Browse.annotation

browseConversations :: Browse.BrowseNamespace -> Browse.BrowseNamespaceConversations
browseConversations = Browse.conversations

browseConversation :: Browse.BrowseNamespace -> Browse.BrowseNamespaceConversation
browseConversation = Browse.conversation

browseConversationRun :: Browse.BrowseNamespace -> Browse.BrowseNamespaceConversationRun
browseConversationRun = Browse.conversationRun

browseEntityTypes :: Browse.BrowseNamespace -> Browse.BrowseNamespaceEntityTypes
browseEntityTypes = Browse.entityTypes

browseTagSchemas :: Browse.BrowseNamespace -> Browse.BrowseNamespaceTagSchemas
browseTagSchemas = Browse.tagSchemas

browseEngines :: Browse.BrowseNamespace -> Browse.BrowseNamespaceEngines
browseEngines = Browse.engines

browseProfiles :: Browse.BrowseNamespace -> Browse.BrowseNamespaceProfiles
browseProfiles = Browse.profiles

browseEvents :: Browse.BrowseNamespace -> Browse.BrowseNamespaceEvents
browseEvents = Browse.events

browseResourceContent :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResourceContent
browseResourceContent = Browse.resourceContent

browseResourceGraph :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResourceGraph
browseResourceGraph = Browse.resourceGraph

browseResourceAnchoredText :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResourceAnchoredText
browseResourceAnchoredText = Browse.resourceAnchoredText

browseResourceRepresentation :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResourceRepresentation
browseResourceRepresentation = Browse.resourceRepresentation

browseResourceRepresentationStream :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResourceRepresentationStream result
browseResourceRepresentationStream = Browse.resourceRepresentationStream

browseResourceEvents :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResourceEvents
browseResourceEvents = Browse.resourceEvents

browseAnnotationHistory :: Browse.BrowseNamespace -> Browse.BrowseNamespaceAnnotationHistory
browseAnnotationHistory = Browse.annotationHistory

browseFiles :: Browse.BrowseNamespace -> Browse.BrowseNamespaceFiles
browseFiles = Browse.files

browseKb :: Browse.BrowseNamespace -> Browse.BrowseNamespaceKb
browseKb = Browse.kb

browseClick :: Browse.BrowseNamespace -> Browse.BrowseNamespaceClick
browseClick = Browse.click

browseOpenResource :: Browse.BrowseNamespace -> Browse.BrowseNamespaceOpenResource
browseOpenResource = Browse.openResource

browseResourceViewed :: Browse.BrowseNamespace -> Browse.BrowseNamespaceResourceViewed
browseResourceViewed = Browse.resourceViewed

markAnnotation :: Mark.MarkNamespace -> Mark.MarkNamespaceAnnotation
markAnnotation = Mark.annotation

markDelete :: Mark.MarkNamespace -> Mark.MarkNamespaceDelete
markDelete = Mark.delete

markArchive :: Mark.MarkNamespace -> Mark.MarkNamespaceArchive
markArchive = Mark.archive

markUnarchive :: Mark.MarkNamespace -> Mark.MarkNamespaceUnarchive
markUnarchive = Mark.unarchive

markUpdateEntityTypes :: Mark.MarkNamespace -> Mark.MarkNamespaceUpdateEntityTypes
markUpdateEntityTypes = Mark.updateEntityTypes

markNameConversation :: Mark.MarkNamespace -> Mark.MarkNamespaceNameConversation
markNameConversation = Mark.nameConversation

markDelegate :: Mark.MarkNamespace -> Mark.MarkNamespaceDelegate
markDelegate = Mark.delegate

markRequest :: Mark.MarkNamespace -> Mark.MarkNamespaceRequest
markRequest = Mark.request

markSubmit :: Mark.MarkNamespace -> Mark.MarkNamespaceSubmit
markSubmit = Mark.submit

markReportDeleteError :: Mark.MarkNamespace -> Mark.MarkNamespaceReportDeleteError
markReportDeleteError = Mark.reportDeleteError

bindBody :: Bind.BindNamespace -> Bind.BindNamespaceBody
bindBody = Bind.body

bindInitiate :: Bind.BindNamespace -> Bind.BindNamespaceInitiate
bindInitiate = Bind.initiate

bindReportBodyError :: Bind.BindNamespace -> Bind.BindNamespaceReportBodyError
bindReportBodyError = Bind.reportBodyError

gatherAnnotation :: Gather.GatherNamespace -> Gather.GatherNamespaceAnnotation
gatherAnnotation = Gather.annotation

gatherResource :: Gather.GatherNamespace -> Gather.GatherNamespaceResource
gatherResource = Gather.resource

gatherReferencedBy :: Gather.GatherNamespace -> Gather.GatherNamespaceReferencedBy
gatherReferencedBy = Gather.referencedBy

matchSearch :: Match.MatchNamespace -> Match.MatchNamespaceSearch
matchSearch = Match.search

matchRequestSearch :: Match.MatchNamespace -> Match.MatchNamespaceRequestSearch
matchRequestSearch = Match.requestSearch

matchResources :: Match.MatchNamespace -> Match.MatchNamespaceResources
matchResources = Match.resources

yieldResource :: Yield.YieldNamespace -> Yield.YieldNamespaceResource
yieldResource = Yield.resource

yieldRepresentation :: Yield.YieldNamespace -> Yield.YieldNamespaceRepresentation
yieldRepresentation = Yield.representation

yieldAnchoredText :: Yield.YieldNamespace -> Yield.YieldNamespaceAnchoredText
yieldAnchoredText = Yield.anchoredText

yieldMessage :: Yield.YieldNamespace -> Yield.YieldNamespaceMessage
yieldMessage = Yield.message

yieldTurn :: Yield.YieldNamespace -> Yield.YieldNamespaceTurn
yieldTurn = Yield.turn

yieldGivenText :: Yield.YieldNamespace -> Yield.YieldNamespaceGivenText
yieldGivenText = Yield.givenText

yieldDelegate :: Yield.YieldNamespace -> Yield.YieldNamespaceDelegate
yieldDelegate = Yield.delegate

yieldDelegateAnchoredText :: Yield.YieldNamespace -> Yield.YieldNamespaceDelegateAnchoredText
yieldDelegateAnchoredText = Yield.delegateAnchoredText

yieldCloneToken :: Yield.YieldNamespace -> Yield.YieldNamespaceCloneToken
yieldCloneToken = Yield.cloneToken

yieldFromToken :: Yield.YieldNamespace -> Yield.YieldNamespaceFromToken
yieldFromToken = Yield.fromToken

yieldCreateFromToken :: Yield.YieldNamespace -> Yield.YieldNamespaceCreateFromToken
yieldCreateFromToken = Yield.createFromToken

yieldClone :: Yield.YieldNamespace -> Yield.YieldNamespaceClone
yieldClone = Yield.clone

beckonAttention :: Beckon.BeckonNamespace -> Beckon.BeckonNamespaceAttention
beckonAttention = Beckon.attention

beckonClick :: Beckon.BeckonNamespace -> Beckon.BeckonNamespaceClick
beckonClick = Beckon.click

beckonOpenResource :: Beckon.BeckonNamespace -> Beckon.BeckonNamespaceOpenResource
beckonOpenResource = Beckon.openResource

beckonSparkleAll :: Beckon.BeckonNamespace -> Beckon.BeckonNamespaceSparkleAll
beckonSparkleAll = Beckon.sparkleAll

beckonHover :: Beckon.BeckonNamespace -> Beckon.BeckonNamespaceHover
beckonHover = Beckon.hover

beckonSparkle :: Beckon.BeckonNamespace -> Beckon.BeckonNamespaceSparkle
beckonSparkle = Beckon.sparkle

jobAnnounce :: Job.JobNamespace -> Job.JobNamespaceAnnounce result
jobAnnounce = Job.announce

jobStatus :: Job.JobNamespace -> Job.JobNamespaceStatus
jobStatus = Job.status

jobList :: Job.JobNamespace -> Job.JobNamespaceList
jobList = Job.list

jobCreate :: Job.JobNamespace -> Job.JobNamespaceCreate
jobCreate = Job.create

jobTake :: Job.JobNamespace -> Job.JobNamespaceTake
jobTake = Job.take

jobComplete :: Job.JobNamespace -> Job.JobNamespaceComplete
jobComplete = Job.complete

jobRelease :: Job.JobNamespace -> Job.JobNamespaceRelease
jobRelease = Job.release

jobCancel :: Job.JobNamespace -> Job.JobNamespaceCancel
jobCancel = Job.cancel

jobWorkers :: Job.JobNamespace -> Job.JobNamespaceWorkers
jobWorkers = Job.workers

jobClaim :: Job.JobNamespace -> Job.JobNamespaceClaim
jobClaim = Job.claim

conversationStartRun :: Conversation.ConversationNamespace -> Conversation.ConversationNamespaceStartRun
conversationStartRun = Conversation.startRun

conversationCallTools :: Conversation.ConversationNamespace -> Conversation.ConversationNamespaceCallTools
conversationCallTools = Conversation.callTools

conversationReturnTool :: Conversation.ConversationNamespace -> Conversation.ConversationNamespaceReturnTool
conversationReturnTool = Conversation.returnTool

conversationEndRun :: Conversation.ConversationNamespace -> Conversation.ConversationNamespaceEndRun
conversationEndRun = Conversation.endRun

authMe :: Auth.AuthNamespace -> Auth.AuthNamespaceMe
authMe = Auth.me

authMediaUrl :: Auth.AuthNamespace -> Auth.AuthNamespaceMediaUrl
authMediaUrl = Auth.mediaUrl

authProtectedResourceMetadata :: Auth.AuthNamespace -> Auth.AuthNamespaceProtectedResourceMetadata
authProtectedResourceMetadata = Auth.protectedResourceMetadata

systemHealthCheck :: System.SystemNamespace -> System.SystemNamespaceHealthCheck
systemHealthCheck = System.healthCheck

systemStatus :: System.SystemNamespace -> System.SystemNamespaceStatus
systemStatus = System.status
