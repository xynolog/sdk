(* The job storage group: the names and subjects every implementation of the
   job queue uses on the broker (protocol/specs/src/jobs/storage.json), with
   the job types (JobType) and the motivations a mark job is told apart by
   (MarkJobParams), for the TypeScript SDK; the names alone, for the Rust
   SDK; for the Haskell SDK, which motivation each of MarkJobParams'
   branches is; and, for the TypeScript and Haskell SDKs, which schema each
   job type's params are (JobCreateCommand). Work queued by one
   implementation survives a switch to another only if both name these
   alike. Each name is stated; the bucket's record is a component; JobType is
   an enum of words; and MarkJobParams is told apart by a mapping, whose every
   entry names the one branch whose required motivation is that word, a word
   of Motivation; and JobCreateCommand is told apart by a mapping of its
   jobType, whose every entry names the one branch whose required jobType is
   that word, its params a component. *)

module T = Tables.Jobs_storage

let file = "jobs/storage.json"
let job_type = "components/schemas/JobType.json"
let mark_params = "components/schemas/MarkJobParams.json"
let motivation = "components/schemas/Motivation.json"
let create_command = "components/schemas/JobCreateCommand.json"

type t = {
  table : T.t;
  job_types : string list;
  mark_motivations : (string * string) list;
      (** Each of MarkJobParams' branches, in their order: the component it
          names, and its motivation. *)
  params_schemas : (string * string) list;
      (** Each of [job_types], in their order, and the component its job's
          params are. *)
}

