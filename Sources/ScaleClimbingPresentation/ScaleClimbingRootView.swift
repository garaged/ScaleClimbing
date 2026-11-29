import MusicTheoryCore
import SwiftUI

public struct ScaleClimbingRootView: View {
    @StateObject private var viewModel: HomeViewModel
    @State private var presentedInstrument: AppRoute?
    @Environment(\.scenePhase) private var scenePhase
    private let onPlayChord: ([PitchClass]) -> Void
    private let onPlayPitch: (Pitch) -> Void
    private let onPlayInterval: ([Pitch]) -> Void
    private let onPlayVoicing: ([Pitch]) -> Void
    private let onPlayScale: ([Pitch]) -> Void
    private let onPlayProgression: ([[Pitch]]) -> Void
    private let onPlayRhythm: (RhythmPattern) -> Void
    private let onPlayTimbre: (TimbrePlayback) -> Void
    private let onLiveNoteOn: (Pitch) -> Void
    private let onLiveNoteOff: (Pitch) -> Void
    private let onLiveAllNotesOff: () -> Void
    private let onLivePrepare: ([Pitch]) -> Void
    private let onGuitarNoteOn: (Int, Pitch) -> Void
    private let onGuitarNoteOff: (Int) -> Void
    private let onGuitarPrepare: ([Pitch]) -> Void
    private let onGuitarAudition: (Pitch) -> Void
    private let onPianoAudition: (Pitch) -> Void
    private let onStopAuditions: () -> Void

    public init(
        viewModel: @autoclosure @escaping () -> HomeViewModel = HomeViewModel(),
        onPlayChord: @escaping ([PitchClass]) -> Void = { _ in },
        onPlayPitch: @escaping (Pitch) -> Void = { _ in },
        onPlayInterval: @escaping ([Pitch]) -> Void = { _ in },
        onPlayVoicing: @escaping ([Pitch]) -> Void = { _ in },
        onPlayScale: @escaping ([Pitch]) -> Void = { _ in },
        onPlayProgression: @escaping ([[Pitch]]) -> Void = { _ in },
        onPlayRhythm: @escaping (RhythmPattern) -> Void = { _ in },
        onPlayTimbre: @escaping (TimbrePlayback) -> Void = { _ in },
        onLiveNoteOn: @escaping (Pitch) -> Void = { _ in },
        onLiveNoteOff: @escaping (Pitch) -> Void = { _ in },
        onLiveAllNotesOff: @escaping () -> Void = {},
        onLivePrepare: @escaping ([Pitch]) -> Void = { _ in },
        onGuitarNoteOn: @escaping (Int, Pitch) -> Void = { _, _ in },
        onGuitarNoteOff: @escaping (Int) -> Void = { _ in },
        onGuitarPrepare: @escaping ([Pitch]) -> Void = { _ in },
        onGuitarAudition: @escaping (Pitch) -> Void = { _ in },
        onPianoAudition: ((Pitch) -> Void)? = nil,
        onStopAuditions: (() -> Void)? = nil
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        let stopAuditions = onStopAuditions ?? onLiveAllNotesOff
        self.onStopAuditions = stopAuditions
        self.onPlayChord = { value in stopAuditions(); onPlayChord(value) }
        self.onPlayPitch = { value in stopAuditions(); onPlayPitch(value) }
        self.onPlayInterval = { value in stopAuditions(); onPlayInterval(value) }
        self.onPlayVoicing = { value in stopAuditions(); onPlayVoicing(value) }
        self.onPlayScale = { value in stopAuditions(); onPlayScale(value) }
        self.onPlayProgression = { value in stopAuditions(); onPlayProgression(value) }
        self.onPlayRhythm = { value in stopAuditions(); onPlayRhythm(value) }
        self.onPlayTimbre = { value in stopAuditions(); onPlayTimbre(value) }
        self.onLiveNoteOn = onLiveNoteOn
        self.onLiveNoteOff = onLiveNoteOff
        self.onLiveAllNotesOff = onLiveAllNotesOff
        self.onLivePrepare = onLivePrepare
        self.onGuitarNoteOn = onGuitarNoteOn
        self.onGuitarNoteOff = onGuitarNoteOff
        self.onGuitarPrepare = onGuitarPrepare
        self.onGuitarAudition = onGuitarAudition
        self.onPianoAudition = onPianoAudition ?? onPlayPitch
    }

