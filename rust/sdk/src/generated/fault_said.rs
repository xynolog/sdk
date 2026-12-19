// Generated from protocol/specs/src/client/fault-words.json; do not edit.
// Regenerate: make generate (codegen/lib/fault_words/rust.ml)
// What every SDK says of the fault, in the words of protocol/specs/src/client/fault-words.json.
impl fmt::Display for Fault {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self.reason {
            FrameRefusalReason::Lacks => write!(f, "it has no `{}`", self.member),
            FrameRefusalReason::Malformed => {
                if self.member.is_empty() {
                    f.write_str("it is malformed")
                } else {
                    write!(f, "its `{}` is malformed", self.member)
                }
            }
        }
    }
}
