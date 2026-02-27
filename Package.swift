// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SaathiLearn",
    platforms: [
        .iOS(.v17)
    ],
    targets: [
        .executableTarget(
            name: "SaathiLearn",
            path: "Sources"
        )
    ]
)
