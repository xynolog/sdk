// Package required holds a JSON value to what its type requires of it, which
// Go's decoding does not: it refuses no member that is missing, and fills it
// with its zero value. Every SDK holds what it reads to the same table
// before it decodes it, and names the first fault it finds the same way.
//
// What a type of package api requires is its schema's, read from the spec
// (schemas_gen.json, which codegen/lib/required writes by
// the rules of codegen/lib/required/shape.ml), and the type is found
// there by its name, which is its schema's. What any other type requires is
// read from it: a struct is an object, and requires each member it writes
// without omitempty, which may be null where it is a pointer, an interface
// or raw JSON; a slice is an array, a map an object, and each holds what its
// items' type requires; a string, a bool, an integer and a float are each
// that kind of value.
package required

import (
	"bytes"
	_ "embed"
	"encoding/json"
	"fmt"
	"io"
	"maps"
	"math"
	"reflect"
	"slices"
	"sort"
	"strconv"
	"strings"
	"sync"

	"github.com/xynolog/sdk/go/api"
)

// shape is what a value must be: codegen/lib/required/shape.ml states
// what each part means.
type shape struct {
	Ref   string   `json:"ref"`
	Kinds []string `json:"kinds"`
	// Recognized is, of an object's member, the texts a reader reads it as:
	// one that holds a text none of them is left out of what it reads.
	Recognized []string          `json:"recognized"`
	Enum       []any             `json:"enum"`
	Pattern    []term            `json:"pattern"`
	MinLength  *int              `json:"minLength"`
	MaxLength  *int              `json:"maxLength"`
	Minimum    *float64          `json:"minimum"`
	Maximum    *float64          `json:"maximum"`
	MinItems   *int              `json:"minItems"`
	MaxItems   *int              `json:"maxItems"`
	Required   []string          `json:"required"`
	Members    map[string]*shape `json:"members"`
	// Closed is nil for an object that may carry any member, and empty for
	// one that may carry none.
	Closed        []string       `json:"closed"`
	Items         *shape         `json:"items"`
	Values        *shape         `json:"values"`
	OneOf         []*shape       `json:"oneOf"`
	Discriminator *discriminator `json:"discriminator"`
	AllOf         []*shape       `json:"allOf"`
	// NotAll is sets of members an object does not carry all of.
	NotAll     [][]string `json:"notAll"`
	MinMembers *int       `json:"minMembers"`
	MaxMembers *int       `json:"maxMembers"`
	// Names is what each of an object's members' names must be.
	Names *shape `json:"names"`
}

// term is one term of a pattern, repeated at least Min times and at most Max
// (nil: any number): a step, a text's next code point in one of the ranges
// Of; or a group, the text's next code points one of the series Either.
type term struct {
	Of     [][2]rune
	Either [][]term
	Min    int
	Max    *int
}

// UnmarshalJSON reads a term as codegen/lib/required writes it: a step or a
// group, never both, and no part this reader does not know.
func (t *term) UnmarshalJSON(source []byte) error {
	var stated struct {
		Of     *[][2]rune `json:"of"`
		Either *[][]term  `json:"either"`
		Min    int        `json:"min"`
		Max    *int       `json:"max"`
	}
	decoder := json.NewDecoder(bytes.NewReader(source))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&stated); err != nil {
		return err
	}
	if (stated.Of == nil) == (stated.Either == nil) {
		return fmt.Errorf("a pattern's term is a step or a group: %s", source)
	}
	*t = term{Min: stated.Min, Max: stated.Max}
	if stated.Of != nil {
		t.Of = *stated.Of
	} else {
		t.Either = *stated.Either
	}
	return nil
}

// holds is whether point is in one of a step's ranges.
func (t term) holds(point rune) bool {
	return slices.ContainsFunc(t.Of, func(r [2]rune) bool { return r[0] <= point && point <= r[1] })
}

// discriminator is the member whose value names the variant a union is.
type discriminator struct {
	Property string         `json:"property"`
	Mapping  map[string]int `json:"mapping"`
}

//go:embed schemas_gen.json
var generatedTable []byte

// schemas is what each component schema of the spec requires, by its name.
var schemas = sync.OnceValue(func() map[string]*shape {
	return readSchemas(generatedTable)
})

// readSchemas refuses a malformed generated table instead of silently using no
// schemas, and a part of a shape this reader does not know instead of reading
// the shape without it.
func readSchemas(source []byte) map[string]*shape {
	var table struct {
		Comment string            `json:"$comment"`
		Schemas map[string]*shape `json:"schemas"`
	}
	decoder := json.NewDecoder(bytes.NewReader(source))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&table); err != nil {
		panic("schemas_gen.json is not what codegen/lib/required writes: " + err.Error())
	}
	return table.Schemas
}

