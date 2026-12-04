-- | The SDK's one writer of JSON text, of what it sends on the wire, keeps in
-- storage, logs, and what a conformance driver answers with; and its one
-- reader of JSON text, of what it receives and what it keeps.
module Xynolog.WireJson (wireJson, readJson) where

import Data.Aeson (ToJSON (..), Value (..))
import Data.Aeson.Encoding qualified as Encoding
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString.Builder qualified as Builder
import Data.ByteString.Lazy qualified as Lazy
import Data.Foldable (toList)
import Data.Text (Text)
import Data.Text qualified as Text
import Xynolog.Internal.Codec (numberText, pastDoubles)
import Xynolog.Internal.ReadJson (readJson)

-- | The JSON text a value is written as: each number as ECMA-262's
-- Number::toString writes the double nearest it (RFC 8785, section
-- 3.2.2.3), so @3@, not @3.0@, @1e-7@, not @1.0e-7@, and
-- @9007199254740993@, which a value carried without being read holds
-- exactly, as @9007199254740992@; everything else as aeson writes it. A
-- number beyond the greatest double, as @1e400@, has an infinite double
-- nearest it, which has no JSON text: a value holding one is refused, its
-- 'Left' naming the number, as a NaN or an infinity is (protocol#155).
wireJson :: (ToJSON value) => value -> Either Text Lazy.ByteString
wireJson = fmap Encoding.encodingToLazyByteString . wireEncoding . toJSON

wireEncoding :: Value -> Either Text Encoding.Encoding
wireEncoding (Number number)
  | pastDoubles number = Left (Text.pack (numberText number ++ " is no JSON number"))
  | otherwise = Right (Encoding.unsafeToEncoding (Builder.string7 (numberText number)))
wireEncoding (Object members) = Encoding.pairs . mconcat <$> traverse (\(name, member) -> Encoding.pair name <$> wireEncoding member) (KM.toList members)
wireEncoding (Array items) = Encoding.list id <$> traverse wireEncoding (toList items)
wireEncoding value = Right (toEncoding value)
