//! The protocol's types, generated from the spec (generated/types.rs, which
//! codegen/lib/rust_types writes): every schema of the job protocol's channels, the reads a job's
//! admission makes, and the bodies of the bus transport, with every schema
//! they reach. What a schema states that a type cannot — a pattern, a length,
//! a bound — the receiving side's validators hold.
//!
//! The kinds of id are the exception (protocol/specs/src/identifiers/kinds.json):
//! `ResourceId`, `AnnotationId`, `JobId` and `UserId` are each a type of its
//! own, made only by a constructor that holds a value to its kind's rule,
//! and decoded through that constructor.
//!
//! ```
//! use xynolog::types::{AnnotationId, ResourceId};
//!
//! fn of(_resource: &ResourceId, _annotation: &AnnotationId) {}
//!
//! let resource: ResourceId = "res-one".parse()?;
//! let annotation: AnnotationId = "a-1".parse()?;
//! of(&resource, &annotation);
//! assert!("https://kb.example/resources/res-one".parse::<ResourceId>().is_err());
//! # Ok::<(), xynolog::types::InvalidIdentifier>(())
//! ```
//!
//! One kind is not taken for another: the same call with its two ids
//! exchanged does not compile.
//!
//! ```compile_fail,E0308
//! use xynolog::types::{AnnotationId, ResourceId};
//!
//! fn of(_resource: &ResourceId, _annotation: &AnnotationId) {}
//!
//! let resource: ResourceId = "res-one".parse()?;
//! let annotation: AnnotationId = "a-1".parse()?;
//! of(&annotation, &resource);
//! # Ok::<(), xynolog::types::InvalidIdentifier>(())
//! ```

#![allow(clippy::enum_variant_names, clippy::large_enum_variant)]

/// `$name` is the type of the component schema of its name. Exported for the
/// types a crate beside the SDK generates from the same spec.
#[macro_export]
macro_rules! schema {
    ($name:ident) => {
        impl $crate::types::Schema for $name {
            const NAME: &'static str = stringify!($name);
        }
    };
}

/// `$name`, the type of a component schema the Required table states, is
/// held to what the table states that schema requires.
macro_rules! held {
    ($name:ident) => {
        impl crate::required::Held for $name {
            fn fault_in(value: &mut serde_json::Value) -> Option<crate::types::Fault> {
                crate::required::fault_of(crate::required::schema(stringify!($name)), value)
            }
        }
    };
}
pub(crate) use held;

/// `$member` is the union `$union` wherever the union is wanted: its
/// variant `$variant`. Exported as `schema!` is.
#[macro_export]
macro_rules! member {
    ($union:ident :: $variant:ident ($member:ident $(,)?)) => {
        impl From<$member> for $union {
            fn from(member: $member) -> Self {
                $union::$variant(member)
            }
        }
    };
}

/// `$name` is the one value `$value` of `$kind`: written as it, and read
/// from it alone. Exported as `schema!` is.
#[macro_export]
macro_rules! constant {
    ($name:ident, $kind:ty, $value:expr $(,)?) => {
        impl $name {
            /// The one value it is.
            pub const VALUE: $kind = $value;
        }

        impl serde::Serialize for $name {
            fn serialize<S: serde::Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
                serde::Serialize::serialize(&Self::VALUE, serializer)
            }
        }

        impl<'de> serde::Deserialize<'de> for $name {
            fn deserialize<D: serde::Deserializer<'de>>(deserializer: D) -> Result<Self, D::Error> {
                let value = <$kind as serde::Deserialize>::deserialize(deserializer)?;
                if value == Self::VALUE {
                    Ok($name)
                } else {
                    Err(serde::de::Error::custom(format_args!(
                        "{value}, where {} is {}",
                        stringify!($name),
                        Self::VALUE
                    )))
                }
            }
        }
    };
}

