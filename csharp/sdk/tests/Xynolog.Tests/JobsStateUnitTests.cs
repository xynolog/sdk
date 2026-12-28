using System.Net;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.State;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    private static readonly JobListResponse NoJobs = new() { Jobs = [], Total = 0, Limit = 200 };

    private static readonly Job Running = Js.Read<Job>(Jobs.At("job-1", "running", 2));

    private static JobListResponse OneJob() => new() { Jobs = [Running], Total = 1, Limit = 200 };

    [Fact]
    public Task AJobsUnitEndsItsStateAndDoesNothingMoreOnceDisposed() => FollowJobsAsync(new ClientTiming(), async jobs =>
    {
        jobs.Answer(NoJobs);
        await jobs.OpenAsync();
        using var unit = new JobsStateUnit(jobs.Client);
        await jobs.SettleAsync();
        await using var reader = unit.State.GetAsyncEnumerator();
        Assert.True(await reader.MoveNextAsync());
        Assert.True(reader.Current.IsListed);

        unit.Dispose();
        unit.Dispose();
        Assert.False(await reader.MoveNextAsync());
        jobs.Announce(new JobAnnouncement { JobId = JobId.Parse("job-1"), Job = Running });
        await jobs.ReopenAsync();
        Assert.Empty(unit.State.Value.Jobs);
        Assert.Equal(1, jobs.Listings);
    });

    [Fact]
    public Task ADisposedJobsUnitLeavesItsClientOpen() => FollowJobsAsync(new ClientTiming(), async jobs =>
    {
        jobs.Answer(OneJob());
        await jobs.OpenAsync();
        new JobsStateUnit(jobs.Client).Dispose();
        var listing = jobs.Client.Job.ListAsync(new JobListRequest { Limit = 200 });
        await jobs.SettleAsync();
        Assert.Single((await listing).Jobs);
        Assert.Equal(ConnectionState.Open, jobs.Client.State);
    });

    [Fact]
    public Task AJobsUnitDisposedWhileItListsReadsNoAnswer() => FollowJobsAsync(new ClientTiming(), async jobs =>
    {
        await jobs.OpenAsync();
        using var unit = new JobsStateUnit(jobs.Client);
        await jobs.SettleAsync();
        Assert.Equal(1, jobs.Listings);

        unit.Dispose();
        jobs.Answer(OneJob());
        await jobs.SettleAsync();
        Assert.Empty(unit.State.Value.Jobs);
        Assert.False(unit.State.Value.IsListed);
    });

    [Fact]
    public Task AJobsUnitDisposedWhileItWaitsListsNoMore() => FollowJobsAsync(new ClientTiming { JobAskAgainMs = 17_000 }, async jobs =>
    {
        jobs.Refuse();
        await jobs.OpenAsync();
        using var unit = new JobsStateUnit(jobs.Client);
        await jobs.SettleAsync();
        unit.Dispose();
        await jobs.PassAsync(17_000);
        Assert.Equal(1, jobs.Listings);
    });

    [Fact]
    public Task AJobsUnitMadeWhileTheStreamIsDownListsOnceItOpens() => FollowJobsAsync(new ClientTiming(), async jobs =>
    {
        jobs.Answer(NoJobs);
        using var unit = new JobsStateUnit(jobs.Client);
        await jobs.SettleAsync();
        Assert.NotEqual(ConnectionState.Open, jobs.Client.State);
        Assert.Equal(0, jobs.Listings);

        await jobs.OpenAsync();
        Assert.Equal(1, jobs.Listings);
        Assert.True(unit.State.Value.IsListed);
    });

    [Fact]
    public Task AJobsUnitWaitsItsClientsOwnJobAskAgainMsToListAgain() => FollowJobsAsync(new ClientTiming { JobAskAgainMs = 17_000 }, async jobs =>
    {
        jobs.Refuse();
        await jobs.OpenAsync();
        using var unit = new JobsStateUnit(jobs.Client);
        await jobs.SettleAsync();
        Assert.Equal(1, jobs.Listings);
        Assert.Equal(BusRequestErrorCode.PeerUnavailable, Assert.IsType<BusRequestError>(unit.State.Value.Failure).Code);

        await jobs.PassAsync(16_999);
        Assert.Equal(1, jobs.Listings);
        await jobs.PassAsync(1);
        Assert.Equal(2, jobs.Listings);
    });

    [Fact]
    public Task AStreamThatOpensAgainEndsAJobsUnitsWait() => FollowJobsAsync(new ClientTiming { JobAskAgainMs = 17_000 }, async jobs =>
    {
        jobs.Refuse();
        await jobs.OpenAsync();
        using var unit = new JobsStateUnit(jobs.Client);
        await jobs.PassAsync(1_000);
        Assert.Equal(1, jobs.Listings);

        jobs.Answer(NoJobs);
        await jobs.ReopenAsync();
        Assert.Equal(2, jobs.Listings);
        Assert.True(unit.State.Value.IsListed);
        Assert.Null(unit.State.Value.Failure);

        await jobs.PassAsync(60_000);
        Assert.Equal(2, jobs.Listings);
    });

    private static Task FollowJobsAsync(ClientTiming timing, Func<JobsGateway, Task> body) => CaseContext.PlayAsync(async context =>
    {
        using (var jobs = new JobsGateway(timing, context)) await body(jobs);
        await context.DrainAsync();
    });

    /// <summary>A client whose gateway answers each listing of jobs as the test says, its stream down until the test opens
    /// it, on a clock only the test moves.</summary>
    private sealed class JobsGateway : IDisposable
    {
        private const int ReconnectMs = 1_000;

        private readonly CaseContext context;
        private readonly StateCaseClock clock = new(DateTimeOffset.UnixEpoch);
        private readonly Queue<JsonElement> unanswered = new();
        private readonly Handler gateway;
        private readonly HttpClient http;
        private bool isUp;
        private Action<JsonElement>? reply;

        internal XynologClient Client { get; }
        internal int Listings { get; private set; }

        internal JobsGateway(ClientTiming timing, CaseContext context)
        {
            this.context = context;
            gateway = new Handler
            {
                SubscribeStatus = _ => isUp ? HttpStatusCode.OK : HttpStatusCode.ServiceUnavailable,
                Answer = asked =>
                {
                    Assert.Equal(BusOperations.JobListRequested.Request.Name, asked.GetProperty("channel").GetString());
                    Listings++;
                    unanswered.Enqueue(asked);
                },
            };
            http = new HttpClient(gateway);
            Client = new XynologClient("http://unit.test", timing, new TransportTiming { ReconnectMs = ReconnectMs }, "token", http, clock, new ZeroRandom());
        }

        internal void Answer(JobListResponse page) => reply = asked =>
            Reply(gateway, asked, BusOperations.JobListRequested.Result.Name, new JobListResult { Response = page });

        internal void Refuse() => reply = asked =>
            Reply(gateway, asked, BusOperations.JobListRequested.Failure.Name, new CommandError { Code = CommandErrorCode.PeerUnavailable, Message = "nothing answers" });

        internal void Announce(JobAnnouncement payload) =>
            gateway.Stream.Push("event: bus-event\ndata: " + JsonSerializer.Serialize(new { channel = BusChannels.JobAnnounce.Name, payload }) + "\n\n");

        internal async Task OpenAsync()
        {
            isUp = true;
            // Equal jitter over ZeroRandom waits half of it.
            await PassAsync(ReconnectMs / 2);
            Assert.Equal(ConnectionState.Open, Client.State);
        }

        internal async Task ReopenAsync()
        {
            gateway.Stream.Finish();
            await SettleAsync();
            Assert.Equal(ConnectionState.Reconnecting, Client.State);
            await OpenAsync();
        }

        internal async Task PassAsync(int ms)
        {
            await SettleAsync();
            var target = clock.GetTimestamp() + TimeSpan.FromMilliseconds(ms).Ticks;
            while (clock.FireNext(target)) await SettleAsync();
            await SettleAsync();
        }

        /// <summary>Lets what is ready run, and answers each listing asked for once the test has said how.</summary>
        internal async Task SettleAsync()
        {
            await context.DrainAsync();
            while (reply is not null && unanswered.TryDequeue(out var asked))
            {
                reply(asked);
                await context.DrainAsync();
            }
            context.ThrowIfEscaped();
        }

        public void Dispose()
        {
            Client.Dispose();
            http.Dispose();
        }
    }
}
