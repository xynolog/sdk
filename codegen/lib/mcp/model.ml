(* The tools `xynolog mcp` serves, derived once for every SDK: Protocol's
   mcp/tools.json resolved against the components of protocol/specs/src it
   names. Each tool, in the order tools/list gives them, with the methods of
   client/surface.json it calls, its annotations, and its input and output
   schema; and every surface method no tool
   calls, with its reason. The reader holds the table to client/surface.json
   and to the components it names; this resolves it.

   Each schema is self-contained: every component it refers to, and every
   one those refer to, is in its $defs, and each reference names it there.
   A component is written as Protocol writes it, its references rewritten.
   The table's own schemas ([kb], [own]) are the MCP layer's, read as the
   table writes them; the reader holds them to refer to nothing. A tool that calls a method takes
   [kb] beside its arguments. *)

module T = Tables.Mcp_tools
open Schema_files

let table = "mcp/tools.json"

type tool = {
  name : string;
  title : string;
  description : string;
  calls : string list;
  read_only : bool;
  destructive : bool;
  input : Yojson.Safe.t;
  output : Yojson.Safe.t option;
}

type t = { tools : tool list; left_out : (string * string) list }

let from_ = "protocol/specs/src/" ^ table ^ " and the components it names"

(* What each export is, in every SDK's words. *)
let about_tool = "a tool xynolog mcp serves, as tools/list gives it."

let about_tools =
  "every tool xynolog mcp serves, in the order tools/list gives them."

let about_name = "its name, which tools/call names it by."
let about_title = "its title, and its annotations' title."
let about_description = "what it does, for a model."

let about_calls =
  "the methods of the client surface it calls, each as <namespace>.<method>. A \
   tool that calls one takes kb, the knowledge base the call is for."

let about_read_only = "whether it changes nothing: its readOnlyHint."

let about_destructive =
  "whether it may destroy what it changes: its destructiveHint."

let about_input = "its input schema, JSON whose references name its own $defs."

let about_output =
  "its output schema, JSON whose references name its own $defs; none where it \
   answers in text alone."

let components = "components/schemas/"
let component name = components ^ name ^ ".json"

let def_name file =
  Filename.remove_extension
    (String.sub file (String.length components)
       (String.length file - String.length components))

(* A component's JSON as Protocol writes it, once known to be a schema of
   Protocol's, but for the [$schema] and [$id] that identify its file: in a
   tool's schema it is an entry of $defs, which an [$id] would make a resource
   of its own, against which its references to $defs would resolve. *)
let raw (protocol : Protocol.t) file =
  ignore (schema protocol.spec file);
  match Protocol.json protocol file with
  | `Assoc members ->
      `Assoc
        (List.filter (fun (key, _) -> key <> "$schema" && key <> "$id") members)
  | json -> json

(* Where a reference written in [from_] leads: a whole component, by its
   file. *)
let component_ref ids ~where from_ target =
  match Decode.resolve ids { Decode.target; file = from_; pointer = "" } with
  | file, "" when String.starts_with ~prefix:components file -> file
  | _ ->
      refuse table
        (Printf.sprintf "%s refers to %s, which is no whole component" where
           target)

(* [json], written in [from_], with each reference to a component naming it
   in $defs, as the components it refers to are added to [refs]. *)
let rec rewrite ids ~where from_ refs (json : Yojson.Safe.t) : Yojson.Safe.t =
  match json with
  | `List items -> `List (List.map (rewrite ids ~where from_ refs) items)
  | `Assoc members ->
      `Assoc
        (List.map
           (fun (key, value) ->
             match (key, value) with
             | "$ref", `String target
               when not (String.starts_with ~prefix:"#" target) ->
                 let file = component_ref ids ~where from_ target in
                 refs := file :: !refs;
                 (key, `String ("#/$defs/" ^ def_name file))
             | "discriminator", `Assoc d when List.mem_assoc "mapping" d ->
                 ( key,
                   `Assoc
                     (List.map
                        (function
                          | "mapping", `Assoc mapping ->
                              ( "mapping",
                                `Assoc
                                  (List.map
                                     (fun (tag, target) ->
                                       match target with
                                       | `String target ->
                                           let file =
                                             component_ref ids ~where from_
                                               target
                                           in
                                           refs := file :: !refs;
                                           ( tag,
                                             `String ("#/$defs/" ^ def_name file)
                                           )
                                       | _ ->
                                           refuse from_
                                             "a discriminator maps a tag to no \
                                              reference")
                                     mapping) )
                          | other -> other)
                        d) )
             | _ -> (key, rewrite ids ~where from_ refs value))
           members)
  | other -> other

(* The $defs of a schema that refers to [refs]: every component it reaches,
   by name. *)
let defs_of (protocol : Protocol.t) ~where refs =
  List.map
    (fun file ->
      if not (String.starts_with ~prefix:components file) then
        refuse table
          (Printf.sprintf "%s reaches %s, which is no component" where file);
      ( def_name file,
        rewrite protocol.spec.ids ~where file (ref []) (raw protocol file) ))
    (reach protocol.spec (List.sort_uniq String.compare refs))

(* A member of a component: its schema, and whether the component requires
   it. *)
