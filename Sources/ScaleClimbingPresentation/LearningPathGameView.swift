import MusicTheoryCore
import SwiftUI
import ScaleClimbingProgress

public struct LearningPathGameView: View {
    @StateObject private var viewModel: LearningPathViewModel
    @State private var noteEvidenceExpanded = false
    private let onPianoAudition: (Pitch) -> Void
    private let onPianoReference: (Pitch) -> Void
    private let onGuitarAudition: (Pitch) -> Void
    private let onStopAudio: () -> Void
    private let evidenceStore: UserDefaultsEvidenceStore

    public init(
        viewModel: @autoclosure @escaping () -> LearningPathViewModel = LearningPathViewModel(),
        onPianoAudition: @escaping (Pitch) -> Void = { _ in },
        evidenceStore: UserDefaultsEvidenceStore = UserDefaultsEvidenceStore(),
        onPianoReference: ((Pitch) -> Void)? = nil,
        onGuitarAudition: @escaping (Pitch) -> Void = { _ in },
        onStopAudio: @escaping () -> Void = {}
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.onPianoAudition = onPianoAudition
        self.onPianoReference = onPianoReference ?? onPianoAudition
        self.onGuitarAudition = onGuitarAudition
        self.onStopAudio = onStopAudio
        self.evidenceStore = evidenceStore
    }

