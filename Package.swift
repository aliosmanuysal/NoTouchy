// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NoTouchy",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "NoTouchy",
            path: "Sources/NoTouchy",
            linkerSettings: [
                .linkedFramework("Carbon"),
                .linkedFramework("IOKit"),
            ]
        )
    ]
)
