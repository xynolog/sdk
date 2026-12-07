{-# LANGUAGE OverloadedStrings #-}

-- | Protocol's printed tree, as "Xynolog.ProtocolData" reads it: a file of
-- the tree laid at a root, read as it is printed, as a value of its type; and
-- what a table's reader holds a row to that its model holds no value of. A
-- file the tree does not have, or one that is not of its type, fails the
-- read, naming the file.
module Xynolog.Internal.PrintedTree (load, constant, statedConstant, onlyMembers) where

import Control.Monad (unless)
import Data.Aeson (FromJSON, Object, Value, eitherDecodeStrict', (.:))
import Data.Aeson.Key (Key)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (Parser)
import Data.ByteString qualified as Bytes
import System.FilePath ((</>))

-- | The file at @path@ of the tree laid at @root@, as a value of its type.
load :: (FromJSON value) => FilePath -> FilePath -> IO value
load root path = Bytes.readFile (root </> path) >>= either (\problem -> ioError (userError (path ++ ": " ++ problem))) pure . eitherDecodeStrict'

-- | The member @key@, which the row requires, is @value@.
constant :: Object -> Key -> Value -> Parser ()
constant fields key value = do
  stated <- fields .: key
  unless (stated == value) (fail (Key.toString key ++ " is " ++ show stated ++ ", not " ++ show value))

-- | Whether the row states the member @key@, which it may leave out, and which
-- is @value@ where it is stated.
statedConstant :: Object -> Key -> Value -> Parser Bool
statedConstant fields key value = case KM.lookup key fields of
  Nothing -> pure False
  Just stated
    | stated == value -> pure True
    | otherwise -> fail (Key.toString key ++ " is " ++ show stated ++ ", not " ++ show value)

-- | The row states no member but @keys@.
onlyMembers :: [Key] -> Object -> Parser ()
onlyMembers keys fields = case filter (`notElem` keys) (KM.keys fields) of
  [] -> pure ()
  unknown -> fail ("states " ++ show (map Key.toString unknown) ++ ", which its model does not")
