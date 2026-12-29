using System.Globalization;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text.Json;
using System.Text.Json.Serialization;
using Xynolog.Types;

namespace Xynolog.Serialization;

/// <summary>The member of the wire a model's property is.</summary>
[AttributeUsage(AttributeTargets.Property)]
internal sealed class WireAttribute(string name) : Attribute
{
    internal string Name { get; } = name;
}

/// <summary>The property that holds every member of the wire an open model's schema does not name.</summary>
[AttributeUsage(AttributeTargets.Property)]
internal sealed class WireRestAttribute : Attribute;

/// <summary>A model read and written by <see cref="WireObjectConverter{T}"/>.</summary>
[AttributeUsage(AttributeTargets.Class)]
internal sealed class WireObjectAttribute : JsonConverterAttribute
{
    public override JsonConverter CreateConverter(Type type) =>
        Activator.CreateInstance(typeof(WireObjectConverter<>).MakeGenericType(type)) as JsonConverter
        ?? throw new InvalidOperationException("No converter of " + type.Name + ".");
}

/// <summary>A union read and written by <see cref="WireUnionConverter{T}"/>, whose cases are its schema's members in order.</summary>
[AttributeUsage(AttributeTargets.Class)]
internal sealed class WireUnionAttribute(params Type[] cases) : JsonConverterAttribute
{
    public override JsonConverter CreateConverter(Type type) =>
        Activator.CreateInstance(typeof(WireUnionConverter<>).MakeGenericType(type), [cases]) as JsonConverter
        ?? throw new InvalidOperationException("No converter of " + type.Name + ".");
}

/// <summary>A model that holds one value of another type, read and written by <see cref="WireValueConverter{T}"/>.</summary>
[AttributeUsage(AttributeTargets.Class)]
internal sealed class WireValueAttribute : JsonConverterAttribute
{
    public override JsonConverter CreateConverter(Type type) =>
        Activator.CreateInstance(typeof(WireValueConverter<>).MakeGenericType(type)) as JsonConverter
        ?? throw new InvalidOperationException("No converter of " + type.Name + ".");
}

/// <summary>An enumeration read and written by <see cref="WireEnumConverter{T}"/>.</summary>
[AttributeUsage(AttributeTargets.Enum)]
internal sealed class WireEnumAttribute : JsonConverterAttribute
{
    public override JsonConverter CreateConverter(Type type) =>
        Activator.CreateInstance(typeof(WireEnumConverter<>).MakeGenericType(type)) as JsonConverter
        ?? throw new InvalidOperationException("No converter of " + type.Name + ".");
}

/// <summary>A schema of one integer or boolean, read and written by <see cref="WireConstantConverter{T}"/> as <paramref name="value"/>.</summary>
[AttributeUsage(AttributeTargets.Class)]
internal sealed class WireConstantAttribute(object value) : JsonConverterAttribute
{
    public override JsonConverter CreateConverter(Type type) =>
        Activator.CreateInstance(typeof(WireConstantConverter<>).MakeGenericType(type), [value]) as JsonConverter
        ?? throw new InvalidOperationException("No converter of " + type.Name + ".");
}

