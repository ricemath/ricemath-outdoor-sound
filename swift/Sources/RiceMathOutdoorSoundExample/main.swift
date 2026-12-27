import Foundation
import RiceMathOutdoorSound

do {
    let level = try OutdoorSound.pointSourceLevel(
        soundPowerLevel: 100, directivityFactor: 1, distance: 50)
    print(String(format: "Receiver: %.3f dB", level))

    let measured = try OutdoorSound.pointSourceLevel(
        soundPowerLevel: Measured(value: 100, stdDev: 1),
        directivityFactor: Measured(value: 1),
        distance: Measured(value: 50, stdDev: 0.5))
    print(String(format: "Measured: %.3f dB, standard deviation %.3f dB",
                 measured.value, measured.stdDev))
    print("Note: \(measured.hasNote ? measured.noteText : "none")")

    _ = try OutdoorSound.kurzeAndersonAttenuation(fresnelNumber: -1)
} catch let error as OutdoorSoundError {
    print("\(error.kind): \(error.field)")
}
