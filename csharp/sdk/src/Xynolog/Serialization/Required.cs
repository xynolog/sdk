using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog.Serialization;

// The first fault of a value as one of the protocol's component schemas, and what a reader reads of it. Every SDK holds
// what it reads to the table of what each schema requires, and names the first fault it finds the same way. The table is
// Generated/RequiredSchemas.g.cs, written by the rules of codegen/lib/required/shape.ml, which states what each part of a
// shape means and the order a reader walks them in, with what each payload type the bus registry makes requires (an
// envelope of a schema's response, and the empty payload) beside it, by the same rules.
internal static partial class Required
{
    /// <summary>The fault at <paramref name="member"/>, the way to the member it is at (the names of the members it is
    /// within, and its own, joined by dots; empty for the value itself), for <paramref name="reason"/>.</summary>
    internal static Fault At(string member, FrameRefusalReason reason) => new() { Member = member, Reason = reason };

    /// <summary>The fault of a value its decoder refuses that has no fault the table states: the value itself is
    /// malformed.</summary>
    internal static readonly Fault Undecoded = At("", FrameRefusalReason.Malformed);

    private static readonly Dictionary<string, Shape> Schemas = ParseTable();

    /// <summary>The first fault <paramref name="value"/> has as the component schema <paramref name="schema"/>, by the
    /// rules every SDK reads the table by; null when it has none, and then <paramref name="read"/> is what a reader
    /// decodes: <paramref name="value"/> without each member that holds a text none of its recognized ones.</summary>
    internal static Fault? FaultOf(string schema, JsonElement value, out JsonElement read) => FaultOf(Component(schema), value, out read);

    private static Fault? FaultOf(Shape shape, JsonElement value, out JsonElement read)
    {
        var unread = new List<Place>();
        var fault = FaultAt(shape, value, "", Place.Value, unread);
        read = fault is null && unread.Count > 0 ? Without(value, unread) : value;
        return fault;
    }

    /// <summary><paramref name="value"/> as a reader of the model <paramref name="schema"/> decodes it, held to the table
    /// first: one with a fault is refused, naming it. A model made in place within a component schema is held to the
    /// table as part of the component it is read in, and is passed as it is.</summary>
    internal static JsonElement Held(string schema, JsonElement value)
    {
        if (!Schemas.ContainsKey(schema)) return value;
        return FaultOf(schema, value, out var read) is { } fault ? throw new JsonException("a " + schema + " where " + fault.Said()) : read;
    }

    /// <summary>Whether the component schema <paramref name="schema"/> declares <paramref name="member"/>: among its
    /// members, or those of one of its unions' members or of its parts.</summary>
    internal static bool Declares(string schema, string member) => Declares(Component(schema), member);

    private static bool Declares(Shape shape, string member)
    {
        var own = Resolved(shape);
        return own.Members?.ContainsKey(member) == true
            || own.Closed?.Contains(member) == true
            || (own.OneOf ?? []).Concat(own.AllOf ?? []).Any(part => Declares(part, member));
    }

    /// <summary>The first fault <paramref name="value"/> has as a value of a type; null when it has none, and then
    /// <paramref name="read"/> is what a reader decodes, as <see cref="FaultOf(string, JsonElement, out JsonElement)"/>
    /// says.</summary>
    internal delegate Fault? Reader(JsonElement value, out JsonElement read);

    /// <summary>What holds a value of <paramref name="type"/> to the table, its shape found once, here: a type that is no
    /// shape of the protocol is refused.</summary>
    internal static Reader ReaderOf(Type type)
    {
        var shape = ShapeOf(type);
        return (JsonElement value, out JsonElement read) => FaultOf(shape, value, out read);
    }

    /// <summary>What a value of <paramref name="type"/> must be: a type of <c>Xynolog.Types</c> or a kind of id, its
    /// component schema; a list of one; or a text, a boolean, an integer or a number, which is only that. Any other type
    /// is no shape of the protocol, and is refused.</summary>
    private static Shape ShapeOf(Type type)
    {
        if (type.Namespace is "Xynolog.Types" or "Xynolog.Identifiers") return new Shape { Ref = Stated(WireJson.SchemaOf(type)) };
        if (type.IsGenericType && type.GetGenericTypeDefinition() == typeof(IReadOnlyList<>))
            return new Shape { Kinds = [Kind.Array], Items = ShapeOf(type.GetGenericArguments()[0]) };
        return PrimitiveKinds.TryGetValue(type, out var kind)
            ? new Shape { Kinds = [kind] }
            : throw new InvalidOperationException(type + " is no shape of the protocol.");
    }

