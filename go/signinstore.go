package xynolog

// The sign-ins `xynolog login` keeps (protocol/specs/src/sign-in-store): one per
// stack, in <stateDir>/tokens.json, under the stack's key (local,
// codespace:<owner>/<name>). One sign-in serves the launcher's verbs and an
// application built on any SDK. What the file holds was issued to the script
// client and is renewed as it.
//
// Every change is a read, a change and a write under the store's lock, so
// another program renewing another stack at the same moment loses nothing.
// What the file holds that is not a sign-in as this release knows one is
// written back as it reads, in the store's one layout (storeText), and a file that cannot be read as the document is
// never written over. A reader that only reads takes no lock: the file is
// replaced whole, so every document read is a whole one.

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io/fs"
	"maps"
	"os"
	"path/filepath"
	"slices"
	"sync"
	"time"
	"unicode/utf16"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/optional"
	"github.com/xynolog/sdk/go/internal/required"
)

// SignInStore is the store in the file at a path: SignInFile in StateDir,
// for the launcher's.
type SignInStore struct {
	path string
	// turn is one change at a time from this process: the file lock is
	// between processes, and two handles of one process on one file do not
	// exclude each other on every system.
	turn sync.Mutex
}

// NewSignInStore is the store in the file at path.
func NewSignInStore(path string) *SignInStore { return &SignInStore{path: path} }

// Path is the store's file.
func (s *SignInStore) Path() string { return s.path }

// read is the document as it is now, each member as it was written. A file
// that is not there holds nothing; one that is not a JSON object, or that
// holds anywhere a number no double holds (1e400), is an error, never an
// empty document: a writer that took it for empty would replace sign-ins it
// could not read.
func (s *SignInStore) read() (map[string]json.RawMessage, error) {
	b, err := os.ReadFile(s.path)
	if errors.Is(err, fs.ErrNotExist) {
		return map[string]json.RawMessage{}, nil
	}
	if err != nil {
		return nil, err
	}
	var document map[string]json.RawMessage
	if err := json.Unmarshal(b, &document); err != nil || document == nil {
		return nil, fmt.Errorf("%s is not a JSON object", s.path)
	}
	// encoding/json refuses a number no float64 holds as it decodes one, as
	// storeText decodes the document to write it.
	var decoded any
	if err := json.Unmarshal(b, &decoded); err != nil {
		return nil, fmt.Errorf("%s holds a number no double holds", s.path)
	}
	return document, nil
}

// signInOf is a member of the document as a sign-in; false for one that is
// not: a later release's member, or an entry with a fault in it as the table
// holds a sign-in to (an empty token, a member it lacks).
func signInOf(member json.RawMessage) (SignIn, bool) {
	read, _, faulty := required.ReadNamed(member, signInSchema)
	var signIn SignIn
	if faulty || json.Unmarshal(read, &signIn) != nil {
		return SignIn{}, false
	}
	return signIn, true
}

// SignIns is every sign-in the store holds, by stack key.
func (s *SignInStore) SignIns() (map[string]SignIn, error) {
	document, err := s.read()
	if err != nil {
		return nil, err
	}
	signIns := map[string]SignIn{}
	for key, member := range document {
		if signIn, ok := signInOf(member); ok {
			signIns[key] = signIn
		}
	}
	return signIns, nil
}

// SignIn is the sign-in of the stack key; false when there is none.
func (s *SignInStore) SignIn(key string) (SignIn, bool, error) {
	document, err := s.read()
	if err != nil {
		return SignIn{}, false, err
	}
	member, ok := document[key]
	if !ok {
		return SignIn{}, false, nil
	}
	signIn, ok := signInOf(member)
	return signIn, ok, nil
}

// storeText is the document as the store's text, in the one layout every SDK
// writes it in: each object's members sorted by key at every depth by UTF-16
// code unit, as RFC 8785 sorts them, those of a member that is not a sign-in
// among them; each number by WireJSON; two spaces of indentation, a member
// written `"key": value`; and one newline at the end. Each string is escaped
// as JSON.stringify escapes one.
func storeText(document map[string]json.RawMessage) ([]byte, error) {
	read := make(map[string]any, len(document))
	for key, member := range document {
		var value any
		if err := json.Unmarshal(member, &value); err != nil {
			return nil, err
		}
		read[key] = value
	}
	var compact bytes.Buffer
	if err := writeSorted(&compact, read); err != nil {
		return nil, err
	}
	var text bytes.Buffer
	if err := json.Indent(&text, stringifyEscapes(compact.Bytes()), "", "  "); err != nil {
		return nil, err
	}
	text.WriteByte('\n')
	return text.Bytes(), nil
}

