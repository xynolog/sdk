using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Resources;
using Xynolog.Types;

namespace Xynolog.Namespaces;

/// <summary>Reads: live queries, one-shot reads, and this viewer's own signals.</summary>
internal sealed class BrowseNamespace : IBrowseNamespace
{
    private readonly Bus wire;
    private readonly EventBus bus;
    private readonly HttpContentTransport content;
    private readonly CancellationToken closed;
    private readonly LiveQueries live;

    internal BrowseNamespace(Bus wire, EventBus bus, HttpContentTransport content, CancellationToken closed, LiveQueries live)
    {
        this.wire = wire;
        this.bus = bus;
        this.content = content;
        this.closed = closed;
        this.live = live;
    }

    /// <summary>A live query of the resource's descriptor.</summary>
    public Cached<ResourceDescriptor> Resource(ResourceId resourceId) => live.ResourcesById.Observe(resourceId);

    /// <summary>A live query of a page of the knowledge base's resources, narrowed to archived or unarchived ones and to an
    /// entity type when the filters say so: the page they name, and the service's own when they name none.</summary>
    public Cached<ListResourcesResponse> Resources(BrowseResourcesRequest? filters = null) =>
        live.Resources.Observe(filters ?? new BrowseResourcesRequest());

    /// <summary>A live query of the resource's annotations.</summary>
    public Cached<IReadOnlyList<Annotation>> Annotations(ResourceId resourceId) =>
        new CachedPart<GetAnnotationsResponse, IReadOnlyList<Annotation>>(live.Annotations.Observe(resourceId), answer => answer.Annotations);

    /// <summary>A live query of one annotation of the resource.</summary>
    public Cached<Annotation> Annotation(ResourceId resourceId, AnnotationId annotationId) =>
        live.Annotation.Observe(new LiveQueries.AnnotationKey(resourceId, annotationId));

    /// <summary>A live query of the entity types the knowledge base's vocabulary holds.</summary>
    public Cached<IReadOnlyList<string>> EntityTypes() => live.EntityTypes;
    /// <summary>A live query of the tag schemas the knowledge base's vocabulary holds.</summary>
    public Cached<IReadOnlyList<TagSchema>> TagSchemas() => live.TagSchemas;
    /// <summary>A live query of the engines the knowledge base runs jobs with, and their limits.</summary>
    public Cached<EnginesWithLimits> Engines() => live.EnginesWithLimits;
    /// <summary>A live query of the events recorded against the resource.</summary>
    public Cached<IReadOnlyList<AttributedEvent>> Events(ResourceId resourceId) => live.Events.Observe(resourceId);

    /// <summary>A live query of a page of the conversations the filters admit, the one last added to first: the page they
    /// name, and the service's own when they name none.</summary>
    public Cached<ListConversationsResponse> Conversations(BrowseConversationsRequest? filters = null) =>
        live.Conversations.Observe(LiveQueries.ConversationsKey.Of(filters ?? new BrowseConversationsRequest()));

    /// <summary>A live query of a conversation: its turns, each naming the one it comes after, and the runs of models over
    /// it. It is read as content is, and not over the bus.</summary>
    public Cached<Conversation> Conversation(ConversationId conversationId) => live.Conversation.Observe(conversationId);

    /// <summary>A live query of one run over a conversation: what the model was given and shown, each tool it called, what
    /// came of the call, and how the run ended. It is read as content is, and not over the bus.</summary>
    public Cached<ConversationRunDetail> ConversationRun(ConversationId conversationId, RunId runId) =>
        live.ConversationRun.Observe(new LiveQueries.RunKey(conversationId, runId));

