let read_failure payload =
  match Models.decode Models.command_error (Bus_registry.encode payload) with
  | Ok model ->
      let failure = Records.Command_error.of_model model in
      ( Http_facts.bus_failure
          (Option.map
             (fun code ->
               Http_facts.Failure_code.of_wire
                 (Records.Command_error.Code.to_string code))
             failure.code),
        failure.message )
  | Error _ ->
      invalid_arg
        "a failure held to its channel does not read as the CommandError every \
         failure channel's payload is"

let of_failure payload =
  let code, message = read_failure payload in
  {
    Request_failure.code = `Bus_request code;
    message;
    status = None;
    cause = None;
  }

let of_error : Subscription.request_error -> Request_failure.t = function
  | Timeout ->
      {
        code = `Bus_request Error_codes.Bus_request.Timeout;
        message = "The request had no answer within its timeout.";
        status = None;
        cause = None;
      }
  | Transport_closed ->
      {
        code = `Bus_request Error_codes.Bus_request.Closed;
        message = "The client is closed.";
        status = None;
        cause = None;
      }
  | Unsubscribed ->
      {
        code = `Bus_request Error_codes.Bus_request.Unsubscribed;
        message = "The stream does not carry the request's replies.";
        status = None;
        cause = None;
      }
  | Duplicate_id ->
      {
        code = `Transport Error_codes.Transport.Error;
        message = "A request with this correlation id already awaits its reply.";
        status = None;
        cause = None;
      }
  | Frame_refusal refusal ->
      {
        code = `Transport Error_codes.Transport.Error;
        message = Wire_stream.refusal_message (Wire_stream.Refused refusal);
        status = None;
        cause = None;
      }

let of_reply = function
  | Ok (Subscription.Result { value; _ }) -> Ok value
  | Ok (Subscription.Failure payload) -> Error (of_failure payload)
  | Error error -> Error (of_error error)

let unreadable what =
  Error
    {
      Request_failure.code = `Transport Error_codes.Transport.Error;
      message = "The reply does not read as " ^ what ^ ".";
      status = None;
      cause = None;
    }

let of_http (failure : Http_wire.failure) =
  {
    Request_failure.code = `Transport failure.code;
    message = failure.message;
    status = failure.status;
    cause = failure.cause;
  }
