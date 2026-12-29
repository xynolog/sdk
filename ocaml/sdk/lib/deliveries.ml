(* The order a client's listeners are told in: what a delivery led to is told
   after it. The stream's events are told in the stream's own fiber, one after
   another. What a program publishes is told at once, by its publisher, unless a
   delivery is under way: then it is held behind it, and publishing returns. *)
open Eio.Std

type held = {
  tell : unit -> unit;
  behind : unit Promise.t;
      (** Over once the stream's event under way has been told. *)
  publishing : unit ref option;
      (** The publishing whose listener published this. *)
  span : Opentelemetry.Span.t option;  (** The span it was published in. *)
}

type t = {
  sw : Switch.t;
  held : held Queue.t;
  mutable event : unit Promise.t;
      (** Over once the stream's latest event has been told. *)
  mutable telling : bool;  (** Whether a fiber tells what was published. *)
  mutable told : unit Promise.t;
      (** Over once the fiber that told what was held has ended. *)
}

let under_way : unit ref Fiber.key = Fiber.create_key ()

let make ~sw =
  let over = Promise.create_resolved () in
  { sw; held = Queue.create (); event = over; telling = false; told = over }

(* The event is under way from the call on: its request has been answered, and
   whoever asked may publish as soon as another fiber runs. *)
let stream t tell =
  let over, finish = Promise.create () in
  t.event <- over;
  Fun.protect ~finally:(Promise.resolve finish) tell;
  (* What was held behind this event is told before the stream's next. *)
  if not (Queue.is_empty t.held) then Fiber.yield ()

let tell { tell; span; _ } = Traced.under span tell

let rec tell_held t bus =
  if Subscription.state bus = Enums.Connection_state.Closed then
    Queue.clear t.held
  else
    match Queue.peek_opt t.held with
    (* From here on what is published is told at once, though the fiber takes a
       while yet to end. *)
    | None -> t.telling <- false
    | Some next ->
        Promise.await next.behind;
        ignore (Queue.take t.held);
        tell next;
        tell_held t bus

(* What is held is told in a fiber of its own, and not in the stream's: a
   listener of it may wait for the answer to what it asks. *)
let leave_held t bus =
  let told, finish = Promise.create () in
  t.told <- told;
  Fiber.fork_daemon ~sw:t.sw (fun () ->
      Fun.protect ~finally:(Promise.resolve finish) (fun () ->
          Fiber.first
            (fun () -> tell_held t bus)
            (fun () -> Subscription.await_closed bus));
      `Stop_daemon)

(* What the listeners of one publishing publish is told by its publisher too,
   as far as nothing else is before it. *)
let rec tell_own t publishing =
  match Queue.peek_opt t.held with
  | Some ({ publishing = Some by; behind; _ } as next)
    when by == publishing && Promise.is_resolved behind ->
      ignore (Queue.take t.held);
      tell next;
      tell_own t publishing
  | _ -> ()

let publish t bus tell =
  if t.telling || not (Promise.is_resolved t.event) then (
    Queue.add
      {
        tell;
        behind = t.event;
        publishing = Fiber.get under_way;
        span = Opentelemetry.Ambient_span.get ();
      }
      t.held;
    if not t.telling then (
      t.telling <- true;
      leave_held t bus))
  else
    let publishing = ref () in
    t.telling <- true;
    Fun.protect
      ~finally:(fun () ->
        if
          Queue.is_empty t.held
          || Subscription.state bus = Enums.Connection_state.Closed
        then (
          Queue.clear t.held;
          t.telling <- false)
        else leave_held t bus)
      (fun () ->
        Fiber.with_binding under_way publishing (fun () ->
            tell ();
            tell_own t publishing))

let await_told t = Promise.await t.told