let member (protocol : Protocol.t) ~where ~from ~name =
  let file = component from in
  let json = raw protocol file in
  let field name = function
    | `Assoc members -> List.assoc_opt name members
    | _ -> None
  in
  match Option.bind (field "properties" json) (field name) with
  | None ->
      refuse table (Printf.sprintf "%s: %s has no member %s" where from name)
  | Some sub ->
      let required =
        match field "required" json with
        | Some (`List names) -> List.mem (`String name) names
        | _ -> false
      in
      (file, sub, required)

let whole name = `Assoc [ ("$ref", `String ("./" ^ name ^ ".json")) ]

(* A whole component, with the components it reaches added to [refs]. *)
let of_component (protocol : Protocol.t) ~where refs name =
  rewrite protocol.spec.ids ~where (component name) refs (whole name)

let list_of items = `Assoc [ ("type", `String "array"); ("items", items) ]

(* A list of a component, or of a member of one. *)
let of_list (protocol : Protocol.t) ~where refs = function
  | `Component name -> list_of (of_component protocol ~where refs name)
  | `Member (from, name) ->
      let file, sub, _ = member protocol ~where ~from ~name in
      list_of (rewrite protocol.spec.ids ~where file refs sub)

(* The table's JSON at [pointer]: a schema of its own, as the table writes
   it. *)
let at protocol pointer =
  match Decode.at_pointer pointer (Protocol.json protocol table) with
  | Some json -> json
  | None -> refuse table (pointer ^ " names nothing")

(* An object of [properties], [required] as listed, with the $defs they
   reach. *)
let object_of (protocol : Protocol.t) ~where properties required refs =
  let defs = defs_of protocol ~where refs in
  `Assoc
    ([ ("type", `String "object"); ("properties", `Assoc properties) ]
    @ (if required = [] then []
       else [ ("required", `List (List.map (fun n -> `String n) required)) ])
    @ [ ("additionalProperties", `Bool false) ]
    @ if defs = [] then [] else [ ("$defs", `Assoc defs) ])

let ( / ) pointer token = pointer ^ "/" ^ Decode.escape token

let input (protocol : Protocol.t) ~kb ~at:pointer (tool : T.tools_item) =
  let where = tool.name ^ "'s arguments" in
  let refs = ref [] in
  let arguments =
    List.mapi
      (fun i (argument : T.arguments_item) ->
        let pointer = pointer / "arguments" / string_of_int i in
        match argument with
        | Argument_member { from; member = name; optional } ->
            let file, sub, requires = member protocol ~where ~from ~name in
            ( name,
              rewrite protocol.spec.ids ~where file refs sub,
              requires && optional = None )
        | Component { name; required; schema } ->
            ( name,
              of_component protocol ~where:(where ^ ", " ^ name) refs schema,
              required )
        | Component_list { name; required; list_of } ->
            ( name,
              of_list protocol
                ~where:(where ^ ", " ^ name)
                refs
                (match list_of with
                | String name -> `Component name
                | Object { from; member } -> `Member (from, member)),
              required )
        | Own { name; required; _ } ->
            (name, at protocol (pointer / "own"), required))
      tool.arguments
  in
  let properties =
    (if tool.calls = [] then [] else [ ("kb", kb) ])
    @ List.map (fun (name, schema, _) -> (name, schema)) arguments
  in
  object_of protocol ~where properties
    (List.filter_map
       (fun (name, _, required) -> if required then Some name else None)
       arguments)
    !refs

let output (protocol : Protocol.t) ~at:pointer (tool : T.tools_item) = function
  | T.Whole { component = name } -> (
      let where = tool.name ^ "'s result" in
      let refs = ref [] in
      let file = component name in
      let schema =
        rewrite protocol.spec.ids ~where file refs (raw protocol file)
      in
      let defs = defs_of protocol ~where !refs in
      if defs = [] then schema
      else
        match schema with
        | `Assoc members -> `Assoc (members @ [ ("$defs", `Assoc defs) ])
        | _ -> refuse file "is no object")
  | T.Members { members } ->
      let where = tool.name ^ "'s result" in
      let refs = ref [] in
      let properties =
        List.map
          (fun (name, (m : T.members_value)) ->
            let where = where ^ ", " ^ name in
            match m with
            | Result_member { from; member = of_; required } ->
                let file, sub, _ = member protocol ~where ~from ~name:of_ in
                (name, rewrite protocol.spec.ids ~where file refs sub, required)
            | Result_component { required; schema } ->
                (name, of_component protocol ~where refs schema, required)
            | Result_component_list { required; list_of } ->
                ( name,
                  of_list protocol ~where refs
                    (match list_of with
                    | String name -> `Component name
                    | Object { from; member } -> `Member (from, member)),
                  required )
            | Result_own { required; _ } ->
                ( name,
                  at protocol (pointer / "result" / "members" / name / "own"),
                  required ))
          members
      in
      object_of protocol ~where
        (List.map (fun (name, schema, _) -> (name, schema)) properties)
        (List.filter_map
           (fun (name, _, required) -> if required then Some name else None)
           properties)
        !refs

let derive (protocol : Protocol.t) =
  let spec = protocol.spec in
  let kb = at protocol "/kb" in
  let t : T.t = spec.tables.mcp_tools in
  {
    tools =
      List.mapi
        (fun i (tool : T.tools_item) ->
          let pointer = "" / "tools" / string_of_int i in
          {
            name = tool.name;
            title = tool.title;
            description = tool.description;
            calls = tool.calls;
            read_only = Option.is_some tool.read_only;
            destructive = Option.is_some tool.destructive;
            input = input protocol ~kb ~at:pointer tool;
            output = Option.map (output protocol ~at:pointer tool) tool.result;
          })
        t.tools;
    left_out = t.left_out;
  }
