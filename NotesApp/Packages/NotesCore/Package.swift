// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NotesCore",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "NotesCore",
            targets: ["NotesCore"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "NotesCore",
            dependencies: []
        ),
        .testTarget(
            name: "NotesCoreTests",
            dependencies: ["NotesCore"]
        ),
    ]
)
