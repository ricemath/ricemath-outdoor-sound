# Changelog

## 0.1.2

The module path is `ricemath.com/outdoor-sound`.
Imports use that path.
This directory includes the MIT licence and the notice, copied from the crate.
Tests read byte copies of the fixture files in `testdata`, so they do not read other repository files.
`go test ./...` passes in this directory and in a copy of this directory with no other repository file.

## 0.1.0

First release of the Go package.
It has all 25 sound functions and the `Complex` type.
