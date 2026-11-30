type t =
  | Bus of Error_codes.Bus_request.t
  | Transport of Error_codes.Transport.t

let code = function
  | Bus code -> Error_codes.Bus_request.code code
  | Transport code -> Error_codes.Transport.code code
