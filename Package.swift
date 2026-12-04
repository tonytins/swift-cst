// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "SwiftCST",
  products: [
    // Products define the executables and libraries a package produces, making them visible to other packages.
    .library(
      name: "SwiftCST",
      targets: ["SwiftCST"],
    )
  ],
  dependencies: [
    // Adds the generate-documentation and preview-documentation commands. No target uses it.
    .package(url: "https://github.com/swiftlang/swift-docc-plugin", from: "1.5.0"),
  ],
  targets: [
    // Targets are the basic building blocks of a package, defining a module or a test suite.
    // Targets can depend on other targets in this package and products from dependencies.
    .target(
      name: "SwiftCST",
    ),
    .testTarget(
      name: "SwiftCSTTests",
      dependencies: ["SwiftCST"],
      resources: [
        .copy("Resources/uitext"),
      ],
    ),
  ],
  swiftLanguageModes: [.v6],
)
