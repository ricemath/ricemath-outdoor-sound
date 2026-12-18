package outdoorsound

import (
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"os"
	"regexp"
	"strings"
	"testing"
)

// readDocFile reads a module file by its repository path. docs/go.md is the developer
// notes beside this module, or the byte copy in testdata when this directory stands alone.
func readDocFile(t *testing.T, path string) string {
	t.Helper()
	var (
		data []byte
		err  error
	)
	switch path {
	case "docs/go.md":
		data, err = os.ReadFile("../docs/go.md")
		if err != nil {
			data, err = os.ReadFile("testdata/docs/go.md")
		}
	case "go/README.md":
		data, err = os.ReadFile("README.md")
	case "go/example_test.go":
		data, err = os.ReadFile("example_test.go")
	case "go/absorption.go":
		data, err = os.ReadFile("absorption.go")
	case "go/spreading.go":
		data, err = os.ReadFile("spreading.go")
	case "go/reflection.go":
		data, err = os.ReadFile("reflection.go")
	case "go/ground.go":
		data, err = os.ReadFile("ground.go")
	case "go/barrier.go":
		data, err = os.ReadFile("barrier.go")
	case "go/refraction.go":
		data, err = os.ReadFile("refraction.go")
	case "go/budget.go":
		data, err = os.ReadFile("budget.go")
	default:
		t.Fatalf("unknown document %s", path)
		return ""
	}
	if err != nil {
		t.Fatal(err)
	}
	return string(data)
}

func unindentExample(text string) string {
	return strings.TrimPrefix(strings.ReplaceAll(text, "\n\t", "\n"), "\t")
}

func docOutputDifference(doc, want string) string {
	const marker = "<!-- expected output of go/example_test.go -->\n\n```text\n"
	_, after, found := strings.Cut(doc, marker)
	if !found {
		return "docs/go.md: missing expected output block"
	}
	got, _, closed := strings.Cut(after, "\n```")
	if !closed {
		return "docs/go.md: unclosed expected output block"
	}
	gotLines, wantLines := strings.Split(got, "\n"), strings.Split(want, "\n")
	start := strings.Count(doc[:len(doc)-len(after)], "\n") + 1
	for i, line := range wantLines {
		if i >= len(gotLines) {
			return fmt.Sprintf("docs/go.md:%d: missing output line %q", start+i, line)
		}
		if gotLines[i] != line {
			return fmt.Sprintf("docs/go.md:%d: output got %q, want %q", start+i, gotLines[i], line)
		}
	}
	if len(gotLines) != len(wantLines) {
		return fmt.Sprintf("docs/go.md:%d: extra output line", start+len(wantLines))
	}
	return ""
}

func TestDocsGoHoldsTheExample(t *testing.T) {
	doc := readDocFile(t, "docs/go.md")
	source := readDocFile(t, "go/example_test.go")
	marked := regexp.MustCompile(`(?s)(?m:^)\t// docs:start\n(.*?)(?m:^)\t// docs:end\n\n\t// Output:\n(.*?)(?m:^)}`).FindAllStringSubmatch(source, -1)
	if len(marked) != 2 {
		t.Fatalf("example_test.go: got %d marked examples, want 2", len(marked))
	}
	blocks := regexp.MustCompile("(?s)(?m:^)```go\n(.*?)(?m:^)```").FindAllStringSubmatch(doc, -1)
	outputs := make([]string, 0, len(marked))
	for _, example := range marked {
		code := unindentExample(example[1])
		found := false
		for _, block := range blocks {
			found = found || block[1] == code
		}
		if !found {
			t.Errorf("docs/go.md: missing Go block:\n%s", code)
		}
		output := strings.TrimSuffix(unindentExample(example[2]), "\n")
		outputs = append(outputs, strings.TrimPrefix(strings.ReplaceAll(output, "\n// ", "\n"), "// "))
	}
	if diff := docOutputDifference(doc, strings.Join(outputs, "\n")); diff != "" {
		t.Error(diff)
	}
}