(* A schema's enum, when each of its members is a word. *)
let words = function
  | Some (Schema.Schema { enum = Some literals; _ }) ->
      let words =
        List.filter_map
          (function Schema.String_literal w -> Some w | _ -> None)
          literals
      in
      if List.length words = List.length literals then Some words else None
  | _ -> None

(* Each of MarkJobParams' branches, by the component it names, and its
   motivation, refusing a branch that
   is no plain reference to a component whose required motivation is one word
   of Motivation, the mapping naming it for that word. *)
let branch_motivations ids schemas =
  let refusals = ref [] in
  let refuse file pointer message =
    refusals := { Decode.file; pointer; message } :: !refusals
  in
  let motivations =
    match words (List.assoc_opt motivation schemas) with
    | Some words -> words
    | None ->
        refuse motivation "/enum" "is no enum of words";
        []
  in
  let held =
    match List.assoc_opt mark_params schemas with
    | Some
        (Schema.Schema
           {
             one_of = Some branches;
             discriminator =
               Some { property_name = "motivation"; mapping = Some mapping };
             _;
           }) ->
        if List.length mapping <> List.length branches then
          refuse mark_params "/discriminator/mapping"
            "does not name each branch once";
        List.concat
          (List.mapi
             (fun i branch ->
               let pointer = Printf.sprintf "/oneOf/%d" i in
               match branch with
               | Schema.Schema ({ ref_ = Some ref_; _ } as s)
                 when Schema.keywords s = [ "$ref" ] -> (
                   let target, _ = Decode.resolve ids ref_ in
                   let branch_schema = List.assoc_opt target schemas in
                   let required =
                     match branch_schema with
                     | Some (Schema.Schema { required = Some r; _ }) -> r
                     | _ -> []
                   in
                   let held =
                     match branch_schema with
                     | Some (Schema.Schema { properties = Some properties; _ })
                       ->
                         words (List.assoc_opt "motivation" properties)
                     | _ -> None
                   in
                   match held with
                   | Some [ word ]
                     when List.mem "motivation" required
                          && List.mem word motivations
                          && List.assoc_opt word mapping = Some ref_.target ->
                       [ (Definitions.stem target, word) ]
                   | _ ->
                       refuse mark_params pointer
                         "names no component whose required motivation is one \
                          word of Motivation, mapped to it";
                       [])
               | _ ->
                   refuse mark_params pointer "is no plain $ref";
                   [])
             branches)
    | _ ->
        refuse mark_params ""
          "is no oneOf told apart by a mapping of its motivation";
        []
  in
  match List.rev !refusals with [] -> Ok held | errors -> Error errors

(* Each job type of [job_types], in their order, and the component its job's
   params are: the params of the branch of JobCreateCommand its mapping names
   for it, a plain reference to a component, that branch's required jobType
   that one word. A job type no branch is for, or a branch for none, is
   refused. *)
let params_schemas ids schemas ~job_types =
  let refusals = ref [] in
  let refuse pointer message =
    refusals := { Decode.file = create_command; pointer; message } :: !refusals
  in
  let plain_ref = function
    | Schema.Schema ({ ref_ = Some ref_; _ } as s)
      when Schema.keywords s = [ "$ref" ] ->
        Some ref_
    | _ -> None
  in
  let branches =
    match List.assoc_opt create_command schemas with
    | Some
        (Schema.Schema
           {
             one_of = Some branches;
             discriminator =
               Some { property_name = "jobType"; mapping = Some mapping };
             _;
           }) ->
        List.concat
          (List.mapi
             (fun i branch ->
               let pointer = Printf.sprintf "/oneOf/%d" i in
               match plain_ref branch with
               | None ->
                   refuse pointer "is no plain $ref";
                   []
               | Some ref_ -> (
                   let target, _ = Decode.resolve ids ref_ in
                   match List.assoc_opt target schemas with
                   | Some
                       (Schema.Schema
                          { properties = Some properties; required = Some r; _ })
                     -> (
                       match
                         ( words (List.assoc_opt "jobType" properties),
                           Option.bind
                             (List.assoc_opt "params" properties)
                             plain_ref )
                       with
                       | Some [ word ], Some params
                         when List.mem "jobType" r && List.mem "params" r
                              && List.assoc_opt word mapping = Some ref_.target
                         ->
                           let component, _ = Decode.resolve ids params in
                           [ (word, Definitions.stem component) ]
                       | _ ->
                           refuse pointer
                             "names no command whose required jobType is one \
                              word, mapped to it, and whose required params \
                              are a component";
                           [])
                   | _ ->
                       refuse pointer "names no object of required members";
                       []))
             branches)
    | _ ->
        refuse "" "is no oneOf told apart by a mapping of its jobType";
        []
  in
  let missing =
    List.filter (fun w -> not (List.mem_assoc w branches)) job_types
  in
  let extra = List.filter (fun (w, _) -> not (List.mem w job_types)) branches in
  List.iter
    (fun w -> refuse "/oneOf" ("has no branch for the job type " ^ w))
    missing;
  List.iter
    (fun (w, _) -> refuse "/oneOf" ("has a branch for " ^ w ^ ", no job type"))
    extra;
  match List.rev !refusals with
  | [] -> Ok (List.map (fun w -> (w, List.assoc w branches)) job_types)
  | errors -> Error errors

let derive (spec : Spec.t) =
  let table = spec.tables.jobs_storage in
  let refusals = ref [] in
  let refuse file pointer message =
    refusals := { Decode.file; pointer; message } :: !refusals
  in
  List.iter
    (fun (pointer, name) -> if name = "" then refuse file pointer "is empty")
    [
      ("/stream/name", table.stream.name);
      ("/stream/subjectRoot", table.stream.subject_root);
      ("/consumer/durableName", table.consumer.durable_name);
      ("/bucket/name", table.bucket.name);
    ];
  if
    not
      (List.mem_assoc
         ("components/schemas/" ^ table.bucket.record ^ ".json")
         spec.schemas)
  then
    refuse file "/bucket/record"
      (Printf.sprintf "is %s, which is no component" table.bucket.record);
  let job_types =
    match List.assoc_opt job_type spec.schemas with
    | Some (Schema.Schema { enum = Some words; _ }) ->
        List.filter_map
          (function
            | Schema.String_literal w -> Some w
            | _ ->
                refuse job_type "/enum" "has a member that is not a word";
                None)
          words
    | _ ->
        refuse job_type "" "states no enum";
        []
  in
  let errors_of = function Ok _ -> [] | Error errors -> errors in
  let marks = branch_motivations spec.ids spec.schemas in
  let params = params_schemas spec.ids spec.schemas ~job_types in
  match (List.rev !refusals, marks, params) with
  | [], Ok mark_motivations, Ok params_schemas ->
      Ok { table; job_types; mark_motivations; params_schemas }
  | errors, _, _ -> Error (errors @ errors_of marks @ errors_of params)

let typescript t =
  let module S = Typescript_syntax in
  let s = t.table in
  let constant ?(as_const = false) name about value =
    S.const name ~as_const ~about:[ Doc about ] value
  in
  let str text = S.Str text in
  let words = S.strings in
  {
    Output.path = "typescript/core/src/job-storage.ts";
    text =
      S.text
        {
          banner =
            Banner.typescript_lines
              ~authority:
                [
                  "protocol/specs/src/" ^ file ^ ", protocol/specs/src/"
                  ^ job_type ^ ",";
                  "protocol/specs/src/" ^ mark_params;
                ]
              __FILE__;
          body =
            [
              constant "JOBS_STREAM"
                "The work-queue stream every job is published into."
                (str s.stream.name);
              constant "JOBS_SUBJECT_ROOT"
                "The root of every job subject: a job is published on \
                 `<root>.<jobType>`."
                (str s.stream.subject_root);
              constant "JOBS_STREAM_SUBJECTS" ~as_const:true
                "The stream's capture filter: every subject under the root."
                (words [ s.stream.subject_root ^ ".>" ]);
              constant "JOBS_CONSUMER"
                "The durable consumer that holds each job's message as its \
                 lease."
                (str s.consumer.durable_name);
              constant "JOBS_BUCKET"
                ("The KV bucket holding one " ^ s.bucket.record
               ^ " per job, keyed by the job's id.")
                (str s.bucket.name);
              constant "JOB_TYPES" ~as_const:true "Every job type."
                (words t.job_types);
              constant "MARK_MOTIVATIONS" ~as_const:true
                "Every motivation a `mark` job has: the ones MarkJobParams is \
                 told apart by."
                (words (List.map snd t.mark_motivations));
            ];
        };
  }

(* Haskell's [markMotivation]: the motivation a MarkJobParams holds, by its
   branch. The branches' and motivations' constructor names are the ones
   the haskell-sdk group gives Xynolog.Types: a branch is the union's name and
   the component's. *)
let haskell t =
  let module H = Haskell_syntax in
  {
    Output.path =
      "haskell/sdk/generated/Xynolog/Internal/Generated/MarkMotivation.hs";
    text =
      H.text
        {
          banner =
            Banner.lines
              ~from_:
                ("protocol/specs/src/" ^ mark_params
               ^ " and protocol/specs/src/" ^ motivation)
              __FILE__;
          extensions = [];
          name = "Xynolog.Internal.Generated.MarkMotivation";
          imports =
            [
              H.import "Xynolog.Types"
                ~items:[ All "MarkJobParams"; All "Motivation" ];
            ];
          body =
            [
              Value
                {
                  about = [];
                  name = "markMotivation";
                  type_ = T_fun (T_name "MarkJobParams", T_name "Motivation");
                  clauses =
                    List.map
                      (fun (component, word) ->
                        {
                          H.patterns =
                            [
                              Constructor
                                ("MarkJobParams" ^ component, [ Otherwise ]);
                            ];
                          body =
                            Name ("Motivation" ^ String.capitalize_ascii word);
                        })
                      t.mark_motivations;
                };
            ];
        };
  }

(* Haskell's [jobTypeParamsSchema]: the schema a job's params are, by its job
   type, whose constructors the haskell-sdk group gives Xynolog.Types. *)
let haskell_params t =
  let module H = Haskell_syntax in
  {
    Output.path =
      "haskell/sdk/generated/Xynolog/Internal/Generated/JobParamsSchema.hs";
    text =
      H.text
        {
          banner =
            Banner.lines
              ~from_:
                ("protocol/specs/src/" ^ create_command
               ^ " and protocol/specs/src/" ^ job_type)
              __FILE__;
          extensions = [ "OverloadedStrings" ];
          name = "Xynolog.Internal.Generated.JobParamsSchema";
          imports =
            [
              H.import "Data.Text" ~items:[ Plain "Text" ];
              H.import "Xynolog.Types" ~items:[ All "JobType" ];
            ];
          body =
            [
              Value
                {
                  about =
                    [
                      "The schema a job's params are, by its job type \
                       (WORKER-CONTRACT R3).";
                    ];
                  name = "jobTypeParamsSchema";
                  type_ = T_fun (T_name "JobType", T_name "Text");
                  clauses =
                    List.map
                      (fun (word, component) ->
                        {
                          H.patterns =
                            [
                              Constructor
                                ( Haskell_sdk.Models.constructor "JobType"
                                    (Schema.String_literal word),
                                  [] );
                            ];
                          body = Str component;
                        })
                      t.params_schemas;
                };
            ];
        };
  }

(* TypeScript's [JOB_PARAMS_SCHEMAS]: the schema a job's params are, by its
   job type, which a worker reads a claimed job's params as. *)
let typescript_params t =
  let module S = Typescript_syntax in
  {
    Output.path = "typescript/sdk/src/job-params.ts";
    text =
      S.text
        {
          banner =
            Banner.typescript_lines
              ~authority:
                [
                  "protocol/specs/src/" ^ create_command ^ ",";
                  "protocol/specs/src/" ^ job_type;
                ]
              __FILE__;
          body =
            [
              S.import ~type_only:true
                [ "components"; "JobType" ]
                "@xynolog/core";
              S.const
                ~about:
                  [
                    S.Doc
                      "The schema a job's params are, by its job type \
                       (WORKER-CONTRACT R3).";
                  ]
                ~as_const:true
                ~satisfies:
                  (S.T_generic
                     ( "Record",
                       [
                         S.T_name "JobType";
                         S.T_keyof
                           (S.T_index (S.T_name "components", S.T_str "schemas"));
                       ] ))
                "JOB_PARAMS_SCHEMAS"
                (S.rows
                   (List.map
                      (fun (word, component) ->
                        S.entry (S.Ident word) (S.Str component))
                      t.params_schemas));
            ];
        };
  }

(* The Rust SDK's names (rust/sdk/src/job_storage.rs), which a broker-side
   implementation of the queue uses. *)
let rust t =
  let module R = Rust_syntax in
  let s = t.table in
  let constant name about value =
    R.Const
      {
        doc = [ about ];
        attrs = [];
        vis = Pub;
        name;
        ty = R.str_ty;
        value = R.Str value;
      }
  in
  {
    Output.path = "rust/sdk/src/generated/job_storage.rs";
    text =
      R.text
        ~header:(Banner.lines ~from_:("protocol/specs/src/" ^ file) __FILE__)
        [
          constant "JOBS_STREAM"
            "The work-queue stream every job is published into." s.stream.name;
          constant "JOBS_SUBJECT_ROOT"
            "The root of every job subject: a job is published on \
             `<root>.<jobType>`."
            s.stream.subject_root;
          constant "JOBS_CONSUMER"
            "The durable consumer that holds each job's message as its lease."
            s.consumer.durable_name;
          constant "JOBS_BUCKET"
            ("The key-value bucket holding one " ^ s.bucket.record
           ^ " per job, keyed by its id.")
            s.bucket.name;
        ];
  }

let files ~root:_ (spec : Spec.t) =
  Result.map
    (fun t ->
      [ typescript t; typescript_params t; haskell t; haskell_params t; rust t ])
    (derive spec)