    public var body: some View {
        PracticeScreen {
            VStack(alignment: .leading, spacing: 16) {
                Text("Today’s mixed practice")
                    .font(.title3.weight(.semibold))
                    .accessibilityIdentifier("path.title")

                if viewModel.storageUnavailable {
                    Text("Saved learning progress cannot be read. Existing data has been preserved. Restart the app or seek support before changing progress.")
                        .accessibilityIdentifier("path.storageUnavailable")
                } else {
                    if viewModel.evidenceUnavailable {
                        Text("Saved practice evidence could not be read; related suggestions are unavailable.")
                            .font(.footnote)
                            .accessibilityIdentifier("path.evidenceUnavailable")
                    }
                    if !viewModel.correctivePractice.isEmpty {
                        Text("Practice again")
                            .font(.headline)
                        ForEach(viewModel.correctivePractice) { recommendation in
                            correctivePracticeCard(recommendation)
                        }
                    }
                    if !viewModel.duePianoReviews.isEmpty || !viewModel.dueGuitarReviews.isEmpty {
                        Text("Ready for a scored review")
                            .font(.headline)
                        ForEach(viewModel.duePianoReviews + viewModel.dueGuitarReviews) { recommendation in
                            reviewCard(recommendation)
                        }
                    }
                    if !viewModel.relatedPractice.isEmpty {
                        Text("Connect your practice")
                            .font(.headline)
                        ForEach(viewModel.relatedPractice) { recommendation in
                            relatedPracticeCard(recommendation)
                        }
                    }
                    if !viewModel.exploredNotes.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Explored in Music Atlas").font(.headline)
                            Text(viewModel.exploredNotes.map(\.sharpName).joined(separator: " · "))
                            Text("Exploration does not count as a scored answer.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        .accessibilityIdentifier("path.exploredNotes")
                    }
                    if !viewModel.noteEvidence.isEmpty {
                        DisclosureGroup("Note evidence", isExpanded: $noteEvidenceExpanded) {
                            Text("Based on first scored attempts. Assisted answers are shown separately.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            ForEach(viewModel.noteEvidence) { item in
                                noteEvidenceRow(item)
                            }
                        }
                        .accessibilityIdentifier("path.noteEvidence")
                    }
                    Toggle(
                        "Simplified explanations",
                        isOn: Binding(
                            get: { viewModel.progress.accessibility.simplifiedExplanations },
                            set: { viewModel.setSimplified($0) }
                        )
                    )
                    .accessibilityIdentifier("path.simple")

                    Toggle(
                        "Large controls",
                        isOn: Binding(
                            get: { viewModel.progress.accessibility.largeControls },
                            set: { viewModel.setLargeControls($0) }
                        )
                    )
                    .accessibilityIdentifier("path.large")

                    Text("Mark reviewed records your own report; it does not measure mastery.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    ForEach(viewModel.plan) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(AppCopy.text(item.skill.title))
                                .font(.headline)
                            Text(
                                viewModel.progress.accessibility.simplifiedExplanations
                                    ? "Review due."
                                    : AppCopy.text(item.reason)
                            )
                            .foregroundStyle(.secondary)

                            if let route = AppRoute(rawValue: item.skill.routeIdentifier) {
                                NavigationLink(String(format: AppCopy.text("Open %@"), AppCopy.text(item.skill.title)), value: route)
                                    .accessibilityIdentifier("path.open.\(item.skill.rawValue)")
                            }

                            Button("Mark reviewed") {
                                viewModel.markReviewed(item.skill)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(
                                viewModel.progress.accessibility.largeControls ? .large : .regular
                            )
                            .accessibilityIdentifier("path.review.\(item.skill.rawValue)")
                        }
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Learning Path")
        .onAppear { viewModel.reloadEvidence() }
    }
    @ViewBuilder
    private func relatedPracticeCard(_ recommendation: EvidenceRecommendation) -> some View {
        if case .relatedPractice(let source) = recommendation.reason,
           let subject = recommendation.candidate.key.subjectID,
           let value = Int(subject.dropFirst("pitch-class:".count)),
           let pitch = PitchClass(rawValue: value),
           let route = AppRoute(rawValue: recommendation.candidate.routeID) {
            let sourceName = AppCopy.text(source == .piano ? "Piano" : "Guitar")
            let targetName = AppCopy.text(recommendation.candidate.key.instrument == .piano ? "Piano" : "Guitar")
            VStack(alignment: .leading, spacing: 8) {
                Text(String(format: AppCopy.text("You practiced %@ on %@. Try it on %@."),
                            pitch.sharpName, sourceName, targetName))
                Text("Use the activity’s next-round control to find the suggested note.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                NavigationLink(String(format: AppCopy.text("Open %@"), route.title), value: route)
                    .accessibilityIdentifier("path.related.\(recommendation.id)")
                NavigationLink("Explore notes in Music Atlas", value: AppRoute.musicAtlas)
                    .accessibilityIdentifier("path.relatedAtlas.\(recommendation.id)")
                Text("Exploration does not count as a scored answer.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    @ViewBuilder
    private func reviewCard(_ recommendation: EvidenceRecommendation) -> some View {
        if let subject = recommendation.candidate.key.subjectID,
           let value = Int(subject.dropFirst("pitch-class:".count)),
           let pitch = PitchClass(rawValue: value) {
            VStack(alignment: .leading, spacing: 8) {
                Text(recommendation.state == .reviewDue
                     ? AppCopy.text("Your earlier review is due again.")
                     : AppCopy.text("You practiced this note successfully on separate rounds at least a day ago."))
                if recommendation.candidate.key.instrument == .piano {
                    NavigationLink {
                        NoteHunterGameView(
                            viewModel: NoteHunterViewModel(target: pitch, targetSequence: [pitch], isReview: true),
                            onPlayPitch: onPianoAudition,
                            evidenceStore: evidenceStore
                        )
                    } label: {
                        Text(String(format: AppCopy.text("Review %@ on piano"), pitch.sharpName))
                    }
                    .accessibilityIdentifier("path.scoredReview.\(recommendation.id)")
                } else if recommendation.candidate.key.instrument == .guitar {
                    NavigationLink {
                        FretboardFoundationsGameView(
                            onGuitarAudition: onGuitarAudition, onPianoAudition: onPianoAudition,
                            onPianoReference: onPianoReference, onStopAudio: onStopAudio,
                            evidenceStore: evidenceStore, reviewTarget: pitch
                        )
                    } label: {
                        Text(String(format: AppCopy.text("Review %@ on guitar"), pitch.sharpName))
                    }
                    .accessibilityIdentifier("path.scoredReview.\(recommendation.id)")
                }
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    @ViewBuilder
    private func correctivePracticeCard(_ recommendation: EvidenceRecommendation) -> some View {
        if let subject = recommendation.candidate.key.subjectID,
           let value = Int(subject.dropFirst("pitch-class:".count)),
           let pitch = PitchClass(rawValue: value),
           let route = AppRoute(rawValue: recommendation.candidate.routeID) {
            let instrument = AppCopy.text(recommendation.candidate.key.instrument == .piano ? "Piano" : "Guitar")
            VStack(alignment: .leading, spacing: 8) {
                Text(String(format: AppCopy.text("Your latest first attempt for %@ on %@ was not correct. Practice it again."),
                            pitch.sharpName, instrument))
                Text("Use the activity’s next-round control to find the suggested note.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                NavigationLink(String(format: AppCopy.text("Open %@"), route.title), value: route)
                    .accessibilityIdentifier("path.corrective.\(recommendation.id)")
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    @ViewBuilder
    private func noteEvidenceRow(_ item: EvidenceRecommendation) -> some View {
        if let subject = item.candidate.key.subjectID,
           let value = Int(subject.dropFirst("pitch-class:".count)),
           let pitch = PitchClass(rawValue: value) {
            let instrument = AppCopy.text(item.candidate.key.instrument == .piano ? "Piano" : "Guitar")
            VStack(alignment: .leading, spacing: 3) {
                Text(String(format: AppCopy.text("%@ on %@"), pitch.sharpName, instrument))
                    .font(.subheadline.weight(.semibold))
                Text(evidenceStateText(item.state))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func evidenceStateText(_ state: EvidenceState) -> String {
        switch state {
        case .unproven: return AppCopy.text("No scored practice yet.")
        case .explored: return AppCopy.text("Explored; not scored.")
        case .assistedPractice: return AppCopy.text("Practiced with assistance.")
        case .needsPractice: return AppCopy.text("The latest first attempt needs more practice.")
        case .practiced: return AppCopy.text("Practiced independently; unassisted retention is not yet demonstrated.")
        case .retained: return AppCopy.text("A later unassisted review was correct.")
        case .reviewDue: return AppCopy.text("An earlier successful review is due again.")
        }
    }

}