func TestDocsGoOutputDifferenceNamesLine(t *testing.T) {
	doc := readDocFile(t, "docs/go.md")
	const outputMarker = "<!-- expected output of go/example_test.go -->\n\n```text\n"
	before, after, found := strings.Cut(doc, outputMarker)
	if !found {
		t.Fatal("docs/go.md: missing expected output block")
	}
	want, _, _ := strings.Cut(after, "\n```")
	first, rest, _ := strings.Cut(after, "\n")
	changed := before + outputMarker + "changed\n" + rest
	line := strings.Count(before+outputMarker, "\n") + 1
	wantDiff := fmt.Sprintf("docs/go.md:%d: output got %q, want %q", line, "changed", first)
	if diff := docOutputDifference(changed, want); diff != wantDiff {
		t.Fatalf("changed document output: got %q, want %q", diff, wantDiff)
	}

	prefix := "<!-- expected output of go/example_test.go -->\n\n```text\n"
	for _, tc := range []struct {
		output string
		line   int
	}{{"changed", 4}, {"", 4}, {"expected\nextra", 5}} {
		diff := docOutputDifference(prefix+tc.output+"\n```\n", "expected")
		if !strings.Contains(diff, fmt.Sprintf("docs/go.md:%d:", tc.line)) || !strings.Contains(diff, "output") {
			t.Fatalf("missing line diagnostic for %q: %s", tc.output, diff)
		}
	}
}

func TestDocsGoNamesEveryFunction(t *testing.T) {
	doc := readDocFile(t, "docs/go.md")
	file, err := parser.ParseFile(token.NewFileSet(), "spreading_test.go", nil, 0)
	if err != nil {
		t.Fatal(err)
	}
	count := 0
	for _, decl := range file.Decls {
		fn, ok := decl.(*ast.FuncDecl)
		if !ok || fn.Name.Name != "TestEveryRustFunctionHasAGoFunction" {
			continue
		}
		ast.Inspect(fn.Body, func(node ast.Node) bool {
			index, ok := node.(*ast.IndexExpr)
			if !ok {
				return true
			}
			name, ok := index.X.(*ast.Ident)
			if !ok || !ast.IsExported(name.Name) {
				return true
			}
			count++
			if !strings.Contains(doc, "`"+name.Name+"`") {
				t.Errorf("docs/go.md: missing function %s", name.Name)
			}
			return true
		})
	}
	if count != 25 {
		t.Fatalf("port map: found %d functions, want 25", count)
	}
}

func TestGoUserPageHasEveryFunctionSection(t *testing.T) {
	page := readDocFile(t, "go/README.md")
	for _, banned := range []string{
		"factory-progress", "dev-0", "PLAN.md", "mutants", "lint standard",
		"fixture", "route O", "route X", "not yet published", "names no overlap",
		"## Status", "## Why this route", "## Lint and tests",
	} {
		if strings.Contains(strings.ToLower(page), strings.ToLower(banned)) {
			t.Errorf("go/README.md: banned text %q", banned)
		}
	}
	if !strings.HasSuffix(strings.TrimSpace(page), "<!-- user-page -->") {
		t.Error("go/README.md: missing user-page marker at the end")
	}
	if !strings.Contains(page, "**[justanyone.com](https://justanyone.com)**") {
		t.Error("go/README.md: missing footer")
	}
	for _, heading := range []string{
		"## Install", "## Quick start", "## Functions", "## Errors",
		"## Number types", "## Accuracy", "## Release notes", "## Help", "## Technical notes",
	} {
		if !strings.Contains(page, "\n"+heading+"\n") {
			t.Errorf("go/README.md: missing section %q", heading)
		}
	}
	exported := map[string]bool{}
	funcPattern := regexp.MustCompile(`(?m)^func ([A-Z]\w*)\[`)
	for _, file := range []string{"absorption", "spreading", "reflection", "ground", "barrier", "refraction", "budget"} {
		code := readDocFile(t, "go/"+file+".go")
		for _, m := range funcPattern.FindAllStringSubmatch(code, -1) {
			exported[m[1]] = true
		}
	}
	if len(exported) != 25 {
		t.Fatalf("found %d public functions, want 25", len(exported))
	}
	fields := []string{
		"**In plain words:**", "**Call:**", "**Inputs:**", "**Result:**",
		"**Errors:**", "**Example:**", "**Method:**", "| Name | Type | Unit | Meaning | Limits |",
	}
	for name := range exported {
		_, after, found := strings.Cut(page, "\n### `"+name+"`\n")
		if !found {
			t.Errorf("go/README.md: missing section for %s", name)
			continue
		}
		section, _, _ := strings.Cut(after, "\n### ")
		section, _, _ = strings.Cut(section, "\n## ")
		for _, field := range fields {
			if !strings.Contains(section, field) {
				t.Errorf("go/README.md: %s lacks %s", name, field)
			}
		}
	}
}
