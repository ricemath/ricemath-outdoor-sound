// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RiceMathOutdoorSound",
    products: [
        .library(name: "RiceMathOutdoorSound", targets: ["RiceMathOutdoorSound"]),
        .executable(name: "RiceMathOutdoorSoundExample", targets: ["RiceMathOutdoorSoundExample"]),
    ],
    targets: [
        .systemLibrary(name: "CRiceMathOutdoorSound", path: "Sources/CRiceMathOutdoorSound"),
        .target(name: "RiceMathOutdoorSound", dependencies: ["CRiceMathOutdoorSound"]),
        .executableTarget(
            name: "RiceMathOutdoorSoundExample", dependencies: ["RiceMathOutdoorSound"]),
        .testTarget(
            name: "RiceMathOutdoorSoundTests",
            dependencies: ["RiceMathOutdoorSound"],
            path: "tests/RiceMathOutdoorSoundTests"),
    ],
    swiftLanguageModes: [.v6]
)
