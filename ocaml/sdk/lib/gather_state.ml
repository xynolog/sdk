type side = {
  context : Records.Gathered_context.t option State_value.t;
  context_writer : Records.Gathered_context.t option State_value.writer;
  loading : bool State_value.t;
  loading_writer : bool State_value.writer;
  error : Request_failure.t option State_value.t;
  error_writer : Request_failure.t option State_value.writer;
  task : State_task.t;
}

type t = {
  client : Client.t;
  resource : Identifiers.Resource_id.t;
  annotation_id : Identifiers.Annotation_id.t option State_value.t;
  annotation_writer : Identifiers.Annotation_id.t option State_value.writer;
  annotation : side;
  resource_side : side;
}

let make_side () =
  let context, context_writer = State_value.make None in
  let loading, loading_writer = State_value.make false in
  let error, error_writer = State_value.make None in
  {
    context;
    context_writer;
    loading;
    loading_writer;
    error;
    error_writer;
    task = State_task.make ();
  }

let make client ~resource =
  let annotation_id, annotation_writer = State_value.make None in
  {
    client;
    resource;
    annotation_id;
    annotation_writer;
    annotation = make_side ();
    resource_side = make_side ();
  }

let context t = t.annotation.context
let loading t = t.annotation.loading
let error t = t.annotation.error
let annotation_id t = t.annotation_id
let resource_context t = t.resource_side.context
let resource_loading t = t.resource_side.loading
let resource_error t = t.resource_side.error

let run t side gather =
  if not (State_task.disposed side.task) then (
    State_value.set side.context_writer None;
    State_value.set side.error_writer None;
    State_value.set side.loading_writer true;
    State_task.replace side.task ~sw:(Client.switch t.client) (fun current ->
        let result = gather () in
        if current () then (
          (match result with
          | Ok context -> State_value.set side.context_writer (Some context)
          | Error failure -> State_value.set side.error_writer (Some failure));
          State_value.set side.loading_writer false)))

let gather_annotation t ?context_window ?include_source_context
    ?include_target_context annotation_id =
  if not (State_task.disposed t.annotation.task) then (
    State_value.set t.annotation_writer (Some annotation_id);
    run t t.annotation (fun () ->
        Running.await
          (Client.Gather.annotation t.client
             ?options:
               (match
                  ( include_source_context,
                    include_target_context,
                    context_window )
                with
               | None, None, None -> None
               | _ ->
                   Some
                     {
                       include_source_context;
                       include_target_context;
                       context_window;
                     })
             t.resource annotation_id)
        |> Result.map (fun (complete : Records.Gather_annotation_complete.t) ->
            complete.response)))

let gather_resource t ?depth ?max_resources ?include_content ?include_summary
    ?exclude_entity_types resource =
  run t t.resource_side (fun () ->
      Client.Gather.resource t.client
        ~options:
          {
            depth;
            max_resources;
            include_content;
            include_summary;
            exclude_entity_types;
          }
        resource)

let dispose t =
  let close side =
    State_task.dispose side.task;
    State_value.close side.context_writer;
    State_value.close side.error_writer;
    State_value.close side.loading_writer
  in
  close t.annotation;
  close t.resource_side;
  State_value.close t.annotation_writer
