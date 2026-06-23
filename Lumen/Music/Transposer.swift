import Foundation

/// Pure chord math: transposition, capo resolution, and "easy play" suggestions.
enum Transposer {

    static let sharpNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    static let flatNames  = ["C", "Db", "D", "Eb", "E", "F", "Gb", "G", "Ab", "A", "Bb", "B"]

    /// Index 0..11 for a note name (handles sharps and flats), or nil.
    static func index(of note: String) -> Int? {
        if let i = sharpNames.firstIndex(of: note) { return i }
        if let i = flatNames.firstIndex(of: note) { return i }
        return nil
    }

    /// Split a chord symbol into its root and the remaining quality/suffix.
    /// "Cmaj7" -> ("C", "maj7"), "Bb/D" -> ("Bb", "/D")
    static func split(_ chord: String) -> (root: String, suffix: String)? {
        guard let first = chord.first else { return nil }
        guard first.isLetter, ("A"..."G").contains(first) else { return nil }
        var root = String(first)
        var rest = String(chord.dropFirst())
        if let acc = rest.first, acc == "#" || acc == "b" {
            root.append(acc)
            rest = String(rest.dropFirst())
        }
        return (root, rest)
    }

    /// Transpose a chord symbol by a number of semitones. Slash chords transpose both parts.
    static func transpose(_ chord: String, by semitones: Int, preferFlats: Bool = false) -> String {
        if semitones == 0 { return chord }
        guard let (root, suffix) = split(chord), let rootIdx = index(of: root) else { return chord }

        let names = preferFlats ? flatNames : sharpNames
        let newRoot = names[((rootIdx + semitones) % 12 + 12) % 12]

        // Handle a bass note in the suffix (e.g. "/B").
        if let slash = suffix.firstIndex(of: "/") {
            let head = String(suffix[..<slash])
            let bass = String(suffix[suffix.index(after: slash)...])
            if let bassIdx = index(of: bass) {
                let newBass = names[((bassIdx + semitones) % 12 + 12) % 12]
                return newRoot + head + "/" + newBass
            }
            return newRoot + suffix
        }
        return newRoot + suffix
    }

    static func transpose(line: SongLine, by semitones: Int, preferFlats: Bool = false) -> SongLine {
        var copy = line
        copy.tokens = line.tokens.map { token in
            var t = token
            if let c = token.chord {
                t.chord = transpose(c, by: semitones, preferFlats: preferFlats)
            }
            return t
        }
        return copy
    }

    static func transpose(chords: [String], by semitones: Int, preferFlats: Bool = false) -> [String] {
        chords.map { transpose($0, by: semitones, preferFlats: preferFlats) }
    }

    /// Number of distinct accidentals/barre-prone roots — used to score how hard a chord set is.
    static func complexityScore(_ chords: [String]) -> Int {
        var score = 0
        for chord in chords {
            guard let (root, suffix) = split(chord) else { continue }
            if root.contains("#") || root.contains("b") { score += 2 }
            // Common barre roots on guitar.
            if ["F", "B", "F#", "Bb", "C#", "G#", "D#", "A#", "Eb", "Ab", "Db", "Gb"].contains(root) {
                score += 2
            }
            if suffix.contains("dim") || suffix.contains("aug") || suffix.contains("11") || suffix.contains("13") {
                score += 1
            }
        }
        return score
    }

    /// Find the capo position (0...11) that yields the simplest open-chord shapes.
    /// Returns the capo fret and the resulting (transposed-down) chord shapes.
    static func easyPlay(chords: [String]) -> (capo: Int, shapes: [String]) {
        var best = (capo: 0, score: complexityScore(chords), shapes: chords)
        for capo in 1...7 {
            // Capo raises pitch; to keep the same sound the played shapes move down `capo` semitones.
            let shapes = transpose(chords: chords, by: -capo)
            let score = complexityScore(shapes)
            if score < best.score {
                best = (capo: capo, score: score, shapes: shapes)
            }
        }
        return (best.capo, best.shapes)
    }
}
