//
//  DisplayLink.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import AppKit
import QuartzCore

final class DisplayLink {
  private var link: CADisplayLink?
  private var callback: ((CFTimeInterval) -> Void)?

  private final class Target: NSObject {
    var onTick: ((CADisplayLink) -> Void)?

    @objc func tick(_ sender: CADisplayLink) {
      onTick?(sender)
    }
  }

  private let target = Target()

  /// Starts a display-synced tick on the main run loop.
  /// Uses AppKit’s NSScreen.displayLink(target:selector:) (macOS 14+).
  func start(_ callback: @escaping (CFTimeInterval) -> Void) {
    stop()

    self.callback = callback
    target.onTick = { [weak self] dl in
      // CADisplayLink.timestamp is in seconds
      self?.callback?(dl.timestamp)
    }

    let screen = NSScreen.main ?? NSScreen.screens.first
    guard let screen else { return }

    // ✅ AppKit-provided CADisplayLink (no CVDisplayLink deprecation)
    let dl = screen.displayLink(target: target, selector: #selector(Target.tick(_:)))
    dl.add(to: .main, forMode: .common)

    link = dl
  }

  func stop() {
    link?.invalidate()
    link = nil
    callback = nil
    target.onTick = nil
  }

  deinit { stop() }
}
