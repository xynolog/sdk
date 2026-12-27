using System.Diagnostics;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog;

/// <summary>
/// The workers a client was given, said to the queue (WORKER-CONTRACT § Saying who works here). It does nothing until it is
/// given one.
/// <para>A client says one list, of every worker it was given, and its answer says what the account's workers hold. The list is
/// the client's to say, and no worker says one of its own. One list is unanswered at a time, and whatever asks for another
/// meanwhile has one more said, as things are by then.</para>
/// </summary>
internal sealed class Roster(HttpTransport transport, Bus wire, ClientTiming timing)
{
    private readonly object gate = new();
    /// <summary>The client's own id, made with it.</summary>
    private readonly string client = Guid.NewGuid().ToString();
    private readonly List<Member> members = [];
    /// <summary>The attempts of an earlier run that are being ended, and those of them that were, until the list they were on is
    /// told.</summary>
    private readonly List<JobHeld> leftBehind = [];
    private int ending;
    private int number;
    private bool asked;
    private Said? saying;
    private CancellationTokenSource? askAgain;
    private CancellationTokenSource? watching;
    /// <summary>Whether the stream is open, read while a worker's claims are.</summary>
    private bool open;
    /// <summary>Whether the last list was answered, and its workers are still to be told.</summary>
    private bool answered;

    /// <summary>How a worker stands at a client that was given it: it takes jobs; it was told to stop, and is listed as one that
    /// takes none; or it was given to another client, which lists it.</summary>
    private enum Standing { TakesJobs, TakesNone, Elsewhere }

    /// <summary>How long after a request that failed so it is made again.</summary>
    internal int AskAgainMs => timing.JobAskAgainMs;

    /// <summary>A worker the client was given.</summary>
    private sealed class Member(Claims claims)
    {
        internal Worker Worker { get; } = claims.Worker;
        internal Standing Standing { get; set; }
        /// <summary>The worker's here, until they end.</summary>
        internal Claims? Claims { get; set; } = claims;
        /// <summary>Whether its claims wait for the next list's answer to end.</summary>
        internal bool Stops { get; set; }
    }

    /// <summary>A list as it was said: whether it lists a worker that takes jobs, how long it waits for its answer, and the
    /// claims that wait for that answer to end.</summary>
    private sealed record Said(bool Takes, int WithinMs, IReadOnlyList<Claims> Stops);

    /// <summary>Has a list said, or one more when one is unanswered.</summary>
    internal void Ask()
    {
        lock (gate)
        {
            asked = true;
            Turn();
        }
    }

    /// <summary>Says that the worker of <paramref name="claims"/> takes jobs here. They are told what becomes of each list from
    /// then on.</summary>
    internal void Join(Claims claims)
    {
        lock (gate)
        {
            members.RemoveAll(member => member.Worker == claims.Worker);
            members.Add(new(claims));
            asked = true;
            if (watching is null)
            {
                watching = new();
                _ = WatchAsync(watching.Token);
            }
            Turn();
        }
    }

    /// <summary>Says that the worker of <paramref name="claims"/> takes no more jobs: a list says so at once. They are told what
    /// the account's workers hold by its answer.</summary>
    internal void Stop(Claims claims)
    {
        lock (gate)
        {
            if (MemberOf(claims) is { } member)
            {
                member.Standing = Standing.TakesNone;
                member.Stops = true;
                asked = true;
            }
            Turn();
        }
    }

    /// <summary>Says that <paramref name="claims"/> have ended: they are told nothing more. A worker that went to another client
    /// is on this one's list no more, of which nothing is said.</summary>
    internal void Leave(Claims claims, bool displaced)
    {
        lock (gate)
        {
            if (MemberOf(claims) is { } member)
            {
                if (displaced) member.Standing = Standing.Elsewhere;
                member.Claims = null;
                member.Stops = false;
            }
            Turn();
        }
    }

    private Member? MemberOf(Claims claims) => members.Find(member => member.Claims == claims);

    /// <summary>Reads the stream's state until no worker's claims are left. Each change of it takes back what was listed, and has
    /// the list said again once the stream is open.</summary>
    private async Task WatchAsync(CancellationToken watched)
    {
        var known = false;
        try
        {
            await foreach (var state in transport.States(watched).ConfigureAwait(Spawning.Captures))
            {
                lock (gate)
                {
                    if (watched.IsCancellationRequested) return;
                    if (state == ConnectionState.Closed)
                    {
                        Close();
                        return;
                    }
                    open = state == ConnectionState.Open;
                    // The first is how the stream stands, and no change of it.
                    if (known)
                    {
                        answered = false;
                        Tell(static claims => claims.Dropped());
                        asked = true;
                    }
                    known = true;
                    Turn();
                }
            }
        }
        catch (OperationCanceledException) when (watched.IsCancellationRequested) { }
    }

    /// <summary>Says a list, or tells of the last one, as things ask for it. This and what follows hold the gate.</summary>
    private void Turn()
    {
        if (answered && ending == 0)
        {
            answered = false;
            leftBehind.Clear();
            // One that comes after it is as things are by then, and is told when it is answered.
            if (!asked) Tell(static claims => claims.Listed());
        }
        if (saying is null) Say();
        if (saying is null && ending == 0 && watching is { } watched && !IsRead)
        {
            _ = Spawning.CancelAsync(watched);
            watching = null;
            open = false;
        }
    }

