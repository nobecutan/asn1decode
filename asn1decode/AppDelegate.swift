//
//  AppDelegate.swift
//  asn1decode
//
//  Created by Christof Rath on 12.08.21.
//

import Cocoa
import WebKit

@main
class AppDelegate: NSObject, NSApplicationDelegate {

    var webView: WKWebView!

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Insert code here to initialize your application
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    func application(_ sender: NSApplication, openFile filename: String) -> Bool {
        // Not mainWindow: that is nil while the app is hidden or inactive
        let viewController = sender.windows.lazy.compactMap { $0.contentViewController as? ViewController }.first
        viewController?.docToLoad = URL(fileURLWithPath: filename)
        return viewController != nil
    }

}