/// <summary>
/// A model read from and written to its schema's object. What each property is comes from its declaration:
/// one with no setter is the schema's constant, a <c>required</c> one must be present (and is null only where its type admits null), and any other is absent when null.
/// The model is held to the Required table as its schema, named as the type is (<see cref="Required.Held"/>), and its members are written in the order they are declared, its schema's order,
/// each number among them as <see cref="WireNumberConverter"/> writes it.
/// </summary>
internal sealed class WireObjectConverter<T> : JsonConverter<T>
    where T : class
{
    private static readonly string Schema = WireJson.SchemaOf(typeof(T));
    private static readonly Member[] Members = typeof(T)
        .GetProperties(BindingFlags.Public | BindingFlags.Instance)
        .Select(Member.Of)
        .OfType<Member>()
        .OrderBy(member => member.Property.MetadataToken)
        .ToArray();
    private static readonly string[] Named = Members.Select(member => member.Wire).ToArray();
    private static readonly PropertyInfo? Rest = typeof(T)
        .GetProperties(BindingFlags.Public | BindingFlags.Instance)
        .SingleOrDefault(property => property.IsDefined(typeof(WireRestAttribute))) is not { } rest
        ? null
        : rest.PropertyType.IsGenericType && rest.PropertyType.GetGenericTypeDefinition() == typeof(IReadOnlyDictionary<,>)
            ? rest
            : throw new InvalidOperationException(Schema + "." + rest.Name + " is no IReadOnlyDictionary.");
    private static readonly Type? RestRead = Rest is null ? null : typeof(Dictionary<,>).MakeGenericType(Rest.PropertyType.GetGenericArguments());

    public override T Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options)
    {
        using var document = JsonDocument.ParseValue(ref reader);
        var root = Required.Held(Schema, document.RootElement);
        var model = Activator.CreateInstance(typeof(T)) as T ?? throw new JsonException("Cannot make a " + Schema + ".");
        foreach (var member in Members)
        {
            member.Read(root, model, options);
        }
        if (Rest is not null && RestRead is not null)
        {
            Rest.SetValue(model, WireJson.Read(JsonSerializer.SerializeToElement(WireJson.Extra(root, Named)), RestRead, options));
        }
        return model;
    }

    public override void Write(Utf8JsonWriter writer, T value, JsonSerializerOptions options)
    {
        var numbered = WireNumberConverter.Writing(options);
        var fields = new Dictionary<string, JsonElement>();
        foreach (var member in Members)
        {
            member.Write(value, fields, numbered);
        }
        if (Rest is not null)
        {
            var rest = Rest.GetValue(value) ?? throw new JsonException(Schema + "." + Rest.Name + " is null.");
            foreach (var pair in JsonSerializer.SerializeToElement(rest, Rest.PropertyType, numbered).EnumerateObject())
            {
                fields.Add(pair.Name, pair.Value);
            }
        }
        WireJson.WriteObject(writer, fields);
    }

    private enum Kind
    {
        Constant,
        Required,
        RequiredNullable,
        Optional,
    }

    private sealed record Member(string Wire, PropertyInfo Property, Kind Kind, Type Value)
    {
        private static readonly NullabilityInfoContext Nullability = new();

        internal static Member? Of(PropertyInfo property)
        {
            if (property.GetCustomAttribute<WireAttribute>() is not { } wire)
            {
                return null;
            }
            var type = property.PropertyType;
            var underlying = Nullable.GetUnderlyingType(type);
            if (!property.CanWrite)
            {
                return new(wire.Name, property, Kind.Constant, type);
            }
            if (property.IsDefined(typeof(RequiredMemberAttribute)))
            {
                var nullable = underlying is not null || Nullability.Create(property).WriteState == NullabilityState.Nullable;
                return new(wire.Name, property, nullable ? Kind.RequiredNullable : Kind.Required, underlying ?? type);
            }
            return new(wire.Name, property, Kind.Optional, underlying ?? type);
        }

        internal void Read(JsonElement root, object model, JsonSerializerOptions options)
        {
            switch (Kind)
            {
                case Kind.Required:
                    Property.SetValue(model, WireJson.ReadMember(root, Wire, Value, options));
                    break;
                case Kind.RequiredNullable:
                    Property.SetValue(model, root.GetProperty(Wire).ValueKind == JsonValueKind.Null ? null : WireJson.ReadMember(root, Wire, Value, options));
                    break;
                case Kind.Optional:
                    if (root.TryGetProperty(Wire, out var optional))
                    {
                        Property.SetValue(model, WireJson.Read(optional, Value, options));
                    }
                    break;
                case Kind.Constant:
                    var constant = JsonSerializer.SerializeToElement(Property.GetValue(model), Property.PropertyType, options);
                    if (!root.TryGetProperty(Wire, out var stated) || !JsonElement.DeepEquals(stated, constant))
                    {
                        throw new JsonException(Schema + "." + Wire + " is not " + constant.GetRawText() + ".");
                    }
                    break;
            }
        }

        internal void Write(object model, Dictionary<string, JsonElement> fields, JsonSerializerOptions options)
        {
            var value = Property.GetValue(model);
            if (value is JsonElement { ValueKind: JsonValueKind.Undefined } || (Kind == Kind.Required && value is null))
            {
                throw new JsonException(Schema + "." + Wire + " is unset.");
            }
            switch (Kind)
            {
                case Kind.Constant:
                case Kind.Required:
                case Kind.RequiredNullable:
                    fields.Add(Wire, JsonSerializer.SerializeToElement(value, Property.PropertyType, options));
                    break;
                case Kind.Optional:
                    if (value is not null)
                    {
                        fields.Add(Wire, JsonSerializer.SerializeToElement(value, Property.PropertyType, options));
                    }
                    break;
            }
        }
    }
}

