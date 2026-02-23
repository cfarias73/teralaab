// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Teralab",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "Teralab",
            targets: ["Teralab"]),
    ],
    targets: [
        .target(
            name: "Teralab",
            path: "Teralab"),
    ]
)
