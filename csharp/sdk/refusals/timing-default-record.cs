// expect: SEM009
namespace Xynolog
{
public sealed record ClientTiming
{
public int BusRequestTimeoutMs { get; init; } = 30000;
}

public sealed record TransportTiming
{
public int HttpRequestTimeoutMs { get; init; } = 30000;
}

public static class Refusal
{
public static int Deadline(TransportTiming? given) => (given ?? new()).HttpRequestTimeoutMs;
public static int Wait() => new ClientTiming().BusRequestTimeoutMs;
}
}
