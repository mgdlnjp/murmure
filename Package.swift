// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Murmure",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Murmure", targets: ["Murmure"])
    ],
    dependencies: [
        .package(url: "https://github.com/argmaxinc/WhisperKit.git", from: "0.9.0"),
        .package(url: "https://github.com/FluidInference/FluidAudio.git", from: "0.18.7")
    ],
    targets: [
        .executableTarget(
            name: "Murmure",
            dependencies: [
                .product(name: "WhisperKit", package: "WhisperKit"),
                .product(name: "FluidAudio", package: "FluidAudio")
            ],
            path: "Sources/Murmure"
        )
    ]
)
