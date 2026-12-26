using System.Text.Json;
using Xynolog.Errors;

namespace Xynolog.Protocol;

internal static class ProtocolFacts
{
    private static readonly JsonDocument Registry = JsonDocument.Parse(ProtocolTables.Registry);

    internal static string TraceField => Registry.RootElement.GetProperty("trace").GetProperty("field").GetString()
        ?? throw new InvalidOperationException("No trace field");

    internal static bool RetryEmit(int status) => ClientTables.RetryRules.Boot.Statuses.Any(retried => retried.Value == status);

    internal static bool RetryTransport(int? status, string? method, bool keyed) =>
        status is int answered &&
        (keyed || ClientTables.RetryRules.Transport.IdempotentMethods.Any(idempotent => string.Equals(idempotent, method, StringComparison.OrdinalIgnoreCase))) &&
        ClientTables.RetryRules.Transport.Statuses.Any(retried => retried.Value == answered);

    internal static bool RetryRefresh(int? status) => status is int answered
        ? ClientTables.RetryRules.Refresh.Statuses.Any(retried => retried.Value == answered) || answered >= ClientTables.RetryRules.Refresh.StatusFrom.Value
        : ClientTables.RetryRules.Refresh.NoResponse;

    /// <summary>Whether a request that failed with <paramref name="code"/> is made again, after jobAskAgainMs: a follower's
    /// ask for its job's status, which may have ended unheard (contract/JOBS.md § Following a job), and a listing of every
    /// job (§ Following every job). And a held job's commit (contract/WORKER-CONTRACT.md A5), after a wait of its
    /// own.</summary>
    internal static bool RetryFollow(RequestFailureCode code) => ClientTables.RetryRules.Follow.Codes.Contains(code);

    internal static long? RetryAfterMilliseconds(string? header)
    {
        var seconds = header.AsSpan().Trim();
        if (seconds.IsEmpty || seconds.ContainsAnyExceptInRange('0', '9')) return null;
        return long.TryParse(seconds, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out var value)
            && value <= long.MaxValue / 1000 ? value * 1000 : null;
    }
}
