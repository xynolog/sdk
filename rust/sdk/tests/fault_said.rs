//! What is said of a fault, held to each row of Protocol's table
//! (`generated/fault_said_rows.rs`).

#[path = "generated/fault_said_rows.rs"]
mod rows;

#[test]
fn each_fault_is_said_in_the_words_of_protocols_table() {
    for (fault, said) in rows::rows() {
        assert_eq!(fault.to_string(), said, "{fault:?}");
    }
}
