using System.Text.Json;
using Xynolog;
using Xynolog.Errors;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Types;

/// <summary>Each line the driver writes, as the suite reads it (ConformanceDriverLine).</summary>
internal static class Lines
{
    internal static ConformanceDriverLine Ready { get; } = new ConformanceDriverLine.Ready(new());

    internal static ConformanceDriverLine Ok(long id, JsonElement answer) =>
        new ConformanceDriverLine.Ok(new() { Id = id, Ok = answer });

    internal static ConformanceDriverLine Failed(long id, Exception error) =>
        new ConformanceDriverLine.Failed(new() { Id = id, Error = Failure(error) });

    internal static ConformanceDriverLine Abandoned(long id) =>
        new ConformanceDriverLine.Abandoned(new() { Id = id });

    internal static ConformanceDriverLine Unsupported(long id) =>
        new ConformanceDriverLine.Unsupported(new() { Id = id });

    internal static ConformanceDriverLine Misuse(long id, Exception error) =>
        new ConformanceDriverLine.Misuse(new() { Id = id, Misuse = error.Message });

    internal static ConformanceDriverLine State(ConnectionState state) =>
        new ConformanceDriverLine.State(new()
        {
            State = JsonSerializer.SerializeToElement(state).GetString()
                ?? throw new InvalidOperationException("A state is null"),
        });

    internal static ConformanceDriverLine Frame(ReceivedBusFrame received) =>
        new ConformanceDriverLine.Frame(new()
        {
            Frame = new()
            {
                Channel = received.Channel,
                CorrelationId = received.CorrelationId,
                Payload = received.Frame.Payload,
                Scope = received.Frame.Scope,
                Trace = received.Carrier,
            },
        });

    internal static ConformanceDriverLine ErrorStream(Exception error) =>
        new ConformanceDriverLine.ErrorStream(new() { Error = Failure(error) });

    internal static ConformanceDriverLine Progress(long upload, long bytesUploaded, long? totalBytes) =>
        new ConformanceDriverLine.Progress(new() { Progress = new() { Upload = upload, BytesUploaded = bytesUploaded, TotalBytes = totalBytes } });

    internal static ConformanceDriverLine Pending(string observer) =>
        Emission(observer, new ConformanceDriverLineEmissionEmissionState.Pending(new()));

    internal static ConformanceDriverLine Value(string observer, JsonElement value) =>
        Emission(observer, new ConformanceDriverLineEmissionEmissionState.Ready(new() { Value = value }));

    internal static ConformanceDriverLine Unread(string observer, Exception error) =>
        Emission(observer, new ConformanceDriverLineEmissionEmissionState.Failed(new() { Error = Failure(error) }));

    internal static ConformanceDriverLine Completed(string observer) =>
        new ConformanceDriverLine.Completed(new() { Completed = observer });

    // The job as a claimed line reports it: its record, and its description as its verb's.
    internal static ConformanceDriverLine Claimed(IHeldJob job) =>
        new ConformanceDriverLine.Claimed(new()
        {
            Claimed = new()
            {
                JobId = job.Record.JobId,
                JobType = job.Record.JobType,
                ResourceId = job.Record.ResourceId,
                Params = job.Record.Params,
                Attempt = job.Record.Attempt,
                CompletedUnits = job.Record.CompletedUnits,
                UnitCursors = job.Record.UnitCursors,
                RetryCount = job.Record.RetryCount,
                MaxRetries = job.Record.MaxRetries,
                Description = job switch
                {
                    HeldMarkJob mark => new ConformanceHeldJobDescription.MarkJobParams(mark.Description),
                    HeldYieldJob yielding => new ConformanceHeldJobDescription.YieldJobParams(yielding.Description),
                    _ => throw new InvalidOperationException($"a held job of no verb: {job.GetType()}"),
                },
            },
        });

    internal static ConformanceDriverLine Refused(ClaimRefusal refusal) =>
        new ConformanceDriverLine.Refused(new() { Refused = new() { Code = refusal.Code, Detail = refusal.Message } });

    internal static ConformanceDriverLine Signalled(JobId job) =>
        new ConformanceDriverLine.Signalled(new() { Signalled = job.Value });

    internal static ConformanceDriverLine Stalled(JobId job) =>
        new ConformanceDriverLine.Stalled(new() { Stalled = job.Value });

    internal static ConformanceFailure Failure(Exception error) => new()
    {
        Code = (error as ICodedError)?.Code,
        Status = (error as XynologError)?.Status is { } status ? new HttpStatus(status) : null,
        Detail = error.Message,
        FailureClass = (error as Xynolog.Errors.JobError)?.FailureClass,
    };

    private static ConformanceDriverLine Emission(string observer, ConformanceDriverLineEmissionEmissionState state) =>
        new ConformanceDriverLine.Emission(new() { Emission = new() { Observer = observer, State = state } });
}