// writeSorted writes value, as encoding/json decodes JSON text, as compact
// JSON text: each object's members sorted by key by UTF-16 code unit, and
// each key and each other value written by WireJSON.
func writeSorted(text *bytes.Buffer, value any) error {
	switch value := value.(type) {
	case map[string]any:
		text.WriteByte('{')
		for i, key := range slices.SortedFunc(maps.Keys(value), byUTF16CodeUnit) {
			if i > 0 {
				text.WriteByte(',')
			}
			if err := writeSorted(text, key); err != nil {
				return err
			}
			text.WriteByte(':')
			if err := writeSorted(text, value[key]); err != nil {
				return err
			}
		}
		text.WriteByte('}')
	case []any:
		text.WriteByte('[')
		for i, element := range value {
			if i > 0 {
				text.WriteByte(',')
			}
			if err := writeSorted(text, element); err != nil {
				return err
			}
		}
		text.WriteByte(']')
	default:
		written, err := WireJSON(value)
		if err != nil {
			return err
		}
		text.Write(written)
	}
	return nil
}

// byUTF16CodeUnit orders two texts by their UTF-16 code units, as RFC 8785
// orders an object's members: a character past U+FFFF, written as two
// surrogates, comes before one of U+E000 to U+FFFF, where code point order
// puts it after.
func byUTF16CodeUnit(a, b string) int {
	return slices.Compare(utf16.Encode([]rune(a)), utf16.Encode([]rune(b)))
}

// rawCharacters are the characters encoding/json writes as a \u escape and
// JSON.stringify writes as they are, by their escapes.
var rawCharacters = map[string]string{
	`\u003c`: "<",
	`\u003e`: ">",
	`\u0026`: "&",
	`\u2028`: "\u2028",
	`\u2029`: "\u2029",
}

// stringifyEscapes is text, JSON text encoding/json wrote, with each string
// escaped as JSON.stringify escapes it: each of rawCharacters written as it is.
func stringifyEscapes(text []byte) []byte {
	escaped := make([]byte, 0, len(text))
	quoted := false
	for i := 0; i < len(text); i++ {
		c := text[i]
		switch {
		case quoted && c == '\\':
			if i+6 <= len(text) {
				if raw, ok := rawCharacters[string(text[i:i+6])]; ok {
					escaped = append(escaped, raw...)
					i += 5
					continue
				}
			}
			escaped = append(escaped, c, text[i+1])
			i++
			continue
		case c == '"':
			quoted = !quoted
		}
		escaped = append(escaped, c)
	}
	return escaped
}

// change makes one change to the store as one step: the lock, a read, the
// change, and a write when it changed. The lock is held from before the read
// until after the rename. The write is a sibling file renamed over the old
// one: no reader sees half a document, and no credential is left in a stray
// file. Under the lock, before the read, the directory is kept to its owner,
// as the launcher keeps its state home, so the file and the sibling are its
// owner's alone from the moment each is made, and the lock from then on:
// setting the list hands it down to the file, and another writer renaming
// over the file at that moment would be refused.
func (s *SignInStore) change(change func(document map[string]json.RawMessage) (changed bool, err error)) error {
	s.turn.Lock()
	defer s.turn.Unlock()
	dir := filepath.Dir(s.path)
	if err := os.MkdirAll(dir, OwnerOnlyDirMode); err != nil {
		return err
	}
	// Opened only to be locked: nothing is ever written to it, so it is opened
	// read-only, which both flock and LockFileEx accept.
	lock, err := os.OpenFile(filepath.Join(dir, signInLock), os.O_RDONLY|os.O_CREATE, OwnerOnlyFileMode)
	if err != nil {
		return err
	}
	// Closing the file lets the lock go.
	defer lock.Close()
	if err := lockFile(lock); err != nil {
		return fmt.Errorf("cannot lock %s: %w", lock.Name(), err)
	}
	if err := ownerOnlyDir(dir); err != nil {
		return fmt.Errorf("the state home %s cannot be kept to its owner: %w", dir, err)
	}
	document, err := s.read()
	if err != nil {
		return err
	}
	changed, err := change(document)
	if err != nil || !changed {
		return err
	}
	written, err := storeText(document)
	if err != nil {
		return err
	}
	beside := s.path + ".tmp"
	if err := os.WriteFile(beside, written, OwnerOnlyFileMode); err != nil {
		_ = os.Remove(beside)
		return err
	}
	if err := os.Rename(beside, s.path); err != nil {
		_ = os.Remove(beside)
		return err
	}
	return nil
}

