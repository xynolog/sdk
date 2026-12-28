{-# LANGUAGE OverloadedStrings #-}

module AnnotationCases (annotationCases) where

import Control.Exception (try)
import Control.Monad (forM_, unless)
import Data.Aeson (FromJSON, Result (..), ToJSON, Value (..), fromJSON, object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Either (isLeft)
import Data.List (isInfixOf)
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust, isNothing)
import Data.Scientific (fromFloatDigits, scientific)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Time.Clock.POSIX (posixSecondsToUTCTime)
import Xynolog.Annotations qualified as A
import Xynolog.ErrorCodes (SpanRefusalCode (SpanRefusalSpanOutOfRange), spanRefusalCode)
import Xynolog.Internal.Annotations.Id qualified as Id
import Xynolog.Internal.Annotations.Pdf qualified as Pdf
import Xynolog.Internal.Annotations.Spans (between, occurrencesOf)
import Xynolog.Internal.Codec (nearestDouble)
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

decode :: (FromJSON value) => Value -> IO value
decode value = case fromJSON value of Error diagnostic -> ioError (userError (diagnostic ++ " in " ++ show value)); Success result -> pure result

-- | A value of a table's own type, read as the SDK's type of the same JSON.
asSdk :: (ToJSON stated, FromJSON value) => stated -> IO value
asSdk = decode . toJSON

-- | The members of a record of a table's, by name.
membersOf :: (ToJSON stated) => stated -> [(Key.Key, Value)]
membersOf stated = case toJSON stated of
  Object fields -> KM.toList fields
  _ -> []

-- | A builder's row: what it builds from, the span it states, and either the
-- annotation it builds, but its creation time, or the code it refuses with.
data BuilderRow = BuilderRow
  { builderContent :: IO A.Spanned,
    builderResource :: Text,
    builderMotivation :: ProtocolData.AnnotationsBuilderCasesMotivation,
    builderBody :: Maybe Value,
    builderSpan :: Value,
    builderOutcome :: Either Text Value
  }

builderRow :: ProtocolData.AnnotationsBuilderCasesCasesItem -> BuilderRow
builderRow (ProtocolData.AnnotationsBuilderCasesCasesItemTextBuilt row) =
  BuilderRow
    (pure (A.TextContent (ProtocolData.annotationsBuilderCasesTextBuiltText row)))
    (ProtocolData.annotationsBuilderCasesTextBuiltResourceId row)
    (ProtocolData.annotationsBuilderCasesTextBuiltMotivation row)
    (ProtocolData.annotationsBuilderCasesTextBuiltBody row)
    (ProtocolData.annotationsBuilderCasesTextBuiltSpan row)
    (Right (ProtocolData.annotationsBuilderCasesTextBuiltAnnotation row))
builderRow (ProtocolData.AnnotationsBuilderCasesCasesItemTextRefused row) =
  BuilderRow
    (pure (A.TextContent (ProtocolData.annotationsBuilderCasesTextRefusedText row)))
    (ProtocolData.annotationsBuilderCasesTextRefusedResourceId row)
    (ProtocolData.annotationsBuilderCasesTextRefusedMotivation row)
    (ProtocolData.annotationsBuilderCasesTextRefusedBody row)
    (toJSON (ProtocolData.annotationsBuilderCasesTextRefusedSpan row))
    (Left (ProtocolData.annotationsBuilderCasesTextRefusedRefused row))
builderRow (ProtocolData.AnnotationsBuilderCasesCasesItemPdfBuilt row) =
  BuilderRow
    (A.PdfContent <$> decode (ProtocolData.annotationsBuilderCasesPdfBuiltAnchored row))
    (ProtocolData.annotationsBuilderCasesPdfBuiltResourceId row)
    (ProtocolData.annotationsBuilderCasesPdfBuiltMotivation row)
    (ProtocolData.annotationsBuilderCasesPdfBuiltBody row)
    (ProtocolData.annotationsBuilderCasesPdfBuiltSpan row)
    (Right (ProtocolData.annotationsBuilderCasesPdfBuiltAnnotation row))
builderRow (ProtocolData.AnnotationsBuilderCasesCasesItemPdfRefused row) =
  BuilderRow
    (A.PdfContent <$> decode (ProtocolData.annotationsBuilderCasesPdfRefusedAnchored row))
    (ProtocolData.annotationsBuilderCasesPdfRefusedResourceId row)
    (ProtocolData.annotationsBuilderCasesPdfRefusedMotivation row)
    (ProtocolData.annotationsBuilderCasesPdfRefusedBody row)
    (toJSON (ProtocolData.annotationsBuilderCasesPdfRefusedSpan row))
    (Left (ProtocolData.annotationsBuilderCasesPdfRefusedRefused row))

-- | A rectangle on a page of a PDF as a 'FragmentSelector' and back, held to
-- annotations/pdf-fragment-cases.json: the table every SDK's pair runs.
rectangleCases :: FilePath -> IO ()
rectangleCases protocol = do
  table <- ProtocolData.annotationsPdfFragmentCases protocol
  let rows = ProtocolData.annotationsPdfFragmentCasesTableRead table
      rectangleOf = ProtocolData.annotationsPdfFragmentCasesReadItemRectangle
  require "the two functions of a PDF's rectangle are not the ones the table names" (ProtocolData.annotationsPdfFragmentCasesTableFunctions table == ["pdfRectangle", "pdfFragment"])
  require "the table reads no selector, or none that finds nothing" (any (isJust . rectangleOf) rows && any (isNothing . rectangleOf) rows)
  forM_ rows $ \row -> do
    found <- A.pdfRectangle <$> decode (ProtocolData.annotationsPdfFragmentCasesReadItemSelector row)
    require ("the rectangle a selector finds differs: " ++ show (row, found)) (found == (statedRectangle <$> rectangleOf row))
  let rectangles = ProtocolData.annotationsPdfFragmentCasesTableWritten table
  forM_ [written | ProtocolData.AnnotationsPdfFragmentCasesWrittenItemWritten written <- rectangles] $ \written -> do
    let selector = A.pdfFragment (statedRectangle (ProtocolData.annotationsPdfFragmentCasesWrittenRectangle written))
    require ("the selector of a rectangle differs: " ++ show (written, selector)) ((toJSON <$> selector) == Right (ProtocolData.annotationsPdfFragmentCasesWrittenSelector written))
  -- A PdfCoordinate holds no page that is not whole. It holds any other, and
  -- the writer is what refuses one that is no page of a PDF.
  let onNoPage = [statedRectangle rectangle | ProtocolData.AnnotationsPdfFragmentCasesWrittenItemRefused refused <- rectangles, Success rectangle <- [fromJSON (ProtocolData.annotationsPdfFragmentCasesRefusedRectangle refused)]]
  require "the table has no rectangle that the writer refuses" (not (null onNoPage))
  forM_ onNoPage $ \rectangle -> require ("a rectangle on no page is written: " ++ show rectangle) (isLeft (A.pdfFragment rectangle))
  -- No table states a number past the greatest double, which the type holds.
  let line = PdfCoordinate {pdfCoordinatePage = 1, pdfCoordinateX = 72, pdfCoordinateY = 700, pdfCoordinateWidth = 240, pdfCoordinateHeight = 12}
      past = scientific 1 400
  forM_ [line {pdfCoordinateX = past}, line {pdfCoordinateY = negate past}, line {pdfCoordinateWidth = past}, line {pdfCoordinateHeight = past}] $ \rectangle ->
    require ("a rectangle with a number past the greatest double is written: " ++ show rectangle) (isLeft (A.pdfFragment rectangle))
  -- Powers of two, where the fewest digits that read back as a double are the
  -- hardest to find, from the least double to near the greatest.
  forM_ [-1074, -1007 .. 1023] $ \power -> do
    let number factor = nearestDouble (fromFloatDigits (encodeFloat 1 power * factor :: Double))
        rectangle = PdfCoordinate {pdfCoordinatePage = 1, pdfCoordinateX = number 1, pdfCoordinateY = number (-1), pdfCoordinateWidth = number (1 / 3), pdfCoordinateHeight = number 1.1}
    require ("a selector finds another rectangle than it was written of: " ++ show rectangle) ((A.pdfRectangle <$> A.pdfFragment rectangle) == Right (Just rectangle))

-- | A rectangle as the table states it, held to nothing.
statedRectangle :: ProtocolData.AnnotationsPdfFragmentCasesPdfCoordinate -> PdfCoordinate
statedRectangle stated =
  PdfCoordinate
    { pdfCoordinatePage = ProtocolData.annotationsPdfFragmentCasesPdfCoordinatePage stated,
      pdfCoordinateX = ProtocolData.annotationsPdfFragmentCasesPdfCoordinateX stated,
      pdfCoordinateY = ProtocolData.annotationsPdfFragmentCasesPdfCoordinateY stated,
      pdfCoordinateWidth = ProtocolData.annotationsPdfFragmentCasesPdfCoordinateWidth stated,
      pdfCoordinateHeight = ProtocolData.annotationsPdfFragmentCasesPdfCoordinateHeight stated
    }

annotationCases :: FilePath -> IO ()
annotationCases protocol = do
  readers <- ProtocolData.annotationsReaderCases protocol
  forM_ (ProtocolData.annotationsReaderCasesTableCases readers) $ \row -> do
    annotation <- decode (ProtocolData.annotationsReaderCasesCasesItemAnnotation row)
    let body = annotationBody annotation
        target = annotationTarget annotation
        selector = A.targetSelector target
        actual =
          Map.fromList
            [ ("bodySource", toJSON (A.bodySource body)),
              ("isBodyResolved", toJSON (A.isBodyResolved body)),
              ("targetSource", toJSON (A.targetSource target)),
              ("targetSelector", toJSON selector),
              ("isHighlight", toJSON (A.isHighlight annotation)),
              ("isReference", toJSON (A.isReference annotation)),
              ("isAssessment", toJSON (A.isAssessment annotation)),
              ("isComment", toJSON (A.isComment annotation)),
              ("isTag", toJSON (A.isTag annotation)),
              ("commentText", toJSON (A.commentText annotation)),
              ("isStubReference", toJSON (A.isStubReference annotation)),
              ("isResolvedReference", toJSON (A.isResolvedReference annotation)),
              ("exactText", toJSON (A.exactText selector)),
              ("annotationExactText", toJSON (A.annotationExactText annotation)),
              ("textQuoteSelector", toJSON (selector >>= A.textQuoteSelector)),
              ("entityTypes", toJSON (A.entityTypes annotation)),
              ("tagCategory", toJSON (A.tagCategory annotation)),
              ("tagSchemaId", toJSON (A.tagSchemaId annotation))
            ]
    require "reader runner does not cover the authority" (Map.keysSet actual == Set.fromList (ProtocolData.annotationsReaderCasesTableReaders readers))
    forM_ (membersOf (ProtocolData.annotationsReaderCasesCasesItemReads row)) $ \(name, value) ->
      require ("annotation reader differs: " ++ show (name, row, Map.lookup (Key.toText name) actual)) (Map.lookup (Key.toText name) actual == Just value)
  offsets <- ProtocolData.textOffsetCases protocol
  forM_ (ProtocolData.textOffsetCasesTableCases offsets) $ \row -> do
    let text = ProtocolData.textOffsetCasesCasesItemText row
    require "text length does not count Unicode code points" (toInteger (Text.length text) == ProtocolData.textOffsetCasesCasesItemCodePoints row)
    forM_ (ProtocolData.textOffsetCasesCasesItemSpans row) $ \spanCase -> do
      let exact = ProtocolData.textOffsetCasesSpansItemExact spanCase
          start = fromInteger (ProtocolData.textOffsetCasesSpansItemStart spanCase)
          end = fromInteger (ProtocolData.textOffsetCasesSpansItemEnd spanCase)
          found = drop (fromInteger (ProtocolData.textOffsetCasesSpansItemOccurrence spanCase) - 1) (occurrencesOf text exact)
      require "forward code-point offsets differ" (case found of first : _ -> first == start && first + Text.length exact == end; _ -> False)
      require "reverse code-point offsets differ" (between text start end == exact)
  reconciliation <- ProtocolData.annotationsReconcileCases protocol
  forM_ (ProtocolData.annotationsReconcileCasesTableCases reconciliation) $ \row -> do
    let text = ProtocolData.annotationsReconcileCasesCasesItemText row
        reconciled = toJSON (ProtocolData.annotationsReconcileCasesCasesItemReconciled row)
    quoted <- decode (ProtocolData.annotationsReconcileCasesCasesItemQuoted row)
    let result = toJSON (A.reconcile text quoted)
        spanOnly (Object fields) = Object (foldr KM.delete fields ["anchorMethod", "matchQuality"])
        spanOnly absent = absent
    require ("reconciled span differs: " ++ show (row, result)) (result == reconciled)
    require ("reconciled span's TextSpan differs: " ++ show row) (toJSON (A.textSpanOf <$> A.reconcile text quoted) == spanOnly reconciled)
  identifiers <- ProtocolData.annotationsIdCases protocol
  let derivation resourceId stated anchor body = do
        resource <- decode (String resourceId)
        motivation <- asSdk stated
        pure (Id.annotationIdFor resource motivation anchor body)
      pastBound = either ("past 2^53" `isInfixOf`) (const False)
  forM_ (ProtocolData.annotationsIdCasesTableCases identifiers) $ \item -> case item of
    ProtocolData.AnnotationsIdCasesCasesItemDerived row -> do
      identity <- derivation (ProtocolData.annotationsIdCasesDerivedResourceId row) (ProtocolData.annotationsIdCasesDerivedMotivation row) (ProtocolData.annotationsIdCasesDerivedAnchor row) (ProtocolData.annotationsIdCasesDerivedBody row)
      require ("annotation ID differs from canonical derivation: " ++ show (row, identity)) ((toJSON <$> identity) == Right (String (ProtocolData.annotationsIdCasesDerivedId row)))
    ProtocolData.AnnotationsIdCasesCasesItemRefused row -> do
      identity <- derivation (ProtocolData.annotationsIdCasesRefusedResourceId row) (ProtocolData.annotationsIdCasesRefusedMotivation row) (ProtocolData.annotationsIdCasesRefusedAnchor row) (Just (ProtocolData.annotationsIdCasesRefusedBody row))
      require ("annotation ID derived of a whole number past 2^53: " ++ show (row, identity)) (pastBound identity)
  -- A caller's own values: past 2^53 refused whatever their type, and a
  -- double that is whole at or below it the integer it is.
  let caller number = derivation "res-1" ProtocolData.AnnotationsIdCasesMotivationCommenting "" (Just (object ["n" .= (number :: Value)]))
  given <- traverse caller [toJSON (9007199254740994 :: Double), toJSON (-9007199254740994 :: Double), toJSON (1e21 :: Double), toJSON (9007199254740993 :: Integer), toJSON (2 ^ (63 :: Int) :: Integer), Number (scientific 1 999999999)]
  require ("a caller's whole number past 2^53 was not refused: " ++ show given) (all pastBound given)
  doubled <- traverse caller [toJSON (-9007199254740992 :: Double), toJSON (-9007199254740992 :: Integer), toJSON (9007199254740992 :: Double), toJSON (9007199254740992 :: Integer)]
  require ("a caller's whole double at 2^53 is not the integer it is: " ++ show doubled) (case doubled of [Right a, Right b, Right c, Right d] -> a == b && c == d; _ -> False)
  pdf <- ProtocolData.annotationsPdfLocateCases protocol
  forM_ (ProtocolData.annotationsPdfLocateCasesTableCases pdf) $ \row -> do
    anchored <- decode (ProtocolData.annotationsPdfLocateCasesCasesItemAnchored row)
    let stated = ProtocolData.annotationsPdfLocateCasesCasesItemSpan row
        (overlapping, rectangles) = Pdf.locate anchored (ProtocolData.annotationsPdfLocateCasesSpanStart stated) (ProtocolData.annotationsPdfLocateCasesSpanEnd stated)
    require ("PDF overlapping items differ: " ++ show row) (toJSON overlapping == toJSON (ProtocolData.annotationsPdfLocateCasesCasesItemOverlapping row))
    require ("PDF rectangles differ: " ++ show (row, rectangles)) (toJSON rectangles == toJSON (ProtocolData.annotationsPdfLocateCasesCasesItemRects row))
    let fragments = map fragmentSelectorValue <$> traverse A.pdfFragment rectangles
    require ("PDF fragments differ: " ++ show (row, fragments)) (fragments == Right (ProtocolData.annotationsPdfLocateCasesCasesItemFragments row))
  rectangleCases protocol
  builders <- ProtocolData.annotationsBuilderCases protocol
  let wall = pure (posixSecondsToUTCTime 1800000000)
      compareBuilt stated annotation = do
        require "builder omitted the caller's creation time" (annotationCreated annotation == "2027-01-15T08:00:00.000Z")
        case toJSON annotation of
          Object fields -> require ("annotation builder differs: " ++ show (stated, fields)) (Object (KM.delete "created" fields) == stated)
          _ -> ioError (userError "annotation is not an object")
  forM_ (map builderRow (ProtocolData.annotationsBuilderCasesTableCases builders)) $ \row -> do
    content <- builderContent row
    resource <- decode (String (builderResource row))
    motivation <- asSdk (builderMotivation row)
    body <- asSdk (builderBody row)
    -- A span holds whole numbers, so one stated in fractions is no span: the
    -- refusal is the span type's, before any builder is called.
    case fromJSON (builderSpan row) of
      Error _ ->
        require
          ("a span that is no span is refused as out of range: " ++ show (builderSpan row))
          (builderOutcome row == Left (spanRefusalCode SpanRefusalSpanOutOfRange))
      Success spanValue -> do
        result <- try (A.annotationOfSpan wall content spanValue resource motivation body) :: IO (Either A.SpanRefusedError Annotation)
        case (builderOutcome row, result) of
          (Left code, Left refusal) -> require "span refusal differs" (spanRefusalCode (A.spanRefusedCode refusal) == code)
          (Right stated, Right annotation) -> compareBuilt stated annotation
          _ -> ioError (userError ("annotation builder refused/accepted wrongly: " ++ show (builderSpan row, result)))
  forM_ (ProtocolData.annotationsBuilderCasesTableResources builders) $ \row -> do
    resource <- decode (String (ProtocolData.annotationsBuilderCasesResourcesItemResourceId row))
    motivation <- asSdk (ProtocolData.annotationsBuilderCasesResourcesItemMotivation row)
    body <- asSdk (ProtocolData.annotationsBuilderCasesResourcesItemBody row)
    A.annotationOfResource wall resource motivation body >>= compareBuilt (ProtocolData.annotationsBuilderCasesResourcesItemAnnotation row)
  under <- ProtocolData.annotationsTextUnderCases protocol
  forM_ (ProtocolData.annotationsTextUnderCasesTableCases under) $ \row -> do
    let (anchored, rectangle, expected) = case row of
          ProtocolData.AnnotationsTextUnderCasesCasesItemAnswered answered -> (ProtocolData.annotationsTextUnderCasesAnsweredAnchored answered, ProtocolData.annotationsTextUnderCasesAnsweredRect answered, Right (ProtocolData.annotationsTextUnderCasesAnsweredUnder answered))
          ProtocolData.AnnotationsTextUnderCasesCasesItemRefused refused -> (ProtocolData.annotationsTextUnderCasesRefusedAnchored refused, ProtocolData.annotationsTextUnderCasesRefusedRect refused, Left (ProtocolData.annotationsTextUnderCasesRefusedRefused refused))
    found <- A.textUnder <$> decode anchored <*> asSdk rectangle
    require ("the text under a rectangle, or why it is refused, differs: " ++ show (row, found)) (either (Left . spanRefusalCode . A.spanRefusedCode) Right found == expected)
  putStrLn "PASS every annotation reader, code-point offset, reconciliation, ID, PDF location, PDF fragment, builder and text-under case"
