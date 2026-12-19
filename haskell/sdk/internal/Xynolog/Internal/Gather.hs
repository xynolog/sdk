module Xynolog.Internal.Gather (GatherNamespace, newGather, annotation, resource, referencedBy, controls, dispose) where

import Data.Maybe (fromMaybe)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Internal.Cache qualified as Cache
import Xynolog.Internal.Generated.CacheRefresh qualified as Fact
import Xynolog.Internal.Generated.Namespaces (GatherNamespaceAnnotation, GatherNamespaceReferencedBy, GatherNamespaceResource)
import Xynolog.Internal.Generated.OptionDefaults qualified as Option
import Xynolog.Internal.Queries (cacheOptions, oneReport)
import Xynolog.Internal.Refresh qualified as Refresh
import Xynolog.Transport qualified as Transport
import Xynolog.Types

data GatherNamespace = GatherNamespace Bus.Bus (Cache.Cache GatherReferencedByRequest Fact.ReferencedByValue)

newGather :: Bus.Bus -> Transport.Transport -> Bus.BusOptions -> IO GatherNamespace
newGather wire carrier clock =
  GatherNamespace wire
    <$> Cache.newCache
      (\page -> gatherReferencedByResultResponse <$> Bus.request wire GatherReferencedByRequestedOperation page Nothing)
      (cacheOptions clock (Transport.subscribeToResource carrier . gatherReferencedByRequestResourceId))

annotation :: GatherNamespace -> GatherNamespaceAnnotation
annotation (GatherNamespace wire _) identity mark options =
  oneReport $
    Bus.request wire GatherRequestedOperation (GatherAnnotationRequest {gatherAnnotationRequestAnnotationId = mark, gatherAnnotationRequestOptions = options, gatherAnnotationRequestResourceId = identity}) Nothing

resource :: GatherNamespace -> GatherNamespaceResource
resource (GatherNamespace wire _) identity options =
  gatherResourceCompleteResponse
    <$> Bus.request wire GatherResourceRequestedOperation (GatherResourceRequest {gatherResourceRequestOptions = selected, gatherResourceRequestResourceId = identity}) Nothing
  where
    chosen = fromMaybe (GatherResourceOptions {gatherResourceOptionsDepth = Nothing, gatherResourceOptionsExcludeEntityTypes = Nothing, gatherResourceOptionsIncludeContent = Nothing, gatherResourceOptionsIncludeSummary = Nothing, gatherResourceOptionsMaxResources = Nothing}) options
    selected =
      GatherResourceRequestOptions {gatherResourceRequestOptionsDepth = (fromMaybe Option.gatherResourceDepth (gatherResourceOptionsDepth chosen)), gatherResourceRequestOptionsExcludeEntityTypes = (case gatherResourceOptionsExcludeEntityTypes chosen of Just [] -> Nothing; other -> other), gatherResourceRequestOptionsIncludeContent = (fromMaybe Option.gatherResourceIncludeContent (gatherResourceOptionsIncludeContent chosen)), gatherResourceRequestOptionsIncludeSummary = (fromMaybe Option.gatherResourceIncludeSummary (gatherResourceOptionsIncludeSummary chosen)), gatherResourceRequestOptionsMaxResources = (fromMaybe Option.gatherResourceMaxResources (gatherResourceOptionsMaxResources chosen))}

referencedBy :: GatherNamespace -> GatherNamespaceReferencedBy
referencedBy (GatherNamespace _ cache) identity filters =
  Cache.query
    cache
    (GatherReferencedByRequest {gatherReferencedByRequestLimit = (filters >>= referencedByFiltersLimit), gatherReferencedByRequestMotivation = (filters >>= referencedByFiltersMotivation), gatherReferencedByRequestOffset = (filters >>= referencedByFiltersOffset), gatherReferencedByRequestResourceId = identity})

controls :: GatherNamespace -> [(Fact.Query, Refresh.Acts)]
controls (GatherNamespace _ cache) =
  [ ( Fact.ReferencedBy,
      Refresh.Acts
        (Refresh.cacheTargets cache (\info page -> Refresh.subjectResource info == Just (gatherReferencedByRequestResourceId page)))
        Nothing
        Nothing
    )
  ]

dispose :: GatherNamespace -> IO ()
dispose (GatherNamespace _ cache) = Cache.dispose cache
