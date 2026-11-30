module IncompleteCacheState where

import Xynolog.Types (CacheState (..))

value :: CacheState Int -> Maybe Int
value CacheStatePending = Nothing
value (CacheStateReady answer) = Just answer