/// <summary>
/// A union held to the Required table as its schema (<see cref="Required.Held"/>), read as the one member whose
/// signature admits the value (<see cref="Signature.Member"/>), and written as the member it holds. A value one member names but does not admit is refused as
/// that member says, and one none names is refused. Its cases are the records nested in it, one per member, each
/// holding its member as <c>Value</c>, given in the members' order, and its <c>Signatures</c> each one's signatures.
/// </summary>
internal sealed class WireUnionConverter<T> : JsonConverter<T>
    where T : class
{
    private static readonly string Schema = WireJson.SchemaOf(typeof(T));
    private static readonly Signature[][] Signatures =
        typeof(T).GetField("Signatures", BindingFlags.NonPublic | BindingFlags.Static)?.GetValue(null) as Signature[][]
        ?? throw new InvalidOperationException(Schema + " states no Signatures.");
    private readonly Type[] cases;

    public WireUnionConverter(Type[] cases)
    {
        var nested = typeof(T).GetNestedTypes().Where(type => type.BaseType == typeof(T)).ToHashSet();
        if (!nested.SetEquals(cases) || nested.Count != cases.Length)
        {
            throw new InvalidOperationException("The cases of " + Schema + " are not the records nested in it.");
        }
        if (Signatures.Length != cases.Length)
        {
            throw new InvalidOperationException(Schema + " states a signature of " + Signatures.Length + " members, and has " + cases.Length + " cases.");
        }
        this.cases = cases;
    }

    public override T Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options)
    {
        using var document = JsonDocument.ParseValue(ref reader);
        var root = Required.Held(Schema, document.RootElement);
        var (at, admitted) = Signature.Member(root, Signatures) ?? throw new JsonException(Signature.NoneOf(Schema, Signatures));
        var held = cases[at];
        var value = WireJson.Read(root, ValueOf(held).PropertyType, options);
        if (!admitted)
        {
            throw new JsonException("a " + Schema + " its member " + held.Name + " does not admit");
        }
        return Activator.CreateInstance(held, value) as T ?? throw new JsonException("Cannot make a " + Schema + ".");
    }

    public override void Write(Utf8JsonWriter writer, T value, JsonSerializerOptions options)
    {
        var held = value.GetType();
        if (Array.IndexOf(cases, held) < 0)
        {
            throw new JsonException("Unknown union variant.");
        }
        var property = ValueOf(held);
        JsonSerializer.Serialize(writer, property.GetValue(value), property.PropertyType, options);
    }

    private static PropertyInfo ValueOf(Type held) =>
        held.GetProperty("Value") ?? throw new JsonException(held.Name + " holds no Value.");
}

/// <summary>
/// A type of one value, read from that value alone and written as it. Its one instance is its <c>Value</c>.
/// </summary>
internal sealed class WireConstantConverter<T>(object value) : JsonConverter<T>
    where T : class
{
    private static readonly string Schema = typeof(T).Name;
    private static readonly T Instance =
        typeof(T).GetField("Value", BindingFlags.Public | BindingFlags.Static)?.GetValue(null) as T
        ?? throw new InvalidOperationException(Schema + " holds no Value.");
    private readonly JsonElement wire = JsonSerializer.SerializeToElement(value);

    public override T Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options)
    {
        using var document = JsonDocument.ParseValue(ref reader);
        return JsonElement.DeepEquals(document.RootElement, wire)
            ? Instance
            : throw new JsonException("a " + Schema + " is " + wire.GetRawText());
    }

    public override void Write(Utf8JsonWriter writer, T value, JsonSerializerOptions options) => wire.WriteTo(writer);
}

