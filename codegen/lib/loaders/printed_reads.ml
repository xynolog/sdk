(* The census of hand-written reads of Protocol's printed tree, which
   coverage_census.exe runs for each SDK whose loader writer is registered
   (Loaders.writer): each line of a file under the SDK's directory, other
   than a file the generator writes, that opens the tree is refused, by file
   and line. A test reads the tree through its SDK's loader, which takes the
   tree's root, so it names no path in the tree.

   A line opens the tree when a path it spells names it. A path is the text
   of a string literal, or of literals with nothing but path joining between
   them (blanks, a comma, a slash, a dot, a plus, [<] or [>]) read as one; a
   literal with white space in it is prose, not a path. A path names the tree when it is under
   sdk's Protocol checkout's specs/ or conformance/, when it goes through a
   link into them, or when it ends in a file of the tree ([tree], from
   Protocol's root, as Catalog.files gives it) or in a directory of it, by
   two names or more. A link is a symbolic link under the SDK's directory into
   the tree, or the directory a build file copies the tree to (MSBuild's
   Content Link), and stands for the tree where its files are.

   Most reads go through a helper: a function, or a value at a file's top,
   static or a type's member, that a line naming the tree but none of its
   files is in. Each other line that names the helper reads the tree through
   it, and is refused too: in the helper's directory by its name (in a file
   of its type, if it has one; in its own file alone, if it is private to
   it), and anywhere under the SDK by its type's name and its own. A value
   names where the tree is, and a function beside it in the same file that
   names it reads it: that function is followed so once more. A comment, a
   docstring, an import or the helper's own definition names nothing. *)

(* The directory of sdk's Protocol checkout, where the tree is laid
   (scripts/print-protocol.sh). *)
let checkout = "protocol"

type named =
  | Path of string  (** A path of the tree, from Protocol's root. *)
  | Helper of string * string * int
      (** A helper that reaches the tree: its name, its file and its line. *)

type site = { file : string; line : int; named : named; item : bool }
(** A line that opens the tree, what it names, and whether that is one of the
    tree's files. *)

let refusal site =
  Printf.sprintf "%s:%d: reads a printed file %s; read it through the loader"
    site.file site.line
    (match site.named with
    | Path path -> "(" ^ path ^ ")"
    | Helper (name, file, line) ->
        Printf.sprintf "through %s (%s:%d)" name file line)

let is_name_char = function
  | 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' | '_' -> true
  | _ -> false

(* Whether [text] has [part] at [i]. *)
let is_at text i part =
  let m = String.length part in
  i + m <= String.length text
  &&
  let rec same k = k = m || (text.[i + k] = part.[k] && same (k + 1)) in
  same 0

let contains text part =
  let rec from i =
    i + String.length part <= String.length text
    && (is_at text i part || from (i + 1))
  in
  from 0

(* Whether [text] names [name] as a word: preceded by no character of a name
   nor a dot, so not a member of another value, and followed by no character
   of a name. *)
let names_word text name =
  let n = String.length text and m = String.length name in
  let bounded i =
    (i = 0 || not (is_name_char text.[i - 1] || text.[i - 1] = '.'))
    && (i + m = n || not (is_name_char text.[i + m]))
  in
  let rec from i =
    i + m <= n && ((is_at text i name && bounded i) || from (i + 1))
  in
  m > 0 && from 0

let split_path text =
  String.split_on_char '/' text |> List.filter (fun s -> s <> "" && s <> ".")

(* Each run of two segments or more that [segments] ends in. *)
let rec suffixes = function
  | [] | [ _ ] -> []
  | _ :: rest as segments -> segments :: suffixes rest

let rec prefixes = function
  | [] -> []
  | first :: rest -> [ first ] :: List.map (List.cons first) (prefixes rest)

(* The tree's files and directories, each by every run it ends in, to its
   path from Protocol's root; and the tree's top directories. A directory's
   run that begins with src would be any language's sources, so is none. *)
type tree = {
  files : (string list, string) Hashtbl.t;
  directories : (string list, string) Hashtbl.t;
  tops : string list;
}

let tree_of paths =
  let files = Hashtbl.create 4096 and directories = Hashtbl.create 512 in
  let add table run path =
    if not (Hashtbl.mem table run) then Hashtbl.add table run path
  in
  List.iter
    (fun path ->
      let segments = split_path path in
      List.iter (fun run -> add files run path) (suffixes segments);
      List.iter
        (fun directory ->
          if List.length directory < List.length segments then
            List.iter
              (fun run ->
                if List.hd run <> "src" then
                  add directories run (String.concat "/" directory))
              (suffixes directory))
        (prefixes segments))
    paths;
  {
    files;
    directories;
    tops =
      List.sort_uniq compare (List.map (fun p -> List.hd (split_path p)) paths);
  }

(* Each span of a literal [quote] opens and closes on [line]: the index of
   its first character and of its closing quote. *)
let spans quote line =
  let n = String.length line in
  let rec close i =
    match String.index_from_opt line i quote with
    | Some j when j > 0 && line.[j - 1] = '\\' -> close (j + 1)
    | found -> found
  in
  let rec from i found =
    if i >= n then List.rev found
    else
      match String.index_from_opt line i quote with
      | None -> List.rev found
      | Some a -> (
          match close (a + 1) with
          | None -> List.rev found
          | Some b -> from (b + 1) ((a + 1, b) :: found))
  in
  from 0 []

let joins text = String.for_all (fun c -> String.contains " \t,/+<>." c) text
let is_prose text = String.exists (fun c -> c = ' ' || c = '\t') text

(* Each path [line] spells, as its segments. *)
let paths line =
  List.concat_map
    (fun quote ->
      let rec runs found = function
        | [] -> List.rev found
        | (start, close) :: rest -> (
            let text = String.sub line start (close - start) in
            match found with
            | (texts, previous) :: earlier
              when joins (String.sub line (previous + 1) (start - 2 - previous))
              ->
                runs ((texts @ [ text ], close) :: earlier) rest
            | _ -> runs (([ text ], close) :: found) rest)
      in
      List.map fst (runs [] (spans quote line)))
    [ '"'; '\'' ]
  |> List.filter (fun texts -> not (List.exists is_prose texts))
  |> List.map (fun texts -> split_path (String.concat "/" texts))

(* A segment a program fills in: a variable's, a pattern's. *)
let is_filled segment =
  String.exists (fun c -> String.contains "$%{}()*\\" c) segment

let rec until_filled = function
  | [] -> []
  | segment :: _ when is_filled segment -> []
  | segment :: rest -> segment :: until_filled rest

(* The path of [table]'s first run that [segments] ends in, by two segments
   or more. *)
let rec ends_in table = function
  | [] | [ _ ] -> None
  | _ :: rest as segments -> (
      match Hashtbl.find_opt table segments with
      | Some path -> Some path
      | None -> ends_in table rest)

(* A link into the tree: its name, the directory it is seen under, from the
   checkout's root, and the tree's directory it stands for. *)
type link = { name : string; scope : string; target : string list }

let rec after name = function
  | [] -> None
  | segment :: rest when segment = name -> Some rest
  | _ :: rest -> after name rest

(* What [segments] names of [tree], through [links]: a path from Protocol's
   root, and whether it is one of the tree's files. *)
let named_by tree links segments =
  let under in_tree =
    match Hashtbl.find_opt tree.files in_tree with
    | Some path -> Some (path, true)
    | None -> Some (String.concat "/" (until_filled in_tree), false)
  in
  let rec in_checkout = function
    | first :: (top :: _ as rest)
      when first = checkout && List.mem top tree.tops ->
        Some rest
    | _ :: rest -> in_checkout rest
    | [] -> None
  in
  let through_link () =
    List.find_map
      (fun link ->
        Option.map (fun rest -> link.target @ rest) (after link.name segments))
      links
  in
  match in_checkout segments with
  | Some in_tree -> under in_tree
  | None -> (
      match through_link () with
      | Some in_tree -> under in_tree
      | None -> (
          match ends_in tree.files segments with
          | Some path -> Some (path, true)
          | None ->
              Option.map
                (fun path -> (path, false))
                (ends_in tree.directories (until_filled segments))))

(* The names the checkout's .gitignore ignores, each a bare name
   (checkout-archive.sh), and git's own. *)
let ignored root =
  ".git"
  :: (In_channel.with_open_bin
        (Filename.concat root ".gitignore")
        In_channel.input_lines
     |> List.filter_map (fun line ->
         let line = String.trim line in
         if line = "" || line.[0] = '#' then None
         else
           let line =
             if String.starts_with ~prefix:"**/" line then
               String.sub line 3 (String.length line - 3)
             else line
           in
           Some
             (if String.ends_with ~suffix:"/" line then
                String.sub line 0 (String.length line - 1)
              else line)))

(* [path]'s segments without its [..]s, or none where it goes above the
   checkout. *)
let normal path =
  List.fold_left
    (fun kept segment ->
      match (segment, kept) with
      | _, None -> None
      | "..", Some (_ :: kept) -> Some kept
      | "..", Some [] -> None
      | segment, Some kept -> Some (segment :: kept))
    (Some []) (split_path path)
  |> Option.map List.rev

(* Each file under [directory] that .gitignore does not ignore, and each
   symbolic link there, by its path from the checkout's root, with its name,
   its directory and the path from the checkout's root it names, if that is
   in the checkout. *)
let walk ~root directory =
  let ignored = ignored root in
  let rec go relative found =
    Sys.readdir (Filename.concat root relative)
    |> Array.to_list |> List.sort compare
    |> List.fold_left
         (fun (files, links) name ->
           let path = relative ^ "/" ^ name in
           let full = Filename.concat root path in
           if List.mem name ignored then (files, links)
           else
             match (Unix.lstat full).st_kind with
             | S_LNK ->
                 ( files,
                   (name, relative, normal (relative ^ "/" ^ Unix.readlink full))
                   :: links )
             | S_DIR -> go path (files, links)
             | S_REG -> (path :: files, links)
             | _ -> (files, links))
         found
  in
  let files, links = go directory ([], []) in
  (List.rev files, List.rev links)

let is_under directory file = String.starts_with ~prefix:(directory ^ "/") file

let indentation line =
  let n = String.length line in
  let rec at i =
    if i < n && (line.[i] = ' ' || line.[i] = '\t') then at (i + 1) else i
  in
  at 0

let words line =
  String.split_on_char ' ' (String.trim line) |> List.filter (( <> ) "")

let leading_name text =
  let n = String.length text in
  let rec stop i = if i < n && is_name_char text.[i] then stop (i + 1) else i in
  match stop 0 with
  | 0 -> None
  | _ when match text.[0] with '0' .. '9' -> true | _ -> false -> None
  | length -> Some (String.sub text 0 length)

let modifiers =
  [
    "pub";
    "pub(crate)";
    "private";
    "internal";
    "public";
    "protected";
    "static";
    "async";
    "override";
    "inline";
    "export";
    "fileprivate";
    "unsafe";
    "readonly";
    "final";
    "open";
    "suspend";
    "sealed";
    "partial";
  ]

type definition =
  | Function of string
  | Value of string * bool  (** Its name, and whether it is static. *)
  | Container of string  (** A type that holds members. *)

(* A value at a file's top: a name, perhaps its parameters and its type, then
   [=]. *)
let top_level line =
  match leading_name line with
  | None -> None
  | Some name -> (
      let n = String.length line in
      let rec equals i =
        match String.index_from_opt line i '=' with
        | None -> None
        | Some j
          when (j + 1 < n && (line.[j + 1] = '=' || line.[j + 1] = '>'))
               || (j > 0 && String.contains "!<>=" line.[j - 1]) ->
            equals (j + 2)
        | Some j -> Some j
      in
      match equals 0 with Some _ -> Some (Value (name, false)) | None -> None)

(* What [line] begins the definition of, if any. *)
let definition line =
  let all = words line in
  let rec after_modifiers static = function
    | word :: rest when List.mem word modifiers ->
        after_modifiers (static || word = "static") rest
    | rest -> (static, rest)
  in
  let static, rest = after_modifiers false all in
  let name_of = function word :: _ -> leading_name word | [] -> None in
  (* A Go method's receiver, before its name. *)
  let rec after_receiver = function
    | word :: rest when String.ends_with ~suffix:")" word -> rest
    | _ :: rest -> after_receiver rest
    | [] -> []
  in
  match rest with
  | "func" :: (word :: _ as rest) when String.starts_with ~prefix:"(" word ->
      Option.map (fun name -> Function name) (name_of (after_receiver rest))
  | ("func" | "fn" | "def" | "fun" | "function") :: rest ->
      Option.map (fun name -> Function name) (name_of rest)
  | "const" :: kind :: (_ :: "=" :: _ as rest)
    when not (String.contains kind ':') ->
      (* C#'s: its type, then its name. *)
      Option.map (fun name -> Value (name, true)) (name_of rest)
  | ("val" | "let" | "var" | "const") :: rest ->
      let rest = match rest with "mut" :: rest -> rest | rest -> rest in
      Option.map (fun name -> Value (name, static)) (name_of rest)
  | ("enum" | "object" | "struct" | "class" | "interface" | "record") :: rest ->
      Option.map (fun name -> Container name) (name_of rest)
  | _type :: name :: "=" :: _ when List.length rest < List.length all ->
      (* A field: its modifiers, its type, its name and its value. *)
      Option.map (fun name -> Value (name, static)) (leading_name name)
  | _type :: name :: _ when List.length rest < List.length all -> (
      (* A method: its modifiers, its type, and its name before its
         parameters. *)
      match leading_name name with
      | Some found
        when String.length name > String.length found
             && String.contains "(<" name.[String.length found] ->
          Some (Function found)
      | _ -> None)
  | name :: "::" :: _ when indentation line = 0 ->
      (* Haskell's signature of a function at the file's top. *)
      Option.map (fun name -> Function name) (leading_name name)
  | _ when indentation line = 0 -> top_level line
  | _ -> None

type helper = {
  name : string;
  container : string option;
  value : bool;  (** Whether it is a value, not a function. *)
  outside : bool;  (** Whether a file other than its own can name it. *)
  file : string;
  line : int;
}

(* A line that opens no scope of its own: blank, or a bracket that opens the
   body of the line above it or closes one. *)
let is_bracket line =
  let text = String.trim line in
  text = "" || text = "{" || String.contains ")]}" text.[0]

(* The first line above the line at [from] of [lines] at less indentation
   than [limit]: the scope that line is in. *)
let rec enclosing lines from limit =
  if from < 0 then None
  else if is_bracket lines.(from) || indentation lines.(from) >= limit then
    enclosing lines (from - 1) limit
  else Some from

(* The type [lines] defines around the line at [index], if that is the scope
   it is in. *)
let container_of lines index =
  match enclosing lines (index - 1) (indentation lines.(index)) with
  | Some j -> (
      match definition lines.(j) with
      | Some (Container name) -> Some name
      | Some (Function _ | Value _) | None -> None)
  | None -> None

(* Whether a file other than [file] can name what [line] defines: not
   private, nor, in a Rust or TypeScript file, which is a module of its own,
   left unmarked pub or export. *)
let seen_outside ~file line =
  let marks = List.filter (fun word -> List.mem word modifiers) (words line) in
  (not
     (List.exists (fun mark -> mark = "private" || mark = "fileprivate") marks))
  &&
  match Filename.extension file with
  | ".rs" -> List.exists (String.starts_with ~prefix:"pub") marks
  | ".ts" | ".js" | ".mjs" -> List.mem "export" marks
  | _ -> true

(* The helper the line at [index] of [file]'s [lines] is in: the line, if it
   defines one, else the scope it is in, by its indentation, past each value
   bound in a function, which is no helper, and each line that defines
   nothing. A line at a file's top that defines nothing is in none. *)
let helper_at ~file lines index =
  let rec at j =
    let line = lines.(j) in
    let level = indentation line in
    let found name container value =
      Some
        {
          name;
          container;
          value;
          outside = seen_outside ~file line;
          file;
          line = j + 1;
        }
    in
    let up () = Option.bind (enclosing lines (j - 1) level) at in
    match definition line with
    | Some (Function name) -> found name (container_of lines j) false
    | Some (Value (name, static)) -> (
        if level = 0 then found name None true
        else
          match container_of lines j with
          | Some container -> found name (Some container) true
          | None when static -> found name None true
          | None -> up ())
    | Some (Container _) -> None
    | None when level = 0 -> None
    | None -> up ()
  in
  at index

(* An import: C#'s [using var] and [using (] are statements. *)
let is_import line =
  match words line with
  | "using" :: ("var" :: _ | []) -> false
  | "using" :: word :: _ when word.[0] = '(' -> false
  | ("import" | "from" | "use" | "using" | "open" | "#include") :: _ -> true
  | _ -> false

(* [line] with each literal's text blanked, so a name in a string names no
   helper. *)
let unquoted line =
  let blanked = Bytes.of_string line in
  List.iter
    (fun quote ->
      List.iter
        (fun (start, close) -> Bytes.fill blanked start (close - start) ' ')
        (spans quote line))
    [ '"'; '\'' ];
  Bytes.to_string blanked

(* The marks of [file]'s language, by its extension: those a comment opens
   with, the pairs a block of comment is between, and those a string of
   lines is between, a docstring's among them. *)
let marks file =
  match Filename.extension file with
  | ".py" -> ([ "#" ], [], [ {|"""|}; "'''" ])
  | ".hs" | ".cabal" -> ([ "--" ], [ ("{-", "-}") ], [])
  | ".ml" | ".mli" -> ([], [ ("(*", "*)") ], [])
  | ".swift" | ".kt" | ".kts" | ".cs" ->
      ([ "//" ], [ ("/*", "*/") ], [ {|"""|} ])
  | ".go" | ".rs" | ".ts" | ".tsx" | ".js" | ".mjs" | ".java" | ".c" | ".h" ->
      ([ "//" ], [ ("/*", "*/") ], [])
  | ".csproj" | ".props" | ".targets" | ".xml" -> ([], [ ("<!--", "-->") ], [])
  | _ -> ([ "#" ], [], [])

(* Where [part] is in [text], from [from]. *)
let find text part from =
  let rec at i =
    if i + String.length part > String.length text then None
    else if is_at text i part then Some i
    else at (i + 1)
  in
  at from

(* Each of [file]'s [lines] that is prose: that is in a block of comment or
   a string of lines, or begins one, or a comment. A mark of a block is one
   outside a literal; the block runs to the mark that closes it. *)
let prose ~file lines =
  let comments, blocks, strings = marks file in
  let inside = ref None in
  let rec scan line bare i =
    match !inside with
    | Some close -> (
        match find line close i with
        | Some j ->
            inside := None;
            scan line bare (j + String.length close)
        | None -> ())
    | None -> (
        let at found opens close =
          Option.map (fun j -> (j, opens, close)) found
        in
        let first =
          List.filter_map
            (fun (opens, close) -> at (find bare opens i) opens (Some close))
            blocks
          @ List.filter_map
              (fun mark -> at (find line mark i) mark (Some mark))
              strings
          @ List.filter_map
              (fun mark -> at (find bare mark i) mark None)
              comments
          |> List.sort (fun (a, _, _) (b, _, _) -> compare a b)
        in
        match first with
        | (j, opens, Some close) :: _ ->
            inside := Some close;
            scan line bare (j + String.length opens)
        | (_, _, None) :: _ | [] -> ())
  in
  Array.map
    (fun line ->
      let text = String.trim line in
      let begins mark = String.starts_with ~prefix:mark text in
      let prose =
        Option.is_some !inside
        || List.exists begins comments
        || List.exists (fun (opens, _) -> begins opens) blocks
        || List.exists begins strings
      in
      scan line (unquoted line) 0;
      prose)
    lines

let helper_name helper =
  match helper.container with
  | Some container -> container ^ "." ^ helper.name
  | None -> helper.name

(* A file of an SDK's, with its lines, which of them are prose, and, each
   made once when asked for, its lines unquoted and the types it defines. *)
type source = {
  path : string;
  lines : string array;
  prose : bool array;
  unquoted : string array Lazy.t;
  containers : string list Lazy.t;
}

(* Whether [source]'s line at [index] names [helper]: by its type and name
   anywhere; by its name alone in its own file, and in another of its
   directory that defines its type, if it has one (a C# partial class's),
   or else that can name it. A line that defines it names it too, so is not
   a use. *)
let uses helper source index =
  let line = source.lines.(index) in
  let within =
    source.path = helper.file
    || Filename.dirname source.path = Filename.dirname helper.file
       &&
       match helper.container with
       | Some container -> List.mem container (Lazy.force source.containers)
       | None -> helper.outside
  in
  let could = contains line in
  (match definition line with
    | Some (Function name | Value (name, _)) -> name <> helper.name
    | Some (Container _) | None -> true)
  && (within && could helper.name
      && names_word (Lazy.force source.unquoted).(index) helper.name
     ||
     match helper.container with
     | Some container ->
         let qualified = container ^ "." ^ helper.name in
         could qualified
         && names_word (Lazy.force source.unquoted).(index) qualified
     | None -> false)

let by_place (a : site) (b : site) = compare (a.file, a.line) (b.file, b.line)

(* Each line of an SDK's [sources] that names the tree, through [links], and
   each that names a helper of it. *)
let sites tree links sources =
  let direct =
    List.concat_map
      (fun source ->
        let links =
          List.filter (fun link -> is_under link.scope source.path) links
        in
        Array.to_list source.lines
        |> List.mapi (fun index line ->
            if source.prose.(index) then None
            else
              List.find_map
                (fun segments ->
                  Option.map
                    (fun (path, item) ->
                      {
                        file = source.path;
                        line = index + 1;
                        named = Path path;
                        item;
                      })
                    (named_by tree links segments))
                (paths line))
        |> List.filter_map Fun.id)
      sources
  in
  let source_of file = List.find (fun s -> s.path = file) sources in
  let helper_of (site : site) =
    if site.item then None
    else helper_at ~file:site.file (source_of site.file).lines (site.line - 1)
  in
  let unique helpers =
    List.sort_uniq
      (fun (a : helper) b -> compare (a.file, a.line) (b.file, b.line))
      helpers
  in
  let taken = Hashtbl.create 256 in
  List.iter
    (fun (site : site) -> Hashtbl.replace taken (site.file, site.line) ())
    direct;
  let through helpers =
    List.iter
      (fun (h : helper) -> Hashtbl.replace taken (h.file, h.line) ())
      helpers;
    List.concat_map
      (fun helper ->
        List.concat_map
          (fun source ->
            List.init (Array.length source.lines) Fun.id
            |> List.filter_map (fun index ->
                let line = source.lines.(index) in
                if
                  Hashtbl.mem taken (source.path, index + 1)
                  || source.prose.(index) || is_import line
                  || not (uses helper source index)
                then None
                else (
                  Hashtbl.replace taken (source.path, index + 1) ();
                  Some
                    {
                      file = source.path;
                      line = index + 1;
                      named =
                        Helper (helper_name helper, helper.file, helper.line);
                      item = false;
                    })))
          sources)
      helpers
  in
  let first = unique (List.filter_map helper_of direct) in
  let once = through first in
  let beside =
    unique
      (List.filter_map
         (fun site ->
           match helper_of site with
           | Some h
             when (not h.value)
                  && List.exists
                       (fun (f : helper) -> f.value && f.file = h.file)
                       first
                  && not (List.mem h first) ->
               Some h
           | _ -> None)
         once)
  in
  List.sort by_place (direct @ once @ through beside)

let read_lines path =
  let text = In_channel.with_open_bin path In_channel.input_all in
  if String.contains text '\000' then None
  else
    Some
      (String.split_on_char '\n' text
      |> List.map (fun line ->
          if String.ends_with ~suffix:"\r" line then
            String.sub line 0 (String.length line - 1)
          else line)
      |> Array.of_list)

(* The link MSBuild's Content Link makes on [line] of [file], which copies the
   tree's directory [target]: the directory, under [file]'s, each file it
   includes is copied to. *)
let msbuild_link ~file line target =
  let key = "Link=\"" in
  let n = String.length line and m = String.length key in
  let rec find i =
    if i + m > n then None
    else if is_at line i key then
      Option.map
        (fun j ->
          {
            name = String.sub line (i + m) (j - i - m);
            scope = Filename.dirname file;
            target;
          })
        (String.index_from_opt line (i + m) '/')
    else find (i + 1)
  in
  find 0

(* Each file under [sdk]'s directory but those [generated] names, with its
   lines, and each symbolic link there. *)
let sources ~root ~generated sdk =
  let files, links = walk ~root (Coverage_sdk.name sdk) in
  ( List.filter_map
      (fun path ->
        if List.mem path generated then None
        else
          Option.map
            (fun lines ->
              {
                path;
                lines;
                prose = prose ~file:path lines;
                unquoted = lazy (Array.map unquoted lines);
                containers =
                  lazy
                    (Array.to_list lines
                    |> List.filter_map (fun line ->
                        match definition line with
                        | Some (Container name) -> Some name
                        | Some (Function _ | Value _) | None -> None));
              })
            (read_lines (Filename.concat root path)))
      files,
    links )

(* Each link into [tree] among an SDK's [sources] and [symbolic] links: each
   symbolic link into it, and each copy of it a build file makes. *)
let links tree sources symbolic =
  List.filter_map
    (fun (name, scope, target) ->
      match target with
      | Some (first :: (top :: _ as target))
        when first = checkout && List.mem top tree.tops ->
          Some { name; scope; target }
      | Some _ | None -> None)
    symbolic
  @ List.concat_map
      (fun source ->
        Array.to_list source.lines
        |> List.filter (fun line -> contains line "Link=\"")
        |> List.concat_map (fun line ->
            List.filter_map
              (fun segments ->
                match named_by tree [] segments with
                | Some (path, false) ->
                    msbuild_link ~file:source.path line (split_path path)
                | Some (_, true) | None -> None)
              (paths line)))
      sources

let refusals ~root ~tree ~generated registered =
  let tree = tree_of tree in
  List.concat_map
    (fun sdk ->
      let sources, symbolic = sources ~root ~generated sdk in
      List.map refusal (sites tree (links tree sources symbolic) sources))
    registered

(* Each line of a file under [sdk]'s directory but those [generated] names
   that names one of [references], as a word, outside prose: its file, its
   line and the reference. *)
let naming ~root ~generated sdk references =
  let sources, _ = sources ~root ~generated sdk in
  List.concat_map
    (fun source ->
      List.init (Array.length source.lines) Fun.id
      |> List.filter_map (fun index ->
          let line = source.lines.(index) in
          if source.prose.(index) then None
          else
            List.find_opt
              (fun reference -> names_word line reference)
              references
            |> Option.map (fun reference -> (source.path, index + 1, reference))))
    sources
