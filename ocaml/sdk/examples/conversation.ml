open Xynolog

let ( let* ) = Result.bind

(* Keeps a question and a model's answer to it as the first two turns of a
   conversation, and what the model was given to answer it. [using] is what
   writes the answer. *)
let converse client conversation run ~asked ~answered ~question ~answer ~using =
  (* A conversation begins with its first turn. *)
  let* _ =
    Upload.await
      (Client.Yield.message client conversation asked
         {
           name = "Where does it begin?";
           file = question;
           format = "text/markdown";
           prior_turn_id = None;
           run_id = None;
           instrument = None;
         }
         ~on_progress:ignore)
  in

  (* What a model is given is recorded before the model is asked. *)
  let* given =
    Upload.await
      (Client.Yield.given_text client
         {
           made_as = Instructions;
           file = Byte_source.byte_source_of "Answer in one sentence.";
         }
         ~on_progress:ignore)
  in
  let* () =
    Client.Conversation.start_run client
      ~instrument:[ Records.Instrument.of_model using ]
      conversation run ~answers_turn_id:asked ~shown_from_turn_id:asked
      [ given.resource_id ]
  in

  (* Its answer is a turn after the question, and ends the run. *)
  Upload.await
    (Client.Yield.message client conversation answered
       {
         name = "In the hills";
         file = answer;
         format = "text/markdown";
         prior_turn_id = Some asked;
         run_id = Some run;
         instrument = Some [ using ];
       }
       ~on_progress:ignore)
