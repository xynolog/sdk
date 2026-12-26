(* What each fact of a channel's record (Registry.channel) means, for every
   language's writer to print beside it: once, so that no two SDKs say it
   differently. It names no language's type or value. What holds of one SDK
   alone, its writer adds.

   A value of an [axis] without words fails this file's build, whatever the
   build's profile. The words of who may emit a channel and of what its payload
   is are read by name, so a case added to either fails nothing here, and each
   writer's match on the case instead. *)

[@@@ocaml.warning "@8"]

module R = Tables.Bus_registry

(* The channel that says what a subscriber missed cannot be sent again.
   codegen/test/groups.ml holds the name to the pinned registry. *)
let resume_gap = "bus:resume-gap"

(* The member an enriched event carries its annotation in, held to the pinned
   component by the same test. *)
let enriched_member = "annotation"

(* A value as the registry spells it, which each writer cases for its own
   language, and what it means. *)
type words = { wire : string; meaning : string }

(* A fact that is one of a few values: what the fact is about, each value, in
   the order a language declares them, and each value's words. [in_words]
   cannot miss a value, and [values] can: codegen/test/groups.ml holds it to
   the values the pinned registry's channels have. *)
type 'value axis = {
  about : string;
  values : 'value list;
  in_words : 'value -> words;
}

let stream_kind : R.kind axis =
  {
    about = "What a stream of the record is of.";
    values = R.kind_all;
    in_words =
      (fun kind ->
        {
          wire = R.kind_value kind;
          meaning =
            (match kind with
            | Resource -> "One resource: its own stream."
            | Vocabulary -> "The knowledge base's vocabulary."
            | Principal -> "One principal: its own stream."
            | Conversation -> "One conversation: its own stream.");
        });
  }

let kind : Registry.kind axis =
  {
    about = "What a channel that crosses the wire outside any operation is for.";
    values = [ Command; Event ];
    in_words =
      (function
      | Command ->
          {
            wire = "command";
            meaning = "A directive to the one handler that owns it. No reply.";
          }
      | Event ->
          {
            wire = "event";
            meaning = "A fact, announced after it happened. No reply.";
          });
  }

let audience : Registry.audience axis =
  {
    about =
      "Who receives a channel that crosses the wire outside any operation.";
    values = [ Everyone; Scoped; Declared ];
    in_words =
      (function
      | Everyone ->
          { wire = "everyone"; meaning = "Every full client subscribes to it." }
      | Scoped ->
          {
            wire = "scoped";
            meaning =
              "The clients that hold its resource's scope. A client that names \
               the channel on no scope hears it too.";
          }
      | Declared ->
          {
            wire = "declared";
            meaning =
              "Only a client that names it: a worker, a service or the gateway.";
          });
  }

let effect_ : Registry.effect_ axis =
  {
    about = "What emitting a channel does to the knowledge base.";
    values = [ Writes; Reads ];
    in_words =
      (function
      | Writes -> { wire = "writes"; meaning = "It changes it." }
      | Reads -> { wire = "reads"; meaning = "It only asks it something." });
  }

let delivery : Registry.delivery axis =
  {
    about =
      "What a subscriber is promised about a frame on a channel when its \
       stream drops (protocol/contract/TRANSPORT-CONTRACT.md § Delivery).";
    values = [ Positioned; Correlated; Passing ];
    in_words =
      (function
      | Positioned ->
          {
            wire = "positioned";
            meaning =
              "An event of the record, to a subscriber that holds its \
               resource's scope. What it missed is sent again while the record \
               holds it, and where it cannot be, `" ^ resume_gap
              ^ "` says so on that scope. The event is published with no scope \
                 too, and nothing replays that copy.";
          }
      | Correlated ->
          {
            wire = "correlated";
            meaning =
              "The reply to a request, routed to the client that asked, and \
               sent again while it is retained.";
          }
      | Passing ->
          {
            wire = "passing";
            meaning = "Every other frame. Nothing replays it.";
          });
  }

(* Who may emit a channel (May_emit.t), and what a channel's payload is
   (Registry.shape), are no axes: a case of either may carry a value, so there
   is no list of them. *)
module Emitters = struct
  let about =
    "Who may emit a channel through the gateway's `POST /bus/emit` \
     (protocol/contract/RBAC.md § Who may emit a channel)."

  let anyone = "Any principal."
  let role = "A principal whose token carries this role."

  let nobody =
    "No principal: the channel never leaves a process, or the gateway \
     publishes it itself."
end

module Shape = struct
  let about =
    "What a channel's payload is. A component is a schema of Protocol's."

  let schema = "A component."
  let envelope = "An object whose `response` is a component."

  let stored_event =
    "A stored event: the channel carries an event of the record."

  let void = "Nothing."
  let empty = "An empty object."
end

(* What each field of the record says. *)
module Channel = struct
  let about =
    "The facts of a channel: what Protocol's bus registry states of it, how it \
     is delivered, and the stamps its payload declares."

  let shape = "What its payload is."

  let validate =
    "The component a payload emitted on it is validated against; absent where \
     it is validated against none. Having one does not say that it may be \
     emitted: the gateway asks who may emit it first."

  let kind =
    "Absent on an operation's channel, and on one that never crosses the wire."

  let audience =
    "Absent on an operation's channel, and on one that never crosses the wire. \
     Absent does not mean one receiver."

  let effect_ =
    "Absent on every channel but a request and a command, which ask the \
     knowledge base to act: a reply and an event report what has already \
     happened. Absent does not mean it only reads."

  let in_process = "Whether it never crosses the wire."

  let may_emit =
    "Who may emit it through the gateway, as the registry's `mayEmit` decides. \
     The gateway refuses an emit from anyone else, before it reads the \
     payload. Whether one request is granted is the answering service's, which \
     may still refuse it."

  let instrument (registry : R.t) =
    "Whether its emitter may say what they did it with, in the payload's `"
    ^ registry.instrument.field
    ^ "`. A stored event has an instrument of its own, which this is not about."

  let delivery = "Absent exactly when the channel never crosses the wire."

  let stamps (registry : R.t) =
    "The stamps a gateway puts on a payload (`" ^ registry.stamps.emitter
    ^ "`, `" ^ registry.stamps.roles
    ^ "`) that its payload's schema declares. Any other is the bus's, not the \
       payload's, and is left out of what a reader is given."
end

module Stored_event = struct
  let payload = "The component of the event's own payload."

  let enriched =
    "Whether it is published with the annotation it changed, as the view then \
     holds it, in the event's `" ^ enriched_member
    ^ "`. That may be absent: one the view does not hold is left out, and an \
       event sent again never has it."

  let stream = "The stream it is recorded in."
end

module Stream = struct
  let about = "The stream of the record that an event is in."
  let kind = "What it is of."

  let named_by =
    "The member of the stored event that says which one, as a JSON Pointer; \
     absent where the record has one stream of the kind."
end
