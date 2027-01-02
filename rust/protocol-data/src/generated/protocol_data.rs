// Generated from Protocol's printed tree: its tables' models, its schemas, OpenAPI documents and conformance corpus; do not edit.
// Regenerate: make generate (codegen/lib/loaders/rust.ml)
#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsBuilderCasesUnstated {
    pub cases: Vec<String>,
    pub resources: Vec<String>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum AnnotationsBuilderCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl AnnotationsBuilderCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            AnnotationsBuilderCasesMotivation::Assessing => "assessing",
            AnnotationsBuilderCasesMotivation::Commenting => "commenting",
            AnnotationsBuilderCasesMotivation::Highlighting => "highlighting",
            AnnotationsBuilderCasesMotivation::Linking => "linking",
            AnnotationsBuilderCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsBuilderCasesTextBuilt {
    pub why: String,
    pub text: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: AnnotationsBuilderCasesMotivation,
    pub span: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<Value>,
    pub annotation: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsBuilderCasesSpan {
    pub start: f64,
    pub end: f64,
    pub exact: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub prefix: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub suffix: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsBuilderCasesTextRefused {
    pub why: String,
    pub text: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: AnnotationsBuilderCasesMotivation,
    pub span: AnnotationsBuilderCasesSpan,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<Value>,
    pub refused: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsBuilderCasesPdfBuilt {
    pub why: String,
    pub anchored: Value,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: AnnotationsBuilderCasesMotivation,
    pub span: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<Value>,
    pub annotation: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsBuilderCasesPdfRefused {
    pub why: String,
    pub anchored: Value,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: AnnotationsBuilderCasesMotivation,
    pub span: AnnotationsBuilderCasesSpan,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<Value>,
    pub refused: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum AnnotationsBuilderCasesCasesItem {
    TextBuilt(AnnotationsBuilderCasesTextBuilt),
    TextRefused(AnnotationsBuilderCasesTextRefused),
    PdfBuilt(AnnotationsBuilderCasesPdfBuilt),
    PdfRefused(AnnotationsBuilderCasesPdfRefused),
}

impl AnnotationsBuilderCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why",
                "text",
                "resourceId",
                "motivation",
                "span",
                "annotation",
            ],
            allowed: Some(&[
                "why",
                "text",
                "resourceId",
                "motivation",
                "span",
                "body",
                "annotation",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "text", "resourceId", "motivation", "span", "refused"],
            allowed: Some(&[
                "why",
                "text",
                "resourceId",
                "motivation",
                "span",
                "body",
                "refused",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why",
                "anchored",
                "resourceId",
                "motivation",
                "span",
                "annotation",
            ],
            allowed: Some(&[
                "why",
                "anchored",
                "resourceId",
                "motivation",
                "span",
                "body",
                "annotation",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why",
                "anchored",
                "resourceId",
                "motivation",
                "span",
                "refused",
            ],
            allowed: Some(&[
                "why",
                "anchored",
                "resourceId",
                "motivation",
                "span",
                "body",
                "refused",
            ]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    AnnotationsBuilderCasesCasesItem,
    TextBuilt,
    TextRefused,
    PdfBuilt,
    PdfRefused,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsBuilderCasesResourcesItem {
    pub why: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: AnnotationsBuilderCasesMotivation,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<Value>,
    pub annotation: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsBuilderCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub unstated: AnnotationsBuilderCasesUnstated,
    pub builders: Vec<String>,
    pub cases: Vec<AnnotationsBuilderCasesCasesItem>,
    pub resources: Vec<AnnotationsBuilderCasesResourcesItem>,
}

/// `specs/src/annotations/builder-cases.json`, read as `AnnotationsBuilderCases`.
pub fn annotations_builder_cases(root: &Path) -> Result<AnnotationsBuilderCases, Error> {
    read(root, "specs/src/annotations/builder-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum AnnotationsIdCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl AnnotationsIdCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            AnnotationsIdCasesMotivation::Assessing => "assessing",
            AnnotationsIdCasesMotivation::Commenting => "commenting",
            AnnotationsIdCasesMotivation::Highlighting => "highlighting",
            AnnotationsIdCasesMotivation::Linking => "linking",
            AnnotationsIdCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsIdCasesDerived {
    pub why: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: AnnotationsIdCasesMotivation,
    pub anchor: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<Value>,
    pub id: String,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct AnnotationsIdCasesRefusedRefused;

constant!(AnnotationsIdCasesRefusedRefused, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsIdCasesRefused {
    pub why: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: AnnotationsIdCasesMotivation,
    pub anchor: String,
    pub body: Value,
    pub refused: AnnotationsIdCasesRefusedRefused,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum AnnotationsIdCasesCasesItem {
    Derived(AnnotationsIdCasesDerived),
    Refused(AnnotationsIdCasesRefused),
}

impl AnnotationsIdCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "resourceId", "motivation", "anchor", "id"],
            allowed: Some(&["why", "resourceId", "motivation", "anchor", "body", "id"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why",
                "resourceId",
                "motivation",
                "anchor",
                "body",
                "refused",
            ],
            allowed: Some(&[
                "why",
                "resourceId",
                "motivation",
                "anchor",
                "body",
                "refused",
            ]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(AnnotationsIdCasesCasesItem, Derived, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsIdCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<AnnotationsIdCasesCasesItem>,
}

/// `specs/src/annotations/id-cases.json`, read as `AnnotationsIdCases`.
pub fn annotations_id_cases(root: &Path) -> Result<AnnotationsIdCases, Error> {
    read(root, "specs/src/annotations/id-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum AnnotationsMediaFragmentCasesUnit {
    #[serde(rename = "pixel")]
    Pixel,
    #[serde(rename = "percent")]
    Percent,
}

impl AnnotationsMediaFragmentCasesUnit {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            AnnotationsMediaFragmentCasesUnit::Pixel => "pixel",
            AnnotationsMediaFragmentCasesUnit::Percent => "percent",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsMediaFragmentCasesRegion {
    pub unit: AnnotationsMediaFragmentCasesUnit,
    pub x: i64,
    pub y: i64,
    pub width: i64,
    pub height: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsMediaFragmentCasesFound {
    pub start: f64,
    #[serde(deserialize_with = "nullable")]
    pub end: Option<f64>,
    #[serde(deserialize_with = "nullable")]
    pub region: Option<AnnotationsMediaFragmentCasesRegion>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsMediaFragmentCasesReadItem {
    pub why: String,
    pub fragment: String,
    #[serde(deserialize_with = "nullable")]
    pub found: Option<AnnotationsMediaFragmentCasesFound>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsMediaFragmentCasesWrittenItem {
    pub why: String,
    pub start: f64,
    pub end: f64,
    #[serde(deserialize_with = "nullable")]
    pub fragment: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsMediaFragmentCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub read: Vec<AnnotationsMediaFragmentCasesReadItem>,
    pub written: Vec<AnnotationsMediaFragmentCasesWrittenItem>,
}

/// `specs/src/annotations/media-fragment-cases.json`, read as `AnnotationsMediaFragmentCases`.
pub fn annotations_media_fragment_cases(
    root: &Path,
) -> Result<AnnotationsMediaFragmentCases, Error> {
    read(root, "specs/src/annotations/media-fragment-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfFragmentCasesPdfCoordinate {
    pub page: i64,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfFragmentCasesReadItem {
    pub why: String,
    pub selector: Value,
    #[serde(deserialize_with = "nullable")]
    pub rectangle: Option<AnnotationsPdfFragmentCasesPdfCoordinate>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfFragmentCasesWritten {
    pub why: String,
    pub rectangle: AnnotationsPdfFragmentCasesPdfCoordinate,
    pub selector: Value,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct AnnotationsPdfFragmentCasesRefusedRefused;

constant!(AnnotationsPdfFragmentCasesRefusedRefused, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfFragmentCasesRefused {
    pub why: String,
    pub rectangle: Value,
    pub refused: AnnotationsPdfFragmentCasesRefusedRefused,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum AnnotationsPdfFragmentCasesWrittenItem {
    Written(AnnotationsPdfFragmentCasesWritten),
    Refused(AnnotationsPdfFragmentCasesRefused),
}

impl AnnotationsPdfFragmentCasesWrittenItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "rectangle", "selector"],
            allowed: Some(&["why", "rectangle", "selector"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "rectangle", "refused"],
            allowed: Some(&["why", "rectangle", "refused"]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(AnnotationsPdfFragmentCasesWrittenItem, Written, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfFragmentCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub functions: Vec<String>,
    pub read: Vec<AnnotationsPdfFragmentCasesReadItem>,
    pub written: Vec<AnnotationsPdfFragmentCasesWrittenItem>,
}

/// `specs/src/annotations/pdf-fragment-cases.json`, read as `AnnotationsPdfFragmentCases`.
pub fn annotations_pdf_fragment_cases(root: &Path) -> Result<AnnotationsPdfFragmentCases, Error> {
    read(root, "specs/src/annotations/pdf-fragment-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfLocateCasesSpan {
    pub start: i64,
    pub end: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfLocateCasesPdfCoordinate {
    pub page: i64,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfLocateCasesCasesItem {
    pub why: String,
    pub anchored: Value,
    pub span: AnnotationsPdfLocateCasesSpan,
    pub overlapping: Vec<Value>,
    pub rects: Vec<AnnotationsPdfLocateCasesPdfCoordinate>,
    pub fragments: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfLocateCasesClaimsItem {
    pub why: String,
    pub text: String,
    pub claim: String,
    pub spans: Vec<AnnotationsPdfLocateCasesSpan>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfLocateCasesLanded {
    pub page: i64,
    pub x: f64,
    pub y: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfLocateCasesLandingItem {
    pub why: String,
    pub text: String,
    pub items: Vec<Value>,
    pub claim: String,
    pub landed: AnnotationsPdfLocateCasesLanded,
    #[serde(deserialize_with = "nullable")]
    pub span: Option<AnnotationsPdfLocateCasesSpan>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsPdfLocateCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<AnnotationsPdfLocateCasesCasesItem>,
    pub claims: Vec<AnnotationsPdfLocateCasesClaimsItem>,
    pub landing: Vec<AnnotationsPdfLocateCasesLandingItem>,
}

/// `specs/src/annotations/pdf-locate-cases.json`, read as `AnnotationsPdfLocateCases`.
pub fn annotations_pdf_locate_cases(root: &Path) -> Result<AnnotationsPdfLocateCases, Error> {
    read(root, "specs/src/annotations/pdf-locate-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsReaderCasesReads {
    #[serde(rename = "bodySource")]
    #[serde(deserialize_with = "nullable")]
    pub body_source: Option<String>,
    #[serde(rename = "isBodyResolved")]
    pub is_body_resolved: bool,
    #[serde(rename = "targetSource")]
    pub target_source: String,
    #[serde(rename = "targetSelector")]
    #[serde(deserialize_with = "nullable")]
    pub target_selector: Option<Value>,
    #[serde(rename = "isHighlight")]
    pub is_highlight: bool,
    #[serde(rename = "isReference")]
    pub is_reference: bool,
    #[serde(rename = "isAssessment")]
    pub is_assessment: bool,
    #[serde(rename = "isComment")]
    pub is_comment: bool,
    #[serde(rename = "isTag")]
    pub is_tag: bool,
    #[serde(rename = "commentText")]
    #[serde(deserialize_with = "nullable")]
    pub comment_text: Option<String>,
    #[serde(rename = "isStubReference")]
    pub is_stub_reference: bool,
    #[serde(rename = "isResolvedReference")]
    pub is_resolved_reference: bool,
    #[serde(rename = "exactText")]
    pub exact_text: String,
    #[serde(rename = "annotationExactText")]
    pub annotation_exact_text: String,
    #[serde(rename = "textQuoteSelector")]
    #[serde(deserialize_with = "nullable")]
    pub text_quote_selector: Option<Value>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "tagCategory")]
    #[serde(deserialize_with = "nullable")]
    pub tag_category: Option<String>,
    #[serde(rename = "tagSchemaId")]
    #[serde(deserialize_with = "nullable")]
    pub tag_schema_id: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsReaderCasesCasesItem {
    pub why: String,
    pub annotation: Value,
    pub reads: AnnotationsReaderCasesReads,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsReaderCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub readers: Vec<String>,
    pub cases: Vec<AnnotationsReaderCasesCasesItem>,
}

/// `specs/src/annotations/reader-cases.json`, read as `AnnotationsReaderCases`.
pub fn annotations_reader_cases(root: &Path) -> Result<AnnotationsReaderCases, Error> {
    read(root, "specs/src/annotations/reader-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsReconcileCasesCasesItem {
    pub why: String,
    pub text: String,
    pub quoted: Value,
    #[serde(deserialize_with = "nullable")]
    pub reconciled: Option<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsReconcileCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<AnnotationsReconcileCasesCasesItem>,
}

/// `specs/src/annotations/reconcile-cases.json`, read as `AnnotationsReconcileCases`.
pub fn annotations_reconcile_cases(root: &Path) -> Result<AnnotationsReconcileCases, Error> {
    read(root, "specs/src/annotations/reconcile-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsRegionCasesRect {
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsRegionCasesCircle {
    pub cx: f64,
    pub cy: f64,
    pub r: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsRegionCasesPointsItem {
    pub x: f64,
    pub y: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsRegionCasesPolygon {
    pub points: Vec<AnnotationsRegionCasesPointsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum AnnotationsRegionCasesShape {
    Rect(AnnotationsRegionCasesRect),
    Circle(AnnotationsRegionCasesCircle),
    Polygon(AnnotationsRegionCasesPolygon),
}

impl AnnotationsRegionCasesShape {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["x", "y", "width", "height"],
            allowed: Some(&["x", "y", "width", "height"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["cx", "cy", "r"],
            allowed: Some(&["cx", "cy", "r"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["points"],
            allowed: Some(&["points"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(AnnotationsRegionCasesShape, Rect, Circle, Polygon);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsRegionCasesShapesItem {
    pub why: String,
    pub svg: String,
    #[serde(deserialize_with = "nullable")]
    pub shape: Option<AnnotationsRegionCasesShape>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsRegionCasesWrittenItem {
    pub why: String,
    pub shape: AnnotationsRegionCasesShape,
    pub svg: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsRegionCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub shapes: Vec<AnnotationsRegionCasesShapesItem>,
    pub written: Vec<AnnotationsRegionCasesWrittenItem>,
}

/// `specs/src/annotations/region-cases.json`, read as `AnnotationsRegionCases`.
pub fn annotations_region_cases(root: &Path) -> Result<AnnotationsRegionCases, Error> {
    read(root, "specs/src/annotations/region-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsSvgSizeCasesSize {
    pub width: f64,
    pub height: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsSvgSizeCasesCasesItem {
    pub why: String,
    #[serde(deserialize_with = "nullable")]
    pub width: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub height: Option<String>,
    #[serde(rename = "viewBox")]
    #[serde(deserialize_with = "nullable")]
    pub view_box: Option<String>,
    pub size: AnnotationsSvgSizeCasesSize,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsSvgSizeCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<AnnotationsSvgSizeCasesCasesItem>,
}

/// `specs/src/annotations/svg-size-cases.json`, read as `AnnotationsSvgSizeCases`.
pub fn annotations_svg_size_cases(root: &Path) -> Result<AnnotationsSvgSizeCases, Error> {
    read(root, "specs/src/annotations/svg-size-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsTextUnderCasesPdfCoordinate {
    pub page: i64,
    pub x: f64,
    pub y: f64,
    pub width: f64,
    pub height: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsTextUnderCasesAnswered {
    pub why: String,
    pub anchored: Value,
    pub rect: AnnotationsTextUnderCasesPdfCoordinate,
    pub under: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsTextUnderCasesRefused {
    pub why: String,
    pub anchored: Value,
    pub rect: AnnotationsTextUnderCasesPdfCoordinate,
    pub refused: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum AnnotationsTextUnderCasesCasesItem {
    Answered(AnnotationsTextUnderCasesAnswered),
    Refused(AnnotationsTextUnderCasesRefused),
}

impl AnnotationsTextUnderCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "anchored", "rect", "under"],
            allowed: Some(&["why", "anchored", "rect", "under"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "anchored", "rect", "refused"],
            allowed: Some(&["why", "anchored", "rect", "refused"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(AnnotationsTextUnderCasesCasesItem, Answered, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct AnnotationsTextUnderCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<AnnotationsTextUnderCasesCasesItem>,
}

/// `specs/src/annotations/text-under-cases.json`, read as `AnnotationsTextUnderCases`.
pub fn annotations_text_under_cases(root: &Path) -> Result<AnnotationsTextUnderCases, Error> {
    read(root, "specs/src/annotations/text-under-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ArchivistAcceptCasesRepresentationRel {
    #[serde(rename = "display")]
    Display,
    #[serde(rename = "source")]
    Source,
    #[serde(rename = "thumbnail")]
    Thumbnail,
    #[serde(rename = "preview")]
    Preview,
    #[serde(rename = "optimized")]
    Optimized,
    #[serde(rename = "anchored-text")]
    AnchoredText,
    #[serde(rename = "other")]
    Other,
}

impl ArchivistAcceptCasesRepresentationRel {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ArchivistAcceptCasesRepresentationRel::Display => "display",
            ArchivistAcceptCasesRepresentationRel::Source => "source",
            ArchivistAcceptCasesRepresentationRel::Thumbnail => "thumbnail",
            ArchivistAcceptCasesRepresentationRel::Preview => "preview",
            ArchivistAcceptCasesRepresentationRel::Optimized => "optimized",
            ArchivistAcceptCasesRepresentationRel::AnchoredText => "anchored-text",
            ArchivistAcceptCasesRepresentationRel::Other => "other",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAcceptCasesRepresentationsItem {
    pub name: String,
    pub rel: ArchivistAcceptCasesRepresentationRel,
    #[serde(rename = "mediaType")]
    pub media_type: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAcceptCasesGiven {
    pub given: String,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ArchivistAcceptCasesDescribedDescribed;

constant!(ArchivistAcceptCasesDescribedDescribed, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAcceptCasesDescribed {
    pub described: ArchivistAcceptCasesDescribedDescribed,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ArchivistAcceptCasesRepresentationNotAcceptableCode {
    #[serde(rename = "not-yet")]
    NotYet,
    #[serde(rename = "no-such-type")]
    NoSuchType,
}

impl ArchivistAcceptCasesRepresentationNotAcceptableCode {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ArchivistAcceptCasesRepresentationNotAcceptableCode::NotYet => "not-yet",
            ArchivistAcceptCasesRepresentationNotAcceptableCode::NoSuchType => "no-such-type",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAcceptCasesRefused {
    pub refused: ArchivistAcceptCasesRepresentationNotAcceptableCode,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ArchivistAcceptCasesAnswer {
    Given(ArchivistAcceptCasesGiven),
    Described(ArchivistAcceptCasesDescribed),
    Refused(ArchivistAcceptCasesRefused),
}

impl ArchivistAcceptCasesAnswer {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["given"],
            allowed: Some(&["given"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["described"],
            allowed: Some(&["described"]),
            fixed: &[("described", &[Literal::Boolean(true)])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["refused"],
            allowed: Some(&["refused"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ArchivistAcceptCasesAnswer, Given, Described, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAcceptCasesCasesItem {
    pub why: String,
    pub representations: Vec<ArchivistAcceptCasesRepresentationsItem>,
    pub accept: Vec<String>,
    pub answer: ArchivistAcceptCasesAnswer,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAcceptCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ArchivistAcceptCasesCasesItem>,
}

/// `specs/src/archivist/accept-cases.json`, read as `ArchivistAcceptCases`.
pub fn archivist_accept_cases(root: &Path) -> Result<ArchivistAcceptCases, Error> {
    read(root, "specs/src/archivist/accept-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAskCasesAsked {
    pub operation: String,
    #[serde(rename = "userId")]
    pub user_id: String,
    pub payload: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAskCasesRecordedItem {
    pub r#type: String,
    #[serde(rename = "userId")]
    pub user_id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub instrument: Option<Value>,
    pub payload: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAskCasesRecorded {
    pub recorded: Vec<ArchivistAskCasesRecordedItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAskCasesRefused {
    pub refusal: String,
    pub filled: BTreeMap<String, String>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ArchivistAskCasesComesTo {
    Recorded(ArchivistAskCasesRecorded),
    Refused(ArchivistAskCasesRefused),
}

impl ArchivistAskCasesComesTo {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["recorded"],
            allowed: Some(&["recorded"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["refusal", "filled"],
            allowed: Some(&["refusal", "filled"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ArchivistAskCasesComesTo, Recorded, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAskCasesCasesItem {
    pub why: String,
    pub events: Vec<Value>,
    pub asked: ArchivistAskCasesAsked,
    #[serde(rename = "comesTo")]
    pub comes_to: ArchivistAskCasesComesTo,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistAskCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub resources: Vec<Value>,
    pub cases: Vec<ArchivistAskCasesCasesItem>,
}

/// `specs/src/archivist/ask-cases.json`, read as `ArchivistAskCases`.
pub fn archivist_ask_cases(root: &Path) -> Result<ArchivistAskCases, Error> {
    read(root, "specs/src/archivist/ask-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistConversationFileCasesMessagesItem {
    pub why: String,
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    #[serde(rename = "turnId")]
    pub turn_id: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ArchivistConversationFileCasesGivenTextKind {
    #[serde(rename = "instructions")]
    Instructions,
    #[serde(rename = "tool-definitions")]
    ToolDefinitions,
}

impl ArchivistConversationFileCasesGivenTextKind {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ArchivistConversationFileCasesGivenTextKind::Instructions => "instructions",
            ArchivistConversationFileCasesGivenTextKind::ToolDefinitions => "tool-definitions",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistConversationFileCasesGivenItem {
    pub why: String,
    #[serde(rename = "madeAs")]
    pub made_as: ArchivistConversationFileCasesGivenTextKind,
    pub sent: String,
    pub kept: String,
    pub name: String,
    pub format: String,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistConversationFileCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub messages: Vec<ArchivistConversationFileCasesMessagesItem>,
    pub given: Vec<ArchivistConversationFileCasesGivenItem>,
}

/// `specs/src/archivist/conversation-file-cases.json`, read as `ArchivistConversationFileCases`.
pub fn archivist_conversation_file_cases(
    root: &Path,
) -> Result<ArchivistConversationFileCases, Error> {
    read(root, "specs/src/archivist/conversation-file-cases.json")
}

/// `specs/src/archivist/default-entity-types.json`, read as `types::ArchivistDefaultEntityTypes`.
pub fn archivist_default_entity_types(
    root: &Path,
) -> Result<types::ArchivistDefaultEntityTypes, Error> {
    read(root, "specs/src/archivist/default-entity-types.json")
}

/// `specs/src/archivist/derived.json`, read as `types::ArchivistDerived`.
pub fn archivist_derived(root: &Path) -> Result<types::ArchivistDerived, Error> {
    read(root, "specs/src/archivist/derived.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistEventRuleCasesView {
    pub view: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistEventRuleCasesVocabulary {
    #[serde(rename = "entityTypes")]
    pub entity_types: Value,
    #[serde(rename = "tagSchemas")]
    pub tag_schemas: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistEventRuleCasesConversation {
    pub conversation: Value,
    pub runs: Vec<Value>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ArchivistEventRuleCasesMisfitDoesNotFit;

constant!(ArchivistEventRuleCasesMisfitDoesNotFit, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistEventRuleCasesMisfit {
    #[serde(rename = "doesNotFit")]
    pub does_not_fit: ArchivistEventRuleCasesMisfitDoesNotFit,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ArchivistEventRuleCasesComesTo {
    View(ArchivistEventRuleCasesView),
    Vocabulary(ArchivistEventRuleCasesVocabulary),
    Conversation(ArchivistEventRuleCasesConversation),
    Misfit(ArchivistEventRuleCasesMisfit),
}

impl ArchivistEventRuleCasesComesTo {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["view"],
            allowed: Some(&["view"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["entityTypes", "tagSchemas"],
            allowed: Some(&["entityTypes", "tagSchemas"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["conversation", "runs"],
            allowed: Some(&["conversation", "runs"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["doesNotFit"],
            allowed: Some(&["doesNotFit"]),
            fixed: &[("doesNotFit", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(
    ArchivistEventRuleCasesComesTo,
    View,
    Vocabulary,
    Conversation,
    Misfit,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistEventRuleCasesCasesItem {
    pub why: String,
    pub events: Vec<Value>,
    #[serde(rename = "comesTo")]
    pub comes_to: ArchivistEventRuleCasesComesTo,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistEventRuleCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ArchivistEventRuleCasesCasesItem>,
}

/// `specs/src/archivist/event-rule-cases.json`, read as `ArchivistEventRuleCases`.
pub fn archivist_event_rule_cases(root: &Path) -> Result<ArchivistEventRuleCases, Error> {
    read(root, "specs/src/archivist/event-rule-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistExampleCasesContentItem {
    pub path: String,
    pub text: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistExampleCasesFilesItem {
    pub path: String,
    pub text: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub value: Option<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistExampleCasesDerivedItem {
    pub path: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistExampleCasesConversationsItem {
    pub conversation: Value,
    pub runs: Vec<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistExampleCasesCasesItem {
    pub why: String,
    pub content: Vec<ArchivistExampleCasesContentItem>,
    pub files: Vec<ArchivistExampleCasesFilesItem>,
    pub derived: Vec<ArchivistExampleCasesDerivedItem>,
    pub conversations: Vec<ArchivistExampleCasesConversationsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistExampleCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ArchivistExampleCasesCasesItem>,
}

/// `specs/src/archivist/example-cases.json`, read as `ArchivistExampleCases`.
pub fn archivist_example_cases(root: &Path) -> Result<ArchivistExampleCases, Error> {
    read(root, "specs/src/archivist/example-cases.json")
}

/// `specs/src/archivist/layout.json`, read as `types::ArchivistLayout`.
pub fn archivist_layout(root: &Path) -> Result<types::ArchivistLayout, Error> {
    read(root, "specs/src/archivist/layout.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanAskCasesArchivistAskCasesAsked {
    pub operation: String,
    #[serde(rename = "userId")]
    pub user_id: String,
    pub payload: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanAskCasesArchivistAskCasesRecordedItem {
    pub r#type: String,
    #[serde(rename = "userId")]
    pub user_id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub instrument: Option<Value>,
    pub payload: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanAskCasesRecorded {
    pub recorded: Vec<ArchivistLeanAskCasesArchivistAskCasesRecordedItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanAskCasesRefused {
    pub refusal: String,
    pub filled: BTreeMap<String, String>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ArchivistLeanAskCasesArchivistAskCasesComesTo {
    Recorded(ArchivistLeanAskCasesRecorded),
    Refused(ArchivistLeanAskCasesRefused),
}

impl ArchivistLeanAskCasesArchivistAskCasesComesTo {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["recorded"],
            allowed: Some(&["recorded"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["refusal", "filled"],
            allowed: Some(&["refusal", "filled"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    ArchivistLeanAskCasesArchivistAskCasesComesTo,
    Recorded,
    Refused,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanAskCasesCasesItem {
    pub why: String,
    pub axioms: Vec<String>,
    pub events: Vec<Value>,
    pub asked: ArchivistLeanAskCasesArchivistAskCasesAsked,
    #[serde(rename = "comesTo")]
    pub comes_to: ArchivistLeanAskCasesArchivistAskCasesComesTo,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanAskCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ArchivistLeanAskCasesCasesItem>,
}

/// `specs/src/archivist/lean-ask-cases.json`, read as `ArchivistLeanAskCases`.
pub fn archivist_lean_ask_cases(root: &Path) -> Result<ArchivistLeanAskCases, Error> {
    read(root, "specs/src/archivist/lean-ask-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanEventRuleCasesView {
    pub view: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanEventRuleCasesVocabulary {
    #[serde(rename = "entityTypes")]
    pub entity_types: Value,
    #[serde(rename = "tagSchemas")]
    pub tag_schemas: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanEventRuleCasesConversation {
    pub conversation: Value,
    pub runs: Vec<Value>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ArchivistLeanEventRuleCasesMisfitDoesNotFit;

constant!(ArchivistLeanEventRuleCasesMisfitDoesNotFit, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanEventRuleCasesMisfit {
    #[serde(rename = "doesNotFit")]
    pub does_not_fit: ArchivistLeanEventRuleCasesMisfitDoesNotFit,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo {
    View(ArchivistLeanEventRuleCasesView),
    Vocabulary(ArchivistLeanEventRuleCasesVocabulary),
    Conversation(ArchivistLeanEventRuleCasesConversation),
    Misfit(ArchivistLeanEventRuleCasesMisfit),
}

impl ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["view"],
            allowed: Some(&["view"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["entityTypes", "tagSchemas"],
            allowed: Some(&["entityTypes", "tagSchemas"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["conversation", "runs"],
            allowed: Some(&["conversation", "runs"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["doesNotFit"],
            allowed: Some(&["doesNotFit"]),
            fixed: &[("doesNotFit", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(
    ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo,
    View,
    Vocabulary,
    Conversation,
    Misfit,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanEventRuleCasesCasesItem {
    pub why: String,
    pub axioms: Vec<String>,
    pub events: Vec<Value>,
    #[serde(rename = "comesTo")]
    pub comes_to: ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistLeanEventRuleCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ArchivistLeanEventRuleCasesCasesItem>,
}

/// `specs/src/archivist/lean-event-rule-cases.json`, read as `ArchivistLeanEventRuleCases`.
pub fn archivist_lean_event_rule_cases(root: &Path) -> Result<ArchivistLeanEventRuleCases, Error> {
    read(root, "specs/src/archivist/lean-event-rule-cases.json")
}

/// `specs/src/archivist/messages.json`, read as `types::ArchivistMessages`.
pub fn archivist_messages(root: &Path) -> Result<types::ArchivistMessages, Error> {
    read(root, "specs/src/archivist/messages.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistShardCasesCasesItem {
    pub why: String,
    pub key: String,
    pub shard: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ArchivistShardCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ArchivistShardCasesCasesItem>,
}

/// `specs/src/archivist/shard-cases.json`, read as `ArchivistShardCases`.
pub fn archivist_shard_cases(root: &Path) -> Result<ArchivistShardCases, Error> {
    read(root, "specs/src/archivist/shard-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum BusAnswerCasesOperationName {
    #[serde(rename = "bind:update-body")]
    BindUpdateBody,
    #[serde(rename = "browse:resource-requested")]
    BrowseResourceRequested,
    #[serde(rename = "browse:resources-requested")]
    BrowseResourcesRequested,
    #[serde(rename = "browse:annotation-requested")]
    BrowseAnnotationRequested,
    #[serde(rename = "browse:annotation-history-requested")]
    BrowseAnnotationHistoryRequested,
    #[serde(rename = "browse:events-requested")]
    BrowseEventsRequested,
    #[serde(rename = "browse:entity-types-requested")]
    BrowseEntityTypesRequested,
    #[serde(rename = "browse:tag-schemas-requested")]
    BrowseTagSchemasRequested,
    #[serde(rename = "browse:engines-requested")]
    BrowseEnginesRequested,
    #[serde(rename = "browse:profiles-requested")]
    BrowseProfilesRequested,
    #[serde(rename = "browse:kb-requested")]
    BrowseKbRequested,
    #[serde(rename = "browse:directory-requested")]
    BrowseDirectoryRequested,
    #[serde(rename = "browse:conversations-requested")]
    BrowseConversationsRequested,
    #[serde(rename = "frame:add-entity-type")]
    FrameAddEntityType,
    #[serde(rename = "frame:add-tag-schema")]
    FrameAddTagSchema,
    #[serde(rename = "gather:requested")]
    GatherRequested,
    #[serde(rename = "gather:resource-requested")]
    GatherResourceRequested,
    #[serde(rename = "gather:summary-requested")]
    GatherSummaryRequested,
    #[serde(rename = "gather:referenced-by-requested")]
    GatherReferencedByRequested,
    #[serde(rename = "gather:limits-requested")]
    GatherLimitsRequested,
    #[serde(rename = "job:create")]
    JobCreate,
    #[serde(rename = "job:ask")]
    JobAsk,
    #[serde(rename = "job:status-requested")]
    JobStatusRequested,
    #[serde(rename = "job:list-requested")]
    JobListRequested,
    #[serde(rename = "job:take")]
    JobTake,
    #[serde(rename = "job:claim")]
    JobClaim,
    #[serde(rename = "job:settle")]
    JobSettle,
    #[serde(rename = "job:cancel-requested")]
    JobCancelRequested,
    #[serde(rename = "job:register-workers")]
    JobRegisterWorkers,
    #[serde(rename = "job:workers-requested")]
    JobWorkersRequested,
    #[serde(rename = "job:append")]
    JobAppend,
    #[serde(rename = "conversation:start-run")]
    ConversationStartRun,
    #[serde(rename = "conversation:call-tools")]
    ConversationCallTools,
    #[serde(rename = "conversation:return-tool")]
    ConversationReturnTool,
    #[serde(rename = "conversation:end-run")]
    ConversationEndRun,
    #[serde(rename = "mark:create-request")]
    MarkCreateRequest,
    #[serde(rename = "mark:commit")]
    MarkCommit,
    #[serde(rename = "mark:delete")]
    MarkDelete,
    #[serde(rename = "mark:archive")]
    MarkArchive,
    #[serde(rename = "mark:unarchive")]
    MarkUnarchive,
    #[serde(rename = "mark:update-entity-types")]
    MarkUpdateEntityTypes,
    #[serde(rename = "mark:name-conversation")]
    MarkNameConversation,
    #[serde(rename = "match:search-requested")]
    MatchSearchRequested,
    #[serde(rename = "match:resources-requested")]
    MatchResourcesRequested,
    #[serde(rename = "match:limits-requested")]
    MatchLimitsRequested,
    #[serde(rename = "weave:rebuild")]
    WeaveRebuild,
    #[serde(rename = "yield:create")]
    YieldCreate,
    #[serde(rename = "yield:clone-persist")]
    YieldClonePersist,
    #[serde(rename = "yield:update")]
    YieldUpdate,
    #[serde(rename = "yield:clone-create")]
    YieldCloneCreate,
    #[serde(rename = "yield:clone-resource-requested")]
    YieldCloneResourceRequested,
    #[serde(rename = "yield:clone-token-requested")]
    YieldCloneTokenRequested,
    #[serde(rename = "yield:add-turn")]
    YieldAddTurn,
}

impl BusAnswerCasesOperationName {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            BusAnswerCasesOperationName::BindUpdateBody => "bind:update-body",
            BusAnswerCasesOperationName::BrowseResourceRequested => "browse:resource-requested",
            BusAnswerCasesOperationName::BrowseResourcesRequested => "browse:resources-requested",
            BusAnswerCasesOperationName::BrowseAnnotationRequested => "browse:annotation-requested",
            BusAnswerCasesOperationName::BrowseAnnotationHistoryRequested => {
                "browse:annotation-history-requested"
            }
            BusAnswerCasesOperationName::BrowseEventsRequested => "browse:events-requested",
            BusAnswerCasesOperationName::BrowseEntityTypesRequested => {
                "browse:entity-types-requested"
            }
            BusAnswerCasesOperationName::BrowseTagSchemasRequested => {
                "browse:tag-schemas-requested"
            }
            BusAnswerCasesOperationName::BrowseEnginesRequested => "browse:engines-requested",
            BusAnswerCasesOperationName::BrowseProfilesRequested => "browse:profiles-requested",
            BusAnswerCasesOperationName::BrowseKbRequested => "browse:kb-requested",
            BusAnswerCasesOperationName::BrowseDirectoryRequested => "browse:directory-requested",
            BusAnswerCasesOperationName::BrowseConversationsRequested => {
                "browse:conversations-requested"
            }
            BusAnswerCasesOperationName::FrameAddEntityType => "frame:add-entity-type",
            BusAnswerCasesOperationName::FrameAddTagSchema => "frame:add-tag-schema",
            BusAnswerCasesOperationName::GatherRequested => "gather:requested",
            BusAnswerCasesOperationName::GatherResourceRequested => "gather:resource-requested",
            BusAnswerCasesOperationName::GatherSummaryRequested => "gather:summary-requested",
            BusAnswerCasesOperationName::GatherReferencedByRequested => {
                "gather:referenced-by-requested"
            }
            BusAnswerCasesOperationName::GatherLimitsRequested => "gather:limits-requested",
            BusAnswerCasesOperationName::JobCreate => "job:create",
            BusAnswerCasesOperationName::JobAsk => "job:ask",
            BusAnswerCasesOperationName::JobStatusRequested => "job:status-requested",
            BusAnswerCasesOperationName::JobListRequested => "job:list-requested",
            BusAnswerCasesOperationName::JobTake => "job:take",
            BusAnswerCasesOperationName::JobClaim => "job:claim",
            BusAnswerCasesOperationName::JobSettle => "job:settle",
            BusAnswerCasesOperationName::JobCancelRequested => "job:cancel-requested",
            BusAnswerCasesOperationName::JobRegisterWorkers => "job:register-workers",
            BusAnswerCasesOperationName::JobWorkersRequested => "job:workers-requested",
            BusAnswerCasesOperationName::JobAppend => "job:append",
            BusAnswerCasesOperationName::ConversationStartRun => "conversation:start-run",
            BusAnswerCasesOperationName::ConversationCallTools => "conversation:call-tools",
            BusAnswerCasesOperationName::ConversationReturnTool => "conversation:return-tool",
            BusAnswerCasesOperationName::ConversationEndRun => "conversation:end-run",
            BusAnswerCasesOperationName::MarkCreateRequest => "mark:create-request",
            BusAnswerCasesOperationName::MarkCommit => "mark:commit",
            BusAnswerCasesOperationName::MarkDelete => "mark:delete",
            BusAnswerCasesOperationName::MarkArchive => "mark:archive",
            BusAnswerCasesOperationName::MarkUnarchive => "mark:unarchive",
            BusAnswerCasesOperationName::MarkUpdateEntityTypes => "mark:update-entity-types",
            BusAnswerCasesOperationName::MarkNameConversation => "mark:name-conversation",
            BusAnswerCasesOperationName::MatchSearchRequested => "match:search-requested",
            BusAnswerCasesOperationName::MatchResourcesRequested => "match:resources-requested",
            BusAnswerCasesOperationName::MatchLimitsRequested => "match:limits-requested",
            BusAnswerCasesOperationName::WeaveRebuild => "weave:rebuild",
            BusAnswerCasesOperationName::YieldCreate => "yield:create",
            BusAnswerCasesOperationName::YieldClonePersist => "yield:clone-persist",
            BusAnswerCasesOperationName::YieldUpdate => "yield:update",
            BusAnswerCasesOperationName::YieldCloneCreate => "yield:clone-create",
            BusAnswerCasesOperationName::YieldCloneResourceRequested => {
                "yield:clone-resource-requested"
            }
            BusAnswerCasesOperationName::YieldCloneTokenRequested => "yield:clone-token-requested",
            BusAnswerCasesOperationName::YieldAddTurn => "yield:add-turn",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusAnswerCasesBusFrame {
    pub channel: String,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<String>,
    pub payload: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub scope: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusAnswerCasesAnswers {
    pub answers: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusAnswerCasesFails {
    pub fails: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusAnswerCasesRaises {
    pub raises: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum BusAnswerCasesHandled {
    Answers(BusAnswerCasesAnswers),
    Fails(BusAnswerCasesFails),
    Raises(BusAnswerCasesRaises),
}

impl BusAnswerCasesHandled {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["answers"],
            allowed: Some(&["answers"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["fails"],
            allowed: Some(&["fails"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["raises"],
            allowed: Some(&["raises"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(BusAnswerCasesHandled, Answers, Fails, Raises);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusAnswerCasesCasesItem {
    pub why: String,
    pub operation: BusAnswerCasesOperationName,
    pub frame: BusAnswerCasesBusFrame,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub handled: Option<BusAnswerCasesHandled>,
    #[serde(deserialize_with = "nullable")]
    pub sends: Option<BusAnswerCasesBusFrame>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusAnswerCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<BusAnswerCasesCasesItem>,
}

/// `specs/src/bus/answer-cases.json`, read as `BusAnswerCases`.
pub fn bus_answer_cases(root: &Path) -> Result<BusAnswerCases, Error> {
    read(root, "specs/src/bus/answer-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusEventIdCasesBusFrame {
    pub channel: String,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<String>,
    pub payload: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub scope: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusEventIdCasesPersisted {
    pub persisted: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusEventIdCasesReply {
    pub reply: String,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct BusEventIdCasesEphemeralEphemeral;

constant!(BusEventIdCasesEphemeralEphemeral, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusEventIdCasesEphemeral {
    pub ephemeral: BusEventIdCasesEphemeralEphemeral,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum BusEventIdCasesId {
    Persisted(BusEventIdCasesPersisted),
    Reply(BusEventIdCasesReply),
    Ephemeral(BusEventIdCasesEphemeral),
}

impl BusEventIdCasesId {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["persisted"],
            allowed: Some(&["persisted"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["reply"],
            allowed: Some(&["reply"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["ephemeral"],
            allowed: Some(&["ephemeral"]),
            fixed: &[("ephemeral", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(BusEventIdCasesId, Persisted, Reply, Ephemeral);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusEventIdCasesCasesItem {
    pub why: String,
    pub frame: BusEventIdCasesBusFrame,
    pub id: BusEventIdCasesId,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusEventIdCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<BusEventIdCasesCasesItem>,
}

/// `specs/src/bus/event-id-cases.json`, read as `BusEventIdCases`.
pub fn bus_event_id_cases(root: &Path) -> Result<BusEventIdCases, Error> {
    read(root, "specs/src/bus/event-id-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusFrameCasesBusFrame {
    pub channel: String,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<String>,
    pub payload: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub scope: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusFrameCasesDelivered {
    pub why: String,
    pub frame: BusFrameCasesBusFrame,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub read: Option<Value>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum BusFrameCasesFrameRefusalReason {
    #[serde(rename = "lacks")]
    Lacks,
    #[serde(rename = "malformed")]
    Malformed,
}

impl BusFrameCasesFrameRefusalReason {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            BusFrameCasesFrameRefusalReason::Lacks => "lacks",
            BusFrameCasesFrameRefusalReason::Malformed => "malformed",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum BusFrameCasesTold {
    #[serde(rename = "readers")]
    Readers,
    #[serde(rename = "failure-report")]
    FailureReport,
}

impl BusFrameCasesTold {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            BusFrameCasesTold::Readers => "readers",
            BusFrameCasesTold::FailureReport => "failure-report",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum BusFrameCasesPayload {
    #[serde(rename = "as it came")]
    AsItCame,
    #[serde(rename = "none")]
    None,
}

impl BusFrameCasesPayload {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            BusFrameCasesPayload::AsItCame => "as it came",
            BusFrameCasesPayload::None => "none",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum BusFrameCasesRequest {
    #[serde(rename = "fails")]
    Fails,
    #[serde(rename = "waits")]
    Waits,
}

impl BusFrameCasesRequest {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            BusFrameCasesRequest::Fails => "fails",
            BusFrameCasesRequest::Waits => "waits",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct BusFrameCasesFrameRefusedRefused;

constant!(BusFrameCasesFrameRefusedRefused, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusFrameCasesFrameRefused {
    pub why: String,
    pub frame: Value,
    pub refused: BusFrameCasesFrameRefusedRefused,
    pub member: String,
    pub reason: BusFrameCasesFrameRefusalReason,
    pub told: BusFrameCasesTold,
    pub payload: BusFrameCasesPayload,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub request: Option<BusFrameCasesRequest>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct BusFrameCasesLineRefusedRefused;

constant!(BusFrameCasesLineRefusedRefused, bool, true);

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum BusFrameCasesLineRefusedPayload {
    #[serde(rename = "none")]
    Value,
}

impl BusFrameCasesLineRefusedPayload {
    /// The one value it is.
    pub const VALUE: &'static str = "none";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusFrameCasesLineRefused {
    pub why: String,
    pub data: String,
    pub refused: BusFrameCasesLineRefusedRefused,
    pub member: String,
    pub reason: BusFrameCasesFrameRefusalReason,
    pub told: BusFrameCasesTold,
    pub payload: BusFrameCasesLineRefusedPayload,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub request: Option<BusFrameCasesRequest>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum BusFrameCasesCasesItem {
    Delivered(BusFrameCasesDelivered),
    FrameRefused(BusFrameCasesFrameRefused),
    LineRefused(BusFrameCasesLineRefused),
}

impl BusFrameCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "frame"],
            allowed: Some(&["why", "frame", "read"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why", "frame", "refused", "member", "reason", "told", "payload",
            ],
            allowed: Some(&[
                "why",
                "frame",
                "refused",
                "member",
                "reason",
                "told",
                "payload",
                "correlationId",
                "request",
            ]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why", "data", "refused", "member", "reason", "told", "payload",
            ],
            allowed: Some(&[
                "why",
                "data",
                "refused",
                "member",
                "reason",
                "told",
                "payload",
                "correlationId",
                "request",
            ]),
            fixed: &[
                ("refused", &[Literal::Boolean(true)]),
                ("payload", &[Literal::Text("none")]),
            ],
            values: None,
        }],
    ];
}

union!(BusFrameCasesCasesItem, Delivered, FrameRefused, LineRefused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusFrameCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<BusFrameCasesCasesItem>,
}

/// `specs/src/bus/frame-cases.json`, read as `BusFrameCases`.
pub fn bus_frame_cases(root: &Path) -> Result<BusFrameCases, Error> {
    read(root, "specs/src/bus/frame-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusLogCasesCasesItem {
    pub why: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub channel: Option<String>,
    pub payload: BTreeMap<String, Value>,
    pub shown: BTreeMap<String, Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusLogCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub names: Vec<String>,
    pub cases: Vec<BusLogCasesCasesItem>,
}

/// `specs/src/bus/log-cases.json`, read as `BusLogCases`.
pub fn bus_log_cases(root: &Path) -> Result<BusLogCases, Error> {
    read(root, "specs/src/bus/log-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryChannelOrder {
    #[serde(rename = "eventMap")]
    pub event_map: Vec<String>,
    pub schemas: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistrySection {
    pub section: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryObject {
    pub items: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum BusRegistryEventNameItem {
    String(String),
    Object(BusRegistryObject),
}

impl BusRegistryEventNameItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["items"],
            allowed: Some(&["items"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(BusRegistryEventNameItem, String, Object);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryComment {
    pub comment: Vec<BusRegistryEventNameItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryDoc {
    pub doc: Vec<BusRegistryEventNameItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum BusRegistryLeadItemString {
    #[serde(rename = "")]
    Value,
}

impl BusRegistryLeadItemString {
    /// The one value it is.
    pub const VALUE: &'static str = "";
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum BusRegistryLeadItem {
    String(BusRegistryLeadItemString),
    Section(BusRegistrySection),
    Comment(BusRegistryComment),
    Doc(BusRegistryDoc),
}

impl BusRegistryLeadItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["section"],
            allowed: Some(&["section"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["comment"],
            allowed: Some(&["comment"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["doc"],
            allowed: Some(&["doc"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(BusRegistryLeadItem, String, Section, Comment, Doc);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryDocs {
    pub lead: Vec<BusRegistryLeadItem>,
    pub trailing: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum BusRegistrySchemaShape {
    #[serde(rename = "schema")]
    Value,
}

impl BusRegistrySchemaShape {
    /// The one value it is.
    pub const VALUE: &'static str = "schema";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistrySchema {
    pub channel: String,
    pub shape: BusRegistrySchemaShape,
    pub schema: String,
    #[serde(deserialize_with = "nullable")]
    pub validate: Option<String>,
    pub docs: BusRegistryDocs,
    #[serde(rename = "schemaDocs")]
    pub schema_docs: BusRegistryDocs,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum BusRegistryEnvelopeShape {
    #[serde(rename = "envelope")]
    Value,
}

impl BusRegistryEnvelopeShape {
    /// The one value it is.
    pub const VALUE: &'static str = "envelope";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryEnvelope {
    pub channel: String,
    pub shape: BusRegistryEnvelopeShape,
    pub schema: String,
    #[serde(deserialize_with = "nullable")]
    pub validate: Option<String>,
    pub docs: BusRegistryDocs,
    #[serde(rename = "schemaDocs")]
    pub schema_docs: BusRegistryDocs,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum BusRegistryKind {
    #[serde(rename = "resource")]
    Resource,
    #[serde(rename = "vocabulary")]
    Vocabulary,
    #[serde(rename = "principal")]
    Principal,
    #[serde(rename = "conversation")]
    Conversation,
}

impl BusRegistryKind {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            BusRegistryKind::Resource => "resource",
            BusRegistryKind::Vocabulary => "vocabulary",
            BusRegistryKind::Principal => "principal",
            BusRegistryKind::Conversation => "conversation",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryStream {
    pub kind: BusRegistryKind,
    #[serde(rename = "namedBy")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub named_by: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum BusRegistryStoredEventShape {
    #[serde(rename = "storedEvent")]
    Value,
}

impl BusRegistryStoredEventShape {
    /// The one value it is.
    pub const VALUE: &'static str = "storedEvent";
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct BusRegistryStoredEventEnriched;

constant!(BusRegistryStoredEventEnriched, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryStoredEvent {
    pub channel: String,
    pub shape: BusRegistryStoredEventShape,
    pub event: String,
    pub payload: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub enriched: Option<BusRegistryStoredEventEnriched>,
    pub stream: BusRegistryStream,
    #[serde(deserialize_with = "nullable")]
    pub validate: Option<String>,
    pub docs: BusRegistryDocs,
    #[serde(rename = "schemaDocs")]
    pub schema_docs: BusRegistryDocs,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum BusRegistryVoidShape {
    #[serde(rename = "void")]
    Value,
}

impl BusRegistryVoidShape {
    /// The one value it is.
    pub const VALUE: &'static str = "void";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryVoid {
    pub channel: String,
    pub shape: BusRegistryVoidShape,
    #[serde(deserialize_with = "nullable")]
    pub validate: Option<String>,
    pub docs: BusRegistryDocs,
    #[serde(rename = "schemaDocs")]
    pub schema_docs: BusRegistryDocs,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum BusRegistryEmptyShape {
    #[serde(rename = "empty")]
    Value,
}

impl BusRegistryEmptyShape {
    /// The one value it is.
    pub const VALUE: &'static str = "empty";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryEmpty {
    pub channel: String,
    pub shape: BusRegistryEmptyShape,
    #[serde(deserialize_with = "nullable")]
    pub validate: Option<String>,
    pub docs: BusRegistryDocs,
    #[serde(rename = "schemaDocs")]
    pub schema_docs: BusRegistryDocs,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum BusRegistryChannelsItem {
    Schema(BusRegistrySchema),
    Envelope(BusRegistryEnvelope),
    StoredEvent(BusRegistryStoredEvent),
    Void(BusRegistryVoid),
    Empty(BusRegistryEmpty),
}

impl BusRegistryChannelsItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[
                "channel",
                "shape",
                "schema",
                "validate",
                "docs",
                "schemaDocs",
            ],
            allowed: Some(&[
                "channel",
                "shape",
                "schema",
                "validate",
                "docs",
                "schemaDocs",
            ]),
            fixed: &[("shape", &[Literal::Text("schema")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "channel",
                "shape",
                "schema",
                "validate",
                "docs",
                "schemaDocs",
            ],
            allowed: Some(&[
                "channel",
                "shape",
                "schema",
                "validate",
                "docs",
                "schemaDocs",
            ]),
            fixed: &[("shape", &[Literal::Text("envelope")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "channel",
                "shape",
                "event",
                "payload",
                "stream",
                "validate",
                "docs",
                "schemaDocs",
            ],
            allowed: Some(&[
                "channel",
                "shape",
                "event",
                "payload",
                "enriched",
                "stream",
                "validate",
                "docs",
                "schemaDocs",
            ]),
            fixed: &[
                ("shape", &[Literal::Text("storedEvent")]),
                ("enriched", &[Literal::Boolean(true)]),
            ],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["channel", "shape", "validate", "docs", "schemaDocs"],
            allowed: Some(&["channel", "shape", "validate", "docs", "schemaDocs"]),
            fixed: &[("shape", &[Literal::Text("void")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["channel", "shape", "validate", "docs", "schemaDocs"],
            allowed: Some(&["channel", "shape", "validate", "docs", "schemaDocs"]),
            fixed: &[("shape", &[Literal::Text("empty")])],
            values: None,
        }],
    ];
}

union!(
    BusRegistryChannelsItem,
    Schema,
    Envelope,
    StoredEvent,
    Void,
    Empty,
);

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum BusRegistryServiceTelemetryTelemetryServicesItem {
    #[serde(rename = "archivist")]
    Archivist,
    #[serde(rename = "dispatcher")]
    Dispatcher,
    #[serde(rename = "gateway")]
    Gateway,
    #[serde(rename = "librarian")]
    Librarian,
    #[serde(rename = "smelter")]
    Smelter,
    #[serde(rename = "weaver")]
    Weaver,
    #[serde(rename = "worker")]
    Worker,
}

impl BusRegistryServiceTelemetryTelemetryServicesItem {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            BusRegistryServiceTelemetryTelemetryServicesItem::Archivist => "archivist",
            BusRegistryServiceTelemetryTelemetryServicesItem::Dispatcher => "dispatcher",
            BusRegistryServiceTelemetryTelemetryServicesItem::Gateway => "gateway",
            BusRegistryServiceTelemetryTelemetryServicesItem::Librarian => "librarian",
            BusRegistryServiceTelemetryTelemetryServicesItem::Smelter => "smelter",
            BusRegistryServiceTelemetryTelemetryServicesItem::Weaver => "weaver",
            BusRegistryServiceTelemetryTelemetryServicesItem::Worker => "worker",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryOperationsItem {
    pub request: String,
    pub result: String,
    pub failure: String,
    #[serde(rename = "answeredBy")]
    pub answered_by: BusRegistryServiceTelemetryTelemetryServicesItem,
    pub docs: BusRegistryDocs,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryBusRegistryDocs {
    #[serde(rename = "eventName")]
    pub event_name: Vec<BusRegistryEventNameItem>,
    #[serde(rename = "enrichedEvents")]
    pub enriched_events: Vec<BusRegistryEventNameItem>,
    #[serde(rename = "channelSchemas")]
    pub channel_schemas: Vec<BusRegistryEventNameItem>,
    #[serde(rename = "emittableChannel")]
    pub emittable_channel: Vec<BusRegistryEventNameItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryInProcess {
    pub doc: Vec<BusRegistryEventNameItem>,
    pub channels: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryBusRegistryKind {
    pub doc: Vec<BusRegistryEventNameItem>,
    pub command: Vec<String>,
    pub event: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryAudience {
    pub doc: Vec<BusRegistryEventNameItem>,
    pub everyone: Vec<String>,
    pub scoped: Vec<String>,
    pub declared: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryEffect {
    pub doc: Vec<BusRegistryEventNameItem>,
    pub writes: Vec<String>,
    pub reads: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryRolesItem {
    pub role: String,
    pub channels: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryMayEmit {
    pub doc: Vec<BusRegistryEventNameItem>,
    pub anyone: Vec<String>,
    pub roles: Vec<BusRegistryRolesItem>,
    pub nobody: Vec<String>,
    pub replies: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryTakesNoneItem {
    pub why: String,
    pub channels: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryInstrument {
    pub doc: Vec<BusRegistryEventNameItem>,
    pub field: String,
    pub takes: Vec<String>,
    #[serde(rename = "takesNone")]
    pub takes_none: Vec<BusRegistryTakesNoneItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryTrace {
    pub meaning: String,
    pub field: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistryStamps {
    pub meaning: String,
    pub emitter: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct BusRegistry {
    #[serde(rename = "$comment")]
    pub _comment: String,
    #[serde(rename = "channelOrder")]
    pub channel_order: BusRegistryChannelOrder,
    pub channels: Vec<BusRegistryChannelsItem>,
    pub operations: Vec<BusRegistryOperationsItem>,
    pub docs: BusRegistryBusRegistryDocs,
    #[serde(rename = "inProcess")]
    pub in_process: BusRegistryInProcess,
    pub kind: BusRegistryBusRegistryKind,
    pub audience: BusRegistryAudience,
    pub effect: BusRegistryEffect,
    #[serde(rename = "mayEmit")]
    pub may_emit: BusRegistryMayEmit,
    pub instrument: BusRegistryInstrument,
    pub trace: BusRegistryTrace,
    pub stamps: BusRegistryStamps,
}

/// `specs/src/bus/registry.json`, read as `BusRegistry`.
pub fn bus_registry(root: &Path) -> Result<BusRegistry, Error> {
    read(root, "specs/src/bus/registry.json")
}

/// `specs/src/bus/reply-bounds.json`, read as `types::BusReplyBounds`.
pub fn bus_reply_bounds(root: &Path) -> Result<types::BusReplyBounds, Error> {
    read(root, "specs/src/bus/reply-bounds.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ClientClockCasesSubject {
    #[serde(rename = "degradedStream")]
    DegradedStream,
    #[serde(rename = "deviceGrant")]
    DeviceGrant,
    #[serde(rename = "handoffLinger")]
    HandoffLinger,
    #[serde(rename = "heldJobStall")]
    HeldJobStall,
    #[serde(rename = "invalidationWindow")]
    InvalidationWindow,
    #[serde(rename = "refusedAccountToken")]
    RefusedAccountToken,
    #[serde(rename = "refusedAgentGrant")]
    RefusedAgentGrant,
    #[serde(rename = "refusedAgentSignIn")]
    RefusedAgentSignIn,
    #[serde(rename = "refusedBusRequest")]
    RefusedBusRequest,
    #[serde(rename = "refusedStream")]
    RefusedStream,
    #[serde(rename = "renewal")]
    Renewal,
    #[serde(rename = "saveDebounce")]
    SaveDebounce,
    #[serde(rename = "scopeLetGo")]
    ScopeLetGo,
    #[serde(rename = "scopeTaken")]
    ScopeTaken,
    #[serde(rename = "sharedAccountToken")]
    SharedAccountToken,
    #[serde(rename = "timedOutBusRequest")]
    TimedOutBusRequest,
    #[serde(rename = "unansweredEmit")]
    UnansweredEmit,
    #[serde(rename = "unansweredRequest")]
    UnansweredRequest,
    #[serde(rename = "unansweredStream")]
    UnansweredStream,
    #[serde(rename = "unreachableAgentSignIn")]
    UnreachableAgentSignIn,
}

impl ClientClockCasesSubject {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ClientClockCasesSubject::DegradedStream => "degradedStream",
            ClientClockCasesSubject::DeviceGrant => "deviceGrant",
            ClientClockCasesSubject::HandoffLinger => "handoffLinger",
            ClientClockCasesSubject::HeldJobStall => "heldJobStall",
            ClientClockCasesSubject::InvalidationWindow => "invalidationWindow",
            ClientClockCasesSubject::RefusedAccountToken => "refusedAccountToken",
            ClientClockCasesSubject::RefusedAgentGrant => "refusedAgentGrant",
            ClientClockCasesSubject::RefusedAgentSignIn => "refusedAgentSignIn",
            ClientClockCasesSubject::RefusedBusRequest => "refusedBusRequest",
            ClientClockCasesSubject::RefusedStream => "refusedStream",
            ClientClockCasesSubject::Renewal => "renewal",
            ClientClockCasesSubject::SaveDebounce => "saveDebounce",
            ClientClockCasesSubject::ScopeLetGo => "scopeLetGo",
            ClientClockCasesSubject::ScopeTaken => "scopeTaken",
            ClientClockCasesSubject::SharedAccountToken => "sharedAccountToken",
            ClientClockCasesSubject::TimedOutBusRequest => "timedOutBusRequest",
            ClientClockCasesSubject::UnansweredEmit => "unansweredEmit",
            ClientClockCasesSubject::UnansweredRequest => "unansweredRequest",
            ClientClockCasesSubject::UnansweredStream => "unansweredStream",
            ClientClockCasesSubject::UnreachableAgentSignIn => "unreachableAgentSignIn",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientClockCasesCounted {
    pub counted: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientClockCasesObject {
    pub timing: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub times: Option<f64>,
    #[serde(rename = "plusMs")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub plus_ms: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientClockCasesPassPass {
    Integer(i64),
    Object(ClientClockCasesObject),
}

impl ClientClockCasesPassPass {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Integer,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["timing"],
            allowed: Some(&["timing", "times", "plusMs"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientClockCasesPassPass, Integer, Object);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientClockCasesPass {
    pub pass: ClientClockCasesPassPass,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ClientClockCasesItemStepsItem {
    #[serde(rename = "settle")]
    Settle,
    #[serde(rename = "act")]
    Act,
}

impl ClientClockCasesItemStepsItem {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ClientClockCasesItemStepsItem::Settle => "settle",
            ClientClockCasesItemStepsItem::Act => "act",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientClockCasesStepsItem {
    String(ClientClockCasesItemStepsItem),
    Counted(ClientClockCasesCounted),
    Pass(ClientClockCasesPass),
}

impl ClientClockCasesStepsItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["counted"],
            allowed: Some(&["counted"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["pass"],
            allowed: Some(&["pass"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientClockCasesStepsItem, String, Counted, Pass);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientClockCasesGiven {
    #[serde(rename = "retryAfterSeconds")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub retry_after_seconds: Option<i64>,
    #[serde(rename = "lifetimeSeconds")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub lifetime_seconds: Option<i64>,
    #[serde(rename = "intervalSeconds")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub interval_seconds: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answers: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientClockCasesCasesItem {
    pub subject: ClientClockCasesSubject,
    pub case: String,
    pub steps: Vec<ClientClockCasesStepsItem>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub given: Option<ClientClockCasesGiven>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientClockCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ClientClockCasesCasesItem>,
}

/// `specs/src/client/clock-cases.json`, read as `ClientClockCases`.
pub fn client_clock_cases(root: &Path) -> Result<ClientClockCases, Error> {
    read(root, "specs/src/client/clock-cases.json")
}

/// `specs/src/client/connection-states.json`, read as `types::ClientConnectionStates`.
pub fn client_connection_states(root: &Path) -> Result<types::ClientConnectionStates, Error> {
    read(root, "specs/src/client/connection-states.json")
}

/// `specs/src/client/option-defaults.json`, read as `types::ClientOptionDefaults`.
pub fn client_option_defaults(root: &Path) -> Result<types::ClientOptionDefaults, Error> {
    read(root, "specs/src/client/option-defaults.json")
}

/// `specs/src/client/refresh.json`, read as `types::ClientRefresh`.
pub fn client_refresh(root: &Path) -> Result<types::ClientRefresh, Error> {
    read(root, "specs/src/client/refresh.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientRegistry {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub types: BTreeMap<String, Value>,
}

/// `specs/src/client/registry.json`, read as `ClientRegistry`.
pub fn client_registry(root: &Path) -> Result<ClientRegistry, Error> {
    read(root, "specs/src/client/registry.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientShapeCasesShapeAccepted {
    pub why: String,
    pub schema: String,
    pub value: Value,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ClientShapeCasesFrameRefusalReason {
    #[serde(rename = "lacks")]
    Lacks,
    #[serde(rename = "malformed")]
    Malformed,
}

impl ClientShapeCasesFrameRefusalReason {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ClientShapeCasesFrameRefusalReason::Lacks => "lacks",
            ClientShapeCasesFrameRefusalReason::Malformed => "malformed",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ClientShapeCasesShapeRefusedRefused;

constant!(ClientShapeCasesShapeRefusedRefused, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientShapeCasesShapeRefused {
    pub why: String,
    pub schema: String,
    pub value: Value,
    pub refused: ClientShapeCasesShapeRefusedRefused,
    pub member: String,
    pub reason: ClientShapeCasesFrameRefusalReason,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientShapeCasesCasesItem {
    ShapeAccepted(ClientShapeCasesShapeAccepted),
    ShapeRefused(ClientShapeCasesShapeRefused),
}

impl ClientShapeCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "schema", "value"],
            allowed: Some(&["why", "schema", "value"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "schema", "value", "refused", "member", "reason"],
            allowed: Some(&["why", "schema", "value", "refused", "member", "reason"]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(ClientShapeCasesCasesItem, ShapeAccepted, ShapeRefused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientShapeCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ClientShapeCasesCasesItem>,
}

/// `specs/src/client/shape-cases.json`, read as `ClientShapeCases`.
pub fn client_shape_cases(root: &Path) -> Result<ClientShapeCases, Error> {
    read(root, "specs/src/client/shape-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsFixtures {
    pub context: Value,
    pub generation: Value,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ClientStateUnitsAnswers {
    #[serde(rename = "refuses")]
    Refuses,
    #[serde(rename = "never")]
    Never,
}

impl ClientStateUnitsAnswers {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ClientStateUnitsAnswers::Refuses => "refuses",
            ClientStateUnitsAnswers::Never => "never",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsTransport {
    pub answers: ClientStateUnitsAnswers,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub replies: Option<BTreeMap<String, Vec<Value>>>,
    #[serde(rename = "delayMs")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub delay_ms: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsObject {
    pub timing: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub times: Option<f64>,
    #[serde(rename = "plusMs")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub plus_ms: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientStateUnitsPass {
    Integer(i64),
    Object(ClientStateUnitsObject),
}

impl ClientStateUnitsPass {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Integer,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["timing"],
            allowed: Some(&["timing", "times", "plusMs"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientStateUnitsPass, Integer, Object);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsMadeValue {
    #[serde(rename = "resourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_id: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub locale: Option<String>,
    #[serde(rename = "delayMs")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub delay_ms: Option<ClientStateUnitsPass>,
    #[serde(rename = "debounceMs")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub debounce_ms: Option<i64>,
    #[serde(rename = "initialQuery")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub initial_query: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsSay {
    pub say: String,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<String>,
    pub payload: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsDeliver {
    pub deliver: String,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<String>,
    pub payload: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsAnswer {
    pub answer: String,
    pub nth: i64,
    pub reply: String,
    pub payload: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsInvoke {
    pub invoke: String,
    pub of: String,
    pub args: BTreeMap<String, Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsStepsItemPass {
    pub pass: ClientStateUnitsPass,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsDispose {
    pub dispose: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsAnswerSearch {
    #[serde(rename = "answerSearch")]
    pub answer_search: i64,
    #[serde(deserialize_with = "nullable")]
    pub results: Option<Vec<String>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsExpect {
    pub expect: BTreeMap<String, BTreeMap<String, Value>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsSentPayloads {
    pub sent: String,
    pub payloads: Vec<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsSentCount {
    pub sent: String,
    pub count: i64,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ClientStateUnitsNothingSentNothingSent;

constant!(ClientStateUnitsNothingSentNothingSent, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsNothingSent {
    #[serde(rename = "nothingSent")]
    pub nothing_sent: ClientStateUnitsNothingSentNothingSent,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsCorrelationIdObject {
    pub sent: String,
    pub nth: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientStateUnitsCorrelationId {
    String(String),
    Object(ClientStateUnitsCorrelationIdObject),
}

impl ClientStateUnitsCorrelationId {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["sent", "nth"],
            allowed: Some(&["sent", "nth"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientStateUnitsCorrelationId, String, Object);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsHeardItem {
    pub channel: String,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<ClientStateUnitsCorrelationId>,
    pub payload: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsHeard {
    pub heard: Vec<ClientStateUnitsHeardItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsEnded {
    pub ended: BTreeMap<String, Vec<String>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsBusDestroyed {
    #[serde(rename = "busDestroyed")]
    pub bus_destroyed: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsSearched {
    pub searched: Vec<String>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ClientStateUnitsReopenReopen;

constant!(ClientStateUnitsReopenReopen, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsReopen {
    pub reopen: ClientStateUnitsReopenReopen,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientStateUnitsStepsItemString {
    #[serde(rename = "settle")]
    Value,
}

impl ClientStateUnitsStepsItemString {
    /// The one value it is.
    pub const VALUE: &'static str = "settle";
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientStateUnitsStepsItem {
    String(ClientStateUnitsStepsItemString),
    Say(ClientStateUnitsSay),
    Deliver(ClientStateUnitsDeliver),
    Answer(ClientStateUnitsAnswer),
    Invoke(ClientStateUnitsInvoke),
    Pass(ClientStateUnitsStepsItemPass),
    Dispose(ClientStateUnitsDispose),
    AnswerSearch(ClientStateUnitsAnswerSearch),
    Expect(ClientStateUnitsExpect),
    SentPayloads(ClientStateUnitsSentPayloads),
    SentCount(ClientStateUnitsSentCount),
    NothingSent(ClientStateUnitsNothingSent),
    Heard(ClientStateUnitsHeard),
    Ended(ClientStateUnitsEnded),
    BusDestroyed(ClientStateUnitsBusDestroyed),
    Searched(ClientStateUnitsSearched),
    Reopen(ClientStateUnitsReopen),
}

impl ClientStateUnitsStepsItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["say", "payload"],
            allowed: Some(&["say", "correlationId", "payload"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["deliver", "payload"],
            allowed: Some(&["deliver", "correlationId", "payload"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["answer", "nth", "reply", "payload"],
            allowed: Some(&["answer", "nth", "reply", "payload"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["invoke", "of", "args"],
            allowed: Some(&["invoke", "of", "args"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["pass"],
            allowed: Some(&["pass"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["dispose"],
            allowed: Some(&["dispose"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["answerSearch", "results"],
            allowed: Some(&["answerSearch", "results"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["expect"],
            allowed: Some(&["expect"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["sent", "payloads"],
            allowed: Some(&["sent", "payloads"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["sent", "count"],
            allowed: Some(&["sent", "count"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["nothingSent"],
            allowed: Some(&["nothingSent"]),
            fixed: &[("nothingSent", &[Literal::Boolean(true)])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["heard"],
            allowed: Some(&["heard"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["ended"],
            allowed: Some(&["ended"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["busDestroyed"],
            allowed: Some(&["busDestroyed"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["searched"],
            allowed: Some(&["searched"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["reopen"],
            allowed: Some(&["reopen"]),
            fixed: &[("reopen", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(
    ClientStateUnitsStepsItem,
    String,
    Say,
    Deliver,
    Answer,
    Invoke,
    Pass,
    Dispose,
    AnswerSearch,
    Expect,
    SentPayloads,
    SentCount,
    NothingSent,
    Heard,
    Ended,
    BusDestroyed,
    Searched,
    Reopen,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnitsCasesItem {
    pub unit: String,
    pub case: String,
    pub transport: ClientStateUnitsTransport,
    pub made: BTreeMap<String, ClientStateUnitsMadeValue>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub listen: Option<Vec<String>>,
    pub steps: Vec<ClientStateUnitsStepsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientStateUnits {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub fixtures: ClientStateUnitsFixtures,
    pub cases: Vec<ClientStateUnitsCasesItem>,
}

/// `specs/src/client/state-units.json`, read as `ClientStateUnits`.
pub fn client_state_units(root: &Path) -> Result<ClientStateUnits, Error> {
    read(root, "specs/src/client/state-units.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceShapes {
    pub promise: String,
    pub stream: String,
    pub delegation: String,
    pub upload: String,
    pub cache: String,
    pub signal: String,
    pub count: String,
    pub events: String,
    pub claims: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceVia {
    pub request: String,
    pub emit: String,
    pub local: String,
    pub content: String,
    pub gateway: String,
    pub observes: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceFixtures {
    pub context: Value,
    pub selector: Value,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ClientSurfaceShape {
    #[serde(rename = "promise")]
    Promise,
    #[serde(rename = "stream")]
    Stream,
    #[serde(rename = "delegation")]
    Delegation,
    #[serde(rename = "upload")]
    Upload,
    #[serde(rename = "cache")]
    Cache,
    #[serde(rename = "signal")]
    Signal,
    #[serde(rename = "count")]
    Count,
    #[serde(rename = "events")]
    Events,
    #[serde(rename = "claims")]
    Claims,
}

impl ClientSurfaceShape {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ClientSurfaceShape::Promise => "promise",
            ClientSurfaceShape::Stream => "stream",
            ClientSurfaceShape::Delegation => "delegation",
            ClientSurfaceShape::Upload => "upload",
            ClientSurfaceShape::Cache => "cache",
            ClientSurfaceShape::Signal => "signal",
            ClientSurfaceShape::Count => "count",
            ClientSurfaceShape::Events => "events",
            ClientSurfaceShape::Claims => "claims",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceRequest {
    pub request: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceEmit {
    pub emit: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceLocal {
    pub local: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceContent {
    pub content: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceGateway {
    pub gateway: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceObserves {
    pub observes: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceItemVia {
    Request(ClientSurfaceRequest),
    Emit(ClientSurfaceEmit),
    Local(ClientSurfaceLocal),
    Content(ClientSurfaceContent),
    Gateway(ClientSurfaceGateway),
    Observes(ClientSurfaceObserves),
}

impl ClientSurfaceItemVia {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["request"],
            allowed: Some(&["request"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["emit"],
            allowed: Some(&["emit"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["local"],
            allowed: Some(&["local"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["content"],
            allowed: Some(&["content"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["gateway"],
            allowed: Some(&["gateway"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["observes"],
            allowed: Some(&["observes"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    ClientSurfaceItemVia,
    Request,
    Emit,
    Local,
    Content,
    Gateway,
    Observes,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceValueSchema {
    #[serde(rename = "typeParameter")]
    pub type_parameter: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceByMember {
    pub member: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceByParameter {
    pub parameter: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceBy {
    ByMember(ClientSurfaceByMember),
    ByParameter(ClientSurfaceByParameter),
}

impl ClientSurfaceBy {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["member"],
            allowed: Some(&["member"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["parameter"],
            allowed: Some(&["parameter"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientSurfaceBy, ByMember, ByParameter);

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ClientSurfaceIn {
    #[serde(rename = "takes")]
    Takes,
    #[serde(rename = "channels")]
    Channels,
    #[serde(rename = "request")]
    Request,
    #[serde(rename = "result")]
    Result,
}

impl ClientSurfaceIn {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ClientSurfaceIn::Takes => "takes",
            ClientSurfaceIn::Channels => "channels",
            ClientSurfaceIn::Request => "request",
            ClientSurfaceIn::Result => "result",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceDecided {
    pub by: ClientSurfaceBy,
    pub r#in: ClientSurfaceIn,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceItemValueSchema {
    pub decided: ClientSurfaceDecided,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceTypeArgumentsValue {
    TypeParameter(ClientSurfaceValueSchema),
    Decided(ClientSurfaceItemValueSchema),
}

impl ClientSurfaceTypeArgumentsValue {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["typeParameter"],
            allowed: Some(&["typeParameter"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["decided"],
            allowed: Some(&["decided"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientSurfaceTypeArgumentsValue, TypeParameter, Decided);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceReference {
    #[serde(rename = "$ref")]
    pub _ref: String,
    #[serde(rename = "typeArguments")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub type_arguments: Option<BTreeMap<String, ClientSurfaceTypeArgumentsValue>>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ClientSurfaceType {
    #[serde(rename = "integer")]
    Integer,
    #[serde(rename = "string")]
    String,
    #[serde(rename = "boolean")]
    Boolean,
}

impl ClientSurfaceType {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ClientSurfaceType::Integer => "integer",
            ClientSurfaceType::String => "string",
            ClientSurfaceType::Boolean => "boolean",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceScalarFormat {
    #[serde(rename = "date-time")]
    Value,
}

impl ClientSurfaceScalarFormat {
    /// The one value it is.
    pub const VALUE: &'static str = "date-time";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceScalar {
    pub r#type: ClientSurfaceType,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub minimum: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub maximum: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub format: Option<ClientSurfaceScalarFormat>,
    pub description: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceSchema {
    Reference(ClientSurfaceReference),
    Scalar(ClientSurfaceScalar),
    TypeParameter(ClientSurfaceValueSchema),
    Decided(ClientSurfaceItemValueSchema),
}

impl ClientSurfaceSchema {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["$ref"],
            allowed: Some(&["$ref", "typeArguments"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["type", "description"],
            allowed: Some(&["type", "minimum", "maximum", "format", "description"]),
            fixed: &[("format", &[Literal::Text("date-time")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["typeParameter"],
            allowed: Some(&["typeParameter"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["decided"],
            allowed: Some(&["decided"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    ClientSurfaceSchema,
    Reference,
    Scalar,
    TypeParameter,
    Decided,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceValue {
    pub parameter: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub schema: Option<ClientSurfaceSchema>,
    pub required: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub absent: Option<bool>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<ClientSurfaceReference>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceHanded {
    pub parameter: String,
    pub handed: String,
    pub schema: ClientSurfaceSchema,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceCallback {
    pub parameter: String,
    pub calls: ClientSurfaceSchema,
    pub required: bool,
    #[serde(deserialize_with = "nullable")]
    pub returns: Option<ClientSurfaceSchema>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceParametersItem {
    Value(ClientSurfaceValue),
    Handed(ClientSurfaceHanded),
    Callback(ClientSurfaceCallback),
}

impl ClientSurfaceParametersItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["parameter", "required"],
            allowed: Some(&["parameter", "schema", "required", "absent", "refused"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["parameter", "handed", "schema"],
            allowed: Some(&["parameter", "handed", "schema"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["parameter", "calls", "returns", "required"],
            allowed: Some(&["parameter", "calls", "required", "returns"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientSurfaceParametersItem, Value, Handed, Callback);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceThenItemRequest {
    pub request: String,
    pub sends: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceThenItemContent {
    pub content: String,
    pub sends: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceThenItem {
    Request(ClientSurfaceThenItemRequest),
    Content(ClientSurfaceThenItemContent),
}

impl ClientSurfaceThenItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["request", "sends"],
            allowed: Some(&["request", "sends"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["content", "sends"],
            allowed: Some(&["content", "sends"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientSurfaceThenItem, Request, Content);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceCasesItem {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub why: Option<String>,
    pub args: Value,
    pub sends: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answers: Option<Value>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub then: Option<Vec<ClientSurfaceThenItem>>,
    #[serde(rename = "correlationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub correlation_id: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceMethodsItem {
    pub method: String,
    pub shape: ClientSurfaceShape,
    pub via: ClientSurfaceItemVia,
    pub parameters: Vec<ClientSurfaceParametersItem>,
    #[serde(deserialize_with = "nullable")]
    pub returns: Option<ClientSurfaceSchema>,
    pub cases: Vec<ClientSurfaceCasesItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceNamespacesItem {
    pub namespace: String,
    pub docs: String,
    pub methods: Vec<ClientSurfaceMethodsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceNamedValue {
    pub name: String,
    pub why: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceGivesValueForm {
    #[serde(rename = "value")]
    Value,
}

impl ClientSurfaceGivesValueForm {
    /// The one value it is.
    pub const VALUE: &'static str = "value";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceGivesValue {
    pub form: ClientSurfaceGivesValueForm,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub schema: Option<ClientSurfaceSchema>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub absent: Option<bool>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceWatchedForm {
    #[serde(rename = "watched")]
    Value,
}

impl ClientSurfaceWatchedForm {
    /// The one value it is.
    pub const VALUE: &'static str = "watched";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceWatched {
    pub form: ClientSurfaceWatchedForm,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub schema: Option<ClientSurfaceSchema>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub absent: Option<bool>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceStreamForm {
    #[serde(rename = "stream")]
    Value,
}

impl ClientSurfaceStreamForm {
    /// The one value it is.
    pub const VALUE: &'static str = "stream";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceStream {
    pub form: ClientSurfaceStreamForm,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub schema: Option<ClientSurfaceSchema>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceSettlesForm {
    #[serde(rename = "settles")]
    Value,
}

impl ClientSurfaceSettlesForm {
    /// The one value it is.
    pub const VALUE: &'static str = "settles";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceSettles {
    pub form: ClientSurfaceSettlesForm,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceCancelsForm {
    #[serde(rename = "cancels")]
    Value,
}

impl ClientSurfaceCancelsForm {
    /// The one value it is.
    pub const VALUE: &'static str = "cancels";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceCancels {
    pub form: ClientSurfaceCancelsForm,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceReturnsHanded {
    pub handed: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceReturnsFunction {
    pub function: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceReturnsStream {
    pub stream: ClientSurfaceSchema,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<ClientSurfaceReference>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceItems {
    pub list: ClientSurfaceSchema,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceReturns {
    Reference(ClientSurfaceReference),
    Scalar(ClientSurfaceScalar),
    TypeParameter(ClientSurfaceValueSchema),
    Decided(ClientSurfaceItemValueSchema),
    Handed(ClientSurfaceReturnsHanded),
    Function(ClientSurfaceReturnsFunction),
    Stream(ClientSurfaceReturnsStream),
    Items(ClientSurfaceItems),
}

impl ClientSurfaceReturns {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["$ref"],
            allowed: Some(&["$ref", "typeArguments"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["type", "description"],
            allowed: Some(&["type", "minimum", "maximum", "format", "description"]),
            fixed: &[("format", &[Literal::Text("date-time")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["typeParameter"],
            allowed: Some(&["typeParameter"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["decided"],
            allowed: Some(&["decided"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["handed"],
            allowed: Some(&["handed"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["function"],
            allowed: Some(&["function"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["stream"],
            allowed: Some(&["stream", "refused"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["list"],
            allowed: Some(&["list"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    ClientSurfaceReturns,
    Reference,
    Scalar,
    TypeParameter,
    Decided,
    Handed,
    Function,
    Stream,
    Items,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceSignature {
    pub parameters: Vec<ClientSurfaceParametersItem>,
    #[serde(deserialize_with = "nullable")]
    pub returns: Option<ClientSurfaceReturns>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub absent: Option<bool>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceFunctionForm {
    #[serde(rename = "function")]
    Value,
}

impl ClientSurfaceFunctionForm {
    /// The one value it is.
    pub const VALUE: &'static str = "function";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceFunction {
    pub form: ClientSurfaceFunctionForm,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub signature: Option<ClientSurfaceSignature>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceGives {
    Value(ClientSurfaceGivesValue),
    Watched(ClientSurfaceWatched),
    Stream(ClientSurfaceStream),
    Settles(ClientSurfaceSettles),
    Cancels(ClientSurfaceCancels),
    Function(ClientSurfaceFunction),
}

impl ClientSurfaceGives {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["form"],
            allowed: Some(&["form", "schema", "absent"]),
            fixed: &[("form", &[Literal::Text("value")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["form"],
            allowed: Some(&["form", "schema", "absent"]),
            fixed: &[("form", &[Literal::Text("watched")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["form"],
            allowed: Some(&["form", "schema"]),
            fixed: &[("form", &[Literal::Text("stream")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["form"],
            allowed: Some(&["form"]),
            fixed: &[("form", &[Literal::Text("settles")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["form"],
            allowed: Some(&["form"]),
            fixed: &[("form", &[Literal::Text("cancels")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["form"],
            allowed: Some(&["form", "signature"]),
            fixed: &[("form", &[Literal::Text("function")])],
            values: None,
        }],
    ];
}

union!(
    ClientSurfaceGives,
    Value,
    Watched,
    Stream,
    Settles,
    Cancels,
    Function,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceMembersItem {
    pub member: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub named: Option<BTreeMap<String, ClientSurfaceNamedValue>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub takes: Option<BTreeMap<String, String>>,
    pub gives: ClientSurfaceGives,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceWorkerItem {
    pub handed: String,
    pub docs: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub record: Option<String>,
    pub members: Vec<ClientSurfaceMembersItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceTypeParametersItem {
    pub name: String,
    pub docs: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceItemMembersItem {
    pub member: String,
    pub gives: ClientSurfaceGives,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceStateUnitsItem {
    pub unit: String,
    pub docs: String,
    pub made: BTreeMap<String, String>,
    #[serde(rename = "madeBy")]
    pub made_by: BTreeMap<String, String>,
    #[serde(rename = "typeParameters")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub type_parameters: Option<Vec<ClientSurfaceTypeParametersItem>>,
    pub members: Vec<ClientSurfaceItemMembersItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceWireMembersItem {
    pub member: String,
    pub gives: ClientSurfaceGives,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceWire {
    pub docs: String,
    pub made: BTreeMap<String, String>,
    pub members: Vec<ClientSurfaceWireMembersItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceStorageMembersItem {
    pub member: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceStorage {
    pub docs: String,
    pub made: BTreeMap<String, String>,
    pub members: Vec<ClientSurfaceStorageMembersItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceReaderKind {
    #[serde(rename = "reader")]
    Value,
}

impl ClientSurfaceReaderKind {
    /// The one value it is.
    pub const VALUE: &'static str = "reader";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceReader {
    pub member: String,
    pub kind: ClientSurfaceReaderKind,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceModulesItemMembersItemFunctionKind {
    #[serde(rename = "function")]
    Value,
}

impl ClientSurfaceModulesItemMembersItemFunctionKind {
    /// The one value it is.
    pub const VALUE: &'static str = "function";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceModulesItemMembersItemFunction {
    pub member: String,
    pub kind: ClientSurfaceModulesItemMembersItemFunctionKind,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub named: Option<BTreeMap<String, String>>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceModulesItemMembersItemTypeKind {
    #[serde(rename = "type")]
    Value,
}

impl ClientSurfaceModulesItemMembersItemTypeKind {
    /// The one value it is.
    pub const VALUE: &'static str = "type";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceModulesItemMembersItemType {
    pub member: String,
    pub kind: ClientSurfaceModulesItemMembersItemTypeKind,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub named: Option<BTreeMap<String, String>>,
    #[serde(rename = "fieldsNamed")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub fields_named: Option<BTreeMap<String, BTreeMap<String, String>>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub fields: Option<Vec<String>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceNames {
    #[serde(rename = "repliesOf")]
    pub replies_of: Vec<String>,
    pub channels: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ClientSurfaceConstantKind {
    #[serde(rename = "constant")]
    Value,
}

impl ClientSurfaceConstantKind {
    /// The one value it is.
    pub const VALUE: &'static str = "constant";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceConstant {
    pub member: String,
    pub kind: ClientSurfaceConstantKind,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub named: Option<BTreeMap<String, String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub names: Option<ClientSurfaceNames>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub value: Option<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientSurfaceModulesItemMembersItem {
    Reader(ClientSurfaceReader),
    Function(ClientSurfaceModulesItemMembersItemFunction),
    Type(ClientSurfaceModulesItemMembersItemType),
    Constant(ClientSurfaceConstant),
}

impl ClientSurfaceModulesItemMembersItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["member", "kind"],
            allowed: Some(&["member", "kind"]),
            fixed: &[("kind", &[Literal::Text("reader")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["member", "kind"],
            allowed: Some(&["member", "kind", "named"]),
            fixed: &[("kind", &[Literal::Text("function")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["member", "kind"],
            allowed: Some(&["member", "kind", "named", "fieldsNamed", "fields"]),
            fixed: &[("kind", &[Literal::Text("type")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["member", "kind"],
            allowed: Some(&["member", "kind", "named", "names", "value"]),
            fixed: &[("kind", &[Literal::Text("constant")])],
            values: None,
        }],
    ];
}

union!(
    ClientSurfaceModulesItemMembersItem,
    Reader,
    Function,
    Type,
    Constant,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceModulesItem {
    pub module: String,
    pub docs: String,
    pub members: Vec<ClientSurfaceModulesItemMembersItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurfaceClockItem {
    pub source: String,
    pub docs: String,
    #[serde(rename = "typeWords")]
    pub type_words: Vec<String>,
    pub outside: BTreeMap<String, String>,
    pub takes: BTreeMap<String, BTreeMap<String, Vec<String>>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientSurface {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub shapes: ClientSurfaceShapes,
    pub via: ClientSurfaceVia,
    pub fixtures: ClientSurfaceFixtures,
    pub namespaces: Vec<ClientSurfaceNamespacesItem>,
    pub worker: Vec<ClientSurfaceWorkerItem>,
    #[serde(rename = "stateUnits")]
    pub state_units: Vec<ClientSurfaceStateUnitsItem>,
    pub wire: ClientSurfaceWire,
    pub storage: ClientSurfaceStorage,
    pub modules: Vec<ClientSurfaceModulesItem>,
    pub clock: Vec<ClientSurfaceClockItem>,
}

/// `specs/src/client/surface.json`, read as `ClientSurface`.
pub fn client_surface(root: &Path) -> Result<ClientSurface, Error> {
    read(root, "specs/src/client/surface.json")
}

/// `specs/src/client/testing.json`, read as `types::ClientTesting`.
pub fn client_testing(root: &Path) -> Result<types::ClientTesting, Error> {
    read(root, "specs/src/client/testing.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientTimingRetryBudget {
    pub attempts: i64,
    #[serde(rename = "initialDelayMs")]
    pub initial_delay_ms: i64,
    #[serde(rename = "maxDelayMs")]
    pub max_delay_ms: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ClientTimingItemValue {
    Integer(i64),
    Object(ClientTimingRetryBudget),
}

impl ClientTimingItemValue {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Integer,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["attempts", "initialDelayMs", "maxDelayMs"],
            allowed: Some(&["attempts", "initialDelayMs", "maxDelayMs"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ClientTimingItemValue, Integer, Object);

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ClientTimingRecord {
    #[serde(rename = "client")]
    Client,
    #[serde(rename = "transport")]
    Transport,
}

impl ClientTimingRecord {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ClientTimingRecord::Client => "client",
            ClientTimingRecord::Transport => "transport",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientTimingTimingItem {
    pub name: String,
    pub value: ClientTimingItemValue,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub record: Option<ClientTimingRecord>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub member: Option<String>,
    pub docs: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ClientTiming {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub timing: Vec<ClientTimingTimingItem>,
}

/// `specs/src/client/timing.json`, read as `ClientTiming`.
pub fn client_timing(root: &Path) -> Result<ClientTiming, Error> {
    read(root, "specs/src/client/timing.json")
}

/// `specs/src/control/cli.json`, read as `types::ControlCli`.
pub fn control_cli(root: &Path) -> Result<types::ControlCli, Error> {
    read(root, "specs/src/control/cli.json")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesLineWhat {
    #[serde(rename = "line")]
    Value,
}

impl ControlLeanSequenceCasesLineWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "line";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesLine {
    pub what: ControlLeanSequenceCasesLineWhat,
    pub line: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesCloseWhat {
    #[serde(rename = "close")]
    Value,
}

impl ControlLeanSequenceCasesCloseWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "close";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesClose {
    pub what: ControlLeanSequenceCasesCloseWhat,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesTellWhat {
    #[serde(rename = "tell")]
    Value,
}

impl ControlLeanSequenceCasesTellWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "tell";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesTell {
    pub what: ControlLeanSequenceCasesTellWhat,
    pub operation: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesGiveUpTurnWhat {
    #[serde(rename = "give-up-turn")]
    Value,
}

impl ControlLeanSequenceCasesGiveUpTurnWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "give-up-turn";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesGiveUpTurn {
    pub what: ControlLeanSequenceCasesGiveUpTurnWhat,
    pub operation: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesFinishWhat {
    #[serde(rename = "finish")]
    Value,
}

impl ControlLeanSequenceCasesFinishWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "finish";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesFinish {
    pub what: ControlLeanSequenceCasesFinishWhat,
    pub operation: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ControlLeanSequenceCasesControlSequenceCasesDoes {
    Line(ControlLeanSequenceCasesLine),
    Close(ControlLeanSequenceCasesClose),
    Tell(ControlLeanSequenceCasesTell),
    GiveUpTurn(ControlLeanSequenceCasesGiveUpTurn),
    Finish(ControlLeanSequenceCasesFinish),
}

impl ControlLeanSequenceCasesControlSequenceCasesDoes {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["what", "line"],
            allowed: Some(&["what", "line"]),
            fixed: &[("what", &[Literal::Text("line")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what"],
            allowed: Some(&["what"]),
            fixed: &[("what", &[Literal::Text("close")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "operation"],
            allowed: Some(&["what", "operation"]),
            fixed: &[("what", &[Literal::Text("tell")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "operation"],
            allowed: Some(&["what", "operation"]),
            fixed: &[("what", &[Literal::Text("give-up-turn")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "operation"],
            allowed: Some(&["what", "operation"]),
            fixed: &[("what", &[Literal::Text("finish")])],
            values: None,
        }],
    ];
}

union!(
    ControlLeanSequenceCasesControlSequenceCasesDoes,
    Line,
    Close,
    Tell,
    GiveUpTurn,
    Finish,
);

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesBeginsWhat {
    #[serde(rename = "begins")]
    Value,
}

impl ControlLeanSequenceCasesBeginsWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "begins";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesBegins {
    pub what: ControlLeanSequenceCasesBeginsWhat,
    pub operation: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesToldWhat {
    #[serde(rename = "told")]
    Value,
}

impl ControlLeanSequenceCasesToldWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "told";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesTold {
    pub what: ControlLeanSequenceCasesToldWhat,
    pub id: Value,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ControlLeanSequenceCasesControlRequestCasesAnswerResult;

constant!(
    ControlLeanSequenceCasesControlRequestCasesAnswerResult,
    bool,
    true,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesControlRequestCasesAnswer {
    pub id: Value,
    pub result: ControlLeanSequenceCasesControlRequestCasesAnswerResult,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesResultWhat {
    #[serde(rename = "result")]
    Value,
}

impl ControlLeanSequenceCasesResultWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "result";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesResult {
    pub what: ControlLeanSequenceCasesResultWhat,
    pub answer: ControlLeanSequenceCasesControlRequestCasesAnswer,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesControlRequestCasesData {
    pub code: String,
    pub retryable: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub fields: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub supported: Option<Vec<String>>,
    #[serde(rename = "mayStillRun")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub may_still_run: Option<bool>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesControlRequestCasesError {
    pub code: i64,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub data: Option<ControlLeanSequenceCasesControlRequestCasesData>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesControlRequestCasesItemAnswer {
    #[serde(deserialize_with = "nullable")]
    pub id: Option<Value>,
    pub error: ControlLeanSequenceCasesControlRequestCasesError,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesErrorWhat {
    #[serde(rename = "error")]
    Value,
}

impl ControlLeanSequenceCasesErrorWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "error";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesError {
    pub what: ControlLeanSequenceCasesErrorWhat,
    pub answer: ControlLeanSequenceCasesControlRequestCasesItemAnswer,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlLeanSequenceCasesExitsWhat {
    #[serde(rename = "exits")]
    Value,
}

impl ControlLeanSequenceCasesExitsWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "exits";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesExits {
    pub what: ControlLeanSequenceCasesExitsWhat,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ControlLeanSequenceCasesControlSequenceCasesSeenItem {
    Begins(ControlLeanSequenceCasesBegins),
    Told(ControlLeanSequenceCasesTold),
    Result(ControlLeanSequenceCasesResult),
    Error(ControlLeanSequenceCasesError),
    Exits(ControlLeanSequenceCasesExits),
}

impl ControlLeanSequenceCasesControlSequenceCasesSeenItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["what", "operation"],
            allowed: Some(&["what", "operation"]),
            fixed: &[("what", &[Literal::Text("begins")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "id"],
            allowed: Some(&["what", "id"]),
            fixed: &[("what", &[Literal::Text("told")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "answer"],
            allowed: Some(&["what", "answer"]),
            fixed: &[("what", &[Literal::Text("result")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "answer"],
            allowed: Some(&["what", "answer"]),
            fixed: &[("what", &[Literal::Text("error")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what"],
            allowed: Some(&["what"]),
            fixed: &[("what", &[Literal::Text("exits")])],
            values: None,
        }],
    ];
}

union!(
    ControlLeanSequenceCasesControlSequenceCasesSeenItem,
    Begins,
    Told,
    Result,
    Error,
    Exits,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesControlSequenceCasesStepsItem {
    pub does: ControlLeanSequenceCasesControlSequenceCasesDoes,
    pub seen: Vec<ControlLeanSequenceCasesControlSequenceCasesSeenItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCasesCasesItem {
    pub why: String,
    pub axioms: Vec<String>,
    pub steps: Vec<ControlLeanSequenceCasesControlSequenceCasesStepsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlLeanSequenceCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ControlLeanSequenceCasesCasesItem>,
}

/// `specs/src/control/lean-sequence-cases.json`, read as `ControlLeanSequenceCases`.
pub fn control_lean_sequence_cases(root: &Path) -> Result<ControlLeanSequenceCases, Error> {
    read(root, "specs/src/control/lean-sequence-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlMethodsMethodsItem {
    pub name: String,
    pub params: String,
    pub result: String,
    pub exclusive: bool,
    #[serde(rename = "givesUpTurn")]
    pub gives_up_turn: bool,
    pub sends: Vec<String>,
    pub docs: String,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ControlMethodsControlSender {
    #[serde(rename = "client")]
    Client,
    #[serde(rename = "launcher")]
    Launcher,
}

impl ControlMethodsControlSender {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ControlMethodsControlSender::Client => "client",
            ControlMethodsControlSender::Launcher => "launcher",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlMethodsNotificationsItem {
    pub name: String,
    pub from: ControlMethodsControlSender,
    pub params: String,
    pub docs: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlMethods {
    #[serde(rename = "$comment")]
    pub _comment: String,
    #[serde(rename = "apiVersion")]
    pub api_version: String,
    #[serde(rename = "errorData")]
    pub error_data: String,
    pub methods: Vec<ControlMethodsMethodsItem>,
    pub notifications: Vec<ControlMethodsNotificationsItem>,
}

/// `specs/src/control/methods.json`, read as `ControlMethods`.
pub fn control_methods(root: &Path) -> Result<ControlMethods, Error> {
    read(root, "specs/src/control/methods.json")
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ControlRequestCasesResultResult;

constant!(ControlRequestCasesResultResult, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlRequestCasesResult {
    pub id: Value,
    pub result: ControlRequestCasesResultResult,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlRequestCasesData {
    pub code: String,
    pub retryable: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub fields: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub supported: Option<Vec<String>>,
    #[serde(rename = "mayStillRun")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub may_still_run: Option<bool>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlRequestCasesErrorError {
    pub code: i64,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub data: Option<ControlRequestCasesData>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlRequestCasesError {
    #[serde(deserialize_with = "nullable")]
    pub id: Option<Value>,
    pub error: ControlRequestCasesErrorError,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ControlRequestCasesAnswer {
    Result(ControlRequestCasesResult),
    Error(ControlRequestCasesError),
}

impl ControlRequestCasesAnswer {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["id", "result"],
            allowed: Some(&["id", "result"]),
            fixed: &[("result", &[Literal::Boolean(true)])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["id", "error"],
            allowed: Some(&["id", "error"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(ControlRequestCasesAnswer, Result, Error);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlRequestCasesCasesItem {
    pub name: String,
    pub line: String,
    #[serde(deserialize_with = "nullable")]
    pub answer: Option<ControlRequestCasesAnswer>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlRequestCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ControlRequestCasesCasesItem>,
}

/// `specs/src/control/request-cases.json`, read as `ControlRequestCases`.
pub fn control_request_cases(root: &Path) -> Result<ControlRequestCases, Error> {
    read(root, "specs/src/control/request-cases.json")
}

/// `specs/src/control/rpc-codes.json`, read as `types::ControlRpcCodes`.
pub fn control_rpc_codes(root: &Path) -> Result<types::ControlRpcCodes, Error> {
    read(root, "specs/src/control/rpc-codes.json")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesLineWhat {
    #[serde(rename = "line")]
    Value,
}

impl ControlSequenceCasesLineWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "line";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesLine {
    pub what: ControlSequenceCasesLineWhat,
    pub line: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesCloseWhat {
    #[serde(rename = "close")]
    Value,
}

impl ControlSequenceCasesCloseWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "close";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesClose {
    pub what: ControlSequenceCasesCloseWhat,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesTellWhat {
    #[serde(rename = "tell")]
    Value,
}

impl ControlSequenceCasesTellWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "tell";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesTell {
    pub what: ControlSequenceCasesTellWhat,
    pub operation: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesGiveUpTurnWhat {
    #[serde(rename = "give-up-turn")]
    Value,
}

impl ControlSequenceCasesGiveUpTurnWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "give-up-turn";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesGiveUpTurn {
    pub what: ControlSequenceCasesGiveUpTurnWhat,
    pub operation: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesFinishWhat {
    #[serde(rename = "finish")]
    Value,
}

impl ControlSequenceCasesFinishWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "finish";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesFinish {
    pub what: ControlSequenceCasesFinishWhat,
    pub operation: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ControlSequenceCasesDoes {
    Line(ControlSequenceCasesLine),
    Close(ControlSequenceCasesClose),
    Tell(ControlSequenceCasesTell),
    GiveUpTurn(ControlSequenceCasesGiveUpTurn),
    Finish(ControlSequenceCasesFinish),
}

impl ControlSequenceCasesDoes {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["what", "line"],
            allowed: Some(&["what", "line"]),
            fixed: &[("what", &[Literal::Text("line")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what"],
            allowed: Some(&["what"]),
            fixed: &[("what", &[Literal::Text("close")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "operation"],
            allowed: Some(&["what", "operation"]),
            fixed: &[("what", &[Literal::Text("tell")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "operation"],
            allowed: Some(&["what", "operation"]),
            fixed: &[("what", &[Literal::Text("give-up-turn")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "operation"],
            allowed: Some(&["what", "operation"]),
            fixed: &[("what", &[Literal::Text("finish")])],
            values: None,
        }],
    ];
}

union!(
    ControlSequenceCasesDoes,
    Line,
    Close,
    Tell,
    GiveUpTurn,
    Finish,
);

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesBeginsWhat {
    #[serde(rename = "begins")]
    Value,
}

impl ControlSequenceCasesBeginsWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "begins";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesBegins {
    pub what: ControlSequenceCasesBeginsWhat,
    pub operation: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesToldWhat {
    #[serde(rename = "told")]
    Value,
}

impl ControlSequenceCasesToldWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "told";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesTold {
    pub what: ControlSequenceCasesToldWhat,
    pub id: Value,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ControlSequenceCasesControlRequestCasesAnswerResult;

constant!(
    ControlSequenceCasesControlRequestCasesAnswerResult,
    bool,
    true,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesControlRequestCasesAnswer {
    pub id: Value,
    pub result: ControlSequenceCasesControlRequestCasesAnswerResult,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesResultWhat {
    #[serde(rename = "result")]
    Value,
}

impl ControlSequenceCasesResultWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "result";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesResult {
    pub what: ControlSequenceCasesResultWhat,
    pub answer: ControlSequenceCasesControlRequestCasesAnswer,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesControlRequestCasesData {
    pub code: String,
    pub retryable: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub fields: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub supported: Option<Vec<String>>,
    #[serde(rename = "mayStillRun")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub may_still_run: Option<bool>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesControlRequestCasesError {
    pub code: i64,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub data: Option<ControlSequenceCasesControlRequestCasesData>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesControlRequestCasesItemAnswer {
    #[serde(deserialize_with = "nullable")]
    pub id: Option<Value>,
    pub error: ControlSequenceCasesControlRequestCasesError,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesErrorWhat {
    #[serde(rename = "error")]
    Value,
}

impl ControlSequenceCasesErrorWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "error";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesError {
    pub what: ControlSequenceCasesErrorWhat,
    pub answer: ControlSequenceCasesControlRequestCasesItemAnswer,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum ControlSequenceCasesExitsWhat {
    #[serde(rename = "exits")]
    Value,
}

impl ControlSequenceCasesExitsWhat {
    /// The one value it is.
    pub const VALUE: &'static str = "exits";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesExits {
    pub what: ControlSequenceCasesExitsWhat,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ControlSequenceCasesSeenItem {
    Begins(ControlSequenceCasesBegins),
    Told(ControlSequenceCasesTold),
    Result(ControlSequenceCasesResult),
    Error(ControlSequenceCasesError),
    Exits(ControlSequenceCasesExits),
}

impl ControlSequenceCasesSeenItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["what", "operation"],
            allowed: Some(&["what", "operation"]),
            fixed: &[("what", &[Literal::Text("begins")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "id"],
            allowed: Some(&["what", "id"]),
            fixed: &[("what", &[Literal::Text("told")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "answer"],
            allowed: Some(&["what", "answer"]),
            fixed: &[("what", &[Literal::Text("result")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what", "answer"],
            allowed: Some(&["what", "answer"]),
            fixed: &[("what", &[Literal::Text("error")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["what"],
            allowed: Some(&["what"]),
            fixed: &[("what", &[Literal::Text("exits")])],
            values: None,
        }],
    ];
}

union!(
    ControlSequenceCasesSeenItem,
    Begins,
    Told,
    Result,
    Error,
    Exits,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesStepsItem {
    pub does: ControlSequenceCasesDoes,
    pub seen: Vec<ControlSequenceCasesSeenItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCasesCasesItem {
    pub why: String,
    pub steps: Vec<ControlSequenceCasesStepsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ControlSequenceCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ControlSequenceCasesCasesItem>,
}

/// `specs/src/control/sequence-cases.json`, read as `ControlSequenceCases`.
pub fn control_sequence_cases(root: &Path) -> Result<ControlSequenceCases, Error> {
    read(root, "specs/src/control/sequence-cases.json")
}

/// `specs/src/control/service-groups.json`, read as `types::ControlServiceGroups`.
pub fn control_service_groups(root: &Path) -> Result<types::ControlServiceGroups, Error> {
    read(root, "specs/src/control/service-groups.json")
}

/// `specs/src/dispatcher/messages.json`, read as `types::DispatcherMessages`.
pub fn dispatcher_messages(root: &Path) -> Result<types::DispatcherMessages, Error> {
    read(root, "specs/src/dispatcher/messages.json")
}

/// `specs/src/embedding/requests.json`, read as `types::EmbeddingRequests`.
pub fn embedding_requests(root: &Path) -> Result<types::EmbeddingRequests, Error> {
    read(root, "specs/src/embedding/requests.json")
}

/// `specs/src/errors/codes.json`, read as `types::ErrorsCodes`.
pub fn errors_codes(root: &Path) -> Result<types::ErrorsCodes, Error> {
    read(root, "specs/src/errors/codes.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesRefusesItem {
    pub log: String,
    pub sequence: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesFailsItem {
    pub log: String,
    pub sequence: i64,
    pub times: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesFold {
    pub uses: Vec<String>,
    pub refuses: Vec<FollowerFollowCasesRefusesItem>,
    pub fails: Vec<FollowerFollowCasesFailsItem>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum FollowerFollowCasesBusRegistryKind {
    #[serde(rename = "resource")]
    Resource,
    #[serde(rename = "vocabulary")]
    Vocabulary,
    #[serde(rename = "principal")]
    Principal,
    #[serde(rename = "conversation")]
    Conversation,
}

impl FollowerFollowCasesBusRegistryKind {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            FollowerFollowCasesBusRegistryKind::Resource => "resource",
            FollowerFollowCasesBusRegistryKind::Vocabulary => "vocabulary",
            FollowerFollowCasesBusRegistryKind::Principal => "principal",
            FollowerFollowCasesBusRegistryKind::Conversation => "conversation",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum FollowerFollowCasesWithNoCursor {
    #[serde(rename = "from-the-first")]
    FromTheFirst,
    #[serde(rename = "own-start")]
    OwnStart,
}

impl FollowerFollowCasesWithNoCursor {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            FollowerFollowCasesWithNoCursor::FromTheFirst => "from-the-first",
            FollowerFollowCasesWithNoCursor::OwnStart => "own-start",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct FollowerFollowCasesStartStart;

constant!(FollowerFollowCasesStartStart, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesStart {
    pub start: FollowerFollowCasesStartStart,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesRecordRecord {
    pub log: String,
    pub r#type: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesRecord {
    pub record: FollowerFollowCasesRecordRecord,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesDeliver {
    pub deliver: FollowerFollowCasesRefusesItem,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct FollowerFollowCasesDropDrop;

constant!(FollowerFollowCasesDropDrop, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesDrop {
    pub drop: FollowerFollowCasesDropDrop,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct FollowerFollowCasesReopenReopen;

constant!(FollowerFollowCasesReopenReopen, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesReopen {
    pub reopen: FollowerFollowCasesReopenReopen,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum FollowerFollowCasesStepsItem {
    Start(FollowerFollowCasesStart),
    Record(FollowerFollowCasesRecord),
    Deliver(FollowerFollowCasesDeliver),
    Drop(FollowerFollowCasesDrop),
    Reopen(FollowerFollowCasesReopen),
}

impl FollowerFollowCasesStepsItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["start"],
            allowed: Some(&["start"]),
            fixed: &[("start", &[Literal::Boolean(true)])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["record"],
            allowed: Some(&["record"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["deliver"],
            allowed: Some(&["deliver"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["drop"],
            allowed: Some(&["drop"]),
            fixed: &[("drop", &[Literal::Boolean(true)])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["reopen"],
            allowed: Some(&["reopen"]),
            fixed: &[("reopen", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(
    FollowerFollowCasesStepsItem,
    Start,
    Record,
    Deliver,
    Drop,
    Reopen,
);

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum FollowerFollowCasesHow {
    #[serde(rename = "applied")]
    Applied,
    #[serde(rename = "nothing")]
    Nothing,
    #[serde(rename = "refused")]
    Refused,
}

impl FollowerFollowCasesHow {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            FollowerFollowCasesHow::Applied => "applied",
            FollowerFollowCasesHow::Nothing => "nothing",
            FollowerFollowCasesHow::Refused => "refused",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesValueItem {
    pub sequence: i64,
    pub how: FollowerFollowCasesHow,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCasesCasesItem {
    pub why: String,
    pub record: BTreeMap<String, Vec<String>>,
    pub fold: FollowerFollowCasesFold,
    pub follows: Vec<FollowerFollowCasesBusRegistryKind>,
    pub cursors: BTreeMap<String, i64>,
    #[serde(rename = "withNoCursor")]
    pub with_no_cursor: FollowerFollowCasesWithNoCursor,
    pub steps: Vec<FollowerFollowCasesStepsItem>,
    pub taken: BTreeMap<String, Vec<FollowerFollowCasesValueItem>>,
    #[serde(rename = "cursorsAfter")]
    pub cursors_after: BTreeMap<String, i64>,
    pub stopped: Vec<String>,
    #[serde(rename = "startedOwnWay")]
    pub started_own_way: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct FollowerFollowCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<FollowerFollowCasesCasesItem>,
}

/// `specs/src/follower/follow-cases.json`, read as `FollowerFollowCases`.
pub fn follower_follow_cases(root: &Path) -> Result<FollowerFollowCases, Error> {
    read(root, "specs/src/follower/follow-cases.json")
}

/// `specs/src/gateway/media-token.json`, read as `types::GatewayMediaToken`.
pub fn gateway_media_token(root: &Path) -> Result<types::GatewayMediaToken, Error> {
    read(root, "specs/src/gateway/media-token.json")
}

/// `specs/src/gateway/messages.json`, read as `types::GatewayMessages`.
pub fn gateway_messages(root: &Path) -> Result<types::GatewayMessages, Error> {
    read(root, "specs/src/gateway/messages.json")
}

/// `specs/src/gateway/response-headers.json`, read as `types::GatewayResponseHeaders`.
pub fn gateway_response_headers(root: &Path) -> Result<types::GatewayResponseHeaders, Error> {
    read(root, "specs/src/gateway/response-headers.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum GraphCodecCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl GraphCodecCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            GraphCodecCasesMotivation::Assessing => "assessing",
            GraphCodecCasesMotivation::Commenting => "commenting",
            GraphCodecCasesMotivation::Highlighting => "highlighting",
            GraphCodecCasesMotivation::Linking => "linking",
            GraphCodecCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesProperties {
    pub id: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub r#type: String,
    pub motivation: GraphCodecCasesMotivation,
    pub created: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub modified: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub exact: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub source: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesInstrument {
    pub name: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub provider: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub version: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub settings: Option<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesJson {
    pub creator: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub selector: Option<Value>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub generator: Option<Value>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub instrument: Option<Vec<GraphCodecCasesInstrument>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesAnnotationStored {
    pub annotation: Value,
    pub properties: GraphCodecCasesProperties,
    pub json: GraphCodecCasesJson,
    pub tags: Vec<String>,
    #[serde(rename = "linksTo")]
    #[serde(deserialize_with = "nullable")]
    pub links_to: Option<String>,
    pub holds: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesReadProperties {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub id: Option<String>,
    #[serde(rename = "resourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_id: Option<String>,
    pub r#type: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub motivation: Option<GraphCodecCasesMotivation>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub created: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub modified: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub source: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub exact: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub selector: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub creator: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub generator: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub instrument: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesRead {
    pub properties: GraphCodecCasesReadProperties,
    pub tags: Vec<String>,
    pub annotation: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesRefused {
    pub properties: GraphCodecCasesReadProperties,
    pub tags: Vec<String>,
    pub refused: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum GraphCodecCasesAnnotationRead {
    Read(GraphCodecCasesRead),
    Refused(GraphCodecCasesRefused),
}

impl GraphCodecCasesAnnotationRead {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["properties", "tags", "annotation"],
            allowed: Some(&["properties", "tags", "annotation"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["properties", "tags", "refused"],
            allowed: Some(&["properties", "tags", "refused"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(GraphCodecCasesAnnotationRead, Read, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesUpdates {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<Vec<Value>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub modified: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub target: Option<Value>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub id: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesUpdated {
    pub current: Value,
    pub updates: GraphCodecCasesUpdates,
    pub annotation: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesAnnotationUpdatedRefused {
    pub current: Value,
    pub updates: GraphCodecCasesUpdates,
    pub refused: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum GraphCodecCasesAnnotationUpdated {
    Updated(GraphCodecCasesUpdated),
    Refused(GraphCodecCasesAnnotationUpdatedRefused),
}

impl GraphCodecCasesAnnotationUpdated {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["current", "updates", "annotation"],
            allowed: Some(&["current", "updates", "annotation"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["current", "updates", "refused"],
            allowed: Some(&["current", "updates", "refused"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(GraphCodecCasesAnnotationUpdated, Updated, Refused);

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum GraphCodecCasesMadeAs {
    #[serde(rename = "message")]
    Message,
    #[serde(rename = "instructions")]
    Instructions,
    #[serde(rename = "tool-definitions")]
    ToolDefinitions,
}

impl GraphCodecCasesMadeAs {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            GraphCodecCasesMadeAs::Message => "message",
            GraphCodecCasesMadeAs::Instructions => "instructions",
            GraphCodecCasesMadeAs::ToolDefinitions => "tool-definitions",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesStoredProperties {
    pub id: String,
    pub name: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    pub format: String,
    pub archived: bool,
    pub created: String,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "storageUri")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub storage_uri: Option<String>,
    #[serde(rename = "madeAs")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub made_as: Option<GraphCodecCasesMadeAs>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesStoredJson {
    pub creator: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesStored {
    pub resource: Value,
    pub properties: GraphCodecCasesStoredProperties,
    pub json: GraphCodecCasesStoredJson,
    pub holds: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesResourceStoredRefused {
    pub resource: Value,
    pub refused: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum GraphCodecCasesResourceStored {
    Stored(GraphCodecCasesStored),
    Refused(GraphCodecCasesResourceStoredRefused),
}

impl GraphCodecCasesResourceStored {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["resource", "properties", "json", "holds"],
            allowed: Some(&["resource", "properties", "json", "holds"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["resource", "refused"],
            allowed: Some(&["resource", "refused"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(GraphCodecCasesResourceStored, Stored, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesResourceReadReadProperties {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub id: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub name: Option<String>,
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub format: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub archived: Option<bool>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub created: Option<String>,
    #[serde(rename = "contentChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub content_checksum: Option<String>,
    #[serde(rename = "storageUri")]
    pub storage_uri: String,
    #[serde(rename = "madeAs")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub made_as: Option<GraphCodecCasesMadeAs>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub creator: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesResourceReadRead {
    pub properties: GraphCodecCasesResourceReadReadProperties,
    pub resource: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesResourceReadRefused {
    pub properties: GraphCodecCasesResourceReadReadProperties,
    pub refused: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum GraphCodecCasesResourceRead {
    Read(GraphCodecCasesResourceReadRead),
    Refused(GraphCodecCasesResourceReadRefused),
}

impl GraphCodecCasesResourceRead {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["properties", "resource"],
            allowed: Some(&["properties", "resource"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["properties", "refused"],
            allowed: Some(&["properties", "refused"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(GraphCodecCasesResourceRead, Read, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesConversationStoredProperties {
    pub id: String,
    pub created: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesConversationStored {
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    pub began: String,
    pub properties: GraphCodecCasesConversationStoredProperties,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesTurnStoredProperties {
    pub id: String,
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    #[serde(rename = "turnId")]
    pub turn_id: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesTurnStored {
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    #[serde(rename = "turnId")]
    pub turn_id: String,
    pub properties: GraphCodecCasesTurnStoredProperties,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCasesCasesItem {
    pub why: String,
    #[serde(rename = "annotationStored")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub annotation_stored: Option<GraphCodecCasesAnnotationStored>,
    #[serde(rename = "annotationRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub annotation_read: Option<GraphCodecCasesAnnotationRead>,
    #[serde(rename = "annotationUpdated")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub annotation_updated: Option<GraphCodecCasesAnnotationUpdated>,
    #[serde(rename = "resourceStored")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_stored: Option<GraphCodecCasesResourceStored>,
    #[serde(rename = "resourceRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_read: Option<GraphCodecCasesResourceRead>,
    #[serde(rename = "conversationStored")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub conversation_stored: Option<GraphCodecCasesConversationStored>,
    #[serde(rename = "turnStored")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub turn_stored: Option<GraphCodecCasesTurnStored>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphCodecCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<GraphCodecCasesCasesItem>,
}

/// `specs/src/graph/codec-cases.json`, read as `GraphCodecCases`.
pub fn graph_codec_cases(root: &Path) -> Result<GraphCodecCases, Error> {
    read(root, "specs/src/graph/codec-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphDatabaseCasesCasesItem {
    pub why: String,
    pub kb: String,
    pub database: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphDatabaseCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<GraphDatabaseCasesCasesItem>,
}

/// `specs/src/graph/database-cases.json`, read as `GraphDatabaseCases`.
pub fn graph_database_cases(root: &Path) -> Result<GraphDatabaseCases, Error> {
    read(root, "specs/src/graph/database-cases.json")
}

/// `specs/src/graph/schema.json`, read as `types::GraphSchema`.
pub fn graph_schema(root: &Path) -> Result<types::GraphSchema, Error> {
    read(root, "specs/src/graph/schema.json")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesResourceStoredWrite {
    #[serde(rename = "resourceStored")]
    Value,
}

impl GraphStoreCasesResourceStoredWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "resourceStored";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesResourceStored {
    pub write: GraphStoreCasesResourceStoredWrite,
    pub resource: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesResourceChangedWrite {
    #[serde(rename = "resourceChanged")]
    Value,
}

impl GraphStoreCasesResourceChangedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "resourceChanged";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesResourceChanged {
    pub write: GraphStoreCasesResourceChangedWrite,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub archived: Option<bool>,
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesResourceDeletedWrite {
    #[serde(rename = "resourceDeleted")]
    Value,
}

impl GraphStoreCasesResourceDeletedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "resourceDeleted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesResourceDeleted {
    pub write: GraphStoreCasesResourceDeletedWrite,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesAnnotationStoredWrite {
    #[serde(rename = "annotationStored")]
    Value,
}

impl GraphStoreCasesAnnotationStoredWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationStored";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesAnnotationStored {
    pub write: GraphStoreCasesAnnotationStoredWrite,
    pub annotation: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesGraphCodecCasesUpdates {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<Vec<Value>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub modified: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub target: Option<Value>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub id: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesAnnotationUpdatedWrite {
    #[serde(rename = "annotationUpdated")]
    Value,
}

impl GraphStoreCasesAnnotationUpdatedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationUpdated";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesAnnotationUpdated {
    pub write: GraphStoreCasesAnnotationUpdatedWrite,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
    pub updates: GraphStoreCasesGraphCodecCasesUpdates,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesAnnotationDeletedWrite {
    #[serde(rename = "annotationDeleted")]
    Value,
}

impl GraphStoreCasesAnnotationDeletedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationDeleted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesAnnotationDeleted {
    pub write: GraphStoreCasesAnnotationDeletedWrite,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesTurnStoredWrite {
    #[serde(rename = "turnStored")]
    Value,
}

impl GraphStoreCasesTurnStoredWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "turnStored";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesTurnStored {
    pub write: GraphStoreCasesTurnStoredWrite,
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    #[serde(rename = "turnId")]
    pub turn_id: String,
    #[serde(rename = "priorTurnId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub prior_turn_id: Option<String>,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub created: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesTextsGivenWrite {
    #[serde(rename = "textsGiven")]
    Value,
}

impl GraphStoreCasesTextsGivenWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "textsGiven";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesTextsGiven {
    pub write: GraphStoreCasesTextsGivenWrite,
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    #[serde(rename = "resourceIds")]
    pub resource_ids: Vec<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesConversationDeletedWrite {
    #[serde(rename = "conversationDeleted")]
    Value,
}

impl GraphStoreCasesConversationDeletedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "conversationDeleted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesConversationDeleted {
    pub write: GraphStoreCasesConversationDeletedWrite,
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesClearedWrite {
    #[serde(rename = "cleared")]
    Value,
}

impl GraphStoreCasesClearedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "cleared";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesCleared {
    pub write: GraphStoreCasesClearedWrite,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum GraphStoreCasesWritesItem {
    ResourceStored(GraphStoreCasesResourceStored),
    ResourceChanged(GraphStoreCasesResourceChanged),
    ResourceDeleted(GraphStoreCasesResourceDeleted),
    AnnotationStored(GraphStoreCasesAnnotationStored),
    AnnotationUpdated(GraphStoreCasesAnnotationUpdated),
    AnnotationDeleted(GraphStoreCasesAnnotationDeleted),
    TurnStored(GraphStoreCasesTurnStored),
    TextsGiven(GraphStoreCasesTextsGiven),
    ConversationDeleted(GraphStoreCasesConversationDeleted),
    Cleared(GraphStoreCasesCleared),
}

impl GraphStoreCasesWritesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["write", "resource"],
            allowed: Some(&["write", "resource", "refused"]),
            fixed: &[("write", &[Literal::Text("resourceStored")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "resourceId"],
            allowed: Some(&["write", "resourceId", "archived", "entityTypes", "refused"]),
            fixed: &[("write", &[Literal::Text("resourceChanged")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "resourceId"],
            allowed: Some(&["write", "resourceId"]),
            fixed: &[("write", &[Literal::Text("resourceDeleted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "annotation"],
            allowed: Some(&["write", "annotation", "refused"]),
            fixed: &[("write", &[Literal::Text("annotationStored")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "annotationId", "updates"],
            allowed: Some(&["write", "annotationId", "updates", "refused"]),
            fixed: &[("write", &[Literal::Text("annotationUpdated")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "annotationId"],
            allowed: Some(&["write", "annotationId"]),
            fixed: &[("write", &[Literal::Text("annotationDeleted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "conversationId", "turnId", "resourceId", "created"],
            allowed: Some(&[
                "write",
                "conversationId",
                "turnId",
                "priorTurnId",
                "resourceId",
                "created",
                "refused",
            ]),
            fixed: &[("write", &[Literal::Text("turnStored")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "conversationId", "resourceIds"],
            allowed: Some(&["write", "conversationId", "resourceIds", "refused"]),
            fixed: &[("write", &[Literal::Text("textsGiven")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "conversationId"],
            allowed: Some(&["write", "conversationId"]),
            fixed: &[("write", &[Literal::Text("conversationDeleted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write"],
            allowed: Some(&["write"]),
            fixed: &[("write", &[Literal::Text("cleared")])],
            values: None,
        }],
    ];
}

union!(
    GraphStoreCasesWritesItem,
    ResourceStored,
    ResourceChanged,
    ResourceDeleted,
    AnnotationStored,
    AnnotationUpdated,
    AnnotationDeleted,
    TurnStored,
    TextsGiven,
    ConversationDeleted,
    Cleared,
);

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesResourceReadRead {
    #[serde(rename = "resourceRead")]
    Value,
}

impl GraphStoreCasesResourceReadRead {
    /// The one value it is.
    pub const VALUE: &'static str = "resourceRead";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesResourceRead {
    pub read: GraphStoreCasesResourceReadRead,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answers: Option<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesAnswers {
    pub resources: Vec<String>,
    pub total: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesResourcesListedRead {
    #[serde(rename = "resourcesListed")]
    Value,
}

impl GraphStoreCasesResourcesListedRead {
    /// The one value it is.
    pub const VALUE: &'static str = "resourcesListed";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesResourcesListed {
    pub read: GraphStoreCasesResourcesListedRead,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub search: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub archived: Option<bool>,
    pub offset: i64,
    pub limit: i64,
    pub answers: GraphStoreCasesAnswers,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesAnnotationReadRead {
    #[serde(rename = "annotationRead")]
    Value,
}

impl GraphStoreCasesAnnotationReadRead {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationRead";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesAnnotationRead {
    pub read: GraphStoreCasesAnnotationReadRead,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answers: Option<Value>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesAnnotationsOfResourceRead {
    #[serde(rename = "annotationsOfResource")]
    Value,
}

impl GraphStoreCasesAnnotationsOfResourceRead {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationsOfResource";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesAnnotationsOfResource {
    pub read: GraphStoreCasesAnnotationsOfResourceRead,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub answers: Vec<String>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum GraphStoreCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl GraphStoreCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            GraphStoreCasesMotivation::Assessing => "assessing",
            GraphStoreCasesMotivation::Commenting => "commenting",
            GraphStoreCasesMotivation::Highlighting => "highlighting",
            GraphStoreCasesMotivation::Linking => "linking",
            GraphStoreCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum GraphStoreCasesKind {
    #[serde(rename = "annotation")]
    Annotation,
    #[serde(rename = "conversation")]
    Conversation,
}

impl GraphStoreCasesKind {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            GraphStoreCasesKind::Annotation => "annotation",
            GraphStoreCasesKind::Conversation => "conversation",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesAnswersItem {
    pub kind: GraphStoreCasesKind,
    pub id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesReferencedByRead {
    #[serde(rename = "referencedBy")]
    Value,
}

impl GraphStoreCasesReferencedByRead {
    /// The one value it is.
    pub const VALUE: &'static str = "referencedBy";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesReferencedBy {
    pub read: GraphStoreCasesReferencedByRead,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub motivation: Option<GraphStoreCasesMotivation>,
    pub answers: Vec<GraphStoreCasesAnswersItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesTurnsItem {
    #[serde(rename = "turnId")]
    pub turn_id: String,
    #[serde(rename = "priorTurnId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub prior_turn_id: Option<String>,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesConversationReadAnswers {
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    pub created: String,
    pub turns: Vec<GraphStoreCasesTurnsItem>,
    pub given: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesConversationReadRead {
    #[serde(rename = "conversationRead")]
    Value,
}

impl GraphStoreCasesConversationReadRead {
    /// The one value it is.
    pub const VALUE: &'static str = "conversationRead";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesConversationRead {
    pub read: GraphStoreCasesConversationReadRead,
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answers: Option<GraphStoreCasesConversationReadAnswers>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesAnswersValue {
    pub annotations: Vec<String>,
    pub bidirectional: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesConnectionsRead {
    #[serde(rename = "connections")]
    Value,
}

impl GraphStoreCasesConnectionsRead {
    /// The one value it is.
    pub const VALUE: &'static str = "connections";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesConnections {
    pub read: GraphStoreCasesConnectionsRead,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub answers: BTreeMap<String, GraphStoreCasesAnswersValue>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesEntityTypesCountedAnswersItem {
    pub r#type: String,
    pub count: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum GraphStoreCasesEntityTypesCountedRead {
    #[serde(rename = "entityTypesCounted")]
    Value,
}

impl GraphStoreCasesEntityTypesCountedRead {
    /// The one value it is.
    pub const VALUE: &'static str = "entityTypesCounted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesEntityTypesCounted {
    pub read: GraphStoreCasesEntityTypesCountedRead,
    pub answers: Vec<GraphStoreCasesEntityTypesCountedAnswersItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum GraphStoreCasesReadsItem {
    ResourceRead(GraphStoreCasesResourceRead),
    ResourcesListed(GraphStoreCasesResourcesListed),
    AnnotationRead(GraphStoreCasesAnnotationRead),
    AnnotationsOfResource(GraphStoreCasesAnnotationsOfResource),
    ReferencedBy(GraphStoreCasesReferencedBy),
    ConversationRead(GraphStoreCasesConversationRead),
    Connections(GraphStoreCasesConnections),
    EntityTypesCounted(GraphStoreCasesEntityTypesCounted),
}

impl GraphStoreCasesReadsItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["read", "resourceId"],
            allowed: Some(&["read", "resourceId", "answers"]),
            fixed: &[("read", &[Literal::Text("resourceRead")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "entityTypes", "offset", "limit", "answers"],
            allowed: Some(&[
                "read",
                "entityTypes",
                "search",
                "archived",
                "offset",
                "limit",
                "answers",
            ]),
            fixed: &[("read", &[Literal::Text("resourcesListed")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "annotationId"],
            allowed: Some(&["read", "annotationId", "answers"]),
            fixed: &[("read", &[Literal::Text("annotationRead")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "resourceId", "answers"],
            allowed: Some(&["read", "resourceId", "answers"]),
            fixed: &[("read", &[Literal::Text("annotationsOfResource")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "resourceId", "answers"],
            allowed: Some(&["read", "resourceId", "motivation", "answers"]),
            fixed: &[("read", &[Literal::Text("referencedBy")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "conversationId"],
            allowed: Some(&["read", "conversationId", "answers"]),
            fixed: &[("read", &[Literal::Text("conversationRead")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "resourceId", "answers"],
            allowed: Some(&["read", "resourceId", "answers"]),
            fixed: &[("read", &[Literal::Text("connections")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "answers"],
            allowed: Some(&["read", "answers"]),
            fixed: &[("read", &[Literal::Text("entityTypesCounted")])],
            values: None,
        }],
    ];
}

union!(
    GraphStoreCasesReadsItem,
    ResourceRead,
    ResourcesListed,
    AnnotationRead,
    AnnotationsOfResource,
    ReferencedBy,
    ConversationRead,
    Connections,
    EntityTypesCounted,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCasesCasesItem {
    pub why: String,
    pub writes: Vec<GraphStoreCasesWritesItem>,
    pub reads: Vec<GraphStoreCasesReadsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct GraphStoreCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<GraphStoreCasesCasesItem>,
}

/// `specs/src/graph/store-cases.json`, read as `GraphStoreCases`.
pub fn graph_store_cases(root: &Path) -> Result<GraphStoreCases, Error> {
    read(root, "specs/src/graph/store-cases.json")
}

/// `specs/src/identifiers/kinds.json`, read as `types::IdentifiersKinds`.
pub fn identifiers_kinds(root: &Path) -> Result<types::IdentifiersKinds, Error> {
    read(root, "specs/src/identifiers/kinds.json")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum IdentifiersLinkCasesKnowledgeBaseKind {
    #[serde(rename = "knowledge-base")]
    Value,
}

impl IdentifiersLinkCasesKnowledgeBaseKind {
    /// The one value it is.
    pub const VALUE: &'static str = "knowledge-base";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesKnowledgeBase {
    pub kind: IdentifiersLinkCasesKnowledgeBaseKind,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum IdentifiersLinkCasesResourceKind {
    #[serde(rename = "resource")]
    Value,
}

impl IdentifiersLinkCasesResourceKind {
    /// The one value it is.
    pub const VALUE: &'static str = "resource";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesResource {
    pub kind: IdentifiersLinkCasesResourceKind,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum IdentifiersLinkCasesAnnotationKind {
    #[serde(rename = "annotation")]
    Value,
}

impl IdentifiersLinkCasesAnnotationKind {
    /// The one value it is.
    pub const VALUE: &'static str = "annotation";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesAnnotation {
    pub kind: IdentifiersLinkCasesAnnotationKind,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum IdentifiersLinkCasesVocabularyKind {
    #[serde(rename = "vocabulary")]
    Value,
}

impl IdentifiersLinkCasesVocabularyKind {
    /// The one value it is.
    pub const VALUE: &'static str = "vocabulary";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesVocabulary {
    pub kind: IdentifiersLinkCasesVocabularyKind,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum IdentifiersLinkCasesPrincipalKind {
    #[serde(rename = "principal")]
    Value,
}

impl IdentifiersLinkCasesPrincipalKind {
    /// The one value it is.
    pub const VALUE: &'static str = "principal";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesPrincipal {
    pub kind: IdentifiersLinkCasesPrincipalKind,
    #[serde(rename = "principalDid")]
    pub principal_did: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum IdentifiersLinkCasesConversationKind {
    #[serde(rename = "conversation")]
    Value,
}

impl IdentifiersLinkCasesConversationKind {
    /// The one value it is.
    pub const VALUE: &'static str = "conversation";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesConversation {
    pub kind: IdentifiersLinkCasesConversationKind,
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum IdentifiersLinkCasesNames {
    KnowledgeBase(IdentifiersLinkCasesKnowledgeBase),
    Resource(IdentifiersLinkCasesResource),
    Annotation(IdentifiersLinkCasesAnnotation),
    Vocabulary(IdentifiersLinkCasesVocabulary),
    Principal(IdentifiersLinkCasesPrincipal),
    Conversation(IdentifiersLinkCasesConversation),
}

impl IdentifiersLinkCasesNames {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["kind"],
            allowed: Some(&["kind"]),
            fixed: &[("kind", &[Literal::Text("knowledge-base")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "resourceId"],
            allowed: Some(&["kind", "resourceId"]),
            fixed: &[("kind", &[Literal::Text("resource")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "resourceId", "annotationId"],
            allowed: Some(&["kind", "resourceId", "annotationId"]),
            fixed: &[("kind", &[Literal::Text("annotation")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind"],
            allowed: Some(&["kind"]),
            fixed: &[("kind", &[Literal::Text("vocabulary")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "principalDid"],
            allowed: Some(&["kind", "principalDid"]),
            fixed: &[("kind", &[Literal::Text("principal")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "conversationId"],
            allowed: Some(&["kind", "conversationId"]),
            fixed: &[("kind", &[Literal::Text("conversation")])],
            values: None,
        }],
    ];
}

union!(
    IdentifiersLinkCasesNames,
    KnowledgeBase,
    Resource,
    Annotation,
    Vocabulary,
    Principal,
    Conversation,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesLinksItem {
    pub why: String,
    pub link: String,
    #[serde(rename = "knowledgeBase")]
    pub knowledge_base: String,
    pub names: IdentifiersLinkCasesNames,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesSpellingsItem {
    pub why: String,
    pub spelling: String,
    #[serde(rename = "knowledgeBase")]
    pub knowledge_base: String,
    pub names: IdentifiersLinkCasesNames,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCasesRefusedItem {
    pub why: String,
    pub link: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct IdentifiersLinkCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub links: Vec<IdentifiersLinkCasesLinksItem>,
    pub spellings: Vec<IdentifiersLinkCasesSpellingsItem>,
    pub refused: Vec<IdentifiersLinkCasesRefusedItem>,
}

/// `specs/src/identifiers/link-cases.json`, read as `IdentifiersLinkCases`.
pub fn identifiers_link_cases(root: &Path) -> Result<IdentifiersLinkCases, Error> {
    read(root, "specs/src/identifiers/link-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum InferenceDriverCasesInferenceProvider {
    #[serde(rename = "anthropic")]
    Anthropic,
    #[serde(rename = "google")]
    Google,
    #[serde(rename = "llamacpp")]
    Llamacpp,
    #[serde(rename = "ollama")]
    Ollama,
    #[serde(rename = "openai")]
    Openai,
    #[serde(rename = "together")]
    Together,
    #[serde(rename = "vllm")]
    Vllm,
}

impl InferenceDriverCasesInferenceProvider {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            InferenceDriverCasesInferenceProvider::Anthropic => "anthropic",
            InferenceDriverCasesInferenceProvider::Google => "google",
            InferenceDriverCasesInferenceProvider::Llamacpp => "llamacpp",
            InferenceDriverCasesInferenceProvider::Ollama => "ollama",
            InferenceDriverCasesInferenceProvider::Openai => "openai",
            InferenceDriverCasesInferenceProvider::Together => "together",
            InferenceDriverCasesInferenceProvider::Vllm => "vllm",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesProvidersValue {
    #[serde(rename = "keyHeader")]
    pub key_header: String,
    #[serde(rename = "keyValue")]
    pub key_value: String,
    #[serde(rename = "atOnce")]
    pub at_once: i64,
    #[serde(rename = "checksYield")]
    pub checks_yield: bool,
    #[serde(rename = "connectSeconds")]
    pub connect_seconds: i64,
    #[serde(rename = "limitsSeconds")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub limits_seconds: Option<i64>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct InferenceDriverCasesModelsValueThinkingOff;

constant!(InferenceDriverCasesModelsValueThinkingOff, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesModelsValue {
    pub provider: InferenceDriverCasesInferenceProvider,
    #[serde(rename = "contextTokens")]
    pub context_tokens: i64,
    #[serde(rename = "maxInputTokens")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub max_input_tokens: Option<i64>,
    #[serde(rename = "maxOutputTokens")]
    pub max_output_tokens: i64,
    #[serde(rename = "acceptsTemperature")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub accepts_temperature: Option<bool>,
    #[serde(rename = "holdsToSchema")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub holds_to_schema: Option<bool>,
    #[serde(rename = "thinkingOff")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub thinking_off: Option<InferenceDriverCasesModelsValueThinkingOff>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub efforts: Option<Vec<String>>,
    #[serde(rename = "leastBudget")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub least_budget: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesFailure {
    pub row: String,
    pub says: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub raises: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<i64>,
    #[serde(rename = "stopReason")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_reason: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesUnmadeItem {
    pub why: String,
    pub name: String,
    pub model: String,
    pub failure: InferenceDriverCasesFailure,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesLimitsItem {
    pub why: String,
    pub name: String,
    pub model: String,
    pub asked: Vec<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answer: Option<Value>,
    #[serde(rename = "answerText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answer_text: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub limits: Option<Value>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub failure: Option<InferenceDriverCasesFailure>,
    pub logged: Vec<String>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum InferenceDriverCasesService {
    #[serde(rename = "worker")]
    Worker,
    #[serde(rename = "librarian")]
    Librarian,
}

impl InferenceDriverCasesService {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            InferenceDriverCasesService::Worker => "worker",
            InferenceDriverCasesService::Librarian => "librarian",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesElements {
    pub service: InferenceDriverCasesService,
    pub format: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesRequestsItem {
    pub why: String,
    pub name: String,
    pub model: String,
    pub prompt: String,
    #[serde(rename = "maxTokens")]
    pub max_tokens: i64,
    pub temperature: f64,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub elements: Option<InferenceDriverCasesElements>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub path: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<BTreeMap<String, Value>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub failure: Option<InferenceDriverCasesFailure>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesAnswersItem {
    pub why: String,
    pub name: String,
    pub model: String,
    pub structured: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answer: Option<Value>,
    #[serde(rename = "answerText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answer_text: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub text: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub elements: Option<Vec<BTreeMap<String, Value>>>,
    #[serde(rename = "stopReason")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_reason: Option<String>,
    #[serde(rename = "inputTokens")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub input_tokens: Option<i64>,
    #[serde(rename = "outputTokens")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub output_tokens: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub failure: Option<InferenceDriverCasesFailure>,
    pub logged: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesItemAnswersItem {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub headers: Option<BTreeMap<String, String>>,
    #[serde(rename = "dateIn")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub date_in: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<BTreeMap<String, Value>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesAskingsItem {
    pub why: String,
    pub name: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub provider: Option<InferenceDriverCasesInferenceProvider>,
    pub answers: Vec<InferenceDriverCasesItemAnswersItem>,
    #[serde(rename = "leastWaitsMs")]
    pub least_waits_ms: Vec<i64>,
    #[serde(rename = "mostWaitsMs")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub most_waits_ms: Option<Vec<i64>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub fails: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCasesCountedItem {
    pub why: String,
    pub name: String,
    pub providers: Vec<InferenceDriverCasesInferenceProvider>,
    pub structured: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub fails: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub detail: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub outcome: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct InferenceDriverCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub providers:
        BTreeMap<InferenceDriverCasesInferenceProvider, InferenceDriverCasesProvidersValue>,
    pub models: BTreeMap<String, InferenceDriverCasesModelsValue>,
    pub unmade: Vec<InferenceDriverCasesUnmadeItem>,
    pub limits: Vec<InferenceDriverCasesLimitsItem>,
    pub requests: Vec<InferenceDriverCasesRequestsItem>,
    pub answers: Vec<InferenceDriverCasesAnswersItem>,
    pub askings: Vec<InferenceDriverCasesAskingsItem>,
    pub counted: Vec<InferenceDriverCasesCountedItem>,
}

/// `specs/src/inference/driver-cases.json`, read as `InferenceDriverCases`.
pub fn inference_driver_cases(root: &Path) -> Result<InferenceDriverCases, Error> {
    read(root, "specs/src/inference/driver-cases.json")
}

/// `specs/src/inference/provider-keys.json`, read as `types::InferenceProviderKeys`.
pub fn inference_provider_keys(root: &Path) -> Result<types::InferenceProviderKeys, Error> {
    read(root, "specs/src/inference/provider-keys.json")
}

/// `specs/src/jobs/budgets.json`, read as `types::JobsBudgets`.
pub fn jobs_budgets(root: &Path) -> Result<types::JobsBudgets, Error> {
    read(root, "specs/src/jobs/budgets.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum JobsFilterCasesJobType {
    #[serde(rename = "mark")]
    Mark,
    #[serde(rename = "yield")]
    Yield,
}

impl JobsFilterCasesJobType {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            JobsFilterCasesJobType::Mark => "mark",
            JobsFilterCasesJobType::Yield => "yield",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum JobsFilterCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl JobsFilterCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            JobsFilterCasesMotivation::Assessing => "assessing",
            JobsFilterCasesMotivation::Commenting => "commenting",
            JobsFilterCasesMotivation::Highlighting => "highlighting",
            JobsFilterCasesMotivation::Linking => "linking",
            JobsFilterCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum JobsFilterCasesJobYield {
    #[serde(rename = "resource")]
    Resource,
    #[serde(rename = "anchored-text")]
    AnchoredText,
}

impl JobsFilterCasesJobYield {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            JobsFilterCasesJobYield::Resource => "resource",
            JobsFilterCasesJobYield::AnchoredText => "anchored-text",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum JobsFilterCasesParamsMediaType {
    #[serde(rename = "application/pdf")]
    Value,
}

impl JobsFilterCasesParamsMediaType {
    /// The one value it is.
    pub const VALUE: &'static str = "application/pdf";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsFilterCasesParams {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub motivation: Option<JobsFilterCasesMotivation>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub yields: Option<JobsFilterCasesJobYield>,
    #[serde(rename = "mediaType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub media_type: Option<JobsFilterCasesParamsMediaType>,
    #[serde(rename = "schemaId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub schema_id: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub categories: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub title: Option<String>,
    #[serde(rename = "storageUri")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub storage_uri: Option<String>,
    #[serde(rename = "outputMediaType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub output_media_type: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub tone: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub language: Option<String>,
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
    #[serde(rename = "resourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_id: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsFilterCasesJob {
    #[serde(rename = "jobType")]
    pub job_type: JobsFilterCasesJobType,
    pub params: JobsFilterCasesParams,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsFilterCasesCasesItem {
    pub why: String,
    pub filter: Value,
    pub job: JobsFilterCasesJob,
    pub matches: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsFilterCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<JobsFilterCasesCasesItem>,
}

/// `specs/src/jobs/filter-cases.json`, read as `JobsFilterCases`.
pub fn jobs_filter_cases(root: &Path) -> Result<JobsFilterCases, Error> {
    read(root, "specs/src/jobs/filter-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsIdCasesCasesItem {
    pub why: String,
    pub requester: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub key: String,
    pub id: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsIdCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<JobsIdCasesCasesItem>,
}

/// `specs/src/jobs/id-cases.json`, read as `JobsIdCases`.
pub fn jobs_id_cases(root: &Path) -> Result<JobsIdCases, Error> {
    read(root, "specs/src/jobs/id-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum JobsRetryCasesFailureClass {
    #[serde(rename = "transient")]
    Transient,
    #[serde(rename = "deterministic")]
    Deterministic,
    #[serde(rename = "withheld")]
    Withheld,
}

impl JobsRetryCasesFailureClass {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            JobsRetryCasesFailureClass::Transient => "transient",
            JobsRetryCasesFailureClass::Deterministic => "deterministic",
            JobsRetryCasesFailureClass::Withheld => "withheld",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct JobsRetryCasesCasesItemStopAsked;

constant!(JobsRetryCasesCasesItemStopAsked, bool, true);

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct JobsRetryCasesCasesItemResourceMade;

constant!(JobsRetryCasesCasesItemResourceMade, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsRetryCasesCasesItem {
    pub why: String,
    #[serde(rename = "retryCount")]
    pub retry_count: i64,
    #[serde(rename = "maxRetries")]
    pub max_retries: i64,
    #[serde(rename = "failureClass")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub failure_class: Option<JobsRetryCasesFailureClass>,
    #[serde(rename = "stopAsked")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_asked: Option<JobsRetryCasesCasesItemStopAsked>,
    #[serde(rename = "resourceMade")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_made: Option<JobsRetryCasesCasesItemResourceMade>,
    pub retries: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsRetryCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<JobsRetryCasesCasesItem>,
}

/// `specs/src/jobs/retry-cases.json`, read as `JobsRetryCases`.
pub fn jobs_retry_cases(root: &Path) -> Result<JobsRetryCases, Error> {
    read(root, "specs/src/jobs/retry-cases.json")
}

/// `specs/src/jobs/storage.json`, read as `types::JobsStorage`.
pub fn jobs_storage(root: &Path) -> Result<types::JobsStorage, Error> {
    read(root, "specs/src/jobs/storage.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum JobsTurnCasesJobType {
    #[serde(rename = "mark")]
    Mark,
    #[serde(rename = "yield")]
    Yield,
}

impl JobsTurnCasesJobType {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            JobsTurnCasesJobType::Mark => "mark",
            JobsTurnCasesJobType::Yield => "yield",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum JobsTurnCasesJobYield {
    #[serde(rename = "resource")]
    Resource,
    #[serde(rename = "anchored-text")]
    AnchoredText,
}

impl JobsTurnCasesJobYield {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            JobsTurnCasesJobYield::Resource => "resource",
            JobsTurnCasesJobYield::AnchoredText => "anchored-text",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum JobsTurnCasesStatus {
    #[serde(rename = "pending")]
    Pending,
    #[serde(rename = "running")]
    Running,
    #[serde(rename = "complete")]
    Complete,
    #[serde(rename = "failed")]
    Failed,
    #[serde(rename = "cancelled")]
    Cancelled,
}

impl JobsTurnCasesStatus {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            JobsTurnCasesStatus::Pending => "pending",
            JobsTurnCasesStatus::Running => "running",
            JobsTurnCasesStatus::Complete => "complete",
            JobsTurnCasesStatus::Failed => "failed",
            JobsTurnCasesStatus::Cancelled => "cancelled",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum JobsTurnCasesAskedOf {
    #[serde(rename = "claimant")]
    Claimant,
    #[serde(rename = "another")]
    Another,
}

impl JobsTurnCasesAskedOf {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            JobsTurnCasesAskedOf::Claimant => "claimant",
            JobsTurnCasesAskedOf::Another => "another",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct JobsTurnCasesQueueItemRule;

constant!(JobsTurnCasesQueueItemRule, bool, true);

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct JobsTurnCasesQueueItemByHand;

constant!(JobsTurnCasesQueueItemByHand, bool, true);

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct JobsTurnCasesQueueItemReplaces;

constant!(JobsTurnCasesQueueItemReplaces, bool, true);

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct JobsTurnCasesQueueItemStopAsked;

constant!(JobsTurnCasesQueueItemStopAsked, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsTurnCasesQueueItem {
    pub id: String,
    #[serde(rename = "jobType")]
    pub job_type: JobsTurnCasesJobType,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub yields: Option<JobsTurnCasesJobYield>,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub status: JobsTurnCasesStatus,
    pub created: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub rule: Option<JobsTurnCasesQueueItemRule>,
    #[serde(rename = "askedOf")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub asked_of: Option<JobsTurnCasesAskedOf>,
    #[serde(rename = "byHand")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub by_hand: Option<JobsTurnCasesQueueItemByHand>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub makes: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub replaces: Option<JobsTurnCasesQueueItemReplaces>,
    #[serde(rename = "stopAsked")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_asked: Option<JobsTurnCasesQueueItemStopAsked>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsTurnCasesCasesItem {
    pub why: String,
    pub queue: Vec<JobsTurnCasesQueueItem>,
    pub turns: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JobsTurnCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<JobsTurnCasesCasesItem>,
}

/// `specs/src/jobs/turn-cases.json`, read as `JobsTurnCases`.
pub fn jobs_turn_cases(root: &Path) -> Result<JobsTurnCases, Error> {
    read(root, "specs/src/jobs/turn-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JsonBinaryCasesCasesItem {
    pub why: String,
    pub text: String,
    #[serde(deserialize_with = "nullable")]
    pub bytes: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JsonBinaryCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<JsonBinaryCasesCasesItem>,
}

/// `specs/src/json/binary-cases.json`, read as `JsonBinaryCases`.
pub fn json_binary_cases(root: &Path) -> Result<JsonBinaryCases, Error> {
    read(root, "specs/src/json/binary-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JsonNumberCasesCasesItem {
    pub why: String,
    pub read: String,
    pub written: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct JsonNumberCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<JsonNumberCasesCasesItem>,
}

/// `specs/src/json/number-cases.json`, read as `JsonNumberCases`.
pub fn json_number_cases(root: &Path) -> Result<JsonNumberCases, Error> {
    read(root, "specs/src/json/number-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct KbIdentityCasesCasesItem {
    pub why: String,
    pub dir: String,
    #[serde(deserialize_with = "nullable")]
    pub config: Option<String>,
    pub refused: bool,
    #[serde(deserialize_with = "nullable")]
    pub name: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub domain: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub did: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub resource: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct KbIdentityCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<KbIdentityCasesCasesItem>,
}

/// `specs/src/kb-identity/cases.json`, read as `KbIdentityCases`.
pub fn kb_identity_cases(root: &Path) -> Result<KbIdentityCases, Error> {
    read(root, "specs/src/kb-identity/cases.json")
}

/// `specs/src/librarian/answer-formats.json`, read as `types::LibrarianAnswerFormats`.
pub fn librarian_answer_formats(root: &Path) -> Result<types::LibrarianAnswerFormats, Error> {
    read(root, "specs/src/librarian/answer-formats.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianDeriveViewsCasesGraphConnection {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "resourceName")]
    pub resource_name: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    pub bidirectional: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianDeriveViewsCasesGraphCiter {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "resourceName")]
    pub resource_name: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianDeriveViewsCasesKnowledgeGraphViews {
    pub connections: Vec<LibrarianDeriveViewsCasesGraphConnection>,
    #[serde(rename = "citedBy")]
    pub cited_by: Vec<LibrarianDeriveViewsCasesGraphCiter>,
    #[serde(rename = "citedByCount")]
    pub cited_by_count: i64,
    #[serde(rename = "siblingEntityTypes")]
    pub sibling_entity_types: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianDeriveViewsCasesCasesItem {
    pub why: String,
    pub graph: Value,
    pub resource: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub annotation: Option<String>,
    pub views: LibrarianDeriveViewsCasesKnowledgeGraphViews,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianDeriveViewsCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<LibrarianDeriveViewsCasesCasesItem>,
}

/// `specs/src/librarian/derive-views-cases.json`, read as `LibrarianDeriveViewsCases`.
pub fn librarian_derive_views_cases(root: &Path) -> Result<LibrarianDeriveViewsCases, Error> {
    read(root, "specs/src/librarian/derive-views-cases.json")
}

/// `specs/src/librarian/followed.json`, read as `types::LibrarianFollowed`.
pub fn librarian_followed(root: &Path) -> Result<types::LibrarianFollowed, Error> {
    read(root, "specs/src/librarian/followed.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianKnowledgeGraphCasesConnectionsItem {
    pub resource: Value,
    pub bidirectional: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianKnowledgeGraphCasesFurtherValue {
    pub connections: Vec<LibrarianKnowledgeGraphCasesConnectionsItem>,
    #[serde(rename = "referencedBy")]
    pub referenced_by: Vec<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianKnowledgeGraphCasesGraph {
    pub resource: Vec<Option<Value>>,
    pub connections: Vec<LibrarianKnowledgeGraphCasesConnectionsItem>,
    #[serde(rename = "referencedBy")]
    pub referenced_by: Vec<Value>,
    pub annotations: Vec<Value>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub further: Option<BTreeMap<String, LibrarianKnowledgeGraphCasesFurtherValue>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianKnowledgeGraphCasesResourceAnnotations {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub annotations: Vec<Value>,
    pub version: i64,
    #[serde(rename = "updatedAt")]
    pub updated_at: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianKnowledgeGraphCasesResourceView {
    pub resource: Value,
    pub annotations: LibrarianKnowledgeGraphCasesResourceAnnotations,
    #[serde(rename = "lastSequence")]
    pub last_sequence: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianKnowledgeGraphCasesAnswers {
    pub why: String,
    pub resource: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub depth: Option<i64>,
    pub graph: LibrarianKnowledgeGraphCasesGraph,
    pub views: BTreeMap<String, LibrarianKnowledgeGraphCasesResourceView>,
    pub applied: bool,
    pub waited: i64,
    #[serde(rename = "knowledgeGraph")]
    pub knowledge_graph: Value,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum LibrarianKnowledgeGraphCasesFailsFails {
    #[serde(rename = "unknown")]
    Unknown,
    #[serde(rename = "behind")]
    Behind,
}

impl LibrarianKnowledgeGraphCasesFailsFails {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            LibrarianKnowledgeGraphCasesFailsFails::Unknown => "unknown",
            LibrarianKnowledgeGraphCasesFailsFails::Behind => "behind",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianKnowledgeGraphCasesFails {
    pub why: String,
    pub resource: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub depth: Option<i64>,
    pub graph: LibrarianKnowledgeGraphCasesGraph,
    pub views: BTreeMap<String, LibrarianKnowledgeGraphCasesResourceView>,
    pub applied: bool,
    pub waited: i64,
    pub fails: LibrarianKnowledgeGraphCasesFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianKnowledgeGraphCasesCasesItem {
    Answers(LibrarianKnowledgeGraphCasesAnswers),
    Fails(LibrarianKnowledgeGraphCasesFails),
}

impl LibrarianKnowledgeGraphCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why",
                "resource",
                "graph",
                "views",
                "applied",
                "waited",
                "knowledgeGraph",
            ],
            allowed: Some(&[
                "why",
                "resource",
                "depth",
                "graph",
                "views",
                "applied",
                "waited",
                "knowledgeGraph",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why", "resource", "graph", "views", "applied", "waited", "fails",
            ],
            allowed: Some(&[
                "why", "resource", "depth", "graph", "views", "applied", "waited", "fails",
            ]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(LibrarianKnowledgeGraphCasesCasesItem, Answers, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianKnowledgeGraphCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<LibrarianKnowledgeGraphCasesCasesItem>,
}

/// `specs/src/librarian/knowledge-graph-cases.json`, read as `LibrarianKnowledgeGraphCases`.
pub fn librarian_knowledge_graph_cases(root: &Path) -> Result<LibrarianKnowledgeGraphCases, Error> {
    read(root, "specs/src/librarian/knowledge-graph-cases.json")
}

/// `specs/src/librarian/messages.json`, read as `types::LibrarianMessages`.
pub fn librarian_messages(root: &Path) -> Result<types::LibrarianMessages, Error> {
    read(root, "specs/src/librarian/messages.json")
}

/// `specs/src/librarian/places.json`, read as `types::LibrarianPlaces`.
pub fn librarian_places(root: &Path) -> Result<types::LibrarianPlaces, Error> {
    read(root, "specs/src/librarian/places.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesElements {
    pub score: Value,
    #[serde(rename = "reference-suggestions")]
    pub reference_suggestions: Value,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum LibrarianPromptCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl LibrarianPromptCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            LibrarianPromptCasesMotivation::Assessing => "assessing",
            LibrarianPromptCasesMotivation::Commenting => "commenting",
            LibrarianPromptCasesMotivation::Highlighting => "highlighting",
            LibrarianPromptCasesMotivation::Linking => "linking",
            LibrarianPromptCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesCandidatesItem {
    pub id: String,
    pub name: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesFrom {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub selected: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub hint: Option<String>,
    pub motivation: LibrarianPromptCasesMotivation,
    pub source: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub body: Option<String>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    pub connected: Vec<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub relationship: Option<String>,
    pub candidates: Vec<LibrarianPromptCasesCandidatesItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesObject {
    pub repeat: String,
    pub times: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianPromptCasesTextItem {
    String(String),
    Object(LibrarianPromptCasesObject),
}

impl LibrarianPromptCasesTextItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["repeat", "times"],
            allowed: Some(&["repeat", "times"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(LibrarianPromptCasesTextItem, String, Object);

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianPromptCasesText {
    String(String),
    Array(Vec<LibrarianPromptCasesTextItem>),
}

impl LibrarianPromptCasesText {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::List,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
    ];
}

union!(LibrarianPromptCasesText, String, Array);

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum LibrarianPromptCasesScorePrompt {
    #[serde(rename = "score")]
    Value,
}

impl LibrarianPromptCasesScorePrompt {
    /// The one value it is.
    pub const VALUE: &'static str = "score";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesScore {
    pub why: String,
    pub prompt: LibrarianPromptCasesScorePrompt,
    pub from: LibrarianPromptCasesFrom,
    pub text: LibrarianPromptCasesText,
    #[serde(rename = "maxTokens")]
    pub max_tokens: i64,
    pub temperature: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesRelationshipFrom {
    pub passage: String,
    pub connected: Vec<String>,
    #[serde(rename = "citedBy")]
    pub cited_by: Vec<String>,
    #[serde(rename = "siblingEntityTypes")]
    pub sibling_entity_types: Vec<String>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum LibrarianPromptCasesRelationshipPrompt {
    #[serde(rename = "relationship")]
    Value,
}

impl LibrarianPromptCasesRelationshipPrompt {
    /// The one value it is.
    pub const VALUE: &'static str = "relationship";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesRelationship {
    pub why: String,
    pub prompt: LibrarianPromptCasesRelationshipPrompt,
    pub from: LibrarianPromptCasesRelationshipFrom,
    pub text: LibrarianPromptCasesText,
    #[serde(rename = "maxTokens")]
    pub max_tokens: i64,
    pub temperature: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesResourceSummaryFrom {
    pub name: String,
    pub content: LibrarianPromptCasesText,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum LibrarianPromptCasesResourceSummaryPrompt {
    #[serde(rename = "resource-summary")]
    Value,
}

impl LibrarianPromptCasesResourceSummaryPrompt {
    /// The one value it is.
    pub const VALUE: &'static str = "resource-summary";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesResourceSummary {
    pub why: String,
    pub prompt: LibrarianPromptCasesResourceSummaryPrompt,
    pub from: LibrarianPromptCasesResourceSummaryFrom,
    pub text: LibrarianPromptCasesText,
    #[serde(rename = "maxTokens")]
    pub max_tokens: i64,
    pub temperature: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesReferenceSuggestionsFrom {
    pub title: String,
    #[serde(rename = "entityType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_type: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stub: Option<LibrarianPromptCasesText>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum LibrarianPromptCasesReferenceSuggestionsPrompt {
    #[serde(rename = "reference-suggestions")]
    Value,
}

impl LibrarianPromptCasesReferenceSuggestionsPrompt {
    /// The one value it is.
    pub const VALUE: &'static str = "reference-suggestions";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesReferenceSuggestions {
    pub why: String,
    pub prompt: LibrarianPromptCasesReferenceSuggestionsPrompt,
    pub from: LibrarianPromptCasesReferenceSuggestionsFrom,
    pub text: LibrarianPromptCasesText,
    #[serde(rename = "maxTokens")]
    pub max_tokens: i64,
    pub temperature: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesAnnotationSummaryFrom {
    pub resource: String,
    pub before: LibrarianPromptCasesText,
    pub selected: String,
    pub after: LibrarianPromptCasesText,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum LibrarianPromptCasesAnnotationSummaryPrompt {
    #[serde(rename = "annotation-summary")]
    Value,
}

impl LibrarianPromptCasesAnnotationSummaryPrompt {
    /// The one value it is.
    pub const VALUE: &'static str = "annotation-summary";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCasesAnnotationSummary {
    pub why: String,
    pub prompt: LibrarianPromptCasesAnnotationSummaryPrompt,
    pub from: LibrarianPromptCasesAnnotationSummaryFrom,
    pub text: LibrarianPromptCasesText,
    #[serde(rename = "maxTokens")]
    pub max_tokens: i64,
    pub temperature: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianPromptCasesCasesItem {
    Score(LibrarianPromptCasesScore),
    Relationship(LibrarianPromptCasesRelationship),
    ResourceSummary(LibrarianPromptCasesResourceSummary),
    ReferenceSuggestions(LibrarianPromptCasesReferenceSuggestions),
    AnnotationSummary(LibrarianPromptCasesAnnotationSummary),
}

impl LibrarianPromptCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "prompt", "from", "text", "maxTokens", "temperature"],
            allowed: Some(&["why", "prompt", "from", "text", "maxTokens", "temperature"]),
            fixed: &[("prompt", &[Literal::Text("score")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "prompt", "from", "text", "maxTokens", "temperature"],
            allowed: Some(&["why", "prompt", "from", "text", "maxTokens", "temperature"]),
            fixed: &[("prompt", &[Literal::Text("relationship")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "prompt", "from", "text", "maxTokens", "temperature"],
            allowed: Some(&["why", "prompt", "from", "text", "maxTokens", "temperature"]),
            fixed: &[("prompt", &[Literal::Text("resource-summary")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "prompt", "from", "text", "maxTokens", "temperature"],
            allowed: Some(&["why", "prompt", "from", "text", "maxTokens", "temperature"]),
            fixed: &[("prompt", &[Literal::Text("reference-suggestions")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "prompt", "from", "text", "maxTokens", "temperature"],
            allowed: Some(&["why", "prompt", "from", "text", "maxTokens", "temperature"]),
            fixed: &[("prompt", &[Literal::Text("annotation-summary")])],
            values: None,
        }],
    ];
}

union!(
    LibrarianPromptCasesCasesItem,
    Score,
    Relationship,
    ResourceSummary,
    ReferenceSuggestions,
    AnnotationSummary,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianPromptCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub elements: LibrarianPromptCasesElements,
    pub cases: Vec<LibrarianPromptCasesCasesItem>,
}

/// `specs/src/librarian/prompt-cases.json`, read as `LibrarianPromptCases`.
pub fn librarian_prompt_cases(root: &Path) -> Result<LibrarianPromptCases, Error> {
    read(root, "specs/src/librarian/prompt-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianReplyCasesScoresItem {
    pub candidate: i64,
    pub score: f64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum LibrarianReplyCasesScoresReader {
    #[serde(rename = "scores")]
    Value,
}

impl LibrarianReplyCasesScoresReader {
    /// The one value it is.
    pub const VALUE: &'static str = "scores";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianReplyCasesScores {
    pub why: String,
    pub reader: LibrarianReplyCasesScoresReader,
    pub elements: Vec<Value>,
    pub candidates: i64,
    pub scores: Vec<LibrarianReplyCasesScoresItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum LibrarianReplyCasesSuggestionsReader {
    #[serde(rename = "suggestions")]
    Value,
}

impl LibrarianReplyCasesSuggestionsReader {
    /// The one value it is.
    pub const VALUE: &'static str = "suggestions";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianReplyCasesSuggestions {
    pub why: String,
    pub reader: LibrarianReplyCasesSuggestionsReader,
    pub elements: Vec<Value>,
    #[serde(deserialize_with = "nullable")]
    pub suggestions: Option<Vec<String>>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianReplyCasesCasesItem {
    Scores(LibrarianReplyCasesScores),
    Suggestions(LibrarianReplyCasesSuggestions),
}

impl LibrarianReplyCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "reader", "elements", "candidates", "scores"],
            allowed: Some(&["why", "reader", "elements", "candidates", "scores"]),
            fixed: &[("reader", &[Literal::Text("scores")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "reader", "elements", "suggestions"],
            allowed: Some(&["why", "reader", "elements", "suggestions"]),
            fixed: &[("reader", &[Literal::Text("suggestions")])],
            values: None,
        }],
    ];
}

union!(LibrarianReplyCasesCasesItem, Scores, Suggestions);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianReplyCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<LibrarianReplyCasesCasesItem>,
}

/// `specs/src/librarian/reply-cases.json`, read as `LibrarianReplyCases`.
pub fn librarian_reply_cases(root: &Path) -> Result<LibrarianReplyCases, Error> {
    read(root, "specs/src/librarian/reply-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesObject {
    pub fails: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianScoreCasesByName {
    Array(Vec<String>),
    Object(LibrarianScoreCasesObject),
}

impl LibrarianScoreCasesByName {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::List,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["fails"],
            allowed: Some(&["fails"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(LibrarianScoreCasesByName, Array, Object);

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum LibrarianScoreCasesByIdValue {
    #[serde(rename = "held")]
    Held,
    #[serde(rename = "absent")]
    Absent,
    #[serde(rename = "fails")]
    Fails,
}

impl LibrarianScoreCasesByIdValue {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            LibrarianScoreCasesByIdValue::Held => "held",
            LibrarianScoreCasesByIdValue::Absent => "absent",
            LibrarianScoreCasesByIdValue::Fails => "fails",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesGraph {
    #[serde(rename = "byName")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub by_name: Option<LibrarianScoreCasesByName>,
    #[serde(rename = "byEntityType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub by_entity_type: Option<Vec<String>>,
    #[serde(rename = "byId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub by_id: Option<BTreeMap<String, LibrarianScoreCasesByIdValue>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesHitsItem {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub score: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesHits {
    pub hits: Vec<LibrarianScoreCasesHitsItem>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianScoreCasesFailsFails;

constant!(LibrarianScoreCasesFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesFails {
    pub fails: LibrarianScoreCasesFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianScoreCasesVectors {
    Hits(LibrarianScoreCasesHits),
    Fails(LibrarianScoreCasesFails),
}

impl LibrarianScoreCasesVectors {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["hits"],
            allowed: Some(&["hits"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["fails"],
            allowed: Some(&["fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianScoreCasesVectors, Hits, Fails);

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum LibrarianScoreCasesViewsValue {
    #[serde(rename = "held")]
    Held,
    #[serde(rename = "absent")]
    Absent,
}

impl LibrarianScoreCasesViewsValue {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            LibrarianScoreCasesViewsValue::Held => "held",
            LibrarianScoreCasesViewsValue::Absent => "absent",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesLibrarianPromptScore {
    pub candidate: f64,
    pub score: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesAnswers {
    pub shown: Vec<String>,
    pub answers: Vec<LibrarianScoreCasesLibrarianPromptScore>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianScoreCasesModelFailsFails;

constant!(LibrarianScoreCasesModelFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesModelFails {
    pub shown: Vec<String>,
    pub fails: LibrarianScoreCasesModelFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianScoreCasesModel {
    Answers(LibrarianScoreCasesAnswers),
    Fails(LibrarianScoreCasesModelFails),
}

impl LibrarianScoreCasesModel {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["shown", "answers"],
            allowed: Some(&["shown", "answers"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["shown", "fails"],
            allowed: Some(&["shown", "fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianScoreCasesModel, Answers, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesResultsItem {
    pub id: String,
    pub score: f64,
    #[serde(rename = "matchReason")]
    pub match_reason: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesResults {
    pub why: String,
    pub now: String,
    pub request: Value,
    pub resources: Vec<Value>,
    pub graph: LibrarianScoreCasesGraph,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub vectors: Option<LibrarianScoreCasesVectors>,
    pub term: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub views: Option<BTreeMap<String, LibrarianScoreCasesViewsValue>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub model: Option<LibrarianScoreCasesModel>,
    pub results: Vec<LibrarianScoreCasesResultsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCasesFailed {
    pub why: String,
    pub now: String,
    pub request: Value,
    pub resources: Vec<Value>,
    pub graph: LibrarianScoreCasesGraph,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub vectors: Option<LibrarianScoreCasesVectors>,
    pub failed: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianScoreCasesCasesItem {
    Results(LibrarianScoreCasesResults),
    Failed(LibrarianScoreCasesFailed),
}

impl LibrarianScoreCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why",
                "now",
                "request",
                "resources",
                "graph",
                "term",
                "results",
            ],
            allowed: Some(&[
                "why",
                "now",
                "request",
                "resources",
                "graph",
                "vectors",
                "term",
                "views",
                "model",
                "results",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "now", "request", "resources", "graph", "failed"],
            allowed: Some(&[
                "why",
                "now",
                "request",
                "resources",
                "graph",
                "vectors",
                "failed",
            ]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(LibrarianScoreCasesCasesItem, Results, Failed);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianScoreCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<LibrarianScoreCasesCasesItem>,
}

/// `specs/src/librarian/score-cases.json`, read as `LibrarianScoreCases`.
pub fn librarian_score_cases(root: &Path) -> Result<LibrarianScoreCases, Error> {
    read(root, "specs/src/librarian/score-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum LibrarianSearchCasesMatchResourcesResponseMatchKind {
    #[serde(rename = "lexical")]
    Lexical,
    #[serde(rename = "semantic")]
    Semantic,
}

impl LibrarianSearchCasesMatchResourcesResponseMatchKind {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            LibrarianSearchCasesMatchResourcesResponseMatchKind::Lexical => "lexical",
            LibrarianSearchCasesMatchResourcesResponseMatchKind::Semantic => "semantic",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesPagePage {
    pub resources: Vec<Value>,
    pub total: i64,
    #[serde(rename = "matchKind")]
    pub match_kind: LibrarianSearchCasesMatchResourcesResponseMatchKind,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesAsked {
    pub search: String,
    pub offset: i64,
    pub limit: i64,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub archived: Option<bool>,
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesAnswersAnswers {
    pub resources: Vec<Value>,
    pub total: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesAnswers {
    pub asked: LibrarianSearchCasesAsked,
    pub answers: LibrarianSearchCasesAnswersAnswers,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianSearchCasesFailsFails;

constant!(LibrarianSearchCasesFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesFails {
    pub asked: LibrarianSearchCasesAsked,
    pub fails: LibrarianSearchCasesFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianSearchCasesGraph {
    Answers(LibrarianSearchCasesAnswers),
    Fails(LibrarianSearchCasesFails),
}

impl LibrarianSearchCasesGraph {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["asked", "answers"],
            allowed: Some(&["asked", "answers"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["asked", "fails"],
            allowed: Some(&["asked", "fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianSearchCasesGraph, Answers, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesEmbeddingAnswers {
    pub asked: String,
    pub answers: Vec<f64>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianSearchCasesEmbeddingFailsFails;

constant!(LibrarianSearchCasesEmbeddingFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesEmbeddingFails {
    pub asked: String,
    pub fails: LibrarianSearchCasesEmbeddingFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianSearchCasesEmbedding {
    Answers(LibrarianSearchCasesEmbeddingAnswers),
    Fails(LibrarianSearchCasesEmbeddingFails),
}

impl LibrarianSearchCasesEmbedding {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["asked", "answers"],
            allowed: Some(&["asked", "answers"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["asked", "fails"],
            allowed: Some(&["asked", "fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianSearchCasesEmbedding, Answers, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesIndexAnswersAsked {
    pub embedding: Vec<f64>,
    pub limit: i64,
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesAnswersItem {
    pub id: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub score: f64,
    pub text: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesIndexAnswers {
    pub asked: LibrarianSearchCasesIndexAnswersAsked,
    pub answers: Vec<LibrarianSearchCasesAnswersItem>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianSearchCasesIndexFailsFails;

constant!(LibrarianSearchCasesIndexFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesIndexFails {
    pub asked: LibrarianSearchCasesIndexAnswersAsked,
    pub fails: LibrarianSearchCasesIndexFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianSearchCasesIndex {
    Answers(LibrarianSearchCasesIndexAnswers),
    Fails(LibrarianSearchCasesIndexFails),
}

impl LibrarianSearchCasesIndex {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["asked", "answers"],
            allowed: Some(&["asked", "answers"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["asked", "fails"],
            allowed: Some(&["asked", "fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianSearchCasesIndex, Answers, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesItemGraphAnswers {
    #[serde(deserialize_with = "nullable")]
    pub answers: Option<Value>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianSearchCasesItemGraphFailsFails;

constant!(LibrarianSearchCasesItemGraphFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesItemGraphFails {
    pub fails: LibrarianSearchCasesItemGraphFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianSearchCasesItemGraph {
    Answers(LibrarianSearchCasesItemGraphAnswers),
    Fails(LibrarianSearchCasesItemGraphFails),
}

impl LibrarianSearchCasesItemGraph {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["answers"],
            allowed: Some(&["answers"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["fails"],
            allowed: Some(&["fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianSearchCasesItemGraph, Answers, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesResourceAnnotations {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub annotations: Vec<Value>,
    pub version: i64,
    #[serde(rename = "updatedAt")]
    pub updated_at: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesResourceView {
    pub resource: Value,
    pub annotations: LibrarianSearchCasesResourceAnnotations,
    #[serde(rename = "lastSequence")]
    pub last_sequence: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesViewAnswers {
    #[serde(deserialize_with = "nullable")]
    pub answers: Option<LibrarianSearchCasesResourceView>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianSearchCasesViewFailsFails;

constant!(LibrarianSearchCasesViewFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesViewFails {
    pub fails: LibrarianSearchCasesViewFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianSearchCasesView {
    Answers(LibrarianSearchCasesViewAnswers),
    Fails(LibrarianSearchCasesViewFails),
}

impl LibrarianSearchCasesView {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["answers"],
            allowed: Some(&["answers"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["fails"],
            allowed: Some(&["fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianSearchCasesView, Answers, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesHydratedItem {
    pub resource: String,
    pub graph: LibrarianSearchCasesItemGraph,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub view: Option<LibrarianSearchCasesView>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesPage {
    pub filters: Value,
    #[serde(rename = "semanticFloor")]
    pub semantic_floor: f64,
    pub page: LibrarianSearchCasesPagePage,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub graph: Option<LibrarianSearchCasesGraph>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub embedding: Option<LibrarianSearchCasesEmbedding>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub index: Option<LibrarianSearchCasesIndex>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub hydrated: Option<Vec<LibrarianSearchCasesHydratedItem>>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianSearchCasesSearchSearchFailsFails;

constant!(LibrarianSearchCasesSearchSearchFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesSearchSearchFails {
    pub filters: Value,
    #[serde(rename = "semanticFloor")]
    pub semantic_floor: f64,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub graph: Option<LibrarianSearchCasesGraph>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub embedding: Option<LibrarianSearchCasesEmbedding>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub index: Option<LibrarianSearchCasesIndex>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub hydrated: Option<Vec<LibrarianSearchCasesHydratedItem>>,
    pub fails: LibrarianSearchCasesSearchSearchFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianSearchCasesSearchSearch {
    Page(LibrarianSearchCasesPage),
    Fails(LibrarianSearchCasesSearchSearchFails),
}

impl LibrarianSearchCasesSearchSearch {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["filters", "semanticFloor", "page"],
            allowed: Some(&[
                "filters",
                "semanticFloor",
                "page",
                "graph",
                "embedding",
                "index",
                "hydrated",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["filters", "semanticFloor", "fails"],
            allowed: Some(&[
                "filters",
                "semanticFloor",
                "graph",
                "embedding",
                "index",
                "hydrated",
                "fails",
            ]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianSearchCasesSearchSearch, Page, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesSearch {
    pub why: String,
    pub search: LibrarianSearchCasesSearchSearch,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesServedValueAnswers {
    pub text: String,
    #[serde(rename = "contentType")]
    pub content_type: String,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianSearchCasesServedValueFailsFails;

constant!(LibrarianSearchCasesServedValueFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesServedValueFails {
    pub fails: LibrarianSearchCasesServedValueFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianSearchCasesServedValue {
    Answers(LibrarianSearchCasesServedValueAnswers),
    Fails(LibrarianSearchCasesServedValueFails),
}

impl LibrarianSearchCasesServedValue {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["text", "contentType"],
            allowed: Some(&["text", "contentType"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["fails"],
            allowed: Some(&["fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianSearchCasesServedValue, Answers, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesPreviewPreview {
    pub resources: Vec<Value>,
    pub served: BTreeMap<String, LibrarianSearchCasesServedValue>,
    pub previews: Vec<Option<String>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCasesPreview {
    pub why: String,
    pub preview: LibrarianSearchCasesPreviewPreview,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianSearchCasesCasesItem {
    Search(LibrarianSearchCasesSearch),
    Preview(LibrarianSearchCasesPreview),
}

impl LibrarianSearchCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "search"],
            allowed: Some(&["why", "search"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "preview"],
            allowed: Some(&["why", "preview"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(LibrarianSearchCasesCasesItem, Search, Preview);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianSearchCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<LibrarianSearchCasesCasesItem>,
}

/// `specs/src/librarian/search-cases.json`, read as `LibrarianSearchCases`.
pub fn librarian_search_cases(root: &Path) -> Result<LibrarianSearchCases, Error> {
    read(root, "specs/src/librarian/search-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCasesWindow {
    pub before: i64,
    pub after: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCasesContextContext {
    pub before: String,
    pub selected: String,
    pub after: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCasesContext {
    pub text: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub selector: Option<Value>,
    pub window: LibrarianWindowCasesWindow,
    pub context: LibrarianWindowCasesContextContext,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianWindowCasesRefusedRefused;

constant!(LibrarianWindowCasesRefusedRefused, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCasesRefused {
    pub text: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub selector: Option<Value>,
    pub window: LibrarianWindowCasesWindow,
    pub refused: LibrarianWindowCasesRefusedRefused,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianWindowCasesAroundAround {
    Context(LibrarianWindowCasesContext),
    Refused(LibrarianWindowCasesRefused),
}

impl LibrarianWindowCasesAroundAround {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["text", "window", "context"],
            allowed: Some(&["text", "selector", "window", "context"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["text", "window", "refused"],
            allowed: Some(&["text", "selector", "window", "refused"]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianWindowCasesAroundAround, Context, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCasesAround {
    pub why: String,
    pub around: LibrarianWindowCasesAroundAround,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCasesGatheredGatheredContext {
    pub text: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub selector: Option<Value>,
    pub window: i64,
    #[serde(deserialize_with = "nullable")]
    pub context: Option<LibrarianWindowCasesContextContext>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LibrarianWindowCasesGatheredGatheredRefusedRefused;

constant!(
    LibrarianWindowCasesGatheredGatheredRefusedRefused,
    bool,
    true,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCasesGatheredGatheredRefused {
    pub text: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub selector: Option<Value>,
    pub window: i64,
    pub refused: LibrarianWindowCasesGatheredGatheredRefusedRefused,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianWindowCasesGatheredGathered {
    Context(LibrarianWindowCasesGatheredGatheredContext),
    Refused(LibrarianWindowCasesGatheredGatheredRefused),
}

impl LibrarianWindowCasesGatheredGathered {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["text", "window", "context"],
            allowed: Some(&["text", "selector", "window", "context"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["text", "window", "refused"],
            allowed: Some(&["text", "selector", "window", "refused"]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(LibrarianWindowCasesGatheredGathered, Context, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCasesGathered {
    pub why: String,
    pub gathered: LibrarianWindowCasesGatheredGathered,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum LibrarianWindowCasesCasesItem {
    Around(LibrarianWindowCasesAround),
    Gathered(LibrarianWindowCasesGathered),
}

impl LibrarianWindowCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "around"],
            allowed: Some(&["why", "around"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "gathered"],
            allowed: Some(&["why", "gathered"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(LibrarianWindowCasesCasesItem, Around, Gathered);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LibrarianWindowCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<LibrarianWindowCasesCasesItem>,
}

/// `specs/src/librarian/window-cases.json`, read as `LibrarianWindowCases`.
pub fn librarian_window_cases(root: &Path) -> Result<LibrarianWindowCases, Error> {
    read(root, "specs/src/librarian/window-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LocalesRegistryLocalesItem {
    pub code: String,
    #[serde(rename = "nativeName")]
    pub native_name: String,
    #[serde(rename = "englishName")]
    pub english_name: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LocalesRegistry {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub locales: Vec<LocalesRegistryLocalesItem>,
}

/// `specs/src/locales/registry.json`, read as `LocalesRegistry`.
pub fn locales_registry(root: &Path) -> Result<LocalesRegistry, Error> {
    read(root, "specs/src/locales/registry.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LocalesTagCasesCasesItem {
    pub why: String,
    pub tag: String,
    #[serde(deserialize_with = "nullable")]
    pub language: Option<String>,
    #[serde(rename = "traditionalChinese")]
    pub traditional_chinese: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct LocalesTagCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<LocalesTagCasesCasesItem>,
}

/// `specs/src/locales/tag-cases.json`, read as `LocalesTagCases`.
pub fn locales_tag_cases(root: &Path) -> Result<LocalesTagCases, Error> {
    read(root, "specs/src/locales/tag-cases.json")
}

/// `specs/src/mcp/tools.json`, read as `types::McpTools`.
pub fn mcp_tools(root: &Path) -> Result<types::McpTools, Error> {
    read(root, "specs/src/mcp/tools.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct MediaTypesCasesCloneFormatItem {
    pub why: String,
    #[serde(deserialize_with = "nullable")]
    pub source: Option<String>,
    pub format: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct MediaTypesCasesStorageFileNameItem {
    pub why: String,
    pub name: String,
    pub format: String,
    #[serde(rename = "fileName")]
    pub file_name: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct MediaTypesCasesTextSourceItem {
    pub why: String,
    pub format: String,
    #[serde(rename = "textSource")]
    pub text_source: String,
    #[serde(rename = "yieldsGeometry")]
    pub yields_geometry: bool,
    #[serde(rename = "derivesText")]
    pub derives_text: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct MediaTypesCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    #[serde(rename = "cloneFormat")]
    pub clone_format: Vec<MediaTypesCasesCloneFormatItem>,
    #[serde(rename = "storageFileName")]
    pub storage_file_name: Vec<MediaTypesCasesStorageFileNameItem>,
    #[serde(rename = "textSource")]
    pub text_source: Vec<MediaTypesCasesTextSourceItem>,
}

/// `specs/src/media-types/cases.json`, read as `MediaTypesCases`.
pub fn media_types_cases(root: &Path) -> Result<MediaTypesCases, Error> {
    read(root, "specs/src/media-types/cases.json")
}

/// `specs/src/media-types/registry.json`, read as `types::MediaTypesRegistry`.
pub fn media_types_registry(root: &Path) -> Result<types::MediaTypesRegistry, Error> {
    read(root, "specs/src/media-types/registry.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct PrincipalsCasesPeopleItem {
    pub why: String,
    pub domain: String,
    pub subject: String,
    pub did: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct PrincipalsCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub person: String,
    pub people: Vec<PrincipalsCasesPeopleItem>,
    pub agent: String,
    pub agents: Vec<PrincipalsCasesPeopleItem>,
}

/// `specs/src/principals/cases.json`, read as `PrincipalsCases`.
pub fn principals_cases(root: &Path) -> Result<PrincipalsCases, Error> {
    read(root, "specs/src/principals/cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum PrincipalsKindCasesKind {
    #[serde(rename = "person")]
    Person,
    #[serde(rename = "software")]
    Software,
}

impl PrincipalsKindCasesKind {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            PrincipalsKindCasesKind::Person => "person",
            PrincipalsKindCasesKind::Software => "software",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct PrincipalsKindCasesCasesItem {
    pub why: String,
    pub did: String,
    pub kind: PrincipalsKindCasesKind,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct PrincipalsKindCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<PrincipalsKindCasesCasesItem>,
}

/// `specs/src/principals/kind-cases.json`, read as `PrincipalsKindCases`.
pub fn principals_kind_cases(root: &Path) -> Result<PrincipalsKindCases, Error> {
    read(root, "specs/src/principals/kind-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct PrincipalsNamingCasesProfile {
    pub name: String,
    pub since: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct PrincipalsNamingCasesCasesItem {
    pub why: String,
    pub reply: Value,
    pub profiles: BTreeMap<String, PrincipalsNamingCasesProfile>,
    pub named: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct PrincipalsNamingCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<PrincipalsNamingCasesCasesItem>,
}

/// `specs/src/principals/naming-cases.json`, read as `PrincipalsNamingCases`.
pub fn principals_naming_cases(root: &Path) -> Result<PrincipalsNamingCases, Error> {
    read(root, "specs/src/principals/naming-cases.json")
}

/// `specs/src/principals/roles.json`, read as `types::PrincipalsRoles`.
pub fn principals_roles(root: &Path) -> Result<types::PrincipalsRoles, Error> {
    read(root, "specs/src/principals/roles.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ResourcesReaderCasesRead {
    pub why: String,
    pub resource: Value,
    #[serde(rename = "primaryRepresentation")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub primary_representation: Option<Value>,
    #[serde(rename = "primaryMediaType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub primary_media_type: Option<String>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum ResourcesReaderCasesReason {
    #[serde(rename = "lacks")]
    Lacks,
    #[serde(rename = "malformed")]
    Malformed,
}

impl ResourcesReaderCasesReason {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            ResourcesReaderCasesReason::Lacks => "lacks",
            ResourcesReaderCasesReason::Malformed => "malformed",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ResourcesReaderCasesRefusedRefused;

constant!(ResourcesReaderCasesRefusedRefused, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ResourcesReaderCasesRefused {
    pub why: String,
    pub resource: Value,
    pub refused: ResourcesReaderCasesRefusedRefused,
    pub member: String,
    pub reason: ResourcesReaderCasesReason,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum ResourcesReaderCasesCasesItem {
    Read(ResourcesReaderCasesRead),
    Refused(ResourcesReaderCasesRefused),
}

impl ResourcesReaderCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "resource", "entityTypes"],
            allowed: Some(&[
                "why",
                "resource",
                "primaryRepresentation",
                "primaryMediaType",
                "entityTypes",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "resource", "refused", "member", "reason"],
            allowed: Some(&["why", "resource", "refused", "member", "reason"]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(ResourcesReaderCasesCasesItem, Read, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct ResourcesReaderCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<ResourcesReaderCasesCasesItem>,
}

/// `specs/src/resources/reader-cases.json`, read as `ResourcesReaderCases`.
pub fn resources_reader_cases(root: &Path) -> Result<ResourcesReaderCases, Error> {
    read(root, "specs/src/resources/reader-cases.json")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum RetryCasesBootRule {
    #[serde(rename = "boot")]
    Value,
}

impl RetryCasesBootRule {
    /// The one value it is.
    pub const VALUE: &'static str = "boot";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct RetryCasesBoot {
    pub why: String,
    pub rule: RetryCasesBootRule,
    pub status: i64,
    pub retries: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum RetryCasesJobRule {
    #[serde(rename = "job")]
    Value,
}

impl RetryCasesJobRule {
    /// The one value it is.
    pub const VALUE: &'static str = "job";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct RetryCasesJob {
    pub why: String,
    pub rule: RetryCasesJobRule,
    pub status: i64,
    pub retries: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum RetryCasesTransportRule {
    #[serde(rename = "transport")]
    Value,
}

impl RetryCasesTransportRule {
    /// The one value it is.
    pub const VALUE: &'static str = "transport";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct RetryCasesTransport {
    pub why: String,
    pub rule: RetryCasesTransportRule,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub method: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub keyed: Option<bool>,
    pub retries: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum RetryCasesRefreshRule {
    #[serde(rename = "refresh")]
    Value,
}

impl RetryCasesRefreshRule {
    /// The one value it is.
    pub const VALUE: &'static str = "refresh";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct RetryCasesRefresh {
    pub why: String,
    pub rule: RetryCasesRefreshRule,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<i64>,
    pub retries: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum RetryCasesFollowRule {
    #[serde(rename = "follow")]
    Value,
}

impl RetryCasesFollowRule {
    /// The one value it is.
    pub const VALUE: &'static str = "follow";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct RetryCasesFollow {
    pub why: String,
    pub rule: RetryCasesFollowRule,
    pub code: String,
    pub retries: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum RetryCasesRulesItem {
    Boot(RetryCasesBoot),
    Job(RetryCasesJob),
    Transport(RetryCasesTransport),
    Refresh(RetryCasesRefresh),
    Follow(RetryCasesFollow),
}

impl RetryCasesRulesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "rule", "status", "retries"],
            allowed: Some(&["why", "rule", "status", "retries"]),
            fixed: &[("rule", &[Literal::Text("boot")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "rule", "status", "retries"],
            allowed: Some(&["why", "rule", "status", "retries"]),
            fixed: &[("rule", &[Literal::Text("job")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "rule", "retries"],
            allowed: Some(&["why", "rule", "status", "method", "keyed", "retries"]),
            fixed: &[("rule", &[Literal::Text("transport")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "rule", "retries"],
            allowed: Some(&["why", "rule", "status", "retries"]),
            fixed: &[("rule", &[Literal::Text("refresh")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "rule", "code", "retries"],
            allowed: Some(&["why", "rule", "code", "retries"]),
            fixed: &[("rule", &[Literal::Text("follow")])],
            values: None,
        }],
    ];
}

union!(RetryCasesRulesItem, Boot, Job, Transport, Refresh, Follow);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct RetryCasesRetryAfterItem {
    pub why: String,
    #[serde(deserialize_with = "nullable")]
    pub header: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub ms: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct RetryCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub rules: Vec<RetryCasesRulesItem>,
    #[serde(rename = "retryAfter")]
    pub retry_after: Vec<RetryCasesRetryAfterItem>,
}

/// `specs/src/retry/cases.json`, read as `RetryCases`.
pub fn retry_cases(root: &Path) -> Result<RetryCases, Error> {
    read(root, "specs/src/retry/cases.json")
}

/// `specs/src/retry/rules.json`, read as `types::RetryRules`.
pub fn retry_rules(root: &Path) -> Result<types::RetryRules, Error> {
    read(root, "specs/src/retry/rules.json")
}

/// `specs/src/sdk-telemetry/telemetry.json`, read as `types::SdkTelemetryTelemetry`.
pub fn sdk_telemetry_telemetry(root: &Path) -> Result<types::SdkTelemetryTelemetry, Error> {
    read(root, "specs/src/sdk-telemetry/telemetry.json")
}

/// `specs/src/service-environment/boot-refusals.json`, read as `types::ServiceEnvironmentBootRefusals`.
pub fn service_environment_boot_refusals(
    root: &Path,
) -> Result<types::ServiceEnvironmentBootRefusals, Error> {
    read(root, "specs/src/service-environment/boot-refusals.json")
}

/// `specs/src/service-environment/variables.json`, read as `types::ServiceEnvironmentVariables`.
pub fn service_environment_variables(
    root: &Path,
) -> Result<types::ServiceEnvironmentVariables, Error> {
    read(root, "specs/src/service-environment/variables.json")
}

/// `specs/src/service-telemetry/log-lines.json`, read as `types::ServiceTelemetryLogLines`.
pub fn service_telemetry_log_lines(root: &Path) -> Result<types::ServiceTelemetryLogLines, Error> {
    read(root, "specs/src/service-telemetry/log-lines.json")
}

/// `specs/src/service-telemetry/messages.json`, read as `types::ServiceTelemetryMessages`.
pub fn service_telemetry_messages(root: &Path) -> Result<types::ServiceTelemetryMessages, Error> {
    read(root, "specs/src/service-telemetry/messages.json")
}

/// `specs/src/service-telemetry/telemetry.json`, read as `types::ServiceTelemetryTelemetry`.
pub fn service_telemetry_telemetry(root: &Path) -> Result<types::ServiceTelemetryTelemetry, Error> {
    read(root, "specs/src/service-telemetry/telemetry.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesKeptItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesResourceQuery {
    #[serde(rename = "resource")]
    Value,
}

impl SessionCacheCasesResourceQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "resource";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesResource {
    pub name: String,
    pub query: SessionCacheCasesResourceQuery,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored: Option<Value>,
    #[serde(rename = "storedText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored_text: Option<String>,
    pub kept: Vec<SessionCacheCasesKeptItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesAnnotationsKeptItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesAnnotationsQuery {
    #[serde(rename = "annotations")]
    Value,
}

impl SessionCacheCasesAnnotationsQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "annotations";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesAnnotations {
    pub name: String,
    pub query: SessionCacheCasesAnnotationsQuery,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored: Option<Value>,
    #[serde(rename = "storedText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored_text: Option<String>,
    pub kept: Vec<SessionCacheCasesAnnotationsKeptItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesAnnotationKeptItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesAnnotationQuery {
    #[serde(rename = "annotation")]
    Value,
}

impl SessionCacheCasesAnnotationQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "annotation";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesAnnotation {
    pub name: String,
    pub query: SessionCacheCasesAnnotationQuery,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored: Option<Value>,
    #[serde(rename = "storedText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored_text: Option<String>,
    pub kept: Vec<SessionCacheCasesAnnotationKeptItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesEntityTypesKeptItem {
    pub key: String,
    pub value: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesEntityTypesQuery {
    #[serde(rename = "entityTypes")]
    Value,
}

impl SessionCacheCasesEntityTypesQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "entityTypes";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesEntityTypes {
    pub name: String,
    pub query: SessionCacheCasesEntityTypesQuery,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored: Option<Value>,
    #[serde(rename = "storedText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored_text: Option<String>,
    pub kept: Vec<SessionCacheCasesEntityTypesKeptItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesTagSchemasKeptItem {
    pub key: String,
    pub value: Vec<Value>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesTagSchemasQuery {
    #[serde(rename = "tagSchemas")]
    Value,
}

impl SessionCacheCasesTagSchemasQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "tagSchemas";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesTagSchemas {
    pub name: String,
    pub query: SessionCacheCasesTagSchemasQuery,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored: Option<Value>,
    #[serde(rename = "storedText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored_text: Option<String>,
    pub kept: Vec<SessionCacheCasesTagSchemasKeptItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum SessionCacheCasesCasesItem {
    Resource(SessionCacheCasesResource),
    Annotations(SessionCacheCasesAnnotations),
    Annotation(SessionCacheCasesAnnotation),
    EntityTypes(SessionCacheCasesEntityTypes),
    TagSchemas(SessionCacheCasesTagSchemas),
}

impl SessionCacheCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "kept"],
            allowed: Some(&["name", "query", "stored", "storedText", "kept"]),
            fixed: &[("query", &[Literal::Text("resource")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "kept"],
            allowed: Some(&["name", "query", "stored", "storedText", "kept"]),
            fixed: &[("query", &[Literal::Text("annotations")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "kept"],
            allowed: Some(&["name", "query", "stored", "storedText", "kept"]),
            fixed: &[("query", &[Literal::Text("annotation")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "kept"],
            allowed: Some(&["name", "query", "stored", "storedText", "kept"]),
            fixed: &[("query", &[Literal::Text("entityTypes")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "kept"],
            allowed: Some(&["name", "query", "stored", "storedText", "kept"]),
            fixed: &[("query", &[Literal::Text("tagSchemas")])],
            values: None,
        }],
    ];
}

union!(
    SessionCacheCasesCasesItem,
    Resource,
    Annotations,
    Annotation,
    EntityTypes,
    TagSchemas,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesHeldItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesEntriesItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesWritesItemResourceQuery {
    #[serde(rename = "resource")]
    Value,
}

impl SessionCacheCasesWritesItemResourceQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "resource";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemResource {
    pub name: String,
    pub query: SessionCacheCasesWritesItemResourceQuery,
    pub held: Vec<SessionCacheCasesHeldItem>,
    pub written: SessionCacheCasesWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemAnnotationsHeldItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWrittenEntriesItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemAnnotationsWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesWritesItemAnnotationsQuery {
    #[serde(rename = "annotations")]
    Value,
}

impl SessionCacheCasesWritesItemAnnotationsQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "annotations";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemAnnotations {
    pub name: String,
    pub query: SessionCacheCasesWritesItemAnnotationsQuery,
    pub held: Vec<SessionCacheCasesWritesItemAnnotationsHeldItem>,
    pub written: SessionCacheCasesWritesItemAnnotationsWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemAnnotationHeldItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemAnnotationWrittenEntriesItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemAnnotationWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesWritesItemAnnotationWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesWritesItemAnnotationQuery {
    #[serde(rename = "annotation")]
    Value,
}

impl SessionCacheCasesWritesItemAnnotationQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "annotation";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemAnnotation {
    pub name: String,
    pub query: SessionCacheCasesWritesItemAnnotationQuery,
    pub held: Vec<SessionCacheCasesWritesItemAnnotationHeldItem>,
    pub written: SessionCacheCasesWritesItemAnnotationWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemEntityTypesHeldItem {
    pub key: String,
    pub value: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem {
    pub key: String,
    pub value: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemEntityTypesWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesWritesItemEntityTypesWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesWritesItemEntityTypesQuery {
    #[serde(rename = "entityTypes")]
    Value,
}

impl SessionCacheCasesWritesItemEntityTypesQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "entityTypes";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemEntityTypes {
    pub name: String,
    pub query: SessionCacheCasesWritesItemEntityTypesQuery,
    pub held: Vec<SessionCacheCasesWritesItemEntityTypesHeldItem>,
    pub written: SessionCacheCasesWritesItemEntityTypesWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemTagSchemasHeldItem {
    pub key: String,
    pub value: Vec<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem {
    pub key: String,
    pub value: Vec<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemTagSchemasWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesWritesItemTagSchemasWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesWritesItemTagSchemasQuery {
    #[serde(rename = "tagSchemas")]
    Value,
}

impl SessionCacheCasesWritesItemTagSchemasQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "tagSchemas";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesWritesItemTagSchemas {
    pub name: String,
    pub query: SessionCacheCasesWritesItemTagSchemasQuery,
    pub held: Vec<SessionCacheCasesWritesItemTagSchemasHeldItem>,
    pub written: SessionCacheCasesWritesItemTagSchemasWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum SessionCacheCasesWritesItem {
    Resource(SessionCacheCasesWritesItemResource),
    Annotations(SessionCacheCasesWritesItemAnnotations),
    Annotation(SessionCacheCasesWritesItemAnnotation),
    EntityTypes(SessionCacheCasesWritesItemEntityTypes),
    TagSchemas(SessionCacheCasesWritesItemTagSchemas),
}

impl SessionCacheCasesWritesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("resource")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("annotations")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("annotation")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("entityTypes")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("tagSchemas")])],
            values: None,
        }],
    ];
}

union!(
    SessionCacheCasesWritesItem,
    Resource,
    Annotations,
    Annotation,
    EntityTypes,
    TagSchemas,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemResourceHeldItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemResourceWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesRefusedWritesItemResourceWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesRefusedWritesItemResourceQuery {
    #[serde(rename = "resource")]
    Value,
}

impl SessionCacheCasesRefusedWritesItemResourceQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "resource";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemResource {
    pub name: String,
    pub query: SessionCacheCasesRefusedWritesItemResourceQuery,
    pub held: Vec<SessionCacheCasesRefusedWritesItemResourceHeldItem>,
    pub written: SessionCacheCasesRefusedWritesItemResourceWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemAnnotationsHeldItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemAnnotationsWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesRefusedWritesItemAnnotationsQuery {
    #[serde(rename = "annotations")]
    Value,
}

impl SessionCacheCasesRefusedWritesItemAnnotationsQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "annotations";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemAnnotations {
    pub name: String,
    pub query: SessionCacheCasesRefusedWritesItemAnnotationsQuery,
    pub held: Vec<SessionCacheCasesRefusedWritesItemAnnotationsHeldItem>,
    pub written: SessionCacheCasesRefusedWritesItemAnnotationsWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemAnnotationHeldItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem {
    pub key: String,
    pub value: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemAnnotationWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesRefusedWritesItemAnnotationQuery {
    #[serde(rename = "annotation")]
    Value,
}

impl SessionCacheCasesRefusedWritesItemAnnotationQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "annotation";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemAnnotation {
    pub name: String,
    pub query: SessionCacheCasesRefusedWritesItemAnnotationQuery,
    pub held: Vec<SessionCacheCasesRefusedWritesItemAnnotationHeldItem>,
    pub written: SessionCacheCasesRefusedWritesItemAnnotationWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemEntityTypesHeldItem {
    pub key: String,
    pub value: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem {
    pub key: String,
    pub value: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemEntityTypesWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesRefusedWritesItemEntityTypesQuery {
    #[serde(rename = "entityTypes")]
    Value,
}

impl SessionCacheCasesRefusedWritesItemEntityTypesQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "entityTypes";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemEntityTypes {
    pub name: String,
    pub query: SessionCacheCasesRefusedWritesItemEntityTypesQuery,
    pub held: Vec<SessionCacheCasesRefusedWritesItemEntityTypesHeldItem>,
    pub written: SessionCacheCasesRefusedWritesItemEntityTypesWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemTagSchemasHeldItem {
    pub key: String,
    pub value: Vec<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem {
    pub key: String,
    pub value: Vec<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemTagSchemasWritten {
    pub version: i64,
    pub entries: Vec<SessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionCacheCasesRefusedWritesItemTagSchemasQuery {
    #[serde(rename = "tagSchemas")]
    Value,
}

impl SessionCacheCasesRefusedWritesItemTagSchemasQuery {
    /// The one value it is.
    pub const VALUE: &'static str = "tagSchemas";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesRefusedWritesItemTagSchemas {
    pub name: String,
    pub query: SessionCacheCasesRefusedWritesItemTagSchemasQuery,
    pub held: Vec<SessionCacheCasesRefusedWritesItemTagSchemasHeldItem>,
    pub written: SessionCacheCasesRefusedWritesItemTagSchemasWritten,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum SessionCacheCasesRefusedWritesItem {
    Resource(SessionCacheCasesRefusedWritesItemResource),
    Annotations(SessionCacheCasesRefusedWritesItemAnnotations),
    Annotation(SessionCacheCasesRefusedWritesItemAnnotation),
    EntityTypes(SessionCacheCasesRefusedWritesItemEntityTypes),
    TagSchemas(SessionCacheCasesRefusedWritesItemTagSchemas),
}

impl SessionCacheCasesRefusedWritesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("resource")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("annotations")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("annotation")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("entityTypes")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["name", "query", "held", "written"],
            allowed: Some(&["name", "query", "held", "written"]),
            fixed: &[("query", &[Literal::Text("tagSchemas")])],
            values: None,
        }],
    ];
}

union!(
    SessionCacheCasesRefusedWritesItem,
    Resource,
    Annotations,
    Annotation,
    EntityTypes,
    TagSchemas,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCasesPlacesItem {
    pub name: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored: Option<Value>,
    #[serde(rename = "storedText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored_text: Option<String>,
    pub kept: BTreeMap<String, String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCacheCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<SessionCacheCasesCasesItem>,
    pub writes: Vec<SessionCacheCasesWritesItem>,
    #[serde(rename = "refusedWrites")]
    pub refused_writes: Vec<SessionCacheCasesRefusedWritesItem>,
    pub places: Vec<SessionCacheCasesPlacesItem>,
}

/// `specs/src/session/cache-cases.json`, read as `SessionCacheCases`.
pub fn session_cache_cases(root: &Path) -> Result<SessionCacheCases, Error> {
    read(root, "specs/src/session/cache-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCasesClaims {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub iat: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub exp: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCasesRefreshScheduleItem {
    pub why: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub claims: Option<SessionCasesClaims>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub token: Option<String>,
    pub now: i64,
    #[serde(deserialize_with = "nullable")]
    pub delay: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCasesTokenExpiryItem {
    pub why: String,
    pub token: String,
    #[serde(deserialize_with = "nullable")]
    pub exp: Option<i64>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionCasesStored {
    #[serde(rename = "unexpired")]
    Unexpired,
    #[serde(rename = "expired")]
    Expired,
    #[serde(rename = "none")]
    None,
}

impl SessionCasesStored {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionCasesStored::Unexpired => "unexpired",
            SessionCasesStored::Expired => "expired",
            SessionCasesStored::None => "none",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionCasesGatewayItem {
    #[serde(rename = "accepts")]
    Accepts,
    #[serde(rename = "refuses")]
    Refuses,
    #[serde(rename = "unreachable")]
    Unreachable,
}

impl SessionCasesGatewayItem {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionCasesGatewayItem::Accepts => "accepts",
            SessionCasesGatewayItem::Refuses => "refuses",
            SessionCasesGatewayItem::Unreachable => "unreachable",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionCasesIssuerItem {
    #[serde(rename = "renews")]
    Renews,
    #[serde(rename = "refuses")]
    Refuses,
    #[serde(rename = "unreachable")]
    Unreachable,
}

impl SessionCasesIssuerItem {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionCasesIssuerItem::Renews => "renews",
            SessionCasesIssuerItem::Refuses => "refuses",
            SessionCasesIssuerItem::Unreachable => "unreachable",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionCasesEnds {
    #[serde(rename = "signed-in")]
    SignedIn,
    #[serde(rename = "signed-out")]
    SignedOut,
    #[serde(rename = "unconfirmed")]
    Unconfirmed,
}

impl SessionCasesEnds {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionCasesEnds::SignedIn => "signed-in",
            SessionCasesEnds::SignedOut => "signed-out",
            SessionCasesEnds::Unconfirmed => "unconfirmed",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionCasesSessionEndReason {
    #[serde(rename = "expired")]
    Expired,
    #[serde(rename = "refused")]
    Refused,
}

impl SessionCasesSessionEndReason {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionCasesSessionEndReason::Expired => "expired",
            SessionCasesSessionEndReason::Refused => "refused",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCasesThen {
    pub asks: i64,
    pub renewals: i64,
    pub ends: SessionCasesEnds,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCasesStartupItem {
    pub why: String,
    pub stored: SessionCasesStored,
    pub gateway: Vec<SessionCasesGatewayItem>,
    pub issuer: Vec<SessionCasesIssuerItem>,
    pub asks: i64,
    pub renewals: i64,
    pub ends: SessionCasesEnds,
    #[serde(deserialize_with = "nullable")]
    pub told: Option<SessionCasesSessionEndReason>,
    #[serde(deserialize_with = "nullable")]
    pub error: Option<String>,
    pub kept: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub then: Option<SessionCasesThen>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionCasesRefused {
    #[serde(rename = "held")]
    Held,
    #[serde(rename = "replaced")]
    Replaced,
}

impl SessionCasesRefused {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionCasesRefused::Held => "held",
            SessionCasesRefused::Replaced => "replaced",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCasesItemThen {
    pub asks: i64,
    pub renewals: i64,
    pub ends: SessionCasesEnds,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCasesRefusalItem {
    pub why: String,
    pub refused: SessionCasesRefused,
    pub issuer: Vec<SessionCasesIssuerItem>,
    pub gateway: Vec<SessionCasesGatewayItem>,
    pub asks: i64,
    pub renewals: i64,
    pub given: bool,
    pub ends: SessionCasesEnds,
    #[serde(deserialize_with = "nullable")]
    pub told: Option<SessionCasesSessionEndReason>,
    #[serde(deserialize_with = "nullable")]
    pub error: Option<String>,
    pub kept: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub then: Option<SessionCasesItemThen>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub told: Value,
    #[serde(rename = "refreshSchedule")]
    pub refresh_schedule: Vec<SessionCasesRefreshScheduleItem>,
    #[serde(rename = "tokenExpiry")]
    pub token_expiry: Vec<SessionCasesTokenExpiryItem>,
    pub startup: Vec<SessionCasesStartupItem>,
    pub refusal: Vec<SessionCasesRefusalItem>,
}

/// `specs/src/session/cases.json`, read as `SessionCases`.
pub fn session_cases(root: &Path) -> Result<SessionCases, Error> {
    read(root, "specs/src/session/cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionClientAssertionCasesJwk {
    pub kty: String,
    pub n: String,
    pub e: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionClientAssertionCasesThumbprintsItem {
    pub why: String,
    pub jwk: SessionClientAssertionCasesJwk,
    pub thumbprint: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionClientAssertionCasesHeader {
    pub alg: String,
    pub kid: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionClientAssertionCasesClaims {
    pub iss: String,
    pub sub: String,
    pub aud: String,
    pub jti: String,
    pub iat: i64,
    pub exp: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionClientAssertionCasesCasesItem {
    pub why: String,
    pub jwk: SessionClientAssertionCasesJwk,
    #[serde(rename = "clientId")]
    pub client_id: String,
    #[serde(rename = "tokenEndpoint")]
    pub token_endpoint: String,
    #[serde(rename = "issuedAt")]
    pub issued_at: i64,
    pub jti: String,
    pub header: SessionClientAssertionCasesHeader,
    pub claims: SessionClientAssertionCasesClaims,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SessionClientAssertionCasesGrantType {
    #[serde(rename = "client_credentials")]
    Value,
}

impl SessionClientAssertionCasesGrantType {
    /// The one value it is.
    pub const VALUE: &'static str = "client_credentials";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionClientAssertionCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub form: Vec<String>,
    #[serde(rename = "grantType")]
    pub grant_type: SessionClientAssertionCasesGrantType,
    #[serde(rename = "assertionType")]
    pub assertion_type: String,
    #[serde(rename = "lifetimeSeconds")]
    pub lifetime_seconds: i64,
    pub thumbprints: Vec<SessionClientAssertionCasesThumbprintsItem>,
    pub cases: Vec<SessionClientAssertionCasesCasesItem>,
}

/// `specs/src/session/client-assertion-cases.json`, read as `SessionClientAssertionCases`.
pub fn session_client_assertion_cases(root: &Path) -> Result<SessionClientAssertionCases, Error> {
    read(root, "specs/src/session/client-assertion-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionGatewayUrlCasesCasesItem {
    pub why: String,
    pub endpoint: Value,
    #[serde(deserialize_with = "nullable")]
    pub origin: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionGatewayUrlCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<SessionGatewayUrlCasesCasesItem>,
}

/// `specs/src/session/gateway-url-cases.json`, read as `SessionGatewayUrlCases`.
pub fn session_gateway_url_cases(root: &Path) -> Result<SessionGatewayUrlCases, Error> {
    read(root, "specs/src/session/gateway-url-cases.json")
}

/// `specs/src/session/oauth.json`, read as `types::SessionOauth`.
pub fn session_oauth(root: &Path) -> Result<types::SessionOauth, Error> {
    read(root, "specs/src/session/oauth.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionOpenResourceCasesKb {
    #[serde(rename = "itself")]
    Itself,
    #[serde(rename = "unanswered")]
    Unanswered,
}

impl SessionOpenResourceCasesKb {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionOpenResourceCasesKb::Itself => "itself",
            SessionOpenResourceCasesKb::Unanswered => "unanswered",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionOpenResourceCasesResourcesValue {
    #[serde(rename = "ready")]
    Ready,
    #[serde(rename = "gone")]
    Gone,
    #[serde(rename = "unanswered")]
    Unanswered,
}

impl SessionOpenResourceCasesResourcesValue {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionOpenResourceCasesResourcesValue::Ready => "ready",
            SessionOpenResourceCasesResourcesValue::Gone => "gone",
            SessionOpenResourceCasesResourcesValue::Unanswered => "unanswered",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionOpenResourceCasesCasesItem {
    pub why: String,
    pub kb: SessionOpenResourceCasesKb,
    pub open: Vec<String>,
    pub resources: BTreeMap<String, SessionOpenResourceCasesResourcesValue>,
    pub asked: Vec<String>,
    #[serde(rename = "stillOpen")]
    pub still_open: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionOpenResourceCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<SessionOpenResourceCasesCasesItem>,
}

/// `specs/src/session/open-resource-cases.json`, read as `SessionOpenResourceCases`.
pub fn session_open_resource_cases(root: &Path) -> Result<SessionOpenResourceCases, Error> {
    read(root, "specs/src/session/open-resource-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesPeopleValue {
    pub did: String,
    #[serde(rename = "personKey")]
    pub person_key: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesKeysItem {
    pub why: String,
    #[serde(rename = "kbId")]
    pub kb_id: String,
    pub did: String,
    #[serde(rename = "personKey")]
    pub person_key: String,
    #[serde(rename = "lastEventIdKey")]
    pub last_event_id_key: String,
    #[serde(rename = "cacheKeys")]
    pub cache_keys: BTreeMap<String, String>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionPersistedCasesBy {
    #[serde(rename = "signOut")]
    SignOut,
    #[serde(rename = "removal")]
    Removal,
    #[serde(rename = "signIn")]
    SignIn,
    #[serde(rename = "expiry")]
    Expiry,
    #[serde(rename = "refusal")]
    Refusal,
}

impl SessionPersistedCasesBy {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionPersistedCasesBy::SignOut => "signOut",
            SessionPersistedCasesBy::Removal => "removal",
            SessionPersistedCasesBy::SignIn => "signIn",
            SessionPersistedCasesBy::Expiry => "expiry",
            SessionPersistedCasesBy::Refusal => "refusal",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionPersistedCasesStored {
    #[serde(rename = "expired")]
    Expired,
    #[serde(rename = "unexpired")]
    Unexpired,
}

impl SessionPersistedCasesStored {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionPersistedCasesStored::Expired => "expired",
            SessionPersistedCasesStored::Unexpired => "unexpired",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionPersistedCasesSignedIn {
    #[serde(rename = "named")]
    Named,
    #[serde(rename = "unnamed")]
    Unnamed,
    #[serde(rename = "none")]
    None,
}

impl SessionPersistedCasesSignedIn {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionPersistedCasesSignedIn::Named => "named",
            SessionPersistedCasesSignedIn::Unnamed => "unnamed",
            SessionPersistedCasesSignedIn::None => "none",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionPersistedCasesRemoves {
    #[serde(rename = "person")]
    Person,
    #[serde(rename = "nothing")]
    Nothing,
}

impl SessionPersistedCasesRemoves {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionPersistedCasesRemoves::Person => "person",
            SessionPersistedCasesRemoves::Nothing => "nothing",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesForgetItem {
    pub why: String,
    pub by: SessionPersistedCasesBy,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stored: Option<SessionPersistedCasesStored>,
    #[serde(rename = "signedIn")]
    pub signed_in: SessionPersistedCasesSignedIn,
    pub open: bool,
    pub removes: SessionPersistedCasesRemoves,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionPersistedCasesGateway {
    #[serde(rename = "names")]
    Names,
    #[serde(rename = "unreachable")]
    Unreachable,
}

impl SessionPersistedCasesGateway {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionPersistedCasesGateway::Names => "names",
            SessionPersistedCasesGateway::Unreachable => "unreachable",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionPersistedCasesFirst {
    #[serde(rename = "kept")]
    Kept,
    #[serde(rename = "fresh")]
    Fresh,
}

impl SessionPersistedCasesFirst {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionPersistedCasesFirst::Kept => "kept",
            SessionPersistedCasesFirst::Fresh => "fresh",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesStartupItem {
    pub why: String,
    #[serde(rename = "signedIn")]
    pub signed_in: SessionPersistedCasesSignedIn,
    pub gateway: SessionPersistedCasesGateway,
    pub first: SessionPersistedCasesFirst,
    pub then: SessionPersistedCasesFirst,
    #[serde(deserialize_with = "nullable")]
    pub recorded: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub place: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub untouched: Option<bool>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesItemStored {
    #[serde(rename = "personKey")]
    #[serde(deserialize_with = "nullable")]
    pub person_key: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesCrossTabItem {
    pub why: String,
    #[serde(deserialize_with = "nullable")]
    pub stored: Option<SessionPersistedCasesItemStored>,
    pub saved: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesInProcessItemStored {
    #[serde(rename = "personKey")]
    #[serde(deserialize_with = "nullable")]
    pub person_key: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesInProcessItem {
    pub why: String,
    #[serde(deserialize_with = "nullable")]
    pub stored: Option<SessionPersistedCasesInProcessItemStored>,
    pub saved: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCasesResumeFromItem {
    pub why: String,
    pub frames: Vec<String>,
    #[serde(deserialize_with = "nullable")]
    pub resumes: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionPersistedCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub people: BTreeMap<String, SessionPersistedCasesPeopleValue>,
    pub keys: Vec<SessionPersistedCasesKeysItem>,
    #[serde(rename = "forgetStorage")]
    pub forget_storage: BTreeMap<String, String>,
    pub forget: Vec<SessionPersistedCasesForgetItem>,
    #[serde(rename = "whoAmI")]
    pub who_am_i: Value,
    #[serde(rename = "startupStorage")]
    pub startup_storage: BTreeMap<String, String>,
    pub startup: Vec<SessionPersistedCasesStartupItem>,
    #[serde(rename = "crossTab")]
    pub cross_tab: Vec<SessionPersistedCasesCrossTabItem>,
    #[serde(rename = "inProcess")]
    pub in_process: Vec<SessionPersistedCasesInProcessItem>,
    #[serde(rename = "resumeFrom")]
    pub resume_from: Vec<SessionPersistedCasesResumeFromItem>,
}

/// `specs/src/session/persisted-cases.json`, read as `SessionPersistedCases`.
pub fn session_persisted_cases(root: &Path) -> Result<SessionPersistedCases, Error> {
    read(root, "specs/src/session/persisted-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryCasesCasesItem {
    pub why: String,
    pub one: Value,
    pub other: Value,
    #[serde(rename = "samePlace")]
    pub same_place: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryCasesOpenResourceOrderItem {
    pub why: String,
    pub open: Vec<Value>,
    pub shown: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryCasesActivationsItem {
    pub why: String,
    pub registered: Vec<String>,
    #[serde(deserialize_with = "nullable")]
    pub active: Option<String>,
    pub activates: String,
    pub refused: bool,
    #[serde(rename = "activeAfter")]
    #[serde(deserialize_with = "nullable")]
    pub active_after: Option<String>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionRegistryCasesBy {
    #[serde(rename = "signOut")]
    SignOut,
    #[serde(rename = "removal")]
    Removal,
}

impl SessionRegistryCasesBy {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionRegistryCasesBy::SignOut => "signOut",
            SessionRegistryCasesBy::Removal => "removal",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryCasesForgetsItem {
    pub why: String,
    pub by: SessionRegistryCasesBy,
    pub registered: Vec<String>,
    pub stored: Vec<String>,
    #[serde(deserialize_with = "nullable")]
    pub active: Option<String>,
    pub forgets: String,
    pub refused: bool,
    #[serde(rename = "registeredAfter")]
    pub registered_after: Vec<String>,
    #[serde(rename = "storedAfter")]
    pub stored_after: Vec<String>,
    #[serde(rename = "activeAfter")]
    #[serde(deserialize_with = "nullable")]
    pub active_after: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryCasesWrittenElsewhereItem {
    pub why: String,
    pub registered: Vec<String>,
    pub stored: Vec<String>,
    #[serde(deserialize_with = "nullable")]
    pub active: Option<String>,
    #[serde(rename = "registeredThen")]
    pub registered_then: Vec<String>,
    #[serde(rename = "storedThen")]
    pub stored_then: Vec<String>,
    #[serde(rename = "activeThen")]
    #[serde(deserialize_with = "nullable")]
    pub active_then: Option<String>,
    pub rewritten: Vec<String>,
    #[serde(rename = "registeredAfter")]
    pub registered_after: Vec<String>,
    #[serde(rename = "activeAfter")]
    #[serde(deserialize_with = "nullable")]
    pub active_after: Option<String>,
    #[serde(rename = "sessionAfter")]
    pub session_after: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryCasesOpenWrittenElsewhereItem {
    pub why: String,
    pub open: Vec<Value>,
    #[serde(deserialize_with = "nullable")]
    pub written: Option<String>,
    pub shown: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryCasesViewedWrittenElsewhereItem {
    pub why: String,
    #[serde(deserialize_with = "nullable")]
    pub viewed: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub written: Option<String>,
    #[serde(rename = "viewedAfter")]
    #[serde(deserialize_with = "nullable")]
    pub viewed_after: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<SessionRegistryCasesCasesItem>,
    #[serde(rename = "openResourceOrder")]
    pub open_resource_order: Vec<SessionRegistryCasesOpenResourceOrderItem>,
    pub activations: Vec<SessionRegistryCasesActivationsItem>,
    pub forgets: Vec<SessionRegistryCasesForgetsItem>,
    #[serde(rename = "writtenElsewhere")]
    pub written_elsewhere: Vec<SessionRegistryCasesWrittenElsewhereItem>,
    #[serde(rename = "openWrittenElsewhere")]
    pub open_written_elsewhere: Vec<SessionRegistryCasesOpenWrittenElsewhereItem>,
    #[serde(rename = "viewedWrittenElsewhere")]
    pub viewed_written_elsewhere: Vec<SessionRegistryCasesViewedWrittenElsewhereItem>,
}

/// `specs/src/session/registry-cases.json`, read as `SessionRegistryCases`.
pub fn session_registry_cases(root: &Path) -> Result<SessionRegistryCases, Error> {
    read(root, "specs/src/session/registry-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SessionRegistryErrorsCasesWhile {
    #[serde(rename = "opening")]
    Opening,
    #[serde(rename = "active")]
    Active,
}

impl SessionRegistryErrorsCasesWhile {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SessionRegistryErrorsCasesWhile::Opening => "opening",
            SessionRegistryErrorsCasesWhile::Active => "active",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryErrorsCasesOwn {
    pub own: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryErrorsCasesTransport {
    pub transport: String,
    pub message: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum SessionRegistryErrorsCasesSaidItem {
    Own(SessionRegistryErrorsCasesOwn),
    Transport(SessionRegistryErrorsCasesTransport),
}

impl SessionRegistryErrorsCasesSaidItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["own"],
            allowed: Some(&["own"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["transport", "message"],
            allowed: Some(&["transport", "message"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(SessionRegistryErrorsCasesSaidItem, Own, Transport);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryErrorsCasesCasesItem {
    pub why: String,
    pub r#while: SessionRegistryErrorsCasesWhile,
    pub said: Vec<SessionRegistryErrorsCasesSaidItem>,
    #[serde(rename = "registryErrors")]
    pub registry_errors: Vec<String>,
    #[serde(rename = "permissionDenied")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub permission_denied: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryErrorsCasesClosingItem {
    pub why: String,
    pub owed: bool,
    #[serde(rename = "registryErrors")]
    pub registry_errors: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionRegistryErrorsCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<SessionRegistryErrorsCasesCasesItem>,
    pub closing: Vec<SessionRegistryErrorsCasesClosingItem>,
}

/// `specs/src/session/registry-errors-cases.json`, read as `SessionRegistryErrorsCases`.
pub fn session_registry_errors_cases(root: &Path) -> Result<SessionRegistryErrorsCases, Error> {
    read(root, "specs/src/session/registry-errors-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionStoredKeysItem {
    pub member: String,
    pub key: String,
    pub docs: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionStoredSessionKeyPrefix {
    pub prefix: String,
    pub docs: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionStoredExample {
    #[serde(rename = "kbId")]
    pub kb_id: String,
    pub did: String,
    pub key: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionStoredLastEventIdKeyPrefix {
    pub prefix: String,
    pub docs: String,
    pub example: SessionStoredExample,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionStoredCacheKeyPrefixExample {
    #[serde(rename = "kbId")]
    pub kb_id: String,
    pub did: String,
    pub query: String,
    pub key: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionStoredCacheKeyPrefix {
    pub prefix: String,
    pub docs: String,
    pub example: SessionStoredCacheKeyPrefixExample,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionStoredWholeKey {
    pub key: String,
    pub docs: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SessionStored {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub keys: Vec<SessionStoredKeysItem>,
    #[serde(rename = "sessionKeyPrefix")]
    pub session_key_prefix: SessionStoredSessionKeyPrefix,
    #[serde(rename = "lastEventIdKeyPrefix")]
    pub last_event_id_key_prefix: SessionStoredLastEventIdKeyPrefix,
    #[serde(rename = "cacheKeyPrefix")]
    pub cache_key_prefix: SessionStoredCacheKeyPrefix,
    #[serde(rename = "wholeKey")]
    pub whole_key: SessionStoredWholeKey,
    #[serde(rename = "storedSession")]
    pub stored_session: Value,
    #[serde(rename = "pendingAuthorization")]
    pub pending_authorization: Value,
    #[serde(rename = "openResource")]
    pub open_resource: Value,
    #[serde(rename = "cacheDocument")]
    pub cache_document: Value,
    #[serde(rename = "lastEventIds")]
    pub last_event_ids: Value,
}

/// `specs/src/session/stored.json`, read as `SessionStored`.
pub fn session_stored(root: &Path) -> Result<SessionStored, Error> {
    read(root, "specs/src/session/stored.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SignInStoreCasesSystem {
    #[serde(rename = "macos")]
    Macos,
    #[serde(rename = "windows")]
    Windows,
    #[serde(rename = "other")]
    Other,
}

impl SignInStoreCasesSystem {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SignInStoreCasesSystem::Macos => "macos",
            SignInStoreCasesSystem::Windows => "windows",
            SignInStoreCasesSystem::Other => "other",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SignInStoreCasesCasesItem {
    pub why: String,
    pub os: SignInStoreCasesSystem,
    #[serde(deserialize_with = "nullable")]
    pub home: Option<String>,
    #[serde(rename = "xdgStateHome")]
    #[serde(deserialize_with = "nullable")]
    pub xdg_state_home: Option<String>,
    #[serde(rename = "localAppData")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub local_app_data: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub dir: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SignInStoreCasesKept {
    pub token: String,
    #[serde(rename = "refreshToken")]
    pub refresh_token: String,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SignInStoreCasesWhen {
    #[serde(rename = "before")]
    Before,
    #[serde(rename = "during")]
    During,
}

impl SignInStoreCasesWhen {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SignInStoreCasesWhen::Before => "before",
            SignInStoreCasesWhen::During => "during",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum SignInStoreCasesDoes {
    #[serde(rename = "renews")]
    Renews,
    #[serde(rename = "signs-out")]
    SignsOut,
}

impl SignInStoreCasesDoes {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            SignInStoreCasesDoes::Renews => "renews",
            SignInStoreCasesDoes::SignsOut => "signs-out",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SignInStoreCasesMeanwhile {
    pub when: SignInStoreCasesWhen,
    pub does: SignInStoreCasesDoes,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub theirs: Option<SignInStoreCasesKept>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SignInStoreCasesIssues {
    pub token: String,
    #[serde(rename = "refreshToken")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refresh_token: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SignInStoreCasesRenewalsItem {
    pub why: String,
    pub kept: SignInStoreCasesKept,
    #[serde(deserialize_with = "nullable")]
    pub holding: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub meanwhile: Option<SignInStoreCasesMeanwhile>,
    pub expired: Vec<String>,
    pub issues: SignInStoreCasesIssues,
    #[serde(deserialize_with = "nullable")]
    pub spends: Option<String>,
    #[serde(deserialize_with = "nullable")]
    pub leaves: Option<SignInStoreCasesKept>,
    #[serde(deserialize_with = "nullable")]
    pub gives: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SignInStoreCasesLayoutItem {
    pub why: String,
    pub read: String,
    #[serde(deserialize_with = "nullable")]
    pub written: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SignInStoreCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<SignInStoreCasesCasesItem>,
    pub renewals: Vec<SignInStoreCasesRenewalsItem>,
    pub layout: Vec<SignInStoreCasesLayoutItem>,
}

/// `specs/src/sign-in-store/cases.json`, read as `SignInStoreCases`.
pub fn sign_in_store_cases(root: &Path) -> Result<SignInStoreCases, Error> {
    read(root, "specs/src/sign-in-store/cases.json")
}

/// `specs/src/sign-in-store/names.json`, read as `types::SignInStoreNames`.
pub fn sign_in_store_names(root: &Path) -> Result<types::SignInStoreNames, Error> {
    read(root, "specs/src/sign-in-store/names.json")
}

/// `specs/src/sign-in-store/owner-only.json`, read as `types::SignInStoreOwnerOnly`.
pub fn sign_in_store_owner_only(root: &Path) -> Result<types::SignInStoreOwnerOnly, Error> {
    read(root, "specs/src/sign-in-store/owner-only.json")
}

/// `specs/src/smelter/applied.json`, read as `types::SmelterApplied`.
pub fn smelter_applied(root: &Path) -> Result<types::SmelterApplied, Error> {
    read(root, "specs/src/smelter/applied.json")
}

/// `specs/src/smelter/messages.json`, read as `types::SmelterMessages`.
pub fn smelter_messages(root: &Path) -> Result<types::SmelterMessages, Error> {
    read(root, "specs/src/smelter/messages.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesResourcesItem {
    pub id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub checksum: Option<String>,
    #[serde(rename = "mediaType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub media_type: Option<String>,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesDeclinedItem {
    pub id: String,
    pub checksum: String,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesAnnotationsItem {
    pub id: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesIndex {
    pub resources: Vec<SmelterReconcileCasesResourcesItem>,
    pub declined: Vec<SmelterReconcileCasesDeclinedItem>,
    pub annotations: Vec<SmelterReconcileCasesAnnotationsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesAnchoredText {
    pub checksum: String,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesItemAnnotationsItem {
    pub id: String,
    pub quote: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesCatalogItem {
    pub id: String,
    #[serde(rename = "mediaType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub media_type: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub checksum: Option<String>,
    #[serde(rename = "anchoredText")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text: Option<SmelterReconcileCasesAnchoredText>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    pub annotations: Vec<SmelterReconcileCasesItemAnnotationsItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SmelterReconcileCasesEmbedKind {
    #[serde(rename = "embed")]
    Value,
}

impl SmelterReconcileCasesEmbedKind {
    /// The one value it is.
    pub const VALUE: &'static str = "embed";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesEmbed {
    pub kind: SmelterReconcileCasesEmbedKind,
    pub resource: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SmelterReconcileCasesRestampKind {
    #[serde(rename = "restamp")]
    Value,
}

impl SmelterReconcileCasesRestampKind {
    /// The one value it is.
    pub const VALUE: &'static str = "restamp";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesRestamp {
    pub kind: SmelterReconcileCasesRestampKind,
    pub resource: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SmelterReconcileCasesPurgeKind {
    #[serde(rename = "purge")]
    Value,
}

impl SmelterReconcileCasesPurgeKind {
    /// The one value it is.
    pub const VALUE: &'static str = "purge";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesPurge {
    pub kind: SmelterReconcileCasesPurgeKind,
    pub resource: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SmelterReconcileCasesEmbedAnnotationKind {
    #[serde(rename = "embed-annotation")]
    Value,
}

impl SmelterReconcileCasesEmbedAnnotationKind {
    /// The one value it is.
    pub const VALUE: &'static str = "embed-annotation";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesEmbedAnnotation {
    pub kind: SmelterReconcileCasesEmbedAnnotationKind,
    pub annotation: String,
    pub resource: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SmelterReconcileCasesPurgeAnnotationKind {
    #[serde(rename = "purge-annotation")]
    Value,
}

impl SmelterReconcileCasesPurgeAnnotationKind {
    /// The one value it is.
    pub const VALUE: &'static str = "purge-annotation";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesPurgeAnnotation {
    pub kind: SmelterReconcileCasesPurgeAnnotationKind,
    pub annotation: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum SmelterReconcileCasesRestampAnnotationKind {
    #[serde(rename = "restamp-annotation")]
    Value,
}

impl SmelterReconcileCasesRestampAnnotationKind {
    /// The one value it is.
    pub const VALUE: &'static str = "restamp-annotation";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesRestampAnnotation {
    pub kind: SmelterReconcileCasesRestampAnnotationKind,
    pub annotation: String,
    pub resource: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum SmelterReconcileCasesWorkItem {
    Embed(SmelterReconcileCasesEmbed),
    Restamp(SmelterReconcileCasesRestamp),
    Purge(SmelterReconcileCasesPurge),
    EmbedAnnotation(SmelterReconcileCasesEmbedAnnotation),
    PurgeAnnotation(SmelterReconcileCasesPurgeAnnotation),
    RestampAnnotation(SmelterReconcileCasesRestampAnnotation),
}

impl SmelterReconcileCasesWorkItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "resource"],
            allowed: Some(&["kind", "resource"]),
            fixed: &[("kind", &[Literal::Text("embed")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "resource"],
            allowed: Some(&["kind", "resource"]),
            fixed: &[("kind", &[Literal::Text("restamp")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "resource"],
            allowed: Some(&["kind", "resource"]),
            fixed: &[("kind", &[Literal::Text("purge")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "annotation", "resource"],
            allowed: Some(&["kind", "annotation", "resource"]),
            fixed: &[("kind", &[Literal::Text("embed-annotation")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "annotation"],
            allowed: Some(&["kind", "annotation"]),
            fixed: &[("kind", &[Literal::Text("purge-annotation")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "annotation", "resource"],
            allowed: Some(&["kind", "annotation", "resource"]),
            fixed: &[("kind", &[Literal::Text("restamp-annotation")])],
            values: None,
        }],
    ];
}

union!(
    SmelterReconcileCasesWorkItem,
    Embed,
    Restamp,
    Purge,
    EmbedAnnotation,
    PurgeAnnotation,
    RestampAnnotation,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCasesCasesItem {
    pub why: String,
    pub index: SmelterReconcileCasesIndex,
    pub catalog: Vec<SmelterReconcileCasesCatalogItem>,
    pub work: Vec<SmelterReconcileCasesWorkItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct SmelterReconcileCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<SmelterReconcileCasesCasesItem>,
}

/// `specs/src/smelter/reconcile-cases.json`, read as `SmelterReconcileCases`.
pub fn smelter_reconcile_cases(root: &Path) -> Result<SmelterReconcileCases, Error> {
    read(root, "specs/src/smelter/reconcile-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StackCasesSchema {
    #[serde(rename = "Inference")]
    Inference,
    #[serde(rename = "Issuer")]
    Issuer,
    #[serde(rename = "KnowledgeIndex")]
    KnowledgeIndex,
    #[serde(rename = "ProjectConfig")]
    ProjectConfig,
    #[serde(rename = "StackKnowledgeBase")]
    StackKnowledgeBase,
    #[serde(rename = "VectorStore")]
    VectorStore,
    #[serde(rename = "WorkerPool")]
    WorkerPool,
}

impl StackCasesSchema {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StackCasesSchema::Inference => "Inference",
            StackCasesSchema::Issuer => "Issuer",
            StackCasesSchema::KnowledgeIndex => "KnowledgeIndex",
            StackCasesSchema::ProjectConfig => "ProjectConfig",
            StackCasesSchema::StackKnowledgeBase => "StackKnowledgeBase",
            StackCasesSchema::VectorStore => "VectorStore",
            StackCasesSchema::WorkerPool => "WorkerPool",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum StackCasesPatchAcceptedVerdict {
    #[serde(rename = "accepted")]
    Value,
}

impl StackCasesPatchAcceptedVerdict {
    /// The one value it is.
    pub const VALUE: &'static str = "accepted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StackCasesPatchAccepted {
    pub why: String,
    pub schema: StackCasesSchema,
    pub base: String,
    pub patch: Value,
    pub verdict: StackCasesPatchAcceptedVerdict,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StackCasesReason {
    #[serde(rename = "unknown-field")]
    UnknownField,
    #[serde(rename = "missing-required")]
    MissingRequired,
    #[serde(rename = "wrong-type")]
    WrongType,
    #[serde(rename = "not-allowed")]
    NotAllowed,
    #[serde(rename = "exactly-one")]
    ExactlyOne,
}

impl StackCasesReason {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StackCasesReason::UnknownField => "unknown-field",
            StackCasesReason::MissingRequired => "missing-required",
            StackCasesReason::WrongType => "wrong-type",
            StackCasesReason::NotAllowed => "not-allowed",
            StackCasesReason::ExactlyOne => "exactly-one",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum StackCasesPatchRefusedVerdict {
    #[serde(rename = "refused")]
    Value,
}

impl StackCasesPatchRefusedVerdict {
    /// The one value it is.
    pub const VALUE: &'static str = "refused";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StackCasesPatchRefused {
    pub why: String,
    pub schema: StackCasesSchema,
    pub base: String,
    pub patch: Value,
    pub verdict: StackCasesPatchRefusedVerdict,
    pub at: String,
    pub reason: StackCasesReason,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum StackCasesDocumentAcceptedVerdict {
    #[serde(rename = "accepted")]
    Value,
}

impl StackCasesDocumentAcceptedVerdict {
    /// The one value it is.
    pub const VALUE: &'static str = "accepted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StackCasesDocumentAccepted {
    pub why: String,
    pub schema: StackCasesSchema,
    pub document: String,
    pub verdict: StackCasesDocumentAcceptedVerdict,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum StackCasesDocumentRefusedVerdict {
    #[serde(rename = "refused")]
    Value,
}

impl StackCasesDocumentRefusedVerdict {
    /// The one value it is.
    pub const VALUE: &'static str = "refused";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StackCasesDocumentRefused {
    pub why: String,
    pub schema: StackCasesSchema,
    pub document: String,
    pub verdict: StackCasesDocumentRefusedVerdict,
    pub at: String,
    pub reason: StackCasesReason,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum StackCasesCasesItem {
    PatchAccepted(StackCasesPatchAccepted),
    PatchRefused(StackCasesPatchRefused),
    DocumentAccepted(StackCasesDocumentAccepted),
    DocumentRefused(StackCasesDocumentRefused),
}

impl StackCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "schema", "base", "patch", "verdict"],
            allowed: Some(&["why", "schema", "base", "patch", "verdict"]),
            fixed: &[("verdict", &[Literal::Text("accepted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "schema", "base", "patch", "verdict", "at", "reason"],
            allowed: Some(&["why", "schema", "base", "patch", "verdict", "at", "reason"]),
            fixed: &[("verdict", &[Literal::Text("refused")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "schema", "document", "verdict"],
            allowed: Some(&["why", "schema", "document", "verdict"]),
            fixed: &[("verdict", &[Literal::Text("accepted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "schema", "document", "verdict", "at", "reason"],
            allowed: Some(&["why", "schema", "document", "verdict", "at", "reason"]),
            fixed: &[("verdict", &[Literal::Text("refused")])],
            values: None,
        }],
    ];
}

union!(
    StackCasesCasesItem,
    PatchAccepted,
    PatchRefused,
    DocumentAccepted,
    DocumentRefused,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StackCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<StackCasesCasesItem>,
}

/// `specs/src/stack/cases.json`, read as `StackCases`.
pub fn stack_cases(root: &Path) -> Result<StackCases, Error> {
    read(root, "specs/src/stack/cases.json")
}

/// `specs/src/steward/followed.json`, read as `types::StewardFollowed`.
pub fn steward_followed(root: &Path) -> Result<types::StewardFollowed, Error> {
    read(root, "specs/src/steward/followed.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardIdCasesCasesItem {
    pub why: String,
    pub rule: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub checksum: String,
    pub number: i64,
    pub id: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardIdCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<StewardIdCasesCasesItem>,
}

/// `specs/src/steward/id-cases.json`, read as `StewardIdCases`.
pub fn steward_id_cases(root: &Path) -> Result<StewardIdCases, Error> {
    read(root, "specs/src/steward/id-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesResource {
    #[serde(rename = "textSource")]
    pub text_source: String,
    pub archived: bool,
    pub text: bool,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardLookCasesStatus {
    #[serde(rename = "pending")]
    Pending,
    #[serde(rename = "running")]
    Running,
    #[serde(rename = "complete")]
    Complete,
    #[serde(rename = "failed")]
    Failed,
    #[serde(rename = "cancelled")]
    Cancelled,
}

impl StewardLookCasesStatus {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardLookCasesStatus::Pending => "pending",
            StewardLookCasesStatus::Running => "running",
            StewardLookCasesStatus::Complete => "complete",
            StewardLookCasesStatus::Failed => "failed",
            StewardLookCasesStatus::Cancelled => "cancelled",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardLookCasesFailureClass {
    #[serde(rename = "transient")]
    Transient,
    #[serde(rename = "deterministic")]
    Deterministic,
    #[serde(rename = "withheld")]
    Withheld,
}

impl StewardLookCasesFailureClass {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardLookCasesFailureClass::Transient => "transient",
            StewardLookCasesFailureClass::Deterministic => "deterministic",
            StewardLookCasesFailureClass::Withheld => "withheld",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardLookCasesAbout {
    #[serde(rename = "these")]
    These,
    #[serde(rename = "others")]
    Others,
}

impl StewardLookCasesAbout {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardLookCasesAbout::These => "these",
            StewardLookCasesAbout::Others => "others",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct StewardLookCasesQueueItemByName;

constant!(StewardLookCasesQueueItemByName, bool, true);

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct StewardLookCasesQueueItemByHand;

constant!(StewardLookCasesQueueItemByHand, bool, true);

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct StewardLookCasesQueueItemStopAsked;

constant!(StewardLookCasesQueueItemStopAsked, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesQueueItem {
    pub job: String,
    pub status: StewardLookCasesStatus,
    #[serde(rename = "byName")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub by_name: Option<StewardLookCasesQueueItemByName>,
    #[serde(rename = "byHand")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub by_hand: Option<StewardLookCasesQueueItemByHand>,
    #[serde(rename = "stopAsked")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_asked: Option<StewardLookCasesQueueItemStopAsked>,
    #[serde(rename = "completedAt")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub completed_at: Option<String>,
    #[serde(rename = "failureClass")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub failure_class: Option<StewardLookCasesFailureClass>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub about: Option<StewardLookCasesAbout>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardLookCasesEvent {
    #[serde(rename = "job:assigned")]
    JobAssigned,
    #[serde(rename = "job:released")]
    JobReleased,
    #[serde(rename = "job:completed")]
    JobCompleted,
    #[serde(rename = "job:failed")]
    JobFailed,
    #[serde(rename = "job:cancelled")]
    JobCancelled,
}

impl StewardLookCasesEvent {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardLookCasesEvent::JobAssigned => "job:assigned",
            StewardLookCasesEvent::JobReleased => "job:released",
            StewardLookCasesEvent::JobCompleted => "job:completed",
            StewardLookCasesEvent::JobFailed => "job:failed",
            StewardLookCasesEvent::JobCancelled => "job:cancelled",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesLogItem {
    pub job: String,
    pub event: StewardLookCasesEvent,
    pub at: String,
    #[serde(rename = "failureClass")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub failure_class: Option<StewardLookCasesFailureClass>,
    #[serde(rename = "willRetry")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub will_retry: Option<bool>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub about: Option<StewardLookCasesAbout>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct StewardLookCasesNothingNothing;

constant!(StewardLookCasesNothingNothing, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesNothing {
    pub nothing: StewardLookCasesNothingNothing,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesWaits {
    pub waits: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesAsks {
    pub asks: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesLater {
    pub later: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesGivesUp {
    #[serde(rename = "givesUp")]
    pub gives_up: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum StewardLookCasesDoes {
    Nothing(StewardLookCasesNothing),
    Waits(StewardLookCasesWaits),
    Asks(StewardLookCasesAsks),
    Later(StewardLookCasesLater),
    GivesUp(StewardLookCasesGivesUp),
}

impl StewardLookCasesDoes {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["nothing"],
            allowed: Some(&["nothing"]),
            fixed: &[("nothing", &[Literal::Boolean(true)])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["waits"],
            allowed: Some(&["waits"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["asks"],
            allowed: Some(&["asks"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["later"],
            allowed: Some(&["later"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["givesUp"],
            allowed: Some(&["givesUp"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(StewardLookCasesDoes, Nothing, Waits, Asks, Later, GivesUp);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCasesCasesItem {
    pub why: String,
    pub rule: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource: Option<StewardLookCasesResource>,
    pub queue: Vec<StewardLookCasesQueueItem>,
    pub log: Vec<StewardLookCasesLogItem>,
    pub does: StewardLookCasesDoes,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardLookCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub now: String,
    pub cases: Vec<StewardLookCasesCasesItem>,
}

/// `specs/src/steward/look-cases.json`, read as `StewardLookCases`.
pub fn steward_look_cases(root: &Path) -> Result<StewardLookCases, Error> {
    read(root, "specs/src/steward/look-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardPauseCasesStatus {
    #[serde(rename = "pending")]
    Pending,
    #[serde(rename = "running")]
    Running,
    #[serde(rename = "complete")]
    Complete,
    #[serde(rename = "failed")]
    Failed,
    #[serde(rename = "cancelled")]
    Cancelled,
}

impl StewardPauseCasesStatus {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardPauseCasesStatus::Pending => "pending",
            StewardPauseCasesStatus::Running => "running",
            StewardPauseCasesStatus::Complete => "complete",
            StewardPauseCasesStatus::Failed => "failed",
            StewardPauseCasesStatus::Cancelled => "cancelled",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardPauseCasesFailureClass {
    #[serde(rename = "transient")]
    Transient,
    #[serde(rename = "deterministic")]
    Deterministic,
    #[serde(rename = "withheld")]
    Withheld,
}

impl StewardPauseCasesFailureClass {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardPauseCasesFailureClass::Transient => "transient",
            StewardPauseCasesFailureClass::Deterministic => "deterministic",
            StewardPauseCasesFailureClass::Withheld => "withheld",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct StewardPauseCasesQueueItemStopAsked;

constant!(StewardPauseCasesQueueItemStopAsked, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardPauseCasesQueueItem {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub rule: Option<String>,
    pub status: StewardPauseCasesStatus,
    #[serde(rename = "stopAsked")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_asked: Option<StewardPauseCasesQueueItemStopAsked>,
    #[serde(rename = "completedAt")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub completed_at: Option<String>,
    #[serde(rename = "failureClass")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub failure_class: Option<StewardPauseCasesFailureClass>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardPauseCasesAsksFor {
    #[serde(rename = "everything")]
    Everything,
    #[serde(rename = "one")]
    One,
    #[serde(rename = "nothing")]
    Nothing,
}

impl StewardPauseCasesAsksFor {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardPauseCasesAsksFor::Everything => "everything",
            StewardPauseCasesAsksFor::One => "one",
            StewardPauseCasesAsksFor::Nothing => "nothing",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardPauseCasesRulesItem {
    pub rule: String,
    #[serde(rename = "asksFor")]
    pub asks_for: StewardPauseCasesAsksFor,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardPauseCasesCasesItem {
    pub why: String,
    pub queue: Vec<StewardPauseCasesQueueItem>,
    pub rules: Vec<StewardPauseCasesRulesItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardPauseCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<StewardPauseCasesCasesItem>,
}

/// `specs/src/steward/pause-cases.json`, read as `StewardPauseCases`.
pub fn steward_pause_cases(root: &Path) -> Result<StewardPauseCases, Error> {
    read(root, "specs/src/steward/pause-cases.json")
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct StewardRuleCasesStewardRulePartNot;

constant!(StewardRuleCasesStewardRulePartNot, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesStewardRulePart {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub not: Option<StewardRuleCasesStewardRulePartNot>,
    pub word: String,
    pub of: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesStewardRulesWaysItem {
    pub name: String,
    pub r#where: Vec<StewardRuleCasesStewardRulePart>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesStewardRulesDefinitionsItem {
    pub word: String,
    pub of: Vec<String>,
    pub ways: Vec<StewardRuleCasesStewardRulesWaysItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesStewardRulesHolds {
    pub word: String,
    pub of: Vec<String>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardRuleCasesJobType {
    #[serde(rename = "mark")]
    Mark,
    #[serde(rename = "yield")]
    Yield,
}

impl StewardRuleCasesJobType {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardRuleCasesJobType::Mark => "mark",
            StewardRuleCasesJobType::Yield => "yield",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum StewardRuleCasesJobYield {
    #[serde(rename = "resource")]
    Resource,
    #[serde(rename = "anchored-text")]
    AnchoredText,
}

impl StewardRuleCasesJobYield {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            StewardRuleCasesJobYield::Resource => "resource",
            StewardRuleCasesJobYield::AnchoredText => "anchored-text",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesStewardRulesMake {
    #[serde(rename = "jobType")]
    pub job_type: StewardRuleCasesJobType,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub yields: Option<StewardRuleCasesJobYield>,
    pub of: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum StewardRuleCasesStewardRulesForWord {
    #[serde(rename = "creator")]
    Value,
}

impl StewardRuleCasesStewardRulesForWord {
    /// The one value it is.
    pub const VALUE: &'static str = "creator";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesStewardRulesFor {
    pub word: StewardRuleCasesStewardRulesForWord,
    pub of: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesStewardRulesRetry {
    pub count: i64,
    #[serde(rename = "everyMs")]
    pub every_ms: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesStewardRulesRulesItem {
    pub name: String,
    pub r#where: Vec<StewardRuleCasesStewardRulePart>,
    pub holds: StewardRuleCasesStewardRulesHolds,
    pub make: StewardRuleCasesStewardRulesMake,
    pub r#for: StewardRuleCasesStewardRulesFor,
    pub retry: StewardRuleCasesStewardRulesRetry,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesDisplay {
    #[serde(rename = "mediaType")]
    pub media_type: String,
    pub checksum: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesRecordItem {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub archived: bool,
    pub creator: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub display: Option<StewardRuleCasesDisplay>,
    pub texts: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesLacksItem {
    pub rule: String,
    pub requester: String,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    pub job: Value,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCasesCasesItem {
    pub why: String,
    pub record: Vec<StewardRuleCasesRecordItem>,
    pub lacks: Vec<StewardRuleCasesLacksItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct StewardRuleCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub definitions: Vec<StewardRuleCasesStewardRulesDefinitionsItem>,
    pub rules: Vec<StewardRuleCasesStewardRulesRulesItem>,
    pub cases: Vec<StewardRuleCasesCasesItem>,
}

/// `specs/src/steward/rule-cases.json`, read as `StewardRuleCases`.
pub fn steward_rule_cases(root: &Path) -> Result<StewardRuleCases, Error> {
    read(root, "specs/src/steward/rule-cases.json")
}

/// `specs/src/steward/rules.json`, read as `types::StewardRules`.
pub fn steward_rules(root: &Path) -> Result<types::StewardRules, Error> {
    read(root, "specs/src/steward/rules.json")
}

/// `specs/src/steward/words.json`, read as `types::StewardWords`.
pub fn steward_words(root: &Path) -> Result<types::StewardWords, Error> {
    read(root, "specs/src/steward/words.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextAnchoredTextCasesTaken {
    pub why: String,
    pub resource: Value,
    pub taken: String,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum TextAnchoredTextCasesAbsentAbsent {
    #[serde(rename = "not-yet")]
    NotYet,
    #[serde(rename = "no-map")]
    NoMap,
}

impl TextAnchoredTextCasesAbsentAbsent {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            TextAnchoredTextCasesAbsentAbsent::NotYet => "not-yet",
            TextAnchoredTextCasesAbsentAbsent::NoMap => "no-map",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextAnchoredTextCasesAbsent {
    pub why: String,
    pub resource: Value,
    pub absent: TextAnchoredTextCasesAbsentAbsent,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum TextAnchoredTextCasesCasesItem {
    Taken(TextAnchoredTextCasesTaken),
    Absent(TextAnchoredTextCasesAbsent),
}

impl TextAnchoredTextCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "resource", "taken"],
            allowed: Some(&["why", "resource", "taken"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "resource", "absent"],
            allowed: Some(&["why", "resource", "absent"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(TextAnchoredTextCasesCasesItem, Taken, Absent);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextAnchoredTextCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<TextAnchoredTextCasesCasesItem>,
}

/// `specs/src/text/anchored-text-cases.json`, read as `TextAnchoredTextCases`.
pub fn text_anchored_text_cases(root: &Path) -> Result<TextAnchoredTextCases, Error> {
    read(root, "specs/src/text/anchored-text-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextChunkCasesSmelterChunking {
    #[serde(rename = "chunkSize")]
    pub chunk_size: i64,
    pub overlap: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextChunkCasesCutsItem {
    pub at: i64,
    pub piece: String,
    pub next: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextChunkCasesCasesItem {
    pub why: String,
    pub text: String,
    #[serde(rename = "estimatedTokens")]
    pub estimated_tokens: i64,
    pub chunking: TextChunkCasesSmelterChunking,
    pub chunks: Vec<String>,
    pub cuts: Vec<TextChunkCasesCutsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextChunkCasesChunking {
    #[serde(rename = "chunkSize")]
    pub chunk_size: i64,
    pub overlap: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextChunkCasesRefusedItem {
    pub why: String,
    pub chunking: TextChunkCasesChunking,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextChunkCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub defaults: TextChunkCasesSmelterChunking,
    pub cases: Vec<TextChunkCasesCasesItem>,
    pub refused: Vec<TextChunkCasesRefusedItem>,
}

/// `specs/src/text/chunk-cases.json`, read as `TextChunkCases`.
pub fn text_chunk_cases(root: &Path) -> Result<TextChunkCases, Error> {
    read(root, "specs/src/text/chunk-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextDecodeCasesText {
    pub why: String,
    #[serde(rename = "contentType")]
    pub content_type: String,
    pub bytes: String,
    pub text: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextDecodeCasesRefused {
    pub why: String,
    #[serde(rename = "contentType")]
    pub content_type: String,
    pub bytes: String,
    pub refused: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum TextDecodeCasesCasesItem {
    Text(TextDecodeCasesText),
    Refused(TextDecodeCasesRefused),
}

impl TextDecodeCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "contentType", "bytes", "text"],
            allowed: Some(&["why", "contentType", "bytes", "text"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "contentType", "bytes", "refused"],
            allowed: Some(&["why", "contentType", "bytes", "refused"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(TextDecodeCasesCasesItem, Text, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextDecodeCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<TextDecodeCasesCasesItem>,
}

/// `specs/src/text/decode-cases.json`, read as `TextDecodeCases`.
pub fn text_decode_cases(root: &Path) -> Result<TextDecodeCases, Error> {
    read(root, "specs/src/text/decode-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextEncodingCasesEveryByte {
    pub encoding: String,
    pub labels: Vec<String>,
    #[serde(rename = "everyByte")]
    pub every_byte: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextEncodingCasesBytes {
    pub encoding: String,
    pub labels: Vec<String>,
    pub bytes: String,
    pub text: String,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct TextEncodingCasesRefusedRefused;

constant!(TextEncodingCasesRefusedRefused, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextEncodingCasesRefused {
    pub encoding: String,
    pub labels: Vec<String>,
    pub refused: TextEncodingCasesRefusedRefused,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum TextEncodingCasesCasesItem {
    EveryByte(TextEncodingCasesEveryByte),
    Bytes(TextEncodingCasesBytes),
    Refused(TextEncodingCasesRefused),
}

impl TextEncodingCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["encoding", "labels", "everyByte"],
            allowed: Some(&["encoding", "labels", "everyByte"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["encoding", "labels", "bytes", "text"],
            allowed: Some(&["encoding", "labels", "bytes", "text"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["encoding", "labels", "refused"],
            allowed: Some(&["encoding", "labels", "refused"]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(TextEncodingCasesCasesItem, EveryByte, Bytes, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextEncodingCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<TextEncodingCasesCasesItem>,
}

/// `specs/src/text/encoding-cases.json`, read as `TextEncodingCases`.
pub fn text_encoding_cases(root: &Path) -> Result<TextEncodingCases, Error> {
    read(root, "specs/src/text/encoding-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextOffsetCasesSpansItem {
    pub exact: String,
    pub occurrence: i64,
    pub start: i64,
    pub end: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextOffsetCasesCasesItem {
    pub why: String,
    pub text: String,
    #[serde(rename = "codePoints")]
    pub code_points: i64,
    pub spans: Vec<TextOffsetCasesSpansItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextOffsetCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<TextOffsetCasesCasesItem>,
}

/// `specs/src/text/offset-cases.json`, read as `TextOffsetCases`.
pub fn text_offset_cases(root: &Path) -> Result<TextOffsetCases, Error> {
    read(root, "specs/src/text/offset-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextUnpackCasesUnpacked {
    pub why: String,
    pub packed: String,
    pub unpacked: Value,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct TextUnpackCasesRefusedRefused;

constant!(TextUnpackCasesRefusedRefused, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextUnpackCasesRefused {
    pub why: String,
    pub packed: String,
    pub refused: TextUnpackCasesRefusedRefused,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum TextUnpackCasesCasesItem {
    Unpacked(TextUnpackCasesUnpacked),
    Refused(TextUnpackCasesRefused),
}

impl TextUnpackCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "packed", "unpacked"],
            allowed: Some(&["why", "packed", "unpacked"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "packed", "refused"],
            allowed: Some(&["why", "packed", "refused"]),
            fixed: &[("refused", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(TextUnpackCasesCasesItem, Unpacked, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct TextUnpackCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<TextUnpackCasesCasesItem>,
}

/// `specs/src/text/unpack-cases.json`, read as `TextUnpackCases`.
pub fn text_unpack_cases(root: &Path) -> Result<TextUnpackCases, Error> {
    read(root, "specs/src/text/unpack-cases.json")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsPayloadCasesResourcesDistance {
    #[serde(rename = "Cosine")]
    Value,
}

impl VectorsPayloadCasesResourcesDistance {
    /// The one value it is.
    pub const VALUE: &'static str = "Cosine";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesResources {
    pub distance: VectorsPayloadCasesResourcesDistance,
    pub indexes: BTreeMap<String, String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsPayloadCasesDeclinedDistance {
    #[serde(rename = "Dot")]
    Value,
}

impl VectorsPayloadCasesDeclinedDistance {
    /// The one value it is.
    pub const VALUE: &'static str = "Dot";
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesDeclinedSize;

constant!(VectorsPayloadCasesDeclinedSize, i64, 1);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesDeclined {
    pub distance: VectorsPayloadCasesDeclinedDistance,
    pub size: VectorsPayloadCasesDeclinedSize,
    pub indexes: BTreeMap<String, String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesCollections {
    pub resources: VectorsPayloadCasesResources,
    pub annotations: VectorsPayloadCasesResources,
    pub declined: VectorsPayloadCasesDeclined,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesChunksItem {
    pub index: i64,
    pub text: String,
    pub embedding: Vec<f64>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesPayloadMachineRead;

constant!(VectorsPayloadCasesPayloadMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesPayload {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "chunkIndex")]
    pub chunk_index: i64,
    pub text: String,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesPayloadMachineRead>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesResultMachineRead;

constant!(VectorsPayloadCasesResultMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesResult {
    pub score: f64,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub text: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesResultMachineRead>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesPointsItem {
    #[serde(rename = "qdrantId")]
    pub qdrant_id: String,
    pub payload: VectorsPayloadCasesPayload,
    pub result: VectorsPayloadCasesResult,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesStampMachineRead;

constant!(VectorsPayloadCasesStampMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesStamp {
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesStampMachineRead>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesResourceStoredResourceStored {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub chunks: Vec<VectorsPayloadCasesChunksItem>,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<bool>,
    pub points: Vec<VectorsPayloadCasesPointsItem>,
    pub stamp: VectorsPayloadCasesStamp,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesResourceStored {
    pub why: String,
    #[serde(rename = "resourceStored")]
    pub resource_stored: VectorsPayloadCasesResourceStoredResourceStored,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum VectorsPayloadCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl VectorsPayloadCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            VectorsPayloadCasesMotivation::Assessing => "assessing",
            VectorsPayloadCasesMotivation::Commenting => "commenting",
            VectorsPayloadCasesMotivation::Highlighting => "highlighting",
            VectorsPayloadCasesMotivation::Linking => "linking",
            VectorsPayloadCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesPointPayloadMachineRead;

constant!(VectorsPayloadCasesPointPayloadMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesPointPayload {
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: VectorsPayloadCasesMotivation,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    pub text: String,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesPointPayloadMachineRead>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesPointResultMachineRead;

constant!(VectorsPayloadCasesPointResultMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesPointResult {
    pub score: f64,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
    pub text: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesPointResultMachineRead>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesPoint {
    #[serde(rename = "qdrantId")]
    pub qdrant_id: String,
    pub payload: VectorsPayloadCasesPointPayload,
    pub result: VectorsPayloadCasesPointResult,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesAnnotationStoredAnnotationStored {
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: VectorsPayloadCasesMotivation,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    pub text: String,
    pub embedding: Vec<f64>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<bool>,
    pub point: VectorsPayloadCasesPoint,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesAnnotationStored {
    pub why: String,
    #[serde(rename = "annotationStored")]
    pub annotation_stored: VectorsPayloadCasesAnnotationStoredAnnotationStored,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesDeclineStoredPointPayload {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    pub reason: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesDeclineStoredPoint {
    #[serde(rename = "qdrantId")]
    pub qdrant_id: String,
    pub payload: VectorsPayloadCasesDeclineStoredPointPayload,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesDeclineStoredDeclineStored {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    pub reason: String,
    pub point: VectorsPayloadCasesDeclineStoredPoint,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesDeclineStored {
    pub why: String,
    #[serde(rename = "declineStored")]
    pub decline_stored: VectorsPayloadCasesDeclineStoredDeclineStored,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesStampReadPayloadMachineRead;

constant!(VectorsPayloadCasesStampReadPayloadMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesStampReadPayload {
    #[serde(rename = "resourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_id: Option<String>,
    #[serde(rename = "chunkIndex")]
    pub chunk_index: i64,
    pub text: String,
    #[serde(rename = "contentChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub content_checksum: Option<String>,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub media_type: Option<String>,
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesStampReadPayloadMachineRead>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesStampReadStampMachineRead;

constant!(VectorsPayloadCasesStampReadStampMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesStampReadStamp {
    #[serde(rename = "contentChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub content_checksum: Option<String>,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub media_type: Option<String>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesStampReadStampMachineRead>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesStampReadStampRead {
    pub payload: VectorsPayloadCasesStampReadPayload,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stamp: Option<VectorsPayloadCasesStampReadStamp>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesStampRead {
    pub why: String,
    #[serde(rename = "stampRead")]
    pub stamp_read: VectorsPayloadCasesStampReadStampRead,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesAnnotationStampReadPayloadMachineRead;

constant!(
    VectorsPayloadCasesAnnotationStampReadPayloadMachineRead,
    bool,
    true,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesAnnotationStampReadPayload {
    #[serde(rename = "annotationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub annotation_id: Option<String>,
    #[serde(rename = "resourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_id: Option<String>,
    pub motivation: VectorsPayloadCasesMotivation,
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
    pub text: String,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesAnnotationStampReadPayloadMachineRead>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesAnnotationStampReadStamp {
    #[serde(rename = "resourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_id: Option<String>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesAnnotationStampReadAnnotationStampRead {
    pub payload: VectorsPayloadCasesAnnotationStampReadPayload,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stamp: Option<VectorsPayloadCasesAnnotationStampReadStamp>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesAnnotationStampRead {
    pub why: String,
    #[serde(rename = "annotationStampRead")]
    pub annotation_stamp_read: VectorsPayloadCasesAnnotationStampReadAnnotationStampRead,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum VectorsPayloadCasesCollection {
    #[serde(rename = "resources")]
    Resources,
    #[serde(rename = "annotations")]
    Annotations,
}

impl VectorsPayloadCasesCollection {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            VectorsPayloadCasesCollection::Resources => "resources",
            VectorsPayloadCasesCollection::Annotations => "annotations",
        }
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesResultReadPayloadMachineRead;

constant!(VectorsPayloadCasesResultReadPayloadMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesResultReadPayload {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "chunkIndex")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub chunk_index: Option<i64>,
    pub text: String,
    #[serde(rename = "contentChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub content_checksum: Option<String>,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub media_type: Option<String>,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "annotationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub annotation_id: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub motivation: Option<VectorsPayloadCasesMotivation>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesResultReadPayloadMachineRead>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsPayloadCasesResultReadResultMachineRead;

constant!(VectorsPayloadCasesResultReadResultMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesResultReadResult {
    pub score: f64,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub text: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "annotationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub annotation_id: Option<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsPayloadCasesResultReadResultMachineRead>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesResultReadResultRead {
    pub collection: VectorsPayloadCasesCollection,
    pub payload: VectorsPayloadCasesResultReadPayload,
    pub score: f64,
    pub result: VectorsPayloadCasesResultReadResult,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesResultRead {
    pub why: String,
    #[serde(rename = "resultRead")]
    pub result_read: VectorsPayloadCasesResultReadResultRead,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesNames {
    pub resources: String,
    pub annotations: String,
    pub declined: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesCollectionsNamedCollectionsNamed {
    pub kb: String,
    pub names: VectorsPayloadCasesNames,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCasesCollectionsNamed {
    pub why: String,
    #[serde(rename = "collectionsNamed")]
    pub collections_named: VectorsPayloadCasesCollectionsNamedCollectionsNamed,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum VectorsPayloadCasesCasesItem {
    ResourceStored(VectorsPayloadCasesResourceStored),
    AnnotationStored(VectorsPayloadCasesAnnotationStored),
    DeclineStored(VectorsPayloadCasesDeclineStored),
    StampRead(VectorsPayloadCasesStampRead),
    AnnotationStampRead(VectorsPayloadCasesAnnotationStampRead),
    ResultRead(VectorsPayloadCasesResultRead),
    CollectionsNamed(VectorsPayloadCasesCollectionsNamed),
}

impl VectorsPayloadCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "resourceStored"],
            allowed: Some(&["why", "resourceStored"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "annotationStored"],
            allowed: Some(&["why", "annotationStored"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "declineStored"],
            allowed: Some(&["why", "declineStored"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "stampRead"],
            allowed: Some(&["why", "stampRead"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "annotationStampRead"],
            allowed: Some(&["why", "annotationStampRead"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "resultRead"],
            allowed: Some(&["why", "resultRead"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "collectionsNamed"],
            allowed: Some(&["why", "collectionsNamed"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    VectorsPayloadCasesCasesItem,
    ResourceStored,
    AnnotationStored,
    DeclineStored,
    StampRead,
    AnnotationStampRead,
    ResultRead,
    CollectionsNamed,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsPayloadCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub collections: VectorsPayloadCasesCollections,
    pub cases: Vec<VectorsPayloadCasesCasesItem>,
}

/// `specs/src/vectors/payload-cases.json`, read as `VectorsPayloadCases`.
pub fn vectors_payload_cases(root: &Path) -> Result<VectorsPayloadCases, Error> {
    read(root, "specs/src/vectors/payload-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesChunksItem {
    pub index: i64,
    pub text: String,
    pub embedding: Vec<f64>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesResourcePutWrite {
    #[serde(rename = "resourcePut")]
    Value,
}

impl VectorsStoreCasesResourcePutWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "resourcePut";
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsStoreCasesResourcePutMachineRead;

constant!(VectorsStoreCasesResourcePutMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesResourcePut {
    pub write: VectorsStoreCasesResourcePutWrite,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub chunks: Vec<VectorsStoreCasesChunksItem>,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsStoreCasesResourcePutMachineRead>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum VectorsStoreCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl VectorsStoreCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            VectorsStoreCasesMotivation::Assessing => "assessing",
            VectorsStoreCasesMotivation::Commenting => "commenting",
            VectorsStoreCasesMotivation::Highlighting => "highlighting",
            VectorsStoreCasesMotivation::Linking => "linking",
            VectorsStoreCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesAnnotationPutWrite {
    #[serde(rename = "annotationPut")]
    Value,
}

impl VectorsStoreCasesAnnotationPutWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationPut";
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsStoreCasesAnnotationPutMachineRead;

constant!(VectorsStoreCasesAnnotationPutMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationPut {
    pub write: VectorsStoreCasesAnnotationPutWrite,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub motivation: VectorsStoreCasesMotivation,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    pub text: String,
    pub embedding: Vec<f64>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsStoreCasesAnnotationPutMachineRead>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesEntityTypesRewrittenWrite {
    #[serde(rename = "entityTypesRewritten")]
    Value,
}

impl VectorsStoreCasesEntityTypesRewrittenWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "entityTypesRewritten";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesEntityTypesRewritten {
    pub write: VectorsStoreCasesEntityTypesRewrittenWrite,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesAnnotationEntityTypesRewrittenWrite {
    #[serde(rename = "annotationEntityTypesRewritten")]
    Value,
}

impl VectorsStoreCasesAnnotationEntityTypesRewrittenWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationEntityTypesRewritten";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationEntityTypesRewritten {
    pub write: VectorsStoreCasesAnnotationEntityTypesRewrittenWrite,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesResourceDeletedWrite {
    #[serde(rename = "resourceDeleted")]
    Value,
}

impl VectorsStoreCasesResourceDeletedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "resourceDeleted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesResourceDeleted {
    pub write: VectorsStoreCasesResourceDeletedWrite,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesAnnotationDeletedWrite {
    #[serde(rename = "annotationDeleted")]
    Value,
}

impl VectorsStoreCasesAnnotationDeletedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationDeleted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationDeleted {
    pub write: VectorsStoreCasesAnnotationDeletedWrite,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesAnnotationsOfResourceDeletedWrite {
    #[serde(rename = "annotationsOfResourceDeleted")]
    Value,
}

impl VectorsStoreCasesAnnotationsOfResourceDeletedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationsOfResourceDeleted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationsOfResourceDeleted {
    pub write: VectorsStoreCasesAnnotationsOfResourceDeletedWrite,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesResourceDeclinedWrite {
    #[serde(rename = "resourceDeclined")]
    Value,
}

impl VectorsStoreCasesResourceDeclinedWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "resourceDeclined";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesResourceDeclined {
    pub write: VectorsStoreCasesResourceDeclinedWrite,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    pub reason: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesMadeAnewWrite {
    #[serde(rename = "madeAnew")]
    Value,
}

impl VectorsStoreCasesMadeAnewWrite {
    /// The one value it is.
    pub const VALUE: &'static str = "madeAnew";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesMadeAnew {
    pub write: VectorsStoreCasesMadeAnewWrite,
    pub stamp: BTreeMap<String, Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum VectorsStoreCasesWritesItem {
    ResourcePut(VectorsStoreCasesResourcePut),
    AnnotationPut(VectorsStoreCasesAnnotationPut),
    EntityTypesRewritten(VectorsStoreCasesEntityTypesRewritten),
    AnnotationEntityTypesRewritten(VectorsStoreCasesAnnotationEntityTypesRewritten),
    ResourceDeleted(VectorsStoreCasesResourceDeleted),
    AnnotationDeleted(VectorsStoreCasesAnnotationDeleted),
    AnnotationsOfResourceDeleted(VectorsStoreCasesAnnotationsOfResourceDeleted),
    ResourceDeclined(VectorsStoreCasesResourceDeclined),
    MadeAnew(VectorsStoreCasesMadeAnew),
}

impl VectorsStoreCasesWritesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[
                "write",
                "resourceId",
                "chunks",
                "contentChecksum",
                "mediaType",
                "entityTypes",
            ],
            allowed: Some(&[
                "write",
                "resourceId",
                "chunks",
                "contentChecksum",
                "anchoredTextChecksum",
                "mediaType",
                "entityTypes",
                "machineRead",
            ]),
            fixed: &[
                ("write", &[Literal::Text("resourcePut")]),
                ("machineRead", &[Literal::Boolean(true)]),
            ],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "write",
                "annotationId",
                "resourceId",
                "motivation",
                "entityTypes",
                "text",
                "embedding",
            ],
            allowed: Some(&[
                "write",
                "annotationId",
                "resourceId",
                "motivation",
                "entityTypes",
                "text",
                "embedding",
                "machineRead",
            ]),
            fixed: &[
                ("write", &[Literal::Text("annotationPut")]),
                ("machineRead", &[Literal::Boolean(true)]),
            ],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "resourceId", "entityTypes"],
            allowed: Some(&["write", "resourceId", "entityTypes"]),
            fixed: &[("write", &[Literal::Text("entityTypesRewritten")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "annotationId", "entityTypes"],
            allowed: Some(&["write", "annotationId", "entityTypes"]),
            fixed: &[("write", &[Literal::Text("annotationEntityTypesRewritten")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "resourceId"],
            allowed: Some(&["write", "resourceId"]),
            fixed: &[("write", &[Literal::Text("resourceDeleted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "annotationId"],
            allowed: Some(&["write", "annotationId"]),
            fixed: &[("write", &[Literal::Text("annotationDeleted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "resourceId"],
            allowed: Some(&["write", "resourceId"]),
            fixed: &[("write", &[Literal::Text("annotationsOfResourceDeleted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "write",
                "resourceId",
                "contentChecksum",
                "mediaType",
                "reason",
            ],
            allowed: Some(&[
                "write",
                "resourceId",
                "contentChecksum",
                "anchoredTextChecksum",
                "mediaType",
                "reason",
            ]),
            fixed: &[("write", &[Literal::Text("resourceDeclined")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["write", "stamp"],
            allowed: Some(&["write", "stamp"]),
            fixed: &[("write", &[Literal::Text("madeAnew")])],
            values: None,
        }],
    ];
}

union!(
    VectorsStoreCasesWritesItem,
    ResourcePut,
    AnnotationPut,
    EntityTypesRewritten,
    AnnotationEntityTypesRewritten,
    ResourceDeleted,
    AnnotationDeleted,
    AnnotationsOfResourceDeleted,
    ResourceDeclined,
    MadeAnew,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesFilter {
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
    #[serde(rename = "excludeEntityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub exclude_entity_types: Option<Vec<String>>,
    #[serde(rename = "resourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_id: Option<String>,
    #[serde(rename = "excludeResourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub exclude_resource_id: Option<String>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsStoreCasesAnswersItemMachineRead;

constant!(VectorsStoreCasesAnswersItemMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnswersItem {
    pub score: f64,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub text: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsStoreCasesAnswersItemMachineRead>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesResourcesSearchedRead {
    #[serde(rename = "resourcesSearched")]
    Value,
}

impl VectorsStoreCasesResourcesSearchedRead {
    /// The one value it is.
    pub const VALUE: &'static str = "resourcesSearched";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesResourcesSearched {
    pub read: VectorsStoreCasesResourcesSearchedRead,
    pub embedding: Vec<f64>,
    pub limit: i64,
    #[serde(rename = "scoreThreshold")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub score_threshold: Option<f64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub filter: Option<VectorsStoreCasesFilter>,
    pub answers: Vec<VectorsStoreCasesAnswersItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationsSearchedFilter {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub motivation: Option<VectorsStoreCasesMotivation>,
    #[serde(rename = "entityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_types: Option<Vec<String>>,
    #[serde(rename = "excludeEntityTypes")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub exclude_entity_types: Option<Vec<String>>,
    #[serde(rename = "resourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resource_id: Option<String>,
    #[serde(rename = "excludeResourceId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub exclude_resource_id: Option<String>,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsStoreCasesAnnotationsSearchedAnswersItemMachineRead;

constant!(
    VectorsStoreCasesAnnotationsSearchedAnswersItemMachineRead,
    bool,
    true,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationsSearchedAnswersItem {
    pub score: f64,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "annotationId")]
    pub annotation_id: String,
    pub text: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsStoreCasesAnnotationsSearchedAnswersItemMachineRead>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesAnnotationsSearchedRead {
    #[serde(rename = "annotationsSearched")]
    Value,
}

impl VectorsStoreCasesAnnotationsSearchedRead {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationsSearched";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationsSearched {
    pub read: VectorsStoreCasesAnnotationsSearchedRead,
    pub embedding: Vec<f64>,
    pub limit: i64,
    #[serde(rename = "scoreThreshold")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub score_threshold: Option<f64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub filter: Option<VectorsStoreCasesAnnotationsSearchedFilter>,
    pub answers: Vec<VectorsStoreCasesAnnotationsSearchedAnswersItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesSearchedByResourceRead {
    #[serde(rename = "searchedByResource")]
    Value,
}

impl VectorsStoreCasesSearchedByResourceRead {
    /// The one value it is.
    pub const VALUE: &'static str = "searchedByResource";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesSearchedByResource {
    pub read: VectorsStoreCasesSearchedByResourceRead,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    pub limit: i64,
    #[serde(rename = "scoreThreshold")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub score_threshold: Option<f64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub filter: Option<VectorsStoreCasesFilter>,
    pub answers: Vec<VectorsStoreCasesAnswersItem>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesCountedRead {
    #[serde(rename = "counted")]
    Value,
}

impl VectorsStoreCasesCountedRead {
    /// The one value it is.
    pub const VALUE: &'static str = "counted";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesCounted {
    pub read: VectorsStoreCasesCountedRead,
    pub answers: i64,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct VectorsStoreCasesAnswersValueMachineRead;

constant!(VectorsStoreCasesAnswersValueMachineRead, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnswersValue {
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
    #[serde(rename = "machineRead")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub machine_read: Option<VectorsStoreCasesAnswersValueMachineRead>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesStampsListedRead {
    #[serde(rename = "stampsListed")]
    Value,
}

impl VectorsStoreCasesStampsListedRead {
    /// The one value it is.
    pub const VALUE: &'static str = "stampsListed";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesStampsListed {
    pub read: VectorsStoreCasesStampsListedRead,
    pub answers: BTreeMap<String, VectorsStoreCasesAnswersValue>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesStampReadRead {
    #[serde(rename = "stampRead")]
    Value,
}

impl VectorsStoreCasesStampReadRead {
    /// The one value it is.
    pub const VALUE: &'static str = "stampRead";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesStampRead {
    pub read: VectorsStoreCasesStampReadRead,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answers: Option<VectorsStoreCasesAnswersValue>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationStampsListedAnswersValue {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "entityTypes")]
    pub entity_types: Vec<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesAnnotationStampsListedRead {
    #[serde(rename = "annotationStampsListed")]
    Value,
}

impl VectorsStoreCasesAnnotationStampsListedRead {
    /// The one value it is.
    pub const VALUE: &'static str = "annotationStampsListed";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesAnnotationStampsListed {
    pub read: VectorsStoreCasesAnnotationStampsListedRead,
    pub answers: BTreeMap<String, VectorsStoreCasesAnnotationStampsListedAnswersValue>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesDeclinedListedAnswersValue {
    #[serde(rename = "contentChecksum")]
    pub content_checksum: String,
    #[serde(rename = "anchoredTextChecksum")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub anchored_text_checksum: Option<String>,
    #[serde(rename = "mediaType")]
    pub media_type: String,
    pub reason: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesDeclinedListedRead {
    #[serde(rename = "declinedListed")]
    Value,
}

impl VectorsStoreCasesDeclinedListedRead {
    /// The one value it is.
    pub const VALUE: &'static str = "declinedListed";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesDeclinedListed {
    pub read: VectorsStoreCasesDeclinedListedRead,
    pub answers: BTreeMap<String, VectorsStoreCasesDeclinedListedAnswersValue>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsStoreCasesIndexStampReadRead {
    #[serde(rename = "indexStampRead")]
    Value,
}

impl VectorsStoreCasesIndexStampReadRead {
    /// The one value it is.
    pub const VALUE: &'static str = "indexStampRead";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesIndexStampRead {
    pub read: VectorsStoreCasesIndexStampReadRead,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub answers: Option<BTreeMap<String, Value>>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum VectorsStoreCasesReadsItem {
    ResourcesSearched(VectorsStoreCasesResourcesSearched),
    AnnotationsSearched(VectorsStoreCasesAnnotationsSearched),
    SearchedByResource(VectorsStoreCasesSearchedByResource),
    Counted(VectorsStoreCasesCounted),
    StampsListed(VectorsStoreCasesStampsListed),
    StampRead(VectorsStoreCasesStampRead),
    AnnotationStampsListed(VectorsStoreCasesAnnotationStampsListed),
    DeclinedListed(VectorsStoreCasesDeclinedListed),
    IndexStampRead(VectorsStoreCasesIndexStampRead),
}

impl VectorsStoreCasesReadsItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["read", "embedding", "limit", "answers"],
            allowed: Some(&[
                "read",
                "embedding",
                "limit",
                "scoreThreshold",
                "filter",
                "answers",
            ]),
            fixed: &[("read", &[Literal::Text("resourcesSearched")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "embedding", "limit", "answers"],
            allowed: Some(&[
                "read",
                "embedding",
                "limit",
                "scoreThreshold",
                "filter",
                "answers",
            ]),
            fixed: &[("read", &[Literal::Text("annotationsSearched")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "resourceId", "limit", "answers"],
            allowed: Some(&[
                "read",
                "resourceId",
                "limit",
                "scoreThreshold",
                "filter",
                "answers",
            ]),
            fixed: &[("read", &[Literal::Text("searchedByResource")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "answers"],
            allowed: Some(&["read", "answers"]),
            fixed: &[("read", &[Literal::Text("counted")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "answers"],
            allowed: Some(&["read", "answers"]),
            fixed: &[("read", &[Literal::Text("stampsListed")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "resourceId"],
            allowed: Some(&["read", "resourceId", "answers"]),
            fixed: &[("read", &[Literal::Text("stampRead")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "answers"],
            allowed: Some(&["read", "answers"]),
            fixed: &[("read", &[Literal::Text("annotationStampsListed")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read", "answers"],
            allowed: Some(&["read", "answers"]),
            fixed: &[("read", &[Literal::Text("declinedListed")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["read"],
            allowed: Some(&["read", "answers"]),
            fixed: &[("read", &[Literal::Text("indexStampRead")])],
            values: None,
        }],
    ];
}

union!(
    VectorsStoreCasesReadsItem,
    ResourcesSearched,
    AnnotationsSearched,
    SearchedByResource,
    Counted,
    StampsListed,
    StampRead,
    AnnotationStampsListed,
    DeclinedListed,
    IndexStampRead,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCasesCasesItem {
    pub why: String,
    pub writes: Vec<VectorsStoreCasesWritesItem>,
    pub reads: Vec<VectorsStoreCasesReadsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsStoreCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<VectorsStoreCasesCasesItem>,
}

/// `specs/src/vectors/store-cases.json`, read as `VectorsStoreCases`.
pub fn vectors_store_cases(root: &Path) -> Result<VectorsStoreCases, Error> {
    read(root, "specs/src/vectors/store-cases.json")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsTokenCasesSmelterAccess {
    #[serde(rename = "m")]
    Value,
}

impl VectorsTokenCasesSmelterAccess {
    /// The one value it is.
    pub const VALUE: &'static str = "m";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsTokenCasesSmelter {
    pub access: VectorsTokenCasesSmelterAccess,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum VectorsTokenCasesAccessItemAccess {
    #[serde(rename = "r")]
    Value,
}

impl VectorsTokenCasesAccessItemAccess {
    /// The one value it is.
    pub const VALUE: &'static str = "r";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsTokenCasesAccessItem {
    pub collection: String,
    pub access: VectorsTokenCasesAccessItemAccess,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsTokenCasesLibrarian {
    pub access: Vec<VectorsTokenCasesAccessItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsTokenCasesClaims {
    pub smelter: VectorsTokenCasesSmelter,
    pub librarian: VectorsTokenCasesLibrarian,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsTokenCasesCasesItem {
    pub why: String,
    pub kb: String,
    pub claims: VectorsTokenCasesClaims,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct VectorsTokenCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<VectorsTokenCasesCasesItem>,
}

/// `specs/src/vectors/token-cases.json`, read as `VectorsTokenCases`.
pub fn vectors_token_cases(root: &Path) -> Result<VectorsTokenCases, Error> {
    read(root, "specs/src/vectors/token-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WeaverFoldCasesTurnsItem {
    #[serde(rename = "turnId")]
    pub turn_id: String,
    #[serde(rename = "priorTurnId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub prior_turn_id: Option<String>,
    #[serde(rename = "resourceId")]
    pub resource_id: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WeaverFoldCasesConversationsItem {
    #[serde(rename = "conversationId")]
    pub conversation_id: String,
    pub created: String,
    pub turns: Vec<WeaverFoldCasesTurnsItem>,
    pub given: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WeaverFoldCasesGraph {
    pub resources: Vec<Value>,
    pub annotations: Vec<Value>,
    pub conversations: Vec<WeaverFoldCasesConversationsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WeaverFoldCasesCasesItem {
    pub why: String,
    pub history: Vec<Value>,
    pub graph: WeaverFoldCasesGraph,
    pub applied: BTreeMap<String, i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub refused: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WeaverFoldCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<WeaverFoldCasesCasesItem>,
}

/// `specs/src/weaver/fold-cases.json`, read as `WeaverFoldCases`.
pub fn weaver_fold_cases(root: &Path) -> Result<WeaverFoldCases, Error> {
    read(root, "specs/src/weaver/fold-cases.json")
}

/// `specs/src/weaver/folded.json`, read as `types::WeaverFolded`.
pub fn weaver_folded(root: &Path) -> Result<types::WeaverFolded, Error> {
    read(root, "specs/src/weaver/folded.json")
}

/// `specs/src/weaver/messages.json`, read as `types::WeaverMessages`.
pub fn weaver_messages(root: &Path) -> Result<types::WeaverMessages, Error> {
    read(root, "specs/src/weaver/messages.json")
}

/// `specs/src/worker/answer-formats.json`, read as `types::WorkerAnswerFormats`.
pub fn worker_answer_formats(root: &Path) -> Result<types::WorkerAnswerFormats, Error> {
    read(root, "specs/src/worker/answer-formats.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesSizing {
    #[serde(rename = "growBelow")]
    pub grow_below: f64,
    #[serde(rename = "shrinkAbove")]
    pub shrink_above: f64,
    #[serde(rename = "growFactor")]
    pub grow_factor: f64,
    #[serde(rename = "shrinkFactor")]
    pub shrink_factor: f64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesLimits {
    #[serde(rename = "contextTokens")]
    pub context_tokens: i64,
    #[serde(rename = "maxOutputTokens")]
    pub max_output_tokens: i64,
    #[serde(rename = "outputTokensPerHour")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub output_tokens_per_hour: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesBudgetBudget {
    pub size: i64,
    pub overlap: i64,
    pub floor: i64,
    pub ceiling: i64,
    #[serde(rename = "outputBudget")]
    pub output_budget: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerChunkPlanCasesBudgetKind {
    #[serde(rename = "budget")]
    Value,
}

impl WorkerChunkPlanCasesBudgetKind {
    /// The one value it is.
    pub const VALUE: &'static str = "budget";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesBudget {
    pub kind: WorkerChunkPlanCasesBudgetKind,
    pub why: String,
    pub limits: WorkerChunkPlanCasesLimits,
    #[serde(rename = "scaffoldTokens")]
    pub scaffold_tokens: i64,
    #[serde(rename = "typesPerCall")]
    pub types_per_call: i64,
    pub budget: WorkerChunkPlanCasesBudgetBudget,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerChunkPlanCasesWorkerFailureClassCasesStatus {
    Integer(i64),
    String(String),
}

impl WorkerChunkPlanCasesWorkerFailureClassCasesStatus {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Integer,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    WorkerChunkPlanCasesWorkerFailureClassCasesStatus,
    Integer,
    String,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesWorkerFailureClassCasesVerdict {
    pub found: i64,
    pub counted: i64,
    #[serde(rename = "pieceChars")]
    pub piece_chars: i64,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct WorkerChunkPlanCasesWorkerFailureClassCasesFailureAborted;

constant!(
    WorkerChunkPlanCasesWorkerFailureClassCasesFailureAborted,
    bool,
    true,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesWorkerFailureClassCasesFailure {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub name: Option<String>,
    #[serde(rename = "stopReason")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_reason: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub aborted: Option<WorkerChunkPlanCasesWorkerFailureClassCasesFailureAborted>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<WorkerChunkPlanCasesWorkerFailureClassCasesStatus>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub salvage: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub verdict: Option<WorkerChunkPlanCasesWorkerFailureClassCasesVerdict>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerChunkPlanCasesRefusedKind {
    #[serde(rename = "budget")]
    Value,
}

impl WorkerChunkPlanCasesRefusedKind {
    /// The one value it is.
    pub const VALUE: &'static str = "budget";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesRefused {
    pub kind: WorkerChunkPlanCasesRefusedKind,
    pub why: String,
    pub limits: WorkerChunkPlanCasesLimits,
    #[serde(rename = "scaffoldTokens")]
    pub scaffold_tokens: i64,
    #[serde(rename = "typesPerCall")]
    pub types_per_call: i64,
    pub refused: WorkerChunkPlanCasesWorkerFailureClassCasesFailure,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerChunkPlanCasesRecoveredString {
    #[serde(rename = "uncut")]
    Value,
}

impl WorkerChunkPlanCasesRecoveredString {
    /// The one value it is.
    pub const VALUE: &'static str = "uncut";
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerChunkPlanCasesRecovered {
    Integer(i64),
    String(WorkerChunkPlanCasesRecoveredString),
}

impl WorkerChunkPlanCasesRecovered {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Integer,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
    ];
}

union!(WorkerChunkPlanCasesRecovered, Integer, String);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesOutcome {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub recovered: Option<WorkerChunkPlanCasesRecovered>,
    #[serde(rename = "outputTokens")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub output_tokens: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesBounds {
    pub floor: i64,
    pub ceiling: i64,
    #[serde(rename = "outputBudget")]
    pub output_budget: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerChunkPlanCasesNextSizeKind {
    #[serde(rename = "step")]
    Value,
}

impl WorkerChunkPlanCasesNextSizeKind {
    /// The one value it is.
    pub const VALUE: &'static str = "step";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesNextSize {
    pub kind: WorkerChunkPlanCasesNextSizeKind,
    pub why: String,
    pub size: i64,
    pub outcome: WorkerChunkPlanCasesOutcome,
    pub bounds: WorkerChunkPlanCasesBounds,
    #[serde(rename = "nextSize")]
    pub next_size: i64,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct WorkerChunkPlanCasesOutcomesItemFails;

constant!(WorkerChunkPlanCasesOutcomesItemFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesOutcomesItem {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub recovered: Option<WorkerChunkPlanCasesRecovered>,
    #[serde(rename = "outputTokens")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub output_tokens: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub fails: Option<WorkerChunkPlanCasesOutcomesItemFails>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesPiecesItem {
    pub at: i64,
    pub to: i64,
    pub size: i64,
    pub next: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerChunkPlanCasesPiecesKind {
    #[serde(rename = "walk")]
    Value,
}

impl WorkerChunkPlanCasesPiecesKind {
    /// The one value it is.
    pub const VALUE: &'static str = "walk";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesPieces {
    pub kind: WorkerChunkPlanCasesPiecesKind,
    pub why: String,
    pub text: String,
    pub budget: WorkerChunkPlanCasesBudgetBudget,
    pub outcomes: Vec<WorkerChunkPlanCasesOutcomesItem>,
    pub pieces: Vec<WorkerChunkPlanCasesPiecesItem>,
    pub completes: bool,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub resume: Option<Value>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesItems {
    pub items: Vec<String>,
    #[serde(rename = "outputTokens")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub output_tokens: Option<i64>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub counted: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesFails {
    pub fails: WorkerChunkPlanCasesWorkerFailureClassCasesFailure,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerChunkPlanCasesRepliesItem {
    Items(WorkerChunkPlanCasesItems),
    Fails(WorkerChunkPlanCasesFails),
}

impl WorkerChunkPlanCasesRepliesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["items"],
            allowed: Some(&["items", "outputTokens", "counted"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["fails"],
            allowed: Some(&["fails"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(WorkerChunkPlanCasesRepliesItem, Items, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesAskedItem {
    pub from: i64,
    pub to: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesResultResult {
    pub items: Vec<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub recovered: Option<WorkerChunkPlanCasesRecovered>,
    #[serde(rename = "outputTokens")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub output_tokens: Option<i64>,
    pub counted: Vec<i64>,
    #[serde(rename = "underReported")]
    pub under_reported: Vec<WorkerChunkPlanCasesWorkerFailureClassCasesVerdict>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerChunkPlanCasesResultKind {
    #[serde(rename = "descent")]
    Value,
}

impl WorkerChunkPlanCasesResultKind {
    /// The one value it is.
    pub const VALUE: &'static str = "descent";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesResult {
    pub kind: WorkerChunkPlanCasesResultKind,
    pub why: String,
    pub piece: String,
    pub overlap: i64,
    pub replies: Vec<WorkerChunkPlanCasesRepliesItem>,
    pub asked: Vec<WorkerChunkPlanCasesAskedItem>,
    pub result: WorkerChunkPlanCasesResultResult,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerChunkPlanCasesRaisesKind {
    #[serde(rename = "descent")]
    Value,
}

impl WorkerChunkPlanCasesRaisesKind {
    /// The one value it is.
    pub const VALUE: &'static str = "descent";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCasesRaises {
    pub kind: WorkerChunkPlanCasesRaisesKind,
    pub why: String,
    pub piece: String,
    pub overlap: i64,
    pub replies: Vec<WorkerChunkPlanCasesRepliesItem>,
    pub asked: Vec<WorkerChunkPlanCasesAskedItem>,
    pub raises: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerChunkPlanCasesCasesItem {
    Budget(WorkerChunkPlanCasesBudget),
    Refused(WorkerChunkPlanCasesRefused),
    NextSize(WorkerChunkPlanCasesNextSize),
    Pieces(WorkerChunkPlanCasesPieces),
    Result(WorkerChunkPlanCasesResult),
    Raises(WorkerChunkPlanCasesRaises),
}

impl WorkerChunkPlanCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[
                "kind",
                "why",
                "limits",
                "scaffoldTokens",
                "typesPerCall",
                "budget",
            ],
            allowed: Some(&[
                "kind",
                "why",
                "limits",
                "scaffoldTokens",
                "typesPerCall",
                "budget",
            ]),
            fixed: &[("kind", &[Literal::Text("budget")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "kind",
                "why",
                "limits",
                "scaffoldTokens",
                "typesPerCall",
                "refused",
            ],
            allowed: Some(&[
                "kind",
                "why",
                "limits",
                "scaffoldTokens",
                "typesPerCall",
                "refused",
            ]),
            fixed: &[("kind", &[Literal::Text("budget")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["kind", "why", "size", "outcome", "bounds", "nextSize"],
            allowed: Some(&["kind", "why", "size", "outcome", "bounds", "nextSize"]),
            fixed: &[("kind", &[Literal::Text("step")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "kind",
                "why",
                "text",
                "budget",
                "outcomes",
                "pieces",
                "completes",
            ],
            allowed: Some(&[
                "kind",
                "why",
                "text",
                "budget",
                "outcomes",
                "pieces",
                "completes",
                "resume",
            ]),
            fixed: &[("kind", &[Literal::Text("walk")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "kind", "why", "piece", "overlap", "replies", "asked", "result",
            ],
            allowed: Some(&[
                "kind", "why", "piece", "overlap", "replies", "asked", "result",
            ]),
            fixed: &[("kind", &[Literal::Text("descent")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "kind", "why", "piece", "overlap", "replies", "asked", "raises",
            ],
            allowed: Some(&[
                "kind", "why", "piece", "overlap", "replies", "asked", "raises",
            ]),
            fixed: &[("kind", &[Literal::Text("descent")])],
            values: None,
        }],
    ];
}

union!(
    WorkerChunkPlanCasesCasesItem,
    Budget,
    Refused,
    NextSize,
    Pieces,
    Result,
    Raises,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerChunkPlanCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub sizing: WorkerChunkPlanCasesSizing,
    pub cases: Vec<WorkerChunkPlanCasesCasesItem>,
}

/// `specs/src/worker/chunk-plan-cases.json`, read as `WorkerChunkPlanCases`.
pub fn worker_chunk_plan_cases(root: &Path) -> Result<WorkerChunkPlanCases, Error> {
    read(root, "specs/src/worker/chunk-plan-cases.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum WorkerCitationCasesFormat {
    #[serde(rename = "text/plain")]
    TextPlain,
    #[serde(rename = "text/markdown")]
    TextMarkdown,
    #[serde(rename = "application/pdf")]
    ApplicationPdf,
}

impl WorkerCitationCasesFormat {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            WorkerCitationCasesFormat::TextPlain => "text/plain",
            WorkerCitationCasesFormat::TextMarkdown => "text/markdown",
            WorkerCitationCasesFormat::ApplicationPdf => "application/pdf",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerCitationCasesCitationsItem {
    #[serde(rename = "resourceId")]
    pub resource_id: String,
    #[serde(rename = "annotationId")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub annotation_id: Option<String>,
    pub start: i64,
    pub end: i64,
    pub exact: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerCitationCasesResolved {
    pub text: String,
    pub citations: Vec<WorkerCitationCasesCitationsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerCitationCasesCasesItem {
    pub why: String,
    pub text: String,
    pub format: WorkerCitationCasesFormat,
    #[serde(rename = "contextResourceIds")]
    pub context_resource_ids: Vec<String>,
    #[serde(rename = "contextAnnotationIds")]
    pub context_annotation_ids: Vec<String>,
    #[serde(rename = "contextNames")]
    pub context_names: BTreeMap<String, String>,
    pub resolved: WorkerCitationCasesResolved,
    pub dropped: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerCitationCasesContextsItem {
    pub why: String,
    #[serde(deserialize_with = "nullable")]
    pub context: Option<Value>,
    #[serde(rename = "resourceIds")]
    pub resource_ids: Vec<String>,
    #[serde(rename = "annotationIds")]
    pub annotation_ids: Vec<String>,
    pub names: BTreeMap<String, String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerCitationCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<WorkerCitationCasesCasesItem>,
    pub contexts: Vec<WorkerCitationCasesContextsItem>,
}

/// `specs/src/worker/citation-cases.json`, read as `WorkerCitationCases`.
pub fn worker_citation_cases(root: &Path) -> Result<WorkerCitationCases, Error> {
    read(root, "specs/src/worker/citation-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerExtractionCasesHeldBeside {
    pub encrypted: String,
    #[serde(rename = "legibleScan")]
    pub legible_scan: String,
    #[serde(rename = "legibleGermanScan")]
    pub legible_german_scan: String,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum WorkerExtractionCasesPdfClass {
    #[serde(rename = "A")]
    A,
    #[serde(rename = "B")]
    B,
    #[serde(rename = "C")]
    C,
    #[serde(rename = "D")]
    D,
    #[serde(rename = "E")]
    E,
}

impl WorkerExtractionCasesPdfClass {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            WorkerExtractionCasesPdfClass::A => "A",
            WorkerExtractionCasesPdfClass::B => "B",
            WorkerExtractionCasesPdfClass::C => "C",
            WorkerExtractionCasesPdfClass::D => "D",
            WorkerExtractionCasesPdfClass::E => "E",
        }
    }
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum WorkerExtractionCasesExtractionMethod {
    #[serde(rename = "pdf-text-layer")]
    PdfTextLayer,
    #[serde(rename = "table")]
    Table,
    #[serde(rename = "form")]
    Form,
    #[serde(rename = "ocr")]
    Ocr,
    #[serde(rename = "transcribed")]
    Transcribed,
}

impl WorkerExtractionCasesExtractionMethod {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            WorkerExtractionCasesExtractionMethod::PdfTextLayer => "pdf-text-layer",
            WorkerExtractionCasesExtractionMethod::Table => "table",
            WorkerExtractionCasesExtractionMethod::Form => "form",
            WorkerExtractionCasesExtractionMethod::Ocr => "ocr",
            WorkerExtractionCasesExtractionMethod::Transcribed => "transcribed",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerExtractionCasesRead {
    pub why: String,
    pub fixture: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub language: Option<String>,
    #[serde(rename = "pdfClass")]
    pub pdf_class: WorkerExtractionCasesPdfClass,
    pub method: WorkerExtractionCasesExtractionMethod,
    #[serde(rename = "pagesWithItems")]
    pub pages_with_items: i64,
    pub words: Vec<String>,
    #[serde(rename = "onPage")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub on_page: Option<BTreeMap<String, i64>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub absent: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub rows: Option<Vec<Vec<String>>>,
    #[serde(rename = "unreadPages")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub unread_pages: Option<Vec<i64>>,
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum WorkerExtractionCasesExtractionDeclinedReason {
    #[serde(rename = "no-text-layer")]
    NoTextLayer,
    #[serde(rename = "encrypted")]
    Encrypted,
    #[serde(rename = "corrupt")]
    Corrupt,
    #[serde(rename = "too-large")]
    TooLarge,
    #[serde(rename = "language-not-taken")]
    LanguageNotTaken,
}

impl WorkerExtractionCasesExtractionDeclinedReason {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            WorkerExtractionCasesExtractionDeclinedReason::NoTextLayer => "no-text-layer",
            WorkerExtractionCasesExtractionDeclinedReason::Encrypted => "encrypted",
            WorkerExtractionCasesExtractionDeclinedReason::Corrupt => "corrupt",
            WorkerExtractionCasesExtractionDeclinedReason::TooLarge => "too-large",
            WorkerExtractionCasesExtractionDeclinedReason::LanguageNotTaken => "language-not-taken",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerExtractionCasesFileDeclined {
    pub why: String,
    pub fixture: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub language: Option<String>,
    pub declined: WorkerExtractionCasesExtractionDeclinedReason,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerExtractionCasesUtf8 {
    pub utf8: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerExtractionCasesLength {
    pub length: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerExtractionCasesBytes {
    Utf8(WorkerExtractionCasesUtf8),
    Length(WorkerExtractionCasesLength),
}

impl WorkerExtractionCasesBytes {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["utf8"],
            allowed: Some(&["utf8"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["length"],
            allowed: Some(&["length"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(WorkerExtractionCasesBytes, Utf8, Length);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerExtractionCasesBytesDeclined {
    pub why: String,
    pub bytes: WorkerExtractionCasesBytes,
    pub declined: WorkerExtractionCasesExtractionDeclinedReason,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerExtractionCasesCasesItem {
    Read(WorkerExtractionCasesRead),
    FileDeclined(WorkerExtractionCasesFileDeclined),
    BytesDeclined(WorkerExtractionCasesBytesDeclined),
}

impl WorkerExtractionCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why",
                "fixture",
                "pdfClass",
                "method",
                "pagesWithItems",
                "words",
            ],
            allowed: Some(&[
                "why",
                "fixture",
                "language",
                "pdfClass",
                "method",
                "pagesWithItems",
                "words",
                "onPage",
                "absent",
                "rows",
                "unreadPages",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "fixture", "declined"],
            allowed: Some(&["why", "fixture", "language", "declined"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "bytes", "declined"],
            allowed: Some(&["why", "bytes", "declined"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    WorkerExtractionCasesCasesItem,
    Read,
    FileDeclined,
    BytesDeclined,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerExtractionCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub fixtures: String,
    #[serde(rename = "heldBeside")]
    pub held_beside: WorkerExtractionCasesHeldBeside,
    #[serde(rename = "largestPdfBytes")]
    pub largest_pdf_bytes: i64,
    #[serde(rename = "largestTextWords")]
    pub largest_text_words: i64,
    #[serde(rename = "largestTextCharacters")]
    pub largest_text_characters: i64,
    pub cases: Vec<WorkerExtractionCasesCasesItem>,
}

/// `specs/src/worker/extraction-cases.json`, read as `WorkerExtractionCases`.
pub fn worker_extraction_cases(root: &Path) -> Result<WorkerExtractionCases, Error> {
    read(root, "specs/src/worker/extraction-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerFailureClassCasesStatus {
    Integer(i64),
    String(String),
}

impl WorkerFailureClassCasesStatus {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Integer,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
    ];
}

union!(WorkerFailureClassCasesStatus, Integer, String);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerFailureClassCasesVerdict {
    pub found: i64,
    pub counted: i64,
    #[serde(rename = "pieceChars")]
    pub piece_chars: i64,
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct WorkerFailureClassCasesObjectAborted;

constant!(WorkerFailureClassCasesObjectAborted, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerFailureClassCasesObject {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub name: Option<String>,
    #[serde(rename = "stopReason")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_reason: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub aborted: Option<WorkerFailureClassCasesObjectAborted>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<WorkerFailureClassCasesStatus>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub salvage: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub verdict: Option<WorkerFailureClassCasesVerdict>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerFailureClassCasesFailure {
    Object(WorkerFailureClassCasesObject),
    String(String),
}

impl WorkerFailureClassCasesFailure {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[],
            allowed: Some(&[
                "name",
                "stopReason",
                "aborted",
                "status",
                "salvage",
                "verdict",
            ]),
            fixed: &[("aborted", &[Literal::Boolean(true)])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
    ];
}

union!(WorkerFailureClassCasesFailure, Object, String);

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum WorkerFailureClassCasesFailureClass {
    #[serde(rename = "transient")]
    Transient,
    #[serde(rename = "deterministic")]
    Deterministic,
    #[serde(rename = "withheld")]
    Withheld,
}

impl WorkerFailureClassCasesFailureClass {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            WorkerFailureClassCasesFailureClass::Transient => "transient",
            WorkerFailureClassCasesFailureClass::Deterministic => "deterministic",
            WorkerFailureClassCasesFailureClass::Withheld => "withheld",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerFailureClassCasesCasesItem {
    pub why: String,
    #[serde(deserialize_with = "nullable")]
    pub failure: Option<WorkerFailureClassCasesFailure>,
    #[serde(rename = "failureClass")]
    #[serde(deserialize_with = "nullable")]
    pub failure_class: Option<WorkerFailureClassCasesFailureClass>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerFailureClassCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<WorkerFailureClassCasesCasesItem>,
}

/// `specs/src/worker/failure-class-cases.json`, read as `WorkerFailureClassCases`.
pub fn worker_failure_class_cases(root: &Path) -> Result<WorkerFailureClassCases, Error> {
    read(root, "specs/src/worker/failure-class-cases.json")
}

/// `specs/src/worker/generation-choices.json`, read as `types::WorkerGenerationChoices`.
pub fn worker_generation_choices(root: &Path) -> Result<types::WorkerGenerationChoices, Error> {
    read(root, "specs/src/worker/generation-choices.json")
}

/// `specs/src/worker/messages.json`, read as `types::WorkerMessages`.
pub fn worker_messages(root: &Path) -> Result<types::WorkerMessages, Error> {
    read(root, "specs/src/worker/messages.json")
}

#[derive(
    Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, serde::Deserialize, serde::Serialize,
)]
pub enum WorkerParserCasesMotivation {
    #[serde(rename = "assessing")]
    Assessing,
    #[serde(rename = "commenting")]
    Commenting,
    #[serde(rename = "highlighting")]
    Highlighting,
    #[serde(rename = "linking")]
    Linking,
    #[serde(rename = "tagging")]
    Tagging,
}

impl WorkerParserCasesMotivation {
    /// The value as the wire spells it.
    pub const fn as_str(&self) -> &'static str {
        match self {
            WorkerParserCasesMotivation::Assessing => "assessing",
            WorkerParserCasesMotivation::Commenting => "commenting",
            WorkerParserCasesMotivation::Highlighting => "highlighting",
            WorkerParserCasesMotivation::Linking => "linking",
            WorkerParserCasesMotivation::Tagging => "tagging",
        }
    }
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesElements {
    pub elements: Vec<Value>,
    #[serde(rename = "stopReason")]
    pub stop_reason: String,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesText {
    pub text: String,
    #[serde(rename = "stopReason")]
    pub stop_reason: String,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerParserCasesReply {
    Elements(WorkerParserCasesElements),
    Text(WorkerParserCasesText),
}

impl WorkerParserCasesReply {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["elements", "stopReason"],
            allowed: Some(&["elements", "stopReason"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["text", "stopReason"],
            allowed: Some(&["text", "stopReason"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(WorkerParserCasesReply, Elements, Text);

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct WorkerParserCasesFailsFails;

constant!(WorkerParserCasesFailsFails, bool, true);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesFails {
    pub fails: WorkerParserCasesFailsFails,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerParserCasesCount {
    Elements(WorkerParserCasesElements),
    Text(WorkerParserCasesText),
    Fails(WorkerParserCasesFails),
}

impl WorkerParserCasesCount {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["elements", "stopReason"],
            allowed: Some(&["elements", "stopReason"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["text", "stopReason"],
            allowed: Some(&["text", "stopReason"]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["fails"],
            allowed: Some(&["fails"]),
            fixed: &[("fails", &[Literal::Boolean(true)])],
            values: None,
        }],
    ];
}

union!(WorkerParserCasesCount, Elements, Text, Fails);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesPassage {
    pub exact: String,
    pub start: i64,
    pub end: i64,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub prefix: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub suffix: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub comment: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub assessment: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub category: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesMention {
    pub exact: String,
    #[serde(rename = "entityType")]
    pub entity_type: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub prefix: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub suffix: Option<String>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerParserCasesItemsItem {
    Passage(WorkerParserCasesPassage),
    Mention(WorkerParserCasesMention),
}

impl WorkerParserCasesItemsItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["exact", "start", "end"],
            allowed: Some(&[
                "exact",
                "start",
                "end",
                "prefix",
                "suffix",
                "comment",
                "assessment",
                "category",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["exact", "entityType"],
            allowed: Some(&["exact", "entityType", "prefix", "suffix"]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(WorkerParserCasesItemsItem, Passage, Mention);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesWorkerFailureClassCasesVerdict {
    pub found: i64,
    pub counted: i64,
    #[serde(rename = "pieceChars")]
    pub piece_chars: i64,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesReadRead {
    pub items: Vec<WorkerParserCasesItemsItem>,
    pub dropped: i64,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub counted: Option<Vec<i64>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub unchecked: Option<i64>,
    #[serde(rename = "underReported")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub under_reported: Option<Vec<WorkerParserCasesWorkerFailureClassCasesVerdict>>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesRead {
    pub why: String,
    pub motivation: WorkerParserCasesMotivation,
    pub text: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub category: Option<String>,
    #[serde(rename = "entityType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_type: Option<String>,
    pub reply: WorkerParserCasesReply,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub count: Option<WorkerParserCasesCount>,
    #[serde(rename = "countCalls")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub count_calls: Option<i64>,
    pub calls: i64,
    pub read: WorkerParserCasesReadRead,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerParserCasesWorkerFailureClassCasesStatus {
    Integer(i64),
    String(String),
}

impl WorkerParserCasesWorkerFailureClassCasesStatus {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Integer,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Text,
            required: &[],
            allowed: None,
            fixed: &[],
            values: None,
        }],
    ];
}

union!(
    WorkerParserCasesWorkerFailureClassCasesStatus,
    Integer,
    String,
);

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct WorkerParserCasesWorkerFailureClassCasesFailureAborted;

constant!(
    WorkerParserCasesWorkerFailureClassCasesFailureAborted,
    bool,
    true,
);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesWorkerFailureClassCasesFailure {
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub name: Option<String>,
    #[serde(rename = "stopReason")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub stop_reason: Option<String>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub aborted: Option<WorkerParserCasesWorkerFailureClassCasesFailureAborted>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub status: Option<WorkerParserCasesWorkerFailureClassCasesStatus>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub salvage: Option<Vec<String>>,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub verdict: Option<WorkerParserCasesWorkerFailureClassCasesVerdict>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCasesRefused {
    pub why: String,
    pub motivation: WorkerParserCasesMotivation,
    pub text: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub category: Option<String>,
    #[serde(rename = "entityType")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub entity_type: Option<String>,
    pub reply: WorkerParserCasesReply,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub count: Option<WorkerParserCasesCount>,
    #[serde(rename = "countCalls")]
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub count_calls: Option<i64>,
    pub calls: i64,
    pub refused: WorkerParserCasesWorkerFailureClassCasesFailure,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerParserCasesCasesItem {
    Read(WorkerParserCasesRead),
    Refused(WorkerParserCasesRefused),
}

impl WorkerParserCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["why", "motivation", "text", "reply", "calls", "read"],
            allowed: Some(&[
                "why",
                "motivation",
                "text",
                "category",
                "entityType",
                "reply",
                "count",
                "countCalls",
                "calls",
                "read",
            ]),
            fixed: &[],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &["why", "motivation", "text", "reply", "calls", "refused"],
            allowed: Some(&[
                "why",
                "motivation",
                "text",
                "category",
                "entityType",
                "reply",
                "count",
                "countCalls",
                "calls",
                "refused",
            ]),
            fixed: &[],
            values: None,
        }],
    ];
}

union!(WorkerParserCasesCasesItem, Read, Refused);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerParserCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<WorkerParserCasesCasesItem>,
}

/// `specs/src/worker/parser-cases.json`, read as `WorkerParserCases`.
pub fn worker_parser_cases(root: &Path) -> Result<WorkerParserCases, Error> {
    read(root, "specs/src/worker/parser-cases.json")
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerPromptCasesOptions {
    pub num_predict: i64,
    pub num_ctx: i64,
    pub temperature: f64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerPromptCasesOllamaProvider {
    #[serde(rename = "ollama")]
    Value,
}

impl WorkerPromptCasesOllamaProvider {
    /// The one value it is.
    pub const VALUE: &'static str = "ollama";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerPromptCasesOllama {
    pub provider: WorkerPromptCasesOllamaProvider,
    #[serde(rename = "contextLength")]
    pub context_length: i64,
    pub options: WorkerPromptCasesOptions,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerPromptCasesAnthropicProvider {
    #[serde(rename = "anthropic")]
    Value,
}

impl WorkerPromptCasesAnthropicProvider {
    /// The one value it is.
    pub const VALUE: &'static str = "anthropic";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerPromptCasesAnthropic {
    pub provider: WorkerPromptCasesAnthropicProvider,
    #[serde(rename = "maxInputTokens")]
    pub max_input_tokens: i64,
    #[serde(rename = "maxOutputTokens")]
    pub max_output_tokens: i64,
    #[serde(rename = "maxTokens")]
    pub max_tokens: i64,
    pub stream: bool,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerPromptCasesRequestsItem {
    Ollama(WorkerPromptCasesOllama),
    Anthropic(WorkerPromptCasesAnthropic),
}

impl WorkerPromptCasesRequestsItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &["provider", "contextLength", "options"],
            allowed: Some(&["provider", "contextLength", "options"]),
            fixed: &[("provider", &[Literal::Text("ollama")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "provider",
                "maxInputTokens",
                "maxOutputTokens",
                "maxTokens",
                "stream",
            ],
            allowed: Some(&[
                "provider",
                "maxInputTokens",
                "maxOutputTokens",
                "maxTokens",
                "stream",
            ]),
            fixed: &[("provider", &[Literal::Text("anthropic")])],
            values: None,
        }],
    ];
}

union!(WorkerPromptCasesRequestsItem, Ollama, Anthropic);

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerPromptCasesMarkJob {
    #[serde(rename = "mark")]
    Value,
}

impl WorkerPromptCasesMarkJob {
    /// The one value it is.
    pub const VALUE: &'static str = "mark";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerPromptCasesMark {
    pub why: String,
    pub name: String,
    pub job: WorkerPromptCasesMarkJob,
    pub params: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub schema: Option<Value>,
    pub asks: String,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub about: Option<String>,
    pub piece: String,
    pub prompt: String,
    pub requests: Vec<WorkerPromptCasesRequestsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerPromptCasesRepair {
    pub error: String,
    pub source: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, serde::Deserialize, serde::Serialize)]
pub enum WorkerPromptCasesYieldJob {
    #[serde(rename = "yield")]
    Value,
}

impl WorkerPromptCasesYieldJob {
    /// The one value it is.
    pub const VALUE: &'static str = "yield";
}

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerPromptCasesYield {
    pub why: String,
    pub name: String,
    pub job: WorkerPromptCasesYieldJob,
    pub params: Value,
    #[serde(
        default,
        deserialize_with = "stated",
        skip_serializing_if = "Option::is_none"
    )]
    pub repair: Option<WorkerPromptCasesRepair>,
    pub piece: String,
    pub prompt: String,
    pub requests: Vec<WorkerPromptCasesRequestsItem>,
}

#[derive(Debug, Clone, PartialEq, serde::Serialize)]
#[serde(untagged)]
pub enum WorkerPromptCasesCasesItem {
    Mark(WorkerPromptCasesMark),
    Yield(WorkerPromptCasesYield),
}

impl WorkerPromptCasesCasesItem {
    /// What each of its members admits, in the order of its variants.
    pub const MEMBERS: &'static [&'static [Signature]] = &[
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why", "name", "job", "params", "asks", "piece", "prompt", "requests",
            ],
            allowed: Some(&[
                "why", "name", "job", "params", "schema", "asks", "about", "piece", "prompt",
                "requests",
            ]),
            fixed: &[("job", &[Literal::Text("mark")])],
            values: None,
        }],
        &[Signature {
            kind: Kind::Object,
            required: &[
                "why", "name", "job", "params", "piece", "prompt", "requests",
            ],
            allowed: Some(&[
                "why", "name", "job", "params", "repair", "piece", "prompt", "requests",
            ]),
            fixed: &[("job", &[Literal::Text("yield")])],
            values: None,
        }],
    ];
}

union!(WorkerPromptCasesCasesItem, Mark, Yield);

#[derive(Debug, Clone, PartialEq, serde::Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub struct WorkerPromptCases {
    #[serde(rename = "$comment")]
    pub _comment: String,
    pub cases: Vec<WorkerPromptCasesCasesItem>,
}

/// `specs/src/worker/prompt-cases.json`, read as `WorkerPromptCases`.
pub fn worker_prompt_cases(root: &Path) -> Result<WorkerPromptCases, Error> {
    read(root, "specs/src/worker/prompt-cases.json")
}

/// The OpenAPI document `specs/src/openapi.json`, as JSON.
pub fn openapi(root: &Path) -> Result<Value, Error> {
    read(root, "specs/src/openapi.json")
}

/// The OpenAPI document `specs/src/archivist/openapi.json`, as JSON.
pub fn archivist_openapi(root: &Path) -> Result<Value, Error> {
    read(root, "specs/src/archivist/openapi.json")
}

/// Every schema: its `$id`, and its file.
const SCHEMAS: &[(&str, &str)] = &[
    (
        "https://xynolog.org/protocol/CaseTable.json",
        "specs/src/CaseTable.json",
    ),
    (
        "https://xynolog.org/protocol/HttpStatus.json",
        "specs/src/HttpStatus.json",
    ),
    (
        "https://xynolog.org/protocol/JsonSchema.json",
        "specs/src/JsonSchema.json",
    ),
    (
        "https://xynolog.org/protocol/LeanAxioms.json",
        "specs/src/LeanAxioms.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsBuilderCases.json",
        "specs/src/annotations/AnnotationsBuilderCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsIdCases.json",
        "specs/src/annotations/AnnotationsIdCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsMediaFragmentCases.json",
        "specs/src/annotations/AnnotationsMediaFragmentCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsPdfFragmentCases.json",
        "specs/src/annotations/AnnotationsPdfFragmentCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsPdfLocateCases.json",
        "specs/src/annotations/AnnotationsPdfLocateCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsReaderCases.json",
        "specs/src/annotations/AnnotationsReaderCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsReconcileCases.json",
        "specs/src/annotations/AnnotationsReconcileCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsRegionCases.json",
        "specs/src/annotations/AnnotationsRegionCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsSvgSizeCases.json",
        "specs/src/annotations/AnnotationsSvgSizeCases.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsTextUnderCases.json",
        "specs/src/annotations/AnnotationsTextUnderCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistAcceptCases.json",
        "specs/src/archivist/ArchivistAcceptCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistAskCases.json",
        "specs/src/archivist/ArchivistAskCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistConfig.json",
        "specs/src/archivist/ArchivistConfig.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistConversationFileCases.json",
        "specs/src/archivist/ArchivistConversationFileCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistDefaultEntityTypes.json",
        "specs/src/archivist/ArchivistDefaultEntityTypes.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistDerived.json",
        "specs/src/archivist/ArchivistDerived.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistEventRuleCases.json",
        "specs/src/archivist/ArchivistEventRuleCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistEventsResponse.json",
        "specs/src/archivist/ArchivistEventsResponse.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistExampleCases.json",
        "specs/src/archivist/ArchivistExampleCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistHealth.json",
        "specs/src/archivist/ArchivistHealth.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistLayout.json",
        "specs/src/archivist/ArchivistLayout.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistLeanAskCases.json",
        "specs/src/archivist/ArchivistLeanAskCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistLeanEventRuleCases.json",
        "specs/src/archivist/ArchivistLeanEventRuleCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistMessages.json",
        "specs/src/archivist/ArchivistMessages.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistShardCases.json",
        "specs/src/archivist/ArchivistShardCases.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistStream.json",
        "specs/src/archivist/ArchivistStream.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistStreamName.json",
        "specs/src/archivist/ArchivistStreamName.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistStreamsResponse.json",
        "specs/src/archivist/ArchivistStreamsResponse.json",
    ),
    (
        "https://xynolog.org/protocol/DerivedFile.json",
        "specs/src/archivist/DerivedFile.json",
    ),
    (
        "https://xynolog.org/protocol/KnowledgeBaseFile.json",
        "specs/src/archivist/KnowledgeBaseFile.json",
    ),
    (
        "https://xynolog.org/protocol/PathHole.json",
        "specs/src/archivist/PathHole.json",
    ),
    (
        "https://xynolog.org/protocol/BusAnswerCases.json",
        "specs/src/bus/BusAnswerCases.json",
    ),
    (
        "https://xynolog.org/protocol/BusEventIdCases.json",
        "specs/src/bus/BusEventIdCases.json",
    ),
    (
        "https://xynolog.org/protocol/BusFrameCases.json",
        "specs/src/bus/BusFrameCases.json",
    ),
    (
        "https://xynolog.org/protocol/BusLogCases.json",
        "specs/src/bus/BusLogCases.json",
    ),
    (
        "https://xynolog.org/protocol/BusRegistry.json",
        "specs/src/bus/BusRegistry.json",
    ),
    (
        "https://xynolog.org/protocol/BusReplyBounds.json",
        "specs/src/bus/BusReplyBounds.json",
    ),
    (
        "https://xynolog.org/protocol/ClientClockCases.json",
        "specs/src/client/ClientClockCases.json",
    ),
    (
        "https://xynolog.org/protocol/ClientConnectionStates.json",
        "specs/src/client/ClientConnectionStates.json",
    ),
    (
        "https://xynolog.org/protocol/ClientFaultWords.json",
        "specs/src/client/ClientFaultWords.json",
    ),
    (
        "https://xynolog.org/protocol/ClientOptionDefaults.json",
        "specs/src/client/ClientOptionDefaults.json",
    ),
    (
        "https://xynolog.org/protocol/ClientRefresh.json",
        "specs/src/client/ClientRefresh.json",
    ),
    (
        "https://xynolog.org/protocol/ClientRegistry.json",
        "specs/src/client/ClientRegistry.json",
    ),
    (
        "https://xynolog.org/protocol/ClientShapeCases.json",
        "specs/src/client/ClientShapeCases.json",
    ),
    (
        "https://xynolog.org/protocol/ClientStateUnits.json",
        "specs/src/client/ClientStateUnits.json",
    ),
    (
        "https://xynolog.org/protocol/ClientSurface.json",
        "specs/src/client/ClientSurface.json",
    ),
    (
        "https://xynolog.org/protocol/ClientTesting.json",
        "specs/src/client/ClientTesting.json",
    ),
    (
        "https://xynolog.org/protocol/ClientTiming.json",
        "specs/src/client/ClientTiming.json",
    ),
    (
        "https://xynolog.org/protocol/Expected.json",
        "specs/src/client/Expected.json",
    ),
    (
        "https://xynolog.org/protocol/KbReadKind.json",
        "specs/src/client/KbReadKind.json",
    ),
    (
        "https://xynolog.org/protocol/RetryBudget.json",
        "specs/src/client/RetryBudget.json",
    ),
    (
        "https://xynolog.org/protocol/TabVerdict.json",
        "specs/src/client/TabVerdict.json",
    ),
    (
        "https://xynolog.org/protocol/AccessToken.json",
        "specs/src/client/types/AccessToken.json",
    ),
    (
        "https://xynolog.org/protocol/AnchorMethod.json",
        "specs/src/client/types/AnchorMethod.json",
    ),
    (
        "https://xynolog.org/protocol/BeginAuthorizationOptions.json",
        "specs/src/client/types/BeginAuthorizationOptions.json",
    ),
    (
        "https://xynolog.org/protocol/ByteSource.json",
        "specs/src/client/types/ByteSource.json",
    ),
    (
        "https://xynolog.org/protocol/ByteStream.json",
        "specs/src/client/types/ByteStream.json",
    ),
    (
        "https://xynolog.org/protocol/CacheState.json",
        "specs/src/client/types/CacheState.json",
    ),
    (
        "https://xynolog.org/protocol/CacheStatus.json",
        "specs/src/client/types/CacheStatus.json",
    ),
    (
        "https://xynolog.org/protocol/ChannelName.json",
        "specs/src/client/types/ChannelName.json",
    ),
    (
        "https://xynolog.org/protocol/ClaimOptions.json",
        "specs/src/client/types/ClaimOptions.json",
    ),
    (
        "https://xynolog.org/protocol/ClaimRefusal.json",
        "specs/src/client/types/ClaimRefusal.json",
    ),
    (
        "https://xynolog.org/protocol/ConnectionState.json",
        "specs/src/client/types/ConnectionState.json",
    ),
    (
        "https://xynolog.org/protocol/CreateFromTokenOptions.json",
        "specs/src/client/types/CreateFromTokenOptions.json",
    ),
    (
        "https://xynolog.org/protocol/DelegationFailureCode.json",
        "specs/src/client/types/DelegationFailureCode.json",
    ),
    (
        "https://xynolog.org/protocol/Delivered.json",
        "specs/src/client/types/Delivered.json",
    ),
    (
        "https://xynolog.org/protocol/DeviceCode.json",
        "specs/src/client/types/DeviceCode.json",
    ),
    (
        "https://xynolog.org/protocol/EngineWithLimits.json",
        "specs/src/client/types/EngineWithLimits.json",
    ),
    (
        "https://xynolog.org/protocol/EnginesWithLimits.json",
        "specs/src/client/types/EnginesWithLimits.json",
    ),
    (
        "https://xynolog.org/protocol/Envelope.json",
        "specs/src/client/types/Envelope.json",
    ),
    (
        "https://xynolog.org/protocol/Fault.json",
        "specs/src/client/types/Fault.json",
    ),
    (
        "https://xynolog.org/protocol/FrameRefusal.json",
        "specs/src/client/types/FrameRefusal.json",
    ),
    (
        "https://xynolog.org/protocol/FrameRefusalReason.json",
        "specs/src/client/types/FrameRefusalReason.json",
    ),
    (
        "https://xynolog.org/protocol/GatherResourceOptions.json",
        "specs/src/client/types/GatherResourceOptions.json",
    ),
    (
        "https://xynolog.org/protocol/HeldJobRecord.json",
        "specs/src/client/types/HeldJobRecord.json",
    ),
    (
        "https://xynolog.org/protocol/HeldJobStall.json",
        "specs/src/client/types/HeldJobStall.json",
    ),
    (
        "https://xynolog.org/protocol/IssuedTokens.json",
        "specs/src/client/types/IssuedTokens.json",
    ),
    (
        "https://xynolog.org/protocol/JobCheckpoint.json",
        "specs/src/client/types/JobCheckpoint.json",
    ),
    (
        "https://xynolog.org/protocol/JobFailure.json",
        "specs/src/client/types/JobFailure.json",
    ),
    (
        "https://xynolog.org/protocol/JobReached.json",
        "specs/src/client/types/JobReached.json",
    ),
    (
        "https://xynolog.org/protocol/JobsState.json",
        "specs/src/client/types/JobsState.json",
    ),
    (
        "https://xynolog.org/protocol/KbIdentityConflict.json",
        "specs/src/client/types/KbIdentityConflict.json",
    ),
    (
        "https://xynolog.org/protocol/MarkAnnotationRequest.json",
        "specs/src/client/types/MarkAnnotationRequest.json",
    ),
    (
        "https://xynolog.org/protocol/MatchQuality.json",
        "specs/src/client/types/MatchQuality.json",
    ),
    (
        "https://xynolog.org/protocol/MatchSearchOptions.json",
        "specs/src/client/types/MatchSearchOptions.json",
    ),
    (
        "https://xynolog.org/protocol/MediaUrl.json",
        "specs/src/client/types/MediaUrl.json",
    ),
    (
        "https://xynolog.org/protocol/OperationName.json",
        "specs/src/client/types/OperationName.json",
    ),
    (
        "https://xynolog.org/protocol/PdfCoordinate.json",
        "specs/src/client/types/PdfCoordinate.json",
    ),
    (
        "https://xynolog.org/protocol/PendingAnnotation.json",
        "specs/src/client/types/PendingAnnotation.json",
    ),
    (
        "https://xynolog.org/protocol/PermissionDenied.json",
        "specs/src/client/types/PermissionDenied.json",
    ),
    (
        "https://xynolog.org/protocol/PutAnchoredTextRequest.json",
        "specs/src/client/types/PutAnchoredTextRequest.json",
    ),
    (
        "https://xynolog.org/protocol/PutBinaryRequest.json",
        "specs/src/client/types/PutBinaryRequest.json",
    ),
    (
        "https://xynolog.org/protocol/PutGivenTextRequest.json",
        "specs/src/client/types/PutGivenTextRequest.json",
    ),
    (
        "https://xynolog.org/protocol/PutMessageRequest.json",
        "specs/src/client/types/PutMessageRequest.json",
    ),
    (
        "https://xynolog.org/protocol/PutRepresentationRequest.json",
        "specs/src/client/types/PutRepresentationRequest.json",
    ),
    (
        "https://xynolog.org/protocol/QuotedText.json",
        "specs/src/client/types/QuotedText.json",
    ),
    (
        "https://xynolog.org/protocol/ReconciledSpan.json",
        "specs/src/client/types/ReconciledSpan.json",
    ),
    (
        "https://xynolog.org/protocol/ReferencedByFilters.json",
        "specs/src/client/types/ReferencedByFilters.json",
    ),
    (
        "https://xynolog.org/protocol/RequestFailureCode.json",
        "specs/src/client/types/RequestFailureCode.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceRepresentation.json",
        "specs/src/client/types/ResourceRepresentation.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceRepresentationStream.json",
        "specs/src/client/types/ResourceRepresentationStream.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceSearchFilters.json",
        "specs/src/client/types/ResourceSearchFilters.json",
    ),
    (
        "https://xynolog.org/protocol/ScopedChannelName.json",
        "specs/src/client/types/ScopedChannelName.json",
    ),
    (
        "https://xynolog.org/protocol/SearchState.json",
        "specs/src/client/types/SearchState.json",
    ),
    (
        "https://xynolog.org/protocol/SessionEnded.json",
        "specs/src/client/types/SessionEnded.json",
    ),
    (
        "https://xynolog.org/protocol/TextSpan.json",
        "specs/src/client/types/TextSpan.json",
    ),
    (
        "https://xynolog.org/protocol/TraceCarrier.json",
        "specs/src/client/types/TraceCarrier.json",
    ),
    (
        "https://xynolog.org/protocol/UnscopedChannelName.json",
        "specs/src/client/types/UnscopedChannelName.json",
    ),
    (
        "https://xynolog.org/protocol/UploadProgress.json",
        "specs/src/client/types/UploadProgress.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerVitals.json",
        "specs/src/client/types/WorkerVitals.json",
    ),
    (
        "https://xynolog.org/protocol/AddRepresentationResponse.json",
        "specs/src/components/schemas/AddRepresentationResponse.json",
    ),
    (
        "https://xynolog.org/protocol/AddedRepresentationRole.json",
        "specs/src/components/schemas/AddedRepresentationRole.json",
    ),
    (
        "https://xynolog.org/protocol/Agent.json",
        "specs/src/components/schemas/Agent.json",
    ),
    (
        "https://xynolog.org/protocol/AgentPerson.json",
        "specs/src/components/schemas/AgentPerson.json",
    ),
    (
        "https://xynolog.org/protocol/AgentSoftware.json",
        "specs/src/components/schemas/AgentSoftware.json",
    ),
    (
        "https://xynolog.org/protocol/AnchorRect.json",
        "specs/src/components/schemas/AnchorRect.json",
    ),
    (
        "https://xynolog.org/protocol/AnchoredText.json",
        "specs/src/components/schemas/AnchoredText.json",
    ),
    (
        "https://xynolog.org/protocol/AnchoredTextAbsent.json",
        "specs/src/components/schemas/AnchoredTextAbsent.json",
    ),
    (
        "https://xynolog.org/protocol/AnchoredTextAnswer.json",
        "specs/src/components/schemas/AnchoredTextAnswer.json",
    ),
    (
        "https://xynolog.org/protocol/AnchoredTextFields.json",
        "specs/src/components/schemas/AnchoredTextFields.json",
    ),
    (
        "https://xynolog.org/protocol/AnchoredTextJobDone.json",
        "specs/src/components/schemas/AnchoredTextJobDone.json",
    ),
    (
        "https://xynolog.org/protocol/AnchoredTextJobParams.json",
        "specs/src/components/schemas/AnchoredTextJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/AnchoredTextMade.json",
        "specs/src/components/schemas/AnchoredTextMade.json",
    ),
    (
        "https://xynolog.org/protocol/AnchoredTextUpload.json",
        "specs/src/components/schemas/AnchoredTextUpload.json",
    ),
    (
        "https://xynolog.org/protocol/Annotation.json",
        "specs/src/components/schemas/Annotation.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationAddedPayload.json",
        "specs/src/components/schemas/AnnotationAddedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationBodies.json",
        "specs/src/components/schemas/AnnotationBodies.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationBody.json",
        "specs/src/components/schemas/AnnotationBody.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationBodyUpdatedPayload.json",
        "specs/src/components/schemas/AnnotationBodyUpdatedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationId.json",
        "specs/src/components/schemas/AnnotationId.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationReference.json",
        "specs/src/components/schemas/AnnotationReference.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationRemovedPayload.json",
        "specs/src/components/schemas/AnnotationRemovedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationSelector.json",
        "specs/src/components/schemas/AnnotationSelector.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationTarget.json",
        "specs/src/components/schemas/AnnotationTarget.json",
    ),
    (
        "https://xynolog.org/protocol/AnnotationsMade.json",
        "specs/src/components/schemas/AnnotationsMade.json",
    ),
    (
        "https://xynolog.org/protocol/ArchivistEngines.json",
        "specs/src/components/schemas/ArchivistEngines.json",
    ),
    (
        "https://xynolog.org/protocol/AssessingJobParams.json",
        "specs/src/components/schemas/AssessingJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/AssignedJobAppend.json",
        "specs/src/components/schemas/AssignedJobAppend.json",
    ),
    (
        "https://xynolog.org/protocol/AttributedEvent.json",
        "specs/src/components/schemas/AttributedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BeckonFocusEvent.json",
        "specs/src/components/schemas/BeckonFocusEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BeckonHoverEvent.json",
        "specs/src/components/schemas/BeckonHoverEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BeckonSparkleEvent.json",
        "specs/src/components/schemas/BeckonSparkleEvent.json",
    ),
    (
        "https://xynolog.org/protocol/Binary.json",
        "specs/src/components/schemas/Binary.json",
    ),
    (
        "https://xynolog.org/protocol/BindBodyOperation.json",
        "specs/src/components/schemas/BindBodyOperation.json",
    ),
    (
        "https://xynolog.org/protocol/BindBodyUpdated.json",
        "specs/src/components/schemas/BindBodyUpdated.json",
    ),
    (
        "https://xynolog.org/protocol/BindInitiateCommand.json",
        "specs/src/components/schemas/BindInitiateCommand.json",
    ),
    (
        "https://xynolog.org/protocol/BindUpdateBodyCommand.json",
        "specs/src/components/schemas/BindUpdateBodyCommand.json",
    ),
    (
        "https://xynolog.org/protocol/BodyOperation.json",
        "specs/src/components/schemas/BodyOperation.json",
    ),
    (
        "https://xynolog.org/protocol/BodyOperationAdd.json",
        "specs/src/components/schemas/BodyOperationAdd.json",
    ),
    (
        "https://xynolog.org/protocol/BodyOperationRemove.json",
        "specs/src/components/schemas/BodyOperationRemove.json",
    ),
    (
        "https://xynolog.org/protocol/BodyOperationReplace.json",
        "specs/src/components/schemas/BodyOperationReplace.json",
    ),
    (
        "https://xynolog.org/protocol/BodyPurpose.json",
        "specs/src/components/schemas/BodyPurpose.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseAnnotationHistoryRequest.json",
        "specs/src/components/schemas/BrowseAnnotationHistoryRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseAnnotationHistoryResult.json",
        "specs/src/components/schemas/BrowseAnnotationHistoryResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseAnnotationRequest.json",
        "specs/src/components/schemas/BrowseAnnotationRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseAnnotationResult.json",
        "specs/src/components/schemas/BrowseAnnotationResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseClickEvent.json",
        "specs/src/components/schemas/BrowseClickEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseConversationsRequest.json",
        "specs/src/components/schemas/BrowseConversationsRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseConversationsResult.json",
        "specs/src/components/schemas/BrowseConversationsResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseDirectoryFailed.json",
        "specs/src/components/schemas/BrowseDirectoryFailed.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseDirectoryRequest.json",
        "specs/src/components/schemas/BrowseDirectoryRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseDirectoryResult.json",
        "specs/src/components/schemas/BrowseDirectoryResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseDirectoryResultResponse.json",
        "specs/src/components/schemas/BrowseDirectoryResultResponse.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseEnginesRequest.json",
        "specs/src/components/schemas/BrowseEnginesRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseEnginesResult.json",
        "specs/src/components/schemas/BrowseEnginesResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseEntityTypeClickedEvent.json",
        "specs/src/components/schemas/BrowseEntityTypeClickedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseEntityTypesRequest.json",
        "specs/src/components/schemas/BrowseEntityTypesRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseEntityTypesResult.json",
        "specs/src/components/schemas/BrowseEntityTypesResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseEventsRequest.json",
        "specs/src/components/schemas/BrowseEventsRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseEventsResult.json",
        "specs/src/components/schemas/BrowseEventsResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseExternalNavigateEvent.json",
        "specs/src/components/schemas/BrowseExternalNavigateEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseKbRequest.json",
        "specs/src/components/schemas/BrowseKbRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseKbResult.json",
        "specs/src/components/schemas/BrowseKbResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseLinkClickedEvent.json",
        "specs/src/components/schemas/BrowseLinkClickedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowsePanelOpenEvent.json",
        "specs/src/components/schemas/BrowsePanelOpenEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowsePanelToggleEvent.json",
        "specs/src/components/schemas/BrowsePanelToggleEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseProfilesRequest.json",
        "specs/src/components/schemas/BrowseProfilesRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseProfilesResult.json",
        "specs/src/components/schemas/BrowseProfilesResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseResourceCloseEvent.json",
        "specs/src/components/schemas/BrowseResourceCloseEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseResourceOpenEvent.json",
        "specs/src/components/schemas/BrowseResourceOpenEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseResourceReorderEvent.json",
        "specs/src/components/schemas/BrowseResourceReorderEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseResourceRequest.json",
        "specs/src/components/schemas/BrowseResourceRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseResourceResult.json",
        "specs/src/components/schemas/BrowseResourceResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseResourceViewedEvent.json",
        "specs/src/components/schemas/BrowseResourceViewedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseResourcesRequest.json",
        "specs/src/components/schemas/BrowseResourcesRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseResourcesResult.json",
        "specs/src/components/schemas/BrowseResourcesResult.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseRouterPushEvent.json",
        "specs/src/components/schemas/BrowseRouterPushEvent.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseTagSchemasRequest.json",
        "specs/src/components/schemas/BrowseTagSchemasRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BrowseTagSchemasResult.json",
        "specs/src/components/schemas/BrowseTagSchemasResult.json",
    ),
    (
        "https://xynolog.org/protocol/BusEmitAccepted.json",
        "specs/src/components/schemas/BusEmitAccepted.json",
    ),
    (
        "https://xynolog.org/protocol/BusEmitRequest.json",
        "specs/src/components/schemas/BusEmitRequest.json",
    ),
    (
        "https://xynolog.org/protocol/BusEventMessage.json",
        "specs/src/components/schemas/BusEventMessage.json",
    ),
    (
        "https://xynolog.org/protocol/BusFrame.json",
        "specs/src/components/schemas/BusFrame.json",
    ),
    (
        "https://xynolog.org/protocol/BusPingMessage.json",
        "specs/src/components/schemas/BusPingMessage.json",
    ),
    (
        "https://xynolog.org/protocol/BusResumeGap.json",
        "specs/src/components/schemas/BusResumeGap.json",
    ),
    (
        "https://xynolog.org/protocol/BusStreamMessage.json",
        "specs/src/components/schemas/BusStreamMessage.json",
    ),
    (
        "https://xynolog.org/protocol/BusSubscribeRequest.json",
        "specs/src/components/schemas/BusSubscribeRequest.json",
    ),
    (
        "https://xynolog.org/protocol/CallId.json",
        "specs/src/components/schemas/CallId.json",
    ),
    (
        "https://xynolog.org/protocol/CancelAcceptedJobAppend.json",
        "specs/src/components/schemas/CancelAcceptedJobAppend.json",
    ),
    (
        "https://xynolog.org/protocol/CancelledJobAppend.json",
        "specs/src/components/schemas/CancelledJobAppend.json",
    ),
    (
        "https://xynolog.org/protocol/CloneResourceWithTokenResponse.json",
        "specs/src/components/schemas/CloneResourceWithTokenResponse.json",
    ),
    (
        "https://xynolog.org/protocol/CommandError.json",
        "specs/src/components/schemas/CommandError.json",
    ),
    (
        "https://xynolog.org/protocol/CommentingJobParams.json",
        "specs/src/components/schemas/CommentingJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/CompletedJobAppend.json",
        "specs/src/components/schemas/CompletedJobAppend.json",
    ),
    (
        "https://xynolog.org/protocol/CompletedJobSettleCommand.json",
        "specs/src/components/schemas/CompletedJobSettleCommand.json",
    ),
    (
        "https://xynolog.org/protocol/ContentFormat.json",
        "specs/src/components/schemas/ContentFormat.json",
    ),
    (
        "https://xynolog.org/protocol/ContextualSummaryResponse.json",
        "specs/src/components/schemas/ContextualSummaryResponse.json",
    ),
    (
        "https://xynolog.org/protocol/Conversation.json",
        "specs/src/components/schemas/Conversation.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationCallToolsCommand.json",
        "specs/src/components/schemas/ConversationCallToolsCommand.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationEndRunCommand.json",
        "specs/src/components/schemas/ConversationEndRunCommand.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationId.json",
        "specs/src/components/schemas/ConversationId.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationNamedPayload.json",
        "specs/src/components/schemas/ConversationNamedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationReference.json",
        "specs/src/components/schemas/ConversationReference.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationReturnToolCommand.json",
        "specs/src/components/schemas/ConversationReturnToolCommand.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationRun.json",
        "specs/src/components/schemas/ConversationRun.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationRunDetail.json",
        "specs/src/components/schemas/ConversationRunDetail.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationRunState.json",
        "specs/src/components/schemas/ConversationRunState.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationStartRunCommand.json",
        "specs/src/components/schemas/ConversationStartRunCommand.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationSummary.json",
        "specs/src/components/schemas/ConversationSummary.json",
    ),
    (
        "https://xynolog.org/protocol/ConversationTurn.json",
        "specs/src/components/schemas/ConversationTurn.json",
    ),
    (
        "https://xynolog.org/protocol/CreateAnnotationRequest.json",
        "specs/src/components/schemas/CreateAnnotationRequest.json",
    ),
    (
        "https://xynolog.org/protocol/CreateResourceResponse.json",
        "specs/src/components/schemas/CreateResourceResponse.json",
    ),
    (
        "https://xynolog.org/protocol/CursorsPath.json",
        "specs/src/components/schemas/CursorsPath.json",
    ),
    (
        "https://xynolog.org/protocol/DerivedTextMediaType.json",
        "specs/src/components/schemas/DerivedTextMediaType.json",
    ),
    (
        "https://xynolog.org/protocol/DirEntry.json",
        "specs/src/components/schemas/DirEntry.json",
    ),
    (
        "https://xynolog.org/protocol/DirectoryEntry.json",
        "specs/src/components/schemas/DirectoryEntry.json",
    ),
    (
        "https://xynolog.org/protocol/Engine.json",
        "specs/src/components/schemas/Engine.json",
    ),
    (
        "https://xynolog.org/protocol/EngineEntry.json",
        "specs/src/components/schemas/EngineEntry.json",
    ),
    (
        "https://xynolog.org/protocol/EngineLimits.json",
        "specs/src/components/schemas/EngineLimits.json",
    ),
    (
        "https://xynolog.org/protocol/EnrichedResourceEvent.json",
        "specs/src/components/schemas/EnrichedResourceEvent.json",
    ),
    (
        "https://xynolog.org/protocol/EntityTagChangedPayload.json",
        "specs/src/components/schemas/EntityTagChangedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/EntityTypeAddedPayload.json",
        "specs/src/components/schemas/EntityTypeAddedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/EntityTypesProjection.json",
        "specs/src/components/schemas/EntityTypesProjection.json",
    ),
    (
        "https://xynolog.org/protocol/EphemeralEventId.json",
        "specs/src/components/schemas/EphemeralEventId.json",
    ),
    (
        "https://xynolog.org/protocol/ErrorResponse.json",
        "specs/src/components/schemas/ErrorResponse.json",
    ),
    (
        "https://xynolog.org/protocol/EventMetadata.json",
        "specs/src/components/schemas/EventMetadata.json",
    ),
    (
        "https://xynolog.org/protocol/ExtractedText.json",
        "specs/src/components/schemas/ExtractedText.json",
    ),
    (
        "https://xynolog.org/protocol/ExtractionDeclined.json",
        "specs/src/components/schemas/ExtractionDeclined.json",
    ),
    (
        "https://xynolog.org/protocol/ExtractionDeclinedReason.json",
        "specs/src/components/schemas/ExtractionDeclinedReason.json",
    ),
    (
        "https://xynolog.org/protocol/ExtractionMethod.json",
        "specs/src/components/schemas/ExtractionMethod.json",
    ),
    (
        "https://xynolog.org/protocol/ExtractionOutcome.json",
        "specs/src/components/schemas/ExtractionOutcome.json",
    ),
    (
        "https://xynolog.org/protocol/FailedJobAppend.json",
        "specs/src/components/schemas/FailedJobAppend.json",
    ),
    (
        "https://xynolog.org/protocol/FailedJobSettleCommand.json",
        "specs/src/components/schemas/FailedJobSettleCommand.json",
    ),
    (
        "https://xynolog.org/protocol/FailureClass.json",
        "specs/src/components/schemas/FailureClass.json",
    ),
    (
        "https://xynolog.org/protocol/FileEntry.json",
        "specs/src/components/schemas/FileEntry.json",
    ),
    (
        "https://xynolog.org/protocol/FragmentSelector.json",
        "specs/src/components/schemas/FragmentSelector.json",
    ),
    (
        "https://xynolog.org/protocol/FrameAddEntityTypeCommand.json",
        "specs/src/components/schemas/FrameAddEntityTypeCommand.json",
    ),
    (
        "https://xynolog.org/protocol/FrameAddOk.json",
        "specs/src/components/schemas/FrameAddOk.json",
    ),
    (
        "https://xynolog.org/protocol/FrameAddOkResponse.json",
        "specs/src/components/schemas/FrameAddOkResponse.json",
    ),
    (
        "https://xynolog.org/protocol/FrameAddTagSchemaCommand.json",
        "specs/src/components/schemas/FrameAddTagSchemaCommand.json",
    ),
    (
        "https://xynolog.org/protocol/GatherAnnotationComplete.json",
        "specs/src/components/schemas/GatherAnnotationComplete.json",
    ),
    (
        "https://xynolog.org/protocol/GatherAnnotationOptions.json",
        "specs/src/components/schemas/GatherAnnotationOptions.json",
    ),
    (
        "https://xynolog.org/protocol/GatherAnnotationRequest.json",
        "specs/src/components/schemas/GatherAnnotationRequest.json",
    ),
    (
        "https://xynolog.org/protocol/GatherFailed.json",
        "specs/src/components/schemas/GatherFailed.json",
    ),
    (
        "https://xynolog.org/protocol/GatherReferencedByRequest.json",
        "specs/src/components/schemas/GatherReferencedByRequest.json",
    ),
    (
        "https://xynolog.org/protocol/GatherReferencedByResult.json",
        "specs/src/components/schemas/GatherReferencedByResult.json",
    ),
    (
        "https://xynolog.org/protocol/GatherResourceComplete.json",
        "specs/src/components/schemas/GatherResourceComplete.json",
    ),
    (
        "https://xynolog.org/protocol/GatherResourceFailed.json",
        "specs/src/components/schemas/GatherResourceFailed.json",
    ),
    (
        "https://xynolog.org/protocol/GatherResourceRequest.json",
        "specs/src/components/schemas/GatherResourceRequest.json",
    ),
    (
        "https://xynolog.org/protocol/GatherResourceRequestOptions.json",
        "specs/src/components/schemas/GatherResourceRequestOptions.json",
    ),
    (
        "https://xynolog.org/protocol/GatherSummaryRequest.json",
        "specs/src/components/schemas/GatherSummaryRequest.json",
    ),
    (
        "https://xynolog.org/protocol/GatheredContext.json",
        "specs/src/components/schemas/GatheredContext.json",
    ),
    (
        "https://xynolog.org/protocol/GenerationJobParams.json",
        "specs/src/components/schemas/GenerationJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/GenerationJobRequest.json",
        "specs/src/components/schemas/GenerationJobRequest.json",
    ),
    (
        "https://xynolog.org/protocol/GetAnnotationHistoryResponse.json",
        "specs/src/components/schemas/GetAnnotationHistoryResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GetAnnotationResponse.json",
        "specs/src/components/schemas/GetAnnotationResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GetAnnotationsResponse.json",
        "specs/src/components/schemas/GetAnnotationsResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GetEntityTypesResponse.json",
        "specs/src/components/schemas/GetEntityTypesResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GetEventsResponse.json",
        "specs/src/components/schemas/GetEventsResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GetReferencedByResponse.json",
        "specs/src/components/schemas/GetReferencedByResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GetResourceByTokenResponse.json",
        "specs/src/components/schemas/GetResourceByTokenResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GetResourceResponse.json",
        "specs/src/components/schemas/GetResourceResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GetTagSchemasResponse.json",
        "specs/src/components/schemas/GetTagSchemasResponse.json",
    ),
    (
        "https://xynolog.org/protocol/GivenTextKind.json",
        "specs/src/components/schemas/GivenTextKind.json",
    ),
    (
        "https://xynolog.org/protocol/GivenTextUpload.json",
        "specs/src/components/schemas/GivenTextUpload.json",
    ),
    (
        "https://xynolog.org/protocol/GraphAnnotationNode.json",
        "specs/src/components/schemas/GraphAnnotationNode.json",
    ),
    (
        "https://xynolog.org/protocol/GraphCiter.json",
        "specs/src/components/schemas/GraphCiter.json",
    ),
    (
        "https://xynolog.org/protocol/GraphConnection.json",
        "specs/src/components/schemas/GraphConnection.json",
    ),
    (
        "https://xynolog.org/protocol/GraphResourceNode.json",
        "specs/src/components/schemas/GraphResourceNode.json",
    ),
    (
        "https://xynolog.org/protocol/HealthResponse.json",
        "specs/src/components/schemas/HealthResponse.json",
    ),
    (
        "https://xynolog.org/protocol/HighlightingJobParams.json",
        "specs/src/components/schemas/HighlightingJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/HttpEndpoint.json",
        "specs/src/components/schemas/HttpEndpoint.json",
    ),
    (
        "https://xynolog.org/protocol/IncomingReference.json",
        "specs/src/components/schemas/IncomingReference.json",
    ),
    (
        "https://xynolog.org/protocol/InferenceLimits.json",
        "specs/src/components/schemas/InferenceLimits.json",
    ),
    (
        "https://xynolog.org/protocol/InferenceLimitsRequest.json",
        "specs/src/components/schemas/InferenceLimitsRequest.json",
    ),
    (
        "https://xynolog.org/protocol/InferenceLimitsResult.json",
        "specs/src/components/schemas/InferenceLimitsResult.json",
    ),
    (
        "https://xynolog.org/protocol/InferenceProvider.json",
        "specs/src/components/schemas/InferenceProvider.json",
    ),
    (
        "https://xynolog.org/protocol/Instrument.json",
        "specs/src/components/schemas/Instrument.json",
    ),
    (
        "https://xynolog.org/protocol/Job.json",
        "specs/src/components/schemas/Job.json",
    ),
    (
        "https://xynolog.org/protocol/JobAnnouncement.json",
        "specs/src/components/schemas/JobAnnouncement.json",
    ),
    (
        "https://xynolog.org/protocol/JobAppendCommand.json",
        "specs/src/components/schemas/JobAppendCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobAppendEvent.json",
        "specs/src/components/schemas/JobAppendEvent.json",
    ),
    (
        "https://xynolog.org/protocol/JobAppendOk.json",
        "specs/src/components/schemas/JobAppendOk.json",
    ),
    (
        "https://xynolog.org/protocol/JobAppendOkResponse.json",
        "specs/src/components/schemas/JobAppendOkResponse.json",
    ),
    (
        "https://xynolog.org/protocol/JobAskCommand.json",
        "specs/src/components/schemas/JobAskCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobAssignedPayload.json",
        "specs/src/components/schemas/JobAssignedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/JobAttempt.json",
        "specs/src/components/schemas/JobAttempt.json",
    ),
    (
        "https://xynolog.org/protocol/JobCancelAcceptedPayload.json",
        "specs/src/components/schemas/JobCancelAcceptedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/JobCancelRequest.json",
        "specs/src/components/schemas/JobCancelRequest.json",
    ),
    (
        "https://xynolog.org/protocol/JobCancelResult.json",
        "specs/src/components/schemas/JobCancelResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobCancelled.json",
        "specs/src/components/schemas/JobCancelled.json",
    ),
    (
        "https://xynolog.org/protocol/JobCancelledPayload.json",
        "specs/src/components/schemas/JobCancelledPayload.json",
    ),
    (
        "https://xynolog.org/protocol/JobCheckpointCommand.json",
        "specs/src/components/schemas/JobCheckpointCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobClaimCommand.json",
        "specs/src/components/schemas/JobClaimCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobClaimReply.json",
        "specs/src/components/schemas/JobClaimReply.json",
    ),
    (
        "https://xynolog.org/protocol/JobClaimedResult.json",
        "specs/src/components/schemas/JobClaimedResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobComplete.json",
        "specs/src/components/schemas/JobComplete.json",
    ),
    (
        "https://xynolog.org/protocol/JobCompletedPayload.json",
        "specs/src/components/schemas/JobCompletedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/JobCreateCommand.json",
        "specs/src/components/schemas/JobCreateCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobCreatedResult.json",
        "specs/src/components/schemas/JobCreatedResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobDeclined.json",
        "specs/src/components/schemas/JobDeclined.json",
    ),
    (
        "https://xynolog.org/protocol/JobDescription.json",
        "specs/src/components/schemas/JobDescription.json",
    ),
    (
        "https://xynolog.org/protocol/JobError.json",
        "specs/src/components/schemas/JobError.json",
    ),
    (
        "https://xynolog.org/protocol/JobFailed.json",
        "specs/src/components/schemas/JobFailed.json",
    ),
    (
        "https://xynolog.org/protocol/JobFailedPayload.json",
        "specs/src/components/schemas/JobFailedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/JobFilter.json",
        "specs/src/components/schemas/JobFilter.json",
    ),
    (
        "https://xynolog.org/protocol/JobHeld.json",
        "specs/src/components/schemas/JobHeld.json",
    ),
    (
        "https://xynolog.org/protocol/JobId.json",
        "specs/src/components/schemas/JobId.json",
    ),
    (
        "https://xynolog.org/protocol/JobLastAttempt.json",
        "specs/src/components/schemas/JobLastAttempt.json",
    ),
    (
        "https://xynolog.org/protocol/JobListRequest.json",
        "specs/src/components/schemas/JobListRequest.json",
    ),
    (
        "https://xynolog.org/protocol/JobListResponse.json",
        "specs/src/components/schemas/JobListResponse.json",
    ),
    (
        "https://xynolog.org/protocol/JobListResult.json",
        "specs/src/components/schemas/JobListResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobMade.json",
        "specs/src/components/schemas/JobMade.json",
    ),
    (
        "https://xynolog.org/protocol/JobMetadata.json",
        "specs/src/components/schemas/JobMetadata.json",
    ),
    (
        "https://xynolog.org/protocol/JobParams.json",
        "specs/src/components/schemas/JobParams.json",
    ),
    (
        "https://xynolog.org/protocol/JobPending.json",
        "specs/src/components/schemas/JobPending.json",
    ),
    (
        "https://xynolog.org/protocol/JobPosition.json",
        "specs/src/components/schemas/JobPosition.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgress.json",
        "specs/src/components/schemas/JobProgress.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressAnalyzing.json",
        "specs/src/components/schemas/JobProgressAnalyzing.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressAnalyzingTags.json",
        "specs/src/components/schemas/JobProgressAnalyzingTags.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressCompleteCreated.json",
        "specs/src/components/schemas/JobProgressCompleteCreated.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressCompleteGenerated.json",
        "specs/src/components/schemas/JobProgressCompleteGenerated.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressCreatingAnnotations.json",
        "specs/src/components/schemas/JobProgressCreatingAnnotations.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressCreatingResource.json",
        "specs/src/components/schemas/JobProgressCreatingResource.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressCreatingTagAnnotations.json",
        "specs/src/components/schemas/JobProgressCreatingTagAnnotations.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressDetectingEntities.json",
        "specs/src/components/schemas/JobProgressDetectingEntities.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressGeneratingResource.json",
        "specs/src/components/schemas/JobProgressGeneratingResource.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressLoading.json",
        "specs/src/components/schemas/JobProgressLoading.json",
    ),
    (
        "https://xynolog.org/protocol/JobProgressMessage.json",
        "specs/src/components/schemas/JobProgressMessage.json",
    ),
    (
        "https://xynolog.org/protocol/JobRecord.json",
        "specs/src/components/schemas/JobRecord.json",
    ),
    (
        "https://xynolog.org/protocol/JobRegisterWorkersCommand.json",
        "specs/src/components/schemas/JobRegisterWorkersCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobRegisterWorkersResult.json",
        "specs/src/components/schemas/JobRegisterWorkersResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobReleasedPayload.json",
        "specs/src/components/schemas/JobReleasedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/JobReply.json",
        "specs/src/components/schemas/JobReply.json",
    ),
    (
        "https://xynolog.org/protocol/JobReportProgressCommand.json",
        "specs/src/components/schemas/JobReportProgressCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobResult.json",
        "specs/src/components/schemas/JobResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobRule.json",
        "specs/src/components/schemas/JobRule.json",
    ),
    (
        "https://xynolog.org/protocol/JobRunning.json",
        "specs/src/components/schemas/JobRunning.json",
    ),
    (
        "https://xynolog.org/protocol/JobSettleCommand.json",
        "specs/src/components/schemas/JobSettleCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobSettleResult.json",
        "specs/src/components/schemas/JobSettleResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobStatusRequest.json",
        "specs/src/components/schemas/JobStatusRequest.json",
    ),
    (
        "https://xynolog.org/protocol/JobStatusResult.json",
        "specs/src/components/schemas/JobStatusResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobStopRequested.json",
        "specs/src/components/schemas/JobStopRequested.json",
    ),
    (
        "https://xynolog.org/protocol/JobStoredProgress.json",
        "specs/src/components/schemas/JobStoredProgress.json",
    ),
    (
        "https://xynolog.org/protocol/JobTakeCommand.json",
        "specs/src/components/schemas/JobTakeCommand.json",
    ),
    (
        "https://xynolog.org/protocol/JobTakeReply.json",
        "specs/src/components/schemas/JobTakeReply.json",
    ),
    (
        "https://xynolog.org/protocol/JobTakeResult.json",
        "specs/src/components/schemas/JobTakeResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobType.json",
        "specs/src/components/schemas/JobType.json",
    ),
    (
        "https://xynolog.org/protocol/JobWorker.json",
        "specs/src/components/schemas/JobWorker.json",
    ),
    (
        "https://xynolog.org/protocol/JobWorkerId.json",
        "specs/src/components/schemas/JobWorkerId.json",
    ),
    (
        "https://xynolog.org/protocol/JobWorkersOfAccount.json",
        "specs/src/components/schemas/JobWorkersOfAccount.json",
    ),
    (
        "https://xynolog.org/protocol/JobWorkersRecord.json",
        "specs/src/components/schemas/JobWorkersRecord.json",
    ),
    (
        "https://xynolog.org/protocol/JobWorkersRequest.json",
        "specs/src/components/schemas/JobWorkersRequest.json",
    ),
    (
        "https://xynolog.org/protocol/JobWorkersResult.json",
        "specs/src/components/schemas/JobWorkersResult.json",
    ),
    (
        "https://xynolog.org/protocol/JobYield.json",
        "specs/src/components/schemas/JobYield.json",
    ),
    (
        "https://xynolog.org/protocol/KbDescription.json",
        "specs/src/components/schemas/KbDescription.json",
    ),
    (
        "https://xynolog.org/protocol/KbDid.json",
        "specs/src/components/schemas/KbDid.json",
    ),
    (
        "https://xynolog.org/protocol/KbEndpoint.json",
        "specs/src/components/schemas/KbEndpoint.json",
    ),
    (
        "https://xynolog.org/protocol/KbIdentity.json",
        "specs/src/components/schemas/KbIdentity.json",
    ),
    (
        "https://xynolog.org/protocol/KbRead.json",
        "specs/src/components/schemas/KbRead.json",
    ),
    (
        "https://xynolog.org/protocol/KbTarget.json",
        "specs/src/components/schemas/KbTarget.json",
    ),
    (
        "https://xynolog.org/protocol/KnowledgeBase.json",
        "specs/src/components/schemas/KnowledgeBase.json",
    ),
    (
        "https://xynolog.org/protocol/KnowledgeGraph.json",
        "specs/src/components/schemas/KnowledgeGraph.json",
    ),
    (
        "https://xynolog.org/protocol/KnowledgeGraphViews.json",
        "specs/src/components/schemas/KnowledgeGraphViews.json",
    ),
    (
        "https://xynolog.org/protocol/LimitRefusal.json",
        "specs/src/components/schemas/LimitRefusal.json",
    ),
    (
        "https://xynolog.org/protocol/LinkingJobParams.json",
        "specs/src/components/schemas/LinkingJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/ListConversationsResponse.json",
        "specs/src/components/schemas/ListConversationsResponse.json",
    ),
    (
        "https://xynolog.org/protocol/ListResourcesResponse.json",
        "specs/src/components/schemas/ListResourcesResponse.json",
    ),
    (
        "https://xynolog.org/protocol/LocalEndpoint.json",
        "specs/src/components/schemas/LocalEndpoint.json",
    ),
    (
        "https://xynolog.org/protocol/LogFormat.json",
        "specs/src/components/schemas/LogFormat.json",
    ),
    (
        "https://xynolog.org/protocol/LogLevel.json",
        "specs/src/components/schemas/LogLevel.json",
    ),
    (
        "https://xynolog.org/protocol/MadeAs.json",
        "specs/src/components/schemas/MadeAs.json",
    ),
    (
        "https://xynolog.org/protocol/MarkArchiveCommand.json",
        "specs/src/components/schemas/MarkArchiveCommand.json",
    ),
    (
        "https://xynolog.org/protocol/MarkCommitCommand.json",
        "specs/src/components/schemas/MarkCommitCommand.json",
    ),
    (
        "https://xynolog.org/protocol/MarkCommitOk.json",
        "specs/src/components/schemas/MarkCommitOk.json",
    ),
    (
        "https://xynolog.org/protocol/MarkCreateOk.json",
        "specs/src/components/schemas/MarkCreateOk.json",
    ),
    (
        "https://xynolog.org/protocol/MarkCreateOkResponse.json",
        "specs/src/components/schemas/MarkCreateOkResponse.json",
    ),
    (
        "https://xynolog.org/protocol/MarkCreateRequest.json",
        "specs/src/components/schemas/MarkCreateRequest.json",
    ),
    (
        "https://xynolog.org/protocol/MarkDeleteCommand.json",
        "specs/src/components/schemas/MarkDeleteCommand.json",
    ),
    (
        "https://xynolog.org/protocol/MarkDeleteOk.json",
        "specs/src/components/schemas/MarkDeleteOk.json",
    ),
    (
        "https://xynolog.org/protocol/MarkJobDescription.json",
        "specs/src/components/schemas/MarkJobDescription.json",
    ),
    (
        "https://xynolog.org/protocol/MarkJobDone.json",
        "specs/src/components/schemas/MarkJobDone.json",
    ),
    (
        "https://xynolog.org/protocol/MarkJobFilter.json",
        "specs/src/components/schemas/MarkJobFilter.json",
    ),
    (
        "https://xynolog.org/protocol/MarkJobParams.json",
        "specs/src/components/schemas/MarkJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/MarkJobResult.json",
        "specs/src/components/schemas/MarkJobResult.json",
    ),
    (
        "https://xynolog.org/protocol/MarkNameConversationCommand.json",
        "specs/src/components/schemas/MarkNameConversationCommand.json",
    ),
    (
        "https://xynolog.org/protocol/MarkRequestedEvent.json",
        "specs/src/components/schemas/MarkRequestedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/MarkSubmitEvent.json",
        "specs/src/components/schemas/MarkSubmitEvent.json",
    ),
    (
        "https://xynolog.org/protocol/MarkUnarchiveCommand.json",
        "specs/src/components/schemas/MarkUnarchiveCommand.json",
    ),
    (
        "https://xynolog.org/protocol/MarkUpdateBodyCommand.json",
        "specs/src/components/schemas/MarkUpdateBodyCommand.json",
    ),
    (
        "https://xynolog.org/protocol/MarkUpdateEntityTypesCommand.json",
        "specs/src/components/schemas/MarkUpdateEntityTypesCommand.json",
    ),
    (
        "https://xynolog.org/protocol/MatchResourcesRequest.json",
        "specs/src/components/schemas/MatchResourcesRequest.json",
    ),
    (
        "https://xynolog.org/protocol/MatchResourcesResponse.json",
        "specs/src/components/schemas/MatchResourcesResponse.json",
    ),
    (
        "https://xynolog.org/protocol/MatchResourcesResult.json",
        "specs/src/components/schemas/MatchResourcesResult.json",
    ),
    (
        "https://xynolog.org/protocol/MatchSearchFailed.json",
        "specs/src/components/schemas/MatchSearchFailed.json",
    ),
    (
        "https://xynolog.org/protocol/MatchSearchRequest.json",
        "specs/src/components/schemas/MatchSearchRequest.json",
    ),
    (
        "https://xynolog.org/protocol/MatchSearchResult.json",
        "specs/src/components/schemas/MatchSearchResult.json",
    ),
    (
        "https://xynolog.org/protocol/MediaTokenRequest.json",
        "specs/src/components/schemas/MediaTokenRequest.json",
    ),
    (
        "https://xynolog.org/protocol/MediaTokenResponse.json",
        "specs/src/components/schemas/MediaTokenResponse.json",
    ),
    (
        "https://xynolog.org/protocol/MessageUpload.json",
        "specs/src/components/schemas/MessageUpload.json",
    ),
    (
        "https://xynolog.org/protocol/Motivation.json",
        "specs/src/components/schemas/Motivation.json",
    ),
    (
        "https://xynolog.org/protocol/NewKnowledgeBase.json",
        "specs/src/components/schemas/NewKnowledgeBase.json",
    ),
    (
        "https://xynolog.org/protocol/OcrConfidence.json",
        "specs/src/components/schemas/OcrConfidence.json",
    ),
    (
        "https://xynolog.org/protocol/OneOrMoreAgents.json",
        "specs/src/components/schemas/OneOrMoreAgents.json",
    ),
    (
        "https://xynolog.org/protocol/OneOrMoreStrings.json",
        "specs/src/components/schemas/OneOrMoreStrings.json",
    ),
    (
        "https://xynolog.org/protocol/OneOrMoreUris.json",
        "specs/src/components/schemas/OneOrMoreUris.json",
    ),
    (
        "https://xynolog.org/protocol/OriginLearned.json",
        "specs/src/components/schemas/OriginLearned.json",
    ),
    (
        "https://xynolog.org/protocol/PageAnchoredText.json",
        "specs/src/components/schemas/PageAnchoredText.json",
    ),
    (
        "https://xynolog.org/protocol/PageAnchoredTextDeclined.json",
        "specs/src/components/schemas/PageAnchoredTextDeclined.json",
    ),
    (
        "https://xynolog.org/protocol/PageAnchoredTextExtracted.json",
        "specs/src/components/schemas/PageAnchoredTextExtracted.json",
    ),
    (
        "https://xynolog.org/protocol/PdfClass.json",
        "specs/src/components/schemas/PdfClass.json",
    ),
    (
        "https://xynolog.org/protocol/PdfTextItem.json",
        "specs/src/components/schemas/PdfTextItem.json",
    ),
    (
        "https://xynolog.org/protocol/PersistedEventId.json",
        "specs/src/components/schemas/PersistedEventId.json",
    ),
    (
        "https://xynolog.org/protocol/PrincipalDid.json",
        "specs/src/components/schemas/PrincipalDid.json",
    ),
    (
        "https://xynolog.org/protocol/PrincipalProfileCommand.json",
        "specs/src/components/schemas/PrincipalProfileCommand.json",
    ),
    (
        "https://xynolog.org/protocol/PrincipalProfiledPayload.json",
        "specs/src/components/schemas/PrincipalProfiledPayload.json",
    ),
    (
        "https://xynolog.org/protocol/Profile.json",
        "specs/src/components/schemas/Profile.json",
    ),
    (
        "https://xynolog.org/protocol/ProfilesProjection.json",
        "specs/src/components/schemas/ProfilesProjection.json",
    ),
    (
        "https://xynolog.org/protocol/ProtectedResourceMetadata.json",
        "specs/src/components/schemas/ProtectedResourceMetadata.json",
    ),
    (
        "https://xynolog.org/protocol/ReleasedJobAppend.json",
        "specs/src/components/schemas/ReleasedJobAppend.json",
    ),
    (
        "https://xynolog.org/protocol/ReleasedJobSettleCommand.json",
        "specs/src/components/schemas/ReleasedJobSettleCommand.json",
    ),
    (
        "https://xynolog.org/protocol/ReplyEventId.json",
        "specs/src/components/schemas/ReplyEventId.json",
    ),
    (
        "https://xynolog.org/protocol/Representation.json",
        "specs/src/components/schemas/Representation.json",
    ),
    (
        "https://xynolog.org/protocol/RepresentationAddedPayload.json",
        "specs/src/components/schemas/RepresentationAddedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/RepresentationFields.json",
        "specs/src/components/schemas/RepresentationFields.json",
    ),
    (
        "https://xynolog.org/protocol/RepresentationNotAcceptable.json",
        "specs/src/components/schemas/RepresentationNotAcceptable.json",
    ),
    (
        "https://xynolog.org/protocol/RepresentationNotFound.json",
        "specs/src/components/schemas/RepresentationNotFound.json",
    ),
    (
        "https://xynolog.org/protocol/RepresentationRemovedPayload.json",
        "specs/src/components/schemas/RepresentationRemovedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/RepresentationUpload.json",
        "specs/src/components/schemas/RepresentationUpload.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceAnnotations.json",
        "specs/src/components/schemas/ResourceAnnotations.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceArchivedPayload.json",
        "specs/src/components/schemas/ResourceArchivedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceAtChecksum.json",
        "specs/src/components/schemas/ResourceAtChecksum.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceClonedPayload.json",
        "specs/src/components/schemas/ResourceClonedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceCreatedPayload.json",
        "specs/src/components/schemas/ResourceCreatedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceDescriptor.json",
        "specs/src/components/schemas/ResourceDescriptor.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceErrorEvent.json",
        "specs/src/components/schemas/ResourceErrorEvent.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceId.json",
        "specs/src/components/schemas/ResourceId.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceMade.json",
        "specs/src/components/schemas/ResourceMade.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceMovedPayload.json",
        "specs/src/components/schemas/ResourceMovedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceOrigin.json",
        "specs/src/components/schemas/ResourceOrigin.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceUnarchivedPayload.json",
        "specs/src/components/schemas/ResourceUnarchivedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceUpdatedPayload.json",
        "specs/src/components/schemas/ResourceUpdatedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceUpload.json",
        "specs/src/components/schemas/ResourceUpload.json",
    ),
    (
        "https://xynolog.org/protocol/ResourceView.json",
        "specs/src/components/schemas/ResourceView.json",
    ),
    (
        "https://xynolog.org/protocol/RunEnd.json",
        "specs/src/components/schemas/RunEnd.json",
    ),
    (
        "https://xynolog.org/protocol/RunEndedPayload.json",
        "specs/src/components/schemas/RunEndedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/RunId.json",
        "specs/src/components/schemas/RunId.json",
    ),
    (
        "https://xynolog.org/protocol/RunStartedPayload.json",
        "specs/src/components/schemas/RunStartedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ScoredResource.json",
        "specs/src/components/schemas/ScoredResource.json",
    ),
    (
        "https://xynolog.org/protocol/Selector.json",
        "specs/src/components/schemas/Selector.json",
    ),
    (
        "https://xynolog.org/protocol/SemanticMatch.json",
        "specs/src/components/schemas/SemanticMatch.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceAddress.json",
        "specs/src/components/schemas/ServiceAddress.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceIdentity.json",
        "specs/src/components/schemas/ServiceIdentity.json",
    ),
    (
        "https://xynolog.org/protocol/SessionJoinedEvent.json",
        "specs/src/components/schemas/SessionJoinedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/SessionLeftEvent.json",
        "specs/src/components/schemas/SessionLeftEvent.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsHoverDelayChangedEvent.json",
        "specs/src/components/schemas/SettingsHoverDelayChangedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsLocaleChangedEvent.json",
        "specs/src/components/schemas/SettingsLocaleChangedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsThemeChangedEvent.json",
        "specs/src/components/schemas/SettingsThemeChangedEvent.json",
    ),
    (
        "https://xynolog.org/protocol/SmeltSettled.json",
        "specs/src/components/schemas/SmeltSettled.json",
    ),
    (
        "https://xynolog.org/protocol/SpecificResource.json",
        "specs/src/components/schemas/SpecificResource.json",
    ),
    (
        "https://xynolog.org/protocol/StatusResponse.json",
        "specs/src/components/schemas/StatusResponse.json",
    ),
    (
        "https://xynolog.org/protocol/StorageUriEntry.json",
        "specs/src/components/schemas/StorageUriEntry.json",
    ),
    (
        "https://xynolog.org/protocol/StoredEventResponse.json",
        "specs/src/components/schemas/StoredEventResponse.json",
    ),
    (
        "https://xynolog.org/protocol/SupportedMediaType.json",
        "specs/src/components/schemas/SupportedMediaType.json",
    ),
    (
        "https://xynolog.org/protocol/SvgSelector.json",
        "specs/src/components/schemas/SvgSelector.json",
    ),
    (
        "https://xynolog.org/protocol/TagCategory.json",
        "specs/src/components/schemas/TagCategory.json",
    ),
    (
        "https://xynolog.org/protocol/TagSchema.json",
        "specs/src/components/schemas/TagSchema.json",
    ),
    (
        "https://xynolog.org/protocol/TagSchemaAddedPayload.json",
        "specs/src/components/schemas/TagSchemaAddedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/TagSchemasProjection.json",
        "specs/src/components/schemas/TagSchemasProjection.json",
    ),
    (
        "https://xynolog.org/protocol/TaggingJobParams.json",
        "specs/src/components/schemas/TaggingJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/TextPositionSelector.json",
        "specs/src/components/schemas/TextPositionSelector.json",
    ),
    (
        "https://xynolog.org/protocol/TextQuoteSelector.json",
        "specs/src/components/schemas/TextQuoteSelector.json",
    ),
    (
        "https://xynolog.org/protocol/TextualBody.json",
        "specs/src/components/schemas/TextualBody.json",
    ),
    (
        "https://xynolog.org/protocol/ToolArgument.json",
        "specs/src/components/schemas/ToolArgument.json",
    ),
    (
        "https://xynolog.org/protocol/ToolArguments.json",
        "specs/src/components/schemas/ToolArguments.json",
    ),
    (
        "https://xynolog.org/protocol/ToolCall.json",
        "specs/src/components/schemas/ToolCall.json",
    ),
    (
        "https://xynolog.org/protocol/ToolCallMade.json",
        "specs/src/components/schemas/ToolCallMade.json",
    ),
    (
        "https://xynolog.org/protocol/ToolCallOutcome.json",
        "specs/src/components/schemas/ToolCallOutcome.json",
    ),
    (
        "https://xynolog.org/protocol/ToolCallResult.json",
        "specs/src/components/schemas/ToolCallResult.json",
    ),
    (
        "https://xynolog.org/protocol/ToolCallsMade.json",
        "specs/src/components/schemas/ToolCallsMade.json",
    ),
    (
        "https://xynolog.org/protocol/ToolReturnedPayload.json",
        "specs/src/components/schemas/ToolReturnedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/ToolsCalledPayload.json",
        "specs/src/components/schemas/ToolsCalledPayload.json",
    ),
    (
        "https://xynolog.org/protocol/TurnAddedPayload.json",
        "specs/src/components/schemas/TurnAddedPayload.json",
    ),
    (
        "https://xynolog.org/protocol/TurnId.json",
        "specs/src/components/schemas/TurnId.json",
    ),
    (
        "https://xynolog.org/protocol/UnitCursor.json",
        "specs/src/components/schemas/UnitCursor.json",
    ),
    (
        "https://xynolog.org/protocol/UpdateAnnotationBodyRequest.json",
        "specs/src/components/schemas/UpdateAnnotationBodyRequest.json",
    ),
    (
        "https://xynolog.org/protocol/UserId.json",
        "specs/src/components/schemas/UserId.json",
    ),
    (
        "https://xynolog.org/protocol/UserResponse.json",
        "specs/src/components/schemas/UserResponse.json",
    ),
    (
        "https://xynolog.org/protocol/WeaveApplied.json",
        "specs/src/components/schemas/WeaveApplied.json",
    ),
    (
        "https://xynolog.org/protocol/WeaveRebuildCommand.json",
        "specs/src/components/schemas/WeaveRebuildCommand.json",
    ),
    (
        "https://xynolog.org/protocol/YieldAddTurnCommand.json",
        "specs/src/components/schemas/YieldAddTurnCommand.json",
    ),
    (
        "https://xynolog.org/protocol/YieldCloneCreateCommand.json",
        "specs/src/components/schemas/YieldCloneCreateCommand.json",
    ),
    (
        "https://xynolog.org/protocol/YieldCloneCreated.json",
        "specs/src/components/schemas/YieldCloneCreated.json",
    ),
    (
        "https://xynolog.org/protocol/YieldClonePersistCommand.json",
        "specs/src/components/schemas/YieldClonePersistCommand.json",
    ),
    (
        "https://xynolog.org/protocol/YieldClonePersistOk.json",
        "specs/src/components/schemas/YieldClonePersistOk.json",
    ),
    (
        "https://xynolog.org/protocol/YieldCloneResourceRequest.json",
        "specs/src/components/schemas/YieldCloneResourceRequest.json",
    ),
    (
        "https://xynolog.org/protocol/YieldCloneTokenRequest.json",
        "specs/src/components/schemas/YieldCloneTokenRequest.json",
    ),
    (
        "https://xynolog.org/protocol/YieldCreateCommand.json",
        "specs/src/components/schemas/YieldCreateCommand.json",
    ),
    (
        "https://xynolog.org/protocol/YieldCreateOk.json",
        "specs/src/components/schemas/YieldCreateOk.json",
    ),
    (
        "https://xynolog.org/protocol/YieldJobDescription.json",
        "specs/src/components/schemas/YieldJobDescription.json",
    ),
    (
        "https://xynolog.org/protocol/YieldJobDone.json",
        "specs/src/components/schemas/YieldJobDone.json",
    ),
    (
        "https://xynolog.org/protocol/YieldJobFilter.json",
        "specs/src/components/schemas/YieldJobFilter.json",
    ),
    (
        "https://xynolog.org/protocol/YieldJobParams.json",
        "specs/src/components/schemas/YieldJobParams.json",
    ),
    (
        "https://xynolog.org/protocol/YieldJobRequest.json",
        "specs/src/components/schemas/YieldJobRequest.json",
    ),
    (
        "https://xynolog.org/protocol/YieldJobResult.json",
        "specs/src/components/schemas/YieldJobResult.json",
    ),
    (
        "https://xynolog.org/protocol/YieldUpdateCommand.json",
        "specs/src/components/schemas/YieldUpdateCommand.json",
    ),
    (
        "https://xynolog.org/protocol/YieldUpdateOk.json",
        "specs/src/components/schemas/YieldUpdateOk.json",
    ),
    (
        "https://xynolog.org/protocol/YieldedResource.json",
        "specs/src/components/schemas/YieldedResource.json",
    ),
    (
        "https://xynolog.org/protocol/ConformanceBusFetch.json",
        "specs/src/conformance/ConformanceBusFetch.json",
    ),
    (
        "https://xynolog.org/protocol/ConformanceCase.json",
        "specs/src/conformance/ConformanceCase.json",
    ),
    (
        "https://xynolog.org/protocol/ConformanceDriverLine.json",
        "specs/src/conformance/ConformanceDriverLine.json",
    ),
    (
        "https://xynolog.org/protocol/ConformanceFailure.json",
        "specs/src/conformance/ConformanceFailure.json",
    ),
    (
        "https://xynolog.org/protocol/ConformanceHeldJob.json",
        "specs/src/conformance/ConformanceHeldJob.json",
    ),
    (
        "https://xynolog.org/protocol/ConformanceHttpFetch.json",
        "specs/src/conformance/ConformanceHttpFetch.json",
    ),
    (
        "https://xynolog.org/protocol/ConformanceImplementations.json",
        "specs/src/conformance/ConformanceImplementations.json",
    ),
    (
        "https://xynolog.org/protocol/ConformanceStep.json",
        "specs/src/conformance/ConformanceStep.json",
    ),
    (
        "https://xynolog.org/protocol/AboutParams.json",
        "specs/src/control/AboutParams.json",
    ),
    (
        "https://xynolog.org/protocol/AboutResult.json",
        "specs/src/control/AboutResult.json",
    ),
    (
        "https://xynolog.org/protocol/ApiVersion.json",
        "specs/src/control/ApiVersion.json",
    ),
    (
        "https://xynolog.org/protocol/AuthLoginParams.json",
        "specs/src/control/AuthLoginParams.json",
    ),
    (
        "https://xynolog.org/protocol/AuthLoginResult.json",
        "specs/src/control/AuthLoginResult.json",
    ),
    (
        "https://xynolog.org/protocol/AuthLogoutParams.json",
        "specs/src/control/AuthLogoutParams.json",
    ),
    (
        "https://xynolog.org/protocol/AuthLogoutResult.json",
        "specs/src/control/AuthLogoutResult.json",
    ),
    (
        "https://xynolog.org/protocol/Cancelled.json",
        "specs/src/control/Cancelled.json",
    ),
    (
        "https://xynolog.org/protocol/CodespaceRoot.json",
        "specs/src/control/CodespaceRoot.json",
    ),
    (
        "https://xynolog.org/protocol/ControlCli.json",
        "specs/src/control/ControlCli.json",
    ),
    (
        "https://xynolog.org/protocol/ControlLeanSequenceCases.json",
        "specs/src/control/ControlLeanSequenceCases.json",
    ),
    (
        "https://xynolog.org/protocol/ControlMethods.json",
        "specs/src/control/ControlMethods.json",
    ),
    (
        "https://xynolog.org/protocol/ControlRequestCases.json",
        "specs/src/control/ControlRequestCases.json",
    ),
    (
        "https://xynolog.org/protocol/ControlRpcCodes.json",
        "specs/src/control/ControlRpcCodes.json",
    ),
    (
        "https://xynolog.org/protocol/ControlSender.json",
        "specs/src/control/ControlSender.json",
    ),
    (
        "https://xynolog.org/protocol/ControlSequenceCases.json",
        "specs/src/control/ControlSequenceCases.json",
    ),
    (
        "https://xynolog.org/protocol/ControlServiceGroups.json",
        "specs/src/control/ControlServiceGroups.json",
    ),
    (
        "https://xynolog.org/protocol/DiscoveredKB.json",
        "specs/src/control/DiscoveredKB.json",
    ),
    (
        "https://xynolog.org/protocol/ErrorData.json",
        "specs/src/control/ErrorData.json",
    ),
    (
        "https://xynolog.org/protocol/FieldFault.json",
        "specs/src/control/FieldFault.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityUser.json",
        "specs/src/control/IdentityUser.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityUseraddParams.json",
        "specs/src/control/IdentityUseraddParams.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityUseraddResult.json",
        "specs/src/control/IdentityUseraddResult.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityUsersListParams.json",
        "specs/src/control/IdentityUsersListParams.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityUsersListResult.json",
        "specs/src/control/IdentityUsersListResult.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityWorker.json",
        "specs/src/control/IdentityWorker.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityWorkersGrantParams.json",
        "specs/src/control/IdentityWorkersGrantParams.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityWorkersGrantResult.json",
        "specs/src/control/IdentityWorkersGrantResult.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityWorkersListParams.json",
        "specs/src/control/IdentityWorkersListParams.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityWorkersListResult.json",
        "specs/src/control/IdentityWorkersListResult.json",
    ),
    (
        "https://xynolog.org/protocol/IdentityWorkersRevokeParams.json",
        "specs/src/control/IdentityWorkersRevokeParams.json",
    ),
    (
        "https://xynolog.org/protocol/KbPlacement.json",
        "specs/src/control/KbPlacement.json",
    ),
    (
        "https://xynolog.org/protocol/KnowledgeBaseStatus.json",
        "specs/src/control/KnowledgeBaseStatus.json",
    ),
    (
        "https://xynolog.org/protocol/LocalRoot.json",
        "specs/src/control/LocalRoot.json",
    ),
    (
        "https://xynolog.org/protocol/LocalTarget.json",
        "specs/src/control/LocalTarget.json",
    ),
    (
        "https://xynolog.org/protocol/LogRecord.json",
        "specs/src/control/LogRecord.json",
    ),
    (
        "https://xynolog.org/protocol/LogsFollowParams.json",
        "specs/src/control/LogsFollowParams.json",
    ),
    (
        "https://xynolog.org/protocol/LogsFollowResult.json",
        "specs/src/control/LogsFollowResult.json",
    ),
    (
        "https://xynolog.org/protocol/MachineWorker.json",
        "specs/src/control/MachineWorker.json",
    ),
    (
        "https://xynolog.org/protocol/OutputStream.json",
        "specs/src/control/OutputStream.json",
    ),
    (
        "https://xynolog.org/protocol/Progress.json",
        "specs/src/control/Progress.json",
    ),
    (
        "https://xynolog.org/protocol/RequestId.json",
        "specs/src/control/RequestId.json",
    ),
    (
        "https://xynolog.org/protocol/Root.json",
        "specs/src/control/Root.json",
    ),
    (
        "https://xynolog.org/protocol/RootsForgetParams.json",
        "specs/src/control/RootsForgetParams.json",
    ),
    (
        "https://xynolog.org/protocol/RootsForgetResult.json",
        "specs/src/control/RootsForgetResult.json",
    ),
    (
        "https://xynolog.org/protocol/RootsInitParams.json",
        "specs/src/control/RootsInitParams.json",
    ),
    (
        "https://xynolog.org/protocol/RootsInitResult.json",
        "specs/src/control/RootsInitResult.json",
    ),
    (
        "https://xynolog.org/protocol/RootsListParams.json",
        "specs/src/control/RootsListParams.json",
    ),
    (
        "https://xynolog.org/protocol/RootsListResult.json",
        "specs/src/control/RootsListResult.json",
    ),
    (
        "https://xynolog.org/protocol/RunInstance.json",
        "specs/src/control/RunInstance.json",
    ),
    (
        "https://xynolog.org/protocol/RunService.json",
        "specs/src/control/RunService.json",
    ),
    (
        "https://xynolog.org/protocol/Runtime.json",
        "specs/src/control/Runtime.json",
    ),
    (
        "https://xynolog.org/protocol/RuntimeStartParams.json",
        "specs/src/control/RuntimeStartParams.json",
    ),
    (
        "https://xynolog.org/protocol/RuntimeStartResult.json",
        "specs/src/control/RuntimeStartResult.json",
    ),
    (
        "https://xynolog.org/protocol/RuntimeState.json",
        "specs/src/control/RuntimeState.json",
    ),
    (
        "https://xynolog.org/protocol/RuntimeVerdict.json",
        "specs/src/control/RuntimeVerdict.json",
    ),
    (
        "https://xynolog.org/protocol/RuntimesStatusParams.json",
        "specs/src/control/RuntimesStatusParams.json",
    ),
    (
        "https://xynolog.org/protocol/RuntimesStatusResult.json",
        "specs/src/control/RuntimesStatusResult.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceContainer.json",
        "specs/src/control/ServiceContainer.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceGroup.json",
        "specs/src/control/ServiceGroup.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceHostParams.json",
        "specs/src/control/ServiceHostParams.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceHostResult.json",
        "specs/src/control/ServiceHostResult.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceOutput.json",
        "specs/src/control/ServiceOutput.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceRole.json",
        "specs/src/control/ServiceRole.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceRunParams.json",
        "specs/src/control/ServiceRunParams.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceRunResult.json",
        "specs/src/control/ServiceRunResult.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceSignalParams.json",
        "specs/src/control/ServiceSignalParams.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceSignalResult.json",
        "specs/src/control/ServiceSignalResult.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceStarted.json",
        "specs/src/control/ServiceStarted.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceStatus.json",
        "specs/src/control/ServiceStatus.json",
    ),
    (
        "https://xynolog.org/protocol/Session.json",
        "specs/src/control/Session.json",
    ),
    (
        "https://xynolog.org/protocol/Setting.json",
        "specs/src/control/Setting.json",
    ),
    (
        "https://xynolog.org/protocol/SettingLine.json",
        "specs/src/control/SettingLine.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsGetParams.json",
        "specs/src/control/SettingsGetParams.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsListParams.json",
        "specs/src/control/SettingsListParams.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsListResult.json",
        "specs/src/control/SettingsListResult.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsPathParams.json",
        "specs/src/control/SettingsPathParams.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsPathResult.json",
        "specs/src/control/SettingsPathResult.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsSetParams.json",
        "specs/src/control/SettingsSetParams.json",
    ),
    (
        "https://xynolog.org/protocol/SettingsUnsetParams.json",
        "specs/src/control/SettingsUnsetParams.json",
    ),
    (
        "https://xynolog.org/protocol/StackStartParams.json",
        "specs/src/control/StackStartParams.json",
    ),
    (
        "https://xynolog.org/protocol/StackStartResult.json",
        "specs/src/control/StackStartResult.json",
    ),
    (
        "https://xynolog.org/protocol/StackStopParams.json",
        "specs/src/control/StackStopParams.json",
    ),
    (
        "https://xynolog.org/protocol/StackStopResult.json",
        "specs/src/control/StackStopResult.json",
    ),
    (
        "https://xynolog.org/protocol/StatusSnapshotParams.json",
        "specs/src/control/StatusSnapshotParams.json",
    ),
    (
        "https://xynolog.org/protocol/StatusSnapshotResult.json",
        "specs/src/control/StatusSnapshotResult.json",
    ),
    (
        "https://xynolog.org/protocol/Target.json",
        "specs/src/control/Target.json",
    ),
    (
        "https://xynolog.org/protocol/UserAction.json",
        "specs/src/control/UserAction.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerKnowledgeBase.json",
        "specs/src/control/WorkerKnowledgeBase.json",
    ),
    (
        "https://xynolog.org/protocol/WorkersAddParams.json",
        "specs/src/control/WorkersAddParams.json",
    ),
    (
        "https://xynolog.org/protocol/WorkersGiveParams.json",
        "specs/src/control/WorkersGiveParams.json",
    ),
    (
        "https://xynolog.org/protocol/WorkersListParams.json",
        "specs/src/control/WorkersListParams.json",
    ),
    (
        "https://xynolog.org/protocol/WorkersListResult.json",
        "specs/src/control/WorkersListResult.json",
    ),
    (
        "https://xynolog.org/protocol/WorkersRemoveParams.json",
        "specs/src/control/WorkersRemoveParams.json",
    ),
    (
        "https://xynolog.org/protocol/WorkersWithdrawParams.json",
        "specs/src/control/WorkersWithdrawParams.json",
    ),
    (
        "https://xynolog.org/protocol/WorkloadStatus.json",
        "specs/src/control/WorkloadStatus.json",
    ),
    (
        "https://xynolog.org/protocol/DispatcherConfig.json",
        "specs/src/dispatcher/DispatcherConfig.json",
    ),
    (
        "https://xynolog.org/protocol/DispatcherHealth.json",
        "specs/src/dispatcher/DispatcherHealth.json",
    ),
    (
        "https://xynolog.org/protocol/DispatcherMessages.json",
        "specs/src/dispatcher/DispatcherMessages.json",
    ),
    (
        "https://xynolog.org/protocol/EmbeddingConfig.json",
        "specs/src/embedding/EmbeddingConfig.json",
    ),
    (
        "https://xynolog.org/protocol/EmbeddingRequests.json",
        "specs/src/embedding/EmbeddingRequests.json",
    ),
    (
        "https://xynolog.org/protocol/OllamaEmbeddingConfig.json",
        "specs/src/embedding/OllamaEmbeddingConfig.json",
    ),
    (
        "https://xynolog.org/protocol/VoyageEmbeddingConfig.json",
        "specs/src/embedding/VoyageEmbeddingConfig.json",
    ),
    (
        "https://xynolog.org/protocol/ErrorsCodes.json",
        "specs/src/errors/ErrorsCodes.json",
    ),
    (
        "https://xynolog.org/protocol/FollowerFollowCases.json",
        "specs/src/follower/FollowerFollowCases.json",
    ),
    (
        "https://xynolog.org/protocol/FollowerFollowing.json",
        "specs/src/follower/FollowerFollowing.json",
    ),
    (
        "https://xynolog.org/protocol/GatewayConfig.json",
        "specs/src/gateway/GatewayConfig.json",
    ),
    (
        "https://xynolog.org/protocol/GatewayMediaToken.json",
        "specs/src/gateway/GatewayMediaToken.json",
    ),
    (
        "https://xynolog.org/protocol/GatewayMessages.json",
        "specs/src/gateway/GatewayMessages.json",
    ),
    (
        "https://xynolog.org/protocol/GatewayResponseHeaders.json",
        "specs/src/gateway/GatewayResponseHeaders.json",
    ),
    (
        "https://xynolog.org/protocol/GraphCodecCases.json",
        "specs/src/graph/GraphCodecCases.json",
    ),
    (
        "https://xynolog.org/protocol/GraphConfig.json",
        "specs/src/graph/GraphConfig.json",
    ),
    (
        "https://xynolog.org/protocol/GraphDatabaseCases.json",
        "specs/src/graph/GraphDatabaseCases.json",
    ),
    (
        "https://xynolog.org/protocol/GraphSchema.json",
        "specs/src/graph/GraphSchema.json",
    ),
    (
        "https://xynolog.org/protocol/GraphStoreCases.json",
        "specs/src/graph/GraphStoreCases.json",
    ),
    (
        "https://xynolog.org/protocol/JanusGraphConfig.json",
        "specs/src/graph/JanusGraphConfig.json",
    ),
    (
        "https://xynolog.org/protocol/MemoryGraphConfig.json",
        "specs/src/graph/MemoryGraphConfig.json",
    ),
    (
        "https://xynolog.org/protocol/Neo4jGraphConfig.json",
        "specs/src/graph/Neo4jGraphConfig.json",
    ),
    (
        "https://xynolog.org/protocol/Neo4jUri.json",
        "specs/src/graph/Neo4jUri.json",
    ),
    (
        "https://xynolog.org/protocol/IdentifiersKinds.json",
        "specs/src/identifiers/IdentifiersKinds.json",
    ),
    (
        "https://xynolog.org/protocol/IdentifiersLinkCases.json",
        "specs/src/identifiers/IdentifiersLinkCases.json",
    ),
    (
        "https://xynolog.org/protocol/InferenceDriverCases.json",
        "specs/src/inference/InferenceDriverCases.json",
    ),
    (
        "https://xynolog.org/protocol/InferenceProviderKeys.json",
        "specs/src/inference/InferenceProviderKeys.json",
    ),
    (
        "https://xynolog.org/protocol/JobsBudgets.json",
        "specs/src/jobs/JobsBudgets.json",
    ),
    (
        "https://xynolog.org/protocol/JobsFilterCases.json",
        "specs/src/jobs/JobsFilterCases.json",
    ),
    (
        "https://xynolog.org/protocol/JobsIdCases.json",
        "specs/src/jobs/JobsIdCases.json",
    ),
    (
        "https://xynolog.org/protocol/JobsRetryCases.json",
        "specs/src/jobs/JobsRetryCases.json",
    ),
    (
        "https://xynolog.org/protocol/JobsStorage.json",
        "specs/src/jobs/JobsStorage.json",
    ),
    (
        "https://xynolog.org/protocol/JobsTurnCases.json",
        "specs/src/jobs/JobsTurnCases.json",
    ),
    (
        "https://xynolog.org/protocol/JsonBinaryCases.json",
        "specs/src/json/JsonBinaryCases.json",
    ),
    (
        "https://xynolog.org/protocol/JsonNumberCases.json",
        "specs/src/json/JsonNumberCases.json",
    ),
    (
        "https://xynolog.org/protocol/KbIdentityCases.json",
        "specs/src/kb-identity/KbIdentityCases.json",
    ),
    (
        "https://xynolog.org/protocol/ProjectConfig.json",
        "specs/src/kb-identity/ProjectConfig.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianAnswerFormats.json",
        "specs/src/librarian/LibrarianAnswerFormats.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianConfig.json",
        "specs/src/librarian/LibrarianConfig.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianDeriveViewsCases.json",
        "specs/src/librarian/LibrarianDeriveViewsCases.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianEngineConfig.json",
        "specs/src/librarian/LibrarianEngineConfig.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianFollowed.json",
        "specs/src/librarian/LibrarianFollowed.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianHealth.json",
        "specs/src/librarian/LibrarianHealth.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianKnowledgeGraphCases.json",
        "specs/src/librarian/LibrarianKnowledgeGraphCases.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianMessages.json",
        "specs/src/librarian/LibrarianMessages.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianModelAsked.json",
        "specs/src/librarian/LibrarianModelAsked.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianPlaces.json",
        "specs/src/librarian/LibrarianPlaces.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianPromptCases.json",
        "specs/src/librarian/LibrarianPromptCases.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianReplyCases.json",
        "specs/src/librarian/LibrarianReplyCases.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianScoreCases.json",
        "specs/src/librarian/LibrarianScoreCases.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianSearchCases.json",
        "specs/src/librarian/LibrarianSearchCases.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianStoreAsked.json",
        "specs/src/librarian/LibrarianStoreAsked.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianWindowCases.json",
        "specs/src/librarian/LibrarianWindowCases.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianPromptScore.json",
        "specs/src/librarian/elements/LibrarianPromptScore.json",
    ),
    (
        "https://xynolog.org/protocol/LibrarianPromptSuggestion.json",
        "specs/src/librarian/elements/LibrarianPromptSuggestion.json",
    ),
    (
        "https://xynolog.org/protocol/LocalesRegistry.json",
        "specs/src/locales/LocalesRegistry.json",
    ),
    (
        "https://xynolog.org/protocol/LocalesTagCases.json",
        "specs/src/locales/LocalesTagCases.json",
    ),
    (
        "https://xynolog.org/protocol/McpTools.json",
        "specs/src/mcp/McpTools.json",
    ),
    (
        "https://xynolog.org/protocol/MediaTypesCases.json",
        "specs/src/media-types/MediaTypesCases.json",
    ),
    (
        "https://xynolog.org/protocol/MediaTypesRegistry.json",
        "specs/src/media-types/MediaTypesRegistry.json",
    ),
    (
        "https://xynolog.org/protocol/PrincipalsCases.json",
        "specs/src/principals/PrincipalsCases.json",
    ),
    (
        "https://xynolog.org/protocol/PrincipalsKindCases.json",
        "specs/src/principals/PrincipalsKindCases.json",
    ),
    (
        "https://xynolog.org/protocol/PrincipalsNamingCases.json",
        "specs/src/principals/PrincipalsNamingCases.json",
    ),
    (
        "https://xynolog.org/protocol/PrincipalsRoles.json",
        "specs/src/principals/PrincipalsRoles.json",
    ),
    (
        "https://xynolog.org/protocol/ResourcesReaderCases.json",
        "specs/src/resources/ResourcesReaderCases.json",
    ),
    (
        "https://xynolog.org/protocol/RetryCases.json",
        "specs/src/retry/RetryCases.json",
    ),
    (
        "https://xynolog.org/protocol/RetryRules.json",
        "specs/src/retry/RetryRules.json",
    ),
    (
        "https://xynolog.org/protocol/SdkTelemetryTelemetry.json",
        "specs/src/sdk-telemetry/SdkTelemetryTelemetry.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceEnvironmentBootRefusals.json",
        "specs/src/service-environment/ServiceEnvironmentBootRefusals.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceEnvironmentVariables.json",
        "specs/src/service-environment/ServiceEnvironmentVariables.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceTelemetryLogLines.json",
        "specs/src/service-telemetry/ServiceTelemetryLogLines.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceTelemetryMessages.json",
        "specs/src/service-telemetry/ServiceTelemetryMessages.json",
    ),
    (
        "https://xynolog.org/protocol/ServiceTelemetryTelemetry.json",
        "specs/src/service-telemetry/ServiceTelemetryTelemetry.json",
    ),
    (
        "https://xynolog.org/protocol/ClientSecretForm.json",
        "specs/src/session/ClientSecretForm.json",
    ),
    (
        "https://xynolog.org/protocol/OpenResource.json",
        "specs/src/session/OpenResource.json",
    ),
    (
        "https://xynolog.org/protocol/SessionCacheCases.json",
        "specs/src/session/SessionCacheCases.json",
    ),
    (
        "https://xynolog.org/protocol/SessionCases.json",
        "specs/src/session/SessionCases.json",
    ),
    (
        "https://xynolog.org/protocol/SessionClientAssertionCases.json",
        "specs/src/session/SessionClientAssertionCases.json",
    ),
    (
        "https://xynolog.org/protocol/SessionEndReason.json",
        "specs/src/session/SessionEndReason.json",
    ),
    (
        "https://xynolog.org/protocol/SessionGatewayUrlCases.json",
        "specs/src/session/SessionGatewayUrlCases.json",
    ),
    (
        "https://xynolog.org/protocol/SessionOauth.json",
        "specs/src/session/SessionOauth.json",
    ),
    (
        "https://xynolog.org/protocol/SessionOpenResourceCases.json",
        "specs/src/session/SessionOpenResourceCases.json",
    ),
    (
        "https://xynolog.org/protocol/SessionPersistedCases.json",
        "specs/src/session/SessionPersistedCases.json",
    ),
    (
        "https://xynolog.org/protocol/SessionRegistryCases.json",
        "specs/src/session/SessionRegistryCases.json",
    ),
    (
        "https://xynolog.org/protocol/SessionRegistryErrorsCases.json",
        "specs/src/session/SessionRegistryErrorsCases.json",
    ),
    (
        "https://xynolog.org/protocol/SessionStored.json",
        "specs/src/session/SessionStored.json",
    ),
    (
        "https://xynolog.org/protocol/StoredSession.json",
        "specs/src/session/StoredSession.json",
    ),
    (
        "https://xynolog.org/protocol/SignIn.json",
        "specs/src/sign-in-store/SignIn.json",
    ),
    (
        "https://xynolog.org/protocol/SignInStoreCases.json",
        "specs/src/sign-in-store/SignInStoreCases.json",
    ),
    (
        "https://xynolog.org/protocol/SignInStoreNames.json",
        "specs/src/sign-in-store/SignInStoreNames.json",
    ),
    (
        "https://xynolog.org/protocol/SignInStoreOwnerOnly.json",
        "specs/src/sign-in-store/SignInStoreOwnerOnly.json",
    ),
    (
        "https://xynolog.org/protocol/System.json",
        "specs/src/sign-in-store/System.json",
    ),
    (
        "https://xynolog.org/protocol/SmelterApplied.json",
        "specs/src/smelter/SmelterApplied.json",
    ),
    (
        "https://xynolog.org/protocol/SmelterChunking.json",
        "specs/src/smelter/SmelterChunking.json",
    ),
    (
        "https://xynolog.org/protocol/SmelterConfig.json",
        "specs/src/smelter/SmelterConfig.json",
    ),
    (
        "https://xynolog.org/protocol/SmelterHealth.json",
        "specs/src/smelter/SmelterHealth.json",
    ),
    (
        "https://xynolog.org/protocol/SmelterMessages.json",
        "specs/src/smelter/SmelterMessages.json",
    ),
    (
        "https://xynolog.org/protocol/SmelterReconcileCases.json",
        "specs/src/smelter/SmelterReconcileCases.json",
    ),
    (
        "https://xynolog.org/protocol/SmelterReconcileSummary.json",
        "specs/src/smelter/SmelterReconcileSummary.json",
    ),
    (
        "https://xynolog.org/protocol/HostPort.json",
        "specs/src/stack/HostPort.json",
    ),
    (
        "https://xynolog.org/protocol/Image.json",
        "specs/src/stack/Image.json",
    ),
    (
        "https://xynolog.org/protocol/Inference.json",
        "specs/src/stack/Inference.json",
    ),
    (
        "https://xynolog.org/protocol/Issuer.json",
        "specs/src/stack/Issuer.json",
    ),
    (
        "https://xynolog.org/protocol/JobEngines.json",
        "specs/src/stack/JobEngines.json",
    ),
    (
        "https://xynolog.org/protocol/KnowledgeIndex.json",
        "specs/src/stack/KnowledgeIndex.json",
    ),
    (
        "https://xynolog.org/protocol/MemoryLimit.json",
        "specs/src/stack/MemoryLimit.json",
    ),
    (
        "https://xynolog.org/protocol/Metadata.json",
        "specs/src/stack/Metadata.json",
    ),
    (
        "https://xynolog.org/protocol/Provider.json",
        "specs/src/stack/Provider.json",
    ),
    (
        "https://xynolog.org/protocol/Resources.json",
        "specs/src/stack/Resources.json",
    ),
    (
        "https://xynolog.org/protocol/Runner.json",
        "specs/src/stack/Runner.json",
    ),
    (
        "https://xynolog.org/protocol/SecretRef.json",
        "specs/src/stack/SecretRef.json",
    ),
    (
        "https://xynolog.org/protocol/StackApiVersion.json",
        "specs/src/stack/StackApiVersion.json",
    ),
    (
        "https://xynolog.org/protocol/StackCases.json",
        "specs/src/stack/StackCases.json",
    ),
    (
        "https://xynolog.org/protocol/StackKnowledgeBase.json",
        "specs/src/stack/StackKnowledgeBase.json",
    ),
    (
        "https://xynolog.org/protocol/VectorStore.json",
        "specs/src/stack/VectorStore.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerName.json",
        "specs/src/stack/WorkerName.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerPool.json",
        "specs/src/stack/WorkerPool.json",
    ),
    (
        "https://xynolog.org/protocol/StewardFollowed.json",
        "specs/src/steward/StewardFollowed.json",
    ),
    (
        "https://xynolog.org/protocol/StewardIdCases.json",
        "specs/src/steward/StewardIdCases.json",
    ),
    (
        "https://xynolog.org/protocol/StewardLookCases.json",
        "specs/src/steward/StewardLookCases.json",
    ),
    (
        "https://xynolog.org/protocol/StewardPauseCases.json",
        "specs/src/steward/StewardPauseCases.json",
    ),
    (
        "https://xynolog.org/protocol/StewardRuleCases.json",
        "specs/src/steward/StewardRuleCases.json",
    ),
    (
        "https://xynolog.org/protocol/StewardRulePart.json",
        "specs/src/steward/StewardRulePart.json",
    ),
    (
        "https://xynolog.org/protocol/StewardRules.json",
        "specs/src/steward/StewardRules.json",
    ),
    (
        "https://xynolog.org/protocol/StewardWords.json",
        "specs/src/steward/StewardWords.json",
    ),
    (
        "https://xynolog.org/protocol/TextAnchoredTextCases.json",
        "specs/src/text/TextAnchoredTextCases.json",
    ),
    (
        "https://xynolog.org/protocol/TextChunkCases.json",
        "specs/src/text/TextChunkCases.json",
    ),
    (
        "https://xynolog.org/protocol/TextDecodeCases.json",
        "specs/src/text/TextDecodeCases.json",
    ),
    (
        "https://xynolog.org/protocol/TextEncodingCases.json",
        "specs/src/text/TextEncodingCases.json",
    ),
    (
        "https://xynolog.org/protocol/TextOffsetCases.json",
        "specs/src/text/TextOffsetCases.json",
    ),
    (
        "https://xynolog.org/protocol/TextUnpackCases.json",
        "specs/src/text/TextUnpackCases.json",
    ),
    (
        "https://xynolog.org/protocol/MemoryVectorsConfig.json",
        "specs/src/vectors/MemoryVectorsConfig.json",
    ),
    (
        "https://xynolog.org/protocol/QdrantVectorsConfig.json",
        "specs/src/vectors/QdrantVectorsConfig.json",
    ),
    (
        "https://xynolog.org/protocol/VectorsConfig.json",
        "specs/src/vectors/VectorsConfig.json",
    ),
    (
        "https://xynolog.org/protocol/VectorsPayloadCases.json",
        "specs/src/vectors/VectorsPayloadCases.json",
    ),
    (
        "https://xynolog.org/protocol/VectorsStoreCases.json",
        "specs/src/vectors/VectorsStoreCases.json",
    ),
    (
        "https://xynolog.org/protocol/VectorsTokenCases.json",
        "specs/src/vectors/VectorsTokenCases.json",
    ),
    (
        "https://xynolog.org/protocol/WeaverConfig.json",
        "specs/src/weaver/WeaverConfig.json",
    ),
    (
        "https://xynolog.org/protocol/WeaverFoldCases.json",
        "specs/src/weaver/WeaverFoldCases.json",
    ),
    (
        "https://xynolog.org/protocol/WeaverFolded.json",
        "specs/src/weaver/WeaverFolded.json",
    ),
    (
        "https://xynolog.org/protocol/WeaverHealth.json",
        "specs/src/weaver/WeaverHealth.json",
    ),
    (
        "https://xynolog.org/protocol/WeaverMessages.json",
        "specs/src/weaver/WeaverMessages.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerActiveJob.json",
        "specs/src/worker/WorkerActiveJob.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerAnswerFormats.json",
        "specs/src/worker/WorkerAnswerFormats.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerChunkPlanCases.json",
        "specs/src/worker/WorkerChunkPlanCases.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerCitationCases.json",
        "specs/src/worker/WorkerCitationCases.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerConfig.json",
        "specs/src/worker/WorkerConfig.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerEngineConfig.json",
        "specs/src/worker/WorkerEngineConfig.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerEngineHealth.json",
        "specs/src/worker/WorkerEngineHealth.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerExtractionCases.json",
        "specs/src/worker/WorkerExtractionCases.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerFailureClassCases.json",
        "specs/src/worker/WorkerFailureClassCases.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerGenerationChoices.json",
        "specs/src/worker/WorkerGenerationChoices.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerHealth.json",
        "specs/src/worker/WorkerHealth.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerKnowledgeBaseConfig.json",
        "specs/src/worker/WorkerKnowledgeBaseConfig.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerKnowledgeBaseHealth.json",
        "specs/src/worker/WorkerKnowledgeBaseHealth.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerMessages.json",
        "specs/src/worker/WorkerMessages.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerModelEngineConfig.json",
        "specs/src/worker/WorkerModelEngineConfig.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerParserCases.json",
        "specs/src/worker/WorkerParserCases.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerPromptCases.json",
        "specs/src/worker/WorkerPromptCases.json",
    ),
    (
        "https://xynolog.org/protocol/WorkerReaderEngineConfig.json",
        "specs/src/worker/WorkerReaderEngineConfig.json",
    ),
];

/// The sdk suite's cases: each by name, and its file.
const SDK_SUITE: &[(&str, &str)] = &[
    ("attach-gate", "conformance/sdk/wire/attach-gate.json"),
    ("chunked-stream", "conformance/sdk/wire/chunked-stream.json"),
    (
        "content-add-anchored-text",
        "conformance/sdk/wire/content-add-anchored-text.json",
    ),
    (
        "content-add-representation",
        "conformance/sdk/wire/content-add-representation.json",
    ),
    ("content-read", "conformance/sdk/wire/content-read.json"),
    ("content-upload", "conformance/sdk/wire/content-upload.json"),
    (
        "content-upload-representations",
        "conformance/sdk/wire/content-upload-representations.json",
    ),
    (
        "conversation-read",
        "conformance/sdk/wire/conversation-read.json",
    ),
    ("dedup-window", "conformance/sdk/wire/dedup-window.json"),
    (
        "emit-answer-lost",
        "conformance/sdk/wire/emit-answer-lost.json",
    ),
    (
        "emit-budget-renewed",
        "conformance/sdk/wire/emit-budget-renewed.json",
    ),
    (
        "emit-budget-spent",
        "conformance/sdk/wire/emit-budget-spent.json",
    ),
    ("emit-counted", "conformance/sdk/wire/emit-counted.json"),
    (
        "emit-credential-limit-renewed",
        "conformance/sdk/wire/emit-credential-limit-renewed.json",
    ),
    (
        "emit-credential-refused-twice",
        "conformance/sdk/wire/emit-credential-refused-twice.json",
    ),
    (
        "emit-credential-renewed",
        "conformance/sdk/wire/emit-credential-renewed.json",
    ),
    ("emit-keyed", "conformance/sdk/wire/emit-keyed.json"),
    (
        "emit-rate-limited",
        "conformance/sdk/wire/emit-rate-limited.json",
    ),
    ("emit-refused", "conformance/sdk/wire/emit-refused.json"),
    (
        "emit-trace-dropped",
        "conformance/sdk/wire/emit-trace-dropped.json",
    ),
    ("emit-uncounted", "conformance/sdk/wire/emit-uncounted.json"),
    ("failure-codes", "conformance/sdk/wire/failure-codes.json"),
    ("frame-trace", "conformance/sdk/wire/frame-trace.json"),
    (
        "frame-trace-dropped",
        "conformance/sdk/wire/frame-trace-dropped.json",
    ),
    (
        "gateway-operations",
        "conformance/sdk/wire/gateway-operations.json",
    ),
    (
        "given-text-upload",
        "conformance/sdk/wire/given-text-upload.json",
    ),
    (
        "job-cancel-outcomes",
        "conformance/sdk/wire/job-cancel-outcomes.json",
    ),
    ("job-create", "conformance/sdk/wire/job-create.json"),
    ("media-url", "conformance/sdk/wire/media-url.json"),
    ("message-upload", "conformance/sdk/wire/message-upload.json"),
    (
        "message-upload-answer-lost",
        "conformance/sdk/wire/message-upload-answer-lost.json",
    ),
    ("number-written", "conformance/sdk/wire/number-written.json"),
    ("outage", "conformance/sdk/wire/outage.json"),
    ("overlap-dedup", "conformance/sdk/wire/overlap-dedup.json"),
    (
        "passing-across-drop",
        "conformance/sdk/wire/passing-across-drop.json",
    ),
    (
        "passing-across-handoff",
        "conformance/sdk/wire/passing-across-handoff.json",
    ),
    (
        "pending-replies",
        "conformance/sdk/wire/pending-replies.json",
    ),
    (
        "read-unanswered",
        "conformance/sdk/wire/read-unanswered.json",
    ),
    (
        "refused-across-handoff",
        "conformance/sdk/wire/refused-across-handoff.json",
    ),
    (
        "representation-answer-lost",
        "conformance/sdk/wire/representation-answer-lost.json",
    ),
    (
        "representation-refused",
        "conformance/sdk/wire/representation-refused.json",
    ),
    (
        "request-abandoned",
        "conformance/sdk/wire/request-abandoned.json",
    ),
    (
        "request-abandoned-waiting",
        "conformance/sdk/wire/request-abandoned-waiting.json",
    ),
    ("request-closed", "conformance/sdk/wire/request-closed.json"),
    (
        "request-credential-limit-refused-twice",
        "conformance/sdk/wire/request-credential-limit-refused-twice.json",
    ),
    (
        "request-credential-renewed",
        "conformance/sdk/wire/request-credential-renewed.json",
    ),
    ("request-reply", "conformance/sdk/wire/request-reply.json"),
    (
        "request-timeout",
        "conformance/sdk/wire/request-timeout.json",
    ),
    (
        "request-unanswerable",
        "conformance/sdk/wire/request-unanswerable.json",
    ),
    (
        "request-unsubscribed",
        "conformance/sdk/wire/request-unsubscribed.json",
    ),
    ("resumption", "conformance/sdk/wire/resumption.json"),
    (
        "stream-credential-limit-renewed",
        "conformance/sdk/wire/stream-credential-limit-renewed.json",
    ),
    (
        "stream-credential-renewed",
        "conformance/sdk/wire/stream-credential-renewed.json",
    ),
    (
        "stream-rate-limited",
        "conformance/sdk/wire/stream-rate-limited.json",
    ),
    (
        "subscribe-matrix",
        "conformance/sdk/wire/subscribe-matrix.json",
    ),
    ("telemetry", "conformance/sdk/wire/telemetry.json"),
    (
        "unauthenticated",
        "conformance/sdk/wire/unauthenticated.json",
    ),
    ("unreachable", "conformance/sdk/wire/unreachable.json"),
    (
        "upload-answer-lost",
        "conformance/sdk/wire/upload-answer-lost.json",
    ),
    (
        "upload-cancelled",
        "conformance/sdk/wire/upload-cancelled.json",
    ),
    (
        "upload-credential-renewed",
        "conformance/sdk/wire/upload-credential-renewed.json",
    ),
    (
        "upload-held-resized",
        "conformance/sdk/wire/upload-held-resized.json",
    ),
    ("upload-keyed", "conformance/sdk/wire/upload-keyed.json"),
    (
        "upload-progress",
        "conformance/sdk/wire/upload-progress.json",
    ),
    (
        "upload-representations-progress",
        "conformance/sdk/wire/upload-representations-progress.json",
    ),
    (
        "upload-unanswered",
        "conformance/sdk/wire/upload-unanswered.json",
    ),
    (
        "upload-unsized-progress",
        "conformance/sdk/wire/upload-unsized-progress.json",
    ),
    (
        "upload-unsized-unanswered",
        "conformance/sdk/wire/upload-unsized-unanswered.json",
    ),
    (
        "anchored-text-read",
        "conformance/sdk/live/anchored-text-read.json",
    ),
    (
        "body-updated-appends",
        "conformance/sdk/live/body-updated-appends.json",
    ),
    ("closed-read", "conformance/sdk/live/closed-read.json"),
    (
        "closed-while-fetching",
        "conformance/sdk/live/closed-while-fetching.json",
    ),
    ("coalescing", "conformance/sdk/live/coalescing.json"),
    (
        "concurrent-observations",
        "conformance/sdk/live/concurrent-observations.json",
    ),
    ("disposal", "conformance/sdk/live/disposal.json"),
    (
        "failed-is-a-state",
        "conformance/sdk/live/failed-is-a-state.json",
    ),
    (
        "first-observation",
        "conformance/sdk/live/first-observation.json",
    ),
    ("first-open", "conformance/sdk/live/first-open.json"),
    ("fresh", "conformance/sdk/live/fresh.json"),
    (
        "generation-retried",
        "conformance/sdk/live/generation-retried.json",
    ),
    (
        "invalidate-empty-key",
        "conformance/sdk/live/invalidate-empty-key.json",
    ),
    (
        "invalidate-while-fetching",
        "conformance/sdk/live/invalidate-while-fetching.json",
    ),
    ("invalidation", "conformance/sdk/live/invalidation.json"),
    (
        "job-across-drop",
        "conformance/sdk/live/job-across-drop.json",
    ),
    ("job-announced", "conformance/sdk/live/job-announced.json"),
    (
        "job-asked-to-stop",
        "conformance/sdk/live/job-asked-to-stop.json",
    ),
    ("job-cancelled", "conformance/sdk/live/job-cancelled.json"),
    (
        "job-cancelled-unheard",
        "conformance/sdk/live/job-cancelled-unheard.json",
    ),
    ("job-created", "conformance/sdk/live/job-created.json"),
    ("job-failed", "conformance/sdk/live/job-failed.json"),
    (
        "job-failed-unheard",
        "conformance/sdk/live/job-failed-unheard.json",
    ),
    ("job-given-back", "conformance/sdk/live/job-given-back.json"),
    ("job-let-go", "conformance/sdk/live/job-let-go.json"),
    (
        "job-refused-announcement",
        "conformance/sdk/live/job-refused-announcement.json",
    ),
    (
        "keys-are-independent",
        "conformance/sdk/live/keys-are-independent.json",
    ),
    (
        "missed-while-down",
        "conformance/sdk/live/missed-while-down.json",
    ),
    (
        "patch-while-fetching",
        "conformance/sdk/live/patch-while-fetching.json",
    ),
    ("reconnect", "conformance/sdk/live/reconnect.json"),
    (
        "recorded-before-the-scope",
        "conformance/sdk/live/recorded-before-the-scope.json",
    ),
    (
        "recorded-while-away",
        "conformance/sdk/live/recorded-while-away.json",
    ),
    (
        "recorded-while-down",
        "conformance/sdk/live/recorded-while-down.json",
    ),
    (
        "refresh-failure-keeps-value",
        "conformance/sdk/live/refresh-failure-keeps-value.json",
    ),
    ("rehydration", "conformance/sdk/live/rehydration.json"),
    ("removed", "conformance/sdk/live/removed.json"),
    ("retry-once", "conformance/sdk/live/retry-once.json"),
    (
        "scope-by-observation",
        "conformance/sdk/live/scope-by-observation.json",
    ),
    (
        "second-observation",
        "conformance/sdk/live/second-observation.json",
    ),
    (
        "vocabulary-added",
        "conformance/sdk/live/vocabulary-added.json",
    ),
    (
        "write-while-fetching",
        "conformance/sdk/live/write-while-fetching.json",
    ),
];

/// Every case of the conformance corpus's sdk suite, by name, as JSON.
pub fn sdk_suite(root: &Path) -> Result<Vec<Case>, Error> {
    suite(root, SDK_SUITE)
}

/// The worker suite's cases: each by name, and its file.
const WORKER_SUITE: &[(&str, &str)] = &[
    (
        "announcement-while-held",
        "conformance/worker/cases/announcement-while-held.json",
    ),
    (
        "checkpoint-read",
        "conformance/worker/cases/checkpoint-read.json",
    ),
    (
        "claim-on-announcement",
        "conformance/worker/cases/claim-on-announcement.json",
    ),
    (
        "claim-on-refused-announcement",
        "conformance/worker/cases/claim-on-refused-announcement.json",
    ),
    (
        "claim-on-reopen",
        "conformance/worker/cases/claim-on-reopen.json",
    ),
    (
        "claim-on-start",
        "conformance/worker/cases/claim-on-start.json",
    ),
    (
        "claim-timeout",
        "conformance/worker/cases/claim-timeout.json",
    ),
    (
        "commit-ack-lost",
        "conformance/worker/cases/commit-ack-lost.json",
    ),
    (
        "commit-ack-unreadable",
        "conformance/worker/cases/commit-ack-unreadable.json",
    ),
    (
        "commit-ack-unreadable-twice",
        "conformance/worker/cases/commit-ack-unreadable-twice.json",
    ),
    (
        "commit-acknowledged",
        "conformance/worker/cases/commit-acknowledged.json",
    ),
    ("commit-empty", "conformance/worker/cases/commit-empty.json"),
    (
        "commit-forbidden",
        "conformance/worker/cases/commit-forbidden.json",
    ),
    (
        "commit-gateway-unavailable",
        "conformance/worker/cases/commit-gateway-unavailable.json",
    ),
    (
        "commit-given-up",
        "conformance/worker/cases/commit-given-up.json",
    ),
    (
        "commit-never-acknowledged",
        "conformance/worker/cases/commit-never-acknowledged.json",
    ),
    (
        "commit-peer-unavailable",
        "conformance/worker/cases/commit-peer-unavailable.json",
    ),
    (
        "commit-refused",
        "conformance/worker/cases/commit-refused.json",
    ),
    (
        "commit-refused-at-last",
        "conformance/worker/cases/commit-refused-at-last.json",
    ),
    (
        "commit-stop-asked",
        "conformance/worker/cases/commit-stop-asked.json",
    ),
    (
        "commit-stopped",
        "conformance/worker/cases/commit-stopped.json",
    ),
    (
        "commit-time-spent",
        "conformance/worker/cases/commit-time-spent.json",
    ),
    (
        "end-not-found",
        "conformance/worker/cases/end-not-found.json",
    ),
    ("end-owed", "conformance/worker/cases/end-owed.json"),
    ("end-refused", "conformance/worker/cases/end-refused.json"),
    (
        "end-said-again",
        "conformance/worker/cases/end-said-again.json",
    ),
    ("fail", "conformance/worker/cases/fail.json"),
    ("handover", "conformance/worker/cases/handover.json"),
    ("held-before", "conformance/worker/cases/held-before.json"),
    ("job-trace", "conformance/worker/cases/job-trace.json"),
    (
        "job-trace-dropped",
        "conformance/worker/cases/job-trace-dropped.json",
    ),
    (
        "job-trace-elsewhere",
        "conformance/worker/cases/job-trace-elsewhere.json",
    ),
    (
        "job-trace-traceless",
        "conformance/worker/cases/job-trace-traceless.json",
    ),
    (
        "job-trace-untraced",
        "conformance/worker/cases/job-trace-untraced.json",
    ),
    ("lifecycle", "conformance/worker/cases/lifecycle.json"),
    ("limits", "conformance/worker/cases/limits.json"),
    (
        "malformed-params",
        "conformance/worker/cases/malformed-params.json",
    ),
    (
        "malformed-reply",
        "conformance/worker/cases/malformed-reply.json",
    ),
    (
        "no-longer-held",
        "conformance/worker/cases/no-longer-held.json",
    ),
    ("none-pending", "conformance/worker/cases/none-pending.json"),
    (
        "not-registered",
        "conformance/worker/cases/not-registered.json",
    ),
    (
        "one-claim-in-flight",
        "conformance/worker/cases/one-claim-in-flight.json",
    ),
    ("refusal", "conformance/worker/cases/refusal.json"),
    (
        "registration-refused",
        "conformance/worker/cases/registration-refused.json",
    ),
    ("resource-job", "conformance/worker/cases/resource-job.json"),
    ("stall", "conformance/worker/cases/stall.json"),
    ("stop-asked", "conformance/worker/cases/stop-asked.json"),
    (
        "stop-asked-before",
        "conformance/worker/cases/stop-asked-before.json",
    ),
    ("stop-missed", "conformance/worker/cases/stop-missed.json"),
    (
        "stop-unanswered",
        "conformance/worker/cases/stop-unanswered.json",
    ),
    (
        "stop-while-claiming",
        "conformance/worker/cases/stop-while-claiming.json",
    ),
    (
        "stop-while-ending",
        "conformance/worker/cases/stop-while-ending.json",
    ),
    (
        "stop-while-held",
        "conformance/worker/cases/stop-while-held.json",
    ),
    (
        "stop-while-idle",
        "conformance/worker/cases/stop-while-idle.json",
    ),
    ("text-job", "conformance/worker/cases/text-job.json"),
    ("vitals", "conformance/worker/cases/vitals.json"),
];

/// Every case of the conformance corpus's worker suite, by name, as JSON.
pub fn worker_suite(root: &Path) -> Result<Vec<Case>, Error> {
    suite(root, WORKER_SUITE)
}

/// Every table, by its loader's name.
pub const TABLES: &[&str] = &[
    "annotations_builder_cases",
    "annotations_id_cases",
    "annotations_media_fragment_cases",
    "annotations_pdf_fragment_cases",
    "annotations_pdf_locate_cases",
    "annotations_reader_cases",
    "annotations_reconcile_cases",
    "annotations_region_cases",
    "annotations_svg_size_cases",
    "annotations_text_under_cases",
    "archivist_accept_cases",
    "archivist_ask_cases",
    "archivist_conversation_file_cases",
    "archivist_default_entity_types",
    "archivist_derived",
    "archivist_event_rule_cases",
    "archivist_example_cases",
    "archivist_layout",
    "archivist_lean_ask_cases",
    "archivist_lean_event_rule_cases",
    "archivist_messages",
    "archivist_shard_cases",
    "bus_answer_cases",
    "bus_event_id_cases",
    "bus_frame_cases",
    "bus_log_cases",
    "bus_registry",
    "bus_reply_bounds",
    "client_clock_cases",
    "client_connection_states",
    "client_option_defaults",
    "client_refresh",
    "client_registry",
    "client_shape_cases",
    "client_state_units",
    "client_surface",
    "client_testing",
    "client_timing",
    "control_cli",
    "control_lean_sequence_cases",
    "control_methods",
    "control_request_cases",
    "control_rpc_codes",
    "control_sequence_cases",
    "control_service_groups",
    "dispatcher_messages",
    "embedding_requests",
    "errors_codes",
    "follower_follow_cases",
    "gateway_media_token",
    "gateway_messages",
    "gateway_response_headers",
    "graph_codec_cases",
    "graph_database_cases",
    "graph_schema",
    "graph_store_cases",
    "identifiers_kinds",
    "identifiers_link_cases",
    "inference_driver_cases",
    "inference_provider_keys",
    "jobs_budgets",
    "jobs_filter_cases",
    "jobs_id_cases",
    "jobs_retry_cases",
    "jobs_storage",
    "jobs_turn_cases",
    "json_binary_cases",
    "json_number_cases",
    "kb_identity_cases",
    "librarian_answer_formats",
    "librarian_derive_views_cases",
    "librarian_followed",
    "librarian_knowledge_graph_cases",
    "librarian_messages",
    "librarian_places",
    "librarian_prompt_cases",
    "librarian_reply_cases",
    "librarian_score_cases",
    "librarian_search_cases",
    "librarian_window_cases",
    "locales_registry",
    "locales_tag_cases",
    "mcp_tools",
    "media_types_cases",
    "media_types_registry",
    "principals_cases",
    "principals_kind_cases",
    "principals_naming_cases",
    "principals_roles",
    "resources_reader_cases",
    "retry_cases",
    "retry_rules",
    "sdk_telemetry_telemetry",
    "service_environment_boot_refusals",
    "service_environment_variables",
    "service_telemetry_log_lines",
    "service_telemetry_messages",
    "service_telemetry_telemetry",
    "session_cache_cases",
    "session_cases",
    "session_client_assertion_cases",
    "session_gateway_url_cases",
    "session_oauth",
    "session_open_resource_cases",
    "session_persisted_cases",
    "session_registry_cases",
    "session_registry_errors_cases",
    "session_stored",
    "sign_in_store_cases",
    "sign_in_store_names",
    "sign_in_store_owner_only",
    "smelter_applied",
    "smelter_messages",
    "smelter_reconcile_cases",
    "stack_cases",
    "steward_followed",
    "steward_id_cases",
    "steward_look_cases",
    "steward_pause_cases",
    "steward_rule_cases",
    "steward_rules",
    "steward_words",
    "text_anchored_text_cases",
    "text_chunk_cases",
    "text_decode_cases",
    "text_encoding_cases",
    "text_offset_cases",
    "text_unpack_cases",
    "vectors_payload_cases",
    "vectors_store_cases",
    "vectors_token_cases",
    "weaver_fold_cases",
    "weaver_folded",
    "weaver_messages",
    "worker_answer_formats",
    "worker_chunk_plan_cases",
    "worker_citation_cases",
    "worker_extraction_cases",
    "worker_failure_class_cases",
    "worker_generation_choices",
    "worker_messages",
    "worker_parser_cases",
    "worker_prompt_cases",
];

/// Whether the table `TABLES` names `table` reads as its type; none
/// if it names no such table.
pub fn table(root: &Path, table: &str) -> Option<Result<(), Error>> {
    match table {
        "annotations_builder_cases" => Some(annotations_builder_cases(root).map(drop)),
        "annotations_id_cases" => Some(annotations_id_cases(root).map(drop)),
        "annotations_media_fragment_cases" => {
            Some(annotations_media_fragment_cases(root).map(drop))
        }
        "annotations_pdf_fragment_cases" => Some(annotations_pdf_fragment_cases(root).map(drop)),
        "annotations_pdf_locate_cases" => Some(annotations_pdf_locate_cases(root).map(drop)),
        "annotations_reader_cases" => Some(annotations_reader_cases(root).map(drop)),
        "annotations_reconcile_cases" => Some(annotations_reconcile_cases(root).map(drop)),
        "annotations_region_cases" => Some(annotations_region_cases(root).map(drop)),
        "annotations_svg_size_cases" => Some(annotations_svg_size_cases(root).map(drop)),
        "annotations_text_under_cases" => Some(annotations_text_under_cases(root).map(drop)),
        "archivist_accept_cases" => Some(archivist_accept_cases(root).map(drop)),
        "archivist_ask_cases" => Some(archivist_ask_cases(root).map(drop)),
        "archivist_conversation_file_cases" => {
            Some(archivist_conversation_file_cases(root).map(drop))
        }
        "archivist_default_entity_types" => Some(archivist_default_entity_types(root).map(drop)),
        "archivist_derived" => Some(archivist_derived(root).map(drop)),
        "archivist_event_rule_cases" => Some(archivist_event_rule_cases(root).map(drop)),
        "archivist_example_cases" => Some(archivist_example_cases(root).map(drop)),
        "archivist_layout" => Some(archivist_layout(root).map(drop)),
        "archivist_lean_ask_cases" => Some(archivist_lean_ask_cases(root).map(drop)),
        "archivist_lean_event_rule_cases" => Some(archivist_lean_event_rule_cases(root).map(drop)),
        "archivist_messages" => Some(archivist_messages(root).map(drop)),
        "archivist_shard_cases" => Some(archivist_shard_cases(root).map(drop)),
        "bus_answer_cases" => Some(bus_answer_cases(root).map(drop)),
        "bus_event_id_cases" => Some(bus_event_id_cases(root).map(drop)),
        "bus_frame_cases" => Some(bus_frame_cases(root).map(drop)),
        "bus_log_cases" => Some(bus_log_cases(root).map(drop)),
        "bus_registry" => Some(bus_registry(root).map(drop)),
        "bus_reply_bounds" => Some(bus_reply_bounds(root).map(drop)),
        "client_clock_cases" => Some(client_clock_cases(root).map(drop)),
        "client_connection_states" => Some(client_connection_states(root).map(drop)),
        "client_option_defaults" => Some(client_option_defaults(root).map(drop)),
        "client_refresh" => Some(client_refresh(root).map(drop)),
        "client_registry" => Some(client_registry(root).map(drop)),
        "client_shape_cases" => Some(client_shape_cases(root).map(drop)),
        "client_state_units" => Some(client_state_units(root).map(drop)),
        "client_surface" => Some(client_surface(root).map(drop)),
        "client_testing" => Some(client_testing(root).map(drop)),
        "client_timing" => Some(client_timing(root).map(drop)),
        "control_cli" => Some(control_cli(root).map(drop)),
        "control_lean_sequence_cases" => Some(control_lean_sequence_cases(root).map(drop)),
        "control_methods" => Some(control_methods(root).map(drop)),
        "control_request_cases" => Some(control_request_cases(root).map(drop)),
        "control_rpc_codes" => Some(control_rpc_codes(root).map(drop)),
        "control_sequence_cases" => Some(control_sequence_cases(root).map(drop)),
        "control_service_groups" => Some(control_service_groups(root).map(drop)),
        "dispatcher_messages" => Some(dispatcher_messages(root).map(drop)),
        "embedding_requests" => Some(embedding_requests(root).map(drop)),
        "errors_codes" => Some(errors_codes(root).map(drop)),
        "follower_follow_cases" => Some(follower_follow_cases(root).map(drop)),
        "gateway_media_token" => Some(gateway_media_token(root).map(drop)),
        "gateway_messages" => Some(gateway_messages(root).map(drop)),
        "gateway_response_headers" => Some(gateway_response_headers(root).map(drop)),
        "graph_codec_cases" => Some(graph_codec_cases(root).map(drop)),
        "graph_database_cases" => Some(graph_database_cases(root).map(drop)),
        "graph_schema" => Some(graph_schema(root).map(drop)),
        "graph_store_cases" => Some(graph_store_cases(root).map(drop)),
        "identifiers_kinds" => Some(identifiers_kinds(root).map(drop)),
        "identifiers_link_cases" => Some(identifiers_link_cases(root).map(drop)),
        "inference_driver_cases" => Some(inference_driver_cases(root).map(drop)),
        "inference_provider_keys" => Some(inference_provider_keys(root).map(drop)),
        "jobs_budgets" => Some(jobs_budgets(root).map(drop)),
        "jobs_filter_cases" => Some(jobs_filter_cases(root).map(drop)),
        "jobs_id_cases" => Some(jobs_id_cases(root).map(drop)),
        "jobs_retry_cases" => Some(jobs_retry_cases(root).map(drop)),
        "jobs_storage" => Some(jobs_storage(root).map(drop)),
        "jobs_turn_cases" => Some(jobs_turn_cases(root).map(drop)),
        "json_binary_cases" => Some(json_binary_cases(root).map(drop)),
        "json_number_cases" => Some(json_number_cases(root).map(drop)),
        "kb_identity_cases" => Some(kb_identity_cases(root).map(drop)),
        "librarian_answer_formats" => Some(librarian_answer_formats(root).map(drop)),
        "librarian_derive_views_cases" => Some(librarian_derive_views_cases(root).map(drop)),
        "librarian_followed" => Some(librarian_followed(root).map(drop)),
        "librarian_knowledge_graph_cases" => Some(librarian_knowledge_graph_cases(root).map(drop)),
        "librarian_messages" => Some(librarian_messages(root).map(drop)),
        "librarian_places" => Some(librarian_places(root).map(drop)),
        "librarian_prompt_cases" => Some(librarian_prompt_cases(root).map(drop)),
        "librarian_reply_cases" => Some(librarian_reply_cases(root).map(drop)),
        "librarian_score_cases" => Some(librarian_score_cases(root).map(drop)),
        "librarian_search_cases" => Some(librarian_search_cases(root).map(drop)),
        "librarian_window_cases" => Some(librarian_window_cases(root).map(drop)),
        "locales_registry" => Some(locales_registry(root).map(drop)),
        "locales_tag_cases" => Some(locales_tag_cases(root).map(drop)),
        "mcp_tools" => Some(mcp_tools(root).map(drop)),
        "media_types_cases" => Some(media_types_cases(root).map(drop)),
        "media_types_registry" => Some(media_types_registry(root).map(drop)),
        "principals_cases" => Some(principals_cases(root).map(drop)),
        "principals_kind_cases" => Some(principals_kind_cases(root).map(drop)),
        "principals_naming_cases" => Some(principals_naming_cases(root).map(drop)),
        "principals_roles" => Some(principals_roles(root).map(drop)),
        "resources_reader_cases" => Some(resources_reader_cases(root).map(drop)),
        "retry_cases" => Some(retry_cases(root).map(drop)),
        "retry_rules" => Some(retry_rules(root).map(drop)),
        "sdk_telemetry_telemetry" => Some(sdk_telemetry_telemetry(root).map(drop)),
        "service_environment_boot_refusals" => {
            Some(service_environment_boot_refusals(root).map(drop))
        }
        "service_environment_variables" => Some(service_environment_variables(root).map(drop)),
        "service_telemetry_log_lines" => Some(service_telemetry_log_lines(root).map(drop)),
        "service_telemetry_messages" => Some(service_telemetry_messages(root).map(drop)),
        "service_telemetry_telemetry" => Some(service_telemetry_telemetry(root).map(drop)),
        "session_cache_cases" => Some(session_cache_cases(root).map(drop)),
        "session_cases" => Some(session_cases(root).map(drop)),
        "session_client_assertion_cases" => Some(session_client_assertion_cases(root).map(drop)),
        "session_gateway_url_cases" => Some(session_gateway_url_cases(root).map(drop)),
        "session_oauth" => Some(session_oauth(root).map(drop)),
        "session_open_resource_cases" => Some(session_open_resource_cases(root).map(drop)),
        "session_persisted_cases" => Some(session_persisted_cases(root).map(drop)),
        "session_registry_cases" => Some(session_registry_cases(root).map(drop)),
        "session_registry_errors_cases" => Some(session_registry_errors_cases(root).map(drop)),
        "session_stored" => Some(session_stored(root).map(drop)),
        "sign_in_store_cases" => Some(sign_in_store_cases(root).map(drop)),
        "sign_in_store_names" => Some(sign_in_store_names(root).map(drop)),
        "sign_in_store_owner_only" => Some(sign_in_store_owner_only(root).map(drop)),
        "smelter_applied" => Some(smelter_applied(root).map(drop)),
        "smelter_messages" => Some(smelter_messages(root).map(drop)),
        "smelter_reconcile_cases" => Some(smelter_reconcile_cases(root).map(drop)),
        "stack_cases" => Some(stack_cases(root).map(drop)),
        "steward_followed" => Some(steward_followed(root).map(drop)),
        "steward_id_cases" => Some(steward_id_cases(root).map(drop)),
        "steward_look_cases" => Some(steward_look_cases(root).map(drop)),
        "steward_pause_cases" => Some(steward_pause_cases(root).map(drop)),
        "steward_rule_cases" => Some(steward_rule_cases(root).map(drop)),
        "steward_rules" => Some(steward_rules(root).map(drop)),
        "steward_words" => Some(steward_words(root).map(drop)),
        "text_anchored_text_cases" => Some(text_anchored_text_cases(root).map(drop)),
        "text_chunk_cases" => Some(text_chunk_cases(root).map(drop)),
        "text_decode_cases" => Some(text_decode_cases(root).map(drop)),
        "text_encoding_cases" => Some(text_encoding_cases(root).map(drop)),
        "text_offset_cases" => Some(text_offset_cases(root).map(drop)),
        "text_unpack_cases" => Some(text_unpack_cases(root).map(drop)),
        "vectors_payload_cases" => Some(vectors_payload_cases(root).map(drop)),
        "vectors_store_cases" => Some(vectors_store_cases(root).map(drop)),
        "vectors_token_cases" => Some(vectors_token_cases(root).map(drop)),
        "weaver_fold_cases" => Some(weaver_fold_cases(root).map(drop)),
        "weaver_folded" => Some(weaver_folded(root).map(drop)),
        "weaver_messages" => Some(weaver_messages(root).map(drop)),
        "worker_answer_formats" => Some(worker_answer_formats(root).map(drop)),
        "worker_chunk_plan_cases" => Some(worker_chunk_plan_cases(root).map(drop)),
        "worker_citation_cases" => Some(worker_citation_cases(root).map(drop)),
        "worker_extraction_cases" => Some(worker_extraction_cases(root).map(drop)),
        "worker_failure_class_cases" => Some(worker_failure_class_cases(root).map(drop)),
        "worker_generation_choices" => Some(worker_generation_choices(root).map(drop)),
        "worker_messages" => Some(worker_messages(root).map(drop)),
        "worker_parser_cases" => Some(worker_parser_cases(root).map(drop)),
        "worker_prompt_cases" => Some(worker_prompt_cases(root).map(drop)),
        _ => None,
    }
}
