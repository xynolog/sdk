(* Generated from protocol/specs/src/mcp/tools.json and the components it names; do not edit.
   Regenerate: make generate (codegen/lib/mcp/ocaml.ml) *)

type tool = {
  name : string; [@ocaml.doc "Its name, which tools/call names it by."]
  title : string; [@ocaml.doc "Its title, and its annotations' title."]
  description : string; [@ocaml.doc "What it does, for a model."]
  calls : string list;
      [@ocaml.doc
        "The methods of the client surface it calls, each as \
         <namespace>.<method>. A tool that calls one takes kb, the knowledge \
         base the call is for."]
  read_only : bool; [@ocaml.doc "Whether it changes nothing: its readOnlyHint."]
  destructive : bool;
      [@ocaml.doc
        "Whether it may destroy what it changes: its destructiveHint."]
  input : string;
      [@ocaml.doc "Its input schema, JSON whose references name its own $defs."]
  output : string option;
      [@ocaml.doc
        "Its output schema, JSON whose references name its own $defs; none \
         where it answers in text alone."]
}
[@@ocaml.doc "A tool xynolog mcp serves, as tools/list gives it."]

let tools : tool list =
  [
    {
      name = "knowledge_bases";
      title = "Knowledge bases";
      description =
        "The knowledge bases this machine has a sign-in for, each with the key \
         every other tool takes as `kb`. Each says who is signed in when their \
         token named an address, whether that sign-in renews itself, and, for \
         a codespace's, whether its forward to this machine is up.";
      calls = [];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{},\"additionalProperties\":false}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"knowledgeBases\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
           key a tool's `kb` names it by: `local:<did-key>` (the knowledge \
           base's did:web domain, `local:example.org-my-kb` for \
           `did:web:example.org:my-kb`), or \
           `codespace:<owner>/<name>`.\",\"type\":\"string\"},\"did\":{\"description\":\"The \
           knowledge base's did:web, when the launcher recorded \
           it.\",\"type\":\"string\"},\"root\":{\"description\":\"A local \
           knowledge base's \
           directory.\",\"type\":\"string\"},\"repo\":{\"description\":\"A \
           codespace knowledge base's \
           repository.\",\"type\":\"string\"},\"signedInAs\":{\"description\":\"Whom \
           `xynolog login` signed in: the address their token named. Absent \
           when it named \
           none.\",\"type\":\"string\"},\"renews\":{\"description\":\"Whether \
           the sign-in renews itself. One that does not ends when its access \
           token \
           does.\",\"type\":\"boolean\"},\"forwardUp\":{\"description\":\"A \
           codespace knowledge base's: whether its forward to this machine is \
           up. When it is down, `xynolog status --repo <repo>` re-establishes \
           it.\",\"type\":\"boolean\"}},\"required\":[\"kb\",\"renews\"],\"additionalProperties\":false}}},\"required\":[\"knowledgeBases\"],\"additionalProperties\":false}";
    };
    {
      name = "match_resources";
      title = "Search resources";
      description =
        "Resources whose text or meaning matches a search, best first, a page \
         at a time: `limit` resources from `offset` on. The answer's `total` \
         says how many match.";
      calls = [ "match.resources" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"search\":{\"description\":\"The text to \
         search \
         for.\",\"type\":\"string\"},\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"limit\":{\"description\":\"The \
         most resources a page \
         has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":200},\"offset\":{\"description\":\"How \
         many of the resources the search finds are passed over before the \
         page \
         begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"search\"],\"additionalProperties\":false}";
      output =
        Some
          "{\"description\":\"One page of the resources a text search found, \
           and which kind of answer it \
           is.\",\"type\":\"object\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceDescriptor\"}},\"total\":{\"description\":\"How \
           many resources the search found in all, and not only on this \
           page.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
           many of the resources the search found were passed over before this \
           page, as the request \
           stated.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
           limit the search was made \
           with.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"matchKind\":{\"description\":\"What \
           kind of answer this is: 'lexical' \226\128\148 the resources \
           matched the query text; 'semantic' \226\128\148 no lexical match \
           existed, and these resources discuss the query per the vector \
           index. Required so every producer labels its answer; a UI can \
           render semantic results as a different kind of page ('no title \
           matches, but these documents discuss \
           it').\",\"type\":\"string\",\"enum\":[\"lexical\",\"semantic\"]}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\",\"matchKind\"],\"$defs\":{\"Agent\":{\"description\":\"Who \
           did something, or asked for it: a Web Annotation / W3C PROV Agent, \
           identified by its DID and nothing else. Discriminated by @type: \
           Person or Software (named member schemas: AgentPerson, \
           AgentSoftware). The two are peers, and are described alike. What an \
           agent used is no part of who it is: an act says that in its \
           `instrument`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AgentPerson\"},{\"$ref\":\"#/$defs/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/$defs/AgentPerson\",\"Software\":\"#/$defs/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
           human participant, the Person branch of Agent: who they are, and \
           nothing \
           else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
           identifier (e.g. \
           did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
           name. ABSENT until resolved: a Person is identified by `@id` and \
           nothing else, and what they are called is recorded once per change, \
           in a log of their own, and filled in when a record is read. An \
           artifact therefore never freezes a name, which is what lets a \
           correction reach every artifact its subject ever wrote. Absent also \
           means genuinely unknown \226\128\148 a DID this knowledge base has \
           no profile \
           for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
           software peer, the Software branch of Agent: an agent, which is an \
           account as a person is. It is who it is, and nothing else: the \
           model it ran, and how that was set, are its act's `instrument`. Its \
           `name` is no part of what the knowledge base writes: what its \
           issuer calls it is its profile, and readers fill it in, as they do \
           a \
           person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
           agent's DID: did:web:<domain>:agents:<subject>, its account at the \
           knowledge base's \
           issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
           the agent is called. ABSENT until resolved: filled in from its \
           profile when a record is read, as a Person's name is. Absent also \
           where its issuer has given it no name. Not \
           parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Instrument\":{\"description\":\"One \
           thing an act was done with: a model, a text extractor, an \
           application, a pen. It is what the one who acted says, recorded as \
           theirs and not checked. Who acted is never said here: that is the \
           event's `userId`, which the gateway \
           verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
           the thing is called. A model's is the identifier its provider gives \
           it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"provider\":{\"description\":\"Who \
           serves the thing, where somebody does (e.g. ollama, anthropic). At \
           most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"version\":{\"description\":\"Which \
           version of the thing it was. At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"settings\":{\"description\":\"How \
           the thing was set (e.g. temperature, maxTokens): at most 64 \
           settings, by names of the writer's choosing of at most 64 code \
           points, each a number, true or false, or a text of at most 256 code \
           points. A name a credential goes by is refused; a credential under \
           any other name is recorded as any setting \
           is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"propertyNames\":{\"type\":\"string\",\"maxLength\":64},\"minProperties\":1,\"maxProperties\":64,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"MadeAs\":{\"description\":\"What \
           a resource was made as, when it was made for a conversation: a \
           `message` of one, or a text a model was given, its `instructions` \
           or its `tool-definitions`. It is the Archivist's word, written when \
           the resource is made, and names no conversation: which one points \
           to the resource is in the conversation's own \
           log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"OneOrMoreAgents\":{\"description\":\"One \
           Agent, or a non-empty list of them: the parties PROV-O and the Web \
           Annotation model let a resource or an annotation name in one place, \
           as one agent or \
           several.\",\"oneOf\":[{\"$ref\":\"#/$defs/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
           string, or a non-empty list of them: a JSON-LD term that may take \
           one value or \
           several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
           URI, or a non-empty list of them: a JSON-LD term that may name one \
           resource or \
           several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
           the address a resource came from was learned, in the word of \
           whoever yielded the resource. 'given': the application the content \
           was in handed the address over with it. 'read': the address was \
           looked for, as in the page a browser had in front, so it may be the \
           wrong one. 'stated': a person typed the address, or corrected it. \
           Never defaulted: an address whose learning is not known is not \
           recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"Representation\":{\"description\":\"A \
           specific, byte-addressable rendition of a resource \
           (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
           ID for this \
           representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s), \
           e.g., \
           schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
           type (e.g., text/markdown, \
           image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
           URI identifying where this rendition's bytes live. Only file:// is \
           supported (e.g. file://docs/overview.md). The single home of the \
           storage location: maintained across moves (yield:moved relocates \
           it), absent when the rendition has no stored \
           bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
           of the payload in \
           bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
           SHA-256 of the bytes, as the Archivist computes it: 64 lower-case \
           hexadecimal digits with nothing before them. Whatever compares the \
           checksums of two representations compares this \
           text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
           encoding if \
           applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF \
           BCP 47 language tag (e.g., en, \
           es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
           (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           the bytes conform to (e.g., a JSON profile or SVG \
           profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
           this rendition is for. `display`: what a reader shows and \
           annotations attach to, the resource's content; a resource has one. \
           `source`: what the display was made from, in the form it is edited \
           in (a drawing beside its picture, Markdown beside its PDF). \
           `thumbnail`, `preview`, `optimized`: the display made smaller or \
           quicker to show. `anchored-text`: the content's words and where \
           each is. `other`: none of these. Where a rendition came from is not \
           said \
           here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
           checksum of the content an anchored text was read from, as its \
           upload states. A resource shows the text of its display's present \
           bytes alone. An event that adds one may be of a text read from \
           content the resource had before: where this is not the display's \
           `checksum`, the text is not what the display says. No other \
           rendition has \
           it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           added this rendition to the resource: the verified sender of the \
           upload, a person or software alike. Never accepted from an \
           uploader. The display has none: the resource's `generator` made it. \
           A rendition read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What this rendition \
           was made with, each thing by its name, as the upload or command \
           that gave its bytes states: their own word, which nothing checks. \
           New bytes for a resource's display are a new rendition, so the \
           display carries what they were made with, or nothing where nothing \
           was stated. A rendition read from the graph, as a search's may be, \
           does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"mediaType\",\"checksum\"],\"additionalProperties\":true},\"ResourceDescriptor\":{\"description\":\"Metadata \
           about a resource (1:1 with its URI). JSON-LD subject is @id. Link \
           to concrete bytes via \
           representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
           context; URI, object, or array of \
           these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           described.\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s) \
           of the resource (IRIs/CURIEs via \
           @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
           identifiers (e.g., DOI, \
           URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Topics \
           (IRIs or \
           strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
           references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
           PROV: the resource, or resources, this one was derived from, each \
           by its \
           id\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"W3C \
           PROV \226\128\148 every party responsible for this resource, \
           derived by the knowledge base at creation from verified identities: \
           `[requester, generator]` for a resource a job made, collapsed to \
           the one agent when the requester made it. Never accepted from an \
           emitter.\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           made this resource (W3C Web Annotation model): the verified emitter \
           of the write that created it, a person or software alike. Never \
           accepted from an emitter. What the maker used is `instrument`. A \
           descriptor read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What the resource \
           was made with, each thing by its name, as the upload or command \
           that made it states: its maker's own word, which nothing checks. It \
           says how the resource came to be, so new content leaves it as it \
           is; what the new content was made with is on the resource's \
           display. A clone's is its own, and never its source's. A descriptor \
           read from the record carries it when one was stated. One read from \
           the graph, as a search's may be, does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           URI this resource description conforms \
           to.\"},\"availableFormats\":{\"description\":\"Convenience set \
           summarizing media types across \
           representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
           or referenced byte-level renditions of this resource, each with its \
           `rel`. The one whose `rel` is `display` is the resource's \
           content.\",\"oneOf\":[{\"$ref\":\"#/$defs/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
           Whether this resource is \
           archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
           Entity types for this \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
           Whether this resource is a \
           draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/$defs/MadeAs\",\"description\":\"What \
           the resource was made as, when it was made for a conversation, as \
           its `yield:created` records it. Absent for any other: a clone of a \
           message is a document of its own, and a document a turn points to \
           stays \
           one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Application-specific: \
           ID of annotation that triggered \
           generation\"},\"sourceResourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Application-specific: \
           ID of source resource for \
           clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/$defs/ResourceOrigin\",\"description\":\"The \
           address this resource came from and how it was learned, as its \
           `yield:created` records them. It says how the resource came to be, \
           so new content leaves it as it is. A descriptor read from the \
           record carries it when one was stated. One read from the graph, as \
           a search's may be, does not carry it. A clone has none of its own; \
           its source, `sourceResourceId`, \
           may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceOrigin\":{\"description\":\"The \
           address a resource came from, and how that address was learned. A \
           whole page and a passage of it have the same one: nothing here says \
           which the resource is. It is the word of whoever yielded the \
           resource: the knowledge base records it and does not check \
           it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
           the content was: any absolute URI, a web page's (`https:`) or a \
           mail message's (`message:`) among them. A reader makes a link of it \
           only when it knows the scheme to be safe to \
           open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/$defs/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false}}}";
    };
    {
      name = "browse_resources";
      title = "List resources";
      description =
        "The knowledge base's resources, newest first, a page at a time: \
         `limit` resources from `offset` on. The answer's `total` says how \
         many there are.";
      calls = [ "browse.resources" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"archived\":{\"type\":\"boolean\"},\"entityType\":{\"type\":\"string\"},\"limit\":{\"description\":\"The \
         most resources a page \
         has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
         many of the resources the filters admit are passed over before the \
         page \
         begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991}},\"additionalProperties\":false}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"resources\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceDescriptor\"}},\"total\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"resources\",\"total\",\"offset\",\"limit\"],\"$defs\":{\"Agent\":{\"description\":\"Who \
           did something, or asked for it: a Web Annotation / W3C PROV Agent, \
           identified by its DID and nothing else. Discriminated by @type: \
           Person or Software (named member schemas: AgentPerson, \
           AgentSoftware). The two are peers, and are described alike. What an \
           agent used is no part of who it is: an act says that in its \
           `instrument`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AgentPerson\"},{\"$ref\":\"#/$defs/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/$defs/AgentPerson\",\"Software\":\"#/$defs/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
           human participant, the Person branch of Agent: who they are, and \
           nothing \
           else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
           identifier (e.g. \
           did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
           name. ABSENT until resolved: a Person is identified by `@id` and \
           nothing else, and what they are called is recorded once per change, \
           in a log of their own, and filled in when a record is read. An \
           artifact therefore never freezes a name, which is what lets a \
           correction reach every artifact its subject ever wrote. Absent also \
           means genuinely unknown \226\128\148 a DID this knowledge base has \
           no profile \
           for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
           software peer, the Software branch of Agent: an agent, which is an \
           account as a person is. It is who it is, and nothing else: the \
           model it ran, and how that was set, are its act's `instrument`. Its \
           `name` is no part of what the knowledge base writes: what its \
           issuer calls it is its profile, and readers fill it in, as they do \
           a \
           person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
           agent's DID: did:web:<domain>:agents:<subject>, its account at the \
           knowledge base's \
           issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
           the agent is called. ABSENT until resolved: filled in from its \
           profile when a record is read, as a Person's name is. Absent also \
           where its issuer has given it no name. Not \
           parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Instrument\":{\"description\":\"One \
           thing an act was done with: a model, a text extractor, an \
           application, a pen. It is what the one who acted says, recorded as \
           theirs and not checked. Who acted is never said here: that is the \
           event's `userId`, which the gateway \
           verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
           the thing is called. A model's is the identifier its provider gives \
           it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"provider\":{\"description\":\"Who \
           serves the thing, where somebody does (e.g. ollama, anthropic). At \
           most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"version\":{\"description\":\"Which \
           version of the thing it was. At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"settings\":{\"description\":\"How \
           the thing was set (e.g. temperature, maxTokens): at most 64 \
           settings, by names of the writer's choosing of at most 64 code \
           points, each a number, true or false, or a text of at most 256 code \
           points. A name a credential goes by is refused; a credential under \
           any other name is recorded as any setting \
           is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"propertyNames\":{\"type\":\"string\",\"maxLength\":64},\"minProperties\":1,\"maxProperties\":64,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"MadeAs\":{\"description\":\"What \
           a resource was made as, when it was made for a conversation: a \
           `message` of one, or a text a model was given, its `instructions` \
           or its `tool-definitions`. It is the Archivist's word, written when \
           the resource is made, and names no conversation: which one points \
           to the resource is in the conversation's own \
           log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"OneOrMoreAgents\":{\"description\":\"One \
           Agent, or a non-empty list of them: the parties PROV-O and the Web \
           Annotation model let a resource or an annotation name in one place, \
           as one agent or \
           several.\",\"oneOf\":[{\"$ref\":\"#/$defs/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
           string, or a non-empty list of them: a JSON-LD term that may take \
           one value or \
           several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
           URI, or a non-empty list of them: a JSON-LD term that may name one \
           resource or \
           several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
           the address a resource came from was learned, in the word of \
           whoever yielded the resource. 'given': the application the content \
           was in handed the address over with it. 'read': the address was \
           looked for, as in the page a browser had in front, so it may be the \
           wrong one. 'stated': a person typed the address, or corrected it. \
           Never defaulted: an address whose learning is not known is not \
           recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"Representation\":{\"description\":\"A \
           specific, byte-addressable rendition of a resource \
           (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
           ID for this \
           representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s), \
           e.g., \
           schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
           type (e.g., text/markdown, \
           image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
           URI identifying where this rendition's bytes live. Only file:// is \
           supported (e.g. file://docs/overview.md). The single home of the \
           storage location: maintained across moves (yield:moved relocates \
           it), absent when the rendition has no stored \
           bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
           of the payload in \
           bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
           SHA-256 of the bytes, as the Archivist computes it: 64 lower-case \
           hexadecimal digits with nothing before them. Whatever compares the \
           checksums of two representations compares this \
           text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
           encoding if \
           applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF \
           BCP 47 language tag (e.g., en, \
           es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
           (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           the bytes conform to (e.g., a JSON profile or SVG \
           profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
           this rendition is for. `display`: what a reader shows and \
           annotations attach to, the resource's content; a resource has one. \
           `source`: what the display was made from, in the form it is edited \
           in (a drawing beside its picture, Markdown beside its PDF). \
           `thumbnail`, `preview`, `optimized`: the display made smaller or \
           quicker to show. `anchored-text`: the content's words and where \
           each is. `other`: none of these. Where a rendition came from is not \
           said \
           here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
           checksum of the content an anchored text was read from, as its \
           upload states. A resource shows the text of its display's present \
           bytes alone. An event that adds one may be of a text read from \
           content the resource had before: where this is not the display's \
           `checksum`, the text is not what the display says. No other \
           rendition has \
           it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           added this rendition to the resource: the verified sender of the \
           upload, a person or software alike. Never accepted from an \
           uploader. The display has none: the resource's `generator` made it. \
           A rendition read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What this rendition \
           was made with, each thing by its name, as the upload or command \
           that gave its bytes states: their own word, which nothing checks. \
           New bytes for a resource's display are a new rendition, so the \
           display carries what they were made with, or nothing where nothing \
           was stated. A rendition read from the graph, as a search's may be, \
           does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"mediaType\",\"checksum\"],\"additionalProperties\":true},\"ResourceDescriptor\":{\"description\":\"Metadata \
           about a resource (1:1 with its URI). JSON-LD subject is @id. Link \
           to concrete bytes via \
           representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
           context; URI, object, or array of \
           these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           described.\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s) \
           of the resource (IRIs/CURIEs via \
           @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
           identifiers (e.g., DOI, \
           URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Topics \
           (IRIs or \
           strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
           references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
           PROV: the resource, or resources, this one was derived from, each \
           by its \
           id\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"W3C \
           PROV \226\128\148 every party responsible for this resource, \
           derived by the knowledge base at creation from verified identities: \
           `[requester, generator]` for a resource a job made, collapsed to \
           the one agent when the requester made it. Never accepted from an \
           emitter.\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           made this resource (W3C Web Annotation model): the verified emitter \
           of the write that created it, a person or software alike. Never \
           accepted from an emitter. What the maker used is `instrument`. A \
           descriptor read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What the resource \
           was made with, each thing by its name, as the upload or command \
           that made it states: its maker's own word, which nothing checks. It \
           says how the resource came to be, so new content leaves it as it \
           is; what the new content was made with is on the resource's \
           display. A clone's is its own, and never its source's. A descriptor \
           read from the record carries it when one was stated. One read from \
           the graph, as a search's may be, does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           URI this resource description conforms \
           to.\"},\"availableFormats\":{\"description\":\"Convenience set \
           summarizing media types across \
           representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
           or referenced byte-level renditions of this resource, each with its \
           `rel`. The one whose `rel` is `display` is the resource's \
           content.\",\"oneOf\":[{\"$ref\":\"#/$defs/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
           Whether this resource is \
           archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
           Entity types for this \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
           Whether this resource is a \
           draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/$defs/MadeAs\",\"description\":\"What \
           the resource was made as, when it was made for a conversation, as \
           its `yield:created` records it. Absent for any other: a clone of a \
           message is a document of its own, and a document a turn points to \
           stays \
           one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Application-specific: \
           ID of annotation that triggered \
           generation\"},\"sourceResourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Application-specific: \
           ID of source resource for \
           clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/$defs/ResourceOrigin\",\"description\":\"The \
           address this resource came from and how it was learned, as its \
           `yield:created` records them. It says how the resource came to be, \
           so new content leaves it as it is. A descriptor read from the \
           record carries it when one was stated. One read from the graph, as \
           a search's may be, does not carry it. A clone has none of its own; \
           its source, `sourceResourceId`, \
           may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceOrigin\":{\"description\":\"The \
           address a resource came from, and how that address was learned. A \
           whole page and a passage of it have the same one: nothing here says \
           which the resource is. It is the word of whoever yielded the \
           resource: the knowledge base records it and does not check \
           it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
           the content was: any absolute URI, a web page's (`https:`) or a \
           mail message's (`message:`) among them. A reader makes a link of it \
           only when it knows the scheme to be safe to \
           open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/$defs/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false}}}";
    };
    {
      name = "browse_resource";
      title = "Read a resource";
      description =
        "A resource's descriptor, and its text when `withText` asks for it.";
      calls = [ "browse.resource"; "browse.resourceContent" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"},\"withText\":{\"description\":\"Also \
         give the resource's \
         text.\",\"type\":\"boolean\"}},\"required\":[\"resourceId\"],\"additionalProperties\":false,\"$defs\":{\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/$defs/ResourceDescriptor\"},\"text\":{\"description\":\"The \
           resource's text, when `withText` asked for \
           it.\",\"type\":\"string\"}},\"required\":[\"resource\"],\"additionalProperties\":false,\"$defs\":{\"Agent\":{\"description\":\"Who \
           did something, or asked for it: a Web Annotation / W3C PROV Agent, \
           identified by its DID and nothing else. Discriminated by @type: \
           Person or Software (named member schemas: AgentPerson, \
           AgentSoftware). The two are peers, and are described alike. What an \
           agent used is no part of who it is: an act says that in its \
           `instrument`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AgentPerson\"},{\"$ref\":\"#/$defs/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/$defs/AgentPerson\",\"Software\":\"#/$defs/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
           human participant, the Person branch of Agent: who they are, and \
           nothing \
           else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
           identifier (e.g. \
           did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
           name. ABSENT until resolved: a Person is identified by `@id` and \
           nothing else, and what they are called is recorded once per change, \
           in a log of their own, and filled in when a record is read. An \
           artifact therefore never freezes a name, which is what lets a \
           correction reach every artifact its subject ever wrote. Absent also \
           means genuinely unknown \226\128\148 a DID this knowledge base has \
           no profile \
           for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
           software peer, the Software branch of Agent: an agent, which is an \
           account as a person is. It is who it is, and nothing else: the \
           model it ran, and how that was set, are its act's `instrument`. Its \
           `name` is no part of what the knowledge base writes: what its \
           issuer calls it is its profile, and readers fill it in, as they do \
           a \
           person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
           agent's DID: did:web:<domain>:agents:<subject>, its account at the \
           knowledge base's \
           issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
           the agent is called. ABSENT until resolved: filled in from its \
           profile when a record is read, as a Person's name is. Absent also \
           where its issuer has given it no name. Not \
           parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Instrument\":{\"description\":\"One \
           thing an act was done with: a model, a text extractor, an \
           application, a pen. It is what the one who acted says, recorded as \
           theirs and not checked. Who acted is never said here: that is the \
           event's `userId`, which the gateway \
           verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
           the thing is called. A model's is the identifier its provider gives \
           it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"provider\":{\"description\":\"Who \
           serves the thing, where somebody does (e.g. ollama, anthropic). At \
           most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"version\":{\"description\":\"Which \
           version of the thing it was. At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"settings\":{\"description\":\"How \
           the thing was set (e.g. temperature, maxTokens): at most 64 \
           settings, by names of the writer's choosing of at most 64 code \
           points, each a number, true or false, or a text of at most 256 code \
           points. A name a credential goes by is refused; a credential under \
           any other name is recorded as any setting \
           is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"propertyNames\":{\"type\":\"string\",\"maxLength\":64},\"minProperties\":1,\"maxProperties\":64,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"MadeAs\":{\"description\":\"What \
           a resource was made as, when it was made for a conversation: a \
           `message` of one, or a text a model was given, its `instructions` \
           or its `tool-definitions`. It is the Archivist's word, written when \
           the resource is made, and names no conversation: which one points \
           to the resource is in the conversation's own \
           log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"OneOrMoreAgents\":{\"description\":\"One \
           Agent, or a non-empty list of them: the parties PROV-O and the Web \
           Annotation model let a resource or an annotation name in one place, \
           as one agent or \
           several.\",\"oneOf\":[{\"$ref\":\"#/$defs/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
           string, or a non-empty list of them: a JSON-LD term that may take \
           one value or \
           several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
           URI, or a non-empty list of them: a JSON-LD term that may name one \
           resource or \
           several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
           the address a resource came from was learned, in the word of \
           whoever yielded the resource. 'given': the application the content \
           was in handed the address over with it. 'read': the address was \
           looked for, as in the page a browser had in front, so it may be the \
           wrong one. 'stated': a person typed the address, or corrected it. \
           Never defaulted: an address whose learning is not known is not \
           recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"Representation\":{\"description\":\"A \
           specific, byte-addressable rendition of a resource \
           (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
           ID for this \
           representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s), \
           e.g., \
           schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
           type (e.g., text/markdown, \
           image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
           URI identifying where this rendition's bytes live. Only file:// is \
           supported (e.g. file://docs/overview.md). The single home of the \
           storage location: maintained across moves (yield:moved relocates \
           it), absent when the rendition has no stored \
           bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
           of the payload in \
           bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
           SHA-256 of the bytes, as the Archivist computes it: 64 lower-case \
           hexadecimal digits with nothing before them. Whatever compares the \
           checksums of two representations compares this \
           text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
           encoding if \
           applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF \
           BCP 47 language tag (e.g., en, \
           es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
           (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           the bytes conform to (e.g., a JSON profile or SVG \
           profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
           this rendition is for. `display`: what a reader shows and \
           annotations attach to, the resource's content; a resource has one. \
           `source`: what the display was made from, in the form it is edited \
           in (a drawing beside its picture, Markdown beside its PDF). \
           `thumbnail`, `preview`, `optimized`: the display made smaller or \
           quicker to show. `anchored-text`: the content's words and where \
           each is. `other`: none of these. Where a rendition came from is not \
           said \
           here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
           checksum of the content an anchored text was read from, as its \
           upload states. A resource shows the text of its display's present \
           bytes alone. An event that adds one may be of a text read from \
           content the resource had before: where this is not the display's \
           `checksum`, the text is not what the display says. No other \
           rendition has \
           it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           added this rendition to the resource: the verified sender of the \
           upload, a person or software alike. Never accepted from an \
           uploader. The display has none: the resource's `generator` made it. \
           A rendition read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What this rendition \
           was made with, each thing by its name, as the upload or command \
           that gave its bytes states: their own word, which nothing checks. \
           New bytes for a resource's display are a new rendition, so the \
           display carries what they were made with, or nothing where nothing \
           was stated. A rendition read from the graph, as a search's may be, \
           does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"mediaType\",\"checksum\"],\"additionalProperties\":true},\"ResourceDescriptor\":{\"description\":\"Metadata \
           about a resource (1:1 with its URI). JSON-LD subject is @id. Link \
           to concrete bytes via \
           representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
           context; URI, object, or array of \
           these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           described.\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s) \
           of the resource (IRIs/CURIEs via \
           @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
           identifiers (e.g., DOI, \
           URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Topics \
           (IRIs or \
           strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
           references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
           PROV: the resource, or resources, this one was derived from, each \
           by its \
           id\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"W3C \
           PROV \226\128\148 every party responsible for this resource, \
           derived by the knowledge base at creation from verified identities: \
           `[requester, generator]` for a resource a job made, collapsed to \
           the one agent when the requester made it. Never accepted from an \
           emitter.\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           made this resource (W3C Web Annotation model): the verified emitter \
           of the write that created it, a person or software alike. Never \
           accepted from an emitter. What the maker used is `instrument`. A \
           descriptor read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What the resource \
           was made with, each thing by its name, as the upload or command \
           that made it states: its maker's own word, which nothing checks. It \
           says how the resource came to be, so new content leaves it as it \
           is; what the new content was made with is on the resource's \
           display. A clone's is its own, and never its source's. A descriptor \
           read from the record carries it when one was stated. One read from \
           the graph, as a search's may be, does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           URI this resource description conforms \
           to.\"},\"availableFormats\":{\"description\":\"Convenience set \
           summarizing media types across \
           representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
           or referenced byte-level renditions of this resource, each with its \
           `rel`. The one whose `rel` is `display` is the resource's \
           content.\",\"oneOf\":[{\"$ref\":\"#/$defs/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
           Whether this resource is \
           archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
           Entity types for this \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
           Whether this resource is a \
           draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/$defs/MadeAs\",\"description\":\"What \
           the resource was made as, when it was made for a conversation, as \
           its `yield:created` records it. Absent for any other: a clone of a \
           message is a document of its own, and a document a turn points to \
           stays \
           one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Application-specific: \
           ID of annotation that triggered \
           generation\"},\"sourceResourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Application-specific: \
           ID of source resource for \
           clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/$defs/ResourceOrigin\",\"description\":\"The \
           address this resource came from and how it was learned, as its \
           `yield:created` records them. It says how the resource came to be, \
           so new content leaves it as it is. A descriptor read from the \
           record carries it when one was stated. One read from the graph, as \
           a search's may be, does not carry it. A clone has none of its own; \
           its source, `sourceResourceId`, \
           may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceOrigin\":{\"description\":\"The \
           address a resource came from, and how that address was learned. A \
           whole page and a passage of it have the same one: nothing here says \
           which the resource is. It is the word of whoever yielded the \
           resource: the knowledge base records it and does not check \
           it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
           the content was: any absolute URI, a web page's (`https:`) or a \
           mail message's (`message:`) among them. A reader makes a link of it \
           only when it knows the scheme to be safe to \
           open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/$defs/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false}}}";
    };
    {
      name = "browse_annotations";
      title = "List a resource's annotations";
      description = "Every annotation on a resource, each in full.";
      calls = [ "browse.annotations" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"}},\"required\":[\"resourceId\"],\"additionalProperties\":false,\"$defs\":{\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"annotations\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Annotation\"}}},\"required\":[\"annotations\"],\"additionalProperties\":false,\"$defs\":{\"Agent\":{\"description\":\"Who \
           did something, or asked for it: a Web Annotation / W3C PROV Agent, \
           identified by its DID and nothing else. Discriminated by @type: \
           Person or Software (named member schemas: AgentPerson, \
           AgentSoftware). The two are peers, and are described alike. What an \
           agent used is no part of who it is: an act says that in its \
           `instrument`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AgentPerson\"},{\"$ref\":\"#/$defs/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/$defs/AgentPerson\",\"Software\":\"#/$defs/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
           human participant, the Person branch of Agent: who they are, and \
           nothing \
           else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
           identifier (e.g. \
           did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
           name. ABSENT until resolved: a Person is identified by `@id` and \
           nothing else, and what they are called is recorded once per change, \
           in a log of their own, and filled in when a record is read. An \
           artifact therefore never freezes a name, which is what lets a \
           correction reach every artifact its subject ever wrote. Absent also \
           means genuinely unknown \226\128\148 a DID this knowledge base has \
           no profile \
           for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
           software peer, the Software branch of Agent: an agent, which is an \
           account as a person is. It is who it is, and nothing else: the \
           model it ran, and how that was set, are its act's `instrument`. Its \
           `name` is no part of what the knowledge base writes: what its \
           issuer calls it is its profile, and readers fill it in, as they do \
           a \
           person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
           agent's DID: did:web:<domain>:agents:<subject>, its account at the \
           knowledge base's \
           issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
           the agent is called. ABSENT until resolved: filled in from its \
           profile when a record is read, as a Person's name is. Absent also \
           where its issuer has given it no name. Not \
           parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"W3C \
           Web Annotation JSON-LD \
           context\",\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\"},\"type\":{\"description\":\"W3C \
           Annotation \
           type\",\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\"},\"id\":{\"$ref\":\"#/$defs/AnnotationId\"},\"motivation\":{\"$ref\":\"#/$defs/Motivation\"},\"target\":{\"description\":\"W3C \
           Web Annotation target: the id of the resource annotated, when the \
           whole of it is, or an object with source and optional selector \
           (fragment)\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"$ref\":\"#/$defs/AnnotationTarget\"}]},\"body\":{\"$ref\":\"#/$defs/AnnotationBodies\",\"description\":\"W3C \
           Web Annotation body. Optional per the W3C spec \226\128\148 \
           annotations whose motivation alone is meaningful (highlighting) \
           legitimately omit it. Present values are either a single body or a \
           non-empty array of bodies; there is no empty \
           array.\"},\"creator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Web \
           Annotation creator \226\128\148 whom the annotation was made for. \
           DERIVED by the knowledge base at write time, never accepted from an \
           emitter (a payload carrying it is refused): the verified emitter of \
           the write, or, when the write cites a job, whoever that job was \
           for. A Person for human-requested work; a Software peer for \
           autonomous-agent work.\"},\"created\":{\"description\":\"When the \
           annotation was MADE \226\128\148 the authoring moment, carried from \
           the event that created it. Not when a projection happened to write \
           it: a store that rebuilds from the log must preserve this value, \
           never restamp \
           it.\",\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Web \
           Annotation generator \226\128\148 who made the annotation: the \
           verified emitter of the write, a person or software alike. DERIVED \
           by the knowledge base at write time, never accepted from an emitter \
           (a payload carrying it is refused). It is the `creator` too, unless \
           one agent asked for the work and another did it. What the maker \
           used is \
           `instrument`.\"},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"PROV-O \
           wasAttributedTo \226\128\148 every party responsible for this \
           annotation, DERIVED by the knowledge base from `creator` and \
           `generator`: `[creator, generator]` when one agent asked for the \
           work and another did it; collapsed to the one agent when they are \
           the same. Never accepted from an \
           emitter.\"},\"instrument\":{\"description\":\"What the annotation \
           was made with, each thing by its name, as the write that made it \
           states: its maker's own word, which nothing checks. What a later \
           act was done with, an edit of the body among them, is on that act's \
           own event and never here. Set by the knowledge base from the event \
           that made the annotation: a write states it beside the annotation, \
           and one that carries it here is refused. Xynolog's own member: the \
           Web Annotation model has none for \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationBodies\":{\"description\":\"What \
           an annotation's `body` holds: one body, or a non-empty list of \
           them. There is no empty list: an annotation with nothing to say has \
           no \
           `body`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationBody\"},{\"description\":\"Non-empty \
           array of mixed TextualBody (tagging) and SpecificResource (linking) \
           bodies\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/AnnotationBody\"},\"minItems\":1}]},\"AnnotationBody\":{\"description\":\"An \
           annotation's body: a TextualBody carries text the annotation states \
           (entity tags, descriptions, comments), a SpecificResource points at \
           what it links to. Tell them apart by `type`, which is required on \
           both and single-valued \226\128\148 a consumer never has to probe \
           for which fields happen to be \
           present.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextualBody\"},{\"$ref\":\"#/$defs/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/$defs/TextualBody\",\"SpecificResource\":\"#/$defs/SpecificResource\"}}},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationSelector\":{\"description\":\"What \
           the `selector` of a target, or of a body that links to a passage, \
           holds: one W3C selector, or several of the same \
           segment.\",\"oneOf\":[{\"$ref\":\"#/$defs/Selector\"},{\"description\":\"Several \
           selectors of the same segment, each a different way of finding \
           it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Selector\"}}]},\"AnnotationTarget\":{\"description\":\"W3C \
           Web Annotation target object - source is required, selector is \
           optional\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Stated \
           by the annotation of a span: the target is a part of its source, \
           which the selector picks out. An annotation of a resource as a \
           whole states \
           none.\",\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           annotated\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"Optional \
           selector to identify a specific segment of the source \
           resource\"}},\"required\":[\"source\"]},\"BodyPurpose\":{\"description\":\"W3C \
           Web Annotation body purpose vocabulary - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"FragmentSelector\":{\"description\":\"W3C \
           Web Annotation FragmentSelector: a part of a PDF, named by RFC \
           3778's parameters `page` and `viewrect`, or of audio or video, \
           named by a Media Fragments fragment. A `viewrect` here is measured \
           from the page's bottom left corner, and not from the top left as in \
           the RFC (contract/W3C-SELECTORS.md). The resource's media type says \
           which of the two its value is read as, whether or not `conformsTo` \
           does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
           fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of \
           a PDF, 't=12.5,17' of audio or \
           video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
           identifying the fragment syntax \
           specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"Instrument\":{\"description\":\"One \
           thing an act was done with: a model, a text extractor, an \
           application, a pen. It is what the one who acted says, recorded as \
           theirs and not checked. Who acted is never said here: that is the \
           event's `userId`, which the gateway \
           verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
           the thing is called. A model's is the identifier its provider gives \
           it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"provider\":{\"description\":\"Who \
           serves the thing, where somebody does (e.g. ollama, anthropic). At \
           most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"version\":{\"description\":\"Which \
           version of the thing it was. At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"settings\":{\"description\":\"How \
           the thing was set (e.g. temperature, maxTokens): at most 64 \
           settings, by names of the writer's choosing of at most 64 code \
           points, each a number, true or false, or a text of at most 256 code \
           points. A name a credential goes by is refused; a credential under \
           any other name is recorded as any setting \
           is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"propertyNames\":{\"type\":\"string\",\"maxLength\":64},\"minProperties\":1,\"maxProperties\":64,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"Motivation\":{\"description\":\"Xynolog-supported \
           W3C Web Annotation motivations - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"OneOrMoreAgents\":{\"description\":\"One \
           Agent, or a non-empty list of them: the parties PROV-O and the Web \
           Annotation model let a resource or an annotation name in one place, \
           as one agent or \
           several.\",\"oneOf\":[{\"$ref\":\"#/$defs/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Agent\"},\"minItems\":1}]},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Selector\":{\"description\":\"One \
           W3C selector: a way of finding a segment of a resource. Tell them \
           apart by `type`, which is required on each and \
           single-valued.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextPositionSelector\"},{\"$ref\":\"#/$defs/TextQuoteSelector\"},{\"$ref\":\"#/$defs/SvgSelector\"},{\"$ref\":\"#/$defs/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/$defs/TextPositionSelector\",\"TextQuoteSelector\":\"#/$defs/TextQuoteSelector\",\"SvgSelector\":\"#/$defs/SvgSelector\",\"FragmentSelector\":\"#/$defs/FragmentSelector\"}}},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource this body leads \
           to\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"The \
           part of `source` this body leads to, where it leads to a part: a \
           generated text's citation names the passage it cites so. Absent \
           where it leads to the resource as a \
           whole.\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
           this body is \
           included\"}},\"required\":[\"type\",\"source\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
           markup defining the region (must include xmlns \
           attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
           into the resource's decoded text, exactly as decoded, in Unicode \
           code points from its start: where the selected text \
           starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
           into the resource's decoded text, exactly as decoded, in Unicode \
           code points from its start: just past where the selected text \
           ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
           text content (e.g., entity type \
           name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
           this body is included\"},\"format\":{\"description\":\"MIME type \
           (defaults to \
           text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
           47 language \
           tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]}}}";
    };
    {
      name = "gather_annotation";
      title = "Gather an annotation's context";
      description =
        "The context around one annotation: the passage it marks, what \
         surrounds it, and what it refers to, as a model is given it. \
         `options` says how much of the text around it, and whether the \
         source's and the target's contexts are included; whatever it leaves \
         out takes its default.";
      calls = [ "gather.annotation" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Branded \
         ResourceId of the resource the annotation belongs \
         to\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Branded \
         AnnotationId of the annotation to gather context \
         for\"},\"options\":{\"$ref\":\"#/$defs/GatherAnnotationOptions\"}},\"required\":[\"resourceId\",\"annotationId\"],\"additionalProperties\":false,\"$defs\":{\"AnnotationId\":{\"description\":\"An \
         annotation's id: a name, never the annotation's URI. 1 to 128 of the \
         letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
         and `-`. It is one segment of a URL and one name in a file system, \
         and it is held to that wherever it enters: a gateway refuses a \
         payload that carries anything else. How one is made is no part of the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"GatherAnnotationOptions\":{\"description\":\"Optional \
         configuration for an annotation-focus gather, which windows text \
         around a mark. Distinct from the resource-focus options (depth / \
         maxResources / includeContent / includeSummary), which traverse the \
         resource \
         graph.\",\"type\":\"object\",\"properties\":{\"includeSourceContext\":{\"description\":\"Whether \
         to include source context in the gathered \
         result\",\"type\":\"boolean\",\"default\":true},\"includeTargetContext\":{\"description\":\"Whether \
         to include target context in the gathered \
         result\",\"type\":\"boolean\",\"default\":true},\"contextWindow\":{\"description\":\"How \
         much of the text on each side of the annotation to include, counted \
         in Unicode code \
         points\",\"type\":\"integer\",\"default\":1000,\"minimum\":100,\"maximum\":5000}}},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"description\":\"Completion payload emitted on the \
           gather:annotation-complete bus channel when annotation context \
           gathering \
           finishes.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Branded \
           AnnotationId of the annotation whose context was \
           gathered\"},\"response\":{\"$ref\":\"#/$defs/GatheredContext\",\"description\":\"The \
           gathered annotation context (unified GatheredContext, \
           focus.kind:'annotation')\"}},\"required\":[\"annotationId\",\"response\"],\"$defs\":{\"Agent\":{\"description\":\"Who \
           did something, or asked for it: a Web Annotation / W3C PROV Agent, \
           identified by its DID and nothing else. Discriminated by @type: \
           Person or Software (named member schemas: AgentPerson, \
           AgentSoftware). The two are peers, and are described alike. What an \
           agent used is no part of who it is: an act says that in its \
           `instrument`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AgentPerson\"},{\"$ref\":\"#/$defs/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/$defs/AgentPerson\",\"Software\":\"#/$defs/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
           human participant, the Person branch of Agent: who they are, and \
           nothing \
           else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
           identifier (e.g. \
           did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
           name. ABSENT until resolved: a Person is identified by `@id` and \
           nothing else, and what they are called is recorded once per change, \
           in a log of their own, and filled in when a record is read. An \
           artifact therefore never freezes a name, which is what lets a \
           correction reach every artifact its subject ever wrote. Absent also \
           means genuinely unknown \226\128\148 a DID this knowledge base has \
           no profile \
           for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
           software peer, the Software branch of Agent: an agent, which is an \
           account as a person is. It is who it is, and nothing else: the \
           model it ran, and how that was set, are its act's `instrument`. Its \
           `name` is no part of what the knowledge base writes: what its \
           issuer calls it is its profile, and readers fill it in, as they do \
           a \
           person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
           agent's DID: did:web:<domain>:agents:<subject>, its account at the \
           knowledge base's \
           issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
           the agent is called. ABSENT until resolved: filled in from its \
           profile when a record is read, as a Person's name is. Absent also \
           where its issuer has given it no name. Not \
           parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"W3C \
           Web Annotation JSON-LD \
           context\",\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\"},\"type\":{\"description\":\"W3C \
           Annotation \
           type\",\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\"},\"id\":{\"$ref\":\"#/$defs/AnnotationId\"},\"motivation\":{\"$ref\":\"#/$defs/Motivation\"},\"target\":{\"description\":\"W3C \
           Web Annotation target: the id of the resource annotated, when the \
           whole of it is, or an object with source and optional selector \
           (fragment)\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"$ref\":\"#/$defs/AnnotationTarget\"}]},\"body\":{\"$ref\":\"#/$defs/AnnotationBodies\",\"description\":\"W3C \
           Web Annotation body. Optional per the W3C spec \226\128\148 \
           annotations whose motivation alone is meaningful (highlighting) \
           legitimately omit it. Present values are either a single body or a \
           non-empty array of bodies; there is no empty \
           array.\"},\"creator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Web \
           Annotation creator \226\128\148 whom the annotation was made for. \
           DERIVED by the knowledge base at write time, never accepted from an \
           emitter (a payload carrying it is refused): the verified emitter of \
           the write, or, when the write cites a job, whoever that job was \
           for. A Person for human-requested work; a Software peer for \
           autonomous-agent work.\"},\"created\":{\"description\":\"When the \
           annotation was MADE \226\128\148 the authoring moment, carried from \
           the event that created it. Not when a projection happened to write \
           it: a store that rebuilds from the log must preserve this value, \
           never restamp \
           it.\",\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Web \
           Annotation generator \226\128\148 who made the annotation: the \
           verified emitter of the write, a person or software alike. DERIVED \
           by the knowledge base at write time, never accepted from an emitter \
           (a payload carrying it is refused). It is the `creator` too, unless \
           one agent asked for the work and another did it. What the maker \
           used is \
           `instrument`.\"},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"PROV-O \
           wasAttributedTo \226\128\148 every party responsible for this \
           annotation, DERIVED by the knowledge base from `creator` and \
           `generator`: `[creator, generator]` when one agent asked for the \
           work and another did it; collapsed to the one agent when they are \
           the same. Never accepted from an \
           emitter.\"},\"instrument\":{\"description\":\"What the annotation \
           was made with, each thing by its name, as the write that made it \
           states: its maker's own word, which nothing checks. What a later \
           act was done with, an edit of the body among them, is on that act's \
           own event and never here. Set by the knowledge base from the event \
           that made the annotation: a write states it beside the annotation, \
           and one that carries it here is refused. Xynolog's own member: the \
           Web Annotation model has none for \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationBodies\":{\"description\":\"What \
           an annotation's `body` holds: one body, or a non-empty list of \
           them. There is no empty list: an annotation with nothing to say has \
           no \
           `body`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationBody\"},{\"description\":\"Non-empty \
           array of mixed TextualBody (tagging) and SpecificResource (linking) \
           bodies\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/AnnotationBody\"},\"minItems\":1}]},\"AnnotationBody\":{\"description\":\"An \
           annotation's body: a TextualBody carries text the annotation states \
           (entity tags, descriptions, comments), a SpecificResource points at \
           what it links to. Tell them apart by `type`, which is required on \
           both and single-valued \226\128\148 a consumer never has to probe \
           for which fields happen to be \
           present.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextualBody\"},{\"$ref\":\"#/$defs/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/$defs/TextualBody\",\"SpecificResource\":\"#/$defs/SpecificResource\"}}},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationSelector\":{\"description\":\"What \
           the `selector` of a target, or of a body that links to a passage, \
           holds: one W3C selector, or several of the same \
           segment.\",\"oneOf\":[{\"$ref\":\"#/$defs/Selector\"},{\"description\":\"Several \
           selectors of the same segment, each a different way of finding \
           it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Selector\"}}]},\"AnnotationTarget\":{\"description\":\"W3C \
           Web Annotation target object - source is required, selector is \
           optional\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Stated \
           by the annotation of a span: the target is a part of its source, \
           which the selector picks out. An annotation of a resource as a \
           whole states \
           none.\",\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           annotated\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"Optional \
           selector to identify a specific segment of the source \
           resource\"}},\"required\":[\"source\"]},\"BodyPurpose\":{\"description\":\"W3C \
           Web Annotation body purpose vocabulary - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"FragmentSelector\":{\"description\":\"W3C \
           Web Annotation FragmentSelector: a part of a PDF, named by RFC \
           3778's parameters `page` and `viewrect`, or of audio or video, \
           named by a Media Fragments fragment. A `viewrect` here is measured \
           from the page's bottom left corner, and not from the top left as in \
           the RFC (contract/W3C-SELECTORS.md). The resource's media type says \
           which of the two its value is read as, whether or not `conformsTo` \
           does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
           fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of \
           a PDF, 't=12.5,17' of audio or \
           video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
           identifying the fragment syntax \
           specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"GatheredContext\":{\"description\":\"Context \
           gathered for a gather.* call \226\128\148 consumed by yield.* \
           (generation) and the matcher. A shared base (graph, \
           semanticContext, metadata, inferredRelationshipSummary) plus a \
           discriminated `focus` that names the anchor: an annotation or a \
           whole \
           resource.\",\"type\":\"object\",\"properties\":{\"focus\":{\"description\":\"The \
           gather anchor. Discriminated on \
           `kind`.\",\"oneOf\":[{\"description\":\"Annotation-anchored \
           focus.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"annotation\":{\"$ref\":\"#/$defs/Annotation\",\"description\":\"The \
           annotation this context was gathered \
           for\"},\"sourceResource\":{\"$ref\":\"#/$defs/ResourceDescriptor\",\"description\":\"The \
           resource containing the \
           annotation\"},\"selected\":{\"description\":\"Text context around \
           the annotation \
           target\",\"type\":\"object\",\"properties\":{\"before\":{\"description\":\"Text \
           appearing before the selected \
           passage\",\"type\":\"string\"},\"text\":{\"description\":\"The \
           selected text passage (the annotation \
           target)\",\"type\":\"string\"},\"after\":{\"description\":\"Text \
           appearing after the selected \
           passage\",\"type\":\"string\"}},\"required\":[\"text\"]},\"userHint\":{\"description\":\"User-provided \
           hint to supplement or replace the selected text for search and \
           generation\",\"type\":\"string\"},\"targetResource\":{\"$ref\":\"#/$defs/ResourceDescriptor\",\"description\":\"The \
           resource the annotation links to, if it is a resolved reference. \
           Dormant capability \226\128\148 produced/exposed but not yet \
           consumed.\"},\"targetContext\":{\"description\":\"Context about the \
           annotation's link target. Dormant \226\128\148 produced/exposed but \
           not yet \
           consumed.\",\"type\":\"object\",\"properties\":{\"content\":{\"type\":\"string\"},\"summary\":{\"type\":\"string\"}},\"required\":[\"content\"]}},\"required\":[\"kind\",\"annotation\",\"sourceResource\"]},{\"description\":\"Whole-resource \
           focus.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"resource\":{\"$ref\":\"#/$defs/ResourceDescriptor\",\"description\":\"The \
           resource this context was gathered \
           for\"},\"summary\":{\"type\":\"string\"},\"suggestedReferences\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"maxItems\":3},\"content\":{\"description\":\"Resource \
           content (included when \
           requested)\",\"type\":\"object\",\"properties\":{\"main\":{\"description\":\"Content \
           of the focal \
           resource\",\"type\":\"string\"},\"related\":{\"description\":\"Map \
           of related resource IDs to their \
           content\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"maxProperties\":199}}}},\"required\":[\"kind\",\"resource\"]}]},\"graph\":{\"$ref\":\"#/$defs/KnowledgeGraph\",\"description\":\"Knowledge \
           graph backbone \226\128\148 resources AND annotations as typed \
           nodes. The flattened views (connections, citedBy, siblings) are \
           derived from \
           this.\"},\"semanticContext\":{\"description\":\"Semantically \
           similar passages from across the knowledge base, found via vector \
           search\",\"type\":\"object\",\"properties\":{\"similar\":{\"description\":\"Passages \
           ranked by cosine similarity to the focal \
           text\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/SemanticMatch\"},\"maxItems\":200},\"excludedEntityTypes\":{\"description\":\"Entity \
           types excluded from this recall \226\128\148 a record of how \
           `similar` was filtered (e.g. ['Question'] so answer-generation \
           never surfaces prior questions). Absent when no exclusion was \
           applied.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"similar\"]},\"metadata\":{\"description\":\"Context \
           metadata about the focal anchor and its \
           source\",\"type\":\"object\",\"properties\":{\"resourceType\":{\"description\":\"Type \
           of source resource (e.g., 'document', 'image', \
           'video')\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
           47 language tag of source \
           content\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
           types associated with the focal \
           anchor\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"maxItems\":100},\"entityTypeFrequencies\":{\"description\":\"How \
           many of the knowledge base's resources carry each of `entityTypes` \
           (for IDF-like weighting): one no resource carries is not named. A \
           KB-wide statistic, not a neighborhood property \226\128\148 kept \
           here rather than on the \
           graph.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxProperties\":100}}},\"inferredRelationshipSummary\":{\"description\":\"LLM-generated \
           summary of the focal anchor's relationships in the knowledge \
           graph\",\"type\":\"string\"}},\"required\":[\"focus\",\"graph\",\"metadata\"]},\"GraphAnnotationNode\":{\"description\":\"An \
           annotation's graph presence. The node IS the annotation as the \
           graph holds it, so the W3C object is required: its target's \
           selectors are there, which is what lets a client place context \
           annotations without a second fetch, and a link in its body is \
           without the passage it names, which `browse:annotation-requested` \
           gives. Citations ride here too: an inbound reference is its linking \
           annotation, anchored by an `annotation-of` edge to the resource it \
           lives on and a `cites` edge to the focal \
           resource.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"The \
           AnnotationId \226\128\148 the same value as \
           annotation.id\"},\"type\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"label\":{\"description\":\"The \
           annotation's motivation, as a display \
           label\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
           types carried by the \
           annotation\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"annotation\":{\"$ref\":\"#/$defs/Annotation\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\",\"annotation\"]},\"GraphResourceNode\":{\"description\":\"A \
           resource's presence in the gathered knowledge \
           graph.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           resource's \
           ResourceId\"},\"type\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"label\":{\"description\":\"The \
           resource's display name \226\128\148 its raw id when the resource's \
           view was missing at build \
           time\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
           types on the \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\"]},\"Instrument\":{\"description\":\"One \
           thing an act was done with: a model, a text extractor, an \
           application, a pen. It is what the one who acted says, recorded as \
           theirs and not checked. Who acted is never said here: that is the \
           event's `userId`, which the gateway \
           verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
           the thing is called. A model's is the identifier its provider gives \
           it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"provider\":{\"description\":\"Who \
           serves the thing, where somebody does (e.g. ollama, anthropic). At \
           most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"version\":{\"description\":\"Which \
           version of the thing it was. At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"settings\":{\"description\":\"How \
           the thing was set (e.g. temperature, maxTokens): at most 64 \
           settings, by names of the writer's choosing of at most 64 code \
           points, each a number, true or false, or a text of at most 256 code \
           points. A name a credential goes by is refused; a credential under \
           any other name is recorded as any setting \
           is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"propertyNames\":{\"type\":\"string\",\"maxLength\":64},\"minProperties\":1,\"maxProperties\":64,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"KnowledgeGraph\":{\"description\":\"Knowledge \
           graph gathered for an LLM context \226\128\148 a shared backbone in \
           which resources AND annotations are typed nodes, connected by typed \
           (optionally bidirectional) edges. The flat views the matcher and \
           generation read, KnowledgeGraphViews, are derived from these nodes \
           and \
           edges.\",\"type\":\"object\",\"properties\":{\"nodes\":{\"type\":\"array\",\"items\":{\"oneOf\":[{\"$ref\":\"#/$defs/GraphResourceNode\"},{\"$ref\":\"#/$defs/GraphAnnotationNode\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"resource\":\"#/$defs/GraphResourceNode\",\"annotation\":\"#/$defs/GraphAnnotationNode\"}}},\"maxItems\":500},\"edges\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"source\":{\"type\":\"string\"},\"target\":{\"type\":\"string\"},\"type\":{\"description\":\"Edge \
           kind: `annotation-of` (an annotation \226\134\146 the resource it \
           lives on), `cites` (a citing linking annotation \226\134\146 the \
           focal resource), or `link` (a resource \226\134\146 a resource it \
           links \
           to)\",\"type\":\"string\"},\"bidirectional\":{\"description\":\"Whether \
           the connection goes both ways. Absent on a `link` edge found \
           through what cites a resource, which says nothing of the way \
           back\",\"type\":\"boolean\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"source\",\"target\",\"type\"]},\"maxItems\":1000},\"truncated\":{\"description\":\"Whether \
           one of the graph's bounds kept something within the depth asked for \
           out of it: the most nodes it holds, 500; the most edges, 1000; or, \
           beyond the first link out, the most resource nodes, 200. Present, \
           and true, only \
           then\",\"type\":\"boolean\"}},\"required\":[\"nodes\",\"edges\"]},\"MadeAs\":{\"description\":\"What \
           a resource was made as, when it was made for a conversation: a \
           `message` of one, or a text a model was given, its `instructions` \
           or its `tool-definitions`. It is the Archivist's word, written when \
           the resource is made, and names no conversation: which one points \
           to the resource is in the conversation's own \
           log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"Motivation\":{\"description\":\"Xynolog-supported \
           W3C Web Annotation motivations - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"OneOrMoreAgents\":{\"description\":\"One \
           Agent, or a non-empty list of them: the parties PROV-O and the Web \
           Annotation model let a resource or an annotation name in one place, \
           as one agent or \
           several.\",\"oneOf\":[{\"$ref\":\"#/$defs/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
           string, or a non-empty list of them: a JSON-LD term that may take \
           one value or \
           several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
           URI, or a non-empty list of them: a JSON-LD term that may name one \
           resource or \
           several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
           the address a resource came from was learned, in the word of \
           whoever yielded the resource. 'given': the application the content \
           was in handed the address over with it. 'read': the address was \
           looked for, as in the page a browser had in front, so it may be the \
           wrong one. 'stated': a person typed the address, or corrected it. \
           Never defaulted: an address whose learning is not known is not \
           recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"Representation\":{\"description\":\"A \
           specific, byte-addressable rendition of a resource \
           (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
           ID for this \
           representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s), \
           e.g., \
           schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
           type (e.g., text/markdown, \
           image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
           URI identifying where this rendition's bytes live. Only file:// is \
           supported (e.g. file://docs/overview.md). The single home of the \
           storage location: maintained across moves (yield:moved relocates \
           it), absent when the rendition has no stored \
           bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
           of the payload in \
           bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
           SHA-256 of the bytes, as the Archivist computes it: 64 lower-case \
           hexadecimal digits with nothing before them. Whatever compares the \
           checksums of two representations compares this \
           text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
           encoding if \
           applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF \
           BCP 47 language tag (e.g., en, \
           es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
           (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           the bytes conform to (e.g., a JSON profile or SVG \
           profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
           this rendition is for. `display`: what a reader shows and \
           annotations attach to, the resource's content; a resource has one. \
           `source`: what the display was made from, in the form it is edited \
           in (a drawing beside its picture, Markdown beside its PDF). \
           `thumbnail`, `preview`, `optimized`: the display made smaller or \
           quicker to show. `anchored-text`: the content's words and where \
           each is. `other`: none of these. Where a rendition came from is not \
           said \
           here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
           checksum of the content an anchored text was read from, as its \
           upload states. A resource shows the text of its display's present \
           bytes alone. An event that adds one may be of a text read from \
           content the resource had before: where this is not the display's \
           `checksum`, the text is not what the display says. No other \
           rendition has \
           it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           added this rendition to the resource: the verified sender of the \
           upload, a person or software alike. Never accepted from an \
           uploader. The display has none: the resource's `generator` made it. \
           A rendition read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What this rendition \
           was made with, each thing by its name, as the upload or command \
           that gave its bytes states: their own word, which nothing checks. \
           New bytes for a resource's display are a new rendition, so the \
           display carries what they were made with, or nothing where nothing \
           was stated. A rendition read from the graph, as a search's may be, \
           does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"mediaType\",\"checksum\"],\"additionalProperties\":true},\"ResourceDescriptor\":{\"description\":\"Metadata \
           about a resource (1:1 with its URI). JSON-LD subject is @id. Link \
           to concrete bytes via \
           representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
           context; URI, object, or array of \
           these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           described.\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s) \
           of the resource (IRIs/CURIEs via \
           @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
           identifiers (e.g., DOI, \
           URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Topics \
           (IRIs or \
           strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
           references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
           PROV: the resource, or resources, this one was derived from, each \
           by its \
           id\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"W3C \
           PROV \226\128\148 every party responsible for this resource, \
           derived by the knowledge base at creation from verified identities: \
           `[requester, generator]` for a resource a job made, collapsed to \
           the one agent when the requester made it. Never accepted from an \
           emitter.\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           made this resource (W3C Web Annotation model): the verified emitter \
           of the write that created it, a person or software alike. Never \
           accepted from an emitter. What the maker used is `instrument`. A \
           descriptor read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What the resource \
           was made with, each thing by its name, as the upload or command \
           that made it states: its maker's own word, which nothing checks. It \
           says how the resource came to be, so new content leaves it as it \
           is; what the new content was made with is on the resource's \
           display. A clone's is its own, and never its source's. A descriptor \
           read from the record carries it when one was stated. One read from \
           the graph, as a search's may be, does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           URI this resource description conforms \
           to.\"},\"availableFormats\":{\"description\":\"Convenience set \
           summarizing media types across \
           representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
           or referenced byte-level renditions of this resource, each with its \
           `rel`. The one whose `rel` is `display` is the resource's \
           content.\",\"oneOf\":[{\"$ref\":\"#/$defs/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
           Whether this resource is \
           archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
           Entity types for this \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
           Whether this resource is a \
           draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/$defs/MadeAs\",\"description\":\"What \
           the resource was made as, when it was made for a conversation, as \
           its `yield:created` records it. Absent for any other: a clone of a \
           message is a document of its own, and a document a turn points to \
           stays \
           one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Application-specific: \
           ID of annotation that triggered \
           generation\"},\"sourceResourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Application-specific: \
           ID of source resource for \
           clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/$defs/ResourceOrigin\",\"description\":\"The \
           address this resource came from and how it was learned, as its \
           `yield:created` records them. It says how the resource came to be, \
           so new content leaves it as it is. A descriptor read from the \
           record carries it when one was stated. One read from the graph, as \
           a search's may be, does not carry it. A clone has none of its own; \
           its source, `sourceResourceId`, \
           may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceOrigin\":{\"description\":\"The \
           address a resource came from, and how that address was learned. A \
           whole page and a passage of it have the same one: nothing here says \
           which the resource is. It is the word of whoever yielded the \
           resource: the knowledge base records it and does not check \
           it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
           the content was: any absolute URI, a web page's (`https:`) or a \
           mail message's (`message:`) among them. A reader makes a link of it \
           only when it knows the scheme to be safe to \
           open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/$defs/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false},\"Selector\":{\"description\":\"One \
           W3C selector: a way of finding a segment of a resource. Tell them \
           apart by `type`, which is required on each and \
           single-valued.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextPositionSelector\"},{\"$ref\":\"#/$defs/TextQuoteSelector\"},{\"$ref\":\"#/$defs/SvgSelector\"},{\"$ref\":\"#/$defs/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/$defs/TextPositionSelector\",\"TextQuoteSelector\":\"#/$defs/TextQuoteSelector\",\"SvgSelector\":\"#/$defs/SvgSelector\",\"FragmentSelector\":\"#/$defs/FragmentSelector\"}}},\"SemanticMatch\":{\"type\":\"object\",\"properties\":{\"text\":{\"description\":\"The \
           chunk text that \
           matched\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Source \
           resource ID\"},\"resourceName\":{\"description\":\"The source \
           resource's display name, resolved from its view at gather time. \
           Required: a match card must name its source, and corpus matches \
           routinely come from outside the graph neighborhood, so there is no \
           node to borrow a name from. A match whose source no longer resolves \
           to a view is dropped by the producer rather than served \
           nameless.\",\"type\":\"string\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Source \
           annotation ID, if the match is from an \
           annotation\"},\"score\":{\"description\":\"Cosine similarity score \
           (0-1)\",\"type\":\"number\"},\"entityTypes\":{\"description\":\"Entity \
           types on the matched \
           passage\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"machineRead\":{\"description\":\"True \
           when this passage's text was recognized from pixels (OCR of a \
           scanned page) rather than read from the document. Absent means read \
           directly \226\128\148 the common case \226\128\148 so the flag is \
           only present where it changes how the text should be trusted. It \
           travels with the passage because a consumer receives the chunk with \
           no document attached and cannot recompute how the text was \
           obtained.\",\"type\":\"boolean\"}},\"required\":[\"text\",\"resourceId\",\"resourceName\",\"score\"]},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource this body leads \
           to\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"The \
           part of `source` this body leads to, where it leads to a part: a \
           generated text's citation names the passage it cites so. Absent \
           where it leads to the resource as a \
           whole.\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
           this body is \
           included\"}},\"required\":[\"type\",\"source\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
           markup defining the region (must include xmlns \
           attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
           into the resource's decoded text, exactly as decoded, in Unicode \
           code points from its start: where the selected text \
           starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
           into the resource's decoded text, exactly as decoded, in Unicode \
           code points from its start: just past where the selected text \
           ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
           text content (e.g., entity type \
           name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
           this body is included\"},\"format\":{\"description\":\"MIME type \
           (defaults to \
           text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
           47 language \
           tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]}}}";
    };
    {
      name = "gather_resource";
      title = "Gather a resource's context";
      description =
        "The context around a whole resource: the resource and what it links \
         to and what cites it, out to `options.depth` links.";
      calls = [ "gather.resource" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Branded \
         ResourceId of the resource to gather context \
         for\"},\"options\":{\"$ref\":\"#/$defs/GatherResourceRequestOptions\"}},\"required\":[\"resourceId\"],\"additionalProperties\":false,\"$defs\":{\"GatherResourceRequestOptions\":{\"description\":\"Gathering \
         configuration\",\"type\":\"object\",\"properties\":{\"depth\":{\"description\":\"How \
         many links out from the resource the knowledge graph reaches, nearest \
         first: 1 is what the resource links to and what cites it, and each \
         further link out adds what those link to and what cites \
         them\",\"type\":\"integer\",\"minimum\":1,\"maximum\":3},\"maxResources\":{\"description\":\"The \
         most resources the context takes, the resource it is gathered around \
         among them, and the most passages like \
         it\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200},\"includeContent\":{\"description\":\"Whether \
         to include resource content in the gathered \
         result\",\"type\":\"boolean\"},\"includeSummary\":{\"description\":\"Whether \
         to include resource summaries in the gathered \
         result\",\"type\":\"boolean\"},\"excludeEntityTypes\":{\"description\":\"Entity \
         types to exclude from the semantic recall built into this context \
         (caller-supplied; e.g. a chat consumer passes ['Question'] so prior \
         questions never ground answer generation). Optional; default \
         none.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"depth\",\"maxResources\",\"includeContent\",\"includeSummary\"]},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"context\":{\"$ref\":\"#/$defs/GatheredContext\"}},\"required\":[\"context\"],\"additionalProperties\":false,\"$defs\":{\"Agent\":{\"description\":\"Who \
           did something, or asked for it: a Web Annotation / W3C PROV Agent, \
           identified by its DID and nothing else. Discriminated by @type: \
           Person or Software (named member schemas: AgentPerson, \
           AgentSoftware). The two are peers, and are described alike. What an \
           agent used is no part of who it is: an act says that in its \
           `instrument`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AgentPerson\"},{\"$ref\":\"#/$defs/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/$defs/AgentPerson\",\"Software\":\"#/$defs/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
           human participant, the Person branch of Agent: who they are, and \
           nothing \
           else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
           identifier (e.g. \
           did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
           name. ABSENT until resolved: a Person is identified by `@id` and \
           nothing else, and what they are called is recorded once per change, \
           in a log of their own, and filled in when a record is read. An \
           artifact therefore never freezes a name, which is what lets a \
           correction reach every artifact its subject ever wrote. Absent also \
           means genuinely unknown \226\128\148 a DID this knowledge base has \
           no profile \
           for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
           software peer, the Software branch of Agent: an agent, which is an \
           account as a person is. It is who it is, and nothing else: the \
           model it ran, and how that was set, are its act's `instrument`. Its \
           `name` is no part of what the knowledge base writes: what its \
           issuer calls it is its profile, and readers fill it in, as they do \
           a \
           person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
           agent's DID: did:web:<domain>:agents:<subject>, its account at the \
           knowledge base's \
           issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
           the agent is called. ABSENT until resolved: filled in from its \
           profile when a record is read, as a Person's name is. Absent also \
           where its issuer has given it no name. Not \
           parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"W3C \
           Web Annotation JSON-LD \
           context\",\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\"},\"type\":{\"description\":\"W3C \
           Annotation \
           type\",\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\"},\"id\":{\"$ref\":\"#/$defs/AnnotationId\"},\"motivation\":{\"$ref\":\"#/$defs/Motivation\"},\"target\":{\"description\":\"W3C \
           Web Annotation target: the id of the resource annotated, when the \
           whole of it is, or an object with source and optional selector \
           (fragment)\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"$ref\":\"#/$defs/AnnotationTarget\"}]},\"body\":{\"$ref\":\"#/$defs/AnnotationBodies\",\"description\":\"W3C \
           Web Annotation body. Optional per the W3C spec \226\128\148 \
           annotations whose motivation alone is meaningful (highlighting) \
           legitimately omit it. Present values are either a single body or a \
           non-empty array of bodies; there is no empty \
           array.\"},\"creator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Web \
           Annotation creator \226\128\148 whom the annotation was made for. \
           DERIVED by the knowledge base at write time, never accepted from an \
           emitter (a payload carrying it is refused): the verified emitter of \
           the write, or, when the write cites a job, whoever that job was \
           for. A Person for human-requested work; a Software peer for \
           autonomous-agent work.\"},\"created\":{\"description\":\"When the \
           annotation was MADE \226\128\148 the authoring moment, carried from \
           the event that created it. Not when a projection happened to write \
           it: a store that rebuilds from the log must preserve this value, \
           never restamp \
           it.\",\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Web \
           Annotation generator \226\128\148 who made the annotation: the \
           verified emitter of the write, a person or software alike. DERIVED \
           by the knowledge base at write time, never accepted from an emitter \
           (a payload carrying it is refused). It is the `creator` too, unless \
           one agent asked for the work and another did it. What the maker \
           used is \
           `instrument`.\"},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"PROV-O \
           wasAttributedTo \226\128\148 every party responsible for this \
           annotation, DERIVED by the knowledge base from `creator` and \
           `generator`: `[creator, generator]` when one agent asked for the \
           work and another did it; collapsed to the one agent when they are \
           the same. Never accepted from an \
           emitter.\"},\"instrument\":{\"description\":\"What the annotation \
           was made with, each thing by its name, as the write that made it \
           states: its maker's own word, which nothing checks. What a later \
           act was done with, an edit of the body among them, is on that act's \
           own event and never here. Set by the knowledge base from the event \
           that made the annotation: a write states it beside the annotation, \
           and one that carries it here is refused. Xynolog's own member: the \
           Web Annotation model has none for \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationBodies\":{\"description\":\"What \
           an annotation's `body` holds: one body, or a non-empty list of \
           them. There is no empty list: an annotation with nothing to say has \
           no \
           `body`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationBody\"},{\"description\":\"Non-empty \
           array of mixed TextualBody (tagging) and SpecificResource (linking) \
           bodies\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/AnnotationBody\"},\"minItems\":1}]},\"AnnotationBody\":{\"description\":\"An \
           annotation's body: a TextualBody carries text the annotation states \
           (entity tags, descriptions, comments), a SpecificResource points at \
           what it links to. Tell them apart by `type`, which is required on \
           both and single-valued \226\128\148 a consumer never has to probe \
           for which fields happen to be \
           present.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextualBody\"},{\"$ref\":\"#/$defs/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/$defs/TextualBody\",\"SpecificResource\":\"#/$defs/SpecificResource\"}}},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationSelector\":{\"description\":\"What \
           the `selector` of a target, or of a body that links to a passage, \
           holds: one W3C selector, or several of the same \
           segment.\",\"oneOf\":[{\"$ref\":\"#/$defs/Selector\"},{\"description\":\"Several \
           selectors of the same segment, each a different way of finding \
           it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Selector\"}}]},\"AnnotationTarget\":{\"description\":\"W3C \
           Web Annotation target object - source is required, selector is \
           optional\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Stated \
           by the annotation of a span: the target is a part of its source, \
           which the selector picks out. An annotation of a resource as a \
           whole states \
           none.\",\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           annotated\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"Optional \
           selector to identify a specific segment of the source \
           resource\"}},\"required\":[\"source\"]},\"BodyPurpose\":{\"description\":\"W3C \
           Web Annotation body purpose vocabulary - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"FragmentSelector\":{\"description\":\"W3C \
           Web Annotation FragmentSelector: a part of a PDF, named by RFC \
           3778's parameters `page` and `viewrect`, or of audio or video, \
           named by a Media Fragments fragment. A `viewrect` here is measured \
           from the page's bottom left corner, and not from the top left as in \
           the RFC (contract/W3C-SELECTORS.md). The resource's media type says \
           which of the two its value is read as, whether or not `conformsTo` \
           does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
           fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of \
           a PDF, 't=12.5,17' of audio or \
           video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
           identifying the fragment syntax \
           specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"GatheredContext\":{\"description\":\"Context \
           gathered for a gather.* call \226\128\148 consumed by yield.* \
           (generation) and the matcher. A shared base (graph, \
           semanticContext, metadata, inferredRelationshipSummary) plus a \
           discriminated `focus` that names the anchor: an annotation or a \
           whole \
           resource.\",\"type\":\"object\",\"properties\":{\"focus\":{\"description\":\"The \
           gather anchor. Discriminated on \
           `kind`.\",\"oneOf\":[{\"description\":\"Annotation-anchored \
           focus.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"annotation\":{\"$ref\":\"#/$defs/Annotation\",\"description\":\"The \
           annotation this context was gathered \
           for\"},\"sourceResource\":{\"$ref\":\"#/$defs/ResourceDescriptor\",\"description\":\"The \
           resource containing the \
           annotation\"},\"selected\":{\"description\":\"Text context around \
           the annotation \
           target\",\"type\":\"object\",\"properties\":{\"before\":{\"description\":\"Text \
           appearing before the selected \
           passage\",\"type\":\"string\"},\"text\":{\"description\":\"The \
           selected text passage (the annotation \
           target)\",\"type\":\"string\"},\"after\":{\"description\":\"Text \
           appearing after the selected \
           passage\",\"type\":\"string\"}},\"required\":[\"text\"]},\"userHint\":{\"description\":\"User-provided \
           hint to supplement or replace the selected text for search and \
           generation\",\"type\":\"string\"},\"targetResource\":{\"$ref\":\"#/$defs/ResourceDescriptor\",\"description\":\"The \
           resource the annotation links to, if it is a resolved reference. \
           Dormant capability \226\128\148 produced/exposed but not yet \
           consumed.\"},\"targetContext\":{\"description\":\"Context about the \
           annotation's link target. Dormant \226\128\148 produced/exposed but \
           not yet \
           consumed.\",\"type\":\"object\",\"properties\":{\"content\":{\"type\":\"string\"},\"summary\":{\"type\":\"string\"}},\"required\":[\"content\"]}},\"required\":[\"kind\",\"annotation\",\"sourceResource\"]},{\"description\":\"Whole-resource \
           focus.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"resource\":{\"$ref\":\"#/$defs/ResourceDescriptor\",\"description\":\"The \
           resource this context was gathered \
           for\"},\"summary\":{\"type\":\"string\"},\"suggestedReferences\":{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"maxItems\":3},\"content\":{\"description\":\"Resource \
           content (included when \
           requested)\",\"type\":\"object\",\"properties\":{\"main\":{\"description\":\"Content \
           of the focal \
           resource\",\"type\":\"string\"},\"related\":{\"description\":\"Map \
           of related resource IDs to their \
           content\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\"},\"maxProperties\":199}}}},\"required\":[\"kind\",\"resource\"]}]},\"graph\":{\"$ref\":\"#/$defs/KnowledgeGraph\",\"description\":\"Knowledge \
           graph backbone \226\128\148 resources AND annotations as typed \
           nodes. The flattened views (connections, citedBy, siblings) are \
           derived from \
           this.\"},\"semanticContext\":{\"description\":\"Semantically \
           similar passages from across the knowledge base, found via vector \
           search\",\"type\":\"object\",\"properties\":{\"similar\":{\"description\":\"Passages \
           ranked by cosine similarity to the focal \
           text\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/SemanticMatch\"},\"maxItems\":200},\"excludedEntityTypes\":{\"description\":\"Entity \
           types excluded from this recall \226\128\148 a record of how \
           `similar` was filtered (e.g. ['Question'] so answer-generation \
           never surfaces prior questions). Absent when no exclusion was \
           applied.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"similar\"]},\"metadata\":{\"description\":\"Context \
           metadata about the focal anchor and its \
           source\",\"type\":\"object\",\"properties\":{\"resourceType\":{\"description\":\"Type \
           of source resource (e.g., 'document', 'image', \
           'video')\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
           47 language tag of source \
           content\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
           types associated with the focal \
           anchor\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"maxItems\":100},\"entityTypeFrequencies\":{\"description\":\"How \
           many of the knowledge base's resources carry each of `entityTypes` \
           (for IDF-like weighting): one no resource carries is not named. A \
           KB-wide statistic, not a neighborhood property \226\128\148 kept \
           here rather than on the \
           graph.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxProperties\":100}}},\"inferredRelationshipSummary\":{\"description\":\"LLM-generated \
           summary of the focal anchor's relationships in the knowledge \
           graph\",\"type\":\"string\"}},\"required\":[\"focus\",\"graph\",\"metadata\"]},\"GraphAnnotationNode\":{\"description\":\"An \
           annotation's graph presence. The node IS the annotation as the \
           graph holds it, so the W3C object is required: its target's \
           selectors are there, which is what lets a client place context \
           annotations without a second fetch, and a link in its body is \
           without the passage it names, which `browse:annotation-requested` \
           gives. Citations ride here too: an inbound reference is its linking \
           annotation, anchored by an `annotation-of` edge to the resource it \
           lives on and a `cites` edge to the focal \
           resource.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"The \
           AnnotationId \226\128\148 the same value as \
           annotation.id\"},\"type\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"label\":{\"description\":\"The \
           annotation's motivation, as a display \
           label\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
           types carried by the \
           annotation\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"annotation\":{\"$ref\":\"#/$defs/Annotation\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\",\"annotation\"]},\"GraphResourceNode\":{\"description\":\"A \
           resource's presence in the gathered knowledge \
           graph.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           resource's \
           ResourceId\"},\"type\":{\"type\":\"string\",\"enum\":[\"resource\"]},\"label\":{\"description\":\"The \
           resource's display name \226\128\148 its raw id when the resource's \
           view was missing at build \
           time\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity \
           types on the \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"id\",\"type\",\"label\"]},\"Instrument\":{\"description\":\"One \
           thing an act was done with: a model, a text extractor, an \
           application, a pen. It is what the one who acted says, recorded as \
           theirs and not checked. Who acted is never said here: that is the \
           event's `userId`, which the gateway \
           verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
           the thing is called. A model's is the identifier its provider gives \
           it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"provider\":{\"description\":\"Who \
           serves the thing, where somebody does (e.g. ollama, anthropic). At \
           most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"version\":{\"description\":\"Which \
           version of the thing it was. At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"settings\":{\"description\":\"How \
           the thing was set (e.g. temperature, maxTokens): at most 64 \
           settings, by names of the writer's choosing of at most 64 code \
           points, each a number, true or false, or a text of at most 256 code \
           points. A name a credential goes by is refused; a credential under \
           any other name is recorded as any setting \
           is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"propertyNames\":{\"type\":\"string\",\"maxLength\":64},\"minProperties\":1,\"maxProperties\":64,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"KnowledgeGraph\":{\"description\":\"Knowledge \
           graph gathered for an LLM context \226\128\148 a shared backbone in \
           which resources AND annotations are typed nodes, connected by typed \
           (optionally bidirectional) edges. The flat views the matcher and \
           generation read, KnowledgeGraphViews, are derived from these nodes \
           and \
           edges.\",\"type\":\"object\",\"properties\":{\"nodes\":{\"type\":\"array\",\"items\":{\"oneOf\":[{\"$ref\":\"#/$defs/GraphResourceNode\"},{\"$ref\":\"#/$defs/GraphAnnotationNode\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"resource\":\"#/$defs/GraphResourceNode\",\"annotation\":\"#/$defs/GraphAnnotationNode\"}}},\"maxItems\":500},\"edges\":{\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"source\":{\"type\":\"string\"},\"target\":{\"type\":\"string\"},\"type\":{\"description\":\"Edge \
           kind: `annotation-of` (an annotation \226\134\146 the resource it \
           lives on), `cites` (a citing linking annotation \226\134\146 the \
           focal resource), or `link` (a resource \226\134\146 a resource it \
           links \
           to)\",\"type\":\"string\"},\"bidirectional\":{\"description\":\"Whether \
           the connection goes both ways. Absent on a `link` edge found \
           through what cites a resource, which says nothing of the way \
           back\",\"type\":\"boolean\"},\"metadata\":{\"type\":\"object\",\"additionalProperties\":{}}},\"required\":[\"source\",\"target\",\"type\"]},\"maxItems\":1000},\"truncated\":{\"description\":\"Whether \
           one of the graph's bounds kept something within the depth asked for \
           out of it: the most nodes it holds, 500; the most edges, 1000; or, \
           beyond the first link out, the most resource nodes, 200. Present, \
           and true, only \
           then\",\"type\":\"boolean\"}},\"required\":[\"nodes\",\"edges\"]},\"MadeAs\":{\"description\":\"What \
           a resource was made as, when it was made for a conversation: a \
           `message` of one, or a text a model was given, its `instructions` \
           or its `tool-definitions`. It is the Archivist's word, written when \
           the resource is made, and names no conversation: which one points \
           to the resource is in the conversation's own \
           log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"Motivation\":{\"description\":\"Xynolog-supported \
           W3C Web Annotation motivations - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"OneOrMoreAgents\":{\"description\":\"One \
           Agent, or a non-empty list of them: the parties PROV-O and the Web \
           Annotation model let a resource or an annotation name in one place, \
           as one agent or \
           several.\",\"oneOf\":[{\"$ref\":\"#/$defs/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
           string, or a non-empty list of them: a JSON-LD term that may take \
           one value or \
           several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
           URI, or a non-empty list of them: a JSON-LD term that may name one \
           resource or \
           several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
           the address a resource came from was learned, in the word of \
           whoever yielded the resource. 'given': the application the content \
           was in handed the address over with it. 'read': the address was \
           looked for, as in the page a browser had in front, so it may be the \
           wrong one. 'stated': a person typed the address, or corrected it. \
           Never defaulted: an address whose learning is not known is not \
           recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"Representation\":{\"description\":\"A \
           specific, byte-addressable rendition of a resource \
           (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
           ID for this \
           representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s), \
           e.g., \
           schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
           type (e.g., text/markdown, \
           image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
           URI identifying where this rendition's bytes live. Only file:// is \
           supported (e.g. file://docs/overview.md). The single home of the \
           storage location: maintained across moves (yield:moved relocates \
           it), absent when the rendition has no stored \
           bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
           of the payload in \
           bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
           SHA-256 of the bytes, as the Archivist computes it: 64 lower-case \
           hexadecimal digits with nothing before them. Whatever compares the \
           checksums of two representations compares this \
           text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
           encoding if \
           applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF \
           BCP 47 language tag (e.g., en, \
           es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
           (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           the bytes conform to (e.g., a JSON profile or SVG \
           profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
           this rendition is for. `display`: what a reader shows and \
           annotations attach to, the resource's content; a resource has one. \
           `source`: what the display was made from, in the form it is edited \
           in (a drawing beside its picture, Markdown beside its PDF). \
           `thumbnail`, `preview`, `optimized`: the display made smaller or \
           quicker to show. `anchored-text`: the content's words and where \
           each is. `other`: none of these. Where a rendition came from is not \
           said \
           here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
           checksum of the content an anchored text was read from, as its \
           upload states. A resource shows the text of its display's present \
           bytes alone. An event that adds one may be of a text read from \
           content the resource had before: where this is not the display's \
           `checksum`, the text is not what the display says. No other \
           rendition has \
           it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           added this rendition to the resource: the verified sender of the \
           upload, a person or software alike. Never accepted from an \
           uploader. The display has none: the resource's `generator` made it. \
           A rendition read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What this rendition \
           was made with, each thing by its name, as the upload or command \
           that gave its bytes states: their own word, which nothing checks. \
           New bytes for a resource's display are a new rendition, so the \
           display carries what they were made with, or nothing where nothing \
           was stated. A rendition read from the graph, as a search's may be, \
           does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"mediaType\",\"checksum\"],\"additionalProperties\":true},\"ResourceDescriptor\":{\"description\":\"Metadata \
           about a resource (1:1 with its URI). JSON-LD subject is @id. Link \
           to concrete bytes via \
           representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
           context; URI, object, or array of \
           these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           described.\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s) \
           of the resource (IRIs/CURIEs via \
           @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
           identifiers (e.g., DOI, \
           URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Topics \
           (IRIs or \
           strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
           references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
           PROV: the resource, or resources, this one was derived from, each \
           by its \
           id\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"W3C \
           PROV \226\128\148 every party responsible for this resource, \
           derived by the knowledge base at creation from verified identities: \
           `[requester, generator]` for a resource a job made, collapsed to \
           the one agent when the requester made it. Never accepted from an \
           emitter.\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           made this resource (W3C Web Annotation model): the verified emitter \
           of the write that created it, a person or software alike. Never \
           accepted from an emitter. What the maker used is `instrument`. A \
           descriptor read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What the resource \
           was made with, each thing by its name, as the upload or command \
           that made it states: its maker's own word, which nothing checks. It \
           says how the resource came to be, so new content leaves it as it \
           is; what the new content was made with is on the resource's \
           display. A clone's is its own, and never its source's. A descriptor \
           read from the record carries it when one was stated. One read from \
           the graph, as a search's may be, does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           URI this resource description conforms \
           to.\"},\"availableFormats\":{\"description\":\"Convenience set \
           summarizing media types across \
           representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
           or referenced byte-level renditions of this resource, each with its \
           `rel`. The one whose `rel` is `display` is the resource's \
           content.\",\"oneOf\":[{\"$ref\":\"#/$defs/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
           Whether this resource is \
           archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
           Entity types for this \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
           Whether this resource is a \
           draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/$defs/MadeAs\",\"description\":\"What \
           the resource was made as, when it was made for a conversation, as \
           its `yield:created` records it. Absent for any other: a clone of a \
           message is a document of its own, and a document a turn points to \
           stays \
           one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Application-specific: \
           ID of annotation that triggered \
           generation\"},\"sourceResourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Application-specific: \
           ID of source resource for \
           clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/$defs/ResourceOrigin\",\"description\":\"The \
           address this resource came from and how it was learned, as its \
           `yield:created` records them. It says how the resource came to be, \
           so new content leaves it as it is. A descriptor read from the \
           record carries it when one was stated. One read from the graph, as \
           a search's may be, does not carry it. A clone has none of its own; \
           its source, `sourceResourceId`, \
           may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceOrigin\":{\"description\":\"The \
           address a resource came from, and how that address was learned. A \
           whole page and a passage of it have the same one: nothing here says \
           which the resource is. It is the word of whoever yielded the \
           resource: the knowledge base records it and does not check \
           it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
           the content was: any absolute URI, a web page's (`https:`) or a \
           mail message's (`message:`) among them. A reader makes a link of it \
           only when it knows the scheme to be safe to \
           open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/$defs/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false},\"Selector\":{\"description\":\"One \
           W3C selector: a way of finding a segment of a resource. Tell them \
           apart by `type`, which is required on each and \
           single-valued.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextPositionSelector\"},{\"$ref\":\"#/$defs/TextQuoteSelector\"},{\"$ref\":\"#/$defs/SvgSelector\"},{\"$ref\":\"#/$defs/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/$defs/TextPositionSelector\",\"TextQuoteSelector\":\"#/$defs/TextQuoteSelector\",\"SvgSelector\":\"#/$defs/SvgSelector\",\"FragmentSelector\":\"#/$defs/FragmentSelector\"}}},\"SemanticMatch\":{\"type\":\"object\",\"properties\":{\"text\":{\"description\":\"The \
           chunk text that \
           matched\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Source \
           resource ID\"},\"resourceName\":{\"description\":\"The source \
           resource's display name, resolved from its view at gather time. \
           Required: a match card must name its source, and corpus matches \
           routinely come from outside the graph neighborhood, so there is no \
           node to borrow a name from. A match whose source no longer resolves \
           to a view is dropped by the producer rather than served \
           nameless.\",\"type\":\"string\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Source \
           annotation ID, if the match is from an \
           annotation\"},\"score\":{\"description\":\"Cosine similarity score \
           (0-1)\",\"type\":\"number\"},\"entityTypes\":{\"description\":\"Entity \
           types on the matched \
           passage\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"machineRead\":{\"description\":\"True \
           when this passage's text was recognized from pixels (OCR of a \
           scanned page) rather than read from the document. Absent means read \
           directly \226\128\148 the common case \226\128\148 so the flag is \
           only present where it changes how the text should be trusted. It \
           travels with the passage because a consumer receives the chunk with \
           no document attached and cannot recompute how the text was \
           obtained.\",\"type\":\"boolean\"}},\"required\":[\"text\",\"resourceId\",\"resourceName\",\"score\"]},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource this body leads \
           to\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"The \
           part of `source` this body leads to, where it leads to a part: a \
           generated text's citation names the passage it cites so. Absent \
           where it leads to the resource as a \
           whole.\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
           this body is \
           included\"}},\"required\":[\"type\",\"source\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
           markup defining the region (must include xmlns \
           attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
           into the resource's decoded text, exactly as decoded, in Unicode \
           code points from its start: where the selected text \
           starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
           into the resource's decoded text, exactly as decoded, in Unicode \
           code points from its start: just past where the selected text \
           ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
           text content (e.g., entity type \
           name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
           this body is included\"},\"format\":{\"description\":\"MIME type \
           (defaults to \
           text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
           47 language \
           tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]}}}";
    };
    {
      name = "browse_related";
      title = "A resource's relations";
      description =
        "What a resource links to and is linked from, and the annotations \
         elsewhere that refer to it, newest first, a page at a time: `limit` \
         annotations from `offset` on. The answer's `total` says how many \
         refer to it.";
      calls = [ "browse.resourceGraph"; "gather.referencedBy" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"},\"limit\":{\"description\":\"The \
         most entries a page \
         has.\",\"type\":\"integer\",\"default\":50,\"minimum\":1,\"maximum\":100},\"offset\":{\"description\":\"How \
         many of what refers to the resource are passed over before the page \
         begins.\",\"type\":\"integer\",\"default\":0,\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"resourceId\"],\"additionalProperties\":false,\"$defs\":{\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"graph\":{\"$ref\":\"#/$defs/GetResourceResponse\"},\"referencedBy\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/IncomingReference\"}},\"total\":{\"description\":\"How \
           many annotations and conversations refer to the resource in all, or \
           annotations alone, of the motivation the request states, where it \
           states one, and not only on this \
           page.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"offset\":{\"description\":\"How \
           many of what refers to the resource were passed over before this \
           page, as the request \
           stated.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"limit\":{\"description\":\"The \
           limit the page was made \
           with.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"graph\",\"referencedBy\",\"total\",\"offset\",\"limit\"],\"additionalProperties\":false,\"$defs\":{\"Agent\":{\"description\":\"Who \
           did something, or asked for it: a Web Annotation / W3C PROV Agent, \
           identified by its DID and nothing else. Discriminated by @type: \
           Person or Software (named member schemas: AgentPerson, \
           AgentSoftware). The two are peers, and are described alike. What an \
           agent used is no part of who it is: an act says that in its \
           `instrument`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AgentPerson\"},{\"$ref\":\"#/$defs/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/$defs/AgentPerson\",\"Software\":\"#/$defs/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
           human participant, the Person branch of Agent: who they are, and \
           nothing \
           else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
           identifier (e.g. \
           did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
           name. ABSENT until resolved: a Person is identified by `@id` and \
           nothing else, and what they are called is recorded once per change, \
           in a log of their own, and filled in when a record is read. An \
           artifact therefore never freezes a name, which is what lets a \
           correction reach every artifact its subject ever wrote. Absent also \
           means genuinely unknown \226\128\148 a DID this knowledge base has \
           no profile \
           for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
           software peer, the Software branch of Agent: an agent, which is an \
           account as a person is. It is who it is, and nothing else: the \
           model it ran, and how that was set, are its act's `instrument`. Its \
           `name` is no part of what the knowledge base writes: what its \
           issuer calls it is its profile, and readers fill it in, as they do \
           a \
           person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
           agent's DID: did:web:<domain>:agents:<subject>, its account at the \
           knowledge base's \
           issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
           the agent is called. ABSENT until resolved: filled in from its \
           profile when a record is read, as a Person's name is. Absent also \
           where its issuer has given it no name. Not \
           parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"Annotation\":{\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"W3C \
           Web Annotation JSON-LD \
           context\",\"type\":\"string\",\"enum\":[\"http://www.w3.org/ns/anno.jsonld\"],\"default\":\"http://www.w3.org/ns/anno.jsonld\"},\"type\":{\"description\":\"W3C \
           Annotation \
           type\",\"type\":\"string\",\"enum\":[\"Annotation\"],\"default\":\"Annotation\"},\"id\":{\"$ref\":\"#/$defs/AnnotationId\"},\"motivation\":{\"$ref\":\"#/$defs/Motivation\"},\"target\":{\"description\":\"W3C \
           Web Annotation target: the id of the resource annotated, when the \
           whole of it is, or an object with source and optional selector \
           (fragment)\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"$ref\":\"#/$defs/AnnotationTarget\"}]},\"body\":{\"$ref\":\"#/$defs/AnnotationBodies\",\"description\":\"W3C \
           Web Annotation body. Optional per the W3C spec \226\128\148 \
           annotations whose motivation alone is meaningful (highlighting) \
           legitimately omit it. Present values are either a single body or a \
           non-empty array of bodies; there is no empty \
           array.\"},\"creator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Web \
           Annotation creator \226\128\148 whom the annotation was made for. \
           DERIVED by the knowledge base at write time, never accepted from an \
           emitter (a payload carrying it is refused): the verified emitter of \
           the write, or, when the write cites a job, whoever that job was \
           for. A Person for human-requested work; a Software peer for \
           autonomous-agent work.\"},\"created\":{\"description\":\"When the \
           annotation was MADE \226\128\148 the authoring moment, carried from \
           the event that created it. Not when a projection happened to write \
           it: a store that rebuilds from the log must preserve this value, \
           never restamp \
           it.\",\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Web \
           Annotation generator \226\128\148 who made the annotation: the \
           verified emitter of the write, a person or software alike. DERIVED \
           by the knowledge base at write time, never accepted from an emitter \
           (a payload carrying it is refused). It is the `creator` too, unless \
           one agent asked for the work and another did it. What the maker \
           used is \
           `instrument`.\"},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"PROV-O \
           wasAttributedTo \226\128\148 every party responsible for this \
           annotation, DERIVED by the knowledge base from `creator` and \
           `generator`: `[creator, generator]` when one agent asked for the \
           work and another did it; collapsed to the one agent when they are \
           the same. Never accepted from an \
           emitter.\"},\"instrument\":{\"description\":\"What the annotation \
           was made with, each thing by its name, as the write that made it \
           states: its maker's own word, which nothing checks. What a later \
           act was done with, an edit of the body among them, is on that act's \
           own event and never here. Set by the knowledge base from the event \
           that made the annotation: a write states it beside the annotation, \
           and one that carries it here is refused. Xynolog's own member: the \
           Web Annotation model has none for \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"@context\",\"type\",\"id\",\"motivation\",\"target\",\"created\"]},\"AnnotationBodies\":{\"description\":\"What \
           an annotation's `body` holds: one body, or a non-empty list of \
           them. There is no empty list: an annotation with nothing to say has \
           no \
           `body`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationBody\"},{\"description\":\"Non-empty \
           array of mixed TextualBody (tagging) and SpecificResource (linking) \
           bodies\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/AnnotationBody\"},\"minItems\":1}]},\"AnnotationBody\":{\"description\":\"An \
           annotation's body: a TextualBody carries text the annotation states \
           (entity tags, descriptions, comments), a SpecificResource points at \
           what it links to. Tell them apart by `type`, which is required on \
           both and single-valued \226\128\148 a consumer never has to probe \
           for which fields happen to be \
           present.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextualBody\"},{\"$ref\":\"#/$defs/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/$defs/TextualBody\",\"SpecificResource\":\"#/$defs/SpecificResource\"}}},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationReference\":{\"description\":\"An \
           annotation elsewhere that refers to a \
           resource.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"annotation\"]},\"id\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Reference \
           annotation ID\"},\"resourceName\":{\"description\":\"Name of the \
           resource containing the reference. Absent where no description of \
           that resource is held, and where its name is \
           empty.\",\"type\":\"string\",\"minLength\":1},\"target\":{\"type\":\"object\",\"properties\":{\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"ID \
           of resource containing the \
           reference\"},\"selector\":{\"type\":\"object\",\"properties\":{\"exact\":{\"description\":\"The \
           selected text that references this \
           resource\",\"type\":\"string\"}},\"required\":[\"exact\"]}},\"required\":[\"source\",\"selector\"]}},\"required\":[\"kind\",\"id\",\"target\"]},\"AnnotationSelector\":{\"description\":\"What \
           the `selector` of a target, or of a body that links to a passage, \
           holds: one W3C selector, or several of the same \
           segment.\",\"oneOf\":[{\"$ref\":\"#/$defs/Selector\"},{\"description\":\"Several \
           selectors of the same segment, each a different way of finding \
           it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Selector\"}}]},\"AnnotationTarget\":{\"description\":\"W3C \
           Web Annotation target object - source is required, selector is \
           optional\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Stated \
           by the annotation of a span: the target is a part of its source, \
           which the selector picks out. An annotation of a resource as a \
           whole states \
           none.\",\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           annotated\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"Optional \
           selector to identify a specific segment of the source \
           resource\"}},\"required\":[\"source\"]},\"BodyPurpose\":{\"description\":\"W3C \
           Web Annotation body purpose vocabulary - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"ConversationId\":{\"description\":\"A \
           conversation's id: a name, never a path. 1 to 128 of the letters \
           `a`\226\128\147`z`, the digits, `_` and `-`. It names the folder \
           the conversation is kept in, and has no capital, since a file \
           system may ignore case: two ids that differed in nothing else would \
           name one folder. Nor is it `aux`, `con`, `nul`, `prn`, `com1` to \
           `com9` or `lpt0` to `lpt9`: a knowledge base with a folder of such \
           a name cannot be checked out on Windows. A longer id may begin with \
           one. Whoever begins a conversation chooses its id, and another \
           conversation of the knowledge base has \
           another.\",\"type\":\"string\",\"pattern\":\"^([a-z0-9_-]{1,2}|([bd-moq-z0-9_-][a-z0-9_-]{2}|a([a-tv-z0-9_-][a-z0-9_-]|u[a-wy-z0-9_-])|c([a-np-z0-9_-][a-z0-9_-]|o[a-mo-z0-9_-])|n([a-tv-z0-9_-][a-z0-9_-]|u[a-km-z0-9_-])|p([a-qs-z0-9_-][a-z0-9_-]|r[a-mo-z0-9_-]))|([a-bd-km-z0-9_-][a-z0-9_-]{3}|c([a-np-z0-9_-][a-z0-9_-]{2}|o([a-ln-z0-9_-][a-z0-9_-]|m[a-z0_-]))|l([a-oq-z0-9_-][a-z0-9_-]{2}|p([a-su-z0-9_-][a-z0-9_-]|t[a-z_-])))|[a-z0-9_-]{5,128})$\"},\"ConversationReference\":{\"description\":\"A \
           conversation that refers to a resource: the resource is the message \
           of one of its turns, or a text a model was given in it. It is one \
           entry, however many of its turns and runs refer to the \
           resource.\",\"type\":\"object\",\"properties\":{\"kind\":{\"type\":\"string\",\"enum\":[\"conversation\"]},\"conversationId\":{\"$ref\":\"#/$defs/ConversationId\"},\"title\":{\"description\":\"What \
           to call the conversation, as Conversation's `title` is. Absent \
           where the Archivist did not \
           say.\",\"type\":\"string\",\"minLength\":1}},\"required\":[\"kind\",\"conversationId\"]},\"FragmentSelector\":{\"description\":\"W3C \
           Web Annotation FragmentSelector: a part of a PDF, named by RFC \
           3778's parameters `page` and `viewrect`, or of audio or video, \
           named by a Media Fragments fragment. A `viewrect` here is measured \
           from the page's bottom left corner, and not from the top left as in \
           the RFC (contract/W3C-SELECTORS.md). The resource's media type says \
           which of the two its value is read as, whether or not `conformsTo` \
           does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
           fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of \
           a PDF, 't=12.5,17' of audio or \
           video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
           identifying the fragment syntax \
           specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"GetResourceResponse\":{\"description\":\"A \
           resource's description, in JSON-LD: its descriptor, which lists its \
           representations, and all its \
           annotations.\",\"type\":\"object\",\"properties\":{\"resource\":{\"$ref\":\"#/$defs/ResourceDescriptor\"},\"annotations\":{\"description\":\"All \
           annotations for the resource (highlights, references, assessments, \
           etc.)\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Annotation\"}}},\"required\":[\"resource\",\"annotations\"]},\"IncomingReference\":{\"description\":\"What \
           refers to a resource from elsewhere: an annotation, or a \
           conversation. Tell them apart by \
           `kind`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationReference\"},{\"$ref\":\"#/$defs/ConversationReference\"}],\"discriminator\":{\"propertyName\":\"kind\",\"mapping\":{\"annotation\":\"#/$defs/AnnotationReference\",\"conversation\":\"#/$defs/ConversationReference\"}}},\"Instrument\":{\"description\":\"One \
           thing an act was done with: a model, a text extractor, an \
           application, a pen. It is what the one who acted says, recorded as \
           theirs and not checked. Who acted is never said here: that is the \
           event's `userId`, which the gateway \
           verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
           the thing is called. A model's is the identifier its provider gives \
           it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"provider\":{\"description\":\"Who \
           serves the thing, where somebody does (e.g. ollama, anthropic). At \
           most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"version\":{\"description\":\"Which \
           version of the thing it was. At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"settings\":{\"description\":\"How \
           the thing was set (e.g. temperature, maxTokens): at most 64 \
           settings, by names of the writer's choosing of at most 64 code \
           points, each a number, true or false, or a text of at most 256 code \
           points. A name a credential goes by is refused; a credential under \
           any other name is recorded as any setting \
           is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"propertyNames\":{\"type\":\"string\",\"maxLength\":64},\"minProperties\":1,\"maxProperties\":64,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"MadeAs\":{\"description\":\"What \
           a resource was made as, when it was made for a conversation: a \
           `message` of one, or a text a model was given, its `instructions` \
           or its `tool-definitions`. It is the Archivist's word, written when \
           the resource is made, and names no conversation: which one points \
           to the resource is in the conversation's own \
           log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"Motivation\":{\"description\":\"Xynolog-supported \
           W3C Web Annotation motivations - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"OneOrMoreAgents\":{\"description\":\"One \
           Agent, or a non-empty list of them: the parties PROV-O and the Web \
           Annotation model let a resource or an annotation name in one place, \
           as one agent or \
           several.\",\"oneOf\":[{\"$ref\":\"#/$defs/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
           string, or a non-empty list of them: a JSON-LD term that may take \
           one value or \
           several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
           URI, or a non-empty list of them: a JSON-LD term that may name one \
           resource or \
           several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
           the address a resource came from was learned, in the word of \
           whoever yielded the resource. 'given': the application the content \
           was in handed the address over with it. 'read': the address was \
           looked for, as in the page a browser had in front, so it may be the \
           wrong one. 'stated': a person typed the address, or corrected it. \
           Never defaulted: an address whose learning is not known is not \
           recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"Representation\":{\"description\":\"A \
           specific, byte-addressable rendition of a resource \
           (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
           ID for this \
           representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s), \
           e.g., \
           schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
           type (e.g., text/markdown, \
           image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
           URI identifying where this rendition's bytes live. Only file:// is \
           supported (e.g. file://docs/overview.md). The single home of the \
           storage location: maintained across moves (yield:moved relocates \
           it), absent when the rendition has no stored \
           bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
           of the payload in \
           bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
           SHA-256 of the bytes, as the Archivist computes it: 64 lower-case \
           hexadecimal digits with nothing before them. Whatever compares the \
           checksums of two representations compares this \
           text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
           encoding if \
           applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF \
           BCP 47 language tag (e.g., en, \
           es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
           (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           the bytes conform to (e.g., a JSON profile or SVG \
           profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
           this rendition is for. `display`: what a reader shows and \
           annotations attach to, the resource's content; a resource has one. \
           `source`: what the display was made from, in the form it is edited \
           in (a drawing beside its picture, Markdown beside its PDF). \
           `thumbnail`, `preview`, `optimized`: the display made smaller or \
           quicker to show. `anchored-text`: the content's words and where \
           each is. `other`: none of these. Where a rendition came from is not \
           said \
           here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
           checksum of the content an anchored text was read from, as its \
           upload states. A resource shows the text of its display's present \
           bytes alone. An event that adds one may be of a text read from \
           content the resource had before: where this is not the display's \
           `checksum`, the text is not what the display says. No other \
           rendition has \
           it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           added this rendition to the resource: the verified sender of the \
           upload, a person or software alike. Never accepted from an \
           uploader. The display has none: the resource's `generator` made it. \
           A rendition read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What this rendition \
           was made with, each thing by its name, as the upload or command \
           that gave its bytes states: their own word, which nothing checks. \
           New bytes for a resource's display are a new rendition, so the \
           display carries what they were made with, or nothing where nothing \
           was stated. A rendition read from the graph, as a search's may be, \
           does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"mediaType\",\"checksum\"],\"additionalProperties\":true},\"ResourceDescriptor\":{\"description\":\"Metadata \
           about a resource (1:1 with its URI). JSON-LD subject is @id. Link \
           to concrete bytes via \
           representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
           context; URI, object, or array of \
           these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           described.\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s) \
           of the resource (IRIs/CURIEs via \
           @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
           identifiers (e.g., DOI, \
           URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Topics \
           (IRIs or \
           strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
           references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
           PROV: the resource, or resources, this one was derived from, each \
           by its \
           id\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"W3C \
           PROV \226\128\148 every party responsible for this resource, \
           derived by the knowledge base at creation from verified identities: \
           `[requester, generator]` for a resource a job made, collapsed to \
           the one agent when the requester made it. Never accepted from an \
           emitter.\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           made this resource (W3C Web Annotation model): the verified emitter \
           of the write that created it, a person or software alike. Never \
           accepted from an emitter. What the maker used is `instrument`. A \
           descriptor read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What the resource \
           was made with, each thing by its name, as the upload or command \
           that made it states: its maker's own word, which nothing checks. It \
           says how the resource came to be, so new content leaves it as it \
           is; what the new content was made with is on the resource's \
           display. A clone's is its own, and never its source's. A descriptor \
           read from the record carries it when one was stated. One read from \
           the graph, as a search's may be, does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           URI this resource description conforms \
           to.\"},\"availableFormats\":{\"description\":\"Convenience set \
           summarizing media types across \
           representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
           or referenced byte-level renditions of this resource, each with its \
           `rel`. The one whose `rel` is `display` is the resource's \
           content.\",\"oneOf\":[{\"$ref\":\"#/$defs/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
           Whether this resource is \
           archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
           Entity types for this \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
           Whether this resource is a \
           draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/$defs/MadeAs\",\"description\":\"What \
           the resource was made as, when it was made for a conversation, as \
           its `yield:created` records it. Absent for any other: a clone of a \
           message is a document of its own, and a document a turn points to \
           stays \
           one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Application-specific: \
           ID of annotation that triggered \
           generation\"},\"sourceResourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Application-specific: \
           ID of source resource for \
           clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/$defs/ResourceOrigin\",\"description\":\"The \
           address this resource came from and how it was learned, as its \
           `yield:created` records them. It says how the resource came to be, \
           so new content leaves it as it is. A descriptor read from the \
           record carries it when one was stated. One read from the graph, as \
           a search's may be, does not carry it. A clone has none of its own; \
           its source, `sourceResourceId`, \
           may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceOrigin\":{\"description\":\"The \
           address a resource came from, and how that address was learned. A \
           whole page and a passage of it have the same one: nothing here says \
           which the resource is. It is the word of whoever yielded the \
           resource: the knowledge base records it and does not check \
           it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
           the content was: any absolute URI, a web page's (`https:`) or a \
           mail message's (`message:`) among them. A reader makes a link of it \
           only when it knows the scheme to be safe to \
           open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/$defs/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false},\"Selector\":{\"description\":\"One \
           W3C selector: a way of finding a segment of a resource. Tell them \
           apart by `type`, which is required on each and \
           single-valued.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextPositionSelector\"},{\"$ref\":\"#/$defs/TextQuoteSelector\"},{\"$ref\":\"#/$defs/SvgSelector\"},{\"$ref\":\"#/$defs/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/$defs/TextPositionSelector\",\"TextQuoteSelector\":\"#/$defs/TextQuoteSelector\",\"SvgSelector\":\"#/$defs/SvgSelector\",\"FragmentSelector\":\"#/$defs/FragmentSelector\"}}},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource this body leads \
           to\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"The \
           part of `source` this body leads to, where it leads to a part: a \
           generated text's citation names the passage it cites so. Absent \
           where it leads to the resource as a \
           whole.\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
           this body is \
           included\"}},\"required\":[\"type\",\"source\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
           markup defining the region (must include xmlns \
           attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
           into the resource's decoded text, exactly as decoded, in Unicode \
           code points from its start: where the selected text \
           starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
           into the resource's decoded text, exactly as decoded, in Unicode \
           code points from its start: just past where the selected text \
           ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
           text content (e.g., entity type \
           name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
           this body is included\"},\"format\":{\"description\":\"MIME type \
           (defaults to \
           text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
           47 language \
           tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]}}}";
    };
    {
      name = "mark_annotation";
      title = "Annotate a resource";
      description =
        "Create one annotation: a motivation, a target (the resource, and \
         where in it), and its body.";
      calls = [ "mark.annotation" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"motivation\":{\"$ref\":\"#/$defs/Motivation\"},\"target\":{\"$ref\":\"#/$defs/AnnotationTarget\"},\"body\":{\"$ref\":\"#/$defs/AnnotationBodies\",\"description\":\"Optional \
         body. Omit for annotations whose motivation alone is meaningful \
         (highlighting) or whose user-supplied content is empty. Shape matches \
         Annotation.body.\"}},\"required\":[\"motivation\",\"target\"],\"additionalProperties\":false,\"$defs\":{\"AnnotationBodies\":{\"description\":\"What \
         an annotation's `body` holds: one body, or a non-empty list of them. \
         There is no empty list: an annotation with nothing to say has no \
         `body`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationBody\"},{\"description\":\"Non-empty \
         array of mixed TextualBody (tagging) and SpecificResource (linking) \
         bodies\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/AnnotationBody\"},\"minItems\":1}]},\"AnnotationBody\":{\"description\":\"An \
         annotation's body: a TextualBody carries text the annotation states \
         (entity tags, descriptions, comments), a SpecificResource points at \
         what it links to. Tell them apart by `type`, which is required on \
         both and single-valued \226\128\148 a consumer never has to probe for \
         which fields happen to be \
         present.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextualBody\"},{\"$ref\":\"#/$defs/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/$defs/TextualBody\",\"SpecificResource\":\"#/$defs/SpecificResource\"}}},\"AnnotationSelector\":{\"description\":\"What \
         the `selector` of a target, or of a body that links to a passage, \
         holds: one W3C selector, or several of the same \
         segment.\",\"oneOf\":[{\"$ref\":\"#/$defs/Selector\"},{\"description\":\"Several \
         selectors of the same segment, each a different way of finding \
         it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Selector\"}}]},\"AnnotationTarget\":{\"description\":\"W3C \
         Web Annotation target object - source is required, selector is \
         optional\",\"type\":\"object\",\"properties\":{\"type\":{\"description\":\"Stated \
         by the annotation of a span: the target is a part of its source, \
         which the selector picks out. An annotation of a resource as a whole \
         states \
         none.\",\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
         id of the resource being \
         annotated\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"Optional \
         selector to identify a specific segment of the source \
         resource\"}},\"required\":[\"source\"]},\"BodyPurpose\":{\"description\":\"W3C \
         Web Annotation body purpose vocabulary - \
         https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"FragmentSelector\":{\"description\":\"W3C \
         Web Annotation FragmentSelector: a part of a PDF, named by RFC 3778's \
         parameters `page` and `viewrect`, or of audio or video, named by a \
         Media Fragments fragment. A `viewrect` here is measured from the \
         page's bottom left corner, and not from the top left as in the RFC \
         (contract/W3C-SELECTORS.md). The resource's media type says which of \
         the two its value is read as, whether or not `conformsTo` \
         does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
         fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of a \
         PDF, 't=12.5,17' of audio or \
         video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
         identifying the fragment syntax \
         specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"Motivation\":{\"description\":\"Xynolog-supported \
         W3C Web Annotation motivations - \
         https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Selector\":{\"description\":\"One \
         W3C selector: a way of finding a segment of a resource. Tell them \
         apart by `type`, which is required on each and \
         single-valued.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextPositionSelector\"},{\"$ref\":\"#/$defs/TextQuoteSelector\"},{\"$ref\":\"#/$defs/SvgSelector\"},{\"$ref\":\"#/$defs/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/$defs/TextPositionSelector\",\"TextQuoteSelector\":\"#/$defs/TextQuoteSelector\",\"SvgSelector\":\"#/$defs/SvgSelector\",\"FragmentSelector\":\"#/$defs/FragmentSelector\"}}},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
         id of the resource this body leads \
         to\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"The \
         part of `source` this body leads to, where it leads to a part: a \
         generated text's citation names the passage it cites so. Absent where \
         it leads to the resource as a \
         whole.\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
         this body is \
         included\"}},\"required\":[\"type\",\"source\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
         markup defining the region (must include xmlns \
         attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
         into the resource's decoded text, exactly as decoded, in Unicode code \
         points from its start: where the selected text \
         starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
         into the resource's decoded text, exactly as decoded, in Unicode code \
         points from its start: just past where the selected text \
         ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
         text content (e.g., entity type \
         name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
         this body is included\"},\"format\":{\"description\":\"MIME type \
         (defaults to \
         text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
         47 language \
         tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]}}}";
      output =
        Some
          "{\"description\":\"The created annotation's \
           identity.\",\"type\":\"object\",\"properties\":{\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\"}},\"required\":[\"annotationId\"],\"$defs\":{\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
    };
    {
      name = "mark_delete";
      title = "Delete an annotation";
      description = "Delete one annotation from a resource.";
      calls = [ "mark.delete" ];
      read_only = false;
      destructive = true;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\"}},\"required\":[\"resourceId\",\"annotationId\"],\"additionalProperties\":false,\"$defs\":{\"AnnotationId\":{\"description\":\"An \
         annotation's id: a name, never the annotation's URI. 1 to 128 of the \
         letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
         and `-`. It is one segment of a URL and one name in a file system, \
         and it is held to that wherever it enters: a gateway refuses a \
         payload that carries anything else. How one is made is no part of the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output = None;
    };
    {
      name = "mark_archive";
      title = "Archive a resource";
      description =
        "Archive a resource: it leaves the lists that do not ask for archived \
         resources.";
      calls = [ "mark.archive" ];
      read_only = false;
      destructive = true;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"}},\"required\":[\"resourceId\"],\"additionalProperties\":false,\"$defs\":{\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output = None;
    };
    {
      name = "mark_delegate";
      title = "Have the stack annotate a resource";
      description =
        "Asks for the annotations `params` says, on the whole resource, as a \
         job that whoever takes it does. The call waits for the job and \
         answers it, done; cancelling the call asks for the job to be stopped.";
      calls = [ "mark.delegate" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"},\"params\":{\"$ref\":\"#/$defs/MarkJobParams\"}},\"required\":[\"resourceId\",\"params\"],\"additionalProperties\":false,\"$defs\":{\"AssessingJobParams\":{\"description\":\"What \
         an assessing job takes: passages of the resource are marked, each \
         with an assessment of \
         it.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"assessing\"]},\"instructions\":{\"description\":\"What \
         to look for, in the caller's words. Added to the \
         prompt.\",\"type\":\"string\"},\"tone\":{\"description\":\"The stance \
         the assessments are written \
         from.\",\"type\":\"string\",\"enum\":[\"analytical\",\"critical\",\"balanced\",\"constructive\"]},\"density\":{\"description\":\"How \
         many annotations to aim for per 2000 words of the \
         resource.\",\"type\":\"number\"},\"language\":{\"description\":\"The \
         language the annotations' own text is written in. BCP \
         47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
         language of the resource being read. BCP \
         47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"CommentingJobParams\":{\"description\":\"What \
         a commenting job takes: passages of the resource are marked, each \
         with a comment on \
         it.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"commenting\"]},\"instructions\":{\"description\":\"What \
         to look for, in the caller's words. Added to the \
         prompt.\",\"type\":\"string\"},\"tone\":{\"description\":\"The voice \
         the comments are written \
         in.\",\"type\":\"string\",\"enum\":[\"scholarly\",\"explanatory\",\"conversational\",\"technical\"]},\"density\":{\"description\":\"How \
         many annotations to aim for per 2000 words of the \
         resource.\",\"type\":\"number\"},\"language\":{\"description\":\"The \
         language the annotations' own text is written in. BCP \
         47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
         language of the resource being read. BCP \
         47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"HighlightingJobParams\":{\"description\":\"What \
         a highlighting job takes: passages of the resource worth a reader's \
         attention are marked, with no text of the job's \
         own.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"highlighting\"]},\"instructions\":{\"description\":\"What \
         to look for, in the caller's words. Added to the \
         prompt.\",\"type\":\"string\"},\"density\":{\"description\":\"How \
         many annotations to aim for per 2000 words of the \
         resource.\",\"type\":\"number\"},\"sourceLanguage\":{\"description\":\"The \
         language of the resource being read. BCP \
         47.\",\"type\":\"string\"}},\"required\":[\"motivation\"],\"additionalProperties\":false},\"LinkingJobParams\":{\"description\":\"What \
         a linking job takes: mentions of the named entity types are marked as \
         references, each unresolved until it is bound to a \
         resource.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"linking\"]},\"entityTypes\":{\"description\":\"The \
         entity types to find mentions of. Each is one the knowledge base \
         registers.\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},\"includeDescriptiveReferences\":{\"description\":\"Whether \
         a description that stands for an entity (\\\"the wily hero\\\") \
         counts as a mention of it, beside its \
         name.\",\"type\":\"boolean\"},\"language\":{\"description\":\"The \
         language the annotations' own text is written in. BCP \
         47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
         language of the resource being read. BCP \
         47.\",\"type\":\"string\"}},\"required\":[\"motivation\",\"entityTypes\"],\"additionalProperties\":false},\"MarkJobParams\":{\"description\":\"The \
         parameters of a `mark` job, told apart by `motivation`. Each \
         motivation takes its own parameters and no others: a parameter a job \
         does not take is refused where the job is \
         created.\",\"oneOf\":[{\"$ref\":\"#/$defs/HighlightingJobParams\"},{\"$ref\":\"#/$defs/CommentingJobParams\"},{\"$ref\":\"#/$defs/AssessingJobParams\"},{\"$ref\":\"#/$defs/LinkingJobParams\"},{\"$ref\":\"#/$defs/TaggingJobParams\"}],\"discriminator\":{\"propertyName\":\"motivation\",\"mapping\":{\"highlighting\":\"#/$defs/HighlightingJobParams\",\"commenting\":\"#/$defs/CommentingJobParams\",\"assessing\":\"#/$defs/AssessingJobParams\",\"linking\":\"#/$defs/LinkingJobParams\",\"tagging\":\"#/$defs/TaggingJobParams\"}}},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"TaggingJobParams\":{\"description\":\"What \
         a tagging job takes: passages of the resource are marked with \
         categories of one tag \
         schema.\",\"type\":\"object\",\"properties\":{\"motivation\":{\"type\":\"string\",\"enum\":[\"tagging\"]},\"schemaId\":{\"description\":\"The \
         tag schema to tag by. It is one the knowledge base \
         registers.\",\"type\":\"string\",\"minLength\":1},\"categories\":{\"description\":\"The \
         categories of that schema to tag \
         with.\",\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},\"language\":{\"description\":\"The \
         language the annotations' own text is written in. BCP \
         47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"The \
         language of the resource being read. BCP \
         47.\",\"type\":\"string\"}},\"required\":[\"motivation\",\"schemaId\",\"categories\"],\"additionalProperties\":false}}}";
      output =
        Some
          "{\"description\":\"A job that is done, by its holder's \
           word.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"complete\"]},\"metadata\":{\"$ref\":\"#/$defs/JobMetadata\"},\"params\":{\"$ref\":\"#/$defs/JobParams\"},\"attempt\":{\"$ref\":\"#/$defs/JobAttempt\",\"description\":\"Which \
           it \
           is.\"},\"holder\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever took the \
           job.\"},\"startedAt\":{\"description\":\"When they took it, as an \
           ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"progress\":{\"$ref\":\"#/$defs/JobStoredProgress\"},\"completedAt\":{\"description\":\"When \
           it ended, as an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"cancelRequested\":{\"$ref\":\"#/$defs/JobStopRequested\"},\"made\":{\"$ref\":\"#/$defs/JobMade\",\"description\":\"What \
           was made for the job, by the record. Absent when a job that makes a \
           resource or a text made \
           none.\"},\"result\":{\"$ref\":\"#/$defs/JobResult\",\"description\":\"The \
           holder's own account of the work. Absent when they gave \
           none.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"attempt\",\"holder\",\"startedAt\",\"progress\",\"completedAt\"],\"additionalProperties\":false,\"$defs\":{\"AnchoredTextJobDone\":{\"description\":\"What \
           a `yield` job that yields an anchored text reports, where it read a \
           text or added nothing. Where the resource has no text to read, that \
           is added as a decline, and the job reports \
           JobDeclined.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"What \
           became of the text. `added`: the content has it. The rest say why \
           nothing was added. `other-media-type`: the resource has no display, \
           or one that is not of the job's `mediaType`. `already-there`: the \
           content has an anchored text, and the job does not name it as the \
           one to replace. `content-unrecorded`: the display's file holds \
           bytes the record does not say it has, as when new content was saved \
           there and is not recorded \
           yet.\",\"type\":\"string\",\"enum\":[\"added\",\"other-media-type\",\"already-there\",\"content-unrecorded\"]},\"contentChecksum\":{\"description\":\"The \
           content this is about, on a job that was to add a resource's \
           anchored text: the checksum of the bytes the job read, or, where it \
           read none, of the display's by the record. Absent where the record \
           has none to name, since the resource has no display or its file \
           holds bytes the record does not say it has; and on any other \
           job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnchoredTextMade\":{\"description\":\"What \
           a job made that makes a resource's anchored \
           text.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"The \
           checksum of the text that was added for the job, or of the decline \
           that says there is none, whatever became of it \
           since.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationsMade\":{\"description\":\"What \
           a job made that annotates a \
           resource.\",\"type\":\"object\",\"properties\":{\"annotations\":{\"description\":\"How \
           many annotations were added for the job and are still there. One \
           that was there already was not added for it, so a job asked for \
           twice makes none the second \
           time.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"annotations\"],\"additionalProperties\":false},\"JobAttempt\":{\"description\":\"One \
           time that somebody took a job, counted from 1 by the dispatcher. It \
           is open from when they took it until they gave the job back or said \
           how it ended. A job that is taken again is in a new attempt, \
           whoever takes \
           it.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"JobDeclined\":{\"description\":\"Result \
           of a job that completed without doing its work because the resource \
           could not be read. Distinct from a failure: nothing went wrong, \
           there was simply no text to work with \226\128\148 an encrypted or \
           damaged PDF, a scan whose text could not be recognized, or a \
           document that yielded nothing. A job that was to add a resource's \
           anchored text completes so when there is none to add, and the \
           decline is added in its place. The reasons are the extraction \
           vocabulary the Smelter reports on `smelt:settled`, MINUS \
           `no-extractor`: a media type that can never yield text (a zip, an \
           image) is a bad request rather than a decline, so a worker asked to \
           detect over one throws and the job fails. Everything here is a \
           resource-specific outcome \226\128\148 the same media type would \
           have succeeded on a different \
           document.\",\"type\":\"object\",\"properties\":{\"declined\":{\"description\":\"Always \
           true. It is what tells a decline from the result of a job that did \
           its work, which never carries \
           it.\",\"type\":\"boolean\",\"enum\":[true]},\"reason\":{\"description\":\"Why \
           the resource could not be read. A CODE, not a sentence: the client \
           owns the wording, so a browser renders it in the user's language \
           and the CLI renders English terminal copy from the same value. A \
           prose `message` composed server-side would be English \
           everywhere.\",\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\",\"language-not-taken\",\"empty\"]},\"contentChecksum\":{\"description\":\"The \
           content this is about, on a job that was to add a resource's \
           anchored text: the checksum of the bytes the job read, or, where it \
           read none, of the display's by the record. Absent where the record \
           has none to name, since the resource has no display or its file \
           holds bytes the record does not say it has; and on any other \
           job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"declined\",\"reason\"],\"additionalProperties\":false},\"JobId\":{\"description\":\"A \
           job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
           `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a \
           URL and one name in a file system, and it is held to that wherever \
           it enters: a gateway refuses a payload that carries anything else. \
           How one is made is no part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"JobMade\":{\"description\":\"What \
           was made for a job, by the record and by nobody's word. It has no \
           discriminant of its own: the job beside it says what it makes, and \
           the three share no \
           member.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationsMade\"},{\"$ref\":\"#/$defs/ResourceMade\"},{\"$ref\":\"#/$defs/AnchoredTextMade\"}]},\"JobMetadata\":{\"description\":\"What \
           the dispatcher records about a job beside its parameters. \
           `completedUnits` and `unitCursors` appear once a worker has \
           checkpointed. `retryCount` counts the times the queue has put the \
           job back to pending after a failure it classes as \
           transient.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/$defs/JobId\",\"description\":\"The \
           job's id: `job-` followed by 32 lowercase hex digits, which are \
           derived from what is asked for: by \
           definitions/tables/jobs/id_cases.ml where somebody asked for the \
           job, and by definitions/tables/steward/id_cases.ml where a `rule` \
           did.\"},\"type\":{\"$ref\":\"#/$defs/JobType\"},\"userId\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever the job is for: the principal whose `job:create` \
           created it, or, where a `rule` asked for it, whom that rule says it \
           is \
           for.\"},\"rule\":{\"$ref\":\"#/$defs/JobRule\",\"description\":\"The \
           rule that asked for the job. Absent where somebody asked for \
           it.\"},\"askedOf\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of the one principal who may take the job: it was asked of them \
           by name. Absent: anybody \
           may.\"},\"created\":{\"description\":\"When the job was created, as \
           an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"revision\":{\"description\":\"How \
           many times the job has been written: 1 when it is created, and one \
           more at every write after. Of two copies of a job, the one with the \
           higher revision is the later, whichever arrived \
           last.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"retryCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxRetries\":{\"description\":\"How \
           many transient failures the queue retries, which \
           definitions/tables/jobs/budgets.ml states for each kind of \
           job.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedUnits\":{\"description\":\"The \
           units a worker has finished, merged across checkpoints and failures \
           as a \
           set.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
           furthest each unit begun got, keyed by unit, with what it had \
           counted there. A finished unit keeps its cursor: where it ended, \
           and its final \
           counts.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/$defs/UnitCursor\"}}},\"required\":[\"id\",\"type\",\"userId\",\"created\",\"revision\",\"retryCount\",\"maxRetries\"],\"additionalProperties\":false},\"JobParams\":{\"description\":\"A \
           job's parameters, as everybody is told them: those of its \
           JobDescription, but for the `context` a job makes a resource from, \
           which its holder alone is given; and what the dispatcher adds. It \
           adds `resourceId`, the resource the job is about: the one the \
           description names, or, for a job that yields a resource, the one \
           its context focuses on. For a `yield` job whose context focuses on \
           an annotation it adds `annotationId`, that annotation's id. For a \
           tagging job it adds `schema`, the tag schema its `schemaId` names, \
           so that whoever holds the job needs no registry. Nothing else the \
           asker sent is changed or \
           removed.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"The \
           annotation a `yield` job's context focuses on: the reference the \
           resource is generated for. Absent when the context focuses on a \
           resource, and from every job that has no \
           context.\"},\"schema\":{\"$ref\":\"#/$defs/TagSchema\",\"description\":\"The \
           tag schema a tagging job's `schemaId` names, as the knowledge base \
           registered it when the job was created. On a tagging job, and on no \
           other.\"}},\"required\":[\"resourceId\"],\"additionalProperties\":true},\"JobProgress\":{\"description\":\"Progress \
           report from a running job. The required field is `percentage`; \
           `message` carries the coded phase and the rest are optional \
           job-shape fields. This is the single progress shape for every job \
           type \226\128\148 annotation workers and generation alike. That the \
           work is over is no progress: `job:settle` says that. A flow that \
           iterates a user-chosen list (entity types for references, \
           categories for tags) reports its position as one \
           `current`/`processed`/`total` triple, the same shape for both, so a \
           client never needs to know which flow it is \
           drawing.\",\"type\":\"object\",\"properties\":{\"percentage\":{\"description\":\"Completion \
           percentage \
           (0-100)\",\"type\":\"number\"},\"message\":{\"$ref\":\"#/$defs/JobProgressMessage\",\"description\":\"What \
           the job is doing right now, as a code plus typed params; the client \
           renders the sentence. Optional: pure percentage heartbeats carry \
           none, and consumers render nothing message-shaped when it is \
           absent.\"},\"current\":{\"description\":\"What the run is working \
           on right now. `kind` is a CODE the client renders a localized name \
           for; `value` is KB data (an entity type, a tag category) shown \
           verbatim. Absent on flows that iterate nothing, such as \
           generation.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"What \
           sort of thing `value` is. Adding a variant means adding client copy \
           for it in every \
           locale.\",\"type\":\"string\",\"enum\":[\"entity-type\",\"category\"]},\"value\":{\"description\":\"The \
           item itself, shown verbatim and never \
           translated.\",\"type\":\"string\"}},\"required\":[\"kind\",\"value\"]},\"processed\":{\"description\":\"Items \
           completed so far, zero-based \226\128\148 the item in `current` is \
           the one after these. Paired with \
           `total`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"total\":{\"description\":\"Items \
           this run will process in \
           all.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesFound\":{\"description\":\"Entities \
           found so far (a linking \
           job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesExpected\":{\"description\":\"Cumulative \
           mentions the count-verifier priced across the pieces accepted so \
           far \226\128\148 the denominator for a real progress bar (found of \
           ~expected). Approximate by nature (the count saturates on very \
           large pieces) and monotonically growing within a run. ABSENT when \
           the provider does not verify detection yield, or before any piece \
           has been priced: no claim, never \
           zero.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesEmitted\":{\"description\":\"Annotations \
           emitted so far (a linking \
           job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedItems\":{\"description\":\"Per-item \
           results for the items already finished, for the UI's completed log. \
           Generic across flows for the same reason `current` \
           is.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"value\":{\"description\":\"The \
           item, shown \
           verbatim.\",\"type\":\"string\"},\"foundCount\":{\"description\":\"Annotations \
           found for \
           it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"persistedCount\":{\"description\":\"Annotations \
           actually persisted for it \226\128\148 post-dedupe and \
           post-durability-acknowledgement, so it counts what the event log \
           holds, not what was proposed. Beside foundCount this is the \
           per-unit yield the sizing work is judged by. Present on flows whose \
           units persist as they complete (a linking job); the tagging flow \
           reports the same fact as byCategory on its result, because its \
           annotations are built after the per-category \
           loop.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"underReported\":{\"description\":\"Present \
           only when pieces of this unit were accepted at the subdivision \
           floor while a count call said more was present. The unit completed, \
           but incompletely \226\128\148 this carries the EVIDENCE (found vs \
           counted, over how many pieces), never a judgment against any \
           expected yield. Absent means complete: genuinely absent, not \
           defaulted.\",\"type\":\"object\",\"properties\":{\"pieces\":{\"description\":\"Floor-accepted \
           pieces in this \
           unit.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"found\":{\"description\":\"Annotations \
           extraction did find on those pieces \226\128\148 every span \
           write-time-verified.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"counted\":{\"description\":\"Mentions \
           the count calls reported across those pieces (approximate by \
           nature).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"pieces\",\"found\",\"counted\"]}},\"required\":[\"value\",\"foundCount\"]}}},\"required\":[\"percentage\"]},\"JobProgressAnalyzing\":{\"description\":\"Analyzing \
           the \
           content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing\"]}},\"required\":[\"code\"]},\"JobProgressAnalyzingTags\":{\"description\":\"Analyzing \
           the content against the tag \
           schema.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing-tags\"]}},\"required\":[\"code\"]},\"JobProgressCompleteCreated\":{\"description\":\"Terminal \
           success \
           summary.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-created\"]},\"count\":{\"description\":\"How \
           many annotations were \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"motivation\":{\"$ref\":\"#/$defs/Motivation\",\"description\":\"The \
           motivation of the job, and so of what it created. A client words it \
           in its own \
           language.\"}},\"required\":[\"code\",\"count\",\"motivation\"]},\"JobProgressCompleteGenerated\":{\"description\":\"That \
           a generation is written. Which resource it is, the job says once it \
           is complete. `truncated` is the same bit `YieldJobDone.truncated` \
           carries.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-generated\"]},\"truncated\":{\"description\":\"True \
           when the work stopped at its length limit: the resource is cut off, \
           not \
           complete.\",\"type\":\"boolean\"}},\"required\":[\"code\",\"truncated\"]},\"JobProgressCreatingAnnotations\":{\"description\":\"Writing \
           detected annotations back to the \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-annotations\"]},\"count\":{\"description\":\"How \
           many annotations are being \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressCreatingResource\":{\"description\":\"Writing \
           the generated \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-resource\"]}},\"required\":[\"code\"]},\"JobProgressCreatingTagAnnotations\":{\"description\":\"Writing \
           detected tag annotations back to the \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-tag-annotations\"]},\"count\":{\"description\":\"How \
           many annotations are being \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressDetectingEntities\":{\"description\":\"Entity \
           detection, one entity type at a \
           time.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"detecting-entities\"]},\"entityType\":{\"description\":\"Entity \
           type currently being \
           detected\",\"type\":\"string\"}},\"required\":[\"code\",\"entityType\"]},\"JobProgressGeneratingResource\":{\"description\":\"The \
           resource is being \
           generated.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"generating-resource\"]}},\"required\":[\"code\"]},\"JobProgressLoading\":{\"description\":\"Loading \
           the resource \
           content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"loading\"]}},\"required\":[\"code\"]},\"JobProgressMessage\":{\"description\":\"What \
           a running job is doing right now, as a code plus typed params \
           \226\128\148 never a prose sentence. The producer reports what \
           happened; each client renders it in the user's language (react-ui \
           from its translations, the Go launcher from its English map). One \
           named schema per code, discriminated on `code`, so generated \
           clients get typed variants and copy-map completeness is statically \
           checkable. The vocabulary is every report Xynolog's worker makes \
           (contract/WORKER-SERVICE.md, D16 to D19, Y8 and W11); extending it \
           means adding a named variant here and copy in every client, gated \
           by the locale-completeness \
           check.\",\"oneOf\":[{\"$ref\":\"#/$defs/JobProgressLoading\"},{\"$ref\":\"#/$defs/JobProgressAnalyzing\"},{\"$ref\":\"#/$defs/JobProgressAnalyzingTags\"},{\"$ref\":\"#/$defs/JobProgressGeneratingResource\"},{\"$ref\":\"#/$defs/JobProgressCreatingResource\"},{\"$ref\":\"#/$defs/JobProgressCompleteGenerated\"},{\"$ref\":\"#/$defs/JobProgressDetectingEntities\"},{\"$ref\":\"#/$defs/JobProgressCreatingAnnotations\"},{\"$ref\":\"#/$defs/JobProgressCreatingTagAnnotations\"},{\"$ref\":\"#/$defs/JobProgressCompleteCreated\"}],\"discriminator\":{\"propertyName\":\"code\",\"mapping\":{\"loading\":\"#/$defs/JobProgressLoading\",\"analyzing\":\"#/$defs/JobProgressAnalyzing\",\"analyzing-tags\":\"#/$defs/JobProgressAnalyzingTags\",\"generating-resource\":\"#/$defs/JobProgressGeneratingResource\",\"creating-resource\":\"#/$defs/JobProgressCreatingResource\",\"complete-generated\":\"#/$defs/JobProgressCompleteGenerated\",\"detecting-entities\":\"#/$defs/JobProgressDetectingEntities\",\"creating-annotations\":\"#/$defs/JobProgressCreatingAnnotations\",\"creating-tag-annotations\":\"#/$defs/JobProgressCreatingTagAnnotations\",\"complete-created\":\"#/$defs/JobProgressCompleteCreated\"}}},\"JobResult\":{\"description\":\"What \
           the holder of a job says of it once it is done: a `mark` job's \
           counts, how a `yield` job's resource was written or what became of \
           the anchored text it was to add, or a decline from any. A result \
           has no discriminant of its own: the job says which it is, and the \
           four share no member, so each is told from the others by what it \
           alone carries. What was made is no part of it: the record says that \
           (JobMade).\",\"oneOf\":[{\"$ref\":\"#/$defs/MarkJobDone\"},{\"$ref\":\"#/$defs/YieldJobDone\"},{\"$ref\":\"#/$defs/AnchoredTextJobDone\"},{\"$ref\":\"#/$defs/JobDeclined\"}]},\"JobRule\":{\"description\":\"A \
           rule by which the Steward asks for jobs, by its name in \
           definitions/tables/steward/rules.ml. `resource-text`: every \
           resource that is not archived has its \
           text.\",\"type\":\"string\",\"enum\":[\"resource-text\"]},\"JobStopRequested\":{\"description\":\"That \
           somebody asked for a job to be stopped. Of a job that is held it is \
           a request: its holder ends it. The first that asked is \
           kept.\",\"type\":\"object\",\"properties\":{\"by\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever asked.\"},\"at\":{\"description\":\"When, as an ISO \
           8601 \
           timestamp.\",\"type\":\"string\"}},\"required\":[\"by\",\"at\"],\"additionalProperties\":false},\"JobStoredProgress\":{\"description\":\"How \
           far an attempt at a job got: the last JobProgress its holder \
           reported, or an empty object where they reported \
           none.\",\"anyOf\":[{\"$ref\":\"#/$defs/JobProgress\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobType\":{\"description\":\"What \
           a job does, as the verb that asks for it: `mark` annotates a \
           resource, `yield` makes one, or makes the anchored text of one. A \
           job description is its `jobType` and the parameters that verb \
           takes; a `mark` job's parameters state its motivation, and a \
           `yield` job's what it \
           yields.\",\"type\":\"string\",\"enum\":[\"mark\",\"yield\"]},\"MarkJobDone\":{\"description\":\"What \
           a `mark` job reports when it has done its work, whatever its \
           motivation. How many annotations were made is no part of it: the \
           record says \
           that.\",\"type\":\"object\",\"properties\":{\"found\":{\"description\":\"How \
           many annotations were proposed, before any was checked against the \
           text.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"How \
           many of the proposed could not be anchored in the text. Absent \
           means \
           none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"byCategory\":{\"description\":\"The \
           annotations persisted per category. A tagging job's; absent from \
           every \
           other.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"underReportedPieces\":{\"description\":\"Total \
           floor-accepted under-reported pieces across the job's units. Absent \
           means none \226\128\148 the per-unit evidence rides the terminal \
           progress frame's completedItems; this keeps the result \
           self-describing without the progress \
           stream.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"uncheckedPieces\":{\"description\":\"Pieces \
           whose yield was to be checked against a count and was not: the \
           count failed, was cut off, or answered no count. What they found \
           was kept unchecked. Absent means none: every piece that was to be \
           checked was. A job whose provider checks no yield has \
           none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"found\"],\"additionalProperties\":false},\"Motivation\":{\"description\":\"Xynolog-supported \
           W3C Web Annotation motivations - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceMade\":{\"description\":\"What \
           a job made that makes a \
           resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           resource.\"},\"resourceName\":{\"description\":\"What it is \
           called.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"resourceName\"],\"additionalProperties\":false},\"TagCategory\":{\"description\":\"A \
           single category within a tag schema (e.g. 'Issue' in IRAC, \
           'distinguished' in legal-citation-treatment). Each category carries \
           methodology-bound semantics: a name, a description, and examples \
           used in the LLM \
           prompt.\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"description\":\"A \
           structural-analysis schema (e.g. legal-irac, scientific-imrad, \
           argument-toulmin). Defines a methodology framework as an id, name, \
           description, domain hint, and an ordered list of categories. KBs \
           and their skills register schemas with the runtime registry via \
           `frame.addTagSchema(...)` at session \
           start.\",\"type\":\"object\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"description\":\"Free-form \
           domain hint (e.g. 'legal', 'scientific', 'general'). Used in the \
           LLM prompt to tune the model's analysis voice. KB authors \
           choose.\",\"type\":\"string\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]},\"UnitCursor\":{\"description\":\"The \
           furthest a single unit got, and what it had counted when it got \
           there. A unit left partway is resumed from its cursor rather than \
           redone. A finished unit keeps its cursor: `next` at the length of \
           the text, `size` the size its last piece was cut at, and its final \
           `found`, `emitted` and `errors`, so that an attempt that skips the \
           unit still counts it. A cursor never says a unit is finished, \
           wherever it stands: `completedUnits` does. A unit is an entity type \
           for a linking job, a category for a tagging job, and the job's own \
           motivation for every other \226\128\148 which is why a unit-grain \
           checkpoint alone is too coarse: those three have exactly one unit, \
           so nothing could be recorded until the whole document was \
           done.\\n\\nMERGE IS MONOTONE PER UNIT, not a union. \
           `completedUnits` is a set and converges under concurrent snapshots \
           because a set only grows; a cursor converges only if a stale \
           snapshot can never move it backward.\\n\\nIT CARRIES THE UNIT'S \
           RUNNING TALLIES TOO, and they are required. A resumed unit counts \
           only the chunks it actually runs, so without them a retry's \
           terminal record reports the remainder of the document as if it were \
           the whole \226\128\148 measured at a `found` of 19 where the \
           document yielded 25. The position and the tallies are ONE \
           observation of the same committed chunk; splitting them would let a \
           resume take the saving and still report a number nobody can \
           trust.\",\"type\":\"object\",\"properties\":{\"next\":{\"description\":\"Unicode \
           code points of the text consumed once the last COMMITTED chunk \
           completed \226\128\148 the resume position, and the length of the \
           text for a unit whose last chunk it was. Deliberately the chunk's \
           `next`, never its `at`: the checkpoint must not lead the log, so it \
           records where a chunk that is already durable ended, not where the \
           in-flight one began. Recording `at` would make a resume re-run the \
           chunk it already paid \
           for.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"size\":{\"description\":\"The \
           token size that last committed chunk was cut at \226\128\148 the \
           calibration the attempt paid for over the chunks before it. A \
           resume seeds from this and then takes ONE adaptive step, as if the \
           last outcome were a failure, which it was: the job died. Seeding \
           alone would re-cut the failing piece identically; opening at the \
           default would discard the \
           calibration.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"found\":{\"description\":\"Items \
           detection has returned for this unit through the last committed \
           chunk \226\128\148 the numerator a resumed attempt continues from \
           rather than restarting at zero. Counts what was proposed, before \
           dedupe.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"emitted\":{\"description\":\"Annotations \
           actually committed for this unit through the last committed chunk, \
           after dedupe. With `found` and `errors` it is what the job's \
           terminal result reports, so a resumed unit seeds all three and its \
           record describes the whole document rather than one attempt's \
           share.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"Items \
           detection returned for this unit through the last committed chunk \
           that could not be anchored in the text. Carried with the other two \
           tallies so that a resumed job reports the whole document's, and not \
           only its last \
           attempt's.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"next\",\"size\",\"found\",\"emitted\",\"errors\"]},\"UserId\":{\"description\":\"The \
           identity of whoever did something, a person or a software agent \
           alike: a DID (`did:web:<domain>:users:<subject>`, \
           `did:web:<domain>:agents:<subject>`), with no whitespace in it. \
           Never a name, an address, or a row in a table. What follows `did:` \
           is not constrained further: a subject is the issuer's, \
           percent-encoded, and that encoding leaves some punctuation as it \
           is.\",\"type\":\"string\",\"pattern\":\"^did:\\\\S+$\"},\"YieldJobDone\":{\"description\":\"What \
           a `yield` job that yields a resource reports when it has made it. \
           Which resource that is, is no part of it: the record says \
           that.\",\"type\":\"object\",\"properties\":{\"truncated\":{\"description\":\"True \
           when the work stopped at its length limit: the resource is cut off, \
           not complete. Required, because whoever made it always knows: \
           software that a model wrote it for, by the provider's stopReason \
           ('max_tokens' \226\134\146 \
           true).\",\"type\":\"boolean\"},\"citations\":{\"description\":\"The \
           citations made: the annotations committed on the generated \
           resource, each linking a claim to what it cites. 0 when the job did \
           not ask for \
           `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"citationsDropped\":{\"description\":\"The \
           citations written in the document uploaded that were not made, \
           whatever the reason: a source the context did not show, a claim \
           that could not be placed in the document, or a source the claim had \
           named already. 0 when the job did not ask for \
           `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"truncated\",\"citations\",\"citationsDropped\"],\"additionalProperties\":false}}}";
    };
    {
      name = "match_link_targets";
      title = "Find what a reference could link to";
      description =
        "The resources a reference annotation could link to, scored, grounded \
         in the annotation's gathered context, which `gather` shapes as \
         gather_annotation's `options` does.";
      calls = [ "gather.annotation"; "match.search" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Resource \
         ID the reference annotation belongs to. Used to scope result events \
         on the EventBus so the events-stream delivers them to participants \
         viewing this \
         resource.\"},\"referenceId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Annotation \
         ID of the reference to search candidates \
         for\"},\"gather\":{\"$ref\":\"#/$defs/GatherAnnotationOptions\"},\"limit\":{\"description\":\"Maximum \
         number of candidate results to \
         return\",\"type\":\"integer\",\"minimum\":1,\"maximum\":200},\"useSemanticScoring\":{\"description\":\"Enable \
         semantic similarity scoring in addition to keyword \
         matching\",\"type\":\"boolean\",\"default\":true}},\"required\":[\"resourceId\",\"referenceId\"],\"additionalProperties\":false,\"$defs\":{\"AnnotationId\":{\"description\":\"An \
         annotation's id: a name, never the annotation's URI. 1 to 128 of the \
         letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
         and `-`. It is one segment of a URL and one name in a file system, \
         and it is held to that wherever it enters: a gateway refuses a \
         payload that carries anything else. How one is made is no part of the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"GatherAnnotationOptions\":{\"description\":\"Optional \
         configuration for an annotation-focus gather, which windows text \
         around a mark. Distinct from the resource-focus options (depth / \
         maxResources / includeContent / includeSummary), which traverse the \
         resource \
         graph.\",\"type\":\"object\",\"properties\":{\"includeSourceContext\":{\"description\":\"Whether \
         to include source context in the gathered \
         result\",\"type\":\"boolean\",\"default\":true},\"includeTargetContext\":{\"description\":\"Whether \
         to include target context in the gathered \
         result\",\"type\":\"boolean\",\"default\":true},\"contextWindow\":{\"description\":\"How \
         much of the text on each side of the annotation to include, counted \
         in Unicode code \
         points\",\"type\":\"integer\",\"default\":1000,\"minimum\":100,\"maximum\":5000}}},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"description\":\"Search results payload emitted on \
           match:search-results SSE \
           channel.\",\"type\":\"object\",\"properties\":{\"referenceId\":{\"$ref\":\"#/$defs/AnnotationId\"},\"response\":{\"description\":\"The \
           scored candidates, best \
           first.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ScoredResource\"}}},\"required\":[\"referenceId\",\"response\"],\"$defs\":{\"Agent\":{\"description\":\"Who \
           did something, or asked for it: a Web Annotation / W3C PROV Agent, \
           identified by its DID and nothing else. Discriminated by @type: \
           Person or Software (named member schemas: AgentPerson, \
           AgentSoftware). The two are peers, and are described alike. What an \
           agent used is no part of who it is: an act says that in its \
           `instrument`.\",\"oneOf\":[{\"$ref\":\"#/$defs/AgentPerson\"},{\"$ref\":\"#/$defs/AgentSoftware\"}],\"discriminator\":{\"propertyName\":\"@type\",\"mapping\":{\"Person\":\"#/$defs/AgentPerson\",\"Software\":\"#/$defs/AgentSoftware\"}}},\"AgentPerson\":{\"description\":\"A \
           human participant, the Person branch of Agent: who they are, and \
           nothing \
           else.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Person\"]},\"@id\":{\"description\":\"DID-shaped \
           identifier (e.g. \
           did:web:host:users:email%40host)\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"Display \
           name. ABSENT until resolved: a Person is identified by `@id` and \
           nothing else, and what they are called is recorded once per change, \
           in a log of their own, and filled in when a record is read. An \
           artifact therefore never freezes a name, which is what lets a \
           correction reach every artifact its subject ever wrote. Absent also \
           means genuinely unknown \226\128\148 a DID this knowledge base has \
           no profile \
           for.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AgentSoftware\":{\"description\":\"A \
           software peer, the Software branch of Agent: an agent, which is an \
           account as a person is. It is who it is, and nothing else: the \
           model it ran, and how that was set, are its act's `instrument`. Its \
           `name` is no part of what the knowledge base writes: what its \
           issuer calls it is its profile, and readers fill it in, as they do \
           a \
           person's.\",\"type\":\"object\",\"properties\":{\"@type\":{\"type\":\"string\",\"enum\":[\"Software\"]},\"@id\":{\"description\":\"The \
           agent's DID: did:web:<domain>:agents:<subject>, its account at the \
           knowledge base's \
           issuer\",\"type\":\"string\",\"format\":\"uri\"},\"name\":{\"description\":\"What \
           the agent is called. ABSENT until resolved: filled in from its \
           profile when a record is read, as a Person's name is. Absent also \
           where its issuer has given it no name. Not \
           parsed.\",\"type\":\"string\"}},\"required\":[\"@type\",\"@id\"],\"additionalProperties\":false},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Instrument\":{\"description\":\"One \
           thing an act was done with: a model, a text extractor, an \
           application, a pen. It is what the one who acted says, recorded as \
           theirs and not checked. Who acted is never said here: that is the \
           event's `userId`, which the gateway \
           verified.\",\"type\":\"object\",\"properties\":{\"name\":{\"description\":\"What \
           the thing is called. A model's is the identifier its provider gives \
           it (e.g. gemma2:27b, claude-sonnet-5). At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"provider\":{\"description\":\"Who \
           serves the thing, where somebody does (e.g. ollama, anthropic). At \
           most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"version\":{\"description\":\"Which \
           version of the thing it was. At most 256 code \
           points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":256},\"settings\":{\"description\":\"How \
           the thing was set (e.g. temperature, maxTokens): at most 64 \
           settings, by names of the writer's choosing of at most 64 code \
           points, each a number, true or false, or a text of at most 256 code \
           points. A name a credential goes by is refused; a credential under \
           any other name is recorded as any setting \
           is.\",\"type\":\"object\",\"additionalProperties\":{\"anyOf\":[{\"type\":\"number\"},{\"type\":\"boolean\"},{\"type\":\"string\",\"maxLength\":256}]},\"propertyNames\":{\"type\":\"string\",\"maxLength\":64},\"minProperties\":1,\"maxProperties\":64,\"allOf\":[{\"not\":{\"required\":[\"token\"]}},{\"not\":{\"required\":[\"cloneToken\"]}},{\"not\":{\"required\":[\"accessToken\"]}},{\"not\":{\"required\":[\"access_token\"]}},{\"not\":{\"required\":[\"refreshToken\"]}},{\"not\":{\"required\":[\"refresh_token\"]}},{\"not\":{\"required\":[\"apiKey\"]}},{\"not\":{\"required\":[\"api_key\"]}},{\"not\":{\"required\":[\"clientSecret\"]}},{\"not\":{\"required\":[\"client_secret\"]}},{\"not\":{\"required\":[\"secret\"]}},{\"not\":{\"required\":[\"password\"]}},{\"not\":{\"required\":[\"authorization\"]}},{\"not\":{\"required\":[\"Authorization\"]}},{\"not\":{\"required\":[\"x-api-key\"]}},{\"not\":{\"required\":[\"x-goog-api-key\"]}}]}},\"required\":[\"name\"],\"additionalProperties\":false},\"MadeAs\":{\"description\":\"What \
           a resource was made as, when it was made for a conversation: a \
           `message` of one, or a text a model was given, its `instructions` \
           or its `tool-definitions`. It is the Archivist's word, written when \
           the resource is made, and names no conversation: which one points \
           to the resource is in the conversation's own \
           log.\",\"type\":\"string\",\"enum\":[\"message\",\"instructions\",\"tool-definitions\"]},\"OneOrMoreAgents\":{\"description\":\"One \
           Agent, or a non-empty list of them: the parties PROV-O and the Web \
           Annotation model let a resource or an annotation name in one place, \
           as one agent or \
           several.\",\"oneOf\":[{\"$ref\":\"#/$defs/Agent\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Agent\"},\"minItems\":1}]},\"OneOrMoreStrings\":{\"description\":\"One \
           string, or a non-empty list of them: a JSON-LD term that may take \
           one value or \
           several.\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1}]},\"OneOrMoreUris\":{\"description\":\"One \
           URI, or a non-empty list of them: a JSON-LD term that may name one \
           resource or \
           several.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"},\"minItems\":1}]},\"OriginLearned\":{\"description\":\"How \
           the address a resource came from was learned, in the word of \
           whoever yielded the resource. 'given': the application the content \
           was in handed the address over with it. 'read': the address was \
           looked for, as in the page a browser had in front, so it may be the \
           wrong one. 'stated': a person typed the address, or corrected it. \
           Never defaulted: an address whose learning is not known is not \
           recorded.\",\"type\":\"string\",\"enum\":[\"given\",\"read\",\"stated\"]},\"Representation\":{\"description\":\"A \
           specific, byte-addressable rendition of a resource \
           (file/asset/variant).\",\"type\":\"object\",\"properties\":{\"@id\":{\"description\":\"Stable \
           ID for this \
           representation.\",\"type\":\"string\",\"format\":\"uri\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s), \
           e.g., \
           schema:MediaObject.\"},\"mediaType\":{\"description\":\"MIME/media \
           type (e.g., text/markdown, \
           image/png).\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Working-tree \
           URI identifying where this rendition's bytes live. Only file:// is \
           supported (e.g. file://docs/overview.md). The single home of the \
           storage location: maintained across moves (yield:moved relocates \
           it), absent when the rendition has no stored \
           bytes.\",\"type\":\"string\"},\"filename\":{\"type\":\"string\"},\"byteSize\":{\"description\":\"Size \
           of the payload in \
           bytes.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"checksum\":{\"description\":\"The \
           SHA-256 of the bytes, as the Archivist computes it: 64 lower-case \
           hexadecimal digits with nothing before them. Whatever compares the \
           checksums of two representations compares this \
           text.\",\"type\":\"string\"},\"encoding\":{\"description\":\"Compression/transfer \
           encoding if \
           applicable.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF \
           BCP 47 language tag (e.g., en, \
           es-ES).\",\"type\":\"string\"},\"width\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"height\":{\"description\":\"Pixels \
           (images/video).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"duration\":{\"description\":\"Seconds \
           (audio/video).\",\"type\":\"number\",\"minimum\":0},\"created\":{\"type\":\"string\",\"format\":\"date-time\"},\"modified\":{\"type\":\"string\",\"format\":\"date-time\"},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           the bytes conform to (e.g., a JSON profile or SVG \
           profile).\"},\"tags\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"rel\":{\"description\":\"What \
           this rendition is for. `display`: what a reader shows and \
           annotations attach to, the resource's content; a resource has one. \
           `source`: what the display was made from, in the form it is edited \
           in (a drawing beside its picture, Markdown beside its PDF). \
           `thumbnail`, `preview`, `optimized`: the display made smaller or \
           quicker to show. `anchored-text`: the content's words and where \
           each is. `other`: none of these. Where a rendition came from is not \
           said \
           here.\",\"type\":\"string\",\"enum\":[\"display\",\"source\",\"thumbnail\",\"preview\",\"optimized\",\"anchored-text\",\"other\"]},\"contentChecksum\":{\"description\":\"The \
           checksum of the content an anchored text was read from, as its \
           upload states. A resource shows the text of its display's present \
           bytes alone. An event that adds one may be of a text read from \
           content the resource had before: where this is not the display's \
           `checksum`, the text is not what the display says. No other \
           rendition has \
           it.\",\"type\":\"string\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           added this rendition to the resource: the verified sender of the \
           upload, a person or software alike. Never accepted from an \
           uploader. The display has none: the resource's `generator` made it. \
           A rendition read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What this rendition \
           was made with, each thing by its name, as the upload or command \
           that gave its bytes states: their own word, which nothing checks. \
           New bytes for a resource's display are a new rendition, so the \
           display carries what they were made with, or nothing where nothing \
           was stated. A rendition read from the graph, as a search's may be, \
           does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16}},\"required\":[\"mediaType\",\"checksum\"],\"additionalProperties\":true},\"ResourceDescriptor\":{\"description\":\"Metadata \
           about a resource (1:1 with its URI). JSON-LD subject is @id. Link \
           to concrete bytes via \
           representations.\",\"type\":\"object\",\"properties\":{\"@context\":{\"description\":\"JSON-LD \
           context; URI, object, or array of \
           these.\",\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true},{\"type\":\"array\",\"items\":{\"oneOf\":[{\"type\":\"string\",\"format\":\"uri\"},{\"type\":\"object\",\"additionalProperties\":true}]}}]},\"@id\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           id of the resource being \
           described.\"},\"@type\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Type(s) \
           of the resource (IRIs/CURIEs via \
           @context).\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"identifier\":{\"description\":\"Persistent \
           identifiers (e.g., DOI, \
           URN).\",\"oneOf\":[{\"type\":\"string\"},{\"type\":\"array\",\"items\":{\"type\":\"string\"},\"minItems\":1},{\"type\":\"object\",\"properties\":{\"@id\":{\"type\":\"string\",\"format\":\"uri\"},\"value\":{\"type\":\"string\"},\"scheme\":{\"type\":\"string\"}},\"additionalProperties\":true}]},\"about\":{\"$ref\":\"#/$defs/OneOrMoreStrings\",\"description\":\"Topics \
           (IRIs or \
           strings).\"},\"sameAs\":{\"description\":\"Equivalent/authoritative \
           references.\",\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"isPartOf\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"hasPart\":{\"type\":\"array\",\"items\":{\"type\":\"string\",\"format\":\"uri\"}},\"license\":{\"type\":\"string\",\"format\":\"uri\"},\"version\":{\"type\":\"string\"},\"dateCreated\":{\"type\":\"string\",\"format\":\"date-time\"},\"dateModified\":{\"type\":\"string\",\"format\":\"date-time\"},\"wasDerivedFrom\":{\"description\":\"W3C \
           PROV: the resource, or resources, this one was derived from, each \
           by its \
           id\",\"oneOf\":[{\"$ref\":\"#/$defs/ResourceId\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/ResourceId\"}}]},\"wasAttributedTo\":{\"$ref\":\"#/$defs/OneOrMoreAgents\",\"description\":\"W3C \
           PROV \226\128\148 every party responsible for this resource, \
           derived by the knowledge base at creation from verified identities: \
           `[requester, generator]` for a resource a job made, collapsed to \
           the one agent when the requester made it. Never accepted from an \
           emitter.\"},\"generator\":{\"$ref\":\"#/$defs/Agent\",\"description\":\"Who \
           made this resource (W3C Web Annotation model): the verified emitter \
           of the write that created it, a person or software alike. Never \
           accepted from an emitter. What the maker used is `instrument`. A \
           descriptor read from the graph, as a search's may be, does not \
           carry it.\"},\"instrument\":{\"description\":\"What the resource \
           was made with, each thing by its name, as the upload or command \
           that made it states: its maker's own word, which nothing checks. It \
           says how the resource came to be, so new content leaves it as it \
           is; what the new content was made with is on the resource's \
           display. A clone's is its own, and never its source's. A descriptor \
           read from the record carries it when one was stated. One read from \
           the graph, as a search's may be, does not carry \
           it.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Instrument\"},\"minItems\":1,\"maxItems\":16},\"conformsTo\":{\"$ref\":\"#/$defs/OneOrMoreUris\",\"description\":\"Profile/shape \
           URI this resource description conforms \
           to.\"},\"availableFormats\":{\"description\":\"Convenience set \
           summarizing media types across \
           representations.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"representations\":{\"description\":\"Managed \
           or referenced byte-level renditions of this resource, each with its \
           `rel`. The one whose `rel` is `display` is the resource's \
           content.\",\"oneOf\":[{\"$ref\":\"#/$defs/Representation\"},{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Representation\"}}]},\"archived\":{\"description\":\"Application-specific: \
           Whether this resource is \
           archived\",\"type\":\"boolean\"},\"entityTypes\":{\"description\":\"Application-specific: \
           Entity types for this \
           resource\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"isDraft\":{\"description\":\"Application-specific: \
           Whether this resource is a \
           draft\",\"type\":\"boolean\"},\"madeAs\":{\"$ref\":\"#/$defs/MadeAs\",\"description\":\"What \
           the resource was made as, when it was made for a conversation, as \
           its `yield:created` records it. Absent for any other: a clone of a \
           message is a document of its own, and a document a turn points to \
           stays \
           one.\"},\"sourceAnnotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Application-specific: \
           ID of annotation that triggered \
           generation\"},\"sourceResourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Application-specific: \
           ID of source resource for \
           clones/derivatives\"},\"originatedFrom\":{\"$ref\":\"#/$defs/ResourceOrigin\",\"description\":\"The \
           address this resource came from and how it was learned, as its \
           `yield:created` records them. It says how the resource came to be, \
           so new content leaves it as it is. A descriptor read from the \
           record carries it when one was stated. One read from the graph, as \
           a search's may be, does not carry it. A clone has none of its own; \
           its source, `sourceResourceId`, \
           may.\"}},\"required\":[\"@context\",\"@id\",\"name\",\"representations\"],\"additionalProperties\":true},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceOrigin\":{\"description\":\"The \
           address a resource came from, and how that address was learned. A \
           whole page and a passage of it have the same one: nothing here says \
           which the resource is. It is the word of whoever yielded the \
           resource: the knowledge base records it and does not check \
           it.\",\"type\":\"object\",\"properties\":{\"address\":{\"description\":\"Where \
           the content was: any absolute URI, a web page's (`https:`) or a \
           mail message's (`message:`) among them. A reader makes a link of it \
           only when it knows the scheme to be safe to \
           open.\",\"type\":\"string\",\"format\":\"uri\"},\"learned\":{\"$ref\":\"#/$defs/OriginLearned\"}},\"required\":[\"address\",\"learned\"],\"additionalProperties\":false},\"ScoredResource\":{\"description\":\"A \
           resource returned by a search, carrying its relevance score and the \
           reason it \
           matched.\",\"allOf\":[{\"$ref\":\"#/$defs/ResourceDescriptor\"},{\"type\":\"object\",\"properties\":{\"score\":{\"description\":\"Relevance \
           score assigned by the matcher; higher is a better \
           candidate.\",\"type\":\"number\"},\"matchReason\":{\"description\":\"Human-readable \
           reason for the match.\",\"type\":\"string\"}}}]}}}";
    };
    {
      name = "bind_link";
      title = "Change an annotation's body";
      description =
        "Add, remove or replace items of an annotation's body: how a reference \
         is linked to the resource it names.";
      calls = [ "bind.body" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Branded \
         ResourceId of the resource the annotation belongs \
         to\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Branded \
         AnnotationId of the annotation whose body is being \
         updated\"},\"operations\":{\"description\":\"Ordered body-list edits \
         to \
         apply.\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/BindBodyOperation\"}}},\"required\":[\"resourceId\",\"annotationId\",\"operations\"],\"additionalProperties\":false,\"$defs\":{\"AnnotationBody\":{\"description\":\"An \
         annotation's body: a TextualBody carries text the annotation states \
         (entity tags, descriptions, comments), a SpecificResource points at \
         what it links to. Tell them apart by `type`, which is required on \
         both and single-valued \226\128\148 a consumer never has to probe for \
         which fields happen to be \
         present.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextualBody\"},{\"$ref\":\"#/$defs/SpecificResource\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextualBody\":\"#/$defs/TextualBody\",\"SpecificResource\":\"#/$defs/SpecificResource\"}}},\"AnnotationId\":{\"description\":\"An \
         annotation's id: a name, never the annotation's URI. 1 to 128 of the \
         letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
         and `-`. It is one segment of a URL and one name in a file system, \
         and it is held to that wherever it enters: a gateway refuses a \
         payload that carries anything else. How one is made is no part of the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationSelector\":{\"description\":\"What \
         the `selector` of a target, or of a body that links to a passage, \
         holds: one W3C selector, or several of the same \
         segment.\",\"oneOf\":[{\"$ref\":\"#/$defs/Selector\"},{\"description\":\"Several \
         selectors of the same segment, each a different way of finding \
         it\",\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/Selector\"}}]},\"BindBodyOperation\":{\"description\":\"One \
         edit to a linking annotation's body list: add or remove a body item, \
         or replace an existing \
         one.\",\"type\":\"object\",\"properties\":{\"op\":{\"description\":\"The \
         type of body \
         operation\",\"type\":\"string\",\"enum\":[\"add\",\"remove\",\"replace\"]},\"item\":{\"$ref\":\"#/$defs/AnnotationBody\",\"description\":\"Body \
         item for add \
         operations\"},\"oldItem\":{\"$ref\":\"#/$defs/AnnotationBody\",\"description\":\"Previous \
         body item for replace \
         operations\"},\"newItem\":{\"$ref\":\"#/$defs/AnnotationBody\",\"description\":\"Replacement \
         body item for replace \
         operations\"}},\"required\":[\"op\"]},\"BodyPurpose\":{\"description\":\"W3C \
         Web Annotation body purpose vocabulary - \
         https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"bookmarking\",\"classifying\",\"commenting\",\"describing\",\"editing\",\"highlighting\",\"identifying\",\"linking\",\"moderating\",\"questioning\",\"replying\",\"tagging\"]},\"FragmentSelector\":{\"description\":\"W3C \
         Web Annotation FragmentSelector: a part of a PDF, named by RFC 3778's \
         parameters `page` and `viewrect`, or of audio or video, named by a \
         Media Fragments fragment. A `viewrect` here is measured from the \
         page's bottom left corner, and not from the top left as in the RFC \
         (contract/W3C-SELECTORS.md). The resource's media type says which of \
         the two its value is read as, whether or not `conformsTo` \
         does.\",\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"FragmentSelector\"]},\"value\":{\"description\":\"The \
         fragment, without its '#' (e.g., 'page=1&viewrect=100,200,50,30' of a \
         PDF, 't=12.5,17' of audio or \
         video)\",\"type\":\"string\",\"examples\":[\"page=1&viewrect=100,200,50,30\",\"t=12.5,17\"]},\"conformsTo\":{\"description\":\"URI \
         identifying the fragment syntax \
         specification\",\"type\":\"string\",\"examples\":[\"http://tools.ietf.org/rfc/rfc3778\",\"http://www.w3.org/TR/media-frags/\"]}},\"required\":[\"type\",\"value\"]},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"Selector\":{\"description\":\"One \
         W3C selector: a way of finding a segment of a resource. Tell them \
         apart by `type`, which is required on each and \
         single-valued.\",\"oneOf\":[{\"$ref\":\"#/$defs/TextPositionSelector\"},{\"$ref\":\"#/$defs/TextQuoteSelector\"},{\"$ref\":\"#/$defs/SvgSelector\"},{\"$ref\":\"#/$defs/FragmentSelector\"}],\"discriminator\":{\"propertyName\":\"type\",\"mapping\":{\"TextPositionSelector\":\"#/$defs/TextPositionSelector\",\"TextQuoteSelector\":\"#/$defs/TextQuoteSelector\",\"SvgSelector\":\"#/$defs/SvgSelector\",\"FragmentSelector\":\"#/$defs/FragmentSelector\"}}},\"SpecificResource\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SpecificResource\"]},\"source\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
         id of the resource this body leads \
         to\"},\"selector\":{\"$ref\":\"#/$defs/AnnotationSelector\",\"description\":\"The \
         part of `source` this body leads to, where it leads to a part: a \
         generated text's citation names the passage it cites so. Absent where \
         it leads to the resource as a \
         whole.\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
         this body is \
         included\"}},\"required\":[\"type\",\"source\"]},\"SvgSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"SvgSelector\"]},\"value\":{\"description\":\"SVG \
         markup defining the region (must include xmlns \
         attribute)\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]},\"TextPositionSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextPositionSelector\"]},\"start\":{\"description\":\"Offset \
         into the resource's decoded text, exactly as decoded, in Unicode code \
         points from its start: where the selected text \
         starts.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"end\":{\"description\":\"Offset \
         into the resource's decoded text, exactly as decoded, in Unicode code \
         points from its start: just past where the selected text \
         ends.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"type\",\"start\",\"end\"]},\"TextQuoteSelector\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextQuoteSelector\"]},\"exact\":{\"type\":\"string\"},\"prefix\":{\"type\":\"string\"},\"suffix\":{\"type\":\"string\"}},\"required\":[\"type\",\"exact\"]},\"TextualBody\":{\"type\":\"object\",\"properties\":{\"type\":{\"type\":\"string\",\"enum\":[\"TextualBody\"]},\"value\":{\"description\":\"The \
         text content (e.g., entity type \
         name)\",\"type\":\"string\"},\"purpose\":{\"$ref\":\"#/$defs/BodyPurpose\",\"description\":\"Why \
         this body is included\"},\"format\":{\"description\":\"MIME type \
         (defaults to \
         text/plain)\",\"type\":\"string\"},\"language\":{\"description\":\"BCP \
         47 language \
         tag\",\"type\":\"string\"}},\"required\":[\"type\",\"value\"]}}}";
      output = None;
    };
    {
      name = "yield_resource";
      title = "Create a resource";
      description =
        "Create a resource from text the caller gives, in the media type it \
         names.";
      calls = [ "yield.resource" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"name\":{\"description\":\"What the \
         resource is called, for people to read. Not empty, and at most 1024 \
         code \
         points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":1024},\"file\":{\"$ref\":\"#/$defs/Binary\",\"description\":\"The \
         bytes, as the part carries them: the resource's \
         display.\"},\"format\":{\"description\":\"Media type of the content \
         (e.g. text/plain, text/markdown, \
         image/png)\",\"type\":\"string\"},\"storageUri\":{\"description\":\"Where \
         the content lives (file://... for local). Required \226\128\148 the \
         client names the location; the server does not derive one. No part of \
         its path begins with a `.`, unless it is `.` alone. No other file is \
         there, and no resource holds one there, by whatever name of the \
         place, though the file be \
         gone.\",\"type\":\"string\"},\"language\":{\"description\":\"IETF BCP \
         47 language tag (e.g., en, \
         es-ES).\",\"type\":\"string\"}},\"required\":[\"name\",\"file\",\"format\",\"storageUri\"],\"additionalProperties\":false,\"$defs\":{\"Binary\":{\"description\":\"Bytes \
         held whole: all of them at once, read as often as wanted. In JSON, \
         the standard base64 of the bytes, padded (RFC 4648 section 4), as \
         definitions/tables/json/binary_cases.ml states \
         it.\",\"type\":\"string\",\"format\":\"binary\"}}}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"}},\"required\":[\"resourceId\"],\"additionalProperties\":false,\"$defs\":{\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
    };
    {
      name = "yield_generate";
      title = "Have the stack generate a resource";
      description =
        "Gather an annotation's context, shaped by `gather` as \
         gather_annotation's `options` shapes it, then ask for a resource made \
         from it, as a job that whoever takes it does. The call waits for the \
         job and answers it, done; cancelling the call asks for the job to be \
         stopped.";
      calls = [ "gather.annotation"; "yield.delegate" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"Branded \
         ResourceId of the resource the annotation belongs \
         to\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"Branded \
         AnnotationId of the annotation to gather context \
         for\"},\"gather\":{\"$ref\":\"#/$defs/GatherAnnotationOptions\"},\"title\":{\"description\":\"What \
         the resource it makes is called. Not empty, and at most 1024 code \
         points.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":1024},\"storageUri\":{\"description\":\"Storage \
         URI for the generated resource's content \226\128\148 AUTHORITATIVE: \
         the worker writes exactly here and never derives a location from the \
         title. Not empty, and there is no fallback: the gateway refuses a \
         `job:create` whose storageUri is. No part of its path begins with a \
         `.`, unless it is `.` alone. No other file is there, and no resource \
         holds one there, by whatever name of the place, though the file be \
         gone. The Archivist refuses the content otherwise, once it is \
         made.\",\"type\":\"string\",\"minLength\":1},\"prompt\":{\"description\":\"Refining \
         instruction, composed with `task` (task = what, prompt = \
         how).\",\"type\":\"string\"},\"entityTypes\":{\"description\":\"Entity-type \
         tags to stamp on the synthesized resource. Used both as a prompt bias \
         for the generation worker and as the `entityTypes` set on the \
         resulting \
         resource.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"language\":{\"description\":\"Annotation/resource \
         body locale \226\128\148 language the generated resource is written \
         in (typically the user's UI locale). \
         BCP-47.\",\"type\":\"string\"},\"sourceLanguage\":{\"description\":\"Source-resource \
         locale \226\128\148 language of the resource being referenced, used \
         in the prompt so the LLM understands embedded source-context snippets \
         when source \226\137\160 target language. \
         BCP-47.\",\"type\":\"string\"},\"temperature\":{\"description\":\"Sampling \
         temperature for the generation, sent where the engine's provider \
         takes one (WORKER-SERVICE.md Y2). An Anthropic engine sends none, \
         whatever the job says \
         (D20).\",\"type\":\"number\"},\"maxTokens\":{\"description\":\"Output \
         token budget forwarded to the model. Length never determines \
         structure.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"outputMediaType\":{\"$ref\":\"#/$defs/SupportedMediaType\",\"description\":\"Requested \
         media type of the generated resource's content. Default \
         `text/markdown` at the worker, which validates it against its \
         supported output set and FAILS the job for anything it can't write \
         \226\128\148 not a silent \
         fallback.\"},\"task\":{\"description\":\"What the model is asked to \
         produce \226\128\148 the prompt's framing verb. The examples are the \
         values the worker has tested framings for, the `tasks` of \
         definitions/tables/worker/generation_choices.ml; any other string is \
         used VERBATIM as the framing instruction (loud degrade: the worker \
         warns, never silently falls back). Unset \226\135\146 \
         'resource'.\",\"type\":\"string\",\"examples\":[\"resource\",\"answer\",\"summary\"]},\"structure\":{\"description\":\"How \
         the output is internally segmented \226\128\148 shape for \
         text-bearing media, subordinate to `outputMediaType` (never its \
         peer). The examples are the values the worker has directives of its \
         own for, the `structures` of \
         definitions/tables/worker/generation_choices.ml; any other string \
         becomes a freeform \\\"organize as: \226\128\166\\\" directive (loud \
         degrade). Unset \226\135\146 NO structure directive at all \
         \226\128\148 the task framing and the model determine \
         shape.\",\"type\":\"string\",\"examples\":[\"prose\",\"sections\",\"chat\"]},\"cite\":{\"description\":\"Ask \
         the model to cite its sources, by the ids the gathered context labels \
         its passages with. The model wraps the words a source supports as \
         `[[<id>: <claim>]]`, the ids of several sources separated by commas; \
         a bare `[[<id>]]` is replaced by the source's name. The worker checks \
         every id against the gathered context (an id it did not show is \
         dropped, with a warning), takes every token out of the stored \
         content, and mints a W3C linking annotation on the new resource over \
         exactly the words each token \
         cites.\",\"type\":\"boolean\"}},\"required\":[\"resourceId\",\"annotationId\",\"title\",\"storageUri\"],\"additionalProperties\":false,\"$defs\":{\"AnnotationId\":{\"description\":\"An \
         annotation's id: a name, never the annotation's URI. 1 to 128 of the \
         letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
         and `-`. It is one segment of a URL and one name in a file system, \
         and it is held to that wherever it enters: a gateway refuses a \
         payload that carries anything else. How one is made is no part of the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"GatherAnnotationOptions\":{\"description\":\"Optional \
         configuration for an annotation-focus gather, which windows text \
         around a mark. Distinct from the resource-focus options (depth / \
         maxResources / includeContent / includeSummary), which traverse the \
         resource \
         graph.\",\"type\":\"object\",\"properties\":{\"includeSourceContext\":{\"description\":\"Whether \
         to include source context in the gathered \
         result\",\"type\":\"boolean\",\"default\":true},\"includeTargetContext\":{\"description\":\"Whether \
         to include target context in the gathered \
         result\",\"type\":\"boolean\",\"default\":true},\"contextWindow\":{\"description\":\"How \
         much of the text on each side of the annotation to include, counted \
         in Unicode code \
         points\",\"type\":\"integer\",\"default\":1000,\"minimum\":100,\"maximum\":5000}}},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"SupportedMediaType\":{\"description\":\"Base \
         MIME types (no parameters) admitted by Xynolog. Membership is the \
         create/yield gate \226\128\148 every member is storable, nameable, \
         and uploadable. What more the system can do with a type (render, \
         annotate, extract text, author) is curated per type in \
         @xynolog/core's media-type registry, which is keyed by this \
         enum.\",\"type\":\"string\",\"enum\":[\"text/plain\",\"text/markdown\",\"text/html\",\"text/css\",\"text/csv\",\"text/xml\",\"application/json\",\"application/xml\",\"application/yaml\",\"application/x-yaml\",\"application/pdf\",\"application/msword\",\"application/vnd.openxmlformats-officedocument.wordprocessingml.document\",\"application/vnd.ms-excel\",\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\",\"application/vnd.ms-powerpoint\",\"application/vnd.openxmlformats-officedocument.presentationml.presentation\",\"application/zip\",\"application/gzip\",\"application/x-tar\",\"application/x-7z-compressed\",\"application/octet-stream\",\"application/wasm\",\"image/png\",\"image/jpeg\",\"image/gif\",\"image/webp\",\"image/svg+xml\",\"image/bmp\",\"image/tiff\",\"image/x-icon\",\"application/vnd.apple.drawing\",\"application/vnd.xynolog.anchored-text+json\",\"video/mp4\",\"video/mpeg\",\"video/webm\",\"video/ogg\",\"video/quicktime\",\"video/x-msvideo\",\"audio/mpeg\",\"audio/wav\",\"audio/ogg\",\"audio/webm\",\"audio/aac\",\"audio/flac\",\"audio/mp4\",\"text/javascript\",\"application/javascript\",\"text/x-typescript\",\"application/typescript\",\"text/x-python\",\"text/x-java\",\"text/x-c\",\"text/x-c++\",\"text/x-csharp\",\"text/x-go\",\"text/x-rust\",\"text/x-ruby\",\"text/x-php\",\"text/x-swift\",\"text/x-kotlin\",\"text/x-shell\",\"font/woff\",\"font/woff2\",\"font/ttf\",\"font/otf\"]}}}";
      output =
        Some
          "{\"description\":\"A job that is done, by its holder's \
           word.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"complete\"]},\"metadata\":{\"$ref\":\"#/$defs/JobMetadata\"},\"params\":{\"$ref\":\"#/$defs/JobParams\"},\"attempt\":{\"$ref\":\"#/$defs/JobAttempt\",\"description\":\"Which \
           it \
           is.\"},\"holder\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever took the \
           job.\"},\"startedAt\":{\"description\":\"When they took it, as an \
           ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"progress\":{\"$ref\":\"#/$defs/JobStoredProgress\"},\"completedAt\":{\"description\":\"When \
           it ended, as an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"cancelRequested\":{\"$ref\":\"#/$defs/JobStopRequested\"},\"made\":{\"$ref\":\"#/$defs/JobMade\",\"description\":\"What \
           was made for the job, by the record. Absent when a job that makes a \
           resource or a text made \
           none.\"},\"result\":{\"$ref\":\"#/$defs/JobResult\",\"description\":\"The \
           holder's own account of the work. Absent when they gave \
           none.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"attempt\",\"holder\",\"startedAt\",\"progress\",\"completedAt\"],\"additionalProperties\":false,\"$defs\":{\"AnchoredTextJobDone\":{\"description\":\"What \
           a `yield` job that yields an anchored text reports, where it read a \
           text or added nothing. Where the resource has no text to read, that \
           is added as a decline, and the job reports \
           JobDeclined.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"What \
           became of the text. `added`: the content has it. The rest say why \
           nothing was added. `other-media-type`: the resource has no display, \
           or one that is not of the job's `mediaType`. `already-there`: the \
           content has an anchored text, and the job does not name it as the \
           one to replace. `content-unrecorded`: the display's file holds \
           bytes the record does not say it has, as when new content was saved \
           there and is not recorded \
           yet.\",\"type\":\"string\",\"enum\":[\"added\",\"other-media-type\",\"already-there\",\"content-unrecorded\"]},\"contentChecksum\":{\"description\":\"The \
           content this is about, on a job that was to add a resource's \
           anchored text: the checksum of the bytes the job read, or, where it \
           read none, of the display's by the record. Absent where the record \
           has none to name, since the resource has no display or its file \
           holds bytes the record does not say it has; and on any other \
           job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnchoredTextMade\":{\"description\":\"What \
           a job made that makes a resource's anchored \
           text.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"The \
           checksum of the text that was added for the job, or of the decline \
           that says there is none, whatever became of it \
           since.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationsMade\":{\"description\":\"What \
           a job made that annotates a \
           resource.\",\"type\":\"object\",\"properties\":{\"annotations\":{\"description\":\"How \
           many annotations were added for the job and are still there. One \
           that was there already was not added for it, so a job asked for \
           twice makes none the second \
           time.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"annotations\"],\"additionalProperties\":false},\"JobAttempt\":{\"description\":\"One \
           time that somebody took a job, counted from 1 by the dispatcher. It \
           is open from when they took it until they gave the job back or said \
           how it ended. A job that is taken again is in a new attempt, \
           whoever takes \
           it.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"JobDeclined\":{\"description\":\"Result \
           of a job that completed without doing its work because the resource \
           could not be read. Distinct from a failure: nothing went wrong, \
           there was simply no text to work with \226\128\148 an encrypted or \
           damaged PDF, a scan whose text could not be recognized, or a \
           document that yielded nothing. A job that was to add a resource's \
           anchored text completes so when there is none to add, and the \
           decline is added in its place. The reasons are the extraction \
           vocabulary the Smelter reports on `smelt:settled`, MINUS \
           `no-extractor`: a media type that can never yield text (a zip, an \
           image) is a bad request rather than a decline, so a worker asked to \
           detect over one throws and the job fails. Everything here is a \
           resource-specific outcome \226\128\148 the same media type would \
           have succeeded on a different \
           document.\",\"type\":\"object\",\"properties\":{\"declined\":{\"description\":\"Always \
           true. It is what tells a decline from the result of a job that did \
           its work, which never carries \
           it.\",\"type\":\"boolean\",\"enum\":[true]},\"reason\":{\"description\":\"Why \
           the resource could not be read. A CODE, not a sentence: the client \
           owns the wording, so a browser renders it in the user's language \
           and the CLI renders English terminal copy from the same value. A \
           prose `message` composed server-side would be English \
           everywhere.\",\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\",\"language-not-taken\",\"empty\"]},\"contentChecksum\":{\"description\":\"The \
           content this is about, on a job that was to add a resource's \
           anchored text: the checksum of the bytes the job read, or, where it \
           read none, of the display's by the record. Absent where the record \
           has none to name, since the resource has no display or its file \
           holds bytes the record does not say it has; and on any other \
           job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"declined\",\"reason\"],\"additionalProperties\":false},\"JobId\":{\"description\":\"A \
           job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
           `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a \
           URL and one name in a file system, and it is held to that wherever \
           it enters: a gateway refuses a payload that carries anything else. \
           How one is made is no part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"JobMade\":{\"description\":\"What \
           was made for a job, by the record and by nobody's word. It has no \
           discriminant of its own: the job beside it says what it makes, and \
           the three share no \
           member.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationsMade\"},{\"$ref\":\"#/$defs/ResourceMade\"},{\"$ref\":\"#/$defs/AnchoredTextMade\"}]},\"JobMetadata\":{\"description\":\"What \
           the dispatcher records about a job beside its parameters. \
           `completedUnits` and `unitCursors` appear once a worker has \
           checkpointed. `retryCount` counts the times the queue has put the \
           job back to pending after a failure it classes as \
           transient.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/$defs/JobId\",\"description\":\"The \
           job's id: `job-` followed by 32 lowercase hex digits, which are \
           derived from what is asked for: by \
           definitions/tables/jobs/id_cases.ml where somebody asked for the \
           job, and by definitions/tables/steward/id_cases.ml where a `rule` \
           did.\"},\"type\":{\"$ref\":\"#/$defs/JobType\"},\"userId\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever the job is for: the principal whose `job:create` \
           created it, or, where a `rule` asked for it, whom that rule says it \
           is \
           for.\"},\"rule\":{\"$ref\":\"#/$defs/JobRule\",\"description\":\"The \
           rule that asked for the job. Absent where somebody asked for \
           it.\"},\"askedOf\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of the one principal who may take the job: it was asked of them \
           by name. Absent: anybody \
           may.\"},\"created\":{\"description\":\"When the job was created, as \
           an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"revision\":{\"description\":\"How \
           many times the job has been written: 1 when it is created, and one \
           more at every write after. Of two copies of a job, the one with the \
           higher revision is the later, whichever arrived \
           last.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"retryCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxRetries\":{\"description\":\"How \
           many transient failures the queue retries, which \
           definitions/tables/jobs/budgets.ml states for each kind of \
           job.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedUnits\":{\"description\":\"The \
           units a worker has finished, merged across checkpoints and failures \
           as a \
           set.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
           furthest each unit begun got, keyed by unit, with what it had \
           counted there. A finished unit keeps its cursor: where it ended, \
           and its final \
           counts.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/$defs/UnitCursor\"}}},\"required\":[\"id\",\"type\",\"userId\",\"created\",\"revision\",\"retryCount\",\"maxRetries\"],\"additionalProperties\":false},\"JobParams\":{\"description\":\"A \
           job's parameters, as everybody is told them: those of its \
           JobDescription, but for the `context` a job makes a resource from, \
           which its holder alone is given; and what the dispatcher adds. It \
           adds `resourceId`, the resource the job is about: the one the \
           description names, or, for a job that yields a resource, the one \
           its context focuses on. For a `yield` job whose context focuses on \
           an annotation it adds `annotationId`, that annotation's id. For a \
           tagging job it adds `schema`, the tag schema its `schemaId` names, \
           so that whoever holds the job needs no registry. Nothing else the \
           asker sent is changed or \
           removed.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"The \
           annotation a `yield` job's context focuses on: the reference the \
           resource is generated for. Absent when the context focuses on a \
           resource, and from every job that has no \
           context.\"},\"schema\":{\"$ref\":\"#/$defs/TagSchema\",\"description\":\"The \
           tag schema a tagging job's `schemaId` names, as the knowledge base \
           registered it when the job was created. On a tagging job, and on no \
           other.\"}},\"required\":[\"resourceId\"],\"additionalProperties\":true},\"JobProgress\":{\"description\":\"Progress \
           report from a running job. The required field is `percentage`; \
           `message` carries the coded phase and the rest are optional \
           job-shape fields. This is the single progress shape for every job \
           type \226\128\148 annotation workers and generation alike. That the \
           work is over is no progress: `job:settle` says that. A flow that \
           iterates a user-chosen list (entity types for references, \
           categories for tags) reports its position as one \
           `current`/`processed`/`total` triple, the same shape for both, so a \
           client never needs to know which flow it is \
           drawing.\",\"type\":\"object\",\"properties\":{\"percentage\":{\"description\":\"Completion \
           percentage \
           (0-100)\",\"type\":\"number\"},\"message\":{\"$ref\":\"#/$defs/JobProgressMessage\",\"description\":\"What \
           the job is doing right now, as a code plus typed params; the client \
           renders the sentence. Optional: pure percentage heartbeats carry \
           none, and consumers render nothing message-shaped when it is \
           absent.\"},\"current\":{\"description\":\"What the run is working \
           on right now. `kind` is a CODE the client renders a localized name \
           for; `value` is KB data (an entity type, a tag category) shown \
           verbatim. Absent on flows that iterate nothing, such as \
           generation.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"What \
           sort of thing `value` is. Adding a variant means adding client copy \
           for it in every \
           locale.\",\"type\":\"string\",\"enum\":[\"entity-type\",\"category\"]},\"value\":{\"description\":\"The \
           item itself, shown verbatim and never \
           translated.\",\"type\":\"string\"}},\"required\":[\"kind\",\"value\"]},\"processed\":{\"description\":\"Items \
           completed so far, zero-based \226\128\148 the item in `current` is \
           the one after these. Paired with \
           `total`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"total\":{\"description\":\"Items \
           this run will process in \
           all.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesFound\":{\"description\":\"Entities \
           found so far (a linking \
           job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesExpected\":{\"description\":\"Cumulative \
           mentions the count-verifier priced across the pieces accepted so \
           far \226\128\148 the denominator for a real progress bar (found of \
           ~expected). Approximate by nature (the count saturates on very \
           large pieces) and monotonically growing within a run. ABSENT when \
           the provider does not verify detection yield, or before any piece \
           has been priced: no claim, never \
           zero.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesEmitted\":{\"description\":\"Annotations \
           emitted so far (a linking \
           job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedItems\":{\"description\":\"Per-item \
           results for the items already finished, for the UI's completed log. \
           Generic across flows for the same reason `current` \
           is.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"value\":{\"description\":\"The \
           item, shown \
           verbatim.\",\"type\":\"string\"},\"foundCount\":{\"description\":\"Annotations \
           found for \
           it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"persistedCount\":{\"description\":\"Annotations \
           actually persisted for it \226\128\148 post-dedupe and \
           post-durability-acknowledgement, so it counts what the event log \
           holds, not what was proposed. Beside foundCount this is the \
           per-unit yield the sizing work is judged by. Present on flows whose \
           units persist as they complete (a linking job); the tagging flow \
           reports the same fact as byCategory on its result, because its \
           annotations are built after the per-category \
           loop.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"underReported\":{\"description\":\"Present \
           only when pieces of this unit were accepted at the subdivision \
           floor while a count call said more was present. The unit completed, \
           but incompletely \226\128\148 this carries the EVIDENCE (found vs \
           counted, over how many pieces), never a judgment against any \
           expected yield. Absent means complete: genuinely absent, not \
           defaulted.\",\"type\":\"object\",\"properties\":{\"pieces\":{\"description\":\"Floor-accepted \
           pieces in this \
           unit.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"found\":{\"description\":\"Annotations \
           extraction did find on those pieces \226\128\148 every span \
           write-time-verified.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"counted\":{\"description\":\"Mentions \
           the count calls reported across those pieces (approximate by \
           nature).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"pieces\",\"found\",\"counted\"]}},\"required\":[\"value\",\"foundCount\"]}}},\"required\":[\"percentage\"]},\"JobProgressAnalyzing\":{\"description\":\"Analyzing \
           the \
           content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing\"]}},\"required\":[\"code\"]},\"JobProgressAnalyzingTags\":{\"description\":\"Analyzing \
           the content against the tag \
           schema.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing-tags\"]}},\"required\":[\"code\"]},\"JobProgressCompleteCreated\":{\"description\":\"Terminal \
           success \
           summary.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-created\"]},\"count\":{\"description\":\"How \
           many annotations were \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"motivation\":{\"$ref\":\"#/$defs/Motivation\",\"description\":\"The \
           motivation of the job, and so of what it created. A client words it \
           in its own \
           language.\"}},\"required\":[\"code\",\"count\",\"motivation\"]},\"JobProgressCompleteGenerated\":{\"description\":\"That \
           a generation is written. Which resource it is, the job says once it \
           is complete. `truncated` is the same bit `YieldJobDone.truncated` \
           carries.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-generated\"]},\"truncated\":{\"description\":\"True \
           when the work stopped at its length limit: the resource is cut off, \
           not \
           complete.\",\"type\":\"boolean\"}},\"required\":[\"code\",\"truncated\"]},\"JobProgressCreatingAnnotations\":{\"description\":\"Writing \
           detected annotations back to the \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-annotations\"]},\"count\":{\"description\":\"How \
           many annotations are being \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressCreatingResource\":{\"description\":\"Writing \
           the generated \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-resource\"]}},\"required\":[\"code\"]},\"JobProgressCreatingTagAnnotations\":{\"description\":\"Writing \
           detected tag annotations back to the \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-tag-annotations\"]},\"count\":{\"description\":\"How \
           many annotations are being \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressDetectingEntities\":{\"description\":\"Entity \
           detection, one entity type at a \
           time.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"detecting-entities\"]},\"entityType\":{\"description\":\"Entity \
           type currently being \
           detected\",\"type\":\"string\"}},\"required\":[\"code\",\"entityType\"]},\"JobProgressGeneratingResource\":{\"description\":\"The \
           resource is being \
           generated.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"generating-resource\"]}},\"required\":[\"code\"]},\"JobProgressLoading\":{\"description\":\"Loading \
           the resource \
           content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"loading\"]}},\"required\":[\"code\"]},\"JobProgressMessage\":{\"description\":\"What \
           a running job is doing right now, as a code plus typed params \
           \226\128\148 never a prose sentence. The producer reports what \
           happened; each client renders it in the user's language (react-ui \
           from its translations, the Go launcher from its English map). One \
           named schema per code, discriminated on `code`, so generated \
           clients get typed variants and copy-map completeness is statically \
           checkable. The vocabulary is every report Xynolog's worker makes \
           (contract/WORKER-SERVICE.md, D16 to D19, Y8 and W11); extending it \
           means adding a named variant here and copy in every client, gated \
           by the locale-completeness \
           check.\",\"oneOf\":[{\"$ref\":\"#/$defs/JobProgressLoading\"},{\"$ref\":\"#/$defs/JobProgressAnalyzing\"},{\"$ref\":\"#/$defs/JobProgressAnalyzingTags\"},{\"$ref\":\"#/$defs/JobProgressGeneratingResource\"},{\"$ref\":\"#/$defs/JobProgressCreatingResource\"},{\"$ref\":\"#/$defs/JobProgressCompleteGenerated\"},{\"$ref\":\"#/$defs/JobProgressDetectingEntities\"},{\"$ref\":\"#/$defs/JobProgressCreatingAnnotations\"},{\"$ref\":\"#/$defs/JobProgressCreatingTagAnnotations\"},{\"$ref\":\"#/$defs/JobProgressCompleteCreated\"}],\"discriminator\":{\"propertyName\":\"code\",\"mapping\":{\"loading\":\"#/$defs/JobProgressLoading\",\"analyzing\":\"#/$defs/JobProgressAnalyzing\",\"analyzing-tags\":\"#/$defs/JobProgressAnalyzingTags\",\"generating-resource\":\"#/$defs/JobProgressGeneratingResource\",\"creating-resource\":\"#/$defs/JobProgressCreatingResource\",\"complete-generated\":\"#/$defs/JobProgressCompleteGenerated\",\"detecting-entities\":\"#/$defs/JobProgressDetectingEntities\",\"creating-annotations\":\"#/$defs/JobProgressCreatingAnnotations\",\"creating-tag-annotations\":\"#/$defs/JobProgressCreatingTagAnnotations\",\"complete-created\":\"#/$defs/JobProgressCompleteCreated\"}}},\"JobResult\":{\"description\":\"What \
           the holder of a job says of it once it is done: a `mark` job's \
           counts, how a `yield` job's resource was written or what became of \
           the anchored text it was to add, or a decline from any. A result \
           has no discriminant of its own: the job says which it is, and the \
           four share no member, so each is told from the others by what it \
           alone carries. What was made is no part of it: the record says that \
           (JobMade).\",\"oneOf\":[{\"$ref\":\"#/$defs/MarkJobDone\"},{\"$ref\":\"#/$defs/YieldJobDone\"},{\"$ref\":\"#/$defs/AnchoredTextJobDone\"},{\"$ref\":\"#/$defs/JobDeclined\"}]},\"JobRule\":{\"description\":\"A \
           rule by which the Steward asks for jobs, by its name in \
           definitions/tables/steward/rules.ml. `resource-text`: every \
           resource that is not archived has its \
           text.\",\"type\":\"string\",\"enum\":[\"resource-text\"]},\"JobStopRequested\":{\"description\":\"That \
           somebody asked for a job to be stopped. Of a job that is held it is \
           a request: its holder ends it. The first that asked is \
           kept.\",\"type\":\"object\",\"properties\":{\"by\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever asked.\"},\"at\":{\"description\":\"When, as an ISO \
           8601 \
           timestamp.\",\"type\":\"string\"}},\"required\":[\"by\",\"at\"],\"additionalProperties\":false},\"JobStoredProgress\":{\"description\":\"How \
           far an attempt at a job got: the last JobProgress its holder \
           reported, or an empty object where they reported \
           none.\",\"anyOf\":[{\"$ref\":\"#/$defs/JobProgress\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobType\":{\"description\":\"What \
           a job does, as the verb that asks for it: `mark` annotates a \
           resource, `yield` makes one, or makes the anchored text of one. A \
           job description is its `jobType` and the parameters that verb \
           takes; a `mark` job's parameters state its motivation, and a \
           `yield` job's what it \
           yields.\",\"type\":\"string\",\"enum\":[\"mark\",\"yield\"]},\"MarkJobDone\":{\"description\":\"What \
           a `mark` job reports when it has done its work, whatever its \
           motivation. How many annotations were made is no part of it: the \
           record says \
           that.\",\"type\":\"object\",\"properties\":{\"found\":{\"description\":\"How \
           many annotations were proposed, before any was checked against the \
           text.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"How \
           many of the proposed could not be anchored in the text. Absent \
           means \
           none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"byCategory\":{\"description\":\"The \
           annotations persisted per category. A tagging job's; absent from \
           every \
           other.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"underReportedPieces\":{\"description\":\"Total \
           floor-accepted under-reported pieces across the job's units. Absent \
           means none \226\128\148 the per-unit evidence rides the terminal \
           progress frame's completedItems; this keeps the result \
           self-describing without the progress \
           stream.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"uncheckedPieces\":{\"description\":\"Pieces \
           whose yield was to be checked against a count and was not: the \
           count failed, was cut off, or answered no count. What they found \
           was kept unchecked. Absent means none: every piece that was to be \
           checked was. A job whose provider checks no yield has \
           none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"found\"],\"additionalProperties\":false},\"Motivation\":{\"description\":\"Xynolog-supported \
           W3C Web Annotation motivations - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceMade\":{\"description\":\"What \
           a job made that makes a \
           resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           resource.\"},\"resourceName\":{\"description\":\"What it is \
           called.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"resourceName\"],\"additionalProperties\":false},\"TagCategory\":{\"description\":\"A \
           single category within a tag schema (e.g. 'Issue' in IRAC, \
           'distinguished' in legal-citation-treatment). Each category carries \
           methodology-bound semantics: a name, a description, and examples \
           used in the LLM \
           prompt.\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"description\":\"A \
           structural-analysis schema (e.g. legal-irac, scientific-imrad, \
           argument-toulmin). Defines a methodology framework as an id, name, \
           description, domain hint, and an ordered list of categories. KBs \
           and their skills register schemas with the runtime registry via \
           `frame.addTagSchema(...)` at session \
           start.\",\"type\":\"object\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"description\":\"Free-form \
           domain hint (e.g. 'legal', 'scientific', 'general'). Used in the \
           LLM prompt to tune the model's analysis voice. KB authors \
           choose.\",\"type\":\"string\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]},\"UnitCursor\":{\"description\":\"The \
           furthest a single unit got, and what it had counted when it got \
           there. A unit left partway is resumed from its cursor rather than \
           redone. A finished unit keeps its cursor: `next` at the length of \
           the text, `size` the size its last piece was cut at, and its final \
           `found`, `emitted` and `errors`, so that an attempt that skips the \
           unit still counts it. A cursor never says a unit is finished, \
           wherever it stands: `completedUnits` does. A unit is an entity type \
           for a linking job, a category for a tagging job, and the job's own \
           motivation for every other \226\128\148 which is why a unit-grain \
           checkpoint alone is too coarse: those three have exactly one unit, \
           so nothing could be recorded until the whole document was \
           done.\\n\\nMERGE IS MONOTONE PER UNIT, not a union. \
           `completedUnits` is a set and converges under concurrent snapshots \
           because a set only grows; a cursor converges only if a stale \
           snapshot can never move it backward.\\n\\nIT CARRIES THE UNIT'S \
           RUNNING TALLIES TOO, and they are required. A resumed unit counts \
           only the chunks it actually runs, so without them a retry's \
           terminal record reports the remainder of the document as if it were \
           the whole \226\128\148 measured at a `found` of 19 where the \
           document yielded 25. The position and the tallies are ONE \
           observation of the same committed chunk; splitting them would let a \
           resume take the saving and still report a number nobody can \
           trust.\",\"type\":\"object\",\"properties\":{\"next\":{\"description\":\"Unicode \
           code points of the text consumed once the last COMMITTED chunk \
           completed \226\128\148 the resume position, and the length of the \
           text for a unit whose last chunk it was. Deliberately the chunk's \
           `next`, never its `at`: the checkpoint must not lead the log, so it \
           records where a chunk that is already durable ended, not where the \
           in-flight one began. Recording `at` would make a resume re-run the \
           chunk it already paid \
           for.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"size\":{\"description\":\"The \
           token size that last committed chunk was cut at \226\128\148 the \
           calibration the attempt paid for over the chunks before it. A \
           resume seeds from this and then takes ONE adaptive step, as if the \
           last outcome were a failure, which it was: the job died. Seeding \
           alone would re-cut the failing piece identically; opening at the \
           default would discard the \
           calibration.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"found\":{\"description\":\"Items \
           detection has returned for this unit through the last committed \
           chunk \226\128\148 the numerator a resumed attempt continues from \
           rather than restarting at zero. Counts what was proposed, before \
           dedupe.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"emitted\":{\"description\":\"Annotations \
           actually committed for this unit through the last committed chunk, \
           after dedupe. With `found` and `errors` it is what the job's \
           terminal result reports, so a resumed unit seeds all three and its \
           record describes the whole document rather than one attempt's \
           share.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"Items \
           detection returned for this unit through the last committed chunk \
           that could not be anchored in the text. Carried with the other two \
           tallies so that a resumed job reports the whole document's, and not \
           only its last \
           attempt's.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"next\",\"size\",\"found\",\"emitted\",\"errors\"]},\"UserId\":{\"description\":\"The \
           identity of whoever did something, a person or a software agent \
           alike: a DID (`did:web:<domain>:users:<subject>`, \
           `did:web:<domain>:agents:<subject>`), with no whitespace in it. \
           Never a name, an address, or a row in a table. What follows `did:` \
           is not constrained further: a subject is the issuer's, \
           percent-encoded, and that encoding leaves some punctuation as it \
           is.\",\"type\":\"string\",\"pattern\":\"^did:\\\\S+$\"},\"YieldJobDone\":{\"description\":\"What \
           a `yield` job that yields a resource reports when it has made it. \
           Which resource that is, is no part of it: the record says \
           that.\",\"type\":\"object\",\"properties\":{\"truncated\":{\"description\":\"True \
           when the work stopped at its length limit: the resource is cut off, \
           not complete. Required, because whoever made it always knows: \
           software that a model wrote it for, by the provider's stopReason \
           ('max_tokens' \226\134\146 \
           true).\",\"type\":\"boolean\"},\"citations\":{\"description\":\"The \
           citations made: the annotations committed on the generated \
           resource, each linking a claim to what it cites. 0 when the job did \
           not ask for \
           `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"citationsDropped\":{\"description\":\"The \
           citations written in the document uploaded that were not made, \
           whatever the reason: a source the context did not show, a claim \
           that could not be placed in the document, or a source the claim had \
           named already. 0 when the job did not ask for \
           `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"truncated\",\"citations\",\"citationsDropped\"],\"additionalProperties\":false}}}";
    };
    {
      name = "browse_vocabulary";
      title = "The vocabulary";
      description = "The knowledge base's entity types and tag schemas.";
      calls = [ "browse.entityTypes"; "browse.tagSchemas" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"}},\"additionalProperties\":false}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"tagSchemas\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/TagSchema\"}}},\"required\":[\"entityTypes\",\"tagSchemas\"],\"additionalProperties\":false,\"$defs\":{\"TagCategory\":{\"description\":\"A \
           single category within a tag schema (e.g. 'Issue' in IRAC, \
           'distinguished' in legal-citation-treatment). Each category carries \
           methodology-bound semantics: a name, a description, and examples \
           used in the LLM \
           prompt.\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"description\":\"A \
           structural-analysis schema (e.g. legal-irac, scientific-imrad, \
           argument-toulmin). Defines a methodology framework as an id, name, \
           description, domain hint, and an ordered list of categories. KBs \
           and their skills register schemas with the runtime registry via \
           `frame.addTagSchema(...)` at session \
           start.\",\"type\":\"object\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"description\":\"Free-form \
           domain hint (e.g. 'legal', 'scientific', 'general'). Used in the \
           LLM prompt to tune the model's analysis voice. KB authors \
           choose.\",\"type\":\"string\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]}}}";
    };
    {
      name = "frame_entity_types";
      title = "Add entity types";
      description =
        "Add entity types to the knowledge base's vocabulary. The answer says \
         which were new (`added`), and which the vocabulary had already \
         (`alreadyThere`).";
      calls = [ "frame.addEntityTypes" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"entityTypes\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"entityTypes\"],\"additionalProperties\":false}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"added\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"alreadyThere\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"added\",\"alreadyThere\"],\"additionalProperties\":false}";
    };
    {
      name = "frame_tag_schema";
      title = "Add a tag schema";
      description =
        "Add a tag schema, its categories with it, to the knowledge base's \
         vocabulary, in place of the one with its id. The answer's `changed` \
         is false when the vocabulary had an equal one already.";
      calls = [ "frame.addTagSchema" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"schema\":{\"$ref\":\"#/$defs/TagSchema\"}},\"required\":[\"schema\"],\"additionalProperties\":false,\"$defs\":{\"TagCategory\":{\"description\":\"A \
         single category within a tag schema (e.g. 'Issue' in IRAC, \
         'distinguished' in legal-citation-treatment). Each category carries \
         methodology-bound semantics: a name, a description, and examples used \
         in the LLM \
         prompt.\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"description\":\"A \
         structural-analysis schema (e.g. legal-irac, scientific-imrad, \
         argument-toulmin). Defines a methodology framework as an id, name, \
         description, domain hint, and an ordered list of categories. KBs and \
         their skills register schemas with the runtime registry via \
         `frame.addTagSchema(...)` at session \
         start.\",\"type\":\"object\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"description\":\"Free-form \
         domain hint (e.g. 'legal', 'scientific', 'general'). Used in the LLM \
         prompt to tune the model's analysis voice. KB authors \
         choose.\",\"type\":\"string\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]}}}";
      output =
        Some
          "{\"description\":\"What the command did to the KB's \
           vocabulary.\",\"type\":\"object\",\"properties\":{\"changed\":{\"description\":\"Whether \
           the vocabulary changed. False when it had the entity type, or an \
           equal tag schema under the same id: nothing was recorded, and no \
           event follows.\",\"type\":\"boolean\"}},\"required\":[\"changed\"]}";
    };
    {
      name = "job_status";
      title = "A job's status";
      description =
        "Where a job stands, as an MCP task would say it: working (with its \
         last progress), completed (with what was made for it, and its \
         holder's account), or cancelled. A job that failed answers as an \
         error with its holder's words. A job that is not the caller's, or \
         that the queue no longer keeps, is unknown.";
      calls = [ "job.status"; "auth.me" ];
      read_only = true;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"jobId\":{\"$ref\":\"#/$defs/JobId\"}},\"required\":[\"jobId\"],\"additionalProperties\":false,\"$defs\":{\"JobId\":{\"description\":\"A \
         job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
         `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a \
         URL and one name in a file system, and it is held to that wherever it \
         enters: a gateway refuses a payload that carries anything else. How \
         one is made is no part of the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"jobId\":{\"$ref\":\"#/$defs/JobId\"},\"status\":{\"type\":\"string\",\"enum\":[\"working\",\"completed\",\"cancelled\"]},\"statusMessage\":{\"description\":\"The \
           job's last \
           progress.\",\"type\":\"string\"},\"made\":{\"$ref\":\"#/$defs/JobMade\"},\"result\":{\"$ref\":\"#/$defs/JobResult\"}},\"required\":[\"jobId\",\"status\"],\"additionalProperties\":false,\"$defs\":{\"AnchoredTextJobDone\":{\"description\":\"What \
           a `yield` job that yields an anchored text reports, where it read a \
           text or added nothing. Where the resource has no text to read, that \
           is added as a decline, and the job reports \
           JobDeclined.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"What \
           became of the text. `added`: the content has it. The rest say why \
           nothing was added. `other-media-type`: the resource has no display, \
           or one that is not of the job's `mediaType`. `already-there`: the \
           content has an anchored text, and the job does not name it as the \
           one to replace. `content-unrecorded`: the display's file holds \
           bytes the record does not say it has, as when new content was saved \
           there and is not recorded \
           yet.\",\"type\":\"string\",\"enum\":[\"added\",\"other-media-type\",\"already-there\",\"content-unrecorded\"]},\"contentChecksum\":{\"description\":\"The \
           content this is about, on a job that was to add a resource's \
           anchored text: the checksum of the bytes the job read, or, where it \
           read none, of the display's by the record. Absent where the record \
           has none to name, since the resource has no display or its file \
           holds bytes the record does not say it has; and on any other \
           job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnchoredTextMade\":{\"description\":\"What \
           a job made that makes a resource's anchored \
           text.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"The \
           checksum of the text that was added for the job, or of the decline \
           that says there is none, whatever became of it \
           since.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnnotationsMade\":{\"description\":\"What \
           a job made that annotates a \
           resource.\",\"type\":\"object\",\"properties\":{\"annotations\":{\"description\":\"How \
           many annotations were added for the job and are still there. One \
           that was there already was not added for it, so a job asked for \
           twice makes none the second \
           time.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"annotations\"],\"additionalProperties\":false},\"JobDeclined\":{\"description\":\"Result \
           of a job that completed without doing its work because the resource \
           could not be read. Distinct from a failure: nothing went wrong, \
           there was simply no text to work with \226\128\148 an encrypted or \
           damaged PDF, a scan whose text could not be recognized, or a \
           document that yielded nothing. A job that was to add a resource's \
           anchored text completes so when there is none to add, and the \
           decline is added in its place. The reasons are the extraction \
           vocabulary the Smelter reports on `smelt:settled`, MINUS \
           `no-extractor`: a media type that can never yield text (a zip, an \
           image) is a bad request rather than a decline, so a worker asked to \
           detect over one throws and the job fails. Everything here is a \
           resource-specific outcome \226\128\148 the same media type would \
           have succeeded on a different \
           document.\",\"type\":\"object\",\"properties\":{\"declined\":{\"description\":\"Always \
           true. It is what tells a decline from the result of a job that did \
           its work, which never carries \
           it.\",\"type\":\"boolean\",\"enum\":[true]},\"reason\":{\"description\":\"Why \
           the resource could not be read. A CODE, not a sentence: the client \
           owns the wording, so a browser renders it in the user's language \
           and the CLI renders English terminal copy from the same value. A \
           prose `message` composed server-side would be English \
           everywhere.\",\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\",\"language-not-taken\",\"empty\"]},\"contentChecksum\":{\"description\":\"The \
           content this is about, on a job that was to add a resource's \
           anchored text: the checksum of the bytes the job read, or, where it \
           read none, of the display's by the record. Absent where the record \
           has none to name, since the resource has no display or its file \
           holds bytes the record does not say it has; and on any other \
           job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"declined\",\"reason\"],\"additionalProperties\":false},\"JobId\":{\"description\":\"A \
           job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
           `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a \
           URL and one name in a file system, and it is held to that wherever \
           it enters: a gateway refuses a payload that carries anything else. \
           How one is made is no part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"JobMade\":{\"description\":\"What \
           was made for a job, by the record and by nobody's word. It has no \
           discriminant of its own: the job beside it says what it makes, and \
           the three share no \
           member.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationsMade\"},{\"$ref\":\"#/$defs/ResourceMade\"},{\"$ref\":\"#/$defs/AnchoredTextMade\"}]},\"JobResult\":{\"description\":\"What \
           the holder of a job says of it once it is done: a `mark` job's \
           counts, how a `yield` job's resource was written or what became of \
           the anchored text it was to add, or a decline from any. A result \
           has no discriminant of its own: the job says which it is, and the \
           four share no member, so each is told from the others by what it \
           alone carries. What was made is no part of it: the record says that \
           (JobMade).\",\"oneOf\":[{\"$ref\":\"#/$defs/MarkJobDone\"},{\"$ref\":\"#/$defs/YieldJobDone\"},{\"$ref\":\"#/$defs/AnchoredTextJobDone\"},{\"$ref\":\"#/$defs/JobDeclined\"}]},\"MarkJobDone\":{\"description\":\"What \
           a `mark` job reports when it has done its work, whatever its \
           motivation. How many annotations were made is no part of it: the \
           record says \
           that.\",\"type\":\"object\",\"properties\":{\"found\":{\"description\":\"How \
           many annotations were proposed, before any was checked against the \
           text.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"How \
           many of the proposed could not be anchored in the text. Absent \
           means \
           none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"byCategory\":{\"description\":\"The \
           annotations persisted per category. A tagging job's; absent from \
           every \
           other.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"underReportedPieces\":{\"description\":\"Total \
           floor-accepted under-reported pieces across the job's units. Absent \
           means none \226\128\148 the per-unit evidence rides the terminal \
           progress frame's completedItems; this keeps the result \
           self-describing without the progress \
           stream.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"uncheckedPieces\":{\"description\":\"Pieces \
           whose yield was to be checked against a count and was not: the \
           count failed, was cut off, or answered no count. What they found \
           was kept unchecked. Absent means none: every piece that was to be \
           checked was. A job whose provider checks no yield has \
           none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"found\"],\"additionalProperties\":false},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceMade\":{\"description\":\"What \
           a job made that makes a \
           resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           resource.\"},\"resourceName\":{\"description\":\"What it is \
           called.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"resourceName\"],\"additionalProperties\":false},\"YieldJobDone\":{\"description\":\"What \
           a `yield` job that yields a resource reports when it has made it. \
           Which resource that is, is no part of it: the record says \
           that.\",\"type\":\"object\",\"properties\":{\"truncated\":{\"description\":\"True \
           when the work stopped at its length limit: the resource is cut off, \
           not complete. Required, because whoever made it always knows: \
           software that a model wrote it for, by the provider's stopReason \
           ('max_tokens' \226\134\146 \
           true).\",\"type\":\"boolean\"},\"citations\":{\"description\":\"The \
           citations made: the annotations committed on the generated \
           resource, each linking a claim to what it cites. 0 when the job did \
           not ask for \
           `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"citationsDropped\":{\"description\":\"The \
           citations written in the document uploaded that were not made, \
           whatever the reason: a source the context did not show, a claim \
           that could not be placed in the document, or a source the claim had \
           named already. 0 when the job did not ask for \
           `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"truncated\",\"citations\",\"citationsDropped\"],\"additionalProperties\":false}}}";
    };
    {
      name = "job_cancel";
      title = "Cancel a job";
      description =
        "Ask for a job to be stopped: one that waits is cancelled at once, and \
         one that is held when its holder stops. `accepted` is whether that is \
         asked for now, and the job beside it says whether the work has \
         stopped.";
      calls = [ "job.status"; "auth.me"; "job.cancel" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"jobId\":{\"$ref\":\"#/$defs/JobId\"}},\"required\":[\"jobId\"],\"additionalProperties\":false,\"$defs\":{\"JobId\":{\"description\":\"A \
         job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
         `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a \
         URL and one name in a file system, and it is held to that wherever it \
         enters: a gateway refuses a payload that carries anything else. How \
         one is made is no part of the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"accepted\":{\"type\":\"boolean\"},\"job\":{\"$ref\":\"#/$defs/Job\"}},\"required\":[\"accepted\",\"job\"],\"additionalProperties\":false,\"$defs\":{\"AnchoredTextJobDone\":{\"description\":\"What \
           a `yield` job that yields an anchored text reports, where it read a \
           text or added nothing. Where the resource has no text to read, that \
           is added as a decline, and the job reports \
           JobDeclined.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"What \
           became of the text. `added`: the content has it. The rest say why \
           nothing was added. `other-media-type`: the resource has no display, \
           or one that is not of the job's `mediaType`. `already-there`: the \
           content has an anchored text, and the job does not name it as the \
           one to replace. `content-unrecorded`: the display's file holds \
           bytes the record does not say it has, as when new content was saved \
           there and is not recorded \
           yet.\",\"type\":\"string\",\"enum\":[\"added\",\"other-media-type\",\"already-there\",\"content-unrecorded\"]},\"contentChecksum\":{\"description\":\"The \
           content this is about, on a job that was to add a resource's \
           anchored text: the checksum of the bytes the job read, or, where it \
           read none, of the display's by the record. Absent where the record \
           has none to name, since the resource has no display or its file \
           holds bytes the record does not say it has; and on any other \
           job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnchoredTextMade\":{\"description\":\"What \
           a job made that makes a resource's anchored \
           text.\",\"type\":\"object\",\"properties\":{\"anchoredText\":{\"description\":\"The \
           checksum of the text that was added for the job, or of the decline \
           that says there is none, whatever became of it \
           since.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"anchoredText\"],\"additionalProperties\":false},\"AnnotationId\":{\"description\":\"An \
           annotation's id: a name, never the annotation's URI. 1 to 128 of \
           the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
           `_` and `-`. It is one segment of a URL and one name in a file \
           system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"AnnotationsMade\":{\"description\":\"What \
           a job made that annotates a \
           resource.\",\"type\":\"object\",\"properties\":{\"annotations\":{\"description\":\"How \
           many annotations were added for the job and are still there. One \
           that was there already was not added for it, so a job asked for \
           twice makes none the second \
           time.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"annotations\"],\"additionalProperties\":false},\"FailureClass\":{\"description\":\"The \
           class of a job's failure, stated by its holder, where the failure \
           is still typed: at the gateway it is already text, and classing a \
           failure by its text is what this exists to avoid. Each value is a \
           claim. 'transient': nothing about the request was judged (the \
           worker's own bound ran out, the provider said not now), so another \
           attempt may succeed. 'deterministic': the same request cannot \
           succeed on a second attempt. 'withheld': the model's provider had \
           the request and withheld its answer, by a refusal or a content \
           filter, and the same request is withheld again; nothing broke. A \
           'deterministic' or a 'withheld' failure is not retried, whatever \
           retry budget is left. ABSENT means the failure was not classified, \
           which is not the claim 'transient' makes; it is retried as a \
           transient one is. Only a failure known to be deterministic or \
           withheld is called so: calling a transient failure either one \
           halves reliability, where the reverse costs one wasted \
           attempt.\",\"type\":\"string\",\"enum\":[\"transient\",\"deterministic\",\"withheld\"]},\"Job\":{\"description\":\"A \
           job as the dispatcher holds it, and as everybody is given it: \
           stored, answered, listed and announced alike, so that one \
           `metadata.revision` is one job. Its `status` decides what else it \
           says. What a job that yields a resource is to make it from, its \
           `context`, is never in it: it stands beside the job where the queue \
           stores it, in a JobRecord, and where whoever holds it is given it \
           (`job:take-ok`, \
           `job:claimed`).\",\"oneOf\":[{\"$ref\":\"#/$defs/JobPending\"},{\"$ref\":\"#/$defs/JobRunning\"},{\"$ref\":\"#/$defs/JobComplete\"},{\"$ref\":\"#/$defs/JobFailed\"},{\"$ref\":\"#/$defs/JobCancelled\"}],\"discriminator\":{\"propertyName\":\"status\",\"mapping\":{\"pending\":\"#/$defs/JobPending\",\"running\":\"#/$defs/JobRunning\",\"complete\":\"#/$defs/JobComplete\",\"failed\":\"#/$defs/JobFailed\",\"cancelled\":\"#/$defs/JobCancelled\"}}},\"JobAttempt\":{\"description\":\"One \
           time that somebody took a job, counted from 1 by the dispatcher. It \
           is open from when they took it until they gave the job back or said \
           how it ended. A job that is taken again is in a new attempt, \
           whoever takes \
           it.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"JobCancelled\":{\"description\":\"A \
           job that stopped because somebody asked: before anybody took it, or \
           once its holder let go of it. Who stopped is its `holder`, and who \
           asked is in \
           `cancelRequested`.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"cancelled\"]},\"metadata\":{\"$ref\":\"#/$defs/JobMetadata\"},\"params\":{\"$ref\":\"#/$defs/JobParams\"},\"attempt\":{\"$ref\":\"#/$defs/JobAttempt\",\"description\":\"Which \
           it \
           is.\"},\"holder\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever took the \
           job.\"},\"startedAt\":{\"description\":\"When they took it, as an \
           ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"progress\":{\"$ref\":\"#/$defs/JobStoredProgress\"},\"completedAt\":{\"description\":\"When \
           it stopped, as an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"cancelRequested\":{\"$ref\":\"#/$defs/JobStopRequested\"},\"made\":{\"$ref\":\"#/$defs/JobMade\",\"description\":\"What \
           was made for the job, by the record. Absent when a job that makes a \
           resource or a text made \
           none.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\",\"cancelRequested\"],\"additionalProperties\":false,\"oneOf\":[{\"required\":[\"attempt\",\"holder\",\"startedAt\",\"progress\"]},{\"not\":{\"anyOf\":[{\"required\":[\"attempt\"]},{\"required\":[\"holder\"]},{\"required\":[\"startedAt\"]},{\"required\":[\"progress\"]}]}}]},\"JobComplete\":{\"description\":\"A \
           job that is done, by its holder's \
           word.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"complete\"]},\"metadata\":{\"$ref\":\"#/$defs/JobMetadata\"},\"params\":{\"$ref\":\"#/$defs/JobParams\"},\"attempt\":{\"$ref\":\"#/$defs/JobAttempt\",\"description\":\"Which \
           it \
           is.\"},\"holder\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever took the \
           job.\"},\"startedAt\":{\"description\":\"When they took it, as an \
           ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"progress\":{\"$ref\":\"#/$defs/JobStoredProgress\"},\"completedAt\":{\"description\":\"When \
           it ended, as an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"cancelRequested\":{\"$ref\":\"#/$defs/JobStopRequested\"},\"made\":{\"$ref\":\"#/$defs/JobMade\",\"description\":\"What \
           was made for the job, by the record. Absent when a job that makes a \
           resource or a text made \
           none.\"},\"result\":{\"$ref\":\"#/$defs/JobResult\",\"description\":\"The \
           holder's own account of the work. Absent when they gave \
           none.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"attempt\",\"holder\",\"startedAt\",\"progress\",\"completedAt\"],\"additionalProperties\":false},\"JobDeclined\":{\"description\":\"Result \
           of a job that completed without doing its work because the resource \
           could not be read. Distinct from a failure: nothing went wrong, \
           there was simply no text to work with \226\128\148 an encrypted or \
           damaged PDF, a scan whose text could not be recognized, or a \
           document that yielded nothing. A job that was to add a resource's \
           anchored text completes so when there is none to add, and the \
           decline is added in its place. The reasons are the extraction \
           vocabulary the Smelter reports on `smelt:settled`, MINUS \
           `no-extractor`: a media type that can never yield text (a zip, an \
           image) is a bad request rather than a decline, so a worker asked to \
           detect over one throws and the job fails. Everything here is a \
           resource-specific outcome \226\128\148 the same media type would \
           have succeeded on a different \
           document.\",\"type\":\"object\",\"properties\":{\"declined\":{\"description\":\"Always \
           true. It is what tells a decline from the result of a job that did \
           its work, which never carries \
           it.\",\"type\":\"boolean\",\"enum\":[true]},\"reason\":{\"description\":\"Why \
           the resource could not be read. A CODE, not a sentence: the client \
           owns the wording, so a browser renders it in the user's language \
           and the CLI renders English terminal copy from the same value. A \
           prose `message` composed server-side would be English \
           everywhere.\",\"type\":\"string\",\"enum\":[\"no-text-layer\",\"encrypted\",\"corrupt\",\"too-large\",\"language-not-taken\",\"empty\"]},\"contentChecksum\":{\"description\":\"The \
           content this is about, on a job that was to add a resource's \
           anchored text: the checksum of the bytes the job read, or, where it \
           read none, of the display's by the record. Absent where the record \
           has none to name, since the resource has no display or its file \
           holds bytes the record does not say it has; and on any other \
           job.\",\"type\":\"string\",\"pattern\":\"^[0-9a-f]{64}$\"}},\"required\":[\"declined\",\"reason\"],\"additionalProperties\":false},\"JobError\":{\"description\":\"What \
           went wrong with a job, in words, for whoever asked for it. A client \
           that has more to say cuts it to \
           this.\",\"type\":\"string\",\"minLength\":1,\"maxLength\":2000},\"JobFailed\":{\"description\":\"A \
           job that failed and is not tried again. One that nobody took is one \
           whose resource the knowledge base does not \
           have.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"failed\"]},\"metadata\":{\"$ref\":\"#/$defs/JobMetadata\"},\"params\":{\"$ref\":\"#/$defs/JobParams\"},\"attempt\":{\"$ref\":\"#/$defs/JobAttempt\",\"description\":\"Which \
           it \
           is.\"},\"holder\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever took the \
           job.\"},\"startedAt\":{\"description\":\"When they took it, as an \
           ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"progress\":{\"$ref\":\"#/$defs/JobStoredProgress\"},\"completedAt\":{\"description\":\"When \
           it failed, as an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"cancelRequested\":{\"$ref\":\"#/$defs/JobStopRequested\"},\"made\":{\"$ref\":\"#/$defs/JobMade\",\"description\":\"What \
           was made for the job, by the record. Absent when a job that makes a \
           resource or a text made \
           none.\"},\"error\":{\"$ref\":\"#/$defs/JobError\"},\"failureClass\":{\"$ref\":\"#/$defs/FailureClass\"}},\"required\":[\"status\",\"metadata\",\"params\",\"completedAt\",\"error\"],\"additionalProperties\":false,\"oneOf\":[{\"required\":[\"attempt\",\"holder\",\"startedAt\",\"progress\"]},{\"not\":{\"anyOf\":[{\"required\":[\"attempt\"]},{\"required\":[\"holder\"]},{\"required\":[\"startedAt\"]},{\"required\":[\"progress\"]}]}}]},\"JobId\":{\"description\":\"A \
           job's id. 1 to 128 of the letters `A`\226\128\147`Z` and \
           `a`\226\128\147`z`, the digits, `_` and `-`. It is one segment of a \
           URL and one name in a file system, and it is held to that wherever \
           it enters: a gateway refuses a payload that carries anything else. \
           How one is made is no part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"JobLastAttempt\":{\"description\":\"The \
           last time a job was taken that is over: why the job waits again, or \
           is being done again. It was given back, or it failed and is to be \
           tried once more, and then `error` says \
           why.\",\"type\":\"object\",\"properties\":{\"attempt\":{\"$ref\":\"#/$defs/JobAttempt\",\"description\":\"Which \
           it \
           was.\"},\"holder\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever held the job in \
           it.\"},\"endedAt\":{\"description\":\"When it ended, as an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"error\":{\"$ref\":\"#/$defs/JobError\",\"description\":\"What \
           went wrong. Absent when the job was given \
           back.\"},\"failureClass\":{\"$ref\":\"#/$defs/FailureClass\"}},\"required\":[\"attempt\",\"holder\",\"endedAt\"],\"additionalProperties\":false},\"JobMade\":{\"description\":\"What \
           was made for a job, by the record and by nobody's word. It has no \
           discriminant of its own: the job beside it says what it makes, and \
           the three share no \
           member.\",\"oneOf\":[{\"$ref\":\"#/$defs/AnnotationsMade\"},{\"$ref\":\"#/$defs/ResourceMade\"},{\"$ref\":\"#/$defs/AnchoredTextMade\"}]},\"JobMetadata\":{\"description\":\"What \
           the dispatcher records about a job beside its parameters. \
           `completedUnits` and `unitCursors` appear once a worker has \
           checkpointed. `retryCount` counts the times the queue has put the \
           job back to pending after a failure it classes as \
           transient.\",\"type\":\"object\",\"properties\":{\"id\":{\"$ref\":\"#/$defs/JobId\",\"description\":\"The \
           job's id: `job-` followed by 32 lowercase hex digits, which are \
           derived from what is asked for: by \
           definitions/tables/jobs/id_cases.ml where somebody asked for the \
           job, and by definitions/tables/steward/id_cases.ml where a `rule` \
           did.\"},\"type\":{\"$ref\":\"#/$defs/JobType\"},\"userId\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever the job is for: the principal whose `job:create` \
           created it, or, where a `rule` asked for it, whom that rule says it \
           is \
           for.\"},\"rule\":{\"$ref\":\"#/$defs/JobRule\",\"description\":\"The \
           rule that asked for the job. Absent where somebody asked for \
           it.\"},\"askedOf\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of the one principal who may take the job: it was asked of them \
           by name. Absent: anybody \
           may.\"},\"created\":{\"description\":\"When the job was created, as \
           an ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"revision\":{\"description\":\"How \
           many times the job has been written: 1 when it is created, and one \
           more at every write after. Of two copies of a job, the one with the \
           higher revision is the later, whichever arrived \
           last.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"retryCount\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"maxRetries\":{\"description\":\"How \
           many transient failures the queue retries, which \
           definitions/tables/jobs/budgets.ml states for each kind of \
           job.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedUnits\":{\"description\":\"The \
           units a worker has finished, merged across checkpoints and failures \
           as a \
           set.\",\"type\":\"array\",\"items\":{\"type\":\"string\"}},\"unitCursors\":{\"description\":\"The \
           furthest each unit begun got, keyed by unit, with what it had \
           counted there. A finished unit keeps its cursor: where it ended, \
           and its final \
           counts.\",\"type\":\"object\",\"additionalProperties\":{\"$ref\":\"#/$defs/UnitCursor\"}}},\"required\":[\"id\",\"type\",\"userId\",\"created\",\"revision\",\"retryCount\",\"maxRetries\"],\"additionalProperties\":false},\"JobParams\":{\"description\":\"A \
           job's parameters, as everybody is told them: those of its \
           JobDescription, but for the `context` a job makes a resource from, \
           which its holder alone is given; and what the dispatcher adds. It \
           adds `resourceId`, the resource the job is about: the one the \
           description names, or, for a job that yields a resource, the one \
           its context focuses on. For a `yield` job whose context focuses on \
           an annotation it adds `annotationId`, that annotation's id. For a \
           tagging job it adds `schema`, the tag schema its `schemaId` names, \
           so that whoever holds the job needs no registry. Nothing else the \
           asker sent is changed or \
           removed.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\",\"description\":\"The \
           annotation a `yield` job's context focuses on: the reference the \
           resource is generated for. Absent when the context focuses on a \
           resource, and from every job that has no \
           context.\"},\"schema\":{\"$ref\":\"#/$defs/TagSchema\",\"description\":\"The \
           tag schema a tagging job's `schemaId` names, as the knowledge base \
           registered it when the job was created. On a tagging job, and on no \
           other.\"}},\"required\":[\"resourceId\"],\"additionalProperties\":true},\"JobPending\":{\"description\":\"A \
           job that waits for somebody to take \
           it.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"pending\"]},\"metadata\":{\"$ref\":\"#/$defs/JobMetadata\"},\"params\":{\"$ref\":\"#/$defs/JobParams\"},\"lastAttempt\":{\"$ref\":\"#/$defs/JobLastAttempt\",\"description\":\"Absent \
           while nobody has taken the job \
           before.\"}},\"required\":[\"status\",\"metadata\",\"params\"],\"additionalProperties\":false},\"JobProgress\":{\"description\":\"Progress \
           report from a running job. The required field is `percentage`; \
           `message` carries the coded phase and the rest are optional \
           job-shape fields. This is the single progress shape for every job \
           type \226\128\148 annotation workers and generation alike. That the \
           work is over is no progress: `job:settle` says that. A flow that \
           iterates a user-chosen list (entity types for references, \
           categories for tags) reports its position as one \
           `current`/`processed`/`total` triple, the same shape for both, so a \
           client never needs to know which flow it is \
           drawing.\",\"type\":\"object\",\"properties\":{\"percentage\":{\"description\":\"Completion \
           percentage \
           (0-100)\",\"type\":\"number\"},\"message\":{\"$ref\":\"#/$defs/JobProgressMessage\",\"description\":\"What \
           the job is doing right now, as a code plus typed params; the client \
           renders the sentence. Optional: pure percentage heartbeats carry \
           none, and consumers render nothing message-shaped when it is \
           absent.\"},\"current\":{\"description\":\"What the run is working \
           on right now. `kind` is a CODE the client renders a localized name \
           for; `value` is KB data (an entity type, a tag category) shown \
           verbatim. Absent on flows that iterate nothing, such as \
           generation.\",\"type\":\"object\",\"properties\":{\"kind\":{\"description\":\"What \
           sort of thing `value` is. Adding a variant means adding client copy \
           for it in every \
           locale.\",\"type\":\"string\",\"enum\":[\"entity-type\",\"category\"]},\"value\":{\"description\":\"The \
           item itself, shown verbatim and never \
           translated.\",\"type\":\"string\"}},\"required\":[\"kind\",\"value\"]},\"processed\":{\"description\":\"Items \
           completed so far, zero-based \226\128\148 the item in `current` is \
           the one after these. Paired with \
           `total`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"total\":{\"description\":\"Items \
           this run will process in \
           all.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesFound\":{\"description\":\"Entities \
           found so far (a linking \
           job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesExpected\":{\"description\":\"Cumulative \
           mentions the count-verifier priced across the pieces accepted so \
           far \226\128\148 the denominator for a real progress bar (found of \
           ~expected). Approximate by nature (the count saturates on very \
           large pieces) and monotonically growing within a run. ABSENT when \
           the provider does not verify detection yield, or before any piece \
           has been priced: no claim, never \
           zero.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"entitiesEmitted\":{\"description\":\"Annotations \
           emitted so far (a linking \
           job)\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"completedItems\":{\"description\":\"Per-item \
           results for the items already finished, for the UI's completed log. \
           Generic across flows for the same reason `current` \
           is.\",\"type\":\"array\",\"items\":{\"type\":\"object\",\"properties\":{\"value\":{\"description\":\"The \
           item, shown \
           verbatim.\",\"type\":\"string\"},\"foundCount\":{\"description\":\"Annotations \
           found for \
           it.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"persistedCount\":{\"description\":\"Annotations \
           actually persisted for it \226\128\148 post-dedupe and \
           post-durability-acknowledgement, so it counts what the event log \
           holds, not what was proposed. Beside foundCount this is the \
           per-unit yield the sizing work is judged by. Present on flows whose \
           units persist as they complete (a linking job); the tagging flow \
           reports the same fact as byCategory on its result, because its \
           annotations are built after the per-category \
           loop.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"underReported\":{\"description\":\"Present \
           only when pieces of this unit were accepted at the subdivision \
           floor while a count call said more was present. The unit completed, \
           but incompletely \226\128\148 this carries the EVIDENCE (found vs \
           counted, over how many pieces), never a judgment against any \
           expected yield. Absent means complete: genuinely absent, not \
           defaulted.\",\"type\":\"object\",\"properties\":{\"pieces\":{\"description\":\"Floor-accepted \
           pieces in this \
           unit.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"found\":{\"description\":\"Annotations \
           extraction did find on those pieces \226\128\148 every span \
           write-time-verified.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"counted\":{\"description\":\"Mentions \
           the count calls reported across those pieces (approximate by \
           nature).\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"pieces\",\"found\",\"counted\"]}},\"required\":[\"value\",\"foundCount\"]}}},\"required\":[\"percentage\"]},\"JobProgressAnalyzing\":{\"description\":\"Analyzing \
           the \
           content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing\"]}},\"required\":[\"code\"]},\"JobProgressAnalyzingTags\":{\"description\":\"Analyzing \
           the content against the tag \
           schema.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"analyzing-tags\"]}},\"required\":[\"code\"]},\"JobProgressCompleteCreated\":{\"description\":\"Terminal \
           success \
           summary.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-created\"]},\"count\":{\"description\":\"How \
           many annotations were \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"motivation\":{\"$ref\":\"#/$defs/Motivation\",\"description\":\"The \
           motivation of the job, and so of what it created. A client words it \
           in its own \
           language.\"}},\"required\":[\"code\",\"count\",\"motivation\"]},\"JobProgressCompleteGenerated\":{\"description\":\"That \
           a generation is written. Which resource it is, the job says once it \
           is complete. `truncated` is the same bit `YieldJobDone.truncated` \
           carries.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"complete-generated\"]},\"truncated\":{\"description\":\"True \
           when the work stopped at its length limit: the resource is cut off, \
           not \
           complete.\",\"type\":\"boolean\"}},\"required\":[\"code\",\"truncated\"]},\"JobProgressCreatingAnnotations\":{\"description\":\"Writing \
           detected annotations back to the \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-annotations\"]},\"count\":{\"description\":\"How \
           many annotations are being \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressCreatingResource\":{\"description\":\"Writing \
           the generated \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-resource\"]}},\"required\":[\"code\"]},\"JobProgressCreatingTagAnnotations\":{\"description\":\"Writing \
           detected tag annotations back to the \
           resource.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"creating-tag-annotations\"]},\"count\":{\"description\":\"How \
           many annotations are being \
           created\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"code\",\"count\"]},\"JobProgressDetectingEntities\":{\"description\":\"Entity \
           detection, one entity type at a \
           time.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"detecting-entities\"]},\"entityType\":{\"description\":\"Entity \
           type currently being \
           detected\",\"type\":\"string\"}},\"required\":[\"code\",\"entityType\"]},\"JobProgressGeneratingResource\":{\"description\":\"The \
           resource is being \
           generated.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"generating-resource\"]}},\"required\":[\"code\"]},\"JobProgressLoading\":{\"description\":\"Loading \
           the resource \
           content.\",\"type\":\"object\",\"properties\":{\"code\":{\"type\":\"string\",\"enum\":[\"loading\"]}},\"required\":[\"code\"]},\"JobProgressMessage\":{\"description\":\"What \
           a running job is doing right now, as a code plus typed params \
           \226\128\148 never a prose sentence. The producer reports what \
           happened; each client renders it in the user's language (react-ui \
           from its translations, the Go launcher from its English map). One \
           named schema per code, discriminated on `code`, so generated \
           clients get typed variants and copy-map completeness is statically \
           checkable. The vocabulary is every report Xynolog's worker makes \
           (contract/WORKER-SERVICE.md, D16 to D19, Y8 and W11); extending it \
           means adding a named variant here and copy in every client, gated \
           by the locale-completeness \
           check.\",\"oneOf\":[{\"$ref\":\"#/$defs/JobProgressLoading\"},{\"$ref\":\"#/$defs/JobProgressAnalyzing\"},{\"$ref\":\"#/$defs/JobProgressAnalyzingTags\"},{\"$ref\":\"#/$defs/JobProgressGeneratingResource\"},{\"$ref\":\"#/$defs/JobProgressCreatingResource\"},{\"$ref\":\"#/$defs/JobProgressCompleteGenerated\"},{\"$ref\":\"#/$defs/JobProgressDetectingEntities\"},{\"$ref\":\"#/$defs/JobProgressCreatingAnnotations\"},{\"$ref\":\"#/$defs/JobProgressCreatingTagAnnotations\"},{\"$ref\":\"#/$defs/JobProgressCompleteCreated\"}],\"discriminator\":{\"propertyName\":\"code\",\"mapping\":{\"loading\":\"#/$defs/JobProgressLoading\",\"analyzing\":\"#/$defs/JobProgressAnalyzing\",\"analyzing-tags\":\"#/$defs/JobProgressAnalyzingTags\",\"generating-resource\":\"#/$defs/JobProgressGeneratingResource\",\"creating-resource\":\"#/$defs/JobProgressCreatingResource\",\"complete-generated\":\"#/$defs/JobProgressCompleteGenerated\",\"detecting-entities\":\"#/$defs/JobProgressDetectingEntities\",\"creating-annotations\":\"#/$defs/JobProgressCreatingAnnotations\",\"creating-tag-annotations\":\"#/$defs/JobProgressCreatingTagAnnotations\",\"complete-created\":\"#/$defs/JobProgressCompleteCreated\"}}},\"JobResult\":{\"description\":\"What \
           the holder of a job says of it once it is done: a `mark` job's \
           counts, how a `yield` job's resource was written or what became of \
           the anchored text it was to add, or a decline from any. A result \
           has no discriminant of its own: the job says which it is, and the \
           four share no member, so each is told from the others by what it \
           alone carries. What was made is no part of it: the record says that \
           (JobMade).\",\"oneOf\":[{\"$ref\":\"#/$defs/MarkJobDone\"},{\"$ref\":\"#/$defs/YieldJobDone\"},{\"$ref\":\"#/$defs/AnchoredTextJobDone\"},{\"$ref\":\"#/$defs/JobDeclined\"}]},\"JobRule\":{\"description\":\"A \
           rule by which the Steward asks for jobs, by its name in \
           definitions/tables/steward/rules.ml. `resource-text`: every \
           resource that is not archived has its \
           text.\",\"type\":\"string\",\"enum\":[\"resource-text\"]},\"JobRunning\":{\"description\":\"A \
           job that somebody holds. It is theirs until they say how it ended \
           or give it back, however long that \
           is.\",\"type\":\"object\",\"properties\":{\"status\":{\"type\":\"string\",\"enum\":[\"running\"]},\"metadata\":{\"$ref\":\"#/$defs/JobMetadata\"},\"params\":{\"$ref\":\"#/$defs/JobParams\"},\"attempt\":{\"$ref\":\"#/$defs/JobAttempt\",\"description\":\"Which \
           it \
           is.\"},\"holder\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever took the \
           job.\"},\"startedAt\":{\"description\":\"When they took it, as an \
           ISO 8601 \
           timestamp.\",\"type\":\"string\"},\"progress\":{\"$ref\":\"#/$defs/JobStoredProgress\"},\"heardAt\":{\"description\":\"When \
           the dispatcher last heard of the work from the holder: a report, a \
           checkpoint, or their taking it. As an ISO 8601 timestamp. Nothing \
           goes by it: it is for whoever looks at the \
           job.\",\"type\":\"string\"},\"worker\":{\"$ref\":\"#/$defs/JobWorkerId\",\"description\":\"Which \
           of the holder's workers claimed it. Absent when the holder took it \
           by its \
           id.\"},\"cancelRequested\":{\"$ref\":\"#/$defs/JobStopRequested\"},\"lastAttempt\":{\"$ref\":\"#/$defs/JobLastAttempt\",\"description\":\"Absent \
           while nobody has taken the job \
           before.\"}},\"required\":[\"status\",\"metadata\",\"params\",\"attempt\",\"holder\",\"startedAt\",\"progress\",\"heardAt\"],\"additionalProperties\":false},\"JobStopRequested\":{\"description\":\"That \
           somebody asked for a job to be stopped. Of a job that is held it is \
           a request: its holder ends it. The first that asked is \
           kept.\",\"type\":\"object\",\"properties\":{\"by\":{\"$ref\":\"#/$defs/UserId\",\"description\":\"The \
           DID of whoever asked.\"},\"at\":{\"description\":\"When, as an ISO \
           8601 \
           timestamp.\",\"type\":\"string\"}},\"required\":[\"by\",\"at\"],\"additionalProperties\":false},\"JobStoredProgress\":{\"description\":\"How \
           far an attempt at a job got: the last JobProgress its holder \
           reported, or an empty object where they reported \
           none.\",\"anyOf\":[{\"$ref\":\"#/$defs/JobProgress\"},{\"type\":\"object\",\"maxProperties\":0}]},\"JobType\":{\"description\":\"What \
           a job does, as the verb that asks for it: `mark` annotates a \
           resource, `yield` makes one, or makes the anchored text of one. A \
           job description is its `jobType` and the parameters that verb \
           takes; a `mark` job's parameters state its motivation, and a \
           `yield` job's what it \
           yields.\",\"type\":\"string\",\"enum\":[\"mark\",\"yield\"]},\"JobWorkerId\":{\"description\":\"The \
           id of one worker of an account, which its program makes when it \
           starts, anew each time. A worker is its account and its id \
           together.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,64}$\"},\"MarkJobDone\":{\"description\":\"What \
           a `mark` job reports when it has done its work, whatever its \
           motivation. How many annotations were made is no part of it: the \
           record says \
           that.\",\"type\":\"object\",\"properties\":{\"found\":{\"description\":\"How \
           many annotations were proposed, before any was checked against the \
           text.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"How \
           many of the proposed could not be anchored in the text. Absent \
           means \
           none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"byCategory\":{\"description\":\"The \
           annotations persisted per category. A tagging job's; absent from \
           every \
           other.\",\"type\":\"object\",\"additionalProperties\":{\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"underReportedPieces\":{\"description\":\"Total \
           floor-accepted under-reported pieces across the job's units. Absent \
           means none \226\128\148 the per-unit evidence rides the terminal \
           progress frame's completedItems; this keeps the result \
           self-describing without the progress \
           stream.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"uncheckedPieces\":{\"description\":\"Pieces \
           whose yield was to be checked against a count and was not: the \
           count failed, was cut off, or answered no count. What they found \
           was kept unchecked. Absent means none: every piece that was to be \
           checked was. A job whose provider checks no yield has \
           none.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991}},\"required\":[\"found\"],\"additionalProperties\":false},\"Motivation\":{\"description\":\"Xynolog-supported \
           W3C Web Annotation motivations - \
           https://www.w3.org/TR/annotation-vocab/#motivation\",\"type\":\"string\",\"enum\":[\"assessing\",\"commenting\",\"highlighting\",\"linking\",\"tagging\"]},\"ResourceId\":{\"description\":\"A \
           resource's id: a name, never the resource's URI or a path. 1 to 128 \
           of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the \
           digits, `_` and `-`. It is one segment of a URL and one name in a \
           file system, and it is held to that wherever it enters: a gateway \
           refuses a payload that carries anything else. How one is made is no \
           part of the \
           rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceMade\":{\"description\":\"What \
           a job made that makes a \
           resource.\",\"type\":\"object\",\"properties\":{\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
           resource.\"},\"resourceName\":{\"description\":\"What it is \
           called.\",\"type\":\"string\"}},\"required\":[\"resourceId\",\"resourceName\"],\"additionalProperties\":false},\"TagCategory\":{\"description\":\"A \
           single category within a tag schema (e.g. 'Issue' in IRAC, \
           'distinguished' in legal-citation-treatment). Each category carries \
           methodology-bound semantics: a name, a description, and examples \
           used in the LLM \
           prompt.\",\"type\":\"object\",\"properties\":{\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"examples\":{\"type\":\"array\",\"items\":{\"type\":\"string\"}}},\"required\":[\"name\",\"description\",\"examples\"]},\"TagSchema\":{\"description\":\"A \
           structural-analysis schema (e.g. legal-irac, scientific-imrad, \
           argument-toulmin). Defines a methodology framework as an id, name, \
           description, domain hint, and an ordered list of categories. KBs \
           and their skills register schemas with the runtime registry via \
           `frame.addTagSchema(...)` at session \
           start.\",\"type\":\"object\",\"properties\":{\"id\":{\"type\":\"string\"},\"name\":{\"type\":\"string\"},\"description\":{\"type\":\"string\"},\"domain\":{\"description\":\"Free-form \
           domain hint (e.g. 'legal', 'scientific', 'general'). Used in the \
           LLM prompt to tune the model's analysis voice. KB authors \
           choose.\",\"type\":\"string\"},\"tags\":{\"type\":\"array\",\"items\":{\"$ref\":\"#/$defs/TagCategory\"}}},\"required\":[\"id\",\"name\",\"description\",\"domain\",\"tags\"]},\"UnitCursor\":{\"description\":\"The \
           furthest a single unit got, and what it had counted when it got \
           there. A unit left partway is resumed from its cursor rather than \
           redone. A finished unit keeps its cursor: `next` at the length of \
           the text, `size` the size its last piece was cut at, and its final \
           `found`, `emitted` and `errors`, so that an attempt that skips the \
           unit still counts it. A cursor never says a unit is finished, \
           wherever it stands: `completedUnits` does. A unit is an entity type \
           for a linking job, a category for a tagging job, and the job's own \
           motivation for every other \226\128\148 which is why a unit-grain \
           checkpoint alone is too coarse: those three have exactly one unit, \
           so nothing could be recorded until the whole document was \
           done.\\n\\nMERGE IS MONOTONE PER UNIT, not a union. \
           `completedUnits` is a set and converges under concurrent snapshots \
           because a set only grows; a cursor converges only if a stale \
           snapshot can never move it backward.\\n\\nIT CARRIES THE UNIT'S \
           RUNNING TALLIES TOO, and they are required. A resumed unit counts \
           only the chunks it actually runs, so without them a retry's \
           terminal record reports the remainder of the document as if it were \
           the whole \226\128\148 measured at a `found` of 19 where the \
           document yielded 25. The position and the tallies are ONE \
           observation of the same committed chunk; splitting them would let a \
           resume take the saving and still report a number nobody can \
           trust.\",\"type\":\"object\",\"properties\":{\"next\":{\"description\":\"Unicode \
           code points of the text consumed once the last COMMITTED chunk \
           completed \226\128\148 the resume position, and the length of the \
           text for a unit whose last chunk it was. Deliberately the chunk's \
           `next`, never its `at`: the checkpoint must not lead the log, so it \
           records where a chunk that is already durable ended, not where the \
           in-flight one began. Recording `at` would make a resume re-run the \
           chunk it already paid \
           for.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"size\":{\"description\":\"The \
           token size that last committed chunk was cut at \226\128\148 the \
           calibration the attempt paid for over the chunks before it. A \
           resume seeds from this and then takes ONE adaptive step, as if the \
           last outcome were a failure, which it was: the job died. Seeding \
           alone would re-cut the failing piece identically; opening at the \
           default would discard the \
           calibration.\",\"type\":\"integer\",\"minimum\":1,\"maximum\":9007199254740991},\"found\":{\"description\":\"Items \
           detection has returned for this unit through the last committed \
           chunk \226\128\148 the numerator a resumed attempt continues from \
           rather than restarting at zero. Counts what was proposed, before \
           dedupe.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"emitted\":{\"description\":\"Annotations \
           actually committed for this unit through the last committed chunk, \
           after dedupe. With `found` and `errors` it is what the job's \
           terminal result reports, so a resumed unit seeds all three and its \
           record describes the whole document rather than one attempt's \
           share.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"errors\":{\"description\":\"Items \
           detection returned for this unit through the last committed chunk \
           that could not be anchored in the text. Carried with the other two \
           tallies so that a resumed job reports the whole document's, and not \
           only its last \
           attempt's.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"next\",\"size\",\"found\",\"emitted\",\"errors\"]},\"UserId\":{\"description\":\"The \
           identity of whoever did something, a person or a software agent \
           alike: a DID (`did:web:<domain>:users:<subject>`, \
           `did:web:<domain>:agents:<subject>`), with no whitespace in it. \
           Never a name, an address, or a row in a table. What follows `did:` \
           is not constrained further: a subject is the issuer's, \
           percent-encoded, and that encoding leaves some punctuation as it \
           is.\",\"type\":\"string\",\"pattern\":\"^did:\\\\S+$\"},\"YieldJobDone\":{\"description\":\"What \
           a `yield` job that yields a resource reports when it has made it. \
           Which resource that is, is no part of it: the record says \
           that.\",\"type\":\"object\",\"properties\":{\"truncated\":{\"description\":\"True \
           when the work stopped at its length limit: the resource is cut off, \
           not complete. Required, because whoever made it always knows: \
           software that a model wrote it for, by the provider's stopReason \
           ('max_tokens' \226\134\146 \
           true).\",\"type\":\"boolean\"},\"citations\":{\"description\":\"The \
           citations made: the annotations committed on the generated \
           resource, each linking a claim to what it cites. 0 when the job did \
           not ask for \
           `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991},\"citationsDropped\":{\"description\":\"The \
           citations written in the document uploaded that were not made, \
           whatever the reason: a source the context did not show, a claim \
           that could not be placed in the document, or a source the claim had \
           named already. 0 when the job did not ask for \
           `cite`.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"required\":[\"truncated\",\"citations\",\"citationsDropped\"],\"additionalProperties\":false}}}";
    };
    {
      name = "beckon_attention";
      title = "Draw a person's attention";
      description =
        "Draw the attention of whoever is watching the knowledge base to a \
         resource, or to one annotation on it. A beckon at an annotation \
         scrolls to it, and a viewer showing another resource ignores it. A \
         beckon at a resource alone brings that resource forward, opened if it \
         is not open, at its top. Answers how many clients it reached, when \
         the gateway counted them.";
      calls = [ "beckon.attention" ];
      read_only = false;
      destructive = false;
      input =
        "{\"type\":\"object\",\"properties\":{\"kb\":{\"description\":\"The \
         knowledge base the call is for, by the key knowledge_bases gives it: \
         `local:<did-key>`, or `codespace:<owner>/<name>`. It may be left out \
         when exactly one knowledge base is signed \
         in.\",\"type\":\"string\"},\"annotationId\":{\"$ref\":\"#/$defs/AnnotationId\"},\"resourceId\":{\"$ref\":\"#/$defs/ResourceId\",\"description\":\"The \
         resource this focus applies to, always named. With an annotation it \
         is a guard: a viewer showing a different resource ignores the event. \
         With none it is the resource the focus brings \
         forward.\"}},\"required\":[\"resourceId\"],\"additionalProperties\":false,\"$defs\":{\"AnnotationId\":{\"description\":\"An \
         annotation's id: a name, never the annotation's URI. 1 to 128 of the \
         letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, `_` \
         and `-`. It is one segment of a URL and one name in a file system, \
         and it is held to that wherever it enters: a gateway refuses a \
         payload that carries anything else. How one is made is no part of the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"},\"ResourceId\":{\"description\":\"A \
         resource's id: a name, never the resource's URI or a path. 1 to 128 \
         of the letters `A`\226\128\147`Z` and `a`\226\128\147`z`, the digits, \
         `_` and `-`. It is one segment of a URL and one name in a file \
         system, and it is held to that wherever it enters: a gateway refuses \
         a payload that carries anything else. How one is made is no part of \
         the \
         rule.\",\"type\":\"string\",\"pattern\":\"^[A-Za-z0-9_-]{1,128}$\"}}}";
      output =
        Some
          "{\"type\":\"object\",\"properties\":{\"reached\":{\"description\":\"How \
           many clients the beckon reached; absent when the gateway kept no \
           count.\",\"type\":\"integer\",\"minimum\":0,\"maximum\":9007199254740991}},\"additionalProperties\":false}";
    };
  ]
[@@ocaml.doc
  "Every tool xynolog mcp serves, in the order tools/list gives them."]
