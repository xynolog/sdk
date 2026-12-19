package api_test

import "testing"

func TestEachFaultIsSaidInTheWordsOfProtocolsTable(t *testing.T) {
	for _, row := range faultSaidRows {
		if said := row.fault.String(); said != row.said {
			t.Errorf("a fault is said %q, not %q", said, row.said)
		}
	}
}
