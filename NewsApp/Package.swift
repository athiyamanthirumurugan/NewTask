// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "NewsApp",
    platforms: [.iOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.8.0"),
    ],
    targets: []
)