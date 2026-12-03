module Xynolog.Bus
  ( Bus,
    BusOptions (..),
    newBus,
    emit,
    answer,
    frames,
    request,
    Delivered (..),
    FrameRefusal (..),
    Heard (..),
    Carried (..),
    Fault (..),
    FrameRefusalReason (..),
    heard,
    replyChannelsFor,
    unsubscribed,
    persistedEventTypes,
  )
where

import Xynolog.Internal.Bus
import Xynolog.Types (FrameRefusalReason (..))
