using Xynolog;
using Xynolog.Errors;
using OpenTelemetry;
using OpenTelemetry.Trace;
using OpenTelemetry.Metrics;
using OpenTelemetry.Exporter;
using System.Text.Json;
using System.Text.Json.Serialization;
using Xynolog.Http;
using Xynolog.Identifiers;
using Xynolog.Services;
using Xynolog.Types;

// The driver exports only when the suite names an OTLP receiver. OpenTelemetry reads the endpoint, and
// OTEL_TRACES_SAMPLER, itself.
var exporting = Environment.GetEnvironmentVariable(ServiceEnvironmentVariable.OtelExporterOtlpEndpoint) is not null;
using var traces = exporting
    ? Sdk.CreateTracerProviderBuilder().AddSource("xynolog").AddOtlpExporter(options => options.Protocol = OtlpExportProtocol.HttpProtobuf).Build()
    : null;
using var metrics = exporting
    ? Sdk.CreateMeterProviderBuilder().AddMeter("xynolog").AddOtlpExporter(options => options.Protocol = OtlpExportProtocol.HttpProtobuf).Build()
    : null;
var driver = new WireDriver();
using var live = args.Contains("--live", StringComparer.Ordinal) ? new LiveDriver() : null;
using var worker = args.Contains("--worker", StringComparer.Ordinal) ? new WorkerDriver() : null;
WireDriver.Say(Lines.Ready);
var operations = new List<Task>();
while (await Console.In.ReadLineAsync() is string line)
{
    using var document = JsonDocument.Parse(line);
    var command = document.RootElement.Clone();
    operations.Add(worker?.RunAsync(command) ?? live?.RunAsync(command) ?? driver.RunAsync(command));
}
worker?.Dispose();
live?.Dispose();
driver.Dispose();
await Task.WhenAll(operations);

internal sealed class WireDriver : IDisposable
{
    private static readonly object Output = new();
    internal static readonly JsonSerializerOptions Json = new() { DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull };
    private readonly object gate = new();
    private readonly Dictionary<long, CancellationTokenSource> callers = [];
    private readonly Dictionary<string, Stack<IDisposable>> holds = [];
    // The files a held upload is given, each under the name the suite gives it.
    private readonly DirectoryInfo heldFiles = Directory.CreateTempSubdirectory("xynolog-wire-held-");
    private HttpTransport? transport;
    private ConnectionState? reportedState;

    internal static void Say(ConformanceDriverLine line) { lock (Output) { Console.WriteLine(JsonSerializer.Serialize(line)); } }
    private static string Text(JsonElement args, string name) => args.GetProperty(name).GetString() ?? throw new InvalidOperationException(name + " is null");
    private HttpTransport Current => transport ?? throw new InvalidOperationException("No transport is open");