    /// <summary>The kind of JSON value each primitive is read from.</summary>
    private static readonly Dictionary<Type, Kind> PrimitiveKinds = new()
    {
        [typeof(string)] = Kind.String,
        [typeof(bool)] = Kind.Boolean,
        [typeof(int)] = Kind.Integer,
        [typeof(long)] = Kind.Integer,
        [typeof(double)] = Kind.Number,
    };

    /// <summary><paramref name="value"/> as <typeparamref name="T"/>, held to the table before it is decoded and decoded
    /// as the table reads it; or its first fault. A value the table passes that <typeparamref name="T"/>'s decoder still
    /// refuses is malformed.</summary>
    internal static bool TryRead<T>(JsonElement value, [NotNullWhen(true)] out T? decoded,
        [NotNullWhen(false)] out Fault? fault) where T : class
    {
        decoded = null;
        fault = FaultOf(ShapeOf(typeof(T)), value, out var read);
        if (fault is not null) return false;
        try { decoded = read.Deserialize<T>() ?? throw new JsonException(WireJson.SchemaOf(typeof(T)) + " is null."); }
        catch (JsonException)
        {
            fault = Undecoded;
            return false;
        }
        return true;
    }

    /// <summary>Whether <see cref="LastEventIds"/> holds <paramref name="id"/> as the place reached in
    /// <paramref name="scope"/>: the one decider of what a stream's place is.</summary>
    internal static bool IsPlace(ResourceId scope, string id) =>
        FaultOf(ShapeOf(typeof(LastEventIds)), JsonSerializer.SerializeToElement(new Dictionary<string, string> { [scope.Value] = id }), out _) is null;

    /// <summary>The first fault <paramref name="value"/> has as <paramref name="shape"/>, a shape as the table writes
    /// one; null when it has none.</summary>
    internal static Fault? FaultAs(string shape, JsonElement value)
    {
        using var written = JsonDocument.Parse(shape);
        return FaultAt(ParseShape(written.RootElement), value, "", Place.Value, []);
    }

    /// <summary><paramref name="schema"/>, once the table is read and found to state it.</summary>
    internal static string Stated(string schema)
    {
        Component(schema);
        return schema;
    }

    private enum Kind { Object, Array, String, Integer, Number, Boolean, Null }

    /// <summary>One term of a pattern, repeated at least <c>Min</c> times and at most <c>Max</c> (null: any number): a
    /// step or a group.</summary>
    private abstract record Term(int Min, int? Max);

    /// <summary>A step of a pattern: a text's next code point, in one of the ranges <c>Of</c>.</summary>
    private sealed record Step(IReadOnlyList<(int From, int To)> Of, int Min, int? Max) : Term(Min, Max);

    /// <summary>A group of a pattern: the text's next code points, of one of the series <c>Either</c>.</summary>
    private sealed record Group(IReadOnlyList<IReadOnlyList<Term>> Either, int Min, int? Max) : Term(Min, Max);

    /// <summary>The member whose value names the variant of a union a value is.</summary>
    private sealed record Discriminator(string Property, IReadOnlyDictionary<string, int> Mapping);

    /// <summary>Where a value is within the one walked: the member <c>Member</c>, or else the item <c>Item</c>, of the
    /// value at <c>Within</c>; the walked value itself when it is within none.</summary>
    private sealed record Place(Place? Within, string? Member, int Item)
    {
        internal static readonly Place Value = new(null, null, 0);

        internal Place Of(string member) => new(this, member, 0);

        internal Place At(int item) => new(this, null, item);
    }

    /// <summary>What a value must be. A part that is null is one the table does not state.</summary>
    private sealed record Shape
    {
        public string? Ref { get; init; }
        public IReadOnlyList<Kind>? Kinds { get; init; }
        public IReadOnlyList<string>? Recognized { get; init; }
        public IReadOnlyList<JsonElement>? Enum { get; init; }
        public IReadOnlyList<Term>? Pattern { get; init; }
        public int? MinLength { get; init; }
        public int? MaxLength { get; init; }
        public double? Minimum { get; init; }
        public double? Maximum { get; init; }
        public int? MinItems { get; init; }
        public int? MaxItems { get; init; }
        public IReadOnlyList<string>? Required { get; init; }
        public IReadOnlyDictionary<string, Shape>? Members { get; init; }
        public IReadOnlyList<string>? Closed { get; init; }
        public Shape? Items { get; init; }
        public Shape? Values { get; init; }
        public IReadOnlyList<Shape>? OneOf { get; init; }
        public Discriminator? Discriminator { get; init; }
        public IReadOnlyList<Shape>? AllOf { get; init; }
        /// <summary>Sets of members an object does not carry all of.</summary>
        public IReadOnlyList<IReadOnlyList<string>>? NotAll { get; init; }
        public int? MinMembers { get; init; }
        public int? MaxMembers { get; init; }
        /// <summary>What each of an object's members' names must be.</summary>
        public Shape? Names { get; init; }
    }

