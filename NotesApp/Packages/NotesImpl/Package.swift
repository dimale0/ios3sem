// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NotesImpl",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "NotesImpl",
            targets: ["NotesImpl"]
        ),
    ],
    dependencies: [
        .package(path: "../NotesCore"),
        .package(path: "../NotesAPI")
    ],
    targets: [
        .target(
            name: "NotesImpl",
            dependencies: [
                .product(name: "NotesCore", package: "NotesCore"),
                .product(name: "NotesAPI", package: "NotesAPI")
            ]
        ),
        .testTarget(
            name: "NotesImplTests",
            dependencies: ["NotesImpl"]
        ),
    ]
)
