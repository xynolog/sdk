(* Generated from protocol/specs/src/json/number-cases.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type cases_item = { why : string; read : string; written : string }

let cases_item_json (r : cases_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("read", (fun s -> `String s) r.read);
         Option.Some ("written", (fun s -> `String s) r.written);
       ])

type t = { comment : string; cases : cases_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("cases", (fun l -> `List (List.map cases_item_json l)) r.cases);
       ])

let table : t =
  ({
     comment =
       "The text every implementation writes a number a payload holds as, \
        whatever text it was read as and whether or not it reads it: the cases \
        of the rule contract/TRANSPORT-CONTRACT.md states of a payload's \
        numbers. THE RULE. A `number` member, and a number a payload carries \
        without reading it, as an open extension carries a member it does not \
        name, is read as the IEEE 754 double nearest the text it is read as, \
        and written as ECMA-262's Number::toString writes that double, which \
        is how RFC 8785 (the JSON Canonicalization Scheme) writes a number, in \
        its section 3.2.2.3. So a whole number below 10^21 in magnitude is \
        written as its digits (`3`, not `3.0`), a number of at least 10^-6 and \
        below 10^21 in magnitude as a decimal with no trailing zero (`0.5`, \
        not `0.50`), and any other with an exponent, which has a lower-case \
        `e` and its sign (`1e+21`, `1e-7`). Each is written with the fewest \
        significant digits that read back as the same double, negative zero is \
        written `0`, and a number is written with no `+` sign. The text a \
        number is read as is a JSON number of any spelling. A text that IEEE \
        754's rounding takes past the greatest finite double, to an infinity \
        (`1e400`), is read as no number: the frame that holds it is refused, \
        as definitions/tables/bus/frame_cases.ml states. A text that rounds \
        below the least positive double is read as zero, whatever its exponent \
        (`1e-400`, `1e-9223372036854775809`), and is written `0`. A number no \
        double holds exactly is written as the double nearest it: \
        `9007199254740993` is written `9007199254740992`. An integer past 2^53 \
        in magnitude is so written too: no reader holds one exactly that holds \
        a JSON number as a double, so I-JSON (RFC 7493, its section 2.2) does \
        not count it interoperable, and an implementation that holds a carried \
        integer exactly writes the double nearest it. A CASE is the text a \
        member is `read` as and the text it is `written` as. Each `written` is \
        what ECMA-262's Number::toString writes for the double `read` is \
        (Node's JSON.stringify of JSON.parse of `read`), and the cases include \
        RFC 8785's own samples (its Appendix B). NOT HELD. A member of type \
        `integer` is held by its schema's bounds, and its value is written as \
        its digits. The local rules of \
        definitions/tables/dispatcher/messages.ml (minutes) and \
        definitions/tables/annotations/pdf_locate_cases.ml (a fragment's \
        coordinates) state the text they write themselves, and are not this \
        rule. HOW IT IS RUN. Every SDK reads each case's `read` as a `number` \
        member and writes it back, and reads it again as a member an open \
        payload carries without naming it and writes that payload back, and \
        holds what it writes each time to `written`, byte for byte. Protocol's \
        SDK conformance suite runs them too, in the wire case number-written: \
        it gives each SDK's driver each `read` to emit, as a number its \
        payload names and as one it carries, and holds the request the SDK \
        writes to `written`.";
     cases =
       [
         ({
            why = "a whole number is written as its digits";
            read = "3";
            written = "3";
          }
           : cases_item);
         ({
            why = "a whole number read with a fraction is written as its digits";
            read = "3.0";
            written = "3";
          }
           : cases_item);
         ({
            why =
              "a whole number read with an exponent is written as its digits";
            read = "1E2";
            written = "100";
          }
           : cases_item);
         ({ why = "zero is written as 0"; read = "0"; written = "0" }
           : cases_item);
         ({ why = "negative zero is written as 0"; read = "-0"; written = "0" }
           : cases_item);
         ({
            why = "negative zero read with a fraction is written as 0";
            read = "-0.0";
            written = "0";
          }
           : cases_item);
         ({
            why = "a negative whole number is written with its sign";
            read = "-4";
            written = "-4";
          }
           : cases_item);
         ({
            why =
              "a fraction is written as the shortest decimal that reads back \
               as it";
            read = "0.5";
            written = "0.5";
          }
           : cases_item);
         ({
            why = "a fraction read with a trailing zero is written without it";
            read = "0.50";
            written = "0.5";
          }
           : cases_item);
         ({
            why =
              "a fraction read with a trailing zero is written without it, \
               whatever its whole part";
            read = "91.50";
            written = "91.5";
          }
           : cases_item);
         ({
            why = "0.1 is written as 0.1, not as the 17 digits its double holds";
            read = "0.1";
            written = "0.1";
          }
           : cases_item);
         ({
            why =
              "the double 0.1 and 0.2 add to needs 17 digits to read back as \
               itself";
            read = "0.30000000000000004";
            written = "0.30000000000000004";
          }
           : cases_item);
         ({
            why =
              "a fraction no double holds exactly is written as the shortest \
               decimal that reads back as its double";
            read = "4.35";
            written = "4.35";
          }
           : cases_item);
         ({
            why = "a fraction at 0.001 is written as a decimal";
            read = "0.001";
            written = "0.001";
          }
           : cases_item);
         ({
            why = "a fraction below 0.001 is written as a decimal";
            read = "0.0005";
            written = "0.0005";
          }
           : cases_item);
         ({
            why = "a fraction at 0.0001 is written as a decimal";
            read = "0.0001";
            written = "0.0001";
          }
           : cases_item);
         ({
            why = "a fraction at 0.00001 is written as a decimal";
            read = "0.00001";
            written = "0.00001";
          }
           : cases_item);
         ({
            why =
              "a fraction read with an exponent at or above 0.000001 is \
               written as a decimal";
            read = "2.5e-5";
            written = "0.000025";
          }
           : cases_item);
         ({
            why =
              "0.000001, the least magnitude written as a decimal, is written \
               as a decimal";
            read = "0.000001";
            written = "0.000001";
          }
           : cases_item);
         ({
            why = "0.000001 read with an exponent is written as a decimal";
            read = "1e-6";
            written = "0.000001";
          }
           : cases_item);
         ({
            why = "a number just below 0.000001 is written with an exponent";
            read = "9.999999999999997e-7";
            written = "9.999999999999997e-7";
          }
           : cases_item);
         ({
            why =
              "a number below 0.000001 is written with an exponent, signed, \
               with no leading zero";
            read = "1e-7";
            written = "1e-7";
          }
           : cases_item);
         ({
            why =
              "a number below 0.000001 is written with its digits' point after \
               the first";
            read = "123e-20";
            written = "1.23e-18";
          }
           : cases_item);
         ({
            why =
              "a negative number at or above 0.000001 in magnitude is written \
               as a decimal";
            read = "-0.0000033333333333333333";
            written = "-0.0000033333333333333333";
          }
           : cases_item);
         ({
            why = "a fraction at or above 10^7 is written as a decimal";
            read = "12345678.5";
            written = "12345678.5";
          }
           : cases_item);
         ({
            why = "10^7 is written as its digits";
            read = "1e7";
            written = "10000000";
          }
           : cases_item);
         ({
            why = "10^15 is written as its digits";
            read = "1e15";
            written = "1000000000000000";
          }
           : cases_item);
         ({
            why = "a fraction just below 2^53 is written as a decimal";
            read = "1424953923781206.2";
            written = "1424953923781206.2";
          }
           : cases_item);
         ({
            why = "10^16 is written as its digits";
            read = "1e16";
            written = "10000000000000000";
          }
           : cases_item);
         ({
            why =
              "2^53 - 1, the greatest integer every double reader holds \
               exactly, is written as its digits";
            read = "9007199254740991";
            written = "9007199254740991";
          }
           : cases_item);
         ({
            why = "2^53 is written as its digits";
            read = "9007199254740992";
            written = "9007199254740992";
          }
           : cases_item);
         ({
            why = "a number is read as the double nearest it: 2^53 + 1 is 2^53";
            read = "9007199254740993";
            written = "9007199254740992";
          }
           : cases_item);
         ({
            why = "-2^53 is written as its digits";
            read = "-9007199254740992";
            written = "-9007199254740992";
          }
           : cases_item);
         ({
            why =
              "a whole number below 10^21 is written as digits, the shortest \
               that read back as its double followed by zeros";
            read = "295147905179352830000";
            written = "295147905179352830000";
          }
           : cases_item);
         ({
            why =
              "a whole number below 10^21 read with an exponent is written as \
               its digits";
            read = "1.2345678901234568e20";
            written = "123456789012345680000";
          }
           : cases_item);
         ({
            why = "a whole number just below 10^21 is written as its digits";
            read = "999999999999999700000";
            written = "999999999999999700000";
          }
           : cases_item);
         ({
            why = "the greatest double below 10^21 is written as its digits";
            read = "999999999999999900000";
            written = "999999999999999900000";
          }
           : cases_item);
         ({
            why = "10^21 is written with an exponent, signed";
            read = "1e21";
            written = "1e+21";
          }
           : cases_item);
         ({
            why = "10^21 read with a signed exponent is written with one";
            read = "1e+21";
            written = "1e+21";
          }
           : cases_item);
         ({
            why = "10^21 read as its digits is written with an exponent";
            read = "1000000000000000000000";
            written = "1e+21";
          }
           : cases_item);
         ({
            why =
              "a number above 10^21 is written with an exponent and as many \
               digits as read back as its double";
            read = "9.999999999999997e+22";
            written = "9.999999999999997e+22";
          }
           : cases_item);
         ({
            why =
              "10^23 is written as the shortest digits that read back as its \
               double";
            read = "1e23";
            written = "1e+23";
          }
           : cases_item);
         ({
            why = "the double just above 10^23's is written with 17 digits";
            read = "1.0000000000000001e+23";
            written = "1.0000000000000001e+23";
          }
           : cases_item);
         ({
            why =
              "a large number is written with its digits' point after the first";
            read = "1.5e300";
            written = "1.5e+300";
          }
           : cases_item);
         ({
            why =
              "each of five neighbouring doubles is written as the shortest \
               decimal that reads back as it: the first";
            read = "333333333.3333332";
            written = "333333333.3333332";
          }
           : cases_item);
         ({
            why =
              "each of five neighbouring doubles is written as the shortest \
               decimal that reads back as it: the second";
            read = "333333333.33333325";
            written = "333333333.33333325";
          }
           : cases_item);
         ({
            why =
              "each of five neighbouring doubles is written as the shortest \
               decimal that reads back as it: the third";
            read = "333333333.3333333";
            written = "333333333.3333333";
          }
           : cases_item);
         ({
            why =
              "each of five neighbouring doubles is written as the shortest \
               decimal that reads back as it: the fourth";
            read = "333333333.3333334";
            written = "333333333.3333334";
          }
           : cases_item);
         ({
            why =
              "each of five neighbouring doubles is written as the shortest \
               decimal that reads back as it: the fifth";
            read = "333333333.33333343";
            written = "333333333.33333343";
          }
           : cases_item);
         ({
            why = "the least positive double is written with an exponent";
            read = "5e-324";
            written = "5e-324";
          }
           : cases_item);
         ({
            why =
              "the greatest negative double is written with an exponent and \
               its sign";
            read = "-5e-324";
            written = "-5e-324";
          }
           : cases_item);
         ({
            why =
              "a number that rounds below the least positive double is read as \
               zero, and written as 0";
            read = "1e-400";
            written = "0";
          }
           : cases_item);
         ({
            why =
              "a negative number that rounds below the least positive double \
               is read as negative zero, and written as 0";
            read = "-1e-400";
            written = "0";
          }
           : cases_item);
         ({
            why =
              "a number whose exponent no 64-bit integer holds rounds to zero, \
               and is written as 0";
            read = "1e-9223372036854775809";
            written = "0";
          }
           : cases_item);
         ({
            why =
              "zero with an exponent no 64-bit integer holds is zero, and is \
               written as 0";
            read = "0e9223372036854775808";
            written = "0";
          }
           : cases_item);
         ({
            why = "the greatest double is written with an exponent";
            read = "1.7976931348623157e+308";
            written = "1.7976931348623157e+308";
          }
           : cases_item);
         ({
            why = "the least double is written with an exponent and its sign";
            read = "-1.7976931348623157e+308";
            written = "-1.7976931348623157e+308";
          }
           : cases_item);
       ];
   }
    : t)