/// <summary>
/// A number, read as the double nearest its text and written as ECMA-262's Number::toString writes that double, as
/// RFC 8785 writes a number (§ 3.2.2.3): protocol/specs/src/json/number-cases.json.
/// </summary>
internal sealed class WireNumberConverter : JsonConverter<double>
{
    private static readonly WireNumberConverter Instance = new();
    private static readonly ConditionalWeakTable<JsonSerializerOptions, JsonSerializerOptions> Numbered = new();

    /// <summary><paramref name="options"/>, with each number written as this converter writes it: a <c>number</c>
    /// member's, and each number of a JSON value a model carries without reading it (<see cref="WireCarriedConverter"/>).</summary>
    internal static JsonSerializerOptions Writing(JsonSerializerOptions options) =>
        options.Converters.Contains(Instance)
            ? options
            : Numbered.GetValue(options, given => new JsonSerializerOptions(given) { Converters = { Instance, WireCarriedConverter.Instance } });

    public override double Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options) => reader.GetDouble();

    public override void Write(Utf8JsonWriter writer, double value, JsonSerializerOptions options) =>
        writer.WriteRawValue(Text(value), skipInputValidation: true);

    /// <summary>The text <paramref name="value"/> is written as.</summary>
    internal static string Text(double value)
    {
        if (!double.IsFinite(value)) throw new JsonException(value.ToString(CultureInfo.InvariantCulture) + " is no JSON number.");
        return LaidOut(value, (digits, point) => -6 < point && point <= 21
            ? WithNoExponent(digits, point)
            : digits[..1] + (digits.Length == 1 ? "" : "." + digits[1..]) + (point > 0 ? "e+" : "e-")
                + Math.Abs(point - 1).ToString(CultureInfo.InvariantCulture));
    }

    /// <summary><paramref name="value"/>, which is finite, in the digits a payload writes it in, and never with an
    /// exponent: what a fragment's <c>viewrect</c> holds, which has no form for one.</summary>
    internal static string DecimalText(double value) => LaidOut(value, WithNoExponent);

    /// <summary><paramref name="value"/>, which is finite, as <paramref name="layout"/> lays out the shortest digits that
    /// read back as it and the point that makes it 0.digits × 10^point. Zero has none, and is <c>0</c>.</summary>
    private static string LaidOut(double value, Func<string, int, string> layout)
    {
        if (value == 0) return "0";
        // .NET writes the shortest digits that read back as the double, with or without an exponent.
        var shortest = Math.Abs(value).ToString("R", CultureInfo.InvariantCulture);
        var e = shortest.IndexOf('E');
        var mantissa = e < 0 ? shortest : shortest[..e];
        var dot = mantissa.IndexOf('.');
        var whole = dot < 0 ? mantissa : mantissa[..dot];
        var spelled = dot < 0 ? mantissa : whole + mantissa[(dot + 1)..];
        var significant = spelled.TrimStart('0');
        var point = whole.Length - (spelled.Length - significant.Length)
            + (e < 0 ? 0 : int.Parse(shortest[(e + 1)..], NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture));
        return (value < 0 ? "-" : "") + layout(significant.TrimEnd('0'), point);
    }

    /// <summary>0.digits × 10^point as its digits, with zeros before them or after them as far as the point.</summary>
    private static string WithNoExponent(string digits, int point) =>
        digits.Length <= point ? digits + new string('0', point - digits.Length)
        : 0 < point ? digits[..point] + "." + digits[point..]
        : "0." + new string('0', -point) + digits;
}

/// <summary>
/// A JSON value a model carries without reading it, as an open payload or an open model's other members: written as it
/// was read, but for each number in it, which is written as <see cref="WireNumberConverter"/> writes one, whatever text
/// it was read as (protocol/specs/src/json/number-cases.json).
/// </summary>
internal sealed class WireCarriedConverter : JsonConverter<JsonElement>
{
    internal static readonly WireCarriedConverter Instance = new();

