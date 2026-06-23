import Foundation

/// A guitar chord voicing. `frets` is low → high string.
/// -1 = muted, 0 = open, n = fret number relative to `baseFret`.
struct ChordShape: Hashable {
    var frets: [Int]
    var baseFret: Int = 1
}

/// Resolves chord symbols to fingering shapes for the diagram renderer.
/// Unknown chords are derived by transposing a known shape, so the
/// inventory always renders something crisp instead of a blank box.
enum ChordLibrary {

    static let shapes: [String: ChordShape] = [
        "C":     ChordShape(frets: [-1, 3, 2, 0, 1, 0]),
        "Cmaj7": ChordShape(frets: [-1, 3, 2, 0, 0, 0]),
        "C7":    ChordShape(frets: [-1, 3, 2, 3, 1, 0]),
        "Cadd9": ChordShape(frets: [-1, 3, 2, 0, 3, 0]),
        "C/E":   ChordShape(frets: [0, 3, 2, 0, 1, 0]),
        "C/B":   ChordShape(frets: [-1, 2, 2, 0, 1, 0]),
        "Cm":    ChordShape(frets: [-1, 3, 5, 5, 4, 3], baseFret: 1),
        "D":     ChordShape(frets: [-1, -1, 0, 2, 3, 2]),
        "Dm":    ChordShape(frets: [-1, -1, 0, 2, 3, 1]),
        "Dm7":   ChordShape(frets: [-1, -1, 0, 2, 1, 1]),
        "Dmaj7": ChordShape(frets: [-1, -1, 0, 2, 2, 2]),
        "D7":    ChordShape(frets: [-1, -1, 0, 2, 1, 2]),
        "D/F#":  ChordShape(frets: [2, -1, 0, 2, 3, 2]),
        "E":     ChordShape(frets: [0, 2, 2, 1, 0, 0]),
        "Em":    ChordShape(frets: [0, 2, 2, 0, 0, 0]),
        "Em7":   ChordShape(frets: [0, 2, 2, 0, 3, 0]),
        "E7":    ChordShape(frets: [0, 2, 0, 1, 0, 0]),
        "E7sus4":ChordShape(frets: [0, 2, 0, 2, 0, 0]),
        "F":     ChordShape(frets: [1, 3, 3, 2, 1, 1]),
        "Fmaj7": ChordShape(frets: [-1, -1, 3, 2, 1, 0]),
        "Fadd9": ChordShape(frets: [-1, -1, 3, 2, 1, 3]),
        "Fm":    ChordShape(frets: [1, 3, 3, 1, 1, 1]),
        "G":     ChordShape(frets: [3, 2, 0, 0, 0, 3]),
        "G7":    ChordShape(frets: [3, 2, 0, 0, 0, 1]),
        "Gmaj7": ChordShape(frets: [3, 2, 0, 0, 0, 2]),
        "G/B":   ChordShape(frets: [-1, 2, 0, 0, 0, 3]),
        "Gm":    ChordShape(frets: [3, 5, 5, 3, 3, 3], baseFret: 1),
        "A":     ChordShape(frets: [-1, 0, 2, 2, 2, 0]),
        "Am":    ChordShape(frets: [-1, 0, 2, 2, 1, 0]),
        "Am7":   ChordShape(frets: [-1, 0, 2, 0, 1, 0]),
        "Amaj7": ChordShape(frets: [-1, 0, 2, 1, 2, 0]),
        "A7":    ChordShape(frets: [-1, 0, 2, 0, 2, 0]),
        "A7sus4":ChordShape(frets: [-1, 0, 2, 0, 3, 0]),
        "B":     ChordShape(frets: [-1, 2, 4, 4, 4, 2], baseFret: 1),
        "Bm":    ChordShape(frets: [-1, 2, 4, 4, 3, 2], baseFret: 1),
        "Bm7":   ChordShape(frets: [-1, 2, 0, 2, 0, 2]),
        "B7":    ChordShape(frets: [-1, 2, 1, 2, 0, 2]),
        "Bb":    ChordShape(frets: [-1, 1, 3, 3, 3, 1]),
        "F#":    ChordShape(frets: [2, 4, 4, 3, 2, 2]),
        "F#m":   ChordShape(frets: [2, 4, 4, 2, 2, 2]),
        "Dsus2": ChordShape(frets: [-1, -1, 0, 2, 3, 0]),
        "Dsus4": ChordShape(frets: [-1, -1, 0, 2, 3, 3]),
        "Asus2": ChordShape(frets: [-1, 0, 2, 2, 0, 0]),
        "Asus4": ChordShape(frets: [-1, 0, 2, 2, 3, 0]),
        "Esus4": ChordShape(frets: [0, 2, 2, 2, 0, 0]),
        "Gsus4": ChordShape(frets: [3, 3, 0, 0, 1, 3]),
        "Csus2": ChordShape(frets: [-1, 3, 0, 0, 1, 0]),
        "Csus4": ChordShape(frets: [-1, 3, 3, 0, 1, 1])
    ]

    static func shape(for chord: String) -> ChordShape? {
        if let exact = shapes[chord] { return exact }
        // Derive from a transposed neighbour so every chord has a voicing.
        guard let (root, suffix) = Transposer.split(chord),
              let rootIdx = Transposer.index(of: root) else { return nil }
        for delta in 1...11 {
            let downIdx = ((rootIdx - delta) % 12 + 12) % 12
            let candidate = Transposer.sharpNames[downIdx] + suffix
            if let base = shapes[candidate] {
                let shifted = base.frets.map { $0 <= 0 ? $0 : $0 }
                return ChordShape(frets: shifted, baseFret: base.baseFret + delta)
            }
        }
        return nil
    }
}
