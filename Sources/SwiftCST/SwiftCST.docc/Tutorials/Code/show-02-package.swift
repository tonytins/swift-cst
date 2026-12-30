// swift-tools-version: 6.3
import PackageDescription

let package = Package(
  name: "PostOffice",
  dependencies: [
    .package(url: "https://github.com/tonytins/swift-cst", from: "0.4.1"),
  ],
  targets: [
    .executableTarget(
      name: "PostOffice",
      dependencies: [.product(name: "SwiftCST", package: "swift-cst")]
    ),
  ]
)
