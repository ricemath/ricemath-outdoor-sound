import RiceMathOutdoorSound
import XCTest

final class ErrorTests: XCTestCase {
    func testInvalidInputNamesTheField() {
        XCTAssertThrowsError(try OutdoorSound.kurzeAndersonAttenuation(fresnelNumber: -1.0)) {
            guard let error = $0 as? OutdoorSoundError else { return XCTFail("wrong type") }
            XCTAssertEqual(error.kind, .invalidInput)
            XCTAssertEqual(error.field, "fresnel_number")
            XCTAssertFalse(error.reason.isEmpty)
            XCTAssertTrue(error.description.contains("invalidInput"))
        }
    }

    func testLengthErrorHasPositionAndNoNumbers() {
        XCTAssertThrowsError(
            try OutdoorSound.aWeightedLevel(bandLevels: [60, 70], aCorrections: [0])
        ) {
            guard let error = $0 as? OutdoorSoundError else { return XCTFail("wrong type") }
            XCTAssertEqual(error.field, "a_corrections")
            XCTAssertEqual(error.parameterPosition, 3)
            XCTAssertNil(error.expected)
            XCTAssertNil(error.found)
            XCTAssertNil(error.index)
        }
    }

    func testPointWithWrongCountIsRefusedBeforeTheCall() {
        for count in [0, 1, 3] {
            XCTAssertThrowsError(try OutdoorSound.barrierPathDifference(
                source: [Double](repeating: 0, count: count), edge: [0, 0], receiver: [1, 1])
            ) {
                XCTAssertEqual(($0 as? OutdoorSoundError)?.field, "source")
            }
        }
    }

    func testKindQueriesAndRecovery() throws {
        XCTAssertEqual(OutdoorSound.errorKind(769), .invalidInput)
        XCTAssertEqual(OutdoorSound.errorKindName(769), "invalid_input")
        XCTAssertEqual(OutdoorSound.errorKind(255), .unknownError)
        XCTAssertFalse(OutdoorSound.version().isEmpty)
        let level = try OutdoorSound.pointSourceLevel(
            soundPowerLevel: 100, directivityFactor: 1, distance: 50)
        XCTAssertTrue(level.isFinite)
    }

    func testEmptyListIsValid() throws {
        let level = try OutdoorSound.receiverLevel(
            soundPowerLevel: 100, directivityCorrection: 0, attenuations: [])
        XCTAssertTrue(level.isFinite)
    }
}