var (
	apiPackage = reflect.TypeFor[api.ResourceId]().PkgPath()
	rawMessage = reflect.TypeFor[json.RawMessage]()
	byteSlice  = reflect.TypeFor[[]byte]()
	// byType is the shape of each type read from the type, once.
	byType sync.Map
)

// Within is fault as a fault of the value that holds the faulty value as its
// member name: a fault of that value itself is at name.
func Within(fault api.Fault, name string) api.Fault {
	if fault.Member == "" {
		return api.Fault{Member: name, Reason: fault.Reason}
	}
	return api.Fault{Member: name + "." + fault.Member, Reason: fault.Reason}
}

// Undecoded is the fault of a value Go's decoding refuses that has no fault
// the table states: the value itself is malformed.
var Undecoded = api.Fault{Reason: api.FrameRefusalReasonMalformed}

// shapeOf is what a value of generated must be.
func shapeOf(generated reflect.Type) *shape {
	return shapeAmong(generated, map[reflect.Type]*shape{})
}

// shapeAmong is shapeOf, where building is each type whose shape is being
// read: a type that holds itself reads the one being filled.
func shapeAmong(generated reflect.Type, building map[reflect.Type]*shape) *shape {
	if generated.Kind() == reflect.Pointer {
		// Null, or what it points to.
		return &shape{OneOf: []*shape{{Kinds: []string{"null"}}, shapeAmong(generated.Elem(), building)}}
	}
	if _, named := schemas()[generated.Name()]; named && generated.PkgPath() == apiPackage {
		return &shape{Ref: generated.Name()}
	}
	if read, ok := byType.Load(generated); ok {
		return read.(*shape)
	}
	if read, ok := building[generated]; ok {
		return read
	}
	read := &shape{Kinds: kindsOf(generated)}
	building[generated] = read
	switch generated.Kind() {
	case reflect.Struct:
		read.Members = map[string]*shape{}
		for i := range generated.NumField() {
			field := generated.Field(i)
			name, options, _ := strings.Cut(field.Tag.Get("json"), ",")
			if name == "" || name == "-" {
				continue
			}
			read.Members[name] = shapeAmong(field.Type, building)
			if !slices.Contains(strings.Split(options, ","), "omitempty") {
				read.Required = append(read.Required, name)
			}
		}
	case reflect.Slice, reflect.Array:
		if generated != rawMessage && generated != byteSlice {
			read.Items = shapeAmong(generated.Elem(), building)
		}
	case reflect.Map:
		read.Values = shapeAmong(generated.Elem(), building)
	}
	stored, _ := byType.LoadOrStore(generated, read)
	return stored.(*shape)
}

// kindsOf is the kinds of value a type that is no type of package api's is
// read from; none for one read from any. Bytes are read from a string, which
// encoding/json decodes as base64.
func kindsOf(generated reflect.Type) []string {
	if generated == rawMessage {
		return nil
	}
	if generated == byteSlice {
		return []string{"string"}
	}
	switch generated.Kind() {
	case reflect.Struct, reflect.Map:
		return []string{"object"}
	case reflect.Slice, reflect.Array:
		return []string{"array"}
	case reflect.String:
		return []string{"string"}
	case reflect.Bool:
		return []string{"boolean"}
	case reflect.Int, reflect.Int8, reflect.Int16, reflect.Int32, reflect.Int64,
		reflect.Uint, reflect.Uint8, reflect.Uint16, reflect.Uint32, reflect.Uint64:
		return []string{"integer"}
	case reflect.Float32, reflect.Float64:
		return []string{"number"}
	default:
		return nil
	}
}

// IsShape is whether generated is a shape of the protocol, as every SDK's
// cache persister takes its values: a type of package api's that the table
// holds, a slice of one, or a text, a number or a boolean.
func IsShape(generated reflect.Type) bool {
	if generated.PkgPath() == apiPackage {
		_, named := schemas()[generated.Name()]
		return named
	}
	if generated.PkgPath() != "" {
		return false
	}
	switch generated.Kind() {
	case reflect.Slice:
		return generated != byteSlice && IsShape(generated.Elem())
	case reflect.String, reflect.Bool, reflect.Float32, reflect.Float64,
		reflect.Int, reflect.Int8, reflect.Int16, reflect.Int32, reflect.Int64,
		reflect.Uint, reflect.Uint8, reflect.Uint16, reflect.Uint32, reflect.Uint64:
		return true
	default:
		return false
	}
}

