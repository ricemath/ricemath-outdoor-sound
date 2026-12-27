import Foundation
import XCTest

/// The root of the repository, found from the path of this file.
let repositoryRoot: URL = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()

/// Read a text file of the repository. A missing file is an error, never a skip.
func readRepository(_ path: String) throws -> String {
    try String(contentsOf: repositoryRoot.appendingPathComponent(path), encoding: .utf8)
}

/// The C function names that the headers declare.
func headerNames() throws -> [String] {
    let text = try readRepository("capi/include/ricemath_outdoorsound.h")
        + "\n" + readRepository("capi/include/ricemath_outdoor_sound_uncertain.h")
    let pattern = try NSRegularExpression(pattern: "\\b(rm_outdoor_?sound_\\w+)\\(")
    let range = NSRange(text.startIndex..., in: text)
    var names = Set<String>()
    for match in pattern.matches(in: text, range: range) {
        if let found = Range(match.range(at: 1), in: text) { names.insert(String(text[found])) }
    }
    return names.sorted()
}

/// The names with a reason in `swift/not-in-this-package.tsv`.
func exclusions() throws -> [String: String] {
    var result: [String: String] = [:]
    for line in try readRepository("swift/not-in-this-package.tsv").split(separator: "\n") {
        if line.hasPrefix("#") || line.allSatisfy(\.isWhitespace) { continue }
        let columns = line.split(separator: "\t", omittingEmptySubsequences: false)
        XCTAssertEqual(columns.count, 2, "a line needs a function, a tab and a reason: \(line)")
        if columns.count == 2 { result[String(columns[0])] = String(columns[1]) }
    }
    return result
}

/// The text of every wrapper source file.
func wrapperText() throws -> String {
    let folder = repositoryRoot.appendingPathComponent("swift/Sources/RiceMathOutdoorSound")
    let files = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        .filter { $0.hasSuffix(".swift") }.sorted()
    return try files.map { try String(contentsOf: folder.appendingPathComponent($0), encoding: .utf8) }
        .joined(separator: "\n")
}

/// The names that have no call in the wrapper and no reason line.
func uncovered(names: [String], wrapper: String, reasons: [String: String]) -> [String] {
    names.filter { !wrapper.contains($0 + "(") && (reasons[$0] ?? "").isEmpty }
}
