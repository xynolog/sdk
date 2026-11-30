module PersisterValue where

import Data.Aeson (Value, parseJSON)
import Data.Text (Text)
import qualified Xynolog.Cache as Cache
import qualified Xynolog.StoragePersister as Stored

persister :: Stored.StoragePersister -> IO (Cache.CachePersister Text Value)
persister config = Stored.newStoragePersister config (\key _ -> parseJSON key)