// Read is payload as a reader of generated reads it, by the rules every SDK
// reads the table by: the JSON it decodes, which is payload without each
// member it leaves out; or, true, payload's first fault. Payload that is not
// JSON is given as it is, with no fault, for whatever decodes it to say so.
func Read(payload []byte, generated reflect.Type) ([]byte, api.Fault, bool) {
	value, isJSON := decoded(payload)
	if !isJSON {
		return payload, api.Fault{}, false
	}
	return readOf(shapeOf(generated), payload, value)
}

// decoded is payload decoded as a value is held to a shape, and true; false
// when payload is not JSON. A number is a float64: one whose text rounds past
// the greatest finite double is the infinity it rounds to, where
// encoding/json refuses the whole text.
func decoded(payload []byte) (any, bool) {
	decoder := json.NewDecoder(bytes.NewReader(payload))
	decoder.UseNumber()
	var value any
	if decoder.Decode(&value) != nil {
		return nil, false
	}
	if _, err := decoder.Token(); err != io.EOF {
		return nil, false
	}
	return doubles(value), true
}

// doubles is value, decoded with each number as its text, with each number
// as the double its text rounds to.
func doubles(value any) any {
	switch held := value.(type) {
	case json.Number:
		// The decoder took the text for a number, so the one refusal
		// ParseFloat gives is ErrRange, beside the infinity it rounds to.
		double, _ := strconv.ParseFloat(held.String(), 64)
		return double
	case map[string]any:
		for name, member := range held {
			held[name] = doubles(member)
		}
	case []any:
		for at, item := range held {
			held[at] = doubles(item)
		}
	}
	return value
}

// PastDouble is the way from way to the first number payload holds, in the
// order its text holds them, whose text rounds past the greatest finite
// double, to an infinity, and true; false when it holds none. The way names
// each member the number is within, joined by dots, an array adding no step.
// Payload is one JSON value.
func PastDouble(payload []byte, way string) (string, bool) {
	decoder := json.NewDecoder(bytes.NewReader(payload))
	decoder.UseNumber()
	// open is each object and array the next token is within, innermost last.
	type container struct {
		way        string
		object     bool
		awaitsName bool
		// name is, in an object, the name of the member whose value is next.
		name string
	}
	var open []container
	for {
		token, err := decoder.Token()
		if err == io.EOF {
			return "", false
		}
		if err != nil {
			panic(fmt.Sprintf("PastDouble is given what is not JSON: %v", err))
		}
		at := way
		if n := len(open); n > 0 {
			top := &open[n-1]
			if delim, isDelim := token.(json.Delim); isDelim && (delim == '}' || delim == ']') {
				open = open[:n-1]
				continue
			}
			switch {
			case top.object && top.awaitsName:
				top.name, top.awaitsName = token.(string), false
				continue
			case top.object:
				at = within(top.way, top.name)
				top.awaitsName = true
			default:
				at = top.way
			}
		}
		switch held := token.(type) {
		case json.Delim:
			open = append(open, container{way: at, object: held == '{', awaitsName: held == '{'})
		case json.Number:
			if double, _ := strconv.ParseFloat(held.String(), 64); math.IsInf(double, 0) {
				return at, true
			}
		}
	}
}

// NotJSON is why text, received or stored, is no JSON, or nil when it is one
// JSON value: encoding/json's syntax error, which refuses a raw character
// below U+0020 in a string, or the first number whose text rounds past the
// greatest finite double, wherever text holds it.
func NotJSON(text []byte) error {
	var value json.RawMessage
	if err := json.Unmarshal(text, &value); err != nil {
		return err
	}
	if way, past := PastDouble(text, ""); past {
		return fmt.Errorf("the number at %q rounds past the greatest finite double", way)
	}
	return nil
}

// ReadNamed is Read of payload as the schema of that name reads it: one the
// SDK reads by its name, whose type is no type of package api's. A name the
// table does not hold is a fault of the SDK's, which panics.
func ReadNamed(payload []byte, name string) ([]byte, api.Fault, bool) {
	if _, named := schemas()[name]; !named {
		panic("schemas_gen.json holds no schema " + name)
	}
	value, isJSON := decoded(payload)
	if !isJSON {
		return payload, api.Fault{}, false
	}
	return readOf(&shape{Ref: name}, payload, value)
}