    /// <summary>Fetches the resource's display and decodes it as text, by the charset it was served with.</summary>
    public async Task<string> ResourceContentAsync(ResourceId resourceId, CancellationToken cancellation = default)
    {
        var representation = await content.GetBinaryAsync(resourceId, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
        return RepresentationText.Decode(representation.Data.Value, representation.ContentType);
    }

    /// <summary>Fetches the resource with all of its annotations.</summary>
    public Task<GetResourceResponse> ResourceGraphAsync(ResourceId resourceId, CancellationToken cancellation = default) =>
        content.GetResourceGraphAsync(resourceId, cancellation);

    /// <summary>
    /// A resource's anchored text, of what it shows now: the text of a PDF, or of another file whose text is not its bytes,
    /// with where each word is; the decline that says why there is none; or that there is no such text here
    /// (<c>no-map</c>) or none yet (<c>not-yet</c>). It never waits for one.
    /// <para>The text is one of the resource's files. The resource is described, and the file it names is read and unpacked.
    /// Where the file is gone or holds other bytes, as when another was put in its place, that is done once more, from the
    /// description on.</para>
    /// </summary>
    public async Task<AnchoredTextAnswer> ResourceAnchoredTextAsync(ResourceId resourceId, CancellationToken cancellation = default)
    {
        for (var again = false; ; again = true)
        {
            var described = (await wire.RequestAsync(BusOperations.BrowseResourceRequested, new BrowseResourceRequest { ResourceId = resourceId },
                cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response.Resource;
            if (!AnchoredTexts.AnchoredTextChecksum(described, out var checksum, out var absent)) return new AnchoredTextAnswer.AnchoredTextAbsent(absent);
            byte[] file;
            try { file = (await content.GetBinaryAsync(resourceId, checksum, cancellation).ConfigureAwait(Spawning.Captures)).Data.Value; }
            catch (TransportError gone) when (!again && gone.Code == TransportErrorCode.NotFound) { continue; }
            if (AnchoredTexts.ChecksumOf(file) == checksum)
                return AnchoredTexts.UnpackAnchoredText(file) switch
                {
                    ExtractionOutcome.ExtractedText(var text) => new AnchoredTextAnswer.ExtractedText(text),
                    ExtractionOutcome.ExtractionDeclined(var declined) => new AnchoredTextAnswer.ExtractionDeclined(declined),
                };
            if (again)
                throw new TransportError(TransportErrorCode.Error,
                    "The file read as " + resourceId.Value + "'s anchored text is not the one of checksum " + checksum);
        }
    }

    /// <summary>Fetches one of the resource's representations whole, its bytes and media type: its display, or, given a
    /// <paramref name="checksum"/>, the one that has it.</summary>
    public Task<ResourceRepresentation> ResourceRepresentationAsync(ResourceId resourceId, string? checksum = null, CancellationToken cancellation = default) =>
        content.GetBinaryAsync(resourceId, checksum, cancellation);

    /// <summary>Opens one of the resource's representations as a stream, for content too large to hold in memory, which the
    /// caller disposes: its display, or, given a <paramref name="checksum"/>, the one that has it.</summary>
    public Task<ResourceRepresentationStream> ResourceRepresentationStreamAsync(ResourceId resourceId, string? checksum = null, CancellationToken cancellation = default) =>
        content.GetBinaryStreamAsync(resourceId, checksum, cancellation);

    /// <summary>Asks once for the events recorded against the resource.</summary>
    public async Task<IReadOnlyList<AttributedEvent>> ResourceEventsAsync(ResourceId resourceId, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.BrowseEventsRequested, new BrowseEventsRequest { ResourceId = resourceId },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response.Events;

    /// <summary>Asks for the events that made and changed the annotation.</summary>
    public async Task<GetAnnotationHistoryResponse> AnnotationHistoryAsync(ResourceId resourceId, AnnotationId annotationId,
        CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.BrowseAnnotationHistoryRequested,
            new BrowseAnnotationHistoryRequest { ResourceId = resourceId, AnnotationId = annotationId },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Asks for everybody the knowledge base knows by name, or for those of <paramref name="dids"/>: whom a job can
    /// be asked of, and who somebody is that a job or an event names.</summary>
    public async Task<IReadOnlyList<Agent>> ProfilesAsync(IReadOnlyList<UserId>? dids = null, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.BrowseProfilesRequested, new BrowseProfilesRequest { Dids = dids },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response.Profiles;

    /// <summary>Lists a directory of the knowledge base's working tree, in the order asked for: the root, and by name, where
    /// either is left out.</summary>
    public async Task<BrowseDirectoryResultResponse> FilesAsync(string? dirPath = null, BrowseDirectoryRequestSort? sort = null,
        CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.BrowseDirectoryRequested,
            new BrowseDirectoryRequest { Path = dirPath ?? OptionDefaults.BrowseFilesDirPath, Sort = sort ?? OptionDefaults.BrowseFilesSort },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Asks the knowledge base for its name and domain.</summary>
    public async Task<KbDescription> KbAsync(CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.BrowseKbRequested, new BrowseKbRequest(), cancellation: cancellation)
            .ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Opens the annotation in this client's own viewers, as clicking it would.</summary>
    public void Click(AnnotationId annotationId, AnchorRect? anchorRect = null) =>
        bus.Emit(BusChannels.BrowseClick, new BrowseClickEvent { AnnotationId = annotationId, AnchorRect = anchorRect });

    /// <summary>Opens the resource in this client's own viewer.</summary>
    public void OpenResource(ResourceId resourceId) =>
        bus.Emit(BusChannels.BrowseResourceOpen, new BrowseResourceOpenEvent { ResourceId = resourceId });

    /// <summary>Reports over the wire, without waiting, that the resource has loaded in this viewer.</summary>
    public void ResourceViewed(ResourceId resourceId) => _ = ReportViewedAsync(resourceId);

    private async Task ReportViewedAsync(ResourceId resourceId)
    {
        if (closed.IsCancellationRequested) return;
        try
        {
            await wire.EmitAsync(BusChannels.BrowseResourceViewed, new BrowseResourceViewedEvent { ResourceId = resourceId },
                cancellation: closed).ConfigureAwait(Spawning.Captures);
        }
        catch (TransportError) { /* The transport reports the refusal on its error stream. */ }
        catch (OperationCanceledException) when (closed.IsCancellationRequested) { /* Closing abandons pending navigation reports. */ }
    }
}
