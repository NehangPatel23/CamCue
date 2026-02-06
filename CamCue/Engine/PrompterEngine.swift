//
//  PrompterEngine.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import Foundation
import Combine

@MainActor
final class PrompterEngine: ObservableObject {

  @Published var isRunning: Bool = false
  @Published var position: CGFloat = 0          // render position used by UI

  private var pos: Double = 0                   // ✅ high-precision internal position
  private var speedPxPerSec: Double = 28
  private var maxPosition: Double = Double.greatestFiniteMagnitude

  private let displayLink = DisplayLink()
  private var lastT: CFTimeInterval?

  func setMaxPosition(_ newMax: CGFloat) {
    maxPosition = max(0, Double(newMax))

    if pos > maxPosition {
      pos = maxPosition
      position = CGFloat(pos)
      stop()
    }
  }

  func start(speedPxPerSec: Double) {
    guard !isRunning else { return }
    isRunning = true

    self.speedPxPerSec = max(1, speedPxPerSec)
    lastT = nil

    displayLink.start { [weak self] now in
      guard let self else { return }
      self.tick(now: now)
    }
  }

  private func tick(now: CFTimeInterval) {
    if lastT == nil {
      lastT = now
      return
    }

    let dt = now - (lastT ?? now)
    lastT = now

    // Prevent huge jumps if system stalls
    let clamped = min(0.05, max(0.0, dt))

    // ✅ accumulate smoothly in Double space
    pos += speedPxPerSec * clamped

    if pos >= maxPosition {
      pos = maxPosition
      position = CGFloat(pos)
      stop()
      return
    }

    // ✅ render position (no floor/round here)
    position = CGFloat(max(0, pos))
  }

  func updateSpeed(_ speedPxPerSec: Double) {
    self.speedPxPerSec = max(1, speedPxPerSec)
  }

  func stop() {
    isRunning = false
    displayLink.stop()
    lastT = nil
  }
    
    func reset() {
      setPosition(0)
    }

    func nudge(by delta: CGFloat) {
      setPosition(position + delta)
    }

    func setPosition(_ newPos: CGFloat) {
      let clamped = min(CGFloat(maxPosition), max(0, newPos))
      pos = Double(clamped)
      position = clamped
    }

}
