using Xynolog.Errors;
using Xunit;

namespace Xynolog.Tests;

internal static class Coded
{
    /// <summary>The code of an error a test met, which carries one: an error that carries none fails the test.</summary>
    internal static string Of(XynologError error) => Assert.IsAssignableFrom<ICodedError>(error).Code;
}