    private static Dictionary<string, Shape> ParseTable()
    {
        using var table = JsonDocument.Parse(Table);
        var schemas = table.RootElement.GetProperty("schemas").EnumerateObject()
            .ToDictionary(schema => schema.Name, schema => ParseShape(schema.Value), StringComparer.Ordinal);
        if (schemas.Count == 0) throw new InvalidOperationException("The table of what each schema requires holds none.");
        return schemas;
    }

    /// <summary>A shape of the table. A part this does not know is refused, so the walk cannot fall behind the table
    /// unseen.</summary>
    private static Shape ParseShape(JsonElement raw)
    {
        var shape = new Shape();
        foreach (var part in raw.EnumerateObject())
        {
            var value = part.Value;
            shape = part.Name switch
            {
                "ref" => shape with { Ref = Text(value) },
                "kinds" => shape with { Kinds = value.EnumerateArray().Select(ParseKind).ToArray() },
                "recognized" => shape with { Recognized = value.EnumerateArray().Select(Text).ToArray() },
                "enum" => shape with { Enum = value.EnumerateArray().Select(listed => listed.Clone()).ToArray() },
                "pattern" => shape with { Pattern = value.EnumerateArray().Select(ParseTerm).ToArray() },
                "minLength" => shape with { MinLength = value.GetInt32() },
                "maxLength" => shape with { MaxLength = value.GetInt32() },
                "minimum" => shape with { Minimum = value.GetDouble() },
                "maximum" => shape with { Maximum = value.GetDouble() },
                "minItems" => shape with { MinItems = value.GetInt32() },
                "maxItems" => shape with { MaxItems = value.GetInt32() },
                "required" => shape with { Required = value.EnumerateArray().Select(Text).ToArray() },
                "members" => shape with
                {
                    Members = value.EnumerateObject().ToDictionary(member => member.Name, member => ParseShape(member.Value), StringComparer.Ordinal),
                },
                "closed" => shape with { Closed = value.EnumerateArray().Select(Text).ToArray() },
                "items" => shape with { Items = ParseShape(value) },
                "values" => shape with { Values = ParseShape(value) },
                "oneOf" => shape with { OneOf = value.EnumerateArray().Select(ParseShape).ToArray() },
                "discriminator" => shape with
                {
                    Discriminator = new Discriminator(Text(value.GetProperty("property")), value.GetProperty("mapping").EnumerateObject()
                        .ToDictionary(named => named.Name, named => named.Value.GetInt32(), StringComparer.Ordinal)),
                },
                "allOf" => shape with { AllOf = value.EnumerateArray().Select(ParseShape).ToArray() },
                "notAll" => shape with { NotAll = value.EnumerateArray().Select(set => set.EnumerateArray().Select(Text).ToArray()).ToArray() },
                "minMembers" => shape with { MinMembers = value.GetInt32() },
                "maxMembers" => shape with { MaxMembers = value.GetInt32() },
                "names" => shape with { Names = ParseShape(value) },
                _ => throw new InvalidOperationException("A shape states " + part.Name + ", which the walk does not read."),
            };
        }
        return shape;
    }

    private static Kind ParseKind(JsonElement value) => Text(value) switch
    {
        "object" => Kind.Object,
        "array" => Kind.Array,
        "string" => Kind.String,
        "integer" => Kind.Integer,
        "number" => Kind.Number,
        "boolean" => Kind.Boolean,
        "null" => Kind.Null,
        var other => throw new InvalidOperationException(other + " is no kind of value."),
    };

