// Package fixture reads the tab separated fixture files in testdata.
package fixture

import (
	"bufio"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

// Table is a fixture file: the column names and the rows.
type Table struct {
	Columns []string
	Rows    [][]string
}

// Read reads a fixture file. Lines that start with # are skipped; the first other line
// holds the column names. A row with another field count is an error.
func Read(path string) (table *Table, err error) {
	root, err := os.OpenRoot(filepath.Dir(path))
	if err != nil {
		return nil, fmt.Errorf("fixture: %w", err)
	}
	defer func() { err = closeInto(root, err) }()
	f, err := root.Open(filepath.Base(path))
	if err != nil {
		return nil, fmt.Errorf("fixture: %w", err)
	}
	defer func() { err = closeInto(f, err) }()
	t := &Table{}
	sc := bufio.NewScanner(f)
	sc.Buffer(make([]byte, 0, 1<<20), 1<<24)
	n := 0
	for sc.Scan() {
		n++
		line := strings.TrimRight(sc.Text(), "\r")
		if strings.HasPrefix(line, "#") {
			continue
		}
		fields := strings.Split(line, "\t")
		if t.Columns == nil {
			t.Columns = fields
			continue
		}
		if len(fields) != len(t.Columns) {
			return nil, fmt.Errorf("fixture: %s line %d: %d fields, want %d", path, n, len(fields), len(t.Columns))
		}
		t.Rows = append(t.Rows, fields)
	}
	if err = sc.Err(); err != nil {
		return nil, fmt.Errorf("fixture: %w", err)
	}
	return t, nil
}

// closeInto closes c and keeps the first error: err if set, else the close error.
func closeInto(c io.Closer, err error) error {
	if cerr := c.Close(); cerr != nil && err == nil {
		return fmt.Errorf("fixture: %w", cerr)
	}
	return err
}

// Col gives the index of a column, or -1 if absent.
func (t *Table) Col(name string) int {
	for i, c := range t.Columns {
		if c == name {
			return i
		}
	}
	return -1
}

// Float parses a field. "-" gives ok false.
func Float(field string) (v float64, ok bool, err error) {
	if field == "-" {
		return 0, false, nil
	}
	v, err = strconv.ParseFloat(field, 64)
	if err != nil {
		return 0, false, fmt.Errorf("fixture: %w", err)
	}
	return v, true, nil
}

// Floats parses a list field split at sep. "-" gives none.
func Floats(field, sep string) ([]float64, error) {
	if field == "-" {
		return nil, nil
	}
	parts := strings.Split(field, sep)
	out := make([]float64, 0, len(parts))
	for _, p := range parts {
		v, err := strconv.ParseFloat(p, 64)
		if err != nil {
			return nil, fmt.Errorf("fixture: %w", err)
		}
		out = append(out, v)
	}
	return out, nil
}