// readOf is payload, which decodes to value, as a reader of s reads it.
func readOf(s *shape, payload []byte, value any) ([]byte, api.Fault, bool) {
	fault, left, faulty := faultOf(s, value, "")
	if faulty {
		return nil, fault, true
	}
	for _, member := range left {
		var refused error
		if payload, refused = without(payload, member); refused != nil {
			return nil, Undecoded, true
		}
	}
	return payload, api.Fault{}, false
}

// Carries is whether payload is JSON with no fault as a value of generated.
func Carries(payload []byte, generated reflect.Type) bool {
	value, isJSON := decoded(payload)
	if !isJSON {
		return false
	}
	_, _, faulty := faultOf(shapeOf(generated), value, "")
	return !faulty
}

// ReadAs is payload read as T, and whether it is one: JSON (NotJSON) with no
// fault as a T, which Go's decoding reads as Read gives it.
func ReadAs[T any](payload []byte) (T, bool) {
	var value T
	if NotJSON(payload) != nil {
		return value, false
	}
	read, _, faulty := Read(payload, reflect.TypeFor[T]())
	if faulty || json.Unmarshal(read, &value) != nil {
		return value, false
	}
	return value, true
}

// ReadFramePayload is Read of a frame's payload as its type reads it: what a
// gateway stamps on a payload (a member whose name begins `_`) that a value of
// generated does not name is the bus's, not the payload's, and is left out
// before the payload is held to its shape. What is read keeps it.
func ReadFramePayload(payload []byte, generated reflect.Type) ([]byte, api.Fault, bool) {
	value, isJSON := decoded(payload)
	if !isJSON {
		return payload, api.Fault{}, false
	}
	read := shapeOf(generated)
	return readOf(read, payload, unstamped(read, value))
}

// ReadFramePayloadAs is ReadAs of a frame's payload, read as
// ReadFramePayload reads it.
func ReadFramePayloadAs[T any](payload []byte) (T, bool) {
	var value T
	read, _, faulty := ReadFramePayload(payload, reflect.TypeFor[T]())
	if faulty || json.Unmarshal(read, &value) != nil {
		return value, false
	}
	return value, true
}

// unread is a member a reader leaves out of what it reads: its way from the
// value read, by the name of each member and the index of each item it is
// within, and its own name last.
type unread []any

// under is each of left, as within the member or the item at.
func under(at any, left []unread) []unread {
	moved := make([]unread, len(left))
	for i, member := range left {
		moved[i] = append(unread{at}, member...)
	}
	return moved
}

// without is the JSON value raw without member, which it holds: only the
// objects and arrays member is within are written again, and every other
// value is kept as raw states it.
func without(raw []byte, member unread) ([]byte, error) {
	switch at := member[0].(type) {
	case string:
		var object map[string]json.RawMessage
		if err := json.Unmarshal(raw, &object); err != nil {
			return nil, err
		}
		if len(member) == 1 {
			delete(object, at)
		} else {
			held, err := without(object[at], member[1:])
			if err != nil {
				return nil, err
			}
			object[at] = held
		}
		return json.Marshal(object)
	case int:
		var items []json.RawMessage
		if err := json.Unmarshal(raw, &items); err != nil {
			return nil, err
		}
		held, err := without(items[at], member[1:])
		if err != nil {
			return nil, err
		}
		items[at] = held
		return json.Marshal(items)
	default:
		panic(fmt.Sprintf("%v is neither a member's name nor an item's index", at))
	}
}

// unrecognized is whether held is a text a reader of s reads as absent: one
// none of the texts s recognizes, where it recognizes any.
func unrecognized(s *shape, held any) bool {
	recognized := resolved(s).Recognized
	text, isText := held.(string)
	return recognized != nil && isText && !slices.Contains(recognized, text)
}

// unstamped is value without the members whose names begin `_` that s names
// nowhere: not as its own, nor as a variant's or a part's.
func unstamped(s *shape, value any) any {
	object, isObject := value.(map[string]any)
	if !isObject {
		return value
	}
	named := map[string]bool{}
	nameMembers(s, named)
	kept := make(map[string]any, len(object))
	for name, held := range object {
		if !strings.HasPrefix(name, "_") || named[name] {
			kept[name] = held
		}
	}
	return kept
}

// nameMembers adds to named each member s describes, and each its variants
// and parts describe.
func nameMembers(s *shape, named map[string]bool) {
	s = resolved(s)
	for name := range s.Members {
		named[name] = true
	}
	for _, variant := range s.OneOf {
		nameMembers(variant, named)
	}
	for _, part := range s.AllOf {
		nameMembers(part, named)
	}
}