    /// <summary>A term of a pattern: a step or a group, never both. A part this does not know is refused.</summary>
    private static Term ParseTerm(JsonElement value)
    {
        IReadOnlyList<(int From, int To)>? of = null;
        IReadOnlyList<IReadOnlyList<Term>>? either = null;
        int? least = null;
        int? most = null;
        foreach (var part in value.EnumerateObject())
        {
            switch (part.Name)
            {
                case "of":
                    of = part.Value.EnumerateArray().Select(range => (range[0].GetInt32(), range[1].GetInt32())).ToArray();
                    break;
                case "either":
                    either = part.Value.EnumerateArray().Select(series => series.EnumerateArray().Select(ParseTerm).ToArray()).ToArray();
                    break;
                case "min":
                    least = part.Value.GetInt32();
                    break;
                case "max":
                    most = part.Value.GetInt32();
                    break;
                default:
                    throw new InvalidOperationException("A pattern's term states " + part.Name + ", which the walk does not read.");
            }
        }
        var min = least ?? throw new InvalidOperationException("A pattern's term states no min: " + value.GetRawText());
        return (of, either) switch
        {
            ({ } ranges, null) => new Step(ranges, min, most),
            (null, { } alternatives) => new Group(alternatives, min, most),
            _ => throw new InvalidOperationException("A pattern's term is a step or a group: " + value.GetRawText()),
        };
    }

    private static string Text(JsonElement value) => value.GetString() ?? throw new InvalidOperationException("A text is null.");

    private static Shape Component(string name) =>
        Schemas.TryGetValue(name, out var shape) ? shape : throw new InvalidOperationException(name + " is no component schema of the spec.");

    private static Shape Resolved(Shape shape) => shape.Ref is { } reference ? Resolved(Component(reference)) : shape;

    private static string Within(string way, string name) => way.Length == 0 ? name : way + "." + name;

    private static Kind KindOf(JsonElement value) => value.ValueKind switch
    {
        JsonValueKind.Null => Kind.Null,
        JsonValueKind.True or JsonValueKind.False => Kind.Boolean,
        JsonValueKind.Number => Kind.Number,
        JsonValueKind.String => Kind.String,
        JsonValueKind.Array => Kind.Array,
        JsonValueKind.Object => Kind.Object,
        var other => throw new InvalidOperationException("JSON carries no " + other + " value."),
    };

    /// <summary>A number as JSON states it, where one too great for a double is infinite.</summary>
    internal static double NumberOf(JsonElement value) => double.Parse(value.GetRawText(), NumberStyles.Float, CultureInfo.InvariantCulture);

    /// <summary>Whether <paramref name="kinds"/> allow <paramref name="value"/>: none allow any, and an integer is a
    /// number with no fractional part.</summary>
    private static bool Allows(IReadOnlyList<Kind>? kinds, JsonElement value) =>
        kinds is null || kinds.Contains(KindOf(value)) || kinds.Contains(Kind.Integer) && IsInteger(value);

    /// <summary>Whether <paramref name="value"/> is an integer: a number with no fractional part, however it is
    /// written.</summary>
    internal static bool IsInteger(JsonElement value)
    {
        if (value.ValueKind != JsonValueKind.Number) return false;
        var number = NumberOf(value);
        return double.IsFinite(number) && Math.Truncate(number) == number;
    }

    private static bool AllowsNull(IReadOnlyList<Kind>? kinds) => kinds is null || kinds.Contains(Kind.Null);

    /// <summary>Whether <paramref name="count"/> is at least <paramref name="least"/> and at most
    /// <paramref name="most"/>, where each is stated.</summary>
    private static bool Counted(double? least, double count, double? most) =>
        (least is not { } floor || count >= floor) && (most is not { } ceiling || count <= ceiling);

    /// <summary>Whether all of <paramref name="points"/> are of <paramref name="terms"/>. Every way of reading them is
    /// followed at once, as the places it has come to, so neither the depth of the calls nor the ways there are grow with
    /// a text's length.</summary>
    private static bool IsOfPattern(IReadOnlyList<Term> terms, int[] points) =>
        Reached(terms, points, [0]) is [.., var last] && last == points.Length;

    /// <summary>The places among <paramref name="points"/> that <paramref name="terms"/> come to from any of
    /// <paramref name="places"/>. A list of places is in order, each once.</summary>
    private static List<int> Reached(IReadOnlyList<Term> terms, int[] points, List<int> places)
    {
        foreach (var term in terms)
        {
            places = term is Group group ? Repeated(group, points, places) : Stepped((Step)term, points, places);
        }
        return places;
    }

