// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "DistributedActorExample",
    platforms: [
        .macOS(.v15)
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-distributed-actors.git", branch: "main"),
        .package(url: "https://github.com/vapor/vapor.git", from: "4.99.0")
    ],
    targets: [
        .executableTarget(
            name: "DistributedActorExample",
            dependencies: [
                .product(name: "DistributedCluster", package: "swift-distributed-actors"),
                .product(name: "Vapor", package: "vapor")
            ],
            path: "Sources"
        )
    ]
)
