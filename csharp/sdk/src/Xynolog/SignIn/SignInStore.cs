using Xynolog.Errors;
using System.Globalization;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Protocol;
using Xynolog.Serialization;
using Xynolog.Session;
using Xynolog.Types;

namespace Xynolog.SignIn;

/// <summary>The sign-in store file <c>xynolog login</c> keeps, holding a sign-in for each key, which processes share
/// under a file lock.</summary>
public sealed partial class SignInStore
{
    private readonly string directory;
    private readonly TimeProvider clock;
    private readonly Random random;

    /// <summary>Opens the store in a directory, which is created when the store is first changed.</summary>
    public SignInStore(string directory, TimeProvider? timeProvider = null, Random? random = null)
    {
        this.directory = Path.GetFullPath(directory);
        clock = timeProvider ?? TimeProvider.System;
        this.random = random ?? Random.Shared;
        FilePath = Path.Combine(this.directory, ProtocolTables.StoreFileName);
    }

    /// <summary>The full path of the store's file.</summary>
    public string FilePath { get; }
    /// <summary>The sign-in kept under one key of the store.</summary>
    public ISignInKept Entry(string key) => new EntryKept(this, key);

    /// <summary>Reads the whole store, as an empty object when its file does not exist yet. A file that is no
    /// document fails the read: one that is not JSON, not a JSON object, or holds anywhere a number no double holds
    /// (<c>1e400</c>).</summary>
    public async Task<JsonObject> ReadAsync(CancellationToken cancellation = default)
    {
        try
        {
            using var file = new FileStream(FilePath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete, 4096, FileOptions.Asynchronous);
            var document = (await JsonNode.ParseAsync(file, cancellationToken: cancellation).ConfigureAwait(Spawning.Captures))?.AsObject() ?? throw new JsonException("The sign-in store holds no JSON object");
            RefuseNumbersNoDoubleHolds(document);
            return document;
        }
        catch (FileNotFoundException) { return new JsonObject(); }
        catch (DirectoryNotFoundException) { return new JsonObject(); }
    }

    // Each number is held to the text the layout's writer would write for it, from its nearest double: an infinity,
    // a text IEEE 754's rounding takes past the greatest finite double, has none.
    private static void RefuseNumbersNoDoubleHolds(JsonNode? node)
    {
        switch (node?.GetValueKind())
        {
            case JsonValueKind.Object:
                foreach (var member in node.AsObject()) RefuseNumbersNoDoubleHolds(member.Value);
                break;
            case JsonValueKind.Array:
                foreach (var item in node.AsArray()) RefuseNumbersNoDoubleHolds(item);
                break;
            case JsonValueKind.Number:
                _ = WireNumberConverter.Text(node.GetValue<double>());
                break;
        }
    }

    /// <summary>Changes the store under its lock: <paramref name="change"/> edits the document read, and the file is
    /// replaced with it whole when it answers true.</summary>
    public async Task ChangeAsync(Func<JsonObject, bool> change, CancellationToken cancellation = default)
    {
        StorePermissions.CreateDirectory(directory);
        using var held = await NativeStoreLock.HoldAsync(Path.Combine(directory, ProtocolTables.StoreLockName), StorePermissions.FileMode, clock, random, cancellation).ConfigureAwait(Spawning.Captures);
        StorePermissions.Keep(directory);
        var document = await ReadAsync(cancellation).ConfigureAwait(Spawning.Captures);
        if (!change(document)) return;
        var laidOut = LaidOut(document);
        var beside = FilePath + ".tmp";
        try
        {
            File.Delete(beside);
            var options = new FileStreamOptions { Mode = FileMode.CreateNew, Access = FileAccess.Write, Share = FileShare.None, Options = FileOptions.Asynchronous };
            if (!OperatingSystem.IsWindows()) options.UnixCreateMode = StorePermissions.FileMode;
            using (var file = new FileStream(beside, options))
            {
                await file.WriteAsync(laidOut, cancellation).ConfigureAwait(Spawning.Captures);
                await file.FlushAsync(cancellation).ConfigureAwait(Spawning.Captures);
            }
            File.Move(beside, FilePath, overwrite: true);
        }
        catch { File.Delete(beside); throw; }
    }

