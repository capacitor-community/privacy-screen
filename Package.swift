// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CapacitorCommunityPrivacyScreen",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "CapacitorCommunityPrivacyScreen",
            targets: ["PrivacyScreenPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor.git", from: "9.0.0")
    ],
    targets: [
        .target(
            name: "PrivacyScreenPlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor")
            ],
            path: "ios/Sources/PrivacyScreenPlugin"),
        .testTarget(
            name: "PrivacyScreenPluginTests",
            dependencies: ["PrivacyScreenPlugin"],
            path: "ios/Tests/PrivacyScreenPluginTests")
    ]
)
