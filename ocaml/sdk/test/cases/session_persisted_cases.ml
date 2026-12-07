(* Generated from protocol/specs/src/session/persisted-cases.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type people_value = { did : string; person_key : string }

let people_value_json (r : people_value) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("did", (fun s -> `String s) r.did);
         Option.Some ("personKey", (fun s -> `String s) r.person_key);
       ])

type keys_item = {
  why : string;
  kb_id : string;
  did : string;
  person_key : string;
  last_event_id_key : string;
  cache_keys : (string * string) list;
}

let keys_item_json (r : keys_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("kbId", (fun s -> `String s) r.kb_id);
         Option.Some ("did", (fun s -> `String s) r.did);
         Option.Some ("personKey", (fun s -> `String s) r.person_key);
         Option.Some ("lastEventIdKey", (fun s -> `String s) r.last_event_id_key);
         Option.Some
           ( "cacheKeys",
             (fun l ->
               `Assoc (List.map (fun (k, v) -> (k, (fun s -> `String s) v)) l))
               r.cache_keys );
       ])

type by = Sign_out | Removal | Sign_in | Expiry | Refusal

let by_value = function
  | (Sign_out : by) -> "signOut"
  | (Removal : by) -> "removal"
  | (Sign_in : by) -> "signIn"
  | (Expiry : by) -> "expiry"
  | (Refusal : by) -> "refusal"

let by_json v = `String (by_value v)

type stored = Expired | Unexpired

let stored_value = function
  | (Expired : stored) -> "expired"
  | (Unexpired : stored) -> "unexpired"

let stored_json v = `String (stored_value v)

type signed_in = Named | Unnamed | None

let signed_in_value = function
  | (Named : signed_in) -> "named"
  | (Unnamed : signed_in) -> "unnamed"
  | (None : signed_in) -> "none"

let signed_in_json v = `String (signed_in_value v)

type removes = Person | Nothing

let removes_value = function
  | (Person : removes) -> "person"
  | (Nothing : removes) -> "nothing"

let removes_json v = `String (removes_value v)

type forget_item = {
  why : string;
  by : by;
  stored : stored option;
  signed_in : signed_in;
  open_ : bool;
  removes : removes;
}

let forget_item_json (r : forget_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("by", by_json r.by);
         Option.map (fun v -> ("stored", stored_json v)) r.stored;
         Option.Some ("signedIn", signed_in_json r.signed_in);
         Option.Some ("open", (fun b -> `Bool b) r.open_);
         Option.Some ("removes", removes_json r.removes);
       ])

type gateway = Names | Unreachable

let gateway_value = function
  | (Names : gateway) -> "names"
  | (Unreachable : gateway) -> "unreachable"

let gateway_json v = `String (gateway_value v)

type first = Kept | Fresh

let first_value = function
  | (Kept : first) -> "kept"
  | (Fresh : first) -> "fresh"

let first_json v = `String (first_value v)

type startup_item = {
  why : string;
  signed_in : signed_in;
  gateway : gateway;
  first : first;
  then_ : first;
  recorded : string option;
  place : string option;
  untouched : bool option;
}

let startup_item_json (r : startup_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some ("signedIn", signed_in_json r.signed_in);
         Option.Some ("gateway", gateway_json r.gateway);
         Option.Some ("first", first_json r.first);
         Option.Some ("then", first_json r.then_);
         Option.Some
           ( "recorded",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.recorded );
         Option.Some
           ( "place",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.place );
         Option.map (fun v -> ("untouched", (fun b -> `Bool b) v)) r.untouched;
       ])

type item_stored = { person_key : string option }

let item_stored_json (r : item_stored) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some
           ( "personKey",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.person_key );
       ])

type cross_tab_item = {
  why : string;
  stored : item_stored option;
  saved : bool;
}

let cross_tab_item_json (r : cross_tab_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some
           ( "stored",
             (function
               | Option.None -> `Null | Option.Some v -> item_stored_json v)
               r.stored );
         Option.Some ("saved", (fun b -> `Bool b) r.saved);
       ])

type in_process_item_stored = { person_key : string option }

let in_process_item_stored_json (r : in_process_item_stored) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some
           ( "personKey",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.person_key );
       ])

