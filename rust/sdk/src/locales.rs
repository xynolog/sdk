//! The languages Xynolog supports: each one's code, what it calls itself, and
//! its name in English, generated from
//! protocol/specs/src/locales/registry.json. A person reads the interface in
//! one of them, a resource is written in one, and a model is told which by
//! its English name.

include!("generated/locales.rs");