/// `$union` is decoded as the one of its variants, in the order of
/// `$union::MEMBERS`, that [`member()`] finds: one that admits the value is
/// read as it, and one that only names it says what is wrong with it.
/// Exported as `schema!` is.
#[macro_export]
macro_rules! union {
    ($union:ident, $($variant:ident),+ $(,)?) => {
        impl<'de> serde::Deserialize<'de> for $union {
            fn deserialize<D: serde::Deserializer<'de>>(deserializer: D) -> Result<Self, D::Error> {
                let value = <serde_json::Value as serde::Deserialize>::deserialize(deserializer)?;
                let found = $crate::types::member(&value, $union::MEMBERS);
                let mut at = 0;
                $(
                    if found.map(|(member, _)| member) == Some(at) {
                        let read = serde_json::from_value(value).map($union::$variant);
                        return match (found, read) {
                            (Some((_, $crate::types::Found::Admitted)), Ok(member)) => Ok(member),
                            (_, Err(error)) => Err(serde::de::Error::custom(error)),
                            (_, Ok(_)) => Err(serde::de::Error::custom(format_args!(
                                "a {} its member {} does not admit",
                                stringify!($union),
                                stringify!($variant)
                            ))),
                        };
                    }
                    at += 1;
                )+
                let _ = at;
                Err(serde::de::Error::custom($crate::types::none_of(
                    stringify!($union),
                    $union::MEMBERS,
                )))
            }
        }
    };
}

/// What a member of a union admits, as its schema states it: what tells it
/// from the union's other members.
#[derive(Debug)]
pub struct Signature {
    pub kind: Kind,
    /// The members an object must carry.
    pub required: &'static [&'static str],
    /// Every member an object may carry, where its schema says.
    pub allowed: Option<&'static [&'static str]>,
    /// The values each of these members may take.
    pub fixed: &'static [(&'static str, &'static [Literal])],
    /// Every value it admits, where its schema says.
    pub values: Option<&'static [Literal]>,
}

/// The kind of JSON value a [`Signature`] admits.
#[derive(Debug)]
pub enum Kind {
    Text,
    Integer,
    Number,
    Boolean,
    List,
    Object,
    Null,
    Any,
}

/// One value a schema states.
#[derive(Debug)]
pub enum Literal {
    Text(&'static str),
    Integer(i64),
    Boolean(bool),
}

impl std::fmt::Display for Literal {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Literal::Text(text) => write!(f, "`{text}`"),
            Literal::Integer(n) => write!(f, "`{n}`"),
            Literal::Boolean(b) => write!(f, "`{b}`"),
        }
    }
}

impl Literal {
    fn is(&self, value: &serde_json::Value) -> bool {
        match self {
            Literal::Text(text) => value.as_str() == Some(text),
            Literal::Integer(n) => value.as_i64() == Some(*n),
            Literal::Boolean(b) => value.as_bool() == Some(*b),
        }
    }
}

impl Kind {
    fn of(&self, value: &serde_json::Value) -> bool {
        match self {
            Kind::Text => value.is_string(),
            Kind::Integer => value.is_i64() || value.is_u64(),
            Kind::Number => value.is_number(),
            Kind::Boolean => value.is_boolean(),
            Kind::List => value.is_array(),
            Kind::Object => value.is_object(),
            Kind::Null => value.is_null(),
            Kind::Any => true,
        }
    }
}

impl Signature {
    /// Whether `value` is of its kind, and states only the values it admits.
    fn names(&self, value: &serde_json::Value) -> bool {
        let one_of = |values: &[Literal], value| values.iter().any(|v| v.is(value));
        self.kind.of(value)
            && self.values.is_none_or(|values| one_of(values, value))
            && value.as_object().is_none_or(|object| {
                self.fixed.iter().all(|(property, values)| {
                    object.get(*property).is_none_or(|v| one_of(values, v))
                })
            })
    }

    /// Whether it admits `value`: [`Signature::names`] it, and an object
    /// carries every member it requires and none it does not allow.
    fn admits(&self, value: &serde_json::Value) -> bool {
        self.names(value)
            && value.as_object().is_none_or(|object| {
                self.required.iter().all(|p| object.contains_key(*p))
                    && self
                        .allowed
                        .is_none_or(|allowed| object.keys().all(|k| allowed.contains(&k.as_str())))
            })
    }
}

/// How [`member()`] found a union's member.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Found {
    /// It admits the value.
    Admitted,
    /// It admits no value of the union's members, and only it names it.
    Named,
}

/// The one of a union's `members`, each its signatures, that admits `value`;
/// or, none admitting it, the one that names it, whose decoding says what is
/// wrong with it.
pub fn member(value: &serde_json::Value, members: &[&[Signature]]) -> Option<(usize, Found)> {
    let only = |test: &dyn Fn(&Signature) -> bool| {
        let mut found = members
            .iter()
            .enumerate()
            .filter(|(_, signatures)| signatures.iter().any(test))
            .map(|(at, _)| at);
        match (found.next(), found.next()) {
            (Some(at), None) => Some(at),
            _ => None,
        }
    };
    only(&|s| s.admits(value))
        .map(|at| (at, Found::Admitted))
        .or_else(|| only(&|s| s.names(value)).map(|at| (at, Found::Named)))
}

