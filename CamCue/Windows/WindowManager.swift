//
//  WindowManager.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import SwiftUI
import AppKit

@MainActor
final class WindowManager: NSObject {
  static let shared = WindowManager()

  private var notchPanel: NotchPanel?
  private var floatingWindow: PrompterWindow?

  func showNotch(state: AppState) {
    // Hide floating if showing notch
    floatingWindow?.orderOut(nil)
    state.isFloatingVisible = false

    notchPanel?.orderOut(nil)

    let panel = NotchPanel(
      rootView: NotchPrompterView().environmentObject(state)
    )
    panel.applyDiscreetMode(state.settings.discreetMode)
    panel.orderFrontRegardless()

    notchPanel = panel

    state.isNotchVisible = true
    state.lastMode = .notch

    // ✅ Only run tap while visible
    EventTapHotkeyManager.shared.restartIfTrusted()
  }

  func showFloating(state: AppState) {
    // Hide notch if showing floating
    notchPanel?.orderOut(nil)
    state.isNotchVisible = false

    if floatingWindow == nil {
      let win = PrompterWindow(
        rootView: NotchPrompterView().environmentObject(state)
      )

      // ✅ Keep state & hotkeys consistent when user closes the window
      win.onClose = { [weak state] in
        Task { @MainActor in
          guard let state else { return }
          state.isFloatingVisible = false

          // If nothing visible anymore, stop hotkeys
          if !state.isNotchVisible && !state.isFloatingVisible {
            EventTapHotkeyManager.shared.stop()
          }
        }
      }

      floatingWindow = win
    }

    floatingWindow?.applyDiscreetMode(state.settings.discreetMode)
    floatingWindow?.makeKeyAndOrderFront(nil)

    state.isFloatingVisible = true
    state.lastMode = .floating

    // ✅ Only run tap while visible
    EventTapHotkeyManager.shared.restartIfTrusted()
  }

  func showLastMode(state: AppState) {
    switch state.lastMode {
    case .notch:
      showNotch(state: state)
    case .floating:
      showFloating(state: state)
    }
  }

  func hideAll(state: AppState) {
    notchPanel?.orderOut(nil)
    floatingWindow?.orderOut(nil)

    state.isNotchVisible = false
    state.isFloatingVisible = false

    // ✅ Stop tap when hidden
    EventTapHotkeyManager.shared.stop()
  }

  // Optional convenience (nice UX): hide only current mode
  func hideCurrent(state: AppState) {
    if state.isNotchVisible {
      notchPanel?.orderOut(nil)
      state.isNotchVisible = false
    }
    if state.isFloatingVisible {
      floatingWindow?.orderOut(nil)
      state.isFloatingVisible = false
    }
    if !state.isNotchVisible && !state.isFloatingVisible {
      EventTapHotkeyManager.shared.stop()
    }
  }
}
