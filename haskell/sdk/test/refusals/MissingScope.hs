{-# LANGUAGE GADTs #-}

module MissingScope where

import Data.Text (Text)
import Xynolog.Channels

accept :: ScopeArg scope -> Channel scope payload -> Text
accept _ = channelName

value :: Text
value = accept NoScope MarkAdded