// put sets one stack's sign-in in a document held under the lock.
func put(document map[string]json.RawMessage, key string, signIn SignIn) error {
	member, err := json.Marshal(signIn)
	if err != nil {
		return err
	}
	document[key] = member
	return nil
}

// Entry is where the sign-in of the stack key is kept.
func (s *SignInStore) Entry(key string) SignInKept { return &signInEntry{store: s, key: key} }

type signInEntry struct {
	store *SignInStore
	key   string
}

// nowToTheSecond is now, in UTC, to the second, as the store writes a time.
func nowToTheSecond() time.Time { return time.Now().UTC().Truncate(time.Second) }

// written is the entry a sign-in or a renewal leaves: who signed in, at which
// issuer and where it is renewed stay as the sign-in learned them.
func written(learned SignIn, access, refresh string) SignIn {
	entry := learned
	entry.Token, entry.RefreshToken = access, refresh
	entry.ObtainedAt = nowToTheSecond()
	entry.ExpiresAt = time.Time{}
	if expiry, ok := TokenExpiry(access); ok {
		entry.ExpiresAt = expiry.UTC().Truncate(time.Second)
	}
	return entry
}

// Held is the sign-in, when one is kept that can be renewed: one with no
// refresh token does not outlive its first access token.
func (e *signInEntry) Held(context.Context) (api.StoredSession, bool, error) {
	signIn, ok, err := e.store.SignIn(e.key)
	if err != nil || !ok || signIn.RefreshToken == "" {
		return api.StoredSession{}, false, err
	}
	return api.StoredSession{
		Access:             api.AccessToken(signIn.Token),
		Refresh:            signIn.RefreshToken,
		ClientId:           ScriptClientID,
		TokenEndpoint:      signIn.TokenEndpoint,
		RevocationEndpoint: optional.Text(signIn.RevocationEndpoint),
	}, true, nil
}

// Keep keeps a sign-in the script client was issued. The store names each
// sign-in by its issuer, and by its address when the token names one: a token
// that names no issuer is not kept.
func (e *signInEntry) Keep(_ context.Context, signIn api.StoredSession) error {
	if signIn.ClientId != ScriptClientID {
		return fmt.Errorf("the sign-in store keeps what the client %s was issued, and this was issued to %s", ScriptClientID, signIn.ClientId)
	}
	access := string(signIn.Access)
	issuer, hasIssuer := TextClaim(access, "iss")
	if !hasIssuer {
		return signInUnanswered(api.SignInErrorCodeExchange, fmt.Sprintf("The sign-in to %s was not kept: its access token names no issuer", e.key))
	}
	email, _ := TextClaim(access, "email")
	learned := SignIn{Email: email, Issuer: issuer, TokenEndpoint: signIn.TokenEndpoint, RevocationEndpoint: optional.Said(signIn.RevocationEndpoint)}
	return e.store.change(func(document map[string]json.RawMessage) (bool, error) {
		return true, put(document, e.key, written(learned, access, signIn.Refresh))
	})
}

// Renewed keeps the tokens a renewal of read issued. When what is kept no
// longer holds read's tokens, another program renewed the sign-in meanwhile,
// or signed in again: its tokens stand, and its access token is the one
// given. The refresh token alone does not tell, since an issuer that rotates
// none leaves it as it was. False when nothing is kept: a stack signed out
// while it was being renewed stays signed out.
func (e *signInEntry) Renewed(_ context.Context, read api.StoredSession, access, refresh string) (string, bool, error) {
	var current string
	var kept bool
	err := e.store.change(func(document map[string]json.RawMessage) (bool, error) {
		before, ok := signInOf(document[e.key])
		if !ok {
			return false, nil
		}
		kept = true
		if before.Token != string(read.Access) || before.RefreshToken != read.Refresh {
			current = before.Token
			return false, nil
		}
		current = access
		return true, put(document, e.key, written(before, access, refresh))
	})
	if err != nil {
		return "", false, err
	}
	return current, kept, nil
}

// RecordPersonKey records nothing: the store keeps no person
// (protocol/specs/src/sign-in-store/SignIn.json), so a session over it keeps
// nothing for one.
func (e *signInEntry) RecordPersonKey(context.Context, string, string) (bool, error) {
	return false, nil
}

// Forget signs the stack out of the store.
func (e *signInEntry) Forget(context.Context) error {
	return e.store.change(func(document map[string]json.RawMessage) (bool, error) {
		_, kept := document[e.key]
		delete(document, e.key)
		return kept, nil
	})
}
