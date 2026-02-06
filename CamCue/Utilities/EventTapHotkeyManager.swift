//
//  EventTapHotkeyManager.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import AppKit
import ApplicationServices

@MainActor
final class EventTapHotkeyManager {

  static let shared = EventTapHotkeyManager()

  private var eventTap: CFMachPort?
  private var runLoopSource: CFRunLoopSource?
  private weak var state: AppState?

  func start(state: AppState) {
    self.state = state

    ensureAccessibilityPermissionPrompt()
    guard AXIsProcessTrusted() else {
      print("Accessibility permission not granted; event tap not started.")
      return
    }

    stop()

    // keyDown + tap disabled events
    let mask =
      (1 << CGEventType.keyDown.rawValue) |
      (1 << CGEventType.tapDisabledByTimeout.rawValue) |
      (1 << CGEventType.tapDisabledByUserInput.rawValue)

    let callback: CGEventTapCallBack = { proxy, type, cgEvent, userInfo in
      let manager = Unmanaged<EventTapHotkeyManager>
        .fromOpaque(userInfo!)
        .takeUnretainedValue()

      // ✅ Re-enable the tap if macOS disables it
      if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tap = manager.eventTap {
          CGEvent.tapEnable(tap: tap, enable: true)
          print("Event tap re-enabled after disable: \(type)")
        }
        return Unmanaged.passUnretained(cgEvent)
      }

      guard type == .keyDown else {
        return Unmanaged.passUnretained(cgEvent)
      }

      return manager.handleKeyDown(event: cgEvent)
    }

    let userInfo = Unmanaged.passUnretained(self).toOpaque()

    guard let tap = CGEvent.tapCreate(
      tap: .cgSessionEventTap,
      place: .headInsertEventTap,
      options: .defaultTap,
      eventsOfInterest: CGEventMask(mask),
      callback: callback,
      userInfo: userInfo
    ) else {
      print("Failed to create event tap.")
      return
    }

    eventTap = tap
    runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)

    if let src = runLoopSource {
      CFRunLoopAddSource(CFRunLoopGetMain(), src, .commonModes)
      CGEvent.tapEnable(tap: tap, enable: true)
      print("Event tap started.")
    }
  }

  func stop() {
    if let src = runLoopSource {
      CFRunLoopRemoveSource(CFRunLoopGetMain(), src, .commonModes)
    }
    runLoopSource = nil
    eventTap = nil
  }

  func restartIfTrusted() {
    guard let state else { return }
    start(state: state)
  }

  private func ensureAccessibilityPermissionPrompt() {
    let options: NSDictionary = [
      kAXTrustedCheckOptionPrompt.takeRetainedValue() as NSString: true
    ]
    _ = AXIsProcessTrustedWithOptions(options)
  }

    private func handleKeyDown(event: CGEvent) -> Unmanaged<CGEvent>? {
      guard let state else { return Unmanaged.passUnretained(event) }

      // Don’t interfere with Cmd/Opt combos
      let flags = event.flags
      if flags.contains(.maskCommand) || flags.contains(.maskAlternate) {
        return Unmanaged.passUnretained(event)
      }

      let keyCode = Int(event.getIntegerValueField(.keyboardEventKeycode))

      // Hotkeys we own
      let isOwnedHotkey: Bool = {
        switch keyCode {
        case 49, 53, 15, 126, 125, 124, 123: // Space, Esc, R, Up, Down, Right, Left
          return true
        default:
          return false
        }
      }()

      // If it’s not one of our hotkeys, NEVER swallow it.
      guard isOwnedHotkey else {
        return Unmanaged.passUnretained(event)
      }

      let visible = state.isNotchVisible || state.isFloatingVisible
      let isSpace = (keyCode == 49)

      // If hidden, only Space should be handled (to show+start). Everything else passes through.
      if !visible && !isSpace {
        return Unmanaged.passUnretained(event)
      }

      // Now that we KNOW it’s our hotkey + we intend to handle it:
      // swallow auto-repeat so holding arrows doesn’t spam
        let isRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        if isRepeat && !(isSpace && !visible) { return nil }

      switch keyCode {
      case 49: // Space
        if visible {
          togglePlay(state: state)
        } else {
          WindowManager.shared.showLastMode(state: state)
          state.prompter.start(speedPxPerSec: state.settings.speedPxPerSec)
        }
        return nil

      case 53: // Esc
        if visible {
          WindowManager.shared.hideAll(state: state)
          return nil
        }
        return Unmanaged.passUnretained(event)

      case 15: // R
        if visible { state.prompter.reset(); return nil }
        return Unmanaged.passUnretained(event)

      case 126: // Up
        if visible { bumpSpeed(state: state, delta: +5); return nil }
        return Unmanaged.passUnretained(event)

      case 125: // Down
        if visible { bumpSpeed(state: state, delta: -5); return nil }
        return Unmanaged.passUnretained(event)

      case 124: // Right
        if visible { bumpFontSize(state: state, delta: +1); return nil }
        return Unmanaged.passUnretained(event)

      case 123: // Left
        if visible { bumpFontSize(state: state, delta: -1); return nil }
        return Unmanaged.passUnretained(event)

      default:
        return Unmanaged.passUnretained(event)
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
