using System.Text.Json;
using Microsoft.Extensions.Time.Testing;
using Xynolog.Identifiers;
using Xynolog.Protocol;
using Xynolog.Registry;
using Xynolog.Storage;
using Xynolog.Types;
using Xunit;

namespace Xynolog.Tests;

/// <summary>
/// What a client keeps of its queries and of its stream, against protocol/specs/src/session/cache-cases.json. Each case
/// runs through this SDK's own persistence for its query, over a storage in memory and a clock the runner holds, under
/// the keys session/stored.json gives the knowledge base <see cref="Kb"/> and the person whose key is <see cref="Person"/>.
/// </summary>
public sealed class CacheCasesTests
{
    private const string Kb = "kb-1";
    private static readonly string Person = RegistryStorage.PersonKey(UserId.Parse("did:web:kb.example.org:users:jo%40example.org"));

    private static readonly IReadOnlyDictionary<string, Func<ISessionStorage, IKeptCase>> Kept = new Dictionary<string, Func<ISessionStorage, IKeptCase>>(StringComparer.Ordinal)
    {
        ["resource"] = store => new KeptCase<ResourceId, ResourceDescriptor>("resource", store, KeptKeys.ByResource<ResourceDescriptor>()),
        ["annotations"] = store => new KeptCase<ResourceId, GetAnnotationsResponse>("annotations", store, KeptKeys.ByResource<GetAnnotationsResponse>()),
        ["annotation"] = store => new KeptCase<LiveQueries.AnnotationKey, Annotation>("annotation", store, KeptKeys.ByAnnotation),
        ["entityTypes"] = store => new KeptCase<bool, IReadOnlyList<string>>("entityTypes", store, KeptKeys.Whole<IReadOnlyList<string>>()),
        ["tagSchemas"] = store => new KeptCase<bool, IReadOnlyList<TagSchema>>("tagSchemas", store, KeptKeys.Whole<IReadOnlyList<TagSchema>>()),
    };

    public static IEnumerable<object[]> Loads() => Table.Cases.Select(row => new object[] { Load(row).Name });
    public static IEnumerable<object[]> Writes() => Table.Writes.Select(row => new object[] { Write(row).Name });
    public static IEnumerable<object[]> RefusedWrites() => Table.RefusedWrites.Select(row => new object[] { Write(row).Name });
    public static IEnumerable<object[]> Places() => Table.Places.Select(row => new object[] { row.Name });

    [Fact]
    public void ThisRunnerKeepsEveryQueryRefreshJsonMarksPersisted()
    {
        var persisted = ProtocolData.ClientRefresh(ProtocolTree.Root).Queries
            .Select(row => row switch
            {
                ClientRefreshQueriesItem.Asks asks => (asks.Value.Name, Persisted: asks.Value.Persisted is not null),
                ClientRefreshQueriesItem.Reads reads => (reads.Value.Name, Persisted: reads.Value.Persisted is not null),
            })
            .Where(query => query.Persisted).Select(query => query.Name);
        Assert.Equal(persisted.Order(StringComparer.Ordinal), Kept.Keys.Order(StringComparer.Ordinal));
    }

    [Theory]
    [MemberData(nameof(Loads))]
    public void ALoadKeepsWhatItsCaseSays(string name)
    {
        var row = Table.Cases.Select(Load).Single(load => load.Name == name);
        var store = new MemoryStorage();
        store.Set(RegistryStorage.CacheKey(Kb, Person, row.Query), row.Stored);
        using var kept = Kept[row.Query](store);
        SameEntries(row.Kept, kept.Held());
    }

    [Theory]
    [MemberData(nameof(Writes))]
    public void ASaveWritesWhatItsCaseSays(string name)
    {
        var row = Table.Writes.Select(Write).Single(write => write.Name == name);
        var store = new MemoryStorage();
        using (var kept = Kept[row.Query](store)) kept.Hold(row.Held);

        SameDocument(name, row, store.Get(RegistryStorage.CacheKey(Kb, Person, row.Query)));
    }

    [Theory]
    [MemberData(nameof(RefusedWrites))]
    public void ARefusedWriteStaysOwedAndDisposalsFlushWritesWhatItsCaseSays(string name)
    {
        var row = Table.RefusedWrites.Select(Write).Single(write => write.Name == name);
        var store = new MemoryStorage();
        var refusing = new RefusesTheFirstWrite(store, RegistryStorage.CacheKey(Kb, Person, row.Query));
        using (var kept = Kept[row.Query](refusing))
        {
            kept.Hold(row.Held);
            kept.Save();
            Assert.True(refusing.Refused, name + ": the storage refused the save's write");
            Assert.True(kept.Owes, name + ": the cache still owes its save after the storage refused it");
        }

        SameDocument(name, row, store.Get(RegistryStorage.CacheKey(Kb, Person, row.Query)));
    }

