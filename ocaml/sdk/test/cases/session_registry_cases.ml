(* Generated from protocol/specs/src/session/registry-cases.json; do not edit.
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

type by = Sign_out | Removal

let by_value = function
  | (Sign_out : by) -> "signOut"
  | (Removal : by) -> "removal"

let by_json v = `String (by_value v)

type forgets_item = {
  why : string;
  by : by;
  registered : string list;
  stored : string list;
  active : string option;
  forgets : string;
  refused : bool;
  registered_after : string list;
  stored_after : string list;
  active_after : string option;
}

let forgets_item_json (r : forgets_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("by", by_json r.by);
         Option.Some
           ( "registered",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.registered );
         Option.Some
           ( "stored",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.stored );
         Option.Some
           ( "active",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.active );
         Option.Some ("forgets", (fun s -> `String s) r.forgets);
         Option.Some ("refused", (fun b -> `Bool b) r.refused);
         Option.Some
           ( "registeredAfter",
             (fun l -> `List (List.map (fun s -> `String s) l))
               r.registered_after );
         Option.Some
           ( "storedAfter",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.stored_after
           );
         Option.Some
           ( "activeAfter",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.active_after );
       ])

type written_elsewhere_item = {
  why : string;
  registered : string list;
  stored : string list;
  active : string option;
  registered_then : string list;
  stored_then : string list;
  active_then : string option;
  rewritten : string list;
  registered_after : string list;
  active_after : string option;
  session_after : bool;
}

let written_elsewhere_item_json (r : written_elsewhere_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some
           ( "registered",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.registered );
         Option.Some
           ( "stored",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.stored );
         Option.Some
           ( "active",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.active );
         Option.Some
           ( "registeredThen",
             (fun l -> `List (List.map (fun s -> `String s) l))
               r.registered_then );
         Option.Some
           ( "storedThen",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.stored_then );
         Option.Some
           ( "activeThen",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.active_then );
         Option.Some
           ( "rewritten",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.rewritten );
         Option.Some
           ( "registeredAfter",
             (fun l -> `List (List.map (fun s -> `String s) l))
               r.registered_after );
         Option.Some
           ( "activeAfter",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.active_after );
         Option.Some ("sessionAfter", (fun b -> `Bool b) r.session_after);
       ])

type open_written_elsewhere_item = {
  why : string;
  open_ : Yojson.Safe.t list;
  written : string option;
  shown : string list;
}

let open_written_elsewhere_item_json (r : open_written_elsewhere_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("open", (fun l -> `List (List.map Fun.id l)) r.open_);
         Option.Some
           ( "written",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.written );
         Option.Some
           ("shown", (fun l -> `List (List.map (fun s -> `String s) l)) r.shown);
       ])

type viewed_written_elsewhere_item = {
  why : string;
  viewed : string option;
  written : string option;
  viewed_after : string option;
}

let viewed_written_elsewhere_item_json (r : viewed_written_elsewhere_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some
           ( "viewed",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.viewed );
         Option.Some
           ( "written",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.written );
         Option.Some
           ( "viewedAfter",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.viewed_after );
       ])

type t = {
  comment : string;
  cases : cases_item list;
  open_resource_order : open_resource_order_item list;
  activations : activations_item list;
  forgets : forgets_item list;
  written_elsewhere : written_elsewhere_item list;
  open_written_elsewhere : open_written_elsewhere_item list;
  viewed_written_elsewhere : viewed_written_elsewhere_item list;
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
         Option.Some
           ("forgets", (fun l -> `List (List.map forgets_item_json l)) r.forgets);
         Option.Some
           ( "writtenElsewhere",
             (fun l -> `List (List.map written_elsewhere_item_json l))
               r.written_elsewhere );
         Option.Some
           ( "openWrittenElsewhere",
             (fun l -> `List (List.map open_written_elsewhere_item_json l))
               r.open_written_elsewhere );
         Option.Some
           ( "viewedWrittenElsewhere",
             (fun l -> `List (List.map viewed_written_elsewhere_item_json l))
               r.viewed_written_elsewhere );
       ])

let table : t =
  ({
     comment =
       "When a registry of knowledge bases takes two endpoints for one place: \
        the rule its sign-in looks up the entries at an address by, before the \
        did the knowledge base reports decides which of them is signed in; for \
        the order a registry shows the resources open in a knowledge base in; \
        for what activating a knowledge base does; for what signing out of one \
        and removing one do; and for what a registry does when another context \
        writes what it keeps. Every SDK runs every case of the seven tables \
        against its registry's own rule, and fails on a difference. A gateway \
        is one place with another when the two have one origin, as \
        definitions/tables/session/gateway_url_cases.ml makes it: the same \
        protocol, the same host once each is put in lowercase, and the same \
        port. An entry at another origin is another place, though only the \
        protocol differs: the session would talk to the entry's address, which \
        the sign-in's read never proved. A knowledge base the host process has \
        loaded is the place its id names. A gateway and a loaded knowledge \
        base are never one place. READING A CASE. In `cases`, `one` and \
        `other` are each a KbEndpoint \
        (definitions/schemas/components/schemas/kb_endpoint.ml), and \
        `samePlace` whether a registry takes them for one place. In \
        `openResourceOrder`, `open` is a list of open resources as a registry \
        keeps them (definitions/tables/session/stored.ml's `openResource`), \
        and `shown` the ids of the same resources in the order a registry \
        shows them: by place, and two in one place by when each was opened, \
        first first. In `activations`, `registered` is the ids of the entries \
        a registry holds and `active` the one it holds active, or null; \
        `activates` is the id it is asked to activate; `refused` whether it \
        refuses, with the SDK's own error naming the id; and `activeAfter` \
        what it holds active after, and keeps under `activeKey`. A registry \
        activates only a knowledge base it holds an entry of: an id is all it \
        is given, and an entry is an address and a session, which only a \
        sign-in brings. Asked for any other, it refuses, and changes nothing \
        it holds or keeps. In `forgets`, `by` is how a knowledge base is \
        forgotten: `signOut`, the registry signing out of it, or `removal`, \
        the registry removing it. Before each row, storage holds an entry of \
        each id of `registered` under `knowledgeBasesKey`, a sign-in stored \
        for each id of `stored` under `sessionKeyPrefix` and the id, and \
        `active` under `activeKey`, and the registry is made over it; \
        `forgets` is the id it is asked to forget, `refused` whether it \
        refuses, with the SDK's own error naming the id, and \
        `registeredAfter`, `storedAfter` and `activeAfter` what it holds and \
        keeps after. A registry forgets a knowledge base it holds an entry of, \
        or one a sign-in is stored for though it holds no entry of it, as \
        another context's removal or a write cut short can leave one: that \
        sign-in is forgotten as any is, so no credential stays stored for want \
        of an entry. A sign-out leaves the entry, and a removal takes it. Each \
        sign-in a row forgets, an id of `stored` that is not of `storedAfter`, \
        is revoked at its issuer, by a removal as by a sign-out, in the \
        background and as a best effort \
        (definitions/tables/client/surface.ml's registry module), so that no \
        credential nobody holds stays live at its issuer. Asked to forget an \
        id it holds no entry of and no sign-in is stored for, it refuses, and \
        changes nothing it holds or keeps: the id names nothing, so the call \
        is its caller's mistake, as an activation of it is. WRITTEN ELSEWHERE. \
        More than one context can write one storage \
        (definitions/tables/client/surface.ml's `storage`), and a registry \
        hears each write another context makes through the storage's \
        `subscribe`; where a storage has no `subscribe`, no other context \
        writes and none of this arises. The active knowledge base is each \
        registry's own: what another context keeps under `activeKey` is the \
        one a registry made after it starts with, and a registry made before \
        it keeps its own. Everything else it keeps is one for every context. \
        In `writtenElsewhere`, before each row storage holds an entry of each \
        id of `registered` under `knowledgeBasesKey`, a sign-in stored for \
        each id of `stored`, and `active` under `activeKey`, and the registry \
        is made over it, with its session of `active` open when a sign-in is \
        stored for it. Another context then leaves `registeredThen`, \
        `storedThen` and `activeThen` in storage, writing each key that \
        changes, and writes anew the sign-in of each id of `rewritten`. Once \
        the registry has done what it does in answer, `registeredAfter` is \
        what it holds, `activeAfter` the one it holds active, and \
        `sessionAfter` whether it holds a session of it. A registry holds the \
        knowledge bases storage holds. When the one it holds active is gone, \
        it activates the first left, or none, as its own removal of it does, \
        and keeps that under `activeKey`. When the active one's sign-in is \
        gone, its session ends and it stays active with none, as its own \
        sign-out leaves it. When a sign-in is stored for the active one and it \
        holds no session of it, it opens one over that sign-in. A sign-in \
        written anew under the one its session holds leaves the session as it \
        is: what its client keeps is \
        definitions/tables/session/persisted_cases.ml's `crossTab`. Another \
        context's writes of the other knowledge bases' sign-ins, and of \
        `activeKey`, change nothing it holds, and it writes nothing in answer \
        to them. In `openWrittenElsewhere`, before each row storage holds \
        `open` for kb-a under `openResourcesByKbKey`, and kb-a is registered, \
        signed in to and active; another context then writes `written` under \
        that key, or deletes it when `written` is null, and `shown` is the ids \
        the registry then shows as open in kb-a, in the order \
        `openResourceOrder` says. In `viewedWrittenElsewhere`, the same holds \
        of `viewed`, the resource last viewed in kb-a, kept under \
        `lastViewedResourceByKbKey`, and `viewedAfter`, the one the registry \
        then holds as last viewed there, or null for none. What another \
        context writes is what the registry then holds, as it would read it at \
        its start; text that does not read as what the key keeps, and a \
        deletion, leave what it holds as it is.";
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
     forgets =
       [
         ({
            why =
              "an id the registry holds an entry of is signed out of: its \
               stored sign-in goes, and its entry stays";
            by = (Sign_out : by);
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            forgets = "kb-b";
            refused = false;
            registered_after = [ "kb-a"; "kb-b" ];
            stored_after = [ "kb-a" ];
            active_after = Some "kb-a";
          }
           : forgets_item);
         ({
            why =
              "an entry with no sign-in stored is signed out of without a \
               refusal: there is nothing to forget, and its entry stays";
            by = (Sign_out : by);
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a" ];
            active = Some "kb-a";
            forgets = "kb-b";
            refused = false;
            registered_after = [ "kb-a"; "kb-b" ];
            stored_after = [ "kb-a" ];
            active_after = Some "kb-a";
          }
           : forgets_item);
         ({
            why =
              "a sign-in stored for an id the registry holds no entry of is \
               signed out of: no credential stays stored for want of an entry";
            by = (Sign_out : by);
            registered = [ "kb-a" ];
            stored = [ "kb-a"; "kb-gone" ];
            active = Some "kb-a";
            forgets = "kb-gone";
            refused = false;
            registered_after = [ "kb-a" ];
            stored_after = [ "kb-a" ];
            active_after = Some "kb-a";
          }
           : forgets_item);
         ({
            why =
              "an id the registry holds no entry of, with no sign-in stored \
               for it, is refused, and nothing changes";
            by = (Sign_out : by);
            registered = [ "kb-a" ];
            stored = [ "kb-a" ];
            active = Some "kb-a";
            forgets = "kb-gone";
            refused = true;
            registered_after = [ "kb-a" ];
            stored_after = [ "kb-a" ];
            active_after = Some "kb-a";
          }
           : forgets_item);
         ({
            why =
              "a registry that holds nothing, over a storage with no sign-in, \
               refuses every id";
            by = (Sign_out : by);
            registered = [];
            stored = [];
            active = None;
            forgets = "kb-a";
            refused = true;
            registered_after = [];
            stored_after = [];
            active_after = None;
          }
           : forgets_item);
         ({
            why =
              "an id the registry holds an entry of is removed: its entry \
               goes, and its stored sign-in with it";
            by = (Removal : by);
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            forgets = "kb-b";
            refused = false;
            registered_after = [ "kb-a" ];
            stored_after = [ "kb-a" ];
            active_after = Some "kb-a";
          }
           : forgets_item);
         ({
            why =
              "a sign-in stored for an id the registry holds no entry of goes \
               when that id is removed";
            by = (Removal : by);
            registered = [ "kb-a" ];
            stored = [ "kb-a"; "kb-gone" ];
            active = Some "kb-a";
            forgets = "kb-gone";
            refused = false;
            registered_after = [ "kb-a" ];
            stored_after = [ "kb-a" ];
            active_after = Some "kb-a";
          }
           : forgets_item);
         ({
            why =
              "an id the registry holds no entry of, with no sign-in stored \
               for it, is refused, and nothing changes";
            by = (Removal : by);
            registered = [ "kb-a" ];
            stored = [ "kb-a" ];
            active = Some "kb-a";
            forgets = "kb-gone";
            refused = true;
            registered_after = [ "kb-a" ];
            stored_after = [ "kb-a" ];
            active_after = Some "kb-a";
          }
           : forgets_item);
       ];
     written_elsewhere =
       [
         ({
            why =
              "another context registers a knowledge base: the registry holds \
               it, and its session goes on";
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            registered_then = [ "kb-a"; "kb-b"; "kb-c" ];
            stored_then = [ "kb-a"; "kb-b"; "kb-c" ];
            active_then = Some "kb-a";
            rewritten = [];
            registered_after = [ "kb-a"; "kb-b"; "kb-c" ];
            active_after = Some "kb-a";
            session_after = true;
          }
           : written_elsewhere_item);
         ({
            why =
              "another context removes a knowledge base not active here: the \
               registry no longer holds it, and its session goes on";
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            registered_then = [ "kb-a" ];
            stored_then = [ "kb-a" ];
            active_then = Some "kb-a";
            rewritten = [];
            registered_after = [ "kb-a" ];
            active_after = Some "kb-a";
            session_after = true;
          }
           : written_elsewhere_item);
         ({
            why =
              "another context removes the one active here: the registry \
               activates the first left, as its own removal does, and opens \
               its session";
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            registered_then = [ "kb-b" ];
            stored_then = [ "kb-b" ];
            active_then = Some "kb-b";
            rewritten = [];
            registered_after = [ "kb-b" ];
            active_after = Some "kb-b";
            session_after = true;
          }
           : written_elsewhere_item);
         ({
            why =
              "another context removes the last knowledge base: none is \
               active, and no session is held";
            registered = [ "kb-a" ];
            stored = [ "kb-a" ];
            active = Some "kb-a";
            registered_then = [];
            stored_then = [];
            active_then = None;
            rewritten = [];
            registered_after = [];
            active_after = None;
            session_after = false;
          }
           : written_elsewhere_item);
         ({
            why =
              "another context activates another knowledge base: the active \
               one is each registry's own, and stays";
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            registered_then = [ "kb-a"; "kb-b" ];
            stored_then = [ "kb-a"; "kb-b" ];
            active_then = Some "kb-b";
            rewritten = [];
            registered_after = [ "kb-a"; "kb-b" ];
            active_after = Some "kb-a";
            session_after = true;
          }
           : written_elsewhere_item);
         ({
            why =
              "another context signs out of the one active here: its session \
               ends, and it stays active with none, as its own sign-out leaves \
               it";
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            registered_then = [ "kb-a"; "kb-b" ];
            stored_then = [ "kb-b" ];
            active_then = Some "kb-a";
            rewritten = [];
            registered_after = [ "kb-a"; "kb-b" ];
            active_after = Some "kb-a";
            session_after = false;
          }
           : written_elsewhere_item);
         ({
            why =
              "another context signs in to the one active here, which has no \
               session: the registry opens one over that sign-in";
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-b" ];
            active = Some "kb-a";
            registered_then = [ "kb-a"; "kb-b" ];
            stored_then = [ "kb-a"; "kb-b" ];
            active_then = Some "kb-a";
            rewritten = [];
            registered_after = [ "kb-a"; "kb-b" ];
            active_after = Some "kb-a";
            session_after = true;
          }
           : written_elsewhere_item);
         ({
            why =
              "another context writes anew the sign-in the active session \
               holds: the session goes on";
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            registered_then = [ "kb-a"; "kb-b" ];
            stored_then = [ "kb-a"; "kb-b" ];
            active_then = Some "kb-a";
            rewritten = [ "kb-a" ];
            registered_after = [ "kb-a"; "kb-b" ];
            active_after = Some "kb-a";
            session_after = true;
          }
           : written_elsewhere_item);
         ({
            why =
              "another context signs out of a knowledge base not active here: \
               nothing the registry holds changes";
            registered = [ "kb-a"; "kb-b" ];
            stored = [ "kb-a"; "kb-b" ];
            active = Some "kb-a";
            registered_then = [ "kb-a"; "kb-b" ];
            stored_then = [ "kb-a" ];
            active_then = Some "kb-a";
            rewritten = [];
            registered_after = [ "kb-a"; "kb-b" ];
            active_after = Some "kb-a";
            session_after = true;
          }
           : written_elsewhere_item);
       ];
     open_written_elsewhere =
       [
         ({
            why = "another context opens a resource: the registry shows it open";
            open_ =
              [
                `Assoc
                  [
                    ("id", `String "res-a");
                    ("name", `String "Resource a");
                    ("openedAt", `Int 1000);
                    ("order", `Int 0);
                  ];
              ];
            written =
              Some
                "{\"kb-a\":[{\"id\":\"res-a\",\"name\":\"Resource \
                 a\",\"openedAt\":1000,\"order\":0},{\"id\":\"res-b\",\"name\":\"Resource \
                 b\",\"openedAt\":2000,\"order\":1}]}";
            shown = [ "res-a"; "res-b" ];
          }
           : open_written_elsewhere_item);
         ({
            why =
              "another context closes a resource: the registry no longer shows \
               it";
            open_ =
              [
                `Assoc
                  [
                    ("id", `String "res-a");
                    ("name", `String "Resource a");
                    ("openedAt", `Int 1000);
                    ("order", `Int 0);
                  ];
                `Assoc
                  [
                    ("id", `String "res-b");
                    ("name", `String "Resource b");
                    ("openedAt", `Int 2000);
                    ("order", `Int 1);
                  ];
              ];
            written =
              Some
                "{\"kb-a\":[{\"id\":\"res-a\",\"name\":\"Resource \
                 a\",\"openedAt\":1000,\"order\":0}]}";
            shown = [ "res-a" ];
          }
           : open_written_elsewhere_item);
         ({
            why =
              "text that does not read as what the key keeps leaves what the \
               registry shows as it is";
            open_ =
              [
                `Assoc
                  [
                    ("id", `String "res-a");
                    ("name", `String "Resource a");
                    ("openedAt", `Int 1000);
                    ("order", `Int 0);
                  ];
              ];
            written = Some "not json";
            shown = [ "res-a" ];
          }
           : open_written_elsewhere_item);
         ({
            why =
              "another context deleting the key leaves what the registry shows \
               as it is";
            open_ =
              [
                `Assoc
                  [
                    ("id", `String "res-a");
                    ("name", `String "Resource a");
                    ("openedAt", `Int 1000);
                    ("order", `Int 0);
                  ];
              ];
            written = None;
            shown = [ "res-a" ];
          }
           : open_written_elsewhere_item);
       ];
     viewed_written_elsewhere =
       [
         ({
            why =
              "another context views a resource: the registry holds it as last \
               viewed";
            viewed = Some "res-a";
            written = Some "{\"kb-a\":\"res-b\"}";
            viewed_after = Some "res-b";
          }
           : viewed_written_elsewhere_item);
         ({
            why =
              "text that does not read as what the key keeps leaves what the \
               registry holds as it is";
            viewed = Some "res-a";
            written = Some "[]";
            viewed_after = Some "res-a";
          }
           : viewed_written_elsewhere_item);
         ({
            why =
              "another context deleting the key leaves what the registry holds \
               as it is";
            viewed = Some "res-a";
            written = None;
            viewed_after = Some "res-a";
          }
           : viewed_written_elsewhere_item);
       ];
   }
    : t)
