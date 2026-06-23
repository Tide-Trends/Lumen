import SwiftUI

// MARK: - Instrument

enum Instrument: String, CaseIterable, Identifiable, Codable {
    case acoustic, electric, bass, classical
    var id: String { rawValue }

    var title: String {
        switch self {
        case .acoustic: return "Acoustic"
        case .electric: return "Electric"
        case .bass: return "Bass"
        case .classical: return "Classical"
        }
    }

    var symbol: String {
        switch self {
        case .acoustic: return "guitars"
        case .electric: return "guitars.fill"
        case .bass: return "guitars"
        case .classical: return "guitars"
        }
    }
}

// MARK: - Music service

enum MusicService: String, CaseIterable, Identifiable, Codable {
    case appleMusic, spotify, ultimateGuitar
    var id: String { rawValue }

    var title: String {
        switch self {
        case .appleMusic: return "Apple Music"
        case .spotify: return "Spotify"
        case .ultimateGuitar: return "Ultimate Guitar Pro"
        }
    }

    var shortTitle: String {
        switch self {
        case .appleMusic: return "Apple Music"
        case .spotify: return "Spotify"
        case .ultimateGuitar: return "UG Pro"
        }
    }

    var blurb: String {
        switch self {
        case .appleMusic: return "Sync your library, playlists, and now playing track."
        case .spotify: return "Import playlists and match them to playable tabs."
        case .ultimateGuitar: return "Stream official interactive tabs, stems, and backing tracks."
        }
    }

    var symbol: String {
        switch self {
        case .appleMusic: return "music.note"
        case .spotify: return "dot.radiowaves.left.and.right"
        case .ultimateGuitar: return "guitars.fill"
        }
    }

    var tint: Color {
        switch self {
        case .appleMusic: return Color(hex: 0xFA2D48)
        case .spotify: return Color(hex: 0x1ED760)
        case .ultimateGuitar: return Color(hex: 0xFF7A00)
        }
    }

    /// UG Pro uses a native credential gateway; the streaming services use OAuth.
    var requiresLogin: Bool { self == .ultimateGuitar }
}

// MARK: - Tuning

struct Tuning: Equatable, Codable {
    var name: String
    /// Low → high, e.g. ["E","A","D","G","B","E"]
    var strings: [String]
    var isStandard: Bool

    static let standard = Tuning(name: "Standard", strings: ["E", "A", "D", "G", "B", "E"], isStandard: true)
    static let dropD = Tuning(name: "Drop D", strings: ["D", "A", "D", "G", "B", "E"], isStandard: false)
    static let dadgad = Tuning(name: "DADGAD", strings: ["D", "A", "D", "G", "A", "D"], isStandard: false)
}

// MARK: - Chord + lyric tokens

/// A single syllable column: an optional chord that sits exactly above the lyric.
struct ChordToken: Identifiable, Hashable {
    let id = UUID()
    var lyric: String
    var chord: String?

    init(_ lyric: String, _ chord: String? = nil) {
        self.lyric = lyric
        self.chord = chord
    }
}

struct SongLine: Identifiable, Hashable {
    let id = UUID()
    var section: String?
    var tokens: [ChordToken]
    var beats: Double
    var isInstrumental: Bool = false
}

/// A block of tab notation (6 string rows) with the lyric/chord line that aligns beneath it.
struct TabBlock: Identifiable, Hashable {
    let id = UUID()
    var section: String?
    /// 6 rows of monospaced tab, low → high string. Already padded to equal width.
    var rows: [String]
    var caption: String?
}

// MARK: - Song

struct Song: Identifiable, Hashable {
    let id: UUID
    var title: String
    var artist: String
    var album: String
    var service: MusicService
    var originalKey: String
    var tuning: Tuning
    var capo: Int
    var bpm: Double
    var timeSignature: String
    var difficulty: String
    var durationSeconds: Int
    var tintHex: UInt
    var artGradient: [UInt]
    var chordsUsed: [String]
    var lines: [SongLine]
    var tabBlocks: [TabBlock]
    var isOfficial: Bool
    var hasBackingTrack: Bool

    var tint: Color { Color(hex: tintHex) }
    var artColors: [Color] { artGradient.map { Color(hex: $0) } }

    var durationText: String {
        let m = durationSeconds / 60
        let s = durationSeconds % 60
        return String(format: "%d:%02d", m, s)
    }

    static func == (lhs: Song, rhs: Song) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Playlist

struct Playlist: Identifiable, Hashable {
    let id: UUID
    var name: String
    var service: MusicService
    var artGradient: [UInt]
    var songIDs: [UUID]

    var artColors: [Color] { artGradient.map { Color(hex: $0) } }
}
