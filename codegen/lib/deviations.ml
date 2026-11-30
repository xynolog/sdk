(* Where a writer of types still reads Protocol otherwise than [Typing] does:
   each one here, by name, what [Typing] says, what the writer does instead,
   and the writers that do it. Each is deleted by the commit that brings its
   writers to what [Typing] says, which changes their public names, the
   values they accept or what they write, and so is the user's to decide.
   Nothing else in a writer decides a shape. *)

module T = Typing

(* Rust and Go describe a declaration, a member and a type in place by its
   [node_description]: an [allOf]'s by what its merge says, and nothing of a
   schema beside null, where [Typing] has its [description], what the schema
   says of itself, or beside null what the schema beside it says. Python
   does so of an [allOf] in place it writes as what it merges to. *)

(* Rust, Go and OCaml hold a union every member of which is text as a
   string, where [Typing] has the union, its members told apart by their
   patterns. *)
let text_union (u : T.union) = List.for_all T.admits_only_text u.branches

(* Rust names an object in place that is closed and names no member, but
   does not say [maxProperties: 0], for its place, and Python every object in
   place that holds no member ([Typing.holds_none]), where [Typing] has the
   one empty object, as Go has. *)
let closed_empty_named (form : T.form) =
  match form with
  | T.Empty { rest = T.Closed; none = false } -> true
  | _ -> false

(* Every writer holds an object written in place that names no member and
   says nothing of others ([Unstated]), as an event's [payload] or a JSON-LD
   [@context] is, as a map of whatever members it is given, where [Typing]
   has it hold none. *)

(* Go, Rust, Kotlin, Swift, Haskell and C# declare a schema whose value is
   a text, a number, a list or a map, and is JSON, as a type of its own
   ([AccessToken], [LastEventIds]), where [Typing] has it an alias: each
   SDK's Required walk holds a value of a named type to that type's schema.
   Python, TypeScript and OCaml keep the alias, and hold a value to its
   schema by the alias's name. *)

(* Go and Python hold a member that may be left out and one that may be
   null alike (a pointer, [T | None]), where [Typing] has them apart
   ([member.required], [Nullable]). *)

(* Python writes a union in place, but for one a list holds, as what it
   holds, naming none of what [Typing] invents. *)

(* OCaml holds an enumeration of integers, numbers or booleans, a constant
   among them, as its scalar, where [Typing] has the enumeration. *)

(* Haskell declares an enumeration only where a schema states [enum], and
   holds a [const] as its scalar, where [Typing] has the enumeration of its
   one value. *)
let haskell_enumeration (s : Schema.schema) = Option.is_some s.enum

(* Haskell constructs a record or newtype written in place as a union's
   member by [Mk] and its name ([MkConformanceDriverLineAbandoned]): the
   union's constructor for it is the union's name and the member's variant,
   which is the type's name, and Haskell's constructors share one namespace,
   where [Typing] has a type constructed by its name. *)

(* Haskell holds a type parameter of a generic union its tag tells apart
   unbounded ([JobEvent]'s [c]), where [Typing] bounds it by a schema
   ([JobCompleteCommand]): Haskell bounds no type by a schema. *)

(* Haskell holds a schema in place that states one [allOf] as that [allOf]'s
   schema, dropping what it states beside it ([KnowledgeIndex]'s
   [spec.graph] is a [Runner]), where [Typing] merges them. *)

(* Kotlin describes as Rust and Go do ([node_description]), and holds a union
   every member of which is text as a [String] ([text_union]). It holds an
   enumeration in place of numbers as a [Double], dropping its values. *)

(* Swift holds an [allOf] of one schema as that schema, reading past what is
   stated beside it (a const of the schema's values), where [Typing] has
   what they merge to. It holds a union every member of which is text as a
   [String] ([text_union]), and an enumeration in place of numbers as a
   [Double], dropping its values. *)

(* C# holds a union every member of which is text as a [string]
   ([text_union]). It holds an enumeration in place of numbers as a
   [double], dropping its values. *)
