using Xunit;

namespace Xynolog.Tests;

public sealed class PlantedHangTests
{
    [Fact]
    public async Task WaitsForever() => await new TaskCompletionSource().Task;

    [Fact]
    public void SpinsForever()
    {
        long turns = 0;
        while (Environment.TickCount64 >= 0) turns++;
        Assert.Equal(0, turns);
    }
}
