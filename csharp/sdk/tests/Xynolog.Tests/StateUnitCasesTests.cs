using System.Collections.Concurrent;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.Json.Serialization.Metadata;
using System.Threading.Channels;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.State;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    private static readonly JsonSerializerOptions StateJson = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        Converters = { new StatedError() },
        TypeInfoResolver = new DefaultJsonTypeInfoResolver { Modifiers = { StatedError.LeaveOutNone } },
    };

    public static IEnumerable<object[]> StateUnitCases() =>
        ProtocolData.ClientStateUnits(ProtocolTree.Root).Cases.Select(row => new object[] { row.Unit, row.Case });

    [Theory]
    [MemberData(nameof(StateUnitCases))]
    public async Task RunsTheSharedStateUnitCase(string unit, string name)
    {
        var table = ProtocolData.ClientStateUnits(ProtocolTree.Root);
        var row = table.Cases.Single(row => row.Unit == unit && row.Case == name);
        await CaseContext.PlayAsync(async context =>
        {
            using (var player = new StateCasePlayer(row, table.Fixtures, context)) await player.RunAsync();
            await context.DrainAsync();
        });
    }

    [Fact]
    public async Task EqualSessionNoticesAreEachObservedAndNullReplays()
    {
        using var signals = new SessionSignals();
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await using var reader = signals.PermissionDenied.GetAsyncEnumerator(deadline.Token);
        Assert.True(await reader.MoveNextAsync());
        Assert.Null(reader.Current);
        signals.NotifyPermissionDenied(null);
        signals.NotifyPermissionDenied(null);
        for (var occurrence = 0; occurrence < 2; occurrence++)
        {
            Assert.True(await reader.MoveNextAsync());
            Assert.Equal(new PermissionDenied { Detail = null }, reader.Current);
        }
        signals.Dispose();
        Assert.False(await reader.MoveNextAsync());
    }

    private sealed class StateCasePlayer : IDisposable
    {
        private readonly ClientStateUnitsCasesItem row;
        private readonly ClientStateUnitsFixtures fixtures;
        private readonly StateCaseClock clock = new(DateTimeOffset.UnixEpoch);
        private readonly Handler gateway = new();
        private readonly HttpClient http;
        private readonly XynologClient client;
        private readonly ConcurrentQueue<JsonElement> requests = new();
        private readonly ConcurrentQueue<JsonElement> unanswered = new();
        private readonly ConcurrentDictionary<string, ConcurrentQueue<JsonElement>> replies = new(StringComparer.Ordinal);
        private readonly ConcurrentQueue<(string Query, Channel<IReadOnlyList<string>?> Answers)> searches = new();
        private readonly Dictionary<string, IStateUnit> units = new(StringComparer.Ordinal);
        private readonly EventBus.Subscription listening;
        private readonly CancellationTokenSource lifetime = new();
        private readonly CaseContext context;
        private readonly ClientStateUnitsAnswers answers;
        private readonly TimeSpan delay;

        internal StateCasePlayer(ClientStateUnitsCasesItem row, ClientStateUnitsFixtures fixtures, CaseContext context)
        {
            this.context = context;
            this.row = row;
            this.fixtures = fixtures;
            answers = row.Transport.Answers;
            delay = row.Transport.DelayMs is { } wait ? TimeSpan.FromMilliseconds(wait) : TimeSpan.Zero;
            if (row.Transport.Replies is { } queued)
                foreach (var (operation, responses) in queued)
                    foreach (var response in responses) QueueReply(operation, Resolve(response));
            gateway.Answer = request =>
            {
                requests.Enqueue(request);
                unanswered.Enqueue(request);
            };
            http = new HttpClient(gateway);
            // A stream that drops is opened again at once, so reopening spends none of the case's time.
            client = new XynologClient("http://unit.test", new ClientTiming(), new TransportTiming { ReconnectMs = 0 }, "token", http, timeProvider: clock);
            listening = client.Bus.Listen(row.Listen is { } channels ? [.. channels] : []);
        }

        internal async Task RunAsync()
        {
            await OpenAsync(client.Transport);
            foreach (var (name, options) in row.Made)
                units.Add(name, Make(row.Unit, options));
            var index = 0;
            foreach (var step in row.Steps)
            {
                try { await StepAsync(step); }
                catch (Exception error) { throw new InvalidOperationException($"Step {index} {step}", error); }
                index++;
            }
            await SettleAsync();
        }

        private IStateUnit Make(string name, ClientStateUnitsMadeValue options) => name switch
        {
            "match" => new MatchStateUnit(client),
            "beckon" => new BeckonStateUnit(client, ResourceId.Parse(options.ResourceId ?? throw new InvalidOperationException("Missing resourceId"))),
            "hoverDwell" => new HoverDwell(client.Beckon.Hover, Duration(options.DelayMs ?? throw new InvalidOperationException("Missing delayMs")), clock),
            "search" => new SearchPipeline<string>(Search, options.DebounceMs is { } debounce ? TimeSpan.FromMilliseconds(debounce) : null,
                options.InitialQuery ?? "", clock),
            "gather" => new GatherStateUnit(client, ResourceId.Parse(options.ResourceId ?? throw new InvalidOperationException("Missing resourceId"))),
            "yield" => new YieldStateUnit(client, options.Locale ?? throw new InvalidOperationException("Missing locale")),
            "mark" => new MarkStateUnit(client, ResourceId.Parse(options.ResourceId ?? throw new InvalidOperationException("Missing resourceId"))),
            "sessionSignals" => new SessionSignals(),
            "jobs" => new JobsStateUnit(client, options.ResourceId is { } resource ? ResourceId.Parse(resource) : null),
            _ => throw new InvalidOperationException("Unknown unit " + name),
        };

        private IAsyncEnumerable<IReadOnlyList<string>?> Search(string query, CancellationToken cancellation)
        {
            var channel = Channel.CreateUnbounded<IReadOnlyList<string>?>();
            searches.Enqueue((query, channel));
            return AnswersAsync(channel.Reader, cancellation);
        }

        /// <summary>A search's answers, read by awaits that resume on the case, where ChannelReader.ReadAllAsync's do not.</summary>
        private static async IAsyncEnumerable<IReadOnlyList<string>?> AnswersAsync(ChannelReader<IReadOnlyList<string>?> reader,
            [System.Runtime.CompilerServices.EnumeratorCancellation] CancellationToken cancellation)
        {
            while (await reader.WaitToReadAsync(cancellation))
                while (reader.TryRead(out var answer)) yield return answer;
        }

        private void QueueReply(string operation, JsonElement response) =>
            replies.GetOrAdd(operation, _ => new ConcurrentQueue<JsonElement>()).Enqueue(response);

        private async Task AnswerAsync(JsonElement request)
        {
            if (delay != TimeSpan.Zero) await Task.Delay(delay, clock, lifetime.Token);
            var name = Member(request, "channel");
            var operation = BusRegistry.Operation(name);
            if (replies.TryGetValue(name, out var queued) && queued.TryDequeue(out var response))
            {
                if (response.ValueKind != JsonValueKind.Null) Reply(gateway, request, operation.Result, new { response });
                return;
            }
            if (answers == ClientStateUnitsAnswers.Never) return;
            if (answers == ClientStateUnitsAnswers.Jobs && name == BusOperations.JobCreate.Request.Name)
            {
                Reply(gateway, request, operation.Result, new { response = new { jobId = "job-1" } });
                return;
            }
            if (answers == ClientStateUnitsAnswers.Jobs && name == BusOperations.JobStatusRequested.Request.Name)
            {
                Reply(gateway, request, operation.Result, new JobStatusResult { Response = new Job.JobRunning(RunningMarkJob()) });
                return;
            }
            Reply(gateway, request, operation.Failure, new { message = "Unscripted " + name });
        }

        private async Task StepAsync(ClientStateUnitsStepsItem step)
        {
            switch (step)
            {
                case ClientStateUnitsStepsItem.String:
                    await SettleAsync();
                    break;
                case ClientStateUnitsStepsItem.Say(var say):
                    client.Bus.Receive(new ReceivedBusFrame(new BusFrame { Channel = say.Say, Payload = Resolve(say.Payload), CorrelationId = say.CorrelationId }, default));
                    break;
                case ClientStateUnitsStepsItem.Deliver(var deliver):
                    var frame = new BusFrame { Channel = deliver.Deliver, Payload = Resolve(deliver.Payload), CorrelationId = deliver.CorrelationId };
                    gateway.Stream.Push("event: bus-event\ndata: " + JsonSerializer.Serialize(frame) + "\n\n");
                    break;
                case ClientStateUnitsStepsItem.Answer(var answer):
                    var nth = checked((int)answer.Nth);
                    var asked = await SentAsync(answer.Answer);
                    Assert.True(asked.Length > nth, $"Request {nth} on {answer.Answer} was not sent");
                    Reply(gateway, asked[nth], answer.Reply, Resolve(answer.Payload));
                    break;
                case ClientStateUnitsStepsItem.QueueReply(var queued): QueueReply(queued.QueueReply, Resolve(queued.Response)); break;
                case ClientStateUnitsStepsItem.Invoke(var invoke):
                    Invoke(units[invoke.Of], invoke.Invoke, invoke.Args.ToDictionary(arg => arg.Key, arg => Resolve(arg.Value)));
                    break;
                case ClientStateUnitsStepsItem.Pass(var pass):
                    await SettleAsync();
                    var target = clock.GetTimestamp() + Duration(pass.Pass).Ticks;
                    while (clock.FireNext(target)) await SettleAsync();
                    await SettleAsync();
                    break;
                case ClientStateUnitsStepsItem.Reopen:
                    var dropped = gateway.Stream;
                    dropped.Finish();
                    await context.DrainAsync();
                    Assert.NotSame(dropped, gateway.Stream);
                    Assert.Equal(ConnectionState.Open, client.Transport.State);
                    break;
                case ClientStateUnitsStepsItem.Dispose(var disposed): units[disposed.Dispose].Dispose(); break;
                case ClientStateUnitsStepsItem.AnswerSearch(var answered):
                    Assert.True(searches.ToArray()[checked((int)answered.AnswerSearch)].Answers.Writer.TryWrite(answered.Results));
                    break;
                case ClientStateUnitsStepsItem.Searched(var searched): Assert.Equal(searched.Searched, searches.Select(search => search.Query)); break;
                case ClientStateUnitsStepsItem.Expect(var expect):
                    foreach (var (subject, members) in expect.Expect)
                        foreach (var (member, value) in members)
                            CheckValue(Resolve(value), ValueOf(Watch(units[subject], member)), $"{subject}.{member}");
                    break;
                case ClientStateUnitsStepsItem.SentCount(var counted):
                    Assert.Equal(counted.Count, (await SentAsync(counted.Sent)).Length);
                    break;
                case ClientStateUnitsStepsItem.SentPayloads(var sent):
                    CheckValue(JsonSerializer.SerializeToElement(sent.Payloads.Select(Resolve)), (await SentAsync(sent.Sent)).Select(request => request.GetProperty("payload")).ToArray(), "sent payloads");
                    break;
                case ClientStateUnitsStepsItem.NothingSent: Assert.Empty(requests); break;
                case ClientStateUnitsStepsItem.Heard(var heard):
                    await SettleAsync();
                    var seen = new List<BusFrame>();
                    while (listening.Reader.TryRead(out var received)) seen.Add(Assert.IsType<ReceivedBusFrame>(received).Frame);
                    Assert.True(seen.Count == heard.Heard.Count, "Heard " + JsonSerializer.Serialize(seen));
                    foreach (var (expected, actual) in heard.Heard.Zip(seen))
                    {
                        Assert.Equal(expected.Channel, actual.Channel);
                        CheckValue(Resolve(expected.Payload), actual.Payload, "heard payload");
                        var expectedId = expected.CorrelationId switch
                        {
                            null => null,
                            ClientStateUnitsCorrelationId.String(var id) => id,
                            ClientStateUnitsCorrelationId.Object(var request) => Member(Request(request.Sent, checked((int)request.Nth)), "correlationId"),
                        };
                        Assert.Equal(expectedId, actual.CorrelationId);
                    }
                    break;
                case ClientStateUnitsStepsItem.Ended(var ended):
                    foreach (var (subject, members) in ended.Ended)
                        foreach (var member in members)
                            await EndedAsync(Watch(units[subject], member));
                    break;
                case ClientStateUnitsStepsItem.BusDestroyed(var destroyed):
                    using (var probe = client.Bus.Listen([])) Assert.Equal(destroyed.BusDestroyed, probe.Reader.Completion.IsCompleted);
                    break;
            }
        }

        /// <summary>
        /// Lets what is ready run, and what that makes ready, until nothing more is: the case's queue is empty and every
        /// request that reached the gateway has had its answer. The case's work runs nowhere else, so none is left; that
        /// none ran elsewhere is checked here.
        /// </summary>
        private async Task SettleAsync()
        {
            // Only settled steps release gateway answers. An immediate expect can inspect the
            // state set by an invocation before its wire response is available.
            do
            {
                while (unanswered.TryDequeue(out var request)) _ = AnswerAsync(request);
                await context.DrainAsync();
            }
            while (!unanswered.IsEmpty);
            context.ThrowIfEscaped();
        }

        private async Task<JsonElement[]> SentAsync(string operation)
        {
            await SettleAsync();
            return requests.Where(request => Member(request, "channel") == operation).ToArray();
        }

        private JsonElement Request(string name, int nth) =>
            requests.Where(request => Member(request, "channel") == name).ElementAt(nth);

        /// <summary>Reads <paramref name="watch"/> to its end, which must come once what the case has made ready has run.</summary>
        private async Task EndedAsync(object watch)
        {
            var type = watch.GetType().GetGenericArguments().Single();
            var method = typeof(StateCasePlayer).GetMethod(nameof(ReadToEndAsync), System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Static)
                ?? throw new InvalidOperationException("Missing reader probe.");
            var reading = Assert.IsAssignableFrom<Task>(method.MakeGenericMethod(type).Invoke(null, [watch]));
            await context.DrainAsync();
            Assert.True(reading.IsCompleted, "The watch had not ended");
            await reading;
        }

        private static async Task ReadToEndAsync<T>(StateValue<T> watch)
        {
            await foreach (var _ in watch) { }
        }

        private static object Watch(IStateUnit unit, string member) =>
            unit.GetType().GetProperty(char.ToUpperInvariant(member[0]) + member[1..])?.GetValue(unit)
            ?? throw new InvalidOperationException("Unknown observable " + member);

        private static object? ValueOf(object watch) =>
            (watch.GetType().GetProperty("Value") ?? throw new InvalidOperationException("No current value.")).GetValue(watch);

        private static void Invoke(IStateUnit unit, string method, IReadOnlyDictionary<string, JsonElement> args)
        {
            switch (unit, method)
            {
                case (BeckonStateUnit one, "focus"): one.Focus(Read<AnnotationId>(args, "annotationId")); break;
                case (HoverDwell one, "enter"): one.Enter(Read<AnnotationId>(args, "annotationId")); break;
                case (HoverDwell one, "leave"): one.Leave(); break;
                case (SearchPipeline<string> one, "setQuery"): one.SetQuery(TextValue(args["value"])); break;
                case (GatherStateUnit one, "gatherAnnotation"):
                    one.GatherAnnotation(Read<AnnotationId>(args, "annotationId"),
                    args.ContainsKey("options") ? Read<GatherAnnotationOptions>(args, "options") : null); break;
                case (GatherStateUnit one, "gatherResource"): one.GatherResource(Read<ResourceId>(args, "resourceId")); break;
                case (YieldStateUnit one, "generate"):
                    one.Generate(Read<GenerationJobParams>(args, "params"),
                    args.ContainsKey("stallDeadlineMs") ? (int)Duration(Read<ClientStateUnitsPass>(args, "stallDeadlineMs")).TotalMilliseconds : null); break;
                case (YieldStateUnit one, "dismissProgress"): one.DismissProgress(); break;
                case (MarkStateUnit one, "requestDelegate"): one.RequestDelegate(Read<MarkJobParams>(args, "params")); break;
                case (MarkStateUnit one, "cancelPending"): one.CancelPending(); break;
                case (MarkStateUnit one, "dismissProgress"): one.DismissProgress(); break;
                case (SessionSignals one, "notifySessionEnded"): one.NotifySessionEnded(Read<SessionEndReason>(args, "reason")); break;
                case (SessionSignals one, "notifyPermissionDenied"): one.NotifyPermissionDenied(args["detail"].GetString()); break;
                case (SessionSignals one, "notifyKbIdentityConflict"): one.NotifyKbIdentityConflict(Read<KbIdentityConflict>(args, "conflict")); break;
                case (SessionSignals one, "acknowledgeSessionEnded"): one.AcknowledgeSessionEnded(); break;
                case (SessionSignals one, "acknowledgePermissionDenied"): one.AcknowledgePermissionDenied(); break;
                case (SessionSignals one, "acknowledgeKbIdentityConflict"): one.AcknowledgeKbIdentityConflict(); break;
                default: throw new InvalidOperationException("Unknown invocation " + method);
            }
        }

        private JsonElement Resolve(JsonElement value)
        {
            if (value.ValueKind == JsonValueKind.Array) return JsonSerializer.SerializeToElement(value.EnumerateArray().Select(Resolve));
            if (value.ValueKind != JsonValueKind.Object) return value;
            if (value.TryGetProperty("$fixture", out var fixture)) return Resolve(Fixture(TextValue(fixture)));
            return JsonSerializer.SerializeToElement(value.EnumerateObject().ToDictionary(field => field.Name, field => Resolve(field.Value)));
        }

        /// <summary>The fixture the table names <paramref name="name"/>.</summary>
        private JsonElement Fixture(string name) => name switch
        {
            "context" => fixtures.Context,
            "generation" => fixtures.Generation,
            _ => throw new InvalidOperationException("No fixture " + name),
        };

        private static TimeSpan Duration(ClientStateUnitsPass duration) => duration switch
        {
            ClientStateUnitsPass.Integer(var ms) => TimeSpan.FromMilliseconds(ms),
            ClientStateUnitsPass.Object(var timed) => TimeSpan.FromMilliseconds(
                Math.Round(ProtocolTiming.Of(timed.Timing).GetDouble() * (timed.Times ?? 1), MidpointRounding.AwayFromZero) + (timed.PlusMs ?? 0)),
        };

        private static void CheckValue(JsonElement expected, object? value, string label)
        {
            var actual = JsonSerializer.SerializeToElement(value, StateJson);
            Assert.True(Matches(expected, actual), $"{label} holds {actual}, expected {expected}");
        }

        private static bool Matches(JsonElement expected, JsonElement actual)
        {
            if (StatedError.In(actual) is { } error) return Subset(expected, error);
            if (expected.ValueKind == JsonValueKind.Object && expected.TryGetProperty("$has", out var subset))
                return Subset(subset, actual);
            if (expected.ValueKind == JsonValueKind.Object)
                return actual.ValueKind == JsonValueKind.Object && expected.EnumerateObject().Count() == actual.EnumerateObject().Count() && Subset(expected, actual);
            if (expected.ValueKind == JsonValueKind.Array)
                return actual.ValueKind == JsonValueKind.Array && expected.GetArrayLength() == actual.GetArrayLength() &&
                    expected.EnumerateArray().Zip(actual.EnumerateArray()).All(pair => Matches(pair.First, pair.Second));
            return JsonElement.DeepEquals(expected, actual);
        }

        private static bool Subset(JsonElement expected, JsonElement actual) =>
            expected.ValueKind == JsonValueKind.Object && actual.ValueKind == JsonValueKind.Object &&
            expected.EnumerateObject().All(field => actual.TryGetProperty(field.Name, out var value) && Matches(field.Value, value));

        private static T Read<T>(IReadOnlyDictionary<string, JsonElement> args, string name) => args[name].Deserialize<T>(StateJson)
            ?? throw new InvalidOperationException("Missing " + name);

        private static string TextValue(JsonElement value) => value.GetString() ?? throw new InvalidOperationException("Missing string value.");

        private static string Member(JsonElement value, string name) => TextValue(value.GetProperty(name));

        public void Dispose()
        {
            foreach (var unit in units.Values) unit.Dispose();
            listening.Dispose();
            client.Dispose();
            http.Dispose();
            lifetime.Cancel();
            lifetime.Dispose();
        }
    }

    /// <summary>How a state's error is written to be compared, wherever it sits: marked as one, since a case states only
    /// some of its members.</summary>
    private sealed class StatedError : JsonConverter<Exception>
    {
        private const string Marker = "$error";

        /// <summary>The error <paramref name="written"/> is, or null when it is another value.</summary>
        internal static JsonElement? In(JsonElement written) =>
            written.ValueKind == JsonValueKind.Object && written.TryGetProperty(Marker, out var error) ? error : null;

        /// <summary>Leaves out a member that holds no error, as the cases leave it out.</summary>
        internal static void LeaveOutNone(JsonTypeInfo type)
        {
            foreach (var member in type.Properties)
                if (member.PropertyType.IsAssignableTo(typeof(Exception))) member.ShouldSerialize = (_, error) => error is not null;
        }

        public override bool CanConvert(Type typeToConvert) => typeToConvert.IsAssignableTo(typeof(Exception));

        public override Exception Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options) =>
            throw new NotSupportedException("A case states an error; it never makes one.");

        public override void Write(Utf8JsonWriter writer, Exception value, JsonSerializerOptions options)
        {
            var error = Assert.IsAssignableFrom<XynologError>(value);
            writer.WriteStartObject();
            writer.WriteStartObject(Marker);
            writer.WriteString("code", Coded.Of(error));
            writer.WriteString("message", error.Message);
            writer.WriteEndObject();
            writer.WriteEndObject();
        }
    }
}
