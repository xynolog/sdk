(* Generated from protocol/specs/src/control/service-groups.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type service_group =
  | Record
  | Index
  | Issuer
  | Knowledge_workers
  | Providers
  | Telemetry

let service_group_value = function
  | (Record : service_group) -> "record"
  | (Index : service_group) -> "index"
  | (Issuer : service_group) -> "issuer"
  | (Knowledge_workers : service_group) -> "knowledge-workers"
  | (Providers : service_group) -> "providers"
  | (Telemetry : service_group) -> "telemetry"

let service_group_json v = `String (service_group_value v)

let service_group_of_value = function
  | "record" -> Some (Record : service_group)
  | "index" -> Some (Index : service_group)
  | "issuer" -> Some (Issuer : service_group)
  | "knowledge-workers" -> Some (Knowledge_workers : service_group)
  | "providers" -> Some (Providers : service_group)
  | "telemetry" -> Some (Telemetry : service_group)
  | _ -> None

type service_role =
  | Gateway
  | Archivist
  | Dispatcher
  | Messaging
  | Librarian
  | Smelter
  | Weaver
  | Graph
  | Vectors
  | Identity
  | Identity_store
  | Browser
  | Worker
  | Inference
  | Embedding
  | Collector
  | Traces
  | Metrics

let service_role_value = function
  | (Gateway : service_role) -> "gateway"
  | (Archivist : service_role) -> "archivist"
  | (Dispatcher : service_role) -> "dispatcher"
  | (Messaging : service_role) -> "messaging"
  | (Librarian : service_role) -> "librarian"
  | (Smelter : service_role) -> "smelter"
  | (Weaver : service_role) -> "weaver"
  | (Graph : service_role) -> "graph"
  | (Vectors : service_role) -> "vectors"
  | (Identity : service_role) -> "identity"
  | (Identity_store : service_role) -> "identity-store"
  | (Browser : service_role) -> "browser"
  | (Worker : service_role) -> "worker"
  | (Inference : service_role) -> "inference"
  | (Embedding : service_role) -> "embedding"
  | (Collector : service_role) -> "collector"
  | (Traces : service_role) -> "traces"
  | (Metrics : service_role) -> "metrics"

let service_role_json v = `String (service_role_value v)

let service_role_of_value = function
  | "gateway" -> Some (Gateway : service_role)
  | "archivist" -> Some (Archivist : service_role)
  | "dispatcher" -> Some (Dispatcher : service_role)
  | "messaging" -> Some (Messaging : service_role)
  | "librarian" -> Some (Librarian : service_role)
  | "smelter" -> Some (Smelter : service_role)
  | "weaver" -> Some (Weaver : service_role)
  | "graph" -> Some (Graph : service_role)
  | "vectors" -> Some (Vectors : service_role)
  | "identity" -> Some (Identity : service_role)
  | "identity-store" -> Some (Identity_store : service_role)
  | "browser" -> Some (Browser : service_role)
  | "worker" -> Some (Worker : service_role)
  | "inference" -> Some (Inference : service_role)
  | "embedding" -> Some (Embedding : service_role)
  | "collector" -> Some (Collector : service_role)
  | "traces" -> Some (Traces : service_role)
  | "metrics" -> Some (Metrics : service_role)
  | _ -> None

type groups_item = { group : service_group; roles : service_role list }

let groups_item_json (r : groups_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("group", service_group_json r.group);
         Option.Some
           ("roles", (fun l -> `List (List.map service_role_json l)) r.roles);
       ])

let groups_item_of_json : Yojson.Safe.t -> (groups_item, Fault.t) Stdlib.result
    =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "group"; "roles" ] members in
      let* v_group = required (enum service_group_of_value) "group" members in
      let* v_roles =
        required (list (enum service_role_of_value)) "roles" members
      in
      Ok ({ group = v_group; roles = v_roles } : groups_item)
  | _ -> malformed ""

type t = { comment : string; groups : groups_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("groups", (fun l -> `List (List.map groups_item_json l)) r.groups);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "groups" ] members in
      let* v_comment = required string "$comment" members in
      let* v_groups =
        required (list (record groups_item_of_json)) "groups" members
      in
      Ok ({ comment = v_comment; groups = v_groups } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The group each service role is in (ServiceRole, ServiceGroup): what \
        xynolog status shows together, and what --group starts or stops. Each \
        group once, in ServiceGroup's order, and each role in exactly one \
        group, in the order status reads them; read in order, the roles are \
        ServiceRole's. A knowledge base is its record and its index. The \
        issuer signs every knowledge base's accounts in. The knowledge workers \
        are where people and agents work on it. The providers serve its \
        models, and the telemetry watches them all.";
     groups =
       [
         ({
            group = (Record : service_group);
            roles =
              [
                (Gateway : service_role);
                (Archivist : service_role);
                (Dispatcher : service_role);
                (Messaging : service_role);
              ];
          }
           : groups_item);
         ({
            group = (Index : service_group);
            roles =
              [
                (Librarian : service_role);
                (Smelter : service_role);
                (Weaver : service_role);
                (Graph : service_role);
                (Vectors : service_role);
              ];
          }
           : groups_item);
         ({
            group = (Issuer : service_group);
            roles =
              [ (Identity : service_role); (Identity_store : service_role) ];
          }
           : groups_item);
         ({
            group = (Knowledge_workers : service_group);
            roles = [ (Browser : service_role); (Worker : service_role) ];
          }
           : groups_item);
         ({
            group = (Providers : service_group);
            roles = [ (Inference : service_role); (Embedding : service_role) ];
          }
           : groups_item);
         ({
            group = (Telemetry : service_group);
            roles =
              [
                (Collector : service_role);
                (Traces : service_role);
                (Metrics : service_role);
              ];
          }
           : groups_item);
       ];
   }
    : t)
