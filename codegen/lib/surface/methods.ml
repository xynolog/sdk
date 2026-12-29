(* The client's surface (protocol/specs/src/client/surface.json) as each SDK's
   surface test calls it: every method, by its namespace and name, with its
   shape and the parameters it takes, each parameter's schema as the generator
   views it ([Definitions.view]). A parameter that is an object none of whose
   members is required is [Spread]: a writer may take its members one by one
   (S1), and a case may leave any of them out. A thing the caller made is
   [Handed]: a case gives the component it is made of. A callback is no
   argument a case gives, so the test passes none, and one a caller must give
   is refused. What a method returns is [returns], the value its shape wraps,
   none where the row states null. A delegation gives the job each time it
   changes and ends with it complete, whatever the job is, so an SDK has one
   type of it, and one that returns anything but a JobComplete is refused. *)

module S = Tables.Client_surface
module D = Definitions

let file = "client/surface.json"

(* A value as the generator views it, and where it is stated: the object it is
   a member of and the member, for one stated as a member; none for a whole
   schema, or a scalar the table states itself. An object stated in place is
   named as Typing names it ([Naming.inline]). [always] is whether the object
   requires it, as it always is of a value stated as no member. *)
type value = { view : D.t; at : (string * string) option; always : bool }

type taken =
  | Value of value
  | Spread of { owner : string; members : (string * value) list }
  | Handed of { handed : string; made_of : value }
      (** The table's [worker] entry [handed]: a thing of the caller's own, and
          the component it is made of. *)
  | Callback of { calls : value; returns : value option }

type parameter = { name : string; required : bool; taken : taken }

type method_ = {
  namespace : string;
  name : string;
  shape : S.shape;
  parameters : parameter list;
  returns : value option;
}

(* The named schemas: each one's view, and whether a name is one's. *)
type schemas = { named : string -> D.t; defined : string -> bool }

(* The member of [owner]'s schema [s] that [members] names, one within
   another: the object that holds it, the member, and whether the object
   requires it. *)
let rec member schemas owner s members =
  match (D.meant s, members) with
  | D.Node { properties = Some properties; required; _ }, name :: within -> (
      match (List.assoc_opt name properties, within) with
      | None, _ -> None
      | Some _, [] ->
          Some ((owner, name), List.mem name (Option.value required ~default:[]))
      | Some held, _ ->
          member schemas
            (Naming.inline ~defined:schemas.defined owner name)
            held within)
  | _ -> None

(* [schema] as [view] views a schema. A reference into a file is to a member
   of the schema the file states, or to one within a member stated in place.
   A type parameter and a schema a value decides are a state unit's, which no
   method takes. *)
let value ~ids ~view ~schemas ~at:place (schema : S.schema) =
  match schema with
  | Type_parameter _ | Decided _ ->
      D.refuse "%s %s: is a state unit's, which no method takes" file place
  | Reference { ref; _ } -> (
      let view () =
        view (Schema.Schema { Schema.empty with ref_ = Some ref })
      in
      let target, pointer = Decode.resolve ids ref in
      let owner = D.stem target in
      match Pointer.members pointer with
      | Some [] -> { view = view (); at = None; always = true }
      | Some members -> (
          match member schemas owner (schemas.named owner) members with
          | Some (at, always) -> { view = view (); at = Some at; always }
          | None ->
              D.refuse "$ref %s points at no member of its schema" ref.target)
      | None -> D.refuse "$ref %s points at no member of its schema" ref.target)
  | Scalar _ -> (
      match Client_surface.json_schema schema with
      | Some scalar -> { view = view scalar; at = None; always = true }
      | None -> D.refuse "%s %s: is a scalar no JSON Schema states" file place)

(* The members of a named object none of whose members is required. *)
let spread ~schemas = function
  | { view = D.Ref { name; _ }; _ } -> (
      match D.meant (schemas.named name) with
      | D.Node
          {
            type_ = Some (D.One Object);
            properties = Some (_ :: _ as members);
            required = None | Some [];
            _;
          } ->
          Some
            ( name,
              List.map
                (fun (member, view) ->
                  (member, { view; at = Some (name, member); always = false }))
                members )
      | _ -> None)
  | _ -> None

