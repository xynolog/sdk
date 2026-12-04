using System.Collections.Concurrent;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Authorization;
using Xynolog.Discovery;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Registry;
using Xynolog.SignIn;
using Xynolog.Storage;
using Xynolog.State;
using Xynolog.Testing;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

public sealed partial class TransportTests
{
    [Fact]
    public void RegistryStorageKeysAndSessionShapeFollowTheirTable()
    {
        using var table = ReadSpec("session/stored.json");
        var key = RegistryStorage.SessionKey("kb-1");
        Assert.Equal(Text(table.RootElement.GetProperty("sessionKeyPrefix"), "prefix") + "kb-1", key);
        Assert.Equal("kb-1", RegistryStorage.KbOfSessionKey(key));
        Assert.Null(RegistryStorage.KbOfSessionKey("unrelated"));
        var lastEventIdPrefix = table.RootElement.GetProperty("lastEventIdKeyPrefix");
        var lastEventIdExample = lastEventIdPrefix.GetProperty("example");
        var lastEventIdKey = RegistryStorage.LastEventIdKey(Text(lastEventIdExample, "kbId"), PersonKeyOf(lastEventIdExample));
        Assert.Equal(Text(lastEventIdExample, "key"), lastEventIdKey);
        Assert.StartsWith(Text(lastEventIdPrefix, "prefix"), lastEventIdKey, StringComparison.Ordinal);
        var cachePrefix = table.RootElement.GetProperty("cacheKeyPrefix");
        var cacheExample = cachePrefix.GetProperty("example");
        var cacheKey = RegistryStorage.CacheKey(Text(cacheExample, "kbId"), PersonKeyOf(cacheExample), Text(cacheExample, "query"));
        Assert.Equal(Text(cacheExample, "key"), cacheKey);
        Assert.StartsWith(Text(cachePrefix, "prefix"), cacheKey, StringComparison.Ordinal);
        // The one kept list: the queries client/refresh.json marks persisted.
        using var refresh = ReadSpec("client/refresh.json");
        var persisted = refresh.RootElement.GetProperty("queries").EnumerateArray()
            .Where(row => row.TryGetProperty("persisted", out var marked) && marked.GetBoolean()).Select(row => Text(row, "name")).ToArray();
        Assert.Equal(persisted, LiveQueries.PersistedQueries);
        var document = table.RootElement.GetProperty("cacheDocument");
        Assert.Equal(new[] { "version", "entries" }, document.GetProperty("required").EnumerateArray().Select(member => Assert.IsType<string>(member.GetString())));
        var store = new MemoryStorage();
        var session = RegistryTokens() with { RevocationEndpoint = "https://issuer.test/revoke", PersonKey = PersonKeyOf(cacheExample) };
        RegistryStorage.StoreSession(store, "kb-1", session);
        Assert.Equal(session, RegistryStorage.StoredSession(store, "kb-1"));
        using var referred = ReadReferred(table.RootElement.GetProperty("storedSession"));
        var schema = referred.RootElement;
        var text = Assert.IsType<string>(store.Get(key));
        using var stored = JsonDocument.Parse(text);
        Assert.Equal(schema.GetProperty("properties").EnumerateObject().Select(member => member.Name).Order(),
            stored.RootElement.EnumerateObject().Select(member => member.Name).Order());
        foreach (var required in schema.GetProperty("required").EnumerateArray())
        {
            var incomplete = Assert.IsType<JsonObject>(JsonNode.Parse(text));
            incomplete.Remove(Assert.IsType<string>(required.GetString()));
            store.Set(key, incomplete.ToJsonString());
            Assert.Null(RegistryStorage.StoredSession(store, "kb-1"));
        }

        static string PersonKeyOf(JsonElement example) => RegistryStorage.PersonKey(UserId.Parse(Text(example, "did")));
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task ASignInRecordsItsPersonOnlyWhileItHoldsTheTokenAndNamesNoOneElse(bool registry)
    {
        ISignInKept kept = registry ? RegistryStorage.KeptIn(new MemoryStorage(), "kb-1") : new MemorySignIn();
        var signIn = RegistryTokens();
        Assert.False(await kept.RecordPersonKeyAsync(signIn.Access.Value, "jo"));
        Assert.Null(await kept.HeldAsync());
        await kept.KeepAsync(signIn);
        Assert.False(await kept.RecordPersonKeyAsync("another access", "jo"));
        Assert.Equal(signIn, await kept.HeldAsync());
        Assert.True(await kept.RecordPersonKeyAsync(signIn.Access.Value, "jo"));
        var named = signIn with { PersonKey = "jo" };
        Assert.Equal(named, await kept.HeldAsync());
        Assert.True(await kept.RecordPersonKeyAsync(signIn.Access.Value, "jo"));
        Assert.False(await kept.RecordPersonKeyAsync(signIn.Access.Value, "ann"));
        Assert.Equal(named, await kept.HeldAsync());
        Assert.Equal("renewed", await kept.RenewedAsync(named, "renewed", "renewed refresh"));
        Assert.Equal(named with { Access = new AccessToken("renewed"), Refresh = "renewed refresh" }, await kept.HeldAsync());
    }

    [Fact]
    public async Task WhatASignInBegunWasNotToldIsNotKept()
    {
        using var server = new Handler();
        using var http = new HttpClient(server);
        server.Other = (request, _) => Task.FromResult(request.RequestUri?.AbsolutePath switch
        {
            "/.well-known/oauth-protected-resource" => new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = JsonContent.Create(new ProtectedResourceMetadata
                {
                    Resource = "https://kb.test",
                    AuthorizationServers = ["https://issuer.test"],
                    BearerMethodsSupported = [ProtectedResourceMetadataBearerMethodsSupportedItem.Header],
                }),
            },
            "/.well-known/openid-configuration" => new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = JsonContent.Create(new { issuer = "https://issuer.test", authorization_endpoint = "https://issuer.test/authorize", token_endpoint = "https://issuer.test/token" }),
            },
            _ => throw new InvalidOperationException("Unexpected issuer request."),
        });
        var endpoint = Assert.IsType<KbEndpoint.HttpEndpoint>(RegistryKb("prior", "prior.test").Endpoint).Value;
        async Task<JsonElement> Kept(BeginAuthorizationOptions options)
        {
            var store = new MemoryStorage();
            await RedirectSignIn.BeginAuthorizationAsync(options, store, new TransportTiming(), http);
            return JsonSerializer.Deserialize<JsonElement>(Assert.IsType<string>(store.Get(RedirectSignIn.PendingAuthorizationKey)));
        }
        static bool HoldsNull(JsonElement value) =>
            value.EnumerateObject().Any(member => member.Value.ValueKind == JsonValueKind.Null);

