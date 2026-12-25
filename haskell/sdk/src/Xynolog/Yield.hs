-- | Uploads of resources, of messages and of the texts a model is given,
-- turns of a conversation, cloning, and typed delegated generation.
module Xynolog.Yield (YieldNamespace, YieldNamespaceResource, YieldNamespaceRepresentation, YieldNamespaceMessage, YieldNamespaceTurn, YieldNamespaceGivenText, YieldNamespaceDelegate, YieldNamespaceCloneToken, YieldNamespaceFromToken, YieldNamespaceCreateFromToken, YieldNamespaceClone, resource, representation, message, turn, givenText, delegate, cloneToken, fromToken, createFromToken, clone) where

import Xynolog.Internal.Generated.Namespaces (YieldNamespaceClone, YieldNamespaceCloneToken, YieldNamespaceCreateFromToken, YieldNamespaceDelegate, YieldNamespaceFromToken, YieldNamespaceGivenText, YieldNamespaceMessage, YieldNamespaceRepresentation, YieldNamespaceResource, YieldNamespaceTurn)
import Xynolog.Internal.Yield