    /// <summary>The places <paramref name="step"/> comes to from any of <paramref name="places"/>.</summary>
    private static List<int> Stepped(Step step, int[] points, List<int> places)
    {
        List<int> after = [];
        // Where the points the step holds, from the last place on, have been read to.
        var end = 0;
        foreach (var place in places)
        {
            var most = step.Max is { } max ? Math.Min(points.Length, place + max) : points.Length;
            end = Math.Max(end, place);
            while (end < most && step.Of.Any(range => range.From <= points[end] && points[end] <= range.To)) end++;
            for (var next = Math.Max(place + step.Min, after is [.., var last] ? last + 1 : 0); next <= end; next++) after.Add(next);
        }
        return after;
    }

    /// <summary>The places <paramref name="group"/> comes to from any of <paramref name="places"/>, repeated as often as
    /// it may be: a repetition past its <c>Min</c> that comes to no new place adds none.</summary>
    private static List<int> Repeated(Group group, int[] points, List<int> places)
    {
        List<int> Once(List<int> from) => [.. new SortedSet<int>(group.Either.SelectMany(series => Reached(series, points, from)))];
        for (var count = 0; count < group.Min; count++) places = Once(places);
        var after = new SortedSet<int>(places);
        for (var count = group.Min; places.Count > 0 && (group.Max is not { } most || count < most); count++)
        {
            places = Once(places).FindAll(after.Add);
        }
        return [.. after];
    }

    /// <summary>Whether <paramref name="value"/> is one of the shape's values, a text is of its pattern and has as many
    /// code points as it allows, a number is within its bounds, and an array has as many items and an object as many
    /// members as it allows.</summary>
    private static bool IsAsStated(Shape shape, JsonElement value)
    {
        if (shape.Enum is { } listed && !listed.Any(one => JsonElement.DeepEquals(one, value))) return false;
        switch (value.ValueKind)
        {
            case JsonValueKind.String:
                var points = Text(value).EnumerateRunes().Select(rune => rune.Value).ToArray();
                return Counted(shape.MinLength, points.Length, shape.MaxLength)
                    && (shape.Pattern is not { } pattern || IsOfPattern(pattern, points));
            case JsonValueKind.Number:
                return Counted(shape.Minimum, NumberOf(value), shape.Maximum);
            case JsonValueKind.Array:
                return Counted(shape.MinItems, value.GetArrayLength(), shape.MaxItems);
            case JsonValueKind.Object:
                return Counted(shape.MinMembers, value.EnumerateObject().Select(member => member.Name).Distinct(StringComparer.Ordinal).Count(), shape.MaxMembers);
            default:
                return true;
        }
    }

    /// <summary>The first fault <paramref name="value"/> has as a value of <paramref name="shape"/>, from
    /// <paramref name="way"/>. Each member a reader reads as absent is added to <paramref name="unread"/>, by its place
    /// from <paramref name="at"/>, the value's own.</summary>
    private static Fault? FaultAt(Shape shape, JsonElement value, string way, Place at, List<Place> unread)
    {
        var own = Resolved(shape);
        if (!Allows(own.Kinds, value) || !IsAsStated(own, value)) return At(way, FrameRefusalReason.Malformed);
        if (value.ValueKind == JsonValueKind.Object && FaultOfMembers(own, value, way, at, unread) is { } inMembers) return inMembers;
        if (value.ValueKind == JsonValueKind.Array && own.Items is { } items)
        {
            var index = 0;
            foreach (var item in value.EnumerateArray())
            {
                if (FaultAt(items, item, way, at.At(index++), unread) is { } inItem) return inItem;
            }
        }
        if (own.OneOf is { } variants && FaultOfOneOf(variants, own.Discriminator, value, way, at, unread) is { } inVariant) return inVariant;
        if (own.AllOf is { } parts)
        {
            foreach (var part in parts)
            {
                if (FaultAt(part, value, way, at, unread) is { } inPart) return inPart;
            }
        }
        return null;
    }

    /// <summary>Whether a reader reads <paramref name="held"/>, a member of shape <paramref name="shape"/>, as absent: a
    /// text none of the shape's recognized ones.</summary>
    private static bool IsUnrecognized(Shape shape, JsonElement held) =>
        Resolved(shape).Recognized is { } recognized && held.ValueKind == JsonValueKind.String
        && !recognized.Contains(Text(held), StringComparer.Ordinal);

