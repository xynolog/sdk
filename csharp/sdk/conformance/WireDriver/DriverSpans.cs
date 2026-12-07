using System.Diagnostics;

/// <summary>The spans the drivers open of their own, through the source the SDK's tracer listens to.</summary>
internal static class DriverSpans
{
    internal static ActivitySource Activities { get; } = new("xynolog");

    /// <summary>
    /// A span of the driver's own, <paramref name="name"/>, current until it is disposed, whose parent is the trace
    /// context <paramref name="traceparent"/>, a W3C traceparent, states: where code serving something else runs.
    /// The context came from elsewhere, so it is remote: OpenTelemetry's always_off sampler begins a span, unrecorded,
    /// in a remote parent's trace, and none under a local parent.
    /// </summary>
    internal static Activity? Continued(string traceparent, string name) =>
        Activities.StartActivity(name, ActivityKind.Internal,
            ActivityContext.TryParse(traceparent, null, isRemote: true, out var parent)
                ? parent
                : throw new InvalidOperationException($"continuing {traceparent} is no W3C traceparent"));
}
