using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog.State;

/// <summary>The generating of a resource: whether one is under way, the job asked for last, as the queue has it, and why it
/// ended without a result. A generation is under way from when it is asked for until its job ends, a wait to be tried again
/// among it. What it made is in the job that is complete.</summary>
public sealed class YieldStateUnit : IStateUnit
{
    private readonly XynologClient client;
    private readonly string locale;
    private readonly UnitWork work;
    private readonly Delegated<bool> delegated;

    /// <summary>Whether a generation is under way.</summary>
    public StateValue<bool> IsGenerating => delegated.UnderWay;
    /// <summary>The generation's job asked for last, as the queue has it and then as it ended. Null before the queue has it,
    /// and once dismissed.</summary>
    public StateValue<Job?> Job => delegated.Job;
    /// <summary>Why the last job ended without a result: it failed or was cancelled, or it could be followed no further. Null
    /// while one is under way, after one that completed, and once dismissed.</summary>
    public StateValue<IDelegationFailure?> Failure => delegated.Failure;

    /// <summary>Makes the unit, whose generations are written in the locale unless their parameters name a language.</summary>
    public YieldStateUnit(XynologClient client, string locale)
    {
        this.client = client;
        this.locale = locale;
        work = new UnitWork(client.Transport.Closed);
        delegated = new(work, false);
    }

    /// <summary>Asks for the generation as a job, of <paramref name="askedOf"/> alone where somebody is named, and shows that
    /// job in place of the last.</summary>
    public void Generate(GenerationJobParams parameters, UserId? askedOf = null)
    {
        var written = string.IsNullOrEmpty(parameters.Language) ? parameters with { Language = locale } : parameters;
        delegated.Show(true, client.Yield.Delegate(written, askedOf));
    }

    /// <summary>Shows the last job no more, nor why it ended.</summary>
    public void DismissJob() => delegated.Dismiss();

    /// <inheritdoc/>
    public void Dispose()
    {
        lock (work.Gate)
        {
            work.Dispose();
            delegated.Close();
        }
    }
}
