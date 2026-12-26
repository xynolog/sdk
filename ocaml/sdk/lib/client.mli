include module type of struct
  include Client_core
end

module Frame : Namespace_types.Frame
module Browse : Namespace_types.Browse
module Mark : Namespace_types.Mark
module Bind : Namespace_types.Bind
module Gather : Namespace_types.Gather
module Match : Namespace_types.Match
module Yield : Namespace_types.Yield
module Beckon : Namespace_types.Beckon
module Job : Namespace_types.Job
module Conversation : Namespace_types.Conversation
module Auth : Namespace_types.Auth
module System : Namespace_types.System

val wire : t -> Bus.t