        var bare = await Kept(new BeginAuthorizationOptions { Target = endpoint, RedirectUri = "https://app.test/callback" });
        Assert.False(HoldsNull(bare));
        Assert.False(HoldsNull(bare.GetProperty("issuer")));
    }

    [Fact]
    public void OnePlaceFollowsItsTable()
    {
        using var table = ReadSpec("session/registry-cases.json");
        var cases = table.RootElement.GetProperty("cases").EnumerateArray().ToArray();
        Assert.NotEmpty(cases);
        foreach (var row in cases)
        {
            var one = Required<KbEndpoint>(row.GetProperty("one"));
            var other = Required<KbEndpoint>(row.GetProperty("other"));
            var same = row.GetProperty("samePlace").GetBoolean();
            Assert.True(XynologBrowser.SamePlace(one, other) == same, Text(row, "why"));
            Assert.True(XynologBrowser.SamePlace(other, one) == same, Text(row, "why") + ", the other way round");
        }
    }

    [Fact]
    public void OpenResourcesAreShownInTheOrderOfTheirTable()
    {
        using var table = ReadSpec("session/registry-cases.json");
        var cases = table.RootElement.GetProperty("openResourceOrder").EnumerateArray().ToArray();
        Assert.NotEmpty(cases);
        foreach (var row in cases)
        {
            var open = Assert.IsType<OpenResource[]>(RegistryStorage.Read<OpenResource[]>(row.GetProperty("open").GetRawText()));
            var shown = row.GetProperty("shown").EnumerateArray().Select(id => Assert.IsType<string>(id.GetString())).ToArray();
            var sorted = OpenResources.SortOpenResources(open).Select(tab => tab.Id.Value).ToArray();
            Assert.True(shown.SequenceEqual(sorted), Text(row, "why") + ": shown " + string.Join(", ", sorted));
        }
    }

    /// <summary>A registry holding the row's entries, with its active one active, asked to activate the row's id: it
    /// refuses an id it holds no entry of, by name, and so does a sign-in to it, and nothing it holds or keeps
    /// changes.</summary>
    [Fact]
    public async Task AnActivationIsAsItsTableStates()
    {
        using var table = ReadSpec("session/registry-cases.json");
        var rows = table.RootElement.GetProperty("activations").EnumerateArray().ToArray();
        Assert.NotEmpty(rows);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        foreach (var row in rows)
        {
            var why = Text(row, "why");
            var store = new MemoryStorage();
            var registered = row.GetProperty("registered").EnumerateArray().Select(id => Assert.IsType<string>(id.GetString())).ToArray();
            RegistryStorage.SaveKnowledgeBases(store, registered.Select(id => RegistryKb(id, id + ".test")).ToArray());
            var factory = new RegistryFactory((options, _) => Task.FromResult(OpenRegistrySession(options.Kb)));
            await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
            await browser.SetActiveKbAsync(row.GetProperty("active").GetString(), deadline.Token);
            var activates = Text(row, "activates");
            if (row.GetProperty("refused").GetBoolean())
            {
                var refused = await Assert.ThrowsAsync<UnknownKbError>(() => browser.SetActiveKbAsync(activates, deadline.Token));
                Assert.True(refused.KbId == activates, why + ": the refusal names " + refused.KbId);
                var signedIn = await Assert.ThrowsAsync<UnknownKbError>(() => browser.SignInAsync(activates, RegistryTokens(), deadline.Token));
                Assert.True(signedIn.KbId == activates, why + ": the sign-in's refusal names " + signedIn.KbId);
                Assert.True(RegistryStorage.StoredSession(store, activates) is null, why + ": the refused sign-in was kept");
            }
            else await browser.SetActiveKbAsync(activates, deadline.Token);
            var after = row.GetProperty("activeAfter").GetString();
            Assert.True(browser.State.ActiveKbId == after, why + ": " + browser.State.ActiveKbId + " is active after");
            Assert.True(store.Get(RegistryStorage.ActiveKey) == after, why + ": " + store.Get(RegistryStorage.ActiveKey) + " is kept active");
            Assert.True(registered.SequenceEqual(browser.State.Kbs.Select(kb => kb.Id)), why + ": the entries changed");
        }
    }

    /// <summary>A registry made over storage holding the row's entries, sign-ins and active id, asked to sign out of or
    /// remove the row's id: it forgets an id it holds an entry of or a sign-in is stored for, revoking each sign-in it
    /// forgets, and refuses any other by name, changing nothing.</summary>
    [Fact]
    public async Task ForgettingIsAsItsTableStates()
    {
        using var table = ReadSpec("session/registry-cases.json");
        var rows = table.RootElement.GetProperty("forgets").EnumerateArray().ToArray();
        Assert.NotEmpty(rows);
        foreach (var row in rows)
        {
            var why = Text(row, "why");
            var by = Text(row, "by");
            var forgets = Text(row, "forgets");
            var registered = Ids(row.GetProperty("registered")).ToArray();
            var stored = Ids(row.GetProperty("stored")).ToArray();
            var store = new MemoryStorage();
            RegistryStorage.SaveKnowledgeBases(store, registered.Select(id => RegistryKb(id, id + ".test")).ToArray());
            foreach (var id in stored) RegistryStorage.StoreSession(store, id, RegistryTokens() with { Refresh = id });
            if (row.GetProperty("active").GetString() is { } active) store.Set(RegistryStorage.ActiveKey, active);
            var revoked = new ConcurrentQueue<string>();
            var factory = new RevokingFactory((options, _) => Task.FromResult(OpenRegistrySession(options.Kb)), stored => revoked.Enqueue(stored.Refresh));
            await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
            using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
            Func<Task> forget = by switch
            {
                "signOut" => () => browser.SignOutAsync(forgets, deadline.Token),
                "removal" => () => browser.RemoveKbAsync(forgets, deadline.Token),
                _ => throw new InvalidOperationException(why + ": no way to forget by " + by),
            };
            var refused = row.GetProperty("refused").GetBoolean();
            if (refused)
            {
                var refusal = await Assert.ThrowsAsync<UnknownKbError>(forget);
                Assert.True(refusal.KbId == forgets, why + ": the refusal names " + refusal.KbId);
            }
            else await forget();
            var registeredAfter = Ids(row.GetProperty("registeredAfter")).ToArray();
            Assert.True(registeredAfter.SequenceEqual(browser.State.Kbs.Select(kb => kb.Id)), why + ": the registry holds " + string.Join(", ", browser.State.Kbs.Select(kb => kb.Id)));
            Assert.True(registeredAfter.SequenceEqual(RegistryStorage.LoadKnowledgeBases(store).Select(kb => kb.Id)), why + ": the entries kept changed");
            var storedAfter = registered.Concat(stored).Append(forgets).Distinct()
                .Where(id => store.Get(RegistryStorage.SessionKey(id)) is not null).Order(StringComparer.Ordinal).ToArray();
            Assert.True(Ids(row.GetProperty("storedAfter")).SequenceEqual(storedAfter), why + ": sign-ins are stored for " + string.Join(", ", storedAfter));
            var activeAfter = row.GetProperty("activeAfter").GetString();
            Assert.True(browser.State.ActiveKbId == activeAfter, why + ": " + browser.State.ActiveKbId + " is active after");
            Assert.True(store.Get(RegistryStorage.ActiveKey) == activeAfter, why + ": " + store.Get(RegistryStorage.ActiveKey) + " is kept active");
            await browser.DisposeAsync();
            // Each sign-in the row forgets, by a sign-out as by a removal, is revoked; no other is.
            var forgotten = stored.Except(Ids(row.GetProperty("storedAfter"))).Order(StringComparer.Ordinal);
            Assert.True(forgotten.SequenceEqual(revoked.Order(StringComparer.Ordinal)), why + ": revoked " + string.Join(", ", revoked));
        }

        static IEnumerable<string> Ids(JsonElement ids) => ids.EnumerateArray().Select(id => Assert.IsType<string>(id.GetString()));
    }

    /// <summary>The sign-in a registry forgets, by a sign-out or a removal, is revoked at the issuer that issued it, at its
    /// revocationEndpoint, through the HTTP session factory, and a sign-in that states no endpoint is revoked nowhere. The
    /// forget waits on no issuer: an issuer that refuses, or never answers, leaves what the forget holds and keeps as it
    /// is, and the forget returns while that issuer is still asked.</summary>
    [Theory]
    [InlineData("signOut", "accepts")]
    [InlineData("signOut", "refuses")]
    [InlineData("signOut", "silent")]
    [InlineData("signOut", null)]
    [InlineData("removal", "accepts")]
    [InlineData("removal", "refuses")]
    [InlineData("removal", "silent")]
    [InlineData("removal", null)]
    public async Task AForgottenSignInIsRevokedAtItsIssuerInTheBackground(string by, string? issuer)
    {
        var asked = new TaskCompletionSource<string>(TaskCreationOptions.RunContinuationsAsynchronously);
        using var server = new Handler
        {
            Other = async (request, cancellation) =>
            {
                Assert.Equal("https://issuer.test/revoke", request.RequestUri?.AbsoluteUri);
                asked.TrySetResult(await (request.Content ?? throw new InvalidOperationException("No revocation body")).ReadAsStringAsync(cancellation));
                if (issuer == "silent") await Task.Delay(Timeout.InfiniteTimeSpan, cancellation);
                return new HttpResponseMessage(issuer == "accepts" ? HttpStatusCode.OK : HttpStatusCode.BadRequest) { Content = new StringContent("{}") };
            },
        };
        using var http = new HttpClient(server);
        var store = new MemoryStorage();
        RegistryStorage.SaveKnowledgeBases(store, [RegistryKb("kb-1", "kb-1.test"), RegistryKb("kb-2", "kb-2.test")]);
        RegistryStorage.StoreSession(store, "kb-1", issuer is null ? RegistryTokens() : RegistryTokens() with { RevocationEndpoint = "https://issuer.test/revoke" });
        var browser = new XynologBrowser(new XynologBrowserConfig(store, new HttpSessionFactory(new ClientTiming(), new TransportTiming(), http)));
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await (by == "signOut" ? browser.SignOutAsync("kb-1", deadline.Token) : browser.RemoveKbAsync("kb-1", deadline.Token));

        Assert.Null(store.Get(RegistryStorage.SessionKey("kb-1")));
        string[] registered = by == "signOut" ? ["kb-1", "kb-2"] : ["kb-2"];
        Assert.Equal(registered, browser.State.Kbs.Select(kb => kb.Id));
        Assert.Equal(registered, RegistryStorage.LoadKnowledgeBases(store).Select(kb => kb.Id));
        if (issuer is not null)
            Assert.Contains("token=" + Uri.EscapeDataString(RegistryTokens().Refresh).Replace("%20", "+", StringComparison.Ordinal),
                await asked.Task.WaitAsync(deadline.Token), StringComparison.Ordinal);
        await browser.DisposeAsync();
        Assert.Equal(issuer is not null, asked.Task.IsCompleted);
        Assert.Null(store.Get(RegistryStorage.SessionKey("kb-1")));
        Assert.Equal(registered, RegistryStorage.LoadKnowledgeBases(store).Select(kb => kb.Id));
    }

    /// <summary>A registry made over storage holding the row's entries, sign-ins and active id, its session of the active
    /// one open when a sign-in is stored for it, and then another context writing what the row says: once the registry
    /// has done what it does in answer, it holds the entries, the active one and the session the row says, and keeps
    /// under activeKey only an activation of its own.</summary>
    [Fact]
    public async Task WhatAnotherContextWritesIsFollowedAsItsTableStates()
    {
        using var table = ReadSpec("session/registry-cases.json");
        var rows = table.RootElement.GetProperty("writtenElsewhere").EnumerateArray().ToArray();
        Assert.NotEmpty(rows);
        foreach (var row in rows)
        {
            var why = Text(row, "why");
            var registered = IdsOf(row, "registered");
            var stored = IdsOf(row, "stored");
            var active = row.GetProperty("active").GetString();
            var registeredThen = IdsOf(row, "registeredThen");
            var storedThen = IdsOf(row, "storedThen");
            var activeThen = row.GetProperty("activeThen").GetString();
            var store = new SharedStorage();
            var there = store.Context();
            RegistryStorage.SaveKnowledgeBases(store, registered.Select(id => RegistryKb(id, id + ".test")).ToArray());
            foreach (var id in stored) RegistryStorage.StoreSession(store, id, RegistryTokens() with { Refresh = id });
            if (active is not null) store.Set(RegistryStorage.ActiveKey, active);
            var factory = new RegistryFactory((options, _) => Task.FromResult(OpenRegistrySession(options.Kb)));
            await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
            using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
            if (active is not null)
            {
                await browser.SetActiveKbAsync(active, deadline.Token);
                // Its session has read the knowledge base, and records nothing more of it.
                await ReachedAsync(browser, state => state.Kbs.Single(kb => kb.Id == active).LastRead is not null, why, deadline.Token);
                // A registry opens a session at its start whether or not a sign-in is stored, and its own sign-out leaves it
                // active with none.
                if (!stored.Contains(active)) await browser.SignOutAsync(active, deadline.Token);
            }
            Assert.True(browser.State.ActiveKbId == active, why + ": " + browser.State.ActiveKbId + " is active before");
            var before = browser.State.ActiveSession;
            Assert.True((before is not null) == (active is not null && stored.Contains(active)), why + ": a session is held before");

            foreach (var id in stored.Except(storedThen)) there.Delete(RegistryStorage.SessionKey(id));
            foreach (var id in storedThen.Except(stored))
                there.Set(RegistryStorage.SessionKey(id), RegistryStorage.Write(RegistryTokens() with { Refresh = id }));
            if (!registeredThen.SequenceEqual(registered))
                there.Set(RegistryStorage.KnowledgeBasesKey, RegistryStorage.Write(registeredThen.Select(id => RegistryKb(id, id + ".test")).ToArray()));
            if (activeThen != active) WriteElsewhere(there, RegistryStorage.ActiveKey, activeThen);
            foreach (var id in IdsOf(row, "rewritten"))
                there.Set(RegistryStorage.SessionKey(id), RegistryStorage.Write(RegistryTokens() with { Refresh = id + " anew" }));

            var registeredAfter = IdsOf(row, "registeredAfter");
            var activeAfter = row.GetProperty("activeAfter").GetString();
            var sessionAfter = row.GetProperty("sessionAfter").GetBoolean();
            var after = await SettledAsync(browser, there, registeredThen, state => !state.SessionActivating &&
                registeredAfter.SequenceEqual(state.Kbs.Select(kb => kb.Id)) && state.ActiveKbId == activeAfter &&
                (state.ActiveSession is not null) == sessionAfter, why, deadline.Token);
            if (before is not null && activeAfter == active && sessionAfter)
                Assert.True(ReferenceEquals(before, after.ActiveSession), why + ": its session did not go on");
            var keptActive = activeAfter != active ? activeAfter : activeThen;
            Assert.True(store.Get(RegistryStorage.ActiveKey) == keptActive, why + ": " + store.Get(RegistryStorage.ActiveKey) + " is kept active");
        }
    }

    /// <summary>A registry over kb-a, signed in to and active with the row's resources open, and then another context
    /// writing what is open, or deleting it: the registry shows what the row says.</summary>
    [Fact]
    public async Task WhatIsOpenWrittenElsewhereIsShownAsItsTableStates()
    {
        using var table = ReadSpec("session/registry-cases.json");
        var rows = table.RootElement.GetProperty("openWrittenElsewhere").EnumerateArray().ToArray();
        Assert.NotEmpty(rows);
        foreach (var row in rows)
        {
            var why = Text(row, "why");
            var open = row.GetProperty("open");
            var store = SignedInTo(RegistryStorage.OpenResourcesByKbKey, open);
            var there = store.Context();
            await using var browser = new XynologBrowser(new XynologBrowserConfig(store, CheckingFactory()));
            using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
            await browser.SetActiveKbAsync("kb-a", deadline.Token);
            // The check of what is open has ended once each resource has the name its knowledge base gives it, its id: it
            // writes what is open no more.
            var opened = open.EnumerateArray().Select(resource => Text(resource, "id")).ToArray();
            await ReachedAsync(browser, state => opened.SequenceEqual(state.OpenResources.Select(tab => tab.Name)), why, deadline.Token);

            WriteElsewhere(there, RegistryStorage.OpenResourcesByKbKey, row.GetProperty("written").GetString());

            var shown = IdsOf(row, "shown");
            var after = await SettledAsync(browser, there, ["kb-a"], _ => true, why, deadline.Token);
            var showing = after.OpenResources.Select(tab => tab.Id.Value).ToArray();
            Assert.True(shown.SequenceEqual(showing), why + ": the registry shows " + string.Join(", ", showing));
        }
    }

    /// <summary>A registry over kb-a, signed in to and active with the row's resource last viewed, and then another
    /// context writing what was last viewed, or deleting it: the registry holds what the row says.</summary>
    [Fact]
    public async Task WhatWasViewedWrittenElsewhereIsHeldAsItsTableStates()
    {
        using var table = ReadSpec("session/registry-cases.json");
        var rows = table.RootElement.GetProperty("viewedWrittenElsewhere").EnumerateArray().ToArray();
        Assert.NotEmpty(rows);
        foreach (var row in rows)
        {
            var why = Text(row, "why");
            var store = SignedInTo(RegistryStorage.LastViewedResourceByKbKey, row.GetProperty("viewed"));
            var there = store.Context();
            await using var browser = new XynologBrowser(new XynologBrowserConfig(store, CheckingFactory()));
            using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
            await browser.SetActiveKbAsync("kb-a", deadline.Token);
            Assert.True(browser.State.LastViewedResource?.Value == Text(row, "viewed"), why + ": " + browser.State.LastViewedResource + " is held before");
            // The check of the knowledge base has ended once its read is recorded: it writes the knowledge bases no more,
            // so their settling is the other context's, after what it wrote last viewed.
            await ReachedAsync(browser, state => state.Kbs.Any(kb => kb.Id == "kb-a" && kb.LastRead is not null), why, deadline.Token);

            WriteElsewhere(there, RegistryStorage.LastViewedResourceByKbKey, row.GetProperty("written").GetString());

            var after = await SettledAsync(browser, there, ["kb-a"], _ => true, why, deadline.Token);
            var viewedAfter = row.GetProperty("viewedAfter").GetString();
            Assert.True(after.LastViewedResource?.Value == viewedAfter, why + ": " + after.LastViewedResource + " is held as last viewed");
        }
    }

    private static string[] IdsOf(JsonElement row, string member) =>
        row.GetProperty(member).EnumerateArray().Select(id => Assert.IsType<string>(id.GetString())).ToArray();

    /// <summary>Storage holding kb-a registered, signed in to and active, and <paramref name="key"/> holding
    /// <paramref name="kept"/> for it.</summary>
    private static SharedStorage SignedInTo(string key, JsonElement kept)
    {
        var store = new SharedStorage();
        RegistryStorage.SaveKnowledgeBases(store, [RegistryKb("kb-a", "kb-a.test")]);
        RegistryStorage.StoreSession(store, "kb-a", RegistryTokens());
        store.Set(RegistryStorage.ActiveKey, "kb-a");
        store.Set(key, RegistryStorage.Write(new Dictionary<string, JsonElement> { ["kb-a"] = kept }));
        return store;
    }

    /// <summary>Sessions whose knowledge base describes itself as its entry and each resource as ready, named by its
    /// id.</summary>
    private static RegistryFactory CheckingFactory()
    {
        var answers = JsonSerializer.SerializeToElement(new { kb = "itself", resources = new Dictionary<string, string> { ["res-a"] = "ready", ["res-b"] = "ready" } });
        return new RegistryFactory((options, _) => Task.FromResult(OpenCaseSession(options.Kb, answers, new ConcurrentDictionary<string, bool>())));
    }

    /// <summary>Another context writing <paramref name="written"/> under <paramref name="key"/>, or deleting it for
    /// null.</summary>
    private static void WriteElsewhere(SharedStorage there, string key, string? written)
    {
        if (written is null) there.Delete(key);
        else there.Set(key, written);
    }

    /// <summary>
    /// The registry's state once another context has written <paramref name="registered"/>'s entries again, each at an
    /// address of its own, after all it wrote before, and the registry holds them there and is as
    /// <paramref name="reached"/> says. The registry handles the keys it follows in the order they were written, so by
    /// then it has handled all that came before, and a row that changes nothing cannot pass before it is heard.
    /// </summary>
    private static async Task<BrowserState> SettledAsync(XynologBrowser browser, SharedStorage there, string[] registered,
        Func<BrowserState, bool> reached, string why, CancellationToken deadline)
    {
        var settled = Required<KbEndpoint>(JsonSerializer.SerializeToElement(new { kind = "http", protocol = "https", host = "settled.test", port = 443 }));
        there.Set(RegistryStorage.KnowledgeBasesKey,
            RegistryStorage.Write(registered.Select(id => RegistryKb(id, id + ".test") with { Endpoint = settled }).ToArray()));
        return await ReachedAsync(browser, state => state.Kbs.All(kb => kb.Endpoint == settled) && reached(state), why, deadline);
    }

    private static async Task<BrowserState> ReachedAsync(XynologBrowser browser, Func<BrowserState, bool> reached, string why, CancellationToken deadline)
    {
        try
        {
            await foreach (var state in browser.States(deadline))
                if (reached(state)) return state;
        }
        catch (OperationCanceledException) when (deadline.IsCancellationRequested) { }
        var held = browser.State;
        throw new TimeoutException(why + ": the registry holds " + string.Join(", ", held.Kbs.Select(kb => kb.Id)) + ", " + (held.ActiveKbId ?? "none")
            + " active, " + (held.ActiveSession is null ? "no" : "a") + " session" + (held.SessionActivating ? " being opened" : ""));
    }

    public static IEnumerable<object[]> OpenResourceCases()
    {
        using var table = ReadSpec("session/open-resource-cases.json");
        foreach (var row in table.RootElement.GetProperty("cases").EnumerateArray()) yield return [Text(row, "why")];
    }

    /// <summary>
    /// A registry over a knowledge base that answers as the case says, with the case's resources open in it before its
    /// session is active: once it is active, the resources the registry asked for and those still open are the case's.
    /// </summary>
    [Theory]
    [MemberData(nameof(OpenResourceCases))]
    public async Task OpenResourcesAreCheckedOnActivationAsTheirCaseSays(string why)
    {
        using var table = ReadSpec("session/open-resource-cases.json");
        var row = table.RootElement.GetProperty("cases").EnumerateArray().Single(entry => Text(entry, "why") == why).Clone();
        var store = new MemoryStorage();
        var kb = RegistryKb("checked", "checked.test");
        RegistryStorage.SaveKnowledgeBases(store, [kb]);
        store.Set(RegistryStorage.OpenResourcesByKbKey, RegistryStorage.Write(new Dictionary<string, OpenResource[]>
        {
            [kb.Id] = Ids(row.GetProperty("open")).Select((id, order) => new OpenResource { Id = ResourceId.Parse(id), Name = id, OpenedAt = 0, Order = order }).ToArray(),
        }));
        var asked = new ConcurrentDictionary<string, bool>(StringComparer.Ordinal);
        var factory = new RegistryFactory((options, _) => Task.FromResult(OpenCaseSession(options.Kb, row, asked)));
        await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await browser.SetActiveKbAsync(kb.Id, deadline.Token);
        var expectedAsked = Ids(row.GetProperty("asked")).ToHashSet(StringComparer.Ordinal);
        var stillOpen = Ids(row.GetProperty("stillOpen")).ToHashSet(StringComparer.Ordinal);
        bool Checked(BrowserState state) => expectedAsked.SetEquals(asked.Keys) && stillOpen.SetEquals(state.OpenResources.Select(tab => tab.Id.Value));
        try
        {
            await foreach (var state in browser.States(deadline.Token))
                if (Checked(state)) return;
        }
        catch (OperationCanceledException) when (deadline.IsCancellationRequested) { }
        Assert.Fail(why + ": the registry asked for " + string.Join(", ", asked.Keys.Order(StringComparer.Ordinal)) + ", and "
            + string.Join(", ", browser.State.OpenResources.Select(tab => tab.Id.Value).Order(StringComparer.Ordinal)) + " stayed open");

        static string[] Ids(JsonElement ids) => ids.EnumerateArray().Select(id => Assert.IsType<string>(id.GetString())).ToArray();
    }

    /// <summary>
    /// A session with <paramref name="kb"/> that answers as <paramref name="row"/> says: asked to describe itself, as its
    /// entry (`itself`) or not at all (`unanswered`); asked for a resource, with its description (`ready`), as gone
    /// (`gone`, bus.not-found) or not at all (`unanswered`). A request left unanswered fails at its short timeout. Each
    /// resource asked for is noted in <paramref name="asked"/>.
    /// </summary>
    private static OpenedSession OpenCaseSession(KnowledgeBase kb, JsonElement row, ConcurrentDictionary<string, bool> asked)
    {
        var server = new Handler();
        var http = new HttpClient(server);
        var resources = row.GetProperty("resources");
        server.Answer = sent =>
        {
            if (Text(sent, "channel") == BusOperations.BrowseKbRequested.Request.Name)
            {
                switch (Text(row, "kb"))
                {
                    case "itself":
                        Reply(server, sent, BusOperations.BrowseKbRequested.Result.Name,
                            new { response = new { domain = kb.Did["did:web:".Length..], name = kb.Label } });
                        return;
                    case "unanswered": return;
                    case var answer: throw new InvalidOperationException("No knowledge base answers " + answer);
                }
            }
            Assert.Equal(BusOperations.BrowseResourceRequested.Request.Name, Text(sent, "channel"));
            var id = Text(sent.GetProperty("payload"), "resourceId");
            asked[id] = true;
            switch (Text(resources, id))
            {
                case "ready":
                    Reply(server, sent, BusOperations.BrowseResourceRequested.Result.Name,
                        new { response = new { resource = Described(id, id), lastSequence = 1 } });
                    return;
                case "gone":
                    Reply(server, sent, BusOperations.BrowseResourceRequested.Failure.Name, new { message = id + " is gone", code = "not-found" });
                    return;
                case "unanswered": return;
                case var answer: throw new InvalidOperationException("No resource answers " + answer);
            }
        };
        var client = new XynologClient("https://kb.test", new ClientTiming { BusRequestTimeoutMs = 200 }, new TransportTiming(), "token", http);
        return new OpenedSession(client, () =>
        {
            client.Dispose();
            http.Dispose();
            return ValueTask.CompletedTask;
        });
    }

    [Fact]
    public async Task AnOpenResourceIsKeptAsTheStoredTableStatesIt()
    {
        using var table = ReadSpec("session/stored.json");
        using var referred = ReadReferred(table.RootElement.GetProperty("openResource"));
        var schema = referred.RootElement;
        static string[] Members(JsonElement value) => value.EnumerateObject().Select(member => member.Name).Order().ToArray();
        var required = schema.GetProperty("required").EnumerateArray().Select(name => Assert.IsType<string>(name.GetString())).Order().ToArray();
        var store = new MemoryStorage();
        var kb = RegistryKb("open", "open.test");
        RegistryStorage.SaveKnowledgeBases(store, [kb]);
        var factory = new RegistryFactory((options, _) => Task.FromResult(OpenRegistrySession(options.Kb)));
        await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await browser.SetActiveKbAsync(kb.Id, deadline.Token);
        browser.AddOpenResource(ResourceId.Parse("full"), "Full", "text/markdown", "file://docs/full.md");
        browser.AddOpenResource(ResourceId.Parse("bare"), "Bare");

        using var kept = JsonDocument.Parse(Assert.IsType<string>(store.Get(RegistryStorage.OpenResourcesByKbKey)));
        var tabs = kept.RootElement.GetProperty(kb.Id).EnumerateArray().ToArray();
        var full = tabs.Single(tab => Text(tab, "id") == "full");
        Assert.Equal(Members(schema.GetProperty("properties")), Members(full));
        Assert.Equal(required, Members(tabs.Single(tab => Text(tab, "id") == "bare")));
        Assert.NotNull(RegistryStorage.Read<OpenResource>(full.GetRawText()));
        foreach (var member in required)
        {
            var incomplete = Assert.IsType<JsonObject>(JsonNode.Parse(full.GetRawText()));
            incomplete.Remove(member);
            Assert.Null(RegistryStorage.Read<OpenResource>(incomplete.ToJsonString()));
        }
    }

    [Fact]
    public async Task RenewalAdoptsNewerCredentialsAndNeverResurrectsSignOut()
    {
        var store = new MemoryStorage();
        var kept = RegistryStorage.KeptIn(store, "one");
        var initial = RegistryTokens();
        await kept.KeepAsync(initial);
        var newer = initial with { Access = new AccessToken("newer"), Refresh = "new refresh" };
        await kept.KeepAsync(newer);
        Assert.Equal(newer.Access.Value, await kept.RenewedAsync(initial, "stale", "stale refresh"));
        Assert.Equal(newer, await kept.HeldAsync());
        await kept.ForgetAsync();
        Assert.Null(await kept.RenewedAsync(newer, "renewed after sign-out", "refresh"));
        Assert.Null(await kept.HeldAsync());
    }

    [Fact]
    public async Task NewSelectionWaitsForAndClosesASupersededSession()
    {
        var store = new MemoryStorage();
        var first = RegistryKb("first", "first.test");
        var second = RegistryKb("second", "second.test");
        RegistryStorage.SaveKnowledgeBases(store, [first, second]);
        var began = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var release = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var closed = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var factory = new RegistryFactory(async (options, _) =>
        {
            if (options.Kb.Id == first.Id)
            {
                began.SetResult();
                await release.Task.WaitAsync(deadline.Token);
                return OpenRegistrySession(first, onClose: () => closed.SetResult());
            }
            Assert.True(closed.Task.IsCompletedSuccessfully);
            return OpenRegistrySession(second);
        });
        await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
        await began.Task.WaitAsync(deadline.Token);
        var selecting = browser.SetActiveKbAsync(second.Id, deadline.Token);
        Assert.Equal(second.Id, browser.State.ActiveKbId);
        Assert.Null(browser.State.ActiveSession);
        Assert.False(selecting.IsCompleted);
        release.SetResult();
        await selecting.WaitAsync(deadline.Token);
        Assert.NotNull(browser.State.ActiveSession);
        Assert.True(closed.Task.IsCompletedSuccessfully);
        Assert.Equal(second.Id, store.Get(RegistryStorage.ActiveKey));
    }

    [Fact]
    public async Task ADifferentKnowledgeBaseVoidsOnlyItsSavedTabsAndRaisesConflict()
    {
        var store = new MemoryStorage();
        var one = RegistryKb("one", "one.test");
        var two = RegistryKb("two", "two.test");
        RegistryStorage.SaveKnowledgeBases(store, [one, two]);
        var tab = new OpenResource { Id = ResourceId.Parse("res-1"), Name = "Old tab", OpenedAt = 0, Order = 0 };
        store.Set(RegistryStorage.OpenResourcesByKbKey, RegistryStorage.Write(new Dictionary<string, OpenResource[]>
        {
            [one.Id] = [tab],
            [two.Id] = [tab],
        }));
        store.Set(RegistryStorage.LastViewedResourceByKbKey, RegistryStorage.Write(new Dictionary<string, ResourceId>
        {
            [one.Id] = tab.Id,
            [two.Id] = tab.Id,
        }));
        var factory = new RegistryFactory((options, _) => Task.FromResult(OpenRegistrySession(options.Kb, observedDomain: "different.test")));
        await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await browser.SetActiveKbAsync(one.Id, deadline.Token);
        var signals = Assert.IsType<SessionSignals>(browser.State.ActiveSignals);
        await foreach (var notice in signals.KbIdentityConflict.WithCancellation(deadline.Token))
            if (notice is not null) break;
        Assert.Equal(new KbIdentityConflict { ExpectedDid = one.Did, ObservedDid = "did:web:different.test" }, signals.KbIdentityConflict.Value);
        Assert.Empty(browser.State.OpenResources);
        Assert.Null(browser.State.LastViewedResource);
        var otherTabs = RegistryStorage.Read<Dictionary<string, OpenResource[]>>(store.Get(RegistryStorage.OpenResourcesByKbKey));
        Assert.Equal(tab, Assert.Single(Assert.IsType<Dictionary<string, OpenResource[]>>(otherTabs)[two.Id]));
        Assert.Equal(one.Did, browser.State.Kbs.Single(kb => kb.Id == one.Id).Did);
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task NoAnswerAndARefusalToSayAreNoVerdictAndVoidNothing(bool refusing)
    {
        var store = new MemoryStorage();
        var kb = RegistryKb("one", "one.test");
        RegistryStorage.SaveKnowledgeBases(store, [kb]);
        // A stored token with no expiry is renewed before its session starts, and these sessions script no renewal.
        RegistryStorage.StoreSession(store, kb.Id, RegistryTokens() with { Access = new AccessToken(TokenTests.Jwt(new { exp = DateTimeOffset.UtcNow.ToUnixTimeSeconds() + 3600 })) });
        var resource = SourceResource();
        var tab = new OpenResource { Id = resource.Id, Name = "Old tab", OpenedAt = 0, Order = 0 };
        store.Set(RegistryStorage.OpenResourcesByKbKey, RegistryStorage.Write(new Dictionary<string, OpenResource[]> { [kb.Id] = [tab] }));
        var factory = new ScriptedSessions(new ClientTiming(), new TransportTiming(), (_, operation, _) => operation == BusOperations.BrowseResourceRequested.Request.Name
            ? JsonSerializer.SerializeToElement(new { resource, lastSequence = 1 })
            : throw new TransportError(TransportErrorCode.Unavailable, "the knowledge base does not answer"));
        factory.SaysWho(Required<UserResponse>(JsonSerializer.Deserialize<JsonElement>(
            """{"did":"did:web:one.test:users:alice","domain":"one.test","email":null,"name":null,"image":null}""")));
        if (refusing)
            factory.RefuseWhen((_, operation, _) => operation == BusOperations.BrowseKbRequested.Request.Name
                ? JsonSerializer.SerializeToElement(new { message = "this knowledge base cannot say what it is" })
                : null);
        await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await browser.SetActiveKbAsync(kb.Id, deadline.Token);
        // The resources were checked all the same.
        await foreach (var state in browser.States(deadline.Token))
            if (state.OpenResources.Any(open => open.Name == resource.Name)) break;
        var asked = Assert.Single(factory.Transports(kb.Id)).RequestLog
            .Where(logged => logged.Channel == BusOperations.BrowseResourceRequested.Request.Name)
            .Select(logged => logged.Payload.GetProperty("resourceId").GetString());
        Assert.Equal([resource.Id.Value], asked);
        Assert.Equal(tab.Id, Assert.Single(browser.State.OpenResources).Id);
        Assert.Null(Assert.IsType<SessionSignals>(browser.State.ActiveSignals).KbIdentityConflict.Value);
        var entry = browser.State.Kbs.Single();
        Assert.Equal(kb.Label, entry.Label);
        Assert.Null(entry.LastRead);
        Assert.Equal(new KbReadVerdict.NoVerdict(new KbReadVerdictNoVerdict()), await browser.ReadActiveKbAsync(deadline.Token));
    }

    [Fact]
    public async Task RegistryCanDisposeFromItsOwnActivation()
    {
        var store = new MemoryStorage();
        var kb = RegistryKb("self", "self.test");
        var close = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var returned = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        XynologBrowser? owner = null;
        var factory = new RegistryFactory(async (_, _) =>
        {
            await Assert.IsType<XynologBrowser>(owner).DisposeAsync();
            returned.SetResult();
            return OpenRegistrySession(kb, onClose: () => close.SetResult());
        });
        await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
        owner = browser;
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var activating = browser.AddKbAsync(new NewKnowledgeBase { Did = kb.Did, Endpoint = kb.Endpoint, Label = kb.Label }, RegistryTokens(), deadline.Token);
        await returned.Task.WaitAsync(deadline.Token);
        await activating.WaitAsync(deadline.Token);
        await browser.DisposeAsync().AsTask().WaitAsync(deadline.Token);
        Assert.True(close.Task.IsCompletedSuccessfully);
    }

    [Fact]
    public async Task DisposalReportsTheFirstFailureFromBackgroundActivation()
    {
        var store = new MemoryStorage();
        RegistryStorage.SaveKnowledgeBases(store, [RegistryKb("first", "first.test")]);
        var started = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var failure = new InvalidOperationException("Activation failed.");
        var browser = new XynologBrowser(new XynologBrowserConfig(store, new RegistryFactory((_, _) =>
        {
            started.SetResult();
            return Task.FromException<OpenedSession>(failure);
        })));
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await started.Task.WaitAsync(deadline.Token);
        var error = await Assert.ThrowsAsync<InvalidOperationException>(() => browser.DisposeAsync().AsTask().WaitAsync(deadline.Token));
        Assert.Same(failure, error);
        Assert.Null(browser.State.ActiveSession);
    }

    [Fact]
    public async Task ExternalStorageWritesRefreshTabsAndEndADeletedSession()
    {
        var store = new ExternallyWritableStorage();
        var kb = RegistryKb("active", "active.test");
        RegistryStorage.SaveKnowledgeBases(store, [kb]);
        RegistryStorage.StoreSession(store, kb.Id, RegistryTokens());
        var closed = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var factory = new RegistryFactory((options, _) => Task.FromResult(OpenRegistrySession(options.Kb, onClose: () => closed.SetResult())));
        await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        await browser.SetActiveKbAsync(kb.Id, deadline.Token);
        await foreach (var state in browser.States(deadline.Token))
            if (state.Kbs.Single().LastRead is not null) break;
        var tab = new OpenResource { Id = ResourceId.Parse("res-1"), Name = "Opened in another context", OpenedAt = 0, Order = 0 };
        store.WriteFromElsewhere(RegistryStorage.OpenResourcesByKbKey,
            RegistryStorage.Write(new Dictionary<string, OpenResource[]> { [kb.Id] = [tab] }));
        await foreach (var state in browser.States(deadline.Token))
            if (state.OpenResources.Contains(tab)) break;
        store.WriteFromElsewhere(RegistryStorage.SessionKey(kb.Id), null);
        await closed.Task.WaitAsync(deadline.Token);
        Assert.Null(browser.State.ActiveSession);
        Assert.Equal(KbSessionStatus.SignedOut, browser.KbSessionStatus(kb.Id));
    }

    private sealed class ExternallyWritableStorage : ISessionStorage
    {
        private readonly object gate = new();
        private readonly Dictionary<string, string> values = new(StringComparer.Ordinal);
        private readonly List<Action<string, string?>> listeners = [];
        public string? Get(string key) { lock (gate) return values.GetValueOrDefault(key); }
        public void Set(string key, string value) => Update(key, _ => value);
        public void Delete(string key) => Update(key, _ => null);
        public void Update(string key, Func<string?, string?> change)
        {
            lock (gate)
            {
                if (change(values.GetValueOrDefault(key)) is { } next) values[key] = next;
                else values.Remove(key);
            }
        }
        public IDisposable Subscribe(Action<string, string?> onChange)
        {
            lock (gate) listeners.Add(onChange);
            return new Subscription(() => { lock (gate) listeners.Remove(onChange); });
        }
        internal string[] Keys() { lock (gate) return values.Keys.ToArray(); }
        internal void WriteFromElsewhere(string key, string? value)
        {
            Update(key, _ => value);
            Action<string, string?>[] notify;
            lock (gate) notify = listeners.ToArray();
            foreach (var listener in notify) listener(key, value);
        }
        private sealed class Subscription(Action close) : IDisposable
        {
            public void Dispose() => close();
        }
    }

    [Fact]
    public async Task RedirectUsesPkceAndLandsOnlyOnTheKnowledgeBaseThatAnswered()
    {
        Assert.Equal("E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM",
            RedirectSignIn.CodeChallenge("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"));
        var store = new MemoryStorage();
        var expected = RegistryKb("prior", "prior.test");
        RegistryStorage.SaveKnowledgeBases(store, [expected]);
        RegistryStorage.StoreSession(store, expected.Id, RegistryTokens());
        using var server = new Handler();
        using var http = new HttpClient(server);
        var exchanges = 0;
        server.Other = async (request, cancellation) =>
        {
            switch (request.RequestUri?.AbsolutePath)
            {
                case "/.well-known/oauth-protected-resource":
                    return new HttpResponseMessage(HttpStatusCode.OK)
                    {
                        Content = JsonContent.Create(new ProtectedResourceMetadata
                        {
                            Resource = "https://kb.test",
                            AuthorizationServers = ["https://issuer.test"],
                            BearerMethodsSupported = [ProtectedResourceMetadataBearerMethodsSupportedItem.Header],
                        }),
                    };
                case "/.well-known/openid-configuration":
                    return new HttpResponseMessage(HttpStatusCode.OK)
                    {
                        Content = JsonContent.Create(new { issuer = "https://issuer.test", authorization_endpoint = "https://issuer.test/authorize", token_endpoint = "https://issuer.test/token" }),
                    };
                case "/token":
                    Interlocked.Increment(ref exchanges);
                    var posted = await (request.Content ?? throw new InvalidOperationException("Missing form")).ReadAsStringAsync(cancellation);
                    Assert.Contains("grant_type=authorization_code", posted);
                    Assert.Contains("code_verifier=", posted);
                    Assert.Contains("client_id=xynolog-browser", posted);
                    return new HttpResponseMessage(HttpStatusCode.OK)
                    {
                        Content = JsonContent.Create(new { access_token = "verified access", refresh_token = "verified refresh" }),
                    };
                default: throw new InvalidOperationException("Unexpected issuer request.");
            }
        };
        server.Answer = sent => Reply(server, sent, BusOperations.BrowseKbRequested.Result.Name,
            new { response = new { domain = "observed.test", name = "Observed" } });
        var factory = new RegistryFactory((options, _) => Task.FromResult(OpenRegistrySession(options.Kb)));
        await using var browser = new XynologBrowser(new XynologBrowserConfig(store, factory));
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var endpoint = Assert.IsType<KbEndpoint.HttpEndpoint>(expected.Endpoint).Value;
        var options = new BeginAuthorizationOptions { Target = endpoint, RedirectUri = "https://app.test/callback", KbId = expected.Id };
        var url = await BrowserSignIn.BeginSignInAsync(browser, options, new TransportTiming(), http, deadline.Token);
        Assert.Contains("code_challenge_method=S256", url);
        var pending = Assert.IsType<PendingAuthorization>(RegistryStorage.Read<PendingAuthorization>(store.Get(RedirectSignIn.PendingAuthorizationKey)));
        Assert.Contains("code_challenge=" + RedirectSignIn.CodeChallenge(pending.Verifier), url);
        var callback = options.RedirectUri + "?code=approved&state=" + pending.State;
        var outcome = await BrowserSignIn.CompleteSignInAsync(browser, callback, new ClientTiming(), new TransportTiming(), http, deadline.Token);
        Assert.Equal("did:web:observed.test", outcome.Kb.Did);
        Assert.Equal(expected.Did, outcome.Expected?.Did);
        Assert.Equal(expected.Endpoint, outcome.Kb.Endpoint);
        Assert.NotEqual(expected.Id, outcome.Kb.Id);
        Assert.Equal(RegistryTokens(), RegistryStorage.StoredSession(store, expected.Id));
        Assert.Equal("verified refresh", RegistryStorage.StoredSession(store, outcome.Kb.Id)?.Refresh);
        var replay = await Assert.ThrowsAsync<SignInError>(() => BrowserSignIn.CompleteSignInAsync(browser, callback, new ClientTiming(), new TransportTiming(), http, deadline.Token));
        Assert.Equal("no-pending", replay.Code);
        Assert.Equal(1, exchanges);
    }

    private static KnowledgeBase RegistryKb(string id, string domain) => new()
    {
        Id = id,
        Label = id,
        Did = "did:web:" + domain,
        Endpoint = Required<KbEndpoint>(JsonSerializer.SerializeToElement(new { kind = "http", protocol = "https", host = "kb.test", port = 443 })),
    };

    private static StoredSession RegistryTokens() => new()
    {
        Access = new AccessToken("first access"),
        Refresh = "first refresh",
        ClientId = "xynolog-browser",
        TokenEndpoint = "https://issuer.test/token",
    };

    private static OpenedSession OpenRegistrySession(KnowledgeBase kb, string? observedDomain = null, Action? onClose = null)
    {
        var server = new Handler();
        var http = new HttpClient(server);
        server.Answer = sent =>
        {
            if (Text(sent, "channel") == BusOperations.BrowseResourceRequested.Request.Name)
            {
                Reply(server, sent, BusOperations.BrowseResourceRequested.Failure.Name, new { message = "Read temporarily unavailable" });
                return;
            }
            Assert.Equal(BusOperations.BrowseKbRequested.Request.Name, Text(sent, "channel"));
            Reply(server, sent, BusOperations.BrowseKbRequested.Result.Name,
                new { response = new { domain = observedDomain ?? kb.Did["did:web:".Length..], name = kb.Label } });
        };
        var client = new XynologClient("https://kb.test", new ClientTiming(), new TransportTiming(), "token", http);
        return new OpenedSession(client, () =>
        {
            client.Dispose();
            http.Dispose();
            onClose?.Invoke();
            return ValueTask.CompletedTask;
        });
    }

    private sealed class RegistryFactory(Func<SessionFactoryOptions, CancellationToken, Task<OpenedSession>> open) : SessionFactory
    {
        public Task<OpenedSession> OpenAsync(SessionFactoryOptions options, CancellationToken cancellation = default) => open(options, cancellation);
        public Task RevokeAsync(StoredSession stored, CancellationToken cancellation = default) => Task.CompletedTask;
    }

    private sealed class RevokingFactory(Func<SessionFactoryOptions, CancellationToken, Task<OpenedSession>> open, Action<StoredSession> revoked) : SessionFactory
    {
        public Task<OpenedSession> OpenAsync(SessionFactoryOptions options, CancellationToken cancellation = default) => open(options, cancellation);
        public Task RevokeAsync(StoredSession stored, CancellationToken cancellation = default)
        {
            revoked(stored);
            return Task.CompletedTask;
        }
    }
}
