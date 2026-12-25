using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog.State;

/// <summary>Every job the queue of a knowledge base has, or those of one of its resources, whoever asked for them: the
/// open ones, and each that ended, for as long as the queue keeps it. It rests on the queue's word alone, the list and
/// the announcements (protocol/contract/JOBS.md § Following every job), and starts no job and cancels none.</summary>
public sealed class JobsStateUnit : IStateUnit
{
    /// <summary>How many jobs each page is asked for (protocol/contract/JOBS.md § Following every job).</summary>
    private const int PageJobs = 200;

    private readonly XynologClient client;
    private readonly ResourceId? resourceId;
    private readonly UnitWork work;
    private readonly EventBus.Subscription announcements;
    private readonly Dictionary<JobId, Job> held = [];
    /// <summary>The listing under way: each job it has given, or that was announced since it began. An answer to any
    /// other is not read.</summary>
    private HashSet<JobId>? listing;
    /// <summary>What gives up the listing under way, or the wait after one that failed.</summary>
    private CancellationTokenSource? asking;

    /// <summary>The jobs, oldest first; whether they have been listed; and why the last listing failed, until one
    /// succeeds.</summary>
    public StateValue<JobsState> State { get; } = new(new JobsState { Jobs = [], IsListed = false });

    /// <summary>Follows the jobs of <paramref name="resourceId"/>, or, without one, every job of the knowledge
    /// base.</summary>
    public JobsStateUnit(XynologClient client, ResourceId? resourceId = null)
    {
        this.client = client;
        this.resourceId = resourceId;
        work = new UnitWork(client.Transport.Closed);
        announcements = client.Bus.Listen([BusChannels.JobAnnounce.Name]);
        work.Run(ReadAnnouncementsAsync);
        work.Run(ReadOpeningsAsync);
    }

    private async Task ReadAnnouncementsAsync(CancellationToken cancellation)
    {
        while (await announcements.Reader.WaitToReadAsync(cancellation).ConfigureAwait(Spawning.Captures))
            lock (work.Gate) HearAnnouncements();
    }

    /// <summary>Lists at every opening, the first among them: what was announced before it was not heard.</summary>
    private async Task ReadOpeningsAsync(CancellationToken cancellation)
    {
        await foreach (var state in client.Transport.States(cancellation).ConfigureAwait(Spawning.Captures))
        {
            if (state != ConnectionState.Open) continue;
            lock (work.Gate)
            {
                // What the stream before gave is older than the listing, and must not be heard as announced since.
                HearAnnouncements();
                if (work.Active) List();
            }
        }
    }

    private void HearAnnouncements()
    {
        while (work.Active && announcements.Reader.TryRead(out var carried))
        {
            if (Bus.Heard(BusChannels.JobAnnounce, carried) is Heard<JobAnnouncement>.Delivered { Frame.Payload: var announced }) Hear(announced);
            else List();
        }
    }

    private void Hear(JobAnnouncement announced)
    {
        var job = announced.Job;
        if (job is not null && resourceId is not null && ParamsOf(job).ResourceId != resourceId) return;
        listing?.Add(announced.JobId);
        if (job is null ? held.Remove(announced.JobId) : Take(job)) Show();
    }

    /// <summary>Begins a listing, giving up the one under way or the wait after one that failed.</summary>
    private void List()
    {
        var before = asking;
        var heardOf = new HashSet<JobId>();
        var asked = CancellationTokenSource.CreateLinkedTokenSource(work.Token);
        listing = heardOf;
        asking = asked;
        before?.Cancel();
        work.Run(_ => ListAsync(heardOf, asked));
    }

    private async Task ListAsync(HashSet<JobId> heardOf, CancellationTokenSource asked)
    {
        try { await ReadPagesAsync(heardOf, asked.Token).ConfigureAwait(Spawning.Captures); }
        catch (XynologError error)
        {
            lock (work.Gate)
            {
                if (!work.Active || listing != heardOf) return;
                listing = null;
                State.Set(State.Value with { Failure = error });
            }
            if (error is not IRequestFailure failure || !ProtocolFacts.RetryFollow(failure.RequestFailureCode)) return;
            await Task.Delay(TimeSpan.FromMilliseconds(client.Timing.JobStatusPollMs), client.Transport.Clock, asked.Token).ConfigureAwait(Spawning.Captures);
            lock (work.Gate)
                if (work.Active && asking == asked) List();
        }
        finally
        {
            lock (work.Gate)
            {
                if (asking == asked) asking = null;
                asked.Dispose();
            }
        }
    }

    private async Task ReadPagesAsync(HashSet<JobId> heardOf, CancellationToken cancellation)
    {
        JobPosition? after = null;
        do
        {
            var page = await client.Job.ListAsync(new JobListRequest { ResourceId = resourceId, After = after, Limit = PageJobs }, cancellation).ConfigureAwait(Spawning.Captures);
            lock (work.Gate)
            {
                if (!work.Active || listing != heardOf) return;
                TakePage(page, heardOf);
            }
            after = page.Next;
        }
        while (after is not null);
    }

    private void TakePage(JobListResponse page, HashSet<JobId> heardOf)
    {
        foreach (var job in page.Jobs)
        {
            var id = JobFollower.MetadataOf(job).Id;
            // The queue let go of it since the page was read.
            if (heardOf.Contains(id) && !held.ContainsKey(id)) continue;
            heardOf.Add(id);
            Take(job);
        }
        if (page.Next is not null)
        {
            Show();
            return;
        }
        listing = null;
        foreach (var id in held.Keys.Where(id => !heardOf.Contains(id)).ToArray()) held.Remove(id);
        State.Set(new JobsState { Jobs = InOrder(), IsListed = true });
    }

    /// <summary>Holds <paramref name="job"/> unless the copy held is as late, and says whether it did.</summary>
    private bool Take(Job job)
    {
        var metadata = JobFollower.MetadataOf(job);
        if (held.TryGetValue(metadata.Id, out var before) && JobFollower.MetadataOf(before).Revision >= metadata.Revision) return false;
        held[metadata.Id] = job;
        return true;
    }

    private void Show() => State.Set(State.Value with { Jobs = InOrder() });

    /// <summary>The jobs held, oldest first, and by id among equals: the queue's own order, which compares both as
    /// text.</summary>
    private IReadOnlyList<Job> InOrder() => Array.AsReadOnly(held.Values.OrderBy(job => JobFollower.MetadataOf(job).Created, StringComparer.Ordinal)
        .ThenBy(job => JobFollower.MetadataOf(job).Id.Value, StringComparer.Ordinal).ToArray());

    private static JobParams ParamsOf(Job job) => job switch
    {
        Job.JobPending(var pending) => pending.Params,
        Job.JobRunning(var running) => running.Params,
        Job.JobComplete(var complete) => complete.Params,
        Job.JobFailed(var failed) => failed.Params,
        Job.JobCancelled(var cancelled) => cancelled.Params,
    };

    /// <inheritdoc/>
    public void Dispose()
    {
        lock (work.Gate)
        {
            work.Dispose();
            announcements.Dispose();
            State.Close();
        }
    }
}
