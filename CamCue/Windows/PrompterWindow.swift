//
//  PrompterWindow.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import AppKit
import SwiftUI

final class PrompterWindow: NSWindow {

  var onClose: (() -> Void)?

  convenience init(rootView: some View) {
    let hosting = NSHostingView(rootView: rootView)

    self.init(
      contentRect: NSRect(x: 260, y: 260, width: 980, height: 300),
      styleMask: [.titled, .closable, .miniaturizable, .resizable],
      backing: .buffered,
      defer: false
    )

    title = "CamCue Prompter"
    contentView = hosting
    isReleasedWhenClosed = false

    level = .floating
    collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
  }

  override func close() {
    super.close()
    onClose?()
  }

  func applyDiscreetMode(_ enabled: Bool) {
    sharingType = enabled ? .none : .readOnly
  }
}
