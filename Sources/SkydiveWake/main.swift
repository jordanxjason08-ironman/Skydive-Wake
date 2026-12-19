import AppKit
if CommandLine.arguments.contains("--replay") {exit(runReplay())}
let application=NSApplication.shared
let delegate=AppDelegate()
application.delegate=delegate
application.run()