// within is way, then name.
func within(way, name string) string {
	if way == "" {
		return name
	}
	return way + "." + name
}

// resolved is s, or the component it refers to.
func resolved(s *shape) *shape {
	for s.Ref != "" {
		s = schemas()[s.Ref]
	}
	return s
}

// allowsNull is whether a value of s may be null.
func allowsNull(s *shape) bool {
	kinds := resolved(s).Kinds
	return kinds == nil || slices.Contains(kinds, "null")
}

// allows is whether kinds allow value: none allow any, and a number allows
// an integer, which is a number with no fractional part.
func allows(kinds []string, value any) bool {
	if kinds == nil {
		return true
	}
	kind := kindOf(value)
	if slices.Contains(kinds, kind) {
		return true
	}
	number, isNumber := value.(float64)
	return isNumber && slices.Contains(kinds, "integer") && number == math.Trunc(number)
}

// faultOf is the first fault value has as a value of s, from way; or, with
// none, each member a reader leaves out of it.
func faultOf(s *shape, value any, way string) (api.Fault, []unread, bool) {
	s = resolved(s)
	if !allows(s.Kinds, value) || !isOneOf(s.Enum, value) || !inBounds(s, value) {
		return api.Fault{Member: way, Reason: api.FrameRefusalReasonMalformed}, nil, true
	}
	var left []unread
	if object, isObject := value.(map[string]any); isObject {
		for _, name := range s.Required {
			held, has := object[name]
			if !has || (held == nil && !allowsNull(memberShape(s, name))) {
				return api.Fault{Member: within(way, name), Reason: api.FrameRefusalReasonLacks}, nil, true
			}
		}
		for _, name := range sortedKeys(s.Members) {
			held, has := object[name]
			if !has {
				continue
			}
			if unrecognized(s.Members[name], held) {
				left = append(left, unread{name})
				continue
			}
			fault, inner, faulty := faultOf(s.Members[name], held, within(way, name))
			if faulty {
				return fault, nil, true
			}
			left = append(left, under(name, inner)...)
		}
		if s.Closed != nil {
			for _, name := range sortedKeys(object) {
				if !slices.Contains(s.Closed, name) {
					return api.Fault{Member: within(way, name), Reason: api.FrameRefusalReasonMalformed}, nil, true
				}
			}
		}
		if s.Names != nil {
			for _, name := range sortedKeys(object) {
				if _, _, faulty := faultOf(s.Names, name, ""); faulty {
					return api.Fault{Member: within(way, name), Reason: api.FrameRefusalReasonMalformed}, nil, true
				}
			}
		}
		for _, set := range s.NotAll {
			if !slices.ContainsFunc(set, func(name string) bool { _, has := object[name]; return !has }) {
				return api.Fault{Member: way, Reason: api.FrameRefusalReasonMalformed}, nil, true
			}
		}
		if s.Values != nil {
			for _, key := range sortedKeys(object) {
				fault, inner, faulty := faultOf(s.Values, object[key], way)
				if faulty {
					return fault, nil, true
				}
				left = append(left, under(key, inner)...)
			}
		}
	}
	if items, isArray := value.([]any); isArray && s.Items != nil {
		for at, item := range items {
			fault, inner, faulty := faultOf(s.Items, item, way)
			if faulty {
				return fault, nil, true
			}
			left = append(left, under(at, inner)...)
		}
	}
	if len(s.OneOf) > 0 {
		fault, inner, faulty := faultOfOneOf(s, value, way)
		if faulty {
			return fault, nil, true
		}
		left = append(left, inner...)
	}
	for _, part := range s.AllOf {
		fault, inner, faulty := faultOf(part, value, way)
		if faulty {
			return fault, nil, true
		}
		left = append(left, inner...)
	}
	return api.Fault{}, left, false
}

// isOneOf is whether value is one of values, where there are any: a number
// is one equal to it in value.
func isOneOf(values []any, value any) bool {
	return values == nil || slices.Contains(values, value)
}

// inBounds is whether a text is of s's pattern and has as many code points as
// s allows, a number is within s's bounds, and an array has as many items and
// an object as many members as s allows.
func inBounds(s *shape, value any) bool {
	switch held := value.(type) {
	case string:
		points := []rune(held)
		return counted(s.MinLength, len(points), s.MaxLength) &&
			(s.Pattern == nil || isOfPattern(s.Pattern, points))
	case float64:
		return (s.Minimum == nil || held >= *s.Minimum) && (s.Maximum == nil || held <= *s.Maximum)
	case []any:
		return counted(s.MinItems, len(held), s.MaxItems)
	case map[string]any:
		return counted(s.MinMembers, len(held), s.MaxMembers)
	default:
		return true
	}
}

