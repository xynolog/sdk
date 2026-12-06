using Xynolog.Protocol;
using System.Text.Json;
using Xynolog.SignIn;
using Xynolog.Types;
using Microsoft.Extensions.Time.Testing;
using System.Text.Json.Nodes;
using System.Diagnostics;
using System.Globalization;
using System.Text;
using Xunit;

namespace Xynolog.Tests;

public sealed class SignInStoreTests
{
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task EveryRenewalRaceRuns(bool disk)
    {
        using var table = JsonDocument.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "specs/sign-in-store/cases.json")));
        var directory = Path.Combine(Path.GetTempPath(), "xynolog store " + Guid.NewGuid());
        var clock = new FakeTimeProvider(DateTimeOffset.FromUnixTimeSeconds(2000000000));
        try
        {
            foreach (var row in table.RootElement.GetProperty("renewals").EnumerateArray())
            {
                var expired = row.GetProperty("expired").EnumerateArray().Select(value => value.GetString()).ToHashSet();
                string? Access(JsonElement value) => value.ValueKind == JsonValueKind.Null ? null : TokenTests.Jwt(new
                {
                    iss = "https://issuer.example",
                    email = "alice@example.com",
                    name = value.GetString(),
                    exp = clock.GetUtcNow().ToUnixTimeSeconds() + (expired.Contains(value.GetString()) ? -3600 : 3600),
                });
                StoredSession Stored(JsonElement value) => new()
                {
                    Access = new AccessToken(Access(value.GetProperty("token")) ?? throw new InvalidOperationException("Missing token")),
                    Refresh = value.GetProperty("refreshToken").GetString() ?? throw new InvalidOperationException("Missing refresh"),
                    ClientId = SignInPolicy.ScriptClientId,
                    TokenEndpoint = "https://issuer.example/token",
                };
                ISignInKept kept = disk ? new SignInStore(directory).Entry("stack") : new MemorySignIn();
                await kept.KeepAsync(Stored(row.GetProperty("kept")));
                var meanwhile = row.GetProperty("meanwhile");
                async Task OtherAsync(string when)
                {
                    if (meanwhile.ValueKind == JsonValueKind.Null || meanwhile.GetProperty("when").GetString() != when) return;
                    if (meanwhile.GetProperty("does").GetString() == "signs-out") await kept.ForgetAsync();
                    else await kept.KeepAsync(Stored(meanwhile.GetProperty("theirs")));
                }
                await OtherAsync("before");
                var grants = 0;
                string? spent = null;
                var given = await KeptRenewal.RenewAsync(kept, Access(row.GetProperty("holding")), async (read, cancellation) =>
                {
                    cancellation.ThrowIfCancellationRequested();
                    grants++;
                    spent = read.Refresh;
                    await OtherAsync("during");
                    var issues = row.GetProperty("issues");
                    return new IssuedTokens
                    {
                        Access = Access(issues.GetProperty("token")) ?? throw new InvalidOperationException("Missing issued token"),
                        Refresh = issues.TryGetProperty("refreshToken", out var refresh) ? refresh.GetString() ?? throw new InvalidOperationException("Null refresh token") : read.Refresh,
                    };
                }, clock);
                var expectedSpent = row.GetProperty("spends");
                Assert.Equal(expectedSpent.ValueKind == JsonValueKind.Null ? null : expectedSpent.GetString(), spent);
                Assert.Equal(expectedSpent.ValueKind == JsonValueKind.Null ? 0 : 1, grants);
                Assert.Equal(Access(row.GetProperty("gives")), given);
                var leaves = row.GetProperty("leaves");
                Assert.Equal(leaves.ValueKind == JsonValueKind.Null ? null : Stored(leaves), await kept.HeldAsync());
            }
        }
        finally { if (Directory.Exists(directory)) Directory.Delete(directory, recursive: true); }
    }

    [Fact]
    public async Task RenewalPreservesOtherEntriesAndLearnedFields()
    {
        var directory = Path.Combine(Path.GetTempPath(), "xynolog store " + Guid.NewGuid());
        try
        {
            var store = new SignInStore(directory);
            var entry = store.Entry("stack");
            var original = new StoredSession
            {
                Access = new AccessToken(TokenTests.Jwt(new { iss = "https://issuer.example", email = "alice@example.com", exp = 2000000000 })),
                Refresh = "refresh-1",
                ClientId = SignInPolicy.ScriptClientId,
                TokenEndpoint = "https://issuer.example/token",
                RevocationEndpoint = "https://issuer.example/revoke",
            };
            await entry.KeepAsync(original);
            await store.ChangeAsync(document =>
            {
                document["other"] = new JsonObject { ["future"] = 42 };
                document["stack"]?.AsObject().Add("future", new JsonArray("preserve", 7));
                return true;
            });
            var before = await store.ReadAsync();
            await entry.RenewedAsync(original, TokenTests.Jwt(new { iss = "https://issuer.example", exp = 2000003600 }), "refresh-2");
            var after = await store.ReadAsync();
            Assert.True(JsonNode.DeepEquals(before["other"], after["other"]));
            foreach (var name in new[] { "email", "issuer", "tokenEndpoint", "revocationEndpoint" })
                Assert.True(JsonNode.DeepEquals(before["stack"]?[name], after["stack"]?[name]), name);
            Assert.Null(after["stack"]?["future"]);
            if (!OperatingSystem.IsWindows())
            {
                Assert.Equal(StorePermissions.DirectoryMode, File.GetUnixFileMode(directory));
                Assert.Equal(StorePermissions.FileMode, File.GetUnixFileMode(store.FilePath));
            }
        }
        finally { if (Directory.Exists(directory)) Directory.Delete(directory, recursive: true); }
    }

    [Fact]
    public async Task EveryLayoutRowRuns()
    {
        using var table = JsonDocument.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "specs/sign-in-store/cases.json")));
        var failures = new List<string>();
        foreach (var row in table.RootElement.GetProperty("layout").EnumerateArray())
        {
            var why = row.GetProperty("why").GetString();
            var read = Encoding.UTF8.GetBytes(row.GetProperty("read").GetString() ?? throw new InvalidOperationException("Missing read"));
            var written = row.GetProperty("written");
            var directory = Path.Combine(Path.GetTempPath(), "xynolog store " + Guid.NewGuid());
            try
            {
                var store = new SignInStore(directory);
                StorePermissions.CreateDirectory(directory);
                await File.WriteAllBytesAsync(store.FilePath, read);
                if (!OperatingSystem.IsWindows()) File.SetUnixFileMode(store.FilePath, StorePermissions.FileMode);
                Exception? refused = null;
                try { await store.Entry("local:gone").ForgetAsync(); }
                catch (Exception exception) { refused = exception; }
                var after = await File.ReadAllBytesAsync(store.FilePath);
                if (written.ValueKind == JsonValueKind.Null)
                {
                    if (refused is null) failures.Add(why + ": the forget succeeded");
                    if (!after.SequenceEqual(read)) failures.Add(why + ": " + ProtocolTables.StoreFileName + " is now " + Encoding.UTF8.GetString(after));
                    if (File.Exists(store.FilePath + ".tmp")) failures.Add(why + ": a temporary file is left");
                    Exception? unread = null;
                    try { await store.Entry("local:gone").HeldAsync(); }
                    catch (Exception exception) { unread = exception; }
                    if (unread is null) failures.Add(why + ": the read succeeded");
                }
                else if (refused is not null) failures.Add(why + ": the forget failed: " + refused.Message);
                else if (!after.SequenceEqual(Encoding.UTF8.GetBytes(written.GetString() ?? throw new InvalidOperationException("Missing written"))))
                    failures.Add(why + ": " + ProtocolTables.StoreFileName + " is " + Encoding.UTF8.GetString(after));
            }
            finally { if (Directory.Exists(directory)) Directory.Delete(directory, recursive: true); }
        }
        Assert.True(failures.Count == 0, string.Join("\n", failures));
    }

    [Fact]
    public async Task AKeepNeverWritesOverAFileTheLayoutRefuses()
    {
        using var table = JsonDocument.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "specs/sign-in-store/cases.json")));
        var signIn = new StoredSession
        {
            Access = new AccessToken(TokenTests.Jwt(new { iss = "https://issuer.example", email = "alice@example.com", exp = 2000000000 })),
            Refresh = "refresh-1",
            ClientId = SignInPolicy.ScriptClientId,
            TokenEndpoint = "https://issuer.example/token",
        };
        var failures = new List<string>();
        foreach (var row in table.RootElement.GetProperty("layout").EnumerateArray().Where(row => row.GetProperty("written").ValueKind == JsonValueKind.Null))
        {
            var why = row.GetProperty("why").GetString();
            var read = Encoding.UTF8.GetBytes(row.GetProperty("read").GetString() ?? throw new InvalidOperationException("Missing read"));
            var directory = Path.Combine(Path.GetTempPath(), "xynolog store " + Guid.NewGuid());
            try
            {
                var store = new SignInStore(directory);
                StorePermissions.CreateDirectory(directory);
                await File.WriteAllBytesAsync(store.FilePath, read);
                if (!OperatingSystem.IsWindows()) File.SetUnixFileMode(store.FilePath, StorePermissions.FileMode);
                Exception? refused = null;
                try { await store.Entry("stack").KeepAsync(signIn); }
                catch (Exception exception) { refused = exception; }
                if (refused is null) failures.Add(why + ": the keep succeeded");
                var after = await File.ReadAllBytesAsync(store.FilePath);
                if (!after.SequenceEqual(read)) failures.Add(why + ": " + ProtocolTables.StoreFileName + " is now " + Encoding.UTF8.GetString(after));
                if (File.Exists(store.FilePath + ".tmp")) failures.Add(why + ": a temporary file is left");
            }
            finally { if (Directory.Exists(directory)) Directory.Delete(directory, recursive: true); }
        }
        Assert.True(failures.Count == 0, string.Join("\n", failures));
    }

    [Fact]
    public async Task AnEntryWhoseAccessTokenIsEmptyIsNoSignIn()
    {
        var directory = Path.Combine(Path.GetTempPath(), "xynolog store " + Guid.NewGuid());
        try
        {
            var store = new SignInStore(directory);
            static JsonObject Stored(string token) => new()
            {
                ["token"] = token,
                ["refreshToken"] = "refresh-1",
                ["obtainedAt"] = "2026-01-01T00:00:00Z",
                ["issuer"] = "https://issuer.example",
                ["tokenEndpoint"] = "https://issuer.example/token",
            };
            await store.ChangeAsync(document =>
            {
                document["empty"] = Stored("");
                document["held"] = Stored("access-1");
                return true;
            });
            Assert.Null(await store.Entry("empty").HeldAsync());
            Assert.Equal("access-1", (await store.Entry("held").HeldAsync())?.Access.Value);
        }
        finally { if (Directory.Exists(directory)) Directory.Delete(directory, recursive: true); }
    }

    [Fact]
    public async Task ContendingWriterCanCancelWithoutChangingTheStore()
    {
        var directory = Path.Combine(Path.GetTempPath(), "xynolog store " + Guid.NewGuid());
        try
        {
            var store = new SignInStore(directory);
            await store.ChangeAsync(document => { document["value"] = 1; return true; });
            using (await NativeStoreLock.HoldAsync(Path.Combine(directory, Xynolog.Protocol.ProtocolTables.StoreLockName),
                StorePermissions.FileMode, TimeProvider.System, Random.Shared, CancellationToken.None))
            {
                using var cancellation = new CancellationTokenSource();
                var change = store.ChangeAsync(document => { document["value"] = 2; return true; }, cancellation.Token);
                if (change.IsCompleted) await change;
                Assert.False(change.IsCompleted);
                cancellation.Cancel();
                await Assert.ThrowsAnyAsync<OperationCanceledException>(() => change);
                Assert.Equal(1, (await store.ReadAsync())["value"]?.GetValue<int>());
            }
            await store.ChangeAsync(document => { document["value"] = 3; return true; });
            Assert.Equal(3, (await store.ReadAsync())["value"]?.GetValue<int>());
        }
        finally { if (Directory.Exists(directory)) Directory.Delete(directory, recursive: true); }
    }

    // How long the process holding the lock may take to start and say so. A
    // cold Windows PowerShell on a loaded runner has taken more than ten
    // seconds; the store's own waits keep their ten.
    private static readonly TimeSpan LockHolderStart = TimeSpan.FromSeconds(60);

    [Fact]
    public async Task StoreWaitsForAnIndependentProcessLock()
    {
        var directory = Path.Combine(Path.GetTempPath(), "xynolog store " + Guid.NewGuid());
        Directory.CreateDirectory(directory);
        var path = Path.Combine(directory, Xynolog.Protocol.ProtocolTables.StoreLockName);
        await File.WriteAllTextAsync(path, "");
        var start = new ProcessStartInfo
        {
            FileName = OperatingSystem.IsWindows() ? "powershell.exe" : OperatingSystem.IsMacOS() ? "/usr/bin/perl" : "flock",
            RedirectStandardInput = true,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            UseShellExecute = false,
        };
        if (OperatingSystem.IsWindows())
        {
            // Windows PowerShell is given no PSModulePath: the one PowerShell 7
            // sets, which a CI step's shell hands down, leads it to modules it
            // cannot load.
            start.Environment.Remove("PSModulePath");
            start.ArgumentList.Add("-NoProfile");
            start.ArgumentList.Add("-NonInteractive");
            start.ArgumentList.Add("-Command");
            // FileStream.Lock uses the Windows byte-range lock, independently of the SDK's P/Invoke.
            var offset = ((long)Xynolog.Protocol.ProtocolTables.WindowsOffsetHigh << 32).ToString(CultureInfo.InvariantCulture);
            start.ArgumentList.Add("$f = [IO.File]::Open('" + path.Replace("'", "''", StringComparison.Ordinal) + "', 'Open', 'ReadWrite', ([IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete)); $f.Lock([long]" + offset + ", 1); [Console]::WriteLine('ready'); [Console]::ReadLine() | Out-Null; $f.Dispose()");
        }
        else if (OperatingSystem.IsMacOS())
        {
            start.ArgumentList.Add("-e");
            start.ArgumentList.Add("open my $f, '+<', $ARGV[0] or die $!; flock($f, 2) or die $!; $| = 1; print qq(ready\\n); <STDIN>;");
            start.ArgumentList.Add(path);
        }
        else
        {
            start.ArgumentList.Add("--exclusive");
            start.ArgumentList.Add(path);
            start.ArgumentList.Add("sh");
            start.ArgumentList.Add("-c");
            start.ArgumentList.Add("echo ready; read release");
        }
        using var process = Process.Start(start) ?? throw new InvalidOperationException("Could not start lock holder");
        try
        {
            Assert.Equal("ready", await process.StandardOutput.ReadLineAsync().WaitAsync(LockHolderStart));
            var store = new SignInStore(directory);
            var change = store.ChangeAsync(document => { document["written"] = true; return true; });
            if (change.IsCompleted) await change;
            Assert.False(change.IsCompleted);
            await process.StandardInput.WriteLineAsync("release");
            await process.StandardInput.FlushAsync();
            await change.WaitAsync(TimeSpan.FromSeconds(10));
            await process.WaitForExitAsync().WaitAsync(TimeSpan.FromSeconds(10));
            Assert.Equal(0, process.ExitCode);
            Assert.True((await store.ReadAsync())["written"]?.GetValue<bool>());
        }
        finally
        {
            if (!process.HasExited) { process.Kill(entireProcessTree: true); await process.WaitForExitAsync(); }
            Directory.Delete(directory, recursive: true);
        }
    }

    [Fact]
    public void EveryStateDirectoryCaseRuns()
    {
        using var table = JsonDocument.Parse(File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "specs/sign-in-store/cases.json")));
        foreach (var row in table.RootElement.GetProperty("cases").EnumerateArray())
        {
            string? Value(string name) => row.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String ? value.GetString() : null;
            Assert.Equal(Value("dir"), SignInStore.StateDirectory(row.GetProperty("os").Deserialize<global::Xynolog.Types.System>(), Value("home"), Value("xdgStateHome"), Value("localAppData")));
        }
    }
}
