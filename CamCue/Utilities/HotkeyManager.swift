//
//  HotkeyManager.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import AppKit

@MainActor
final class HotkeyManager {

  static let shared = HotkeyManager()

  private var globalMonitor: Any?
  private var localMonitor: Any?

  func start(state: AppState) {
    stop()

//    localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
//      self.handle(event: event, state: state)
//      return event
//    }

//    globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { event in
//      self.handle(event: event, state: state)
//    }
  }

  func stop() {
    if let g = globalMonitor { NSEvent.removeMonitor(g) }
    if let l = localMonitor { NSEvent.removeMonitor(l) }
    globalMonitor = nil
    localMonitor = nil
  }

  private func handle(event: NSEvent, state: AppState) {
    if event.modifierFlags.contains(.command) || event.modifierFlags.contains(.option) {
      return
    }

    let visible = state.isNotchVisible || state.isFloatingVisible

    switch event.keyCode {
    case 49: // Space
      if visible {
        togglePlay(state: state)
      } else {
        // ✅ Remember last mode: show last mode + start
        WindowManager.shared.showLastMode(state: state)
        state.prompter.start(speedPxPerSec: state.settings.speedPxPerSec)
      }

    case 53: // Esc
      // Esc when hidden => no-op
      if visible {
        WindowManager.shared.hideAll(state: state)
      }

    case 15: // R
      if visible {
        state.prompter.reset()
      }

    case 126: // Up
      if visible { bumpSpeed(state: state, delta: +5) }

    case 125: // Down
      if visible { bumpSpeed(state: state, delta: -5) }

    case 124: // Right
      if visible { bumpFontSize(state: state, delta: +1) }

    case 123: // Left
      if visible { bumpFontSize(state: state, delta: -1) }

    default:
      break
    }
  }

  private func togglePlay(state: AppState) {
    if state.prompter.isRunning {
      state.prompter.stop()
    } else {
      state.prompter.start(speedPxPerSec: state.settings.speedPxPerSec)
    }
  }

  private func bumpSpeed(state: AppState, delta: Double) {
    let newVal = max(1, min(200, state.settings.speedPxPerSec + delta))
    state.settings.speedPxPerSec = newVal
    state.prompter.updateSpeed(newVal)
  }

  private func bumpFontSize(state: AppState, delta: Double) {
    let newVal = max(14, min(44, state.settings.fontSize + delta))
    state.settings.fontSize = newVal
  }
}
