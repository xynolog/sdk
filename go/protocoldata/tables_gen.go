// Code generated from the models of Protocol's tables that package api does not type — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/loaders/go.ml)

package protocoldata

import "encoding/json"

// AnnotationsBuilderCasesUnstated is unstated of AnnotationsBuilderCases's
// model.
type AnnotationsBuilderCasesUnstated struct {
	Cases     []string `json:"cases"`
	Resources []string `json:"resources"`
}

// AnnotationsBuilderCasesMotivation is motivation of
// AnnotationsBuilderCases's model.
type AnnotationsBuilderCasesMotivation string

// The values of AnnotationsBuilderCasesMotivation.
const (
	AnnotationsBuilderCasesMotivationAssessing    AnnotationsBuilderCasesMotivation = "assessing"
	AnnotationsBuilderCasesMotivationCommenting   AnnotationsBuilderCasesMotivation = "commenting"
	AnnotationsBuilderCasesMotivationHighlighting AnnotationsBuilderCasesMotivation = "highlighting"
	AnnotationsBuilderCasesMotivationLinking      AnnotationsBuilderCasesMotivation = "linking"
	AnnotationsBuilderCasesMotivationTagging      AnnotationsBuilderCasesMotivation = "tagging"
)

// Valid is whether e is one of AnnotationsBuilderCasesMotivation's values.
func (e AnnotationsBuilderCasesMotivation) Valid() bool {
	switch e {
	case AnnotationsBuilderCasesMotivationAssessing, AnnotationsBuilderCasesMotivationCommenting, AnnotationsBuilderCasesMotivationHighlighting, AnnotationsBuilderCasesMotivationLinking, AnnotationsBuilderCasesMotivationTagging:
		return true
	}
	return false
}

// AnnotationsBuilderCasesTextBuilt is text_built of AnnotationsBuilderCases's
// model.
type AnnotationsBuilderCasesTextBuilt struct {
	Why        string                            `json:"why"`
	Text       string                            `json:"text"`
	ResourceId string                            `json:"resourceId"`
	Motivation AnnotationsBuilderCasesMotivation `json:"motivation"`
	Span       json.RawMessage                   `json:"span"`
	Body       json.RawMessage                   `json:"body,omitempty"`
	Annotation json.RawMessage                   `json:"annotation"`
}

// AnnotationsBuilderCasesSpan is span of AnnotationsBuilderCases's model.
type AnnotationsBuilderCasesSpan struct {
	Start  float64 `json:"start"`
	End    float64 `json:"end"`
	Exact  string  `json:"exact"`
	Prefix *string `json:"prefix,omitempty"`
	Suffix *string `json:"suffix,omitempty"`
}

// AnnotationsBuilderCasesTextRefused is text_refused of
// AnnotationsBuilderCases's model.
type AnnotationsBuilderCasesTextRefused struct {
	Why        string                            `json:"why"`
	Text       string                            `json:"text"`
	ResourceId string                            `json:"resourceId"`
	Motivation AnnotationsBuilderCasesMotivation `json:"motivation"`
	Span       AnnotationsBuilderCasesSpan       `json:"span"`
	Body       json.RawMessage                   `json:"body,omitempty"`
	Refused    string                            `json:"refused"`
}

// AnnotationsBuilderCasesPdfBuilt is pdf_built of AnnotationsBuilderCases's
// model.
type AnnotationsBuilderCasesPdfBuilt struct {
	Why        string                            `json:"why"`
	Anchored   json.RawMessage                   `json:"anchored"`
	ResourceId string                            `json:"resourceId"`
	Motivation AnnotationsBuilderCasesMotivation `json:"motivation"`
	Span       json.RawMessage                   `json:"span"`
	Body       json.RawMessage                   `json:"body,omitempty"`
	Annotation json.RawMessage                   `json:"annotation"`
}

// AnnotationsBuilderCasesPdfRefused is pdf_refused of
// AnnotationsBuilderCases's model.
type AnnotationsBuilderCasesPdfRefused struct {
	Why        string                            `json:"why"`
	Anchored   json.RawMessage                   `json:"anchored"`
	ResourceId string                            `json:"resourceId"`
	Motivation AnnotationsBuilderCasesMotivation `json:"motivation"`
	Span       AnnotationsBuilderCasesSpan       `json:"span"`
	Body       json.RawMessage                   `json:"body,omitempty"`
	Refused    string                            `json:"refused"`
}

// AnnotationsBuilderCasesCasesItem is cases_item of AnnotationsBuilderCases's
// model: one of its members, the field of the one it is set.
type AnnotationsBuilderCasesCasesItem struct {
	TextBuilt   *AnnotationsBuilderCasesTextBuilt
	TextRefused *AnnotationsBuilderCasesTextRefused
	PdfBuilt    *AnnotationsBuilderCasesPdfBuilt
	PdfRefused  *AnnotationsBuilderCasesPdfRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *AnnotationsBuilderCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "text", "resourceId", "motivation", "span", "annotation"}, stated: []string{"why", "text", "resourceId", "motivation", "span", "body", "annotation"}, into: &v.TextBuilt},
		{kind: kindObject, required: []string{"why", "text", "resourceId", "motivation", "span", "refused"}, stated: []string{"why", "text", "resourceId", "motivation", "span", "body", "refused"}, into: &v.TextRefused},
		{kind: kindObject, required: []string{"why", "anchored", "resourceId", "motivation", "span", "annotation"}, stated: []string{"why", "anchored", "resourceId", "motivation", "span", "body", "annotation"}, into: &v.PdfBuilt},
		{kind: kindObject, required: []string{"why", "anchored", "resourceId", "motivation", "span", "refused"}, stated: []string{"why", "anchored", "resourceId", "motivation", "span", "body", "refused"}, into: &v.PdfRefused},
	})
}

// AnnotationsBuilderCasesResourcesItem is resources_item of
// AnnotationsBuilderCases's model.
type AnnotationsBuilderCasesResourcesItem struct {
	Why        string                            `json:"why"`
	ResourceId string                            `json:"resourceId"`
	Motivation AnnotationsBuilderCasesMotivation `json:"motivation"`
	Body       json.RawMessage                   `json:"body,omitempty"`
	Annotation json.RawMessage                   `json:"annotation"`
}

// AnnotationsBuilderCases is the table, as its schema's model states it.
type AnnotationsBuilderCases struct {
	Comment   string                                 `json:"$comment"`
	Unstated  AnnotationsBuilderCasesUnstated        `json:"unstated"`
	Builders  []string                               `json:"builders"`
	Cases     []AnnotationsBuilderCasesCasesItem     `json:"cases"`
	Resources []AnnotationsBuilderCasesResourcesItem `json:"resources"`
}

// AnnotationsIdCasesMotivation is motivation of AnnotationsIdCases's model.
type AnnotationsIdCasesMotivation string

// The values of AnnotationsIdCasesMotivation.
const (
	AnnotationsIdCasesMotivationAssessing    AnnotationsIdCasesMotivation = "assessing"
	AnnotationsIdCasesMotivationCommenting   AnnotationsIdCasesMotivation = "commenting"
	AnnotationsIdCasesMotivationHighlighting AnnotationsIdCasesMotivation = "highlighting"
	AnnotationsIdCasesMotivationLinking      AnnotationsIdCasesMotivation = "linking"
	AnnotationsIdCasesMotivationTagging      AnnotationsIdCasesMotivation = "tagging"
)

// Valid is whether e is one of AnnotationsIdCasesMotivation's values.
func (e AnnotationsIdCasesMotivation) Valid() bool {
	switch e {
	case AnnotationsIdCasesMotivationAssessing, AnnotationsIdCasesMotivationCommenting, AnnotationsIdCasesMotivationHighlighting, AnnotationsIdCasesMotivationLinking, AnnotationsIdCasesMotivationTagging:
		return true
	}
	return false
}

// AnnotationsIdCasesDerived is derived of AnnotationsIdCases's model.
type AnnotationsIdCasesDerived struct {
	Why        string                       `json:"why"`
	ResourceId string                       `json:"resourceId"`
	Motivation AnnotationsIdCasesMotivation `json:"motivation"`
	Anchor     string                       `json:"anchor"`
	Body       json.RawMessage              `json:"body,omitempty"`
	Id         string                       `json:"id"`
}

// AnnotationsIdCasesRefused is refused of AnnotationsIdCases's model.
type AnnotationsIdCasesRefused struct {
	Why        string                       `json:"why"`
	ResourceId string                       `json:"resourceId"`
	Motivation AnnotationsIdCasesMotivation `json:"motivation"`
	Anchor     string                       `json:"anchor"`
	Body       json.RawMessage              `json:"body"`
	Refused    bool                         `json:"refused"`
}

// AnnotationsIdCasesCasesItem is cases_item of AnnotationsIdCases's model:
// one of its members, the field of the one it is set.
type AnnotationsIdCasesCasesItem struct {
	Derived *AnnotationsIdCasesDerived
	Refused *AnnotationsIdCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *AnnotationsIdCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "resourceId", "motivation", "anchor", "id"}, stated: []string{"why", "resourceId", "motivation", "anchor", "body", "id"}, into: &v.Derived},
		{kind: kindObject, required: []string{"why", "resourceId", "motivation", "anchor", "body", "refused"}, stated: []string{"why", "resourceId", "motivation", "anchor", "body", "refused"}, fixed: map[string]string{"refused": "true"}, into: &v.Refused},
	})
}

// AnnotationsIdCases is the table, as its schema's model states it.
type AnnotationsIdCases struct {
	Comment string                        `json:"$comment"`
	Cases   []AnnotationsIdCasesCasesItem `json:"cases"`
}

// AnnotationsMediaFragmentCasesUnit is unit of
// AnnotationsMediaFragmentCases's model.
type AnnotationsMediaFragmentCasesUnit string

// The values of AnnotationsMediaFragmentCasesUnit.
const (
	AnnotationsMediaFragmentCasesUnitPixel   AnnotationsMediaFragmentCasesUnit = "pixel"
	AnnotationsMediaFragmentCasesUnitPercent AnnotationsMediaFragmentCasesUnit = "percent"
)

// Valid is whether e is one of AnnotationsMediaFragmentCasesUnit's values.
func (e AnnotationsMediaFragmentCasesUnit) Valid() bool {
	switch e {
	case AnnotationsMediaFragmentCasesUnitPixel, AnnotationsMediaFragmentCasesUnitPercent:
		return true
	}
	return false
}

// AnnotationsMediaFragmentCasesRegion is region of
// AnnotationsMediaFragmentCases's model.
type AnnotationsMediaFragmentCasesRegion struct {
	Unit   AnnotationsMediaFragmentCasesUnit `json:"unit"`
	X      int                               `json:"x"`
	Y      int                               `json:"y"`
	Width  int                               `json:"width"`
	Height int                               `json:"height"`
}

// AnnotationsMediaFragmentCasesFound is found of
// AnnotationsMediaFragmentCases's model.
type AnnotationsMediaFragmentCasesFound struct {
	Start  float64                              `json:"start"`
	End    *float64                             `json:"end"`
	Region *AnnotationsMediaFragmentCasesRegion `json:"region"`
}

// AnnotationsMediaFragmentCasesReadItem is read_item of
// AnnotationsMediaFragmentCases's model.
type AnnotationsMediaFragmentCasesReadItem struct {
	Why      string                              `json:"why"`
	Fragment string                              `json:"fragment"`
	Found    *AnnotationsMediaFragmentCasesFound `json:"found"`
}

// AnnotationsMediaFragmentCasesWrittenItem is written_item of
// AnnotationsMediaFragmentCases's model.
type AnnotationsMediaFragmentCasesWrittenItem struct {
	Why      string  `json:"why"`
	Start    float64 `json:"start"`
	End      float64 `json:"end"`
	Fragment *string `json:"fragment"`
}

// AnnotationsMediaFragmentCases is the table, as its schema's model states
// it.
type AnnotationsMediaFragmentCases struct {
	Comment string                                     `json:"$comment"`
	Read    []AnnotationsMediaFragmentCasesReadItem    `json:"read"`
	Written []AnnotationsMediaFragmentCasesWrittenItem `json:"written"`
}

// AnnotationsPdfFragmentCasesPdfCoordinate is pdf_coordinate of
// AnnotationsPdfFragmentCases's model.
type AnnotationsPdfFragmentCasesPdfCoordinate struct {
	Page   int     `json:"page"`
	X      float64 `json:"x"`
	Y      float64 `json:"y"`
	Width  float64 `json:"width"`
	Height float64 `json:"height"`
}

// AnnotationsPdfFragmentCasesReadItem is read_item of
// AnnotationsPdfFragmentCases's model.
type AnnotationsPdfFragmentCasesReadItem struct {
	Why       string                                    `json:"why"`
	Selector  json.RawMessage                           `json:"selector"`
	Rectangle *AnnotationsPdfFragmentCasesPdfCoordinate `json:"rectangle"`
}

// AnnotationsPdfFragmentCasesWritten is written of
// AnnotationsPdfFragmentCases's model.
type AnnotationsPdfFragmentCasesWritten struct {
	Why       string                                   `json:"why"`
	Rectangle AnnotationsPdfFragmentCasesPdfCoordinate `json:"rectangle"`
	Selector  json.RawMessage                          `json:"selector"`
}

// AnnotationsPdfFragmentCasesRefused is refused of
// AnnotationsPdfFragmentCases's model.
type AnnotationsPdfFragmentCasesRefused struct {
	Why       string          `json:"why"`
	Rectangle json.RawMessage `json:"rectangle"`
	Refused   bool            `json:"refused"`
}

// AnnotationsPdfFragmentCasesWrittenItem is written_item of
// AnnotationsPdfFragmentCases's model: one of its members, the field of the
// one it is set.
type AnnotationsPdfFragmentCasesWrittenItem struct {
	Written *AnnotationsPdfFragmentCasesWritten
	Refused *AnnotationsPdfFragmentCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *AnnotationsPdfFragmentCasesWrittenItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "rectangle", "selector"}, stated: []string{"why", "rectangle", "selector"}, into: &v.Written},
		{kind: kindObject, required: []string{"why", "rectangle", "refused"}, stated: []string{"why", "rectangle", "refused"}, fixed: map[string]string{"refused": "true"}, into: &v.Refused},
	})
}

// AnnotationsPdfFragmentCases is the table, as its schema's model states it.
type AnnotationsPdfFragmentCases struct {
	Comment   string                                   `json:"$comment"`
	Functions []string                                 `json:"functions"`
	Read      []AnnotationsPdfFragmentCasesReadItem    `json:"read"`
	Written   []AnnotationsPdfFragmentCasesWrittenItem `json:"written"`
}

// AnnotationsPdfLocateCasesSpan is span of AnnotationsPdfLocateCases's model.
type AnnotationsPdfLocateCasesSpan struct {
	Start int `json:"start"`
	End   int `json:"end"`
}

// AnnotationsPdfLocateCasesPdfCoordinate is pdf_coordinate of
// AnnotationsPdfLocateCases's model.
type AnnotationsPdfLocateCasesPdfCoordinate struct {
	Page   int     `json:"page"`
	X      float64 `json:"x"`
	Y      float64 `json:"y"`
	Width  float64 `json:"width"`
	Height float64 `json:"height"`
}

// AnnotationsPdfLocateCasesCasesItem is cases_item of
// AnnotationsPdfLocateCases's model.
type AnnotationsPdfLocateCasesCasesItem struct {
	Why         string                                   `json:"why"`
	Anchored    json.RawMessage                          `json:"anchored"`
	Span        AnnotationsPdfLocateCasesSpan            `json:"span"`
	Overlapping []json.RawMessage                        `json:"overlapping"`
	Rects       []AnnotationsPdfLocateCasesPdfCoordinate `json:"rects"`
	Fragments   []string                                 `json:"fragments"`
}

// AnnotationsPdfLocateCasesClaimsItem is claims_item of
// AnnotationsPdfLocateCases's model.
type AnnotationsPdfLocateCasesClaimsItem struct {
	Why   string                          `json:"why"`
	Text  string                          `json:"text"`
	Claim string                          `json:"claim"`
	Spans []AnnotationsPdfLocateCasesSpan `json:"spans"`
}

// AnnotationsPdfLocateCasesLanded is landed of AnnotationsPdfLocateCases's
// model.
type AnnotationsPdfLocateCasesLanded struct {
	Page int     `json:"page"`
	X    float64 `json:"x"`
	Y    float64 `json:"y"`
}

// AnnotationsPdfLocateCasesLandingItem is landing_item of
// AnnotationsPdfLocateCases's model.
type AnnotationsPdfLocateCasesLandingItem struct {
	Why    string                          `json:"why"`
	Text   string                          `json:"text"`
	Items  []json.RawMessage               `json:"items"`
	Claim  string                          `json:"claim"`
	Landed AnnotationsPdfLocateCasesLanded `json:"landed"`
	Span   *AnnotationsPdfLocateCasesSpan  `json:"span"`
}

// AnnotationsPdfLocateCases is the table, as its schema's model states it.
type AnnotationsPdfLocateCases struct {
	Comment string                                 `json:"$comment"`
	Cases   []AnnotationsPdfLocateCasesCasesItem   `json:"cases"`
	Claims  []AnnotationsPdfLocateCasesClaimsItem  `json:"claims"`
	Landing []AnnotationsPdfLocateCasesLandingItem `json:"landing"`
}

// AnnotationsReaderCasesReads is reads of AnnotationsReaderCases's model.
type AnnotationsReaderCasesReads struct {
	BodySource          *string         `json:"bodySource"`
	IsBodyResolved      bool            `json:"isBodyResolved"`
	TargetSource        string          `json:"targetSource"`
	TargetSelector      json.RawMessage `json:"targetSelector"`
	IsHighlight         bool            `json:"isHighlight"`
	IsReference         bool            `json:"isReference"`
	IsAssessment        bool            `json:"isAssessment"`
	IsComment           bool            `json:"isComment"`
	IsTag               bool            `json:"isTag"`
	CommentText         *string         `json:"commentText"`
	IsStubReference     bool            `json:"isStubReference"`
	IsResolvedReference bool            `json:"isResolvedReference"`
	ExactText           string          `json:"exactText"`
	AnnotationExactText string          `json:"annotationExactText"`
	TextQuoteSelector   json.RawMessage `json:"textQuoteSelector"`
	EntityTypes         []string        `json:"entityTypes"`
	TagCategory         *string         `json:"tagCategory"`
	TagSchemaId         *string         `json:"tagSchemaId"`
}

// AnnotationsReaderCasesCasesItem is cases_item of AnnotationsReaderCases's
// model.
type AnnotationsReaderCasesCasesItem struct {
	Why        string                      `json:"why"`
	Annotation json.RawMessage             `json:"annotation"`
	Reads      AnnotationsReaderCasesReads `json:"reads"`
}

// AnnotationsReaderCases is the table, as its schema's model states it.
type AnnotationsReaderCases struct {
	Comment string                            `json:"$comment"`
	Readers []string                          `json:"readers"`
	Cases   []AnnotationsReaderCasesCasesItem `json:"cases"`
}

// AnnotationsReconcileCasesCasesItem is cases_item of
// AnnotationsReconcileCases's model.
type AnnotationsReconcileCasesCasesItem struct {
	Why        string          `json:"why"`
	Text       string          `json:"text"`
	Quoted     json.RawMessage `json:"quoted"`
	Reconciled json.RawMessage `json:"reconciled"`
}

// AnnotationsReconcileCases is the table, as its schema's model states it.
type AnnotationsReconcileCases struct {
	Comment string                               `json:"$comment"`
	Cases   []AnnotationsReconcileCasesCasesItem `json:"cases"`
}

// AnnotationsRegionCasesRect is rect of AnnotationsRegionCases's model.
type AnnotationsRegionCasesRect struct {
	X      float64 `json:"x"`
	Y      float64 `json:"y"`
	Width  float64 `json:"width"`
	Height float64 `json:"height"`
}

// AnnotationsRegionCasesCircle is circle of AnnotationsRegionCases's model.
type AnnotationsRegionCasesCircle struct {
	Cx float64 `json:"cx"`
	Cy float64 `json:"cy"`
	R  float64 `json:"r"`
}

// AnnotationsRegionCasesPointsItem is points_item of AnnotationsRegionCases's
// model.
type AnnotationsRegionCasesPointsItem struct {
	X float64 `json:"x"`
	Y float64 `json:"y"`
}

// AnnotationsRegionCasesPolygon is polygon of AnnotationsRegionCases's model.
type AnnotationsRegionCasesPolygon struct {
	Points []AnnotationsRegionCasesPointsItem `json:"points"`
}

// AnnotationsRegionCasesShape is shape of AnnotationsRegionCases's model: one
// of its members, the field of the one it is set.
type AnnotationsRegionCasesShape struct {
	Rect    *AnnotationsRegionCasesRect
	Circle  *AnnotationsRegionCasesCircle
	Polygon *AnnotationsRegionCasesPolygon
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *AnnotationsRegionCasesShape) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"x", "y", "width", "height"}, stated: []string{"x", "y", "width", "height"}, into: &v.Rect},
		{kind: kindObject, required: []string{"cx", "cy", "r"}, stated: []string{"cx", "cy", "r"}, into: &v.Circle},
		{kind: kindObject, required: []string{"points"}, stated: []string{"points"}, into: &v.Polygon},
	})
}

// AnnotationsRegionCasesShapesItem is shapes_item of AnnotationsRegionCases's
// model.
type AnnotationsRegionCasesShapesItem struct {
	Why   string                       `json:"why"`
	Svg   string                       `json:"svg"`
	Shape *AnnotationsRegionCasesShape `json:"shape"`
}

// AnnotationsRegionCasesWrittenItem is written_item of
// AnnotationsRegionCases's model.
type AnnotationsRegionCasesWrittenItem struct {
	Why   string                      `json:"why"`
	Shape AnnotationsRegionCasesShape `json:"shape"`
	Svg   string                      `json:"svg"`
}

// AnnotationsRegionCases is the table, as its schema's model states it.
type AnnotationsRegionCases struct {
	Comment string                              `json:"$comment"`
	Shapes  []AnnotationsRegionCasesShapesItem  `json:"shapes"`
	Written []AnnotationsRegionCasesWrittenItem `json:"written"`
}

// AnnotationsSvgSizeCasesSize is size of AnnotationsSvgSizeCases's model.
type AnnotationsSvgSizeCasesSize struct {
	Width  float64 `json:"width"`
	Height float64 `json:"height"`
}

// AnnotationsSvgSizeCasesCasesItem is cases_item of AnnotationsSvgSizeCases's
// model.
type AnnotationsSvgSizeCasesCasesItem struct {
	Why     string                      `json:"why"`
	Width   *string                     `json:"width"`
	Height  *string                     `json:"height"`
	ViewBox *string                     `json:"viewBox"`
	Size    AnnotationsSvgSizeCasesSize `json:"size"`
}

// AnnotationsSvgSizeCases is the table, as its schema's model states it.
type AnnotationsSvgSizeCases struct {
	Comment string                             `json:"$comment"`
	Cases   []AnnotationsSvgSizeCasesCasesItem `json:"cases"`
}

// AnnotationsTextUnderCasesPdfCoordinate is pdf_coordinate of
// AnnotationsTextUnderCases's model.
type AnnotationsTextUnderCasesPdfCoordinate struct {
	Page   int     `json:"page"`
	X      float64 `json:"x"`
	Y      float64 `json:"y"`
	Width  float64 `json:"width"`
	Height float64 `json:"height"`
}

// AnnotationsTextUnderCasesAnswered is answered of
// AnnotationsTextUnderCases's model.
type AnnotationsTextUnderCasesAnswered struct {
	Why      string                                 `json:"why"`
	Anchored json.RawMessage                        `json:"anchored"`
	Rect     AnnotationsTextUnderCasesPdfCoordinate `json:"rect"`
	Under    string                                 `json:"under"`
}

// AnnotationsTextUnderCasesRefused is refused of AnnotationsTextUnderCases's
// model.
type AnnotationsTextUnderCasesRefused struct {
	Why      string                                 `json:"why"`
	Anchored json.RawMessage                        `json:"anchored"`
	Rect     AnnotationsTextUnderCasesPdfCoordinate `json:"rect"`
	Refused  string                                 `json:"refused"`
}

// AnnotationsTextUnderCasesCasesItem is cases_item of
// AnnotationsTextUnderCases's model: one of its members, the field of the one
// it is set.
type AnnotationsTextUnderCasesCasesItem struct {
	Answered *AnnotationsTextUnderCasesAnswered
	Refused  *AnnotationsTextUnderCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *AnnotationsTextUnderCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "anchored", "rect", "under"}, stated: []string{"why", "anchored", "rect", "under"}, into: &v.Answered},
		{kind: kindObject, required: []string{"why", "anchored", "rect", "refused"}, stated: []string{"why", "anchored", "rect", "refused"}, into: &v.Refused},
	})
}

// AnnotationsTextUnderCases is the table, as its schema's model states it.
type AnnotationsTextUnderCases struct {
	Comment string                               `json:"$comment"`
	Cases   []AnnotationsTextUnderCasesCasesItem `json:"cases"`
}

// ArchivistAcceptCasesRepresentationRel is representation_rel of
// ArchivistAcceptCases's model.
type ArchivistAcceptCasesRepresentationRel string

// The values of ArchivistAcceptCasesRepresentationRel.
const (
	ArchivistAcceptCasesRepresentationRelDisplay      ArchivistAcceptCasesRepresentationRel = "display"
	ArchivistAcceptCasesRepresentationRelSource       ArchivistAcceptCasesRepresentationRel = "source"
	ArchivistAcceptCasesRepresentationRelThumbnail    ArchivistAcceptCasesRepresentationRel = "thumbnail"
	ArchivistAcceptCasesRepresentationRelPreview      ArchivistAcceptCasesRepresentationRel = "preview"
	ArchivistAcceptCasesRepresentationRelOptimized    ArchivistAcceptCasesRepresentationRel = "optimized"
	ArchivistAcceptCasesRepresentationRelAnchoredText ArchivistAcceptCasesRepresentationRel = "anchored-text"
	ArchivistAcceptCasesRepresentationRelOther        ArchivistAcceptCasesRepresentationRel = "other"
)

// Valid is whether e is one of ArchivistAcceptCasesRepresentationRel's
// values.
func (e ArchivistAcceptCasesRepresentationRel) Valid() bool {
	switch e {
	case ArchivistAcceptCasesRepresentationRelDisplay, ArchivistAcceptCasesRepresentationRelSource, ArchivistAcceptCasesRepresentationRelThumbnail, ArchivistAcceptCasesRepresentationRelPreview, ArchivistAcceptCasesRepresentationRelOptimized, ArchivistAcceptCasesRepresentationRelAnchoredText, ArchivistAcceptCasesRepresentationRelOther:
		return true
	}
	return false
}

// ArchivistAcceptCasesRepresentationsItem is representations_item of
// ArchivistAcceptCases's model.
type ArchivistAcceptCasesRepresentationsItem struct {
	Name      string                                `json:"name"`
	Rel       ArchivistAcceptCasesRepresentationRel `json:"rel"`
	MediaType string                                `json:"mediaType"`
}

// ArchivistAcceptCasesGiven is given of ArchivistAcceptCases's model.
type ArchivistAcceptCasesGiven struct {
	Given string `json:"given"`
}

// ArchivistAcceptCasesDescribed is described of ArchivistAcceptCases's model.
type ArchivistAcceptCasesDescribed struct {
	Described bool `json:"described"`
}

// ArchivistAcceptCasesRepresentationNotAcceptableCode is
// representation_not_acceptable_code of ArchivistAcceptCases's model.
type ArchivistAcceptCasesRepresentationNotAcceptableCode string

// The values of ArchivistAcceptCasesRepresentationNotAcceptableCode.
const (
	ArchivistAcceptCasesRepresentationNotAcceptableCodeNotYet     ArchivistAcceptCasesRepresentationNotAcceptableCode = "not-yet"
	ArchivistAcceptCasesRepresentationNotAcceptableCodeNoSuchType ArchivistAcceptCasesRepresentationNotAcceptableCode = "no-such-type"
)

// Valid is whether e is one of
// ArchivistAcceptCasesRepresentationNotAcceptableCode's values.
func (e ArchivistAcceptCasesRepresentationNotAcceptableCode) Valid() bool {
	switch e {
	case ArchivistAcceptCasesRepresentationNotAcceptableCodeNotYet, ArchivistAcceptCasesRepresentationNotAcceptableCodeNoSuchType:
		return true
	}
	return false
}

// ArchivistAcceptCasesRefused is refused of ArchivistAcceptCases's model.
type ArchivistAcceptCasesRefused struct {
	Refused ArchivistAcceptCasesRepresentationNotAcceptableCode `json:"refused"`
}

// ArchivistAcceptCasesAnswer is answer of ArchivistAcceptCases's model: one
// of its members, the field of the one it is set.
type ArchivistAcceptCasesAnswer struct {
	Given     *ArchivistAcceptCasesGiven
	Described *ArchivistAcceptCasesDescribed
	Refused   *ArchivistAcceptCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ArchivistAcceptCasesAnswer) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"given"}, stated: []string{"given"}, into: &v.Given},
		{kind: kindObject, required: []string{"described"}, stated: []string{"described"}, fixed: map[string]string{"described": "true"}, into: &v.Described},
		{kind: kindObject, required: []string{"refused"}, stated: []string{"refused"}, into: &v.Refused},
	})
}

// ArchivistAcceptCasesCasesItem is cases_item of ArchivistAcceptCases's
// model.
type ArchivistAcceptCasesCasesItem struct {
	Why             string                                    `json:"why"`
	Representations []ArchivistAcceptCasesRepresentationsItem `json:"representations"`
	Accept          []string                                  `json:"accept"`
	Answer          ArchivistAcceptCasesAnswer                `json:"answer"`
}

// ArchivistAcceptCases is the table, as its schema's model states it.
type ArchivistAcceptCases struct {
	Comment string                          `json:"$comment"`
	Cases   []ArchivistAcceptCasesCasesItem `json:"cases"`
}

// ArchivistAskCasesAsked is asked of ArchivistAskCases's model.
type ArchivistAskCasesAsked struct {
	Operation string          `json:"operation"`
	UserId    string          `json:"userId"`
	Payload   json.RawMessage `json:"payload"`
}

// ArchivistAskCasesRecordedItem is recorded_item of ArchivistAskCases's
// model.
type ArchivistAskCasesRecordedItem struct {
	Type       string          `json:"type"`
	UserId     string          `json:"userId"`
	Instrument json.RawMessage `json:"instrument,omitempty"`
	Payload    json.RawMessage `json:"payload"`
}

// ArchivistAskCasesRecorded is recorded of ArchivistAskCases's model.
type ArchivistAskCasesRecorded struct {
	Recorded []ArchivistAskCasesRecordedItem `json:"recorded"`
}

// ArchivistAskCasesRefused is refused of ArchivistAskCases's model.
type ArchivistAskCasesRefused struct {
	Refusal string            `json:"refusal"`
	Filled  map[string]string `json:"filled"`
}

// ArchivistAskCasesComesTo is comes_to of ArchivistAskCases's model: one of
// its members, the field of the one it is set.
type ArchivistAskCasesComesTo struct {
	Recorded *ArchivistAskCasesRecorded
	Refused  *ArchivistAskCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ArchivistAskCasesComesTo) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"recorded"}, stated: []string{"recorded"}, into: &v.Recorded},
		{kind: kindObject, required: []string{"refusal", "filled"}, stated: []string{"refusal", "filled"}, into: &v.Refused},
	})
}

// ArchivistAskCasesCasesItem is cases_item of ArchivistAskCases's model.
type ArchivistAskCasesCasesItem struct {
	Why     string                   `json:"why"`
	Events  []json.RawMessage        `json:"events"`
	Asked   ArchivistAskCasesAsked   `json:"asked"`
	ComesTo ArchivistAskCasesComesTo `json:"comesTo"`
}

// ArchivistAskCases is the table, as its schema's model states it.
type ArchivistAskCases struct {
	Comment   string                       `json:"$comment"`
	Resources []json.RawMessage            `json:"resources"`
	Cases     []ArchivistAskCasesCasesItem `json:"cases"`
}

// ArchivistConversationFileCasesMessagesItem is messages_item of
// ArchivistConversationFileCases's model.
type ArchivistConversationFileCasesMessagesItem struct {
	Why            string `json:"why"`
	ConversationId string `json:"conversationId"`
	TurnId         string `json:"turnId"`
	ResourceId     string `json:"resourceId"`
}

// ArchivistConversationFileCasesGivenTextKind is given_text_kind of
// ArchivistConversationFileCases's model.
type ArchivistConversationFileCasesGivenTextKind string

// The values of ArchivistConversationFileCasesGivenTextKind.
const (
	ArchivistConversationFileCasesGivenTextKindInstructions    ArchivistConversationFileCasesGivenTextKind = "instructions"
	ArchivistConversationFileCasesGivenTextKindToolDefinitions ArchivistConversationFileCasesGivenTextKind = "tool-definitions"
)

// Valid is whether e is one of ArchivistConversationFileCasesGivenTextKind's
// values.
func (e ArchivistConversationFileCasesGivenTextKind) Valid() bool {
	switch e {
	case ArchivistConversationFileCasesGivenTextKindInstructions, ArchivistConversationFileCasesGivenTextKindToolDefinitions:
		return true
	}
	return false
}

// ArchivistConversationFileCasesGivenItem is given_item of
// ArchivistConversationFileCases's model.
type ArchivistConversationFileCasesGivenItem struct {
	Why             string                                      `json:"why"`
	MadeAs          ArchivistConversationFileCasesGivenTextKind `json:"madeAs"`
	Sent            string                                      `json:"sent"`
	Kept            string                                      `json:"kept"`
	Name            string                                      `json:"name"`
	Format          string                                      `json:"format"`
	ContentChecksum string                                      `json:"contentChecksum"`
	ResourceId      string                                      `json:"resourceId"`
}

// ArchivistConversationFileCases is the table, as its schema's model states
// it.
type ArchivistConversationFileCases struct {
	Comment  string                                       `json:"$comment"`
	Messages []ArchivistConversationFileCasesMessagesItem `json:"messages"`
	Given    []ArchivistConversationFileCasesGivenItem    `json:"given"`
}

// ArchivistEventRuleCasesView is view of ArchivistEventRuleCases's model.
type ArchivistEventRuleCasesView struct {
	View json.RawMessage `json:"view"`
}

// ArchivistEventRuleCasesVocabulary is vocabulary of
// ArchivistEventRuleCases's model.
type ArchivistEventRuleCasesVocabulary struct {
	EntityTypes json.RawMessage `json:"entityTypes"`
	TagSchemas  json.RawMessage `json:"tagSchemas"`
}

// ArchivistEventRuleCasesConversation is conversation of
// ArchivistEventRuleCases's model.
type ArchivistEventRuleCasesConversation struct {
	Conversation json.RawMessage   `json:"conversation"`
	Runs         []json.RawMessage `json:"runs"`
}

// ArchivistEventRuleCasesMisfit is misfit of ArchivistEventRuleCases's model.
type ArchivistEventRuleCasesMisfit struct {
	DoesNotFit bool `json:"doesNotFit"`
}

// ArchivistEventRuleCasesComesTo is comes_to of ArchivistEventRuleCases's
// model: one of its members, the field of the one it is set.
type ArchivistEventRuleCasesComesTo struct {
	View         *ArchivistEventRuleCasesView
	Vocabulary   *ArchivistEventRuleCasesVocabulary
	Conversation *ArchivistEventRuleCasesConversation
	Misfit       *ArchivistEventRuleCasesMisfit
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ArchivistEventRuleCasesComesTo) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"view"}, stated: []string{"view"}, into: &v.View},
		{kind: kindObject, required: []string{"entityTypes", "tagSchemas"}, stated: []string{"entityTypes", "tagSchemas"}, into: &v.Vocabulary},
		{kind: kindObject, required: []string{"conversation", "runs"}, stated: []string{"conversation", "runs"}, into: &v.Conversation},
		{kind: kindObject, required: []string{"doesNotFit"}, stated: []string{"doesNotFit"}, fixed: map[string]string{"doesNotFit": "true"}, into: &v.Misfit},
	})
}

// ArchivistEventRuleCasesCasesItem is cases_item of ArchivistEventRuleCases's
// model.
type ArchivistEventRuleCasesCasesItem struct {
	Why     string                         `json:"why"`
	Events  []json.RawMessage              `json:"events"`
	ComesTo ArchivistEventRuleCasesComesTo `json:"comesTo"`
}

// ArchivistEventRuleCases is the table, as its schema's model states it.
type ArchivistEventRuleCases struct {
	Comment string                             `json:"$comment"`
	Cases   []ArchivistEventRuleCasesCasesItem `json:"cases"`
}

// ArchivistExampleCasesContentItem is content_item of ArchivistExampleCases's
// model.
type ArchivistExampleCasesContentItem struct {
	Path string `json:"path"`
	Text string `json:"text"`
}

// ArchivistExampleCasesFilesItem is files_item of ArchivistExampleCases's
// model.
type ArchivistExampleCasesFilesItem struct {
	Path  string          `json:"path"`
	Text  string          `json:"text"`
	Value json.RawMessage `json:"value,omitempty"`
}

// ArchivistExampleCasesDerivedItem is derived_item of ArchivistExampleCases's
// model.
type ArchivistExampleCasesDerivedItem struct {
	Path  string          `json:"path"`
	Value json.RawMessage `json:"value"`
}

// ArchivistExampleCasesConversationsItem is conversations_item of
// ArchivistExampleCases's model.
type ArchivistExampleCasesConversationsItem struct {
	Conversation json.RawMessage   `json:"conversation"`
	Runs         []json.RawMessage `json:"runs"`
}

// ArchivistExampleCasesCasesItem is cases_item of ArchivistExampleCases's
// model.
type ArchivistExampleCasesCasesItem struct {
	Why           string                                   `json:"why"`
	Content       []ArchivistExampleCasesContentItem       `json:"content"`
	Files         []ArchivistExampleCasesFilesItem         `json:"files"`
	Derived       []ArchivistExampleCasesDerivedItem       `json:"derived"`
	Conversations []ArchivistExampleCasesConversationsItem `json:"conversations"`
}

// ArchivistExampleCases is the table, as its schema's model states it.
type ArchivistExampleCases struct {
	Comment string                           `json:"$comment"`
	Cases   []ArchivistExampleCasesCasesItem `json:"cases"`
}

// ArchivistLeanAskCasesArchivistAskCasesAsked is archivist_ask_cases_asked of
// ArchivistLeanAskCases's model.
type ArchivistLeanAskCasesArchivistAskCasesAsked struct {
	Operation string          `json:"operation"`
	UserId    string          `json:"userId"`
	Payload   json.RawMessage `json:"payload"`
}

// ArchivistLeanAskCasesArchivistAskCasesRecordedItem is
// archivist_ask_cases_recorded_item of ArchivistLeanAskCases's model.
type ArchivistLeanAskCasesArchivistAskCasesRecordedItem struct {
	Type       string          `json:"type"`
	UserId     string          `json:"userId"`
	Instrument json.RawMessage `json:"instrument,omitempty"`
	Payload    json.RawMessage `json:"payload"`
}

// ArchivistLeanAskCasesRecorded is recorded of ArchivistLeanAskCases's model.
type ArchivistLeanAskCasesRecorded struct {
	Recorded []ArchivistLeanAskCasesArchivistAskCasesRecordedItem `json:"recorded"`
}

// ArchivistLeanAskCasesRefused is refused of ArchivistLeanAskCases's model.
type ArchivistLeanAskCasesRefused struct {
	Refusal string            `json:"refusal"`
	Filled  map[string]string `json:"filled"`
}

// ArchivistLeanAskCasesArchivistAskCasesComesTo is
// archivist_ask_cases_comes_to of ArchivistLeanAskCases's model: one of its
// members, the field of the one it is set.
type ArchivistLeanAskCasesArchivistAskCasesComesTo struct {
	Recorded *ArchivistLeanAskCasesRecorded
	Refused  *ArchivistLeanAskCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ArchivistLeanAskCasesArchivistAskCasesComesTo) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"recorded"}, stated: []string{"recorded"}, into: &v.Recorded},
		{kind: kindObject, required: []string{"refusal", "filled"}, stated: []string{"refusal", "filled"}, into: &v.Refused},
	})
}

// ArchivistLeanAskCasesCasesItem is cases_item of ArchivistLeanAskCases's
// model.
type ArchivistLeanAskCasesCasesItem struct {
	Why     string                                        `json:"why"`
	Axioms  []string                                      `json:"axioms"`
	Events  []json.RawMessage                             `json:"events"`
	Asked   ArchivistLeanAskCasesArchivistAskCasesAsked   `json:"asked"`
	ComesTo ArchivistLeanAskCasesArchivistAskCasesComesTo `json:"comesTo"`
}

// ArchivistLeanAskCases is the table, as its schema's model states it.
type ArchivistLeanAskCases struct {
	Comment string                           `json:"$comment"`
	Cases   []ArchivistLeanAskCasesCasesItem `json:"cases"`
}

// ArchivistLeanEventRuleCasesView is view of ArchivistLeanEventRuleCases's
// model.
type ArchivistLeanEventRuleCasesView struct {
	View json.RawMessage `json:"view"`
}

// ArchivistLeanEventRuleCasesVocabulary is vocabulary of
// ArchivistLeanEventRuleCases's model.
type ArchivistLeanEventRuleCasesVocabulary struct {
	EntityTypes json.RawMessage `json:"entityTypes"`
	TagSchemas  json.RawMessage `json:"tagSchemas"`
}

// ArchivistLeanEventRuleCasesConversation is conversation of
// ArchivistLeanEventRuleCases's model.
type ArchivistLeanEventRuleCasesConversation struct {
	Conversation json.RawMessage   `json:"conversation"`
	Runs         []json.RawMessage `json:"runs"`
}

// ArchivistLeanEventRuleCasesMisfit is misfit of
// ArchivistLeanEventRuleCases's model.
type ArchivistLeanEventRuleCasesMisfit struct {
	DoesNotFit bool `json:"doesNotFit"`
}

// ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo is
// archivist_event_rule_cases_comes_to of ArchivistLeanEventRuleCases's model:
// one of its members, the field of the one it is set.
type ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo struct {
	View         *ArchivistLeanEventRuleCasesView
	Vocabulary   *ArchivistLeanEventRuleCasesVocabulary
	Conversation *ArchivistLeanEventRuleCasesConversation
	Misfit       *ArchivistLeanEventRuleCasesMisfit
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"view"}, stated: []string{"view"}, into: &v.View},
		{kind: kindObject, required: []string{"entityTypes", "tagSchemas"}, stated: []string{"entityTypes", "tagSchemas"}, into: &v.Vocabulary},
		{kind: kindObject, required: []string{"conversation", "runs"}, stated: []string{"conversation", "runs"}, into: &v.Conversation},
		{kind: kindObject, required: []string{"doesNotFit"}, stated: []string{"doesNotFit"}, fixed: map[string]string{"doesNotFit": "true"}, into: &v.Misfit},
	})
}

// ArchivistLeanEventRuleCasesCasesItem is cases_item of
// ArchivistLeanEventRuleCases's model.
type ArchivistLeanEventRuleCasesCasesItem struct {
	Why     string                                                    `json:"why"`
	Axioms  []string                                                  `json:"axioms"`
	Events  []json.RawMessage                                         `json:"events"`
	ComesTo ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo `json:"comesTo"`
}

// ArchivistLeanEventRuleCases is the table, as its schema's model states it.
type ArchivistLeanEventRuleCases struct {
	Comment string                                 `json:"$comment"`
	Cases   []ArchivistLeanEventRuleCasesCasesItem `json:"cases"`
}

// ArchivistShardCasesCasesItem is cases_item of ArchivistShardCases's model.
type ArchivistShardCasesCasesItem struct {
	Why   string `json:"why"`
	Key   string `json:"key"`
	Shard string `json:"shard"`
}

// ArchivistShardCases is the table, as its schema's model states it.
type ArchivistShardCases struct {
	Comment string                         `json:"$comment"`
	Cases   []ArchivistShardCasesCasesItem `json:"cases"`
}

// BusAnswerCasesOperationName is operation_name of BusAnswerCases's model.
type BusAnswerCasesOperationName string

// The values of BusAnswerCasesOperationName.
const (
	BusAnswerCasesOperationNameBindUpdateBody                   BusAnswerCasesOperationName = "bind:update-body"
	BusAnswerCasesOperationNameBrowseResourceRequested          BusAnswerCasesOperationName = "browse:resource-requested"
	BusAnswerCasesOperationNameBrowseResourcesRequested         BusAnswerCasesOperationName = "browse:resources-requested"
	BusAnswerCasesOperationNameBrowseAnnotationRequested        BusAnswerCasesOperationName = "browse:annotation-requested"
	BusAnswerCasesOperationNameBrowseAnnotationHistoryRequested BusAnswerCasesOperationName = "browse:annotation-history-requested"
	BusAnswerCasesOperationNameBrowseEventsRequested            BusAnswerCasesOperationName = "browse:events-requested"
	BusAnswerCasesOperationNameBrowseEntityTypesRequested       BusAnswerCasesOperationName = "browse:entity-types-requested"
	BusAnswerCasesOperationNameBrowseTagSchemasRequested        BusAnswerCasesOperationName = "browse:tag-schemas-requested"
	BusAnswerCasesOperationNameBrowseEnginesRequested           BusAnswerCasesOperationName = "browse:engines-requested"
	BusAnswerCasesOperationNameBrowseProfilesRequested          BusAnswerCasesOperationName = "browse:profiles-requested"
	BusAnswerCasesOperationNameBrowseKbRequested                BusAnswerCasesOperationName = "browse:kb-requested"
	BusAnswerCasesOperationNameBrowseDirectoryRequested         BusAnswerCasesOperationName = "browse:directory-requested"
	BusAnswerCasesOperationNameBrowseConversationsRequested     BusAnswerCasesOperationName = "browse:conversations-requested"
	BusAnswerCasesOperationNameFrameAddEntityType               BusAnswerCasesOperationName = "frame:add-entity-type"
	BusAnswerCasesOperationNameFrameAddTagSchema                BusAnswerCasesOperationName = "frame:add-tag-schema"
	BusAnswerCasesOperationNameGatherRequested                  BusAnswerCasesOperationName = "gather:requested"
	BusAnswerCasesOperationNameGatherResourceRequested          BusAnswerCasesOperationName = "gather:resource-requested"
	BusAnswerCasesOperationNameGatherSummaryRequested           BusAnswerCasesOperationName = "gather:summary-requested"
	BusAnswerCasesOperationNameGatherReferencedByRequested      BusAnswerCasesOperationName = "gather:referenced-by-requested"
	BusAnswerCasesOperationNameGatherLimitsRequested            BusAnswerCasesOperationName = "gather:limits-requested"
	BusAnswerCasesOperationNameJobCreate                        BusAnswerCasesOperationName = "job:create"
	BusAnswerCasesOperationNameJobAsk                           BusAnswerCasesOperationName = "job:ask"
	BusAnswerCasesOperationNameJobStatusRequested               BusAnswerCasesOperationName = "job:status-requested"
	BusAnswerCasesOperationNameJobListRequested                 BusAnswerCasesOperationName = "job:list-requested"
	BusAnswerCasesOperationNameJobTake                          BusAnswerCasesOperationName = "job:take"
	BusAnswerCasesOperationNameJobClaim                         BusAnswerCasesOperationName = "job:claim"
	BusAnswerCasesOperationNameJobSettle                        BusAnswerCasesOperationName = "job:settle"
	BusAnswerCasesOperationNameJobCancelRequested               BusAnswerCasesOperationName = "job:cancel-requested"
	BusAnswerCasesOperationNameJobRegisterWorkers               BusAnswerCasesOperationName = "job:register-workers"
	BusAnswerCasesOperationNameJobWorkersRequested              BusAnswerCasesOperationName = "job:workers-requested"
	BusAnswerCasesOperationNameJobAppend                        BusAnswerCasesOperationName = "job:append"
	BusAnswerCasesOperationNameConversationStartRun             BusAnswerCasesOperationName = "conversation:start-run"
	BusAnswerCasesOperationNameConversationCallTools            BusAnswerCasesOperationName = "conversation:call-tools"
	BusAnswerCasesOperationNameConversationReturnTool           BusAnswerCasesOperationName = "conversation:return-tool"
	BusAnswerCasesOperationNameConversationEndRun               BusAnswerCasesOperationName = "conversation:end-run"
	BusAnswerCasesOperationNameMarkCreateRequest                BusAnswerCasesOperationName = "mark:create-request"
	BusAnswerCasesOperationNameMarkCommit                       BusAnswerCasesOperationName = "mark:commit"
	BusAnswerCasesOperationNameMarkDelete                       BusAnswerCasesOperationName = "mark:delete"
	BusAnswerCasesOperationNameMarkArchive                      BusAnswerCasesOperationName = "mark:archive"
	BusAnswerCasesOperationNameMarkUnarchive                    BusAnswerCasesOperationName = "mark:unarchive"
	BusAnswerCasesOperationNameMarkUpdateEntityTypes            BusAnswerCasesOperationName = "mark:update-entity-types"
	BusAnswerCasesOperationNameMarkNameConversation             BusAnswerCasesOperationName = "mark:name-conversation"
	BusAnswerCasesOperationNameMatchSearchRequested             BusAnswerCasesOperationName = "match:search-requested"
	BusAnswerCasesOperationNameMatchResourcesRequested          BusAnswerCasesOperationName = "match:resources-requested"
	BusAnswerCasesOperationNameMatchLimitsRequested             BusAnswerCasesOperationName = "match:limits-requested"
	BusAnswerCasesOperationNameWeaveRebuild                     BusAnswerCasesOperationName = "weave:rebuild"
	BusAnswerCasesOperationNameYieldCreate                      BusAnswerCasesOperationName = "yield:create"
	BusAnswerCasesOperationNameYieldClonePersist                BusAnswerCasesOperationName = "yield:clone-persist"
	BusAnswerCasesOperationNameYieldUpdate                      BusAnswerCasesOperationName = "yield:update"
	BusAnswerCasesOperationNameYieldCloneCreate                 BusAnswerCasesOperationName = "yield:clone-create"
	BusAnswerCasesOperationNameYieldCloneResourceRequested      BusAnswerCasesOperationName = "yield:clone-resource-requested"
	BusAnswerCasesOperationNameYieldCloneTokenRequested         BusAnswerCasesOperationName = "yield:clone-token-requested"
	BusAnswerCasesOperationNameYieldAddTurn                     BusAnswerCasesOperationName = "yield:add-turn"
)

// Valid is whether e is one of BusAnswerCasesOperationName's values.
func (e BusAnswerCasesOperationName) Valid() bool {
	switch e {
	case BusAnswerCasesOperationNameBindUpdateBody, BusAnswerCasesOperationNameBrowseResourceRequested, BusAnswerCasesOperationNameBrowseResourcesRequested, BusAnswerCasesOperationNameBrowseAnnotationRequested, BusAnswerCasesOperationNameBrowseAnnotationHistoryRequested, BusAnswerCasesOperationNameBrowseEventsRequested, BusAnswerCasesOperationNameBrowseEntityTypesRequested, BusAnswerCasesOperationNameBrowseTagSchemasRequested, BusAnswerCasesOperationNameBrowseEnginesRequested, BusAnswerCasesOperationNameBrowseProfilesRequested, BusAnswerCasesOperationNameBrowseKbRequested, BusAnswerCasesOperationNameBrowseDirectoryRequested, BusAnswerCasesOperationNameBrowseConversationsRequested, BusAnswerCasesOperationNameFrameAddEntityType, BusAnswerCasesOperationNameFrameAddTagSchema, BusAnswerCasesOperationNameGatherRequested, BusAnswerCasesOperationNameGatherResourceRequested, BusAnswerCasesOperationNameGatherSummaryRequested, BusAnswerCasesOperationNameGatherReferencedByRequested, BusAnswerCasesOperationNameGatherLimitsRequested, BusAnswerCasesOperationNameJobCreate, BusAnswerCasesOperationNameJobAsk, BusAnswerCasesOperationNameJobStatusRequested, BusAnswerCasesOperationNameJobListRequested, BusAnswerCasesOperationNameJobTake, BusAnswerCasesOperationNameJobClaim, BusAnswerCasesOperationNameJobSettle, BusAnswerCasesOperationNameJobCancelRequested, BusAnswerCasesOperationNameJobRegisterWorkers, BusAnswerCasesOperationNameJobWorkersRequested, BusAnswerCasesOperationNameJobAppend, BusAnswerCasesOperationNameConversationStartRun, BusAnswerCasesOperationNameConversationCallTools, BusAnswerCasesOperationNameConversationReturnTool, BusAnswerCasesOperationNameConversationEndRun, BusAnswerCasesOperationNameMarkCreateRequest, BusAnswerCasesOperationNameMarkCommit, BusAnswerCasesOperationNameMarkDelete, BusAnswerCasesOperationNameMarkArchive, BusAnswerCasesOperationNameMarkUnarchive, BusAnswerCasesOperationNameMarkUpdateEntityTypes, BusAnswerCasesOperationNameMarkNameConversation, BusAnswerCasesOperationNameMatchSearchRequested, BusAnswerCasesOperationNameMatchResourcesRequested, BusAnswerCasesOperationNameMatchLimitsRequested, BusAnswerCasesOperationNameWeaveRebuild, BusAnswerCasesOperationNameYieldCreate, BusAnswerCasesOperationNameYieldClonePersist, BusAnswerCasesOperationNameYieldUpdate, BusAnswerCasesOperationNameYieldCloneCreate, BusAnswerCasesOperationNameYieldCloneResourceRequested, BusAnswerCasesOperationNameYieldCloneTokenRequested, BusAnswerCasesOperationNameYieldAddTurn:
		return true
	}
	return false
}

// BusAnswerCasesBusFrame is bus_frame of BusAnswerCases's model.
type BusAnswerCasesBusFrame struct {
	Channel       string          `json:"channel"`
	CorrelationId *string         `json:"correlationId,omitempty"`
	Payload       json.RawMessage `json:"payload"`
	Scope         *string         `json:"scope,omitempty"`
}

// BusAnswerCasesAnswers is answers of BusAnswerCases's model.
type BusAnswerCasesAnswers struct {
	Answers json.RawMessage `json:"answers"`
}

// BusAnswerCasesFails is fails of BusAnswerCases's model.
type BusAnswerCasesFails struct {
	Fails json.RawMessage `json:"fails"`
}

// BusAnswerCasesRaises is raises of BusAnswerCases's model.
type BusAnswerCasesRaises struct {
	Raises string `json:"raises"`
}

// BusAnswerCasesHandled is handled of BusAnswerCases's model: one of its
// members, the field of the one it is set.
type BusAnswerCasesHandled struct {
	Answers *BusAnswerCasesAnswers
	Fails   *BusAnswerCasesFails
	Raises  *BusAnswerCasesRaises
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *BusAnswerCasesHandled) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"answers"}, stated: []string{"answers"}, into: &v.Answers},
		{kind: kindObject, required: []string{"fails"}, stated: []string{"fails"}, into: &v.Fails},
		{kind: kindObject, required: []string{"raises"}, stated: []string{"raises"}, into: &v.Raises},
	})
}

// BusAnswerCasesCasesItem is cases_item of BusAnswerCases's model.
type BusAnswerCasesCasesItem struct {
	Why       string                      `json:"why"`
	Operation BusAnswerCasesOperationName `json:"operation"`
	Frame     BusAnswerCasesBusFrame      `json:"frame"`
	Handled   *BusAnswerCasesHandled      `json:"handled,omitempty"`
	Sends     *BusAnswerCasesBusFrame     `json:"sends"`
}

// BusAnswerCases is the table, as its schema's model states it.
type BusAnswerCases struct {
	Comment string                    `json:"$comment"`
	Cases   []BusAnswerCasesCasesItem `json:"cases"`
}

// BusEventIdCasesBusFrame is bus_frame of BusEventIdCases's model.
type BusEventIdCasesBusFrame struct {
	Channel       string          `json:"channel"`
	CorrelationId *string         `json:"correlationId,omitempty"`
	Payload       json.RawMessage `json:"payload"`
	Scope         *string         `json:"scope,omitempty"`
}

// BusEventIdCasesPersisted is persisted of BusEventIdCases's model.
type BusEventIdCasesPersisted struct {
	Persisted string `json:"persisted"`
}

// BusEventIdCasesReply is reply of BusEventIdCases's model.
type BusEventIdCasesReply struct {
	Reply string `json:"reply"`
}

// BusEventIdCasesEphemeral is ephemeral of BusEventIdCases's model.
type BusEventIdCasesEphemeral struct {
	Ephemeral bool `json:"ephemeral"`
}

// BusEventIdCasesId is id of BusEventIdCases's model: one of its members, the
// field of the one it is set.
type BusEventIdCasesId struct {
	Persisted *BusEventIdCasesPersisted
	Reply     *BusEventIdCasesReply
	Ephemeral *BusEventIdCasesEphemeral
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *BusEventIdCasesId) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"persisted"}, stated: []string{"persisted"}, into: &v.Persisted},
		{kind: kindObject, required: []string{"reply"}, stated: []string{"reply"}, into: &v.Reply},
		{kind: kindObject, required: []string{"ephemeral"}, stated: []string{"ephemeral"}, fixed: map[string]string{"ephemeral": "true"}, into: &v.Ephemeral},
	})
}

// BusEventIdCasesCasesItem is cases_item of BusEventIdCases's model.
type BusEventIdCasesCasesItem struct {
	Why   string                  `json:"why"`
	Frame BusEventIdCasesBusFrame `json:"frame"`
	Id    BusEventIdCasesId       `json:"id"`
}

// BusEventIdCases is the table, as its schema's model states it.
type BusEventIdCases struct {
	Comment string                     `json:"$comment"`
	Cases   []BusEventIdCasesCasesItem `json:"cases"`
}

// BusFrameCasesBusFrame is bus_frame of BusFrameCases's model.
type BusFrameCasesBusFrame struct {
	Channel       string          `json:"channel"`
	CorrelationId *string         `json:"correlationId,omitempty"`
	Payload       json.RawMessage `json:"payload"`
	Scope         *string         `json:"scope,omitempty"`
}

// BusFrameCasesDelivered is delivered of BusFrameCases's model.
type BusFrameCasesDelivered struct {
	Why   string                `json:"why"`
	Frame BusFrameCasesBusFrame `json:"frame"`
	Read  json.RawMessage       `json:"read,omitempty"`
}

// BusFrameCasesFrameRefusalReason is frame_refusal_reason of BusFrameCases's
// model.
type BusFrameCasesFrameRefusalReason string

// The values of BusFrameCasesFrameRefusalReason.
const (
	BusFrameCasesFrameRefusalReasonLacks     BusFrameCasesFrameRefusalReason = "lacks"
	BusFrameCasesFrameRefusalReasonMalformed BusFrameCasesFrameRefusalReason = "malformed"
)

// Valid is whether e is one of BusFrameCasesFrameRefusalReason's values.
func (e BusFrameCasesFrameRefusalReason) Valid() bool {
	switch e {
	case BusFrameCasesFrameRefusalReasonLacks, BusFrameCasesFrameRefusalReasonMalformed:
		return true
	}
	return false
}

// BusFrameCasesTold is told of BusFrameCases's model.
type BusFrameCasesTold string

// The values of BusFrameCasesTold.
const (
	BusFrameCasesToldReaders       BusFrameCasesTold = "readers"
	BusFrameCasesToldFailureReport BusFrameCasesTold = "failure-report"
)

// Valid is whether e is one of BusFrameCasesTold's values.
func (e BusFrameCasesTold) Valid() bool {
	switch e {
	case BusFrameCasesToldReaders, BusFrameCasesToldFailureReport:
		return true
	}
	return false
}

// BusFrameCasesPayload is payload of BusFrameCases's model.
type BusFrameCasesPayload string

// The values of BusFrameCasesPayload.
const (
	BusFrameCasesPayloadAsItCame BusFrameCasesPayload = "as it came"
	BusFrameCasesPayloadNone     BusFrameCasesPayload = "none"
)

// Valid is whether e is one of BusFrameCasesPayload's values.
func (e BusFrameCasesPayload) Valid() bool {
	switch e {
	case BusFrameCasesPayloadAsItCame, BusFrameCasesPayloadNone:
		return true
	}
	return false
}

// BusFrameCasesRequest is request of BusFrameCases's model.
type BusFrameCasesRequest string

// The values of BusFrameCasesRequest.
const (
	BusFrameCasesRequestFails BusFrameCasesRequest = "fails"
	BusFrameCasesRequestWaits BusFrameCasesRequest = "waits"
)

// Valid is whether e is one of BusFrameCasesRequest's values.
func (e BusFrameCasesRequest) Valid() bool {
	switch e {
	case BusFrameCasesRequestFails, BusFrameCasesRequestWaits:
		return true
	}
	return false
}

// BusFrameCasesFrameRefused is frame_refused of BusFrameCases's model.
type BusFrameCasesFrameRefused struct {
	Why           string                          `json:"why"`
	Frame         json.RawMessage                 `json:"frame"`
	Refused       bool                            `json:"refused"`
	Member        string                          `json:"member"`
	Reason        BusFrameCasesFrameRefusalReason `json:"reason"`
	Told          BusFrameCasesTold               `json:"told"`
	Payload       BusFrameCasesPayload            `json:"payload"`
	CorrelationId *string                         `json:"correlationId,omitempty"`
	Request       *BusFrameCasesRequest           `json:"request,omitempty"`
}

// BusFrameCasesLineRefused is line_refused of BusFrameCases's model.
type BusFrameCasesLineRefused struct {
	Why           string                          `json:"why"`
	Data          string                          `json:"data"`
	Refused       bool                            `json:"refused"`
	Member        string                          `json:"member"`
	Reason        BusFrameCasesFrameRefusalReason `json:"reason"`
	Told          BusFrameCasesTold               `json:"told"`
	Payload       string                          `json:"payload"`
	CorrelationId *string                         `json:"correlationId,omitempty"`
	Request       *BusFrameCasesRequest           `json:"request,omitempty"`
}

// BusFrameCasesCasesItem is cases_item of BusFrameCases's model: one of its
// members, the field of the one it is set.
type BusFrameCasesCasesItem struct {
	Delivered    *BusFrameCasesDelivered
	FrameRefused *BusFrameCasesFrameRefused
	LineRefused  *BusFrameCasesLineRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *BusFrameCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "frame"}, stated: []string{"why", "frame", "read"}, into: &v.Delivered},
		{kind: kindObject, required: []string{"why", "frame", "refused", "member", "reason", "told", "payload"}, stated: []string{"why", "frame", "refused", "member", "reason", "told", "payload", "correlationId", "request"}, fixed: map[string]string{"refused": "true"}, into: &v.FrameRefused},
		{kind: kindObject, required: []string{"why", "data", "refused", "member", "reason", "told", "payload"}, stated: []string{"why", "data", "refused", "member", "reason", "told", "payload", "correlationId", "request"}, fixed: map[string]string{"refused": "true", "payload": "\"none\""}, into: &v.LineRefused},
	})
}

// BusFrameCases is the table, as its schema's model states it.
type BusFrameCases struct {
	Comment string                   `json:"$comment"`
	Cases   []BusFrameCasesCasesItem `json:"cases"`
}

// BusLogCasesCasesItem is cases_item of BusLogCases's model.
type BusLogCasesCasesItem struct {
	Why     string                     `json:"why"`
	Channel *string                    `json:"channel,omitempty"`
	Payload map[string]json.RawMessage `json:"payload"`
	Shown   map[string]json.RawMessage `json:"shown"`
}

// BusLogCases is the table, as its schema's model states it.
type BusLogCases struct {
	Comment string                 `json:"$comment"`
	Names   []string               `json:"names"`
	Cases   []BusLogCasesCasesItem `json:"cases"`
}

// BusRegistryChannelOrder is channel_order of BusRegistry's model.
type BusRegistryChannelOrder struct {
	EventMap []string `json:"eventMap"`
	Schemas  []string `json:"schemas"`
}

// BusRegistrySection is section of BusRegistry's model.
type BusRegistrySection struct {
	Section string `json:"section"`
}

// BusRegistryObject is object_ of BusRegistry's model.
type BusRegistryObject struct {
	Items []string `json:"items"`
}

// BusRegistryEventNameItem is event_name_item of BusRegistry's model: one of
// its members, the field of the one it is set.
type BusRegistryEventNameItem struct {
	String *string
	Object *BusRegistryObject
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *BusRegistryEventNameItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindString, into: &v.String},
		{kind: kindObject, required: []string{"items"}, stated: []string{"items"}, into: &v.Object},
	})
}

// BusRegistryComment is comment of BusRegistry's model.
type BusRegistryComment struct {
	Comment []BusRegistryEventNameItem `json:"comment"`
}

// BusRegistryDoc is doc of BusRegistry's model.
type BusRegistryDoc struct {
	Doc []BusRegistryEventNameItem `json:"doc"`
}

// BusRegistryLeadItem is lead_item of BusRegistry's model: one of its
// members, the field of the one it is set.
type BusRegistryLeadItem struct {
	String  *string
	Section *BusRegistrySection
	Comment *BusRegistryComment
	Doc     *BusRegistryDoc
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *BusRegistryLeadItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindString, constant: "\"\"", into: &v.String},
		{kind: kindObject, required: []string{"section"}, stated: []string{"section"}, into: &v.Section},
		{kind: kindObject, required: []string{"comment"}, stated: []string{"comment"}, into: &v.Comment},
		{kind: kindObject, required: []string{"doc"}, stated: []string{"doc"}, into: &v.Doc},
	})
}

// BusRegistryDocs is docs of BusRegistry's model.
type BusRegistryDocs struct {
	Lead     []BusRegistryLeadItem `json:"lead"`
	Trailing string                `json:"trailing"`
}

// BusRegistrySchema is schema of BusRegistry's model.
type BusRegistrySchema struct {
	Channel    string          `json:"channel"`
	Shape      string          `json:"shape"`
	Schema     string          `json:"schema"`
	Validate   *string         `json:"validate"`
	Docs       BusRegistryDocs `json:"docs"`
	SchemaDocs BusRegistryDocs `json:"schemaDocs"`
}

// BusRegistryEnvelope is envelope of BusRegistry's model.
type BusRegistryEnvelope struct {
	Channel    string          `json:"channel"`
	Shape      string          `json:"shape"`
	Schema     string          `json:"schema"`
	Validate   *string         `json:"validate"`
	Docs       BusRegistryDocs `json:"docs"`
	SchemaDocs BusRegistryDocs `json:"schemaDocs"`
}

// BusRegistryKind is kind of BusRegistry's model.
type BusRegistryKind string

// The values of BusRegistryKind.
const (
	BusRegistryKindResource     BusRegistryKind = "resource"
	BusRegistryKindVocabulary   BusRegistryKind = "vocabulary"
	BusRegistryKindPrincipal    BusRegistryKind = "principal"
	BusRegistryKindConversation BusRegistryKind = "conversation"
)

// Valid is whether e is one of BusRegistryKind's values.
func (e BusRegistryKind) Valid() bool {
	switch e {
	case BusRegistryKindResource, BusRegistryKindVocabulary, BusRegistryKindPrincipal, BusRegistryKindConversation:
		return true
	}
	return false
}

// BusRegistryStream is stream of BusRegistry's model.
type BusRegistryStream struct {
	Kind    BusRegistryKind `json:"kind"`
	NamedBy *string         `json:"namedBy,omitempty"`
}

// BusRegistryStoredEvent is stored_event of BusRegistry's model.
type BusRegistryStoredEvent struct {
	Channel    string            `json:"channel"`
	Shape      string            `json:"shape"`
	Event      string            `json:"event"`
	Payload    string            `json:"payload"`
	Enriched   *bool             `json:"enriched,omitempty"`
	Stream     BusRegistryStream `json:"stream"`
	Validate   *string           `json:"validate"`
	Docs       BusRegistryDocs   `json:"docs"`
	SchemaDocs BusRegistryDocs   `json:"schemaDocs"`
}

// BusRegistryVoid is void of BusRegistry's model.
type BusRegistryVoid struct {
	Channel    string          `json:"channel"`
	Shape      string          `json:"shape"`
	Validate   *string         `json:"validate"`
	Docs       BusRegistryDocs `json:"docs"`
	SchemaDocs BusRegistryDocs `json:"schemaDocs"`
}

// BusRegistryEmpty is empty of BusRegistry's model.
type BusRegistryEmpty struct {
	Channel    string          `json:"channel"`
	Shape      string          `json:"shape"`
	Validate   *string         `json:"validate"`
	Docs       BusRegistryDocs `json:"docs"`
	SchemaDocs BusRegistryDocs `json:"schemaDocs"`
}

// BusRegistryChannelsItem is channels_item of BusRegistry's model: one of its
// members, the field of the one it is set.
type BusRegistryChannelsItem struct {
	Schema      *BusRegistrySchema
	Envelope    *BusRegistryEnvelope
	StoredEvent *BusRegistryStoredEvent
	Void        *BusRegistryVoid
	Empty       *BusRegistryEmpty
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *BusRegistryChannelsItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"channel", "shape", "schema", "validate", "docs", "schemaDocs"}, stated: []string{"channel", "shape", "schema", "validate", "docs", "schemaDocs"}, fixed: map[string]string{"shape": "\"schema\""}, into: &v.Schema},
		{kind: kindObject, required: []string{"channel", "shape", "schema", "validate", "docs", "schemaDocs"}, stated: []string{"channel", "shape", "schema", "validate", "docs", "schemaDocs"}, fixed: map[string]string{"shape": "\"envelope\""}, into: &v.Envelope},
		{kind: kindObject, required: []string{"channel", "shape", "event", "payload", "stream", "validate", "docs", "schemaDocs"}, stated: []string{"channel", "shape", "event", "payload", "enriched", "stream", "validate", "docs", "schemaDocs"}, fixed: map[string]string{"shape": "\"storedEvent\"", "enriched": "true"}, into: &v.StoredEvent},
		{kind: kindObject, required: []string{"channel", "shape", "validate", "docs", "schemaDocs"}, stated: []string{"channel", "shape", "validate", "docs", "schemaDocs"}, fixed: map[string]string{"shape": "\"void\""}, into: &v.Void},
		{kind: kindObject, required: []string{"channel", "shape", "validate", "docs", "schemaDocs"}, stated: []string{"channel", "shape", "validate", "docs", "schemaDocs"}, fixed: map[string]string{"shape": "\"empty\""}, into: &v.Empty},
	})
}

// BusRegistryServiceTelemetryTelemetryServicesItem is
// service_telemetry_telemetry_services_item of BusRegistry's model.
type BusRegistryServiceTelemetryTelemetryServicesItem string

// The values of BusRegistryServiceTelemetryTelemetryServicesItem.
const (
	BusRegistryServiceTelemetryTelemetryServicesItemArchivist  BusRegistryServiceTelemetryTelemetryServicesItem = "archivist"
	BusRegistryServiceTelemetryTelemetryServicesItemDispatcher BusRegistryServiceTelemetryTelemetryServicesItem = "dispatcher"
	BusRegistryServiceTelemetryTelemetryServicesItemGateway    BusRegistryServiceTelemetryTelemetryServicesItem = "gateway"
	BusRegistryServiceTelemetryTelemetryServicesItemLibrarian  BusRegistryServiceTelemetryTelemetryServicesItem = "librarian"
	BusRegistryServiceTelemetryTelemetryServicesItemSmelter    BusRegistryServiceTelemetryTelemetryServicesItem = "smelter"
	BusRegistryServiceTelemetryTelemetryServicesItemWeaver     BusRegistryServiceTelemetryTelemetryServicesItem = "weaver"
	BusRegistryServiceTelemetryTelemetryServicesItemWorker     BusRegistryServiceTelemetryTelemetryServicesItem = "worker"
)

// Valid is whether e is one of
// BusRegistryServiceTelemetryTelemetryServicesItem's values.
func (e BusRegistryServiceTelemetryTelemetryServicesItem) Valid() bool {
	switch e {
	case BusRegistryServiceTelemetryTelemetryServicesItemArchivist, BusRegistryServiceTelemetryTelemetryServicesItemDispatcher, BusRegistryServiceTelemetryTelemetryServicesItemGateway, BusRegistryServiceTelemetryTelemetryServicesItemLibrarian, BusRegistryServiceTelemetryTelemetryServicesItemSmelter, BusRegistryServiceTelemetryTelemetryServicesItemWeaver, BusRegistryServiceTelemetryTelemetryServicesItemWorker:
		return true
	}
	return false
}

// BusRegistryOperationsItem is operations_item of BusRegistry's model.
type BusRegistryOperationsItem struct {
	Request    string                                           `json:"request"`
	Result     string                                           `json:"result"`
	Failure    string                                           `json:"failure"`
	AnsweredBy BusRegistryServiceTelemetryTelemetryServicesItem `json:"answeredBy"`
	Docs       BusRegistryDocs                                  `json:"docs"`
}

// BusRegistryBusRegistryDocs is bus_registry_docs of BusRegistry's model.
type BusRegistryBusRegistryDocs struct {
	EventName        []BusRegistryEventNameItem `json:"eventName"`
	EnrichedEvents   []BusRegistryEventNameItem `json:"enrichedEvents"`
	ChannelSchemas   []BusRegistryEventNameItem `json:"channelSchemas"`
	EmittableChannel []BusRegistryEventNameItem `json:"emittableChannel"`
}

// BusRegistryInProcess is in_process of BusRegistry's model.
type BusRegistryInProcess struct {
	Doc      []BusRegistryEventNameItem `json:"doc"`
	Channels []string                   `json:"channels"`
}

// BusRegistryBusRegistryKind is bus_registry_kind of BusRegistry's model.
type BusRegistryBusRegistryKind struct {
	Doc     []BusRegistryEventNameItem `json:"doc"`
	Command []string                   `json:"command"`
	Event   []string                   `json:"event"`
}

// BusRegistryAudience is audience of BusRegistry's model.
type BusRegistryAudience struct {
	Doc      []BusRegistryEventNameItem `json:"doc"`
	Everyone []string                   `json:"everyone"`
	Scoped   []string                   `json:"scoped"`
	Declared []string                   `json:"declared"`
}

// BusRegistryEffect is effect_ of BusRegistry's model.
type BusRegistryEffect struct {
	Doc    []BusRegistryEventNameItem `json:"doc"`
	Writes []string                   `json:"writes"`
	Reads  []string                   `json:"reads"`
}

// BusRegistryRolesItem is roles_item of BusRegistry's model.
type BusRegistryRolesItem struct {
	Role     string   `json:"role"`
	Channels []string `json:"channels"`
}

// BusRegistryMayEmit is may_emit of BusRegistry's model.
type BusRegistryMayEmit struct {
	Doc     []BusRegistryEventNameItem `json:"doc"`
	Anyone  []string                   `json:"anyone"`
	Roles   []BusRegistryRolesItem     `json:"roles"`
	Nobody  []string                   `json:"nobody"`
	Replies string                     `json:"replies"`
}

// BusRegistryTakesNoneItem is takes_none_item of BusRegistry's model.
type BusRegistryTakesNoneItem struct {
	Why      string   `json:"why"`
	Channels []string `json:"channels"`
}

// BusRegistryInstrument is instrument of BusRegistry's model.
type BusRegistryInstrument struct {
	Doc       []BusRegistryEventNameItem `json:"doc"`
	Field     string                     `json:"field"`
	Takes     []string                   `json:"takes"`
	TakesNone []BusRegistryTakesNoneItem `json:"takesNone"`
}

// BusRegistryTrace is trace of BusRegistry's model.
type BusRegistryTrace struct {
	Meaning string `json:"meaning"`
	Field   string `json:"field"`
}

// BusRegistryStamps is stamps of BusRegistry's model.
type BusRegistryStamps struct {
	Meaning string `json:"meaning"`
	Emitter string `json:"emitter"`
}

// BusRegistry is the table, as its schema's model states it.
type BusRegistry struct {
	Comment      string                      `json:"$comment"`
	ChannelOrder BusRegistryChannelOrder     `json:"channelOrder"`
	Channels     []BusRegistryChannelsItem   `json:"channels"`
	Operations   []BusRegistryOperationsItem `json:"operations"`
	Docs         BusRegistryBusRegistryDocs  `json:"docs"`
	InProcess    BusRegistryInProcess        `json:"inProcess"`
	Kind         BusRegistryBusRegistryKind  `json:"kind"`
	Audience     BusRegistryAudience         `json:"audience"`
	Effect       BusRegistryEffect           `json:"effect"`
	MayEmit      BusRegistryMayEmit          `json:"mayEmit"`
	Instrument   BusRegistryInstrument       `json:"instrument"`
	Trace        BusRegistryTrace            `json:"trace"`
	Stamps       BusRegistryStamps           `json:"stamps"`
}

// ClientClockCasesSubject is subject of ClientClockCases's model.
type ClientClockCasesSubject string

// The values of ClientClockCasesSubject.
const (
	ClientClockCasesSubjectDegradedStream         ClientClockCasesSubject = "degradedStream"
	ClientClockCasesSubjectDeviceGrant            ClientClockCasesSubject = "deviceGrant"
	ClientClockCasesSubjectHandoffLinger          ClientClockCasesSubject = "handoffLinger"
	ClientClockCasesSubjectHeldJobStall           ClientClockCasesSubject = "heldJobStall"
	ClientClockCasesSubjectInvalidationWindow     ClientClockCasesSubject = "invalidationWindow"
	ClientClockCasesSubjectRefusedAccountToken    ClientClockCasesSubject = "refusedAccountToken"
	ClientClockCasesSubjectRefusedAgentGrant      ClientClockCasesSubject = "refusedAgentGrant"
	ClientClockCasesSubjectRefusedAgentSignIn     ClientClockCasesSubject = "refusedAgentSignIn"
	ClientClockCasesSubjectRefusedBusRequest      ClientClockCasesSubject = "refusedBusRequest"
	ClientClockCasesSubjectRefusedStream          ClientClockCasesSubject = "refusedStream"
	ClientClockCasesSubjectRenewal                ClientClockCasesSubject = "renewal"
	ClientClockCasesSubjectSaveDebounce           ClientClockCasesSubject = "saveDebounce"
	ClientClockCasesSubjectScopeLetGo             ClientClockCasesSubject = "scopeLetGo"
	ClientClockCasesSubjectScopeTaken             ClientClockCasesSubject = "scopeTaken"
	ClientClockCasesSubjectSharedAccountToken     ClientClockCasesSubject = "sharedAccountToken"
	ClientClockCasesSubjectTimedOutBusRequest     ClientClockCasesSubject = "timedOutBusRequest"
	ClientClockCasesSubjectUnansweredEmit         ClientClockCasesSubject = "unansweredEmit"
	ClientClockCasesSubjectUnansweredRequest      ClientClockCasesSubject = "unansweredRequest"
	ClientClockCasesSubjectUnansweredStream       ClientClockCasesSubject = "unansweredStream"
	ClientClockCasesSubjectUnreachableAgentSignIn ClientClockCasesSubject = "unreachableAgentSignIn"
)

// Valid is whether e is one of ClientClockCasesSubject's values.
func (e ClientClockCasesSubject) Valid() bool {
	switch e {
	case ClientClockCasesSubjectDegradedStream, ClientClockCasesSubjectDeviceGrant, ClientClockCasesSubjectHandoffLinger, ClientClockCasesSubjectHeldJobStall, ClientClockCasesSubjectInvalidationWindow, ClientClockCasesSubjectRefusedAccountToken, ClientClockCasesSubjectRefusedAgentGrant, ClientClockCasesSubjectRefusedAgentSignIn, ClientClockCasesSubjectRefusedBusRequest, ClientClockCasesSubjectRefusedStream, ClientClockCasesSubjectRenewal, ClientClockCasesSubjectSaveDebounce, ClientClockCasesSubjectScopeLetGo, ClientClockCasesSubjectScopeTaken, ClientClockCasesSubjectSharedAccountToken, ClientClockCasesSubjectTimedOutBusRequest, ClientClockCasesSubjectUnansweredEmit, ClientClockCasesSubjectUnansweredRequest, ClientClockCasesSubjectUnansweredStream, ClientClockCasesSubjectUnreachableAgentSignIn:
		return true
	}
	return false
}

// ClientClockCasesCounted is counted of ClientClockCases's model.
type ClientClockCasesCounted struct {
	Counted int `json:"counted"`
}

// ClientClockCasesObject is object_ of ClientClockCases's model.
type ClientClockCasesObject struct {
	Timing string   `json:"timing"`
	Times  *float64 `json:"times,omitempty"`
	PlusMs *int     `json:"plusMs,omitempty"`
}

// ClientClockCasesPassPass is pass_pass of ClientClockCases's model: one of
// its members, the field of the one it is set.
type ClientClockCasesPassPass struct {
	Integer *int
	Object  *ClientClockCasesObject
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientClockCasesPassPass) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindInt, into: &v.Integer},
		{kind: kindObject, required: []string{"timing"}, stated: []string{"timing", "times", "plusMs"}, into: &v.Object},
	})
}

// ClientClockCasesPass is pass of ClientClockCases's model.
type ClientClockCasesPass struct {
	Pass ClientClockCasesPassPass `json:"pass"`
}

// ClientClockCasesItemStepsItem is item_steps_item of ClientClockCases's
// model.
type ClientClockCasesItemStepsItem string

// The values of ClientClockCasesItemStepsItem.
const (
	ClientClockCasesItemStepsItemSettle ClientClockCasesItemStepsItem = "settle"
	ClientClockCasesItemStepsItemAct    ClientClockCasesItemStepsItem = "act"
)

// Valid is whether e is one of ClientClockCasesItemStepsItem's values.
func (e ClientClockCasesItemStepsItem) Valid() bool {
	switch e {
	case ClientClockCasesItemStepsItemSettle, ClientClockCasesItemStepsItemAct:
		return true
	}
	return false
}

// ClientClockCasesStepsItem is steps_item of ClientClockCases's model: one of
// its members, the field of the one it is set.
type ClientClockCasesStepsItem struct {
	String  *ClientClockCasesItemStepsItem
	Counted *ClientClockCasesCounted
	Pass    *ClientClockCasesPass
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientClockCasesStepsItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindString, into: &v.String},
		{kind: kindObject, required: []string{"counted"}, stated: []string{"counted"}, into: &v.Counted},
		{kind: kindObject, required: []string{"pass"}, stated: []string{"pass"}, into: &v.Pass},
	})
}

// ClientClockCasesGiven is given of ClientClockCases's model.
type ClientClockCasesGiven struct {
	RetryAfterSeconds *int      `json:"retryAfterSeconds,omitempty"`
	LifetimeSeconds   *int      `json:"lifetimeSeconds,omitempty"`
	IntervalSeconds   *int      `json:"intervalSeconds,omitempty"`
	Answers           *[]string `json:"answers,omitempty"`
	Status            *int      `json:"status,omitempty"`
}

// ClientClockCasesCasesItem is cases_item of ClientClockCases's model.
type ClientClockCasesCasesItem struct {
	Subject ClientClockCasesSubject     `json:"subject"`
	Case    string                      `json:"case"`
	Steps   []ClientClockCasesStepsItem `json:"steps"`
	Given   *ClientClockCasesGiven      `json:"given,omitempty"`
}

// ClientClockCases is the table, as its schema's model states it.
type ClientClockCases struct {
	Comment string                      `json:"$comment"`
	Cases   []ClientClockCasesCasesItem `json:"cases"`
}

// ClientRegistry is the table, as its schema's model states it.
type ClientRegistry struct {
	Comment string                     `json:"$comment"`
	Types   map[string]json.RawMessage `json:"types"`
}

// ClientShapeCasesShapeAccepted is shape_accepted of ClientShapeCases's
// model.
type ClientShapeCasesShapeAccepted struct {
	Why    string          `json:"why"`
	Schema string          `json:"schema"`
	Value  json.RawMessage `json:"value"`
}

// ClientShapeCasesFrameRefusalReason is frame_refusal_reason of
// ClientShapeCases's model.
type ClientShapeCasesFrameRefusalReason string

// The values of ClientShapeCasesFrameRefusalReason.
const (
	ClientShapeCasesFrameRefusalReasonLacks     ClientShapeCasesFrameRefusalReason = "lacks"
	ClientShapeCasesFrameRefusalReasonMalformed ClientShapeCasesFrameRefusalReason = "malformed"
)

// Valid is whether e is one of ClientShapeCasesFrameRefusalReason's values.
func (e ClientShapeCasesFrameRefusalReason) Valid() bool {
	switch e {
	case ClientShapeCasesFrameRefusalReasonLacks, ClientShapeCasesFrameRefusalReasonMalformed:
		return true
	}
	return false
}

// ClientShapeCasesShapeRefused is shape_refused of ClientShapeCases's model.
type ClientShapeCasesShapeRefused struct {
	Why     string                             `json:"why"`
	Schema  string                             `json:"schema"`
	Value   json.RawMessage                    `json:"value"`
	Refused bool                               `json:"refused"`
	Member  string                             `json:"member"`
	Reason  ClientShapeCasesFrameRefusalReason `json:"reason"`
}

// ClientShapeCasesCasesItem is cases_item of ClientShapeCases's model: one of
// its members, the field of the one it is set.
type ClientShapeCasesCasesItem struct {
	ShapeAccepted *ClientShapeCasesShapeAccepted
	ShapeRefused  *ClientShapeCasesShapeRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientShapeCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "schema", "value"}, stated: []string{"why", "schema", "value"}, into: &v.ShapeAccepted},
		{kind: kindObject, required: []string{"why", "schema", "value", "refused", "member", "reason"}, stated: []string{"why", "schema", "value", "refused", "member", "reason"}, fixed: map[string]string{"refused": "true"}, into: &v.ShapeRefused},
	})
}

// ClientShapeCases is the table, as its schema's model states it.
type ClientShapeCases struct {
	Comment string                      `json:"$comment"`
	Cases   []ClientShapeCasesCasesItem `json:"cases"`
}

// ClientStateUnitsFixtures is fixtures of ClientStateUnits's model.
type ClientStateUnitsFixtures struct {
	Context    json.RawMessage `json:"context"`
	Generation json.RawMessage `json:"generation"`
}

// ClientStateUnitsAnswers is answers of ClientStateUnits's model.
type ClientStateUnitsAnswers string

// The values of ClientStateUnitsAnswers.
const (
	ClientStateUnitsAnswersRefuses ClientStateUnitsAnswers = "refuses"
	ClientStateUnitsAnswersNever   ClientStateUnitsAnswers = "never"
)

// Valid is whether e is one of ClientStateUnitsAnswers's values.
func (e ClientStateUnitsAnswers) Valid() bool {
	switch e {
	case ClientStateUnitsAnswersRefuses, ClientStateUnitsAnswersNever:
		return true
	}
	return false
}

// ClientStateUnitsTransport is transport of ClientStateUnits's model.
type ClientStateUnitsTransport struct {
	Answers ClientStateUnitsAnswers       `json:"answers"`
	Replies *map[string][]json.RawMessage `json:"replies,omitempty"`
	DelayMs *int                          `json:"delayMs,omitempty"`
}

// ClientStateUnitsObject is object_ of ClientStateUnits's model.
type ClientStateUnitsObject struct {
	Timing string   `json:"timing"`
	Times  *float64 `json:"times,omitempty"`
	PlusMs *int     `json:"plusMs,omitempty"`
}

// ClientStateUnitsPass is pass of ClientStateUnits's model: one of its
// members, the field of the one it is set.
type ClientStateUnitsPass struct {
	Integer *int
	Object  *ClientStateUnitsObject
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientStateUnitsPass) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindInt, into: &v.Integer},
		{kind: kindObject, required: []string{"timing"}, stated: []string{"timing", "times", "plusMs"}, into: &v.Object},
	})
}

// ClientStateUnitsMadeValue is made_value of ClientStateUnits's model.
type ClientStateUnitsMadeValue struct {
	ResourceId   *string               `json:"resourceId,omitempty"`
	Locale       *string               `json:"locale,omitempty"`
	DelayMs      *ClientStateUnitsPass `json:"delayMs,omitempty"`
	DebounceMs   *int                  `json:"debounceMs,omitempty"`
	InitialQuery *string               `json:"initialQuery,omitempty"`
}

// ClientStateUnitsSay is say of ClientStateUnits's model.
type ClientStateUnitsSay struct {
	Say           string          `json:"say"`
	CorrelationId *string         `json:"correlationId,omitempty"`
	Payload       json.RawMessage `json:"payload"`
}

// ClientStateUnitsDeliver is deliver of ClientStateUnits's model.
type ClientStateUnitsDeliver struct {
	Deliver       string          `json:"deliver"`
	CorrelationId *string         `json:"correlationId,omitempty"`
	Payload       json.RawMessage `json:"payload"`
}

// ClientStateUnitsAnswer is answer of ClientStateUnits's model.
type ClientStateUnitsAnswer struct {
	Answer  string          `json:"answer"`
	Nth     int             `json:"nth"`
	Reply   string          `json:"reply"`
	Payload json.RawMessage `json:"payload"`
}

// ClientStateUnitsInvoke is invoke of ClientStateUnits's model.
type ClientStateUnitsInvoke struct {
	Invoke string                     `json:"invoke"`
	Of     string                     `json:"of"`
	Args   map[string]json.RawMessage `json:"args"`
}

// ClientStateUnitsStepsItemPass is steps_item_pass of ClientStateUnits's
// model.
type ClientStateUnitsStepsItemPass struct {
	Pass ClientStateUnitsPass `json:"pass"`
}

// ClientStateUnitsDispose is dispose of ClientStateUnits's model.
type ClientStateUnitsDispose struct {
	Dispose string `json:"dispose"`
}

// ClientStateUnitsAnswerSearch is answer_search of ClientStateUnits's model.
type ClientStateUnitsAnswerSearch struct {
	AnswerSearch int       `json:"answerSearch"`
	Results      *[]string `json:"results"`
}

// ClientStateUnitsExpect is expect of ClientStateUnits's model.
type ClientStateUnitsExpect struct {
	Expect map[string]map[string]json.RawMessage `json:"expect"`
}

// ClientStateUnitsSentPayloads is sent_payloads of ClientStateUnits's model.
type ClientStateUnitsSentPayloads struct {
	Sent     string            `json:"sent"`
	Payloads []json.RawMessage `json:"payloads"`
}

// ClientStateUnitsSentCount is sent_count of ClientStateUnits's model.
type ClientStateUnitsSentCount struct {
	Sent  string `json:"sent"`
	Count int    `json:"count"`
}

// ClientStateUnitsNothingSent is nothing_sent of ClientStateUnits's model.
type ClientStateUnitsNothingSent struct {
	NothingSent bool `json:"nothingSent"`
}

// ClientStateUnitsCorrelationIdObject is correlation_id_object of
// ClientStateUnits's model.
type ClientStateUnitsCorrelationIdObject struct {
	Sent string `json:"sent"`
	Nth  int    `json:"nth"`
}

// ClientStateUnitsCorrelationId is correlation_id of ClientStateUnits's
// model: one of its members, the field of the one it is set.
type ClientStateUnitsCorrelationId struct {
	String *string
	Object *ClientStateUnitsCorrelationIdObject
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientStateUnitsCorrelationId) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindString, into: &v.String},
		{kind: kindObject, required: []string{"sent", "nth"}, stated: []string{"sent", "nth"}, into: &v.Object},
	})
}

// ClientStateUnitsHeardItem is heard_item of ClientStateUnits's model.
type ClientStateUnitsHeardItem struct {
	Channel       string                         `json:"channel"`
	CorrelationId *ClientStateUnitsCorrelationId `json:"correlationId,omitempty"`
	Payload       json.RawMessage                `json:"payload"`
}

// ClientStateUnitsHeard is heard of ClientStateUnits's model.
type ClientStateUnitsHeard struct {
	Heard []ClientStateUnitsHeardItem `json:"heard"`
}

// ClientStateUnitsEnded is ended of ClientStateUnits's model.
type ClientStateUnitsEnded struct {
	Ended map[string][]string `json:"ended"`
}

// ClientStateUnitsBusDestroyed is bus_destroyed of ClientStateUnits's model.
type ClientStateUnitsBusDestroyed struct {
	BusDestroyed bool `json:"busDestroyed"`
}

// ClientStateUnitsSearched is searched of ClientStateUnits's model.
type ClientStateUnitsSearched struct {
	Searched []string `json:"searched"`
}

// ClientStateUnitsReopen is reopen of ClientStateUnits's model.
type ClientStateUnitsReopen struct {
	Reopen bool `json:"reopen"`
}

// ClientStateUnitsStepsItem is steps_item of ClientStateUnits's model: one of
// its members, the field of the one it is set.
type ClientStateUnitsStepsItem struct {
	String       *string
	Say          *ClientStateUnitsSay
	Deliver      *ClientStateUnitsDeliver
	Answer       *ClientStateUnitsAnswer
	Invoke       *ClientStateUnitsInvoke
	Pass         *ClientStateUnitsStepsItemPass
	Dispose      *ClientStateUnitsDispose
	AnswerSearch *ClientStateUnitsAnswerSearch
	Expect       *ClientStateUnitsExpect
	SentPayloads *ClientStateUnitsSentPayloads
	SentCount    *ClientStateUnitsSentCount
	NothingSent  *ClientStateUnitsNothingSent
	Heard        *ClientStateUnitsHeard
	Ended        *ClientStateUnitsEnded
	BusDestroyed *ClientStateUnitsBusDestroyed
	Searched     *ClientStateUnitsSearched
	Reopen       *ClientStateUnitsReopen
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientStateUnitsStepsItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindString, constant: "\"settle\"", into: &v.String},
		{kind: kindObject, required: []string{"say", "payload"}, stated: []string{"say", "correlationId", "payload"}, into: &v.Say},
		{kind: kindObject, required: []string{"deliver", "payload"}, stated: []string{"deliver", "correlationId", "payload"}, into: &v.Deliver},
		{kind: kindObject, required: []string{"answer", "nth", "reply", "payload"}, stated: []string{"answer", "nth", "reply", "payload"}, into: &v.Answer},
		{kind: kindObject, required: []string{"invoke", "of", "args"}, stated: []string{"invoke", "of", "args"}, into: &v.Invoke},
		{kind: kindObject, required: []string{"pass"}, stated: []string{"pass"}, into: &v.Pass},
		{kind: kindObject, required: []string{"dispose"}, stated: []string{"dispose"}, into: &v.Dispose},
		{kind: kindObject, required: []string{"answerSearch", "results"}, stated: []string{"answerSearch", "results"}, into: &v.AnswerSearch},
		{kind: kindObject, required: []string{"expect"}, stated: []string{"expect"}, into: &v.Expect},
		{kind: kindObject, required: []string{"sent", "payloads"}, stated: []string{"sent", "payloads"}, into: &v.SentPayloads},
		{kind: kindObject, required: []string{"sent", "count"}, stated: []string{"sent", "count"}, into: &v.SentCount},
		{kind: kindObject, required: []string{"nothingSent"}, stated: []string{"nothingSent"}, fixed: map[string]string{"nothingSent": "true"}, into: &v.NothingSent},
		{kind: kindObject, required: []string{"heard"}, stated: []string{"heard"}, into: &v.Heard},
		{kind: kindObject, required: []string{"ended"}, stated: []string{"ended"}, into: &v.Ended},
		{kind: kindObject, required: []string{"busDestroyed"}, stated: []string{"busDestroyed"}, into: &v.BusDestroyed},
		{kind: kindObject, required: []string{"searched"}, stated: []string{"searched"}, into: &v.Searched},
		{kind: kindObject, required: []string{"reopen"}, stated: []string{"reopen"}, fixed: map[string]string{"reopen": "true"}, into: &v.Reopen},
	})
}

// ClientStateUnitsCasesItem is cases_item of ClientStateUnits's model.
type ClientStateUnitsCasesItem struct {
	Unit      string                               `json:"unit"`
	Case      string                               `json:"case"`
	Transport ClientStateUnitsTransport            `json:"transport"`
	Made      map[string]ClientStateUnitsMadeValue `json:"made"`
	Listen    *[]string                            `json:"listen,omitempty"`
	Steps     []ClientStateUnitsStepsItem          `json:"steps"`
}

// ClientStateUnits is the table, as its schema's model states it.
type ClientStateUnits struct {
	Comment  string                      `json:"$comment"`
	Fixtures ClientStateUnitsFixtures    `json:"fixtures"`
	Cases    []ClientStateUnitsCasesItem `json:"cases"`
}

// ClientSurfaceShapes is shapes of ClientSurface's model.
type ClientSurfaceShapes struct {
	Promise    string `json:"promise"`
	Stream     string `json:"stream"`
	Delegation string `json:"delegation"`
	Upload     string `json:"upload"`
	Cache      string `json:"cache"`
	Signal     string `json:"signal"`
	Count      string `json:"count"`
	Events     string `json:"events"`
	Claims     string `json:"claims"`
}

// ClientSurfaceVia is via of ClientSurface's model.
type ClientSurfaceVia struct {
	Request  string `json:"request"`
	Emit     string `json:"emit"`
	Local    string `json:"local"`
	Content  string `json:"content"`
	Gateway  string `json:"gateway"`
	Observes string `json:"observes"`
}

// ClientSurfaceFixtures is fixtures of ClientSurface's model.
type ClientSurfaceFixtures struct {
	Context  json.RawMessage `json:"context"`
	Selector json.RawMessage `json:"selector"`
}

// ClientSurfaceShape is shape of ClientSurface's model.
type ClientSurfaceShape string

// The values of ClientSurfaceShape.
const (
	ClientSurfaceShapePromise    ClientSurfaceShape = "promise"
	ClientSurfaceShapeStream     ClientSurfaceShape = "stream"
	ClientSurfaceShapeDelegation ClientSurfaceShape = "delegation"
	ClientSurfaceShapeUpload     ClientSurfaceShape = "upload"
	ClientSurfaceShapeCache      ClientSurfaceShape = "cache"
	ClientSurfaceShapeSignal     ClientSurfaceShape = "signal"
	ClientSurfaceShapeCount      ClientSurfaceShape = "count"
	ClientSurfaceShapeEvents     ClientSurfaceShape = "events"
	ClientSurfaceShapeClaims     ClientSurfaceShape = "claims"
)

// Valid is whether e is one of ClientSurfaceShape's values.
func (e ClientSurfaceShape) Valid() bool {
	switch e {
	case ClientSurfaceShapePromise, ClientSurfaceShapeStream, ClientSurfaceShapeDelegation, ClientSurfaceShapeUpload, ClientSurfaceShapeCache, ClientSurfaceShapeSignal, ClientSurfaceShapeCount, ClientSurfaceShapeEvents, ClientSurfaceShapeClaims:
		return true
	}
	return false
}

// ClientSurfaceRequest is request of ClientSurface's model.
type ClientSurfaceRequest struct {
	Request string `json:"request"`
}

// ClientSurfaceEmit is emit of ClientSurface's model.
type ClientSurfaceEmit struct {
	Emit string `json:"emit"`
}

// ClientSurfaceLocal is local of ClientSurface's model.
type ClientSurfaceLocal struct {
	Local string `json:"local"`
}

// ClientSurfaceContent is content of ClientSurface's model.
type ClientSurfaceContent struct {
	Content string `json:"content"`
}

// ClientSurfaceGateway is gateway of ClientSurface's model.
type ClientSurfaceGateway struct {
	Gateway string `json:"gateway"`
}

// ClientSurfaceObserves is observes of ClientSurface's model.
type ClientSurfaceObserves struct {
	Observes string `json:"observes"`
}

// ClientSurfaceItemVia is item_via of ClientSurface's model: one of its
// members, the field of the one it is set.
type ClientSurfaceItemVia struct {
	Request  *ClientSurfaceRequest
	Emit     *ClientSurfaceEmit
	Local    *ClientSurfaceLocal
	Content  *ClientSurfaceContent
	Gateway  *ClientSurfaceGateway
	Observes *ClientSurfaceObserves
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceItemVia) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"request"}, stated: []string{"request"}, into: &v.Request},
		{kind: kindObject, required: []string{"emit"}, stated: []string{"emit"}, into: &v.Emit},
		{kind: kindObject, required: []string{"local"}, stated: []string{"local"}, into: &v.Local},
		{kind: kindObject, required: []string{"content"}, stated: []string{"content"}, into: &v.Content},
		{kind: kindObject, required: []string{"gateway"}, stated: []string{"gateway"}, into: &v.Gateway},
		{kind: kindObject, required: []string{"observes"}, stated: []string{"observes"}, into: &v.Observes},
	})
}

// ClientSurfaceValueSchema is value_schema of ClientSurface's model.
type ClientSurfaceValueSchema struct {
	TypeParameter string `json:"typeParameter"`
}

// ClientSurfaceByMember is by_member of ClientSurface's model.
type ClientSurfaceByMember struct {
	Member string `json:"member"`
}

// ClientSurfaceByParameter is by_parameter of ClientSurface's model.
type ClientSurfaceByParameter struct {
	Parameter string `json:"parameter"`
}

// ClientSurfaceBy is by of ClientSurface's model: one of its members, the
// field of the one it is set.
type ClientSurfaceBy struct {
	ByMember    *ClientSurfaceByMember
	ByParameter *ClientSurfaceByParameter
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceBy) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"member"}, stated: []string{"member"}, into: &v.ByMember},
		{kind: kindObject, required: []string{"parameter"}, stated: []string{"parameter"}, into: &v.ByParameter},
	})
}

// ClientSurfaceIn is in_ of ClientSurface's model.
type ClientSurfaceIn string

// The values of ClientSurfaceIn.
const (
	ClientSurfaceInTakes    ClientSurfaceIn = "takes"
	ClientSurfaceInChannels ClientSurfaceIn = "channels"
	ClientSurfaceInRequest  ClientSurfaceIn = "request"
	ClientSurfaceInResult   ClientSurfaceIn = "result"
)

// Valid is whether e is one of ClientSurfaceIn's values.
func (e ClientSurfaceIn) Valid() bool {
	switch e {
	case ClientSurfaceInTakes, ClientSurfaceInChannels, ClientSurfaceInRequest, ClientSurfaceInResult:
		return true
	}
	return false
}

// ClientSurfaceDecided is decided of ClientSurface's model.
type ClientSurfaceDecided struct {
	By ClientSurfaceBy `json:"by"`
	In ClientSurfaceIn `json:"in"`
}

// ClientSurfaceItemValueSchema is item_value_schema of ClientSurface's model.
type ClientSurfaceItemValueSchema struct {
	Decided ClientSurfaceDecided `json:"decided"`
}

// ClientSurfaceTypeArgumentsValue is type_arguments_value of ClientSurface's
// model: one of its members, the field of the one it is set.
type ClientSurfaceTypeArgumentsValue struct {
	TypeParameter *ClientSurfaceValueSchema
	Decided       *ClientSurfaceItemValueSchema
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceTypeArgumentsValue) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"typeParameter"}, stated: []string{"typeParameter"}, into: &v.TypeParameter},
		{kind: kindObject, required: []string{"decided"}, stated: []string{"decided"}, into: &v.Decided},
	})
}

// ClientSurfaceReference is reference of ClientSurface's model.
type ClientSurfaceReference struct {
	Ref           string                                      `json:"$ref"`
	TypeArguments *map[string]ClientSurfaceTypeArgumentsValue `json:"typeArguments,omitempty"`
}

// ClientSurfaceType is type_ of ClientSurface's model.
type ClientSurfaceType string

// The values of ClientSurfaceType.
const (
	ClientSurfaceTypeInteger ClientSurfaceType = "integer"
	ClientSurfaceTypeString  ClientSurfaceType = "string"
	ClientSurfaceTypeBoolean ClientSurfaceType = "boolean"
)

// Valid is whether e is one of ClientSurfaceType's values.
func (e ClientSurfaceType) Valid() bool {
	switch e {
	case ClientSurfaceTypeInteger, ClientSurfaceTypeString, ClientSurfaceTypeBoolean:
		return true
	}
	return false
}

// ClientSurfaceScalar is scalar of ClientSurface's model.
type ClientSurfaceScalar struct {
	Type        ClientSurfaceType `json:"type"`
	Minimum     *int              `json:"minimum,omitempty"`
	Maximum     *int              `json:"maximum,omitempty"`
	Format      *string           `json:"format,omitempty"`
	Description string            `json:"description"`
}

// ClientSurfaceSchema is schema of ClientSurface's model: one of its members,
// the field of the one it is set.
type ClientSurfaceSchema struct {
	Reference     *ClientSurfaceReference
	Scalar        *ClientSurfaceScalar
	TypeParameter *ClientSurfaceValueSchema
	Decided       *ClientSurfaceItemValueSchema
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceSchema) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"$ref"}, stated: []string{"$ref", "typeArguments"}, into: &v.Reference},
		{kind: kindObject, required: []string{"type", "description"}, stated: []string{"type", "minimum", "maximum", "format", "description"}, fixed: map[string]string{"format": "\"date-time\""}, into: &v.Scalar},
		{kind: kindObject, required: []string{"typeParameter"}, stated: []string{"typeParameter"}, into: &v.TypeParameter},
		{kind: kindObject, required: []string{"decided"}, stated: []string{"decided"}, into: &v.Decided},
	})
}

// ClientSurfaceValue is value of ClientSurface's model.
type ClientSurfaceValue struct {
	Parameter string                  `json:"parameter"`
	Schema    *ClientSurfaceSchema    `json:"schema,omitempty"`
	Required  bool                    `json:"required"`
	Absent    *bool                   `json:"absent,omitempty"`
	Refused   *ClientSurfaceReference `json:"refused,omitempty"`
}

// ClientSurfaceHanded is handed of ClientSurface's model.
type ClientSurfaceHanded struct {
	Parameter string              `json:"parameter"`
	Handed    string              `json:"handed"`
	Schema    ClientSurfaceSchema `json:"schema"`
}

// ClientSurfaceCallback is callback of ClientSurface's model.
type ClientSurfaceCallback struct {
	Parameter string               `json:"parameter"`
	Calls     ClientSurfaceSchema  `json:"calls"`
	Required  bool                 `json:"required"`
	Returns   *ClientSurfaceSchema `json:"returns"`
}

// ClientSurfaceParametersItem is parameters_item of ClientSurface's model:
// one of its members, the field of the one it is set.
type ClientSurfaceParametersItem struct {
	Value    *ClientSurfaceValue
	Handed   *ClientSurfaceHanded
	Callback *ClientSurfaceCallback
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceParametersItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"parameter", "required"}, stated: []string{"parameter", "schema", "required", "absent", "refused"}, into: &v.Value},
		{kind: kindObject, required: []string{"parameter", "handed", "schema"}, stated: []string{"parameter", "handed", "schema"}, into: &v.Handed},
		{kind: kindObject, required: []string{"parameter", "calls", "returns", "required"}, stated: []string{"parameter", "calls", "required", "returns"}, into: &v.Callback},
	})
}

// ClientSurfaceThenItemRequest is then_item_request of ClientSurface's model.
type ClientSurfaceThenItemRequest struct {
	Request string          `json:"request"`
	Sends   json.RawMessage `json:"sends"`
}

// ClientSurfaceThenItemContent is then_item_content of ClientSurface's model.
type ClientSurfaceThenItemContent struct {
	Content string          `json:"content"`
	Sends   json.RawMessage `json:"sends"`
}

// ClientSurfaceThenItem is then_item of ClientSurface's model: one of its
// members, the field of the one it is set.
type ClientSurfaceThenItem struct {
	Request *ClientSurfaceThenItemRequest
	Content *ClientSurfaceThenItemContent
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceThenItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"request", "sends"}, stated: []string{"request", "sends"}, into: &v.Request},
		{kind: kindObject, required: []string{"content", "sends"}, stated: []string{"content", "sends"}, into: &v.Content},
	})
}

// ClientSurfaceCasesItem is cases_item of ClientSurface's model.
type ClientSurfaceCasesItem struct {
	Why           *string                  `json:"why,omitempty"`
	Args          json.RawMessage          `json:"args"`
	Sends         json.RawMessage          `json:"sends"`
	Answers       json.RawMessage          `json:"answers,omitempty"`
	Then          *[]ClientSurfaceThenItem `json:"then,omitempty"`
	CorrelationId *string                  `json:"correlationId,omitempty"`
}

// ClientSurfaceMethodsItem is methods_item of ClientSurface's model.
type ClientSurfaceMethodsItem struct {
	Method     string                        `json:"method"`
	Shape      ClientSurfaceShape            `json:"shape"`
	Via        ClientSurfaceItemVia          `json:"via"`
	Parameters []ClientSurfaceParametersItem `json:"parameters"`
	Returns    *ClientSurfaceSchema          `json:"returns"`
	Cases      []ClientSurfaceCasesItem      `json:"cases"`
}

// ClientSurfaceNamespacesItem is namespaces_item of ClientSurface's model.
type ClientSurfaceNamespacesItem struct {
	Namespace string                     `json:"namespace"`
	Docs      string                     `json:"docs"`
	Methods   []ClientSurfaceMethodsItem `json:"methods"`
}

// ClientSurfaceNamedValue is named_value of ClientSurface's model.
type ClientSurfaceNamedValue struct {
	Name string `json:"name"`
	Why  string `json:"why"`
}

// ClientSurfaceGivesValue is gives_value of ClientSurface's model.
type ClientSurfaceGivesValue struct {
	Form   string               `json:"form"`
	Schema *ClientSurfaceSchema `json:"schema,omitempty"`
	Absent *bool                `json:"absent,omitempty"`
}

// ClientSurfaceWatched is watched of ClientSurface's model.
type ClientSurfaceWatched struct {
	Form   string               `json:"form"`
	Schema *ClientSurfaceSchema `json:"schema,omitempty"`
	Absent *bool                `json:"absent,omitempty"`
}

// ClientSurfaceStream is stream of ClientSurface's model.
type ClientSurfaceStream struct {
	Form   string               `json:"form"`
	Schema *ClientSurfaceSchema `json:"schema,omitempty"`
}

// ClientSurfaceSettles is settles of ClientSurface's model.
type ClientSurfaceSettles struct {
	Form string `json:"form"`
}

// ClientSurfaceCancels is cancels of ClientSurface's model.
type ClientSurfaceCancels struct {
	Form string `json:"form"`
}

// ClientSurfaceReturnsHanded is returns_handed of ClientSurface's model.
type ClientSurfaceReturnsHanded struct {
	Handed string `json:"handed"`
}

// ClientSurfaceReturnsFunction is returns_function of ClientSurface's model.
type ClientSurfaceReturnsFunction struct {
	Function string `json:"function"`
}

// ClientSurfaceReturnsStream is returns_stream of ClientSurface's model.
type ClientSurfaceReturnsStream struct {
	Stream  ClientSurfaceSchema     `json:"stream"`
	Refused *ClientSurfaceReference `json:"refused,omitempty"`
}

// ClientSurfaceItems is items of ClientSurface's model.
type ClientSurfaceItems struct {
	List ClientSurfaceSchema `json:"list"`
}

// ClientSurfaceReturns is returns of ClientSurface's model: one of its
// members, the field of the one it is set.
type ClientSurfaceReturns struct {
	Reference     *ClientSurfaceReference
	Scalar        *ClientSurfaceScalar
	TypeParameter *ClientSurfaceValueSchema
	Decided       *ClientSurfaceItemValueSchema
	Handed        *ClientSurfaceReturnsHanded
	Function      *ClientSurfaceReturnsFunction
	Stream        *ClientSurfaceReturnsStream
	Items         *ClientSurfaceItems
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceReturns) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"$ref"}, stated: []string{"$ref", "typeArguments"}, into: &v.Reference},
		{kind: kindObject, required: []string{"type", "description"}, stated: []string{"type", "minimum", "maximum", "format", "description"}, fixed: map[string]string{"format": "\"date-time\""}, into: &v.Scalar},
		{kind: kindObject, required: []string{"typeParameter"}, stated: []string{"typeParameter"}, into: &v.TypeParameter},
		{kind: kindObject, required: []string{"decided"}, stated: []string{"decided"}, into: &v.Decided},
		{kind: kindObject, required: []string{"handed"}, stated: []string{"handed"}, into: &v.Handed},
		{kind: kindObject, required: []string{"function"}, stated: []string{"function"}, into: &v.Function},
		{kind: kindObject, required: []string{"stream"}, stated: []string{"stream", "refused"}, into: &v.Stream},
		{kind: kindObject, required: []string{"list"}, stated: []string{"list"}, into: &v.Items},
	})
}

// ClientSurfaceSignature is signature of ClientSurface's model.
type ClientSurfaceSignature struct {
	Parameters []ClientSurfaceParametersItem `json:"parameters"`
	Returns    *ClientSurfaceReturns         `json:"returns"`
	Absent     *bool                         `json:"absent,omitempty"`
}

// ClientSurfaceFunction is function_ of ClientSurface's model.
type ClientSurfaceFunction struct {
	Form      string                  `json:"form"`
	Signature *ClientSurfaceSignature `json:"signature,omitempty"`
}

// ClientSurfaceGives is gives of ClientSurface's model: one of its members,
// the field of the one it is set.
type ClientSurfaceGives struct {
	Value    *ClientSurfaceGivesValue
	Watched  *ClientSurfaceWatched
	Stream   *ClientSurfaceStream
	Settles  *ClientSurfaceSettles
	Cancels  *ClientSurfaceCancels
	Function *ClientSurfaceFunction
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceGives) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"form"}, stated: []string{"form", "schema", "absent"}, fixed: map[string]string{"form": "\"value\""}, into: &v.Value},
		{kind: kindObject, required: []string{"form"}, stated: []string{"form", "schema", "absent"}, fixed: map[string]string{"form": "\"watched\""}, into: &v.Watched},
		{kind: kindObject, required: []string{"form"}, stated: []string{"form", "schema"}, fixed: map[string]string{"form": "\"stream\""}, into: &v.Stream},
		{kind: kindObject, required: []string{"form"}, stated: []string{"form"}, fixed: map[string]string{"form": "\"settles\""}, into: &v.Settles},
		{kind: kindObject, required: []string{"form"}, stated: []string{"form"}, fixed: map[string]string{"form": "\"cancels\""}, into: &v.Cancels},
		{kind: kindObject, required: []string{"form"}, stated: []string{"form", "signature"}, fixed: map[string]string{"form": "\"function\""}, into: &v.Function},
	})
}

// ClientSurfaceMembersItem is members_item of ClientSurface's model.
type ClientSurfaceMembersItem struct {
	Member string                              `json:"member"`
	Named  *map[string]ClientSurfaceNamedValue `json:"named,omitempty"`
	Takes  *map[string]string                  `json:"takes,omitempty"`
	Gives  ClientSurfaceGives                  `json:"gives"`
}

// ClientSurfaceWorkerItem is worker_item of ClientSurface's model.
type ClientSurfaceWorkerItem struct {
	Handed  string                     `json:"handed"`
	Docs    string                     `json:"docs"`
	Record  *string                    `json:"record,omitempty"`
	Members []ClientSurfaceMembersItem `json:"members"`
}

// ClientSurfaceTypeParametersItem is type_parameters_item of ClientSurface's
// model.
type ClientSurfaceTypeParametersItem struct {
	Name string `json:"name"`
	Docs string `json:"docs"`
}

// ClientSurfaceItemMembersItem is item_members_item of ClientSurface's model.
type ClientSurfaceItemMembersItem struct {
	Member string             `json:"member"`
	Gives  ClientSurfaceGives `json:"gives"`
}

// ClientSurfaceStateUnitsItem is state_units_item of ClientSurface's model.
type ClientSurfaceStateUnitsItem struct {
	Unit           string                             `json:"unit"`
	Docs           string                             `json:"docs"`
	Made           map[string]string                  `json:"made"`
	MadeBy         map[string]string                  `json:"madeBy"`
	TypeParameters *[]ClientSurfaceTypeParametersItem `json:"typeParameters,omitempty"`
	Members        []ClientSurfaceItemMembersItem     `json:"members"`
}

// ClientSurfaceWireMembersItem is wire_members_item of ClientSurface's model.
type ClientSurfaceWireMembersItem struct {
	Member string             `json:"member"`
	Gives  ClientSurfaceGives `json:"gives"`
}

// ClientSurfaceWire is wire of ClientSurface's model.
type ClientSurfaceWire struct {
	Docs    string                         `json:"docs"`
	Made    map[string]string              `json:"made"`
	Members []ClientSurfaceWireMembersItem `json:"members"`
}

// ClientSurfaceStorageMembersItem is storage_members_item of ClientSurface's
// model.
type ClientSurfaceStorageMembersItem struct {
	Member string `json:"member"`
}

// ClientSurfaceStorage is storage of ClientSurface's model.
type ClientSurfaceStorage struct {
	Docs    string                            `json:"docs"`
	Made    map[string]string                 `json:"made"`
	Members []ClientSurfaceStorageMembersItem `json:"members"`
}

// ClientSurfaceReader is reader of ClientSurface's model.
type ClientSurfaceReader struct {
	Member string `json:"member"`
	Kind   string `json:"kind"`
}

// ClientSurfaceModulesItemMembersItemFunction is
// modules_item_members_item_function of ClientSurface's model.
type ClientSurfaceModulesItemMembersItemFunction struct {
	Member string             `json:"member"`
	Kind   string             `json:"kind"`
	Named  *map[string]string `json:"named,omitempty"`
}

// ClientSurfaceModulesItemMembersItemType is modules_item_members_item_type
// of ClientSurface's model.
type ClientSurfaceModulesItemMembersItemType struct {
	Member      string                        `json:"member"`
	Kind        string                        `json:"kind"`
	Named       *map[string]string            `json:"named,omitempty"`
	FieldsNamed *map[string]map[string]string `json:"fieldsNamed,omitempty"`
	Fields      *[]string                     `json:"fields,omitempty"`
}

// ClientSurfaceNames is names of ClientSurface's model.
type ClientSurfaceNames struct {
	RepliesOf []string `json:"repliesOf"`
	Channels  []string `json:"channels"`
}

// ClientSurfaceConstant is constant of ClientSurface's model.
type ClientSurfaceConstant struct {
	Member string              `json:"member"`
	Kind   string              `json:"kind"`
	Named  *map[string]string  `json:"named,omitempty"`
	Names  *ClientSurfaceNames `json:"names,omitempty"`
	Value  json.RawMessage     `json:"value,omitempty"`
}

// ClientSurfaceModulesItemMembersItem is modules_item_members_item of
// ClientSurface's model: one of its members, the field of the one it is set.
type ClientSurfaceModulesItemMembersItem struct {
	Reader   *ClientSurfaceReader
	Function *ClientSurfaceModulesItemMembersItemFunction
	Type     *ClientSurfaceModulesItemMembersItemType
	Constant *ClientSurfaceConstant
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientSurfaceModulesItemMembersItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"member", "kind"}, stated: []string{"member", "kind"}, fixed: map[string]string{"kind": "\"reader\""}, into: &v.Reader},
		{kind: kindObject, required: []string{"member", "kind"}, stated: []string{"member", "kind", "named"}, fixed: map[string]string{"kind": "\"function\""}, into: &v.Function},
		{kind: kindObject, required: []string{"member", "kind"}, stated: []string{"member", "kind", "named", "fieldsNamed", "fields"}, fixed: map[string]string{"kind": "\"type\""}, into: &v.Type},
		{kind: kindObject, required: []string{"member", "kind"}, stated: []string{"member", "kind", "named", "names", "value"}, fixed: map[string]string{"kind": "\"constant\""}, into: &v.Constant},
	})
}

// ClientSurfaceModulesItem is modules_item of ClientSurface's model.
type ClientSurfaceModulesItem struct {
	Module  string                                `json:"module"`
	Docs    string                                `json:"docs"`
	Members []ClientSurfaceModulesItemMembersItem `json:"members"`
}

// ClientSurfaceClockItem is clock_item of ClientSurface's model.
type ClientSurfaceClockItem struct {
	Source    string                         `json:"source"`
	Docs      string                         `json:"docs"`
	TypeWords []string                       `json:"typeWords"`
	Outside   map[string]string              `json:"outside"`
	Takes     map[string]map[string][]string `json:"takes"`
}

// ClientSurface is the table, as its schema's model states it.
type ClientSurface struct {
	Comment    string                        `json:"$comment"`
	Shapes     ClientSurfaceShapes           `json:"shapes"`
	Via        ClientSurfaceVia              `json:"via"`
	Fixtures   ClientSurfaceFixtures         `json:"fixtures"`
	Namespaces []ClientSurfaceNamespacesItem `json:"namespaces"`
	Worker     []ClientSurfaceWorkerItem     `json:"worker"`
	StateUnits []ClientSurfaceStateUnitsItem `json:"stateUnits"`
	Wire       ClientSurfaceWire             `json:"wire"`
	Storage    ClientSurfaceStorage          `json:"storage"`
	Modules    []ClientSurfaceModulesItem    `json:"modules"`
	Clock      []ClientSurfaceClockItem      `json:"clock"`
}

// ClientTimingRetryBudget is retry_budget of ClientTiming's model.
type ClientTimingRetryBudget struct {
	Attempts       int `json:"attempts"`
	InitialDelayMs int `json:"initialDelayMs"`
	MaxDelayMs     int `json:"maxDelayMs"`
}

// ClientTimingItemValue is item_value of ClientTiming's model: one of its
// members, the field of the one it is set.
type ClientTimingItemValue struct {
	Integer *int
	Object  *ClientTimingRetryBudget
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ClientTimingItemValue) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindInt, into: &v.Integer},
		{kind: kindObject, required: []string{"attempts", "initialDelayMs", "maxDelayMs"}, stated: []string{"attempts", "initialDelayMs", "maxDelayMs"}, into: &v.Object},
	})
}

// ClientTimingRecord is record of ClientTiming's model.
type ClientTimingRecord string

// The values of ClientTimingRecord.
const (
	ClientTimingRecordClient    ClientTimingRecord = "client"
	ClientTimingRecordTransport ClientTimingRecord = "transport"
)

// Valid is whether e is one of ClientTimingRecord's values.
func (e ClientTimingRecord) Valid() bool {
	switch e {
	case ClientTimingRecordClient, ClientTimingRecordTransport:
		return true
	}
	return false
}

// ClientTimingTimingItem is timing_item of ClientTiming's model.
type ClientTimingTimingItem struct {
	Name   string                `json:"name"`
	Value  ClientTimingItemValue `json:"value"`
	Record *ClientTimingRecord   `json:"record,omitempty"`
	Member *string               `json:"member,omitempty"`
	Docs   string                `json:"docs"`
}

// ClientTiming is the table, as its schema's model states it.
type ClientTiming struct {
	Comment string                   `json:"$comment"`
	Timing  []ClientTimingTimingItem `json:"timing"`
}

// ControlLeanSequenceCasesLine is line of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesLine struct {
	What string `json:"what"`
	Line string `json:"line"`
}

// ControlLeanSequenceCasesClose is close of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesClose struct {
	What string `json:"what"`
}

// ControlLeanSequenceCasesTell is tell of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesTell struct {
	What      string `json:"what"`
	Operation int    `json:"operation"`
}

// ControlLeanSequenceCasesGiveUpTurn is give_up_turn of
// ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesGiveUpTurn struct {
	What      string `json:"what"`
	Operation int    `json:"operation"`
}

// ControlLeanSequenceCasesFinish is finish of ControlLeanSequenceCases's
// model.
type ControlLeanSequenceCasesFinish struct {
	What      string `json:"what"`
	Operation int    `json:"operation"`
}

// ControlLeanSequenceCasesControlSequenceCasesDoes is
// control_sequence_cases_does of ControlLeanSequenceCases's model: one of its
// members, the field of the one it is set.
type ControlLeanSequenceCasesControlSequenceCasesDoes struct {
	Line       *ControlLeanSequenceCasesLine
	Close      *ControlLeanSequenceCasesClose
	Tell       *ControlLeanSequenceCasesTell
	GiveUpTurn *ControlLeanSequenceCasesGiveUpTurn
	Finish     *ControlLeanSequenceCasesFinish
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ControlLeanSequenceCasesControlSequenceCasesDoes) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"what", "line"}, stated: []string{"what", "line"}, fixed: map[string]string{"what": "\"line\""}, into: &v.Line},
		{kind: kindObject, required: []string{"what"}, stated: []string{"what"}, fixed: map[string]string{"what": "\"close\""}, into: &v.Close},
		{kind: kindObject, required: []string{"what", "operation"}, stated: []string{"what", "operation"}, fixed: map[string]string{"what": "\"tell\""}, into: &v.Tell},
		{kind: kindObject, required: []string{"what", "operation"}, stated: []string{"what", "operation"}, fixed: map[string]string{"what": "\"give-up-turn\""}, into: &v.GiveUpTurn},
		{kind: kindObject, required: []string{"what", "operation"}, stated: []string{"what", "operation"}, fixed: map[string]string{"what": "\"finish\""}, into: &v.Finish},
	})
}

// ControlLeanSequenceCasesBegins is begins of ControlLeanSequenceCases's
// model.
type ControlLeanSequenceCasesBegins struct {
	What      string `json:"what"`
	Operation int    `json:"operation"`
}

// ControlLeanSequenceCasesTold is told of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesTold struct {
	What string          `json:"what"`
	Id   json.RawMessage `json:"id"`
}

// ControlLeanSequenceCasesControlRequestCasesAnswer is
// control_request_cases_answer of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesControlRequestCasesAnswer struct {
	Id     json.RawMessage `json:"id"`
	Result bool            `json:"result"`
}

// ControlLeanSequenceCasesResult is result of ControlLeanSequenceCases's
// model.
type ControlLeanSequenceCasesResult struct {
	What   string                                            `json:"what"`
	Answer ControlLeanSequenceCasesControlRequestCasesAnswer `json:"answer"`
}

// ControlLeanSequenceCasesControlRequestCasesData is
// control_request_cases_data of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesControlRequestCasesData struct {
	Code        string    `json:"code"`
	Retryable   bool      `json:"retryable"`
	Fields      *[]string `json:"fields,omitempty"`
	Supported   *[]string `json:"supported,omitempty"`
	MayStillRun *bool     `json:"mayStillRun,omitempty"`
}

// ControlLeanSequenceCasesControlRequestCasesError is
// control_request_cases_error of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesControlRequestCasesError struct {
	Code int                                              `json:"code"`
	Data *ControlLeanSequenceCasesControlRequestCasesData `json:"data,omitempty"`
}

// ControlLeanSequenceCasesControlRequestCasesItemAnswer is
// control_request_cases_item_answer of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesControlRequestCasesItemAnswer struct {
	Id    json.RawMessage                                  `json:"id"`
	Error ControlLeanSequenceCasesControlRequestCasesError `json:"error"`
}

// ControlLeanSequenceCasesError is error of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesError struct {
	What   string                                                `json:"what"`
	Answer ControlLeanSequenceCasesControlRequestCasesItemAnswer `json:"answer"`
}

// ControlLeanSequenceCasesExits is exits of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesExits struct {
	What string `json:"what"`
}

// ControlLeanSequenceCasesControlSequenceCasesSeenItem is
// control_sequence_cases_seen_item of ControlLeanSequenceCases's model: one
// of its members, the field of the one it is set.
type ControlLeanSequenceCasesControlSequenceCasesSeenItem struct {
	Begins *ControlLeanSequenceCasesBegins
	Told   *ControlLeanSequenceCasesTold
	Result *ControlLeanSequenceCasesResult
	Error  *ControlLeanSequenceCasesError
	Exits  *ControlLeanSequenceCasesExits
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ControlLeanSequenceCasesControlSequenceCasesSeenItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"what", "operation"}, stated: []string{"what", "operation"}, fixed: map[string]string{"what": "\"begins\""}, into: &v.Begins},
		{kind: kindObject, required: []string{"what", "id"}, stated: []string{"what", "id"}, fixed: map[string]string{"what": "\"told\""}, into: &v.Told},
		{kind: kindObject, required: []string{"what", "answer"}, stated: []string{"what", "answer"}, fixed: map[string]string{"what": "\"result\""}, into: &v.Result},
		{kind: kindObject, required: []string{"what", "answer"}, stated: []string{"what", "answer"}, fixed: map[string]string{"what": "\"error\""}, into: &v.Error},
		{kind: kindObject, required: []string{"what"}, stated: []string{"what"}, fixed: map[string]string{"what": "\"exits\""}, into: &v.Exits},
	})
}

// ControlLeanSequenceCasesControlSequenceCasesStepsItem is
// control_sequence_cases_steps_item of ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesControlSequenceCasesStepsItem struct {
	Does ControlLeanSequenceCasesControlSequenceCasesDoes       `json:"does"`
	Seen []ControlLeanSequenceCasesControlSequenceCasesSeenItem `json:"seen"`
}

// ControlLeanSequenceCasesCasesItem is cases_item of
// ControlLeanSequenceCases's model.
type ControlLeanSequenceCasesCasesItem struct {
	Why    string                                                  `json:"why"`
	Axioms []string                                                `json:"axioms"`
	Steps  []ControlLeanSequenceCasesControlSequenceCasesStepsItem `json:"steps"`
}

// ControlLeanSequenceCases is the table, as its schema's model states it.
type ControlLeanSequenceCases struct {
	Comment string                              `json:"$comment"`
	Cases   []ControlLeanSequenceCasesCasesItem `json:"cases"`
}

// ControlMethodsMethodsItem is methods_item of ControlMethods's model.
type ControlMethodsMethodsItem struct {
	Name        string   `json:"name"`
	Params      string   `json:"params"`
	Result      string   `json:"result"`
	Exclusive   bool     `json:"exclusive"`
	GivesUpTurn bool     `json:"givesUpTurn"`
	Sends       []string `json:"sends"`
	Docs        string   `json:"docs"`
}

// ControlMethodsControlSender is control_sender of ControlMethods's model.
type ControlMethodsControlSender string

// The values of ControlMethodsControlSender.
const (
	ControlMethodsControlSenderClient   ControlMethodsControlSender = "client"
	ControlMethodsControlSenderLauncher ControlMethodsControlSender = "launcher"
)

// Valid is whether e is one of ControlMethodsControlSender's values.
func (e ControlMethodsControlSender) Valid() bool {
	switch e {
	case ControlMethodsControlSenderClient, ControlMethodsControlSenderLauncher:
		return true
	}
	return false
}

// ControlMethodsNotificationsItem is notifications_item of ControlMethods's
// model.
type ControlMethodsNotificationsItem struct {
	Name   string                      `json:"name"`
	From   ControlMethodsControlSender `json:"from"`
	Params string                      `json:"params"`
	Docs   string                      `json:"docs"`
}

// ControlMethods is the table, as its schema's model states it.
type ControlMethods struct {
	Comment       string                            `json:"$comment"`
	ApiVersion    string                            `json:"apiVersion"`
	ErrorData     string                            `json:"errorData"`
	Methods       []ControlMethodsMethodsItem       `json:"methods"`
	Notifications []ControlMethodsNotificationsItem `json:"notifications"`
}

// ControlRequestCasesResult is result of ControlRequestCases's model.
type ControlRequestCasesResult struct {
	Id     json.RawMessage `json:"id"`
	Result bool            `json:"result"`
}

// ControlRequestCasesData is data of ControlRequestCases's model.
type ControlRequestCasesData struct {
	Code        string    `json:"code"`
	Retryable   bool      `json:"retryable"`
	Fields      *[]string `json:"fields,omitempty"`
	Supported   *[]string `json:"supported,omitempty"`
	MayStillRun *bool     `json:"mayStillRun,omitempty"`
}

// ControlRequestCasesErrorError is error_error of ControlRequestCases's
// model.
type ControlRequestCasesErrorError struct {
	Code int                      `json:"code"`
	Data *ControlRequestCasesData `json:"data,omitempty"`
}

// ControlRequestCasesError is error of ControlRequestCases's model.
type ControlRequestCasesError struct {
	Id    json.RawMessage               `json:"id"`
	Error ControlRequestCasesErrorError `json:"error"`
}

// ControlRequestCasesAnswer is answer of ControlRequestCases's model: one of
// its members, the field of the one it is set.
type ControlRequestCasesAnswer struct {
	Result *ControlRequestCasesResult
	Error  *ControlRequestCasesError
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ControlRequestCasesAnswer) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"id", "result"}, stated: []string{"id", "result"}, fixed: map[string]string{"result": "true"}, into: &v.Result},
		{kind: kindObject, required: []string{"id", "error"}, stated: []string{"id", "error"}, into: &v.Error},
	})
}

// ControlRequestCasesCasesItem is cases_item of ControlRequestCases's model.
type ControlRequestCasesCasesItem struct {
	Name   string                     `json:"name"`
	Line   string                     `json:"line"`
	Answer *ControlRequestCasesAnswer `json:"answer"`
}

// ControlRequestCases is the table, as its schema's model states it.
type ControlRequestCases struct {
	Comment string                         `json:"$comment"`
	Cases   []ControlRequestCasesCasesItem `json:"cases"`
}

// ControlSequenceCasesLine is line of ControlSequenceCases's model.
type ControlSequenceCasesLine struct {
	What string `json:"what"`
	Line string `json:"line"`
}

// ControlSequenceCasesClose is close of ControlSequenceCases's model.
type ControlSequenceCasesClose struct {
	What string `json:"what"`
}

// ControlSequenceCasesTell is tell of ControlSequenceCases's model.
type ControlSequenceCasesTell struct {
	What      string `json:"what"`
	Operation int    `json:"operation"`
}

// ControlSequenceCasesGiveUpTurn is give_up_turn of ControlSequenceCases's
// model.
type ControlSequenceCasesGiveUpTurn struct {
	What      string `json:"what"`
	Operation int    `json:"operation"`
}

// ControlSequenceCasesFinish is finish of ControlSequenceCases's model.
type ControlSequenceCasesFinish struct {
	What      string `json:"what"`
	Operation int    `json:"operation"`
}

// ControlSequenceCasesDoes is does of ControlSequenceCases's model: one of
// its members, the field of the one it is set.
type ControlSequenceCasesDoes struct {
	Line       *ControlSequenceCasesLine
	Close      *ControlSequenceCasesClose
	Tell       *ControlSequenceCasesTell
	GiveUpTurn *ControlSequenceCasesGiveUpTurn
	Finish     *ControlSequenceCasesFinish
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ControlSequenceCasesDoes) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"what", "line"}, stated: []string{"what", "line"}, fixed: map[string]string{"what": "\"line\""}, into: &v.Line},
		{kind: kindObject, required: []string{"what"}, stated: []string{"what"}, fixed: map[string]string{"what": "\"close\""}, into: &v.Close},
		{kind: kindObject, required: []string{"what", "operation"}, stated: []string{"what", "operation"}, fixed: map[string]string{"what": "\"tell\""}, into: &v.Tell},
		{kind: kindObject, required: []string{"what", "operation"}, stated: []string{"what", "operation"}, fixed: map[string]string{"what": "\"give-up-turn\""}, into: &v.GiveUpTurn},
		{kind: kindObject, required: []string{"what", "operation"}, stated: []string{"what", "operation"}, fixed: map[string]string{"what": "\"finish\""}, into: &v.Finish},
	})
}

// ControlSequenceCasesBegins is begins of ControlSequenceCases's model.
type ControlSequenceCasesBegins struct {
	What      string `json:"what"`
	Operation int    `json:"operation"`
}

// ControlSequenceCasesTold is told of ControlSequenceCases's model.
type ControlSequenceCasesTold struct {
	What string          `json:"what"`
	Id   json.RawMessage `json:"id"`
}

// ControlSequenceCasesControlRequestCasesAnswer is
// control_request_cases_answer of ControlSequenceCases's model.
type ControlSequenceCasesControlRequestCasesAnswer struct {
	Id     json.RawMessage `json:"id"`
	Result bool            `json:"result"`
}

// ControlSequenceCasesResult is result of ControlSequenceCases's model.
type ControlSequenceCasesResult struct {
	What   string                                        `json:"what"`
	Answer ControlSequenceCasesControlRequestCasesAnswer `json:"answer"`
}

// ControlSequenceCasesControlRequestCasesData is control_request_cases_data
// of ControlSequenceCases's model.
type ControlSequenceCasesControlRequestCasesData struct {
	Code        string    `json:"code"`
	Retryable   bool      `json:"retryable"`
	Fields      *[]string `json:"fields,omitempty"`
	Supported   *[]string `json:"supported,omitempty"`
	MayStillRun *bool     `json:"mayStillRun,omitempty"`
}

// ControlSequenceCasesControlRequestCasesError is control_request_cases_error
// of ControlSequenceCases's model.
type ControlSequenceCasesControlRequestCasesError struct {
	Code int                                          `json:"code"`
	Data *ControlSequenceCasesControlRequestCasesData `json:"data,omitempty"`
}

// ControlSequenceCasesControlRequestCasesItemAnswer is
// control_request_cases_item_answer of ControlSequenceCases's model.
type ControlSequenceCasesControlRequestCasesItemAnswer struct {
	Id    json.RawMessage                              `json:"id"`
	Error ControlSequenceCasesControlRequestCasesError `json:"error"`
}

// ControlSequenceCasesError is error of ControlSequenceCases's model.
type ControlSequenceCasesError struct {
	What   string                                            `json:"what"`
	Answer ControlSequenceCasesControlRequestCasesItemAnswer `json:"answer"`
}

// ControlSequenceCasesExits is exits of ControlSequenceCases's model.
type ControlSequenceCasesExits struct {
	What string `json:"what"`
}

// ControlSequenceCasesSeenItem is seen_item of ControlSequenceCases's model:
// one of its members, the field of the one it is set.
type ControlSequenceCasesSeenItem struct {
	Begins *ControlSequenceCasesBegins
	Told   *ControlSequenceCasesTold
	Result *ControlSequenceCasesResult
	Error  *ControlSequenceCasesError
	Exits  *ControlSequenceCasesExits
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ControlSequenceCasesSeenItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"what", "operation"}, stated: []string{"what", "operation"}, fixed: map[string]string{"what": "\"begins\""}, into: &v.Begins},
		{kind: kindObject, required: []string{"what", "id"}, stated: []string{"what", "id"}, fixed: map[string]string{"what": "\"told\""}, into: &v.Told},
		{kind: kindObject, required: []string{"what", "answer"}, stated: []string{"what", "answer"}, fixed: map[string]string{"what": "\"result\""}, into: &v.Result},
		{kind: kindObject, required: []string{"what", "answer"}, stated: []string{"what", "answer"}, fixed: map[string]string{"what": "\"error\""}, into: &v.Error},
		{kind: kindObject, required: []string{"what"}, stated: []string{"what"}, fixed: map[string]string{"what": "\"exits\""}, into: &v.Exits},
	})
}

// ControlSequenceCasesStepsItem is steps_item of ControlSequenceCases's
// model.
type ControlSequenceCasesStepsItem struct {
	Does ControlSequenceCasesDoes       `json:"does"`
	Seen []ControlSequenceCasesSeenItem `json:"seen"`
}

// ControlSequenceCasesCasesItem is cases_item of ControlSequenceCases's
// model.
type ControlSequenceCasesCasesItem struct {
	Why   string                          `json:"why"`
	Steps []ControlSequenceCasesStepsItem `json:"steps"`
}

// ControlSequenceCases is the table, as its schema's model states it.
type ControlSequenceCases struct {
	Comment string                          `json:"$comment"`
	Cases   []ControlSequenceCasesCasesItem `json:"cases"`
}

// FollowerFollowCasesRefusesItem is refuses_item of FollowerFollowCases's
// model.
type FollowerFollowCasesRefusesItem struct {
	Log      string `json:"log"`
	Sequence int    `json:"sequence"`
}

// FollowerFollowCasesFailsItem is fails_item of FollowerFollowCases's model.
type FollowerFollowCasesFailsItem struct {
	Log      string `json:"log"`
	Sequence int    `json:"sequence"`
	Times    int    `json:"times"`
}

// FollowerFollowCasesFold is fold of FollowerFollowCases's model.
type FollowerFollowCasesFold struct {
	Uses    []string                         `json:"uses"`
	Refuses []FollowerFollowCasesRefusesItem `json:"refuses"`
	Fails   []FollowerFollowCasesFailsItem   `json:"fails"`
}

// FollowerFollowCasesBusRegistryKind is bus_registry_kind of
// FollowerFollowCases's model.
type FollowerFollowCasesBusRegistryKind string

// The values of FollowerFollowCasesBusRegistryKind.
const (
	FollowerFollowCasesBusRegistryKindResource     FollowerFollowCasesBusRegistryKind = "resource"
	FollowerFollowCasesBusRegistryKindVocabulary   FollowerFollowCasesBusRegistryKind = "vocabulary"
	FollowerFollowCasesBusRegistryKindPrincipal    FollowerFollowCasesBusRegistryKind = "principal"
	FollowerFollowCasesBusRegistryKindConversation FollowerFollowCasesBusRegistryKind = "conversation"
)

// Valid is whether e is one of FollowerFollowCasesBusRegistryKind's values.
func (e FollowerFollowCasesBusRegistryKind) Valid() bool {
	switch e {
	case FollowerFollowCasesBusRegistryKindResource, FollowerFollowCasesBusRegistryKindVocabulary, FollowerFollowCasesBusRegistryKindPrincipal, FollowerFollowCasesBusRegistryKindConversation:
		return true
	}
	return false
}

// FollowerFollowCasesWithNoCursor is with_no_cursor of FollowerFollowCases's
// model.
type FollowerFollowCasesWithNoCursor string

// The values of FollowerFollowCasesWithNoCursor.
const (
	FollowerFollowCasesWithNoCursorFromTheFirst FollowerFollowCasesWithNoCursor = "from-the-first"
	FollowerFollowCasesWithNoCursorOwnStart     FollowerFollowCasesWithNoCursor = "own-start"
)

// Valid is whether e is one of FollowerFollowCasesWithNoCursor's values.
func (e FollowerFollowCasesWithNoCursor) Valid() bool {
	switch e {
	case FollowerFollowCasesWithNoCursorFromTheFirst, FollowerFollowCasesWithNoCursorOwnStart:
		return true
	}
	return false
}

// FollowerFollowCasesStart is start of FollowerFollowCases's model.
type FollowerFollowCasesStart struct {
	Start bool `json:"start"`
}

// FollowerFollowCasesRecordRecord is record_record of FollowerFollowCases's
// model.
type FollowerFollowCasesRecordRecord struct {
	Log  string `json:"log"`
	Type string `json:"type"`
}

// FollowerFollowCasesRecord is record of FollowerFollowCases's model.
type FollowerFollowCasesRecord struct {
	Record FollowerFollowCasesRecordRecord `json:"record"`
}

// FollowerFollowCasesDeliver is deliver of FollowerFollowCases's model.
type FollowerFollowCasesDeliver struct {
	Deliver FollowerFollowCasesRefusesItem `json:"deliver"`
}

// FollowerFollowCasesDrop is drop of FollowerFollowCases's model.
type FollowerFollowCasesDrop struct {
	Drop bool `json:"drop"`
}

// FollowerFollowCasesReopen is reopen of FollowerFollowCases's model.
type FollowerFollowCasesReopen struct {
	Reopen bool `json:"reopen"`
}

// FollowerFollowCasesStepsItem is steps_item of FollowerFollowCases's model:
// one of its members, the field of the one it is set.
type FollowerFollowCasesStepsItem struct {
	Start   *FollowerFollowCasesStart
	Record  *FollowerFollowCasesRecord
	Deliver *FollowerFollowCasesDeliver
	Drop    *FollowerFollowCasesDrop
	Reopen  *FollowerFollowCasesReopen
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *FollowerFollowCasesStepsItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"start"}, stated: []string{"start"}, fixed: map[string]string{"start": "true"}, into: &v.Start},
		{kind: kindObject, required: []string{"record"}, stated: []string{"record"}, into: &v.Record},
		{kind: kindObject, required: []string{"deliver"}, stated: []string{"deliver"}, into: &v.Deliver},
		{kind: kindObject, required: []string{"drop"}, stated: []string{"drop"}, fixed: map[string]string{"drop": "true"}, into: &v.Drop},
		{kind: kindObject, required: []string{"reopen"}, stated: []string{"reopen"}, fixed: map[string]string{"reopen": "true"}, into: &v.Reopen},
	})
}

// FollowerFollowCasesHow is how of FollowerFollowCases's model.
type FollowerFollowCasesHow string

// The values of FollowerFollowCasesHow.
const (
	FollowerFollowCasesHowApplied FollowerFollowCasesHow = "applied"
	FollowerFollowCasesHowNothing FollowerFollowCasesHow = "nothing"
	FollowerFollowCasesHowRefused FollowerFollowCasesHow = "refused"
)

// Valid is whether e is one of FollowerFollowCasesHow's values.
func (e FollowerFollowCasesHow) Valid() bool {
	switch e {
	case FollowerFollowCasesHowApplied, FollowerFollowCasesHowNothing, FollowerFollowCasesHowRefused:
		return true
	}
	return false
}

// FollowerFollowCasesValueItem is value_item of FollowerFollowCases's model.
type FollowerFollowCasesValueItem struct {
	Sequence int                    `json:"sequence"`
	How      FollowerFollowCasesHow `json:"how"`
}

// FollowerFollowCasesCasesItem is cases_item of FollowerFollowCases's model.
type FollowerFollowCasesCasesItem struct {
	Why           string                                    `json:"why"`
	Record        map[string][]string                       `json:"record"`
	Fold          FollowerFollowCasesFold                   `json:"fold"`
	Follows       []FollowerFollowCasesBusRegistryKind      `json:"follows"`
	Cursors       map[string]int                            `json:"cursors"`
	WithNoCursor  FollowerFollowCasesWithNoCursor           `json:"withNoCursor"`
	Steps         []FollowerFollowCasesStepsItem            `json:"steps"`
	Taken         map[string][]FollowerFollowCasesValueItem `json:"taken"`
	CursorsAfter  map[string]int                            `json:"cursorsAfter"`
	Stopped       []string                                  `json:"stopped"`
	StartedOwnWay []string                                  `json:"startedOwnWay"`
}

// FollowerFollowCases is the table, as its schema's model states it.
type FollowerFollowCases struct {
	Comment string                         `json:"$comment"`
	Cases   []FollowerFollowCasesCasesItem `json:"cases"`
}

// GraphCodecCasesMotivation is motivation of GraphCodecCases's model.
type GraphCodecCasesMotivation string

// The values of GraphCodecCasesMotivation.
const (
	GraphCodecCasesMotivationAssessing    GraphCodecCasesMotivation = "assessing"
	GraphCodecCasesMotivationCommenting   GraphCodecCasesMotivation = "commenting"
	GraphCodecCasesMotivationHighlighting GraphCodecCasesMotivation = "highlighting"
	GraphCodecCasesMotivationLinking      GraphCodecCasesMotivation = "linking"
	GraphCodecCasesMotivationTagging      GraphCodecCasesMotivation = "tagging"
)

// Valid is whether e is one of GraphCodecCasesMotivation's values.
func (e GraphCodecCasesMotivation) Valid() bool {
	switch e {
	case GraphCodecCasesMotivationAssessing, GraphCodecCasesMotivationCommenting, GraphCodecCasesMotivationHighlighting, GraphCodecCasesMotivationLinking, GraphCodecCasesMotivationTagging:
		return true
	}
	return false
}

// GraphCodecCasesProperties is properties of GraphCodecCases's model.
type GraphCodecCasesProperties struct {
	Id         string                    `json:"id"`
	ResourceId string                    `json:"resourceId"`
	Type       string                    `json:"type"`
	Motivation GraphCodecCasesMotivation `json:"motivation"`
	Created    string                    `json:"created"`
	Modified   *string                   `json:"modified,omitempty"`
	Exact      *string                   `json:"exact,omitempty"`
	Source     *string                   `json:"source,omitempty"`
}

// GraphCodecCasesInstrument is instrument of GraphCodecCases's model.
type GraphCodecCasesInstrument struct {
	Name     string          `json:"name"`
	Provider *string         `json:"provider,omitempty"`
	Version  *string         `json:"version,omitempty"`
	Settings json.RawMessage `json:"settings,omitempty"`
}

// GraphCodecCasesJson is json of GraphCodecCases's model.
type GraphCodecCasesJson struct {
	Creator    json.RawMessage              `json:"creator"`
	Selector   json.RawMessage              `json:"selector,omitempty"`
	Generator  json.RawMessage              `json:"generator,omitempty"`
	Instrument *[]GraphCodecCasesInstrument `json:"instrument,omitempty"`
}

// GraphCodecCasesAnnotationStored is annotation_stored of GraphCodecCases's
// model.
type GraphCodecCasesAnnotationStored struct {
	Annotation json.RawMessage           `json:"annotation"`
	Properties GraphCodecCasesProperties `json:"properties"`
	Json       GraphCodecCasesJson       `json:"json"`
	Tags       []string                  `json:"tags"`
	LinksTo    *string                   `json:"linksTo"`
	Holds      json.RawMessage           `json:"holds"`
}

// GraphCodecCasesReadProperties is read_properties of GraphCodecCases's
// model.
type GraphCodecCasesReadProperties struct {
	Id         *string                    `json:"id,omitempty"`
	ResourceId *string                    `json:"resourceId,omitempty"`
	Type       string                     `json:"type"`
	Motivation *GraphCodecCasesMotivation `json:"motivation,omitempty"`
	Created    *string                    `json:"created,omitempty"`
	Modified   *string                    `json:"modified,omitempty"`
	Source     *string                    `json:"source,omitempty"`
	Exact      *string                    `json:"exact,omitempty"`
	Selector   *string                    `json:"selector,omitempty"`
	Creator    *string                    `json:"creator,omitempty"`
	Generator  *string                    `json:"generator,omitempty"`
	Instrument *string                    `json:"instrument,omitempty"`
}

// GraphCodecCasesRead is read of GraphCodecCases's model.
type GraphCodecCasesRead struct {
	Properties GraphCodecCasesReadProperties `json:"properties"`
	Tags       []string                      `json:"tags"`
	Annotation json.RawMessage               `json:"annotation"`
}

// GraphCodecCasesRefused is refused of GraphCodecCases's model.
type GraphCodecCasesRefused struct {
	Properties GraphCodecCasesReadProperties `json:"properties"`
	Tags       []string                      `json:"tags"`
	Refused    string                        `json:"refused"`
}

// GraphCodecCasesAnnotationRead is annotation_read of GraphCodecCases's
// model: one of its members, the field of the one it is set.
type GraphCodecCasesAnnotationRead struct {
	Read    *GraphCodecCasesRead
	Refused *GraphCodecCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *GraphCodecCasesAnnotationRead) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"properties", "tags", "annotation"}, stated: []string{"properties", "tags", "annotation"}, into: &v.Read},
		{kind: kindObject, required: []string{"properties", "tags", "refused"}, stated: []string{"properties", "tags", "refused"}, into: &v.Refused},
	})
}

// GraphCodecCasesUpdates is updates of GraphCodecCases's model.
type GraphCodecCasesUpdates struct {
	Body     *[]json.RawMessage `json:"body,omitempty"`
	Modified *string            `json:"modified,omitempty"`
	Target   json.RawMessage    `json:"target,omitempty"`
	Id       *string            `json:"id,omitempty"`
}

// GraphCodecCasesUpdated is updated of GraphCodecCases's model.
type GraphCodecCasesUpdated struct {
	Current    json.RawMessage        `json:"current"`
	Updates    GraphCodecCasesUpdates `json:"updates"`
	Annotation json.RawMessage        `json:"annotation"`
}

// GraphCodecCasesAnnotationUpdatedRefused is annotation_updated_refused of
// GraphCodecCases's model.
type GraphCodecCasesAnnotationUpdatedRefused struct {
	Current json.RawMessage        `json:"current"`
	Updates GraphCodecCasesUpdates `json:"updates"`
	Refused string                 `json:"refused"`
}

// GraphCodecCasesAnnotationUpdated is annotation_updated of GraphCodecCases's
// model: one of its members, the field of the one it is set.
type GraphCodecCasesAnnotationUpdated struct {
	Updated *GraphCodecCasesUpdated
	Refused *GraphCodecCasesAnnotationUpdatedRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *GraphCodecCasesAnnotationUpdated) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"current", "updates", "annotation"}, stated: []string{"current", "updates", "annotation"}, into: &v.Updated},
		{kind: kindObject, required: []string{"current", "updates", "refused"}, stated: []string{"current", "updates", "refused"}, into: &v.Refused},
	})
}

// GraphCodecCasesMadeAs is made_as of GraphCodecCases's model.
type GraphCodecCasesMadeAs string

// The values of GraphCodecCasesMadeAs.
const (
	GraphCodecCasesMadeAsMessage         GraphCodecCasesMadeAs = "message"
	GraphCodecCasesMadeAsInstructions    GraphCodecCasesMadeAs = "instructions"
	GraphCodecCasesMadeAsToolDefinitions GraphCodecCasesMadeAs = "tool-definitions"
)

// Valid is whether e is one of GraphCodecCasesMadeAs's values.
func (e GraphCodecCasesMadeAs) Valid() bool {
	switch e {
	case GraphCodecCasesMadeAsMessage, GraphCodecCasesMadeAsInstructions, GraphCodecCasesMadeAsToolDefinitions:
		return true
	}
	return false
}

// GraphCodecCasesStoredProperties is stored_properties of GraphCodecCases's
// model.
type GraphCodecCasesStoredProperties struct {
	Id              string                 `json:"id"`
	Name            string                 `json:"name"`
	EntityTypes     []string               `json:"entityTypes"`
	Format          string                 `json:"format"`
	Archived        bool                   `json:"archived"`
	Created         string                 `json:"created"`
	ContentChecksum string                 `json:"contentChecksum"`
	StorageUri      *string                `json:"storageUri,omitempty"`
	MadeAs          *GraphCodecCasesMadeAs `json:"madeAs,omitempty"`
}

// GraphCodecCasesStoredJson is stored_json of GraphCodecCases's model.
type GraphCodecCasesStoredJson struct {
	Creator json.RawMessage `json:"creator"`
}

// GraphCodecCasesStored is stored of GraphCodecCases's model.
type GraphCodecCasesStored struct {
	Resource   json.RawMessage                 `json:"resource"`
	Properties GraphCodecCasesStoredProperties `json:"properties"`
	Json       GraphCodecCasesStoredJson       `json:"json"`
	Holds      json.RawMessage                 `json:"holds"`
}

// GraphCodecCasesResourceStoredRefused is resource_stored_refused of
// GraphCodecCases's model.
type GraphCodecCasesResourceStoredRefused struct {
	Resource json.RawMessage `json:"resource"`
	Refused  string          `json:"refused"`
}

// GraphCodecCasesResourceStored is resource_stored of GraphCodecCases's
// model: one of its members, the field of the one it is set.
type GraphCodecCasesResourceStored struct {
	Stored  *GraphCodecCasesStored
	Refused *GraphCodecCasesResourceStoredRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *GraphCodecCasesResourceStored) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"resource", "properties", "json", "holds"}, stated: []string{"resource", "properties", "json", "holds"}, into: &v.Stored},
		{kind: kindObject, required: []string{"resource", "refused"}, stated: []string{"resource", "refused"}, into: &v.Refused},
	})
}

// GraphCodecCasesResourceReadReadProperties is resource_read_read_properties
// of GraphCodecCases's model.
type GraphCodecCasesResourceReadReadProperties struct {
	Id              *string                `json:"id,omitempty"`
	Name            *string                `json:"name,omitempty"`
	EntityTypes     *[]string              `json:"entityTypes,omitempty"`
	Format          *string                `json:"format,omitempty"`
	Archived        *bool                  `json:"archived,omitempty"`
	Created         *string                `json:"created,omitempty"`
	ContentChecksum *string                `json:"contentChecksum,omitempty"`
	StorageUri      string                 `json:"storageUri"`
	MadeAs          *GraphCodecCasesMadeAs `json:"madeAs,omitempty"`
	Creator         *string                `json:"creator,omitempty"`
}

// GraphCodecCasesResourceReadRead is resource_read_read of GraphCodecCases's
// model.
type GraphCodecCasesResourceReadRead struct {
	Properties GraphCodecCasesResourceReadReadProperties `json:"properties"`
	Resource   json.RawMessage                           `json:"resource"`
}

// GraphCodecCasesResourceReadRefused is resource_read_refused of
// GraphCodecCases's model.
type GraphCodecCasesResourceReadRefused struct {
	Properties GraphCodecCasesResourceReadReadProperties `json:"properties"`
	Refused    string                                    `json:"refused"`
}

// GraphCodecCasesResourceRead is resource_read of GraphCodecCases's model:
// one of its members, the field of the one it is set.
type GraphCodecCasesResourceRead struct {
	Read    *GraphCodecCasesResourceReadRead
	Refused *GraphCodecCasesResourceReadRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *GraphCodecCasesResourceRead) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"properties", "resource"}, stated: []string{"properties", "resource"}, into: &v.Read},
		{kind: kindObject, required: []string{"properties", "refused"}, stated: []string{"properties", "refused"}, into: &v.Refused},
	})
}

// GraphCodecCasesConversationStoredProperties is
// conversation_stored_properties of GraphCodecCases's model.
type GraphCodecCasesConversationStoredProperties struct {
	Id      string `json:"id"`
	Created string `json:"created"`
}

// GraphCodecCasesConversationStored is conversation_stored of
// GraphCodecCases's model.
type GraphCodecCasesConversationStored struct {
	ConversationId string                                      `json:"conversationId"`
	Began          string                                      `json:"began"`
	Properties     GraphCodecCasesConversationStoredProperties `json:"properties"`
}

// GraphCodecCasesTurnStoredProperties is turn_stored_properties of
// GraphCodecCases's model.
type GraphCodecCasesTurnStoredProperties struct {
	Id             string `json:"id"`
	ConversationId string `json:"conversationId"`
	TurnId         string `json:"turnId"`
}

// GraphCodecCasesTurnStored is turn_stored of GraphCodecCases's model.
type GraphCodecCasesTurnStored struct {
	ConversationId string                              `json:"conversationId"`
	TurnId         string                              `json:"turnId"`
	Properties     GraphCodecCasesTurnStoredProperties `json:"properties"`
}

// GraphCodecCasesCasesItem is cases_item of GraphCodecCases's model.
type GraphCodecCasesCasesItem struct {
	Why                string                             `json:"why"`
	AnnotationStored   *GraphCodecCasesAnnotationStored   `json:"annotationStored,omitempty"`
	AnnotationRead     *GraphCodecCasesAnnotationRead     `json:"annotationRead,omitempty"`
	AnnotationUpdated  *GraphCodecCasesAnnotationUpdated  `json:"annotationUpdated,omitempty"`
	ResourceStored     *GraphCodecCasesResourceStored     `json:"resourceStored,omitempty"`
	ResourceRead       *GraphCodecCasesResourceRead       `json:"resourceRead,omitempty"`
	ConversationStored *GraphCodecCasesConversationStored `json:"conversationStored,omitempty"`
	TurnStored         *GraphCodecCasesTurnStored         `json:"turnStored,omitempty"`
}

// GraphCodecCases is the table, as its schema's model states it.
type GraphCodecCases struct {
	Comment string                     `json:"$comment"`
	Cases   []GraphCodecCasesCasesItem `json:"cases"`
}

// GraphDatabaseCasesCasesItem is cases_item of GraphDatabaseCases's model.
type GraphDatabaseCasesCasesItem struct {
	Why      string `json:"why"`
	Kb       string `json:"kb"`
	Database string `json:"database"`
}

// GraphDatabaseCases is the table, as its schema's model states it.
type GraphDatabaseCases struct {
	Comment string                        `json:"$comment"`
	Cases   []GraphDatabaseCasesCasesItem `json:"cases"`
}

// GraphStoreCasesResourceStored is resource_stored of GraphStoreCases's
// model.
type GraphStoreCasesResourceStored struct {
	Write    string          `json:"write"`
	Resource json.RawMessage `json:"resource"`
	Refused  *string         `json:"refused,omitempty"`
}

// GraphStoreCasesResourceChanged is resource_changed of GraphStoreCases's
// model.
type GraphStoreCasesResourceChanged struct {
	Write       string    `json:"write"`
	ResourceId  string    `json:"resourceId"`
	Archived    *bool     `json:"archived,omitempty"`
	EntityTypes *[]string `json:"entityTypes,omitempty"`
	Refused     *string   `json:"refused,omitempty"`
}

// GraphStoreCasesResourceDeleted is resource_deleted of GraphStoreCases's
// model.
type GraphStoreCasesResourceDeleted struct {
	Write      string `json:"write"`
	ResourceId string `json:"resourceId"`
}

// GraphStoreCasesAnnotationStored is annotation_stored of GraphStoreCases's
// model.
type GraphStoreCasesAnnotationStored struct {
	Write      string          `json:"write"`
	Annotation json.RawMessage `json:"annotation"`
	Refused    *string         `json:"refused,omitempty"`
}

// GraphStoreCasesGraphCodecCasesUpdates is graph_codec_cases_updates of
// GraphStoreCases's model.
type GraphStoreCasesGraphCodecCasesUpdates struct {
	Body     *[]json.RawMessage `json:"body,omitempty"`
	Modified *string            `json:"modified,omitempty"`
	Target   json.RawMessage    `json:"target,omitempty"`
	Id       *string            `json:"id,omitempty"`
}

// GraphStoreCasesAnnotationUpdated is annotation_updated of GraphStoreCases's
// model.
type GraphStoreCasesAnnotationUpdated struct {
	Write        string                                `json:"write"`
	AnnotationId string                                `json:"annotationId"`
	Updates      GraphStoreCasesGraphCodecCasesUpdates `json:"updates"`
	Refused      *string                               `json:"refused,omitempty"`
}

// GraphStoreCasesAnnotationDeleted is annotation_deleted of GraphStoreCases's
// model.
type GraphStoreCasesAnnotationDeleted struct {
	Write        string `json:"write"`
	AnnotationId string `json:"annotationId"`
}

// GraphStoreCasesTurnStored is turn_stored of GraphStoreCases's model.
type GraphStoreCasesTurnStored struct {
	Write          string  `json:"write"`
	ConversationId string  `json:"conversationId"`
	TurnId         string  `json:"turnId"`
	PriorTurnId    *string `json:"priorTurnId,omitempty"`
	ResourceId     string  `json:"resourceId"`
	Created        string  `json:"created"`
	Refused        *string `json:"refused,omitempty"`
}

// GraphStoreCasesTextsGiven is texts_given of GraphStoreCases's model.
type GraphStoreCasesTextsGiven struct {
	Write          string   `json:"write"`
	ConversationId string   `json:"conversationId"`
	ResourceIds    []string `json:"resourceIds"`
	Refused        *string  `json:"refused,omitempty"`
}

// GraphStoreCasesConversationDeleted is conversation_deleted of
// GraphStoreCases's model.
type GraphStoreCasesConversationDeleted struct {
	Write          string `json:"write"`
	ConversationId string `json:"conversationId"`
}

// GraphStoreCasesCleared is cleared of GraphStoreCases's model.
type GraphStoreCasesCleared struct {
	Write string `json:"write"`
}

// GraphStoreCasesWritesItem is writes_item of GraphStoreCases's model: one of
// its members, the field of the one it is set.
type GraphStoreCasesWritesItem struct {
	ResourceStored      *GraphStoreCasesResourceStored
	ResourceChanged     *GraphStoreCasesResourceChanged
	ResourceDeleted     *GraphStoreCasesResourceDeleted
	AnnotationStored    *GraphStoreCasesAnnotationStored
	AnnotationUpdated   *GraphStoreCasesAnnotationUpdated
	AnnotationDeleted   *GraphStoreCasesAnnotationDeleted
	TurnStored          *GraphStoreCasesTurnStored
	TextsGiven          *GraphStoreCasesTextsGiven
	ConversationDeleted *GraphStoreCasesConversationDeleted
	Cleared             *GraphStoreCasesCleared
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *GraphStoreCasesWritesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"write", "resource"}, stated: []string{"write", "resource", "refused"}, fixed: map[string]string{"write": "\"resourceStored\""}, into: &v.ResourceStored},
		{kind: kindObject, required: []string{"write", "resourceId"}, stated: []string{"write", "resourceId", "archived", "entityTypes", "refused"}, fixed: map[string]string{"write": "\"resourceChanged\""}, into: &v.ResourceChanged},
		{kind: kindObject, required: []string{"write", "resourceId"}, stated: []string{"write", "resourceId"}, fixed: map[string]string{"write": "\"resourceDeleted\""}, into: &v.ResourceDeleted},
		{kind: kindObject, required: []string{"write", "annotation"}, stated: []string{"write", "annotation", "refused"}, fixed: map[string]string{"write": "\"annotationStored\""}, into: &v.AnnotationStored},
		{kind: kindObject, required: []string{"write", "annotationId", "updates"}, stated: []string{"write", "annotationId", "updates", "refused"}, fixed: map[string]string{"write": "\"annotationUpdated\""}, into: &v.AnnotationUpdated},
		{kind: kindObject, required: []string{"write", "annotationId"}, stated: []string{"write", "annotationId"}, fixed: map[string]string{"write": "\"annotationDeleted\""}, into: &v.AnnotationDeleted},
		{kind: kindObject, required: []string{"write", "conversationId", "turnId", "resourceId", "created"}, stated: []string{"write", "conversationId", "turnId", "priorTurnId", "resourceId", "created", "refused"}, fixed: map[string]string{"write": "\"turnStored\""}, into: &v.TurnStored},
		{kind: kindObject, required: []string{"write", "conversationId", "resourceIds"}, stated: []string{"write", "conversationId", "resourceIds", "refused"}, fixed: map[string]string{"write": "\"textsGiven\""}, into: &v.TextsGiven},
		{kind: kindObject, required: []string{"write", "conversationId"}, stated: []string{"write", "conversationId"}, fixed: map[string]string{"write": "\"conversationDeleted\""}, into: &v.ConversationDeleted},
		{kind: kindObject, required: []string{"write"}, stated: []string{"write"}, fixed: map[string]string{"write": "\"cleared\""}, into: &v.Cleared},
	})
}

// GraphStoreCasesResourceRead is resource_read of GraphStoreCases's model.
type GraphStoreCasesResourceRead struct {
	Read       string          `json:"read"`
	ResourceId string          `json:"resourceId"`
	Answers    json.RawMessage `json:"answers,omitempty"`
}

// GraphStoreCasesAnswers is answers of GraphStoreCases's model.
type GraphStoreCasesAnswers struct {
	Resources []string `json:"resources"`
	Total     int      `json:"total"`
}

// GraphStoreCasesResourcesListed is resources_listed of GraphStoreCases's
// model.
type GraphStoreCasesResourcesListed struct {
	Read        string                 `json:"read"`
	EntityTypes []string               `json:"entityTypes"`
	Search      *string                `json:"search,omitempty"`
	Archived    *bool                  `json:"archived,omitempty"`
	Offset      int                    `json:"offset"`
	Limit       int                    `json:"limit"`
	Answers     GraphStoreCasesAnswers `json:"answers"`
}

// GraphStoreCasesAnnotationRead is annotation_read of GraphStoreCases's
// model.
type GraphStoreCasesAnnotationRead struct {
	Read         string          `json:"read"`
	AnnotationId string          `json:"annotationId"`
	Answers      json.RawMessage `json:"answers,omitempty"`
}

// GraphStoreCasesAnnotationsOfResource is annotations_of_resource of
// GraphStoreCases's model.
type GraphStoreCasesAnnotationsOfResource struct {
	Read       string   `json:"read"`
	ResourceId string   `json:"resourceId"`
	Answers    []string `json:"answers"`
}

// GraphStoreCasesMotivation is motivation of GraphStoreCases's model.
type GraphStoreCasesMotivation string

// The values of GraphStoreCasesMotivation.
const (
	GraphStoreCasesMotivationAssessing    GraphStoreCasesMotivation = "assessing"
	GraphStoreCasesMotivationCommenting   GraphStoreCasesMotivation = "commenting"
	GraphStoreCasesMotivationHighlighting GraphStoreCasesMotivation = "highlighting"
	GraphStoreCasesMotivationLinking      GraphStoreCasesMotivation = "linking"
	GraphStoreCasesMotivationTagging      GraphStoreCasesMotivation = "tagging"
)

// Valid is whether e is one of GraphStoreCasesMotivation's values.
func (e GraphStoreCasesMotivation) Valid() bool {
	switch e {
	case GraphStoreCasesMotivationAssessing, GraphStoreCasesMotivationCommenting, GraphStoreCasesMotivationHighlighting, GraphStoreCasesMotivationLinking, GraphStoreCasesMotivationTagging:
		return true
	}
	return false
}

// GraphStoreCasesKind is kind of GraphStoreCases's model.
type GraphStoreCasesKind string

// The values of GraphStoreCasesKind.
const (
	GraphStoreCasesKindAnnotation   GraphStoreCasesKind = "annotation"
	GraphStoreCasesKindConversation GraphStoreCasesKind = "conversation"
)

// Valid is whether e is one of GraphStoreCasesKind's values.
func (e GraphStoreCasesKind) Valid() bool {
	switch e {
	case GraphStoreCasesKindAnnotation, GraphStoreCasesKindConversation:
		return true
	}
	return false
}

// GraphStoreCasesAnswersItem is answers_item of GraphStoreCases's model.
type GraphStoreCasesAnswersItem struct {
	Kind GraphStoreCasesKind `json:"kind"`
	Id   string              `json:"id"`
}

// GraphStoreCasesReferencedBy is referenced_by of GraphStoreCases's model.
type GraphStoreCasesReferencedBy struct {
	Read       string                       `json:"read"`
	ResourceId string                       `json:"resourceId"`
	Motivation *GraphStoreCasesMotivation   `json:"motivation,omitempty"`
	Answers    []GraphStoreCasesAnswersItem `json:"answers"`
}

// GraphStoreCasesTurnsItem is turns_item of GraphStoreCases's model.
type GraphStoreCasesTurnsItem struct {
	TurnId      string  `json:"turnId"`
	PriorTurnId *string `json:"priorTurnId,omitempty"`
	ResourceId  string  `json:"resourceId"`
}

// GraphStoreCasesConversationReadAnswers is conversation_read_answers of
// GraphStoreCases's model.
type GraphStoreCasesConversationReadAnswers struct {
	ConversationId string                     `json:"conversationId"`
	Created        string                     `json:"created"`
	Turns          []GraphStoreCasesTurnsItem `json:"turns"`
	Given          []string                   `json:"given"`
}

// GraphStoreCasesConversationRead is conversation_read of GraphStoreCases's
// model.
type GraphStoreCasesConversationRead struct {
	Read           string                                  `json:"read"`
	ConversationId string                                  `json:"conversationId"`
	Answers        *GraphStoreCasesConversationReadAnswers `json:"answers,omitempty"`
}

// GraphStoreCasesAnswersValue is answers_value of GraphStoreCases's model.
type GraphStoreCasesAnswersValue struct {
	Annotations   []string `json:"annotations"`
	Bidirectional bool     `json:"bidirectional"`
}

// GraphStoreCasesConnections is connections of GraphStoreCases's model.
type GraphStoreCasesConnections struct {
	Read       string                                 `json:"read"`
	ResourceId string                                 `json:"resourceId"`
	Answers    map[string]GraphStoreCasesAnswersValue `json:"answers"`
}

// GraphStoreCasesEntityTypesCountedAnswersItem is
// entity_types_counted_answers_item of GraphStoreCases's model.
type GraphStoreCasesEntityTypesCountedAnswersItem struct {
	Type  string `json:"type"`
	Count int    `json:"count"`
}

// GraphStoreCasesEntityTypesCounted is entity_types_counted of
// GraphStoreCases's model.
type GraphStoreCasesEntityTypesCounted struct {
	Read    string                                         `json:"read"`
	Answers []GraphStoreCasesEntityTypesCountedAnswersItem `json:"answers"`
}

// GraphStoreCasesReadsItem is reads_item of GraphStoreCases's model: one of
// its members, the field of the one it is set.
type GraphStoreCasesReadsItem struct {
	ResourceRead          *GraphStoreCasesResourceRead
	ResourcesListed       *GraphStoreCasesResourcesListed
	AnnotationRead        *GraphStoreCasesAnnotationRead
	AnnotationsOfResource *GraphStoreCasesAnnotationsOfResource
	ReferencedBy          *GraphStoreCasesReferencedBy
	ConversationRead      *GraphStoreCasesConversationRead
	Connections           *GraphStoreCasesConnections
	EntityTypesCounted    *GraphStoreCasesEntityTypesCounted
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *GraphStoreCasesReadsItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"read", "resourceId"}, stated: []string{"read", "resourceId", "answers"}, fixed: map[string]string{"read": "\"resourceRead\""}, into: &v.ResourceRead},
		{kind: kindObject, required: []string{"read", "entityTypes", "offset", "limit", "answers"}, stated: []string{"read", "entityTypes", "search", "archived", "offset", "limit", "answers"}, fixed: map[string]string{"read": "\"resourcesListed\""}, into: &v.ResourcesListed},
		{kind: kindObject, required: []string{"read", "annotationId"}, stated: []string{"read", "annotationId", "answers"}, fixed: map[string]string{"read": "\"annotationRead\""}, into: &v.AnnotationRead},
		{kind: kindObject, required: []string{"read", "resourceId", "answers"}, stated: []string{"read", "resourceId", "answers"}, fixed: map[string]string{"read": "\"annotationsOfResource\""}, into: &v.AnnotationsOfResource},
		{kind: kindObject, required: []string{"read", "resourceId", "answers"}, stated: []string{"read", "resourceId", "motivation", "answers"}, fixed: map[string]string{"read": "\"referencedBy\""}, into: &v.ReferencedBy},
		{kind: kindObject, required: []string{"read", "conversationId"}, stated: []string{"read", "conversationId", "answers"}, fixed: map[string]string{"read": "\"conversationRead\""}, into: &v.ConversationRead},
		{kind: kindObject, required: []string{"read", "resourceId", "answers"}, stated: []string{"read", "resourceId", "answers"}, fixed: map[string]string{"read": "\"connections\""}, into: &v.Connections},
		{kind: kindObject, required: []string{"read", "answers"}, stated: []string{"read", "answers"}, fixed: map[string]string{"read": "\"entityTypesCounted\""}, into: &v.EntityTypesCounted},
	})
}

// GraphStoreCasesCasesItem is cases_item of GraphStoreCases's model.
type GraphStoreCasesCasesItem struct {
	Why    string                      `json:"why"`
	Writes []GraphStoreCasesWritesItem `json:"writes"`
	Reads  []GraphStoreCasesReadsItem  `json:"reads"`
}

// GraphStoreCases is the table, as its schema's model states it.
type GraphStoreCases struct {
	Comment string                     `json:"$comment"`
	Cases   []GraphStoreCasesCasesItem `json:"cases"`
}

// IdentifiersLinkCasesKnowledgeBase is knowledge_base of
// IdentifiersLinkCases's model.
type IdentifiersLinkCasesKnowledgeBase struct {
	Kind string `json:"kind"`
}

// IdentifiersLinkCasesResource is resource of IdentifiersLinkCases's model.
type IdentifiersLinkCasesResource struct {
	Kind       string `json:"kind"`
	ResourceId string `json:"resourceId"`
}

// IdentifiersLinkCasesAnnotation is annotation of IdentifiersLinkCases's
// model.
type IdentifiersLinkCasesAnnotation struct {
	Kind         string `json:"kind"`
	ResourceId   string `json:"resourceId"`
	AnnotationId string `json:"annotationId"`
}

// IdentifiersLinkCasesVocabulary is vocabulary of IdentifiersLinkCases's
// model.
type IdentifiersLinkCasesVocabulary struct {
	Kind string `json:"kind"`
}

// IdentifiersLinkCasesPrincipal is principal of IdentifiersLinkCases's model.
type IdentifiersLinkCasesPrincipal struct {
	Kind         string `json:"kind"`
	PrincipalDid string `json:"principalDid"`
}

// IdentifiersLinkCasesConversation is conversation of IdentifiersLinkCases's
// model.
type IdentifiersLinkCasesConversation struct {
	Kind           string `json:"kind"`
	ConversationId string `json:"conversationId"`
}

// IdentifiersLinkCasesNames is names of IdentifiersLinkCases's model: one of
// its members, the field of the one it is set.
type IdentifiersLinkCasesNames struct {
	KnowledgeBase *IdentifiersLinkCasesKnowledgeBase
	Resource      *IdentifiersLinkCasesResource
	Annotation    *IdentifiersLinkCasesAnnotation
	Vocabulary    *IdentifiersLinkCasesVocabulary
	Principal     *IdentifiersLinkCasesPrincipal
	Conversation  *IdentifiersLinkCasesConversation
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *IdentifiersLinkCasesNames) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"kind"}, stated: []string{"kind"}, fixed: map[string]string{"kind": "\"knowledge-base\""}, into: &v.KnowledgeBase},
		{kind: kindObject, required: []string{"kind", "resourceId"}, stated: []string{"kind", "resourceId"}, fixed: map[string]string{"kind": "\"resource\""}, into: &v.Resource},
		{kind: kindObject, required: []string{"kind", "resourceId", "annotationId"}, stated: []string{"kind", "resourceId", "annotationId"}, fixed: map[string]string{"kind": "\"annotation\""}, into: &v.Annotation},
		{kind: kindObject, required: []string{"kind"}, stated: []string{"kind"}, fixed: map[string]string{"kind": "\"vocabulary\""}, into: &v.Vocabulary},
		{kind: kindObject, required: []string{"kind", "principalDid"}, stated: []string{"kind", "principalDid"}, fixed: map[string]string{"kind": "\"principal\""}, into: &v.Principal},
		{kind: kindObject, required: []string{"kind", "conversationId"}, stated: []string{"kind", "conversationId"}, fixed: map[string]string{"kind": "\"conversation\""}, into: &v.Conversation},
	})
}

// IdentifiersLinkCasesLinksItem is links_item of IdentifiersLinkCases's
// model.
type IdentifiersLinkCasesLinksItem struct {
	Why           string                    `json:"why"`
	Link          string                    `json:"link"`
	KnowledgeBase string                    `json:"knowledgeBase"`
	Names         IdentifiersLinkCasesNames `json:"names"`
}

// IdentifiersLinkCasesSpellingsItem is spellings_item of
// IdentifiersLinkCases's model.
type IdentifiersLinkCasesSpellingsItem struct {
	Why           string                    `json:"why"`
	Spelling      string                    `json:"spelling"`
	KnowledgeBase string                    `json:"knowledgeBase"`
	Names         IdentifiersLinkCasesNames `json:"names"`
}

// IdentifiersLinkCasesRefusedItem is refused_item of IdentifiersLinkCases's
// model.
type IdentifiersLinkCasesRefusedItem struct {
	Why  string `json:"why"`
	Link string `json:"link"`
}

// IdentifiersLinkCases is the table, as its schema's model states it.
type IdentifiersLinkCases struct {
	Comment   string                              `json:"$comment"`
	Links     []IdentifiersLinkCasesLinksItem     `json:"links"`
	Spellings []IdentifiersLinkCasesSpellingsItem `json:"spellings"`
	Refused   []IdentifiersLinkCasesRefusedItem   `json:"refused"`
}

// InferenceDriverCasesInferenceProvider is inference_provider of
// InferenceDriverCases's model.
type InferenceDriverCasesInferenceProvider string

// The values of InferenceDriverCasesInferenceProvider.
const (
	InferenceDriverCasesInferenceProviderAnthropic InferenceDriverCasesInferenceProvider = "anthropic"
	InferenceDriverCasesInferenceProviderGoogle    InferenceDriverCasesInferenceProvider = "google"
	InferenceDriverCasesInferenceProviderLlamacpp  InferenceDriverCasesInferenceProvider = "llamacpp"
	InferenceDriverCasesInferenceProviderOllama    InferenceDriverCasesInferenceProvider = "ollama"
	InferenceDriverCasesInferenceProviderOpenai    InferenceDriverCasesInferenceProvider = "openai"
	InferenceDriverCasesInferenceProviderTogether  InferenceDriverCasesInferenceProvider = "together"
	InferenceDriverCasesInferenceProviderVllm      InferenceDriverCasesInferenceProvider = "vllm"
)

// Valid is whether e is one of InferenceDriverCasesInferenceProvider's
// values.
func (e InferenceDriverCasesInferenceProvider) Valid() bool {
	switch e {
	case InferenceDriverCasesInferenceProviderAnthropic, InferenceDriverCasesInferenceProviderGoogle, InferenceDriverCasesInferenceProviderLlamacpp, InferenceDriverCasesInferenceProviderOllama, InferenceDriverCasesInferenceProviderOpenai, InferenceDriverCasesInferenceProviderTogether, InferenceDriverCasesInferenceProviderVllm:
		return true
	}
	return false
}

// InferenceDriverCasesProvidersValue is providers_value of
// InferenceDriverCases's model.
type InferenceDriverCasesProvidersValue struct {
	KeyHeader      string `json:"keyHeader"`
	KeyValue       string `json:"keyValue"`
	AtOnce         int    `json:"atOnce"`
	ChecksYield    bool   `json:"checksYield"`
	ConnectSeconds int    `json:"connectSeconds"`
	LimitsSeconds  *int   `json:"limitsSeconds,omitempty"`
}

// InferenceDriverCasesModelsValue is models_value of InferenceDriverCases's
// model.
type InferenceDriverCasesModelsValue struct {
	Provider           InferenceDriverCasesInferenceProvider `json:"provider"`
	ContextTokens      int                                   `json:"contextTokens"`
	MaxInputTokens     *int                                  `json:"maxInputTokens,omitempty"`
	MaxOutputTokens    int                                   `json:"maxOutputTokens"`
	AcceptsTemperature *bool                                 `json:"acceptsTemperature,omitempty"`
	HoldsToSchema      *bool                                 `json:"holdsToSchema,omitempty"`
	ThinkingOff        *bool                                 `json:"thinkingOff,omitempty"`
	Efforts            *[]string                             `json:"efforts,omitempty"`
	LeastBudget        *int                                  `json:"leastBudget,omitempty"`
}

// InferenceDriverCasesFailure is failure of InferenceDriverCases's model.
type InferenceDriverCasesFailure struct {
	Row        string  `json:"row"`
	Says       string  `json:"says"`
	Raises     *string `json:"raises,omitempty"`
	Status     *int    `json:"status,omitempty"`
	StopReason *string `json:"stopReason,omitempty"`
}

// InferenceDriverCasesUnmadeItem is unmade_item of InferenceDriverCases's
// model.
type InferenceDriverCasesUnmadeItem struct {
	Why     string                      `json:"why"`
	Name    string                      `json:"name"`
	Model   string                      `json:"model"`
	Failure InferenceDriverCasesFailure `json:"failure"`
}

// InferenceDriverCasesLimitsItem is limits_item of InferenceDriverCases's
// model.
type InferenceDriverCasesLimitsItem struct {
	Why        string                       `json:"why"`
	Name       string                       `json:"name"`
	Model      string                       `json:"model"`
	Asked      []string                     `json:"asked"`
	Status     *int                         `json:"status,omitempty"`
	Answer     json.RawMessage              `json:"answer,omitempty"`
	AnswerText *string                      `json:"answerText,omitempty"`
	Limits     json.RawMessage              `json:"limits,omitempty"`
	Failure    *InferenceDriverCasesFailure `json:"failure,omitempty"`
	Logged     []string                     `json:"logged"`
}

// InferenceDriverCasesService is service of InferenceDriverCases's model.
type InferenceDriverCasesService string

// The values of InferenceDriverCasesService.
const (
	InferenceDriverCasesServiceWorker    InferenceDriverCasesService = "worker"
	InferenceDriverCasesServiceLibrarian InferenceDriverCasesService = "librarian"
)

// Valid is whether e is one of InferenceDriverCasesService's values.
func (e InferenceDriverCasesService) Valid() bool {
	switch e {
	case InferenceDriverCasesServiceWorker, InferenceDriverCasesServiceLibrarian:
		return true
	}
	return false
}

// InferenceDriverCasesElements is elements of InferenceDriverCases's model.
type InferenceDriverCasesElements struct {
	Service InferenceDriverCasesService `json:"service"`
	Format  string                      `json:"format"`
}

// InferenceDriverCasesRequestsItem is requests_item of InferenceDriverCases's
// model.
type InferenceDriverCasesRequestsItem struct {
	Why         string                        `json:"why"`
	Name        string                        `json:"name"`
	Model       string                        `json:"model"`
	Prompt      string                        `json:"prompt"`
	MaxTokens   int                           `json:"maxTokens"`
	Temperature float64                       `json:"temperature"`
	Elements    *InferenceDriverCasesElements `json:"elements,omitempty"`
	Path        *string                       `json:"path,omitempty"`
	Body        *map[string]json.RawMessage   `json:"body,omitempty"`
	Failure     *InferenceDriverCasesFailure  `json:"failure,omitempty"`
}

// InferenceDriverCasesAnswersItem is answers_item of InferenceDriverCases's
// model.
type InferenceDriverCasesAnswersItem struct {
	Why          string                        `json:"why"`
	Name         string                        `json:"name"`
	Model        string                        `json:"model"`
	Structured   bool                          `json:"structured"`
	Status       *int                          `json:"status,omitempty"`
	Answer       json.RawMessage               `json:"answer,omitempty"`
	AnswerText   *string                       `json:"answerText,omitempty"`
	Text         *string                       `json:"text,omitempty"`
	Elements     *[]map[string]json.RawMessage `json:"elements,omitempty"`
	StopReason   *string                       `json:"stopReason,omitempty"`
	InputTokens  *int                          `json:"inputTokens,omitempty"`
	OutputTokens *int                          `json:"outputTokens,omitempty"`
	Failure      *InferenceDriverCasesFailure  `json:"failure,omitempty"`
	Logged       []string                      `json:"logged"`
}

// InferenceDriverCasesItemAnswersItem is item_answers_item of
// InferenceDriverCases's model.
type InferenceDriverCasesItemAnswersItem struct {
	Status  *int                        `json:"status,omitempty"`
	Headers *map[string]string          `json:"headers,omitempty"`
	DateIn  *int                        `json:"dateIn,omitempty"`
	Body    *map[string]json.RawMessage `json:"body,omitempty"`
}

// InferenceDriverCasesAskingsItem is askings_item of InferenceDriverCases's
// model.
type InferenceDriverCasesAskingsItem struct {
	Why          string                                 `json:"why"`
	Name         string                                 `json:"name"`
	Provider     *InferenceDriverCasesInferenceProvider `json:"provider,omitempty"`
	Answers      []InferenceDriverCasesItemAnswersItem  `json:"answers"`
	LeastWaitsMs []int                                  `json:"leastWaitsMs"`
	MostWaitsMs  *[]int                                 `json:"mostWaitsMs,omitempty"`
	Fails        *string                                `json:"fails,omitempty"`
}

// InferenceDriverCasesCountedItem is counted_item of InferenceDriverCases's
// model.
type InferenceDriverCasesCountedItem struct {
	Why        string                                  `json:"why"`
	Name       string                                  `json:"name"`
	Providers  []InferenceDriverCasesInferenceProvider `json:"providers"`
	Structured bool                                    `json:"structured"`
	Fails      *string                                 `json:"fails,omitempty"`
	Detail     *string                                 `json:"detail,omitempty"`
	Outcome    *string                                 `json:"outcome,omitempty"`
}

// InferenceDriverCases is the table, as its schema's model states it.
type InferenceDriverCases struct {
	Comment   string                                                                       `json:"$comment"`
	Providers map[InferenceDriverCasesInferenceProvider]InferenceDriverCasesProvidersValue `json:"providers"`
	Models    map[string]InferenceDriverCasesModelsValue                                   `json:"models"`
	Unmade    []InferenceDriverCasesUnmadeItem                                             `json:"unmade"`
	Limits    []InferenceDriverCasesLimitsItem                                             `json:"limits"`
	Requests  []InferenceDriverCasesRequestsItem                                           `json:"requests"`
	Answers   []InferenceDriverCasesAnswersItem                                            `json:"answers"`
	Askings   []InferenceDriverCasesAskingsItem                                            `json:"askings"`
	Counted   []InferenceDriverCasesCountedItem                                            `json:"counted"`
}

// JobsFilterCasesJobType is job_type of JobsFilterCases's model.
type JobsFilterCasesJobType string

// The values of JobsFilterCasesJobType.
const (
	JobsFilterCasesJobTypeMark  JobsFilterCasesJobType = "mark"
	JobsFilterCasesJobTypeYield JobsFilterCasesJobType = "yield"
)

// Valid is whether e is one of JobsFilterCasesJobType's values.
func (e JobsFilterCasesJobType) Valid() bool {
	switch e {
	case JobsFilterCasesJobTypeMark, JobsFilterCasesJobTypeYield:
		return true
	}
	return false
}

// JobsFilterCasesMotivation is motivation of JobsFilterCases's model.
type JobsFilterCasesMotivation string

// The values of JobsFilterCasesMotivation.
const (
	JobsFilterCasesMotivationAssessing    JobsFilterCasesMotivation = "assessing"
	JobsFilterCasesMotivationCommenting   JobsFilterCasesMotivation = "commenting"
	JobsFilterCasesMotivationHighlighting JobsFilterCasesMotivation = "highlighting"
	JobsFilterCasesMotivationLinking      JobsFilterCasesMotivation = "linking"
	JobsFilterCasesMotivationTagging      JobsFilterCasesMotivation = "tagging"
)

// Valid is whether e is one of JobsFilterCasesMotivation's values.
func (e JobsFilterCasesMotivation) Valid() bool {
	switch e {
	case JobsFilterCasesMotivationAssessing, JobsFilterCasesMotivationCommenting, JobsFilterCasesMotivationHighlighting, JobsFilterCasesMotivationLinking, JobsFilterCasesMotivationTagging:
		return true
	}
	return false
}

// JobsFilterCasesJobYield is job_yield of JobsFilterCases's model.
type JobsFilterCasesJobYield string

// The values of JobsFilterCasesJobYield.
const (
	JobsFilterCasesJobYieldResource     JobsFilterCasesJobYield = "resource"
	JobsFilterCasesJobYieldAnchoredText JobsFilterCasesJobYield = "anchored-text"
)

// Valid is whether e is one of JobsFilterCasesJobYield's values.
func (e JobsFilterCasesJobYield) Valid() bool {
	switch e {
	case JobsFilterCasesJobYieldResource, JobsFilterCasesJobYieldAnchoredText:
		return true
	}
	return false
}

// JobsFilterCasesParams is params of JobsFilterCases's model.
type JobsFilterCasesParams struct {
	Motivation      *JobsFilterCasesMotivation `json:"motivation,omitempty"`
	Yields          *JobsFilterCasesJobYield   `json:"yields,omitempty"`
	MediaType       *string                    `json:"mediaType,omitempty"`
	SchemaId        *string                    `json:"schemaId,omitempty"`
	Categories      *[]string                  `json:"categories,omitempty"`
	Title           *string                    `json:"title,omitempty"`
	StorageUri      *string                    `json:"storageUri,omitempty"`
	OutputMediaType *string                    `json:"outputMediaType,omitempty"`
	Tone            *string                    `json:"tone,omitempty"`
	Language        *string                    `json:"language,omitempty"`
	EntityTypes     *[]string                  `json:"entityTypes,omitempty"`
	ResourceId      *string                    `json:"resourceId,omitempty"`
}

// JobsFilterCasesJob is job of JobsFilterCases's model.
type JobsFilterCasesJob struct {
	JobType JobsFilterCasesJobType `json:"jobType"`
	Params  JobsFilterCasesParams  `json:"params"`
}

// JobsFilterCasesCasesItem is cases_item of JobsFilterCases's model.
type JobsFilterCasesCasesItem struct {
	Why     string             `json:"why"`
	Filter  json.RawMessage    `json:"filter"`
	Job     JobsFilterCasesJob `json:"job"`
	Matches bool               `json:"matches"`
}

// JobsFilterCases is the table, as its schema's model states it.
type JobsFilterCases struct {
	Comment string                     `json:"$comment"`
	Cases   []JobsFilterCasesCasesItem `json:"cases"`
}

// JobsIdCasesCasesItem is cases_item of JobsIdCases's model.
type JobsIdCasesCasesItem struct {
	Why        string `json:"why"`
	Requester  string `json:"requester"`
	ResourceId string `json:"resourceId"`
	Key        string `json:"key"`
	Id         string `json:"id"`
}

// JobsIdCases is the table, as its schema's model states it.
type JobsIdCases struct {
	Comment string                 `json:"$comment"`
	Cases   []JobsIdCasesCasesItem `json:"cases"`
}

// JobsRetryCasesFailureClass is failure_class of JobsRetryCases's model.
type JobsRetryCasesFailureClass string

// The values of JobsRetryCasesFailureClass.
const (
	JobsRetryCasesFailureClassTransient     JobsRetryCasesFailureClass = "transient"
	JobsRetryCasesFailureClassDeterministic JobsRetryCasesFailureClass = "deterministic"
	JobsRetryCasesFailureClassWithheld      JobsRetryCasesFailureClass = "withheld"
)

// Valid is whether e is one of JobsRetryCasesFailureClass's values.
func (e JobsRetryCasesFailureClass) Valid() bool {
	switch e {
	case JobsRetryCasesFailureClassTransient, JobsRetryCasesFailureClassDeterministic, JobsRetryCasesFailureClassWithheld:
		return true
	}
	return false
}

// JobsRetryCasesCasesItem is cases_item of JobsRetryCases's model.
type JobsRetryCasesCasesItem struct {
	Why          string                      `json:"why"`
	RetryCount   int                         `json:"retryCount"`
	MaxRetries   int                         `json:"maxRetries"`
	FailureClass *JobsRetryCasesFailureClass `json:"failureClass,omitempty"`
	StopAsked    *bool                       `json:"stopAsked,omitempty"`
	ResourceMade *bool                       `json:"resourceMade,omitempty"`
	Retries      bool                        `json:"retries"`
}

// JobsRetryCases is the table, as its schema's model states it.
type JobsRetryCases struct {
	Comment string                    `json:"$comment"`
	Cases   []JobsRetryCasesCasesItem `json:"cases"`
}

// JobsTurnCasesJobType is job_type of JobsTurnCases's model.
type JobsTurnCasesJobType string

// The values of JobsTurnCasesJobType.
const (
	JobsTurnCasesJobTypeMark  JobsTurnCasesJobType = "mark"
	JobsTurnCasesJobTypeYield JobsTurnCasesJobType = "yield"
)

// Valid is whether e is one of JobsTurnCasesJobType's values.
func (e JobsTurnCasesJobType) Valid() bool {
	switch e {
	case JobsTurnCasesJobTypeMark, JobsTurnCasesJobTypeYield:
		return true
	}
	return false
}

// JobsTurnCasesJobYield is job_yield of JobsTurnCases's model.
type JobsTurnCasesJobYield string

// The values of JobsTurnCasesJobYield.
const (
	JobsTurnCasesJobYieldResource     JobsTurnCasesJobYield = "resource"
	JobsTurnCasesJobYieldAnchoredText JobsTurnCasesJobYield = "anchored-text"
)

// Valid is whether e is one of JobsTurnCasesJobYield's values.
func (e JobsTurnCasesJobYield) Valid() bool {
	switch e {
	case JobsTurnCasesJobYieldResource, JobsTurnCasesJobYieldAnchoredText:
		return true
	}
	return false
}

// JobsTurnCasesStatus is status of JobsTurnCases's model.
type JobsTurnCasesStatus string

// The values of JobsTurnCasesStatus.
const (
	JobsTurnCasesStatusPending   JobsTurnCasesStatus = "pending"
	JobsTurnCasesStatusRunning   JobsTurnCasesStatus = "running"
	JobsTurnCasesStatusComplete  JobsTurnCasesStatus = "complete"
	JobsTurnCasesStatusFailed    JobsTurnCasesStatus = "failed"
	JobsTurnCasesStatusCancelled JobsTurnCasesStatus = "cancelled"
)

// Valid is whether e is one of JobsTurnCasesStatus's values.
func (e JobsTurnCasesStatus) Valid() bool {
	switch e {
	case JobsTurnCasesStatusPending, JobsTurnCasesStatusRunning, JobsTurnCasesStatusComplete, JobsTurnCasesStatusFailed, JobsTurnCasesStatusCancelled:
		return true
	}
	return false
}

// JobsTurnCasesAskedOf is asked_of of JobsTurnCases's model.
type JobsTurnCasesAskedOf string

// The values of JobsTurnCasesAskedOf.
const (
	JobsTurnCasesAskedOfClaimant JobsTurnCasesAskedOf = "claimant"
	JobsTurnCasesAskedOfAnother  JobsTurnCasesAskedOf = "another"
)

// Valid is whether e is one of JobsTurnCasesAskedOf's values.
func (e JobsTurnCasesAskedOf) Valid() bool {
	switch e {
	case JobsTurnCasesAskedOfClaimant, JobsTurnCasesAskedOfAnother:
		return true
	}
	return false
}

// JobsTurnCasesQueueItem is queue_item of JobsTurnCases's model.
type JobsTurnCasesQueueItem struct {
	Id         string                 `json:"id"`
	JobType    JobsTurnCasesJobType   `json:"jobType"`
	Yields     *JobsTurnCasesJobYield `json:"yields,omitempty"`
	ResourceId string                 `json:"resourceId"`
	Status     JobsTurnCasesStatus    `json:"status"`
	Created    string                 `json:"created"`
	Rule       *bool                  `json:"rule,omitempty"`
	AskedOf    *JobsTurnCasesAskedOf  `json:"askedOf,omitempty"`
	ByHand     *bool                  `json:"byHand,omitempty"`
	Makes      *string                `json:"makes,omitempty"`
	Replaces   *bool                  `json:"replaces,omitempty"`
	StopAsked  *bool                  `json:"stopAsked,omitempty"`
}

// JobsTurnCasesCasesItem is cases_item of JobsTurnCases's model.
type JobsTurnCasesCasesItem struct {
	Why   string                   `json:"why"`
	Queue []JobsTurnCasesQueueItem `json:"queue"`
	Turns []string                 `json:"turns"`
}

// JobsTurnCases is the table, as its schema's model states it.
type JobsTurnCases struct {
	Comment string                   `json:"$comment"`
	Cases   []JobsTurnCasesCasesItem `json:"cases"`
}

// JsonBinaryCasesCasesItem is cases_item of JsonBinaryCases's model.
type JsonBinaryCasesCasesItem struct {
	Why   string  `json:"why"`
	Text  string  `json:"text"`
	Bytes *string `json:"bytes"`
}

// JsonBinaryCases is the table, as its schema's model states it.
type JsonBinaryCases struct {
	Comment string                     `json:"$comment"`
	Cases   []JsonBinaryCasesCasesItem `json:"cases"`
}

// JsonNumberCasesCasesItem is cases_item of JsonNumberCases's model.
type JsonNumberCasesCasesItem struct {
	Why     string `json:"why"`
	Read    string `json:"read"`
	Written string `json:"written"`
}

// JsonNumberCases is the table, as its schema's model states it.
type JsonNumberCases struct {
	Comment string                     `json:"$comment"`
	Cases   []JsonNumberCasesCasesItem `json:"cases"`
}

// KbIdentityCasesCasesItem is cases_item of KbIdentityCases's model.
type KbIdentityCasesCasesItem struct {
	Why      string  `json:"why"`
	Dir      string  `json:"dir"`
	Config   *string `json:"config"`
	Refused  bool    `json:"refused"`
	Name     *string `json:"name"`
	Domain   *string `json:"domain"`
	Did      *string `json:"did"`
	Resource *string `json:"resource"`
}

// KbIdentityCases is the table, as its schema's model states it.
type KbIdentityCases struct {
	Comment string                     `json:"$comment"`
	Cases   []KbIdentityCasesCasesItem `json:"cases"`
}

// LibrarianDeriveViewsCasesGraphConnection is graph_connection of
// LibrarianDeriveViewsCases's model.
type LibrarianDeriveViewsCasesGraphConnection struct {
	ResourceId    string   `json:"resourceId"`
	ResourceName  string   `json:"resourceName"`
	EntityTypes   []string `json:"entityTypes"`
	Bidirectional bool     `json:"bidirectional"`
}

// LibrarianDeriveViewsCasesGraphCiter is graph_citer of
// LibrarianDeriveViewsCases's model.
type LibrarianDeriveViewsCasesGraphCiter struct {
	ResourceId   string `json:"resourceId"`
	ResourceName string `json:"resourceName"`
}

// LibrarianDeriveViewsCasesKnowledgeGraphViews is knowledge_graph_views of
// LibrarianDeriveViewsCases's model.
type LibrarianDeriveViewsCasesKnowledgeGraphViews struct {
	Connections        []LibrarianDeriveViewsCasesGraphConnection `json:"connections"`
	CitedBy            []LibrarianDeriveViewsCasesGraphCiter      `json:"citedBy"`
	CitedByCount       int                                        `json:"citedByCount"`
	SiblingEntityTypes []string                                   `json:"siblingEntityTypes"`
}

// LibrarianDeriveViewsCasesCasesItem is cases_item of
// LibrarianDeriveViewsCases's model.
type LibrarianDeriveViewsCasesCasesItem struct {
	Why        string                                       `json:"why"`
	Graph      json.RawMessage                              `json:"graph"`
	Resource   string                                       `json:"resource"`
	Annotation *string                                      `json:"annotation,omitempty"`
	Views      LibrarianDeriveViewsCasesKnowledgeGraphViews `json:"views"`
}

// LibrarianDeriveViewsCases is the table, as its schema's model states it.
type LibrarianDeriveViewsCases struct {
	Comment string                               `json:"$comment"`
	Cases   []LibrarianDeriveViewsCasesCasesItem `json:"cases"`
}

// LibrarianKnowledgeGraphCasesConnectionsItem is connections_item of
// LibrarianKnowledgeGraphCases's model.
type LibrarianKnowledgeGraphCasesConnectionsItem struct {
	Resource      json.RawMessage `json:"resource"`
	Bidirectional bool            `json:"bidirectional"`
}

// LibrarianKnowledgeGraphCasesFurtherValue is further_value of
// LibrarianKnowledgeGraphCases's model.
type LibrarianKnowledgeGraphCasesFurtherValue struct {
	Connections  []LibrarianKnowledgeGraphCasesConnectionsItem `json:"connections"`
	ReferencedBy []json.RawMessage                             `json:"referencedBy"`
}

// LibrarianKnowledgeGraphCasesGraph is graph of
// LibrarianKnowledgeGraphCases's model.
type LibrarianKnowledgeGraphCasesGraph struct {
	Resource     []json.RawMessage                                    `json:"resource"`
	Connections  []LibrarianKnowledgeGraphCasesConnectionsItem        `json:"connections"`
	ReferencedBy []json.RawMessage                                    `json:"referencedBy"`
	Annotations  []json.RawMessage                                    `json:"annotations"`
	Further      *map[string]LibrarianKnowledgeGraphCasesFurtherValue `json:"further,omitempty"`
}

// LibrarianKnowledgeGraphCasesResourceAnnotations is resource_annotations of
// LibrarianKnowledgeGraphCases's model.
type LibrarianKnowledgeGraphCasesResourceAnnotations struct {
	ResourceId  string            `json:"resourceId"`
	Annotations []json.RawMessage `json:"annotations"`
	Version     int               `json:"version"`
	UpdatedAt   string            `json:"updatedAt"`
}

// LibrarianKnowledgeGraphCasesResourceView is resource_view of
// LibrarianKnowledgeGraphCases's model.
type LibrarianKnowledgeGraphCasesResourceView struct {
	Resource     json.RawMessage                                 `json:"resource"`
	Annotations  LibrarianKnowledgeGraphCasesResourceAnnotations `json:"annotations"`
	LastSequence int                                             `json:"lastSequence"`
}

// LibrarianKnowledgeGraphCasesAnswers is answers of
// LibrarianKnowledgeGraphCases's model.
type LibrarianKnowledgeGraphCasesAnswers struct {
	Why            string                                              `json:"why"`
	Resource       string                                              `json:"resource"`
	Depth          *int                                                `json:"depth,omitempty"`
	Graph          LibrarianKnowledgeGraphCasesGraph                   `json:"graph"`
	Views          map[string]LibrarianKnowledgeGraphCasesResourceView `json:"views"`
	Applied        bool                                                `json:"applied"`
	Waited         int                                                 `json:"waited"`
	KnowledgeGraph json.RawMessage                                     `json:"knowledgeGraph"`
}

// LibrarianKnowledgeGraphCasesFailsFails is fails_fails of
// LibrarianKnowledgeGraphCases's model.
type LibrarianKnowledgeGraphCasesFailsFails string

// The values of LibrarianKnowledgeGraphCasesFailsFails.
const (
	LibrarianKnowledgeGraphCasesFailsFailsUnknown LibrarianKnowledgeGraphCasesFailsFails = "unknown"
	LibrarianKnowledgeGraphCasesFailsFailsBehind  LibrarianKnowledgeGraphCasesFailsFails = "behind"
)

// Valid is whether e is one of LibrarianKnowledgeGraphCasesFailsFails's
// values.
func (e LibrarianKnowledgeGraphCasesFailsFails) Valid() bool {
	switch e {
	case LibrarianKnowledgeGraphCasesFailsFailsUnknown, LibrarianKnowledgeGraphCasesFailsFailsBehind:
		return true
	}
	return false
}

// LibrarianKnowledgeGraphCasesFails is fails of
// LibrarianKnowledgeGraphCases's model.
type LibrarianKnowledgeGraphCasesFails struct {
	Why      string                                              `json:"why"`
	Resource string                                              `json:"resource"`
	Depth    *int                                                `json:"depth,omitempty"`
	Graph    LibrarianKnowledgeGraphCasesGraph                   `json:"graph"`
	Views    map[string]LibrarianKnowledgeGraphCasesResourceView `json:"views"`
	Applied  bool                                                `json:"applied"`
	Waited   int                                                 `json:"waited"`
	Fails    LibrarianKnowledgeGraphCasesFailsFails              `json:"fails"`
}

// LibrarianKnowledgeGraphCasesCasesItem is cases_item of
// LibrarianKnowledgeGraphCases's model: one of its members, the field of the
// one it is set.
type LibrarianKnowledgeGraphCasesCasesItem struct {
	Answers *LibrarianKnowledgeGraphCasesAnswers
	Fails   *LibrarianKnowledgeGraphCasesFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianKnowledgeGraphCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "resource", "graph", "views", "applied", "waited", "knowledgeGraph"}, stated: []string{"why", "resource", "depth", "graph", "views", "applied", "waited", "knowledgeGraph"}, into: &v.Answers},
		{kind: kindObject, required: []string{"why", "resource", "graph", "views", "applied", "waited", "fails"}, stated: []string{"why", "resource", "depth", "graph", "views", "applied", "waited", "fails"}, into: &v.Fails},
	})
}

// LibrarianKnowledgeGraphCases is the table, as its schema's model states it.
type LibrarianKnowledgeGraphCases struct {
	Comment string                                  `json:"$comment"`
	Cases   []LibrarianKnowledgeGraphCasesCasesItem `json:"cases"`
}

// LibrarianPromptCasesElements is elements of LibrarianPromptCases's model.
type LibrarianPromptCasesElements struct {
	Score                json.RawMessage `json:"score"`
	ReferenceSuggestions json.RawMessage `json:"reference-suggestions"`
}

// LibrarianPromptCasesMotivation is motivation of LibrarianPromptCases's
// model.
type LibrarianPromptCasesMotivation string

// The values of LibrarianPromptCasesMotivation.
const (
	LibrarianPromptCasesMotivationAssessing    LibrarianPromptCasesMotivation = "assessing"
	LibrarianPromptCasesMotivationCommenting   LibrarianPromptCasesMotivation = "commenting"
	LibrarianPromptCasesMotivationHighlighting LibrarianPromptCasesMotivation = "highlighting"
	LibrarianPromptCasesMotivationLinking      LibrarianPromptCasesMotivation = "linking"
	LibrarianPromptCasesMotivationTagging      LibrarianPromptCasesMotivation = "tagging"
)

// Valid is whether e is one of LibrarianPromptCasesMotivation's values.
func (e LibrarianPromptCasesMotivation) Valid() bool {
	switch e {
	case LibrarianPromptCasesMotivationAssessing, LibrarianPromptCasesMotivationCommenting, LibrarianPromptCasesMotivationHighlighting, LibrarianPromptCasesMotivationLinking, LibrarianPromptCasesMotivationTagging:
		return true
	}
	return false
}

// LibrarianPromptCasesCandidatesItem is candidates_item of
// LibrarianPromptCases's model.
type LibrarianPromptCasesCandidatesItem struct {
	Id          string   `json:"id"`
	Name        string   `json:"name"`
	EntityTypes []string `json:"entityTypes"`
}

// LibrarianPromptCasesFrom is from of LibrarianPromptCases's model.
type LibrarianPromptCasesFrom struct {
	Selected     *string                              `json:"selected,omitempty"`
	Hint         *string                              `json:"hint,omitempty"`
	Motivation   LibrarianPromptCasesMotivation       `json:"motivation"`
	Source       string                               `json:"source"`
	Body         *string                              `json:"body,omitempty"`
	EntityTypes  []string                             `json:"entityTypes"`
	Connected    []string                             `json:"connected"`
	Relationship *string                              `json:"relationship,omitempty"`
	Candidates   []LibrarianPromptCasesCandidatesItem `json:"candidates"`
}

// LibrarianPromptCasesObject is object_ of LibrarianPromptCases's model.
type LibrarianPromptCasesObject struct {
	Repeat string `json:"repeat"`
	Times  int    `json:"times"`
}

// LibrarianPromptCasesTextItem is text_item of LibrarianPromptCases's model:
// one of its members, the field of the one it is set.
type LibrarianPromptCasesTextItem struct {
	String *string
	Object *LibrarianPromptCasesObject
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianPromptCasesTextItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindString, into: &v.String},
		{kind: kindObject, required: []string{"repeat", "times"}, stated: []string{"repeat", "times"}, into: &v.Object},
	})
}

// LibrarianPromptCasesText is text of LibrarianPromptCases's model: one of
// its members, the field of the one it is set.
type LibrarianPromptCasesText struct {
	String *string
	Array  *[]LibrarianPromptCasesTextItem
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianPromptCasesText) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindString, into: &v.String},
		{kind: kindArray, into: &v.Array},
	})
}

// LibrarianPromptCasesScore is score of LibrarianPromptCases's model.
type LibrarianPromptCasesScore struct {
	Why         string                   `json:"why"`
	Prompt      string                   `json:"prompt"`
	From        LibrarianPromptCasesFrom `json:"from"`
	Text        LibrarianPromptCasesText `json:"text"`
	MaxTokens   int                      `json:"maxTokens"`
	Temperature float64                  `json:"temperature"`
}

// LibrarianPromptCasesRelationshipFrom is relationship_from of
// LibrarianPromptCases's model.
type LibrarianPromptCasesRelationshipFrom struct {
	Passage            string   `json:"passage"`
	Connected          []string `json:"connected"`
	CitedBy            []string `json:"citedBy"`
	SiblingEntityTypes []string `json:"siblingEntityTypes"`
	EntityTypes        []string `json:"entityTypes"`
}

// LibrarianPromptCasesRelationship is relationship of LibrarianPromptCases's
// model.
type LibrarianPromptCasesRelationship struct {
	Why         string                               `json:"why"`
	Prompt      string                               `json:"prompt"`
	From        LibrarianPromptCasesRelationshipFrom `json:"from"`
	Text        LibrarianPromptCasesText             `json:"text"`
	MaxTokens   int                                  `json:"maxTokens"`
	Temperature float64                              `json:"temperature"`
}

// LibrarianPromptCasesResourceSummaryFrom is resource_summary_from of
// LibrarianPromptCases's model.
type LibrarianPromptCasesResourceSummaryFrom struct {
	Name        string                   `json:"name"`
	Content     LibrarianPromptCasesText `json:"content"`
	EntityTypes []string                 `json:"entityTypes"`
}

// LibrarianPromptCasesResourceSummary is resource_summary of
// LibrarianPromptCases's model.
type LibrarianPromptCasesResourceSummary struct {
	Why         string                                  `json:"why"`
	Prompt      string                                  `json:"prompt"`
	From        LibrarianPromptCasesResourceSummaryFrom `json:"from"`
	Text        LibrarianPromptCasesText                `json:"text"`
	MaxTokens   int                                     `json:"maxTokens"`
	Temperature float64                                 `json:"temperature"`
}

// LibrarianPromptCasesReferenceSuggestionsFrom is reference_suggestions_from
// of LibrarianPromptCases's model.
type LibrarianPromptCasesReferenceSuggestionsFrom struct {
	Title      string                    `json:"title"`
	EntityType *string                   `json:"entityType,omitempty"`
	Stub       *LibrarianPromptCasesText `json:"stub,omitempty"`
}

// LibrarianPromptCasesReferenceSuggestions is reference_suggestions of
// LibrarianPromptCases's model.
type LibrarianPromptCasesReferenceSuggestions struct {
	Why         string                                       `json:"why"`
	Prompt      string                                       `json:"prompt"`
	From        LibrarianPromptCasesReferenceSuggestionsFrom `json:"from"`
	Text        LibrarianPromptCasesText                     `json:"text"`
	MaxTokens   int                                          `json:"maxTokens"`
	Temperature float64                                      `json:"temperature"`
}

// LibrarianPromptCasesAnnotationSummaryFrom is annotation_summary_from of
// LibrarianPromptCases's model.
type LibrarianPromptCasesAnnotationSummaryFrom struct {
	Resource    string                   `json:"resource"`
	Before      LibrarianPromptCasesText `json:"before"`
	Selected    string                   `json:"selected"`
	After       LibrarianPromptCasesText `json:"after"`
	EntityTypes []string                 `json:"entityTypes"`
}

// LibrarianPromptCasesAnnotationSummary is annotation_summary of
// LibrarianPromptCases's model.
type LibrarianPromptCasesAnnotationSummary struct {
	Why         string                                    `json:"why"`
	Prompt      string                                    `json:"prompt"`
	From        LibrarianPromptCasesAnnotationSummaryFrom `json:"from"`
	Text        LibrarianPromptCasesText                  `json:"text"`
	MaxTokens   int                                       `json:"maxTokens"`
	Temperature float64                                   `json:"temperature"`
}

// LibrarianPromptCasesCasesItem is cases_item of LibrarianPromptCases's
// model: one of its members, the field of the one it is set.
type LibrarianPromptCasesCasesItem struct {
	Score                *LibrarianPromptCasesScore
	Relationship         *LibrarianPromptCasesRelationship
	ResourceSummary      *LibrarianPromptCasesResourceSummary
	ReferenceSuggestions *LibrarianPromptCasesReferenceSuggestions
	AnnotationSummary    *LibrarianPromptCasesAnnotationSummary
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianPromptCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, stated: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, fixed: map[string]string{"prompt": "\"score\""}, into: &v.Score},
		{kind: kindObject, required: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, stated: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, fixed: map[string]string{"prompt": "\"relationship\""}, into: &v.Relationship},
		{kind: kindObject, required: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, stated: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, fixed: map[string]string{"prompt": "\"resource-summary\""}, into: &v.ResourceSummary},
		{kind: kindObject, required: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, stated: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, fixed: map[string]string{"prompt": "\"reference-suggestions\""}, into: &v.ReferenceSuggestions},
		{kind: kindObject, required: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, stated: []string{"why", "prompt", "from", "text", "maxTokens", "temperature"}, fixed: map[string]string{"prompt": "\"annotation-summary\""}, into: &v.AnnotationSummary},
	})
}

// LibrarianPromptCases is the table, as its schema's model states it.
type LibrarianPromptCases struct {
	Comment  string                          `json:"$comment"`
	Elements LibrarianPromptCasesElements    `json:"elements"`
	Cases    []LibrarianPromptCasesCasesItem `json:"cases"`
}

// LibrarianReplyCasesScoresItem is scores_item of LibrarianReplyCases's
// model.
type LibrarianReplyCasesScoresItem struct {
	Candidate int     `json:"candidate"`
	Score     float64 `json:"score"`
}

// LibrarianReplyCasesScores is scores of LibrarianReplyCases's model.
type LibrarianReplyCasesScores struct {
	Why        string                          `json:"why"`
	Reader     string                          `json:"reader"`
	Elements   []json.RawMessage               `json:"elements"`
	Candidates int                             `json:"candidates"`
	Scores     []LibrarianReplyCasesScoresItem `json:"scores"`
}

// LibrarianReplyCasesSuggestions is suggestions of LibrarianReplyCases's
// model.
type LibrarianReplyCasesSuggestions struct {
	Why         string            `json:"why"`
	Reader      string            `json:"reader"`
	Elements    []json.RawMessage `json:"elements"`
	Suggestions *[]string         `json:"suggestions"`
}

// LibrarianReplyCasesCasesItem is cases_item of LibrarianReplyCases's model:
// one of its members, the field of the one it is set.
type LibrarianReplyCasesCasesItem struct {
	Scores      *LibrarianReplyCasesScores
	Suggestions *LibrarianReplyCasesSuggestions
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianReplyCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "reader", "elements", "candidates", "scores"}, stated: []string{"why", "reader", "elements", "candidates", "scores"}, fixed: map[string]string{"reader": "\"scores\""}, into: &v.Scores},
		{kind: kindObject, required: []string{"why", "reader", "elements", "suggestions"}, stated: []string{"why", "reader", "elements", "suggestions"}, fixed: map[string]string{"reader": "\"suggestions\""}, into: &v.Suggestions},
	})
}

// LibrarianReplyCases is the table, as its schema's model states it.
type LibrarianReplyCases struct {
	Comment string                         `json:"$comment"`
	Cases   []LibrarianReplyCasesCasesItem `json:"cases"`
}

// LibrarianScoreCasesObject is object_ of LibrarianScoreCases's model.
type LibrarianScoreCasesObject struct {
	Fails string `json:"fails"`
}

// LibrarianScoreCasesByName is by_name of LibrarianScoreCases's model: one of
// its members, the field of the one it is set.
type LibrarianScoreCasesByName struct {
	Array  *[]string
	Object *LibrarianScoreCasesObject
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianScoreCasesByName) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindArray, into: &v.Array},
		{kind: kindObject, required: []string{"fails"}, stated: []string{"fails"}, into: &v.Object},
	})
}

// LibrarianScoreCasesByIdValue is by_id_value of LibrarianScoreCases's model.
type LibrarianScoreCasesByIdValue string

// The values of LibrarianScoreCasesByIdValue.
const (
	LibrarianScoreCasesByIdValueHeld   LibrarianScoreCasesByIdValue = "held"
	LibrarianScoreCasesByIdValueAbsent LibrarianScoreCasesByIdValue = "absent"
	LibrarianScoreCasesByIdValueFails  LibrarianScoreCasesByIdValue = "fails"
)

// Valid is whether e is one of LibrarianScoreCasesByIdValue's values.
func (e LibrarianScoreCasesByIdValue) Valid() bool {
	switch e {
	case LibrarianScoreCasesByIdValueHeld, LibrarianScoreCasesByIdValueAbsent, LibrarianScoreCasesByIdValueFails:
		return true
	}
	return false
}

// LibrarianScoreCasesGraph is graph of LibrarianScoreCases's model.
type LibrarianScoreCasesGraph struct {
	ByName       *LibrarianScoreCasesByName               `json:"byName,omitempty"`
	ByEntityType *[]string                                `json:"byEntityType,omitempty"`
	ById         *map[string]LibrarianScoreCasesByIdValue `json:"byId,omitempty"`
}

// LibrarianScoreCasesHitsItem is hits_item of LibrarianScoreCases's model.
type LibrarianScoreCasesHitsItem struct {
	ResourceId string  `json:"resourceId"`
	Score      float64 `json:"score"`
}

// LibrarianScoreCasesHits is hits of LibrarianScoreCases's model.
type LibrarianScoreCasesHits struct {
	Hits []LibrarianScoreCasesHitsItem `json:"hits"`
}

// LibrarianScoreCasesFails is fails of LibrarianScoreCases's model.
type LibrarianScoreCasesFails struct {
	Fails bool `json:"fails"`
}

// LibrarianScoreCasesVectors is vectors of LibrarianScoreCases's model: one
// of its members, the field of the one it is set.
type LibrarianScoreCasesVectors struct {
	Hits  *LibrarianScoreCasesHits
	Fails *LibrarianScoreCasesFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianScoreCasesVectors) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"hits"}, stated: []string{"hits"}, into: &v.Hits},
		{kind: kindObject, required: []string{"fails"}, stated: []string{"fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianScoreCasesViewsValue is views_value of LibrarianScoreCases's
// model.
type LibrarianScoreCasesViewsValue string

// The values of LibrarianScoreCasesViewsValue.
const (
	LibrarianScoreCasesViewsValueHeld   LibrarianScoreCasesViewsValue = "held"
	LibrarianScoreCasesViewsValueAbsent LibrarianScoreCasesViewsValue = "absent"
)

// Valid is whether e is one of LibrarianScoreCasesViewsValue's values.
func (e LibrarianScoreCasesViewsValue) Valid() bool {
	switch e {
	case LibrarianScoreCasesViewsValueHeld, LibrarianScoreCasesViewsValueAbsent:
		return true
	}
	return false
}

// LibrarianScoreCasesLibrarianPromptScore is librarian_prompt_score of
// LibrarianScoreCases's model.
type LibrarianScoreCasesLibrarianPromptScore struct {
	Candidate float64 `json:"candidate"`
	Score     float64 `json:"score"`
}

// LibrarianScoreCasesAnswers is answers of LibrarianScoreCases's model.
type LibrarianScoreCasesAnswers struct {
	Shown   []string                                  `json:"shown"`
	Answers []LibrarianScoreCasesLibrarianPromptScore `json:"answers"`
}

// LibrarianScoreCasesModelFails is model_fails of LibrarianScoreCases's
// model.
type LibrarianScoreCasesModelFails struct {
	Shown []string `json:"shown"`
	Fails bool     `json:"fails"`
}

// LibrarianScoreCasesModel is model of LibrarianScoreCases's model: one of
// its members, the field of the one it is set.
type LibrarianScoreCasesModel struct {
	Answers *LibrarianScoreCasesAnswers
	Fails   *LibrarianScoreCasesModelFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianScoreCasesModel) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"shown", "answers"}, stated: []string{"shown", "answers"}, into: &v.Answers},
		{kind: kindObject, required: []string{"shown", "fails"}, stated: []string{"shown", "fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianScoreCasesResultsItem is results_item of LibrarianScoreCases's
// model.
type LibrarianScoreCasesResultsItem struct {
	Id          string  `json:"id"`
	Score       float64 `json:"score"`
	MatchReason string  `json:"matchReason"`
}

// LibrarianScoreCasesResults is results of LibrarianScoreCases's model.
type LibrarianScoreCasesResults struct {
	Why       string                                    `json:"why"`
	Now       string                                    `json:"now"`
	Request   json.RawMessage                           `json:"request"`
	Resources []json.RawMessage                         `json:"resources"`
	Graph     LibrarianScoreCasesGraph                  `json:"graph"`
	Vectors   *LibrarianScoreCasesVectors               `json:"vectors,omitempty"`
	Term      string                                    `json:"term"`
	Views     *map[string]LibrarianScoreCasesViewsValue `json:"views,omitempty"`
	Model     *LibrarianScoreCasesModel                 `json:"model,omitempty"`
	Results   []LibrarianScoreCasesResultsItem          `json:"results"`
}

// LibrarianScoreCasesFailed is failed of LibrarianScoreCases's model.
type LibrarianScoreCasesFailed struct {
	Why       string                      `json:"why"`
	Now       string                      `json:"now"`
	Request   json.RawMessage             `json:"request"`
	Resources []json.RawMessage           `json:"resources"`
	Graph     LibrarianScoreCasesGraph    `json:"graph"`
	Vectors   *LibrarianScoreCasesVectors `json:"vectors,omitempty"`
	Failed    string                      `json:"failed"`
}

// LibrarianScoreCasesCasesItem is cases_item of LibrarianScoreCases's model:
// one of its members, the field of the one it is set.
type LibrarianScoreCasesCasesItem struct {
	Results *LibrarianScoreCasesResults
	Failed  *LibrarianScoreCasesFailed
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianScoreCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "now", "request", "resources", "graph", "term", "results"}, stated: []string{"why", "now", "request", "resources", "graph", "vectors", "term", "views", "model", "results"}, into: &v.Results},
		{kind: kindObject, required: []string{"why", "now", "request", "resources", "graph", "failed"}, stated: []string{"why", "now", "request", "resources", "graph", "vectors", "failed"}, into: &v.Failed},
	})
}

// LibrarianScoreCases is the table, as its schema's model states it.
type LibrarianScoreCases struct {
	Comment string                         `json:"$comment"`
	Cases   []LibrarianScoreCasesCasesItem `json:"cases"`
}

// LibrarianSearchCasesMatchResourcesResponseMatchKind is
// match_resources_response_match_kind of LibrarianSearchCases's model.
type LibrarianSearchCasesMatchResourcesResponseMatchKind string

// The values of LibrarianSearchCasesMatchResourcesResponseMatchKind.
const (
	LibrarianSearchCasesMatchResourcesResponseMatchKindLexical  LibrarianSearchCasesMatchResourcesResponseMatchKind = "lexical"
	LibrarianSearchCasesMatchResourcesResponseMatchKindSemantic LibrarianSearchCasesMatchResourcesResponseMatchKind = "semantic"
)

// Valid is whether e is one of
// LibrarianSearchCasesMatchResourcesResponseMatchKind's values.
func (e LibrarianSearchCasesMatchResourcesResponseMatchKind) Valid() bool {
	switch e {
	case LibrarianSearchCasesMatchResourcesResponseMatchKindLexical, LibrarianSearchCasesMatchResourcesResponseMatchKindSemantic:
		return true
	}
	return false
}

// LibrarianSearchCasesPagePage is page_page of LibrarianSearchCases's model.
type LibrarianSearchCasesPagePage struct {
	Resources []json.RawMessage                                   `json:"resources"`
	Total     int                                                 `json:"total"`
	MatchKind LibrarianSearchCasesMatchResourcesResponseMatchKind `json:"matchKind"`
}

// LibrarianSearchCasesAsked is asked of LibrarianSearchCases's model.
type LibrarianSearchCasesAsked struct {
	Search      string    `json:"search"`
	Offset      int       `json:"offset"`
	Limit       int       `json:"limit"`
	Archived    *bool     `json:"archived,omitempty"`
	EntityTypes *[]string `json:"entityTypes,omitempty"`
}

// LibrarianSearchCasesAnswersAnswers is answers_answers of
// LibrarianSearchCases's model.
type LibrarianSearchCasesAnswersAnswers struct {
	Resources []json.RawMessage `json:"resources"`
	Total     int               `json:"total"`
}

// LibrarianSearchCasesAnswers is answers of LibrarianSearchCases's model.
type LibrarianSearchCasesAnswers struct {
	Asked   LibrarianSearchCasesAsked          `json:"asked"`
	Answers LibrarianSearchCasesAnswersAnswers `json:"answers"`
}

// LibrarianSearchCasesFails is fails of LibrarianSearchCases's model.
type LibrarianSearchCasesFails struct {
	Asked LibrarianSearchCasesAsked `json:"asked"`
	Fails bool                      `json:"fails"`
}

// LibrarianSearchCasesGraph is graph of LibrarianSearchCases's model: one of
// its members, the field of the one it is set.
type LibrarianSearchCasesGraph struct {
	Answers *LibrarianSearchCasesAnswers
	Fails   *LibrarianSearchCasesFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianSearchCasesGraph) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"asked", "answers"}, stated: []string{"asked", "answers"}, into: &v.Answers},
		{kind: kindObject, required: []string{"asked", "fails"}, stated: []string{"asked", "fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianSearchCasesEmbeddingAnswers is embedding_answers of
// LibrarianSearchCases's model.
type LibrarianSearchCasesEmbeddingAnswers struct {
	Asked   string    `json:"asked"`
	Answers []float64 `json:"answers"`
}

// LibrarianSearchCasesEmbeddingFails is embedding_fails of
// LibrarianSearchCases's model.
type LibrarianSearchCasesEmbeddingFails struct {
	Asked string `json:"asked"`
	Fails bool   `json:"fails"`
}

// LibrarianSearchCasesEmbedding is embedding of LibrarianSearchCases's model:
// one of its members, the field of the one it is set.
type LibrarianSearchCasesEmbedding struct {
	Answers *LibrarianSearchCasesEmbeddingAnswers
	Fails   *LibrarianSearchCasesEmbeddingFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianSearchCasesEmbedding) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"asked", "answers"}, stated: []string{"asked", "answers"}, into: &v.Answers},
		{kind: kindObject, required: []string{"asked", "fails"}, stated: []string{"asked", "fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianSearchCasesIndexAnswersAsked is index_answers_asked of
// LibrarianSearchCases's model.
type LibrarianSearchCasesIndexAnswersAsked struct {
	Embedding   []float64 `json:"embedding"`
	Limit       int       `json:"limit"`
	EntityTypes *[]string `json:"entityTypes,omitempty"`
}

// LibrarianSearchCasesAnswersItem is answers_item of LibrarianSearchCases's
// model.
type LibrarianSearchCasesAnswersItem struct {
	Id         string  `json:"id"`
	ResourceId string  `json:"resourceId"`
	Score      float64 `json:"score"`
	Text       string  `json:"text"`
}

// LibrarianSearchCasesIndexAnswers is index_answers of LibrarianSearchCases's
// model.
type LibrarianSearchCasesIndexAnswers struct {
	Asked   LibrarianSearchCasesIndexAnswersAsked `json:"asked"`
	Answers []LibrarianSearchCasesAnswersItem     `json:"answers"`
}

// LibrarianSearchCasesIndexFails is index_fails of LibrarianSearchCases's
// model.
type LibrarianSearchCasesIndexFails struct {
	Asked LibrarianSearchCasesIndexAnswersAsked `json:"asked"`
	Fails bool                                  `json:"fails"`
}

// LibrarianSearchCasesIndex is index of LibrarianSearchCases's model: one of
// its members, the field of the one it is set.
type LibrarianSearchCasesIndex struct {
	Answers *LibrarianSearchCasesIndexAnswers
	Fails   *LibrarianSearchCasesIndexFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianSearchCasesIndex) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"asked", "answers"}, stated: []string{"asked", "answers"}, into: &v.Answers},
		{kind: kindObject, required: []string{"asked", "fails"}, stated: []string{"asked", "fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianSearchCasesItemGraphAnswers is item_graph_answers of
// LibrarianSearchCases's model.
type LibrarianSearchCasesItemGraphAnswers struct {
	Answers json.RawMessage `json:"answers"`
}

// LibrarianSearchCasesItemGraphFails is item_graph_fails of
// LibrarianSearchCases's model.
type LibrarianSearchCasesItemGraphFails struct {
	Fails bool `json:"fails"`
}

// LibrarianSearchCasesItemGraph is item_graph of LibrarianSearchCases's
// model: one of its members, the field of the one it is set.
type LibrarianSearchCasesItemGraph struct {
	Answers *LibrarianSearchCasesItemGraphAnswers
	Fails   *LibrarianSearchCasesItemGraphFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianSearchCasesItemGraph) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"answers"}, stated: []string{"answers"}, into: &v.Answers},
		{kind: kindObject, required: []string{"fails"}, stated: []string{"fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianSearchCasesResourceAnnotations is resource_annotations of
// LibrarianSearchCases's model.
type LibrarianSearchCasesResourceAnnotations struct {
	ResourceId  string            `json:"resourceId"`
	Annotations []json.RawMessage `json:"annotations"`
	Version     int               `json:"version"`
	UpdatedAt   string            `json:"updatedAt"`
}

// LibrarianSearchCasesResourceView is resource_view of LibrarianSearchCases's
// model.
type LibrarianSearchCasesResourceView struct {
	Resource     json.RawMessage                         `json:"resource"`
	Annotations  LibrarianSearchCasesResourceAnnotations `json:"annotations"`
	LastSequence int                                     `json:"lastSequence"`
}

// LibrarianSearchCasesViewAnswers is view_answers of LibrarianSearchCases's
// model.
type LibrarianSearchCasesViewAnswers struct {
	Answers *LibrarianSearchCasesResourceView `json:"answers"`
}

// LibrarianSearchCasesViewFails is view_fails of LibrarianSearchCases's
// model.
type LibrarianSearchCasesViewFails struct {
	Fails bool `json:"fails"`
}

// LibrarianSearchCasesView is view of LibrarianSearchCases's model: one of
// its members, the field of the one it is set.
type LibrarianSearchCasesView struct {
	Answers *LibrarianSearchCasesViewAnswers
	Fails   *LibrarianSearchCasesViewFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianSearchCasesView) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"answers"}, stated: []string{"answers"}, into: &v.Answers},
		{kind: kindObject, required: []string{"fails"}, stated: []string{"fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianSearchCasesHydratedItem is hydrated_item of LibrarianSearchCases's
// model.
type LibrarianSearchCasesHydratedItem struct {
	Resource string                        `json:"resource"`
	Graph    LibrarianSearchCasesItemGraph `json:"graph"`
	View     *LibrarianSearchCasesView     `json:"view,omitempty"`
}

// LibrarianSearchCasesPage is page of LibrarianSearchCases's model.
type LibrarianSearchCasesPage struct {
	Filters       json.RawMessage                     `json:"filters"`
	SemanticFloor float64                             `json:"semanticFloor"`
	Page          LibrarianSearchCasesPagePage        `json:"page"`
	Graph         *LibrarianSearchCasesGraph          `json:"graph,omitempty"`
	Embedding     *LibrarianSearchCasesEmbedding      `json:"embedding,omitempty"`
	Index         *LibrarianSearchCasesIndex          `json:"index,omitempty"`
	Hydrated      *[]LibrarianSearchCasesHydratedItem `json:"hydrated,omitempty"`
}

// LibrarianSearchCasesSearchSearchFails is search_search_fails of
// LibrarianSearchCases's model.
type LibrarianSearchCasesSearchSearchFails struct {
	Filters       json.RawMessage                     `json:"filters"`
	SemanticFloor float64                             `json:"semanticFloor"`
	Graph         *LibrarianSearchCasesGraph          `json:"graph,omitempty"`
	Embedding     *LibrarianSearchCasesEmbedding      `json:"embedding,omitempty"`
	Index         *LibrarianSearchCasesIndex          `json:"index,omitempty"`
	Hydrated      *[]LibrarianSearchCasesHydratedItem `json:"hydrated,omitempty"`
	Fails         bool                                `json:"fails"`
}

// LibrarianSearchCasesSearchSearch is search_search of LibrarianSearchCases's
// model: one of its members, the field of the one it is set.
type LibrarianSearchCasesSearchSearch struct {
	Page  *LibrarianSearchCasesPage
	Fails *LibrarianSearchCasesSearchSearchFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianSearchCasesSearchSearch) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"filters", "semanticFloor", "page"}, stated: []string{"filters", "semanticFloor", "page", "graph", "embedding", "index", "hydrated"}, into: &v.Page},
		{kind: kindObject, required: []string{"filters", "semanticFloor", "fails"}, stated: []string{"filters", "semanticFloor", "graph", "embedding", "index", "hydrated", "fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianSearchCasesSearch is search of LibrarianSearchCases's model.
type LibrarianSearchCasesSearch struct {
	Why    string                           `json:"why"`
	Search LibrarianSearchCasesSearchSearch `json:"search"`
}

// LibrarianSearchCasesServedValueAnswers is served_value_answers of
// LibrarianSearchCases's model.
type LibrarianSearchCasesServedValueAnswers struct {
	Text        string `json:"text"`
	ContentType string `json:"contentType"`
}

// LibrarianSearchCasesServedValueFails is served_value_fails of
// LibrarianSearchCases's model.
type LibrarianSearchCasesServedValueFails struct {
	Fails bool `json:"fails"`
}

// LibrarianSearchCasesServedValue is served_value of LibrarianSearchCases's
// model: one of its members, the field of the one it is set.
type LibrarianSearchCasesServedValue struct {
	Answers *LibrarianSearchCasesServedValueAnswers
	Fails   *LibrarianSearchCasesServedValueFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianSearchCasesServedValue) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"text", "contentType"}, stated: []string{"text", "contentType"}, into: &v.Answers},
		{kind: kindObject, required: []string{"fails"}, stated: []string{"fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// LibrarianSearchCasesPreviewPreview is preview_preview of
// LibrarianSearchCases's model.
type LibrarianSearchCasesPreviewPreview struct {
	Resources []json.RawMessage                          `json:"resources"`
	Served    map[string]LibrarianSearchCasesServedValue `json:"served"`
	Previews  []*string                                  `json:"previews"`
}

// LibrarianSearchCasesPreview is preview of LibrarianSearchCases's model.
type LibrarianSearchCasesPreview struct {
	Why     string                             `json:"why"`
	Preview LibrarianSearchCasesPreviewPreview `json:"preview"`
}

// LibrarianSearchCasesCasesItem is cases_item of LibrarianSearchCases's
// model: one of its members, the field of the one it is set.
type LibrarianSearchCasesCasesItem struct {
	Search  *LibrarianSearchCasesSearch
	Preview *LibrarianSearchCasesPreview
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianSearchCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "search"}, stated: []string{"why", "search"}, into: &v.Search},
		{kind: kindObject, required: []string{"why", "preview"}, stated: []string{"why", "preview"}, into: &v.Preview},
	})
}

// LibrarianSearchCases is the table, as its schema's model states it.
type LibrarianSearchCases struct {
	Comment string                          `json:"$comment"`
	Cases   []LibrarianSearchCasesCasesItem `json:"cases"`
}

// LibrarianWindowCasesWindow is window of LibrarianWindowCases's model.
type LibrarianWindowCasesWindow struct {
	Before int `json:"before"`
	After  int `json:"after"`
}

// LibrarianWindowCasesContextContext is context_context of
// LibrarianWindowCases's model.
type LibrarianWindowCasesContextContext struct {
	Before   string `json:"before"`
	Selected string `json:"selected"`
	After    string `json:"after"`
}

// LibrarianWindowCasesContext is context of LibrarianWindowCases's model.
type LibrarianWindowCasesContext struct {
	Text     string                             `json:"text"`
	Selector json.RawMessage                    `json:"selector,omitempty"`
	Window   LibrarianWindowCasesWindow         `json:"window"`
	Context  LibrarianWindowCasesContextContext `json:"context"`
}

// LibrarianWindowCasesRefused is refused of LibrarianWindowCases's model.
type LibrarianWindowCasesRefused struct {
	Text     string                     `json:"text"`
	Selector json.RawMessage            `json:"selector,omitempty"`
	Window   LibrarianWindowCasesWindow `json:"window"`
	Refused  bool                       `json:"refused"`
}

// LibrarianWindowCasesAroundAround is around_around of LibrarianWindowCases's
// model: one of its members, the field of the one it is set.
type LibrarianWindowCasesAroundAround struct {
	Context *LibrarianWindowCasesContext
	Refused *LibrarianWindowCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianWindowCasesAroundAround) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"text", "window", "context"}, stated: []string{"text", "selector", "window", "context"}, into: &v.Context},
		{kind: kindObject, required: []string{"text", "window", "refused"}, stated: []string{"text", "selector", "window", "refused"}, fixed: map[string]string{"refused": "true"}, into: &v.Refused},
	})
}

// LibrarianWindowCasesAround is around of LibrarianWindowCases's model.
type LibrarianWindowCasesAround struct {
	Why    string                           `json:"why"`
	Around LibrarianWindowCasesAroundAround `json:"around"`
}

// LibrarianWindowCasesGatheredGatheredContext is gathered_gathered_context of
// LibrarianWindowCases's model.
type LibrarianWindowCasesGatheredGatheredContext struct {
	Text     string                              `json:"text"`
	Selector json.RawMessage                     `json:"selector,omitempty"`
	Window   int                                 `json:"window"`
	Context  *LibrarianWindowCasesContextContext `json:"context"`
}

// LibrarianWindowCasesGatheredGatheredRefused is gathered_gathered_refused of
// LibrarianWindowCases's model.
type LibrarianWindowCasesGatheredGatheredRefused struct {
	Text     string          `json:"text"`
	Selector json.RawMessage `json:"selector,omitempty"`
	Window   int             `json:"window"`
	Refused  bool            `json:"refused"`
}

// LibrarianWindowCasesGatheredGathered is gathered_gathered of
// LibrarianWindowCases's model: one of its members, the field of the one it
// is set.
type LibrarianWindowCasesGatheredGathered struct {
	Context *LibrarianWindowCasesGatheredGatheredContext
	Refused *LibrarianWindowCasesGatheredGatheredRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianWindowCasesGatheredGathered) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"text", "window", "context"}, stated: []string{"text", "selector", "window", "context"}, into: &v.Context},
		{kind: kindObject, required: []string{"text", "window", "refused"}, stated: []string{"text", "selector", "window", "refused"}, fixed: map[string]string{"refused": "true"}, into: &v.Refused},
	})
}

// LibrarianWindowCasesGathered is gathered of LibrarianWindowCases's model.
type LibrarianWindowCasesGathered struct {
	Why      string                               `json:"why"`
	Gathered LibrarianWindowCasesGatheredGathered `json:"gathered"`
}

// LibrarianWindowCasesCasesItem is cases_item of LibrarianWindowCases's
// model: one of its members, the field of the one it is set.
type LibrarianWindowCasesCasesItem struct {
	Around   *LibrarianWindowCasesAround
	Gathered *LibrarianWindowCasesGathered
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *LibrarianWindowCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "around"}, stated: []string{"why", "around"}, into: &v.Around},
		{kind: kindObject, required: []string{"why", "gathered"}, stated: []string{"why", "gathered"}, into: &v.Gathered},
	})
}

// LibrarianWindowCases is the table, as its schema's model states it.
type LibrarianWindowCases struct {
	Comment string                          `json:"$comment"`
	Cases   []LibrarianWindowCasesCasesItem `json:"cases"`
}

// LocalesRegistryLocalesItem is locales_item of LocalesRegistry's model.
type LocalesRegistryLocalesItem struct {
	Code        string `json:"code"`
	NativeName  string `json:"nativeName"`
	EnglishName string `json:"englishName"`
}

// LocalesRegistry is the table, as its schema's model states it.
type LocalesRegistry struct {
	Comment string                       `json:"$comment"`
	Locales []LocalesRegistryLocalesItem `json:"locales"`
}

// LocalesTagCasesCasesItem is cases_item of LocalesTagCases's model.
type LocalesTagCasesCasesItem struct {
	Why                string  `json:"why"`
	Tag                string  `json:"tag"`
	Language           *string `json:"language"`
	TraditionalChinese bool    `json:"traditionalChinese"`
}

// LocalesTagCases is the table, as its schema's model states it.
type LocalesTagCases struct {
	Comment string                     `json:"$comment"`
	Cases   []LocalesTagCasesCasesItem `json:"cases"`
}

// MediaTypesCasesCloneFormatItem is clone_format_item of MediaTypesCases's
// model.
type MediaTypesCasesCloneFormatItem struct {
	Why    string  `json:"why"`
	Source *string `json:"source"`
	Format string  `json:"format"`
}

// MediaTypesCasesStorageFileNameItem is storage_file_name_item of
// MediaTypesCases's model.
type MediaTypesCasesStorageFileNameItem struct {
	Why      string `json:"why"`
	Name     string `json:"name"`
	Format   string `json:"format"`
	FileName string `json:"fileName"`
}

// MediaTypesCasesTextSourceItem is text_source_item of MediaTypesCases's
// model.
type MediaTypesCasesTextSourceItem struct {
	Why            string `json:"why"`
	Format         string `json:"format"`
	TextSource     string `json:"textSource"`
	YieldsGeometry bool   `json:"yieldsGeometry"`
	DerivesText    bool   `json:"derivesText"`
}

// MediaTypesCases is the table, as its schema's model states it.
type MediaTypesCases struct {
	Comment         string                               `json:"$comment"`
	CloneFormat     []MediaTypesCasesCloneFormatItem     `json:"cloneFormat"`
	StorageFileName []MediaTypesCasesStorageFileNameItem `json:"storageFileName"`
	TextSource      []MediaTypesCasesTextSourceItem      `json:"textSource"`
}

// PrincipalsCasesPeopleItem is people_item of PrincipalsCases's model.
type PrincipalsCasesPeopleItem struct {
	Why     string `json:"why"`
	Domain  string `json:"domain"`
	Subject string `json:"subject"`
	Did     string `json:"did"`
}

// PrincipalsCases is the table, as its schema's model states it.
type PrincipalsCases struct {
	Comment string                      `json:"$comment"`
	Person  string                      `json:"person"`
	People  []PrincipalsCasesPeopleItem `json:"people"`
	Agent   string                      `json:"agent"`
	Agents  []PrincipalsCasesPeopleItem `json:"agents"`
}

// PrincipalsKindCasesKind is kind of PrincipalsKindCases's model.
type PrincipalsKindCasesKind string

// The values of PrincipalsKindCasesKind.
const (
	PrincipalsKindCasesKindPerson   PrincipalsKindCasesKind = "person"
	PrincipalsKindCasesKindSoftware PrincipalsKindCasesKind = "software"
)

// Valid is whether e is one of PrincipalsKindCasesKind's values.
func (e PrincipalsKindCasesKind) Valid() bool {
	switch e {
	case PrincipalsKindCasesKindPerson, PrincipalsKindCasesKindSoftware:
		return true
	}
	return false
}

// PrincipalsKindCasesCasesItem is cases_item of PrincipalsKindCases's model.
type PrincipalsKindCasesCasesItem struct {
	Why  string                  `json:"why"`
	Did  string                  `json:"did"`
	Kind PrincipalsKindCasesKind `json:"kind"`
}

// PrincipalsKindCases is the table, as its schema's model states it.
type PrincipalsKindCases struct {
	Comment string                         `json:"$comment"`
	Cases   []PrincipalsKindCasesCasesItem `json:"cases"`
}

// PrincipalsNamingCasesProfile is profile of PrincipalsNamingCases's model.
type PrincipalsNamingCasesProfile struct {
	Name  string `json:"name"`
	Since string `json:"since"`
}

// PrincipalsNamingCasesCasesItem is cases_item of PrincipalsNamingCases's
// model.
type PrincipalsNamingCasesCasesItem struct {
	Why      string                                  `json:"why"`
	Reply    json.RawMessage                         `json:"reply"`
	Profiles map[string]PrincipalsNamingCasesProfile `json:"profiles"`
	Named    json.RawMessage                         `json:"named"`
}

// PrincipalsNamingCases is the table, as its schema's model states it.
type PrincipalsNamingCases struct {
	Comment string                           `json:"$comment"`
	Cases   []PrincipalsNamingCasesCasesItem `json:"cases"`
}

// ResourcesReaderCasesRead is read of ResourcesReaderCases's model.
type ResourcesReaderCasesRead struct {
	Why                   string          `json:"why"`
	Resource              json.RawMessage `json:"resource"`
	PrimaryRepresentation json.RawMessage `json:"primaryRepresentation,omitempty"`
	PrimaryMediaType      *string         `json:"primaryMediaType,omitempty"`
	EntityTypes           []string        `json:"entityTypes"`
}

// ResourcesReaderCasesReason is reason of ResourcesReaderCases's model.
type ResourcesReaderCasesReason string

// The values of ResourcesReaderCasesReason.
const (
	ResourcesReaderCasesReasonLacks     ResourcesReaderCasesReason = "lacks"
	ResourcesReaderCasesReasonMalformed ResourcesReaderCasesReason = "malformed"
)

// Valid is whether e is one of ResourcesReaderCasesReason's values.
func (e ResourcesReaderCasesReason) Valid() bool {
	switch e {
	case ResourcesReaderCasesReasonLacks, ResourcesReaderCasesReasonMalformed:
		return true
	}
	return false
}

// ResourcesReaderCasesRefused is refused of ResourcesReaderCases's model.
type ResourcesReaderCasesRefused struct {
	Why      string                     `json:"why"`
	Resource json.RawMessage            `json:"resource"`
	Refused  bool                       `json:"refused"`
	Member   string                     `json:"member"`
	Reason   ResourcesReaderCasesReason `json:"reason"`
}

// ResourcesReaderCasesCasesItem is cases_item of ResourcesReaderCases's
// model: one of its members, the field of the one it is set.
type ResourcesReaderCasesCasesItem struct {
	Read    *ResourcesReaderCasesRead
	Refused *ResourcesReaderCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *ResourcesReaderCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "resource", "entityTypes"}, stated: []string{"why", "resource", "primaryRepresentation", "primaryMediaType", "entityTypes"}, into: &v.Read},
		{kind: kindObject, required: []string{"why", "resource", "refused", "member", "reason"}, stated: []string{"why", "resource", "refused", "member", "reason"}, fixed: map[string]string{"refused": "true"}, into: &v.Refused},
	})
}

// ResourcesReaderCases is the table, as its schema's model states it.
type ResourcesReaderCases struct {
	Comment string                          `json:"$comment"`
	Cases   []ResourcesReaderCasesCasesItem `json:"cases"`
}

// RetryCasesBoot is boot of RetryCases's model.
type RetryCasesBoot struct {
	Why     string `json:"why"`
	Rule    string `json:"rule"`
	Status  int    `json:"status"`
	Retries bool   `json:"retries"`
}

// RetryCasesJob is job of RetryCases's model.
type RetryCasesJob struct {
	Why     string `json:"why"`
	Rule    string `json:"rule"`
	Status  int    `json:"status"`
	Retries bool   `json:"retries"`
}

// RetryCasesTransport is transport of RetryCases's model.
type RetryCasesTransport struct {
	Why     string  `json:"why"`
	Rule    string  `json:"rule"`
	Status  *int    `json:"status,omitempty"`
	Method  *string `json:"method,omitempty"`
	Keyed   *bool   `json:"keyed,omitempty"`
	Retries bool    `json:"retries"`
}

// RetryCasesRefresh is refresh of RetryCases's model.
type RetryCasesRefresh struct {
	Why     string `json:"why"`
	Rule    string `json:"rule"`
	Status  *int   `json:"status,omitempty"`
	Retries bool   `json:"retries"`
}

// RetryCasesFollow is follow of RetryCases's model.
type RetryCasesFollow struct {
	Why     string `json:"why"`
	Rule    string `json:"rule"`
	Code    string `json:"code"`
	Retries bool   `json:"retries"`
}

// RetryCasesRulesItem is rules_item of RetryCases's model: one of its
// members, the field of the one it is set.
type RetryCasesRulesItem struct {
	Boot      *RetryCasesBoot
	Job       *RetryCasesJob
	Transport *RetryCasesTransport
	Refresh   *RetryCasesRefresh
	Follow    *RetryCasesFollow
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *RetryCasesRulesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "rule", "status", "retries"}, stated: []string{"why", "rule", "status", "retries"}, fixed: map[string]string{"rule": "\"boot\""}, into: &v.Boot},
		{kind: kindObject, required: []string{"why", "rule", "status", "retries"}, stated: []string{"why", "rule", "status", "retries"}, fixed: map[string]string{"rule": "\"job\""}, into: &v.Job},
		{kind: kindObject, required: []string{"why", "rule", "retries"}, stated: []string{"why", "rule", "status", "method", "keyed", "retries"}, fixed: map[string]string{"rule": "\"transport\""}, into: &v.Transport},
		{kind: kindObject, required: []string{"why", "rule", "retries"}, stated: []string{"why", "rule", "status", "retries"}, fixed: map[string]string{"rule": "\"refresh\""}, into: &v.Refresh},
		{kind: kindObject, required: []string{"why", "rule", "code", "retries"}, stated: []string{"why", "rule", "code", "retries"}, fixed: map[string]string{"rule": "\"follow\""}, into: &v.Follow},
	})
}

// RetryCasesRetryAfterItem is retry_after_item of RetryCases's model.
type RetryCasesRetryAfterItem struct {
	Why    string  `json:"why"`
	Header *string `json:"header"`
	Ms     *int    `json:"ms"`
}

// RetryCases is the table, as its schema's model states it.
type RetryCases struct {
	Comment    string                     `json:"$comment"`
	Rules      []RetryCasesRulesItem      `json:"rules"`
	RetryAfter []RetryCasesRetryAfterItem `json:"retryAfter"`
}

// SessionCacheCasesKeptItem is kept_item of SessionCacheCases's model.
type SessionCacheCasesKeptItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesResource is resource of SessionCacheCases's model.
type SessionCacheCasesResource struct {
	Name       string                      `json:"name"`
	Query      string                      `json:"query"`
	Stored     json.RawMessage             `json:"stored,omitempty"`
	StoredText *string                     `json:"storedText,omitempty"`
	Kept       []SessionCacheCasesKeptItem `json:"kept"`
}

// SessionCacheCasesAnnotationsKeptItem is annotations_kept_item of
// SessionCacheCases's model.
type SessionCacheCasesAnnotationsKeptItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesAnnotations is annotations of SessionCacheCases's model.
type SessionCacheCasesAnnotations struct {
	Name       string                                 `json:"name"`
	Query      string                                 `json:"query"`
	Stored     json.RawMessage                        `json:"stored,omitempty"`
	StoredText *string                                `json:"storedText,omitempty"`
	Kept       []SessionCacheCasesAnnotationsKeptItem `json:"kept"`
}

// SessionCacheCasesAnnotationKeptItem is annotation_kept_item of
// SessionCacheCases's model.
type SessionCacheCasesAnnotationKeptItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesAnnotation is annotation of SessionCacheCases's model.
type SessionCacheCasesAnnotation struct {
	Name       string                                `json:"name"`
	Query      string                                `json:"query"`
	Stored     json.RawMessage                       `json:"stored,omitempty"`
	StoredText *string                               `json:"storedText,omitempty"`
	Kept       []SessionCacheCasesAnnotationKeptItem `json:"kept"`
}

// SessionCacheCasesEntityTypesKeptItem is entity_types_kept_item of
// SessionCacheCases's model.
type SessionCacheCasesEntityTypesKeptItem struct {
	Key   string   `json:"key"`
	Value []string `json:"value"`
}

// SessionCacheCasesEntityTypes is entity_types of SessionCacheCases's model.
type SessionCacheCasesEntityTypes struct {
	Name       string                                 `json:"name"`
	Query      string                                 `json:"query"`
	Stored     json.RawMessage                        `json:"stored,omitempty"`
	StoredText *string                                `json:"storedText,omitempty"`
	Kept       []SessionCacheCasesEntityTypesKeptItem `json:"kept"`
}

// SessionCacheCasesTagSchemasKeptItem is tag_schemas_kept_item of
// SessionCacheCases's model.
type SessionCacheCasesTagSchemasKeptItem struct {
	Key   string            `json:"key"`
	Value []json.RawMessage `json:"value"`
}

// SessionCacheCasesTagSchemas is tag_schemas of SessionCacheCases's model.
type SessionCacheCasesTagSchemas struct {
	Name       string                                `json:"name"`
	Query      string                                `json:"query"`
	Stored     json.RawMessage                       `json:"stored,omitempty"`
	StoredText *string                               `json:"storedText,omitempty"`
	Kept       []SessionCacheCasesTagSchemasKeptItem `json:"kept"`
}

// SessionCacheCasesCasesItem is cases_item of SessionCacheCases's model: one
// of its members, the field of the one it is set.
type SessionCacheCasesCasesItem struct {
	Resource    *SessionCacheCasesResource
	Annotations *SessionCacheCasesAnnotations
	Annotation  *SessionCacheCasesAnnotation
	EntityTypes *SessionCacheCasesEntityTypes
	TagSchemas  *SessionCacheCasesTagSchemas
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *SessionCacheCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"name", "query", "kept"}, stated: []string{"name", "query", "stored", "storedText", "kept"}, fixed: map[string]string{"query": "\"resource\""}, into: &v.Resource},
		{kind: kindObject, required: []string{"name", "query", "kept"}, stated: []string{"name", "query", "stored", "storedText", "kept"}, fixed: map[string]string{"query": "\"annotations\""}, into: &v.Annotations},
		{kind: kindObject, required: []string{"name", "query", "kept"}, stated: []string{"name", "query", "stored", "storedText", "kept"}, fixed: map[string]string{"query": "\"annotation\""}, into: &v.Annotation},
		{kind: kindObject, required: []string{"name", "query", "kept"}, stated: []string{"name", "query", "stored", "storedText", "kept"}, fixed: map[string]string{"query": "\"entityTypes\""}, into: &v.EntityTypes},
		{kind: kindObject, required: []string{"name", "query", "kept"}, stated: []string{"name", "query", "stored", "storedText", "kept"}, fixed: map[string]string{"query": "\"tagSchemas\""}, into: &v.TagSchemas},
	})
}

// SessionCacheCasesHeldItem is held_item of SessionCacheCases's model.
type SessionCacheCasesHeldItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesEntriesItem is entries_item of SessionCacheCases's model.
type SessionCacheCasesEntriesItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesWritten is written of SessionCacheCases's model.
type SessionCacheCasesWritten struct {
	Version int                            `json:"version"`
	Entries []SessionCacheCasesEntriesItem `json:"entries"`
}

// SessionCacheCasesWritesItemResource is writes_item_resource of
// SessionCacheCases's model.
type SessionCacheCasesWritesItemResource struct {
	Name    string                      `json:"name"`
	Query   string                      `json:"query"`
	Held    []SessionCacheCasesHeldItem `json:"held"`
	Written SessionCacheCasesWritten    `json:"written"`
}

// SessionCacheCasesWritesItemAnnotationsHeldItem is
// writes_item_annotations_held_item of SessionCacheCases's model.
type SessionCacheCasesWritesItemAnnotationsHeldItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesWrittenEntriesItem is written_entries_item of
// SessionCacheCases's model.
type SessionCacheCasesWrittenEntriesItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesWritesItemAnnotationsWritten is
// writes_item_annotations_written of SessionCacheCases's model.
type SessionCacheCasesWritesItemAnnotationsWritten struct {
	Version int                                   `json:"version"`
	Entries []SessionCacheCasesWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesWritesItemAnnotations is writes_item_annotations of
// SessionCacheCases's model.
type SessionCacheCasesWritesItemAnnotations struct {
	Name    string                                           `json:"name"`
	Query   string                                           `json:"query"`
	Held    []SessionCacheCasesWritesItemAnnotationsHeldItem `json:"held"`
	Written SessionCacheCasesWritesItemAnnotationsWritten    `json:"written"`
}

// SessionCacheCasesWritesItemAnnotationHeldItem is
// writes_item_annotation_held_item of SessionCacheCases's model.
type SessionCacheCasesWritesItemAnnotationHeldItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesWritesItemAnnotationWrittenEntriesItem is
// writes_item_annotation_written_entries_item of SessionCacheCases's model.
type SessionCacheCasesWritesItemAnnotationWrittenEntriesItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesWritesItemAnnotationWritten is
// writes_item_annotation_written of SessionCacheCases's model.
type SessionCacheCasesWritesItemAnnotationWritten struct {
	Version int                                                       `json:"version"`
	Entries []SessionCacheCasesWritesItemAnnotationWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesWritesItemAnnotation is writes_item_annotation of
// SessionCacheCases's model.
type SessionCacheCasesWritesItemAnnotation struct {
	Name    string                                          `json:"name"`
	Query   string                                          `json:"query"`
	Held    []SessionCacheCasesWritesItemAnnotationHeldItem `json:"held"`
	Written SessionCacheCasesWritesItemAnnotationWritten    `json:"written"`
}

// SessionCacheCasesWritesItemEntityTypesHeldItem is
// writes_item_entity_types_held_item of SessionCacheCases's model.
type SessionCacheCasesWritesItemEntityTypesHeldItem struct {
	Key   string   `json:"key"`
	Value []string `json:"value"`
}

// SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem is
// writes_item_entity_types_written_entries_item of SessionCacheCases's model.
type SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem struct {
	Key   string   `json:"key"`
	Value []string `json:"value"`
}

// SessionCacheCasesWritesItemEntityTypesWritten is
// writes_item_entity_types_written of SessionCacheCases's model.
type SessionCacheCasesWritesItemEntityTypesWritten struct {
	Version int                                                        `json:"version"`
	Entries []SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesWritesItemEntityTypes is writes_item_entity_types of
// SessionCacheCases's model.
type SessionCacheCasesWritesItemEntityTypes struct {
	Name    string                                           `json:"name"`
	Query   string                                           `json:"query"`
	Held    []SessionCacheCasesWritesItemEntityTypesHeldItem `json:"held"`
	Written SessionCacheCasesWritesItemEntityTypesWritten    `json:"written"`
}

// SessionCacheCasesWritesItemTagSchemasHeldItem is
// writes_item_tag_schemas_held_item of SessionCacheCases's model.
type SessionCacheCasesWritesItemTagSchemasHeldItem struct {
	Key   string            `json:"key"`
	Value []json.RawMessage `json:"value"`
}

// SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem is
// writes_item_tag_schemas_written_entries_item of SessionCacheCases's model.
type SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem struct {
	Key   string            `json:"key"`
	Value []json.RawMessage `json:"value"`
}

// SessionCacheCasesWritesItemTagSchemasWritten is
// writes_item_tag_schemas_written of SessionCacheCases's model.
type SessionCacheCasesWritesItemTagSchemasWritten struct {
	Version int                                                       `json:"version"`
	Entries []SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesWritesItemTagSchemas is writes_item_tag_schemas of
// SessionCacheCases's model.
type SessionCacheCasesWritesItemTagSchemas struct {
	Name    string                                          `json:"name"`
	Query   string                                          `json:"query"`
	Held    []SessionCacheCasesWritesItemTagSchemasHeldItem `json:"held"`
	Written SessionCacheCasesWritesItemTagSchemasWritten    `json:"written"`
}

// SessionCacheCasesWritesItem is writes_item of SessionCacheCases's model:
// one of its members, the field of the one it is set.
type SessionCacheCasesWritesItem struct {
	Resource    *SessionCacheCasesWritesItemResource
	Annotations *SessionCacheCasesWritesItemAnnotations
	Annotation  *SessionCacheCasesWritesItemAnnotation
	EntityTypes *SessionCacheCasesWritesItemEntityTypes
	TagSchemas  *SessionCacheCasesWritesItemTagSchemas
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *SessionCacheCasesWritesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"resource\""}, into: &v.Resource},
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"annotations\""}, into: &v.Annotations},
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"annotation\""}, into: &v.Annotation},
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"entityTypes\""}, into: &v.EntityTypes},
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"tagSchemas\""}, into: &v.TagSchemas},
	})
}

// SessionCacheCasesRefusedWritesItemResourceHeldItem is
// refused_writes_item_resource_held_item of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemResourceHeldItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem is
// refused_writes_item_resource_written_entries_item of SessionCacheCases's
// model.
type SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesRefusedWritesItemResourceWritten is
// refused_writes_item_resource_written of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemResourceWritten struct {
	Version int                                                            `json:"version"`
	Entries []SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesRefusedWritesItemResource is refused_writes_item_resource
// of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemResource struct {
	Name    string                                               `json:"name"`
	Query   string                                               `json:"query"`
	Held    []SessionCacheCasesRefusedWritesItemResourceHeldItem `json:"held"`
	Written SessionCacheCasesRefusedWritesItemResourceWritten    `json:"written"`
}

// SessionCacheCasesRefusedWritesItemAnnotationsHeldItem is
// refused_writes_item_annotations_held_item of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemAnnotationsHeldItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem is
// refused_writes_item_annotations_written_entries_item of SessionCacheCases's
// model.
type SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesRefusedWritesItemAnnotationsWritten is
// refused_writes_item_annotations_written of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemAnnotationsWritten struct {
	Version int                                                               `json:"version"`
	Entries []SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesRefusedWritesItemAnnotations is
// refused_writes_item_annotations of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemAnnotations struct {
	Name    string                                                  `json:"name"`
	Query   string                                                  `json:"query"`
	Held    []SessionCacheCasesRefusedWritesItemAnnotationsHeldItem `json:"held"`
	Written SessionCacheCasesRefusedWritesItemAnnotationsWritten    `json:"written"`
}

// SessionCacheCasesRefusedWritesItemAnnotationHeldItem is
// refused_writes_item_annotation_held_item of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemAnnotationHeldItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem is
// refused_writes_item_annotation_written_entries_item of SessionCacheCases's
// model.
type SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem struct {
	Key   string          `json:"key"`
	Value json.RawMessage `json:"value"`
}

// SessionCacheCasesRefusedWritesItemAnnotationWritten is
// refused_writes_item_annotation_written of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemAnnotationWritten struct {
	Version int                                                              `json:"version"`
	Entries []SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesRefusedWritesItemAnnotation is
// refused_writes_item_annotation of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemAnnotation struct {
	Name    string                                                 `json:"name"`
	Query   string                                                 `json:"query"`
	Held    []SessionCacheCasesRefusedWritesItemAnnotationHeldItem `json:"held"`
	Written SessionCacheCasesRefusedWritesItemAnnotationWritten    `json:"written"`
}

// SessionCacheCasesRefusedWritesItemEntityTypesHeldItem is
// refused_writes_item_entity_types_held_item of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemEntityTypesHeldItem struct {
	Key   string   `json:"key"`
	Value []string `json:"value"`
}

// SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem is
// refused_writes_item_entity_types_written_entries_item of
// SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem struct {
	Key   string   `json:"key"`
	Value []string `json:"value"`
}

// SessionCacheCasesRefusedWritesItemEntityTypesWritten is
// refused_writes_item_entity_types_written of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemEntityTypesWritten struct {
	Version int                                                               `json:"version"`
	Entries []SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesRefusedWritesItemEntityTypes is
// refused_writes_item_entity_types of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemEntityTypes struct {
	Name    string                                                  `json:"name"`
	Query   string                                                  `json:"query"`
	Held    []SessionCacheCasesRefusedWritesItemEntityTypesHeldItem `json:"held"`
	Written SessionCacheCasesRefusedWritesItemEntityTypesWritten    `json:"written"`
}

// SessionCacheCasesRefusedWritesItemTagSchemasHeldItem is
// refused_writes_item_tag_schemas_held_item of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemTagSchemasHeldItem struct {
	Key   string            `json:"key"`
	Value []json.RawMessage `json:"value"`
}

// SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem is
// refused_writes_item_tag_schemas_written_entries_item of SessionCacheCases's
// model.
type SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem struct {
	Key   string            `json:"key"`
	Value []json.RawMessage `json:"value"`
}

// SessionCacheCasesRefusedWritesItemTagSchemasWritten is
// refused_writes_item_tag_schemas_written of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemTagSchemasWritten struct {
	Version int                                                              `json:"version"`
	Entries []SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem `json:"entries"`
}

// SessionCacheCasesRefusedWritesItemTagSchemas is
// refused_writes_item_tag_schemas of SessionCacheCases's model.
type SessionCacheCasesRefusedWritesItemTagSchemas struct {
	Name    string                                                 `json:"name"`
	Query   string                                                 `json:"query"`
	Held    []SessionCacheCasesRefusedWritesItemTagSchemasHeldItem `json:"held"`
	Written SessionCacheCasesRefusedWritesItemTagSchemasWritten    `json:"written"`
}

// SessionCacheCasesRefusedWritesItem is refused_writes_item of
// SessionCacheCases's model: one of its members, the field of the one it is
// set.
type SessionCacheCasesRefusedWritesItem struct {
	Resource    *SessionCacheCasesRefusedWritesItemResource
	Annotations *SessionCacheCasesRefusedWritesItemAnnotations
	Annotation  *SessionCacheCasesRefusedWritesItemAnnotation
	EntityTypes *SessionCacheCasesRefusedWritesItemEntityTypes
	TagSchemas  *SessionCacheCasesRefusedWritesItemTagSchemas
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *SessionCacheCasesRefusedWritesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"resource\""}, into: &v.Resource},
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"annotations\""}, into: &v.Annotations},
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"annotation\""}, into: &v.Annotation},
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"entityTypes\""}, into: &v.EntityTypes},
		{kind: kindObject, required: []string{"name", "query", "held", "written"}, stated: []string{"name", "query", "held", "written"}, fixed: map[string]string{"query": "\"tagSchemas\""}, into: &v.TagSchemas},
	})
}

// SessionCacheCasesPlacesItem is places_item of SessionCacheCases's model.
type SessionCacheCasesPlacesItem struct {
	Name       string            `json:"name"`
	Stored     json.RawMessage   `json:"stored,omitempty"`
	StoredText *string           `json:"storedText,omitempty"`
	Kept       map[string]string `json:"kept"`
}

// SessionCacheCases is the table, as its schema's model states it.
type SessionCacheCases struct {
	Comment       string                               `json:"$comment"`
	Cases         []SessionCacheCasesCasesItem         `json:"cases"`
	Writes        []SessionCacheCasesWritesItem        `json:"writes"`
	RefusedWrites []SessionCacheCasesRefusedWritesItem `json:"refusedWrites"`
	Places        []SessionCacheCasesPlacesItem        `json:"places"`
}

// SessionCasesClaims is claims of SessionCases's model.
type SessionCasesClaims struct {
	Iat *int `json:"iat,omitempty"`
	Exp *int `json:"exp,omitempty"`
}

// SessionCasesRefreshScheduleItem is refresh_schedule_item of SessionCases's
// model.
type SessionCasesRefreshScheduleItem struct {
	Why    string              `json:"why"`
	Claims *SessionCasesClaims `json:"claims,omitempty"`
	Token  *string             `json:"token,omitempty"`
	Now    int                 `json:"now"`
	Delay  *int                `json:"delay"`
}

// SessionCasesTokenExpiryItem is token_expiry_item of SessionCases's model.
type SessionCasesTokenExpiryItem struct {
	Why   string `json:"why"`
	Token string `json:"token"`
	Exp   *int   `json:"exp"`
}

// SessionCasesStored is stored of SessionCases's model.
type SessionCasesStored string

// The values of SessionCasesStored.
const (
	SessionCasesStoredUnexpired SessionCasesStored = "unexpired"
	SessionCasesStoredExpired   SessionCasesStored = "expired"
	SessionCasesStoredNone      SessionCasesStored = "none"
)

// Valid is whether e is one of SessionCasesStored's values.
func (e SessionCasesStored) Valid() bool {
	switch e {
	case SessionCasesStoredUnexpired, SessionCasesStoredExpired, SessionCasesStoredNone:
		return true
	}
	return false
}

// SessionCasesGatewayItem is gateway_item of SessionCases's model.
type SessionCasesGatewayItem string

// The values of SessionCasesGatewayItem.
const (
	SessionCasesGatewayItemAccepts     SessionCasesGatewayItem = "accepts"
	SessionCasesGatewayItemRefuses     SessionCasesGatewayItem = "refuses"
	SessionCasesGatewayItemUnreachable SessionCasesGatewayItem = "unreachable"
)

// Valid is whether e is one of SessionCasesGatewayItem's values.
func (e SessionCasesGatewayItem) Valid() bool {
	switch e {
	case SessionCasesGatewayItemAccepts, SessionCasesGatewayItemRefuses, SessionCasesGatewayItemUnreachable:
		return true
	}
	return false
}

// SessionCasesIssuerItem is issuer_item of SessionCases's model.
type SessionCasesIssuerItem string

// The values of SessionCasesIssuerItem.
const (
	SessionCasesIssuerItemRenews      SessionCasesIssuerItem = "renews"
	SessionCasesIssuerItemRefuses     SessionCasesIssuerItem = "refuses"
	SessionCasesIssuerItemUnreachable SessionCasesIssuerItem = "unreachable"
)

// Valid is whether e is one of SessionCasesIssuerItem's values.
func (e SessionCasesIssuerItem) Valid() bool {
	switch e {
	case SessionCasesIssuerItemRenews, SessionCasesIssuerItemRefuses, SessionCasesIssuerItemUnreachable:
		return true
	}
	return false
}

// SessionCasesEnds is ends of SessionCases's model.
type SessionCasesEnds string

// The values of SessionCasesEnds.
const (
	SessionCasesEndsSignedIn    SessionCasesEnds = "signed-in"
	SessionCasesEndsSignedOut   SessionCasesEnds = "signed-out"
	SessionCasesEndsUnconfirmed SessionCasesEnds = "unconfirmed"
)

// Valid is whether e is one of SessionCasesEnds's values.
func (e SessionCasesEnds) Valid() bool {
	switch e {
	case SessionCasesEndsSignedIn, SessionCasesEndsSignedOut, SessionCasesEndsUnconfirmed:
		return true
	}
	return false
}

// SessionCasesSessionEndReason is session_end_reason of SessionCases's model.
type SessionCasesSessionEndReason string

// The values of SessionCasesSessionEndReason.
const (
	SessionCasesSessionEndReasonExpired SessionCasesSessionEndReason = "expired"
	SessionCasesSessionEndReasonRefused SessionCasesSessionEndReason = "refused"
)

// Valid is whether e is one of SessionCasesSessionEndReason's values.
func (e SessionCasesSessionEndReason) Valid() bool {
	switch e {
	case SessionCasesSessionEndReasonExpired, SessionCasesSessionEndReasonRefused:
		return true
	}
	return false
}

// SessionCasesThen is then_ of SessionCases's model.
type SessionCasesThen struct {
	Asks     int              `json:"asks"`
	Renewals int              `json:"renewals"`
	Ends     SessionCasesEnds `json:"ends"`
}

// SessionCasesStartupItem is startup_item of SessionCases's model.
type SessionCasesStartupItem struct {
	Why      string                        `json:"why"`
	Stored   SessionCasesStored            `json:"stored"`
	Gateway  []SessionCasesGatewayItem     `json:"gateway"`
	Issuer   []SessionCasesIssuerItem      `json:"issuer"`
	Asks     int                           `json:"asks"`
	Renewals int                           `json:"renewals"`
	Ends     SessionCasesEnds              `json:"ends"`
	Told     *SessionCasesSessionEndReason `json:"told"`
	Error    *string                       `json:"error"`
	Kept     bool                          `json:"kept"`
	Then     *SessionCasesThen             `json:"then,omitempty"`
}

// SessionCasesRefused is refused of SessionCases's model.
type SessionCasesRefused string

// The values of SessionCasesRefused.
const (
	SessionCasesRefusedHeld     SessionCasesRefused = "held"
	SessionCasesRefusedReplaced SessionCasesRefused = "replaced"
)

// Valid is whether e is one of SessionCasesRefused's values.
func (e SessionCasesRefused) Valid() bool {
	switch e {
	case SessionCasesRefusedHeld, SessionCasesRefusedReplaced:
		return true
	}
	return false
}

// SessionCasesItemThen is item_then of SessionCases's model.
type SessionCasesItemThen struct {
	Asks     int              `json:"asks"`
	Renewals int              `json:"renewals"`
	Ends     SessionCasesEnds `json:"ends"`
}

// SessionCasesRefusalItem is refusal_item of SessionCases's model.
type SessionCasesRefusalItem struct {
	Why      string                        `json:"why"`
	Refused  SessionCasesRefused           `json:"refused"`
	Issuer   []SessionCasesIssuerItem      `json:"issuer"`
	Gateway  []SessionCasesGatewayItem     `json:"gateway"`
	Asks     int                           `json:"asks"`
	Renewals int                           `json:"renewals"`
	Given    bool                          `json:"given"`
	Ends     SessionCasesEnds              `json:"ends"`
	Told     *SessionCasesSessionEndReason `json:"told"`
	Error    *string                       `json:"error"`
	Kept     bool                          `json:"kept"`
	Then     *SessionCasesItemThen         `json:"then,omitempty"`
}

// SessionCases is the table, as its schema's model states it.
type SessionCases struct {
	Comment         string                            `json:"$comment"`
	Told            json.RawMessage                   `json:"told"`
	RefreshSchedule []SessionCasesRefreshScheduleItem `json:"refreshSchedule"`
	TokenExpiry     []SessionCasesTokenExpiryItem     `json:"tokenExpiry"`
	Startup         []SessionCasesStartupItem         `json:"startup"`
	Refusal         []SessionCasesRefusalItem         `json:"refusal"`
}

// SessionClientAssertionCasesJwk is jwk of SessionClientAssertionCases's
// model.
type SessionClientAssertionCasesJwk struct {
	Kty string `json:"kty"`
	N   string `json:"n"`
	E   string `json:"e"`
}

// SessionClientAssertionCasesThumbprintsItem is thumbprints_item of
// SessionClientAssertionCases's model.
type SessionClientAssertionCasesThumbprintsItem struct {
	Why        string                         `json:"why"`
	Jwk        SessionClientAssertionCasesJwk `json:"jwk"`
	Thumbprint string                         `json:"thumbprint"`
}

// SessionClientAssertionCasesHeader is header of
// SessionClientAssertionCases's model.
type SessionClientAssertionCasesHeader struct {
	Alg string `json:"alg"`
	Kid string `json:"kid"`
}

// SessionClientAssertionCasesClaims is claims of
// SessionClientAssertionCases's model.
type SessionClientAssertionCasesClaims struct {
	Iss string `json:"iss"`
	Sub string `json:"sub"`
	Aud string `json:"aud"`
	Jti string `json:"jti"`
	Iat int    `json:"iat"`
	Exp int    `json:"exp"`
}

// SessionClientAssertionCasesCasesItem is cases_item of
// SessionClientAssertionCases's model.
type SessionClientAssertionCasesCasesItem struct {
	Why           string                            `json:"why"`
	Jwk           SessionClientAssertionCasesJwk    `json:"jwk"`
	ClientId      string                            `json:"clientId"`
	TokenEndpoint string                            `json:"tokenEndpoint"`
	IssuedAt      int                               `json:"issuedAt"`
	Jti           string                            `json:"jti"`
	Header        SessionClientAssertionCasesHeader `json:"header"`
	Claims        SessionClientAssertionCasesClaims `json:"claims"`
}

// SessionClientAssertionCases is the table, as its schema's model states it.
type SessionClientAssertionCases struct {
	Comment         string                                       `json:"$comment"`
	Form            []string                                     `json:"form"`
	GrantType       string                                       `json:"grantType"`
	AssertionType   string                                       `json:"assertionType"`
	LifetimeSeconds int                                          `json:"lifetimeSeconds"`
	Thumbprints     []SessionClientAssertionCasesThumbprintsItem `json:"thumbprints"`
	Cases           []SessionClientAssertionCasesCasesItem       `json:"cases"`
}

// SessionGatewayUrlCasesCasesItem is cases_item of SessionGatewayUrlCases's
// model.
type SessionGatewayUrlCasesCasesItem struct {
	Why      string          `json:"why"`
	Endpoint json.RawMessage `json:"endpoint"`
	Origin   *string         `json:"origin"`
}

// SessionGatewayUrlCases is the table, as its schema's model states it.
type SessionGatewayUrlCases struct {
	Comment string                            `json:"$comment"`
	Cases   []SessionGatewayUrlCasesCasesItem `json:"cases"`
}

// SessionOpenResourceCasesKb is kb of SessionOpenResourceCases's model.
type SessionOpenResourceCasesKb string

// The values of SessionOpenResourceCasesKb.
const (
	SessionOpenResourceCasesKbItself     SessionOpenResourceCasesKb = "itself"
	SessionOpenResourceCasesKbUnanswered SessionOpenResourceCasesKb = "unanswered"
)

// Valid is whether e is one of SessionOpenResourceCasesKb's values.
func (e SessionOpenResourceCasesKb) Valid() bool {
	switch e {
	case SessionOpenResourceCasesKbItself, SessionOpenResourceCasesKbUnanswered:
		return true
	}
	return false
}

// SessionOpenResourceCasesResourcesValue is resources_value of
// SessionOpenResourceCases's model.
type SessionOpenResourceCasesResourcesValue string

// The values of SessionOpenResourceCasesResourcesValue.
const (
	SessionOpenResourceCasesResourcesValueReady      SessionOpenResourceCasesResourcesValue = "ready"
	SessionOpenResourceCasesResourcesValueGone       SessionOpenResourceCasesResourcesValue = "gone"
	SessionOpenResourceCasesResourcesValueUnanswered SessionOpenResourceCasesResourcesValue = "unanswered"
)

// Valid is whether e is one of SessionOpenResourceCasesResourcesValue's
// values.
func (e SessionOpenResourceCasesResourcesValue) Valid() bool {
	switch e {
	case SessionOpenResourceCasesResourcesValueReady, SessionOpenResourceCasesResourcesValueGone, SessionOpenResourceCasesResourcesValueUnanswered:
		return true
	}
	return false
}

// SessionOpenResourceCasesCasesItem is cases_item of
// SessionOpenResourceCases's model.
type SessionOpenResourceCasesCasesItem struct {
	Why       string                                            `json:"why"`
	Kb        SessionOpenResourceCasesKb                        `json:"kb"`
	Open      []string                                          `json:"open"`
	Resources map[string]SessionOpenResourceCasesResourcesValue `json:"resources"`
	Asked     []string                                          `json:"asked"`
	StillOpen []string                                          `json:"stillOpen"`
}

// SessionOpenResourceCases is the table, as its schema's model states it.
type SessionOpenResourceCases struct {
	Comment string                              `json:"$comment"`
	Cases   []SessionOpenResourceCasesCasesItem `json:"cases"`
}

// SessionPersistedCasesPeopleValue is people_value of SessionPersistedCases's
// model.
type SessionPersistedCasesPeopleValue struct {
	Did       string `json:"did"`
	PersonKey string `json:"personKey"`
}

// SessionPersistedCasesKeysItem is keys_item of SessionPersistedCases's
// model.
type SessionPersistedCasesKeysItem struct {
	Why            string            `json:"why"`
	KbId           string            `json:"kbId"`
	Did            string            `json:"did"`
	PersonKey      string            `json:"personKey"`
	LastEventIdKey string            `json:"lastEventIdKey"`
	CacheKeys      map[string]string `json:"cacheKeys"`
}

// SessionPersistedCasesBy is by of SessionPersistedCases's model.
type SessionPersistedCasesBy string

// The values of SessionPersistedCasesBy.
const (
	SessionPersistedCasesBySignOut SessionPersistedCasesBy = "signOut"
	SessionPersistedCasesByRemoval SessionPersistedCasesBy = "removal"
	SessionPersistedCasesBySignIn  SessionPersistedCasesBy = "signIn"
	SessionPersistedCasesByExpiry  SessionPersistedCasesBy = "expiry"
	SessionPersistedCasesByRefusal SessionPersistedCasesBy = "refusal"
)

// Valid is whether e is one of SessionPersistedCasesBy's values.
func (e SessionPersistedCasesBy) Valid() bool {
	switch e {
	case SessionPersistedCasesBySignOut, SessionPersistedCasesByRemoval, SessionPersistedCasesBySignIn, SessionPersistedCasesByExpiry, SessionPersistedCasesByRefusal:
		return true
	}
	return false
}

// SessionPersistedCasesStored is stored of SessionPersistedCases's model.
type SessionPersistedCasesStored string

// The values of SessionPersistedCasesStored.
const (
	SessionPersistedCasesStoredExpired   SessionPersistedCasesStored = "expired"
	SessionPersistedCasesStoredUnexpired SessionPersistedCasesStored = "unexpired"
)

// Valid is whether e is one of SessionPersistedCasesStored's values.
func (e SessionPersistedCasesStored) Valid() bool {
	switch e {
	case SessionPersistedCasesStoredExpired, SessionPersistedCasesStoredUnexpired:
		return true
	}
	return false
}

// SessionPersistedCasesSignedIn is signed_in of SessionPersistedCases's
// model.
type SessionPersistedCasesSignedIn string

// The values of SessionPersistedCasesSignedIn.
const (
	SessionPersistedCasesSignedInNamed   SessionPersistedCasesSignedIn = "named"
	SessionPersistedCasesSignedInUnnamed SessionPersistedCasesSignedIn = "unnamed"
	SessionPersistedCasesSignedInNone    SessionPersistedCasesSignedIn = "none"
)

// Valid is whether e is one of SessionPersistedCasesSignedIn's values.
func (e SessionPersistedCasesSignedIn) Valid() bool {
	switch e {
	case SessionPersistedCasesSignedInNamed, SessionPersistedCasesSignedInUnnamed, SessionPersistedCasesSignedInNone:
		return true
	}
	return false
}

// SessionPersistedCasesRemoves is removes of SessionPersistedCases's model.
type SessionPersistedCasesRemoves string

// The values of SessionPersistedCasesRemoves.
const (
	SessionPersistedCasesRemovesPerson  SessionPersistedCasesRemoves = "person"
	SessionPersistedCasesRemovesNothing SessionPersistedCasesRemoves = "nothing"
)

// Valid is whether e is one of SessionPersistedCasesRemoves's values.
func (e SessionPersistedCasesRemoves) Valid() bool {
	switch e {
	case SessionPersistedCasesRemovesPerson, SessionPersistedCasesRemovesNothing:
		return true
	}
	return false
}

// SessionPersistedCasesForgetItem is forget_item of SessionPersistedCases's
// model.
type SessionPersistedCasesForgetItem struct {
	Why      string                        `json:"why"`
	By       SessionPersistedCasesBy       `json:"by"`
	Stored   *SessionPersistedCasesStored  `json:"stored,omitempty"`
	SignedIn SessionPersistedCasesSignedIn `json:"signedIn"`
	Open     bool                          `json:"open"`
	Removes  SessionPersistedCasesRemoves  `json:"removes"`
}

// SessionPersistedCasesGateway is gateway of SessionPersistedCases's model.
type SessionPersistedCasesGateway string

// The values of SessionPersistedCasesGateway.
const (
	SessionPersistedCasesGatewayNames       SessionPersistedCasesGateway = "names"
	SessionPersistedCasesGatewayUnreachable SessionPersistedCasesGateway = "unreachable"
)

// Valid is whether e is one of SessionPersistedCasesGateway's values.
func (e SessionPersistedCasesGateway) Valid() bool {
	switch e {
	case SessionPersistedCasesGatewayNames, SessionPersistedCasesGatewayUnreachable:
		return true
	}
	return false
}

// SessionPersistedCasesFirst is first of SessionPersistedCases's model.
type SessionPersistedCasesFirst string

// The values of SessionPersistedCasesFirst.
const (
	SessionPersistedCasesFirstKept  SessionPersistedCasesFirst = "kept"
	SessionPersistedCasesFirstFresh SessionPersistedCasesFirst = "fresh"
)

// Valid is whether e is one of SessionPersistedCasesFirst's values.
func (e SessionPersistedCasesFirst) Valid() bool {
	switch e {
	case SessionPersistedCasesFirstKept, SessionPersistedCasesFirstFresh:
		return true
	}
	return false
}

// SessionPersistedCasesStartupItem is startup_item of SessionPersistedCases's
// model.
type SessionPersistedCasesStartupItem struct {
	Why       string                        `json:"why"`
	SignedIn  SessionPersistedCasesSignedIn `json:"signedIn"`
	Gateway   SessionPersistedCasesGateway  `json:"gateway"`
	First     SessionPersistedCasesFirst    `json:"first"`
	Then      SessionPersistedCasesFirst    `json:"then"`
	Recorded  *string                       `json:"recorded"`
	Place     *string                       `json:"place"`
	Untouched *bool                         `json:"untouched,omitempty"`
}

// SessionPersistedCasesItemStored is item_stored of SessionPersistedCases's
// model.
type SessionPersistedCasesItemStored struct {
	PersonKey *string `json:"personKey"`
}

// SessionPersistedCasesCrossTabItem is cross_tab_item of
// SessionPersistedCases's model.
type SessionPersistedCasesCrossTabItem struct {
	Why    string                           `json:"why"`
	Stored *SessionPersistedCasesItemStored `json:"stored"`
	Saved  bool                             `json:"saved"`
}

// SessionPersistedCasesInProcessItemStored is in_process_item_stored of
// SessionPersistedCases's model.
type SessionPersistedCasesInProcessItemStored struct {
	PersonKey *string `json:"personKey"`
}

// SessionPersistedCasesInProcessItem is in_process_item of
// SessionPersistedCases's model.
type SessionPersistedCasesInProcessItem struct {
	Why    string                                    `json:"why"`
	Stored *SessionPersistedCasesInProcessItemStored `json:"stored"`
	Saved  bool                                      `json:"saved"`
}

// SessionPersistedCasesResumeFromItem is resume_from_item of
// SessionPersistedCases's model.
type SessionPersistedCasesResumeFromItem struct {
	Why     string   `json:"why"`
	Frames  []string `json:"frames"`
	Resumes *string  `json:"resumes"`
}

// SessionPersistedCases is the table, as its schema's model states it.
type SessionPersistedCases struct {
	Comment        string                                      `json:"$comment"`
	People         map[string]SessionPersistedCasesPeopleValue `json:"people"`
	Keys           []SessionPersistedCasesKeysItem             `json:"keys"`
	ForgetStorage  map[string]string                           `json:"forgetStorage"`
	Forget         []SessionPersistedCasesForgetItem           `json:"forget"`
	WhoAmI         json.RawMessage                             `json:"whoAmI"`
	StartupStorage map[string]string                           `json:"startupStorage"`
	Startup        []SessionPersistedCasesStartupItem          `json:"startup"`
	CrossTab       []SessionPersistedCasesCrossTabItem         `json:"crossTab"`
	InProcess      []SessionPersistedCasesInProcessItem        `json:"inProcess"`
	ResumeFrom     []SessionPersistedCasesResumeFromItem       `json:"resumeFrom"`
}

// SessionRegistryCasesCasesItem is cases_item of SessionRegistryCases's
// model.
type SessionRegistryCasesCasesItem struct {
	Why       string          `json:"why"`
	One       json.RawMessage `json:"one"`
	Other     json.RawMessage `json:"other"`
	SamePlace bool            `json:"samePlace"`
}

// SessionRegistryCasesOpenResourceOrderItem is open_resource_order_item of
// SessionRegistryCases's model.
type SessionRegistryCasesOpenResourceOrderItem struct {
	Why   string            `json:"why"`
	Open  []json.RawMessage `json:"open"`
	Shown []string          `json:"shown"`
}

// SessionRegistryCasesActivationsItem is activations_item of
// SessionRegistryCases's model.
type SessionRegistryCasesActivationsItem struct {
	Why         string   `json:"why"`
	Registered  []string `json:"registered"`
	Active      *string  `json:"active"`
	Activates   string   `json:"activates"`
	Refused     bool     `json:"refused"`
	ActiveAfter *string  `json:"activeAfter"`
}

// SessionRegistryCasesBy is by of SessionRegistryCases's model.
type SessionRegistryCasesBy string

// The values of SessionRegistryCasesBy.
const (
	SessionRegistryCasesBySignOut SessionRegistryCasesBy = "signOut"
	SessionRegistryCasesByRemoval SessionRegistryCasesBy = "removal"
)

// Valid is whether e is one of SessionRegistryCasesBy's values.
func (e SessionRegistryCasesBy) Valid() bool {
	switch e {
	case SessionRegistryCasesBySignOut, SessionRegistryCasesByRemoval:
		return true
	}
	return false
}

// SessionRegistryCasesForgetsItem is forgets_item of SessionRegistryCases's
// model.
type SessionRegistryCasesForgetsItem struct {
	Why             string                 `json:"why"`
	By              SessionRegistryCasesBy `json:"by"`
	Registered      []string               `json:"registered"`
	Stored          []string               `json:"stored"`
	Active          *string                `json:"active"`
	Forgets         string                 `json:"forgets"`
	Refused         bool                   `json:"refused"`
	RegisteredAfter []string               `json:"registeredAfter"`
	StoredAfter     []string               `json:"storedAfter"`
	ActiveAfter     *string                `json:"activeAfter"`
}

// SessionRegistryCasesWrittenElsewhereItem is written_elsewhere_item of
// SessionRegistryCases's model.
type SessionRegistryCasesWrittenElsewhereItem struct {
	Why             string   `json:"why"`
	Registered      []string `json:"registered"`
	Stored          []string `json:"stored"`
	Active          *string  `json:"active"`
	RegisteredThen  []string `json:"registeredThen"`
	StoredThen      []string `json:"storedThen"`
	ActiveThen      *string  `json:"activeThen"`
	Rewritten       []string `json:"rewritten"`
	RegisteredAfter []string `json:"registeredAfter"`
	ActiveAfter     *string  `json:"activeAfter"`
	SessionAfter    bool     `json:"sessionAfter"`
}

// SessionRegistryCasesOpenWrittenElsewhereItem is open_written_elsewhere_item
// of SessionRegistryCases's model.
type SessionRegistryCasesOpenWrittenElsewhereItem struct {
	Why     string            `json:"why"`
	Open    []json.RawMessage `json:"open"`
	Written *string           `json:"written"`
	Shown   []string          `json:"shown"`
}

// SessionRegistryCasesViewedWrittenElsewhereItem is
// viewed_written_elsewhere_item of SessionRegistryCases's model.
type SessionRegistryCasesViewedWrittenElsewhereItem struct {
	Why         string  `json:"why"`
	Viewed      *string `json:"viewed"`
	Written     *string `json:"written"`
	ViewedAfter *string `json:"viewedAfter"`
}

// SessionRegistryCases is the table, as its schema's model states it.
type SessionRegistryCases struct {
	Comment                string                                           `json:"$comment"`
	Cases                  []SessionRegistryCasesCasesItem                  `json:"cases"`
	OpenResourceOrder      []SessionRegistryCasesOpenResourceOrderItem      `json:"openResourceOrder"`
	Activations            []SessionRegistryCasesActivationsItem            `json:"activations"`
	Forgets                []SessionRegistryCasesForgetsItem                `json:"forgets"`
	WrittenElsewhere       []SessionRegistryCasesWrittenElsewhereItem       `json:"writtenElsewhere"`
	OpenWrittenElsewhere   []SessionRegistryCasesOpenWrittenElsewhereItem   `json:"openWrittenElsewhere"`
	ViewedWrittenElsewhere []SessionRegistryCasesViewedWrittenElsewhereItem `json:"viewedWrittenElsewhere"`
}

// SessionRegistryErrorsCasesWhile is while_ of SessionRegistryErrorsCases's
// model.
type SessionRegistryErrorsCasesWhile string

// The values of SessionRegistryErrorsCasesWhile.
const (
	SessionRegistryErrorsCasesWhileOpening SessionRegistryErrorsCasesWhile = "opening"
	SessionRegistryErrorsCasesWhileActive  SessionRegistryErrorsCasesWhile = "active"
)

// Valid is whether e is one of SessionRegistryErrorsCasesWhile's values.
func (e SessionRegistryErrorsCasesWhile) Valid() bool {
	switch e {
	case SessionRegistryErrorsCasesWhileOpening, SessionRegistryErrorsCasesWhileActive:
		return true
	}
	return false
}

// SessionRegistryErrorsCasesOwn is own of SessionRegistryErrorsCases's model.
type SessionRegistryErrorsCasesOwn struct {
	Own string `json:"own"`
}

// SessionRegistryErrorsCasesTransport is transport of
// SessionRegistryErrorsCases's model.
type SessionRegistryErrorsCasesTransport struct {
	Transport string `json:"transport"`
	Message   string `json:"message"`
}

// SessionRegistryErrorsCasesSaidItem is said_item of
// SessionRegistryErrorsCases's model: one of its members, the field of the
// one it is set.
type SessionRegistryErrorsCasesSaidItem struct {
	Own       *SessionRegistryErrorsCasesOwn
	Transport *SessionRegistryErrorsCasesTransport
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *SessionRegistryErrorsCasesSaidItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"own"}, stated: []string{"own"}, into: &v.Own},
		{kind: kindObject, required: []string{"transport", "message"}, stated: []string{"transport", "message"}, into: &v.Transport},
	})
}

// SessionRegistryErrorsCasesCasesItem is cases_item of
// SessionRegistryErrorsCases's model.
type SessionRegistryErrorsCasesCasesItem struct {
	Why              string                               `json:"why"`
	While            SessionRegistryErrorsCasesWhile      `json:"while"`
	Said             []SessionRegistryErrorsCasesSaidItem `json:"said"`
	RegistryErrors   []string                             `json:"registryErrors"`
	PermissionDenied *string                              `json:"permissionDenied,omitempty"`
}

// SessionRegistryErrorsCasesClosingItem is closing_item of
// SessionRegistryErrorsCases's model.
type SessionRegistryErrorsCasesClosingItem struct {
	Why            string   `json:"why"`
	Owed           bool     `json:"owed"`
	RegistryErrors []string `json:"registryErrors"`
}

// SessionRegistryErrorsCases is the table, as its schema's model states it.
type SessionRegistryErrorsCases struct {
	Comment string                                  `json:"$comment"`
	Cases   []SessionRegistryErrorsCasesCasesItem   `json:"cases"`
	Closing []SessionRegistryErrorsCasesClosingItem `json:"closing"`
}

// SessionStoredKeysItem is keys_item of SessionStored's model.
type SessionStoredKeysItem struct {
	Member string `json:"member"`
	Key    string `json:"key"`
	Docs   string `json:"docs"`
}

// SessionStoredSessionKeyPrefix is session_key_prefix of SessionStored's
// model.
type SessionStoredSessionKeyPrefix struct {
	Prefix string `json:"prefix"`
	Docs   string `json:"docs"`
}

// SessionStoredExample is example of SessionStored's model.
type SessionStoredExample struct {
	KbId string `json:"kbId"`
	Did  string `json:"did"`
	Key  string `json:"key"`
}

// SessionStoredLastEventIdKeyPrefix is last_event_id_key_prefix of
// SessionStored's model.
type SessionStoredLastEventIdKeyPrefix struct {
	Prefix  string               `json:"prefix"`
	Docs    string               `json:"docs"`
	Example SessionStoredExample `json:"example"`
}

// SessionStoredCacheKeyPrefixExample is cache_key_prefix_example of
// SessionStored's model.
type SessionStoredCacheKeyPrefixExample struct {
	KbId  string `json:"kbId"`
	Did   string `json:"did"`
	Query string `json:"query"`
	Key   string `json:"key"`
}

// SessionStoredCacheKeyPrefix is cache_key_prefix of SessionStored's model.
type SessionStoredCacheKeyPrefix struct {
	Prefix  string                             `json:"prefix"`
	Docs    string                             `json:"docs"`
	Example SessionStoredCacheKeyPrefixExample `json:"example"`
}

// SessionStoredWholeKey is whole_key of SessionStored's model.
type SessionStoredWholeKey struct {
	Key  string `json:"key"`
	Docs string `json:"docs"`
}

// SessionStored is the table, as its schema's model states it.
type SessionStored struct {
	Comment              string                            `json:"$comment"`
	Keys                 []SessionStoredKeysItem           `json:"keys"`
	SessionKeyPrefix     SessionStoredSessionKeyPrefix     `json:"sessionKeyPrefix"`
	LastEventIdKeyPrefix SessionStoredLastEventIdKeyPrefix `json:"lastEventIdKeyPrefix"`
	CacheKeyPrefix       SessionStoredCacheKeyPrefix       `json:"cacheKeyPrefix"`
	WholeKey             SessionStoredWholeKey             `json:"wholeKey"`
	StoredSession        json.RawMessage                   `json:"storedSession"`
	PendingAuthorization json.RawMessage                   `json:"pendingAuthorization"`
	OpenResource         json.RawMessage                   `json:"openResource"`
	CacheDocument        json.RawMessage                   `json:"cacheDocument"`
	LastEventIds         json.RawMessage                   `json:"lastEventIds"`
}

// SignInStoreCasesSystem is system of SignInStoreCases's model.
type SignInStoreCasesSystem string

// The values of SignInStoreCasesSystem.
const (
	SignInStoreCasesSystemMacos   SignInStoreCasesSystem = "macos"
	SignInStoreCasesSystemWindows SignInStoreCasesSystem = "windows"
	SignInStoreCasesSystemOther   SignInStoreCasesSystem = "other"
)

// Valid is whether e is one of SignInStoreCasesSystem's values.
func (e SignInStoreCasesSystem) Valid() bool {
	switch e {
	case SignInStoreCasesSystemMacos, SignInStoreCasesSystemWindows, SignInStoreCasesSystemOther:
		return true
	}
	return false
}

// SignInStoreCasesCasesItem is cases_item of SignInStoreCases's model.
type SignInStoreCasesCasesItem struct {
	Why          string                 `json:"why"`
	Os           SignInStoreCasesSystem `json:"os"`
	Home         *string                `json:"home"`
	XdgStateHome *string                `json:"xdgStateHome"`
	LocalAppData *string                `json:"localAppData,omitempty"`
	Dir          *string                `json:"dir"`
}

// SignInStoreCasesKept is kept of SignInStoreCases's model.
type SignInStoreCasesKept struct {
	Token        string `json:"token"`
	RefreshToken string `json:"refreshToken"`
}

// SignInStoreCasesWhen is when_ of SignInStoreCases's model.
type SignInStoreCasesWhen string

// The values of SignInStoreCasesWhen.
const (
	SignInStoreCasesWhenBefore SignInStoreCasesWhen = "before"
	SignInStoreCasesWhenDuring SignInStoreCasesWhen = "during"
)

// Valid is whether e is one of SignInStoreCasesWhen's values.
func (e SignInStoreCasesWhen) Valid() bool {
	switch e {
	case SignInStoreCasesWhenBefore, SignInStoreCasesWhenDuring:
		return true
	}
	return false
}

// SignInStoreCasesDoes is does of SignInStoreCases's model.
type SignInStoreCasesDoes string

// The values of SignInStoreCasesDoes.
const (
	SignInStoreCasesDoesRenews   SignInStoreCasesDoes = "renews"
	SignInStoreCasesDoesSignsOut SignInStoreCasesDoes = "signs-out"
)

// Valid is whether e is one of SignInStoreCasesDoes's values.
func (e SignInStoreCasesDoes) Valid() bool {
	switch e {
	case SignInStoreCasesDoesRenews, SignInStoreCasesDoesSignsOut:
		return true
	}
	return false
}

// SignInStoreCasesMeanwhile is meanwhile of SignInStoreCases's model.
type SignInStoreCasesMeanwhile struct {
	When   SignInStoreCasesWhen  `json:"when"`
	Does   SignInStoreCasesDoes  `json:"does"`
	Theirs *SignInStoreCasesKept `json:"theirs,omitempty"`
}

// SignInStoreCasesIssues is issues of SignInStoreCases's model.
type SignInStoreCasesIssues struct {
	Token        string  `json:"token"`
	RefreshToken *string `json:"refreshToken,omitempty"`
}

// SignInStoreCasesRenewalsItem is renewals_item of SignInStoreCases's model.
type SignInStoreCasesRenewalsItem struct {
	Why       string                     `json:"why"`
	Kept      SignInStoreCasesKept       `json:"kept"`
	Holding   *string                    `json:"holding"`
	Meanwhile *SignInStoreCasesMeanwhile `json:"meanwhile"`
	Expired   []string                   `json:"expired"`
	Issues    SignInStoreCasesIssues     `json:"issues"`
	Spends    *string                    `json:"spends"`
	Leaves    *SignInStoreCasesKept      `json:"leaves"`
	Gives     *string                    `json:"gives"`
}

// SignInStoreCasesLayoutItem is layout_item of SignInStoreCases's model.
type SignInStoreCasesLayoutItem struct {
	Why     string  `json:"why"`
	Read    string  `json:"read"`
	Written *string `json:"written"`
}

// SignInStoreCases is the table, as its schema's model states it.
type SignInStoreCases struct {
	Comment  string                         `json:"$comment"`
	Cases    []SignInStoreCasesCasesItem    `json:"cases"`
	Renewals []SignInStoreCasesRenewalsItem `json:"renewals"`
	Layout   []SignInStoreCasesLayoutItem   `json:"layout"`
}

// SmelterReconcileCasesResourcesItem is resources_item of
// SmelterReconcileCases's model.
type SmelterReconcileCasesResourcesItem struct {
	Id                   string   `json:"id"`
	Checksum             *string  `json:"checksum,omitempty"`
	MediaType            *string  `json:"mediaType,omitempty"`
	AnchoredTextChecksum *string  `json:"anchoredTextChecksum,omitempty"`
	EntityTypes          []string `json:"entityTypes"`
}

// SmelterReconcileCasesDeclinedItem is declined_item of
// SmelterReconcileCases's model.
type SmelterReconcileCasesDeclinedItem struct {
	Id                   string  `json:"id"`
	Checksum             string  `json:"checksum"`
	MediaType            string  `json:"mediaType"`
	AnchoredTextChecksum *string `json:"anchoredTextChecksum,omitempty"`
}

// SmelterReconcileCasesAnnotationsItem is annotations_item of
// SmelterReconcileCases's model.
type SmelterReconcileCasesAnnotationsItem struct {
	Id          string   `json:"id"`
	EntityTypes []string `json:"entityTypes"`
}

// SmelterReconcileCasesIndex is index of SmelterReconcileCases's model.
type SmelterReconcileCasesIndex struct {
	Resources   []SmelterReconcileCasesResourcesItem   `json:"resources"`
	Declined    []SmelterReconcileCasesDeclinedItem    `json:"declined"`
	Annotations []SmelterReconcileCasesAnnotationsItem `json:"annotations"`
}

// SmelterReconcileCasesAnchoredText is anchored_text of
// SmelterReconcileCases's model.
type SmelterReconcileCasesAnchoredText struct {
	Checksum        string `json:"checksum"`
	ContentChecksum string `json:"contentChecksum"`
}

// SmelterReconcileCasesItemAnnotationsItem is item_annotations_item of
// SmelterReconcileCases's model.
type SmelterReconcileCasesItemAnnotationsItem struct {
	Id          string   `json:"id"`
	Quote       string   `json:"quote"`
	EntityTypes []string `json:"entityTypes"`
}

// SmelterReconcileCasesCatalogItem is catalog_item of SmelterReconcileCases's
// model.
type SmelterReconcileCasesCatalogItem struct {
	Id           string                                     `json:"id"`
	MediaType    *string                                    `json:"mediaType,omitempty"`
	Checksum     *string                                    `json:"checksum,omitempty"`
	AnchoredText *SmelterReconcileCasesAnchoredText         `json:"anchoredText,omitempty"`
	EntityTypes  []string                                   `json:"entityTypes"`
	Annotations  []SmelterReconcileCasesItemAnnotationsItem `json:"annotations"`
}

// SmelterReconcileCasesEmbed is embed of SmelterReconcileCases's model.
type SmelterReconcileCasesEmbed struct {
	Kind     string `json:"kind"`
	Resource string `json:"resource"`
}

// SmelterReconcileCasesRestamp is restamp of SmelterReconcileCases's model.
type SmelterReconcileCasesRestamp struct {
	Kind     string `json:"kind"`
	Resource string `json:"resource"`
}

// SmelterReconcileCasesPurge is purge of SmelterReconcileCases's model.
type SmelterReconcileCasesPurge struct {
	Kind     string `json:"kind"`
	Resource string `json:"resource"`
}

// SmelterReconcileCasesEmbedAnnotation is embed_annotation of
// SmelterReconcileCases's model.
type SmelterReconcileCasesEmbedAnnotation struct {
	Kind       string `json:"kind"`
	Annotation string `json:"annotation"`
	Resource   string `json:"resource"`
}

// SmelterReconcileCasesPurgeAnnotation is purge_annotation of
// SmelterReconcileCases's model.
type SmelterReconcileCasesPurgeAnnotation struct {
	Kind       string `json:"kind"`
	Annotation string `json:"annotation"`
}

// SmelterReconcileCasesRestampAnnotation is restamp_annotation of
// SmelterReconcileCases's model.
type SmelterReconcileCasesRestampAnnotation struct {
	Kind       string `json:"kind"`
	Annotation string `json:"annotation"`
	Resource   string `json:"resource"`
}

// SmelterReconcileCasesWorkItem is work_item of SmelterReconcileCases's
// model: one of its members, the field of the one it is set.
type SmelterReconcileCasesWorkItem struct {
	Embed             *SmelterReconcileCasesEmbed
	Restamp           *SmelterReconcileCasesRestamp
	Purge             *SmelterReconcileCasesPurge
	EmbedAnnotation   *SmelterReconcileCasesEmbedAnnotation
	PurgeAnnotation   *SmelterReconcileCasesPurgeAnnotation
	RestampAnnotation *SmelterReconcileCasesRestampAnnotation
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *SmelterReconcileCasesWorkItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"kind", "resource"}, stated: []string{"kind", "resource"}, fixed: map[string]string{"kind": "\"embed\""}, into: &v.Embed},
		{kind: kindObject, required: []string{"kind", "resource"}, stated: []string{"kind", "resource"}, fixed: map[string]string{"kind": "\"restamp\""}, into: &v.Restamp},
		{kind: kindObject, required: []string{"kind", "resource"}, stated: []string{"kind", "resource"}, fixed: map[string]string{"kind": "\"purge\""}, into: &v.Purge},
		{kind: kindObject, required: []string{"kind", "annotation", "resource"}, stated: []string{"kind", "annotation", "resource"}, fixed: map[string]string{"kind": "\"embed-annotation\""}, into: &v.EmbedAnnotation},
		{kind: kindObject, required: []string{"kind", "annotation"}, stated: []string{"kind", "annotation"}, fixed: map[string]string{"kind": "\"purge-annotation\""}, into: &v.PurgeAnnotation},
		{kind: kindObject, required: []string{"kind", "annotation", "resource"}, stated: []string{"kind", "annotation", "resource"}, fixed: map[string]string{"kind": "\"restamp-annotation\""}, into: &v.RestampAnnotation},
	})
}

// SmelterReconcileCasesCasesItem is cases_item of SmelterReconcileCases's
// model.
type SmelterReconcileCasesCasesItem struct {
	Why     string                             `json:"why"`
	Index   SmelterReconcileCasesIndex         `json:"index"`
	Catalog []SmelterReconcileCasesCatalogItem `json:"catalog"`
	Work    []SmelterReconcileCasesWorkItem    `json:"work"`
}

// SmelterReconcileCases is the table, as its schema's model states it.
type SmelterReconcileCases struct {
	Comment string                           `json:"$comment"`
	Cases   []SmelterReconcileCasesCasesItem `json:"cases"`
}

// StackCasesSchema is schema of StackCases's model.
type StackCasesSchema string

// The values of StackCasesSchema.
const (
	StackCasesSchemaInference          StackCasesSchema = "Inference"
	StackCasesSchemaIssuer             StackCasesSchema = "Issuer"
	StackCasesSchemaKnowledgeIndex     StackCasesSchema = "KnowledgeIndex"
	StackCasesSchemaProjectConfig      StackCasesSchema = "ProjectConfig"
	StackCasesSchemaStackKnowledgeBase StackCasesSchema = "StackKnowledgeBase"
	StackCasesSchemaVectorStore        StackCasesSchema = "VectorStore"
	StackCasesSchemaWorkerPool         StackCasesSchema = "WorkerPool"
)

// Valid is whether e is one of StackCasesSchema's values.
func (e StackCasesSchema) Valid() bool {
	switch e {
	case StackCasesSchemaInference, StackCasesSchemaIssuer, StackCasesSchemaKnowledgeIndex, StackCasesSchemaProjectConfig, StackCasesSchemaStackKnowledgeBase, StackCasesSchemaVectorStore, StackCasesSchemaWorkerPool:
		return true
	}
	return false
}

// StackCasesPatchAccepted is patch_accepted of StackCases's model.
type StackCasesPatchAccepted struct {
	Why     string           `json:"why"`
	Schema  StackCasesSchema `json:"schema"`
	Base    string           `json:"base"`
	Patch   json.RawMessage  `json:"patch"`
	Verdict string           `json:"verdict"`
}

// StackCasesReason is reason of StackCases's model.
type StackCasesReason string

// The values of StackCasesReason.
const (
	StackCasesReasonUnknownField    StackCasesReason = "unknown-field"
	StackCasesReasonMissingRequired StackCasesReason = "missing-required"
	StackCasesReasonWrongType       StackCasesReason = "wrong-type"
	StackCasesReasonNotAllowed      StackCasesReason = "not-allowed"
	StackCasesReasonExactlyOne      StackCasesReason = "exactly-one"
)

// Valid is whether e is one of StackCasesReason's values.
func (e StackCasesReason) Valid() bool {
	switch e {
	case StackCasesReasonUnknownField, StackCasesReasonMissingRequired, StackCasesReasonWrongType, StackCasesReasonNotAllowed, StackCasesReasonExactlyOne:
		return true
	}
	return false
}

// StackCasesPatchRefused is patch_refused of StackCases's model.
type StackCasesPatchRefused struct {
	Why     string           `json:"why"`
	Schema  StackCasesSchema `json:"schema"`
	Base    string           `json:"base"`
	Patch   json.RawMessage  `json:"patch"`
	Verdict string           `json:"verdict"`
	At      string           `json:"at"`
	Reason  StackCasesReason `json:"reason"`
}

// StackCasesDocumentAccepted is document_accepted of StackCases's model.
type StackCasesDocumentAccepted struct {
	Why      string           `json:"why"`
	Schema   StackCasesSchema `json:"schema"`
	Document string           `json:"document"`
	Verdict  string           `json:"verdict"`
}

// StackCasesDocumentRefused is document_refused of StackCases's model.
type StackCasesDocumentRefused struct {
	Why      string           `json:"why"`
	Schema   StackCasesSchema `json:"schema"`
	Document string           `json:"document"`
	Verdict  string           `json:"verdict"`
	At       string           `json:"at"`
	Reason   StackCasesReason `json:"reason"`
}

// StackCasesCasesItem is cases_item of StackCases's model: one of its
// members, the field of the one it is set.
type StackCasesCasesItem struct {
	PatchAccepted    *StackCasesPatchAccepted
	PatchRefused     *StackCasesPatchRefused
	DocumentAccepted *StackCasesDocumentAccepted
	DocumentRefused  *StackCasesDocumentRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *StackCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "schema", "base", "patch", "verdict"}, stated: []string{"why", "schema", "base", "patch", "verdict"}, fixed: map[string]string{"verdict": "\"accepted\""}, into: &v.PatchAccepted},
		{kind: kindObject, required: []string{"why", "schema", "base", "patch", "verdict", "at", "reason"}, stated: []string{"why", "schema", "base", "patch", "verdict", "at", "reason"}, fixed: map[string]string{"verdict": "\"refused\""}, into: &v.PatchRefused},
		{kind: kindObject, required: []string{"why", "schema", "document", "verdict"}, stated: []string{"why", "schema", "document", "verdict"}, fixed: map[string]string{"verdict": "\"accepted\""}, into: &v.DocumentAccepted},
		{kind: kindObject, required: []string{"why", "schema", "document", "verdict", "at", "reason"}, stated: []string{"why", "schema", "document", "verdict", "at", "reason"}, fixed: map[string]string{"verdict": "\"refused\""}, into: &v.DocumentRefused},
	})
}

// StackCases is the table, as its schema's model states it.
type StackCases struct {
	Comment string                `json:"$comment"`
	Cases   []StackCasesCasesItem `json:"cases"`
}

// StewardIdCasesCasesItem is cases_item of StewardIdCases's model.
type StewardIdCasesCasesItem struct {
	Why        string `json:"why"`
	Rule       string `json:"rule"`
	ResourceId string `json:"resourceId"`
	Checksum   string `json:"checksum"`
	Number     int    `json:"number"`
	Id         string `json:"id"`
}

// StewardIdCases is the table, as its schema's model states it.
type StewardIdCases struct {
	Comment string                    `json:"$comment"`
	Cases   []StewardIdCasesCasesItem `json:"cases"`
}

// StewardLookCasesResource is resource of StewardLookCases's model.
type StewardLookCasesResource struct {
	TextSource string `json:"textSource"`
	Archived   bool   `json:"archived"`
	Text       bool   `json:"text"`
}

// StewardLookCasesStatus is status of StewardLookCases's model.
type StewardLookCasesStatus string

// The values of StewardLookCasesStatus.
const (
	StewardLookCasesStatusPending   StewardLookCasesStatus = "pending"
	StewardLookCasesStatusRunning   StewardLookCasesStatus = "running"
	StewardLookCasesStatusComplete  StewardLookCasesStatus = "complete"
	StewardLookCasesStatusFailed    StewardLookCasesStatus = "failed"
	StewardLookCasesStatusCancelled StewardLookCasesStatus = "cancelled"
)

// Valid is whether e is one of StewardLookCasesStatus's values.
func (e StewardLookCasesStatus) Valid() bool {
	switch e {
	case StewardLookCasesStatusPending, StewardLookCasesStatusRunning, StewardLookCasesStatusComplete, StewardLookCasesStatusFailed, StewardLookCasesStatusCancelled:
		return true
	}
	return false
}

// StewardLookCasesFailureClass is failure_class of StewardLookCases's model.
type StewardLookCasesFailureClass string

// The values of StewardLookCasesFailureClass.
const (
	StewardLookCasesFailureClassTransient     StewardLookCasesFailureClass = "transient"
	StewardLookCasesFailureClassDeterministic StewardLookCasesFailureClass = "deterministic"
	StewardLookCasesFailureClassWithheld      StewardLookCasesFailureClass = "withheld"
)

// Valid is whether e is one of StewardLookCasesFailureClass's values.
func (e StewardLookCasesFailureClass) Valid() bool {
	switch e {
	case StewardLookCasesFailureClassTransient, StewardLookCasesFailureClassDeterministic, StewardLookCasesFailureClassWithheld:
		return true
	}
	return false
}

// StewardLookCasesAbout is about of StewardLookCases's model.
type StewardLookCasesAbout string

// The values of StewardLookCasesAbout.
const (
	StewardLookCasesAboutThese  StewardLookCasesAbout = "these"
	StewardLookCasesAboutOthers StewardLookCasesAbout = "others"
)

// Valid is whether e is one of StewardLookCasesAbout's values.
func (e StewardLookCasesAbout) Valid() bool {
	switch e {
	case StewardLookCasesAboutThese, StewardLookCasesAboutOthers:
		return true
	}
	return false
}

// StewardLookCasesQueueItem is queue_item of StewardLookCases's model.
type StewardLookCasesQueueItem struct {
	Job          string                        `json:"job"`
	Status       StewardLookCasesStatus        `json:"status"`
	ByName       *bool                         `json:"byName,omitempty"`
	ByHand       *bool                         `json:"byHand,omitempty"`
	StopAsked    *bool                         `json:"stopAsked,omitempty"`
	CompletedAt  *string                       `json:"completedAt,omitempty"`
	FailureClass *StewardLookCasesFailureClass `json:"failureClass,omitempty"`
	About        *StewardLookCasesAbout        `json:"about,omitempty"`
}

// StewardLookCasesEvent is event of StewardLookCases's model.
type StewardLookCasesEvent string

// The values of StewardLookCasesEvent.
const (
	StewardLookCasesEventJobAssigned  StewardLookCasesEvent = "job:assigned"
	StewardLookCasesEventJobReleased  StewardLookCasesEvent = "job:released"
	StewardLookCasesEventJobCompleted StewardLookCasesEvent = "job:completed"
	StewardLookCasesEventJobFailed    StewardLookCasesEvent = "job:failed"
	StewardLookCasesEventJobCancelled StewardLookCasesEvent = "job:cancelled"
)

// Valid is whether e is one of StewardLookCasesEvent's values.
func (e StewardLookCasesEvent) Valid() bool {
	switch e {
	case StewardLookCasesEventJobAssigned, StewardLookCasesEventJobReleased, StewardLookCasesEventJobCompleted, StewardLookCasesEventJobFailed, StewardLookCasesEventJobCancelled:
		return true
	}
	return false
}

// StewardLookCasesLogItem is log_item of StewardLookCases's model.
type StewardLookCasesLogItem struct {
	Job          string                        `json:"job"`
	Event        StewardLookCasesEvent         `json:"event"`
	At           string                        `json:"at"`
	FailureClass *StewardLookCasesFailureClass `json:"failureClass,omitempty"`
	WillRetry    *bool                         `json:"willRetry,omitempty"`
	About        *StewardLookCasesAbout        `json:"about,omitempty"`
}

// StewardLookCasesNothing is nothing of StewardLookCases's model.
type StewardLookCasesNothing struct {
	Nothing bool `json:"nothing"`
}

// StewardLookCasesWaits is waits of StewardLookCases's model.
type StewardLookCasesWaits struct {
	Waits string `json:"waits"`
}

// StewardLookCasesAsks is asks of StewardLookCases's model.
type StewardLookCasesAsks struct {
	Asks string `json:"asks"`
}

// StewardLookCasesLater is later of StewardLookCases's model.
type StewardLookCasesLater struct {
	Later string `json:"later"`
}

// StewardLookCasesGivesUp is gives_up of StewardLookCases's model.
type StewardLookCasesGivesUp struct {
	GivesUp string `json:"givesUp"`
}

// StewardLookCasesDoes is does of StewardLookCases's model: one of its
// members, the field of the one it is set.
type StewardLookCasesDoes struct {
	Nothing *StewardLookCasesNothing
	Waits   *StewardLookCasesWaits
	Asks    *StewardLookCasesAsks
	Later   *StewardLookCasesLater
	GivesUp *StewardLookCasesGivesUp
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *StewardLookCasesDoes) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"nothing"}, stated: []string{"nothing"}, fixed: map[string]string{"nothing": "true"}, into: &v.Nothing},
		{kind: kindObject, required: []string{"waits"}, stated: []string{"waits"}, into: &v.Waits},
		{kind: kindObject, required: []string{"asks"}, stated: []string{"asks"}, into: &v.Asks},
		{kind: kindObject, required: []string{"later"}, stated: []string{"later"}, into: &v.Later},
		{kind: kindObject, required: []string{"givesUp"}, stated: []string{"givesUp"}, into: &v.GivesUp},
	})
}

// StewardLookCasesCasesItem is cases_item of StewardLookCases's model.
type StewardLookCasesCasesItem struct {
	Why      string                      `json:"why"`
	Rule     string                      `json:"rule"`
	Resource *StewardLookCasesResource   `json:"resource,omitempty"`
	Queue    []StewardLookCasesQueueItem `json:"queue"`
	Log      []StewardLookCasesLogItem   `json:"log"`
	Does     StewardLookCasesDoes        `json:"does"`
}

// StewardLookCases is the table, as its schema's model states it.
type StewardLookCases struct {
	Comment string                      `json:"$comment"`
	Now     string                      `json:"now"`
	Cases   []StewardLookCasesCasesItem `json:"cases"`
}

// StewardPauseCasesStatus is status of StewardPauseCases's model.
type StewardPauseCasesStatus string

// The values of StewardPauseCasesStatus.
const (
	StewardPauseCasesStatusPending   StewardPauseCasesStatus = "pending"
	StewardPauseCasesStatusRunning   StewardPauseCasesStatus = "running"
	StewardPauseCasesStatusComplete  StewardPauseCasesStatus = "complete"
	StewardPauseCasesStatusFailed    StewardPauseCasesStatus = "failed"
	StewardPauseCasesStatusCancelled StewardPauseCasesStatus = "cancelled"
)

// Valid is whether e is one of StewardPauseCasesStatus's values.
func (e StewardPauseCasesStatus) Valid() bool {
	switch e {
	case StewardPauseCasesStatusPending, StewardPauseCasesStatusRunning, StewardPauseCasesStatusComplete, StewardPauseCasesStatusFailed, StewardPauseCasesStatusCancelled:
		return true
	}
	return false
}

// StewardPauseCasesFailureClass is failure_class of StewardPauseCases's
// model.
type StewardPauseCasesFailureClass string

// The values of StewardPauseCasesFailureClass.
const (
	StewardPauseCasesFailureClassTransient     StewardPauseCasesFailureClass = "transient"
	StewardPauseCasesFailureClassDeterministic StewardPauseCasesFailureClass = "deterministic"
	StewardPauseCasesFailureClassWithheld      StewardPauseCasesFailureClass = "withheld"
)

// Valid is whether e is one of StewardPauseCasesFailureClass's values.
func (e StewardPauseCasesFailureClass) Valid() bool {
	switch e {
	case StewardPauseCasesFailureClassTransient, StewardPauseCasesFailureClassDeterministic, StewardPauseCasesFailureClassWithheld:
		return true
	}
	return false
}

// StewardPauseCasesQueueItem is queue_item of StewardPauseCases's model.
type StewardPauseCasesQueueItem struct {
	Rule         *string                        `json:"rule,omitempty"`
	Status       StewardPauseCasesStatus        `json:"status"`
	StopAsked    *bool                          `json:"stopAsked,omitempty"`
	CompletedAt  *string                        `json:"completedAt,omitempty"`
	FailureClass *StewardPauseCasesFailureClass `json:"failureClass,omitempty"`
}

// StewardPauseCasesAsksFor is asks_for of StewardPauseCases's model.
type StewardPauseCasesAsksFor string

// The values of StewardPauseCasesAsksFor.
const (
	StewardPauseCasesAsksForEverything StewardPauseCasesAsksFor = "everything"
	StewardPauseCasesAsksForOne        StewardPauseCasesAsksFor = "one"
	StewardPauseCasesAsksForNothing    StewardPauseCasesAsksFor = "nothing"
)

// Valid is whether e is one of StewardPauseCasesAsksFor's values.
func (e StewardPauseCasesAsksFor) Valid() bool {
	switch e {
	case StewardPauseCasesAsksForEverything, StewardPauseCasesAsksForOne, StewardPauseCasesAsksForNothing:
		return true
	}
	return false
}

// StewardPauseCasesRulesItem is rules_item of StewardPauseCases's model.
type StewardPauseCasesRulesItem struct {
	Rule    string                   `json:"rule"`
	AsksFor StewardPauseCasesAsksFor `json:"asksFor"`
}

// StewardPauseCasesCasesItem is cases_item of StewardPauseCases's model.
type StewardPauseCasesCasesItem struct {
	Why   string                       `json:"why"`
	Queue []StewardPauseCasesQueueItem `json:"queue"`
	Rules []StewardPauseCasesRulesItem `json:"rules"`
}

// StewardPauseCases is the table, as its schema's model states it.
type StewardPauseCases struct {
	Comment string                       `json:"$comment"`
	Cases   []StewardPauseCasesCasesItem `json:"cases"`
}

// StewardRuleCasesStewardRulePart is steward_rule_part of StewardRuleCases's
// model.
type StewardRuleCasesStewardRulePart struct {
	Not  *bool    `json:"not,omitempty"`
	Word string   `json:"word"`
	Of   []string `json:"of"`
}

// StewardRuleCasesStewardRulesWaysItem is steward_rules_ways_item of
// StewardRuleCases's model.
type StewardRuleCasesStewardRulesWaysItem struct {
	Name  string                            `json:"name"`
	Where []StewardRuleCasesStewardRulePart `json:"where"`
}

// StewardRuleCasesStewardRulesDefinitionsItem is
// steward_rules_definitions_item of StewardRuleCases's model.
type StewardRuleCasesStewardRulesDefinitionsItem struct {
	Word string                                 `json:"word"`
	Of   []string                               `json:"of"`
	Ways []StewardRuleCasesStewardRulesWaysItem `json:"ways"`
}

// StewardRuleCasesStewardRulesHolds is steward_rules_holds of
// StewardRuleCases's model.
type StewardRuleCasesStewardRulesHolds struct {
	Word string   `json:"word"`
	Of   []string `json:"of"`
}

// StewardRuleCasesJobType is job_type of StewardRuleCases's model.
type StewardRuleCasesJobType string

// The values of StewardRuleCasesJobType.
const (
	StewardRuleCasesJobTypeMark  StewardRuleCasesJobType = "mark"
	StewardRuleCasesJobTypeYield StewardRuleCasesJobType = "yield"
)

// Valid is whether e is one of StewardRuleCasesJobType's values.
func (e StewardRuleCasesJobType) Valid() bool {
	switch e {
	case StewardRuleCasesJobTypeMark, StewardRuleCasesJobTypeYield:
		return true
	}
	return false
}

// StewardRuleCasesJobYield is job_yield of StewardRuleCases's model.
type StewardRuleCasesJobYield string

// The values of StewardRuleCasesJobYield.
const (
	StewardRuleCasesJobYieldResource     StewardRuleCasesJobYield = "resource"
	StewardRuleCasesJobYieldAnchoredText StewardRuleCasesJobYield = "anchored-text"
)

// Valid is whether e is one of StewardRuleCasesJobYield's values.
func (e StewardRuleCasesJobYield) Valid() bool {
	switch e {
	case StewardRuleCasesJobYieldResource, StewardRuleCasesJobYieldAnchoredText:
		return true
	}
	return false
}

// StewardRuleCasesStewardRulesMake is steward_rules_make of
// StewardRuleCases's model.
type StewardRuleCasesStewardRulesMake struct {
	JobType StewardRuleCasesJobType   `json:"jobType"`
	Yields  *StewardRuleCasesJobYield `json:"yields,omitempty"`
	Of      []string                  `json:"of"`
}

// StewardRuleCasesStewardRulesFor is steward_rules_for of StewardRuleCases's
// model.
type StewardRuleCasesStewardRulesFor struct {
	Word string   `json:"word"`
	Of   []string `json:"of"`
}

// StewardRuleCasesStewardRulesRetry is steward_rules_retry of
// StewardRuleCases's model.
type StewardRuleCasesStewardRulesRetry struct {
	Count   int `json:"count"`
	EveryMs int `json:"everyMs"`
}

// StewardRuleCasesStewardRulesRulesItem is steward_rules_rules_item of
// StewardRuleCases's model.
type StewardRuleCasesStewardRulesRulesItem struct {
	Name  string                            `json:"name"`
	Where []StewardRuleCasesStewardRulePart `json:"where"`
	Holds StewardRuleCasesStewardRulesHolds `json:"holds"`
	Make  StewardRuleCasesStewardRulesMake  `json:"make"`
	For   StewardRuleCasesStewardRulesFor   `json:"for"`
	Retry StewardRuleCasesStewardRulesRetry `json:"retry"`
}

// StewardRuleCasesDisplay is display of StewardRuleCases's model.
type StewardRuleCasesDisplay struct {
	MediaType string `json:"mediaType"`
	Checksum  string `json:"checksum"`
}

// StewardRuleCasesRecordItem is record_item of StewardRuleCases's model.
type StewardRuleCasesRecordItem struct {
	ResourceId string                   `json:"resourceId"`
	Archived   bool                     `json:"archived"`
	Creator    string                   `json:"creator"`
	Display    *StewardRuleCasesDisplay `json:"display,omitempty"`
	Texts      []string                 `json:"texts"`
}

// StewardRuleCasesLacksItem is lacks_item of StewardRuleCases's model.
type StewardRuleCasesLacksItem struct {
	Rule            string          `json:"rule"`
	Requester       string          `json:"requester"`
	ContentChecksum string          `json:"contentChecksum"`
	Job             json.RawMessage `json:"job"`
}

// StewardRuleCasesCasesItem is cases_item of StewardRuleCases's model.
type StewardRuleCasesCasesItem struct {
	Why    string                       `json:"why"`
	Record []StewardRuleCasesRecordItem `json:"record"`
	Lacks  []StewardRuleCasesLacksItem  `json:"lacks"`
}

// StewardRuleCases is the table, as its schema's model states it.
type StewardRuleCases struct {
	Comment     string                                        `json:"$comment"`
	Definitions []StewardRuleCasesStewardRulesDefinitionsItem `json:"definitions"`
	Rules       []StewardRuleCasesStewardRulesRulesItem       `json:"rules"`
	Cases       []StewardRuleCasesCasesItem                   `json:"cases"`
}

// TextAnchoredTextCasesTaken is taken of TextAnchoredTextCases's model.
type TextAnchoredTextCasesTaken struct {
	Why      string          `json:"why"`
	Resource json.RawMessage `json:"resource"`
	Taken    string          `json:"taken"`
}

// TextAnchoredTextCasesAbsentAbsent is absent_absent of
// TextAnchoredTextCases's model.
type TextAnchoredTextCasesAbsentAbsent string

// The values of TextAnchoredTextCasesAbsentAbsent.
const (
	TextAnchoredTextCasesAbsentAbsentNotYet TextAnchoredTextCasesAbsentAbsent = "not-yet"
	TextAnchoredTextCasesAbsentAbsentNoMap  TextAnchoredTextCasesAbsentAbsent = "no-map"
)

// Valid is whether e is one of TextAnchoredTextCasesAbsentAbsent's values.
func (e TextAnchoredTextCasesAbsentAbsent) Valid() bool {
	switch e {
	case TextAnchoredTextCasesAbsentAbsentNotYet, TextAnchoredTextCasesAbsentAbsentNoMap:
		return true
	}
	return false
}

// TextAnchoredTextCasesAbsent is absent of TextAnchoredTextCases's model.
type TextAnchoredTextCasesAbsent struct {
	Why      string                            `json:"why"`
	Resource json.RawMessage                   `json:"resource"`
	Absent   TextAnchoredTextCasesAbsentAbsent `json:"absent"`
}

// TextAnchoredTextCasesCasesItem is cases_item of TextAnchoredTextCases's
// model: one of its members, the field of the one it is set.
type TextAnchoredTextCasesCasesItem struct {
	Taken  *TextAnchoredTextCasesTaken
	Absent *TextAnchoredTextCasesAbsent
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *TextAnchoredTextCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "resource", "taken"}, stated: []string{"why", "resource", "taken"}, into: &v.Taken},
		{kind: kindObject, required: []string{"why", "resource", "absent"}, stated: []string{"why", "resource", "absent"}, into: &v.Absent},
	})
}

// TextAnchoredTextCases is the table, as its schema's model states it.
type TextAnchoredTextCases struct {
	Comment string                           `json:"$comment"`
	Cases   []TextAnchoredTextCasesCasesItem `json:"cases"`
}

// TextChunkCasesSmelterChunking is smelter_chunking of TextChunkCases's
// model.
type TextChunkCasesSmelterChunking struct {
	ChunkSize int `json:"chunkSize"`
	Overlap   int `json:"overlap"`
}

// TextChunkCasesCutsItem is cuts_item of TextChunkCases's model.
type TextChunkCasesCutsItem struct {
	At    int    `json:"at"`
	Piece string `json:"piece"`
	Next  int    `json:"next"`
}

// TextChunkCasesCasesItem is cases_item of TextChunkCases's model.
type TextChunkCasesCasesItem struct {
	Why             string                        `json:"why"`
	Text            string                        `json:"text"`
	EstimatedTokens int                           `json:"estimatedTokens"`
	Chunking        TextChunkCasesSmelterChunking `json:"chunking"`
	Chunks          []string                      `json:"chunks"`
	Cuts            []TextChunkCasesCutsItem      `json:"cuts"`
}

// TextChunkCasesChunking is chunking of TextChunkCases's model.
type TextChunkCasesChunking struct {
	ChunkSize int `json:"chunkSize"`
	Overlap   int `json:"overlap"`
}

// TextChunkCasesRefusedItem is refused_item of TextChunkCases's model.
type TextChunkCasesRefusedItem struct {
	Why      string                 `json:"why"`
	Chunking TextChunkCasesChunking `json:"chunking"`
}

// TextChunkCases is the table, as its schema's model states it.
type TextChunkCases struct {
	Comment  string                        `json:"$comment"`
	Defaults TextChunkCasesSmelterChunking `json:"defaults"`
	Cases    []TextChunkCasesCasesItem     `json:"cases"`
	Refused  []TextChunkCasesRefusedItem   `json:"refused"`
}

// TextDecodeCasesText is text of TextDecodeCases's model.
type TextDecodeCasesText struct {
	Why         string `json:"why"`
	ContentType string `json:"contentType"`
	Bytes       string `json:"bytes"`
	Text        string `json:"text"`
}

// TextDecodeCasesRefused is refused of TextDecodeCases's model.
type TextDecodeCasesRefused struct {
	Why         string `json:"why"`
	ContentType string `json:"contentType"`
	Bytes       string `json:"bytes"`
	Refused     string `json:"refused"`
}

// TextDecodeCasesCasesItem is cases_item of TextDecodeCases's model: one of
// its members, the field of the one it is set.
type TextDecodeCasesCasesItem struct {
	Text    *TextDecodeCasesText
	Refused *TextDecodeCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *TextDecodeCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "contentType", "bytes", "text"}, stated: []string{"why", "contentType", "bytes", "text"}, into: &v.Text},
		{kind: kindObject, required: []string{"why", "contentType", "bytes", "refused"}, stated: []string{"why", "contentType", "bytes", "refused"}, into: &v.Refused},
	})
}

// TextDecodeCases is the table, as its schema's model states it.
type TextDecodeCases struct {
	Comment string                     `json:"$comment"`
	Cases   []TextDecodeCasesCasesItem `json:"cases"`
}

// TextEncodingCasesEveryByte is every_byte of TextEncodingCases's model.
type TextEncodingCasesEveryByte struct {
	Encoding  string   `json:"encoding"`
	Labels    []string `json:"labels"`
	EveryByte string   `json:"everyByte"`
}

// TextEncodingCasesBytes is bytes of TextEncodingCases's model.
type TextEncodingCasesBytes struct {
	Encoding string   `json:"encoding"`
	Labels   []string `json:"labels"`
	Bytes    string   `json:"bytes"`
	Text     string   `json:"text"`
}

// TextEncodingCasesRefused is refused of TextEncodingCases's model.
type TextEncodingCasesRefused struct {
	Encoding string   `json:"encoding"`
	Labels   []string `json:"labels"`
	Refused  bool     `json:"refused"`
}

// TextEncodingCasesCasesItem is cases_item of TextEncodingCases's model: one
// of its members, the field of the one it is set.
type TextEncodingCasesCasesItem struct {
	EveryByte *TextEncodingCasesEveryByte
	Bytes     *TextEncodingCasesBytes
	Refused   *TextEncodingCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *TextEncodingCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"encoding", "labels", "everyByte"}, stated: []string{"encoding", "labels", "everyByte"}, into: &v.EveryByte},
		{kind: kindObject, required: []string{"encoding", "labels", "bytes", "text"}, stated: []string{"encoding", "labels", "bytes", "text"}, into: &v.Bytes},
		{kind: kindObject, required: []string{"encoding", "labels", "refused"}, stated: []string{"encoding", "labels", "refused"}, fixed: map[string]string{"refused": "true"}, into: &v.Refused},
	})
}

// TextEncodingCases is the table, as its schema's model states it.
type TextEncodingCases struct {
	Comment string                       `json:"$comment"`
	Cases   []TextEncodingCasesCasesItem `json:"cases"`
}

// TextOffsetCasesSpansItem is spans_item of TextOffsetCases's model.
type TextOffsetCasesSpansItem struct {
	Exact      string `json:"exact"`
	Occurrence int    `json:"occurrence"`
	Start      int    `json:"start"`
	End        int    `json:"end"`
}

// TextOffsetCasesCasesItem is cases_item of TextOffsetCases's model.
type TextOffsetCasesCasesItem struct {
	Why        string                     `json:"why"`
	Text       string                     `json:"text"`
	CodePoints int                        `json:"codePoints"`
	Spans      []TextOffsetCasesSpansItem `json:"spans"`
}

// TextOffsetCases is the table, as its schema's model states it.
type TextOffsetCases struct {
	Comment string                     `json:"$comment"`
	Cases   []TextOffsetCasesCasesItem `json:"cases"`
}

// TextUnpackCasesUnpacked is unpacked of TextUnpackCases's model.
type TextUnpackCasesUnpacked struct {
	Why      string          `json:"why"`
	Packed   string          `json:"packed"`
	Unpacked json.RawMessage `json:"unpacked"`
}

// TextUnpackCasesRefused is refused of TextUnpackCases's model.
type TextUnpackCasesRefused struct {
	Why     string `json:"why"`
	Packed  string `json:"packed"`
	Refused bool   `json:"refused"`
}

// TextUnpackCasesCasesItem is cases_item of TextUnpackCases's model: one of
// its members, the field of the one it is set.
type TextUnpackCasesCasesItem struct {
	Unpacked *TextUnpackCasesUnpacked
	Refused  *TextUnpackCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *TextUnpackCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "packed", "unpacked"}, stated: []string{"why", "packed", "unpacked"}, into: &v.Unpacked},
		{kind: kindObject, required: []string{"why", "packed", "refused"}, stated: []string{"why", "packed", "refused"}, fixed: map[string]string{"refused": "true"}, into: &v.Refused},
	})
}

// TextUnpackCases is the table, as its schema's model states it.
type TextUnpackCases struct {
	Comment string                     `json:"$comment"`
	Cases   []TextUnpackCasesCasesItem `json:"cases"`
}

// VectorsPayloadCasesResources is resources of VectorsPayloadCases's model.
type VectorsPayloadCasesResources struct {
	Distance string            `json:"distance"`
	Indexes  map[string]string `json:"indexes"`
}

// VectorsPayloadCasesDeclined is declined of VectorsPayloadCases's model.
type VectorsPayloadCasesDeclined struct {
	Distance string            `json:"distance"`
	Size     int               `json:"size"`
	Indexes  map[string]string `json:"indexes"`
}

// VectorsPayloadCasesCollections is collections of VectorsPayloadCases's
// model.
type VectorsPayloadCasesCollections struct {
	Resources   VectorsPayloadCasesResources `json:"resources"`
	Annotations VectorsPayloadCasesResources `json:"annotations"`
	Declined    VectorsPayloadCasesDeclined  `json:"declined"`
}

// VectorsPayloadCasesChunksItem is chunks_item of VectorsPayloadCases's
// model.
type VectorsPayloadCasesChunksItem struct {
	Index     int       `json:"index"`
	Text      string    `json:"text"`
	Embedding []float64 `json:"embedding"`
}

// VectorsPayloadCasesPayload is payload of VectorsPayloadCases's model.
type VectorsPayloadCasesPayload struct {
	ResourceId           string   `json:"resourceId"`
	ChunkIndex           int      `json:"chunkIndex"`
	Text                 string   `json:"text"`
	ContentChecksum      string   `json:"contentChecksum"`
	AnchoredTextChecksum *string  `json:"anchoredTextChecksum,omitempty"`
	MediaType            string   `json:"mediaType"`
	EntityTypes          []string `json:"entityTypes"`
	MachineRead          *bool    `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesResult is result of VectorsPayloadCases's model.
type VectorsPayloadCasesResult struct {
	Score       float64  `json:"score"`
	ResourceId  string   `json:"resourceId"`
	Text        string   `json:"text"`
	EntityTypes []string `json:"entityTypes"`
	MachineRead *bool    `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesPointsItem is points_item of VectorsPayloadCases's
// model.
type VectorsPayloadCasesPointsItem struct {
	QdrantId string                     `json:"qdrantId"`
	Payload  VectorsPayloadCasesPayload `json:"payload"`
	Result   VectorsPayloadCasesResult  `json:"result"`
}

// VectorsPayloadCasesStamp is stamp_ of VectorsPayloadCases's model.
type VectorsPayloadCasesStamp struct {
	ContentChecksum      string   `json:"contentChecksum"`
	AnchoredTextChecksum *string  `json:"anchoredTextChecksum,omitempty"`
	MediaType            string   `json:"mediaType"`
	EntityTypes          []string `json:"entityTypes"`
	MachineRead          *bool    `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesResourceStoredResourceStored is
// resource_stored_resource_stored of VectorsPayloadCases's model.
type VectorsPayloadCasesResourceStoredResourceStored struct {
	ResourceId           string                          `json:"resourceId"`
	Chunks               []VectorsPayloadCasesChunksItem `json:"chunks"`
	ContentChecksum      string                          `json:"contentChecksum"`
	AnchoredTextChecksum *string                         `json:"anchoredTextChecksum,omitempty"`
	MediaType            string                          `json:"mediaType"`
	EntityTypes          []string                        `json:"entityTypes"`
	MachineRead          *bool                           `json:"machineRead,omitempty"`
	Points               []VectorsPayloadCasesPointsItem `json:"points"`
	Stamp                VectorsPayloadCasesStamp        `json:"stamp"`
}

// VectorsPayloadCasesResourceStored is resource_stored of
// VectorsPayloadCases's model.
type VectorsPayloadCasesResourceStored struct {
	Why            string                                          `json:"why"`
	ResourceStored VectorsPayloadCasesResourceStoredResourceStored `json:"resourceStored"`
}

// VectorsPayloadCasesMotivation is motivation of VectorsPayloadCases's model.
type VectorsPayloadCasesMotivation string

// The values of VectorsPayloadCasesMotivation.
const (
	VectorsPayloadCasesMotivationAssessing    VectorsPayloadCasesMotivation = "assessing"
	VectorsPayloadCasesMotivationCommenting   VectorsPayloadCasesMotivation = "commenting"
	VectorsPayloadCasesMotivationHighlighting VectorsPayloadCasesMotivation = "highlighting"
	VectorsPayloadCasesMotivationLinking      VectorsPayloadCasesMotivation = "linking"
	VectorsPayloadCasesMotivationTagging      VectorsPayloadCasesMotivation = "tagging"
)

// Valid is whether e is one of VectorsPayloadCasesMotivation's values.
func (e VectorsPayloadCasesMotivation) Valid() bool {
	switch e {
	case VectorsPayloadCasesMotivationAssessing, VectorsPayloadCasesMotivationCommenting, VectorsPayloadCasesMotivationHighlighting, VectorsPayloadCasesMotivationLinking, VectorsPayloadCasesMotivationTagging:
		return true
	}
	return false
}

// VectorsPayloadCasesPointPayload is point_payload of VectorsPayloadCases's
// model.
type VectorsPayloadCasesPointPayload struct {
	AnnotationId string                        `json:"annotationId"`
	ResourceId   string                        `json:"resourceId"`
	Motivation   VectorsPayloadCasesMotivation `json:"motivation"`
	EntityTypes  []string                      `json:"entityTypes"`
	Text         string                        `json:"text"`
	MachineRead  *bool                         `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesPointResult is point_result of VectorsPayloadCases's
// model.
type VectorsPayloadCasesPointResult struct {
	Score        float64  `json:"score"`
	ResourceId   string   `json:"resourceId"`
	AnnotationId string   `json:"annotationId"`
	Text         string   `json:"text"`
	EntityTypes  []string `json:"entityTypes"`
	MachineRead  *bool    `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesPoint is point of VectorsPayloadCases's model.
type VectorsPayloadCasesPoint struct {
	QdrantId string                          `json:"qdrantId"`
	Payload  VectorsPayloadCasesPointPayload `json:"payload"`
	Result   VectorsPayloadCasesPointResult  `json:"result"`
}

// VectorsPayloadCasesAnnotationStoredAnnotationStored is
// annotation_stored_annotation_stored of VectorsPayloadCases's model.
type VectorsPayloadCasesAnnotationStoredAnnotationStored struct {
	AnnotationId string                        `json:"annotationId"`
	ResourceId   string                        `json:"resourceId"`
	Motivation   VectorsPayloadCasesMotivation `json:"motivation"`
	EntityTypes  []string                      `json:"entityTypes"`
	Text         string                        `json:"text"`
	Embedding    []float64                     `json:"embedding"`
	MachineRead  *bool                         `json:"machineRead,omitempty"`
	Point        VectorsPayloadCasesPoint      `json:"point"`
}

// VectorsPayloadCasesAnnotationStored is annotation_stored of
// VectorsPayloadCases's model.
type VectorsPayloadCasesAnnotationStored struct {
	Why              string                                              `json:"why"`
	AnnotationStored VectorsPayloadCasesAnnotationStoredAnnotationStored `json:"annotationStored"`
}

// VectorsPayloadCasesDeclineStoredPointPayload is
// decline_stored_point_payload of VectorsPayloadCases's model.
type VectorsPayloadCasesDeclineStoredPointPayload struct {
	ResourceId           string  `json:"resourceId"`
	ContentChecksum      string  `json:"contentChecksum"`
	AnchoredTextChecksum *string `json:"anchoredTextChecksum,omitempty"`
	MediaType            string  `json:"mediaType"`
	Reason               string  `json:"reason"`
}

// VectorsPayloadCasesDeclineStoredPoint is decline_stored_point of
// VectorsPayloadCases's model.
type VectorsPayloadCasesDeclineStoredPoint struct {
	QdrantId string                                       `json:"qdrantId"`
	Payload  VectorsPayloadCasesDeclineStoredPointPayload `json:"payload"`
}

// VectorsPayloadCasesDeclineStoredDeclineStored is
// decline_stored_decline_stored of VectorsPayloadCases's model.
type VectorsPayloadCasesDeclineStoredDeclineStored struct {
	ResourceId           string                                `json:"resourceId"`
	ContentChecksum      string                                `json:"contentChecksum"`
	AnchoredTextChecksum *string                               `json:"anchoredTextChecksum,omitempty"`
	MediaType            string                                `json:"mediaType"`
	Reason               string                                `json:"reason"`
	Point                VectorsPayloadCasesDeclineStoredPoint `json:"point"`
}

// VectorsPayloadCasesDeclineStored is decline_stored of VectorsPayloadCases's
// model.
type VectorsPayloadCasesDeclineStored struct {
	Why           string                                        `json:"why"`
	DeclineStored VectorsPayloadCasesDeclineStoredDeclineStored `json:"declineStored"`
}

// VectorsPayloadCasesStampReadPayload is stamp_read_payload of
// VectorsPayloadCases's model.
type VectorsPayloadCasesStampReadPayload struct {
	ResourceId           *string   `json:"resourceId,omitempty"`
	ChunkIndex           int       `json:"chunkIndex"`
	Text                 string    `json:"text"`
	ContentChecksum      *string   `json:"contentChecksum,omitempty"`
	AnchoredTextChecksum *string   `json:"anchoredTextChecksum,omitempty"`
	MediaType            *string   `json:"mediaType,omitempty"`
	EntityTypes          *[]string `json:"entityTypes,omitempty"`
	MachineRead          *bool     `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesStampReadStamp is stamp_read_stamp of
// VectorsPayloadCases's model.
type VectorsPayloadCasesStampReadStamp struct {
	ContentChecksum      *string  `json:"contentChecksum,omitempty"`
	AnchoredTextChecksum *string  `json:"anchoredTextChecksum,omitempty"`
	MediaType            *string  `json:"mediaType,omitempty"`
	EntityTypes          []string `json:"entityTypes"`
	MachineRead          *bool    `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesStampReadStampRead is stamp_read_stamp_read of
// VectorsPayloadCases's model.
type VectorsPayloadCasesStampReadStampRead struct {
	Payload VectorsPayloadCasesStampReadPayload `json:"payload"`
	Stamp   *VectorsPayloadCasesStampReadStamp  `json:"stamp,omitempty"`
}

// VectorsPayloadCasesStampRead is stamp_read of VectorsPayloadCases's model.
type VectorsPayloadCasesStampRead struct {
	Why       string                                `json:"why"`
	StampRead VectorsPayloadCasesStampReadStampRead `json:"stampRead"`
}

// VectorsPayloadCasesAnnotationStampReadPayload is
// annotation_stamp_read_payload of VectorsPayloadCases's model.
type VectorsPayloadCasesAnnotationStampReadPayload struct {
	AnnotationId *string                       `json:"annotationId,omitempty"`
	ResourceId   *string                       `json:"resourceId,omitempty"`
	Motivation   VectorsPayloadCasesMotivation `json:"motivation"`
	EntityTypes  *[]string                     `json:"entityTypes,omitempty"`
	Text         string                        `json:"text"`
	MachineRead  *bool                         `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesAnnotationStampReadStamp is annotation_stamp_read_stamp
// of VectorsPayloadCases's model.
type VectorsPayloadCasesAnnotationStampReadStamp struct {
	ResourceId  *string  `json:"resourceId,omitempty"`
	EntityTypes []string `json:"entityTypes"`
}

// VectorsPayloadCasesAnnotationStampReadAnnotationStampRead is
// annotation_stamp_read_annotation_stamp_read of VectorsPayloadCases's model.
type VectorsPayloadCasesAnnotationStampReadAnnotationStampRead struct {
	Payload VectorsPayloadCasesAnnotationStampReadPayload `json:"payload"`
	Stamp   *VectorsPayloadCasesAnnotationStampReadStamp  `json:"stamp,omitempty"`
}

// VectorsPayloadCasesAnnotationStampRead is annotation_stamp_read of
// VectorsPayloadCases's model.
type VectorsPayloadCasesAnnotationStampRead struct {
	Why                 string                                                    `json:"why"`
	AnnotationStampRead VectorsPayloadCasesAnnotationStampReadAnnotationStampRead `json:"annotationStampRead"`
}

// VectorsPayloadCasesCollection is collection of VectorsPayloadCases's model.
type VectorsPayloadCasesCollection string

// The values of VectorsPayloadCasesCollection.
const (
	VectorsPayloadCasesCollectionResources   VectorsPayloadCasesCollection = "resources"
	VectorsPayloadCasesCollectionAnnotations VectorsPayloadCasesCollection = "annotations"
)

// Valid is whether e is one of VectorsPayloadCasesCollection's values.
func (e VectorsPayloadCasesCollection) Valid() bool {
	switch e {
	case VectorsPayloadCasesCollectionResources, VectorsPayloadCasesCollectionAnnotations:
		return true
	}
	return false
}

// VectorsPayloadCasesResultReadPayload is result_read_payload of
// VectorsPayloadCases's model.
type VectorsPayloadCasesResultReadPayload struct {
	ResourceId           string                         `json:"resourceId"`
	ChunkIndex           *int                           `json:"chunkIndex,omitempty"`
	Text                 string                         `json:"text"`
	ContentChecksum      *string                        `json:"contentChecksum,omitempty"`
	AnchoredTextChecksum *string                        `json:"anchoredTextChecksum,omitempty"`
	MediaType            *string                        `json:"mediaType,omitempty"`
	EntityTypes          []string                       `json:"entityTypes"`
	AnnotationId         *string                        `json:"annotationId,omitempty"`
	Motivation           *VectorsPayloadCasesMotivation `json:"motivation,omitempty"`
	MachineRead          *bool                          `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesResultReadResult is result_read_result of
// VectorsPayloadCases's model.
type VectorsPayloadCasesResultReadResult struct {
	Score        float64  `json:"score"`
	ResourceId   string   `json:"resourceId"`
	Text         string   `json:"text"`
	EntityTypes  []string `json:"entityTypes"`
	AnnotationId *string  `json:"annotationId,omitempty"`
	MachineRead  *bool    `json:"machineRead,omitempty"`
}

// VectorsPayloadCasesResultReadResultRead is result_read_result_read of
// VectorsPayloadCases's model.
type VectorsPayloadCasesResultReadResultRead struct {
	Collection VectorsPayloadCasesCollection        `json:"collection"`
	Payload    VectorsPayloadCasesResultReadPayload `json:"payload"`
	Score      float64                              `json:"score"`
	Result     VectorsPayloadCasesResultReadResult  `json:"result"`
}

// VectorsPayloadCasesResultRead is result_read of VectorsPayloadCases's
// model.
type VectorsPayloadCasesResultRead struct {
	Why        string                                  `json:"why"`
	ResultRead VectorsPayloadCasesResultReadResultRead `json:"resultRead"`
}

// VectorsPayloadCasesNames is names of VectorsPayloadCases's model.
type VectorsPayloadCasesNames struct {
	Resources   string `json:"resources"`
	Annotations string `json:"annotations"`
	Declined    string `json:"declined"`
}

// VectorsPayloadCasesCollectionsNamedCollectionsNamed is
// collections_named_collections_named of VectorsPayloadCases's model.
type VectorsPayloadCasesCollectionsNamedCollectionsNamed struct {
	Kb    string                   `json:"kb"`
	Names VectorsPayloadCasesNames `json:"names"`
}

// VectorsPayloadCasesCollectionsNamed is collections_named of
// VectorsPayloadCases's model.
type VectorsPayloadCasesCollectionsNamed struct {
	Why              string                                              `json:"why"`
	CollectionsNamed VectorsPayloadCasesCollectionsNamedCollectionsNamed `json:"collectionsNamed"`
}

// VectorsPayloadCasesCasesItem is cases_item of VectorsPayloadCases's model:
// one of its members, the field of the one it is set.
type VectorsPayloadCasesCasesItem struct {
	ResourceStored      *VectorsPayloadCasesResourceStored
	AnnotationStored    *VectorsPayloadCasesAnnotationStored
	DeclineStored       *VectorsPayloadCasesDeclineStored
	StampRead           *VectorsPayloadCasesStampRead
	AnnotationStampRead *VectorsPayloadCasesAnnotationStampRead
	ResultRead          *VectorsPayloadCasesResultRead
	CollectionsNamed    *VectorsPayloadCasesCollectionsNamed
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *VectorsPayloadCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "resourceStored"}, stated: []string{"why", "resourceStored"}, into: &v.ResourceStored},
		{kind: kindObject, required: []string{"why", "annotationStored"}, stated: []string{"why", "annotationStored"}, into: &v.AnnotationStored},
		{kind: kindObject, required: []string{"why", "declineStored"}, stated: []string{"why", "declineStored"}, into: &v.DeclineStored},
		{kind: kindObject, required: []string{"why", "stampRead"}, stated: []string{"why", "stampRead"}, into: &v.StampRead},
		{kind: kindObject, required: []string{"why", "annotationStampRead"}, stated: []string{"why", "annotationStampRead"}, into: &v.AnnotationStampRead},
		{kind: kindObject, required: []string{"why", "resultRead"}, stated: []string{"why", "resultRead"}, into: &v.ResultRead},
		{kind: kindObject, required: []string{"why", "collectionsNamed"}, stated: []string{"why", "collectionsNamed"}, into: &v.CollectionsNamed},
	})
}

// VectorsPayloadCases is the table, as its schema's model states it.
type VectorsPayloadCases struct {
	Comment     string                         `json:"$comment"`
	Collections VectorsPayloadCasesCollections `json:"collections"`
	Cases       []VectorsPayloadCasesCasesItem `json:"cases"`
}

// VectorsStoreCasesChunksItem is chunks_item of VectorsStoreCases's model.
type VectorsStoreCasesChunksItem struct {
	Index     int       `json:"index"`
	Text      string    `json:"text"`
	Embedding []float64 `json:"embedding"`
}

// VectorsStoreCasesResourcePut is resource_put of VectorsStoreCases's model.
type VectorsStoreCasesResourcePut struct {
	Write                string                        `json:"write"`
	ResourceId           string                        `json:"resourceId"`
	Chunks               []VectorsStoreCasesChunksItem `json:"chunks"`
	ContentChecksum      string                        `json:"contentChecksum"`
	AnchoredTextChecksum *string                       `json:"anchoredTextChecksum,omitempty"`
	MediaType            string                        `json:"mediaType"`
	EntityTypes          []string                      `json:"entityTypes"`
	MachineRead          *bool                         `json:"machineRead,omitempty"`
}

// VectorsStoreCasesMotivation is motivation of VectorsStoreCases's model.
type VectorsStoreCasesMotivation string

// The values of VectorsStoreCasesMotivation.
const (
	VectorsStoreCasesMotivationAssessing    VectorsStoreCasesMotivation = "assessing"
	VectorsStoreCasesMotivationCommenting   VectorsStoreCasesMotivation = "commenting"
	VectorsStoreCasesMotivationHighlighting VectorsStoreCasesMotivation = "highlighting"
	VectorsStoreCasesMotivationLinking      VectorsStoreCasesMotivation = "linking"
	VectorsStoreCasesMotivationTagging      VectorsStoreCasesMotivation = "tagging"
)

// Valid is whether e is one of VectorsStoreCasesMotivation's values.
func (e VectorsStoreCasesMotivation) Valid() bool {
	switch e {
	case VectorsStoreCasesMotivationAssessing, VectorsStoreCasesMotivationCommenting, VectorsStoreCasesMotivationHighlighting, VectorsStoreCasesMotivationLinking, VectorsStoreCasesMotivationTagging:
		return true
	}
	return false
}

// VectorsStoreCasesAnnotationPut is annotation_put of VectorsStoreCases's
// model.
type VectorsStoreCasesAnnotationPut struct {
	Write        string                      `json:"write"`
	AnnotationId string                      `json:"annotationId"`
	ResourceId   string                      `json:"resourceId"`
	Motivation   VectorsStoreCasesMotivation `json:"motivation"`
	EntityTypes  []string                    `json:"entityTypes"`
	Text         string                      `json:"text"`
	Embedding    []float64                   `json:"embedding"`
	MachineRead  *bool                       `json:"machineRead,omitempty"`
}

// VectorsStoreCasesEntityTypesRewritten is entity_types_rewritten of
// VectorsStoreCases's model.
type VectorsStoreCasesEntityTypesRewritten struct {
	Write       string   `json:"write"`
	ResourceId  string   `json:"resourceId"`
	EntityTypes []string `json:"entityTypes"`
}

// VectorsStoreCasesAnnotationEntityTypesRewritten is
// annotation_entity_types_rewritten of VectorsStoreCases's model.
type VectorsStoreCasesAnnotationEntityTypesRewritten struct {
	Write        string   `json:"write"`
	AnnotationId string   `json:"annotationId"`
	EntityTypes  []string `json:"entityTypes"`
}

// VectorsStoreCasesResourceDeleted is resource_deleted of VectorsStoreCases's
// model.
type VectorsStoreCasesResourceDeleted struct {
	Write      string `json:"write"`
	ResourceId string `json:"resourceId"`
}

// VectorsStoreCasesAnnotationDeleted is annotation_deleted of
// VectorsStoreCases's model.
type VectorsStoreCasesAnnotationDeleted struct {
	Write        string `json:"write"`
	AnnotationId string `json:"annotationId"`
}

// VectorsStoreCasesAnnotationsOfResourceDeleted is
// annotations_of_resource_deleted of VectorsStoreCases's model.
type VectorsStoreCasesAnnotationsOfResourceDeleted struct {
	Write      string `json:"write"`
	ResourceId string `json:"resourceId"`
}

// VectorsStoreCasesResourceDeclined is resource_declined of
// VectorsStoreCases's model.
type VectorsStoreCasesResourceDeclined struct {
	Write                string  `json:"write"`
	ResourceId           string  `json:"resourceId"`
	ContentChecksum      string  `json:"contentChecksum"`
	AnchoredTextChecksum *string `json:"anchoredTextChecksum,omitempty"`
	MediaType            string  `json:"mediaType"`
	Reason               string  `json:"reason"`
}

// VectorsStoreCasesMadeAnew is made_anew of VectorsStoreCases's model.
type VectorsStoreCasesMadeAnew struct {
	Write string                     `json:"write"`
	Stamp map[string]json.RawMessage `json:"stamp"`
}

// VectorsStoreCasesWritesItem is writes_item of VectorsStoreCases's model:
// one of its members, the field of the one it is set.
type VectorsStoreCasesWritesItem struct {
	ResourcePut                    *VectorsStoreCasesResourcePut
	AnnotationPut                  *VectorsStoreCasesAnnotationPut
	EntityTypesRewritten           *VectorsStoreCasesEntityTypesRewritten
	AnnotationEntityTypesRewritten *VectorsStoreCasesAnnotationEntityTypesRewritten
	ResourceDeleted                *VectorsStoreCasesResourceDeleted
	AnnotationDeleted              *VectorsStoreCasesAnnotationDeleted
	AnnotationsOfResourceDeleted   *VectorsStoreCasesAnnotationsOfResourceDeleted
	ResourceDeclined               *VectorsStoreCasesResourceDeclined
	MadeAnew                       *VectorsStoreCasesMadeAnew
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *VectorsStoreCasesWritesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"write", "resourceId", "chunks", "contentChecksum", "mediaType", "entityTypes"}, stated: []string{"write", "resourceId", "chunks", "contentChecksum", "anchoredTextChecksum", "mediaType", "entityTypes", "machineRead"}, fixed: map[string]string{"write": "\"resourcePut\"", "machineRead": "true"}, into: &v.ResourcePut},
		{kind: kindObject, required: []string{"write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding"}, stated: []string{"write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding", "machineRead"}, fixed: map[string]string{"write": "\"annotationPut\"", "machineRead": "true"}, into: &v.AnnotationPut},
		{kind: kindObject, required: []string{"write", "resourceId", "entityTypes"}, stated: []string{"write", "resourceId", "entityTypes"}, fixed: map[string]string{"write": "\"entityTypesRewritten\""}, into: &v.EntityTypesRewritten},
		{kind: kindObject, required: []string{"write", "annotationId", "entityTypes"}, stated: []string{"write", "annotationId", "entityTypes"}, fixed: map[string]string{"write": "\"annotationEntityTypesRewritten\""}, into: &v.AnnotationEntityTypesRewritten},
		{kind: kindObject, required: []string{"write", "resourceId"}, stated: []string{"write", "resourceId"}, fixed: map[string]string{"write": "\"resourceDeleted\""}, into: &v.ResourceDeleted},
		{kind: kindObject, required: []string{"write", "annotationId"}, stated: []string{"write", "annotationId"}, fixed: map[string]string{"write": "\"annotationDeleted\""}, into: &v.AnnotationDeleted},
		{kind: kindObject, required: []string{"write", "resourceId"}, stated: []string{"write", "resourceId"}, fixed: map[string]string{"write": "\"annotationsOfResourceDeleted\""}, into: &v.AnnotationsOfResourceDeleted},
		{kind: kindObject, required: []string{"write", "resourceId", "contentChecksum", "mediaType", "reason"}, stated: []string{"write", "resourceId", "contentChecksum", "anchoredTextChecksum", "mediaType", "reason"}, fixed: map[string]string{"write": "\"resourceDeclined\""}, into: &v.ResourceDeclined},
		{kind: kindObject, required: []string{"write", "stamp"}, stated: []string{"write", "stamp"}, fixed: map[string]string{"write": "\"madeAnew\""}, into: &v.MadeAnew},
	})
}

// VectorsStoreCasesFilter is filter of VectorsStoreCases's model.
type VectorsStoreCasesFilter struct {
	EntityTypes        *[]string `json:"entityTypes,omitempty"`
	ExcludeEntityTypes *[]string `json:"excludeEntityTypes,omitempty"`
	ResourceId         *string   `json:"resourceId,omitempty"`
	ExcludeResourceId  *string   `json:"excludeResourceId,omitempty"`
}

// VectorsStoreCasesAnswersItem is answers_item of VectorsStoreCases's model.
type VectorsStoreCasesAnswersItem struct {
	Score       float64  `json:"score"`
	ResourceId  string   `json:"resourceId"`
	Text        string   `json:"text"`
	EntityTypes []string `json:"entityTypes"`
	MachineRead *bool    `json:"machineRead,omitempty"`
}

// VectorsStoreCasesResourcesSearched is resources_searched of
// VectorsStoreCases's model.
type VectorsStoreCasesResourcesSearched struct {
	Read           string                         `json:"read"`
	Embedding      []float64                      `json:"embedding"`
	Limit          int                            `json:"limit"`
	ScoreThreshold *float64                       `json:"scoreThreshold,omitempty"`
	Filter         *VectorsStoreCasesFilter       `json:"filter,omitempty"`
	Answers        []VectorsStoreCasesAnswersItem `json:"answers"`
}

// VectorsStoreCasesAnnotationsSearchedFilter is annotations_searched_filter
// of VectorsStoreCases's model.
type VectorsStoreCasesAnnotationsSearchedFilter struct {
	Motivation         *VectorsStoreCasesMotivation `json:"motivation,omitempty"`
	EntityTypes        *[]string                    `json:"entityTypes,omitempty"`
	ExcludeEntityTypes *[]string                    `json:"excludeEntityTypes,omitempty"`
	ResourceId         *string                      `json:"resourceId,omitempty"`
	ExcludeResourceId  *string                      `json:"excludeResourceId,omitempty"`
}

// VectorsStoreCasesAnnotationsSearchedAnswersItem is
// annotations_searched_answers_item of VectorsStoreCases's model.
type VectorsStoreCasesAnnotationsSearchedAnswersItem struct {
	Score        float64  `json:"score"`
	ResourceId   string   `json:"resourceId"`
	AnnotationId string   `json:"annotationId"`
	Text         string   `json:"text"`
	EntityTypes  []string `json:"entityTypes"`
	MachineRead  *bool    `json:"machineRead,omitempty"`
}

// VectorsStoreCasesAnnotationsSearched is annotations_searched of
// VectorsStoreCases's model.
type VectorsStoreCasesAnnotationsSearched struct {
	Read           string                                            `json:"read"`
	Embedding      []float64                                         `json:"embedding"`
	Limit          int                                               `json:"limit"`
	ScoreThreshold *float64                                          `json:"scoreThreshold,omitempty"`
	Filter         *VectorsStoreCasesAnnotationsSearchedFilter       `json:"filter,omitempty"`
	Answers        []VectorsStoreCasesAnnotationsSearchedAnswersItem `json:"answers"`
}

// VectorsStoreCasesSearchedByResource is searched_by_resource of
// VectorsStoreCases's model.
type VectorsStoreCasesSearchedByResource struct {
	Read           string                         `json:"read"`
	ResourceId     string                         `json:"resourceId"`
	Limit          int                            `json:"limit"`
	ScoreThreshold *float64                       `json:"scoreThreshold,omitempty"`
	Filter         *VectorsStoreCasesFilter       `json:"filter,omitempty"`
	Answers        []VectorsStoreCasesAnswersItem `json:"answers"`
}

// VectorsStoreCasesCounted is counted of VectorsStoreCases's model.
type VectorsStoreCasesCounted struct {
	Read    string `json:"read"`
	Answers int    `json:"answers"`
}

// VectorsStoreCasesAnswersValue is answers_value of VectorsStoreCases's
// model.
type VectorsStoreCasesAnswersValue struct {
	ContentChecksum      string   `json:"contentChecksum"`
	AnchoredTextChecksum *string  `json:"anchoredTextChecksum,omitempty"`
	MediaType            string   `json:"mediaType"`
	EntityTypes          []string `json:"entityTypes"`
	MachineRead          *bool    `json:"machineRead,omitempty"`
}

// VectorsStoreCasesStampsListed is stamps_listed of VectorsStoreCases's
// model.
type VectorsStoreCasesStampsListed struct {
	Read    string                                   `json:"read"`
	Answers map[string]VectorsStoreCasesAnswersValue `json:"answers"`
}

// VectorsStoreCasesStampRead is stamp_read of VectorsStoreCases's model.
type VectorsStoreCasesStampRead struct {
	Read       string                         `json:"read"`
	ResourceId string                         `json:"resourceId"`
	Answers    *VectorsStoreCasesAnswersValue `json:"answers,omitempty"`
}

// VectorsStoreCasesAnnotationStampsListedAnswersValue is
// annotation_stamps_listed_answers_value of VectorsStoreCases's model.
type VectorsStoreCasesAnnotationStampsListedAnswersValue struct {
	ResourceId  string   `json:"resourceId"`
	EntityTypes []string `json:"entityTypes"`
}

// VectorsStoreCasesAnnotationStampsListed is annotation_stamps_listed of
// VectorsStoreCases's model.
type VectorsStoreCasesAnnotationStampsListed struct {
	Read    string                                                         `json:"read"`
	Answers map[string]VectorsStoreCasesAnnotationStampsListedAnswersValue `json:"answers"`
}

// VectorsStoreCasesDeclinedListedAnswersValue is
// declined_listed_answers_value of VectorsStoreCases's model.
type VectorsStoreCasesDeclinedListedAnswersValue struct {
	ContentChecksum      string  `json:"contentChecksum"`
	AnchoredTextChecksum *string `json:"anchoredTextChecksum,omitempty"`
	MediaType            string  `json:"mediaType"`
	Reason               string  `json:"reason"`
}

// VectorsStoreCasesDeclinedListed is declined_listed of VectorsStoreCases's
// model.
type VectorsStoreCasesDeclinedListed struct {
	Read    string                                                 `json:"read"`
	Answers map[string]VectorsStoreCasesDeclinedListedAnswersValue `json:"answers"`
}

// VectorsStoreCasesIndexStampRead is index_stamp_read of VectorsStoreCases's
// model.
type VectorsStoreCasesIndexStampRead struct {
	Read    string                      `json:"read"`
	Answers *map[string]json.RawMessage `json:"answers,omitempty"`
}

// VectorsStoreCasesReadsItem is reads_item of VectorsStoreCases's model: one
// of its members, the field of the one it is set.
type VectorsStoreCasesReadsItem struct {
	ResourcesSearched      *VectorsStoreCasesResourcesSearched
	AnnotationsSearched    *VectorsStoreCasesAnnotationsSearched
	SearchedByResource     *VectorsStoreCasesSearchedByResource
	Counted                *VectorsStoreCasesCounted
	StampsListed           *VectorsStoreCasesStampsListed
	StampRead              *VectorsStoreCasesStampRead
	AnnotationStampsListed *VectorsStoreCasesAnnotationStampsListed
	DeclinedListed         *VectorsStoreCasesDeclinedListed
	IndexStampRead         *VectorsStoreCasesIndexStampRead
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *VectorsStoreCasesReadsItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"read", "embedding", "limit", "answers"}, stated: []string{"read", "embedding", "limit", "scoreThreshold", "filter", "answers"}, fixed: map[string]string{"read": "\"resourcesSearched\""}, into: &v.ResourcesSearched},
		{kind: kindObject, required: []string{"read", "embedding", "limit", "answers"}, stated: []string{"read", "embedding", "limit", "scoreThreshold", "filter", "answers"}, fixed: map[string]string{"read": "\"annotationsSearched\""}, into: &v.AnnotationsSearched},
		{kind: kindObject, required: []string{"read", "resourceId", "limit", "answers"}, stated: []string{"read", "resourceId", "limit", "scoreThreshold", "filter", "answers"}, fixed: map[string]string{"read": "\"searchedByResource\""}, into: &v.SearchedByResource},
		{kind: kindObject, required: []string{"read", "answers"}, stated: []string{"read", "answers"}, fixed: map[string]string{"read": "\"counted\""}, into: &v.Counted},
		{kind: kindObject, required: []string{"read", "answers"}, stated: []string{"read", "answers"}, fixed: map[string]string{"read": "\"stampsListed\""}, into: &v.StampsListed},
		{kind: kindObject, required: []string{"read", "resourceId"}, stated: []string{"read", "resourceId", "answers"}, fixed: map[string]string{"read": "\"stampRead\""}, into: &v.StampRead},
		{kind: kindObject, required: []string{"read", "answers"}, stated: []string{"read", "answers"}, fixed: map[string]string{"read": "\"annotationStampsListed\""}, into: &v.AnnotationStampsListed},
		{kind: kindObject, required: []string{"read", "answers"}, stated: []string{"read", "answers"}, fixed: map[string]string{"read": "\"declinedListed\""}, into: &v.DeclinedListed},
		{kind: kindObject, required: []string{"read"}, stated: []string{"read", "answers"}, fixed: map[string]string{"read": "\"indexStampRead\""}, into: &v.IndexStampRead},
	})
}

// VectorsStoreCasesCasesItem is cases_item of VectorsStoreCases's model.
type VectorsStoreCasesCasesItem struct {
	Why    string                        `json:"why"`
	Writes []VectorsStoreCasesWritesItem `json:"writes"`
	Reads  []VectorsStoreCasesReadsItem  `json:"reads"`
}

// VectorsStoreCases is the table, as its schema's model states it.
type VectorsStoreCases struct {
	Comment string                       `json:"$comment"`
	Cases   []VectorsStoreCasesCasesItem `json:"cases"`
}

// VectorsTokenCasesSmelter is smelter of VectorsTokenCases's model.
type VectorsTokenCasesSmelter struct {
	Access string `json:"access"`
}

// VectorsTokenCasesAccessItem is access_item of VectorsTokenCases's model.
type VectorsTokenCasesAccessItem struct {
	Collection string `json:"collection"`
	Access     string `json:"access"`
}

// VectorsTokenCasesLibrarian is librarian of VectorsTokenCases's model.
type VectorsTokenCasesLibrarian struct {
	Access []VectorsTokenCasesAccessItem `json:"access"`
}

// VectorsTokenCasesClaims is claims of VectorsTokenCases's model.
type VectorsTokenCasesClaims struct {
	Smelter   VectorsTokenCasesSmelter   `json:"smelter"`
	Librarian VectorsTokenCasesLibrarian `json:"librarian"`
}

// VectorsTokenCasesCasesItem is cases_item of VectorsTokenCases's model.
type VectorsTokenCasesCasesItem struct {
	Why    string                  `json:"why"`
	Kb     string                  `json:"kb"`
	Claims VectorsTokenCasesClaims `json:"claims"`
}

// VectorsTokenCases is the table, as its schema's model states it.
type VectorsTokenCases struct {
	Comment string                       `json:"$comment"`
	Cases   []VectorsTokenCasesCasesItem `json:"cases"`
}

// WeaverFoldCasesTurnsItem is turns_item of WeaverFoldCases's model.
type WeaverFoldCasesTurnsItem struct {
	TurnId      string  `json:"turnId"`
	PriorTurnId *string `json:"priorTurnId,omitempty"`
	ResourceId  string  `json:"resourceId"`
}

// WeaverFoldCasesConversationsItem is conversations_item of WeaverFoldCases's
// model.
type WeaverFoldCasesConversationsItem struct {
	ConversationId string                     `json:"conversationId"`
	Created        string                     `json:"created"`
	Turns          []WeaverFoldCasesTurnsItem `json:"turns"`
	Given          []string                   `json:"given"`
}

// WeaverFoldCasesGraph is graph of WeaverFoldCases's model.
type WeaverFoldCasesGraph struct {
	Resources     []json.RawMessage                  `json:"resources"`
	Annotations   []json.RawMessage                  `json:"annotations"`
	Conversations []WeaverFoldCasesConversationsItem `json:"conversations"`
}

// WeaverFoldCasesCasesItem is cases_item of WeaverFoldCases's model.
type WeaverFoldCasesCasesItem struct {
	Why     string               `json:"why"`
	History []json.RawMessage    `json:"history"`
	Graph   WeaverFoldCasesGraph `json:"graph"`
	Applied map[string]int       `json:"applied"`
	Refused *int                 `json:"refused,omitempty"`
}

// WeaverFoldCases is the table, as its schema's model states it.
type WeaverFoldCases struct {
	Comment string                     `json:"$comment"`
	Cases   []WeaverFoldCasesCasesItem `json:"cases"`
}

// WorkerChunkPlanCasesSizing is sizing of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesSizing struct {
	GrowBelow    float64 `json:"growBelow"`
	ShrinkAbove  float64 `json:"shrinkAbove"`
	GrowFactor   float64 `json:"growFactor"`
	ShrinkFactor float64 `json:"shrinkFactor"`
}

// WorkerChunkPlanCasesLimits is limits of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesLimits struct {
	ContextTokens       int  `json:"contextTokens"`
	MaxOutputTokens     int  `json:"maxOutputTokens"`
	OutputTokensPerHour *int `json:"outputTokensPerHour,omitempty"`
}

// WorkerChunkPlanCasesBudgetBudget is budget_budget of WorkerChunkPlanCases's
// model.
type WorkerChunkPlanCasesBudgetBudget struct {
	Size         int `json:"size"`
	Overlap      int `json:"overlap"`
	Floor        int `json:"floor"`
	Ceiling      int `json:"ceiling"`
	OutputBudget int `json:"outputBudget"`
}

// WorkerChunkPlanCasesBudget is budget of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesBudget struct {
	Kind           string                           `json:"kind"`
	Why            string                           `json:"why"`
	Limits         WorkerChunkPlanCasesLimits       `json:"limits"`
	ScaffoldTokens int                              `json:"scaffoldTokens"`
	TypesPerCall   int                              `json:"typesPerCall"`
	Budget         WorkerChunkPlanCasesBudgetBudget `json:"budget"`
}

// WorkerChunkPlanCasesWorkerFailureClassCasesStatus is
// worker_failure_class_cases_status of WorkerChunkPlanCases's model: one of
// its members, the field of the one it is set.
type WorkerChunkPlanCasesWorkerFailureClassCasesStatus struct {
	Integer *int
	String  *string
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerChunkPlanCasesWorkerFailureClassCasesStatus) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindInt, into: &v.Integer},
		{kind: kindString, into: &v.String},
	})
}

// WorkerChunkPlanCasesWorkerFailureClassCasesVerdict is
// worker_failure_class_cases_verdict of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesWorkerFailureClassCasesVerdict struct {
	Found      int `json:"found"`
	Counted    int `json:"counted"`
	PieceChars int `json:"pieceChars"`
}

// WorkerChunkPlanCasesWorkerFailureClassCasesFailure is
// worker_failure_class_cases_failure of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesWorkerFailureClassCasesFailure struct {
	Name       *string                                             `json:"name,omitempty"`
	StopReason *string                                             `json:"stopReason,omitempty"`
	Aborted    *bool                                               `json:"aborted,omitempty"`
	Status     *WorkerChunkPlanCasesWorkerFailureClassCasesStatus  `json:"status,omitempty"`
	Salvage    *[]string                                           `json:"salvage,omitempty"`
	Verdict    *WorkerChunkPlanCasesWorkerFailureClassCasesVerdict `json:"verdict,omitempty"`
}

// WorkerChunkPlanCasesRefused is refused of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesRefused struct {
	Kind           string                                             `json:"kind"`
	Why            string                                             `json:"why"`
	Limits         WorkerChunkPlanCasesLimits                         `json:"limits"`
	ScaffoldTokens int                                                `json:"scaffoldTokens"`
	TypesPerCall   int                                                `json:"typesPerCall"`
	Refused        WorkerChunkPlanCasesWorkerFailureClassCasesFailure `json:"refused"`
}

// WorkerChunkPlanCasesRecovered is recovered of WorkerChunkPlanCases's model:
// one of its members, the field of the one it is set.
type WorkerChunkPlanCasesRecovered struct {
	Integer *int
	String  *string
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerChunkPlanCasesRecovered) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindInt, into: &v.Integer},
		{kind: kindString, constant: "\"uncut\"", into: &v.String},
	})
}

// WorkerChunkPlanCasesOutcome is outcome of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesOutcome struct {
	Recovered    *WorkerChunkPlanCasesRecovered `json:"recovered,omitempty"`
	OutputTokens *int                           `json:"outputTokens,omitempty"`
}

// WorkerChunkPlanCasesBounds is bounds of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesBounds struct {
	Floor        int `json:"floor"`
	Ceiling      int `json:"ceiling"`
	OutputBudget int `json:"outputBudget"`
}

// WorkerChunkPlanCasesNextSize is next_size of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesNextSize struct {
	Kind     string                      `json:"kind"`
	Why      string                      `json:"why"`
	Size     int                         `json:"size"`
	Outcome  WorkerChunkPlanCasesOutcome `json:"outcome"`
	Bounds   WorkerChunkPlanCasesBounds  `json:"bounds"`
	NextSize int                         `json:"nextSize"`
}

// WorkerChunkPlanCasesOutcomesItem is outcomes_item of WorkerChunkPlanCases's
// model.
type WorkerChunkPlanCasesOutcomesItem struct {
	Recovered    *WorkerChunkPlanCasesRecovered `json:"recovered,omitempty"`
	OutputTokens *int                           `json:"outputTokens,omitempty"`
	Fails        *bool                          `json:"fails,omitempty"`
}

// WorkerChunkPlanCasesPiecesItem is pieces_item of WorkerChunkPlanCases's
// model.
type WorkerChunkPlanCasesPiecesItem struct {
	At   int `json:"at"`
	To   int `json:"to"`
	Size int `json:"size"`
	Next int `json:"next"`
}

// WorkerChunkPlanCasesPieces is pieces of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesPieces struct {
	Kind      string                             `json:"kind"`
	Why       string                             `json:"why"`
	Text      string                             `json:"text"`
	Budget    WorkerChunkPlanCasesBudgetBudget   `json:"budget"`
	Outcomes  []WorkerChunkPlanCasesOutcomesItem `json:"outcomes"`
	Pieces    []WorkerChunkPlanCasesPiecesItem   `json:"pieces"`
	Completes bool                               `json:"completes"`
	Resume    json.RawMessage                    `json:"resume,omitempty"`
}

// WorkerChunkPlanCasesItems is items of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesItems struct {
	Items        []string `json:"items"`
	OutputTokens *int     `json:"outputTokens,omitempty"`
	Counted      *int     `json:"counted,omitempty"`
}

// WorkerChunkPlanCasesFails is fails of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesFails struct {
	Fails WorkerChunkPlanCasesWorkerFailureClassCasesFailure `json:"fails"`
}

// WorkerChunkPlanCasesRepliesItem is replies_item of WorkerChunkPlanCases's
// model: one of its members, the field of the one it is set.
type WorkerChunkPlanCasesRepliesItem struct {
	Items *WorkerChunkPlanCasesItems
	Fails *WorkerChunkPlanCasesFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerChunkPlanCasesRepliesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"items"}, stated: []string{"items", "outputTokens", "counted"}, into: &v.Items},
		{kind: kindObject, required: []string{"fails"}, stated: []string{"fails"}, into: &v.Fails},
	})
}

// WorkerChunkPlanCasesAskedItem is asked_item of WorkerChunkPlanCases's
// model.
type WorkerChunkPlanCasesAskedItem struct {
	From int `json:"from"`
	To   int `json:"to"`
}

// WorkerChunkPlanCasesResultResult is result_result of WorkerChunkPlanCases's
// model.
type WorkerChunkPlanCasesResultResult struct {
	Items         []string                                             `json:"items"`
	Recovered     *WorkerChunkPlanCasesRecovered                       `json:"recovered,omitempty"`
	OutputTokens  *int                                                 `json:"outputTokens,omitempty"`
	Counted       []int                                                `json:"counted"`
	UnderReported []WorkerChunkPlanCasesWorkerFailureClassCasesVerdict `json:"underReported"`
}

// WorkerChunkPlanCasesResult is result of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesResult struct {
	Kind    string                            `json:"kind"`
	Why     string                            `json:"why"`
	Piece   string                            `json:"piece"`
	Overlap int                               `json:"overlap"`
	Replies []WorkerChunkPlanCasesRepliesItem `json:"replies"`
	Asked   []WorkerChunkPlanCasesAskedItem   `json:"asked"`
	Result  WorkerChunkPlanCasesResultResult  `json:"result"`
}

// WorkerChunkPlanCasesRaises is raises of WorkerChunkPlanCases's model.
type WorkerChunkPlanCasesRaises struct {
	Kind    string                            `json:"kind"`
	Why     string                            `json:"why"`
	Piece   string                            `json:"piece"`
	Overlap int                               `json:"overlap"`
	Replies []WorkerChunkPlanCasesRepliesItem `json:"replies"`
	Asked   []WorkerChunkPlanCasesAskedItem   `json:"asked"`
	Raises  int                               `json:"raises"`
}

// WorkerChunkPlanCasesCasesItem is cases_item of WorkerChunkPlanCases's
// model: one of its members, the field of the one it is set.
type WorkerChunkPlanCasesCasesItem struct {
	Budget   *WorkerChunkPlanCasesBudget
	Refused  *WorkerChunkPlanCasesRefused
	NextSize *WorkerChunkPlanCasesNextSize
	Pieces   *WorkerChunkPlanCasesPieces
	Result   *WorkerChunkPlanCasesResult
	Raises   *WorkerChunkPlanCasesRaises
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerChunkPlanCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"}, stated: []string{"kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"}, fixed: map[string]string{"kind": "\"budget\""}, into: &v.Budget},
		{kind: kindObject, required: []string{"kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"}, stated: []string{"kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"}, fixed: map[string]string{"kind": "\"budget\""}, into: &v.Refused},
		{kind: kindObject, required: []string{"kind", "why", "size", "outcome", "bounds", "nextSize"}, stated: []string{"kind", "why", "size", "outcome", "bounds", "nextSize"}, fixed: map[string]string{"kind": "\"step\""}, into: &v.NextSize},
		{kind: kindObject, required: []string{"kind", "why", "text", "budget", "outcomes", "pieces", "completes"}, stated: []string{"kind", "why", "text", "budget", "outcomes", "pieces", "completes", "resume"}, fixed: map[string]string{"kind": "\"walk\""}, into: &v.Pieces},
		{kind: kindObject, required: []string{"kind", "why", "piece", "overlap", "replies", "asked", "result"}, stated: []string{"kind", "why", "piece", "overlap", "replies", "asked", "result"}, fixed: map[string]string{"kind": "\"descent\""}, into: &v.Result},
		{kind: kindObject, required: []string{"kind", "why", "piece", "overlap", "replies", "asked", "raises"}, stated: []string{"kind", "why", "piece", "overlap", "replies", "asked", "raises"}, fixed: map[string]string{"kind": "\"descent\""}, into: &v.Raises},
	})
}

// WorkerChunkPlanCases is the table, as its schema's model states it.
type WorkerChunkPlanCases struct {
	Comment string                          `json:"$comment"`
	Sizing  WorkerChunkPlanCasesSizing      `json:"sizing"`
	Cases   []WorkerChunkPlanCasesCasesItem `json:"cases"`
}

// WorkerCitationCasesFormat is format of WorkerCitationCases's model.
type WorkerCitationCasesFormat string

// The values of WorkerCitationCasesFormat.
const (
	WorkerCitationCasesFormatTextPlain      WorkerCitationCasesFormat = "text/plain"
	WorkerCitationCasesFormatTextMarkdown   WorkerCitationCasesFormat = "text/markdown"
	WorkerCitationCasesFormatApplicationPdf WorkerCitationCasesFormat = "application/pdf"
)

// Valid is whether e is one of WorkerCitationCasesFormat's values.
func (e WorkerCitationCasesFormat) Valid() bool {
	switch e {
	case WorkerCitationCasesFormatTextPlain, WorkerCitationCasesFormatTextMarkdown, WorkerCitationCasesFormatApplicationPdf:
		return true
	}
	return false
}

// WorkerCitationCasesCitationsItem is citations_item of WorkerCitationCases's
// model.
type WorkerCitationCasesCitationsItem struct {
	ResourceId   string  `json:"resourceId"`
	AnnotationId *string `json:"annotationId,omitempty"`
	Start        int     `json:"start"`
	End          int     `json:"end"`
	Exact        string  `json:"exact"`
}

// WorkerCitationCasesResolved is resolved of WorkerCitationCases's model.
type WorkerCitationCasesResolved struct {
	Text      string                             `json:"text"`
	Citations []WorkerCitationCasesCitationsItem `json:"citations"`
}

// WorkerCitationCasesCasesItem is cases_item of WorkerCitationCases's model.
type WorkerCitationCasesCasesItem struct {
	Why                  string                      `json:"why"`
	Text                 string                      `json:"text"`
	Format               WorkerCitationCasesFormat   `json:"format"`
	ContextResourceIds   []string                    `json:"contextResourceIds"`
	ContextAnnotationIds []string                    `json:"contextAnnotationIds"`
	ContextNames         map[string]string           `json:"contextNames"`
	Resolved             WorkerCitationCasesResolved `json:"resolved"`
	Dropped              []string                    `json:"dropped"`
}

// WorkerCitationCasesContextsItem is contexts_item of WorkerCitationCases's
// model.
type WorkerCitationCasesContextsItem struct {
	Why           string            `json:"why"`
	Context       json.RawMessage   `json:"context"`
	ResourceIds   []string          `json:"resourceIds"`
	AnnotationIds []string          `json:"annotationIds"`
	Names         map[string]string `json:"names"`
}

// WorkerCitationCases is the table, as its schema's model states it.
type WorkerCitationCases struct {
	Comment  string                            `json:"$comment"`
	Cases    []WorkerCitationCasesCasesItem    `json:"cases"`
	Contexts []WorkerCitationCasesContextsItem `json:"contexts"`
}

// WorkerExtractionCasesHeldBeside is held_beside of WorkerExtractionCases's
// model.
type WorkerExtractionCasesHeldBeside struct {
	Encrypted         string `json:"encrypted"`
	LegibleScan       string `json:"legibleScan"`
	LegibleGermanScan string `json:"legibleGermanScan"`
}

// WorkerExtractionCasesPdfClass is pdf_class of WorkerExtractionCases's
// model.
type WorkerExtractionCasesPdfClass string

// The values of WorkerExtractionCasesPdfClass.
const (
	WorkerExtractionCasesPdfClassA WorkerExtractionCasesPdfClass = "A"
	WorkerExtractionCasesPdfClassB WorkerExtractionCasesPdfClass = "B"
	WorkerExtractionCasesPdfClassC WorkerExtractionCasesPdfClass = "C"
	WorkerExtractionCasesPdfClassD WorkerExtractionCasesPdfClass = "D"
	WorkerExtractionCasesPdfClassE WorkerExtractionCasesPdfClass = "E"
)

// Valid is whether e is one of WorkerExtractionCasesPdfClass's values.
func (e WorkerExtractionCasesPdfClass) Valid() bool {
	switch e {
	case WorkerExtractionCasesPdfClassA, WorkerExtractionCasesPdfClassB, WorkerExtractionCasesPdfClassC, WorkerExtractionCasesPdfClassD, WorkerExtractionCasesPdfClassE:
		return true
	}
	return false
}

// WorkerExtractionCasesExtractionMethod is extraction_method of
// WorkerExtractionCases's model.
type WorkerExtractionCasesExtractionMethod string

// The values of WorkerExtractionCasesExtractionMethod.
const (
	WorkerExtractionCasesExtractionMethodPdfTextLayer WorkerExtractionCasesExtractionMethod = "pdf-text-layer"
	WorkerExtractionCasesExtractionMethodTable        WorkerExtractionCasesExtractionMethod = "table"
	WorkerExtractionCasesExtractionMethodForm         WorkerExtractionCasesExtractionMethod = "form"
	WorkerExtractionCasesExtractionMethodOcr          WorkerExtractionCasesExtractionMethod = "ocr"
	WorkerExtractionCasesExtractionMethodTranscribed  WorkerExtractionCasesExtractionMethod = "transcribed"
)

// Valid is whether e is one of WorkerExtractionCasesExtractionMethod's
// values.
func (e WorkerExtractionCasesExtractionMethod) Valid() bool {
	switch e {
	case WorkerExtractionCasesExtractionMethodPdfTextLayer, WorkerExtractionCasesExtractionMethodTable, WorkerExtractionCasesExtractionMethodForm, WorkerExtractionCasesExtractionMethodOcr, WorkerExtractionCasesExtractionMethodTranscribed:
		return true
	}
	return false
}

// WorkerExtractionCasesRead is read of WorkerExtractionCases's model.
type WorkerExtractionCasesRead struct {
	Why            string                                `json:"why"`
	Fixture        string                                `json:"fixture"`
	Language       *string                               `json:"language,omitempty"`
	PdfClass       WorkerExtractionCasesPdfClass         `json:"pdfClass"`
	Method         WorkerExtractionCasesExtractionMethod `json:"method"`
	PagesWithItems int                                   `json:"pagesWithItems"`
	Words          []string                              `json:"words"`
	OnPage         *map[string]int                       `json:"onPage,omitempty"`
	Absent         *[]string                             `json:"absent,omitempty"`
	Rows           *[][]string                           `json:"rows,omitempty"`
	UnreadPages    *[]int                                `json:"unreadPages,omitempty"`
}

// WorkerExtractionCasesExtractionDeclinedReason is extraction_declined_reason
// of WorkerExtractionCases's model.
type WorkerExtractionCasesExtractionDeclinedReason string

// The values of WorkerExtractionCasesExtractionDeclinedReason.
const (
	WorkerExtractionCasesExtractionDeclinedReasonNoTextLayer      WorkerExtractionCasesExtractionDeclinedReason = "no-text-layer"
	WorkerExtractionCasesExtractionDeclinedReasonEncrypted        WorkerExtractionCasesExtractionDeclinedReason = "encrypted"
	WorkerExtractionCasesExtractionDeclinedReasonCorrupt          WorkerExtractionCasesExtractionDeclinedReason = "corrupt"
	WorkerExtractionCasesExtractionDeclinedReasonTooLarge         WorkerExtractionCasesExtractionDeclinedReason = "too-large"
	WorkerExtractionCasesExtractionDeclinedReasonLanguageNotTaken WorkerExtractionCasesExtractionDeclinedReason = "language-not-taken"
)

// Valid is whether e is one of
// WorkerExtractionCasesExtractionDeclinedReason's values.
func (e WorkerExtractionCasesExtractionDeclinedReason) Valid() bool {
	switch e {
	case WorkerExtractionCasesExtractionDeclinedReasonNoTextLayer, WorkerExtractionCasesExtractionDeclinedReasonEncrypted, WorkerExtractionCasesExtractionDeclinedReasonCorrupt, WorkerExtractionCasesExtractionDeclinedReasonTooLarge, WorkerExtractionCasesExtractionDeclinedReasonLanguageNotTaken:
		return true
	}
	return false
}

// WorkerExtractionCasesFileDeclined is file_declined of
// WorkerExtractionCases's model.
type WorkerExtractionCasesFileDeclined struct {
	Why      string                                        `json:"why"`
	Fixture  string                                        `json:"fixture"`
	Language *string                                       `json:"language,omitempty"`
	Declined WorkerExtractionCasesExtractionDeclinedReason `json:"declined"`
}

// WorkerExtractionCasesUtf8 is utf8 of WorkerExtractionCases's model.
type WorkerExtractionCasesUtf8 struct {
	Utf8 string `json:"utf8"`
}

// WorkerExtractionCasesLength is length of WorkerExtractionCases's model.
type WorkerExtractionCasesLength struct {
	Length int `json:"length"`
}

// WorkerExtractionCasesBytes is bytes of WorkerExtractionCases's model: one
// of its members, the field of the one it is set.
type WorkerExtractionCasesBytes struct {
	Utf8   *WorkerExtractionCasesUtf8
	Length *WorkerExtractionCasesLength
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerExtractionCasesBytes) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"utf8"}, stated: []string{"utf8"}, into: &v.Utf8},
		{kind: kindObject, required: []string{"length"}, stated: []string{"length"}, into: &v.Length},
	})
}

// WorkerExtractionCasesBytesDeclined is bytes_declined of
// WorkerExtractionCases's model.
type WorkerExtractionCasesBytesDeclined struct {
	Why      string                                        `json:"why"`
	Bytes    WorkerExtractionCasesBytes                    `json:"bytes"`
	Declined WorkerExtractionCasesExtractionDeclinedReason `json:"declined"`
}

// WorkerExtractionCasesCasesItem is cases_item of WorkerExtractionCases's
// model: one of its members, the field of the one it is set.
type WorkerExtractionCasesCasesItem struct {
	Read          *WorkerExtractionCasesRead
	FileDeclined  *WorkerExtractionCasesFileDeclined
	BytesDeclined *WorkerExtractionCasesBytesDeclined
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerExtractionCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "fixture", "pdfClass", "method", "pagesWithItems", "words"}, stated: []string{"why", "fixture", "language", "pdfClass", "method", "pagesWithItems", "words", "onPage", "absent", "rows", "unreadPages"}, into: &v.Read},
		{kind: kindObject, required: []string{"why", "fixture", "declined"}, stated: []string{"why", "fixture", "language", "declined"}, into: &v.FileDeclined},
		{kind: kindObject, required: []string{"why", "bytes", "declined"}, stated: []string{"why", "bytes", "declined"}, into: &v.BytesDeclined},
	})
}

// WorkerExtractionCases is the table, as its schema's model states it.
type WorkerExtractionCases struct {
	Comment               string                           `json:"$comment"`
	Fixtures              string                           `json:"fixtures"`
	HeldBeside            WorkerExtractionCasesHeldBeside  `json:"heldBeside"`
	LargestPdfBytes       int                              `json:"largestPdfBytes"`
	LargestTextWords      int                              `json:"largestTextWords"`
	LargestTextCharacters int                              `json:"largestTextCharacters"`
	Cases                 []WorkerExtractionCasesCasesItem `json:"cases"`
}

// WorkerFailureClassCasesStatus is status of WorkerFailureClassCases's model:
// one of its members, the field of the one it is set.
type WorkerFailureClassCasesStatus struct {
	Integer *int
	String  *string
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerFailureClassCasesStatus) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindInt, into: &v.Integer},
		{kind: kindString, into: &v.String},
	})
}

// WorkerFailureClassCasesVerdict is verdict of WorkerFailureClassCases's
// model.
type WorkerFailureClassCasesVerdict struct {
	Found      int `json:"found"`
	Counted    int `json:"counted"`
	PieceChars int `json:"pieceChars"`
}

// WorkerFailureClassCasesObject is object_ of WorkerFailureClassCases's
// model.
type WorkerFailureClassCasesObject struct {
	Name       *string                         `json:"name,omitempty"`
	StopReason *string                         `json:"stopReason,omitempty"`
	Aborted    *bool                           `json:"aborted,omitempty"`
	Status     *WorkerFailureClassCasesStatus  `json:"status,omitempty"`
	Salvage    *[]string                       `json:"salvage,omitempty"`
	Verdict    *WorkerFailureClassCasesVerdict `json:"verdict,omitempty"`
}

// WorkerFailureClassCasesFailure is failure of WorkerFailureClassCases's
// model: one of its members, the field of the one it is set.
type WorkerFailureClassCasesFailure struct {
	Object *WorkerFailureClassCasesObject
	String *string
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerFailureClassCasesFailure) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, stated: []string{"name", "stopReason", "aborted", "status", "salvage", "verdict"}, fixed: map[string]string{"aborted": "true"}, into: &v.Object},
		{kind: kindString, into: &v.String},
	})
}

// WorkerFailureClassCasesFailureClass is failure_class of
// WorkerFailureClassCases's model.
type WorkerFailureClassCasesFailureClass string

// The values of WorkerFailureClassCasesFailureClass.
const (
	WorkerFailureClassCasesFailureClassTransient     WorkerFailureClassCasesFailureClass = "transient"
	WorkerFailureClassCasesFailureClassDeterministic WorkerFailureClassCasesFailureClass = "deterministic"
	WorkerFailureClassCasesFailureClassWithheld      WorkerFailureClassCasesFailureClass = "withheld"
)

// Valid is whether e is one of WorkerFailureClassCasesFailureClass's values.
func (e WorkerFailureClassCasesFailureClass) Valid() bool {
	switch e {
	case WorkerFailureClassCasesFailureClassTransient, WorkerFailureClassCasesFailureClassDeterministic, WorkerFailureClassCasesFailureClassWithheld:
		return true
	}
	return false
}

// WorkerFailureClassCasesCasesItem is cases_item of WorkerFailureClassCases's
// model.
type WorkerFailureClassCasesCasesItem struct {
	Why          string                               `json:"why"`
	Failure      *WorkerFailureClassCasesFailure      `json:"failure"`
	FailureClass *WorkerFailureClassCasesFailureClass `json:"failureClass"`
}

// WorkerFailureClassCases is the table, as its schema's model states it.
type WorkerFailureClassCases struct {
	Comment string                             `json:"$comment"`
	Cases   []WorkerFailureClassCasesCasesItem `json:"cases"`
}

// WorkerParserCasesMotivation is motivation of WorkerParserCases's model.
type WorkerParserCasesMotivation string

// The values of WorkerParserCasesMotivation.
const (
	WorkerParserCasesMotivationAssessing    WorkerParserCasesMotivation = "assessing"
	WorkerParserCasesMotivationCommenting   WorkerParserCasesMotivation = "commenting"
	WorkerParserCasesMotivationHighlighting WorkerParserCasesMotivation = "highlighting"
	WorkerParserCasesMotivationLinking      WorkerParserCasesMotivation = "linking"
	WorkerParserCasesMotivationTagging      WorkerParserCasesMotivation = "tagging"
)

// Valid is whether e is one of WorkerParserCasesMotivation's values.
func (e WorkerParserCasesMotivation) Valid() bool {
	switch e {
	case WorkerParserCasesMotivationAssessing, WorkerParserCasesMotivationCommenting, WorkerParserCasesMotivationHighlighting, WorkerParserCasesMotivationLinking, WorkerParserCasesMotivationTagging:
		return true
	}
	return false
}

// WorkerParserCasesElements is elements of WorkerParserCases's model.
type WorkerParserCasesElements struct {
	Elements   []json.RawMessage `json:"elements"`
	StopReason string            `json:"stopReason"`
}

// WorkerParserCasesText is text of WorkerParserCases's model.
type WorkerParserCasesText struct {
	Text       string `json:"text"`
	StopReason string `json:"stopReason"`
}

// WorkerParserCasesReply is reply of WorkerParserCases's model: one of its
// members, the field of the one it is set.
type WorkerParserCasesReply struct {
	Elements *WorkerParserCasesElements
	Text     *WorkerParserCasesText
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerParserCasesReply) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"elements", "stopReason"}, stated: []string{"elements", "stopReason"}, into: &v.Elements},
		{kind: kindObject, required: []string{"text", "stopReason"}, stated: []string{"text", "stopReason"}, into: &v.Text},
	})
}

// WorkerParserCasesFails is fails of WorkerParserCases's model.
type WorkerParserCasesFails struct {
	Fails bool `json:"fails"`
}

// WorkerParserCasesCount is count of WorkerParserCases's model: one of its
// members, the field of the one it is set.
type WorkerParserCasesCount struct {
	Elements *WorkerParserCasesElements
	Text     *WorkerParserCasesText
	Fails    *WorkerParserCasesFails
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerParserCasesCount) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"elements", "stopReason"}, stated: []string{"elements", "stopReason"}, into: &v.Elements},
		{kind: kindObject, required: []string{"text", "stopReason"}, stated: []string{"text", "stopReason"}, into: &v.Text},
		{kind: kindObject, required: []string{"fails"}, stated: []string{"fails"}, fixed: map[string]string{"fails": "true"}, into: &v.Fails},
	})
}

// WorkerParserCasesPassage is passage of WorkerParserCases's model.
type WorkerParserCasesPassage struct {
	Exact      string  `json:"exact"`
	Start      int     `json:"start"`
	End        int     `json:"end"`
	Prefix     *string `json:"prefix,omitempty"`
	Suffix     *string `json:"suffix,omitempty"`
	Comment    *string `json:"comment,omitempty"`
	Assessment *string `json:"assessment,omitempty"`
	Category   *string `json:"category,omitempty"`
}

// WorkerParserCasesMention is mention of WorkerParserCases's model.
type WorkerParserCasesMention struct {
	Exact      string  `json:"exact"`
	EntityType string  `json:"entityType"`
	Prefix     *string `json:"prefix,omitempty"`
	Suffix     *string `json:"suffix,omitempty"`
}

// WorkerParserCasesItemsItem is items_item of WorkerParserCases's model: one
// of its members, the field of the one it is set.
type WorkerParserCasesItemsItem struct {
	Passage *WorkerParserCasesPassage
	Mention *WorkerParserCasesMention
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerParserCasesItemsItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"exact", "start", "end"}, stated: []string{"exact", "start", "end", "prefix", "suffix", "comment", "assessment", "category"}, into: &v.Passage},
		{kind: kindObject, required: []string{"exact", "entityType"}, stated: []string{"exact", "entityType", "prefix", "suffix"}, into: &v.Mention},
	})
}

// WorkerParserCasesWorkerFailureClassCasesVerdict is
// worker_failure_class_cases_verdict of WorkerParserCases's model.
type WorkerParserCasesWorkerFailureClassCasesVerdict struct {
	Found      int `json:"found"`
	Counted    int `json:"counted"`
	PieceChars int `json:"pieceChars"`
}

// WorkerParserCasesReadRead is read_read of WorkerParserCases's model.
type WorkerParserCasesReadRead struct {
	Items         []WorkerParserCasesItemsItem                       `json:"items"`
	Dropped       int                                                `json:"dropped"`
	Counted       *[]int                                             `json:"counted,omitempty"`
	Unchecked     *int                                               `json:"unchecked,omitempty"`
	UnderReported *[]WorkerParserCasesWorkerFailureClassCasesVerdict `json:"underReported,omitempty"`
}

// WorkerParserCasesRead is read of WorkerParserCases's model.
type WorkerParserCasesRead struct {
	Why        string                      `json:"why"`
	Motivation WorkerParserCasesMotivation `json:"motivation"`
	Text       string                      `json:"text"`
	Category   *string                     `json:"category,omitempty"`
	EntityType *string                     `json:"entityType,omitempty"`
	Reply      WorkerParserCasesReply      `json:"reply"`
	Count      *WorkerParserCasesCount     `json:"count,omitempty"`
	CountCalls *int                        `json:"countCalls,omitempty"`
	Calls      int                         `json:"calls"`
	Read       WorkerParserCasesReadRead   `json:"read"`
}

// WorkerParserCasesWorkerFailureClassCasesStatus is
// worker_failure_class_cases_status of WorkerParserCases's model: one of its
// members, the field of the one it is set.
type WorkerParserCasesWorkerFailureClassCasesStatus struct {
	Integer *int
	String  *string
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerParserCasesWorkerFailureClassCasesStatus) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindInt, into: &v.Integer},
		{kind: kindString, into: &v.String},
	})
}

// WorkerParserCasesWorkerFailureClassCasesFailure is
// worker_failure_class_cases_failure of WorkerParserCases's model.
type WorkerParserCasesWorkerFailureClassCasesFailure struct {
	Name       *string                                          `json:"name,omitempty"`
	StopReason *string                                          `json:"stopReason,omitempty"`
	Aborted    *bool                                            `json:"aborted,omitempty"`
	Status     *WorkerParserCasesWorkerFailureClassCasesStatus  `json:"status,omitempty"`
	Salvage    *[]string                                        `json:"salvage,omitempty"`
	Verdict    *WorkerParserCasesWorkerFailureClassCasesVerdict `json:"verdict,omitempty"`
}

// WorkerParserCasesRefused is refused of WorkerParserCases's model.
type WorkerParserCasesRefused struct {
	Why        string                                          `json:"why"`
	Motivation WorkerParserCasesMotivation                     `json:"motivation"`
	Text       string                                          `json:"text"`
	Category   *string                                         `json:"category,omitempty"`
	EntityType *string                                         `json:"entityType,omitempty"`
	Reply      WorkerParserCasesReply                          `json:"reply"`
	Count      *WorkerParserCasesCount                         `json:"count,omitempty"`
	CountCalls *int                                            `json:"countCalls,omitempty"`
	Calls      int                                             `json:"calls"`
	Refused    WorkerParserCasesWorkerFailureClassCasesFailure `json:"refused"`
}

// WorkerParserCasesCasesItem is cases_item of WorkerParserCases's model: one
// of its members, the field of the one it is set.
type WorkerParserCasesCasesItem struct {
	Read    *WorkerParserCasesRead
	Refused *WorkerParserCasesRefused
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerParserCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "motivation", "text", "reply", "calls", "read"}, stated: []string{"why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls", "calls", "read"}, into: &v.Read},
		{kind: kindObject, required: []string{"why", "motivation", "text", "reply", "calls", "refused"}, stated: []string{"why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls", "calls", "refused"}, into: &v.Refused},
	})
}

// WorkerParserCases is the table, as its schema's model states it.
type WorkerParserCases struct {
	Comment string                       `json:"$comment"`
	Cases   []WorkerParserCasesCasesItem `json:"cases"`
}

// WorkerPromptCasesOptions is options of WorkerPromptCases's model.
type WorkerPromptCasesOptions struct {
	NumPredict  int     `json:"num_predict"`
	NumCtx      int     `json:"num_ctx"`
	Temperature float64 `json:"temperature"`
}

// WorkerPromptCasesOllama is ollama of WorkerPromptCases's model.
type WorkerPromptCasesOllama struct {
	Provider      string                   `json:"provider"`
	ContextLength int                      `json:"contextLength"`
	Options       WorkerPromptCasesOptions `json:"options"`
}

// WorkerPromptCasesAnthropic is anthropic of WorkerPromptCases's model.
type WorkerPromptCasesAnthropic struct {
	Provider        string `json:"provider"`
	MaxInputTokens  int    `json:"maxInputTokens"`
	MaxOutputTokens int    `json:"maxOutputTokens"`
	MaxTokens       int    `json:"maxTokens"`
	Stream          bool   `json:"stream"`
}

// WorkerPromptCasesRequestsItem is requests_item of WorkerPromptCases's
// model: one of its members, the field of the one it is set.
type WorkerPromptCasesRequestsItem struct {
	Ollama    *WorkerPromptCasesOllama
	Anthropic *WorkerPromptCasesAnthropic
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerPromptCasesRequestsItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"provider", "contextLength", "options"}, stated: []string{"provider", "contextLength", "options"}, fixed: map[string]string{"provider": "\"ollama\""}, into: &v.Ollama},
		{kind: kindObject, required: []string{"provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"}, stated: []string{"provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"}, fixed: map[string]string{"provider": "\"anthropic\""}, into: &v.Anthropic},
	})
}

// WorkerPromptCasesMark is mark of WorkerPromptCases's model.
type WorkerPromptCasesMark struct {
	Why      string                          `json:"why"`
	Name     string                          `json:"name"`
	Job      string                          `json:"job"`
	Params   json.RawMessage                 `json:"params"`
	Schema   json.RawMessage                 `json:"schema,omitempty"`
	Asks     string                          `json:"asks"`
	About    *string                         `json:"about,omitempty"`
	Piece    string                          `json:"piece"`
	Prompt   string                          `json:"prompt"`
	Requests []WorkerPromptCasesRequestsItem `json:"requests"`
}

// WorkerPromptCasesRepair is repair of WorkerPromptCases's model.
type WorkerPromptCasesRepair struct {
	Error  string `json:"error"`
	Source string `json:"source"`
}

// WorkerPromptCasesYield is yield of WorkerPromptCases's model.
type WorkerPromptCasesYield struct {
	Why      string                          `json:"why"`
	Name     string                          `json:"name"`
	Job      string                          `json:"job"`
	Params   json.RawMessage                 `json:"params"`
	Repair   *WorkerPromptCasesRepair        `json:"repair,omitempty"`
	Piece    string                          `json:"piece"`
	Prompt   string                          `json:"prompt"`
	Requests []WorkerPromptCasesRequestsItem `json:"requests"`
}

// WorkerPromptCasesCasesItem is cases_item of WorkerPromptCases's model: one
// of its members, the field of the one it is set.
type WorkerPromptCasesCasesItem struct {
	Mark  *WorkerPromptCasesMark
	Yield *WorkerPromptCasesYield
}

// UnmarshalJSON reads v as the one of its members raw is.
func (v *WorkerPromptCasesCasesItem) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, required: []string{"why", "name", "job", "params", "asks", "piece", "prompt", "requests"}, stated: []string{"why", "name", "job", "params", "schema", "asks", "about", "piece", "prompt", "requests"}, fixed: map[string]string{"job": "\"mark\""}, into: &v.Mark},
		{kind: kindObject, required: []string{"why", "name", "job", "params", "piece", "prompt", "requests"}, stated: []string{"why", "name", "job", "params", "repair", "piece", "prompt", "requests"}, fixed: map[string]string{"job": "\"yield\""}, into: &v.Yield},
	})
}

// WorkerPromptCases is the table, as its schema's model states it.
type WorkerPromptCases struct {
	Comment string                       `json:"$comment"`
	Cases   []WorkerPromptCasesCasesItem `json:"cases"`
}
