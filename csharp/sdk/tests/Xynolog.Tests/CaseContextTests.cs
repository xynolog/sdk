using Xunit;

namespace Xynolog.Tests;

/// <summary>A case on a <see cref="CaseContext"/> is hung once its queue is empty before it ends, on no clock.</summary>
public sealed class CaseContextTests
{
    [Fact]
    public async Task ACaseAwaitingWhatNothingCompletesFailsAsHungOnceItsQueueIsEmpty()
    {
        var never = new TaskCompletionSource();
        var failure = await Assert.ThrowsAsync<InvalidOperationException>(() => CaseContext.PlayAsync(_ => never.Task));
        Assert.StartsWith("The case is hung", failure.Message, StringComparison.Ordinal);
    }

    [Fact]
    public async Task ACaseWhoseTurnsEachMakeTheNextReadyEnds()
    {
        var turns = 0;
        await CaseContext.PlayAsync(async _ =>
        {
            while (turns < 100)
            {
                await Task.Yield();
                turns++;
            }
        });
        Assert.Equal(100, turns);
    }
}