(* [m], refused where it is of the shape [Delegation] and ends with anything
   but the job complete. *)
let delegating m =
  match (m.shape, m.returns) with
  | Delegation, Some { view = D.Ref { name = "JobComplete"; _ }; at = None; _ }
    ->
      m
  | Delegation, _ ->
      D.refuse "%s: %s.%s follows a job, and does not return a JobComplete" file
        m.namespace m.name
  | _ -> m

(* The methods of [namespaces], [view] viewing a schema. *)
let methods ~ids ~view ~schemas (namespaces : S.namespaces_item list) =
  List.concat
    (List.mapi
       (fun n (ns : S.namespaces_item) ->
         List.mapi
           (fun i (m : S.methods_item) ->
             let parameters =
               List.mapi
                 (fun k (p : S.parameters_item) ->
                   match p with
                   | Value { parameter; schema = None; _ } ->
                       D.refuse
                         "%s /namespaces/%d/methods/%d/parameters/%d: %s is \
                          the SDK's own, which a case cannot give"
                         file n i k parameter
                   | Value { parameter; schema = Some stated; required; _ } ->
                       let v =
                         value ~ids ~view ~schemas
                           ~at:
                             (Printf.sprintf
                                "/namespaces/%d/methods/%d/parameters/%d" n i k)
                           stated
                       in
                       {
                         name = parameter;
                         required;
                         taken =
                           (match spread ~schemas v with
                           | Some (owner, members) -> Spread { owner; members }
                           | None -> Value v);
                       }
                   | Handed { parameter; handed; schema = stated } ->
                       {
                         name = parameter;
                         required = true;
                         taken =
                           Handed
                             {
                               handed;
                               made_of =
                                 value ~ids ~view ~schemas
                                   ~at:
                                     (Printf.sprintf
                                        "/namespaces/%d/methods/%d/parameters/%d"
                                        n i k)
                                   stated;
                             };
                       }
                   | Callback { parameter; required; calls; returns } ->
                       if required then
                         D.refuse
                           "%s /namespaces/%d/methods/%d/parameters/%d: %s is \
                            a callback a caller must give, which a case cannot"
                           file n i k parameter;
                       let at =
                         Printf.sprintf
                           "/namespaces/%d/methods/%d/parameters/%d" n i k
                       in
                       {
                         name = parameter;
                         required;
                         taken =
                           Callback
                             {
                               calls =
                                 value ~ids ~view ~schemas ~at:(at ^ "/calls")
                                   calls;
                               returns =
                                 Option.map
                                   (value ~ids ~view ~schemas
                                      ~at:(at ^ "/returns"))
                                   returns;
                             };
                       })
                 m.parameters
             in
             delegating
               {
                 namespace = ns.namespace;
                 name = m.method_;
                 shape = m.shape;
                 parameters;
                 returns =
                   Option.map
                     (value ~ids ~view ~schemas
                        ~at:
                          (Printf.sprintf "/namespaces/%d/methods/%d/returns" n
                             i))
                     m.returns;
               })
           ns.methods)
       namespaces)

let derive (spec : Spec.t) =
  let bundle = D.bundle spec in
  let { D.names; schema } = bundle.definitions in
  methods ~ids:spec.ids ~view:(bundle.view ~at:None)
    ~schemas:{ named = schema; defined = (fun name -> List.mem name names) }
    spec.tables.client_surface.namespaces

(* What the [sdk] SDK names the type of the thing [handed] by, as [names]
   gives it, or a refusal of one it has no type of. *)
let handed_type ~sdk names handed =
  match names handed with
  | Some type_ -> type_
  | None ->
      D.refuse "%s: a method is handed a %s, and the %s SDK has no type of it"
        file handed sdk
