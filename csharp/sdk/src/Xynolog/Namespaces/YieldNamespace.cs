using System.Text;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Types;
using static Xynolog.Resources.ResourceReaders;

namespace Xynolog.Namespaces;

/// <summary>Creating resources, by upload, by a generation delegated as a job, by cloning, and adding files to them, the
/// text of a file among those; and adding to a conversation, whose messages are resources.</summary>
internal sealed class YieldNamespace : IYieldNamespace
{
    private readonly JobFollower follower;

    private readonly Bus wire;
    private readonly EventBus bus;
    private readonly HttpContentTransport content;

    internal YieldNamespace(JobFollower follower, Bus wire, EventBus bus, HttpContentTransport content)
    {
        this.follower = follower;
        this.wire = wire;
        this.bus = bus;
        this.content = content;
    }

    /// <summary>Uploads a new resource, with the further files it states, reporting its progress and then the id of the
    /// resource created.</summary>
    public Upload<CreateResourceResponse> Resource(PutBinaryRequest data, CancellationToken cancellation = default) =>
        new((progress, stopping) => content.UploadAsync(data, progress, stopping), cancellation);

    /// <summary>Uploads one more file of a resource, beside its display, reporting its progress and then the resource's
    /// id. Awaited, it gives the representation as the resource holds it.</summary>
    public Upload<AddRepresentationResponse> Representation(ResourceId resourceId, PutRepresentationRequest data, CancellationToken cancellation = default) =>
        new((progress, stopping) => content.PutRepresentationAsync(resourceId, data, progress, stopping), cancellation);

    /// <summary>Uploads the anchored text of what a resource shows, one more of its files, reporting its progress and then
    /// the resource's id. Awaited, it gives the representation as the resource holds it. <paramref name="data"/> says which
    /// bytes it was read from, and, where those have a text already, which one it replaces.</summary>
    public Upload<AddRepresentationResponse> AnchoredText(ResourceId resourceId, PutAnchoredTextRequest data, CancellationToken cancellation = default) =>
        new((progress, stopping) => content.PutAnchoredTextAsync(resourceId, data, progress, stopping), cancellation);

    /// <summary>Uploads a message and adds it to a conversation as the turn <paramref name="turnId"/>, reporting its progress
    /// and then the id of the resource the message is. The caller makes the turn's id, and the conversation's before its
    /// first turn. An upload sent again under them is the same turn.</summary>
    public Upload<CreateResourceResponse> Message(ConversationId conversationId, TurnId turnId, PutMessageRequest data, CancellationToken cancellation = default) =>
        new((progress, stopping) => content.UploadAsync(conversationId, turnId, data, progress, stopping), cancellation);

    /// <summary>Adds a resource the knowledge base has to a conversation as a turn: the resource is the turn's
    /// message.</summary>
    public Task TurnAsync(ConversationId conversationId, TurnId turnId, ResourceId resourceId, TurnId? priorTurnId = null, RunId? runId = null,
        IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.YieldAddTurn, new YieldAddTurnCommand
        {
            ConversationId = conversationId,
            TurnId = turnId,
            ResourceId = resourceId,
            PriorTurnId = priorTurnId,
            RunId = runId,
            Instrument = instrument,
        }, cancellation: cancellation);

    /// <summary>Uploads a text a model is given beside a conversation, its instructions or the definitions of its tools,
    /// reporting its progress and then the id of the resource that holds the text, which
    /// <see cref="ConversationNamespace.StartRunAsync"/> takes.</summary>
    public Upload<CreateResourceResponse> GivenText(PutGivenTextRequest data, CancellationToken cancellation = default) =>
        new((progress, stopping) => content.UploadAsync(data, progress, stopping), cancellation);

    /// <summary>Asks for a token, good until it expires, from which the resource can be cloned.</summary>
    public async Task<CloneResourceWithTokenResponse> CloneTokenAsync(ResourceId resourceId, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.YieldCloneTokenRequested, new YieldCloneTokenRequest { ResourceId = resourceId },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Asks for the resource a clone token was made from.</summary>
    public async Task<ResourceDescriptor> FromTokenAsync(string token, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.YieldCloneResourceRequested, new YieldCloneResourceRequest { Token = token },
            cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response.SourceResource;

    /// <summary>Creates a clone of the token's resource with the name and content given, at the place given, in the format
    /// <see cref="MediaTypes.CloneFormat"/> says, archiving the source when asked.</summary>
    public async Task<CreateResourceResponse> CreateFromTokenAsync(CreateFromTokenOptions options, CancellationToken cancellation = default)
    {
        ArgumentNullException.ThrowIfNull(options);
        var source = await FromTokenAsync(options.Token, cancellation).ConfigureAwait(Spawning.Captures);
        return await content.UploadAsync(new PutBinaryRequest
        {
            Name = options.Name,
            File = ByteSources.ByteSourceOf(Encoding.UTF8.GetBytes(options.Content)),
            Format = MediaTypes.CloneFormat(PrimaryMediaType(source)),
            StorageUri = options.StorageUri,
            CloneToken = options.Token,
            ArchiveOriginal = options.ArchiveOriginal,
            Instrument = options.Instrument,
        }, null, cancellation).ConfigureAwait(Spawning.Captures);
    }

    /// <summary>Emits the clone signal, which carries no payload, on this client's own bus.</summary>
    public void Clone() => bus.Emit(BusChannels.YieldClone, new EmptyBusPayload());

    /// <summary>Follows generation grounded in the supplied context. The stall deadline applies locally, and only while
    /// the job runs: the time it waits for a worker is not counted.</summary>
    public Delegation<YieldJobCompleteCommand> Delegate(GenerationJobParams params_, long? stallDeadlineMs = null)
    {
        var stall = stallDeadlineMs ?? GenerationStallMs(params_.MaxTokens);
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(stall, nameof(stallDeadlineMs));
        ArgumentOutOfRangeException.ThrowIfGreaterThan(stall, int.MaxValue, nameof(stallDeadlineMs));
        return follower.Follow(new JobCreateCommand.YieldJobCreateCommand(new YieldJobCreateCommand
        {
            Params = new YieldJobParams.GenerationJobParams(params_),
        }), JobCompletion.Yield, (int)stall);
    }

    /// <summary>Has a worker read what a resource shows for its text, and follows the job, whose result says what became of
    /// the text. It waits for as long as the job runs: a long scan takes as long as it takes.</summary>
    public Delegation<YieldJobCompleteCommand> DelegateAnchoredText(ResourceId resourceId, AnchoredTextJobParams params_) =>
        follower.Follow(new JobCreateCommand.YieldJobCreateCommand(new YieldJobCreateCommand
        {
            ResourceId = resourceId,
            Params = new YieldJobParams.AnchoredTextJobParams(params_),
        }), JobCompletion.Yield);

    private static int GenerationStallMs(long? maxTokens)
    {
        var tokens = Math.Max(0, maxTokens ?? Timings.GenerationStallAssumedTokensCount);
        if (tokens > int.MaxValue / Timings.GenerationStallPerTokenMs)
            throw new TransportError(TransportErrorCode.Error, "The generation's stall deadline cannot be represented.");
        return Math.Max(Timings.GenerationStallFloorMs, (int)tokens * Timings.GenerationStallPerTokenMs);
    }
}
