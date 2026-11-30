package xynolog_test

// Nothing in the SDK builds a default timing record: every wait it keeps is
// its caller's, from the record the caller stated. The census reads the SDK's
// source and refuses each name of DefaultClientTiming or
// DefaultTransportTiming but their declarations. Its tests, its testing kit
// (xynologtest), the README's examples (internal/readme) and the conformance
// drivers are callers, and are not read.

import (
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"io/fs"
	"path/filepath"
	"slices"
	"strings"
	"testing"
)

var defaultRecords = []string{"DefaultClientTiming", "DefaultTransportTiming"}

// defaultRecordsBuilt is each line of file that names a default record's
// maker, other than to declare it.
func defaultRecordsBuilt(fset *token.FileSet, file *ast.File) []string {
	var built []string
	var declared *ast.Ident
	ast.Inspect(file, func(node ast.Node) bool {
		switch node := node.(type) {
		case *ast.FuncDecl:
			if node.Recv == nil {
				declared = node.Name
			}
		case *ast.Ident:
			if node != declared && slices.Contains(defaultRecords, node.Name) {
				built = append(built, fmt.Sprintf("%d: %s", fset.Position(node.Pos()).Line, node.Name))
			}
		}
		return true
	})
	return built
}

func TestTheTimingCensusReadsWhatItIsShown(t *testing.T) {
	const sample = `package sample

// DefaultClientTiming, in a comment, builds nothing.
func DefaultClientTiming() ClientTiming { return ClientTiming{} }

func made() {
	_ = DefaultClientTiming()
	_ = xynolog.DefaultTransportTiming().Linger
	keep(DefaultTransportTiming)
}
`
	fset := token.NewFileSet()
	file, err := parser.ParseFile(fset, "sample.go", sample, parser.ParseComments|parser.SkipObjectResolution)
	if err != nil {
		t.Fatal(err)
	}
	want := []string{"7: DefaultClientTiming", "8: DefaultTransportTiming", "9: DefaultTransportTiming"}
	if built := defaultRecordsBuilt(fset, file); !slices.Equal(built, want) {
		t.Errorf("the census read %q; want %q", built, want)
	}
}

func TestNothingInTheSDKBuildsADefaultTimingRecord(t *testing.T) {
	fset := token.NewFileSet()
	var found []string
	read := 0
	err := filepath.WalkDir(".", func(path string, entry fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if entry.IsDir() {
			switch path {
			case "conformance", "xynologtest", filepath.Join("internal", "readme"):
				return filepath.SkipDir
			}
			return nil
		}
		if !strings.HasSuffix(path, ".go") || strings.HasSuffix(path, "_test.go") {
			return nil
		}
		file, err := parser.ParseFile(fset, path, nil, parser.SkipObjectResolution)
		if err != nil {
			return err
		}
		for _, built := range defaultRecordsBuilt(fset, file) {
			found = append(found, path+":"+built)
		}
		read++
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	if read < 50 {
		t.Fatalf("the census read %d files of the SDK's source: it read next to nothing", read)
	}
	if len(found) > 0 {
		t.Errorf("a default timing record built in the SDK, where only its caller states one: %q", found)
	}
}
