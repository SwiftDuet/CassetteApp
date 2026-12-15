// swift-tools-version: 6.4

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "CassetteApp",
    platforms: [.macOS(.v14)],
    traits: [
        .trait(
            name: "HotReloadable",
            description: """
            Shows the frontend from Vite's development server, at http://localhost:5173, rather than from the cassette, \
            so that it updates as it's edited, with Vite's hot module replacement. Scripts/HotRun.py starts both.
            """
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/SwiftDuet/SwiftDuet.git", branch: "main"),
    ],
    targets: [
        // The cassette target: `Main.cassette`, the frontend of `FrontendSource` as `Scripts/BuildFrontend.py` builds it
        // into `Sources/Frontend`, and `Scripts/Run.py` packs it, and `Main.cassette.c`, which embeds it in the
        // executable. Neither is committed: pack the cassette before building.
        .target(
            name: "FrontendCassette",
            dependencies: [
                .product(name: "Cassette", package: "SwiftDuet"),
            ]
        ),
        // The application, which shows the cassette, or Vite's development server with `HotReloadable`.
        // The application's identity, which sd-cli bundle writes into AppIdentity.swift as Distribute.yaml's profile says.
        .target(name: "SDBundlerMailbox"),
        .executableTarget(
            name: "CassetteApp",
            dependencies: [
                "SDBundlerMailbox",
                .product(name: "SwiftDuet", package: "SwiftDuet"),
                .product(name: "Cassette", package: "SwiftDuet"),
                .product(name: "CassettePacking", package: "SwiftDuet"),
                "FrontendCassette",
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "CassetteAppTests",
            dependencies: [
                "CassetteApp",
                .product(name: "Cassette", package: "SwiftDuet"),
                .product(name: "CassettePacking", package: "SwiftDuet"),
            ],
            swiftSettings: swiftSettings
        ),
    ]
)
