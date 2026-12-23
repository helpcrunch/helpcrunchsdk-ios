// swift-tools-version:5.9
// The public package of HelpCrunchSDK (helpcrunch/helpcrunchsdk-ios). The release workflow commits the binary
// next to this file and tags the commit with the version, as in 4.x.

import PackageDescription

let package = Package(
    name: "HelpCrunchSDK",
    platforms: [
        .iOS(.v17),
        .macCatalyst(.v17),
    ],
    products: [
        .library(
            name: "HelpCrunchSDK",
            targets: ["HelpCrunchSDK"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "HelpCrunchSDK",
            path: "HelpCrunchSDK.xcframework"
        ),
    ]
)