    /// <summary><paramref name="value"/> without the member at each of <paramref name="unread"/>.</summary>
    private static JsonElement Without(JsonElement value, List<Place> unread)
    {
        var read = JsonNode.Parse(value.GetRawText()) ?? throw new InvalidOperationException("A value with members is null.");
        foreach (var place in unread)
        {
            var within = place.Within ?? throw new InvalidOperationException("A member is within no value.");
            var member = place.Member ?? throw new InvalidOperationException("An item is read as absent.");
            NodeAt(read, within).AsObject().Remove(member);
        }
        return JsonSerializer.SerializeToElement(read);
    }

    private static JsonNode NodeAt(JsonNode value, Place place) =>
        (place.Within is not { } within ? value
            : place.Member is { } member ? NodeAt(value, within)[member]
            : NodeAt(value, within)[place.Item])
        ?? throw new InvalidOperationException("A place holds no value.");

    /// <summary>The first fault of an object in the members the shape requires, in what its members are, in the
    /// members it may not carry, in its members' names, in the sets of members it may not carry all of, and in its
    /// values. A member that holds a text none of its recognized ones is no fault:
    /// it is unread.</summary>
    private static Fault? FaultOfMembers(Shape shape, JsonElement value, string way, Place at, List<Place> unread)
    {
        if (shape.Required is { } required)
        {
            foreach (var name in required)
            {
                if (!value.TryGetProperty(name, out var held)
                    || (held.ValueKind == JsonValueKind.Null && shape.Members is { } stated && stated.TryGetValue(name, out var member)
                        && !AllowsNull(Resolved(member).Kinds)))
                {
                    return At(Within(way, name), FrameRefusalReason.Lacks);
                }
            }
        }
        if (shape.Members is { } members)
        {
            foreach (var (name, member) in members.OrderBy(pair => pair.Key, CodePoints.Order))
            {
                if (!value.TryGetProperty(name, out var held)) continue;
                if (IsUnrecognized(member, held))
                {
                    unread.Add(at.Of(name));
                    continue;
                }
                if (FaultAt(member, held, Within(way, name), at.Of(name), unread) is { } inMember) return inMember;
            }
        }
        var names = value.EnumerateObject().Select(property => property.Name).Order(CodePoints.Order).ToArray();
        if (shape.Closed is { } closed && names.FirstOrDefault(name => !closed.Contains(name, StringComparer.Ordinal)) is { } unnamed)
        {
            return At(Within(way, unnamed), FrameRefusalReason.Malformed);
        }
        if (shape.Names is { } named
            && names.FirstOrDefault(name => FaultAt(named, JsonSerializer.SerializeToElement(name), "", Place.Value, []) is not null) is { } misnamed)
        {
            return At(Within(way, misnamed), FrameRefusalReason.Malformed);
        }
        if (shape.NotAll is { } notAll && notAll.Any(set => set.All(name => value.TryGetProperty(name, out _))))
        {
            return At(way, FrameRefusalReason.Malformed);
        }
        if (shape.Values is { } values)
        {
            foreach (var name in names)
            {
                if (FaultAt(values, value.GetProperty(name), way, at.Of(name), unread) is { } inValue) return inValue;
            }
        }
        return null;
    }

    /// <summary>The fault <paramref name="value"/> has as one of a union's <paramref name="variants"/>: the variant its
    /// discriminator names, or else each variant whose kinds allow it. None when one of them has none, and what that one
    /// leaves unread is unread; the first one's when each has one; and a value no variant allows is malformed.</summary>
    private static Fault? FaultOfOneOf(IReadOnlyList<Shape> variants, Discriminator? discriminator, JsonElement value, string way,
        Place at, List<Place> unread)
    {
        IReadOnlyList<Shape> candidates = variants.Where(variant => Allows(Resolved(variant).Kinds, value)).ToArray();
        if (value.ValueKind == JsonValueKind.Object && discriminator is not null
            && value.TryGetProperty(discriminator.Property, out var named) && named.ValueKind == JsonValueKind.String
            && named.GetString() is { } variantName && discriminator.Mapping.TryGetValue(variantName, out var variantAt)
            && variantAt >= 0 && variantAt < variants.Count)
        {
            candidates = [variants[variantAt]];
        }
        if (candidates.Count == 0) return At(way, FrameRefusalReason.Malformed);
        Fault? first = null;
        foreach (var candidate in candidates)
        {
            var unreadByIt = new List<Place>();
            if (FaultAt(candidate, value, way, at, unreadByIt) is not { } fault)
            {
                unread.AddRange(unreadByIt);
                return null;
            }
            if (first is null) first = fault;
        }
        return first;
    }
}