    internal async Task RunAsync(JsonElement args)
    {
        var id = args.GetProperty("id").GetInt64();
        var op = Text(args, "op");
        using var cancellation = new CancellationTokenSource();
        lock (gate) { callers.Add(id, cancellation); }
        try
        {
            object? answer = null;
            switch (op)
            {
                case "open":
                    if (transport is not null) throw new InvalidOperationException("A transport is already open");
                    var timing = StatedTiming.Read<TransportTiming>(StatedTiming.Rows(args));
                    var renewals = args.TryGetProperty("renewals", out var tokens)
                        ? new Queue<string>(tokens.EnumerateArray().Select(value => value.GetString() ?? throw new InvalidOperationException("Null renewal"))) : null;
                    transport = new HttpTransport(Text(args, "baseUrl"), Text(args, "token"),
                        args.GetProperty("channels").EnumerateArray().Select(value => value.GetString() ?? throw new InvalidOperationException("Null channel")), timing,
                        renewals is null ? null : (_, _) => Task.FromResult(renewals.TryDequeue(out var token) ? token : null));
                    _ = ReportStatesAsync(transport);
                    _ = ReportErrorsAsync(transport);
                    break;
                case "close": Current.Dispose(); break;
                case "set-token": Current.SetToken(Text(args, "token")); break;
                case "sync": ReportState(Current.State); break;
                case "listen": _ = ReportFramesAsync(Current, Text(args, "channel")); break;
                case "subscribe-resource":
                    var resource = Text(args, "resource");
                    var held = Current.SubscribeToResource(ResourceId.Parse(resource));
                    if (!holds.TryGetValue(resource, out var stack)) { stack = new(); holds.Add(resource, stack); }
                    stack.Push(held);
                    break;
                case "release-resource":
                    var released = Text(args, "resource");
                    if (!holds.TryGetValue(released, out var heldStack) || heldStack.Count == 0) throw new InvalidOperationException("No hold on " + released);
                    heldStack.Pop().Dispose();
                    break;
                case "emit":
                    {
                        // Given `continuing`, the emit is made in a span `caller` of that trace, and given `child` as
                        // well, in caller's child `callee`.
                        var child = args.TryGetProperty("child", out var childGiven) && childGiven.GetBoolean();
                        var continuing = args.TryGetProperty("continuing", out _);
                        if (child && !continuing) throw new InvalidOperationException("child is a child of the span continuing opens");
                        using var caller = continuing ? DriverSpans.Continued(Text(args, "continuing"), "caller") : null;
                        using var callee = child ? DriverSpans.Activities.StartActivity("callee") : null;
                        var count = await Current.EmitAsync(Text(args, "channel"), args.GetProperty("payload"),
                            args.TryGetProperty("scope", out var scope) ? ResourceId.Parse(scope.GetString() ?? throw new InvalidOperationException("Null scope")) : null,
                            args.TryGetProperty("correlationId", out var correlation) ? correlation.GetString() : null, cancellation.Token);
                        answer = count is long subscribers ? new { subscribers } : (object)new { };
                        break;
                    }
                case "request":
                    var response = await Current.RequestAsync(Text(args, "operation"), args.GetProperty("payload"), args.GetProperty("timeoutMs").GetInt32(), cancellation.Token);
                    answer = response is JsonElement payload ? new { response = payload } : (object)new { };
                    break;
                case "health": answer = await Current.HealthCheckAsync(cancellation.Token); break;
                case "status": answer = await Current.GetStatusAsync(cancellation.Token); break;
                case "current-user": answer = await Current.GetCurrentUserAsync(cancellation.Token); break;
                case "protected-resource-metadata": answer = await Current.GetProtectedResourceMetadataAsync(cancellation.Token); break;
                case "media-url": answer = await Current.GetMediaUrlAsync(ResourceId.Parse(Text(args, "resource")), Text(args, "checksum"), cancellation.Token); break;
                case "graph": answer = await new HttpContentTransport(Current).GetResourceGraphAsync(ResourceId.Parse(Text(args, "resource")), cancellation.Token); break;
                case "annotations": answer = await new HttpContentTransport(Current).GetAnnotationsAsync(ResourceId.Parse(Text(args, "resource")), cancellation.Token); break;
                case "conversation": answer = await new HttpContentTransport(Current).GetConversationAsync(ConversationId.Parse(Text(args, "conversation")), cancellation.Token); break;
                case "conversation-run":
                    answer = await new HttpContentTransport(Current).GetConversationRunAsync(ConversationId.Parse(Text(args, "conversation")), RunId.Parse(Text(args, "run")), cancellation.Token);
                    break;
                case "put-message":
                    var messageId = await new HttpContentTransport(Current).PutMessageAsync(ConversationId.Parse(Text(args, "conversation")), TurnId.Parse(Text(args, "turn")), Message(args), cancellation: cancellation.Token);
                    answer = new { resourceId = messageId.Value };
                    break;
                case "put-given-text":
                    HoldTo(GivenTextArguments, args);
                    var givenId = await new HttpContentTransport(Current).PutGivenTextAsync(new PutGivenTextRequest
                    {
                        MadeAs = args.GetProperty("madeAs").Deserialize<GivenTextKind>(),
                        File = ByteSources.ByteSourceOf(args.GetProperty("bytes").GetBytesFromBase64()),
                    }, cancellation: cancellation.Token);
                    answer = new { resourceId = givenId.Value };
                    break;
                case "put":
                case "upload":
                case "upload-unsized":
                    var uploaded = args.GetProperty("bytes").GetBytesFromBase64();
                    // An unsized upload's bytes are a source opened afresh, from the first byte, each time the SDK asks.
                    var source = op == "upload-unsized" ? new ByteSource.Produced(() => new MemoryStream(uploaded, writable: false), null) : ByteSources.ByteSourceOf(uploaded);
                    var resourceId = await new HttpContentTransport(Current).PutBinaryAsync(Upload(args, source, UploadArguments), op == "put" ? null : new UploadReporter(id), cancellation.Token);
                    answer = new { resourceId = resourceId.Value };
                    break;
                case "upload-held":
                    // Written before the first await, so a resize the suite sends next finds the file there.
                    var heldFile = HeldFile(args);
                    File.WriteAllBytes(heldFile.FullName, args.GetProperty("bytes").GetBytesFromBase64());
                    var heldResourceId = await new HttpContentTransport(Current).PutBinaryAsync(Upload(args, new ByteSource.Held(heldFile), HeldUploadArguments), new UploadReporter(id), cancellation.Token);
                    answer = new { resourceId = heldResourceId.Value };
                    break;
                case "resize-held":
                    File.WriteAllBytes(HeldFile(args).FullName, args.GetProperty("bytes").GetBytesFromBase64());
                    break;
                case "put-representation":
                    HoldTo(AddedRepresentationArguments, args);
                    answer = await new HttpContentTransport(Current).PutRepresentationAsync(ResourceId.Parse(Text(args, "resource")), Representation(args), cancellation: cancellation.Token);
                    break;
                case "put-anchored-text":
                    HoldTo(AnchoredTextArguments, args);
                    answer = await new HttpContentTransport(Current).PutAnchoredTextAsync(ResourceId.Parse(Text(args, "resource")), new PutAnchoredTextRequest
                    {
                        File = ByteSources.ByteSourceOf(args.GetProperty("bytes").GetBytesFromBase64()),
                        ContentChecksum = Text(args, "contentChecksum"),
                        Replaces = TextIfStated(args, "replaces"),
                        JobId = TextIfStated(args, "jobId") is { } job ? JobId.Parse(job) : null,
                        Attempt = ReadIfStated<JobAttempt>(args, "attempt"),
                        Language = TextIfStated(args, "language"),
                        Instrument = ReadIfStated<Instrument[]>(args, "instrument"),
                    }, cancellation: cancellation.Token);
                    break;
                case "get-stream":
                    var read = await new HttpContentTransport(Current).GetBinaryStreamAsync(ResourceId.Parse(Text(args, "resource")), TextIfStated(args, "checksum"), cancellation.Token);
                    using (read.Stream)
                    using (var destination = new MemoryStream())
                    {
                        await read.Stream.CopyToAsync(destination, cancellation.Token);
                        answer = new { contentType = read.ContentType, bytes = Convert.ToBase64String(destination.ToArray()) };
                    }
                    break;
                case "get":
                    var content = new HttpContentTransport(Current);
                    var bytes = await content.GetBinaryAsync(ResourceId.Parse(Text(args, "resource")), TextIfStated(args, "checksum"), cancellation.Token);
                    answer = new { contentType = bytes.ContentType, bytes = Convert.ToBase64String(bytes.Data.Value) };
                    break;
                case "abandon":
                    lock (gate)
                    {
                        if (!callers.TryGetValue(args.GetProperty("request").GetInt64(), out var caller)) throw new InvalidOperationException("No such request");
                        caller.Cancel();
                    }
                    break;
                default:
                    Say(Lines.Unsupported(id));
                    return;
            }
            Say(Lines.Ok(id, JsonSerializer.SerializeToElement(answer, Json)));
        }
        catch (OperationCanceledException) when (cancellation.IsCancellationRequested) { Say(Lines.Abandoned(id)); }
        catch (XynologError error) { Say(Lines.Failed(id, error)); }
        catch (Exception error) { Say(Lines.Misuse(id, error)); }
        finally { lock (gate) { callers.Remove(id); } }
    }

