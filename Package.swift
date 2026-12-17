// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Refreshable",
    platforms: [.iOS(.v16)],
    products: [.library(name: "Refreshable", targets: ["Refreshable"])],
    dependencies: [
        .package(url: "https://github.com/CoderMJLee/MJRefresh.git", from: "3.7.9"),
        .package(url: "https://github.com/siteline/swiftui-introspect.git", from: "27.1.0")
    ],
    targets: [
        .target(name: "Refreshable", dependencies: [
            .product(name: "MJRefresh", package: "MJRefresh"),
            .product(name: "SwiftUIIntrospect", package: "swiftui-introspect")
        ])
    ]
)