    /// <summary>The store's text, in the layout every SDK writes it in: <c>JSON.stringify(document, null, 2)</c>'s
    /// whitespace and string escapes, each object's members sorted by UTF-16 code unit at every depth, each number as
    /// <see cref="WireNumberConverter"/> writes it, and one closing newline.</summary>
    private static byte[] LaidOut(JsonObject document)
    {
        var text = new StringBuilder();
        Write(text, JsonSerializer.SerializeToElement(document), "");
        return Strict.GetBytes(text.Append('\n').ToString());
    }

    private static readonly UTF8Encoding Strict = new(encoderShouldEmitUTF8Identifier: false, throwOnInvalidBytes: true);

    private static void Write(StringBuilder text, JsonElement value, string indent)
    {
        switch (value.ValueKind)
        {
            case JsonValueKind.Object:
                var members = value.EnumerateObject().OrderBy(member => member.Name, StringComparer.Ordinal).ToArray();
                WriteItems(text, '{', '}', members.Length, indent, (at, inner) =>
                {
                    WriteString(text, members[at].Name);
                    text.Append(": ");
                    Write(text, members[at].Value, inner);
                });
                break;
            case JsonValueKind.Array:
                var items = value.EnumerateArray().ToArray();
                WriteItems(text, '[', ']', items.Length, indent, (at, inner) => Write(text, items[at], inner));
                break;
            case JsonValueKind.String:
                WriteString(text, value.GetString() ?? throw new JsonException("A sign-in store string is null"));
                break;
            case JsonValueKind.Number:
                text.Append(WireNumberConverter.Text(value.GetDouble()));
                break;
            case JsonValueKind.True:
                text.Append("true");
                break;
            case JsonValueKind.False:
                text.Append("false");
                break;
            case JsonValueKind.Null:
                text.Append("null");
                break;
            default:
                throw new JsonException("A sign-in store value is " + value.ValueKind);
        }
    }

    private static void WriteItems(StringBuilder text, char open, char close, int count, string indent, Action<int, string> item)
    {
        text.Append(open);
        if (count > 0)
        {
            var inner = indent + "  ";
            for (var at = 0; at < count; at++)
            {
                text.Append(at == 0 ? "\n" : ",\n").Append(inner);
                item(at, inner);
            }
            text.Append('\n').Append(indent);
        }
        text.Append(close);
    }

    // JSON.stringify's escapes (ECMA-262 QuoteJSONString): a short escape where one exists, \u and lower-case hex for
    // any other control character, and every other character as itself.
    private static void WriteString(StringBuilder text, string value)
    {
        text.Append('"');
        foreach (var character in value)
        {
            switch (character)
            {
                case '"': text.Append("\\\""); break;
                case '\\': text.Append("\\\\"); break;
                case '\b': text.Append("\\b"); break;
                case '\f': text.Append("\\f"); break;
                case '\n': text.Append("\\n"); break;
                case '\r': text.Append("\\r"); break;
                case '\t': text.Append("\\t"); break;
                case < ' ': text.Append("\\u").Append(((int)character).ToString("x4", CultureInfo.InvariantCulture)); break;
                default: text.Append(character); break;
            }
        }
        text.Append('"');
    }

