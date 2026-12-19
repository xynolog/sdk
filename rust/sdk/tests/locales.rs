//! The languages registry (protocol/specs/src/locales/registry.json) as this
//! SDK holds it.

mod protocol;

use xynolog::locales::LOCALES;
use xynolog::protocol_data;

#[test]
fn the_languages_are_the_registrys_each_whole_and_in_its_order() {
    let registry =
        protocol_data::locales_registry(&protocol::root()).expect("the registry reads as its type");
    let stated: Vec<_> = registry
        .locales
        .iter()
        .map(|l| {
            (
                l.code.as_str(),
                l.native_name.as_str(),
                l.english_name.as_str(),
            )
        })
        .collect();
    let held: Vec<_> = LOCALES
        .iter()
        .map(|l| (l.code, l.native_name, l.english_name))
        .collect();
    assert_eq!(held, stated);
}
