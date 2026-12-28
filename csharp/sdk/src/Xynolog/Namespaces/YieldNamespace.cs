using System.Text;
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

    /// <summary>Asks for a resource to be generated from the context as a job, of <paramref name="askedOf"/> alone where
    /// somebody is named, and follows it: the job at each change, and as it ended. What one that is complete made is its
    /// <see cref="JobComplete.Made"/>. The context's focus says what the job is about, so the job names no resource.</summary>
    public Delegation Delegate(GenerationJobParams params_, UserId? askedOf = null) =>
        follower.Follow(new JobDescription.YieldJobDescription(new YieldJobDescription
        {
            Params = new YieldJobParams.GenerationJobParams(params_),
        }), askedOf);

    /// <summary>Asks for what a resource shows to be read for its text, as a job too, and follows it. The result of one that
    /// is complete says what became of the text. Whoever does it reads the bytes the display has by then. Where those have a
    /// text already, they leave it, unless <paramref name="params_"/> names that text as the one it replaces.</summary>
    public Delegation DelegateAnchoredText(ResourceId resourceId, AnchoredTextJobParams params_, UserId? askedOf = null) =>
        follower.Follow(new JobDescription.YieldJobDescription(new YieldJobDescription
        {
            ResourceId = resourceId,
            Params = new YieldJobParams.AnchoredTextJobParams(params_),
        }), askedOf);
}
