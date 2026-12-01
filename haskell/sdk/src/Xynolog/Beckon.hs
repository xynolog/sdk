module Xynolog.Beckon (BeckonNamespace, BeckonNamespaceAttention, BeckonNamespaceClick, BeckonNamespaceOpenResource, BeckonNamespaceSparkleAll, BeckonNamespaceHover, BeckonNamespaceSparkle, newBeckon, attention, click, openResource, sparkleAll, hover, sparkle) where

import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.EventBus (EventBus)
import Xynolog.Internal.Generated.Namespaces (BeckonNamespaceAttention, BeckonNamespaceClick, BeckonNamespaceHover, BeckonNamespaceOpenResource, BeckonNamespaceSparkle, BeckonNamespaceSparkleAll)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Types

data BeckonNamespace = BeckonNamespace Bus.Bus EventBus

newBeckon :: Bus.Bus -> EventBus -> BeckonNamespace
newBeckon = BeckonNamespace

attention :: BeckonNamespace -> BeckonNamespaceAttention
attention (BeckonNamespace wire _) resource annotation = Bus.emit wire BeckonFocus (BeckonFocusEvent annotation resource) NoScope Nothing

click :: BeckonNamespace -> BeckonNamespaceClick
click (BeckonNamespace wire _) annotation = Bus.emit wire BrowseClick (BrowseClickEvent {browseClickEventAnchorRect = Nothing, browseClickEventAnnotationId = annotation}) NoScope Nothing

openResource :: BeckonNamespace -> BeckonNamespaceOpenResource
openResource (BeckonNamespace wire _) resource = Bus.emit wire BrowseResourceOpen (BrowseResourceOpenEvent resource) NoScope Nothing

sparkleAll :: BeckonNamespace -> BeckonNamespaceSparkleAll
sparkleAll (BeckonNamespace wire _) annotation = Bus.emit wire BeckonSparkle (BeckonSparkleEvent annotation) NoScope Nothing

hover :: BeckonNamespace -> BeckonNamespaceHover
hover (BeckonNamespace _ bus) annotation = Local.signal bus BeckonHover (BeckonHoverEvent annotation) NoScope

sparkle :: BeckonNamespace -> BeckonNamespaceSparkle
sparkle (BeckonNamespace _ bus) annotation = Local.signal bus BeckonSparkle (BeckonSparkleEvent annotation) NoScope