    private async Task ReportStatesAsync(HttpTransport transport)
    {
        await foreach (var state in transport.States()) ReportState(state);
    }

    private void ReportState(ConnectionState value)
    {
        lock (gate)
        {
            if (reportedState == value) return;
            reportedState = value;
            Say(Lines.State(value));
        }
    }

    private static async Task ReportErrorsAsync(HttpTransport transport)
    {
        await foreach (var error in transport.Errors()) Say(Lines.ErrorStream(error));
    }

    private static async Task ReportFramesAsync(HttpTransport transport, string channel)
    {
        await foreach (var carried in transport.Frames(channel))
        {
            switch (carried)
            {
                case ReceivedBusFrame received:
                    Say(Lines.Frame(received));
                    break;
                // The suite's backend sends only frames BusFrame allows, and its lines have none for a refusal: a frame
                // the transport refused is its bug, which ends the driver.
                case RefusedBusFrame refused:
                    Console.Error.WriteLine("the transport refused a frame on " + channel + ": " +
                        JsonSerializer.SerializeToElement(refused.Refusal.Reason).GetString() + ", at its `" + refused.Refusal.Member + "`");
                    Environment.Exit(1);
                    break;
            }
        }
    }

    private static readonly string[] UploadArguments =
        ["id", "op", "bytes", "name", "format", "storageUri", "language", "entityTypes", "sourceResourceId", "sourceAnnotationId", "generationPrompt", "originatedFrom", "instrument", "jobId", "attempt", "isDraft", "representations"];
    private static readonly string[] HeldUploadArguments = [.. UploadArguments, "file"];
    private static readonly string[] MessageArguments = ["id", "op", "conversation", "turn", "bytes", "name", "format", "priorTurnId", "runId", "instrument"];
    private static readonly string[] GivenTextArguments = ["id", "op", "madeAs", "bytes"];
    private static readonly string[] RepresentationArguments = ["bytes", "format", "rel", "storageUri", "language", "instrument"];
    private static readonly string[] AddedRepresentationArguments = ["id", "op", "resource", .. RepresentationArguments];
    private static readonly string[] AnchoredTextArguments = ["id", "op", "resource", "contentChecksum", "replaces", "jobId", "attempt", "language", "instrument", "bytes"];

