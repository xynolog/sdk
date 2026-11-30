using System.Text.Json;
using Xynolog.Errors;

namespace Xynolog.Protocol;

internal static class ProtocolFacts
{
    private static readonly JsonDocument Registry = JsonDocument.Parse(ProtocolTables.Registry);

    internal static string TraceField => Registry.RootElement.GetProperty("trace").GetProperty("field").GetString()
        ?? throw new InvalidOperationException("No trace field");

    internal static bool RetryEmit(int status) => ProtocolTables.RetryRules.Boot.Statuses.Any(retried => retried.Value == status);

    internal static bool RetryTransport(int? status, string? method, bool keyed) =>
        status is int answered &&
        (keyed || ProtocolTables.RetryRules.Transport.IdempotentMethods.Any(idempotent => string.Equals(idempotent, method, StringComparison.OrdinalIgnoreCase))) &&
        ProtocolTables.RetryRules.Transport.Statuses.Any(retried => retried.Value == answered);

    internal static bool RetryRefresh(int? status) => status is int answered
        ? ProtocolTables.RetryRules.Refresh.Statuses.Any(retried => retried.Value == answered) || answered >= ProtocolTables.RetryRules.Refresh.StatusFrom.Value
        : ProtocolTables.RetryRules.Refresh.NoResponse;

    /// <summary>Whether a follower's ask for its job's status that failed with <paramref name="code"/> is asked again
    /// (contract/JOBS.md § Following a job).</summary>
    internal static bool RetryFollow(RequestFailureCode code) => ProtocolTables.RetryRules.Follow.Codes.Contains(code);

    internal static long? RetryAfterMilliseconds(string? header)
    {
        var seconds = header.AsSpan().Trim();
        if (seconds.IsEmpty || seconds.ContainsAnyExceptInRange('0', '9')) return null;
        return long.TryParse(seconds, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out var value)
            && value <= long.MaxValue / 1000 ? value * 1000 : null;
    }
}
