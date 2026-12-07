package xynolog_test

import (
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// The state home, as every program that finds tokens.json computes it
// (sign-in-store/cases.json, read through protocoldata).
func TestTheStateHomeIsTheTables(t *testing.T) {
	cases := protocoldata.LoadSignInStoreCases(protocolroot.Root).Cases
	if len(cases) == 0 {
		t.Fatal("the table states no cases: this test would pass for the wrong reason")
	}
	// Absent or null in the table: not set, which "" is to StateDir.
	set := func(s *string) string {
		if s == nil {
			return ""
		}
		return *s
	}
	for _, c := range cases {
		dir, ok := xynolog.StateDir(api.System(c.Os), set(c.Home), set(c.XdgStateHome), set(c.LocalAppData))
		switch {
		case c.Dir == nil && ok:
			t.Errorf("%s: a state home %q, want none", c.Why, dir)
		case c.Dir != nil && !ok:
			t.Errorf("%s: no state home, want %q", c.Why, *c.Dir)
		case c.Dir != nil && dir != *c.Dir:
			t.Errorf("%s: the state home is %q, want %q", c.Why, dir, *c.Dir)
		}
	}
}
