import SwiftUI

struct PlayerView: View {
    let song: Song

    @EnvironmentObject private var model: AppModel
    @StateObject private var playback = PlaybackEngine()
    @Environment(\.dismiss) private var dismiss

    enum ViewMode: String, CaseIterable { case chords = "Chords", tab = "Tab" }

    @State private var transposeSteps = 0
    @State private var easyPlay = false
    @State private var standardMode = false
    @State private var viewMode: ViewMode = .chords
    @State private var showAR = false

    // MARK: Derived musical state

    private var workingChords: [String] { Transposer.transpose(chords: song.chordsUsed, by: transposeSteps) }
    private var easyResult: (capo: Int, shapes: [String]) { Transposer.easyPlay(chords: workingChords) }
    private var easyCapo: Int { easyResult.capo }
    private var displayChords: [String] {
        easyPlay ? Transposer.transpose(chords: workingChords, by: -easyCapo) : workingChords
    }
    private var shownCapo: Int { song.capo + (easyPlay ? easyCapo : 0) }
    private var shownKey: String { Transposer.transpose(song.originalKey, by: transposeSteps) }
    private var shownTuning: Tuning { standardMode ? .standard : song.tuning }

    private func displayLine(_ line: SongLine) -> SongLine {
        var l = Transposer.transpose(line: line, by: transposeSteps)
        if easyPlay { l = Transposer.transpose(line: l, by: -easyCapo) }
        return l
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            metaRow
            chordInventory
            Divider().overlay(Theme.Palette.hairline)
            sheet
            transportBar
        }
        .background(Theme.Palette.canvas.ignoresSafeArea())
        .onAppear { playback.load(song) }
        .sheet(isPresented: $showAR) {
            ARFretboardView(chordName: displayChords.first ?? song.originalKey)
        }
    }

    // MARK: Top bar (the only place a faint song tint appears)

    private var topBar: some View {
        HStack(spacing: Theme.Space.md) {
            GlassIconButton(systemImage: "chevron.down") { dismiss() }
            VStack(spacing: 1) {
                Text(song.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.Palette.label).lineLimit(1)
                Text(song.artist).font(.system(size: 12)).foregroundStyle(Theme.Palette.secondary).lineLimit(1)
            }
            .frame(maxWidth: .infinity)

            Menu {
                Toggle(isOn: $playback.silentMode) { Label("Silent Play", systemImage: "iphone.radiowaves.left.and.right") }
                Toggle(isOn: $playback.hapticGuide) { Label("Haptic Guide", systemImage: "waveform") }
                Button { showAR = true } label: { Label("AR Fretboard", systemImage: "camera.viewfinder") }
                if song.hasBackingTrack {
                    Button { } label: { Label("Backing Track", systemImage: "music.quarternote.3") }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.Palette.label)
                    .frame(width: 36, height: 36)
                    .glassSurface(Theme.GlassStyle.interactive, in: Circle())
            }
        }
        .padding(.horizontal, Theme.Space.md)
        .padding(.vertical, Theme.Space.sm)
        .background(
            LinearGradient(colors: [song.tint.opacity(0.18), .clear], startPoint: .top, endPoint: .bottom)
        )
    }

    // MARK: Meta + controls row

    private var metaRow: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                PillBadge(text: shownKey, systemImage: "key.fill")
                PillBadge(text: shownTuning.name, systemImage: "tuningfork",
                          tint: shownTuning.isStandard ? Theme.Palette.secondary : Theme.Palette.warning)
                if shownCapo > 0 { PillBadge(text: "Capo \(shownCapo)", tint: Theme.Palette.warning) }
                PillBadge(text: "\(Int(song.bpm)) BPM")
                PillBadge(text: song.timeSignature)
                PillBadge(text: song.difficulty)
            }
            .padding(.horizontal, Theme.Space.md)
        }
        .scrollIndicators(.hidden)
        .padding(.vertical, Theme.Space.sm)
    }

    private var chordInventory: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("CHORDS").font(.system(size: 11, weight: .bold)).tracking(0.6).foregroundStyle(Theme.Palette.tertiary)
                Spacer()
                Picker("", selection: $viewMode) {
                    ForEach(ViewMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .frame(width: 150)
            }
            .padding(.horizontal, Theme.Space.md)

            ScrollView(.horizontal) {
                HStack(spacing: 14) {
                    ForEach(displayChords, id: \.self) { chord in
                        ChordDiagramView(name: chord, shape: ChordLibrary.shape(for: chord), compact: true)
                    }
                }
                .padding(.horizontal, Theme.Space.md)
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)

            controlChips
        }
        .padding(.vertical, Theme.Space.sm)
    }

    private var controlChips: some View {
        ScrollView(.horizontal) {
            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 10) {
                    transposeChip
                    ControlChip(title: "Easy Play", systemImage: "wand.and.stars", isOn: easyPlay) {
                        HapticEngine.shared.select(); easyPlay.toggle()
                    }
                    if !song.tuning.isStandard {
                        ControlChip(title: "Standard", systemImage: "arrow.triangle.2.circlepath", isOn: standardMode) {
                            HapticEngine.shared.select(); standardMode.toggle()
                        }
                    }
                    ControlChip(title: "AR", systemImage: "camera.viewfinder", isOn: false) { showAR = true }
                }
            }
            .padding(.horizontal, Theme.Space.md)
        }
        .scrollIndicators(.hidden)
    }

    private var transposeChip: some View {
        HStack(spacing: 8) {
            Button { if transposeSteps > -6 { transposeSteps -= 1; HapticEngine.shared.select() } } label: {
                Image(systemName: "minus")
            }
            VStack(spacing: 0) {
                Text("Transpose").font(.system(size: 10, weight: .semibold)).foregroundStyle(Theme.Palette.tertiary)
                Text(transposeSteps == 0 ? "0" : (transposeSteps > 0 ? "+\(transposeSteps)" : "\(transposeSteps)"))
                    .font(.system(size: 14, weight: .bold, design: .rounded)).foregroundStyle(Theme.Palette.label)
            }
            .frame(minWidth: 56)
            Button { if transposeSteps < 6 { transposeSteps += 1; HapticEngine.shared.select() } } label: {
                Image(systemName: "plus")
            }
        }
        .font(.system(size: 13, weight: .bold))
        .foregroundStyle(Theme.Palette.label)
        .padding(.horizontal, 12).padding(.vertical, 8)
        .glassCapsule(Theme.GlassStyle.interactive)
    }

    // MARK: Sheet (chords or tab)

    private var sheet: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: viewMode == .chords ? 6 : Theme.Space.md) {
                    if viewMode == .tab { tabBlocks }
                    ForEach(Array(song.lines.enumerated()), id: \.offset) { idx, line in
                        ChordSheetLine(
                            line: displayLine(line),
                            isActiveLine: playback.isPlaying && playback.currentLineIndex == idx,
                            activeToken: playback.currentTokenIndex,
                            highlightWords: playback.isPlaying
                        )
                        .id(idx)
                        .onTapGesture { playback.seek(toLine: idx) }
                    }
                }
                .padding(.horizontal, Theme.Space.md)
                .padding(.vertical, Theme.Space.md)
                .padding(.bottom, Theme.Space.xxl)
            }
            .scrollIndicators(.hidden)
            .onChange(of: playback.currentLineIndex) { _, line in
                guard playback.isPlaying else { return }
                withAnimation(.easeInOut(duration: 0.45)) {
                    proxy.scrollTo(line, anchor: .center)
                }
            }
        }
    }

    private var tabBlocks: some View {
        VStack(alignment: .leading, spacing: Theme.Space.md) {
            ForEach(song.tabBlocks) { block in
                TabBlockView(block: block)
            }
            Text("LYRICS & CHORDS")
                .font(.system(size: 11, weight: .bold)).tracking(0.6)
                .foregroundStyle(Theme.Palette.tertiary)
                .padding(.top, Theme.Space.xs)
        }
    }

    // MARK: Transport

    private var transportBar: some View {
        VStack(spacing: Theme.Space.sm) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.Palette.fill).frame(height: 4)
                    Capsule().fill(Theme.Palette.label).frame(width: geo.size.width * playback.progress, height: 4)
                }
            }
            .frame(height: 4)

            HStack {
                speedMenu
                Spacer()
                HStack(spacing: Theme.Space.lg) {
                    Button { playback.nudge(seconds: -5) } label: {
                        Image(systemName: "gobackward.5").font(.system(size: 20, weight: .medium))
                    }
                    Button { playback.toggle() } label: {
                        Image(systemName: playback.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(Theme.Palette.label)
                            .frame(width: 60, height: 60)
                            .glassSurface(Theme.GlassStyle.prominent(Theme.Palette.accent), in: Circle())
                    }
                    Button { playback.nudge(seconds: 5) } label: {
                        Image(systemName: "goforward.5").font(.system(size: 20, weight: .medium))
                    }
                }
                .foregroundStyle(Theme.Palette.label)
                Spacer()
                silentButton
            }
        }
        .padding(.horizontal, Theme.Space.lg)
        .padding(.top, Theme.Space.sm)
        .padding(.bottom, Theme.Space.md)
        .background {
            Rectangle()
                .glassEffect(.regular, in: Rectangle())
                .ignoresSafeArea(edges: .bottom)
        }
        .overlay(Divider().overlay(Theme.Palette.hairline), alignment: .top)
    }

    private func speedLabel(_ rate: Double) -> String {
        rate == rate.rounded() ? "\(Int(rate))×" : String(format: "%.2g×", rate)
    }

    private var speedMenu: some View {
        Menu {
            ForEach([0.5, 0.75, 1.0, 1.25, 1.5], id: \.self) { rate in
                Button {
                    playback.speed = rate
                } label: {
                    if playback.speed == rate {
                        Label(speedLabel(rate), systemImage: "checkmark")
                    } else {
                        Text(speedLabel(rate))
                    }
                }
            }
        } label: {
            VStack(spacing: 1) {
                Text(speedLabel(playback.speed)).font(.system(size: 15, weight: .bold, design: .rounded))
                Text("Speed").font(.system(size: 10)).foregroundStyle(Theme.Palette.tertiary)
            }
            .foregroundStyle(Theme.Palette.label)
            .frame(width: 52)
        }
    }

    private var silentButton: some View {
        Button {
            HapticEngine.shared.select()
            playback.silentMode.toggle()
        } label: {
            VStack(spacing: 1) {
                Image(systemName: playback.silentMode ? "iphone.radiowaves.left.and.right" : "speaker.wave.2.fill")
                    .font(.system(size: 18, weight: .medium))
                Text(playback.silentMode ? "Silent" : "Sound").font(.system(size: 10)).foregroundStyle(Theme.Palette.tertiary)
            }
            .foregroundStyle(playback.silentMode ? Theme.Palette.accent : Theme.Palette.label)
            .frame(width: 52)
        }
    }
}

/// A pill toggle used in the player control row.
struct ControlChip: View {
    var title: String
    var systemImage: String
    var isOn: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: systemImage).font(.system(size: 12, weight: .bold))
                Text(title).font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(isOn ? Theme.Palette.canvas : Theme.Palette.label)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background {
                if isOn {
                    Capsule().fill(Theme.Palette.accent)
                } else {
                    Color.clear.glassEffect(Theme.GlassStyle.interactive, in: .capsule)
                }
            }
        }
    }
}
