{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

-- | A type the Required table holds a value of to a shape, as every SDK holds
-- a value it reads: a type generated from a component schema, an id among
-- them, is that schema (codegen/lib/haskell_sdk writes its instance); a list
-- is an array of its item's shape; and a text, a boolean, an integer or a
-- number is only that kind. A type that is no shape of the protocol has no
-- instance.
module Xynolog.Internal.Held (Held (..), HeldAs (..)) where

import Data.Kind (Constraint, Type)
import Data.Proxy (Proxy (..))
import Data.Scientific (Scientific)
import Data.Text (Text)

-- | What a value of a 'Held' type is held to: the component schema it names,
-- an array of what its items are held to, or only the kind it names.
data HeldAs = Component Text | ArrayOf HeldAs | OfKind Text

type Held :: Type -> Constraint
class Held value where
  heldAs :: Proxy value -> HeldAs

instance (Held value) => Held [value] where heldAs _ = ArrayOf (heldAs (Proxy :: Proxy value))

instance Held Text where heldAs _ = OfKind "string"

instance Held Bool where heldAs _ = OfKind "boolean"

instance Held Int where heldAs _ = OfKind "integer"

instance Held Integer where heldAs _ = OfKind "integer"

instance Held Double where heldAs _ = OfKind "number"

instance Held Scientific where heldAs _ = OfKind "number"
