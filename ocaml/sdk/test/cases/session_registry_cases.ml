(* Generated from protocol/specs/src/session/registry-cases.json. Do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type cases_item = {
  why : string;
  one : Yojson.Safe.t;
  other : Yojson.Safe.t;
  same_place : bool;
}

let cases_item_json (r : cases_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("one", Fun.id r.one);
         Option.Some ("other", Fun.id r.other);
         Option.Some ("samePlace", (fun b -> `Bool b) r.same_place);
       ])

type open_resource_order_item = {
  why : string;
  open_ : Yojson.Safe.t list;
  shown : string list;
}

let open_resource_order_item_json (r : open_resource_order_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("open", (fun l -> `List (List.map Fun.id l)) r.open_);
         Option.Some
           ("shown", (fun l -> `List (List.map (fun s -> `String s) l)) r.shown);
       ])

type activations_item = {
  why : string;
  registered : string list;
  active : string option;
  activates : string;
  refused : bool;
  active_after : string option;
}

let activations_item_json (r : activations_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some
           ( "registered",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.registered );
         Option.Some
           ( "active",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.active );
         Option.Some ("activates", (fun s -> `String s) r.activates);
         Option.Some ("refused", (fun b -> `Bool b) r.refused);
         Option.Some
           ( "activeAfter",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.active_after );
       ])

