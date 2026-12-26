(* Generated from protocol/specs/src/identifiers/kinds.json and the kinds' required shapes; do not edit.
   Regenerate: make generate (codegen/lib/identifiers/ocaml.ml) *)

module Resource_id = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ]
        value
    then Ok value
    else Error "Invalid ResourceId"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module Annotation_id = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ]
        value
    then Ok value
    else Error "Invalid AnnotationId"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module Job_id = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ]
        value
    then Ok value
    else Error "Invalid JobId"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module User_id = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (105, 105) ], 1, Some 1);
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (58, 58) ], 1, Some 1);
          Step
            ( [
                (0, 8);
                (14, 31);
                (33, 159);
                (161, 5759);
                (5761, 8191);
                (8203, 8231);
                (8234, 8238);
                (8240, 8286);
                (8288, 12287);
                (12289, 65278);
                (65280, 1114111);
              ],
              1,
              None );
        ]
        value
    then Ok value
    else Error "Invalid UserId"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module Principal_did = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (105, 105) ], 1, Some 1);
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (58, 58) ], 1, Some 1);
          Step ([ (119, 119) ], 1, Some 1);
          Step ([ (101, 101) ], 1, Some 1);
          Step ([ (98, 98) ], 1, Some 1);
          Group
            ( [
                [
                  Step ([ (58, 58) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (46, 46) ], 0, Some 2);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [ Step ([ (46, 46) ], 3, Some 3) ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [ (45, 46); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (37, 37) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                                  Step ([ (48, 57); (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (50, 50) ], 1, Some 1);
                                  Step
                                    ([ (48, 57); (65, 67); (70, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (51, 51) ], 1, Some 1);
                                  Step ([ (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (52, 52) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (53, 53) ], 1, Some 1);
                                  Step ([ (66, 69) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (54, 54) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (55, 55) ], 1, Some 1);
                                  Step ([ (66, 68); (70, 70) ], 1, Some 1);
                                ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                ];
              ],
              1,
              None );
          Step ([ (58, 58) ], 1, Some 1);
          Group
            ( [
                [
                  Step ([ (117, 117) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                  Step ([ (101, 101) ], 1, Some 1);
                  Step ([ (114, 114) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                ];
                [
                  Step ([ (97, 97) ], 1, Some 1);
                  Step ([ (103, 103) ], 1, Some 1);
                  Step ([ (101, 101) ], 1, Some 1);
                  Step ([ (110, 110) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                ];
              ],
              1,
              Some 1 );
          Step ([ (58, 58) ], 1, Some 1);
          Group
            ( [
                [
                  Step
                    ( [
                        (33, 33);
                        (39, 42);
                        (45, 46);
                        (48, 57);
                        (65, 90);
                        (95, 95);
                        (97, 122);
                        (126, 126);
                      ],
                      1,
                      Some 1 );
                ];
                [
                  Step ([ (37, 37) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                          Step ([ (48, 57); (65, 70) ], 1, Some 1);
                        ];
                        [
                          Step ([ (50, 50) ], 1, Some 1);
                          Step
                            ( [ (48, 48); (50, 54); (66, 67); (70, 70) ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (51, 51) ], 1, Some 1);
                          Step ([ (65, 70) ], 1, Some 1);
                        ];
                        [
                          Step ([ (52, 52) ], 1, Some 1);
                          Step ([ (48, 48) ], 1, Some 1);
                        ];
                        [
                          Step ([ (53, 53) ], 1, Some 1);
                          Step ([ (66, 69) ], 1, Some 1);
                        ];
                        [
                          Step ([ (54, 54) ], 1, Some 1);
                          Step ([ (48, 48) ], 1, Some 1);
                        ];
                        [
                          Step ([ (55, 55) ], 1, Some 1);
                          Step ([ (66, 68); (70, 70) ], 1, Some 1);
                        ];
                      ],
                      1,
                      Some 1 );
                ];
              ],
              1,
              Some 1 );
          Step
            ( [
                (33, 33);
                (39, 42);
                (45, 46);
                (48, 57);
                (65, 90);
                (95, 95);
                (97, 122);
                (126, 126);
              ],
              0,
              None );
          Group
            ( [
                [
                  Step ([ (37, 37) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                          Step ([ (48, 57); (65, 70) ], 1, Some 1);
                        ];
                        [
                          Step ([ (50, 50) ], 1, Some 1);
                          Step
                            ( [ (48, 48); (50, 54); (66, 67); (70, 70) ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (51, 51) ], 1, Some 1);
                          Step ([ (65, 70) ], 1, Some 1);
                        ];
                        [
                          Step ([ (52, 52) ], 1, Some 1);
                          Step ([ (48, 48) ], 1, Some 1);
                        ];
                        [
                          Step ([ (53, 53) ], 1, Some 1);
                          Step ([ (66, 69) ], 1, Some 1);
                        ];
                        [
                          Step ([ (54, 54) ], 1, Some 1);
                          Step ([ (48, 48) ], 1, Some 1);
                        ];
                        [
                          Step ([ (55, 55) ], 1, Some 1);
                          Step ([ (66, 68); (70, 70) ], 1, Some 1);
                        ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [
                        (33, 33);
                        (39, 42);
                        (45, 46);
                        (48, 57);
                        (65, 90);
                        (95, 95);
                        (97, 122);
                        (126, 126);
                      ],
                      0,
                      None );
                ];
              ],
              0,
              None );
        ]
        value
    then Ok value
    else Error "Invalid PrincipalDid"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module Kb_did = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (105, 105) ], 1, Some 1);
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (58, 58) ], 1, Some 1);
          Step ([ (119, 119) ], 1, Some 1);
          Step ([ (101, 101) ], 1, Some 1);
          Step ([ (98, 98) ], 1, Some 1);
          Group
            ( [
                [
                  Step ([ (58, 58) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (46, 46) ], 0, Some 2);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [ Step ([ (46, 46) ], 3, Some 3) ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [ (45, 46); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (37, 37) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                                  Step ([ (48, 57); (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (50, 50) ], 1, Some 1);
                                  Step
                                    ([ (48, 57); (65, 67); (70, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (51, 51) ], 1, Some 1);
                                  Step ([ (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (52, 52) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (53, 53) ], 1, Some 1);
                                  Step ([ (66, 69) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (54, 54) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (55, 55) ], 1, Some 1);
                                  Step ([ (66, 68); (70, 70) ], 1, Some 1);
                                ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                ];
              ],
              1,
              None );
        ]
        value
    then Ok value
    else Error "Invalid KbDid"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module Conversation_id = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Group
            ( [
                [ Step ([ (45, 45); (48, 57); (95, 95); (97, 122) ], 1, Some 2) ];
                [
                  Group
                    ( [
                        [
                          Step
                            ( [
                                (45, 45);
                                (48, 57);
                                (95, 95);
                                (98, 98);
                                (100, 109);
                                (111, 111);
                                (113, 122);
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                              2,
                              Some 2 );
                        ];
                        [
                          Step ([ (97, 97) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 116);
                                        (118, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (117, 117) ], 1, Some 1);
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 119);
                                        (121, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (99, 99) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 110);
                                        (112, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (111, 111) ], 1, Some 1);
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 109);
                                        (111, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (110, 110) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 116);
                                        (118, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (117, 117) ], 1, Some 1);
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 107);
                                        (109, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (112, 112) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 113);
                                        (115, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (114, 114) ], 1, Some 1);
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 109);
                                        (111, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                      ],
                      1,
                      Some 1 );
                ];
                [
                  Group
                    ( [
                        [
                          Step
                            ( [
                                (45, 45);
                                (48, 57);
                                (95, 95);
                                (97, 98);
                                (100, 107);
                                (109, 122);
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                              3,
                              Some 3 );
                        ];
                        [
                          Step ([ (99, 99) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 110);
                                        (112, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      2,
                                      Some 2 );
                                ];
                                [
                                  Step ([ (111, 111) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 108);
                                                (110, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (109, 109) ], 1, Some 1);
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 48);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (108, 108) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 111);
                                        (113, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      2,
                                      Some 2 );
                                ];
                                [
                                  Step ([ (112, 112) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 115);
                                                (117, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (116, 116) ], 1, Some 1);
                                          Step
                                            ( [ (45, 45); (95, 95); (97, 122) ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                      ],
                      1,
                      Some 1 );
                ];
                [
                  Step ([ (45, 45); (48, 57); (95, 95); (97, 122) ], 5, Some 128);
                ];
              ],
              1,
              Some 1 );
        ]
        value
    then Ok value
    else Error "Invalid ConversationId"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module Turn_id = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ]
        value
    then Ok value
    else Error "Invalid TurnId"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module Run_id = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ]
        value
    then Ok value
    else Error "Invalid RunId"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end

module Call_id = struct
  type t = string

  let of_string value =
    if
      Pattern.matches
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ]
        value
    then Ok value
    else Error "Invalid CallId"

  let to_string value = value
  let compare = String.compare
  let equal = String.equal
end
