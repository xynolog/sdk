# Changelog

The changes to the Xynolog SDK for OCaml, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `Records.Representation.t`, its `checksum` is a `string`, where it was an
  option.
- **Breaking:** `Service_tables.Archivist_layout` states every kind of file
  there is in a knowledge base's folder, as `files`: where it is, how it is
  written, the schema it keeps to, and who writes it (protocol#343). Its
  project file and the files that had a table of their own, `chosen_files`, are
  among them. A log's place is its `directory`, where it was its `path`, and
  `stack_directory` is where the stack's documents are. What the Archivist
  makes again from the record is a table of its own,
  `Service_tables.Archivist_derived`.
- **Breaking:** of the functions of `Service_texts`,
  `archivist_layout_files_inference_path` takes the place of
  `archivist_layout_stack_inference`,
  `archivist_layout_streams_resource_directory` that of
  `archivist_layout_streams_resource_path`, and so of a principal's and a
  conversation's, `archivist_layout_files_anchored_text_path` that of
  `archivist_layout_chosen_files_anchored_text_path`, and so of a message's and
  a given text's, `archivist_derived_files_view_path` that of
  `archivist_layout_view_path`, and `archivist_derived_files_storage_uri_path`
  that of `archivist_layout_storage_uri_index_path`.
  `archivist_layout_files_resource_events_path` and three more give the place
  of a file of events.
- **Breaking:** what a word of the Steward's rules means is stated with the
  rules (protocol#351). `Service_tables.Steward_rules` has `definitions`: each
  word that is defined, and each way for it to be so.
  `Service_tables.Steward_words` has `facts`, the words that need code of their
  own, where it had `predicates`. A part of a rule is a
  `Records.Steward_rule_part.t`, whose word is any there is.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of a `Records.Error_data.t`, `may_still_run` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun.

### Fixed

- A client's listeners are told what a delivery led to after the delivery. What
  a program published once its request was answered could be told before the
  reply, when an earlier listener of the reply waited; and what a listener
  published was always told before the later listeners had been told what it was
  published for: `beckon:sparkle` before its `beckon:hover`. What is published
  while the listeners are being told of something else is told after it, in its
  turn, and publishing it returns at once. What a listener of it raises no
  longer reaches whoever published it: it ends the client's switch, as it does
  at an event of the stream, or, where a signal's listener published it, is
  raised to that signal's publisher. A listener that waits for what it has itself
  published to be heard now waits for good, since that is told after it: at an
  event of the stream until the client is closed, and at a signal its publisher
  tells until the publisher's fiber is cancelled.

## 0.8.5

### Added

- `Records.Resource_origin.t`: the address a resource came from (`address`, an
  absolute URI) and how that address was learned (`learned`, the new
  `Enums.Origin_learned.t`: `Given`, `Read` or `Stated`). An upload states one
  as `Records.Put_binary_request.t`'s `originated_from`, a
  ``[ `ResourceOrigin ] Models.t``, which `Records.Resource_origin.to_model`
  makes, and its form carries it as JSON text in the field `originatedFrom`.
  One that states none sends no such field (Protocol c307272, protocol#267).
- `Wire_stream.untraced`: a frame's `source` without the trace it was sent
  under, which is the frame's `trace`.
- The sdk conformance driver's `put` takes `originatedFrom`, an object, for
  Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `Client.Job.create` asks for a job, a `Records.Job_description.t`, of the
  `?asked_of` it is given, and answers with the job, which its caller need not
  follow. `Client.Job.take` takes one that waits, and `Client.Job.complete` and
  `Client.Job.release` end the attempt of whoever holds it. Each is answered
  with whether it was `accepted` and the `job` as it stands, so somebody who
  comes too late is told who has it, and nothing fails.
- `Client.Job.workers`: the accounts whose programs take jobs, and what each of
  their workers accepts. `Client.Browse.profiles`: everybody a knowledge base
  knows by name, or those of some `?dids`, for whoever is to ask somebody by
  name.
- `Client.Mark.delegate`, `Client.Yield.delegate` and
  `Client.Yield.delegate_anchored_text` take an `?asked_of`, whom the job is
  asked of.
- `Worker.t`: one of the things a program runs that take jobs, with the id it
  was made with, what it `accepts`, and its `engine` and `limits` where it has
  them. A program makes each once, when it starts, and gives it to
  `Client.Job.claim` of whatever client it has. So the job in hand, and an end
  that was not answered, outlive a client that is replaced. A client tells the
  queue which workers it runs before any of them claims, and again when that
  changes, and ends what a killed run of the program left.
- A held job is given back with `Worker.release`, with the units it reached: it
  waits for somebody again, and no try is spent.
- What was made for a job, by the record and by nobody's word: the `made` of a
  `Records.Job.t` that ended, a `Records.Job_made.t`, which counts the
  annotations or names the resource or the text.
- `Job_description.job_description`: what a job asks for, read from the job.
- A resource's scope carries the recorded cancellation of a job,
  `job:cancelled` (protocol#273), and that a job was given back, `job:released`
  (protocol#328).
- `State_units.Jobs`: every job of a knowledge base, or of one of its resources,
  as one `Records.Jobs_state.t` a program reads and observes: this client's own
  and everyone else's, the open ones and each that ended in the last day
  (protocol#290). It lists them each time the stream opens and takes each change
  as the dispatcher announces it.
- `Client.Job.list`: one page of the jobs a knowledge base's queue has, or of
  one resource's, oldest first, the ended among them, a
  `Records.Job_list_response.t` (protocol#274 and protocol#290). Its
  `Records.Job_list_request.t` states a `limit`, 1 to 200, and the place the
  page begins `after`: the `next` of the page before. A page with no `next` is
  the last.
- `Client.Job.announce`: every `job:announce`, a job as the queue has it after a
  change, or the id of one the queue has let go of (protocol#290).
- A job's `metadata` has a `revision`, which each change of the job raises, and
  the `params` of a job of one annotation name it, as `annotation_id`
  (protocol#290).
- Who asked for a stop, and when: `cancel_requested` of a
  `Records.Job_running.t` and of a job that ended after it was asked for, a
  `Records.Job_stop_requested.t` (protocol#273, protocol#276 and protocol#328).
- `Records.Specific_resource.t` has a `selector`: the passage of its source it
  names, as a generation's citation states it (protocol#271).
- `Service_tables.Worker_generation_choices.table`: the tasks and the structures
  a generation can be asked for, each with the label a client offers it by
  (protocol#272).
- A resource holds several files, each a representation whose `rel` says what it
  is for (protocol#277). An upload brings further ones with it, as
  `Records.Put_binary_request.t`'s `representations`, a list of
  `Records.Put_representation_request.t`: `file`, `format`, `rel` (the new
  `Enums.Added_representation_role.t`), `storage_uri` and `language`. Its form
  carries a `representation` part for each, in order, and one
  `representationFields`, and neither when there are none. Its progress is one
  count, of the bytes of all its files, and its total is stated when each source
  states its length.
- `Client.Yield.representation` adds a file to a resource there is already, as
  `Client.Yield.resource` uploads one: awaited, it gives the
  `Records.Add_representation_response.t`, the representation as the resource
  holds it. `Http_wire.put_representation` is the request it sends.
- `Client.Browse.resource_representation`,
  `Client.Browse.resource_representation_stream` and `Http_wire.with_content`
  take a `?checksum`: the bytes of the resource's representation that has it,
  where they are the display's without one. The bus log's line of such a read
  states the checksum.
- The media type `application/vnd.apple.drawing`,
  `Enums.Supported_media_type.Application_vnd_apple_drawing`.
- The sdk conformance driver's `put`, `upload`, `upload-unsized` and
  `upload-held` take `representations`, for Protocol's
  `sdk/wire/content-upload-representations`. Bytes that are no base64 are a
  misuse there, where they ended the driver.
- `Records.Service_status.t` has a `container`, a `Records.Service_container.t`:
  the container a service runs in, by its name, the image it was started from,
  the most memory it may use and when it was started (protocol#281).
- `Service_texts` gains a function for each answer the Archivist gives a file
  added to a resource, such as
  `archivist_messages_http_representation_place_taken`, and for its refusal of
  new content sent to another place than the display's (protocol#277).
- `Records.Instrument.t` (protocol#279): one thing an act was done with, such as
  a model, a text extractor, an application or a pen. It has a `name`, and may
  have a `provider`, a `version` and `settings`: numbers, texts, and true or
  false, each a `Records.Instrument_settings_value.t`, under names of the
  writer's choosing. It is the caller's own word, which the knowledge base
  records beside who acted, and never checks. A `Records.Annotation.t`, a
  `Records.Resource_descriptor.t` and a `Records.Representation.t` have the
  `instrument` of the act that made them, and a
  `Records.Stored_event_response.t` its own.
- The calls that record something take an `?instrument`:
  `Client.Frame.add_entity_type`, `Client.Frame.add_entity_types`,
  `Client.Frame.add_tag_schema`, `Client.Mark.annotation`, `Client.Mark.delete`,
  `Client.Mark.archive`, `Client.Mark.unarchive`,
  `Client.Mark.update_entity_types` and `Client.Bind.body`, and a held job's
  `Worker.commit`, `Worker.Mark.complete`, `Worker.Yield.complete`,
  `Worker.fail` and `Worker.release`. An upload states one as
  `Records.Put_binary_request.t`'s `instrument`, each further file its own as
  `Records.Put_representation_request.t`'s, and a clone as
  `Records.Create_from_token_options.t`'s: each a list of
  ``[ `Instrument ] Models.t``, which `Records.Instrument.to_model` makes. Each
  call says its own, and none is kept for the next. A failure the SDK says of
  itself carries none.
- The sdk conformance driver's `put`, `upload`, `upload-unsized` and
  `upload-held` take an `instrument`, and so does each of their
  `representations`. The worker conformance driver's `commit`,
  `complete`, `fail` and `release` take one.
- `Identifiers.Principal_did` (protocol#296): the DID of a person or of an
  agent, a kind of id of its own.
- `Models.archivist_stream_name` (protocol#296): what a log of a knowledge
  base's record is called: `resources/` and a resource's id, `vocabulary`, or
  `principals/` and the DID of a person or an agent. The Archivist's routes
  gain those that read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- `Service_texts` gains a function for the Archivist's refusal to start over an
  event file that is in no log, `archivist_messages_boot_misplaced_events`, and
  those for what its two new routes refuse (protocol#296).
- The sdk conformance driver adds to a vocabulary through a running gateway, as
  `addEntityType`, `addEntityTypes` and `addTagSchema`, for Protocol's
  `sdk/live/vocabulary-added`.
- The sdk conformance driver takes `put-representation`, a file added to a
  resource, and its `get` and `get-stream` a `checksum`, for Protocol's
  `sdk/wire/content-add-representation`, `sdk/wire/representation-answer-lost`
  and `sdk/wire/representation-refused` (protocol#301).
  `Records.Conformance_step_backend.Backend.t` gains `Added`.
- `Service_texts` gains a function for the path of a directory that the
  Archivist's storage cannot flush, which the Archivist logs when it starts,
  `archivist_messages_logged_directory_not_flushed_fields_directory`
  (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `Client.Yield.message` uploads one as a turn, `Client.Yield.turn`
  makes a resource the knowledge base has a turn, and
  `Client.Mark.name_conversation` names the conversation. Their ids are kinds of
  their own, `Identifiers.Conversation_id`, `Identifiers.Turn_id`,
  `Identifiers.Run_id` and `Identifiers.Call_id`, and the caller makes them.
- `Client.Conversation`: what is recorded of a model run over a conversation
  (protocol#303). `start_run` says what the model is given and shown,
  `call_tools` each tool it calls, with its arguments, a
  `Records.Tool_arguments.t` of any JSON, `return_tool` what came of one, and
  `end_run` that the run ended with no answer. Each takes an `?instrument`, as
  `Client.Yield.turn` and `Client.Mark.name_conversation` do.
  `Client.Yield.given_text` keeps a text a model is given, its instructions or
  the definitions of its tools: the same text is one resource.
- `Client.Browse.conversations`, `Client.Browse.conversation` and
  `Client.Browse.conversation_run`: live queries of the conversations a
  knowledge base has, of one, as a `Records.Conversation.t`, and of one run over
  it, as a `Records.Conversation_run_detail.t` (protocol#303). They are asked
  again when a turn is added, a conversation is named, and a run starts or ends.
- `Records.Resource_descriptor.t`, `Records.Scored_resource.t` and
  `Records.Resource_created_payload.t` have a `made_as`, which says that a
  resource was made as a `message`, as `instructions` or as `tool-definitions`,
  and `Client.Browse.resources` takes `made_for_conversation`, which admits
  those alone, or none of them (protocol#303).
- `Http_wire.put_message`, `Http_wire.put_given_text`, `Http_wire.conversation`
  and `Http_wire.conversation_run`: the requests those calls send.
- `Retry.repeatable`: whether a request the gateway may have carried out already
  may be sent again.
- `Archivist_http` has the routes the Archivist keeps and reads conversations
  by, `Service_tables.Archivist_layout.t` where their files go, and
  `Service_texts` a function for each text the services say of them
  (protocol#303).
- The sdk conformance driver takes `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observes the three queries.
- `Bus_registry.facts`: a channel's `channel_facts`, and
  `Bus_registry.channel_facts`, every channel's, by its name. They are what the
  channel's payload is (`shape`, a `channel_shape`), the schema a payload
  emitted on it is validated against (`validate`), its `kind`, `audience` and
  `effect_`, whether it never crosses the wire (`in_process`), who may emit it
  (`may_emit`), whether its emitter may say what they did it with
  (`instrument`), how it is delivered (`delivery`), and the stamps its payload's
  schema declares (`stamps`). An event of the record's `shape`, a
  `Stored_event`, gives its `record_stream`: what the stream it is in is of
  (`kind`), and the member of the event that says which one (`named_by`). What
  is absent is `None`.
- `Bus_registry.scoped_channels`, the channels a resource's scope carries;
  `Bus_registry.persisted_event_types`, which `Bus.persisted_event_types` is;
  and `Bus_registry.limits_operations`, the operations that ask what an
  inference engine's limits are.
- `Bus_registry.Channels.mark_commit`, `weave_applied` and `bus_resume_gap` say
  what the bus registry says of them.
- `Bus_registry.user_field`: the member of a payload that a gateway stamps with
  who emitted it.
- `Client.Yield.anchored_text`, and `Http_wire.put_anchored_text`: the text of a
  file whose bytes are not its text, such as a PDF, with the place of each word,
  added as one of its resource's files (protocol#307). A
  `Records.Put_anchored_text_request.t` says which bytes it was read from, as
  `content_checksum`, and, where those have a text already, which one it
  `replaces`. A `Records.Representation.t` has a `content_checksum`, which says
  of an anchored text what it was read from.
- `Client.Yield.delegate_anchored_text`: asks a worker to read a file for its
  text, and follows the job (protocol#308). Its result, a
  `Records.Anchored_text_job_done.t`, says what became of the text. The follower
  waits for as long as the job runs.
- `Resources.unpack_anchored_text`: the text and the place of each word that
  such a file holds, or the decline that says why there is none.
- `Annotations.text_under`: the text under a rectangle on a page, for the quote
  of an annotation drawn there. It refuses a text with an item outside it, as
  `Annotations.annotation_of_span` does.
- `Annotations.pdf_fragment` and `Annotations.pdf_rectangle`: the
  `Selector.fragment_selector` that holds a rectangle on a page of a PDF, and the
  rectangle one holds, or `None` (protocol#329). A rectangle that no reader would
  find is refused with an `Invalid_argument`.
- `Bus_registry.Operations.job_ask`, by which a service has the queue hold a job
  that a rule asks for, and `Enums.Job_rule.t`, the rule: a job's `metadata`
  and the events of its attempts name it where nobody asked for the job
  (protocol#311). `Service_tables` gains what the service that asks goes by:
  `Steward_followed`, `Steward_rules` and `Steward_words`.
- `Service_texts` gains a function for each refusal of an anchored text, such as
  `archivist_messages_http_representation_text_replaced`, and for what a worker
  says of a file it reads.
- `Client_timing.reader_timeout_ms`, how long what reads a file for a worker may
  take over one page, and `Client_timing.max_generated_bytes_count`, how large a
  file a worker makes may be (protocol#308).
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods, for the workers of a
  machine (protocol#295). `Control.workers_list`, `Control.workers_add`,
  `Control.workers_remove`, `Control.workers_give` and
  `Control.workers_withdraw` are for the workers this machine runs: each is a
  `Machine_worker`, which can be added, removed, and switched on or off for one
  knowledge base. `Control.identity_workers_list`,
  `Control.identity_workers_grant` and `Control.identity_workers_revoke` are
  for the workers that other people run and one knowledge base lets in, each an
  `Identity_worker`.
- `Stack_start_params`, `Stack_stop_params` and `Logs_follow_params` take a
  `worker`, the name of the one worker that is meant. `Service_status` and
  `Log_record` have it too, for a worker's row and a worker's line
  (protocol#295).
- `Worker_pool` states the `workers` a machine provides beside those of its
  knowledge bases, each with the engine of each kind of job, as `Job_engines`
  has them (protocol#295).
- The control API's codes `control.unknown-worker` and
  `control.worker-name-taken` (protocol#295).
- `Records.Representation_not_acceptable`: a 406's body, which says why a
  resource has nothing of the media type asked for (protocol#339).

### Changed

- **Breaking:** a knowledge base's folder is called `.xyno`.
  `Service_tables.Archivist_layout` names it, as `folder`, and says where its
  project file and its stack's documents are, as `project_file` and `stack`.
  `Service_texts.archivist_layout_stack_inference` gives the place of an
  Inference document by its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `Service_texts.archivist_layout_streams_resource_path` and
  `Service_texts.archivist_layout_chosen_files_anchored_text_path` give the
  paths.
- **Breaking:** `Xynolog.Protocol_data` is gone from the library: only this
  repository's tests read Protocol's printed tree, through a loader of their
  own. `Xynolog.Service_tables`, `Xynolog.Retry_rules` and
  `Xynolog.Control_service_groups` still carry the tables the SDK keeps to.
- The release's archive leaves out `test/`, `probes/` and `conformance/`,
  which run only in this repository's checkout, where that tree is.
- **Breaking:** a representation's `rel` says only what it is for
  (protocol#277). `Records.Representation.Rel.t` is `Display`, `Source`,
  `Thumbnail`, `Preview`, `Optimized`, `Anchored_text` or `Other`: `Original`
  and `Derived` are gone. An SDK at this version refuses a resource whose
  representation a service still calls `original`, and an SDK of 0.8.4 or
  earlier refuses every resource whose display says `display`.
- **Breaking:** the `memory` of a stack document's `Records.Resources_limits.t`
  is a `Records.Memory_limit.t`, where it was a `string`, and a
  `Records.Service_status.t` literal states its `container` (protocol#281).
- **Breaking:** `Resources.primary_representation` and
  `Resources.primary_media_type` read the display, the representation whose
  `rel` is `Display`, wherever it is listed. They read the first one listed. A
  resource with no display has neither: no other representation stands in for
  it. `Client.Yield.create_from_token` takes a clone's format from its source's
  display too.
- **Breaking:** `Resources.primary_representation`,
  `Resources.primary_media_type` and `Resources.entity_types` take a
  `Records.Resource_descriptor.t`, which `Client.Browse.resource` holds. They
  took its ``[ `ResourceDescriptor ] Models.t``.
- **Breaking:** `Media_types.clone_format` takes a `string option`: the media
  type of a source's display, `None` when it has no display. It took a `string`.
- The live queries that show a resource, `Client.Browse.resource`,
  `Client.Browse.resources` and `Client.Match.resources`, ask again on
  `yield:representation-added` and `yield:representation-removed`: when a file
  is added to it or removed.
- **Breaking:** the `call` that `Client.connect`, `Http_wire.make`,
  `Agent.sign_in` and `Registry.http_session_factory` are given, and
  `Testing.call` and its `?content`, take a `~query` after `~path`: the names
  and values a request's URL asks with, which the adapter percent-encodes. An
  adapter over cohttp-eio sends `Uri.with_query' (Uri.with_path gateway path)
  query`. Only a read by checksum asks with any.
- **Breaking:** a `Records.Put_binary_request.t` literal states its
  `representations`, and a `Records.Resource_upload.t` literal its
  `representation` and `representation_fields`. A match that names every
  constructor of `Enums.Supported_media_type.t` names
  `Application_vnd_apple_drawing` too.
- **Breaking:** Protocol c307272 (protocol#267): the `originated_from` of a
  `Records.Resource_descriptor.t` and of a `Records.Scored_resource.t` is a
  `Records.Resource_origin.t`, where it was a `string` that no released service
  wrote. A reader built on an SDK of 0.8.4 or earlier refuses a reply that
  holds one. `Records.Put_binary_request.t`, `Records.Resource_upload.t`,
  `Records.Yield_create_command.t` and `Records.Resource_created_payload.t`
  gain an `originated_from`, so a record literal of any of them states one.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `Client.Job.status` gives a `Records.Job.t`, where it gave a
  `Records.Job_status_response.t`, which is gone. Its constructor is the state it
  is in, such as `JobComplete`, a `Records.Job_complete.t`. Its id, type,
  requester and creation time are in its `metadata`, and its `params` are there
  too. A dispatcher that answers the old shape is refused: a follower that asks
  one for a job's status ends with `error`.
- **Breaking:** a `Records.Yield_job_done.t` states its `citations`, those made,
  and its `citations_dropped`, those the model wrote that were not
  (protocol#271). A worker that completes a `yield` job states both, and a
  completion without them is refused.
- **Breaking:** a record literal states each member its record gains: a
  `Records.Specific_resource.t` its `selector`, and a
  `Records.Job_cancel_request.t` its `field_user_id`, which the gateway stamps
  and a client leaves `None`.
- **Breaking:** `Enums.Channel_name.t`, `Enums.Scoped_channel_name.t`,
  `Enums.Unscoped_channel_name.t` and `Enums.Operation_name.t` name the new
  channels, so a match that names every constructor of one names those too.
- **Breaking:** a job's follower gives the job itself (protocol#328): the
  `on_report` of `Client.Mark.delegate`, `Client.Yield.delegate` and
  `Client.Yield.delegate_anchored_text` is given a `Records.Job.t` as it was
  asked for, and each time the queue has changed it. It was given a
  `Records.Job_event.t` for each frame a worker sent. A job that waits again
  after a failure is given as that, with its `last_attempt`, and a job that
  failed or was cancelled is given before the follower fails with it. A follower
  gives up on no job by itself: whoever has it may be a person. So
  `Client.Yield.delegate` takes no stall deadline.
- **Breaking:** `Client.Job.claim` takes a `Worker.t`, and a
  `Records.Claim_options.t` holds waits alone and may be left out. It took what
  the worker accepts (protocol#328). `Claims.make` takes the same two, and no
  `?trace` and no `?on_cancel`. `Claims.next` takes the switch the job is held
  on: a job not ended when that ends is failed. `Claims.stop` takes no
  `?settle`.
- **Breaking:** a held job has no `start`: claiming it is what starts it.
  `Worker.Mark.complete`, `Worker.Yield.complete` and `Worker.fail` give a
  `Records.Job_reply.t` once the queue has answered, and say the end again until
  it does, where they returned once it was sent. `Worker.progress` and
  `Worker.checkpoint` give a `result`, and raise nothing. A held job has no
  `cancel`: asked to stop, it says `Worker.release`. Its `annotation_id` is
  gone, and its `attempt` is a `Records.Job_attempt.t`. `Worker.cancelled` is a
  `State_value.t`, and turns true as well when the queue no longer has the job
  held in this attempt (protocol#328).
- **Breaking:** `Job_filter.job_matches_filter` takes a `~filter` and a `~job`,
  each as the wire carries it, where it took the models of a filter and of a
  `job:queued`. `Worker.accepts` gives what a worker takes, where it compared a
  job with it (protocol#328).
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it (protocol#328).
- **Breaking:** `Client.Job.cancel`, which takes an `?instrument`, answers with
  a `Records.Job_reply.t` (protocol#328).
- **Breaking:** a `Records.Mark_job_done.t` states what was `found` and not what
  was `persisted`, and a `Records.Yield_job_done.t` names no resource: the job's
  `made` says what the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and its `instrument` is what the holder says of the end alone. The
  command that creates an annotation or uploads a file for a job names the
  `attempt` beside the `job_id` (protocol#328).
- **Breaking:** `Client.Mark.annotation` takes a
  `Records.Mark_annotation_request.t`, which has what a
  `Records.Create_annotation_request.t` has, and the `job_id` and the `attempt`
  of the job the annotation is for, where it is for one (protocol#332).
- **Breaking:** a `State_units.Mark.t` and a `State_units.Yield.t` hold the `job`
  as it stands, which `dismiss_job` lets go of, in place of its id, its progress
  and its outcome. `request_delegate` and `generate` take their params as a
  record and an `?asked_of` (protocol#328).
- **Breaking:** an `Error_codes.Bus_request.t` may be `Not_registered`, of a
  claim by a worker the queue was not told of, and is never `Unauthorized`: no
  account is refused a claim for what it is (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** a `Records.Engine_entry.t` and a `Records.Engine_with_limits.t`
  have no `jobs`: `Client.Job.workers` says what each worker accepts
  (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- **Breaking:** a commit nobody answered is sent again (protocol#302), for up to
  twice `mark_commit_timeout_ms`, two minutes unless it is stated, where
  `Worker.commit` asked the record whether the batch's last annotation was
  there. The record's refusal still fails it at once, and one that is over fails
  as its last sending did. A `mark:commit-ok` that cannot be read is still no
  yes: the batch is sent again, once, where the commit failed at once. The end
  of the job, or `Claims.stop`, waited for a commit. It now ends the commit,
  which fails as `bus.closed`. `Records.Claim_options.t` gains
  `mark_commit_again_ms`, how long after any failure but a timeout a batch is
  sent again. `Enums.Durability_evidence` is gone, and with it the `durability`
  of a completion and of a failure. `Claims.job_commit_channels` names the
  replies of `mark:commit` alone: a worker that asks for an annotation names
  `browse:annotation-requested`'s itself.
- **Breaking:** `Media_types.storage_file_name` answers a `string option`: none
  for a media type the registry has no row for, where it answered a name with no
  extension.
- **Breaking:** Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`,
  which `Enums.Supported_media_type.t` gains as `Audio_mp4`. A match that names
  every constructor names it too.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `Records.Mark_archive_command.t` has no `storage_uri` and no
  `keep_file`, and `Records.Mark_unarchive_command.t` has no `storage_uri`.
  `Mark.archive` and `Mark.unarchive` never sent one. The service text
  `archivist_messages_refusals_unarchive_without_file` is gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `Yield.resource` and `Yield.create_from_token` fail for such a place, and a
  generation that names one fails once its content is made. `Service_texts`
  gains the words of the refusal,
  `archivist_messages_refusals_storage_uri_hidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `Service_texts` gains the words of the refusal,
  `archivist_messages_http_content_range_not_satisfiable`.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `Annotations.annotation_of_span` and
  `Annotations.annotation_of_resource` take no `generator`, and
  `Records.Put_binary_request.t` and `Records.Yield_create_command.t` have none.
  An annotation that states a `creator`, a `generator`, a `was_attributed_to` or
  an `instrument` of its own is refused. What a generator's `provider`, `model`
  and `parameters` said, a `Records.Instrument.t` says in its `provider`, `name`
  and `settings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279).
  `Records.Agent_software.t` has no `provider`, `model` or `parameters`, and
  `Records.Agent_person.t` no `nickname`, `email`, `email_sha1` or `homepage`;
  neither has an `extra`. `Records.Agent_organization` is gone, and with it the
  `AgentOrganization` of `Records.Agent.t`. An agent's `field_id` is required.
  The `generator` of a `Records.Annotation.t`, a `Records.Resource_descriptor.t`
  and a `Records.Resource_created_payload.t` is one agent, never a list, and a
  `Records.Resource_cloned_payload.t` has one; both payloads always state
  `generator`, `creator` and `was_attributed_to`. This SDK refuses an agent that
  has any other member, as a log written by an earlier release may hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `Bus_registry.Channels.principal_profile`,
  `session_joined` or `session_left`: an emit of one is refused as
  `Wire_stream.Not_emittable`. A worker's account needs no role.
- **Breaking:** a record literal states the `instrument` its record gains, `None` where it says
  none, as a `Records.Put_binary_request.t`'s and a
  `Records.Create_from_token_options.t`'s do. A module of your own of
  `Namespace_types.Frame`, `Namespace_types.Mark` or `Namespace_types.Bind`
  must take the `?instrument` too.
- Of the refusals in `Service_texts`,
  `archivist_messages_refusals_annotation_with_provenance` takes the place of
  `archivist_messages_refusals_annotation_with_creator`,
  `archivist_messages_refusals_executor_not_software`,
  `archivist_messages_refusals_generator_not_executor`,
  `archivist_messages_refusals_multi_agent_annotation` and
  `archivist_messages_refusals_multi_agent_create`.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `Records.Create_from_token_options.t` has a
  `storage_uri`, and `Yield.create_from_token` sends it as it is given. The SDK
  made the place from the clone's title, at the root of the working tree, so two
  clones with one title shared a file, and a title with no letter a to z and no
  digit failed. `Media_types.storage_file_name` makes a file name from a title,
  for a program that proposes a place.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave `()`. `Client.Frame.add_entity_type` gives `true`
  for a type the knowledge base did not have, and `Client.Frame.add_tag_schema`
  for a schema that is new or differs from the one under its id; each gives
  `false` where there was nothing to change. `Client.Frame.add_entity_types`
  gives the types that were new, in the order they were given. An Archivist
  that does not say is refused.
- **Breaking:** an add that changes nothing is not recorded, and
  `frame:entity-type-added` or `frame:tag-schema-added` does not follow it
  (protocol#296). Go by what the call gives, and do not wait for the event.
- **Breaking:** the record has a log for each resource, one for the vocabulary,
  and one for each person and agent, where the last two shared one under
  `__system__` (protocol#296). `Service_tables.Archivist_layout` has `streams`,
  of a `resource`, the `vocabulary` and a `principal`, in place of
  `event_stream` and `system_stream`, and `projections` in place of
  `system_projections`. A `Records.Archivist_stream.t` has the `name` of its
  log, where it had a `resource_id`. `Service_tables.Smelter_applied` and
  `Service_tables.Weaver_folded` state which kinds of log each service
  `follows`.
- **Breaking:** the Archivist's `getResourceEvents` is at
  `GET /events/resources/{resourceId}`, where it was at
  `GET /events/{resourceId}` (protocol#296).
- Of the functions of `Service_texts`, `archivist_layout_streams_resource_path`
  takes the place of `archivist_layout_event_stream_path`,
  `archivist_messages_http_resource_events_bad_request` that of
  `archivist_messages_http_events_bad_request`, and
  `archivist_messages_http_resource_events_read_failed` that of
  `archivist_messages_http_event_read_failed`.
- Protocol 922c28a (protocol#304): a new resource replaces no file.
  `Yield.resource` and `Yield.create_from_token` fail as `conflict` for a place
  where a file of other bytes is, or where a resource has one, though it be
  archived or its file gone, and a generation that names such a place fails
  once its content is made. The Archivist replaced the file that was there.
  `Service_texts` gains the words of the refusals,
  `archivist_messages_refusals_storage_uri_taken`,
  `archivist_messages_http_upload_place_empty` and
  `archivist_messages_http_representation_place_empty`.
- **Breaking:** `Wire_stream.Invalid_frame` and `Wire_stream.Unknown_channel`
  state the event's `id`, as `Wire_stream.Frame` does.
- A listener that waits no longer keeps the stream from being read. What comes
  meanwhile is kept in memory, and given to the listeners in order once it
  returns.
- **Breaking:** what refers to a resource is an annotation or a conversation
  (protocol#303): the `referenced_by` of a
  `Records.Get_referenced_by_response.t` is a list of
  `Records.Incoming_reference.t`, each an `AnnotationReference`, whose
  `Records.Annotation_reference.t` takes the place of
  `Records.Get_referenced_by_response_referenced_by_item.t`, or a
  `ConversationReference`. Each says which it is by its `kind`, and a reply
  whose references have none is refused.
- **Breaking:** a record literal states each member its record gains
  (protocol#303): a `Records.Browse_resources_request.t` its
  `made_for_conversation`, a `Records.Resource_descriptor.t`, a
  `Records.Scored_resource.t` and a `Records.Resource_created_payload.t` their
  `made_as`, a `Records.Client_refresh_refresh_item_on_names.t` and a
  `Records.Conformance_step_observe_observe.t` their `conversation` and `run`, a
  `Records.Weaver_health_reconcile_summary.t` its `conversations_checked`, and a
  `Service_tables.Archivist_layout.t` its `chosen_files`. A match that names
  every constructor of an enum names the new ones: of channels, of operations,
  of what a live query is asked per, and of what the conformance backend does.
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names it, so it carries none and is sent again as any other; a text a
  model is given carries none, and the client does not send it again but with a
  renewed credential.
- **Breaking:** the address an image, a media player or a download link is given
  opens one file of a resource (protocol#314). `Client.Auth.media_url` takes the
  place of `Client.Auth.media_token`, which gave a token to make an address of:
  it takes the resource and the checksum of the file, and gives a
  `Records.Media_url.t`, whose `url` is the whole address. It opens that file
  for as long as `expires_in_seconds` says, counted from when it was asked for,
  and each call asks for a new one. `Http_wire.media_url` takes the place of
  `Http_wire.media_token` and gives the same record, where that gave the
  answer's text. It needs a gateway of the same Protocol: an answer that does
  not say how long its token is good for fails the call as `Error`, with the
  answer's status, saying that it has no `expiresInSeconds`.
- **Breaking:** `Client.connect`, `Http_wire.make` and `Agent.sign_in` take a
  `~gateway`: the gateway's address, an absolute URL, which their `~call` sends
  to. Each request, and each address `Client.Auth.media_url` gives, is under it:
  the `~path` that `~call` is given is the whole path of the request's URL, the
  gateway's own and then the operation's, where it was the operation's alone. An
  adapter that sends to `Uri.with_path gateway path`, as the README's does,
  stays as it is, and now reaches a gateway whose address has a path. One that
  puts the gateway's path before `path` itself no longer does.
  `Registry.http_session_factory` takes what it took, and gives each client the
  address of its knowledge base's gateway. `Testing.call` answers as a gateway
  whose address has no path.
- **Breaking:** a record literal of a `Records.Media_token_request.t` or a
  `Service_tables.Gateway_media_token.claims` states its `checksum`, and one of
  a `Records.Media_token_response.t` its `expires_in_seconds` (protocol#314). A
  module of your own of `Namespace_types.Auth` has a `media_url` where it had a
  `media_token`.
- The sdk conformance driver takes `media-url`, with a `resource` and a
  `checksum`, in place of `media-token`, for Protocol's `sdk/wire/media-url`
  (protocol#314). `Records.Conformance_step_backend.Backend.t` gains
  `Address_opened`, and `Service_texts` a function for the checksum a media
  token states, `gateway_media_token_claims_checksum`.
- A reply that is not its schema's fails saying its first fault in the words
  every SDK says one in, as `Refusals.said` gives them: that it has no `turns`,
  where it said that its member turns is refused, and that it is malformed when
  it is no JSON. The answer to an upload still says only that it names no
  resource, or no representation. `Request_outcome.unreadable` takes that
  `?fault`, and `Http_wire.unreadable` makes the same failure as the
  transport's.
- `Client.Mark.delegate` and `Client.Yield.delegate` are told how their job
  goes, and ask for its status on no timer (protocol#309). They read
  `job:announce`, and ask for the status only where they may have missed
  something: the stream opened again after a drop, an announcement was refused,
  or the queue let go of the job. An ask that failed and may yet be answered is
  made again after `job_ask_again_ms`.
- **Breaking:** the `job_status_poll_ms` of a `Client_timing.client` is
  `job_ask_again_ms`, and how long `State_units.Jobs` waits to list again after
  a failure that may pass, as before (protocol#309).
- **Breaking:** a channel's `Bus_registry.facts` take the place of
  `Bus_registry.payload`, its `shape` now, whose `Schema`, `Envelope` and
  `Stored_event` were `Component`, `Envelope` and `Recorded`; of `delivery`,
  `audience`, `in_process` and `operation_effect`, which is `effect_`; and of
  `channel_schemas`, which gave its `validate`.
- **Breaking:** `Bus.emit`, `Http_wire.emit` and `Wire_stream.encode_emit` take
  every channel somebody may emit, an operation's replies and the events of the
  record among them, and refuse one nobody may: `encode_emit` as
  `Not_emittable`, and the other two with an `Http_wire.Failed`, coded
  `Bad_request`, that says so. `Bus_registry.emittable` is gone: a channel's
  `may_emit` says who may.
- `Bus_registry.bridged_channels` names the channels it did, in the order of the
  bus registry's event map.
- **Breaking:** a payload a client receives holds a member the gateway stamps on
  it (`_userId`, `_roles`) only where its channel's schema declares it, as every
  other SDK's does. It held both on every channel, and one of them malformed
  refused a payload that does not declare it. Who emitted a frame is the
  `user_id` of its `Records.Delivered.t`, and the `source` of a
  `Wire_stream.Frame` is the payload as it came, stamps and all.
- **Breaking:** `Client.Browse.resource_anchored_text` reads the text from the
  resource's files, and never waits (protocol#307). It is one request, for the
  resource with `Accept: application/vnd.xynolog.anchored-text+json`, and the
  knowledge base chooses the text that was read from the display's present bytes
  (protocol#339). An answer is never `unknown`: a resource nobody has is a
  request that fails. `Http_wire.anchored_text` gives a
  `Records.Anchored_text_answer.t`, where it gave the JSON text of one.
- `Client.Browse.resource_graph` asks for the resource with
  `Accept: application/ld+json` (protocol#339). What it gives is the same.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). The `Yield` description of a held job is a
  `Records.Yield_job_params.t`, which is a `GenerationJobParams` or an
  `AnchoredTextJobParams`, and a `yield` job's result may be an
  `AnchoredTextJobDone`.
- **Breaking:** a `Records.Yield_job_filter.t` has `params`, which say what the
  jobs it admits yield and, of a text, from which media type (protocol#308).
- **Breaking:** the `engine` of a `Records.Worker_engine_health.t` may be
  `None`: a worker's engine that reads files for their text has no model. A
  `Records.Worker_engine_config.t` is one of the two (protocol#308).
- **Breaking:** an `Enums.Extraction_method.t` may be `Transcribed`, a text
  somebody wrote out, and is no longer `Text_passthrough` (protocol#307). The
  anchored text's own type, `application/vnd.xynolog.anchored-text+json`, is an
  `Enums.Supported_media_type.t`. A `Media_types.text_source` is `Derived` where
  it was `Pdf_text_layer`.
- **Breaking:** `Annotations.fragment` is `Annotations.pdf_fragment`, and gives
  the `Selector.fragment_selector` itself, where it gave its value
  (protocol#329).
- **Breaking:** a client learns of what was added to a resource just as it
  opened it (protocol#333). The gateway says where a resource's scope begins
  on the first stream that carries it, in a `bus:resume-gap` for a new reason,
  `No_last_event_id`. The client asks once more for what it holds of the
  resource, and resumes from there afterwards. It learns the same way of what
  was recorded while its stream was down, or while nobody observed the
  resource, where nothing had come on the scope before. That gap carries no
  `lastEventId`, so `last_seen_id` of a `Records.Bus_resume_gap.t` is a
  `string option`. `metadata`, a `Records.Bus_resume_gap_metadata.t option`,
  is new, and its `sequence_number` is the last event the gap stands for. A
  client takes that place from the gap's id, as from any frame of a scope: it
  took one only on the channels of recorded events, and so passed over a gap's.
- **Breaking:** a record literal states each member its record gains: a
  `Records.Stack_start_params.t`, a `Records.Stack_stop_params.t`, a
  `Records.Logs_follow_params.t`, a `Records.Service_status.t` and a
  `Records.Log_record.t` its `worker`, and a `Records.Worker_pool_spec.t` its
  `workers` (protocol#295).
- **Breaking:** `Error_codes.Control.t` has `Unknown_worker` and
  `Worker_name_taken`, so a match that names every constructor of it names
  those too (protocol#295).
- A resource's name has at least one character and at most 1,024
  (protocol#338): the `name` of a `Records.Put_binary_request.t` and of a
  `Records.Create_from_token_options.t`, and the `title` of a
  `Records.Generation_job_request.t`, which the document a job writes is called
  by. What an act was done with is bounded too: at most 16 of
  `Records.Instrument.t`, each with at most 64 `settings`, whose names have at
  most 64 characters, and at most 256 characters in its `name`, its `provider`,
  its `version` and each text among its settings. The `model` of a
  `Records.Engine.t` has at most 256 too. A knowledge base refuses what is
  longer.
- **Breaking:** a scan is read in the language its resource is in, and one in a
  language that nothing can read is declined for that (protocol#336):
  `Enums.Extraction_declined_reason.t` and the `reason` of a
  `Records.Job_declined.t` and of a `Records.Smelt_settled.t` gain
  `Language_not_taken`. An SDK of 0.8.4 or earlier refuses a reply that says
  so.

### Removed

- **Breaking:** `Http_wire.reply` and `Wire_stream.encode_envelope`:
  `Http_wire.emit` and `Wire_stream.encode_emit` take an operation's replies.
- **Breaking:** `Client.Job.poll_until_complete`, `Records.Job_poll_options`,
  `Models.job_poll_options`, `Client_timing.job_poll_ms`,
  `Client_timing.job_poll_timeout_ms` and the `job_silence_ms` of a
  `Client_timing.client` (protocol#309). `Client.Mark.delegate` and
  `Client.Yield.delegate` give a job's end when it comes, and `State_units.Jobs`
  each change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): `Client.Job.queued`, `Client.Job.progress` and
  `Client.Job.fail`, the streams of them, with `Records.Job_event`,
  `Records.Job_complete_command` and `Records.Job_fail_command`; `job.stalled`,
  of `Error_codes`; the stall deadline of a generation,
  `Client_timing.generation_stall_floor_ms` and what goes with it; how long a
  follower waited in silence, `Client_timing.delegate_silence_ms`; and
  `Claims.will_retry_after`, for the dispatcher alone decides whether a job is
  tried again. `Client.Job.announce` gives each job as it stands. The channels
  `job:assign`, `job:cancel`, `job:complete`, `job:fail`, `job:queued`,
  `job:start`, `job:started` and `mark:delegate-timeout` go with it, and so do
  `job:limits-requested`, `-result` and `-failed`: a worker's `limits` are
  listed with it.
- **Breaking:** what made one claim by hand, for a worker's claims are its
  client's (protocol#328): `Worker.claim`, `Worker.await_settled` and
  `Worker.notify_cancelled`.
- **Breaking:** the realm's role `xynolog-worker` (protocol#328): the queue asks
  who a worker is, and for no role.
- **Breaking:** `Discovery` (protocol#317). It read the document a launcher
  wrote of the knowledge bases it manages, for Xynolog's web app, and both are
  gone. The document's types leave `Records` with it: `Discovery_document`,
  `Discovery_state`, `Discovery_read`, `Discovery_managed`, `Discovery_absent`,
  `Discovery_unchanged` and `Discovery_diff`; and so do
  `Enums.Discovery_absent_reason`, `Records.Client_discovery_absent`, the table
  of those reasons, and `Client_timing.discovery_interval_ms`. What a launcher
  manages is its control API's to say, in a `Records.Knowledge_base_status`.
- **Breaking:** the service role `browser` (protocol#317), of
  `Enums.Service_role` and of a `Records.Settings_path_params`' `document`, and
  its stack document's types, `Records.Browser` and `Records.Browser_spec`. A
  launcher released before this still names the role in its status, so a
  program that reads one moves with its launcher.
- **Breaking:** the path `/resources/{id}/jsonld`, and the `Link` header that
  named it (protocol#339). A resource's own address gives its description to who
  asks for `application/ld+json`. `Archivist_http.get_resource_json_ld` goes:
  the Archivist gives the description by `Archivist_http.get_resource_content`,
  asked the same way. And `Service_texts.archivist_messages_http_jsonld_not_found`
  goes, whose place `archivist_messages_http_content_no_resource` takes.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five; `Records.Anchored_text_entry` and the other types of an entry, its stamp
  and its write; the reason `unknown` for a text's absence;
  `Client_timing.anchored_text_reask_ms` and `generated_text_asks_count`; the
  channels `smelt:rebuild-anchors`, `-ok` and `-failed`; `pdfsAtOnce` and
  `anchoredTextDir` of the services' settings; the functions for what is gone;
  and the span `content.get_anchored_text`.

### Fixed

- `Client.Yield.resource` and `Client.Yield.create_from_token` give the new
  resource's id. The `resource_id` they gave was the whole text of the
  gateway's answer, `{"resourceId":"..."}`.
- A client whose stream drops while a replacement for it is opening reads its
  views again, however soon the replacement opens. When it opened at once, the
  drop went unseen, and what was said during it was missed.
- Every listener is given each event, though one of them waits while the client
  replaces its stream, as it does when it takes up a resource's scope. Closing
  the old stream cancelled the listener that waited, and those after it were
  never given the event.
- `Bus.answer`, called from a listener, sends its answer whole though the client
  replaces its stream meanwhile. The old stream's end cut it off, and nobody was
  answered.
- A refused frame that both streams carry is given to the listeners once, and
  one that names no channel is reported once. Each was given twice.
- No number in the `viewrect` of an annotation that `Annotations.annotation_of_span`
  builds is written with an exponent, which no reader takes. A very small one was
  written as `5e-05`, and the annotation was then shown nowhere.

## 0.8.4

### Added

- `Knowledge_graph_views.derive_views`: the flat views of a knowledge graph's
  main resource, its `connections`, `cited_by`, `cited_by_count` and
  `sibling_entity_types`, read for a focal annotation where one is given, as
  Protocol's `librarian/derive-views-cases.json` states them. They are the
  generated `Records.Knowledge_graph_views.t`, of `Records.Graph_connection.t`s
  and `Records.Graph_citer.t`s.
- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `KnowledgeGraphViews`, `GraphConnection` and `GraphCiter`: the types of
  Protocol's component schemas of a knowledge graph's views (protocol#176),
  generated as every component's is.
- The worker conformance driver runs each job it is handed as a worker's code
  does, in a span of its own, `job:{jobType}`, carrying the job's id as
  `job.id`: begun in the trace the job states, where the job is handed to it,
  and ended once it has settled the job. Everything it does for the job it
  does in that span, but an operation given `continuing`, a W3C
  `traceparent`, which it runs as a worker's code serving something else
  runs it: in a span of its own, `elsewhere`, in that trace, with no
  `job.id`, for Protocol's `worker/job-trace-elsewhere`. It ran `start`,
  `progress`, `checkpoint` and `commit` in no span, and a settle in a
  `worker.run` span it handed only to its telemetry sink.
- The sdk conformance driver's `emit` takes `continuing`, a W3C traceparent,
  and makes the emit in a span of its own, `caller`, whose parent is that
  trace context, and given `child` as well, in caller's child, `callee`, for
  Protocol's `sdk/wire/emit-trace-dropped`.
- `Records.Conformance_held_job`, with its `description` of either verb
  (`Records.Conformance_held_job_description`): the job a worker driver's
  claimed line reports (protocol#184), every member of
  `Records.Held_job_record` and the held job's `description`.
- `Protocol_data`, which reads Protocol's printed tree laid at a root, each
  item as its type: a function for each table, `schema` by a schema's `$id`,
  `openapi` and `archivist_openapi`, and `sdk_suite` and `worker_suite`, the
  conformance corpus's cases by name; with `tables` and `schema_ids`, the
  lists of what it reads. A table the SDK carries is read as its module's
  `t`, one whose schema `Records` reads as that record, and any other as
  the `t` of a module of `Protocol_data`'s own. The SDK's tests read every
  table, schema and case of the corpus through it.
- `Retry_rules` and `Control_service_groups`, the client tables
  (`retry/rules.json` and `control/service-groups.json`), by their own
  names, with a reader of each of their types (`t_of_json`), as every table
  the SDK carries has. `Control_service_groups` was in the library but not
  given by `Xynolog`, and `Retry_rules` was private.

### Changed

- **Breaking:** Protocol 330d400 (protocol#263): a knowledge base's DID has one
  spelling, and `Identifiers.Kb_did` refuses every other. A part of its domain
  is ASCII letters, digits, `.`, `-` and `_`, written as themselves, and any
  other character percent-encoded in upper case, but for `~`, which it never
  holds; and none is empty, `.` or `..`. So `did:web:localhost%3a4000`,
  `did:web:example.org:%72esearch` and `did:web:bücher.example`, which it took,
  it refuses. The `domain` a project file states, `roots init` is given and a
  knowledge base's identity holds is held to the same rule.
- **Breaking:** an account has one token in a process (protocol#221).
  `Agent.sign_in` takes `~service`, the account's `Service_token`, which a
  client the process makes as the same account shares, in place of
  `~issuer`, `~http`, `~client_id` and `~proof`: the agent makes no grant of
  its own. It signs in with `Service_token.token`, and renews by naming the
  token it holds to `Service_token.renew`, on its schedule and when the
  gateway refuses it. So a token that falls due, or that the agent and another
  client of the account are both refused, is renewed for both by one grant.
  `Agent.error`'s `Issuer` is `Account`, carrying the `Service_token.failure`.
  `Agent.proof` and `Service_token.grant` are gone: a proof is a
  `Service_token.proof`.
- **Breaking:** Protocol 88fd682 (protocol#225): a Neo4j graph is reached at
  one uri, whose scheme picks Bolt or the Query API, and Neptune goes.
  `Records.Neo4j_uri` is new: the type of `Records.Neo4j_graph_config`'s `uri`
  and of a knowledge base's external graph store's, each a string before.
  `Records.Neptune_graph_config` and `Records.Graph_config`'s Neptune variant
  are gone, and Protocol's graph codec cases have no `referenceResolved` part.
- Protocol 88fd682 (protocol#226): `Protocol_data.graph_store_cases` reads
  Protocol's new `graph/store-cases.json`, what a graph store answers after a
  history of writes, as a `Protocol_data.Graph_store_cases.t`. No SDK reaches
  a graph store, so the SDK runs none of its cases. protocol#223 and
  protocol#224 change nothing the SDK holds.
- Protocol ae8a5b1 (protocol#228, protocol#231): the inference drivers' words
  and log lines, the providers that take a key and what each is called, and a
  Librarian's refusals to start are rows. `Worker_messages.t`'s `factory` is
  new, of `Worker_messages.factory_item`: the refusals of the factory that
  makes an engine's client. So are its `said`, of `Worker_messages.said_item`,
  and its `stop_details`, of `Worker_messages.stop_details_item`: the words an
  Anthropic refusal's `{said}` and a withheld answer's `{why}` are made of.
  `Service_tables.Librarian_messages.table`, a `Librarian_messages.t`, holds
  the words of the Librarian's refusals to start.
  `Service_tables.Inference_provider_keys.table`, an
  `Inference_provider_keys.t`, says of each provider, by its name, whether it
  takes a key (`always`, `where-set` or `never`) and what it is called, each
  an `Inference_provider_keys.providers_value` whose `key` is an
  `Inference_provider_keys.key` and whose `called` is a text.
  `Protocol_data.librarian_messages` and
  `Protocol_data.inference_provider_keys` read the two tables from Protocol's
  tree. `Service_texts` gains a function for each new text: the factory's,
  such as `worker_messages_factory_key_required ~called`; the Librarian's own
  refusals to start, `librarian_messages_boot_*`; the Worker's
  `worker_messages_boot_api_key_unnamed`, `_catalogue_refused` and
  `_provider_unmade`; `worker_messages_errors_no_ceilings`,
  `worker_messages_errors_anthropic_limits_unanswered` and
  `worker_messages_details_not_an_object`; `worker_messages_said_anthropic`,
  `worker_messages_stop_details_category` and
  `worker_messages_stop_details_explanation`; and the fields of the inference
  drivers' and limits answers' logged rows. The doc comments of
  `InferenceLimits`, `InferenceProvider`, a generation's `temperature` and
  each engine's `apiKeyEnv` say more, as Protocol does. protocol#227 and
  protocol#229 leave `Neo4jUri`'s pattern as it was, and its doc comment says
  why no `bolt+ssc://` is reached.
- Protocol a8f430c (protocol#232, protocol#233): the Weaver's refusal to start
  without a service account and the messages it logs that a reader relies on
  are rows, and so are the words every SDK says a value's first fault in.
  `Service_tables.Weaver_messages.table`, a `Weaver_messages.t`, holds the
  Weaver's, and `Protocol_data.weaver_messages` reads it from Protocol's tree.
  `Service_texts` gains a function for each placeholder of a logged field,
  `weaver_messages_logged_*`, such as
  `weaver_messages_logged_rebuild_malformed_fields_error ~fault`.
  `Refusals.said` is generated from Protocol's new `client/fault-words.json`,
  word for word what it was. The SDK types no table of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `Client.Gather.referenced_by` takes `?filters`, a
  `Records.Referenced_by_filters.t` of `motivation`, `offset` and `limit`, and
  answers a query of `Records.Get_referenced_by_response.t`, where it answered
  the list of them all. A page has 50 of them where no limit is stated, and 100
  at most, and its `total` counts them all. The live query is kept per resource
  and filters, and an event that asks again for what refers to a resource asks
  again for each page of it held. The `browse_related` tool takes `limit` and
  `offset`, and answers `total`, `offset` and `limit` beside its page. A
  `GatheredContext` states the most nodes, edges, related texts, similar
  passages, suggested references and entity types it holds: one with more is
  refused as malformed, as is any object with more members than its schema's
  `maxProperties`, which the SDK now reads.
- Protocol 07ea031 (protocol#237 to protocol#241): a worker's messages for a
  `yield` job to PDF are rows. `Service_texts` gains a function for each new
  text: its three errors, such as `worker_messages_errors_pdf_uncompiled`, what
  is said of a compile that was ended, and the fields of its logged rows.
  `Client_timing.pdf_compile_timeout_ms` is how long one run of the `typst`
  program may go on. The worker's prompt cases hold a prompt that asks again
  for a PDF whose source did not compile, with what it hands back
  (`Protocol_data.Worker_prompt_cases.repair`). The `count` element of
  `worker/answer-formats.json` states no `minimum` and no `maximum`. The doc
  comments of the worker's messages say more, as Protocol does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `Service_tables.Librarian_messages.t` gains
  `logged`, and `Service_texts` a function for each text a row fills, such as
  `librarian_messages_logged_text_scores_fields_resources ~resources`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `service_environment_boot_refusals_refusals_invalid` of `Service_texts`
  writes that line, and its last parameter is `fault`, where it was `members`:
  what `Refusals.said` says of the document's first fault, in place of a line
  for each way the document is not its schema's. The functions that wrote those
  lines are gone: `service_environment_boot_refusals_members_missing`,
  `service_environment_boot_refusals_members_undeclared`,
  `service_environment_boot_refusals_members_other`,
  `worker_messages_reasons_missing` and `worker_messages_reasons_other`. So are
  `worker_messages_boot_invalid` and `librarian_messages_boot_invalid`:
  `service_environment_boot_refusals_refusals_invalid` writes a Worker's
  refusal, given `worker` and `WorkerConfig`, and a Librarian's, given
  `librarian` and `LibrarianConfig`. The types
  `Service_tables.Service_environment_boot_refusals.members_item` and
  `Service_tables.Worker_messages.reasons_item`, each with its `_json` and
  `_of_json`, are gone with `members` of
  `Service_tables.Service_environment_boot_refusals.t` and `reasons` of
  `Service_tables.Worker_messages.t`. The table of the shared refusals lists
  the Smelter among its `services`, and the Weaver's `boot` has the rows
  `unnamed`, `unreadable`, `not-json`, `invalid` and `unset`.
- Protocol ce5d8f8 (protocol#244): the messages a Worker logs that a reader of
  its output relies on are rows, and `Service_texts` gains a function for each
  text a row fills, such as
  `worker_messages_logged_claim_declined_fields_domain`.
  `Client_timing.inference_timeout_ms` is how long a worker gives one
  generation, and `Client_timing.inference_heartbeat_ms` how often it says
  again where a detection stands while it awaits one.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of `Service_texts`, `worker_messages_errors_refused` is
  the error of a generation a provider refused, given what the provider is
  called, the status and the message, in place of
  `worker_messages_errors_ollama_refused`,
  `worker_messages_errors_anthropic_refused` and
  `worker_messages_said_anthropic`. `worker_messages_errors_limits_refused`,
  `worker_messages_errors_limits_unanswered` and
  `worker_messages_errors_limits_unstated` are the errors of learning a model's
  limits, given what was asked, such as
  `worker_messages_said_limits_from_ollama`, in place of
  `worker_messages_errors_ollama_limits_refused`,
  `worker_messages_errors_anthropic_limits_refused`,
  `worker_messages_errors_anthropic_limits_unanswered`,
  `worker_messages_errors_no_context_length` and
  `worker_messages_errors_no_ceilings`. `worker_messages_errors_withheld` takes
  `reason`, the provider's word for why, before `why`, and
  `worker_messages_logged_withheld_fields_stop_reason` takes it too, where it
  took nothing. The functions of the log lines of a generation asked for and
  answered no longer name Anthropic, so
  `worker_messages_logged_anthropic_asked_fields_model` is
  `worker_messages_logged_asked_fields_model`, and those of a refused one are
  named `worker_messages_logged_generation_refused_fields_status` and the like,
  where they were named `worker_messages_logged_ollama_refused_fields_status`.
  The keys of `providers` in `Service_tables.Inference_provider_keys.t` are
  each an inference provider, a string before.
- Protocol ce5d8f8 (protocol#245): `Protocol_data.inference_driver_cases` reads
  Protocol's new `inference/driver-cases.json`, what a driver of Google, OpenAI
  or Together sends and how it reads each answer, as a
  `Protocol_data.Inference_driver_cases.t`. No SDK calls a provider, so the SDK
  runs none of its cases.
  `Service_tables.Service_telemetry_telemetry.metrics_item` gains `unit`, what
  a metric's values are in. `Client_timing.inference_limits_timeout_ms` is how
  long a service asked for its engines' limits waits for what a provider says
  of one.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. `Retry.Job` is the rule
  that says so, and it answers that the status is worth another attempt, where
  it answered that it was not.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `Records.Librarian_health` requires `stream`, `stores` and
  `models`: the state of its stream of the bus, and how the last thing it asked
  of each store and of each model ended, as `Enums.Librarian_store_asked` and
  `Enums.Librarian_model_asked`.
- Protocol cf5c3f7 (protocol#256):
  `Service_texts.librarian_messages_boot_schema_unheld` is a Librarian's
  refusal to start with a model that holds no reply to a schema.
  `Client_timing.inference_schema_timeout_ms` is how long one that starts waits
  to learn whether its models hold a reply to a schema.
  `Service_tables.Librarian_places.table` is `librarian/places.json`, how many
  requests of a channel it answers at once and how many wait, and
  `Service_texts.librarian_messages_failures_busy` is what it says to one more.
  The other messages it logs of its own have a function for each text they
  fill.
- Protocol cf5c3f7 (protocol#255) and 330d400 (protocol#263):
  `Protocol_data.identifiers_link_cases` reads Protocol's new
  `identifiers/link-cases.json`, how a link to a knowledge base, a resource or
  an annotation (`xyno:` and the knowledge base's DID, then `/resources/<id>`,
  then `/annotations/<id>`) is written and read, as
  `Protocol_data.Identifiers_link_cases.t`. The SDK writes and reads no link
  yet, so it runs none of its cases.
- Protocol 1e7bd6e (protocol#257): `Records.Inference_limits`' `context_tokens`
  is the most input a model takes, which is its window but for a model of
  OpenAI's or Together's that the model catalogue says reads less.
  `Protocol_data.Inference_driver_cases.models_value` gains `max_input_tokens`,
  the most input a case's model reads, where the case states it.
- **Breaking:** Protocol 870ead1 (protocol#196): a knowledge base's DID is a
  kind of id. `Identity.knowledge_base_did` returns
  `(Identifiers.Kb_did.t, string) result`, where it returned a `string`.
  `Records.Connection_identity.did` is an `Identifiers.Kb_did.t`.
  `Records.Kb_did`, which held any text, is gone, and the `kb` of
  `Records.Librarian_health`, `Records.Smelter_health` and
  `Records.Weaver_health` is the text of its DID, as a record holds every other
  kind of id. Since protocol#198, where Protocol pins d4dc079, more DIDs are
  `Identifiers.Kb_did.t`: `Records.Expected.did`, the `expected_did` of
  `Records.Begin_authorization_options`, `Records.Pending_authorization` and
  `Records.Signed_in`, the `observed_did` of `Records.Kb_read_verdict.Conflict`,
  and both DIDs of `Records.Kb_identity_conflict`. `Registry.begin_sign_in`
  takes its `?expected_did` as one. The `did` of `Records.Knowledge_base`,
  `Records.Discovered_kb`, `Records.Codespace_root`, `Records.Local_root` and
  `Records.Knowledge_base_status` stays its text, as a record holds every
  other kind of id.
- Protocol 73edfc4 (protocol#176 to protocol#179, and protocol#181):
  Protocol is written as OCaml values in `definitions/`, and the generator
  reads that model, not Protocol's files. The schema texts, the MCP tools' schemas and the carried
  tables are the JSON Protocol's printer writes: the same values, with each
  object's members in the printer's order, and the descriptions as Protocol
  now words them. The names of the sign-in store's files and the byte a
  Windows writer locks come from Protocol's `sign-in-store/names.json` table,
  with its docs, and no longer from the store's README. Nothing the SDK does
  changes.
- `Http_wire.emit`'s `trace` is an `Http_wire.trace`: `Held`, a held job's,
  sent in as WORKER-CONTRACT T1 has a job's messages sent, or `Continuing`,
  one the emit is sent in as given. `Http_wire.reply`'s is unchanged.
- `Records.Conformance_driver_line_claimed`'s `claimed` is now
  `Records.Conformance_held_job.t`, not `Records.Held_job_record.t`: a worker
  driver's claimed line carries the held job's `description` (protocol#184).
- Protocol 92dff01 (protocol#183, protocol#184): a wire case holds the
  number each row of `json/number-cases.json` is written as, and a
  worker driver's claimed line carries the held job's description. The
  schema texts change with them. Nothing the SDK does changes.
- Protocol 56ea5eb (protocol#185 to protocol#189): a held job sends every
  message in its own trace, whatever trace its code is in, which
  `worker/job-trace-elsewhere` holds a worker to, and Protocol's descriptions
  name the module each printed file is written of. The schema texts change
  with them.
- Protocol 9ea42e9 (protocol#190): an emit made in a span its sampler
  dropped carries that span's trace, unsampled, which
  `sdk/wire/emit-trace-dropped` holds an SDK to.
- Protocol 736a630 (protocol#191, protocol#192): Protocol commits none of
  the JSON its compiler prints, and the conformance harness holds a wire
  step until its answer has reached the client, so a step that cuts the
  connection next cannot end it unread. Nothing the SDK does changes.
- Protocol 339b2db (protocol#193): the conformance harness runs each case
  with SIGPIPE ignored, so a write to a peer that has closed fails in the
  fiber that made it, and no longer ends the case unfinished. Nothing the
  SDK does changes.
- Protocol a1ea887 (protocol#194, protocol#195): the bus registry states who
  may emit each channel through the gateway (`mayEmit`), and the gateway
  answers 403 to an emit by a principal without the role and 400 to one on a
  channel no principal emits; and `annotations/region-cases.json` states how
  an SvgSelector's markup and a FragmentSelector's value are read.
  `Protocol_data.Bus_registry` gains `may_emit`,
  `Protocol_data.annotations_region_cases` reads the new table,
  `Service_texts` gains `gateway_messages_messages_not_emitted` and
  `gateway_messages_messages_emit_forbidden`, and `Gateway_messages` holds
  the two refusals. The SDK reads no selector's region, so it runs none of
  the table's cases. What the SDK sends does not change.
- **Breaking:** A received or stored number whose text
  IEEE 754's rounding takes past the greatest finite double (`1e400`,
  `-1e400`, an integer of 400 digits, `1e9223372036854775808`) is no JSON
  off the stream, as a bare `NaN` is. `Json.parse` and `Json.read` refuse
  it, wherever the text holds it: a gateway's reply holding one is
  `Request_outcome.unreadable`, a launcher's discovery document is absent as
  one that is no JSON is, an issuer's answer is none, the kept cache's
  document and the kept places keep nothing, a stored session or pending
  sign-in is none, and a token's claims are none, so it has no `exp`. A
  reply or a discovery document holding `1e400`, `-1e400` or
  `1e9223372036854775808` raised `Yojson.Json_error` out of the call, and
  one holding a 400-digit integer was read as an infinity; the kept cache
  held one as its text in a member it reads as a number, raised
  `Invalid_argument` out of `Storage_persister.load` for one in a
  `Storage_persister.float` value, and skipped only the entry holding one
  as its key. The greatest finite double is still a number. The stream still
  refuses a frame holding one `malformed` at the member that holds it.
  `Wire_stream.encode_emit` handed a payload's text holding one
  gives `Invalid_payload (Invalid_json _)`; it raised `Invalid_argument`. A
  raw character below U+0020 in a string, which the same Protocol makes no
  JSON off the stream too, was already refused by every reader: nothing the
  SDK does with one changes.
- **Breaking:** `Annotations.annotation_of_span` and
  `Annotations.annotation_of_resource` refuse a body holding a whole number
  past 2^53 (9007199254740992) in magnitude, wherever it sits in the body and
  whether it is an `` `Int ``, an `` `Intlit `` or a `` `Float ``
  (`9007199254740993`, `9007199254740994`, 2^63, `1e21`): they raise
  `Invalid_argument`, as for a body number that is not whole, and build no
  annotation. The id was derived from the number's digits. The id of an
  annotation whose body holds no such number does not change, and a whole
  number up to 2^53 is still written as its digits however it is held
  (`` `Float 9007199254740992. `` as `9007199254740992`).
  `Protocol_data.Annotations_id_cases.cases_item` is `Derived` or `Refused`,
  a case whose annotation is not built, and `Protocol_data` reads a table's
  number written with a point or an exponent that is a whole number an `int`
  holds, and that the double nearest it is not, as that `` `Int ``:
  `9007199254740993.0` and `9.007199254740993e15` are 9007199254740993, not
  the double 2^53.

### Fixed

- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- A held job sends every message in its own trace, the one `Worker.trace`
  states, whatever trace the code sending it runs in (WORKER-CONTRACT T1):
  `job:start`, `job:report-progress`, `job:checkpoint`, `job:complete`,
  `job:fail`, `job:cancel`, `mark:commit`, and the
  `browse:annotation-requested` question an unacknowledged commit asks. Sent
  from inside a span of the job's trace, the worker's own span for the job,
  each is sent in a span of its own whose parent is that span, so the
  worker's spans for the job hold its messages; sent from inside a span of
  another trace, or of none, or where the installed tracer records no span
  of its own, it is sent in the job's trace as the job states it. It was
  always sent in the job's trace as the job states it, outside any span the
  worker had open for the job.
- An emit, request, upload or read of content made in a span the tracer's
  sampler dropped is sent in that span's trace, unsampled (EVENT-BUS § Trace
  context on a relayed frame). The SDK sent it in no trace. A held job's
  message sent in a dropped span of the job's trace is sent there too,
  unsampled. A frame that carried no trace is still delivered in none when
  its `bus.recv` span is dropped.

## 0.8.3

### Added

- `Schema_texts`: the texts a service or the launcher validates against, each
  JSON as Protocol states it. `gateway_openapi` and `archivist_openapi` are the
  two OpenAPI documents, bundled whole, as the gateway serves its own.
  `service_schemas` is the component schemas and the services' own, as JSON
  Schema draft 7. `control_schemas` is every schema a control message is read
  against, and every schema those refer to, by its `$id`. `stack_schemas` is
  the same for a stack document, and `stack_kind_schemas` gives the `$id` of
  each kind's schema, with the project file's by its title.
- `Control.error_data_schema`: the `$id` of the schema a failed request's
  error data is read against.
- `Archivist_http.connect_seconds` and `Archivist_http.read_seconds`: how long
  a caller waits for the Archivist, its document's `x-xynolog-limits`.
- `Mcp_tools.tools`: every tool `xynolog mcp` serves, in the order
  `tools/list` gives them, each a `Mcp_tools.tool` with its name, title,
  description, the client methods it calls, its `readOnlyHint` and
  `destructiveHint`, and its input and output schema as JSON text. `output` is
  `None` where the tool answers in text alone.
- `Records.Mcp_tools` and its parts, with `Models.mcp_tools`, the type of
  Protocol's `mcp/tools.json`.
- `Bus_registry.channel_schemas`: each channel, by its name, and the component
  schema the gateway validates a payload emitted on it against, `None` where it
  validates none, for every channel of Protocol's `bus/registry.json`.

### Changed

- **Breaking:** `Control.Method.t` has the fields `params_schema` and
  `result_schema`, and `Control.Notification.t` the field `params_schema`: the
  `$id` of each schema it is read against. Reading the other fields is
  unchanged; a record of either built by hand states them.

## 0.8.2

### Added

- `Error_codes.code_vocabularies`, each vocabulary of Protocol's
  `errors/codes.json` by the name a schema's `x-xynolog-codes` names it by, with
  its codes in its order: a text such a schema states is a code of the
  vocabularies it names when it is one of their codes. The shape cases'
  `x-xynolog-codes` rows hold each code to it.
- `Control_service_groups.table`, Protocol's `control/service-groups.json`: the
  group each service role is in, as `xynolog status` shows them together and
  `--group` starts and stops them, each group's roles in the order status reads
  them.
- `Bus.answer client operation asked handle`, the wire's `answer`
  (protocol's `bus/answer-cases.json`): answers one request of `operation`,
  as `Bus.frames` or `Bus.heard` read it, under its correlation id. A
  request delivered as its channel's is handed to `handle`, and what it
  answers with is sent in the request's trace: `Ok` on the result channel,
  `Error` a `Records.Command_error.t` on the failure channel as it is, and an
  exception it raises there as a CommandError with only its message, as
  `Printexc.to_string` says it. A failure states again each member the
  operation's `failure_names` names, as the request states it. A refusal is
  never handed to `handle`: it is answered on the failure channel with its
  first fault, when it carries a correlation id and its payload states what
  the failure names; otherwise it is not answered. Raises what the send
  raises.
- `Http_wire.reply`, what `Bus.answer` sends with: `Http_wire.emit` of an
  operation's reply, on its channel whether or not the gateway validates
  the channel's payload. `Wire_stream.encode_envelope` is the body
  `Wire_stream.encode_emit` builds, for any channel of the registry;
  `encode_emit` is it for a channel a program emits.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `Service_tables.Librarian_followed.table`,
  `Service_tables.Smelter_applied.table` and
  `Service_tables.Weaver_folded.table`, and the messages more than one service
  logs are `Service_tables.Service_telemetry_messages.table`. A confirmed
  knowledge base is logged from that shared row, so
  `Service_texts.service_telemetry_messages_logged_confirmed_fields_domain`
  and its `did` beside it take the place of
  `worker_messages_logged_confirmed_fields_domain` and its `did`. The logger's
  simple line states its {message}, so
  `Service_texts.service_telemetry_log_lines_logger_simple` fills it.
- `Service_texts`: a function for each text of the services' tables that is
  filled, beside `Service_tables`. Each of the text's placeholders is a
  labelled argument (`archivist_messages_refusals_unassigned_job ~channel
  ~job_id ~resource_id`), and a text with none takes `()`. An event file's
  number is written in the table's `digits`.
- The Librarian's answer formats (protocol#157),
  `Service_tables.Librarian_answer_formats.table`, with the other tables the
  services keep to: the schema of one element a prompt asks a model for, by
  the prompt's name (`score`, `reference-suggestions`), as it is sent: the
  schema's body, without its `$schema` and `$id`.
- `Bus.heard channel carried`, Protocol's `bus.heard` (protocol#156): what a
  typed read of `channel` gives for one thing `Bus.frames` hands its
  receiver, the frame's payload as `channel` types it in a
  `Records.Delivered.t`, or its refusal. A program that reads several
  channels as one stream, in the order they were delivered, reads each frame
  as its channel's with it. What names another channel, or none, raises
  `Http_wire.Failed` coded `Error`.
- `Client_timing.client_rows`, `transport_rows` and `claim_options_rows`:
  each entry of Protocol's `client/timing.json` that the record (or
  `Records.Claim_options.t`) holds, by its name, with the `row` that sets it
  there, generated from the table.
- `Kept_queries`, the queries a client keeps across a restart, as Protocol's
  `client/refresh.json` marks them `persisted`: each with what its entries
  are keyed by and the type of its value, generated with
  `session/stored.json`.
- `Models.of_name`: the descriptor of the schema Protocol names, found by
  that name as a `Models.packed`, or none for a name no schema has. A
  recorded channel's payload, whose schema the registry names
  (`Bus_registry.Recorded`), is read by it, as Python's
  `RecordedChannel.event_payload` and TypeScript's `PERSISTED_EVENT_PAYLOADS`
  read one.
- `Models.read`: a parsed value held to its schema's shape and read as the
  table reads it, a member whose code the table does not recognize left out.
- `Storage_persister.person_key`, `cache_key` and `last_event_id_key`: the
  keys `session/stored.json` gives what a client keeps for one person on one
  knowledge base.
- Each constructor of `Enums.Discovery_absent_reason` carries what it means as
  its doc, from Protocol's `client/discovery-absent.json`, as the other SDKs'
  do.
- `Enums.Job_event_kind`, Protocol's kinds of a delegation's event.
- `Option_defaults`, what an option the client decides is when its caller
  leaves it out, generated from Protocol's `client/option-defaults.json`.
- `Client_timing.client` and `Client_timing.transport`, the records of what a
  caller may override of the timing a client and its transport keep, with the
  protocol's values of them, `client_defaults` and `transport_defaults`.
- `Testing.delivery_op_name`: a delivery step as Protocol's word for it
  (`"write"`, `"transition"`), as the other SDKs carry it.
- `Records.Engine_with_limits` and `Records.Engines_with_limits`, the types of
  Protocol's `client/types/EngineWithLimits.json` and
  `client/types/EnginesWithLimits.json`.
- A record of `Records` for ten of Protocol's tables that no service keeps,
  each typed by the table's own schema: `Client_discovery_absent`,
  `Client_refresh`, `Client_testing`, `Control_cli`, `Errors_codes`,
  `Identifiers_kinds`, `Media_types_registry`, `Sdk_telemetry_telemetry`,
  `Session_oauth` and `Sign_in_store_owner_only`.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- Each record of `Records` types its members as their schema states them:
  strings, booleans, `int`, `float`, the enum a member names or states in
  place (a module of the record's own, such as
  `Records.Job_status_response.Status`), and the record it names. Each record
  is also written back (`to_json`, `to_model`).
- The records Protocol's tables state are records of `Records` too, read and
  written as their schemas say, among them the stored session and an open
  resource.
- The tables the services keep to, each a module of its own read from
  Protocol: the variables a service reads and why it refuses to start, what
  it tells OpenTelemetry and logs, its messages, the jobs' budgets, the bounds
  of the bus's replies, and the rest.
- `Service_environment`: every environment variable a Xynolog service reads,
  beside its configuration document, a value of its name
  (`Service_environment.xynolog_bus_log`). The bus log reads its variable by
  it.
- `Control`, the launcher's control API: each method a `Control.Method.t`
  typed by its params and its result descriptors, whether it runs alone and
  the notifications it sends, and each notification a
  `Control.Notification.t` typed by its params, with who sends it
  (`Enums.Control_sender.t`).
- `Error_codes` has every vocabulary of codes, the control plane's and span
  refusal's among them, each with `t`, a constructor per code, and `code`,
  the code each is.
- `Archivist_http`: every route of the archivist, a method and a path by its
  operation, where four were.
- `Service_tables`: the services' tables, reachable from `Xynolog`.
- An enum for every string enum Protocol roots (`Enums.Output_stream`,
  `Runtime`, `Run_service`, `Service_group`, `Kb_read_kind`, `Tab_verdict`),
  and each record's member of one is read as it.
- `Error_codes.Control_rpc`, each code of `control/rpc-codes.json`, and
  `Error_codes.control_rpc` and `control_retryable`: the JSON-RPC code each
  control error code is answered with, and whether a request it failed is
  worth sending again, generated from `control/rpc-codes.json` and
  `errors/codes.json`.
- `Discovery_url_path.discovery_url_path`, where a launcher's discovery
  document is, generated from `client/surface.json`.
- `Fault`, the type of Protocol's `client/types/Fault.json`: where a value's
  first fault is and why. It is generated as a module of its own, below the
  codecs that find one, and every decoder's fault is one:
  `Models.decode_error`, `Bus_registry.decode_error`, `Selector.of_json` and
  each table record's `of_json`.
- `Models.name`, the name of the schema a descriptor reads: what a held
  job's failed params name as the schema they are not.
- `Yield.stall_deadline_ms`, how long a followed generation asked for
  `maxTokens` may say nothing: the `generationStall` timings' floor, or
  their wait per token when that is longer, as the other SDKs derive it.
- `Live_query.closed`, what a fetch of a cache that is closed fails with.

- `Registry.remove`: forgets a knowledge base, its entry, its stored sign-in,
  what was open in it and the resource last viewed there, and closes its
  session when it is active, as the other SDKs' registries do. It is
  `(unit, Registry.forget_error) result`, refusing as `sign_out` does.
- `Registry.http_session_factory` keeps for the person the gateway names, as
  Protocol's `session/persisted-cases.json` states and the other SDKs do: the
  stored sign-in records their `personKey` once the gateway names them, the
  client keeps the persisted queries and the stream's places under their key
  from then on (from the start when the stored sign-in names them), and each
  write is made only while the stored sign-in names that person, checked and
  made as one step. `ocaml/sdk/test/persisted_cases.ml` runs the table.
- `State_units.Session.make`'s `?named`, told who the gateway says each token
  it was asked about is, before the session is ready.

### Changed

- **Breaking:** Protocol 716b8d1 (protocol#170): a typed read reads past a
  member an object's schema does not name, where the schema names members and
  says nothing of others (states no `additionalProperties`), at any depth, in
  each part of an `allOf` and in the branch of a union the value is: the
  payload `Bus.frames`, `Bus.heard`, a request's reply and `Models.read` give
  holds it not, where it held every member the frame carried. An object whose
  schema names no member holds whatever members it is given, and one whose
  schema or a part of it allows other members (`additionalProperties` true, or
  a schema) keeps them, as `ScoredResource` keeps every member
  `ResourceDescriptor` allows. The table states the names as `held`.
- Every text the SDK receives or keeps is read as `Models.read` reads it,
  where some were held to their schema as a written value is
  (`Models.decode`): an agent's identity from `Agent.sign_in` and a
  session's, the gateway's refusal (`ErrorResponse`, `LimitRefusal`) and its
  answer to an upload, a discovery document, a frame and its trace, a claimed
  job's params, a delegated job's reports and status, a failure's
  CommandError, a mark's submission, the knowledge bases, open resources and
  pending sign-in kept, the sign-in store's entries, and each member a table
  record reads as a schema. A member its schema does not name is read past:
  `Registry.load_knowledge_bases` gives a knowledge base kept with one
  without it, where it held it, and the registry keeps it again without it. A
  member holding a text none of those its schema recognizes would be absent
  where the read was refused; at this Protocol only CommandError's `code`
  recognizes texts, and each CommandError these read was read so already.
- **Breaking:** Protocol 716b8d1 (protocol#170): every JSON text the SDK
  receives, stores or finds in a token's claims is read by one reader,
  `Json.read`, which refuses a bare `NaN`, `Infinity` or `-Infinity`
  as it refuses any other text that is no JSON. Yojson's reader took each for
  a float. So a gateway's reply holding one does not read, as
  `Request_outcome.unreadable` says, where its number was NaN or infinite; a
  live query's annotations do not read either, where `Yojson.Json_error`
  escaped for any other text that is no JSON; a reply to a drive reaches no
  subscriber count; an issuer's answer is none; and the sign-in store reads
  no claims from a token whose claims hold one. The conformance driver reads
  the suite's lines and the gateway's bodies by it too. `Client.unreadable`
  is `Request_outcome.unreadable`, beside the other failures a request comes
  to.
- **Breaking:** Protocol 5c4b99d: a `Root` is one of two, told apart by its
  `placement`: a `LocalRoot`, a clone on this machine, which always states its
  path and whether it is present; or a `CodespaceRoot`, a codespace stack,
  which states its repository and codespace. Each holds only what its placement
  has, where one record held each member as optional.
- **Breaking:** a service is named by a `ServiceRole`, not a text:
  `LogRecord`'s `service` and `LogsFollowResult`'s `services` hold them.
- **Breaking:** the gateway's headers are two groups, those its operations are
  asked with (`Gateway_http.Request_header`) and those they answer with
  (`Gateway_http.Response_header`), in place of `Gateway_http.Header`.
- **Breaking:** a `Records.Binary.t` holds its bytes, read from and written as
  the standard base64 of its bytes, padded, as Protocol's
  `json/binary-cases.json` states, which every SDK runs, where it held the JSON
  text as it was.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  The stream (`Wire_stream.read`) refuses a frame whose payload holds a
  number that rounds past the greatest finite double to an infinity
  (`1e400`, `-1e400`, an integer of 400 digits), `malformed` at the member
  that holds it, where it delivered the frame with the number kept as read.
  The member is named as any fault's is, an array adding no step
  (`payload.items.share`). A fault of the frame's own is found first, and of
  two such numbers the first the line holds. The refusal is an
  `Invalid_frame` with the frame's route and no payload, so its channel's
  readers are given a `Records.Frame_refusal.t` with none, and a
  `Subscription.request` awaiting the frame's correlation id fails at once
  with it. A frame refused for a fault of its own carries no payload either
  when its payload holds such a number. `1.7976931348623157e308` is
  delivered. With the bus log on, no frame the stream delivers holds a number
  its line cannot write.
- **Breaking:** the SDK takes protocol#163 and protocol#165. Every integer
  Protocol states has a least value, so a typed read and the Required table
  refuse one below it: a count, size, index or delay below 0; an `attempt`,
  a page, a format version, a sequence number or a `limit` below 1; a
  `RequestId` below -(2^53 - 1). The `status` of
  `Records.Conformance_failure.t` and `Records.Conformance_step_wire.t` is a
  `Records.Http_status.t option`, where it was an `int option`.
- **Breaking:** the gather, mark and yield state units hold their types, as
  the other eight SDKs' do, where each held raw JSON. `State_units.Gather`'s
  `context` and `resource_context` hold a `Records.Gathered_context.t`, and
  its `error` and `resource_error` the request's `Request_failure.t`, its
  code and message. `State_units.Mark.progress` and
  `State_units.Yield.progress` hold a `Records.Job_progress.t`, and
  `State_units.Yield.outcome` the `Records.Yield_job_done.t` a run made: a
  run its job declined has no outcome, where the unit held the decline. The
  gather unit asks `Client.Gather`, so a gather of a resource takes its
  options' defaults from there.
- Each generated module opens with the banner the other SDKs' generated
  files carry, `(* Generated from …; do not edit.`, where it said
  `Generated from …. Do not edit.`.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- A delegation that fails reads what it fails with from the job's typed
  status (`Records.Job_status_response`), and one that stalls fails with no
  message and no class, where each built or read a JSON object by hand. A
  mark's progress before the job's first report is a `Records.Job_progress`
  of 0 percent, written as its schema states it. What each holds is as before.

- A content request, and an emit given no trace (`Http_wire.emit` without
  `~trace`, as a client's emits are), is made in a span begun through the
  installed OpenTelemetry tracer, under the ambient span, and is sent with
  that span's W3C Trace Context when the tracer records it, as the other eight
  SDKs send one. Its bus log line shows that trace. With no tracer installed,
  or one that does not record the span, it is sent and written in none, as
  before. An emit given a trace, a held job's, is sent in it, as before.
- A content read's bus log line names the resource and which read it is
  (`"stream"`, `"graph"`, `"annotations"` or `"anchoredText": true`), where it
  put the resource in `scope=` with a payload of `{}`, and a read of a
  resource's graph, annotations or anchored text writes one, where it wrote
  none. An upload's line names the upload, where it is stored and the size
  its source states (`name`, `format`, `storageUri`, `sizeBytes`), where it
  listed every multipart field, and is written in its span, once its size is
  known: an upload whose held file cannot be opened writes none.
- **Breaking:** the SDK takes protocol#150, which states the bus log's ops as
  an enum. `Service_tables.Service_telemetry_log_lines.ops_item` is that enum,
  generated with the table, and the table's `bus.ops` holds it, where it held
  strings. `Bus_log.op` and its constructors are gone: `Bus_log.head`, `line`
  and `write` take an `ops_item`.
- **Breaking:** the SDK takes protocol#152, which names an enum value written
  all in capitals as one word. A generated constructor of such a value is
  its word capitalized: `Emit`, `Recv`, `Sse`, `Put`, `Get` and `Linger` of
  `Service_tables.Service_telemetry_log_lines.ops_item`, and `Get`, `Put`
  and `Post` of `Archivist_messages`' `method_`, where they were `E_m_i_t`,
  `G_e_t`, `P_o_s_t` and the like.
- The conformance driver reports the trace each frame is delivered in, as
  protocol#151's frame line states. Where it exports, it installs an
  OpenTelemetry tracer whose sampler is the one `OTEL_TRACES_SAMPLER` names,
  exports the spans that tracer records, and exports none of the SDK's
  spans that sampler drops.
- The bus log (`XYNOLOG_BUS_LOG`) writes to stderr, where it wrote to
  stdout, as every Xynolog SDK now does: a program's stdout is its own.
- A received frame's bus log line shows the trace the frame is delivered
  in, as Protocol's `service-telemetry/log-lines.json` states: a frame that
  carried no trace, whose recv span the installed tracer records, is written
  in that span's trace, where it was written in none. A duplicate frame,
  which is not delivered, is not written.
- A frame that carried no trace, on any channel, is received in a
  `bus.recv:{channel}` span with no parent, begun through the OpenTelemetry
  tracer the process installed (`Opentelemetry.Trace_provider`), the ambient
  span left out, so that the installed sampler decides it (protocol#149,
  `Subscription`). When the tracer records the span, the frame is delivered in
  its trace (`Wire_stream.frame`'s `trace`, written as W3C Trace Context,
  sampled), and the code that handles the frame runs in it. It was delivered
  in none, in no OpenTelemetry span. With no tracer installed, or a sampler
  that drops the span, the frame is still delivered in none, a `job:claimed`
  frame among them, never the dropped span's ids. The `bus.recv` span
  handed to `Telemetry.t` for the frame carries the trace it is delivered in.
- **Breaking:** the SDK takes protocol#153: a `number` member is written as
  ECMA-262's Number::toString writes its float, as RFC 8785 does and every
  Xynolog SDK writes one, in the fewest digits that read back as it: as its
  digits below 10^21, as a decimal down to 10^-6, and otherwise with a signed
  exponent, negative zero as `0`. A record's `float` is written `3`, where it
  was `3.0`, `123456789012345680000`, where it was
  `1.2345678901234568e+20`, and `1e-7`, where it was `1e-07`; a model read
  with `3.0`, `91.50`, `1E2` or `1000000000000000000000` is written back `3`,
  `91.5`, `100` or `1e+21`, where it was kept as read; and a number no float
  holds exactly is written as the float nearest it (`9007199254740993` as
  `9007199254740992`, `0.123456789012345678901` as `0.12345678901234568`),
  where it was kept as read. An `integer` member read with a point or an
  exponent is written as its digits (`3.0` as `3`).
  `Storage_persister.float` writes `0.1`, where it wrote
  `0.10000000000000001`. A NaN or infinite `float` raises `Invalid_argument`
  when written, where it was written `NaN` or `Infinity`, which no JSON
  reader reads. A table record's `number` member read as digits more than an
  int holds, as `295147905179352830000`, is read, where it was refused.
- **Breaking:** the SDK takes protocol#154: a number a payload carries without
  reading it, as an open extension carries a member its type does not name,
  is written as a `number` member is, as the float nearest it. A model's
  member that no schema of it names, or whose schema states no kind, is read
  and written with each number in it so, wherever the SDK reads or writes a
  model (an emit's payload and its request body, a frame's payload and its
  `source`, a record's `extra`, `Models.json`, `Models.encode`,
  `Bus_registry.encode`): `3`, `100` and `9007199254740992` where it was read
  `3.0`, `1E2` and `9007199254740993`, where it was kept as read.
  `Json.write` writes a `Yojson.Safe.t`'s `` `Int `` and `` `Intlit `` so too,
  and so the sign-in store's `tokens.json`, a bus log line's payload and a
  stored value are written: an integer past 2^53 in magnitude as the float
  nearest it (`9007199254740993` as `9007199254740992`,
  `1000000000000000000000` as `1e+21`), where it was written as its digits.
  An `integer` member keeps its digits, but in a bus frame's or an emit
  request's `payload`, which the envelope carries: there `-0` is written
  `0`, and an integer below -2^53, which a member with no `minimum` admits,
  as the float nearest it. A literal past every finite float, as
  `1e1000000000`, is still kept as read.
- **Breaking:** the sign-in store's `tokens.json` is written in the one layout
  every Xynolog SDK writes it in, byte for byte, the text Protocol states
  (protocol#160): each object's members sorted by key at every depth, by
  UTF-16 code unit as RFC 8785 sorts them, a member the SDK does not
  understand among them; each member and item on its own line, indented two
  spaces a level, a member written `"key": value`; numbers as above; strings
  with only the quotation mark, the backslash and the control characters
  escaped, DEL written raw, where `Json.write` writes `\u007f`; and one
  newline at the end, as JavaScript's `JSON.stringify(value, null, 2)` lays it
  out. It was written as compact text, a sign-in the store saved first and the
  other members in the order read, with a final newline. The store's tests run
  Protocol's `layout` table: the text written for each document, and each file
  the store never writes over.
- **Breaking:** a read of the sign-in store's `tokens.json` that holds,
  anywhere, a number no double holds (`1e400`, which IEEE 754's rounding
  takes past the greatest finite double) raises `Sign_in_store.Invalid_store`,
  as a file that is not a JSON object does (protocol#168): `find`, `session`,
  and the read inside `save_device`, `remove`, `renew` and `sign_out`. It was
  read, the number as an infinity: a sign-in it held was found, and a change
  raised `Invalid_argument` as it wrote the file. The store's tests read the
  stack of each file Protocol's `layout` table says is no document, and that
  read fails.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: `Conformance_step_backend_turned_away.t`'s
  member is `Refused of Refused.t`, where it was `Text of string`.
- **Breaking:** `Bus_log` writes each line in the form Protocol's
  `service-telemetry/log-lines.json` `bus` states. `Bus_log.line` and
  `Bus_log.write` take the generated `Bus_log.op` (`Bus_log.Emit`,
  `Bus_log.Recv` and the rest), where they took the op's text, and
  `Bus_log.head` is the table's `line` with the op and the channel; each of
  the table's `parts` follows with its `characters`, and a part whose value
  is empty is left out. `Bus_log.short` is removed: a part's length is the
  table's. `Bus_log.shown` takes and gives `Yojson.Safe.t`.
- The bus log writes LINGER: a frame received on a stream a handoff retired,
  while it is read for `linger_ms`, is written as RECV and then as
  `Bus_log.linger_line`, the head with LINGER and the frame's channel, and
  the table's `lingerNote`.
- **Breaking:** `Records.Last_event_ids.t` keys each event id by its
  resource's `Identifiers.Resource_id.t`, as Protocol's `propertyNames`
  states and the other eight SDKs key it, not by `string`. A key that is no
  resource's id is malformed.
- **Breaking:** each namespace of `Client` is the module type Protocol's
  `client/surface.json` states, generated in `Namespace_types`: every method
  takes the client and then the table's parameters, typed (an id as its
  `Identifiers` type, a record as its `Records` type, an option as an optional
  argument), and gives the table's `returns` in
  `(_, Request_failure.t) result`, as the other SDKs' namespaces are. Each
  took a payload decoded to its channel and gave the raw reply, where a
  method was one channel or operation. Among them:
  - `Job.cancel` gives whether the job was cancelled,
    `(bool, Request_failure.t) result`, and takes its `Identifiers.Job_id.t`.
  - `Job.claim` takes `Records.Claim_options.t`; its `markCommitTimeoutMs`
    is how long each held job's commit waits, as in Go and Python. `Claims.make`
    and `Worker.claim` take it as `?commit_timeout_ms`.
  - `Job.queued`, `progress`, `complete` and `fail` hand each event to their
    listener as its record; `Job.status` and `poll_until_complete` give the
    `Records.Job_status_response.t`, and `poll_until_complete` takes its
    timing as `?options:Records.Job_poll_options.t`.
  - `Mark.delegate` and `Yield.delegate` take the client, not its
    `Delegation.t`, and the job's parameters as their records; a report's
    completion is its record. `Mark.delegate` takes the resource first;
    `Yield.delegate` finds it in its context's focus and takes its stall
    deadline as `?stall_deadline_ms`. `Yield_state.generate` sends the
    parameters as their record writes them, so a whole `temperature` is
    written as a float (`1.0`), the same JSON number, and `maxTokens` as an
    integer.
  - `Browse.resource_content` gives the content decoded as text, where it gave
    its media type and bytes; a media type or charset it cannot decode is a
    failure of the transport. `Resources.resource_text`, which decoded it, is
    removed.
  - `Browse.resource_graph`, `resource_anchored_text`, `Auth` and `System` give
    the gateway's reply as its record, where each gave its text.
  - `Yield.resource` gives an `Upload.t` of the `Create_resource_response.t`;
    `Upload.t` is `'a Upload.t`. `Yield.create_from_token` takes
    `Records.Create_from_token_options.t` and gives the resource it created.
  - `Beckon.hover` takes `Identifiers.Annotation_id.t option`, and Beckon's
    methods take no `?scope`.
- **Breaking:** a live query is typed by what it holds: `'v Client.query`,
  each namespace's query giving its value as the record or list its row
  returns, and a resource's annotations as their list. `Client.query` takes
  the reader of its value; one that does not read is a failure of the
  transport. `Client_core.read`, `read_json`, `read_text`, `read_list`,
  `read_member`, `answer`, `send`, `held` and `gateway` are how a namespace
  asks and reads.
- A service account's client secret form posts the grant the generated
  `Records.Client_secret_form.Grant_type.Grant_type` names, where it spelled
  `client_credentials` by hand.
- The sign-in store reads and writes each entry as the record Protocol's
  `sign-in-store/SignIn.json` states, generated: an entry is written with its
  members in the schema's order, and a renewal keeps the members the schema
  names and no other, as the Python SDK writes an entry. An entry is read as
  it was.
- `Mark_state`, `Gather_state`, the bus subscription and a delegation's
  completion build what they send as the generated records of its schema.
  So an annotation submitted with no body is requested with none: it was
  requested with a `null` body its channel refused, and the submission
  failed.
- **Breaking:** each schema that holds a text, a number, a list or a map is
  a type of its own in `Records`, as the Go, Rust, Kotlin, Swift, Haskell and
  C# SDKs declare it: a module whose `t` is one constructor of the value it
  holds, read and written by its `of_json` and `to_json`. They are
  `Access_token`, `Binary`, `Content_format`, `Cursors_path`,
  `Engines_with_limits`, `Ephemeral_event_id`, `Http_status`, `Image`,
  `Kb_did`, `Last_event_ids`, `Persisted_event_id`, `Reply_event_id` and
  `Run_instance`. A record's member of one is that type, where it was its
  text or raw JSON: `Stored_session.access` is an `Access_token.t` and
  `Resource_upload.file` a `Binary.t`, where each was a `string`;
  `Last_event_ids.t` and `Engines_with_limits.t` are each a constructor of
  the list they were.
- **Breaking:** a registry follows what another context writes to its
  storage, through the storage's `subscribe`, save which knowledge base is
  active, as protocol#140 states it (`session/registry-cases.json`,
  `writtenElsewhere`). `Registry.active_id` is the one the registry holds:
  what was kept under `active_key` when it was made, then each it makes
  active, where it read `active_key` at each call and so followed another
  context's write of it. When the active one is removed elsewhere, the
  registry makes the first left active, or none, and activates it; when the
  active one's sign-in is deleted elsewhere, its session ends and it stays
  active with none; and when a sign-in is stored elsewhere for the active one
  while it holds no session and makes none, it activates it. The sign-ins of
  the others change nothing it holds. `Registry.open_resources` and
  `Registry.last_viewed` give what the registry holds, read as it is made
  and as another context writes it, where they read storage at each call and
  raised `Invalid_argument` for text that is no object by knowledge base:
  such text, and a deletion, leave what it holds as it is. `Registry.close`
  stops following.
- Protocol is pinned at protocol#148, which takes in protocol#143, #144,
  #145 and #147:
  - `Worker.description`: a held job's params as the worker read them when
    it was claimed, typed by its verb, `Worker.Mark` of
    `Records.Mark_job_params.t` or `Worker.Yield` of
    `Records.Generation_job_params.t`, as its `jobType` decides
    (`client/surface.json`'s held job `description`; WORKER-CONTRACT R3).
    The params a claim reads for R3 are the ones it gives, so whoever holds
    the job never decodes them again.
  - A held job whose `job:claimed` reply carried no trace is in the trace
    its `bus.recv:job:claimed` span begins when the installed tracer records
    that span (above). One it does not record, or no tracer installed, leaves
    the job (`Worker.claim`) a W3C traceparent of ids drawn from the system's
    cryptographic source (`Mirage_crypto_rng_unix.getrandom`, which needs no
    initialising), written unsampled (`-00`), never the active span's.
  - A member that counts things is an `int`, as its schema now states it:
    `Records.Get_annotations_response.total`,
    `Get_annotation_history_response.total`, `Get_events_response.total`,
    `List_resources_response`'s `total`, `offset` and `limit`,
    `Inference_limits`' `context_tokens` and `max_output_tokens`, and
    `Generation_job_request.max_tokens` and `Generation_job_params.max_tokens`.
    Each was a `float`. Each is written as an integer (`0`, never `0.0`), and
    one with a fractional part, or below its schema's minimum (a `limit` of
    `0`), is malformed (`client/shape-cases.json`).
    `Yield.stall_deadline_ms` takes the `maxTokens` as an `int option`.
- Protocol is pinned at protocol#142, which takes in protocol#138:
  - **Breaking:** `Registry.xynolog_browser_config` holds `http`, the
    adapter of every request the registry makes of an issuer, and `sw`, the
    switch it revokes on. `Registry.begin_sign_in` and
    `Registry.complete_sign_in` take no `~http`: they ask the issuer through
    the config's.
  - `Registry.sign_out` and `Registry.remove` revoke each sign-in they forget
    at the issuer that issued it (RFC 7009), at the stored sign-in's
    `revocation_endpoint` when it states one, as the client it was issued to,
    in a fiber on the config's `sw`, as a best effort: forgetting waits on no
    issuer, and an issuer that refuses or does not answer changes nothing the
    registry holds or keeps (`client/surface.json`'s registry module). They
    revoked none.
  - **Breaking:** `OAuth.revoke` takes the `~client_id` the token was issued
    to, and is the one revocation: `OAuth.revoke_script` is gone, and the
    sign-in store revokes as the script's client.
  - **Breaking:** `Worker.trace` is `Records.Trace_carrier.t`: a job whose
    `job:claimed` reply carried no trace has a fresh one, begun where its
    reply is read, as protocol#147 states it (below). Every message the job
    sends is in it, the `job:fail` the SDK sends for params not its job type's
    among them (WORKER-CONTRACT T1). Such a job sent under no trace.
  - `Http_wire.check_user`, the session's ask of who its token is, is a
    read: one whose connection failed or closed before any response came is
    sent once more, after `requestRetryPauseMs`, and the two are one ask
    (`session/cases.json`'s `startup`). It was sent once.
    `Http_wire.check_user_once` is an agent's naming request, sent once.
  - An annotation written into a resource's cached list that the list lacks
    adds one to its `total`; one the list holds replaces it and keeps the
    `total` (`client/refresh.json`). The `total` stayed the gateway's.
  - The corpus walk reads the `turnedAway` mark of each backend step from the
    generated `Records.Conformance_step_backend`, where it held a table of
    its own of the payloads a client turns away.
  - Tests run `sdk/wire/failure-codes.json` and
    `sdk/wire/job-cancel-outcomes.json` through the client's request, and
    `session/registry-cases.json`'s `forgets` check what each row revokes.
- Protocol is pinned at protocol#137:
  - The bytes constructor is `Byte_source.byte_source_of`, Protocol's
    `byteSource.byteSourceOf` (`client/surface.json`'s `modules`) as OCaml
    spells a function. No release had another name for it.
  - An upload of a held file has one length, the size of the file it opens
    as the upload begins: `Started`, every `Progress` and every sending's
    Content-Length state it. The first sending reads that opening, and the
    upload closes it if no sending did. A later sending that opens the file
    at another size fails the upload as `Error`, saying both sizes, reported
    on the error stream and not sent again. A held file that cannot be
    opened, or that is not a regular file, a directory among them, has no
    size: its upload reports `Started` with no `total_bytes`, in a
    `content.put` span with no `content.size_bytes`, then fails, sending
    nothing. No release sent a held file otherwise.
  - The conformance driver runs `upload-held`, an upload of a file it writes
    and holds, and `resize-held`, which rewrites that file.
  - **Breaking:** `Registry.sign_out` and `Registry.remove` are
    `(unit, Registry.forget_error) result`, where `sign_out` was `unit`; no
    release had `remove` otherwise. An id the registry holds no entry of,
    with no sign-in stored for it, is refused as `Unknown_kb { kb_id }`,
    naming it, as an activation of it is, and nothing the registry holds or
    keeps changes, where it overtook an activation in flight. A sign-in
    stored for an id with no entry is forgotten as any stored sign-in is
    (`session/registry-cases.json`'s `forgets`).
- The README says what the cohttp-eio adapter does with an upload: cohttp-eio
  6.3.0 copies the body into its write buffer without waiting for the socket,
  so the source is read through and held in memory while a slow gateway reads
  it. It said the body was sent as it was read, never held whole.
- `Registry.record_sign_in` lands a sign-in on the first entry at the address
  whose did the knowledge base reported, as the other SDKs do, where it chose
  the entry `kb_id` named among them. What the person named is reported back,
  never acted on. With no `expected_did`, `expected` is the did and label of
  the entry `kb_id` names, or, with no `kb_id`, of the one entry at the
  address, where it was absent.
- `Registry.record_sign_in` keeps the address of the entry it lands on, and
  writes the entry's last read (`at` and `gitBranch`), as the other SDKs do,
  where it put the sign-in's address in its place and wrote none.
- `Registry.sign_out` leaves the knowledge base it signs out of the active
  one, with no session, as the other SDKs do, where it made none active.
- Protocol is pinned at protocol#136:
  - **Breaking:** `Records.Byte_source.t` is two kinds of an upload's bytes.
    `Held of Eio.Fs.dir_ty Eio.Path.t` is a file the host holds: each sending
    opens it with `Eio.Path.open_in` on a switch of the sending's own, which
    closes it however the sending ends. `Produced of { open_; length }` is
    the record `Byte_source.t` was, and `Byte_source.byte_source_of` makes
    one. Either reaches `call` as the same stream of bytes. A held file that
    cannot be opened or read, or reads more or fewer bytes than its length,
    fails the upload as a source does: `Error`, its cause kept, not sent
    again.
  - An upload of a held file states its size as it starts, in `Started`
    and the span's `content.size_bytes`. One whose size cannot be read fails
    as a file that cannot be opened, before it starts.
- A test cancels an upload while its connection is stalled, the gateway
  having read the request's head and 64 KiB of a 32 MiB body and nothing
  more, and holds that the upload releases its source's opening within 5 s
  while the gateway still holds the connection: cohttp-eio writes the body in
  a fiber it forks on the sending's switch, which ends before the opening is
  released. The conformance driver and the surface test read the upload a
  JSON object asks for with one reader.
- A test walks Protocol's conformance corpora (`sdk/wire`, `sdk/live` and
  `worker/cases`) with no gateway, as the Haskell, Kotlin, C# and Swift
  tests do: every case is a `ConformanceCase`, and every payload a frame
  states is read as its channel reads what it receives and written back as
  it was, a recorded event's as the schema of its payload. The corpus
  reaches it as data the generator writes, `Protocol_cases.Conformance_corpus`.
- A raise while `Service_token`, a held job of `Worker`, or a context of
  `Testing.shared_storage` holds its lock leaves the lock usable: what was
  raised reaches the caller, and the next call is made, as the registry's
  lock already did. Eio disabled the lock for good, and each later call
  raised `Eio.Mutex.Poisoned`.
- The surface test holds each member of Protocol's `refusals` module that
  OCaml has: `Refusals.said` says each fault as the module says every SDK
  says it, and `Refusals.fault_of` takes the fault from what refused a
  read.
- A key credential's grant states its `grant_type` as the generated
  `Records.Client_secret_form.Grant_type`, as the secret's form does, where
  it took the word from `session/client-assertion-cases.json`.
- A test checks that a kept access token or HTTP status is held to its own
  schema: an empty token, or a status below 100, is an entry the cache never
  kept.
- Protocol is pinned at protocol#134:
  - `Error_codes.Request_failure_code` (a `Bus_request.t` or a `Transport.t`)
    is why a request failed, and `Error_codes.Delegation_failure_code` (one
    of those, or a `Job.t`) is why a delegated job's follower ended without
    its result. Each `t` is a closed polymorphic variant with a tag per
    vocabulary, carrying its code (`` `Bus_request Bus_request.Timeout ``),
    and each has `code` and `of_code`. A request's code is a delegation's by
    coercion (`:>`).
  - **Breaking:** they replace the SDK's own sums. `Http_wire.request_code`
    (`Bus | Transport`) and its function are gone: `Records.Cache_state`'s
    `Failed`, `Request_failure.t`'s `code`, `Live_query`'s and
    `Cache_state`'s loads and `Client.fresh` carry a `Request_failure_code.t`.
    `Delegation.failure_code` (`Job | Request`) and its function are gone:
    `Delegation.failure`'s `code` is a `Delegation_failure_code.t`.
  - `Retry.Follow`, the table's `follow` rule, is asked about the code a
    follower's ask for its job's status failed with
    (`Retry.retryable Follow ~code ()`).
  - **Breaking:** a follower whose ask for its job's status fails asks again
    at its next `job_status_poll_ms` only when `follow` names the code
    (`bus.timeout`, `bus.peer-unavailable`, `rate-limited`, `unavailable`).
    Any other failure ends `Mark.delegate` and `Yield.delegate` with that
    code and the failure's words, and the job is not cancelled. It used to ask again after any
    failure.
  - **Breaking:** `Retry.rule` has the constructor `Follow`, so a match on it
    names one more.
  - **Breaking:** `Registry.activate` refuses an id the registry holds no
    entry of with `Unknown_kb { kb_id }`, which names the id and has no code,
    and changes nothing it holds or keeps: it no longer overtakes an
    activation in flight. `Unknown_kb` used to carry no id.
  - **Breaking:** `Registry.Id_conflict` is gone: the id `fresh_id` gives a
    new entry is taken unchecked, as the other SDKs take theirs.
  - **Breaking:** `Records.Browse_files_response` and
    `Models.browse_files_response` are gone, as `BrowseFilesResponse` is from
    Protocol. `Records.Browse_directory_result_response` now refuses a member
    its schema does not state.
  - **Breaking:** `Records.Browse_panel_open_event` has the member
    `anchor_rect`, an optional `Records.Anchor_rect.t`, so a record literal of
    it states one.
  - **Breaking:** an upload's bytes are a `Records.Byte_source.t`, generated
    from `client/types/ByteSource.json`: `open_`, which opens them afresh as a
    stream, and `length`, their length when it is stated.
    `Records.Put_binary_request.t`'s `file` is one, so `Yield.resource` and
    `Http_wire.put` take no string, and `Put_binary_request` has no
    `of_json` or `to_json`. `Byte_source.byte_source_of` is a source of whole
    bytes. Each sending of an upload, its resend and the one after a renewed
    credential among them, opens its source afresh and releases that opening
    (closing it, where it can be closed) when the sending ends, answered,
    failed or cancelled. An upload whose source states no length is sent with
    none, chunked, its progress states no `total_bytes`, and its span has no
    `content.size_bytes`. Its progress counts the source's bytes as they are
    sent, never the multipart around them, and an empty source reports 0
    before the upload resolves.
  - **Breaking:** an upload whose source cannot be opened or read, or gives
    more or fewer bytes than the length it states, fails with an
    `Http_wire.failure` of code `Error` whose message says the source failed,
    reported on the error stream and not sent again. An opening that cannot
    be released is reported the same way and never raised: the upload ends as
    its answer, or the failure that ended its sending, says. Before, a source that raised
    `Eio.Io` was sent again as though the network had failed, and one that
    raised anything else let that escape. `Http_wire.failure` and
    `Request_failure.t` have the member `cause`, what the source raised, so a
    record literal of either states one.
  - **Breaking:** the `call` that `Client.connect`, `Client_core.connect`,
    `Http_wire.make`, `Agent` and `Testing.call` take is given the request's
    body as a stream, opened for that sending, in place of a string, to send
    as it reads it: the headers carry its Content-Length when its length is
    stated, and a body of none is sent with no length. It is given no
    `progress`: the SDK counts an upload's bytes as `call` reads them. The
    README's adapter hands cohttp-eio the stream, which sends it with the
    Content-Length its headers carry, and chunked when they carry none, and
    raises `End_of_file` for cohttp-eio's `Failure "connection closed by
    peer"`, as the conformance driver's does, so a gateway that hangs up is
    the network's failure. The conformance driver runs `upload-unsized`.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. `Worker.claim`
  answers `Failed` for it: the job is failed at once with `job:fail`, as
  `Deterministic`, with "the params of a `<jobType>` job are not
  `<schema>`'s: " and the first fault as its error. It sends no
  `job:start`, and `Claims.next` hands the job to no one and claims again
  (Protocol's WORKER-CONTRACT R3).
- **Breaking:** `CacheState` is generated from Protocol's
  `client/types/CacheState.json` as `Records.Cache_state`, `'v t` of
  `Pending`, `Ready of { value : 'v }` and
  `Failed of { error : Error_codes.Request_failure_code.t }`:
  a live query's state, as `Live_query`, `Client.observe` and
  `Cache_state.observe` hand it over. `Live_query.cache_state` is gone, and
  so is its census. It has no JSON form, and no codec.
- **Breaking:** `Yield.delegate` and `Yield_state.generate` take
  `GenerationJobParams`, as Protocol's surface states, in place of
  `GenerationJobRequest`. The job's resource is the one its context's focus
  names: the resource focused, or the one holding the annotation focused.
- **Breaking:** a delegation reports Protocol's `JobEvent`, generated from
  `client/types/JobEvent.json` as `Records.Job_event`: `Mark.delegate` and
  `Yield.delegate` hand `on_report` a `'c Models.t Records.Job_event.t`,
  `Created`, `Progress`, `Failed` (a failure the queue tries again), `Refused`
  (its `Job_event_refused_data`) and `Complete`, each with its `data`, `'c`
  the verb's completion: `MarkJobCompleteCommand` or `YieldJobCompleteCommand`.
  A completion found by asking the job's status is one too. A report that
  does not read as its schema states fails the delegation, and a report of
  progress that states none is no report. `Delegation.start` takes the job's
  `JobCreateCommand`, its resource and the verb's completion.
  `Delegation.report_kind` is gone, and so is its census.
- **Breaking:** `Browse.resource_representation_stream` hands its callback the
  generated `Records.Resource_representation_stream.t`, its `stream` and its
  `content_type`, in place of `~content_type` and the stream as two
  arguments. `Records.Byte_stream.t` is the read-once stream it holds, Eio's
  `Eio.Flow.source_ty Eio.Resource.t`. Neither has a JSON form, or a codec.
- **Breaking:** a request over the bus fails with `Request_failure.t`: its
  `Error_codes.Request_failure_code.t`, its `message`, and the `status` the
  gateway answered with when it answered. A failure the peer answers with
  keeps its own words, as Protocol's `job:cancel-failed` and every other
  failure carries them, and a frame refused on the request's reply channels
  says so in Protocol's words.
  `Client_core.ask`, and every namespace method that is one operation
  (`Job.cancel`, `Job.status`, `Browse.*`, `Mark.*` and the rest), fail with
  it, and so do `Client_core.drive` and `Client_core.content`.
  `Client_core.error` is gone: its `Transport` handed over the transport's
  request error raw, for each caller to map, and its `Refused` dropped the
  failure's words.
- **Breaking:** every request over the bus is told at once of a frame refused
  on its reply channels, as Protocol states. `Subscription.request` and
  `Client_core.request` no longer take `?normalize_refusals`.
  `Subscription.Unrecognized_failure`, `Invalid_reply` and `Invalid_frame` are
  gone: a code the wire does not list is read as absent, so its failure is
  `bus.rejected`, and a reply with a fault is a `Frame_refusal`.
  `Http_wire.bus_failure` is `Request_outcome.read_failure`, which reads the
  failure's words with its code.
- `Worker.annotation_id` is the annotation a yield job's context focuses on,
  as the other SDKs read it. It read a member of the params that no job
  carries, so it was always none.
- **Breaking:** a held job's lifecycle messages are their generated records,
  and each carries the job's `annotationId` when the job is anchored to one,
  as WORKER-CONTRACT L1 and L2 state: `job:start`, `job:report-progress` and
  its progress, `job:fail`, `job:cancel`, and a yield job's `job:complete`.
  `Worker.progress` takes a `Records.Job_progress.t`. `Worker.complete`, which
  took any JSON as the result, is gone: `Worker.Mark.complete` and
  `Worker.Yield.complete` take the verb's result.
- **Breaking:** `Storage_persister` keeps one kept query, as the other SDKs'
  persisters do: one `session/stored.json` `cacheDocument` under the query's
  key, its entries keyed by a resource's id, an annotation's id or the whole
  key. `Storage_persister.make` takes the witnesses of its key and its value
  (`Resource_id`, `Annotation_id`, `Whole`; `Model`, `List`, `String`,
  `Bool`, `Int`, `Float`), so a value type that is no shape of the protocol
  does not compile. `load` holds each stored value to the Required table
  before it is decoded, and skips an entry whose key does not read or whose
  value has a fault, keeping the rest; `save` writes what the query holds in
  place of what was there.
- **Breaking:** `Client.connect` takes `?persistence`, a
  `Storage_persister.persistence` (a storage, a knowledge base's id and a
  person's key), in place of `?persister`. The client keeps only the queries
  `Kept_queries` names, each under its own key, and where its stream was as
  `lastEventIds` under the knowledge base's key: written after the queries'
  documents, and only while no kept query has a fetch in flight and no
  refetch is owed.
- **Breaking:** a client's cache holds a resource's annotations as Protocol's
  `GetAnnotationsResponse`, the annotations and their total, where it held
  the list alone, as `client/refresh.json`'s `value` states and the other
  SDKs hold it; what `?restore` gives and `?save` is handed is that
  response. `Client.observe` and `Client.fresh` of the query still give the
  annotations alone.
- **Breaking:** `Live_query.quiet` says whether a place may be written, in
  place of `Live_query.ready_for_replay`.
- `SearchState` is generated from Protocol's `client/types/SearchState.json`
  as `Records.Search_state`, `'r t` with its `of_json` and `to_json` taking
  the result's reader and writer. `Search_pipeline`'s state is a
  `Yojson.Safe.t Records.Search_state.t`, and its own record is gone, as is
  its census.
- `Records.Delivered` is generated from Protocol's
  `client/types/Delivered.json`: `'p t`, with its `of_json` and `to_json`
  taking the payload's reader and writer.
- ocamlformat is a test dependency (`with-test`) again, where 0.8.1 made it
  a development tool (`with-dev-setup`): the package's lock holds it and what
  it is built from, each fetched from where the lock names, in place of a
  lock dune solved apart on every run. `opam install --with-test xynolog`
  installs it again.
- `Bus.emit` and `Bus.request` (and `Client.emit` and `Client.request`) take
  their payload as the channel's or the operation's `Bus_registry.decoded`,
  as Protocol's wire states them, where they took raw JSON text. A payload is
  made one by `Bus_registry.decode` against its channel.
- The enums of channel and operation names name a member of a `:` as `_`.
- **Breaking:** `State_units.Session.make`'s `kb` is a `Records.Kb_target.t`,
  the knowledge base a session is with as Protocol's client surface states it,
  in place of a registered `KnowledgeBase`, and `State_units.Session.kb` gives
  it. A caller with a registered knowledge base passes its id, label and
  endpoint.
- `State_units.Session.make` takes `?validate`: whether the session asks the
  gateway who its token is, at the start and after each renewal a refusal
  asked for. Left out, it asks, as Protocol's `client/option-defaults.json`
  says (`Option_defaults.kept_sign_in_session_from_kept_validate`), and as
  every session did before; `~validate:false` asks nobody.
- **Breaking:** `Testing.create_test_session` takes the knowledge base as
  `?kb`, and `test_session_options` holds none. Left out, the session is with
  `Option_defaults.testing_create_test_session_kb`, test-kb at
  `http://localhost:4000`.
- `Sign_in_store` holds each entry to the Required table's `SignIn`
  (`Models.sign_in`), as every SDK does: an entry with a fault as Protocol's
  `SignIn` states it, such as an empty access token (an `AccessToken` is at
  least one character), is no sign-in. An empty `issuer` or `tokenEndpoint`,
  which the schema allows, no longer makes an entry none.
- `Live_query.state` is `Live_query.cache_state`, as Protocol's
  `client/types/CacheState.json` names a live query's state.
- What gathering a resource's context takes for an option left out is
  `Option_defaults`. The values are as they were.
- A schema a `$ref` names at a place within a file is one record, named
  where that place is stated, wherever it is referred to: every error
  vocabulary of `Errors_codes` whose codes state only their docs is
  `Errors_codes_job.t`, a file's mode and
  access list in `Sign_in_store_owner_only` are its directory's, and what a
  kind of id refuses is `Identifiers_kinds_kinds_item_accepts_item.t`. The
  module each reference was given of its own (`Errors_codes_session`,
  `Sign_in_store_owner_only_file_mode`,
  `Identifiers_kinds_kinds_item_refuses_item`, …) is gone.
- `Browse.resource_representation` answers a
  `Records.Resource_representation.t`, the record of Protocol's
  `client/types/ResourceRepresentation.json`, `{ data; content_type }`, where
  it answered a pair of the media type and the bytes.
- `Yield.resource` takes a `Records.Put_binary_request.t`, the record of
  Protocol's `client/types/PutBinaryRequest.json`, whose `file` is the
  source of its bytes (protocol#134 above), in place of `~fields` and
  `~bytes`.
- `Agent.sign_in` asks the gateway to name the agent once. A gateway that
  does not answer, or answers 503 or 401, fails the sign-in at once, after
  one grant and one `GET /api/users/me`. It no longer asks again after
  `request_retry_pause_ms`, and no longer renews the token on a 401 to ask
  again. Starting the sign-in again is the service's, as in the other eight
  SDKs.
- `Http_wire.check_user` gives a refusal its status's code (`Not_found` for
  404, `Unavailable` for 5xx), as every other request does, where every
  refusal that was not of the credential was `Unavailable`.
- A frame's trace, a held job's and the one a worker's claims are made in is
  the generated `Records.Trace_carrier.t` (`traceparent`, `tracestate`),
  where `Wire_stream.trace` (`parent`, `state`) declared its own.
- `Enums.Kb_placement` names where a knowledge base's stack runs, in place of
  `Records.Discovered_kb.Placement`, `Records.Root.Placement`,
  `Records.Knowledge_base_status.Placement` and `Records.Target.Kind`;
  `Enums.Inference_provider` names an inference provider, in place of
  `Records.Engine.Provider`.
- A held job is its record, the generated `Records.Held_job_record.t`:
  `Worker.record` returns it, and `Worker.job_id`, `job_type`, `resource_id`,
  `params`, `completed_units`, `unit_cursors`, `retry_count` and
  `max_retries` each read its member, as it types it. `Worker.params` is the
  job's `[ \`JobParams ] Models.t` and `Worker.unit_cursors` a list of
  `[ \`UnitCursor ] Models.t`, in place of JSON. `Worker.view` is gone.
- `Worker.checkpoint` takes a `Records.Job_checkpoint.t`, `Worker.fail` an
  optional `~failure:Records.Job_failure.t`, and `Worker.cancel` an optional
  `~reached:Records.Job_reached.t`, in place of `~completed`, `~cursors` and
  `~failure_class`. Each command carries every member of its record.
- `Claims.vitals` is the generated `Records.Worker_vitals.t`, its times
  date-times, in place of `Claims.vitals`'s seconds since the epoch;
  `Claims.refused` says a `Records.Claim_refusal.t` (its code and message) in
  place of a code; `Claims.stalled` says a `Records.Held_job_stall.t` in place
  of the held job. `Worker.claim`'s `Refused` carries the refusal.
- Each table record of `Records` holds an id member as its
  `Identifiers` kind (`Records.Held_job_stall.job_id` is an
  `Identifiers.Job_id.t`) and a member that names a string enum Protocol
  roots as its `Enums` type (`Records.Job_failure.failure_class` is an
  `Enums.Failure_class.t`), in place of a string and a `Models.t`.
- `Annotations.span_refusal` is `Error_codes.Span_refusal.t`, the
  generated vocabulary, in place of a variant of its own.
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- `Records` reads a record only from a model its schema has checked
  (`of_model`). Each record's `project` and each union's `read` and `members`,
  which read raw members unchecked and failed an assertion on what did not
  read, are no longer public.
- `Records.Get_annotations_response.t`'s `motivation` is an
  `Enums.Motivation.t option`, where it was a `Types.presence`. Protocol no
  longer allows it to be null: a null for it is refused as malformed.
- `Bus.frame_refusal_reason` is `Enums.Frame_refusal_reason.t`
  (`Lacks | Malformed`), as is every fault's reason, in place of
  `` [ `Lacks | `Malformed ] ``.
- `Registry` hands and takes `Records.Open_resource.t`,
  `Annotations.locate_pdf` takes `Records.Pdf_text_item.t`, and
  `Oauth.device` holds the `Records.Device_code.t` the gateway answered, in
  place of records of their own that restated those schemas.
- A sign-in by a page redirect that is under way is
  `Records.Pending_authorization.t`, and an issuer is
  `Records.Pending_authorization_issuer.t`, in place of
  `Redirect_sign_in.pending_authorization`, `Oauth.issuer` and
  `Oauth.redirect`, and their hand-written JSON (`Oauth.keep_redirect`,
  `Oauth.take_redirect`). `Oauth.begin_redirect` takes
  `Records.Begin_authorization_options.t`, `Oauth.url` and
  `Oauth.finish_redirect` take the pending sign-in alone, and
  `Registry.begin_sign_in`'s `~target` is an `HttpEndpoint`.
  `Oauth.issuer_url`, `Oauth.token_endpoint` and `Oauth.revocation_endpoint`
  go: the issuer's members are read directly.
- An optional member that may not be null is an `option`; `Types.presence`
  is left to a member that may be absent and may be null.
- A record's member that names a union, a record stated in place, a map, a
  list of records or unions, or a schema of another file is typed as its
  schema states it, where it was its raw JSON: a union is a module of
  `Records` with a constructor per member (`Records.Kb_endpoint.t`,
  `Records.Resource_descriptor_representations.t`), and a map is an
  association list (`Records.Bus_frame.t`'s `payload`). Only a value whose
  schema constrains nothing, or an object that names no member, is still
  `Yojson.Raw.t`. `Resources.primary_representation` hands a
  `Records.Representation.t`, and `Testing.deliver`'s payload is an object,
  as a bus frame's is.
- A union is a constructor per member, named as Protocol names the member,
  and its value is the first member whose schema admits it, where a union a
  tag told apart was a constructor per value of its tag:
  `Records.Anchored_text_answer.t` is `ExtractedText | ExtractionDeclined |
  AnchoredTextAbsent`, where it was five, and `Records.Kb_endpoint.t` is
  `HttpEndpoint | LocalEndpoint`. Each union's `of_model` is the union, not
  an option. Every union Protocol roots is a module of `Records`, among them
  `Bus_stream_message` and `Conformance_driver_line`.
- A record drops the members its schema does not name, where it kept them
  in `extra` and wrote them back: only the records Protocol states hold
  other members keep `extra` (`Agent_organization`, `Agent_person`,
  `Agent_software`, `Job_params`, `Representation`, `Resource_descriptor`,
  `Resource_descriptor_identifier_object` and `Scored_resource`). A
  `Selector` branch has no `extra` either.
- A string constant is a type of its own, where a record held it as a
  `string`: a schema that is one is a module of `Enums`
  (`Enums.Api_version.t`, `Enums.Stack_api_version.t`), and one stated in
  place a module of its record's (a stack document's `kind`, as
  `Records.Inference.Kind.t`). Annotation's `@context` is
  `Records.Annotation.Field_context.t`.

- `Retry.retry_with_backoff` takes its `budget` as a `Records.Retry_budget.t`,
  the record of Protocol's `client/RetryBudget.json`, in place of
  `Retry.budget`; `Client_timing.emit_retry` and `Client_timing.refresh_retry`
  are one. `Client_timing`, the timing every SDK reads from Protocol, is
  public.
- `Gather_state.gather_annotation`'s `?context_window` has no default: left
  out, no `contextWindow` is sent, nor an `options` member when no option is
  given, and the Librarian's own default applies (protocol#109), where it
  sent 2000. Its type is the same.
- An error code is a constructor of its vocabulary's `t`
  (`Error_codes.Bus_request.Timeout`), never a string. Each module of
  `Error_codes` holds `t`, `code` (its text) and `of_code` (the constructor a
  text is), and no string constants. `Oauth.error`, `Http_wire.failure`,
  `Client.session_error` and `Worker.commit`'s error carry their
  vocabulary's `t`. A holder of codes of more than one vocabulary carries the
  code type Protocol states for it (protocol#134, below).
  `Registry.describe_connection` refuses with a `Kb_identity.t`, and
  `Registry.sign_in_error` (`Sign_in | Identity`) is why
  `Registry.record_sign_in` and `Registry.complete_sign_in` recorded no
  sign-in; `complete_sign_in`'s `describe` refuses with a `Kb_identity.t`.
- A session factory refuses with a `Client.session_error`, where it gave a
  `string`, and `Registry.Unavailable` carries it. An activation of a
  knowledge base the registry does not hold is `Registry.Unknown_kb`
  (protocol#134, below), where it was `kb.not-found`, a code Protocol does
  not state.
- `Sign_in_store.state_directory` takes `~system`, Protocol's
  `Enums.System.t`, where it took `~platform`, the SDK's own `platform`.
- What discovery reads is the generated records Protocol names, in place of
  `Discovery`'s own types: `Discovery.parse_discovery_document` gives a
  `Records.Discovery_state.t` (`Absent` of a `Records.Discovery_absent.t`,
  its reason and diagnostic, or `Managed` of a `Records.Discovery_managed.t`),
  a transport reads a `Records.Discovery_read.t` (either of those, or
  `Unchanged`), and `Discovery.discovery_diff` and `subscribe_discovery` give
  a `Records.Discovery_diff.t`. Its knowledge bases are
  `` [ `DiscoveredKB ] Models.t ``, where they were `Records.Discovered_kb.t`,
  and an address more than one claims is its `host:port` text, where it was
  a pair. The types `Discovery.discovery_state`, `discovery_read` and
  `discovery_diff` go.
- An upload's `Records.Upload_progress.Started` and `Progress` state
  `total_bytes` as an `int option`, as does
  `Records.Conformance_driver_line_progress_progress`: the total is stated
  when the source states its length, as every upload's does today.
- `Client.connect` takes `?client_timing`, a `Client_timing.client`, and
  `?transport_timing`, a `Client_timing.transport`, in place of `?timing`,
  `?http_timing`, `?delegation_silence_ms`, `?delegation_poll_ms` and
  `?invalidation_window_ms`.
- `Subscription.start`'s and `Http_wire.make`'s `?timing` is a
  `Client_timing.transport`. Its `emit_retry` is a `Records.Retry_budget.t`,
  in place of `emit_attempts`, `emit_initial_delay_ms` and
  `emit_max_delay_ms`, and `http_request_timeout_ms` is what
  `request_timeout_ms` was. A subscription remembers as many event ids as
  `seen_event_ids_count` states.
- `Delegation.make` takes `?timing`, a `Client_timing.client`, in place of
  `?silence_ms` and `?poll_ms`, and its requests wait its
  `bus_request_timeout_ms`.
- `Subscription.request` takes `~timeout_ms`, which it no longer defaults: a
  subscription holds no client's timing. `Client.request` still waits the
  client's `bus_request_timeout_ms` when none is stated.
- The conformance driver writes each line as a
  `Records.Conformance_driver_line.t` and each failure it reports as a
  `Records.Conformance_failure.t`, where it built their JSON by hand.
- **Breaking:** `Records.Inference_spec.providers` is keyed by
  `Enums.Inference_provider.t`, as `stack/Inference.json`'s `propertyNames`
  states, in place of a string.
- **Breaking:** `Wire_stream.normalized` gives a refused frame as a
  `Wire_stream.refused`, one of Protocol's two kinds. A frame that names its
  readers is a `Refused` of `Records.Frame_refusal.t`, which holds its
  channel, scope and correlation id, and its payload as it came. A line that
  names no reader is a `Not_a_frame` of its first `Fault.t`.
  `Wire_stream.refusal_message` says either in Protocol's words. With it:
  - `Subscription.Frame_refusal` holds a `Records.Frame_refusal.t`.
  - `Bus.frames`'s `on_unroutable` takes a `Fault.t`.
  - `Wire_stream.Frame` carries `source`, its payload as it came.
  - `Wire_stream.Invalid_frame` and `Wire_stream.Unknown_channel` are records
    that carry the payload too.
- A stream line that names no reader is told to the client's errors as "the
  stream carried what is not a frame: " and its first fault, as Protocol says
  it. It used to say "The stream carried a line that names no reader".
- **Breaking:** `Registry.describe_connection` and
  `Redirect_sign_in.describe_connection` fail with an
  `Error_codes.Kb_identity.t` alone. A knowledge base that refuses
  `browse:kb-requested` (`bus.rejected`, which a failure whose code the
  wire does not list also is) is `Not_reported`, as in the other
  SDKs, and any other failure is `Unreachable`, where every failure was.
- **Breaking:** `Client.query` raises `Invalid_argument` for a key no live
  query asks: a name no query has, or a resource's annotations whose id does
  not read. Its reads used to fail with `Transport Bad_request`, though no
  request was sent.
- A `mark:create-request` that the gateway refused publishes the failure's
  own message on `mark:create-error`, as Rust does. It used to publish the
  transport code's text.
- Each rule of `Retry.retryable` asks `retry/rules.json`, which the SDK
  carries as its generated table. It used to hold the statuses and methods as
  literals.

- **Breaking:** every request waits the timing its caller resolved.
  `Client_timing` loses the constants of the 11 timings a caller may set:
  `bus_request_timeout_ms`, `invalidation_window_ms`, `job_silence_ms`,
  `job_status_poll_ms`, `emit_retry`, `http_request_timeout_ms`,
  `stream_open_timeout_ms`, `reconnect_ms`, `linger_ms`,
  `seen_event_ids_count` and `lazy_remove_ms`. `client_defaults` and
  `transport_defaults` are their one value, and the library builds neither.
  Each maker takes the caller's record, required: `Client.connect`'s
  `~client_timing` and `~transport_timing`, `Http_wire.make`'s and
  `Subscription.start`'s `~timing` (a `Client_timing.transport`),
  `Delegation.make`'s and `State_units.Cache.make`'s `~timing` (a
  `Client_timing.client`), and `Live_query.make`'s `~window_ms`. Each
  `OAuth` exchange (`discover`, `finish_redirect`,
  `Redirect_sign_in.complete_authorization`, `begin_device`, `poll_device`,
  `await_device`, `refresh_kept`, `refresh_script`, `service_secret`,
  `service_key`, `revoke_script`) takes `~clock` and `~timing`, as do
  `Service_token.make`, `Service_token.grant` and
  `Discovery.http_discovery`. `Agent.sign_in`, `Session.start` and
  `Sign_in_store.make` take `~timing`, and `Registry.xynolog_browser_config`
  holds `transport_timing`. A caller who set nothing builds the record from
  the default (`Client_timing.transport_defaults`), and sees no change.
- A caller's `http_request_timeout_ms` now bounds every request Protocol
  says it bounds. An issuer's discovery, grants, refreshes, revocations and
  device polls, and a launcher's discovery read, had no deadline: each waited
  as long as the adapter let it, and now fails with no status, an
  unreadable read for discovery. An agent's request for who its token is
  waited the table's 30 s, and now waits the caller's. A session's renewal
  backoff steps from the caller's `reconnect_ms`, where it stepped from the
  table's, and a state cache waits the caller's `invalidation_window_ms`.
  The bus's requests, made over the client's wire, already waited the
  client's `bus_request_timeout_ms`, and `Subscription.request` takes its
  deadline with no default.
- **Breaking:** a live query's key that failed holds the failure, as the
  other SDKs' `CacheState` does: `Records.Cache_state.Failed`'s `error` is
  the `Request_failure.t` its fetch failed with (its code, words, status and
  cause), where it held only the code. `Live_query`'s and `Cache_state`'s
  `load`, `fresh`, `fetch` and `remove`, and `Client_core.fresh`, carry the
  same failure. A key a bus event says is gone fails as `bus.not-found`, with
  words that say so.
- **Breaking:** `Request_failure` is the type alone, below `Records`, so a
  generated record can hold it. What reads a failure from a reply, a
  transport or a request that settled with no reply is `Request_outcome`:
  `of_reply`, `of_failure`, `read_failure`, `of_error` and `of_http`.
- A followed job whose status says it is complete reports the completion
  with the result its worker reported (`result`), none when the stored
  result is empty, as Go and C# do; it was reported with no result. A status
  that names another job, or is of another verb's job or result, ends the
  follower as `error`, as in Go, C# and Haskell.
- `Yield.delegate` with no `?stall_ms` waits `Yield.stall_deadline_ms` of
  its params' `maxTokens`, as Protocol's surface states. It never stalled
  when it was left out.
- **Breaking:** a held job states the trace its `job:claimed` reply arrived
  in (WORKER-CONTRACT T1), and every message it sends carries it, as in the
  other SDKs. It stated the trace its claim was made in. The claim is still
  made in `Claims.make`'s `?trace`. `Subscription.reply`'s `Result` carries
  the trace of the frame that answered (`{ value; trace }`).
- A claim that fails is refused with the code its failure has, as
  `ClaimRefusal` states and the other SDKs refuse it: `bus.closed` and
  `bus.unsubscribed` too, where they were refused with none, and none for a
  transport's failure. `Worker.claim` reads a transport's failure itself;
  `Claims` no longer does.
- **Breaking:** `Worker.commit` fails with its request's own failure, a
  `Request_failure.t`, as in Go and Haskell: a failure reply's words, a
  timeout whose probe did not find the annotation, a transport's failure,
  and `bus.unsubscribed` or a refused frame each as it is, where every
  failure with no reply was `bus.closed`. A commit of a job that is settled
  raises `Invalid_argument`, where it failed as `bus.closed`.

- A storage that refuses a write the registry makes no longer leaves every
  later call of the registry failing: the refusal reaches the caller once the
  registry's lock is released, and the next call writes.
- **Breaking:** forgetting a stored sign-in deletes every key of the person
  it named, the stream's places and every persisted query's: signing out,
  removing the knowledge base, a new sign-in in its place
  (`Registry.record_sign_in`, `store_session`, `kept_sign_in.keep`), and a
  session whose sign-in expires or is refused. The registry closes the
  client before it deletes, so nothing its closing writes is left.
- **Breaking:** the registry keeps everything in one `Storage.t`:
  `xynolog_browser_config.storage` and `session_factory_options.storage` are
  one, `new_xynolog_browser` takes no `?storage`, and `stored_session`,
  `store_session`, `clear_stored_session`, `load_knowledge_bases`,
  `save_knowledge_bases` and `kept_in` take a `Storage.t`.
- **Breaking:** `Registry.http_session_factory` builds the whole session, its
  credentials, client and state, from `~sw ~clock ~client_timing
  ~transport_timing ~http ~call ~fresh_id`, where it took a function that
  built one; `call` is handed the gateway's URL.
- **Breaking:** `Registry.kept_sign_in` has `renewed` and `record_person_key`,
  and its `forget` takes the access token it forgets (`~holding`).
  `Registry.renew_kept` and `start_kept_session` take a `kept_sign_in` and
  the clock and timing they use, where they took the registry and an id.
- **Breaking:** only a PersistedEventId is a scope's place: an ephemeral id,
  or one with the persisted prefix that its pattern refuses, leaves the place
  before it.
- **Breaking:** `Refusals.of_error` is `Refusals.fault_of`, the surface's
  `refusals.faultOf`, as the other SDKs spell it.
- **Breaking:** the JSON text the SDK writes from a `Yojson.Safe.t` that can
  hold a number writes its floats as protocol#153 writes a `number`, through
  `Json.write`, which is new and public: `3`, where it was `3.0`, `1e-7`,
  where it was `1e-07`, and negative zero as `0`. It is the text of the
  payload `Client` sends for a request, of `Worker.commit`'s annotations and
  `Worker.claim`'s `accepts`, of a bus log line's payload, of the sign-in
  store's document, of what the registry stores (a session, the open
  resources, a pending authorization) and `Redirect_sign_in.keep` stores, of
  an upload's `entityTypes` and `generator` parts, of a value a kept query
  stores, of a table record a record writes, of a frame `Testing.deliver`
  delivers, and of the conformance driver's lines. A NaN or infinite float
  raises `Invalid_argument`, as one in a generated record's `number` member
  already did (RFC 8785, 3.2.2.3): one in a request's, a commit's or a
  claim's payload was written `NaN` or `Infinity` and refused by the emit as
  `Bad_request`, which `Client` requests and `Worker.commit` returned as their
  error, and one in a bus log line or a stored value was written so, which no
  JSON reader reads. `State_units.Cache.set` and `patch`, on a cache made
  with `save`, raise it in the call and leave the key as it was, where the
  key held the value and the debounced `save` was handed it later.
- **Breaking:** a number past the greatest float, as `1e400`, is refused in
  the caller's own call, as a NaN or an infinity is (protocol#155), where it
  was written as read: the float nearest it is infinite, which has no JSON
  text. `Wire_stream.encode_emit` of a payload carrying one, and so an emit,
  a request, a signal or a report, raises `Invalid_argument`, and nothing is
  sent. `Json.write` of an `` `Intlit `` past every finite float raises it, as
  of an infinite `` `Float `` (which `Yojson.Safe` reads `1e400` as), and so a
  bus log line's payload, the sign-in store's document, a stored value and a
  kept cache's value refuse one. A number read past every finite float is
  read as before, kept as read: `Record_reader.json_number` refuses it, and
  `Schema_codec`, which holds a value to its shape whether it is read or
  written, keeps it, through the new `Record_reader.read_number`. A frame on
  the stream that holds one is refused, as protocol#164 states (above).

### Removed

- `Refusals.fault_of` of a schema's descriptor and a source, which nothing
  called. The name is now what `of_error` was.
- **Breaking:** `Client.connect`'s `?restore` and `?save`, which saw every
  live query's value as raw JSON. A client keeps only through `?persistence`,
  which holds each kept query's value to the Required table, as the other
  SDKs' clients do; the conformance driver keeps through it too.
- **Breaking:** `Registry.storage`, the record of three functions: the
  registry takes a `Storage.t`.
- **Breaking:** `Registry.forget_rejected`: a kept sign-in's `forget
  ~holding` forgets it while it holds the rejected token.
- **Breaking:** `Subscription.start`'s `?positions`: a client takes up its
  kept places itself, as the other SDKs' clients do: each scope its stream
  holds no place in begins from the place kept for it.
- **Breaking:** `Storage_persister.restore`, `positions`, `save_batch` and
  `save_covered`, and `make`'s `~version`: a document's version is
  Protocol's.
- `Subscription.timing`, `Subscription.default_timing`, `Http_wire.timing` and
  `Http_wire.default_timing`. `max_reconnect_ms`, `degraded_threshold_ms`,
  `reconnect_debounce_ms` and `emit_timeout_ms` cannot be set: each is
  `Client_timing`'s.
- `Mark_state.make`'s `?silence_ms`: a quiet job is said after
  `Client_timing.delegate_silence_ms`.
- `Storage_persister.make`'s `~max_bytes`: a document larger than
  `Client_timing.max_stored_bytes_count` bytes loses the entries written
  longest ago, until it fits.
- **Breaking:** `Registry.identity_unverifiable_error` and
  `Redirect_sign_in.identity_unverifiable_error`. Their `Transport` case could
  not happen, and with it gone the error is the `Error_codes.Kb_identity.t`
  itself.
- **Breaking:** these restatements of one of Protocol's types:
  - `Records.Fault`, which is `Fault`.
  - `Wire_stream.frame_refusal`, which is `Wire_stream.refused`.
  - `Bus.frame_refusal_reason`, which is `Enums.Frame_refusal_reason.t`.
  - `Bus.frame_refusal`.
  - The `fault` types of `Models`, `Bus_registry` and `Selector`, each of
    which restated `Fault.t`.

### Fixed

- `Testing.call` relays each frame emitted through it as the gateway does,
  before any reply: to every open stream that names its channel (on its
  scope, for a scoped one), in the trace the request's `traceparent` and
  `tracestate` headers name, written in its payload's trace field. A request
  the schedule rejects is relayed to nobody. It relayed only replies, so a
  client tested over it never heard what it emitted on a channel its stream
  names, as it does over a gateway and over the other seven SDKs' test
  transports.

## 0.8.1

- The package installs on OCaml 5.5 and later, not on 5.5.2 alone.
- ocamlformat is a development tool of the repository (`with-dev-setup`),
  so `opam install --with-test xynolog` no longer installs it.
- The README's coverage badge reads the package: `make test-ocaml` runs the
  tests instrumented by bisect_ppx_ng, a test dependency for that reason,
  and CI uploads their coverage to Codecov.
- The GitHub release carries the opam source archive as an asset of its
  own, for an opam-repository entry's `url` to name.
- The README is opam's page for the package: it says what the SDK is, how
  to install it and take releases up to the next minor, and then shows a
  first program, which connects with a token the reader holds and prints
  the knowledge base's description of itself, before signing in and the
  eight verbs. How the SDK itself is built and checked moves to
  CONTRIBUTING.md, which the README's last line links to.
- The README links to the repository's files at the release's tag, so its
  links resolve on opam and show the files as of the release.
