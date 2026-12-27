import XCTest

final class CoverageTests: XCTestCase {
    func testEveryHeaderFunctionHasACallOrAReason() throws {
        let names = try headerNames()
        XCTAssertFalse(names.isEmpty, "the headers have no function names")
        let missing = uncovered(names: names, wrapper: try wrapperText(), reasons: try exclusions())
        XCTAssertEqual(missing, [], "no Swift call and no line in not-in-this-package.tsv")
        print("coverage: \(names.count) C functions are called or have a reason")
    }

    func testAMissingFunctionIsFoundByName() throws {
        let name = "rm_outdoorsound_function_that_does_not_exist"
        let found = uncovered(names: [name], wrapper: try wrapperText(), reasons: [:])
        XCTAssertEqual(found, [name])
        let excused = uncovered(names: [name], wrapper: "", reasons: [name: "a reason"])
        XCTAssertEqual(excused, [])
    }
}
