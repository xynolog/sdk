type t

val make : Client.t -> resource:Identifiers.Resource_id.t -> t
val context : t -> Records.Gathered_context.t option State_value.t
val loading : t -> bool State_value.t
val error : t -> Request_failure.t option State_value.t
val annotation_id : t -> Identifiers.Annotation_id.t option State_value.t
val resource_context : t -> Records.Gathered_context.t option State_value.t
val resource_loading : t -> bool State_value.t
val resource_error : t -> Request_failure.t option State_value.t

val gather_annotation :
  t ->
  ?context_window:int ->
  ?include_source_context:bool ->
  ?include_target_context:bool ->
  Identifiers.Annotation_id.t ->
  unit

val gather_resource :
  t ->
  ?depth:int ->
  ?max_resources:int ->
  ?include_content:bool ->
  ?include_summary:bool ->
  ?exclude_entity_types:string list ->
  Identifiers.Resource_id.t ->
  unit

val dispose : t -> unit
