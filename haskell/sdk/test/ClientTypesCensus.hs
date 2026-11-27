{-# LANGUAGE OverloadedStrings #-}

-- | Delivered, generic and written by hand, held to its schema in
-- protocol/specs/src/client/types: a field its constructor gains or loses is
-- one the pattern below does not fit, and the names it gives are held to the
-- schema's members, so a member either side gains or loses fails.
module ClientTypesCensus (clientTypesCensus) where

import Control.Monad (unless)
import Data.Aeson (Value (..), eitherDecodeStrict')
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.List (sort)
import Data.Text (Text)
import System.FilePath ((</>))
import Xynolog.Bus qualified as Bus

-- | The schema's name for each field of a Delivered, in its constructor's order.
members :: Bus.Delivered () -> [Text]
members (Bus.Delivered _payload _correlationId _scope _userId _trace) = ["payload", "correlationId", "scope", "userId", "trace"]

clientTypesCensus :: FilePath -> IO ()
clientTypesCensus root = do
  schema <- Bytes.readFile (root </> "protocol/specs/src/client/types/Delivered.json") >>= either (ioError . userError) pure . eitherDecodeStrict'
  properties <- case schema of
    Object fields | Just (Object held) <- KM.lookup "properties" fields -> pure (map Key.toText (KM.keys held))
    _ -> ioError (userError "Delivered's schema states no members")
  let written = members (Bus.Delivered () Nothing Nothing Nothing Nothing)
  unless (sort written == sort properties) $
    ioError (userError ("Delivered holds " ++ show written ++ ", and the schema states " ++ show properties))
