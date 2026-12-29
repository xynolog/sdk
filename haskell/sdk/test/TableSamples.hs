{-# LANGUAGE OverloadedStrings #-}

-- | Values the Required table admits, sampled from its shapes: the fixtures the
-- cases decode, and what the round trips write back. A sample is chosen among
-- candidates by the walker every reader holds a value to.
module TableSamples
  ( schemaShapes,
    channelShape,
    flat,
    shapeMembers,
    requiredNames,
    admitsNull,
    memberNames,
    sample,
    sampleNamed,
    variant,
  )
where

import Control.Monad (foldM)
import Data.Aeson (Value (..), eitherDecodeStrict', parseJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (parseEither)
import Data.Char (chr, ord)
import Data.Foldable (toList)
import Data.List (nub)
import Data.Map.Strict qualified as Map
import Data.Maybe (isNothing)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding (encodeUtf8)
import Data.Vector qualified as V
import Xynolog.Internal.Generated.Required (shapesJSON)
import Xynolog.Internal.Required qualified as Required

table :: Value
table = either (error . ("invalid generated required-shape table: " ++)) id (eitherDecodeStrict' (encodeUtf8 shapesJSON))

at :: Key.Key -> Value -> Value
at key (Object fields) = maybe Null id (KM.lookup key fields)
at _ _ = Null

list :: Value -> [Value]
list (Array values) = toList values
list _ = []

named :: Key.Key -> Map.Map Text Value
named key = case at key table of
  Object shapes -> Map.fromList [(Key.toText name, shape) | (name, shape) <- KM.toList shapes]
  _ -> error "the required-shape table holds no such map"

-- | Each schema's shape, by its name.
schemaShapes :: Map.Map Text Value
schemaShapes = named "schemas"

channels :: Map.Map Text Value
channels = named "channels"

-- | A channel's payload's shape.
channelShape :: Text -> Value
channelShape name = maybe (error ("no required shape of channel " ++ T.unpack name)) id (Map.lookup name channels)

-- | The shape another refers to, followed to one that refers to none.
resolved :: Value -> Value
resolved shape = case at "ref" shape of
  String name -> resolved (maybe (error ("no required shape of schema " ++ T.unpack name)) id (Map.lookup name schemaShapes))
  _ -> shape

without :: [Key.Key] -> Value -> Value
without keys (Object fields) = Object (foldr KM.delete fields keys)
without _ value = value

-- | [base] with [part] stated on it: each member either states, and one both
-- state as both say, both required, closed and notAll lists, both unions, and
-- the part's other words.
statedOn :: Value -> Value -> Value
statedOn base part = case (base, part) of
  (Object own, Object stated) -> Object (KM.unionWithKey beside own stated)
  _ -> part
  where
    -- A member both state is what each says of it.
    beside "members" mine theirs = Array (V.fromList (map (both (list mine)) (list theirs) ++ [member | member <- list mine, memberName member `notElem` map memberName (list theirs)]))
    beside "required" mine theirs = Array (V.fromList (nub (list mine ++ list theirs)))
    beside "closed" mine theirs = Array (V.fromList (nub (list mine ++ list theirs)))
    beside "notAll" mine theirs = Array (V.fromList (nub (list mine ++ list theirs)))
    -- Both unions hold: each alternative states one of either.
    beside "oneOf" mine theirs = Array (V.fromList [statedOn alternative other | alternative <- list mine, other <- list theirs])
    beside _ _ theirs = theirs
    both mine member = case (list member, [own | [name, own] <- map list mine, name == String (memberName member)]) of
      ([name, stated], [own]) -> Array (V.fromList [name, statedOn (flat own) (flat stated)])
      _ -> member
    memberName member = case list member of
      String name : _ -> name
      _ -> error "a required member is no name and shape"

-- | A shape resolved, with every part of its @allOf@ stated on it.
flat :: Value -> Value
flat shape =
  let own = resolved shape
   in case list (at "allOf" own) of
        [] -> own
        parts -> foldl statedOn (without ["allOf"] own) (map flat parts)

-- | An object shape's members, each by its name.
shapeMembers :: Value -> [(Text, Value)]
shapeMembers shape = [(name, member) | pair <- list (at "members" shape), [String name, member] <- [list pair]]

requiredNames :: Value -> [Text]
requiredNames shape = [name | String name <- list (at "required" shape)]

kinds :: Value -> [Text]
kinds shape = [kind | String kind <- list (at "kinds" shape)]

-- | Whether a member's shape admits null: among its kinds, or one of its
-- union's members.
admitsNull :: Value -> Bool
admitsNull shape = "null" `elem` kinds shape || any ((== ["null"]) . kinds) (list (at "oneOf" shape))

-- | Whether the walker every reader holds a value to finds no fault in it.
admits :: Value -> Value -> Bool
admits shape value = case parseEither parseJSON shape of
  Right held -> isNothing (Required.walk held value "")
  Left reason -> error ("a required shape does not read: " ++ reason)

-- | The shortest text a pattern's terms match: each repeated as few times as
-- it may, a step's first letter, digit or punctuation it allows, and a
-- group's first alternative.
patternSample :: Value -> Text
patternSample = T.pack . concatMap term . list
  where
    term value =
      let least = case at "min" value of Number n -> floor n; _ -> 0
       in concat (replicate least (once value))
    once value = case (at "of" value, at "either" value) of
      (Array ranges, _) -> [pick [(low, high) | [Number low, Number high] <- map list (toList ranges)]]
      (_, Array alternatives) -> case toList alternatives of
        first : _ -> concatMap term (list first)
        [] -> []
      _ -> error "a required pattern term is a step or a group"
    pick ranges =
      let allowed character = any (\(low, high) -> fromIntegral (ord character) >= low && fromIntegral (ord character) <= high) ranges
       in case filter allowed (['a' .. 'z'] ++ ['A' .. 'Z'] ++ ['0' .. '9'] ++ "-_.:/@~{} ") of
            character : _ -> character
            [] -> case ranges of
              (low, _) : _ -> chr (floor low)
              [] -> error "a required pattern step names no code point"

-- | Names an object's shape allows of the members it does not state, most
-- likely first; any name when it bounds none, or bounds only how long one is.
memberNames :: Value -> [Text]
memberNames shape = case at "names" shape of
  Null -> [probe]
  names ->
    let own = resolved names
     in case at "enum" own of
          Array values -> [name | String name <- toList values]
          _ -> case at "pattern" own of
            Null -> filter (admits own . String) [probe]
            terms -> [patternSample terms]
  where
    probe = "__haskell_probe"

sample :: Int -> Value -> Either String Value
sample = variant 0

-- | A value of the schema named.
sampleNamed :: Text -> Either String Value
sampleNamed name = maybe (Left ("no required shape of schema " ++ T.unpack name)) (sample 0) (Map.lookup name schemaShapes)

-- | A value [shape] admits: its required members and the first admitted
-- choice at each place, or, as variant [k] above 0, every optional member it
-- can sample too and the k-th admitted choice at each place.
variant :: Int -> Int -> Value -> Either String Value
variant k depth shape
  | depth > 40 = Left "required shape recursion exceeds sample budget"
  | otherwise = case at "ref" shape of
      String _ -> nested (resolved shape)
      _ -> case at "allOf" shape of
        Array _ -> nested (flat shape)
        _ -> case at "enum" shape of
          Array values -> choose (toList values)
          _ -> case list (at "oneOf" shape) of
            alternatives@(_ : _) ->
              let own = without ["oneOf", "discriminator"] shape
               in choose [value | Right value <- map (nested . statedOn own . flat) alternatives]
            [] -> case filter (/= "null") (kinds shape) of
              [] -> choose [Null]
              kind : _ -> ofKind kind
  where
    -- A fuller variant fills the outer levels; deeper ones hold only what
    -- they must, which bounds a shape that holds itself.
    nested = variant (if depth < 3 then k else 0) (depth + 1)
    choose candidates = case filter (admits shape) candidates of
      valid@(_ : _) -> Right (valid !! (k `mod` length valid))
      [] -> Left ("no admitted sample of " ++ show shape)
    whole key = case at key shape of Number n -> Just (ceiling n :: Int); _ -> Nothing
    -- A member whose shape bounds nothing is named only in @closed@.
    unstatedMember name = case (at "closed" shape, at "values" shape) of
      (Array allowed, _)
        | String name `elem` allowed -> Right (Bool True)
        | otherwise -> Left ("required member " ++ T.unpack name ++ " is neither stated nor allowed")
      (_, Null) -> Right (Bool True)
      (_, values) -> nested values
    ofKind kind = case kind of
      "string"
        -- A reader leaves out a text its shape does not recognize.
        | Array texts <- at "recognized" shape -> choose (toList texts)
        | otherwise -> do
            let width = maybe 0 id (whole "minLength")
                patterned = case at "pattern" shape of Null -> []; terms -> [patternSample terms]
            choose [String text | text <- patterned ++ [T.replicate width "a", "a", "did:example:probe", "did:web:probe", "e-a", "e-a:b:c", "p-a-1", T.replicate 64 "a"]]
      "integer" -> choose [Number (fromIntegral (maybe 0 id (whole "minimum")))]
      "number" -> choose [case at "minimum" shape of Number n -> Number n; _ -> Number 0]
      "boolean" -> choose [Bool False]
      "array" -> do
        let fewest = maybe 0 id (whole "minItems")
            size = if k > 0 then maybe (max fewest 1) (min (max fewest 1)) (whole "maxItems") else fewest
            item = at "items" shape
        items <- case (item, at "enum" (resolved item)) of
          -- An array its shape bounds no item of holds any.
          (Null, _) -> Right (replicate size (Bool True))
          (_, Array values) -> Right (take size (toList values))
          _ -> mapM (const (nested item)) (replicate size ())
        choose [Array (V.fromList items)]
      "object" -> do
        let stated = shapeMembers shape
            required = requiredNames shape
        given <- mapM (\name -> (,) (Key.fromText name) <$> maybe (unstatedMember name) nested (lookup name stated)) required
        let fewest = maybe 0 id (whole "minMembers")
            optional = [(name, member) | (name, member) <- stated, name `notElem` required]
        held <-
          if k > 0
            then foldM fuller given optional
            else (given ++) <$> mapM (\(name, member) -> (,) (Key.fromText name) <$> nested member) (take (fewest - length given) optional)
        let unstated = [name | name <- memberNames shape, Key.fromText name `notElem` map fst held]
            -- A fuller variant states one member its shape names by no name.
            wanted = if k > 0 && at "values" shape /= Null then max 1 (fewest - length held) else fewest - length held
        extra <- mapM (\name -> (,) (Key.fromText name) <$> unstatedMember name) (take wanted unstated)
        choose [Object (KM.fromList (held ++ extra))]
      _ -> Left ("required shape of unread kind " ++ T.unpack kind)
    -- An optional member is kept unless stating it turns an admitted value
    -- into a refused one (a member another excludes).
    fuller held (name, member) = do
      value <- nested member
      let with = held ++ [(Key.fromText name, value)]
          judged = admits shape . Object . KM.fromList
      Right (if judged held && not (judged with) then held else with)
