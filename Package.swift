// swift-tools-version: 6.0
import PackageDescription
let package = Package(
    name: "SkydiveWake",
    platforms: [.macOS("26.0")],
    products: [.executable(name: "SkydiveWake", targets: ["SkydiveWake"])],
    targets: [
        .target(name: "CSpeech", publicHeadersPath: "include", linkerSettings: [
            .unsafeFlags(["-L", ".vendor/lib", "-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks", "-Xlinker", "-rpath", "-Xlinker", ".vendor/lib"]),
            .linkedLibrary("sherpa-onnx-c-api")]),
        .target(name: "WakeCore"),
        .executableTarget(name: "SkydiveWake", dependencies: ["WakeCore", "CSpeech"]),
        .testTarget(name: "WakeCoreTests", dependencies: ["WakeCore"])
    ], swiftLanguageModes: [.v5]
)
