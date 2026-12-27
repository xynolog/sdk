{-# LANGUAGE OverloadedStrings #-}

-- | What the SDK says of each channel, against the bus registry of the pinned Protocol: 'channelFacts' holds what the
-- registry states of every channel, how each is delivered (protocol/contract/TRANSPORT-CONTRACT.md § Delivery) and the
-- stamps its payload's schema declares; and each set of channels names those the registry does, in its event map's
-- order.
module ChannelFactsCases (channelFactsCases) where

import Control.Monad (forM, forM_, unless)
import Data.Aeson (Value (..))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Foldable (toList)
import Data.List (find)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import Xynolog.Channels
import Xynolog.Internal.ReadJson (readJson)
import Xynolog.ProtocolData
import Xynolog.SchemaTexts (serviceSchemas)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

-- | What the registry states of a channel's payload: its shape, the component it is validated against, and the one a
-- frame of it is read as, where it is one.
stated :: BusRegistryChannelsItem -> (Text, ChannelShape, Maybe Text, Maybe Text)
stated item = case item of
  BusRegistryChannelsItemSchema row -> (busRegistrySchemaChannel row, ChannelShapeSchema (busRegistrySchemaSchema row), busRegistrySchemaValidate row, Just (busRegistrySchemaSchema row))
  BusRegistryChannelsItemEnvelope row -> (busRegistryEnvelopeChannel row, ChannelShapeEnvelope (busRegistryEnvelopeSchema row), busRegistryEnvelopeValidate row, Nothing)
  BusRegistryChannelsItemStoredEvent row ->
    let stream = busRegistryStoredEventStream row
        enriched = busRegistryStoredEventEnriched row
     in ( busRegistryStoredEventChannel row,
          ChannelShapeStoredEvent (StoredEventShape (busRegistryStoredEventPayload row) enriched (RecordStream (streamKind (busRegistryStreamKind stream)) (busRegistryStreamNamedBy stream))),
          busRegistryStoredEventValidate row,
          Just (if enriched then "EnrichedResourceEvent" else "StoredEventResponse")
        )
  BusRegistryChannelsItemVoid row -> (busRegistryVoidChannel row, ChannelShapeVoid, busRegistryVoidValidate row, Nothing)
  BusRegistryChannelsItemEmpty row -> (busRegistryEmptyChannel row, ChannelShapeEmpty, busRegistryEmptyValidate row, Nothing)
  where
    streamKind kind = case kind of
      BusRegistryKindResource -> RecordStreamKindResource
      BusRegistryKindVocabulary -> RecordStreamKindVocabulary
      BusRegistryKindPrincipal -> RecordStreamKindPrincipal
      BusRegistryKindConversation -> RecordStreamKindConversation

-- | The stamps the component named declares: the properties whose names begin with an underscore, of its schema and of
-- each schema that refers to or is composed of.
declaredStamps :: KM.KeyMap Value -> Text -> Set.Set Text
declaredStamps definitions component = case KM.lookup (Key.fromText component) definitions of
  Just definition -> declared definition
  Nothing -> error (Text.unpack component <> " is no component schema")
  where
    declared (Object fields) = case KM.lookup "$ref" fields of
      Just (String ref) -> declaredStamps definitions (Text.replace "#/definitions/" "" ref)
      _ ->
        Set.unions
          ( Set.fromList [Key.toText key | Just (Object properties) <- [KM.lookup "properties" fields], key <- KM.keys properties, "_" `Text.isPrefixOf` Key.toText key]
              : [declared part | composed <- ["allOf", "anyOf", "oneOf"], Just (Array parts) <- [KM.lookup composed fields], part <- toList parts]
          )
    declared _ = Set.empty

-- | The value whose list names the channel, where one does.
placed :: Text -> [(value, [Text])] -> Maybe value
placed channel lists = fst <$> find ((channel `elem`) . snd) lists

-- | Who may emit a channel: whom @mayEmit@ names, the role that answers for a reply no role lists, and nobody for one
-- that never leaves a process.
emitter :: BusRegistryTable -> [Text] -> Text -> IO MayEmit
emitter registry replies channel
  | channel `elem` busRegistryMayEmitAnyone mayEmit = pure MayEmitAnyone
  | channel `elem` busRegistryMayEmitNobody mayEmit || channel `elem` busRegistryInProcessChannels (busRegistryTableInProcess registry) = pure MayEmitNobody
  | Just listed <- find ((channel `elem`) . busRegistryRolesItemChannels) (busRegistryMayEmitRoles mayEmit) = pure (MayEmitRole (busRegistryRolesItemRole listed))
  | channel `elem` replies = pure (MayEmitRole (busRegistryMayEmitReplies mayEmit))
  | otherwise = ioError (userError ("mayEmit says nothing of " <> Text.unpack channel))
  where
    mayEmit = busRegistryTableMayEmit registry

channelFactsCases :: FilePath -> IO ()
channelFactsCases protocol = do
  registry <- busRegistry protocol
  definitions <- case readJson (encodeUtf8 serviceSchemas) of
    Right (Object schemas) | Just (Object definitions) <- KM.lookup "definitions" schemas -> pure definitions
    _ -> ioError (userError "the service schemas hold no definitions")
  let replies = concat [[busRegistryOperationsItemResult operation, busRegistryOperationsItemFailure operation] | operation <- busRegistryTableOperations registry]
      inProcess = busRegistryInProcessChannels (busRegistryTableInProcess registry)
      kind = busRegistryTableKind registry
      audience = busRegistryTableAudience registry
      effect = busRegistryTableEffect registry
      rows = busRegistryTableChannels registry
  require "channelFacts holds a channel the registry does not state, or lacks one it does" (Map.size channelFacts == length rows)
  stamped <- forM rows $ \item -> do
    let (channel, shape, validate, component) = stated item
        stamps = maybe Set.empty (declaredStamps definitions) component
        delivery
          | channel `elem` inProcess = Nothing
          | channel `elem` replies = Just ChannelDeliveryCorrelated
          | ChannelShapeStoredEvent _ <- shape, channel `elem` busRegistryAudienceScoped audience = Just ChannelDeliveryPositioned
          | otherwise = Just ChannelDeliveryPassing
    mayEmit <- emitter registry replies channel
    let expected =
          ChannelFacts
            { channelFactsShape = shape,
              channelFactsValidate = validate,
              channelFactsKind = placed channel [(ChannelKindCommand, busRegistryBusRegistryKindCommand kind), (ChannelKindEvent, busRegistryBusRegistryKindEvent kind)],
              channelFactsAudience = placed channel [(ChannelAudienceEveryone, busRegistryAudienceEveryone audience), (ChannelAudienceScoped, busRegistryAudienceScoped audience), (ChannelAudienceDeclared, busRegistryAudienceDeclared audience)],
              channelFactsEffect = placed channel [(ChannelEffectWrites, busRegistryEffectWrites effect), (ChannelEffectReads, busRegistryEffectReads effect)],
              channelFactsInProcess = channel `elem` inProcess,
              channelFactsMayEmit = mayEmit,
              channelFactsInstrument = channel `elem` busRegistryInstrumentTakes (busRegistryTableInstrument registry),
              channelFactsDelivery = delivery,
              channelFactsStamps = Set.toAscList stamps
            }
        held = Map.lookup channel channelFacts
    require
      ("the facts of " <> Text.unpack channel <> " are " <> show held <> ", and the registry states " <> show expected)
      (fmap (\facts -> facts {channelFactsStamps = Set.toAscList (Set.fromList (channelFactsStamps facts))}) held == Just expected)
    pure stamps
  require "no channel's payload declares who emitted it: no schema was read" (any (Set.member (busRegistryStampsEmitter (busRegistryTableStamps registry))) stamped)
  forM_
    [ ("channelNames", channelNames, const True),
      ("globalChannels", globalChannels, (`elem` replies ++ busRegistryAudienceEveryone audience)),
      ("scopedChannels", scopedChannels, (`elem` busRegistryAudienceScoped audience)),
      ("persistedEventTypes", persistedEventTypes, (`elem` [busRegistryStoredEventChannel row | BusRegistryChannelsItemStoredEvent row <- rows]))
    ]
    $ \(name, names, holds) ->
      require
        (name <> " is not the registry's, in the order of its event map")
        (not (null names) && names == filter holds (busRegistryChannelOrderEventMap (busRegistryTableChannelOrder registry)))
  require
    "limitsOperations are not the operations that ask for limits"
    ( [channelName request | operation <- limitsOperations, let (request, _, _) = operationChannels operation]
        == filter (":limits-requested" `Text.isSuffixOf`) (map busRegistryOperationsItemRequest (busRegistryTableOperations registry))
    )
  putStrLn ("PASS every fact of all " <> show (length rows) <> " registry channels, and each set of them")
