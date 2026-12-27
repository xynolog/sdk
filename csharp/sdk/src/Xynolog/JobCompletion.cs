using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog;

internal static class JobCompletion
{
    internal static MarkJobCompleteCommand Mark(JobCompleteCommand completion) =>
        completion is JobCompleteCommand.MarkJobCompleteCommand(var mark) ? mark : throw WrongVerb();

    internal static YieldJobCompleteCommand Yield(JobCompleteCommand completion) =>
        completion is JobCompleteCommand.YieldJobCompleteCommand(var yield) ? yield : throw WrongVerb();

    /// <summary>The completion a complete job stands for. A job completed without a result is stored with an empty
    /// one.</summary>
    internal static JobCompleteCommand Of(JobComplete job)
    {
        var result = job.Result switch
        {
            JobStoredResult.Empty => null,
            JobStoredResult.JobResult(var value) => value,
        };
        return job.Metadata.Type switch
        {
            JobType.Mark => new JobCompleteCommand.MarkJobCompleteCommand(new MarkJobCompleteCommand
            {
                JobId = job.Metadata.Id,
                ResourceId = job.Params.ResourceId,
                Result = result switch
                {
                    null => null,
                    JobResult.MarkJobDone(var done) => new MarkJobResult.MarkJobDone(done),
                    JobResult.JobDeclined(var declined) => new MarkJobResult.JobDeclined(declined),
                    _ => throw WrongVerb(),
                },
            }),
            JobType.Yield => new JobCompleteCommand.YieldJobCompleteCommand(new YieldJobCompleteCommand
            {
                JobId = job.Metadata.Id,
                ResourceId = job.Params.ResourceId,
                Result = result switch
                {
                    null => null,
                    JobResult.YieldJobDone(var done) => new YieldJobResult.YieldJobDone(done),
                    JobResult.AnchoredTextJobDone(var done) => new YieldJobResult.AnchoredTextJobDone(done),
                    JobResult.JobDeclined(var declined) => new YieldJobResult.JobDeclined(declined),
                    _ => throw WrongVerb(),
                },
            }),
            _ => throw WrongVerb(),
        };
    }

    internal static JobId Id(JobCompleteCommand completion) => completion switch
    {
        JobCompleteCommand.MarkJobCompleteCommand(var mark) => mark.JobId,
        JobCompleteCommand.YieldJobCompleteCommand(var yield) => yield.JobId,
    };

    private static TransportError WrongVerb() => new(TransportErrorCode.Error, "The job's completion is not the delegated verb's.");
}