type t = {
  comment : string;
  cases : cases_item list;
  open_resource_order : open_resource_order_item list;
  activations : activations_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("cases", (fun l -> `List (List.map cases_item_json l)) r.cases);
         Option.Some
           ( "openResourceOrder",
             (fun l -> `List (List.map open_resource_order_item_json l))
               r.open_resource_order );
         Option.Some
           ( "activations",
             (fun l -> `List (List.map activations_item_json l)) r.activations
           );
       ])

let table : t =
  ({
     comment =
       "AUTHORITY for when a registry of knowledge bases takes two endpoints \
        for one place: the rule its sign-in looks up the entries at an address \
        by, before the did the knowledge base reports decides which of them is \
        signed in; for the order a registry shows the resources open in a \
        knowledge base in; and for what activating a knowledge base does. \
        Every SDK runs every case of the three tables against its registry's \
        own rule, and fails on a difference. A gateway is one place with \
        another when the two have one origin, as \
        specs/src/session/gateway-url-cases.json makes it: the same protocol, \
        the same host once each is put in lowercase, and the same port. An \
        entry at another origin is another place, though only the protocol \
        differs: the session would talk to the entry's address, which the \
        sign-in's read never proved. A knowledge base the host process has \
        loaded is the place its id names. A gateway and a loaded knowledge \
        base are never one place. READING A CASE. In `cases`, `one` and \
        `other` are each a KbEndpoint (components/schemas/KbEndpoint.json), \
        and `samePlace` whether a registry takes them for one place. In \
        `openResourceOrder`, `open` is a list of open resources as a registry \
        keeps them (specs/src/session/stored.json's `openResource`), and \
        `shown` the ids of the same resources in the order a registry shows \
        them: by place, and two in one place by when each was opened, first \
        first. In `activations`, `registered` is the ids of the entries a \
        registry holds and `active` the one it holds active, or null; \
        `activates` is the id it is asked to activate; `refused` whether it \
        refuses, with the SDK's own error naming the id; and `activeAfter` \
        what it holds active after, and keeps under `activeKey`. A registry \
        activates only a knowledge base it holds an entry of: an id is all it \
        is given, and an entry is an address and a session, which only a \
        sign-in brings. Asked for any other, it refuses, and changes nothing \
        it holds or keeps.";
     cases =
       [
         ({
            why = "the same protocol, host and port is one place";
            one =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "kb.example.org");
                  ("port", `Int 443);
                  ("protocol", `String "https");
                ];
            other =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "kb.example.org");
                  ("port", `Int 443);
                  ("protocol", `String "https");
                ];
            same_place = true;
          }
           : cases_item);
         ({
            why =
              "another protocol is another place, though the host and the port \
               are the same";
            one =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "kb.example.org");
                  ("port", `Int 4000);
                  ("protocol", `String "http");
                ];
            other =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "kb.example.org");
                  ("port", `Int 4000);
                  ("protocol", `String "https");
                ];
            same_place = false;
          }
           : cases_item);
         ({
            why = "another host is another place";
            one =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "kb.example.org");
                  ("port", `Int 443);
                  ("protocol", `String "https");
                ];
            other =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "kb.example.net");
                  ("port", `Int 443);
                  ("protocol", `String "https");
                ];
            same_place = false;
          }
           : cases_item);
         ({
            why = "another port is another place";
            one =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "localhost");
                  ("port", `Int 4000);
                  ("protocol", `String "http");
                ];
            other =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "localhost");
                  ("port", `Int 4001);
                  ("protocol", `String "http");
                ];
            same_place = false;
          }
           : cases_item);
         ({
            why =
              "a host written in other letter case is the same host: the \
               origin puts it in lowercase";
            one =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "KB.Example.org");
                  ("port", `Int 443);
                  ("protocol", `String "https");
                ];
            other =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "kb.example.org");
                  ("port", `Int 443);
                  ("protocol", `String "https");
                ];
            same_place = true;
          }
           : cases_item);
         ({
            why = "a loaded knowledge base is the place its id names";
            one = `Assoc [ ("kind", `String "local"); ("kbId", `String "kb-a") ];
            other =
              `Assoc [ ("kind", `String "local"); ("kbId", `String "kb-a") ];
            same_place = true;
          }
           : cases_item);
         ({
            why = "another loaded knowledge base is another place";
            one = `Assoc [ ("kind", `String "local"); ("kbId", `String "kb-a") ];
            other =
              `Assoc [ ("kind", `String "local"); ("kbId", `String "kb-b") ];
            same_place = false;
          }
           : cases_item);
         ({
            why = "a gateway and a loaded knowledge base are never one place";
            one =
              `Assoc
                [
                  ("kind", `String "http");
                  ("host", `String "localhost");
                  ("port", `Int 4000);
                  ("protocol", `String "http");
                ];
            other =
              `Assoc
                [ ("kind", `String "local"); ("kbId", `String "localhost") ];
            same_place = false;
          }
           : cases_item);
       ];
     open_resource_order =
       [
         ({
            why =
              "the place each has decides, though they were opened the other \
               way round";
            open_ =
              [
                `Assoc
                  [
                    ("id", `String "opened-first");
                    ("name", `String "Opened first");
                    ("openedAt", `Int 1000);
                    ("order", `Int 1);
                  ];
                `Assoc
                  [
                    ("id", `String "opened-second");
                    ("name", `String "Opened second");
                    ("openedAt", `Int 2000);
                    ("order", `Int 0);
                  ];
              ];
            shown = [ "opened-second"; "opened-first" ];
          }
           : open_resource_order_item);
         ({
            why =
              "two in one place are shown by when each was opened, first first";
            open_ =
              [
                `Assoc
                  [
                    ("id", `String "opened-second");
                    ("name", `String "Opened second");
                    ("openedAt", `Int 2000);
                    ("order", `Int 0);
                  ];
                `Assoc
                  [
                    ("id", `String "opened-first");
                    ("name", `String "Opened first");
                    ("openedAt", `Int 1000);
                    ("order", `Int 0);
                  ];
              ];
            shown = [ "opened-first"; "opened-second" ];
          }
           : open_resource_order_item);
         ({
            why =
              "places decide first and open times only within a place, \
               whatever the order kept";
            open_ =
              [
                `Assoc
                  [
                    ("id", `String "c");
                    ("name", `String "C");
                    ("openedAt", `Int 3000);
                    ("order", `Int 2);
                    ("mediaType", `String "text/plain");
                  ];
                `Assoc
                  [
                    ("id", `String "b");
                    ("name", `String "B");
                    ("openedAt", `Int 5000);
                    ("order", `Int 0);
                    ("storageUri", `String "file://docs/b.md");
                  ];
                `Assoc
                  [
                    ("id", `String "a");
                    ("name", `String "A");
                    ("openedAt", `Int 4000);
                    ("order", `Int 0);
                  ];
                `Assoc
                  [
                    ("id", `String "d");
                    ("name", `String "D");
                    ("openedAt", `Int 1000);
                    ("order", `Int 2);
                  ];
              ];
            shown = [ "a"; "b"; "d"; "c" ];
          }
           : open_resource_order_item);
       ];
     activations =
       [
         ({
            why =
              "an id the registry holds is activated, and kept as the active \
               one";
            registered = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            activates = "kb-b";
            refused = false;
            active_after = Some "kb-b";
          }
           : activations_item);
         ({
            why =
              "an id the registry holds no entry of is refused, and the active \
               knowledge base stays active";
            registered = [ "kb-a" ];
            active = Some "kb-a";
            activates = "kb-gone";
            refused = true;
            active_after = Some "kb-a";
          }
           : activations_item);
         ({
            why =
              "with none active, an id the registry holds no entry of is \
               refused, and none is active after";
            registered = [ "kb-a" ];
            active = None;
            activates = "kb-gone";
            refused = true;
            active_after = None;
          }
           : activations_item);
         ({
            why = "a registry that holds nothing refuses every id";
            registered = [];
            active = None;
            activates = "kb-a";
            refused = true;
            active_after = None;
          }
           : activations_item);
       ];
   }
    : t)
