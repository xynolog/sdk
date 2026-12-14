using System.Globalization;
using System.Numerics;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog.Annotations;

internal static class AnnotationIdentity
{
    internal static AnnotationId Derive(ResourceId resourceId, Motivation motivation, string anchor, JsonElement? body)
    {
        var values = new Dictionary<string, JsonElement>
        {
            ["anchor"] = JsonSerializer.SerializeToElement(anchor),
            ["motivation"] = JsonSerializer.SerializeToElement(motivation),
            ["resourceId"] = JsonSerializer.SerializeToElement(resourceId),
        };
        if (body is JsonElement value) values.Add("body", value);
        var json = new StringBuilder();
        Write(json, JsonSerializer.SerializeToElement(values));
        var hash = SHA256.HashData(Encoding.UTF8.GetBytes(json.ToString()));
        return AnnotationId.Parse(Convert.ToBase64String(hash).Replace('+', '-').Replace('/', '_')[..21]);
    }

    private static void Write(StringBuilder result, JsonElement value)
    {
        switch (value.ValueKind)
        {
            case JsonValueKind.Object:
                result.Append('{');
                var first = true;
                foreach (var property in value.EnumerateObject().OrderBy(property => property.Name, CodePoints.Order))
                {
                    if (!first) result.Append(',');
                    first = false;
                    Quote(result, property.Name);
                    result.Append(':');
                    Write(result, property.Value);
                }
                result.Append('}');
                break;
            case JsonValueKind.Array:
                result.Append('[');
                var separate = false;
                foreach (var item in value.EnumerateArray())
                {
                    if (separate) result.Append(',');
                    separate = true;
                    Write(result, item);
                }
                result.Append(']');
                break;
            case JsonValueKind.String:
                Quote(result, value.GetString() ?? throw new InvalidOperationException("Missing string"));
                break;
            case JsonValueKind.Number:
                result.Append(Whole(value.GetRawText()).ToString(CultureInfo.InvariantCulture));
                break;
            case JsonValueKind.True or JsonValueKind.False or JsonValueKind.Null:
                result.Append(value.GetRawText());
                break;
            default: throw new ArgumentException("An annotation's identity must be JSON.");
        }
    }

    private static readonly BigInteger Greatest = BigInteger.Pow(2, 53);

    // The exact value a JSON number's text states, never the double nearest it. It must be whole and at most 2^53 in
    // magnitude. The digits and the exponent are read apart, so a vast exponent is refused without being expanded.
    private static BigInteger Whole(string number)
    {
        var exponentAt = number.IndexOfAny(['e', 'E']);
        var mantissa = exponentAt < 0 ? number : number[..exponentAt];
        var scale = exponentAt < 0 ? BigInteger.Zero
            : BigInteger.Parse(number.AsSpan(exponentAt + 1), NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture);
        var unsigned = mantissa.TrimStart('-');
        var point = unsigned.IndexOf('.', StringComparison.Ordinal);
        if (point >= 0) scale -= unsigned.Length - point - 1;
        var digits = unsigned.Replace(".", "", StringComparison.Ordinal).TrimStart('0');
        var significant = digits.TrimEnd('0');
        if (significant.Length == 0) return BigInteger.Zero;
        scale += digits.Length - significant.Length;
        if (scale < 0) throw new ArgumentException("An annotation's identity uses whole numbers: " + number);
        // 2^53 has 16 digits.
        if (significant.Length + scale > 16) throw PastGreatest(number);
        var magnitude = BigInteger.Parse(significant, CultureInfo.InvariantCulture) * BigInteger.Pow(10, (int)scale);
        if (magnitude > Greatest) throw PastGreatest(number);
        return mantissa.StartsWith('-') ? -magnitude : magnitude;
    }

    private static ArgumentException PastGreatest(string number) =>
        new("An annotation's identity uses whole numbers no greater than 2^53 in magnitude: " + number);

    private static void Quote(StringBuilder result, string text)
    {
        result.Append('"');
        foreach (var character in text)
        {
            switch (character)
            {
                case '"': result.Append("\\\""); break;
                case '\\': result.Append("\\\\"); break;
                case '\b': result.Append("\\b"); break;
                case '\t': result.Append("\\t"); break;
                case '\n': result.Append("\\n"); break;
                case '\f': result.Append("\\f"); break;
                case '\r': result.Append("\\r"); break;
                case < ' ': result.Append("\\u").Append(((int)character).ToString("x4", CultureInfo.InvariantCulture)); break;
                default: result.Append(character); break;
            }
        }
        result.Append('"');
    }
}