    public var body: some View {
        NavigationStack {
            HomeView(viewModel: viewModel, onOpenInstrument: { presentedInstrument = $0 })
                .navigationDestination(for: AppRoute.self) { route in
                    destination(for: route)
                        .onAppear {
                            if [.musicAtlas, .scaleNetwork, .guitarTriads, .fretboardFoundations, .noteHunter, .chordForge, .voicingLab, .chordAtlas, .scaleExplorer].contains(route) {
                                onLivePrepare([Pitch(.c, octave: 4)])
                            }
                        }
                        .onDisappear { onStopAuditions() }
                }
                .toolbar {
                    ToolbarItem(placement: .automatic) {
                        NavigationLink {
                            PracticeSettingsView()
                        } label: {
                            Label("Practice settings", systemImage: "slider.horizontal.3")
                        }
                        .accessibilityIdentifier("home.practiceSettings")
                    }
                    ToolbarItem(placement: .automatic) {
                        NavigationLink {
                            AboutView()
                        } label: {
                            Label("About & Support", systemImage: "info.circle")
                        }
                        .accessibilityIdentifier("home.about")
                    }
                }
        }
        #if os(iOS)
        // A root-only, full-screen workspace has no navigation controller
        // history to pop. Both edge and content-area swipe-back gestures
        // are therefore outside the instrument's touch path.
        .fullScreenCover(item: $presentedInstrument) { route in
            NavigationStack {
                destination(for: route)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                onLiveAllNotesOff()
                                presentedInstrument = nil
                            } label: {
                                Label(AppCopy.text("Back"), systemImage: "chevron.backward")
                                    .labelStyle(.iconOnly)
                            }
                            .accessibilityLabel(AppCopy.text("Back"))
                            .accessibilityIdentifier("playground.back")
                        }
                    }
            }
            .interactiveDismissDisabled(true)
        }
        #endif
        .onChange(of: scenePhase) { _, phase in if phase != .active { onStopAuditions() } }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .freeKeyboard:
            FreeKeyboardGameView(
                onNoteOn: onLiveNoteOn,
                onNoteOff: onLiveNoteOff,
                onAllNotesOff: onLiveAllNotesOff,
                onPrepare: onLivePrepare,
                onAccessibleAudition: onPianoAudition
            )
        case .freeFretboard:
            FreeFretboardGameView(onNoteOn: onGuitarNoteOn, onNoteOff: onGuitarNoteOff,
                onAllNotesOff: onLiveAllNotesOff, onPrepare: onGuitarPrepare, onAudition: onGuitarAudition)
        case .musicAtlas:
            MusicAtlasGameView(onPiano: onPianoAudition, onGuitar: onGuitarAudition, onSequence: onPlayScale, onChord: onPlayVoicing, onStop: onStopAuditions)
        case .scaleNetwork:
            ScaleNetworkGameView(onNote: onGuitarAudition, onChord: onPlayVoicing, onStop: onStopAuditions)
        case .guitarTriads:
            GuitarTriadsGameView(onNote: onGuitarAudition, onChord: onPlayVoicing, onStop: onStopAuditions)
        case .fretboardFoundations:
            FretboardFoundationsGameView(onGuitarAudition: onGuitarAudition, onPianoAudition: onPianoAudition,
                onPianoReference: onPlayPitch, onStopAudio: onStopAuditions)
        case .noteHunter:
            NoteHunterGameView(onPlayPitch: onPianoAudition)
        case .chordForge:
            ChordForgeGameView(onPlayChord: onPlayChord, onPlayPitch: onPianoAudition)
        case .earTraining:
            EarTrainingGameView(onPlayChord: onPlayChord)
        case .intervalTrail:
            IntervalTrailGameView(onPlayInterval: onPlayInterval)
        case .voicingLab:
            VoicingLabGameView(onPlayVoicing: onPlayVoicing, onPlayPitch: onPianoAudition)
        case .chordAtlas:
            ChordAtlasGameView(onPlayVoicing: onPlayVoicing, onPlayPitch: onPianoAudition)
        case .scaleExplorer:
            ScaleExplorerGameView(onPlayScale: onPlayScale, onPlayPitch: onPianoAudition)
        case .harmonyPath:
            HarmonyPathGameView(onPlayProgression: onPlayProgression)
        case .rhythmTrail:
            RhythmTrailGameView(onPlayRhythm: onPlayRhythm)
        case .timbreLab:
            TimbreLabGameView(onPlayTimbre: onPlayTimbre)
        case .learningPath:
            LearningPathGameView(onPianoAudition: onPianoAudition, onPianoReference: onPlayPitch,
                                 onGuitarAudition: onGuitarAudition, onStopAudio: onStopAuditions)
        case .notationTrail:
            NotationTrailGameView(
                onPlayPitch: onPlayPitch,
                onPlayPhrase: onPlayInterval
            )
        }
    }
}

private struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    let onOpenInstrument: (AppRoute) -> Void
    @Environment(\.colorScheme) private var colorScheme

    private let columns = [GridItem(.adaptive(minimum: 155), spacing: 12)]

    @ViewBuilder
    private func instrumentLink<Label: View>(_ route: AppRoute, @ViewBuilder label: () -> Label) -> some View {
        #if os(iOS)
        Button { onOpenInstrument(route) } label: { label() }
        #else
        NavigationLink(value: route, label: label)
        #endif
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Learn music by doing")
                        .font(.largeTitle.bold())
                    Text(viewModel.subtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)

                NavigationLink(value: viewModel.featuredRoute) {
                    FeaturedPracticeCard(route: viewModel.featuredRoute)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.route.\(viewModel.featuredRoute.rawValue)")

                instrumentLink(.freeKeyboard) {
                    HStack(spacing: 14) {
                        Image(systemName: "pianokeys")
                            .font(.title2.weight(.medium))
                            .foregroundStyle(ScaleClimbingPalette.sky)
                            .frame(width: 46, height: 46)
                            .background(ScaleClimbingPalette.sky.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(AppCopy.text("Free Keyboard"))
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(AppCopy.text("Explore notes and chords freely, with no score."))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "arrow.right")
                            .foregroundStyle(.secondary)
                    }
                    .padding(14)
                    .background(
                        ScaleClimbingPalette.surface(for: colorScheme),
                        in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.route.freeKeyboard")

                instrumentLink(.freeFretboard) {
                    HStack(spacing: 14) {
                        Image(systemName: "guitars")
                            .font(.title2.weight(.medium))
                            .foregroundStyle(ScaleClimbingPalette.sky)
                            .frame(width: 46, height: 46)
                            .background(ScaleClimbingPalette.sky.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(AppCopy.text("Free Fretboard"))
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(AppCopy.text("Explore guitar strings and frets, with no score."))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "arrow.right")
                            .foregroundStyle(.secondary)
                    }
                    .padding(14)
                    .background(
                        ScaleClimbingPalette.surface(for: colorScheme),
                        in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.route.freeFretboard")

                NavigationLink(value: AppRoute.musicAtlas) {
                    RouteCard(route: .musicAtlas)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.route.musicAtlas")

                ForEach(viewModel.practiceZones) { zone in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(zone.title)
                            .font(.title3.bold())
                        Text(zone.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(viewModel.routes(in: zone)) { route in
                                NavigationLink(value: route) {
                                    RouteCard(route: route)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("home.route.\(route.rawValue)")
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .background(ScaleClimbingPalette.canvas(for: colorScheme).ignoresSafeArea())
        .navigationTitle(viewModel.title)
    }
}

private struct FeaturedPracticeCard: View {
    let route: AppRoute

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: route.symbolName)
                .font(.title2.weight(.bold))
                .frame(width: 48, height: 48)
                .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                Text("TODAY’S PRACTICE")
                    .font(.caption.weight(.bold))
                    .tracking(0.8)
                Text(route.title)
                    .font(.title3.bold())
                Text(route.subtitle)
                    .font(.subheadline)
                    .opacity(0.88)
            }
            Spacer(minLength: 0)
            Image(systemName: "arrow.right")
                .font(.headline.weight(.bold))
        }
        .foregroundStyle(.white)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [ScaleClimbingPalette.indigo, ScaleClimbingPalette.violet],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Today’s practice, \(route.title), \(route.subtitle)")
    }
}

private struct RouteCard: View {
    let route: AppRoute
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: route.symbolName)
                .font(.headline.weight(.bold))
                .foregroundStyle(accent)
                .frame(width: 38, height: 38)
                .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

            Text(route.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(2)

            Text(route.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .frame(maxWidth: .infinity, minHeight: 158, alignment: .leading)
        .padding(14)
        .background(
            ScaleClimbingPalette.surface(for: colorScheme),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.primary.opacity(0.08), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(route.title), \(route.subtitle)")
    }

    private var accent: Color {
        switch route.practiceZone {
        case .foundations: return ScaleClimbingPalette.sky
        case .listening: return ScaleClimbingPalette.violet
        case .harmony: return ScaleClimbingPalette.indigo
        case .timeAndTimbre: return ScaleClimbingPalette.amber
        case .notation: return ScaleClimbingPalette.emerald
        case nil: return ScaleClimbingPalette.violet
        }
    }
}


private struct PracticeSettingsView: View {
    @AppStorage("learningAssistanceLevel") private var assistanceRaw = LearningAssistanceLevel.standard.rawValue
    @AppStorage("positionAssessment") private var positionAssessment = false

    var body: some View {
        PracticeScreen {
            PracticeCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Learning assistance")
                        .font(.headline)
                    Picker("Learning assistance", selection: $assistanceRaw) {
                        Text("Standard").tag(LearningAssistanceLevel.standard.rawValue)
                        Text("Novice").tag(LearningAssistanceLevel.novice.rawValue)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("settings.assistance")

                    Toggle("Position-based accessibility labels", isOn: $positionAssessment)
                        .accessibilityIdentifier("settings.positionAssessment")
                    Text("In note practice, piano positions count chromatic keys from the lowest standard key; guitar positions use string and fret. Note names remain available in other activities.")
                        .font(.footnote)
                    Text("Standard hides note names in Note Hunter so answers are not revealed. Novice shows them as a learning aid. Other keyboards keep their labels.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Practice settings")
    }
}

private struct AboutView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        PracticeScreen {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Learn music, one short round at a time.")
                        .font(.title2.bold())
                    Text("ScaleClimbing is an offline-first music-learning app built with generated local audio. It does not require an account, a network connection, microphone access, or personal data.")
                        .foregroundStyle(.secondary)
                }

                PracticeCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Privacy", systemImage: "hand.raised.fill")
                            .font(.headline)
                        Text("Your practice and learning progress stay on this device. ScaleClimbing has no analytics, ads, accounts, cloud sync, or in-app purchases.")
                        Link("Read the privacy policy on GitHub", destination: URL(string: "https://github.com/garaged/ScaleClimbing/blob/main/docs/product/privacy-policy.md")!)
                    }
                }

                PracticeCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Support & source", systemImage: "heart.text.square")
                            .font(.headline)
                        Link("Get help or report an issue", destination: URL(string: "https://github.com/garaged/ScaleClimbing/issues")!)
                        Link("View the open-source project", destination: URL(string: "https://github.com/garaged/ScaleClimbing")!)
                        Text("Support links open outside the app. They are voluntary external support, not purchases or in-app donations.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Link("Support the developer on GitHub Sponsors", destination: URL(string: "https://github.com/sponsors/garaged")!)
                    }
                }

                PracticeCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Version")
                            .font(.headline)
                        Text(versionText)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .accessibilityElement(children: .contain)
        }
        .navigationTitle("About & Support")
    }

    private var versionText: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.3.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return String(format: AppCopy.text("Version %@ (%@)"), version, build)
    }
}
