// Turns the display off once there has been no keyboard/mouse input for the system's
// displaysleep minutes. Bluetooth/USB reconnects and coreaudiod's audio-playback assertion
// keep macOS from doing this itself; apps' display-sleep assertions (e.g. Chrome's
// "Video Wake Lock" while a visible video plays) are still honored.
// A reconnecting Bluetooth mouse wakes the display without input, so the check also runs
// right after every display wake to put it back to sleep at once.
// Build: swiftc -O -o ~/.local/bin/display-idle-off ~/.config/display-idle-off/display-idle-off.swift
import CoreGraphics
import Foundation

func pmset(_ args: String...) -> String {
  let process = Process()
  process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
  process.arguments = args
  let output = Pipe()
  process.standardOutput = output
  try! process.run()
  let data = output.fileHandleForReading.readDataToEndOfFile()
  process.waitUntilExit()
  return String(decoding: data, as: UTF8.self)
}

let inputEvents: [CGEventType] = [
  .keyDown, .flagsChanged, .mouseMoved, .leftMouseDown, .rightMouseDown, .otherMouseDown,
  .leftMouseDragged, .rightMouseDragged, .otherMouseDragged, .scrollWheel,
]

func sleepDisplayIfIdle() {
  let idleSeconds = inputEvents
    .map { CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: $0) }
    .min()!

  let displaySleepMinutes = Int(
    pmset("-g").split(separator: "\n")
      .first { $0.contains(" displaysleep ") }!
      .split(separator: " ")[1]
  )!

  let appBlocksDisplaySleep = pmset("-g", "assertions").split(separator: "\n").contains {
    ($0.contains(" PreventUserIdleDisplaySleep named:") || $0.contains(" NoDisplaySleepAssertion named:"))
      && !$0.contains("(coreaudiod)")
  }

  let displayAwake = CGDisplayIsAsleep(CGMainDisplayID()) == 0

  if displaySleepMinutes > 0 && idleSeconds >= Double(displaySleepMinutes * 60)
    && displayAwake && !appBlocksDisplaySleep
  {
    _ = pmset("displaysleepnow")
  }
}

var displayWasAsleep = false
Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
  let displayAsleep = CGDisplayIsAsleep(CGMainDisplayID()) != 0
  if displayWasAsleep && !displayAsleep { sleepDisplayIfIdle() }
  displayWasAsleep = displayAsleep
}
Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in sleepDisplayIfIdle() }
sleepDisplayIfIdle()
RunLoop.main.run()
