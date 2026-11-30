package xynolog

// A timing record is stated by whoever makes what keeps it, from
// DefaultClientTiming() or DefaultTransportTiming() or of its own. Go has no
// required field, so the zero record is what a record left out is: every
// wait zero, which is no deadline. A maker refuses it.

import "fmt"

// Refused is why a maker refuses t: the zero record states no wait at all.
// Nil for any other.
func (t ClientTiming) Refused() error { return refusedWhen(t == ClientTiming{}, "ClientTiming") }

// Refused is why a maker refuses t: the zero record states no wait at all.
// Nil for any other.
func (t TransportTiming) Refused() error {
	return refusedWhen(t == TransportTiming{}, "TransportTiming")
}

func refusedWhen(zero bool, record string) error {
	if !zero {
		return nil
	}
	return fmt.Errorf("a zero xynolog.%s states no wait at all: build it from xynolog.Default%s()", record, record)
}
