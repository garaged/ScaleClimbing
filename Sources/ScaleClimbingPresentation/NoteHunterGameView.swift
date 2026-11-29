import MusicTheoryCore
import SwiftUI
import ScaleClimbingProgress
#if canImport(UIKit)
import UIKit
#endif

public struct NoteHunterGameView: View {
    @StateObject private var viewModel: NoteHunterViewModel
    private let onPlayPitch: (Pitch) -> Void
    private let evidenceStore: UserDefaultsEvidenceStore
    @AppStorage("learningAssistanceLevel") private var assistanceRaw = LearningAssistanceLevel.standard.rawValue
    @AppStorage("positionAssessment") private var positionAssessment = false
    @State private var evidenceSaveFailed = false
    @State private var reviewNotEligible = false
    @State private var reviewWasAssisted = false

    public init(
        viewModel: @autoclosure @escaping () -> NoteHunterViewModel = NoteHunterViewModel(),
        onPlayPitch: @escaping (Pitch) -> Void = { _ in },
        evidenceStore: UserDefaultsEvidenceStore = UserDefaultsEvidenceStore()
    ) {
        _viewModel = StateObject(wrappedValue: viewModel())
        self.onPlayPitch = onPlayPitch
        self.evidenceStore = evidenceStore
    }

    public var body: some View {
        PracticeScreen {
            VStack(alignment: .leading, spacing: 20) {
            header
            if viewModel.isReview {
                Text("Scored review: the first answer is recorded. Use Back when finished.")
                    .font(.footnote)
                    .accessibilityIdentifier("noteHunter.reviewContext")
            }
            keyboard
            feedback
            if evidenceSaveFailed {
                Text("This practice result could not be saved. Your exercise score is still available for this session.")
                    .font(.footnote)
                    .accessibilityIdentifier("noteHunter.evidenceSaveFailed")
            }
            if reviewWasAssisted {
                Text("This answer used assistance, so it does not establish unassisted retention.")
                    .font(.footnote)
                    .accessibilityIdentifier("noteHunter.reviewAssisted")
            }
            if reviewNotEligible {
                Text("This review is no longer eligible. Your exercise score is still available for this session.")
                    .font(.footnote)
                    .accessibilityIdentifier("noteHunter.reviewNotEligible")
            }
            if !viewModel.isReview { controls }
            Spacer(minLength: 0)
        }
            .padding(.vertical)
        }
        .navigationTitle("Note Hunter")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(AppCopy.learnerText(viewModel.title))
                .font(.largeTitle.bold())
            Text(AppCopy.learnerText(viewModel.instructions))
                .font(.headline)
            Text(AppCopy.learnerText(viewModel.scoreText))
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
    }

    private var keyboard: some View {
        PianoKeyboardView(
            model: viewModel.keyboard,
            highlightedPitchClass: viewModel.selectedPitchClass,
            purpose: .noteIdentification,
            onKeyPreview: { onPlayPitch($0.pitch) },
            onKeyTap: { key in
                guard let event = viewModel.submit(key, assisted: answerIsAssisted) else { return }
                do {
                    try evidenceStore.append(event)
                    reviewWasAssisted = event.kind == .review && event.assisted
                }
                catch EvidenceStoreError.reviewNotEligible { reviewNotEligible = true }
                catch { evidenceSaveFailed = true }
            }
        )
    }

    private var answerIsAssisted: Bool {
        let level = LearningAssistanceLevel(rawValue: assistanceRaw) ?? .standard
        let namesVisible = PianoKeyboardLabelPolicy.showsNames(for: .noteIdentification, assistance: level)
        #if canImport(UIKit)
        // VoiceOver labels disclose key names even when visual labels are hidden.
        return namesVisible || (!positionAssessment && (UIAccessibility.isVoiceOverRunning || UIAccessibility.isSwitchControlRunning))
        #else
        // Conservatively avoid claiming unassisted performance on unverified platforms.
        return true
        #endif
    }

    private var feedback: some View {
        Text(AppCopy.learnerText(viewModel.feedbackText))
            .font(.body)
            .practiceFeedbackCard()
            .padding(.horizontal)
            .accessibilityLabel(AppCopy.learnerText(viewModel.feedbackText))
    }

    private var controls: some View {
        Button("Next note") {
            viewModel.advanceToNextPrompt()
        }
        .buttonStyle(.borderedProminent)
        .padding(.horizontal)
        .accessibilityHint("Move to the next note hunter prompt")
    }
}
