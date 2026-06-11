// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "GymBangerW",
    platforms: [
        .watchOS(.v9),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "GymBangerWCore",
            targets: ["GymBangerWCore"]
        )
    ],
    targets: [
        .target(
            name: "GymBangerWCore",
            path: "Sources/GymBangerWCore"
        ),
        .testTarget(
            name: "GymBangerWCoreTests",
            dependencies: ["GymBangerWCore"],
            path: "Tests/GymBangerWCoreTests"
        )
    ]
)