type in_process_item = {
  why : string;
  stored : in_process_item_stored option;
  saved : bool;
}

let in_process_item_json (r : in_process_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some
           ( "stored",
             (function
               | Option.None -> `Null
               | Option.Some v -> in_process_item_stored_json v)
               r.stored );
         Option.Some ("saved", (fun b -> `Bool b) r.saved);
       ])

type resume_from_item = {
  why : string;
  frames : string list;
  resumes : string option;
}

let resume_from_item_json (r : resume_from_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("why", (fun s -> `String s) r.why);
         Option.Some
           ( "frames",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.frames );
         Option.Some
           ( "resumes",
             (function
               | Option.None -> `Null | Option.Some v -> (fun s -> `String s) v)
               r.resumes );
       ])

type t = {
  comment : string;
  people : (string * people_value) list;
  keys : keys_item list;
  forget_storage : (string * string) list;
  forget : forget_item list;
  who_am_i : Yojson.Safe.t;
  startup_storage : (string * string) list;
  startup : startup_item list;
  cross_tab : cross_tab_item list;
  in_process : in_process_item list;
  resume_from : resume_from_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "people",
             (fun l ->
               `Assoc (List.map (fun (k, v) -> (k, people_value_json v)) l))
               r.people );
         Option.Some
           ("keys", (fun l -> `List (List.map keys_item_json l)) r.keys);
         Option.Some
           ( "forgetStorage",
             (fun l ->
               `Assoc (List.map (fun (k, v) -> (k, (fun s -> `String s) v)) l))
               r.forget_storage );
         Option.Some
           ("forget", (fun l -> `List (List.map forget_item_json l)) r.forget);
         Option.Some ("whoAmI", Fun.id r.who_am_i);
         Option.Some
           ( "startupStorage",
             (fun l ->
               `Assoc (List.map (fun (k, v) -> (k, (fun s -> `String s) v)) l))
               r.startup_storage );
         Option.Some
           ("startup", (fun l -> `List (List.map startup_item_json l)) r.startup);
         Option.Some
           ( "crossTab",
             (fun l -> `List (List.map cross_tab_item_json l)) r.cross_tab );
         Option.Some
           ( "inProcess",
             (fun l -> `List (List.map in_process_item_json l)) r.in_process );
         Option.Some
           ( "resumeFrom",
             (fun l -> `List (List.map resume_from_item_json l)) r.resume_from
           );
       ])