    /// <summary>The document <paramref name="text"/> is what <paramref name="written"/> says is written: its version and
    /// its entries, compared as a map, each stamp an integer of at least 0.</summary>
    private static void SameDocument(string name, CacheWrite written, string? text)
    {
        using var document = JsonDocument.Parse(Assert.IsType<string>(text));
        var saved = document.RootElement;
        Assert.Equal(["entries", "version"], Members(saved));
        Assert.True(saved.GetProperty("version").TryGetInt64(out var version) && version == written.Version, name + ": version");
        var entries = saved.GetProperty("entries").EnumerateArray().ToArray();
        foreach (var entry in entries)
        {
            Assert.Equal(3, entry.GetArrayLength());
            Assert.True(entry[2].TryGetInt64(out var stamp) && stamp >= 0, name + ": stamp " + entry[2].GetRawText());
        }
        SameEntries(written.Written, entries.Select(entry => (entry[0], entry[1])).ToArray());
    }

    [Theory]
    [MemberData(nameof(Places))]
    public void APlacesLoadKeepsWhatItsCaseSays(string name)
    {
        var row = Table.Places.Single(place => place.Name == name);
        var store = new MemoryStorage();
        store.Set(RegistryStorage.LastEventIdKey(Kb, Person), Stored(row.Stored, row.StoredText));
        using var storage = new LiveCacheStorage(new CachePersistence(store, Kb, Person), new FakeTimeProvider(), () => false);
        IReadOnlyDictionary<ResourceId, string>? restored = null;
        storage.Start([], given => restored = given);
        var places = restored ?? throw new InvalidOperationException(name + ": the persistence gave no places");
        Assert.Equal(row.Kept.OrderBy(place => place.Key, StringComparer.Ordinal),
            places.Select(place => KeyValuePair.Create(place.Key.Value, place.Value)).OrderBy(place => place.Key, StringComparer.Ordinal));
    }

    private static void SameEntries((string Key, JsonElement Value)[] expected, (JsonElement Key, JsonElement Value)[] actual)
    {
        Assert.Equal(expected.Length, actual.Length);
        foreach (var (key, value) in expected)
        {
            var found = Assert.Single(actual, held => held.Key.ValueKind == JsonValueKind.String && held.Key.GetString() == key);
            Assert.True(JsonElement.DeepEquals(found.Value, value), key + ": " + found.Value.GetRawText());
        }
    }

    private static string[] Members(JsonElement value) => value.EnumerateObject().Select(member => member.Name).Order(StringComparer.Ordinal).ToArray();

    private static SessionCacheCasesTable Table => ProtocolData.SessionCacheCases(ProtocolTree.Root);

    /// <summary>What a case stores: the text it states, or the JSON it states, as it is written.</summary>
    private static string Stored(JsonElement? stored, string? storedText) =>
        storedText ?? stored?.GetRawText() ?? throw new InvalidOperationException("A case states neither stored nor storedText");

    /// <summary>A load's case: its query, what is stored under the query's key, and what its cache then keeps.</summary>
    private sealed record CacheLoad(string Name, string Query, string Stored, (string Key, JsonElement Value)[] Kept);

    /// <summary>A save's case: its query, what its cache is given, and the document then written.</summary>
    private sealed record CacheWrite(string Name, string Query, (string Key, JsonElement Value)[] Held, long Version, (string Key, JsonElement Value)[] Written);

    // A value the table states of a query that keeps a list, as the JSON it states: of texts, or of JSON values as read.
    private static JsonElement Listed(IReadOnlyList<string> values) => JsonSerializer.SerializeToElement(values);
    private static JsonElement Listed(IReadOnlyList<JsonElement> values) => JsonSerializer.SerializeToElement(values);

