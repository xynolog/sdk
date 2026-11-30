type t = {
  code : Error_codes.Request_failure_code.t;
  message : string;
  status : int option;
  cause : exn option;
}
