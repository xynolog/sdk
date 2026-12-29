using System;
using System.Collections.Generic;
using System.Linq;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using Xynolog;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Jobs;
using Xynolog.SignIn;
using Xynolog.Types;

public static class RunWorker
{
    public static async Task RunAsync(HttpEndpoint endpoint, ServiceToken service,
        Worker worker, IReadOnlyList<Instrument> instrument,
        Func<IHeldJob, IReadOnlyList<Instrument>, CancellationToken, Task> settle,
        bool commitsAnnotations = false, HttpClient? http = null,
        CancellationToken cancellation = default)
    {
        var timing = new TransportTiming();
        using var agent = new AgentToken(endpoint, service, timing, http);
        await agent.SignInAsync(cancellation);

        var channels = commitsAnnotations
            ? WorkerRules.JobClaimChannels.Concat(WorkerRules.JobCommitChannels)
            : WorkerRules.JobClaimChannels;
        using var client = new XynologClient(new HttpTransport(agent.Gateway, agent.Token,
            channels, timing, refresher: agent.RefreshAsync, httpClient: http), new ClientTiming());
        using var updates = new CancellationTokenSource();
        var following = FollowTokensAsync(agent, client.Transport, updates.Token);
        var claims = client.Job.Claim(worker);
        try
        {
            while (await claims.NextAsync(cancellation) is { } job)
            {
                // A job that has no end when it is disposed of is failed.
                using (job)
                {
                    using var working = CancellationTokenSource.CreateLinkedTokenSource(cancellation, job.Cancelled);
                    try
                    {
                        await settle(job, instrument, working.Token);
                    }
                    catch (OperationCanceledException) when (cancellation.IsCancellationRequested)
                    {
                        // The worker stops, which gives back the job it holds.
                        await claims.StopAsync();
                        throw;
                    }
                    catch (OperationCanceledException) when (job.Cancelled.IsCancellationRequested && !job.Settled)
                    {
                        await job.ReleaseAsync(instrument: instrument, cancellation: cancellation);
                    }
                    catch (Exception error) when (!job.Settled)
                    {
                        await job.FailAsync(error.Message, instrument: instrument, cancellation: cancellation);
                    }
                    catch (XynologError refused)
                    {
                        Console.Error.WriteLine($"The end of {job.Record.JobId} was not taken: {refused.Message}");
                    }
                }
            }
        }
        finally
        {
            try { await claims.StopAsync(); }
            finally
            {
                updates.Cancel();
                await following;
            }
        }
    }

    private static async Task FollowTokensAsync(AgentToken agent, HttpTransport transport, CancellationToken cancellation)
    {
        try
        {
            await foreach (var _ in agent.TokensChanged(cancellation)) transport.SetToken(agent.Token);
        }
        catch (OperationCanceledException) when (cancellation.IsCancellationRequested) { return; }
    }
}
