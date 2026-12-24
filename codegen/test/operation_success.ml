open Xynolog_codegen

(* An operation that [statuses] answer. *)
let answered statuses : Openapi.operation =
  let response status : Openapi.response =
    { description = status; headers = None; content = None }
  in
  {
    operation_id = "read";
    summary = "Read";
    description = "Reads.";
    tags = None;
    security = [];
    parameters = None;
    request_body = None;
    responses =
      List.map
        (fun status -> (status, Openapi.Inline (response status)))
        statuses;
    limits = None;
  }

let success name statuses expected =
  Alcotest.test_case name `Quick (fun () ->
      Alcotest.(check (option string))
        "its success" expected
        (Option.map fst (Operation_success.of_operation (answered statuses))))

let () =
  Alcotest.run "operation_success"
    [
      ( "an operation's success",
        [
          success "is its one 2xx" [ "202"; "400"; "401" ] (Some "202");
          success "is its 200 where a 206 answers a part of it"
            [ "200"; "206"; "404"; "416" ]
            (Some "200");
          success "is none where two answer" [ "200"; "202"; "400" ] None;
          success "is none where no 2xx answers" [ "400"; "404" ] None;
          success "is none where a 206 alone does" [ "206"; "416" ] None;
        ] );
    ]
