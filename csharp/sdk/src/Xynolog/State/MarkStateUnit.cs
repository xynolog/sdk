using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog.State;

/// <summary>A resource's annotating: the annotation being composed from a request on this client's own bus, its creation
/// on submit, and the annotating job asked for last, as the queue has it.</summary>
public sealed class MarkStateUnit : IStateUnit
{
    private readonly XynologClient client;
    private readonly ResourceId resourceId;
    private readonly UnitWork work;
    private readonly EventBus.Subscription events;
    private readonly Delegated<Motivation?> delegated;

    /// <summary>The annotation being composed for the resource, from the selection a request asked for, until it is
    /// created or cancelled.</summary>
    public StateValue<PendingAnnotation?> PendingAnnotation { get; } = new(null);
    /// <summary>The motivation of the annotating job that is under way, or null when none is.</summary>
    public StateValue<Motivation?> DelegatingMotivation => delegated.UnderWay;
    /// <summary>The annotating job asked for last, as the queue has it and then as it ended. Null before the queue has it, and
    /// once dismissed.</summary>
    public StateValue<Job?> Job => delegated.Job;
    /// <summary>Why the last annotating job ended without completing: it failed or was cancelled, or it could be followed no
    /// further. Null while one is under way, after one that completed, and once dismissed.</summary>
    public StateValue<IDelegationFailure?> Failure => delegated.Failure;

    /// <summary>Starts listening to this client's own bus for requests and submissions of annotations of the resource.</summary>
    public MarkStateUnit(XynologClient client, ResourceId resourceId)
    {
        this.client = client;
        this.resourceId = resourceId;
        work = new UnitWork(client.Transport.Closed);
        delegated = new(work, null);
        events = client.Bus.Listen([BusChannels.MarkRequested.Name, BusChannels.MarkSubmit.Name]);
        work.Run(ReadAsync);
    }

    /// <summary>Asks for the annotating of the resource as a job, of <paramref name="askedOf"/> alone where somebody is named,
    /// and shows that job in place of the last.</summary>
    public void RequestDelegate(MarkJobParams parameters, UserId? askedOf = null)
    {
        var motivation = parameters switch
        {
            MarkJobParams.HighlightingJobParams => Motivation.Highlighting,
            MarkJobParams.CommentingJobParams => Motivation.Commenting,
            MarkJobParams.AssessingJobParams => Motivation.Assessing,
            MarkJobParams.LinkingJobParams => Motivation.Linking,
            MarkJobParams.TaggingJobParams => Motivation.Tagging,
        };
        delegated.Show(motivation, client.Mark.Delegate(resourceId, parameters, askedOf));
    }

    /// <summary>Drops the annotation being composed.</summary>
    public void CancelPending()
    {
        lock (work.Gate)
            if (work.Active) PendingAnnotation.Set(null);
    }

    /// <summary>Shows the last annotating job no more, nor why it ended.</summary>
    public void DismissJob() => delegated.Dismiss();

    private async Task ReadAsync(CancellationToken cancellation)
    {
        await foreach (var carried in Spawning.ReadAll(events.Reader, cancellation).ConfigureAwait(Spawning.Captures))
        {
            lock (work.Gate)
            {
                if (!work.Active) return;
                // A frame refused, or one whose payload is not its channel's, is nobody's to act on.
                if (carried.Channel == BusChannels.MarkRequested.Name)
                {
                    if (Bus.Heard(BusChannels.MarkRequested, carried) is Heard<MarkRequestedEvent>.Delivered { Frame.Payload: var request } && request.Source == resourceId)
                        PendingAnnotation.Set(new PendingAnnotation { Selector = request.Selector, Motivation = request.Motivation });
                }
                else if (Bus.Heard(BusChannels.MarkSubmit, carried) is Heard<MarkSubmitEvent>.Delivered { Frame.Payload: var submission } && submission.Source == resourceId)
                {
                    var composed = PendingAnnotation.Value;
                    work.Run(token => CreateAsync(submission, composed, token));
                }
            }
        }
    }

    private async Task CreateAsync(MarkSubmitEvent submission, PendingAnnotation? composed, CancellationToken cancellation)
    {
        var target = new AnnotationTarget { Source = resourceId, Selector = submission.Selector };
        try
        {
            await client.Mark.AnnotationAsync(new MarkAnnotationRequest
            {
                Target = target,
                Motivation = submission.Motivation,
                Body = submission.Body,
            }, cancellation: cancellation).ConfigureAwait(Spawning.Captures);
            lock (work.Gate)
                if (work.Active && ReferenceEquals(PendingAnnotation.Value, composed)) PendingAnnotation.Set(null);
        }
        catch (XynologError failure)
        {
            lock (work.Gate)
                if (work.Active) client.Bus.Emit(BusChannels.MarkCreateError,
                    new ResourceErrorEvent { ResourceId = resourceId, Message = failure.Message });
        }
    }

    /// <inheritdoc/>
    public void Dispose()
    {
        lock (work.Gate)
        {
            work.Dispose();
            events.Dispose();
            PendingAnnotation.Close();
            delegated.Close();
        }
    }
}
