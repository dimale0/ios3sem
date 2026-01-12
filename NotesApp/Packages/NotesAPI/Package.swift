// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NotesAPI",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "NotesAPI",
            targets: ["NotesAPI"]
        ),
    ],
    dependencies: [
        .package(path: "../NotesCore")
    ],
    targets: [
        .target(
            name: "NotesAPI",
            dependencies: [
                .product(name: "NotesCore", package: "NotesCore")
            ]
        ),
    ]
)