let table : t =
  ({
     comment =
       "What a client keeps of one person in a SessionStorage, and when it is \
        read, written and deleted, as every SDK must do it. A client keeps the \
        answers of the queries definitions/tables/client/refresh.ml marks \
        `persisted`, and where its stream was, under keys that name the \
        knowledge base and the person the gateway said its token is \
        (definitions/tables/session/stored.ml, `lastEventIdKeyPrefix` and \
        `cacheKeyPrefix`). The person's key is recorded in the stored sign-in \
        (`storedSession`'s `personKey`) once the gateway names them. `people` \
        are the people the parts name, each by a did and the key it makes. \
        `keys`: each row is a knowledge base and a person, and the key of \
        every persisted query, in the order \
        definitions/tables/client/refresh.ml lists them, and of the stream's \
        places; a runner fails unless its persisted queries are exactly those, \
        in that order, and it makes every key. `forget`: what forgetting \
        kb-a's stored sign-in deletes, whichever way it is forgotten. `by` is \
        the way: `signOut`, the registry signing out of kb-a; `removal`, the \
        registry removing kb-a; `signIn`, the registry signing in to kb-a \
        again with a new sign-in, which replaces the stored one (a new sign-in \
        names nobody until its gateway names them, so the person the old one \
        named is forgotten even when the new one turns out to be theirs); \
        `expiry`, kb-a's session renewing its token and the issuer refusing, \
        which forgets the stored sign-in (definitions/tables/session/cases.ml, \
        `startup`), the token it found being `stored`: `expired`, renewed \
        before the gateway is asked, or `unexpired`, renewed once the gateway \
        refuses it; `refusal`, kb-a's session finding its `unexpired` token \
        refused, the issuer renewing it and the gateway refusing the renewed \
        token too, so that the session ends as `session.credential-refused`. \
        Before each row, storage holds every key of `forgetStorage`, and \
        `signedIn` says what kb-a's stored sign-in is: `named`, a sign-in \
        whose personKey is jo's; `unnamed`, one with no personKey; `none`, \
        nothing stored. `open` is whether kb-a is active when its sign-in is \
        forgotten, its client kept for jo when the sign-in names jo; a session \
        that expires or is refused is kb-a's active one, and for `signOut`, \
        `removal` and `signIn` kb-a is registered, and active when `open`. For \
        `signOut`, `removal` and `signIn` a runner may stand in for that \
        client a session whose closing writes a value under jo's `resource` \
        key, as a client closing with a save pending could \
        (contract/CACHE-SEMANTICS.md, B17), because the registry closes the \
        client before it deletes. For `expiry` and `refusal` the client is the \
        registry's own, over a gateway and an issuer that answer as the row \
        says: the session ends while its client is open, and that client \
        writes nothing more, as `crossTab` says, so its closing cannot put \
        back what was deleted. `removes` is `person` when forgetting deletes \
        every key of the person the stored sign-in named on kb-a, the stream's \
        and every persisted query's, whether or not each holds anything, and \
        `nothing` when it deletes none; every other key of `forgetStorage` \
        holds what it held. A runner looks once kb-a's client has closed, so \
        whatever its closing does, no key the row removes holds anything then; \
        after a `signIn` row, kb-a's stored sign-in is the new one. `startup`: \
        a session of kb-a made by a registry over storage that holds \
        `startupStorage`, whose gateway answers who the token is as `gateway` \
        says (`names`: jo, with `whoAmI`; `unreachable`: no answer). A read of \
        a resource the gateway is asked for is answered with that resource \
        named `fresh`. `first` is what the client gives for res-2 when it is \
        asked before the gateway has answered who the token is, and `then` \
        what it gives for res-1 when it is asked after, res-1's scope not \
        having been subscribed to before: `kept`, the value `startupStorage` \
        keeps (given at once, then revalidated as B18 says), or `fresh`, the \
        gateway's answer (nothing kept was read). `recorded` is the personKey \
        the stored sign-in holds once the gateway has answered, null for none. \
        `place` is the event id the stream resumes res-1's scope from when it \
        is subscribed to after the gateway has answered, null for none. \
        `untouched`, where a row states it, is whether, when the client has \
        closed, every key of `startupStorage` holds what it held and no other \
        key under either prefix is there. `crossTab`: kb-a is active, its \
        stored sign-in names jo, and its client, kept for jo, holds a value of \
        res-1 it has not yet written; then another context writes kb-a's \
        stored sign-in as `stored` says (null: deleted; otherwise a sign-in \
        with other tokens whose personKey is the one stated, or which has none \
        for null), and the client closes. `saved` is whether jo's `resource` \
        key then holds the value the client held: a session that sees its \
        stored sign-in deleted, or replaced by a sign-in that does not name \
        its person, discards what it has not written, and writes nothing more; \
        a renewal keeps the person, and changes nothing of what is written. \
        `inProcess`: as `crossTab`, but the change is made in this process, \
        through what holds the session's sign-in: a memory sign-in, apart from \
        the storage the client keeps in, where the SDK builds a keeping \
        session over one; otherwise what holds the registry's sign-in in that \
        storage. `stored` null is the sign-in forgotten through what holds it; \
        a `personKey` of null or another person's is a new sign-in kept in its \
        place, through what holds it; the same person's is the sign-in \
        renewed, with other tokens. `saved` is as for `crossTab`: whatever \
        holds a session's sign-in, the session writes only while it names its \
        person. `resumeFrom`: kb-a is active, its stored sign-in names jo, and \
        its client, kept for jo, holds res-1 and so its scope; the stream \
        delivers `frames` on res-1's scope in order, each an event with the id \
        stated. `resumes` is the event id the stream resumes res-1's scope \
        from when it is next subscribed to, null for none. Only a \
        PersistedEventId \
        (definitions/schemas/components/schemas/persisted_event_id.ml, its \
        pattern and not its prefix alone) is a place: an id with the prefix \
        that the pattern refuses, and an ephemeral id, never become the \
        scope's place, and leave the place before them. Every runner runs all \
        six parts and fails on a difference.";
     people =
       [
         ( "jo",
           ({
              did = "did:web:kb.example.org:users:jo%40example.org";
              person_key = "gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I";
            }
             : people_value) );
         ( "ann",
           ({
              did = "did:web:kb.example.org:users:ann%40example.org";
              person_key = "oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM";
            }
             : people_value) );
       ];
     keys =
       [
         ({
            why =
              "a key with both characters base64url puts where base64 puts + \
               and /, and no padding";
            kb_id = "kb-a";
            did = "did:web:kb.example.org:users:jo%40example.org";
            person_key = "gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I";
            last_event_id_key =
              "xynolog.lastEventId.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I";
            cache_keys =
              [
                ( "resource",
                  "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.resource"
                );
                ( "annotations",
                  "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.annotations"
                );
                ( "annotation",
                  "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.annotation"
                );
                ( "entityTypes",
                  "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.entityTypes"
                );
                ( "tagSchemas",
                  "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.tagSchemas"
                );
              ];
          }
           : keys_item);
         ({
            why =
              "another person on a knowledge base whose id is a UUID: the id \
               is spelled as it is, and the person's key is their own";
            kb_id = "3f2c7a4e-0d1b-4c8e-9a6f-2b5d8e1c7a90";
            did = "did:web:kb.example.org:users:ann%40example.org";
            person_key = "oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM";
            last_event_id_key =
              "xynolog.lastEventId.3f2c7a4e-0d1b-4c8e-9a6f-2b5d8e1c7a90.oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM";
            cache_keys =
              [
                ( "resource",
                  "xynolog.cache.3f2c7a4e-0d1b-4c8e-9a6f-2b5d8e1c7a90.oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM.resource"
                );
                ( "annotations",
                  "xynolog.cache.3f2c7a4e-0d1b-4c8e-9a6f-2b5d8e1c7a90.oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM.annotations"
                );
                ( "annotation",
                  "xynolog.cache.3f2c7a4e-0d1b-4c8e-9a6f-2b5d8e1c7a90.oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM.annotation"
                );
                ( "entityTypes",
                  "xynolog.cache.3f2c7a4e-0d1b-4c8e-9a6f-2b5d8e1c7a90.oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM.entityTypes"
                );
                ( "tagSchemas",
                  "xynolog.cache.3f2c7a4e-0d1b-4c8e-9a6f-2b5d8e1c7a90.oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM.tagSchemas"
                );
              ];
          }
           : keys_item);
       ];
     forget_storage =
       [
         ( "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.resource",
           "{\"version\":1,\"entries\":[]}" );
         ( "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.annotations",
           "{\"version\":1,\"entries\":[]}" );
         ( "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.annotation",
           "{\"version\":1,\"entries\":[]}" );
         ( "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.entityTypes",
           "{\"version\":1,\"entries\":[]}" );
         ( "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.tagSchemas",
           "{\"version\":1,\"entries\":[]}" );
         ( "xynolog.lastEventId.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I",
           "{\"res-1\":\"p-res-1-3\"}" );
         ( "xynolog.cache.kb-a.oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM.resource",
           "{\"version\":1,\"entries\":[]}" );
         ( "xynolog.lastEventId.kb-a.oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM",
           "{\"res-1\":\"p-res-1-4\"}" );
         ( "xynolog.cache.kb-b.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.resource",
           "{\"version\":1,\"entries\":[]}" );
         ( "xynolog.lastEventId.kb-b.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I",
           "{\"res-1\":\"p-res-1-5\"}" );
       ];
     forget =
       [
         ({
            why =
              "a knowledge base with no open client: every key of the person \
               its sign-in names goes, and no other person's, nor theirs on \
               another knowledge base";
            by = (Sign_out : by);
            stored = None;
            signed_in = (Named : signed_in);
            open_ = false;
            removes = (Person : removes);
          }
           : forget_item);
         ({
            why =
              "an open client is closed before anything is deleted, so nothing \
               of the person is left, whatever its closing writes";
            by = (Sign_out : by);
            stored = None;
            signed_in = (Named : signed_in);
            open_ = true;
            removes = (Person : removes);
          }
           : forget_item);
         ({
            why =
              "a sign-in whose gateway never named its person: no key is known \
               to be theirs, so none is deleted";
            by = (Sign_out : by);
            stored = None;
            signed_in = (Unnamed : signed_in);
            open_ = false;
            removes = (Nothing : removes);
          }
           : forget_item);
         ({
            why = "nothing stored: nothing is deleted";
            by = (Sign_out : by);
            stored = None;
            signed_in = (None : signed_in);
            open_ = false;
            removes = (Nothing : removes);
          }
           : forget_item);
         ({
            why =
              "removing a knowledge base forgets its sign-in, and every key of \
               its person there goes with it";
            by = (Removal : by);
            stored = None;
            signed_in = (Named : signed_in);
            open_ = false;
            removes = (Person : removes);
          }
           : forget_item);
         ({
            why =
              "a knowledge base removed while open: its client is closed \
               before anything is deleted";
            by = (Removal : by);
            stored = None;
            signed_in = (Named : signed_in);
            open_ = true;
            removes = (Person : removes);
          }
           : forget_item);
         ({
            why =
              "a new sign-in over one that names its person forgets it: every \
               key of that person goes, as the new one names nobody until its \
               gateway names them";
            by = (Sign_in : by);
            stored = None;
            signed_in = (Named : signed_in);
            open_ = false;
            removes = (Person : removes);
          }
           : forget_item);
         ({
            why =
              "a new sign-in while the knowledge base is open: its client is \
               closed before anything is deleted";
            by = (Sign_in : by);
            stored = None;
            signed_in = (Named : signed_in);
            open_ = true;
            removes = (Person : removes);
          }
           : forget_item);
         ({
            why =
              "a new sign-in over one whose gateway never named its person: no \
               key is known to be theirs, so none is deleted";
            by = (Sign_in : by);
            stored = None;
            signed_in = (Unnamed : signed_in);
            open_ = false;
            removes = (Nothing : removes);
          }
           : forget_item);
         ({
            why = "a first sign-in, over nothing stored: nothing is deleted";
            by = (Sign_in : by);
            stored = None;
            signed_in = (None : signed_in);
            open_ = false;
            removes = (Nothing : removes);
          }
           : forget_item);
         ({
            why =
              "an expired token the issuer will not renew is forgotten, and \
               what was kept for its person goes with it";
            by = (Expiry : by);
            stored = Some (Expired : stored);
            signed_in = (Named : signed_in);
            open_ = true;
            removes = (Person : removes);
          }
           : forget_item);
         ({
            why =
              "a token the gateway refuses and the issuer will not renew: the \
               session has expired, and what was kept for its person goes with \
               its sign-in";
            by = (Expiry : by);
            stored = Some (Unexpired : stored);
            signed_in = (Named : signed_in);
            open_ = true;
            removes = (Person : removes);
          }
           : forget_item);
         ({
            why =
              "an expired sign-in whose gateway never named its person: no key \
               is known to be theirs, so none is deleted";
            by = (Expiry : by);
            stored = Some (Expired : stored);
            signed_in = (Unnamed : signed_in);
            open_ = true;
            removes = (Nothing : removes);
          }
           : forget_item);
         ({
            why =
              "a renewed token the gateway refuses ends the session, and what \
               was kept for its person goes with its sign-in";
            by = (Refusal : by);
            stored = Some (Unexpired : stored);
            signed_in = (Named : signed_in);
            open_ = true;
            removes = (Person : removes);
          }
           : forget_item);
       ];
     who_am_i =
       `Assoc
         [
           ("did", `String "did:web:kb.example.org:users:jo%40example.org");
           ("email", `String "jo@example.org");
           ("name", `String "Jo");
           ("image", `Null);
           ("domain", `String "kb.example.org");
         ];
     startup_storage =
       [
         ( "xynolog.cache.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I.resource",
           "{\"version\":1,\"entries\":[[\"res-1\",{\"@context\":\"https://schema.org/\",\"@id\":\"res-1\",\"name\":\"kept\",\"representations\":[]},1700000000000],[\"res-2\",{\"@context\":\"https://schema.org/\",\"@id\":\"res-2\",\"name\":\"kept\",\"representations\":[]},1700000000000]]}"
         );
         ( "xynolog.lastEventId.kb-a.gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I",
           "{\"res-1\":\"p-res-1-7\"}" );
       ];
     startup =
       [
         ({
            why =
              "a sign-in that names its person: what was kept for them is read \
               as the client is made, before the gateway answers";
            signed_in = (Named : signed_in);
            gateway = (Names : gateway);
            first = (Kept : first);
            then_ = (Kept : first);
            recorded = Some "gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I";
            place = Some "p-res-1-7";
            untouched = None;
          }
           : startup_item);
         ({
            why =
              "a sign-in that does not yet name its person keeps nothing until \
               the gateway names them; then the sign-in records them, and what \
               was kept for them is read and the stream's places restored";
            signed_in = (Unnamed : signed_in);
            gateway = (Names : gateway);
            first = (Fresh : first);
            then_ = (Kept : first);
            recorded = Some "gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I";
            place = Some "p-res-1-7";
            untouched = None;
          }
           : startup_item);
         ({
            why =
              "a gateway that names nobody: nothing is read, nothing is \
               recorded, and nothing is written";
            signed_in = (Unnamed : signed_in);
            gateway = (Unreachable : gateway);
            first = (Fresh : first);
            then_ = (Fresh : first);
            recorded = None;
            place = None;
            untouched = Some true;
          }
           : startup_item);
       ];
     cross_tab =
       [
         ({
            why =
              "the stored sign-in deleted by another context: what was not \
               written is discarded";
            stored = None;
            saved = false;
          }
           : cross_tab_item);
         ({
            why =
              "a new sign-in in another context, whose gateway has not named \
               its person: what was not written is discarded";
            stored = Some ({ person_key = None } : item_stored);
            saved = false;
          }
           : cross_tab_item);
         ({
            why =
              "another person signed in in another context: what was not \
               written is discarded";
            stored =
              Some
                ({
                   person_key =
                     Some "oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM";
                 }
                  : item_stored);
            saved = false;
          }
           : cross_tab_item);
         ({
            why =
              "a renewal in another context keeps the person: what was not \
               written is written as the client closes";
            stored =
              Some
                ({
                   person_key =
                     Some "gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I";
                 }
                  : item_stored);
            saved = true;
          }
           : cross_tab_item);
       ];
     in_process =
       [
         ({
            why =
              "the sign-in forgotten through what holds it: what was not \
               written is discarded";
            stored = None;
            saved = false;
          }
           : in_process_item);
         ({
            why =
              "a new sign-in kept in its place, whose gateway has not named \
               its person: what was not written is discarded";
            stored = Some ({ person_key = None } : in_process_item_stored);
            saved = false;
          }
           : in_process_item);
         ({
            why =
              "another person's sign-in kept in its place: what was not \
               written is discarded";
            stored =
              Some
                ({
                   person_key =
                     Some "oJXMBS_YgRdGkRGgoRP3a1gD4T1VeD9aCS3GlygJEOM";
                 }
                  : in_process_item_stored);
            saved = false;
          }
           : in_process_item);
         ({
            why =
              "the sign-in renewed through what holds it keeps the person: \
               what was not written is written as the client closes";
            stored =
              Some
                ({
                   person_key =
                     Some "gqB898gk4Ww_orAHhzDCSVl7yHP9UEsX0DA_xbGbq-I";
                 }
                  : in_process_item_stored);
            saved = true;
          }
           : in_process_item);
       ];
     resume_from =
       [
         ({
            why = "a persisted event id is the place its scope resumes from";
            frames = [ "p-res-1-3" ];
            resumes = Some "p-res-1-3";
          }
           : resume_from_item);
         ({
            why =
              "an id with the persisted prefix that is no PersistedEventId \
               leaves the place before it";
            frames = [ "p-res-1-3"; "p-res" ];
            resumes = Some "p-res-1-3";
          }
           : resume_from_item);
         ({
            why =
              "an id with the persisted prefix that is no PersistedEventId is \
               no place";
            frames = [ "p-res" ];
            resumes = None;
          }
           : resume_from_item);
         ({
            why = "an ephemeral id is no place";
            frames = [ "e-1" ];
            resumes = None;
          }
           : resume_from_item);
       ];
   }
    : t)
