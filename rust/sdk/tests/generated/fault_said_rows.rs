// Generated from protocol/specs/src/client/fault-words.json; do not edit.
// Regenerate: make generate (codegen/lib/fault_words/rust.ml)
use xynolog::types::Fault;
use xynolog::types::FrameRefusalReason;

/// Each kind of fault, its member the placeholder the table writes for one, with what the table says of it.
pub fn rows() -> [(Fault, &'static str); 3] {
    [
        (
            Fault {
                member: "{member}".to_owned(),
                reason: FrameRefusalReason::Lacks,
            },
            "it has no `{member}`",
        ),
        (
            Fault {
                member: "{member}".to_owned(),
                reason: FrameRefusalReason::Malformed,
            },
            "its `{member}` is malformed",
        ),
        (
            Fault {
                member: "".to_owned(),
                reason: FrameRefusalReason::Malformed,
            },
            "it is malformed",
        ),
    ]
}