/// What is wrong with a value of `union` that none of its `members` names:
/// where each states its values of one property, that the value's is none of
/// them.
pub fn none_of(union: &str, members: &[&[Signature]]) -> String {
    let stated = |property: &str| -> Option<Vec<&Literal>> {
        let mut values = Vec::new();
        for signature in members.iter().flat_map(|signatures| signatures.iter()) {
            let (_, of) = signature.fixed.iter().find(|(p, _)| *p == property)?;
            values.extend(of.iter());
        }
        Some(values)
    };
    let told_apart = members
        .first()
        .and_then(|signatures| signatures.first())
        .into_iter()
        .flat_map(|signature| signature.fixed.iter())
        .find_map(|(property, _)| stated(property).map(|values| (property, values)));
    match told_apart {
        Some((property, values)) => {
            let values: Vec<String> = values.iter().map(|v| v.to_string()).collect();
            format!(
                "a {union} states a `{property}` that is one of {}",
                values.join(", ")
            )
        }
        None => format!("a {union} that is none of its members"),
    }
}

include!("generated/types.rs");

/// A source of `bytes`, held whole: each opening gives all of them at once,
/// and their length is stated.
pub fn byte_source_of(bytes: impl Into<bytes::Bytes>) -> ByteSource {
    let bytes = bytes.into();
    ByteSource::Produced {
        length: Some(bytes.len() as u64),
        open: std::sync::Arc::new(move || Box::pin(tokio_stream::once(Ok(bytes.clone())))),
    }
}

impl ByteSource {
    /// Opens it afresh for one sending: a held file is opened and its size
    /// read then, which is the length it states; a produced source states
    /// its own. A file that cannot be opened, or whose size cannot be read,
    /// fails with `TransportError::of_source`, its cause the `std::io::Error`;
    /// one that opens and is not a regular file, a directory among them,
    /// fails so with no cause.
    pub async fn open(&self) -> Result<Opened, crate::errors::TransportError> {
        use crate::errors::TransportError;
        match self {
            ByteSource::Held(path) => {
                let unopened = |doing: &str, failed: std::io::Error| {
                    TransportError::of_source(
                        format!("{} could not be {doing}: {failed}", path.display()),
                        Some(std::sync::Arc::new(failed)),
                    )
                };
                let file = tokio::fs::File::open(path)
                    .await
                    .map_err(|failed| unopened("opened", failed))?;
                let found = file
                    .metadata()
                    .await
                    .map_err(|failed| unopened("measured", failed))?;
                if !found.is_file() {
                    return Err(TransportError::of_source(
                        format!(
                            "{} could not be opened: it is not a regular file",
                            path.display()
                        ),
                        None,
                    ));
                }
                Ok(Opened::stated(
                    Some(found.len()),
                    FileBytes {
                        file,
                        buffer: vec![0; FILE_READ].into_boxed_slice(),
                    },
                ))
            }
            ByteSource::Produced { open, length } => Ok(Opened::stated(*length, open())),
        }
    }
}

/// One opening of an upload's source, for one sending.
pub struct Opened {
    /// How many bytes it gives, when that is known.
    pub length: Option<u64>,
    /// Its bytes, from the first, held to `length`: a read of them that
    /// fails, or bytes more or fewer than it, ends the stream with
    /// `TransportError::of_source`. What was opened is released when the
    /// stream ends or fails, and when it is dropped.
    pub bytes: ByteStream,
}

impl Opened {
    fn stated<E>(
        length: Option<u64>,
        read: impl futures_core::Stream<Item = Result<bytes::Bytes, E>> + Unpin + Send + 'static,
    ) -> Opened
    where
        E: std::error::Error + Send + Sync + 'static,
    {
        Opened {
            length,
            bytes: Box::pin(Stated {
                read: Some(read),
                stated: length,
                given: 0,
            }),
        }
    }
}

/// How much of a held file is read at a time.
const FILE_READ: usize = 64 * 1024;

/// A held file's bytes as they are read, from where it was opened.
struct FileBytes {
    file: tokio::fs::File,
    buffer: Box<[u8]>,
}

