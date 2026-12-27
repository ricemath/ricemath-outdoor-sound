import RiceMathOutdoorSound
import XCTest

final class UncertainTests: XCTestCase {
    func testMeasuredCallKeepsThePlainValue() throws {
        let plain = try OutdoorSound.pointSourceLevel(
            soundPowerLevel: 100, directivityFactor: 1, distance: 50)
        let measured = try OutdoorSound.pointSourceLevel(
            soundPowerLevel: Measured(value: 100, stdDev: 1),
            directivityFactor: Measured(value: 1),
            distance: Measured(value: 50, stdDev: 0.5))
        XCTAssertEqual(measured.value.bitPattern, plain.bitPattern)
        XCTAssertEqual(measured.stdDev, 1.004, accuracy: 0.001)
        XCTAssertFalse(measured.hasNote)
        XCTAssertFalse(OutdoorSound.noteText(measured.note).isEmpty)
    }

    func testFloatMeasuredCall() throws {
        let measured = try OutdoorSound.pointSourceLevel(
            soundPowerLevel: MeasuredF32(value: 100, stdDev: 1),
            directivityFactor: MeasuredF32(value: 1),
            distance: MeasuredF32(value: 50, stdDev: 0.5))
        XCTAssertEqual(measured.value, 55.029, accuracy: 0.001)
    }

    func testPropagateGivesTheSameDeviationAndAGradient() throws {
        let result = try OutdoorSound.pointSourceLevelPropagate(
            values: [100, 1, 50], stdDevs: [1, 0, 0.5])
        XCTAssertEqual(result.values.count, 1)
        XCTAssertEqual(result.gradient.count, 3)
        XCTAssertEqual(result.values[0].stdDev, 1.004, accuracy: 0.001)
        let matrix: [Double] = [1, 0, 0, 0, 1, 0, 0, 0, 1]
        let same = try OutdoorSound.pointSourceLevelPropagate(
            values: [100, 1, 50], stdDevs: [1, 0, 0.5], correlation: matrix)
        XCTAssertEqual(same.values[0].stdDev, result.values[0].stdDev, accuracy: 1e-12)
    }

    func testComplexResultHasTwoOutputs() throws {
        let result = try OutdoorSound.delanyBazleyImpedancePropagate(
            values: [1000, 20000], stdDevs: [10, 200])
        XCTAssertEqual(result.values.count, 2)
        XCTAssertEqual(result.gradient.count, 4)
        let pair = try OutdoorSound.delanyBazleyImpedance(
            frequency: Measured(value: 1000, stdDev: 10),
            flowResistivity: Measured(value: 20000, stdDev: 200))
        XCTAssertEqual(pair.re.value, result.values[0].value, accuracy: 1e-12)
    }

    func testBadStandardDeviationAndWrongCounts() {
        XCTAssertThrowsError(try OutdoorSound.pointSourceLevelPropagate(
            values: [100, 1, 50], stdDevs: [-1, 0, 0])
        ) {
            XCTAssertEqual(($0 as? OutdoorSoundError)?.kind, .badStdDev)
        }
        XCTAssertThrowsError(try OutdoorSound.pointSourceLevelPropagate(
            values: [100, 1], stdDevs: [1, 0])
        ) {
            XCTAssertEqual(($0 as? OutdoorSoundError)?.kind, .invalidInput)
        }
        XCTAssertThrowsError(try OutdoorSound.pointSourceLevelPropagate(
            values: [100, 1, 50], stdDevs: [1, 0, 0], correlation: [1, 0])
        ) {
            XCTAssertEqual(($0 as? OutdoorSoundError)?.field, "correlation")
        }
    }
}
