//
//  NotchPanel.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import AppKit
import SwiftUI

final class NotchPanel: NSPanel {

  convenience init(rootView: some View) {
    let hosting = NSHostingView(rootView: rootView)

    self.init(
      contentRect: NotchPanel.defaultFrame(),
      styleMask: [.borderless],
      backing: .buffered,
      defer: false
    )
      
      print("NotchPanel frame:", frame)

    contentView = hosting
    isFloatingPanel = true
    acceptsMouseMovedEvents = true


    isOpaque = false
    backgroundColor = .clear
    hasShadow = false
    self.ignoresMouseEvents = false


    level = .statusBar

    collectionBehavior = [
      .canJoinAllSpaces,
      .fullScreenAuxiliary,
      .ignoresCycle
    ]

    becomesKeyOnlyIfNeeded = true
    isMovableByWindowBackground = true
  }

  static func defaultFrame() -> NSRect {
    let screen = NSScreen.main ?? NSScreen.screens.first!

    let width: CGFloat = 820
    let height: CGFloat = 240

    let x = screen.frame.midX - width / 2
    let y = screen.frame.maxY - height - 18

    return NSRect(x: x, y: y, width: width, height: height)
  }

  func applyDiscreetMode(_ enabled: Bool) {
    if enabled {
      self.sharingType = .none
    } else {
      self.sharingType = .readOnly
    }
  }
}
