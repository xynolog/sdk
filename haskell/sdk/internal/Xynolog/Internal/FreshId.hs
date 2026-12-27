-- | An id made for something that outlives every client, or is a client's from
-- before it sends: a random UUID.
module Xynolog.Internal.FreshId (freshId) where

import Crypto.Random (getRandomBytes)
import Data.Bits (shiftL, (.&.), (.|.))
import Data.ByteString (ByteString)
import Data.ByteString qualified as Bytes
import Data.Text (Text)
import Data.UUID.Types qualified as UUID
import Data.Word (Word32)

freshId :: IO Text
freshId = UUID.toText <$> (UUID.fromWords <$> word <*> (versioned <$> word) <*> (varied <$> word) <*> word)
  where
    word :: IO Word32
    word = Bytes.foldl' (\high byte -> shiftL high 8 .|. fromIntegral byte) 0 <$> (getRandomBytes 4 :: IO ByteString)
    -- RFC 9562 marks a random UUID so: its version, 4, and its variant.
    versioned value = value .&. 0xffff0fff .|. 0x00004000
    varied value = value .&. 0x3fffffff .|. 0x80000000
