let fault_of = function
  | Models.Invalid_json _ -> { Fault.member = ""; reason = Malformed }
  | Invalid_payload fault -> fault

include Fault_said
