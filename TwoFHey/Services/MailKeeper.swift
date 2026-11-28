//
//  MailKeeper.swift
//  2FHey
//
//  Fork: Apple's AutoFill offers emailed codes only from Apple Mail, and Mail only fetches while
//  it runs. This keeps Mail open, hidden and in the background, and reopens it if it quits.
//

import Cocoa

enum MailKeeper {
    static let bundleID = "com.apple.mail"
    private static var timer: Timer?

    static var isRunning: Bool { !NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).isEmpty }

    static func update(enabled: Bool) {
        timer?.invalidate()
        timer = nil
        guard enabled else { return }
        openHidden()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in openHidden() }
    }

    /// For switching the setting off: Mail was only open for the codes.
    static func quit() { NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).forEach { $0.terminate() } }

    private static func openHidden() {
        guard !isRunning, let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return }
        let config = NSWorkspace.OpenConfiguration()
        config.activates = false
        config.hides = true
        config.addsToRecentItems = false
        NSWorkspace.shared.openApplication(at: url, configuration: config)
    }
}
