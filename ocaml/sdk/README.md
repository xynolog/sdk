# Xynolog OCaml SDK

[![codecov](https://codecov.io/gh/xynolog/sdk/graph/badge.svg?component=ocaml-sdk)](https://app.codecov.io/gh/xynolog/sdk/components)

Build an Eio application, script, or worker that talks to a Xynolog knowledge base. The SDK includes typed bus operations, sign-in, delegation, and live queries.

## Install

The package is not in opam's repository yet. Each [release](https://github.com/xynolog/sdk/releases) has its source as a file of its own, which opam installs by its address:

```sh
opam pin add xynolog https://github.com/xynolog/sdk/releases/download/v<version>/xynolog.<version>.tar.gz
```

Add `xynolog` to your application's Dune `libraries` stanza. Below 1.0 the minor is the break, so take releases up to the next minor in your opam file's `depends`:

```opam
"xynolog" {>= "<version>" & < "<next minor>"}
```

Here `<version>` is a release's, and `<next minor>` is the first release of the minor after it. The [builder guide](https://github.com/xynolog/docs/blob/main/builder/OCAML.md) shows how the client fits into an application.

## A first program

This connects to a knowledge base with an access token you already hold and prints the knowledge base's description of itself. Give it the gateway's URL and the token as its two arguments. [Sign in and connect](#sign-in-and-connect) is how a program comes to hold a token, and what `Client.connect` is handed.

```ocaml
open Xynolog

let () =
  let gateway = Sys.argv.(1) and token = Sys.argv.(2) in
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let http = Cohttp_eio.Client.make ~https:None (Eio.Stdenv.net env) in
  let call ~sw ~meth ~path ~query ~headers ~body =
    let response, body =
      try
        Cohttp_eio.Client.call http ~sw
          ~headers:(Cohttp.Header.of_list headers)
          ~body
          (Cohttp.Code.method_of_string meth)
          (Uri.with_query' (Uri.with_path (Uri.of_string gateway) path) query)
      with Failure message when message = "connection closed by peer" ->
        raise End_of_file
    in
    ( Cohttp.Code.code_of_status (Cohttp.Response.status response),
      Cohttp.Header.to_list (Cohttp.Response.headers response),
      (body :> Eio.Flow.source_ty Eio.Resource.t) )
  in
  let key () =
    let bytes = Cstruct.create 16 in
    Eio.Flow.read_exact (Eio.Stdenv.secure_random env) bytes;
    Cstruct.to_hex_string bytes
  in
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make_self_init ())
  in
  let transport_timing = Client_timing.transport_defaults in
  let session =
    Session.start ~sw ~clock ~timing:transport_timing ~initial_token:(Some token)
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing ~sw ~clock ~session ~client_id:(key ()) ~key ~gateway
      ~call ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  (match Client.Browse.kb client with
  | Ok description ->
      print_endline
        (Yojson.Raw.to_string (Records.Kb_description.to_json description))
  | Error { Request_failure.message; _ } -> prerr_endline message);
  Client.close client;
  Session.close session
```

Its Dune `libraries` are `xynolog eio_main cohttp-eio uri cstruct yojson`. The session renews nothing, so the client holds the token until the gateway refuses it. The adapter speaks plain HTTP: TLS is the adapter's, and for an `https` gateway the application gives `Cohttp_eio.Client.make` its `~https`. `~path` is the whole path of a request's URL, percent-encoded: that of the gateway's URL, when it has one, and then the operation's. The adapter puts it in place of the gateway's, as `Uri.with_path` does, and joins nothing to it. `~query` is what the request's URL asks after its path, as a read by checksum does, and `Uri.with_query'` percent-encodes it. It sends each body with the Content-Length the client puts in its headers, and chunked when they carry none, as for an upload with a source that states no length. The client hands `call` the body as a stream it reads piece by piece, but cohttp-eio 6.3.0 copies what it reads into its write buffer without waiting for the socket: an upload's source is read through, and its bytes held in memory, while the socket drains them, however slowly the gateway reads. A held file, `Records.Byte_source.Held` of its path, reaches `call` as the same stream a produced source does: the client opens it with `Eio.Path.open_in` for each sending, and states its size as the upload starts as its length, the one every sending states: a sending that finds it another size fails the upload as `Error`, sent no more. cohttp-eio says a gateway hung up without answering by raising `Failure "connection closed by peer"`; the adapter raises `End_of_file` for it, so the client counts it as the network's failure.

## Sign in and connect

- **Script.** Discover the issuer with `OAuth.discover`, obtain the user code with `OAuth.begin_device`, then call `OAuth.await_device` with the application's clock. To reuse the launcher's sign-in on Linux or macOS, open the launcher directory with `Sign_in_store.make` and select the stack with `Sign_in_store.session`.
- **Interactive application.** Use `Registry.begin_sign_in` to store the pending PKCE exchange and get the authorization URL. After the redirect, use `Registry.complete_sign_in` to consume the callback and verify the knowledge base. The registry keeps everything in the `Storage.t` it is given, whose `update` must commit atomically when several application contexts share it. `Registry.http_session_factory` builds each knowledge base's session over its gateway, as `Client.connect` does, and renews its sign-in at the issuer. Its client keeps the persisted queries and the stream's places for the person the gateway names, which the stored sign-in records, and writes them only while the stored sign-in names that person. Signing out, removing the knowledge base, a new sign-in in its place, and a session whose sign-in expires or is refused each delete every key of that person. `Registry.sign_out` and `Registry.remove` act on a knowledge base the registry holds an entry of or a sign-in is stored for, and refuse any other id as `Unknown_kb`, changing nothing. Each revokes the sign-in it forgets at the issuer that issued it, where the sign-in states a revocation endpoint, through the config's `http` and in a fiber on its `sw`: forgetting never waits on the issuer, and an issuer that refuses or does not answer changes nothing.
- **Agent.** Make the account's `Service_token` with a client secret or RSA key, and give it to `Agent.sign_in`. For RSA assertions, initialize Mirage's secure random generator and supply a fresh assertion ID. An account has one token in a process: a client the process makes as the same account asks the same `Service_token` for its token (`token`, `authorization`), and names a token refused to have it renewed (`renew`). A token that falls due, or that the agent and that client are both refused, is renewed for both by one grant.

Pass the credential session, Eio switch, clock, and gateway HTTP adapter to `Client.connect`, with the gateway's URL, which the adapter sends to, as `~gateway`, and the channels its bus subscribes to as `~global`: `Bus_registry.bridged_channels` for a full client. Each request is under the gateway's URL: the `~path` the adapter is given begins with that URL's own, so the adapter adds none. The application owns the HTTP adapter, the client, and the lifetime of its Eio switch. `~client_timing` and `~transport_timing`, both required, are what a caller may set of the timing a client and its transport keep: `Client_timing.client_defaults` and `Client_timing.transport_defaults`, or a record changed from them. The transport's record bounds every request it names, so each maker of a request to the issuer, a session or an agent takes it too (`~timing`). Every other timing is a constant of `Client_timing`. The [sign-in guide](https://github.com/xynolog/docs/blob/main/builder/SIGN-IN.md) describes the grants.

`Client.Auth.media_url` gives an address that opens one file of a resource by itself, for what is given an address and nothing else: an image, a media player, a download link. It takes the resource and the checksum of the file, and the address is under the client's `~gateway`. It is good for `expires_in_seconds`, counted from when it was asked for, and whoever holds it can read the file until then. Each call asks the gateway for a new one, so give a player its next before the one it has ends.

`Client.errors` says each failure of the client's transport, from its first request on. `State_units.Session.errors` says the session's own errors and what its client says, in the order met. The first reader of each is first given the latest said before it came. A registry's factory builds each knowledge base's session and reads none of its errors. `Registry.activate` reads them from the first thing the session said: `Registry.errors` says the session's own errors, and a refusal for lack of permission goes to the signals the factory was handed. A session the factory cannot build is said on `Registry.errors` as `session.construct-failed`. `Registry.close` closes the active session's client and then ends the session and `Registry.errors`, so what the client's closing flush meets is said first; an activation after it builds nothing. `Error_codes` names each code of the bus request, transport, job and session vocabularies of `protocol/specs/src/errors/codes.json`, from which it is generated.

## Eight verbs

The client's eight verb namespaces are `Client.Yield`, `Client.Mark`, `Client.Bind` and `Client.Frame` for writes, `Client.Browse`, `Client.Match` and `Client.Gather` for reads, and `Client.Beckon` for attention. `Client.Job`, `Client.Conversation`, `Client.Auth` and `Client.System` hold the rest of the [client surface](https://github.com/xynolog/protocol/blob/main/definitions/tables/client/surface.ml). Each namespace is the module type of `Namespace_types`, generated from that surface: a method takes the client and then its parameters, an id as its `Identifiers` type and a record as its `Records` type, and gives what the surface says it returns in `(_, Request_failure.t) result`.

The calls of `Client.Frame`, `Client.Mark`, `Client.Bind` and `Client.Conversation` that record something, `Client.Yield.turn`, and those of `Client.Job` that take, end or stop a job, take an `?instrument`: what it was done with, such as a model, a text extractor, an application or a pen, each a `Records.Instrument.t` with a `name`, and maybe a `provider`, a `version` and `settings`. An upload states one for each of its files, in that file's own request, an anchored text in its own, and `Client.Yield.create_from_token` one in its options: there each is a model, which `Records.Instrument.to_model` makes. It is your own word, which the knowledge base records beside who acted, and never checks. Each call says its own, and none is kept for the next. Who acted is never sent: the knowledge base names them, a person or software alike, from the account that made the call.

## A PDF's text

A PDF is annotated through its anchored text, its text with the place of each word, which is kept as one of the PDF's files. `Client.Browse.resource_anchored_text` asks for that file by its media type and unpacks it: which file it is, the knowledge base says. The words are found in its `text`, and `Annotations.text_under` gives the ones under a rectangle a person drew. `Annotations.pdf_fragment` writes the `Selector.fragment_selector` that holds such a rectangle, and `Annotations.pdf_rectangle` reads one back, or gives `None` where a selector finds none.

An anchored text may not be there yet, and reading it never waits for one. The `Records.Anchored_text_answer.t` is an `ExtractedText`, an `ExtractionDeclined`, which says why there is no text to read, or an `AnchoredTextAbsent` when nobody has added one. `Client.Yield.delegate_anchored_text` asks for the file to be read, and its follower says when the text is there. A program that has read a file itself adds its text with `Client.Yield.anchored_text`, an upload too: a `Records.Put_anchored_text_request.t` says which bytes it was read from, its `content_checksum`, and, where those have a text already, which one it `replaces`. A resource whose bytes are its text, such as a Markdown file, has no anchored text and needs none.

A program that holds such a file already unpacks it itself, with `Resources.unpack_anchored_text`.

## Conversations

A conversation is turns, each a message and the turn it comes after, so two turns after one are two branches. A message is a resource, which people and software annotate and refer to as any other. The caller makes the ids: a conversation begins with its first turn, and a message sent again under one turn's id is that turn. The [checked example](https://github.com/xynolog/sdk/blob/v0.8.6/ocaml/sdk/examples/conversation.ml) keeps a question and a model's answer to it.

A run is one time a model is asked. `Client.Conversation.start_run` records what it is given and shown before it is asked, `Client.Conversation.call_tools` each tool it calls before that is run, and `Client.Conversation.return_tool` what came of the call. The turn that has its answer ends the run, and `Client.Conversation.end_run` ends one that has none. A call's arguments are a `Records.Tool_arguments.t`, any JSON a tool takes, sent as it is. `Client.Yield.given_text` keeps a text a model is given, its instructions or the definitions of its tools. `Client.Yield.turn` adds a turn whose message the knowledge base has already, and `Client.Mark.name_conversation` names the conversation.

`Client.Browse.conversations`, `Client.Browse.conversation` and `Client.Browse.conversation_run` are [live queries](#live-queries) as the others are. No event says that a run called a tool, so a run is read again when it ends.

## Live queries

Get a query from `Client.Browse`, `Client.Match`, or `Client.Gather`, typed by the value it holds. Use `Client.fresh` for a fresh answer, or `Client.observe` for state updates until you release the observation. The [checked example](https://github.com/xynolog/sdk/blob/v0.8.6/ocaml/sdk/examples/builder.ml) reads and watches a resource.

For a durable cache, pass a `Storage_persister.persistence` to `Client.connect`: the storage, the knowledge base's id, and the key of the person signed in (`Storage_persister.person_key` of the did the gateway answers for their token). The client keeps each query `Kept_queries` names as a document of its own, under the keys every SDK uses, so a client of another SDK over the same storage reads what it wrote. Each stored value is held to its schema before it is read, and an entry that does not hold is skipped. The client debounces its writes, and writes where its stream was only after the queries' documents, while no kept query is fetching. A write the storage refuses stays owed, and the client says it on `Client.errors` as `session.save-refused`.

## Delegate work

A job is work somebody asks for and somebody does: a person or a program. Use `Client.Mark.delegate` or `Client.Yield.delegate` with the client, the job's parameters as their record, and callbacks for reports, a terminal failure, and closure. `?asked_of` names whom it is asked of, and without it anybody may take it. `on_report` is given the `Records.Job.t` as it was asked for, and then each time the queue has changed it: that somebody holds it, how far it is, and how it ended. A job that failed or was cancelled is given, and then `on_failure` says so. A job that is complete says in its `made` what the record has of it: the annotations counted, or the resource or the text named. The returned function releases the follower, and the job goes on. `Client.Yield.delegate_anchored_text`, which asks for a file to be read for its [text](#a-pdfs-text), is followed the same way.

A follower gives up on no job by itself: whoever has it may need days for it. It reads each change as the queue announces it, and asks how the job stands only where it may have missed one: when the stream opens again after a drop, when an announcement was refused, and when the queue let go of the job.

`Client.Job.create` asks for a job, a `Records.Job_description.t`, without following it, and `Job_description.job_description` reads from a job what it asks for. `Client.Browse.profiles` gives everybody the knowledge base knows by name, for whoever is to ask somebody.

`State_units.Jobs.make` gives every job of the knowledge base as one state, or, with a `~resource`, those of one resource, whoever asked for them: the open ones, and each that ended, for as long as the queue keeps it. `State_units.Jobs.state` holds a `Records.Jobs_state.t`: the jobs, oldest first, each a model `Records.Job.of_model` reads; whether they have been listed yet; and why the last listing failed. Read it with `State_value.get`, watch it with `State_value.observe`, and end the unit with `State_units.Jobs.dispose`.

## Do a job

`Client.Job.take` takes a job that waits, for the account that is signed in. `Client.Job.complete` and `Client.Job.release` end the attempt of whoever holds it: the one says it is done, and the other gives it back, to wait for somebody again. `Client.Job.cancel` asks for any job to be stopped. Each answers with whether it was `accepted`, and with the `job` as it stands, so somebody who comes too late is told who has it, and nothing fails.

## Run a worker

A worker is a program that takes jobs, one at a time. A program makes a `Worker.t` for each of its loops, once, as it starts: what it takes, each a `Records.Job_filter.t`, and the engine it does them with, where it uses one. A filter admits the `mark` jobs of one motivation, or the `yield` jobs that yield a resource, or the text of a file of one media type. `Client.Job.claim` gives the worker to a client, and `Claims.next` gives each job it comes to hold, on a switch of the job's own:

```ocaml
let worker = Worker.make ~engine [ highlighting ] in
let claims = Client.Job.claim client worker in
let rec work () =
  match
    Eio.Switch.run (fun sw -> Option.map do_job (Claims.next ~sw claims))
  with
  | Some () -> work ()
  | None -> ()
in
work ()
```

The claims are over, and `Claims.next` gives `None`, once `Claims.stop` was called, the client closed, or the worker was given to another client. Give the same worker to a client that takes the place of another, as after a new sign-in: a job's end that was not answered is said again before the worker claims.

- **Its client's stream names `Claims.job_claim_channels`**, and `Claims.job_commit_channels` where it commits. A stream that does not name the first cannot carry a worker's claims, which are refused once, as `bus.unsubscribed`, and over.
- **The client says who works here first**: each of its workers, by its id, with what it takes, its engine and its limits. It says so again when the stream opens again, when a worker is given to it or stopped, and when `Worker.set_limits` states a limit. The answer is what those workers hold, and a job that a killed run of the program left is ended then, as a failure that may be tried again.
- **The worker claims when it is idle**: once that is answered, each time the end of a job is, and when a job it takes is announced as waiting. `Claims.refused` says each claim and each list that was refused, and `Claims.stalled` each held job that shows no activity. The first reader of each is first given the latest said before it came, in order, so hear them before the first `Claims.next`.
- **A held job is described by its verb's params**, read once: `Worker.description` is a `Mark` or a `Yield`. A claimed job whose params are not its verb's is failed at once and never handed out.
- **It says how far it is** with `Worker.progress`, and with `Worker.checkpoint` what a later attempt resumes from.
- **It ends once**, by `Worker.Mark.complete` or `Worker.Yield.complete`, by `Worker.fail`, or by `Worker.release`, which gives it back with no try spent. The end is said until the queue has answered it, and the call gives the answer: whether it was `accepted`, and the `job` as it stands. The queue decides whether a job that failed is tried again. One whose switch ends before it was ended is failed.
- **A stop is signalled.** `Worker.cancelled` turns true when somebody asks for the job to be stopped, and when the queue has it held in this attempt no more. The work stops where it can, and says `Worker.release`.
- **`Claims.stop` gives back the job in hand**, and an end that is being said is waited for.

`Worker.commit` sends a batch of annotations as `mark:commit`, citing the job and the attempt, and gives `Ok ()` once the record says it has it. When no answer comes, or one that cannot be read, it sends the same batch again, for up to two minutes: an annotation is recorded once, by its `id`, however often it is sent. The record's refusal fails the commit at once. A commit that is over fails as its last sending did, and the record may hold the batch all the same. Ending the job, or `Claims.stop`, ends a commit that still waits, which fails as `bus.closed`; cancelling its fiber abandons it. Either way nothing more is sent. A batch of no annotations sends nothing. A `Records.Claim_options.t` states the waits: `mark_commit_timeout_ms`, half of a commit's time and the most one sending waits, and `mark_commit_again_ms`, how long after any failure but a timeout the batch is sent again.

A worker says what it does a job with, as the `~instrument` of each `Worker.commit` and of what ends the job. One that runs a model states it, and who provides it:

```ocaml
let instrument : Records.Instrument.t list =
  [ { name = model; provider = Some provider; version = None; settings = None } ]
```

It states the same on the upload of what a `yield` job made, which names the job and the attempt too. Each message carries what its call was given, and the job keeps none for the next. An end the SDK says of itself carries none. The worker says nothing else about itself: the knowledge base names it, from the account it signed in as, and refuses an annotation that states a `creator`, a `generator`, a `wasAttributedTo` or an `instrument` of its own.

Working on the SDK itself? See [CONTRIBUTING.md](https://github.com/xynolog/sdk/blob/main/CONTRIBUTING.md).