impl futures_core::Stream for FileBytes {
    type Item = Result<bytes::Bytes, std::io::Error>;

    fn poll_next(
        mut self: std::pin::Pin<&mut Self>,
        cx: &mut std::task::Context<'_>,
    ) -> std::task::Poll<Option<Self::Item>> {
        let FileBytes { file, buffer } = &mut *self;
        let mut read = tokio::io::ReadBuf::new(buffer);
        std::task::Poll::Ready(
            match std::task::ready!(tokio::io::AsyncRead::poll_read(
                std::pin::Pin::new(file),
                cx,
                &mut read
            )) {
                Ok(()) if read.filled().is_empty() => None,
                Ok(()) => Some(Ok(bytes::Bytes::copy_from_slice(read.filled()))),
                Err(failed) => Some(Err(failed)),
            },
        )
    }
}

/// An opening's bytes, held to the length it states.
struct Stated<S> {
    /// None once it has ended.
    read: Option<S>,
    stated: Option<u64>,
    given: u64,
}

impl<S, E> futures_core::Stream for Stated<S>
where
    S: futures_core::Stream<Item = Result<bytes::Bytes, E>> + Unpin,
    E: std::error::Error + Send + Sync + 'static,
{
    type Item = Result<bytes::Bytes, crate::errors::TransportError>;

    fn poll_next(
        mut self: std::pin::Pin<&mut Self>,
        cx: &mut std::task::Context<'_>,
    ) -> std::task::Poll<Option<Self::Item>> {
        use crate::errors::TransportError;
        let Some(read) = self.read.as_mut() else {
            return std::task::Poll::Ready(None);
        };
        let given = std::task::ready!(std::pin::Pin::new(read).poll_next(cx));
        let held = match given {
            Some(Ok(bytes)) => {
                self.given += bytes.len() as u64;
                match self.stated {
                    Some(stated) if self.given > stated => Err(TransportError::of_source(
                        format!("it gave more than the {stated} bytes it states"),
                        None,
                    )),
                    _ => return std::task::Poll::Ready(Some(Ok(bytes))),
                }
            }
            Some(Err(failed)) => Err(TransportError::of_source(
                format!("a read of it failed: {failed}"),
                Some(std::sync::Arc::new(failed)),
            )),
            None => match self.stated {
                Some(stated) if self.given != stated => Err(TransportError::of_source(
                    format!("it gave {} of the {stated} bytes it states", self.given),
                    None,
                )),
                _ => Ok(()),
            },
        };
        self.read = None;
        std::task::Poll::Ready(held.err().map(Err))
    }
}

/// A held source's path, and a produced one's length: what a produced one
/// opens is read only by sending it.
impl std::fmt::Debug for ByteSource {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            ByteSource::Held(path) => f.debug_tuple("Held").field(path).finish(),
            ByteSource::Produced { length, .. } => f
                .debug_struct("Produced")
                .field("length", length)
                .finish_non_exhaustive(),
        }
    }
}

/// A type generated from a component schema, which it names.
pub trait Schema {
    /// The component schema's name.
    const NAME: &'static str;
}

/// A string that is not an id of the kind it was to be.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct InvalidIdentifier {
    /// The kind it was to be.
    pub kind: &'static str,
    /// The rule of that kind, as the spec writes it.
    pub pattern: &'static str,
    pub value: String,
}

impl std::fmt::Display for InvalidIdentifier {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(
            f,
            "{:?} is not a {}: it does not match {}",
            self.value, self.kind, self.pattern
        )
    }
}

impl std::error::Error for InvalidIdentifier {}

/// A kind of id's pattern as the check a value is held to: text every value
/// begins with, then characters of one set, a number of them within bounds.
/// The generator refuses a pattern of any other form, rather than link a
/// regular-expression engine into every client for a few rules.
struct Rule {
    prefix: &'static str,
    /// The characters admitted after the prefix, as ranges: a single
    /// character is a range of one.
    admitted: &'static [(char, char)],
    least: usize,
    most: Option<usize>,
}

impl Rule {
    /// Whether `value` passes the rule.
    fn admits(&self, value: &str) -> bool {
        let Some(value) = value.strip_prefix(self.prefix) else {
            return false;
        };
        let count = value.chars().count();
        count >= self.least
            && self.most.is_none_or(|most| count <= most)
            && value.chars().all(|c| {
                self.admitted
                    .iter()
                    .any(|&(low, high)| (low..=high).contains(&c))
            })
    }
}