    // The file the suite names, in the driver's own directory: a name that is not a bare file name is the suite's bug.
    private FileInfo HeldFile(JsonElement args)
    {
        var name = Text(args, "file");
        if (name.Length == 0 || Path.GetFileName(name) != name) throw new InvalidOperationException("A held file's name is no bare file name: " + name);
        return new FileInfo(Path.Combine(heldFiles.FullName, name));
    }

    // An argument the driver protocol does not state is the suite's bug.
    private static void HoldTo(string[] stated, JsonElement args)
    {
        var unstated = args.EnumerateObject().Select(member => member.Name).Except(stated, StringComparer.Ordinal).ToArray();
        if (unstated.Length > 0) throw new InvalidOperationException("An upload states what no upload argument is: " + string.Join(", ", unstated));
    }

    private static string? TextIfStated(JsonElement args, string name) => args.TryGetProperty(name, out _) ? Text(args, name) : null;

    internal static T? ReadIfStated<T>(JsonElement args, string name) where T : class =>
        args.TryGetProperty(name, out var stated) ? stated.Deserialize<T>() ?? throw new InvalidOperationException(name + " is null") : null;

    // A file beside a resource's display.
    private static PutRepresentationRequest Representation(JsonElement args) =>
        new()
        {
            File = ByteSources.ByteSourceOf(args.GetProperty("bytes").GetBytesFromBase64()),
            Format = Text(args, "format"),
            Rel = args.GetProperty("rel").Deserialize<AddedRepresentationRole>(),
            StorageUri = Text(args, "storageUri"),
            Language = TextIfStated(args, "language"),
            Instrument = ReadIfStated<Instrument[]>(args, "instrument"),
        };

    // A further file of an upload, of the arguments the driver protocol states for one.
    private static PutRepresentationRequest FurtherFile(JsonElement args)
    {
        HoldTo(RepresentationArguments, args);
        return Representation(args);
    }

    // An upload of the arguments the driver protocol states for one.
    private static PutBinaryRequest Upload(JsonElement args, ByteSource file, string[] stated)
    {
        HoldTo(stated, args);
        return new PutBinaryRequest
        {
            Name = Text(args, "name"),
            File = file,
            Format = Text(args, "format"),
            StorageUri = Text(args, "storageUri"),
            Language = TextIfStated(args, "language"),
            Representations = args.TryGetProperty("representations", out var further) ? further.EnumerateArray().Select(FurtherFile).ToArray() : null,
            EntityTypes = ReadIfStated<string[]>(args, "entityTypes"),
            SourceResourceId = TextIfStated(args, "sourceResourceId") is { } resource ? ResourceId.Parse(resource) : null,
            SourceAnnotationId = TextIfStated(args, "sourceAnnotationId") is { } annotation ? AnnotationId.Parse(annotation) : null,
            GenerationPrompt = TextIfStated(args, "generationPrompt"),
            OriginatedFrom = ReadIfStated<ResourceOrigin>(args, "originatedFrom"),
            Instrument = ReadIfStated<Instrument[]>(args, "instrument"),
            JobId = TextIfStated(args, "jobId") is { } job ? JobId.Parse(job) : null,
            Attempt = ReadIfStated<JobAttempt>(args, "attempt"),
            IsDraft = args.TryGetProperty("isDraft", out var isDraft) ? isDraft.GetBoolean() : null,
        };
    }

    // A message of the arguments the driver protocol states for one.
    private static PutMessageRequest Message(JsonElement args)
    {
        HoldTo(MessageArguments, args);
        return new PutMessageRequest
        {
            Name = Text(args, "name"),
            File = ByteSources.ByteSourceOf(args.GetProperty("bytes").GetBytesFromBase64()),
            Format = Text(args, "format"),
            PriorTurnId = TextIfStated(args, "priorTurnId") is { } prior ? TurnId.Parse(prior) : null,
            RunId = TextIfStated(args, "runId") is { } run ? RunId.Parse(run) : null,
            Instrument = ReadIfStated<Instrument[]>(args, "instrument"),
        };
    }

    private sealed class UploadReporter(long id) : IProgress<UploadProgress>
    {
        // The driver protocol reports the bytes sent: the upload's start and its end are its answer's.
        public void Report(UploadProgress value)
        {
            if (value is UploadProgress.Progress(var sent))
                Say(Lines.Progress(id, sent.BytesUploaded, sent.TotalBytes));
        }
    }

    public void Dispose()
    {
        transport?.Dispose();
        heldFiles.Delete(recursive: true);
    }
}
