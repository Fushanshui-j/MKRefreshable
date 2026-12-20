// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKRefreshable",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKRefreshable", targets: ["MKRefreshable"])],
    dependencies: [
        .package(url: "https://github.com/CoderMJLee/MJRefresh.git", from: "3.7.9"),
        .package(url: "https://github.com/siteline/swiftui-introspect.git", from: "27.1.0")
    ],
    targets: [
        .target(name: "MKRefreshable", dependencies: [
            .product(name: "MJRefresh", package: "MJRefresh"),
            .product(name: "SwiftUIIntrospect", package: "swiftui-introspect")
        ], path: "MKRefreshable/Classes")
    ]
)
