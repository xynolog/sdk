using System.Diagnostics;

/// <summary>The spans the drivers open of their own, through the source the SDK's tracer listens to.</summary>
internal static class DriverSpans
{
    internal static ActivitySource Activities { get; } = new("xynolog");

    /// <summary>
    /// A span of the driver's own, <paramref name="name"/>, current until it is disposed, whose parent is the trace
    /// context <paramref name="traceparent"/>, a W3C traceparent, states: where code serving something else runs.
    /// </summary>
    internal static Activity? Continued(string traceparent, string name) =>
        Activities.StartActivity(name, ActivityKind.Internal, ActivityContext.Parse(traceparent, null));
}
