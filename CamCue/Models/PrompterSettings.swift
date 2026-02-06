//
//  PrompterSettings.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import Foundation

struct PrompterSettings: Codable, Equatable {
  var discreetMode: Bool = true

  var fontSize: Double = 22
  var lineSpacing: Double = 6

  // ✅ minimum 1
  var speedPxPerSec: Double = 28

  // ✅ Follow Mode
  var followMode: Bool = true

  /// 0.0 (top) … 1.0 (bottom). Typical prompter guide ~0.45
  var guideYRatio: Double = 0.45
}
