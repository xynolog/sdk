(* Every generation group, by the name make generate and make check-generated
   run it under. A group writes its files from Protocol's model ([Protocol]),
   and refuses a spec that breaks a rule its files rely on. [root] is the
   sdk's checkout, for a group that reads or holds its files to what is
   there. *)

type group = {
  name : string;
  files :
    root:string -> Protocol.t -> (Output.file list, Decode.error list) result;
}

(* The groups that write the SDKs' code, which the contracts group counts. *)
let writers =
  [
    { name = "bus"; files = Bus.files };
    { name = "required"; files = Required.files };
    { name = "fault-words"; files = Fault_words.files };
    { name = "unicode-case"; files = Unicode_case.files };
    { name = "encodings"; files = Encodings.files };
    { name = "error-codes"; files = Error_codes.files };
    { name = "timing"; files = Timing.files };
    { name = "option-defaults"; files = Option_defaults.files };
    { name = "cache-refresh"; files = Cache_refresh.files };
    { name = "identifiers"; files = Identifiers.files };
    { name = "oauth-clients"; files = Oauth_clients.files };
    { name = "telemetry"; files = Telemetry.files };
    { name = "service-environment"; files = Service_environment.files };
    { name = "sign-in"; files = Sign_in.files };
    { name = "discovery-url-path"; files = Discovery_url_path.files };
    { name = "client-assertion"; files = Client_assertion.files };
    { name = "client-tables"; files = Client_tables.files };
    { name = "media-types"; files = Media_types.files };
    { name = "stored"; files = Stored.files };
    { name = "locales"; files = Locales.files };
    { name = "job-storage"; files = Job_storage.files };
    { name = "limits"; files = Limits.files };
    { name = "worker-channels"; files = Worker_channels.files };
    { name = "held-job"; files = Held_job.files };
    { name = "connection-states"; files = Connection_states.files };
    { name = "surface"; files = Surface.Calls.files };
    { name = "testing"; files = Testing.files };
    { name = "gateway-http"; files = Gateway_http.files };
    { name = "ocaml-sdk"; files = Ocaml_sdk.files };
    { name = "rust-types"; files = Rust_types.files };
    { name = "go-types"; files = Go_types.files };
    { name = "typescript-types"; files = Typescript_types.files };
    { name = "python-types"; files = Python_types.files };
    { name = "swift-sdk"; files = Swift_sdk.files };
    { name = "haskell-sdk"; files = Haskell_sdk.files };
    { name = "kotlin-sdk"; files = Kotlin_sdk.files };
    { name = "csharp-sdk"; files = Csharp_sdk.files };
    { name = "loaders"; files = Loaders.files };
    { name = "service-texts"; files = Service_texts.files };
    { name = "schema-texts"; files = Schema_texts.files };
    { name = "mcp-tools"; files = Mcp.files };
  ]

let all =
  writers
  @ [
      {
        name = "contracts";
        files = Contracts.files (List.map (fun g -> g.files) writers);
      };
    ]
