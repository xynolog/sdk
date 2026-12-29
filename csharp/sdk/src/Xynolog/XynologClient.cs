using Xynolog.Http;
using Xynolog.Namespaces;
using Xynolog.Types;

namespace Xynolog;

/// <summary>A client of one knowledge base's gateway, its operations grouped by the protocol's namespaces.</summary>
public sealed class XynologClient : IDisposable
{
    private readonly HttpContentTransport content;
    private readonly LiveQueries live;
    private readonly IDisposable attachedBus;

    /// <summary>Connects to the gateway at <paramref name="baseUrl"/>, subscribed to every channel the client bridges,
    /// sending <paramref name="token"/>. The client keeps <paramref name="clientTiming"/>, and the transport it makes
    /// <paramref name="transportTiming"/>.</summary>
    public XynologClient(string baseUrl, ClientTiming clientTiming, TransportTiming transportTiming, string? token = null,
        HttpClient? httpClient = null, TimeProvider? timeProvider = null, Random? random = null, CachePersistence? persistence = null)
        : this(new HttpTransport(baseUrl, token, BusRegistry.BridgedChannels,
            transportTiming, httpClient: httpClient, timeProvider: timeProvider, random: random), clientTiming, persistence)
    {
    }

    /// <summary>Owns the transport. Supply subscriptions for the operations the client will use. The client keeps
    /// <paramref name="timing"/>, and its wire makes each request with its busRequestTimeoutMs unless told
    /// otherwise.</summary>
    public XynologClient(HttpTransport transport, ClientTiming timing, CachePersistence? persistence = null)
    {
        ArgumentNullException.ThrowIfNull(transport);
        ArgumentNullException.ThrowIfNull(timing);
        Transport = transport;
        Timing = timing;
        Wire = new Bus(transport, timing);
        Bus = new EventBus();
        content = new HttpContentTransport(transport);
        live = new LiveQueries(Wire, Bus, transport, content, persistence, timing);
        Browse = new BrowseNamespace(Wire, Bus, content, transport.Closed, live);
        Bind = new BindNamespace(Wire, Bus);
        Beckon = new BeckonNamespace(Wire, Bus);
        Gather = new GatherNamespace(Wire, live);
        Match = new MatchNamespace(Wire, Bus, live);
        Job = new JobNamespace(transport, Wire, Bus, new Roster(transport, Wire, timing));
        var follower = new JobFollower(transport, Wire, Bus, timing);
        Conversation = new ConversationNamespace(Wire);
        Mark = new MarkNamespace(Wire, Bus, follower);
        Yield = new YieldNamespace(follower, Wire, Bus, content);
        Frame = new FrameNamespace(Wire);
        Auth = new AuthNamespace(transport);
        System = new SystemNamespace(transport);
        attachedBus = transport.AttachBus(Bus);
        _ = CloseWithTransportAsync();
    }

    /// <summary>The typed bus on the gateway: emits, frames and requests.</summary>
    public Bus Wire { get; }
    /// <summary>The in-process bus that carries the client's local signals and the frames it receives.</summary>
    public EventBus Bus { get; }
    /// <summary>Binds references' bodies to resources.</summary>
    public IBindNamespace Bind { get; }
    /// <summary>Draws a viewer's attention to resources and annotations.</summary>
    public IBeckonNamespace Beckon { get; }
    /// <summary>Gathers the context of resources and annotations.</summary>
    public IGatherNamespace Gather { get; }
    /// <summary>Searches for resources, by text or for a reference.</summary>
    public IMatchNamespace Match { get; }
    /// <summary>Creates, deletes and archives annotations and resources, names conversations, and delegates annotation
    /// jobs.</summary>
    public IMarkNamespace Mark { get; }
    /// <summary>Reads resources, annotations, conversations, events and the knowledge base's vocabularies, live and
    /// cached.</summary>
    public IBrowseNamespace Browse { get; }
    /// <summary>Creates resources: uploads, clones and generation jobs. Adds to conversations.</summary>
    public IYieldNamespace Yield { get; }
    /// <summary>Jobs: asking for one, how each stands, the list of those the queue has, taking one and ending it, asking for a
    /// stop, who works here, and a worker's claiming.</summary>
    public IJobNamespace Job { get; }
    /// <summary>Records the runs of models over conversations.</summary>
    public IConversationNamespace Conversation { get; }
    /// <summary>The connection to the gateway, which the client owns and closes.</summary>
    public HttpTransport Transport { get; }
    /// <summary>The gateway's address.</summary>
    public string BaseUrl => Transport.BaseUrl;
    /// <summary>Where the client's connection to the gateway stands now.</summary>
    public ConnectionState State => Transport.State;
    /// <summary>Adds to the knowledge base's vocabulary: entity types and tag schemas.</summary>
    public IFrameNamespace Frame { get; }
    /// <summary>Asks whom the credential belongs to, for the address that opens one file of a resource, and for the
    /// gateway's protected resource metadata.</summary>
    public IAuthNamespace Auth { get; }
    /// <summary>Asks for the gateway's health and status.</summary>
    public ISystemNamespace System { get; }

    /// <summary>The timing the client was given.</summary>
    internal ClientTiming Timing { get; }

    /// <summary>What the client's closing save still writes once it is disposed: complete when that save has written what
    /// it could.</summary>
    internal Task Flushed => live.Flushed;

    private async Task CloseWithTransportAsync()
    {
        await foreach (var state in Transport.States().ConfigureAwait(Spawning.Captures))
            if (state == ConnectionState.Closed) break;
        try { live.Dispose(); }
        finally { Bus.Dispose(); }
    }

    /// <summary>Closes the client's caches, content reads, bus and transport.</summary>
    public void Dispose()
    {
        try { live.Dispose(); }
        finally
        {
            try { content.Dispose(); }
            finally
            {
                attachedBus.Dispose();
                Bus.Dispose();
                Transport.Dispose();
            }
        }
    }
}
