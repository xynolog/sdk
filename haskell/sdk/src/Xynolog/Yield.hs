-- | Uploads of resources, of their anchored texts, of messages and of the texts
-- a model is given, turns of a conversation, cloning, and typed delegated
-- generation and reading of texts.
module Xynolog.Yield (YieldNamespace, YieldNamespaceResource, YieldNamespaceRepresentation, YieldNamespaceAnchoredText, YieldNamespaceMessage, YieldNamespaceTurn, YieldNamespaceGivenText, YieldNamespaceDelegate, YieldNamespaceDelegateAnchoredText, YieldNamespaceCloneToken, YieldNamespaceFromToken, YieldNamespaceCreateFromToken, YieldNamespaceClone, resource, representation, anchoredText, message, turn, givenText, delegate, delegateAnchoredText, cloneToken, fromToken, createFromToken, clone) where

import Xynolog.Internal.Generated.Namespaces (YieldNamespaceAnchoredText, YieldNamespaceClone, YieldNamespaceCloneToken, YieldNamespaceCreateFromToken, YieldNamespaceDelegate, YieldNamespaceDelegateAnchoredText, YieldNamespaceFromToken, YieldNamespaceGivenText, YieldNamespaceMessage, YieldNamespaceRepresentation, YieldNamespaceResource, YieldNamespaceTurn)
import Xynolog.Internal.Yield
