using System.Diagnostics.CodeAnalysis;
using System.Text.Json;
using Xynolog.Errors;
using Xynolog.Serialization;
using Xynolog.Types;

namespace Xynolog.Jobs;

/// <summary>What a job was asked to do, as its type's.</summary>
public closed record JobRequest
{
    /// <summary>What a mark job was asked to do.</summary>
    /// <param name="Asked">Its parameters.</param>
    public sealed record Mark(MarkJobParams Asked) : JobRequest;
    /// <summary>What a yield job was asked to do.</summary>
    /// <param name="Asked">Its parameters, without the context a resource is made from.</param>
    public sealed record Yield(YieldJobRequest Asked) : JobRequest;
}

/// <summary>Reads what a job was asked to do. A job's params are what everybody is given of it: its resource, and what was
/// asked, whose schema the job's type says.</summary>
public static class JobDescriptions
{
    /// <summary>What <paramref name="job"/> was asked to do, whoever asked for it and however it stands. It reads the job
    /// alone, so of a job that makes a resource it gives what was asked for without the context it is made from, which only
    /// its holder is given.</summary>
    /// <exception cref="TransportError">The params are not those of the job's type: the error's code is <c>error</c>. The
    /// queue takes no such job.</exception>
    public static JobRequest JobDescription(Job job)
    {
        ArgumentNullException.ThrowIfNull(job);
        var (metadata, asked) = PartsOf(job);
        return metadata.Type switch
        {
            JobType.Mark => new JobRequest.Mark(Asked<MarkJobParams>(metadata.Type, asked)),
            JobType.Yield => new JobRequest.Yield(Asked<YieldJobRequest>(metadata.Type, asked)),
        };
    }

    /// <summary>What every job has, whatever its status.</summary>
    internal static (JobMetadata Metadata, JobParams Params) PartsOf(Job job) => job switch
    {
        Job.JobPending(var pending) => (pending.Metadata, pending.Params),
        Job.JobRunning(var running) => (running.Metadata, running.Params),
        Job.JobComplete(var complete) => (complete.Metadata, complete.Params),
        Job.JobFailed(var failed) => (failed.Metadata, failed.Params),
        Job.JobCancelled(var cancelled) => (cancelled.Metadata, cancelled.Params),
    };

    /// <summary>What <paramref name="asked"/>, the params of a job of <paramref name="type"/>, states beside what every
    /// job's do, read as its type's schema <typeparamref name="T"/>; or, in <paramref name="fault"/>, what is said of the
    /// first fault.</summary>
    internal static bool TryRead<T>(JobType type, JobParams asked, [NotNullWhen(true)] out T? read, [NotNullWhen(false)] out string? fault)
        where T : class
    {
        if (Required.TryRead(JsonSerializer.SerializeToElement(asked.AdditionalProperties), out read, out var first))
        {
            fault = null;
            return true;
        }
        fault = "the params of a `" + WireEnumConverter<JobType>.Wire(type) + "` job are not `" + WireJson.SchemaOf(typeof(T)) + "`'s: " + first.Said();
        return false;
    }

    private static T Asked<T>(JobType type, JobParams asked) where T : class =>
        TryRead<T>(type, asked, out var read, out var fault) ? read : throw new TransportError(TransportErrorCode.Error, fault);
}