    private string Now() => clock.GetUtcNow().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture);
    private static string? Expires(string access) => Tokens.TokenExpiry(access) is double exp ? DateTimeOffset.UnixEpoch.AddSeconds(exp).ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", CultureInfo.InvariantCulture) : null;
    /// <summary>A member of the document as a sign-in: null for one with a fault as the table holds a sign-in to (an
    /// empty token, a member it lacks).</summary>
    private static global::Xynolog.Types.SignIn? ReadSignIn(JsonNode? node) =>
        node is not null
        && global::Xynolog.Serialization.Required.TryRead<global::Xynolog.Types.SignIn>(
            JsonSerializer.SerializeToElement(node), out var signIn, out _)
            ? signIn
            : null;

    private sealed class EntryKept(SignInStore store, string key) : ISignInKept
    {
        public async Task<StoredSession?> HeldAsync(CancellationToken cancellation = default)
        {
            var document = await store.ReadAsync(cancellation).ConfigureAwait(Spawning.Captures);
            var found = ReadSignIn(document[key]);
            if (found is null || string.IsNullOrEmpty(found.RefreshToken)) return null;
            return new StoredSession { Access = new AccessToken(found.Token), Refresh = found.RefreshToken, ClientId = SignInPolicy.ScriptClientId, TokenEndpoint = found.TokenEndpoint, RevocationEndpoint = found.RevocationEndpoint };
        }

        public Task KeepAsync(StoredSession signIn, CancellationToken cancellation = default)
        {
            if (signIn.ClientId != SignInPolicy.ScriptClientId) throw new ArgumentException("The store keeps only the script client's sign-ins", nameof(signIn));
            var issuer = Tokens.TextClaim(signIn.Access.Value, "iss") ?? throw new Xynolog.Errors.SignInError(SignInErrorCode.Exchange, "A sign-in names no issuer");
            var learned = new global::Xynolog.Types.SignIn
            {
                Token = signIn.Access.Value,
                RefreshToken = signIn.Refresh,
                ObtainedAt = store.Now(),
                ExpiresAt = Expires(signIn.Access.Value),
                Issuer = issuer,
                Email = Tokens.TextClaim(signIn.Access.Value, "email"),
                TokenEndpoint = signIn.TokenEndpoint,
                RevocationEndpoint = signIn.RevocationEndpoint,
            };
            return store.ChangeAsync(document => { document[key] = JsonSerializer.SerializeToNode(learned); return true; }, cancellation);
        }

        public async Task<string?> RenewedAsync(StoredSession read, string access, string refresh, CancellationToken cancellation = default)
        {
            string? given = null;
            await store.ChangeAsync(document =>
            {
                var found = ReadSignIn(document[key]);
                if (found is null) return false;
                if (found.Token != read.Access.Value || found.RefreshToken != read.Refresh) { given = found.Token; return false; }
                var renewed = found with { Token = access, RefreshToken = refresh, ObtainedAt = store.Now(), ExpiresAt = Expires(access) };
                document[key] = JsonSerializer.SerializeToNode(renewed);
                given = access;
                return true;
            }, cancellation).ConfigureAwait(Spawning.Captures);
            return given;
        }

        public Task ForgetAsync(CancellationToken cancellation = default) => store.ChangeAsync(document => document.Remove(key), cancellation);

        public Task<bool> RecordPersonKeyAsync(string access, string personKey, CancellationToken cancellation = default)
        {
            cancellation.ThrowIfCancellationRequested();
            // What `xynolog login` keeps (protocol/specs/src/sign-in-store/SignIn.json) has no member for a person.
            return Task.FromResult(false);
        }
    }

    /// <summary>Where the store lives on a system (macOS, Windows or any other, which follows the XDG layout), or null
    /// when no home directory is known.</summary>
    public static string? StateDirectory(global::Xynolog.Types.System system, string? home, string? xdgStateHome = null, string? localAppData = null)
    {
        if (string.IsNullOrEmpty(home)) return null;
        return system switch
        {
            global::Xynolog.Types.System.Macos => home.TrimEnd('/') + "/Library/Application Support/xynolog",
            global::Xynolog.Types.System.Windows => (string.IsNullOrEmpty(localAppData) ? home.TrimEnd('\\') + "\\AppData\\Local" : localAppData.TrimEnd('\\')) + "\\xynolog",
            global::Xynolog.Types.System.Other => (string.IsNullOrEmpty(xdgStateHome) ? home.TrimEnd('/') + "/.local/state" : xdgStateHome.TrimEnd('/')) + "/xynolog",
            _ => throw new ArgumentOutOfRangeException(nameof(system), system, "No system."),
        };
    }
}
