using System;
using System.Collections.Generic;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using Xynolog;
using Xynolog.Identifiers;
using Xynolog.Types;

public static class RecordConversation
{
    public static async Task RunAsync(XynologClient client, ConversationId conversation, TurnId asked, RunId run, TurnId answered,
        string question, Func<string, string, CancellationToken, Task<string>> ask, CancellationToken cancellation = default)
    {
        // A conversation begins with its first turn.
        await client.Yield.Message(conversation, asked, new PutMessageRequest
        {
            Name = "Where does it begin?",
            File = BytesOf(question),
            Format = "text/markdown",
        }, cancellation);

        // What a model is given is recorded before the model is asked.
        const string instructions = "Answer in one sentence.";
        var given = await client.Yield.GivenText(new PutGivenTextRequest
        {
            MadeAs = GivenTextKind.Instructions,
            File = BytesOf(instructions),
        }, cancellation);
        IReadOnlyList<Instrument> model = [new Instrument { Name = "gemma3:27b" }];
        await client.Conversation.StartRunAsync(conversation, run, answersTurnId: asked, shownFromTurnId: asked,
            givenResourceIds: [given.ResourceId], instrument: model, cancellation: cancellation);

        // Its answer is a turn after the question, and ends the run.
        var answer = await ask(instructions, question, cancellation);
        await client.Yield.Message(conversation, answered, new PutMessageRequest
        {
            Name = "In the hills",
            File = BytesOf(answer),
            Format = "text/markdown",
            PriorTurnId = asked,
            RunId = run,
            Instrument = model,
        }, cancellation);
    }

    private static ByteSource BytesOf(string text) => ByteSources.ByteSourceOf(Encoding.UTF8.GetBytes(text));
}
