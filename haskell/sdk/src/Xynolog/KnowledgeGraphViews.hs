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
-- to the citing resource and @cites@ to the main resource, so 'graphViewsCitedBy'
-- resolves through that pair, one entry per citing resource. Siblings are the
-- annotations on the main resource but the focal one; a citing annotation
-- lives on another resource, so it never is one. Connections are the edges out
-- of the main resource; derivation is structural (endpoints), never a match on
-- the free-form edge type.
module Xynolog.KnowledgeGraphViews
  ( GraphViews (..),
    GraphConnection (..),
    GraphCiter (..),
    deriveViews,
  )
where

import Data.Aeson (ToJSON (..), object, (.=))
import Data.Containers.ListUtils (nubOrd)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Set qualified as Set
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.AnnotationId (AnnotationId, annotationIdValue)
import Xynolog.Internal.Generated.Models.GraphAnnotationNode (GraphAnnotationNode (..))
import Xynolog.Internal.Generated.Models.GraphResourceNode (GraphResourceNode (..))
import Xynolog.Internal.Generated.Models.KnowledgeGraph (KnowledgeGraph (..), KnowledgeGraphEdgesItem (..), KnowledgeGraphNodesItem (..))
import Xynolog.Internal.Generated.Models.ResourceId (ResourceId, resourceIdValue)

data GraphViews = GraphViews
  { graphViewsConnections :: [GraphConnection],
    graphViewsCitedBy :: [GraphCiter],
    graphViewsCitedByCount :: Int,
    graphViewsSiblingEntityTypes :: [Text]
  }
  deriving (Eq, Show)

instance ToJSON GraphViews where
  toJSON views =
    object
      [ "connections" .= graphViewsConnections views,
        "citedBy" .= graphViewsCitedBy views,
        "citedByCount" .= graphViewsCitedByCount views,
        "siblingEntityTypes" .= graphViewsSiblingEntityTypes views
      ]

-- | An edge out of the main resource that is no citation. An edge names its
-- ends as text, of either kind of node, so its target is text.
data GraphConnection = GraphConnection
  { graphConnectionResourceId :: Text,
    graphConnectionResourceName :: Text,
    graphConnectionEntityTypes :: [Text],
    graphConnectionBidirectional :: Bool
  }
  deriving (Eq, Show)

instance ToJSON GraphConnection where
  toJSON connection =
    object
      [ "resourceId" .= graphConnectionResourceId connection,
        "resourceName" .= graphConnectionResourceName connection,
        "entityTypes" .= graphConnectionEntityTypes connection,
        "bidirectional" .= graphConnectionBidirectional connection
      ]

-- | A resource that cites the main resource.
data GraphCiter = GraphCiter
  { graphCiterResourceId :: Text,
    graphCiterResourceName :: Text
  }
  deriving (Eq, Show)

instance ToJSON GraphCiter where
  toJSON citer =
    object
      [ "resourceId" .= graphCiterResourceId citer,
        "resourceName" .= graphCiterResourceName citer
      ]

-- | The views of the main resource, for the focal annotation where there is one.
deriveViews :: KnowledgeGraph -> ResourceId -> Maybe AnnotationId -> GraphViews
deriveViews graph mainResource focalAnnotation =
  GraphViews
    { graphViewsConnections = reverse connections,
      graphViewsCitedBy = reverse citedBy,
      graphViewsCitedByCount = length citedBy,
      graphViewsSiblingEntityTypes = nubOrd siblingEntityTypes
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
    (connections, citedBy, _) = foldl' readEdge ([], [], Set.empty) (knowledgeGraphEdges graph)
    readEdge (found, citers, seen) edge = case citingResource edge of
      Just citer
        | Set.member citer seen -> (found, citers, seen)
        | otherwise -> (found, GraphCiter citer (nameOf citer) : citers, Set.insert citer seen)
      Nothing
        | knowledgeGraphEdgesItemSource edge == mainId -> (connectionOf edge : found, citers, seen)
        | otherwise -> (found, citers, seen)
    citingResource edge
      | knowledgeGraphEdgesItemType edge == "cites" && knowledgeGraphEdgesItemTarget edge == mainId = Map.lookup (knowledgeGraphEdgesItemSource edge) annotationOf
      | otherwise = Nothing
    connectionOf edge =
      let target = knowledgeGraphEdgesItemTarget edge
       in GraphConnection target (nameOf target) (maybe [] nodeEntityTypes (Map.lookup target nodeById)) (fromMaybe False (knowledgeGraphEdgesItemBidirectional edge))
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
