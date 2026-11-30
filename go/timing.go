package xynolog

// A timing record is stated by whoever makes what keeps it, from
// DefaultClientTiming() or DefaultTransportTiming() or of its own. Go has no
// required field, so a member left out is a zero one, and Protocol's timing
// table holds every wait, count and budget member at least 1: a maker refuses
// a record with any member zero, naming each.

import (
	"fmt"
	"reflect"
	"strings"
)

// Refused is why a maker refuses t: the members it leaves zero. Nil for a
// record with none.
func (t ClientTiming) Refused() error { return refusedZero(t) }

// Refused is why a maker refuses t: the members it leaves zero. Nil for a
// record with none.
func (t TransportTiming) Refused() error { return refusedZero(t) }

func refusedZero(record any) error {
	value := reflect.ValueOf(record)
	name := value.Type().Name()
	zero := zeroMembers(value, name)
	if len(zero) == 0 {
		return nil
	}
	return fmt.Errorf("a xynolog.%s that leaves %s zero states no wait for it: build it from xynolog.Default%s()", name, strings.Join(zero, ", "), name)
}

// zeroMembers is each member of value, a struct, that is zero, named from
// path; a member that is a struct, a retry budget, by each of its own.
func zeroMembers(value reflect.Value, path string) []string {
	var zero []string
	for i := range value.NumField() {
		member, name := value.Field(i), path+"."+value.Type().Field(i).Name
		if member.Kind() == reflect.Struct {
			zero = append(zero, zeroMembers(member, name)...)
		} else if member.IsZero() {
			zero = append(zero, name)
		}
	}
	return zero
}
