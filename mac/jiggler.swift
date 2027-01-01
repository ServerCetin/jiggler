// jiggler for macOS: nudges the mouse by 1 px when the user is idle and blocks sleep.
// Only acts when the user is idle, so it never fights real mouse use.
import Foundation
import CoreGraphics
import ApplicationServices
import IOKit.pwr_mgt

let env = ProcessInfo.processInfo.environment
let interval = Double(env["JIGGLER_INTERVAL"] ?? "") ?? 30   // check every N seconds
let idleThreshold = Double(env["JIGGLER_IDLE"] ?? "") ?? 25  // act when idle >= N seconds
let once = CommandLine.arguments.contains("--once")

if CommandLine.arguments.contains("--check") {
    let trusted = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary)
    print(trusted ? "trusted" : "untrusted"); exit(trusted ? 0 : 1)
}

if !AXIsProcessTrusted() {
    FileHandle.standardError.write("jiggler: Accessibility izni yok, mouse olayi gonderilemez (yalniz uyku engeli calisir)\n".data(using: .utf8)!)
}

// Keep display and system awake for the process lifetime (released on exit).
var displayAssertion: IOPMAssertionID = 0
IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                            IOPMAssertionLevel(kIOPMAssertionLevelOn), "jiggler" as CFString, &displayAssertion)

let anyInput = unsafeBitCast(UInt32.max, to: CGEventType.self)
func idleSeconds() -> Double {
    CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput)
}

var userActivity: IOPMAssertionID = 0  // reused, otherwise every nudge leaves one behind
func jiggle() {
    let src = CGEventSource(stateID: .hidSystemState)
    let pos = CGEvent(source: nil)?.location ?? .zero
    for p in [CGPoint(x: pos.x + 1, y: pos.y), pos] {
        CGEvent(mouseEventSource: src, mouseType: .mouseMoved, mouseCursorPosition: p, mouseButton: .left)?
            .post(tap: .cghidEventTap)
        usleep(30_000)
    }
    IOPMAssertionDeclareUserActivity("jiggler" as CFString, kIOPMUserActiveLocal, &userActivity)
}

repeat {
    if idleSeconds() >= idleThreshold { jiggle() }
    if once { break }
    Thread.sleep(forTimeInterval: interval)
} while true
