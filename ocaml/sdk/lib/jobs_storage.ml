(* Generated from protocol/specs/src/jobs/storage.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type stream = { name : string; subject_root : string }

let stream_json (r : stream) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("subjectRoot", (fun s -> `String s) r.subject_root);
       ])

let stream_of_json : Yojson.Safe.t -> (stream, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "subjectRoot" ] members in
      let* v_name = required string "name" members in
      let* v_subject_root = required string "subjectRoot" members in
      Ok ({ name = v_name; subject_root = v_subject_root } : stream)
  | _ -> malformed ""

type consumer = { durable_name : string; max_ack_pending : int }

let consumer_json (r : consumer) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("durableName", (fun s -> `String s) r.durable_name);
         Option.Some ("maxAckPending", (fun n -> `Int n) r.max_ack_pending);
       ])

let consumer_of_json : Yojson.Safe.t -> (consumer, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "durableName"; "maxAckPending" ] members in
      let* v_durable_name = required string "durableName" members in
      let* v_max_ack_pending = required int "maxAckPending" members in
      Ok
        ({ durable_name = v_durable_name; max_ack_pending = v_max_ack_pending }
          : consumer)
  | _ -> malformed ""

type bucket = { name : string; record : string }

let bucket_json (r : bucket) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("record", (fun s -> `String s) r.record);
       ])

let bucket_of_json : Yojson.Safe.t -> (bucket, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "record" ] members in
      let* v_name = required string "name" members in
      let* v_record = required string "record" members in
      Ok ({ name = v_name; record = v_record } : bucket)
  | _ -> malformed ""

type workers = { name : string; record : string }

let workers_json (r : workers) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("record", (fun s -> `String s) r.record);
       ])

let workers_of_json : Yojson.Safe.t -> (workers, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "record" ] members in
      let* v_name = required string "name" members in
      let* v_record = required string "record" members in
      Ok ({ name = v_name; record = v_record } : workers)
  | _ -> malformed ""

type t = {
  comment : string;
  stream : stream;
  consumer : consumer;
  bucket : bucket;
  workers : workers;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some ("stream", stream_json r.stream);
         Option.Some ("consumer", consumer_json r.consumer);
         Option.Some ("bucket", bucket_json r.bucket);
         Option.Some ("workers", workers_json r.workers);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only [ "$comment"; "stream"; "consumer"; "bucket"; "workers" ] members
      in
      let* v_comment = required string "$comment" members in
      let* v_stream = required (record stream_of_json) "stream" members in
      let* v_consumer = required (record consumer_of_json) "consumer" members in
      let* v_bucket = required (record bucket_of_json) "bucket" members in
      let* v_workers = required (record workers_of_json) "workers" members in
      Ok
        ({
           comment = v_comment;
           stream = v_stream;
           consumer = v_consumer;
           bucket = v_bucket;
           workers = v_workers;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "Where the job queue keeps its state on the broker: the names and \
        subjects every implementation of the queue must use, so that work \
        queued by one survives a switch to another. The queue is JetStream. A \
        job is published once, when it is created, on \
        `<subjectRoot>.<jobType>` into the work-queue stream `stream.name`, \
        which captures every subject under the root; the durable consumer \
        `consumer.durableName` delivers each message to the dispatcher that \
        holds it as the job's lease. The job itself lives in the KV bucket \
        `bucket.name`, one JobRecord per job keyed by the job's id, and every \
        change to a record is a compare-and-swap on its revision. What each \
        account said last of its workers lives in the KV bucket \
        `workers.name`, one JobWorkersRecord per account, keyed by the SHA-256 \
        of its DID's UTF-8 bytes in lowercase hex, which a DID itself, with \
        its colons, cannot be. The stream is a work queue; the consumer \
        acknowledges explicitly, delivers from the start, and never gives a \
        message up on its own count (the queue decides retries), nor holds one \
        back for want of an acknowledgement, since each waiting job is a \
        message the dispatcher has not acknowledged; each bucket keeps one \
        revision per key. The dispatcher creates the stream, the consumer and \
        the buckets when they are missing, and at each start changes a \
        consumer that is not as it would have made it. The stream and the \
        buckets it never updates, so a changed setting of either takes effect \
        only on a broker that has not seen it.";
     stream = ({ name = "JOBS"; subject_root = "jobs" } : stream);
     consumer =
       ({ durable_name = "dispatcher-leases"; max_ack_pending = -1 } : consumer);
     bucket = ({ name = "jobs"; record = "JobRecord" } : bucket);
     workers = ({ name = "workers"; record = "JobWorkersRecord" } : workers);
   }
    : t)
