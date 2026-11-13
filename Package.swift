// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Murmure",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Murmure", targets: ["Murmure"])
    ],
    dependencies: [
        .package(url: "https://github.com/argmaxinc/WhisperKit.git", from: "0.9.0")
    ],
    targets: [
        .executableTarget(
            name: "Murmure",
            dependencies: [
                .product(name: "WhisperKit", package: "WhisperKit")
            ],
            path: "Sources/Murmure"
        )
    ]
)
