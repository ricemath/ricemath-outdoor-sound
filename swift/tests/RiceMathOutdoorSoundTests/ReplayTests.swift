import Foundation
import RiceMathOutdoorSound
import XCTest

struct ReplayReport: Sendable {
    var rows = 0
    var seen: Set<String> = []
    var failures: [String] = []
}

private func number(_ text: Substring) -> Double {
    Double(String(text)) ?? Double.nan
}

private func camelName(_ snake: Substring) -> String { String(snake) }

/// Replay one data file with the tolerance of the Java replay test.
func replay(single: Bool) throws -> ReplayReport {
    let path = "tests/fixtures/" + (single ? "values_f32.tsv" : "values.tsv")
    let table = single ? replayTableF32 : replayTable
    var withdrawn = Set<String>()
    for line in try readRepository("docs/withdrawn.txt").split(separator: "\n") {
        if let first = line.split(separator: "\t", omittingEmptySubsequences: false).first {
            withdrawn.insert(String(first))
        }
    }
    var report = ReplayReport()
    let epsilon = single ? pow(2.0, -23.0) : pow(2.0, -52.0)
    for line in try readRepository(path).split(separator: "\n") {
        if line.hasPrefix("#") || line.hasPrefix("function\t") || line.allSatisfy(\.isWhitespace) {
            continue
        }
        let c = line.split(separator: "\t", omittingEmptySubsequences: false)
        if c.count < 9 || withdrawn.contains(String(c[0])) { continue }
        guard let call = table[String(c[0])] else {
            report.failures.append("no Swift call for \(c[0]) in \(path)")
            continue
        }
        let values = c[2] == "-" ? [] : c[2].split(separator: ";").map(number)
        let context = "\(path): \(line)"
        do {
            let result = try call(values)
            if c[3] != "-" { report.failures.append("missing error: \(context)") }
            let actual = result[c[1] == "im" ? 1 : 0]
            let oracle = number(c[4])
            let bound = number(c[7]) * epsilon * number(c[6])
            if !(abs(actual - oracle) <= bound) {
                report.failures.append("oracle mismatch \(actual): \(context)")
            }
            if c[8] != "-" {
                let mirror = number(c[8])
                if !(abs(actual - mirror) <= bound + abs(mirror - oracle)) {
                    report.failures.append("independent value mismatch: \(context)")
                }
            }
        } catch let error as OutdoorSoundError {
            if c[3] == "-" {
                report.failures.append("unexpected error \(error): \(context)")
            } else if c[3].hasPrefix("InvalidInput:") {
                if error.kind != .invalidInput || error.field != String(c[3].dropFirst(13)) {
                    report.failures.append("wrong error \(error): \(context)")
                }
            } else if error.kind != .noValue {
                report.failures.append("wrong error kind \(error): \(context)")
            }
            if error.reason.isEmpty { report.failures.append("empty reason: \(context)") }
        } catch {
            report.failures.append("other error \(error): \(context)")
        }
        report.rows += 1
        report.seen.insert(String(c[0]))
    }
    return report
}

final class ReplayTests: XCTestCase {
    func testReplayInDouble() throws {
        let report = try replay(single: false)
        XCTAssertEqual(report.failures, [])
        XCTAssertGreaterThan(report.rows, 0, "the replay data has no row")
        print("replay double: \(report.rows) rows, \(report.seen.count) functions")
        try nameFunctionsWithoutData(report, "double")
    }

    func testReplayInFloat() throws {
        let report = try replay(single: true)
        XCTAssertEqual(report.failures, [])
        XCTAssertGreaterThan(report.rows, 0, "the replay data has no row")
        print("replay float: \(report.rows) rows, \(report.seen.count) functions")
        try nameFunctionsWithoutData(report, "float")
    }

    /// Name each call with no replay data and the reason. This is not a failure.
    private func nameFunctionsWithoutData(_ report: ReplayReport, _ label: String) throws {
        let table = label == "float" ? replayTableF32 : replayTable
        for name in table.keys.sorted() where !report.seen.contains(name) {
            print("no replay data (\(label)): \(name): withdrawn, or no row in the data file")
        }
        let reason = "the data files hold plain calls only; the measured and propagate calls "
            + "are tested in UncertainTests"
        print("no replay data (\(label)): measured and propagate forms: \(reason)")
    }

    func testFourThreadsReplayTogether() throws {
        final class Box: @unchecked Sendable {
            let lock = NSLock()
            var reports: [ReplayReport] = []
            var failures: [String] = []
        }
        let box = Box()
        DispatchQueue.concurrentPerform(iterations: 4) { index in
            do {
                let report = try replay(single: index % 2 == 1)
                box.lock.lock()
                box.reports.append(report)
                box.lock.unlock()
            } catch {
                box.lock.lock()
                box.failures.append("\(error)")
                box.lock.unlock()
            }
        }
        XCTAssertEqual(box.failures, [])
        XCTAssertEqual(box.reports.count, 4)
        for report in box.reports { XCTAssertEqual(report.failures, []) }
        print("threads: four concurrent replays passed")
    }
}
