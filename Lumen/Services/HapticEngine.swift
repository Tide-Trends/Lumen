import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Thin wrapper over the system feedback generators so the rest of the app
/// can speak in musical terms (accent, tick, lock). No-ops on platforms or
/// simulators without a Taptic Engine.
final class HapticEngine {
    static let shared = HapticEngine()

    #if canImport(UIKit)
    private let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let rigid = UIImpactFeedbackGenerator(style: .rigid)
    private let soft = UIImpactFeedbackGenerator(style: .soft)
    private let selection = UISelectionFeedbackGenerator()
    #endif

    var enabled = true

    func prepare() {
        #if canImport(UIKit)
        heavy.prepare(); light.prepare(); rigid.prepare(); soft.prepare()
        #endif
    }

    /// Deep accent for beat 1 of a measure.
    func accent() {
        guard enabled else { return }
        #if canImport(UIKit)
        heavy.impactOccurred(intensity: 1.0)
        #endif
    }

    /// Snappier click for beats 2–4.
    func tick() {
        guard enabled else { return }
        #if canImport(UIKit)
        light.impactOccurred(intensity: 0.7)
        #endif
    }

    /// Crisp single click when a string locks perfectly in tune.
    func lock() {
        guard enabled else { return }
        #if canImport(UIKit)
        rigid.impactOccurred(intensity: 1.0)
        #endif
    }

    /// Soft pulse used while a string is flat/sharp.
    func pulse(intensity: CGFloat) {
        guard enabled else { return }
        #if canImport(UIKit)
        soft.impactOccurred(intensity: max(0.2, min(1.0, intensity)))
        #endif
    }

    func select() {
        guard enabled else { return }
        #if canImport(UIKit)
        selection.selectionChanged()
        #endif
    }
}
