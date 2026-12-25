//
//  main.swift
//  LoopCE
//
//  Upstream uses SwiftUI's App/MenuBarExtra (macOS 13). Catalina needs a plain NSApplication.
//

import Cocoa

let app = NSApplication.shared
let appDelegate = AppDelegate()
app.delegate = appDelegate
app.run()
