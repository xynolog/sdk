{-# LANGUAGE OverloadedStrings #-}

-- | Typed readers and reproducible builders of W3C annotations. All offsets
-- count Unicode code points. A caller supplies the creation time. A rectangle on
-- a page of a PDF is held in a 'FragmentSelector', which 'pdfFragment' writes
-- and 'pdfRectangle' reads.
module Xynolog.Annotations
  ( QuotedText (..),
    TextSpan (..),
    ReconciledSpan (..),
    AnchorMethod (..),
    MatchQuality (..),
    SpanRefusedError (..),
    SpanRefusalCode (..),
    Spanned (..),
    bodySource,
    isBodyResolved,
    targetSource,
    targetSelector,
    isHighlight,
    isReference,
    isAssessment,
    isComment,
    isTag,
    commentText,
    isStubReference,
    isResolvedReference,
    textQuoteSelector,
    textPositionSelector,
    svgSelector,
    fragmentSelector,
    exactText,
    annotationExactText,
    entityTypes,
    tagCategory,
    tagSchemaId,
    reconcile,
    textSpanOf,
    annotationOfSpan,
    annotationOfResource,
    textUnder,
    pdfFragment,
    pdfRectangle,
  )
where

import Control.Exception (Exception, throwIO)
import Control.Monad (forM_, unless)
import Data.Aeson (toJSON)
import Data.Maybe (isJust, listToMaybe, mapMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Time (UTCTime, defaultTimeLocale, formatTime)
import Xynolog.ErrorCodes (SpanRefusalCode (..))
import Xynolog.Internal.Annotations.Id qualified as Id
import Xynolog.Internal.Annotations.Pdf (pdfFragment, pdfRectangle)
import Xynolog.Internal.Annotations.Pdf qualified as Pdf
import Xynolog.Internal.Annotations.Spans (between, collapsed, reconcile)
import Xynolog.Types hiding (tagSchemaId)

data SpanRefusedError = SpanRefusedError
  { spanRefusedCode :: SpanRefusalCode,
    spanRefusedMessage :: Text
  }
  deriving (Eq, Show)

instance Exception SpanRefusedError

data Spanned = TextContent Text | PdfContent AnchoredText deriving (Eq, Show)

bodies :: Maybe AnnotationBodies -> [AnnotationBody]
bodies Nothing = []
bodies (Just (AnnotationBodiesAnnotationBody body)) = [body]
bodies (Just (AnnotationBodiesList body)) = body

selectors :: AnnotationSelector -> [Selector]
selectors (AnnotationSelectorSelector selector) = [selector]
selectors (AnnotationSelectorList values) = values

bodySource :: Maybe AnnotationBodies -> Maybe ResourceId
bodySource = listToMaybe . mapMaybe source . bodies
  where
    source (AnnotationBodySpecificResource resource) = Just (specificResourceSource resource); source _ = Nothing

isBodyResolved :: Maybe AnnotationBodies -> Bool
isBodyResolved = isJust . bodySource

targetSource :: AnnotationTargetValue -> ResourceId
targetSource (AnnotationTargetValueResourceId resource) = resource
targetSource (AnnotationTargetValueAnnotationTarget target) = annotationTargetSource target

targetSelector :: AnnotationTargetValue -> Maybe AnnotationSelector
targetSelector (AnnotationTargetValueResourceId _) = Nothing
targetSelector (AnnotationTargetValueAnnotationTarget target) = annotationTargetSelector target

isHighlight, isReference, isAssessment, isComment, isTag :: Annotation -> Bool
isHighlight = (== MotivationHighlighting) . annotationMotivation
isReference = (== MotivationLinking) . annotationMotivation
isAssessment = (== MotivationAssessing) . annotationMotivation
isComment = (== MotivationCommenting) . annotationMotivation
isTag = (== MotivationTagging) . annotationMotivation

commentText :: Annotation -> Maybe Text
commentText annotation
  | isComment annotation = case bodies (annotationBody annotation) of AnnotationBodyTextualBody body : _ -> Just (textualBodyValue body); _ -> Nothing
  | otherwise = Nothing

isStubReference, isResolvedReference :: Annotation -> Bool
isStubReference annotation = isReference annotation && not (isBodyResolved (annotationBody annotation))
isResolvedReference annotation = isReference annotation && isBodyResolved (annotationBody annotation)

textQuoteSelector :: AnnotationSelector -> Maybe TextQuoteSelector
textQuoteSelector = listToMaybe . mapMaybe select . selectors
  where
    select (SelectorTextQuoteSelector value) = Just value; select _ = Nothing

textPositionSelector :: AnnotationSelector -> Maybe TextPositionSelector
textPositionSelector = listToMaybe . mapMaybe select . selectors
  where
    select (SelectorTextPositionSelector value) = Just value; select _ = Nothing

svgSelector :: AnnotationSelector -> Maybe SvgSelector
svgSelector = listToMaybe . mapMaybe select . selectors
  where
    select (SelectorSvgSelector value) = Just value; select _ = Nothing

fragmentSelector :: AnnotationSelector -> Maybe FragmentSelector
fragmentSelector = listToMaybe . mapMaybe select . selectors
  where
    select (SelectorFragmentSelector value) = Just value; select _ = Nothing

exactText :: Maybe AnnotationSelector -> Text
exactText selector = maybe "" textQuoteSelectorExact (selector >>= textQuoteSelector)

annotationExactText :: Annotation -> Text
annotationExactText = exactText . targetSelector . annotationTarget

textsFor :: BodyPurpose -> Annotation -> [Text]
textsFor purpose annotation = [textualBodyValue body | AnnotationBodyTextualBody body <- bodies (annotationBody annotation), textualBodyPurpose body == Just purpose]

entityTypes :: Annotation -> [Text]
entityTypes = filter (not . Text.null) . textsFor BodyPurposeTagging

tagCategory, tagSchemaId :: Annotation -> Maybe Text
tagCategory annotation = if isTag annotation then listToMaybe (textsFor BodyPurposeTagging annotation) else Nothing
tagSchemaId annotation = if isTag annotation then listToMaybe (textsFor BodyPurposeClassifying annotation) else Nothing

built :: IO UTCTime -> ResourceId -> Motivation -> Text -> AnnotationTarget -> Maybe AnnotationBodies -> IO Annotation
built wall resource motivation anchor target body = do
  identity <- either (ioError . userError) pure (Id.annotationIdFor resource motivation anchor (toJSON <$> body))
  instant <- wall
  let created = Text.pack (formatTime defaultTimeLocale "%Y-%m-%dT%H:%M:%S%3QZ" instant)
  pure
    (Annotation {annotationContext = AnnotationContextHttpWwwW3OrgNsAnnoJsonld, annotationBody = body, annotationCreated = created, annotationCreator = Nothing, annotationGenerator = Nothing, annotationId = identity, annotationInstrument = Nothing, annotationModified = Nothing, annotationMotivation = motivation, annotationTarget = (AnnotationTargetValueAnnotationTarget target), annotationType = AnnotationTypeAnnotation, annotationWasAttributedTo = Nothing})

annotationOfResource :: IO UTCTime -> ResourceId -> Motivation -> Maybe AnnotationBodies -> IO Annotation
annotationOfResource wall resource motivation body =
  built wall resource motivation "" (AnnotationTarget {annotationTargetSelector = Nothing, annotationTargetSource = resource, annotationTargetType = Nothing}) body

-- | The span a reconciliation found, as 'annotationOfSpan' takes one.
textSpanOf :: ReconciledSpan -> TextSpan
textSpanOf (ReconciledSpanUniqueMatch found) = TextSpan {textSpanEnd = (reconciledSpanUniqueMatchEnd found), textSpanExact = (reconciledSpanUniqueMatchExact found), textSpanPrefix = (reconciledSpanUniqueMatchPrefix found), textSpanStart = (reconciledSpanUniqueMatchStart found), textSpanSuffix = (reconciledSpanUniqueMatchSuffix found)}
textSpanOf (ReconciledSpanContextRecovered found) = TextSpan {textSpanEnd = (reconciledSpanContextRecoveredEnd found), textSpanExact = (reconciledSpanContextRecoveredExact found), textSpanPrefix = (reconciledSpanContextRecoveredPrefix found), textSpanStart = (reconciledSpanContextRecoveredStart found), textSpanSuffix = (reconciledSpanContextRecoveredSuffix found)}
textSpanOf (ReconciledSpanFirstOfMany found) = TextSpan {textSpanEnd = (reconciledSpanFirstOfManyEnd found), textSpanExact = (reconciledSpanFirstOfManyExact found), textSpanPrefix = (reconciledSpanFirstOfManyPrefix found), textSpanStart = (reconciledSpanFirstOfManyStart found), textSpanSuffix = (reconciledSpanFirstOfManySuffix found)}
textSpanOf (ReconciledSpanFuzzyMatch found) = TextSpan {textSpanEnd = (reconciledSpanFuzzyMatchEnd found), textSpanExact = (reconciledSpanFuzzyMatchExact found), textSpanPrefix = (reconciledSpanFuzzyMatchPrefix found), textSpanStart = (reconciledSpanFuzzyMatchStart found), textSpanSuffix = (reconciledSpanFuzzyMatchSuffix found)}

-- | Whether two offsets are a stretch of a text of so many code points.
isStretchOf :: Integer -> Integer -> Integer -> Bool
isStretchOf points start end = start >= 0 && end >= start && end <= points

-- | Refuse an anchored text that has an item which is no stretch of its text.
-- The items are what say where the text is on a page, by their own offsets, so
-- one such item leaves none of them to be believed.
withoutStrays :: AnchoredText -> Either SpanRefusedError ()
withoutStrays anchored =
  unless
    (all (\item -> isStretchOf points (pdfTextItemStart item) (pdfTextItemEnd item)) (anchoredTextItems anchored))
    (Left (SpanRefusedError SpanRefusalItemOutOfRange "An anchored-text item is not a stretch of its text"))
  where
    points = toInteger (Text.length (anchoredTextText anchored))

-- | The text under a rectangle on a page of a PDF, for the quote of an
-- annotation drawn there: the items at least half of which it covers, in the
-- text's order, each whole. Between two of them stands the text's own white
-- space, or one space for words the rectangle missed. Empty where it covers
-- none, and then the annotation has no quote.
textUnder :: AnchoredText -> PdfCoordinate -> Either SpanRefusedError Text
textUnder anchored rectangle = Pdf.under anchored rectangle <$ withoutStrays anchored

annotationOfSpan :: IO UTCTime -> Spanned -> TextSpan -> ResourceId -> Motivation -> Maybe AnnotationBodies -> IO Annotation
annotationOfSpan wall content spanValue resource motivation body = do
  let whole = case content of TextContent value -> value; PdfContent value -> anchoredTextText value
      refuse code message = throwIO (SpanRefusedError code message)
  case content of
    TextContent _ -> pure ()
    PdfContent anchored -> either throwIO pure (withoutStrays anchored)
  unless
    (isStretchOf (toInteger (Text.length whole)) (textSpanStart spanValue) (textSpanEnd spanValue))
    (refuse SpanRefusalSpanOutOfRange "The offsets are not a span of the text")
  let start = textSpanStart spanValue
      end = textSpanEnd spanValue
      exact = textSpanExact spanValue
  places <- case content of
    TextContent _ -> do
      unless
        (between whole (fromInteger start) (fromInteger end) == exact)
        (refuse SpanRefusalExactMismatch "The span's words differ from the text between its offsets")
      pure [SelectorTextPositionSelector (TextPositionSelector {textPositionSelectorEnd = end, textPositionSelectorStart = start, textPositionSelectorType = TextPositionSelectorTypeTextPositionSelector})]
    PdfContent anchored -> do
      let (overlapping, rectangles) = Pdf.locate anchored start end
      unless (not (null rectangles)) (refuse SpanRefusalNothingLocated "No anchored-text item overlaps the span")
      let covered = between whole (fromInteger (minimum (map pdfTextItemStart overlapping))) (fromInteger (maximum (map pdfTextItemEnd overlapping)))
      unless
        (collapsed exact `Text.isInfixOf` collapsed covered)
        (refuse SpanRefusalExactNotCovered "The overlapping items do not cover the span's words")
      either (ioError . userError) (pure . map SelectorFragmentSelector) (traverse pdfFragment rectangles)
  forM_ (textSpanPrefix spanValue) $ \prefix ->
    unless
      (prefix `Text.isSuffixOf` Text.take (fromInteger start) whole)
      (refuse SpanRefusalPrefixMismatch "The span's prefix differs from the text before it")
  forM_ (textSpanSuffix spanValue) $ \suffix ->
    unless
      (suffix `Text.isPrefixOf` Text.drop (fromInteger end) whole)
      (refuse SpanRefusalSuffixMismatch "The span's suffix differs from the text after it")
  let nonempty = (>>= \value -> if Text.null value then Nothing else Just value)
      quote = SelectorTextQuoteSelector (TextQuoteSelector {textQuoteSelectorExact = exact, textQuoteSelectorPrefix = (nonempty (textSpanPrefix spanValue)), textQuoteSelectorSuffix = (nonempty (textSpanSuffix spanValue)), textQuoteSelectorType = TextQuoteSelectorTypeTextQuoteSelector})
      target = AnnotationTarget {annotationTargetSelector = (Just (AnnotationSelectorList (places ++ [quote]))), annotationTargetSource = resource, annotationTargetType = (Just AnnotationTargetTypeSpecificResource)}
      anchor = Text.pack (show start) <> ":" <> Text.pack (show end) <> ":" <> exact
  built wall resource motivation anchor target body
