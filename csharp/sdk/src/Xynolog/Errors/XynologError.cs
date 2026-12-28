using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Types;

namespace Xynolog.Errors;

/// <summary>The base of every error the SDK throws. One whose failure the protocol states a code for carries it as an
/// <see cref="ICodedError"/>.</summary>
public abstract class XynologError : Exception
{
    /// <summary>How many of what a stream says before anyone reads it are kept for its first reader: a session's errors, a
    /// transport's failures, a registry's own errors, and a worker's claim refusals and stalls.</summary>
    internal static readonly int KeptForFirstReader = Timings.ErrorsKeptForFirstReaderCount;

    private protected XynologError(string message, int? status = null, Exception? inner = null) : base(message, inner)
    {
        Status = status;
    }

    /// <summary>The HTTP status the failure was answered with, when one was.</summary>
    public int? Status { get; }

    /// <summary>Whether what failed so is asked again after a wait, as the retry rule <c>follow</c> has it.</summary>
    internal bool IsAskedAgain => this is IRequestFailure failure && ProtocolFacts.RetryFollow(failure.RequestFailureCode);
}

/// <summary>An error that carries the protocol's code for its failure, a code of its own vocabulary, which a caller can
/// branch on.</summary>
public interface ICodedError
{
    /// <summary>The protocol's code for the failure.</summary>
    public string Code { get; }
}

/// <summary>An error a request of a client fails with: a live query, a cache's load, or a read asked afresh.</summary>
public interface IRequestFailure : ICodedError
{
    /// <summary>The error's code, as a code of a failed request.</summary>
    public RequestFailureCode RequestFailureCode { get; }
}

/// <summary>An error a delegated job's follower ends with, without the job's result: how the job ended (a
/// <see cref="JobError"/>), or why a request of the follower failed (a <see cref="BusRequestError"/> or a
/// <see cref="TransportError"/>).</summary>
public interface IDelegationFailure : ICodedError
{
    /// <summary>The error's code, as a code of a follower that ended without its result.</summary>
    public DelegationFailureCode DelegationFailureCode { get; }
    /// <summary>What failed, as it is said.</summary>
    public string Message { get; }
}

/// <summary>What a session says on its errors: one of its own (a <see cref="SessionError"/>), or a failure of its
/// transport (a <see cref="TransportError"/>).</summary>
public interface ISessionSaid : ICodedError
{
    /// <summary>What failed, as it is said.</summary>
    public string Message { get; }
}

/// <summary>Thrown when a bus request is answered on its operation's failure channel, in that answer's own
/// words.</summary>
public sealed class BusRequestError : XynologError, IRequestFailure, IDelegationFailure
{
    /// <summary>A failure of <paramref name="code"/>, a code of <see cref="BusRequestErrorCode"/>.</summary>
    public BusRequestError(string code, string message) : base(message)
    {
        RequestFailureCode = RequestFailureCode.OfBusRequest(code);
        DelegationFailureCode = DelegationFailureCode.OfBusRequest(code);
        Code = code;
    }

    /// <summary>The failure's code, of <see cref="BusRequestErrorCode"/>.</summary>
    public string Code { get; }
    /// <inheritdoc/>
    public RequestFailureCode RequestFailureCode { get; }
    /// <inheritdoc/>
    public DelegationFailureCode DelegationFailureCode { get; }
}

/// <summary>Thrown when the gateway cannot be reached, does not answer in time, refuses a request, or answers with what
/// the protocol does not allow.</summary>
public sealed class TransportError : XynologError, IRequestFailure, IDelegationFailure, ISessionSaid
{
    /// <summary>A failure of <paramref name="code"/>, a code of <see cref="TransportErrorCode"/>.</summary>
    public TransportError(string code, string message, int? status = null, Exception? inner = null) : base(message, status, inner)
    {
        RequestFailureCode = RequestFailureCode.OfTransport(code);
        DelegationFailureCode = DelegationFailureCode.OfTransport(code);
        Code = code;
    }

    /// <summary>The failure's code, of <see cref="TransportErrorCode"/>.</summary>
    public string Code { get; }
    /// <inheritdoc/>
    public RequestFailureCode RequestFailureCode { get; }
    /// <inheritdoc/>
    public DelegationFailureCode DelegationFailureCode { get; }
}

/// <summary>Thrown when signing in, or renewing a credential, fails.</summary>
public sealed class SignInError(string code, string message, int? status = null, Exception? inner = null)
    : XynologError(message, status, inner), ICodedError
{
    /// <summary>The failure's code, of <see cref="SignInErrorCode"/>.</summary>
    public string Code { get; } = code;
}

/// <summary>Thrown when a session to a knowledge base cannot be opened or kept.</summary>
public sealed class SessionError(string code, string message, Exception? inner = null) : XynologError(message, inner: inner), ISessionSaid
{
    /// <summary>The failure's code, of <see cref="SessionErrorCode"/>.</summary>
    public string Code { get; } = code;
}

/// <summary>Thrown when a job a caller follows fails or is cancelled.</summary>
public sealed class JobError : XynologError, IDelegationFailure
{
    internal JobError(string code, string message, JobId jobId, FailureClass? failureClass = null) : base(message)
    {
        DelegationFailureCode = DelegationFailureCode.OfJob(code);
        Code = code;
        JobId = jobId;
        FailureClass = failureClass;
    }

    /// <summary>The failure's code, of <see cref="JobErrorCode"/>.</summary>
    public string Code { get; }
    /// <inheritdoc/>
    public DelegationFailureCode DelegationFailureCode { get; }
    /// <summary>The job that failed or was cancelled.</summary>
    public JobId JobId { get; }
    /// <summary>Whether the job's failure is transient or permanent, when the job stated it.</summary>
    public FailureClass? FailureClass { get; }
}

/// <summary>Thrown when a registry is asked to activate a knowledge base it holds no entry of: an id is all it is
/// given, and an entry, an address and a session, is what only a sign-in brings. Signing out of or removing an id it
/// holds no entry of and no sign-in is stored for throws it too. It is a caller's mistake, and carries no
/// code.</summary>
public sealed class UnknownKbError(string kbId) : XynologError("No knowledge base is registered under " + kbId)
{
    /// <summary>The id the registry holds no entry of.</summary>
    public string KbId { get; } = kbId;
}

/// <summary>What a handler <see cref="Bus.AnswerAsync{TRequest, TResult, TFailure}"/> runs throws to fail the request it
/// was handed with <see cref="Error"/>, which is sent on the operation's failure channel as it is. Any other exception
/// the handler throws is sent there as a <see cref="CommandError"/> with the exception's message, and nothing else of
/// it.</summary>
public sealed class CommandFailure : Exception
{
    /// <summary>A failure that sends <paramref name="error"/>.</summary>
    public CommandFailure(CommandError error) : base(error?.Message)
    {
        ArgumentNullException.ThrowIfNull(error);
        Error = error;
    }

    /// <summary>The error sent on the operation's failure channel.</summary>
    public CommandError Error { get; }
}
