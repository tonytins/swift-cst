// swift-tools-version: 6.3
import PackageDescription

let package = Package(
  name: "PostOffice",
  dependencies: [
    .package(name: "swift-cst", path: ".."),
  ],
  targets: [
    .executableTarget(
      name: "PostOffice",
      dependencies: [.product(name: "SwiftCST", package: "swift-cst")]
    ),
  ]
)