    /// <summary>Whether a worker's claims are left to say a list for.</summary>
    private bool IsRead => members.Exists(member => member.Claims is not null);

    private void Tell(Action<Claims> told)
    {
        foreach (var member in members)
            if (member.Claims is { } claims) claims.Happened(() => told(claims));
    }

    /// <summary>Says the list, if one is asked for. It waits for the stream to be open, unless a worker is stopping: that is said
    /// at once, or not at all.</summary>
    private void Say()
    {
        if (!asked || (!open && !members.Exists(member => member.Stops))) return;
        asked = false;
        if (!IsRead) return;
        var listed = members.Where(member => member.Standing != Standing.Elsewhere).ToArray();
        var said = new Said(
            listed.Any(member => member.Standing == Standing.TakesJobs),
            members.Max(member => member.Claims?.ClaimTimeoutMs ?? 0),
            [.. members.Where(member => member.Stops).Select(member => member.Claims).OfType<Claims>()]);
        foreach (var member in members) member.Stops = false;
        AskNoMore();
        answered = false;
        saying = said;
        var command = new JobRegisterWorkersCommand
        {
            Client = client,
            Number = ++number,
            Workers = [.. listed.Select(member => member.Worker.Listed(member.Standing == Standing.TakesJobs))],
        };
        _ = Spawning.Run(() => SayAsync(said, command));
    }

    private async Task SayAsync(Said said, JobRegisterWorkersCommand command)
    {
        // A list is the client's, and of no job.
        Activity.Current = null;
        IReadOnlyList<JobHeld>? held = null;
        XynologError? failed = null;
        try
        {
            held = (await wire.RequestAsync(BusOperations.JobRegisterWorkers, command, said.WithinMs).ConfigureAwait(Spawning.Captures)).Response.Held;
        }
        catch (XynologError error) { failed = error; }
        lock (gate)
        {
            saying = null;
            if (held is not null) AnsweredWith(said, held);
            if (failed is not null) Refused(said, failed);
            Turn();
        }
    }

    /// <summary>Takes what the account's workers hold, as the answer to <paramref name="said"/> has it. Each attempt of a worker
    /// the client was never given is one that an earlier run of its program left behind, and is ended before any worker is told
    /// that it is listed.</summary>
    private void AnsweredWith(Said said, IReadOnlyList<JobHeld> held)
    {
        foreach (var claims in said.Stops) claims.Happened(() => claims.LastListed(held));
        foreach (var left in held)
        {
            if (members.Exists(member => member.Worker.Id == left.Worker) || leftBehind.Contains(left)) continue;
            leftBehind.Add(left);
            ending++;
            _ = Spawning.Run(() => EndLeftBehindAsync(left, said.WithinMs));
        }
        answered = open;
    }

    /// <summary>Ends an attempt an earlier run of the program left behind. How that is answered is nobody's to act on: the
    /// attempt is over, or the next list shows it again.</summary>
    private async Task EndLeftBehindAsync(JobHeld left, int withinMs)
    {
        Activity.Current = null;
        var end = new JobEnd(new JobSettleCommand.FailedJobSettleCommand(new FailedJobSettleCommand
        {
            JobId = left.JobId,
            Attempt = left.Attempt,
            Error = JobEnd.ErrorOf("The program that was doing this job ended without saying how it went."),
            FailureClass = FailureClass.Transient,
        }), SdkTelemetry.UnrecordedTrace());
        await end.SayAsync(transport, withinMs, AskAgainMs, CancellationToken.None, transport.Closed).ConfigureAwait(Spawning.Captures);
        lock (gate)
        {
            ending--;
            Turn();
        }
    }

    /// <summary>Takes why <paramref name="said"/> was not taken. Each worker's claims report it as a refusal. A list said for a
    /// stop alone is said once, and nobody is told of its failure.</summary>
    private void Refused(Said said, XynologError failed)
    {
        foreach (var claims in said.Stops) claims.Happened(() => claims.LastListed(null));
        // The client closes, which its claims see for themselves.
        if (!said.Takes || failed is BusRequestError { Code: BusRequestErrorCode.Closed }) return;
        if (failed.IsAskedAgain)
        {
            askAgain = new();
            _ = AskAgainAsync(askAgain);
        }
        var refusal = Claims.RefusalOf(failed);
        Tell(claims => claims.NotListed(refusal));
    }

    private async Task AskAgainAsync(CancellationTokenSource due)
    {
        await Task.Delay(TimeSpan.FromMilliseconds(AskAgainMs), transport.Clock, due.Token)
            .ConfigureAwait(Spawning.Options(ConfigureAwaitOptions.SuppressThrowing));
        lock (gate)
        {
            if (askAgain != due) return;
            askAgain = null;
            asked = true;
            Turn();
        }
    }

    private void AskNoMore()
    {
        if (askAgain is { } due) _ = Spawning.CancelAsync(due);
        askAgain = null;
    }

    /// <summary>Says that the client's stream has ended, and with it each worker's claims.</summary>
    private void Close()
    {
        AskNoMore();
        asked = answered = false;
        Tell(static claims => claims.Closed());
        foreach (var member in members)
        {
            member.Claims = null;
            member.Stops = false;
        }
        Turn();
    }
}