    private static CacheLoad Load(SessionCacheCasesCasesItem row) => row switch
    {
        SessionCacheCasesCasesItem.Resource(var load) => new(load.Name, load.Query, Stored(load.Stored, load.StoredText), [.. load.Kept.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesCasesItem.Annotations(var load) => new(load.Name, load.Query, Stored(load.Stored, load.StoredText), [.. load.Kept.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesCasesItem.Annotation(var load) => new(load.Name, load.Query, Stored(load.Stored, load.StoredText), [.. load.Kept.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesCasesItem.EntityTypes(var load) => new(load.Name, load.Query, Stored(load.Stored, load.StoredText), [.. load.Kept.Select(entry => (entry.Key, Listed(entry.Value)))]),
        SessionCacheCasesCasesItem.TagSchemas(var load) => new(load.Name, load.Query, Stored(load.Stored, load.StoredText), [.. load.Kept.Select(entry => (entry.Key, Listed(entry.Value)))]),
    };

    private static CacheWrite Write(SessionCacheCasesWritesItem row) => row switch
    {
        SessionCacheCasesWritesItem.Resource(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, entry.Value))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesWritesItem.Annotations(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, entry.Value))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesWritesItem.Annotation(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, entry.Value))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesWritesItem.EntityTypes(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, Listed(entry.Value)))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, Listed(entry.Value)))]),
        SessionCacheCasesWritesItem.TagSchemas(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, Listed(entry.Value)))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, Listed(entry.Value)))]),
    };

    private static CacheWrite Write(SessionCacheCasesRefusedWritesItem row) => row switch
    {
        SessionCacheCasesRefusedWritesItem.Resource(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, entry.Value))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesRefusedWritesItem.Annotations(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, entry.Value))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesRefusedWritesItem.Annotation(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, entry.Value))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, entry.Value))]),
        SessionCacheCasesRefusedWritesItem.EntityTypes(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, Listed(entry.Value)))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, Listed(entry.Value)))]),
        SessionCacheCasesRefusedWritesItem.TagSchemas(var write) => new(write.Name, write.Query, [.. write.Held.Select(entry => (entry.Key, Listed(entry.Value)))],
            write.Written.Version, [.. write.Written.Entries.Select(entry => (entry.Key, Listed(entry.Value)))]),
    };

    private interface IKeptCase : IDisposable
    {
        /// <summary>Each value the query's cache holds, under its key as the document writes it.</summary>
        public (JsonElement Key, JsonElement Value)[] Held();

        /// <summary>Gives the query's cache each entry's value under its key, as answers do.</summary>
        public void Hold((string Key, JsonElement Value)[] entries);

        /// <summary>Lets the wait before a save pass, so the cache saves what it owes.</summary>
        public void Save();

        /// <summary>Whether the cache still owes a save.</summary>
        public bool Owes { get; }
    }

    /// <summary>One kept query's cache and the persistence that keeps it, as a session wires them; disposing it saves
    /// what it owes.</summary>
    private sealed class KeptCase<TKey, T> : IKeptCase where TKey : notnull
    {
        private readonly FakeTimeProvider clock = new();
        private readonly LiveCacheStorage storage;
        private readonly Cache<TKey, T> cache;
        private readonly KeptKey<TKey, T> key;

        internal KeptCase(string query, ISessionStorage store, KeptKey<TKey, T> key)
        {
            this.key = key;
            storage = new LiveCacheStorage(new CachePersistence(store, Kb, Person), clock, () => false);
            cache = new Cache<TKey, T>((held, _) => throw new InvalidOperationException("A kept case fetched " + held), null, clock, TimeSpan.Zero,
                storage.Changed(query));
            storage.Start([storage.Keep(query, cache, key)], _ => { });
        }

        public (JsonElement Key, JsonElement Value)[] Held()
        {
            var held = new List<(JsonElement, JsonElement)>();
            foreach (var (id, query) in cache.Snapshot())
                if (query.CurrentValue is { } ready)
                    held.Add((JsonSerializer.SerializeToElement(key.Write(id)), JsonSerializer.SerializeToElement(ready.Value)));
            return held.ToArray();
        }

        public void Hold((string Key, JsonElement Value)[] entries)
        {
            foreach (var (stated, held) in entries)
            {
                var value = held.Deserialize<T>() is T read ? read : throw new InvalidOperationException("A held value is null.");
                cache.Set(key.Read(JsonSerializer.SerializeToElement(stated), value), value);
            }
        }

        public void Save() => clock.Advance(LiveCacheStorage.Debounce);

        public bool Owes => cache.PersistencePending;

        public void Dispose()
        {
            storage.Dispose();
            cache.Dispose();
        }
    }

    /// <summary>A storage in memory that refuses the first write of <paramref name="refused"/>, as a host's storage
    /// that cannot write does.</summary>
    private sealed class RefusesTheFirstWrite(MemoryStorage store, string refused) : ISessionStorage
    {
        internal bool Refused { get; private set; }
        public string? Get(string key) => store.Get(key);

        public void Set(string key, string value)
        {
            if (key == refused && !Refused)
            {
                Refused = true;
                throw new IOException("The storage refused the write of " + key);
            }
            store.Set(key, value);
        }

        public void Delete(string key) => store.Delete(key);
        public void Update(string key, Func<string?, string?> change) => store.Update(key, change);
        public IDisposable? Subscribe(Action<string, string?> onChange) => store.Subscribe(onChange);
    }
}
