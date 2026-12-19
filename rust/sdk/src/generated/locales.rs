// Generated from protocol/specs/src/locales/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/locales/locales.ml)
/// A supported language: its code, what it calls itself, and its name in English.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct LocaleInfo {
    pub code: &'static str,
    pub native_name: &'static str,
    /// What a model is told a text is written in.
    pub english_name: &'static str,
}

/// A row per supported language, in the registry's order.
pub const LOCALES: &[LocaleInfo] = &[
    LocaleInfo {
        code: "ar",
        native_name: "\u{627}\u{644}\u{639}\u{631}\u{628}\u{64a}\u{629}",
        english_name: "Arabic",
    },
    LocaleInfo {
        code: "bn",
        native_name: "\u{9ac}\u{9be}\u{982}\u{9b2}\u{9be}",
        english_name: "Bengali",
    },
    LocaleInfo {
        code: "cs",
        native_name: "\u{10c}e\u{161}tina",
        english_name: "Czech",
    },
    LocaleInfo {
        code: "da",
        native_name: "Dansk",
        english_name: "Danish",
    },
    LocaleInfo {
        code: "de",
        native_name: "Deutsch",
        english_name: "German",
    },
    LocaleInfo {
        code: "el",
        native_name: "\u{395}\u{3bb}\u{3bb}\u{3b7}\u{3bd}\u{3b9}\u{3ba}\u{3ac}",
        english_name: "Greek",
    },
    LocaleInfo {
        code: "en",
        native_name: "English",
        english_name: "English",
    },
    LocaleInfo {
        code: "es",
        native_name: "Espa\u{f1}ol",
        english_name: "Spanish",
    },
    LocaleInfo {
        code: "fa",
        native_name: "\u{641}\u{627}\u{631}\u{633}\u{6cc}",
        english_name: "Persian",
    },
    LocaleInfo {
        code: "fi",
        native_name: "Suomi",
        english_name: "Finnish",
    },
    LocaleInfo {
        code: "fr",
        native_name: "Fran\u{e7}ais",
        english_name: "French",
    },
    LocaleInfo {
        code: "he",
        native_name: "\u{5e2}\u{5d1}\u{5e8}\u{5d9}\u{5ea}",
        english_name: "Hebrew",
    },
    LocaleInfo {
        code: "hi",
        native_name: "\u{939}\u{93f}\u{928}\u{94d}\u{926}\u{940}",
        english_name: "Hindi",
    },
    LocaleInfo {
        code: "id",
        native_name: "Bahasa Indonesia",
        english_name: "Indonesian",
    },
    LocaleInfo {
        code: "it",
        native_name: "Italiano",
        english_name: "Italian",
    },
    LocaleInfo {
        code: "ja",
        native_name: "\u{65e5}\u{672c}\u{8a9e}",
        english_name: "Japanese",
    },
    LocaleInfo {
        code: "ko",
        native_name: "\u{d55c}\u{ad6d}\u{c5b4}",
        english_name: "Korean",
    },
    LocaleInfo {
        code: "ms",
        native_name: "Bahasa Melayu",
        english_name: "Malay",
    },
    LocaleInfo {
        code: "nl",
        native_name: "Nederlands",
        english_name: "Dutch",
    },
    LocaleInfo {
        code: "no",
        native_name: "Norsk",
        english_name: "Norwegian",
    },
    LocaleInfo {
        code: "pl",
        native_name: "Polski",
        english_name: "Polish",
    },
    LocaleInfo {
        code: "pt",
        native_name: "Portugu\u{ea}s",
        english_name: "Portuguese",
    },
    LocaleInfo {
        code: "ro",
        native_name: "Rom\u{e2}n\u{103}",
        english_name: "Romanian",
    },
    LocaleInfo {
        code: "sv",
        native_name: "Svenska",
        english_name: "Swedish",
    },
    LocaleInfo {
        code: "th",
        native_name: "\u{e44}\u{e17}\u{e22}",
        english_name: "Thai",
    },
    LocaleInfo {
        code: "tr",
        native_name: "T\u{fc}rk\u{e7}e",
        english_name: "Turkish",
    },
    LocaleInfo {
        code: "uk",
        native_name: "\u{423}\u{43a}\u{440}\u{430}\u{457}\u{43d}\u{441}\u{44c}\u{43a}\u{430}",
        english_name: "Ukrainian",
    },
    LocaleInfo {
        code: "vi",
        native_name: "Ti\u{1ebf}ng Vi\u{1ec7}t",
        english_name: "Vietnamese",
    },
    LocaleInfo {
        code: "zh",
        native_name: "\u{4e2d}\u{6587}",
        english_name: "Chinese",
    },
];
