package outdoorsound

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
	"testing"

	"ricemath.com/outdoor-sound/internal/fixture"
)

func TestModulePathAndReleaseFiles(t *testing.T) {
	mod, err := os.ReadFile("go.mod")
	if err != nil {
		t.Fatal(err)
	}
	const wantMod = "module ricemath.com/outdoor-sound\n\ngo 1.24\n"
	if string(mod) != wantMod {
		t.Fatalf("go.mod %q", mod)
	}
	for _, name := range []string{"LICENSE-MIT", "NOTICE", "CHANGELOG.md", "doc.go"} {
		info, statErr := os.Stat(name)
		if statErr != nil {
			t.Fatal(statErr)
		}
		if info.IsDir() || info.Size() == 0 {
			t.Fatalf("%s is empty", name)
		}
	}
	notes, err := os.ReadFile("CHANGELOG.md")
	if err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(string(notes), "0.1.2") {
		t.Fatal("CHANGELOG.md has no 0.1.2 entry")
	}
	lic, err := os.ReadFile("LICENSE-MIT")
	if err != nil || !strings.Contains(string(lic), "MIT License") || !strings.Contains(string(lic), "Kevin J. Rice") {
		t.Fatalf("LICENSE-MIT: %v", err)
	}
	notice, err := os.ReadFile("NOTICE")
	if err != nil || !strings.Contains(string(notice), "Licensed under MIT") {
		t.Fatalf("NOTICE: %v", err)
	}
	rootNotice, rootErr := os.ReadFile(filepath.Join("..", "NOTICE"))
	if rootErr != nil || string(rootNotice) != string(notice) {
		t.Fatalf("go/NOTICE differs from the root NOTICE: %v", rootErr)
	}
	doc, err := os.ReadFile("doc.go")
	if err != nil || !strings.Contains(string(doc), "Package outdoorsound") {
		t.Fatalf("doc.go: %v", err)
	}
}

func TestVersionMatchesCargo(t *testing.T) {
	b, err := os.ReadFile(filepath.Join("testdata", "Cargo.toml"))
	if err != nil {
		t.Fatal(err)
	}
	m := regexp.MustCompile(`(?m)^version\s*=\s*"([^"]+)"`).FindSubmatch(b)
	if len(m) < 2 || string(m[1]) != Version {
		t.Fatalf("Version %q does not match Cargo.toml", Version)
	}
}

func TestInvalidInputError(t *testing.T) {
	err := fmt.Errorf("wrap: %w", &InvalidInputError{Name: "x", Reason: "is NaN"})
	if !errors.Is(err, ErrInvalidInput) || errors.Is(err, ErrNoValue) {
		t.Fatal("sentinel match wrong")
	}
	var e *InvalidInputError
	if !errors.As(err, &e) || e.Name != "x" || e.Reason != "is NaN" {
		t.Fatal("errors.As failed")
	}
	if got := e.Error(); got != "invalid input x: is NaN" {
		t.Fatalf("text %q", got)
	}
}

func TestNoValueError(t *testing.T) {
	err := fmt.Errorf("wrap: %w", &NoValueError{Reason: "none"})
	if !errors.Is(err, ErrNoValue) || errors.Is(err, ErrInvalidInput) {
		t.Fatal("sentinel match wrong")
	}
	var e *NoValueError
	if !errors.As(err, &e) || e.Reason != "none" {
		t.Fatal("errors.As failed")
	}
	if got := e.Error(); got != "no value: none" {
		t.Fatalf("text %q", got)
	}
}

func TestFixtureReader(t *testing.T) {
	for file, want := range map[string]int{"values.tsv": 958, "values_f32.tsv": 957} {
		tb, err := fixture.Read(filepath.Join("testdata", file))
		if err != nil {
			t.Fatal(err)
		}
		if len(tb.Rows) != want {
			t.Fatalf("%s: %d rows, want %d", file, len(tb.Rows), want)
		}
		if tb.Col("function") != 0 || tb.Col("x") < 0 || tb.Col("nope") != -1 {
			t.Fatalf("%s: columns %v", file, tb.Columns)
		}
	}
}

func TestFixtureRefusesShortRow(t *testing.T) {
	p := filepath.Join(t.TempDir(), "bad.tsv")
	if err := os.WriteFile(p, []byte("# c\na\tb\n1\t2\n3\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	if _, err := fixture.Read(p); err == nil {
		t.Fatal("want error")
	}
}

func TestFixtureFloats(t *testing.T) {
	if _, ok, err := fixture.Float("-"); ok || err != nil {
		t.Fatal("dash")
	}
	for _, s := range []string{"nan", "inf", "-inf", "1.5"} {
		if _, ok, err := fixture.Float(s); !ok || err != nil {
			t.Fatal(s)
		}
	}
	if v, err := fixture.Floats("1;2;3", ";"); err != nil || len(v) != 3 {
		t.Fatal("list")
	}
	if v, err := fixture.Floats("-", ";"); err != nil || len(v) != 0 {
		t.Fatal("empty list")
	}
}

func TestGoGateWithoutGo(t *testing.T) {
	gate, err := os.ReadFile(filepath.Join("testdata", "gate.sh"))
	if err != nil {
		t.Fatal(err)
	}
	_, steps, found := strings.Cut(string(gate), "skip_go_tool()")
	if !found {
		t.Fatal("Go gate steps missing")
	}
	steps, _, _ = strings.Cut(steps, "step \"C library: header is generated\"")
	cmd := exec.Command("/bin/bash")
	cmd.Stdin = strings.NewReader("set -euo pipefail\nskip_go_tool()" + steps + "\nprintf '\\nGATE GREEN\\n'\n")
	cmd.Env = []string{"PATH=" + t.TempDir()}
	output, err := cmd.CombinedOutput()
	if err != nil {
		t.Fatalf("gate without Go: %v: %s", err, output)
	}
	want := ""
	for _, what := range []string{
		"Go build and vet", "gofumpt and goimports",
		"staticcheck and golangci-lint", "Go tests and benchmarks", "Go cross builds",
	} {
		want += "SKIPPED: go is not installed; " + what + "\n"
	}
	want += "\nGATE GREEN\n"
	if string(output) != want {
		t.Fatalf("output %q, want %q", output, want)
	}
}
