import Foundation

/// Curated demo content. Lyrics are original placeholders written to showcase
/// chord-over-syllable alignment; chord progressions and tab are illustrative.
/// Behind `SampleLibrary` sits the same shape a real sync engine would fill.
@MainActor
final class SampleLibrary {
    static let shared = SampleLibrary()

    let songs: [Song]
    let playlists: [Playlist]

    var featured: Song { songs[0] }

    func song(id: UUID) -> Song? { songs.first { $0.id == id } }

    func songs(in playlist: Playlist) -> [Song] {
        playlist.songIDs.compactMap { id in songs.first { $0.id == id } }
    }

    func match(title: String, artist: String) -> Song? {
        let t = title.lowercased()
        return songs.first { $0.title.lowercased() == t }
            ?? songs.first { t.contains($0.title.lowercased()) }
    }

    private init() {
        func tok(_ lyric: String, _ chord: String? = nil) -> ChordToken { ChordToken(lyric, chord) }

        // MARK: Featured — full arrangement

        let vantage = Song(
            id: UUID(),
            title: "City Lights",
            artist: "The Vantage",
            album: "Northern Signal",
            service: .appleMusic,
            originalKey: "G",
            tuning: .standard,
            capo: 0,
            bpm: 96,
            timeSignature: "4/4",
            difficulty: "Intermediate",
            durationSeconds: 222,
            tintHex: 0x6E63FF,
            artGradient: [0x3A2E80, 0x6E63FF, 0x55C2FF],
            chordsUsed: ["G", "Em7", "Cadd9", "D", "Am7"],
            lines: [
                SongLine(section: "Verse 1", tokens: [
                    tok("Hold ", "G"), tok("the ", nil), tok("line ", "Em7"), tok("a", nil), tok("while ", "Cadd9"), tok("for ", nil), tok("me", "D")
                ], beats: 8),
                SongLine(section: nil, tokens: [
                    tok("Watch ", "G"), tok("the ", nil), tok("cit", "Em7"), tok("y ", nil), tok("turn ", "Cadd9"), tok("to ", nil), tok("gold", "D")
                ], beats: 8),
                SongLine(section: nil, tokens: [
                    tok("Ev", "Am7"), tok("ery ", nil), tok("win", "D"), tok("dow ", nil), tok("hold", "G"), tok("s ", nil), tok("a ", "Em7"), tok("sto", "Cadd9"), tok("ry", nil)
                ], beats: 8),
                SongLine(section: "Chorus", tokens: [
                    tok("So ", "Cadd9"), tok("shine ", "G"), tok("on ", nil), tok("through ", "D"), tok("the ", nil), tok("night", "Em7")
                ], beats: 8),
                SongLine(section: nil, tokens: [
                    tok("Let ", "Cadd9"), tok("the ", nil), tok("cit", "G"), tok("y ", nil), tok("lights ", "D"), tok("ig", nil), tok("nite", "Em7")
                ], beats: 8),
                SongLine(section: "Verse 2", tokens: [
                    tok("Down ", "G"), tok("the ", nil), tok("av", "Em7"), tok("e", nil), tok("nue ", "Cadd9"), tok("we ", nil), tok("ride", "D")
                ], beats: 8),
                SongLine(section: nil, tokens: [
                    tok("With ", "G"), tok("the ", nil), tok("ra", "Em7"), tok("di", nil), tok("o ", "Cadd9"), tok("as ", nil), tok("guide", "D")
                ], beats: 8)
            ],
            tabBlocks: [
                TabBlock(section: "Intro", rows: [
                    "e|--3---0---0---2---|",
                    "B|--0---0---1---3---|",
                    "G|--0---0---0---2---|",
                    "D|--0---2---2---0---|",
                    "A|--2---2---3-------|",
                    "E|--3---0-----------|"
                ], caption: "G  Em7  Cadd9  D"),
                TabBlock(section: "Verse riff", rows: [
                    "e|------------------|",
                    "B|--1---1---0---3---|",
                    "G|--0---0---0---2---|",
                    "D|--2---0---2---0---|",
                    "A|--3---2---3-------|",
                    "E|----------------3-|"
                ], caption: "Pick through the changes")
            ],
            isOfficial: true,
            hasBackingTrack: true
        )

        // MARK: Other songs

        let lantern = Song(
            id: UUID(),
            title: "Paper Lantern",
            artist: "Hana Reyes",
            album: "Slow Tide",
            service: .spotify,
            originalKey: "Em",
            tuning: .standard,
            capo: 2,
            bpm: 84,
            timeSignature: "4/4",
            difficulty: "Beginner",
            durationSeconds: 198,
            tintHex: 0x1ED760,
            artGradient: [0x0E5A2E, 0x1ED760, 0xA8F0C0],
            chordsUsed: ["Em", "C", "G", "D"],
            lines: [
                SongLine(section: "Verse", tokens: [
                    tok("Lift ", "Em"), tok("a ", nil), tok("lan", "C"), tok("tern ", nil), tok("to ", "G"), tok("the ", nil), tok("sky", "D")
                ], beats: 8),
                SongLine(section: nil, tokens: [
                    tok("Let ", "Em"), tok("the ", nil), tok("qui", "C"), tok("et ", nil), tok("drift ", "G"), tok("on ", nil), tok("by", "D")
                ], beats: 8),
                SongLine(section: "Chorus", tokens: [
                    tok("Burn ", "C"), tok("soft ", "G"), tok("and ", nil), tok("low", "D")
                ], beats: 8),
                SongLine(section: nil, tokens: [
                    tok("Wher", "C"), tok("ev", nil), tok("er ", "G"), tok("you ", nil), tok("go", "D")
                ], beats: 8)
            ],
            tabBlocks: [
                TabBlock(section: "Intro", rows: [
                    "e|--0---0---3---2---|",
                    "B|--0---1---0---3---|",
                    "G|--0---0---0---2---|",
                    "D|--2---2---0---0---|",
                    "A|--2---3---2-------|",
                    "E|--0-------3-------|"
                ], caption: "Em  C  G  D")
            ],
            isOfficial: true,
            hasBackingTrack: false
        )

        let ember = Song(
            id: UUID(),
            title: "Ember Road",
            artist: "Cole Whitman",
            album: "Dust & Iron",
            service: .ultimateGuitar,
            originalKey: "D",
            tuning: .dropD,
            capo: 0,
            bpm: 120,
            timeSignature: "4/4",
            difficulty: "Advanced",
            durationSeconds: 245,
            tintHex: 0xFF7A00,
            artGradient: [0x7A2E00, 0xFF7A00, 0xFFC58A],
            chordsUsed: ["D", "A", "Bm", "G", "F#m"],
            lines: [
                SongLine(section: "Verse", tokens: [
                    tok("Down ", "D"), tok("the ", nil), tok("em", "A"), tok("ber ", nil), tok("road ", "Bm"), tok("we ", nil), tok("go", "G")
                ], beats: 8),
                SongLine(section: nil, tokens: [
                    tok("Where ", "D"), tok("the ", nil), tok("riv", "A"), tok("er ", nil), tok("nev", "Bm"), tok("er ", nil), tok("slows", "G")
                ], beats: 8),
                SongLine(section: "Bridge", tokens: [
                    tok("Hold ", "F#m"), tok("fast", "G"), tok(", ", nil), tok("hold ", "D"), tok("on", "A")
                ], beats: 8)
            ],
            tabBlocks: [
                TabBlock(section: "Main riff", rows: [
                    "e|------------------|",
                    "B|------------------|",
                    "G|--7---7---9---11--|",
                    "D|--7---7---9---11--|",
                    "A|--5---5---7---9---|",
                    "D|--0---0---0---0---|"
                ], caption: "Drop D power chords")
            ],
            isOfficial: true,
            hasBackingTrack: true
        )

        let glass = Song(
            id: UUID(),
            title: "Glass Harbor",
            artist: "Marlow Bay",
            album: "Tide Marks",
            service: .appleMusic,
            originalKey: "C",
            tuning: .standard,
            capo: 0,
            bpm: 72,
            timeSignature: "3/4",
            difficulty: "Beginner",
            durationSeconds: 176,
            tintHex: 0x55C2FF,
            artGradient: [0x0E3A5A, 0x55C2FF, 0xCFEEFF],
            chordsUsed: ["C", "Am", "F", "G"],
            lines: [
                SongLine(section: "Verse", tokens: [
                    tok("Calm ", "C"), tok("as ", nil), tok("glass ", "Am"), tok("we ", nil), tok("wait", "F"), tok("", "G")
                ], beats: 6),
                SongLine(section: nil, tokens: [
                    tok("For ", "C"), tok("the ", nil), tok("morn", "Am"), tok("ing ", nil), tok("tide", "F"), tok("", "G")
                ], beats: 6)
            ],
            tabBlocks: [
                TabBlock(section: "Fingerpick", rows: [
                    "e|--0-------1-------|",
                    "B|--1-------1-------|",
                    "G|--0-------2-------|",
                    "D|--2-------3-------|",
                    "A|--3-------3-------|",
                    "E|------------------|"
                ], caption: "C  Am  F  G in 3/4")
            ],
            isOfficial: false,
            hasBackingTrack: false
        )

        let signal = Song(
            id: UUID(),
            title: "Northern Signal",
            artist: "The Vantage",
            album: "Northern Signal",
            service: .spotify,
            originalKey: "A",
            tuning: .standard,
            capo: 0,
            bpm: 108,
            timeSignature: "4/4",
            difficulty: "Intermediate",
            durationSeconds: 210,
            tintHex: 0xB266FF,
            artGradient: [0x4A1E80, 0xB266FF, 0xFF6FD8],
            chordsUsed: ["A", "E", "F#m", "D"],
            lines: [
                SongLine(section: "Chorus", tokens: [
                    tok("Send ", "A"), tok("a ", nil), tok("sig", "E"), tok("nal ", nil), tok("through ", "F#m"), tok("the ", nil), tok("dark", "D")
                ], beats: 8),
                SongLine(section: nil, tokens: [
                    tok("I ", "A"), tok("will ", "E"), tok("find ", "F#m"), tok("the ", nil), tok("spark", "D")
                ], beats: 8)
            ],
            tabBlocks: [
                TabBlock(section: "Intro", rows: [
                    "e|--0---0---2---2---|",
                    "B|--2---0---2---3---|",
                    "G|--2---1---2---2---|",
                    "D|--2---2---4---0---|",
                    "A|--0---2---4-------|",
                    "E|------0---2-------|"
                ], caption: "A  E  F#m  D")
            ],
            isOfficial: true,
            hasBackingTrack: true
        )

        let songs = [vantage, lantern, ember, glass, signal]
        self.songs = songs

        // MARK: Playlists per service

        self.playlists = [
            Playlist(
                id: UUID(),
                name: "Morning Practice",
                service: .appleMusic,
                artGradient: [0x3A2E80, 0x6E63FF],
                songIDs: [vantage.id, glass.id, signal.id]
            ),
            Playlist(
                id: UUID(),
                name: "Acoustic Favorites",
                service: .spotify,
                artGradient: [0x0E5A2E, 0x1ED760],
                songIDs: [lantern.id, glass.id]
            ),
            Playlist(
                id: UUID(),
                name: "Official Tabs",
                service: .ultimateGuitar,
                artGradient: [0x7A2E00, 0xFF7A00],
                songIDs: [ember.id, vantage.id, signal.id]
            )
        ]
    }
}