// counted is whether count is at least least and at most most, where each is
// stated.
func counted(least *int, count int, most *int) bool {
	return (least == nil || count >= *least) && (most == nil || count <= *most)
}

// isOfPattern is whether all of points are of terms. Every way of reading
// them is followed at once, as the places it has come to, so neither the depth
// of the calls nor the ways there are grow with a text's length.
func isOfPattern(terms []term, points []rune) bool {
	places := reached(terms, points, []int{0})
	return len(places) > 0 && places[len(places)-1] == len(points)
}

// reached is the places among points that terms come to from any of places. A
// list of places is in order, each once.
func reached(terms []term, points []rune, places []int) []int {
	for _, one := range terms {
		if one.Either != nil {
			places = repeated(one, points, places)
		} else {
			places = stepped(one, points, places)
		}
	}
	return places
}

// stepped is the places step comes to from any of places.
func stepped(step term, points []rune, places []int) []int {
	var after []int
	// end is where the points the step holds, from the last place on, have been
	// read to, and next the first place not yet in after.
	end, next := 0, 0
	for _, place := range places {
		most := len(points)
		if step.Max != nil {
			most = min(most, place+*step.Max)
		}
		end = max(end, place)
		for end < most && step.holds(points[end]) {
			end++
		}
		for next = max(next, place+step.Min); next <= end; next++ {
			after = append(after, next)
		}
	}
	return after
}

// repeated is the places group comes to from any of places, repeated as often
// as it may be: a repetition past its Min that comes to no new place adds none.
func repeated(group term, points []rune, places []int) []int {
	once := func(places []int) []int {
		var after []int
		for _, series := range group.Either {
			after = append(after, reached(series, points, places)...)
		}
		slices.Sort(after)
		return slices.Compact(after)
	}
	for range group.Min {
		places = once(places)
	}
	after := map[int]struct{}{}
	for _, place := range places {
		after[place] = struct{}{}
	}
	for count := group.Min; len(places) > 0 && (group.Max == nil || count < *group.Max); count++ {
		var added []int
		for _, place := range once(places) {
			if _, has := after[place]; !has {
				after[place] = struct{}{}
				added = append(added, place)
			}
		}
		places = added
	}
	return slices.Sorted(maps.Keys(after))
}

// memberShape is what s's member name must be: any, where s does not say.
func memberShape(s *shape, name string) *shape {
	if member, described := s.Members[name]; described {
		return member
	}
	return &shape{}
}

// faultOfOneOf is the fault value has as one of the variants of s: the
// variant its discriminator names, or else each variant whose kinds allow
// it. None when one of them has none, with what a reader leaves out of the
// value as that one; the first one's when each has one; and a value no
// variant allows is malformed.
func faultOfOneOf(s *shape, value any, way string) (api.Fault, []unread, bool) {
	var candidates []*shape
	for _, one := range s.OneOf {
		if allows(resolved(one).Kinds, value) {
			candidates = append(candidates, one)
		}
	}
	if object, isObject := value.(map[string]any); isObject && s.Discriminator != nil {
		if named, isText := object[s.Discriminator.Property].(string); isText {
			if at, mapped := s.Discriminator.Mapping[named]; mapped {
				candidates = []*shape{s.OneOf[at]}
			}
		}
	}
	if len(candidates) == 0 {
		return api.Fault{Member: way, Reason: api.FrameRefusalReasonMalformed}, nil, true
	}
	var first api.Fault
	for i, candidate := range candidates {
		fault, left, faulty := faultOf(candidate, value, way)
		if !faulty {
			return api.Fault{}, left, false
		}
		if i == 0 {
			first = fault
		}
	}
	return first, nil, true
}

// kindOf is the kind of a decoded JSON value, as a schema names it.
func kindOf(value any) string {
	switch value.(type) {
	case map[string]any:
		return "object"
	case []any:
		return "array"
	case string:
		return "string"
	case float64:
		return "number"
	case bool:
		return "boolean"
	default:
		return "null"
	}
}

func sortedKeys[V any](m map[string]V) []string {
	keys := make([]string, 0, len(m))
	for key := range m {
		keys = append(keys, key)
	}
	sort.Strings(keys)
	return keys
}
