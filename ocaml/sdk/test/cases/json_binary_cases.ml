(* Generated from protocol/specs/src/json/binary-cases.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type cases_item = { why : string; text : string; bytes : string option }

let cases_item_json (r : cases_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("text", (fun s -> `String s) r.text);
         Option.Some
           ( "bytes",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.bytes );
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
       "The text a `Binary` member (`format: binary`, \
        definitions/schemas/components/schemas/binary.ml) is held as in JSON, \
        which every implementation reads and writes alike. THE RULE. A \
        `Binary` is the base64 of its bytes as RFC 4648 section 4 states it: \
        the standard alphabet (`A` to `Z`, `a` to `z`, `0` to `9`, `+` and \
        `/`), padded with `=` to a whole four characters, the bits a padded \
        last four leaves unused zero, and nothing else, no line break and no \
        white space. A reader reads such a text as the bytes it is, and \
        refuses any other text as malformed: a character of the URL-safe \
        alphabet (`-` or `_`), a text not a whole four, unpadded or padded \
        short, a pad before the last four, and a last four whose unused bits \
        are not zero. A writer writes bytes as exactly that text, so each run \
        of bytes has one text and each text one run of bytes. Every SDK holds \
        a `Binary` as its language's own bytes, and reads and writes it so. A \
        case's `bytes` are in hexadecimal, two digits to a byte in lower case \
        with a space between bytes; a case whose `bytes` is null is a text \
        refused. A case with bytes is both directions: its text is read as its \
        bytes, and its bytes are written as its text.";
     cases =
       [
         ({ why = "no bytes are the empty text"; text = ""; bytes = Some "" }
           : cases_item);
         ({
            why =
              "one byte is two characters and two pads: the last four's unused \
               bits are zero";
            text = "YQ==";
            bytes = Some "61";
          }
           : cases_item);
         ({
            why = "two bytes are three characters and one pad";
            text = "YWI=";
            bytes = Some "61 62";
          }
           : cases_item);
         ({
            why = "three bytes are four characters and no pad";
            text = "YWJj";
            bytes = Some "61 62 63";
          }
           : cases_item);
         ({
            why =
              "a byte that is no UTF-8 text, 0xFF, is the standard alphabet's \
               `/` and its bits";
            text = "/w==";
            bytes = Some "ff";
          }
           : cases_item);
         ({
            why =
              "both of the standard alphabet's last two characters, `+` and \
               `/`, stand for their values 62 and 63";
            text = "+/8=";
            bytes = Some "fb ff";
          }
           : cases_item);
         ({
            why =
              "every value of a byte's range round trips: the lowest, the \
               highest and those beside them";
            text = "AAEC/f7/";
            bytes = Some "00 01 02 fd fe ff";
          }
           : cases_item);
         ({
            why =
              "the URL-safe alphabet's `_` is no character of the standard \
               one, though it stands for 63 there";
            text = "_w==";
            bytes = None;
          }
           : cases_item);
         ({
            why =
              "the URL-safe alphabet's `-` is no character of the standard \
               one, though it stands for 62 there";
            text = "-_8=";
            bytes = None;
          }
           : cases_item);
         ({
            why = "a text unpadded is not a whole four";
            text = "/w";
            bytes = None;
          }
           : cases_item);
         ({
            why =
              "a text unpadded is not a whole four, though it would read as \
               one byte";
            text = "YQ";
            bytes = None;
          }
           : cases_item);
         ({
            why = "a text padded short is not a whole four";
            text = "YQ=";
            bytes = None;
          }
           : cases_item);
         ({
            why =
              "a last four whose unused bits are not zero is not the text its \
               byte is written as";
            text = "YR==";
            bytes = None;
          }
           : cases_item);
         ({
            why = "a pad within the text ends it before its last four";
            text = "YQ==YQ==";
            bytes = None;
          }
           : cases_item);
         ({
            why =
              "a line break is no character of the alphabet, as a MIME text \
               breaks its lines";
            text = "YQ==\n";
            bytes = None;
          }
           : cases_item);
         ({
            why = "white space is no character of the alphabet";
            text = "Y Q==";
            bytes = None;
          }
           : cases_item);
         ({
            why = "a single character is not a whole four";
            text = "a";
            bytes = None;
          }
           : cases_item);
       ];
   }
    : t)
