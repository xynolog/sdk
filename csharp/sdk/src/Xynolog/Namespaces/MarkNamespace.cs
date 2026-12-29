using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog.Namespaces;

/// <summary>Annotations: their creation and removal, a resource's own metadata, a conversation's name, and the annotating
/// of a resource delegated as a job.</summary>
internal sealed class MarkNamespace : IMarkNamespace
{
    private readonly Bus wire;
    private readonly EventBus bus;

    private readonly JobFollower follower;

    internal MarkNamespace(Bus wire, EventBus bus, JobFollower follower)
    {
        this.wire = wire;
        this.bus = bus;
        this.follower = follower;
    }

    /// <summary>Creates the annotation on the resource its target names. The job it is for, where it is for one, goes beside the annotation.</summary>
    public async Task<MarkCreateOkResponse> AnnotationAsync(MarkAnnotationRequest input, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        (await wire.RequestAsync(BusOperations.MarkCreateRequest, new MarkCreateRequest
        {
            Request = new CreateAnnotationRequest { Motivation = input.Motivation, Target = input.Target, Body = input.Body },
            ResourceId = input.Target.Source,
            Instrument = instrument,
            JobId = input.JobId,
            Attempt = input.Attempt,
        }, cancellation: cancellation).ConfigureAwait(Spawning.Captures)).Response;

    /// <summary>Deletes the annotation from the resource.</summary>
    public Task DeleteAsync(ResourceId resourceId, AnnotationId annotationId, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.MarkDelete, new MarkDeleteCommand
        {
            ResourceId = resourceId,
            AnnotationId = annotationId,
            Instrument = instrument,
        }, cancellation: cancellation);

    /// <summary>Archives the resource.</summary>
    public Task ArchiveAsync(ResourceId resourceId, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.MarkArchive, new MarkArchiveCommand { ResourceId = resourceId, Instrument = instrument }, cancellation: cancellation);

    /// <summary>Brings the resource back from the archive.</summary>
    public Task UnarchiveAsync(ResourceId resourceId, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.MarkUnarchive, new MarkUnarchiveCommand { ResourceId = resourceId, Instrument = instrument }, cancellation: cancellation);

    /// <summary>Replaces the resource's entity types with the updated list, naming the current list it replaces.</summary>
    public Task UpdateEntityTypesAsync(ResourceId resourceId, IReadOnlyList<string> current, IReadOnlyList<string> updated,
        IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.MarkUpdateEntityTypes, new MarkUpdateEntityTypesCommand
        {
            ResourceId = resourceId,
            CurrentEntityTypes = current,
            UpdatedEntityTypes = updated,
            Instrument = instrument,
        }, cancellation: cancellation);

    /// <summary>Names the conversation: its title from now on. The last name given it is its name.</summary>
    public Task NameConversationAsync(ConversationId conversationId, string name, IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.MarkNameConversation, new MarkNameConversationCommand
        {
            ConversationId = conversationId,
            Name = name,
            Instrument = instrument,
        }, cancellation: cancellation);

    /// <summary>Asks for the annotating of a resource as a job, of <paramref name="askedOf"/> alone where somebody is named,
    /// and follows it: the job at each change, and as it ended.</summary>
    public Delegation Delegate(ResourceId resourceId, MarkJobParams params_, UserId? askedOf = null) =>
        follower.Follow(new JobDescription.MarkJobDescription(new MarkJobDescription { ResourceId = resourceId, Params = params_ }), askedOf);

    /// <summary>Asks, on this client's own bus, for a new annotation of the selection, for the resource's viewer to compose.</summary>
    public void Request(ResourceId source, AnnotationSelector selector, Motivation motivation) =>
        bus.Emit(BusChannels.MarkRequested, new MarkRequestedEvent { Source = source, Selector = selector, Motivation = motivation });

    /// <summary>Submits a composed annotation on this client's own bus, for the resource's state unit to create.</summary>
    public void Submit(MarkSubmitEvent input) => bus.Emit(BusChannels.MarkSubmit, input);

    /// <summary>Tells this client's own bus that deleting an annotation failed, for a viewer to show.</summary>
    public void ReportDeleteError(ResourceErrorEvent input) => bus.Emit(BusChannels.MarkDeleteError, input);
}
