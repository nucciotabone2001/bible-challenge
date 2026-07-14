//
//  Reading.swift
//  BibleChallenge
//
//  A single day of the 365-day reading plan.
//

import Foundation

/// One entry of the reading plan: the plan `day` (1...365) and the Scripture
/// `reference` to be read that day (e.g. "Genesis 1–3").
///
/// The type is `Identifiable`/`Hashable` so it can be used directly in SwiftUI
/// lists and `Codable` so it can be serialized when convenient (tests, caching).
struct Reading: Identifiable, Hashable, Codable {
    /// Plan day number, 1...365. Doubles as the stable identity.
    let day: Int

    /// Human-readable Scripture reference for the day, e.g. "Genesis 1–3".
    let reference: String

    var id: Int { day }
}
