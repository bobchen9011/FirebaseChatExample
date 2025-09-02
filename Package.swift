// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ChatExample",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "ChatExample",
            targets: ["ChatExample"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk", from: "10.0.0"),
        .package(url: "https://github.com/google/GoogleSignIn-iOS", from: "7.0.0"),
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "7.0.0")
    ],
    targets: [
        .target(
            name: "ChatExample",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "GoogleSignIn", package: "GoogleSignIn-iOS"),
                .product(name: "Kingfisher", package: "Kingfisher")
            ]
        )
    ]
)