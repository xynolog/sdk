(* Generated from protocol/specs/src/control/service-groups.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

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

type groups_item = { group : service_group; roles : service_role list }

let groups_item_json (r : groups_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("group", service_group_json r.group);
         Option.Some
           ("roles", (fun l -> `List (List.map service_role_json l)) r.roles);
       ])

type t = { comment : string; groups : groups_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("groups", (fun l -> `List (List.map groups_item_json l)) r.groups);
       ])

let table : t =
  ({
     comment =
       "AUTHORITY for the group each service role is in (ServiceRole, \
        ServiceGroup): what xynolog status shows together, and what --group \
        starts or stops. Each group once, in ServiceGroup's order, and each \
        role in exactly one group, in the order status reads them; read in \
        order, the roles are ServiceRole's. A knowledge base is its record and \
        its index. The issuer signs every knowledge base's accounts in. The \
        knowledge workers are where people and agents work on it. The \
        providers serve its models, and the telemetry watches them all.";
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