    public override JsonElement Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options)
    {
        using var document = JsonDocument.ParseValue(ref reader);
        return document.RootElement.Clone();
    }

    public override void Write(Utf8JsonWriter writer, JsonElement value, JsonSerializerOptions options)
    {
        switch (value.ValueKind)
        {
            case JsonValueKind.Object:
                writer.WriteStartObject();
                foreach (var member in value.EnumerateObject())
                {
                    writer.WritePropertyName(member.Name);
                    Write(writer, member.Value, options);
                }
                writer.WriteEndObject();
                break;
            case JsonValueKind.Array:
                writer.WriteStartArray();
                foreach (var item in value.EnumerateArray())
                {
                    Write(writer, item, options);
                }
                writer.WriteEndArray();
                break;
            case JsonValueKind.Number:
                writer.WriteRawValue(WireNumberConverter.Text(value.GetDouble()), skipInputValidation: true);
                break;
            default:
                value.WriteTo(writer);
                break;
        }
    }
}

/// <summary>
/// A model that holds one value of another type, its <c>Value</c>, read from and written as that value.
/// The value is held to the Required table as the model's schema, named as the type is (<see cref="Required.Held"/>).
/// </summary>
internal sealed class WireValueConverter<T> : JsonConverter<T>
    where T : class
{
    private static readonly string Schema = WireJson.SchemaOf(typeof(T));
    private static readonly PropertyInfo Value = typeof(T).GetProperty("Value")
        ?? throw new InvalidOperationException(Schema + " holds no Value.");
    private static readonly ConstructorInfo Made = typeof(T).GetConstructor([Value.PropertyType])
        ?? throw new InvalidOperationException(Schema + " is made of no " + Value.PropertyType.Name + ".");

    // Any JSON is a value of such a model, null too, which the serializer would read as no model.
    public override bool HandleNull => Value.PropertyType == typeof(JsonElement);

    public override T Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options)
    {
        using var document = JsonDocument.ParseValue(ref reader);
        var root = Required.Held(Schema, document.RootElement);
        return (T)Made.Invoke([WireJson.Read(root, Value.PropertyType, options)]);
    }

    public override void Write(Utf8JsonWriter writer, T value, JsonSerializerOptions options) =>
        JsonSerializer.Serialize(writer, Value.GetValue(value), Value.PropertyType, options);
}

/// <summary>An enumeration read from and written as the string each constant's <see cref="JsonStringEnumMemberNameAttribute"/> names.</summary>
internal sealed class WireEnumConverter<T> : JsonConverter<T>
    where T : struct, Enum
{
    private static readonly string Schema = typeof(T).Name;
    private static readonly (T Constant, string Wire)[] Constants = typeof(T)
        .GetFields(BindingFlags.Public | BindingFlags.Static)
        .Select(field => (
            field.GetValue(null) is T constant ? constant : throw new InvalidOperationException(field.Name + " is no " + Schema + "."),
            field.GetCustomAttribute<JsonStringEnumMemberNameAttribute>()?.Name ?? throw new InvalidOperationException(field.Name + " names no wire value.")))
        .ToArray();

    public override T Read(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options)
    {
        using var document = JsonDocument.ParseValue(ref reader);
        var root = Required.Held(Schema, document.RootElement);
        return root.ValueKind == JsonValueKind.String ? Constant(root.GetString()) : throw new JsonException("a " + Schema + " is a text");
    }

    public override void Write(Utf8JsonWriter writer, T value, JsonSerializerOptions options) => writer.WriteStringValue(Wire(value));

    /// <summary>A member's name of a map keyed by the enumeration, which the table holds to the map's names.</summary>
    public override T ReadAsPropertyName(ref Utf8JsonReader reader, Type type, JsonSerializerOptions options) => Constant(reader.GetString());

    public override void WriteAsPropertyName(Utf8JsonWriter writer, T value, JsonSerializerOptions options) => writer.WritePropertyName(Wire(value));

    private static T Constant(string? text)
    {
        foreach (var (constant, wire) in Constants)
        {
            if (wire == text)
            {
                return constant;
            }
        }
        throw new JsonException("Unknown enumeration value.");
    }

    /// <summary>The string <paramref name="value"/> is on the wire.</summary>
    internal static string Wire(T value)
    {
        foreach (var (constant, wire) in Constants)
        {
            if (EqualityComparer<T>.Default.Equals(constant, value))
            {
                return wire;
            }
        }
        throw new JsonException("Unknown enumeration value.");
    }
}
