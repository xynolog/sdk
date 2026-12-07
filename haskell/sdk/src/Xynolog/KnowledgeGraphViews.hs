{-# LANGUAGE OverloadedStrings #-}

-- | The flat views of a knowledge graph's main resource, derived from the
-- graph rather than kept as separately built intermediates: what the main
-- resource is connected to, what cites it, and the entity types of the
-- annotations on it. Protocol's librarian/derive-views-cases.json holds it to
-- the derivation the Librarian runs. It only transforms a graph the Librarian
-- has already built.
--
-- Reports the graph as-is: a citer with no node is kept, named by its id. A
-- citation is its linking annotation: an annotation node with @annotation-of@
-- to the citing resource and @cites@ to the main resource, so
-- 'knowledgeGraphViewsCitedBy' resolves through that pair, one entry per
-- citing resource. Siblings are the annotations on the main resource but the
-- focal one; a citing annotation lives on another resource, so it never is
-- one. Connections are the edges out of the main resource; derivation is
-- structural (endpoints), never a match on the free-form edge type.
module Xynolog.KnowledgeGraphViews
  ( deriveViews,
  )
where

import Data.Containers.ListUtils (nubOrd)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Set qualified as Set
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.AnnotationId (AnnotationId, annotationIdValue)
import Xynolog.Internal.Generated.Models.GraphAnnotationNode (GraphAnnotationNode (..))
import Xynolog.Internal.Generated.Models.GraphCiter (GraphCiter (..))
import Xynolog.Internal.Generated.Models.GraphConnection (GraphConnection (..))
import Xynolog.Internal.Generated.Models.GraphResourceNode (GraphResourceNode (..))
import Xynolog.Internal.Generated.Models.KnowledgeGraph (KnowledgeGraph (..), KnowledgeGraphEdgesItem (..), KnowledgeGraphNodesItem (..))
import Xynolog.Internal.Generated.Models.KnowledgeGraphViews (KnowledgeGraphViews (..))
import Xynolog.Internal.Generated.Models.ResourceId (ResourceId, mkResourceId, resourceIdValue)

-- | The views of the main resource, for the focal annotation where there is
-- one, or why a citer or a connection's target is no 'ResourceId'.
deriveViews :: KnowledgeGraph -> ResourceId -> Maybe AnnotationId -> Either String KnowledgeGraphViews
deriveViews graph mainResource focalAnnotation = do
  connections <- traverse connectionOf (reverse connectionEdges)
  citedBy <- traverse citerOf (reverse citers)
  pure
    KnowledgeGraphViews
      { knowledgeGraphViewsConnections = connections,
        knowledgeGraphViewsCitedBy = citedBy,
        knowledgeGraphViewsCitedByCount = toInteger (length citedBy),
        knowledgeGraphViewsSiblingEntityTypes = nubOrd siblingEntityTypes
      }
  where
    mainId = resourceIdValue mainResource
    nodeById = Map.fromList [(nodeId node, node) | node <- knowledgeGraphNodes graph]
    -- Both derivations resolve through this, which is what keeps them
    -- structural: a peer connection whose type happens to be named "cites"
    -- has no annotation-of entry.
    annotationOf =
      Map.fromList
        [ (knowledgeGraphEdgesItemSource edge, knowledgeGraphEdgesItemTarget edge)
        | edge <- knowledgeGraphEdges graph,
          knowledgeGraphEdgesItemType edge == "annotation-of"
        ]
    (connectionEdges, citers, _) = foldl' readEdge ([], [], Set.empty) (knowledgeGraphEdges graph)
    readEdge (found, citing, seen) edge = case citingResource edge of
      Just citer
        | Set.member citer seen -> (found, citing, seen)
        | otherwise -> (found, citer : citing, Set.insert citer seen)
      Nothing
        | knowledgeGraphEdgesItemSource edge == mainId -> (edge : found, citing, seen)
        | otherwise -> (found, citing, seen)
    citingResource edge
      | knowledgeGraphEdgesItemType edge == "cites" && knowledgeGraphEdgesItemTarget edge == mainId = Map.lookup (knowledgeGraphEdgesItemSource edge) annotationOf
      | otherwise = Nothing
    citerOf citer = GraphCiter <$> mkResourceId citer <*> pure (nameOf citer)
    connectionOf edge =
      let target = knowledgeGraphEdgesItemTarget edge
       in GraphConnection
            <$> mkResourceId target
            <*> pure (nameOf target)
            <*> pure (maybe [] nodeEntityTypes (Map.lookup target nodeById))
            <*> pure (fromMaybe False (knowledgeGraphEdgesItemBidirectional edge))
    nameOf key = maybe key nodeLabel (Map.lookup key nodeById)
    siblingEntityTypes =
      concat
        [ fromMaybe [] (graphAnnotationNodeEntityTypes node)
        | KnowledgeGraphNodesItemGraphAnnotationNode node <- knowledgeGraphNodes graph,
          Just (graphAnnotationNodeId node) /= focalAnnotation,
          Map.lookup (annotationIdValue (graphAnnotationNodeId node)) annotationOf == Just mainId
        ]

nodeId :: KnowledgeGraphNodesItem -> Text
nodeId (KnowledgeGraphNodesItemGraphResourceNode node) = resourceIdValue (graphResourceNodeId node)
nodeId (KnowledgeGraphNodesItemGraphAnnotationNode node) = annotationIdValue (graphAnnotationNodeId node)

nodeLabel :: KnowledgeGraphNodesItem -> Text
nodeLabel (KnowledgeGraphNodesItemGraphResourceNode node) = graphResourceNodeLabel node
nodeLabel (KnowledgeGraphNodesItemGraphAnnotationNode node) = graphAnnotationNodeLabel node

nodeEntityTypes :: KnowledgeGraphNodesItem -> [Text]
nodeEntityTypes (KnowledgeGraphNodesItemGraphResourceNode node) = fromMaybe [] (graphResourceNodeEntityTypes node)
nodeEntityTypes (KnowledgeGraphNodesItemGraphAnnotationNode node) = fromMaybe [] (graphAnnotationNodeEntityTypes node)
