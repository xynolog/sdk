(* An operation's parameters: those it states, and those it takes by
   reference to the gateway's components/parameters, which the reader has
   already resolved. *)
let of_operation (spec : Spec.t) (operation : Openapi.operation) =
  List.map
    (function
      | Openapi.Inline parameter -> parameter
      | Ref reference ->
          List.assoc
            (fst (Decode.resolve spec.Spec.ids reference))
            spec.parameters)
    (Option.value operation.parameters ~default:[])
