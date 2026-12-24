// Package opening is how an upload's sources are opened for each sending and
// read, each held to the length it states: the one way the SDK's transport
// and its test double both read them.
package opening

import (
	"fmt"
	"io"
	"math"
	"os"

	"github.com/xynolog/sdk/go/api"
)

// Failure is an upload's source failing: it could not be opened or read, or
// it gave more or fewer bytes than the length it states. Cause is the
// source's own error; nil for a length it did not keep to.
type Failure struct {
	Why   string
	Cause error
}

func (f *Failure) Error() string { return f.Why }
func (f *Failure) Unwrap() error { return f.Cause }

// Source is an upload's source as its sendings read it: how many bytes it
// states it is, nil when it states none, and what opens it afresh for one
// sending, from its first byte.
type Source struct {
	Length *int64
	Open   func() (io.ReadCloser, *Failure)
}

// of is source as its sendings read it.
//
// Produced bytes are opened by their Open, and their length is the one they
// state. A held file is its caller's: what a sending opens of it reads it at
// offsets of its own, through an io.SectionReader, so the file's offset never
// moves, and closing that closes nothing of the file. Its length is its size
// as the upload begins, and each sending takes its size again, so one that
// finds the file another size gives other than the length the upload states.
// The section runs past that size to the file's end, so a file that grows
// while a sending reads it gives more than it states, which the sending
// refuses rather than cutting short.
func of(source api.ByteSource) (Source, *Failure) {
	switch source := source.(type) {
	case api.ProducedBytes:
		return Source{Length: source.Length, Open: func() (io.ReadCloser, *Failure) {
			if source.Open == nil {
				return nil, &Failure{Why: "it has no Open"}
			}
			opened, err := source.Open()
			if err != nil {
				return nil, &Failure{Why: fmt.Sprintf("it cannot be opened: %v", err), Cause: err}
			}
			return opened, nil
		}}, nil
	case api.HeldBytes:
		size, failed := sizeOf(source.File)
		if failed != nil {
			return Source{}, failed
		}
		return Source{Length: &size, Open: func() (io.ReadCloser, *Failure) {
			now, failed := sizeOf(source.File)
			switch {
			case failed != nil:
				return nil, failed
			case now != size:
				return nil, &Failure{Why: fmt.Sprintf("it is %d bytes, not the %d it states", now, size)}
			}
			return io.NopCloser(io.NewSectionReader(source.File, 0, math.MaxInt64)), nil
		}}, nil
	}
	return Source{}, &Failure{Why: fmt.Sprintf("it is a %T, neither an api.HeldBytes nor an api.ProducedBytes", source)}
}

// Each is an upload's sources as its sendings read them, in their order, and
// how many bytes they are in all: nil when one of them states no length.
func Each(sources []api.ByteSource) ([]Source, *int64, *Failure) {
	var each []Source
	size := new(int64)
	for _, stated := range sources {
		source, failed := of(stated)
		if failed != nil {
			return nil, nil, failed
		}
		each = append(each, source)
		switch {
		case source.Length == nil:
			size = nil
		case size != nil:
			*size += *source.Length
		}
	}
	return each, size, nil
}

// sizeOf is how many bytes file holds now. A file that is not a regular
// file, a directory among them, has no size to send.
func sizeOf(file *os.File) (int64, *Failure) {
	if file == nil {
		return 0, &Failure{Why: "it holds no file"}
	}
	info, err := file.Stat()
	if err != nil {
		return 0, &Failure{Why: fmt.Sprintf("its size cannot be read: %v", err), Cause: err}
	}
	if !info.Mode().IsRegular() {
		return 0, &Failure{Why: "it is not a regular file"}
	}
	return info.Size(), nil
}

// Reading is one opening of a source, held to the length the source states.
type Reading struct {
	opened io.Reader
	length *int64
	given  int64
}

// HeldTo is opened, an opening of a source, held to length, the length the
// source states: nil holds it to none.
func HeldTo(opened io.Reader, length *int64) *Reading {
	return &Reading{opened: opened, length: length}
}

// Next reads the opening's next bytes into buffer: how many, and whether the
// opening has given its last. A read that fails, a byte past the length the
// source states, or an end short of it fails as the source's.
func (r *Reading) Next(buffer []byte) (n int, ended bool, failed *Failure) {
	n, err := r.opened.Read(buffer)
	r.given += int64(n)
	ended = err == io.EOF
	switch {
	case err != nil && !ended:
		return 0, false, &Failure{Why: fmt.Sprintf("a read of it failed: %v", err), Cause: err}
	case r.length != nil && r.given > *r.length:
		return 0, false, &Failure{Why: fmt.Sprintf("it gave more than the %d bytes it states", *r.length)}
	case r.length != nil && ended && r.given < *r.length:
		return 0, false, &Failure{Why: fmt.Sprintf("it ended after %d of the %d bytes it states", r.given, *r.length)}
	}
	return n, ended, nil
}
