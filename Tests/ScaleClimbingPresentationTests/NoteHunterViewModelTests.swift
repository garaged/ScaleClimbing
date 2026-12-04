import Foundation
import MusicTheoryCore
import ScaleClimbingProgress
@testable import ScaleClimbingPresentation
import Testing

@MainActor
@Test func noteHunterAcceptsMatchingPitchClassAcrossOctaves() {
    let viewModel = NoteHunterViewModel(target: .c)
    let c5 = PianoKeyModel(pitch: Pitch(.c, octave: 5))

    viewModel.submit(c5)

    #expect(viewModel.lastEvaluation?.isCorrect == true)
    #expect(viewModel.correctCount == 1)
    #expect(viewModel.attemptCount == 1)
}

@MainActor
@Test func noteHunterRejectsDifferentPitchClassButTracksAttempt() {
    let viewModel = NoteHunterViewModel(target: .c)
    let d4 = PianoKeyModel(pitch: Pitch(.d, octave: 4))

    viewModel.submit(d4)

    #expect(viewModel.lastEvaluation?.isCorrect == false)
    #expect(viewModel.correctCount == 0)
    #expect(viewModel.attemptCount == 1)
}

@MainActor
@Test func noteHunterResetChangesTargetAndClearsScore() {
    let viewModel = NoteHunterViewModel(target: .c)
    viewModel.submit(PianoKeyModel(pitch: Pitch(.c, octave: 4)))

    viewModel.reset(target: .g)

    #expect(viewModel.targetPitchClass == .g)
    #expect(viewModel.correctCount == 0)
    #expect(viewModel.attemptCount == 0)
    #expect(viewModel.lastEvaluation == nil)
}

@MainActor
@Test func noteHunterAdvancesThroughNaturalNotePromptsWithoutResettingScore() {
    let viewModel = NoteHunterViewModel(target: .c, targetSequence: [.c, .d])
    viewModel.submit(PianoKeyModel(pitch: Pitch(.c, octave: 4)))

    viewModel.advanceToNextPrompt()

    #expect(viewModel.targetPitchClass == .d)
    #expect(viewModel.correctCount == 1)
    #expect(viewModel.attemptCount == 1)
    #expect(viewModel.selectedPitchClass == nil)
    #expect(viewModel.lastEvaluation == nil)
}

@MainActor
@Test func noteHunterAdvanceWrapsToFirstPrompt() {
    let viewModel = NoteHunterViewModel(target: .d, targetSequence: [.c, .d])

    viewModel.advanceToNextPrompt()

    #expect(viewModel.targetPitchClass == .c)
}

@MainActor
@Test func noteHunterPersistsOnlyTheFirstAttemptWithItsSubjectAndAssistance() throws {
    let suite = "NoteHunterEvidenceTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let vm = NoteHunterViewModel(target: .c, targetSequence: [.c, .d])
    let time = Date(timeIntervalSince1970: 10_000)
    let first = try #require(vm.submit(PianoKeyModel(pitch: Pitch(.d, octave: 4)), assisted: true, on: time))
    try store.append(first)
    #expect(first.outcome == .failure)
    #expect(first.assisted)
    #expect(first.key.subjectID == "pitch-class:0")
    #expect(vm.submit(PianoKeyModel(pitch: Pitch(.c, octave: 4)), on: time) == nil)
    #expect(vm.correctCount == 1)
    #expect(vm.attemptCount == 2)
    vm.advanceToNextPrompt()
    let next = try #require(vm.submit(PianoKeyModel(pitch: Pitch(.d, octave: 4)), on: time))
    try store.append(next)
    #expect(next.key.subjectID == "pitch-class:2")
    #expect(next.origin?.roundID != first.origin?.roundID)
    #expect(try store.load() == [first, next])
}

@MainActor
@Test func noteHunterResetStartsANewScopedEvidenceRound() throws {
    let vm = NoteHunterViewModel(target: .c)
    let first = try #require(vm.submit(PianoKeyModel(pitch: Pitch(.c, octave: 4))))
    vm.reset(target: .g)
    let afterReset = try #require(vm.submit(PianoKeyModel(pitch: Pitch(.g, octave: 4))))
    #expect(afterReset.key.subjectID == "pitch-class:7")
    #expect(afterReset.origin?.roundID != first.origin?.roundID)
}

@MainActor
@Test func focusedPianoReviewRecordsAReviewForTheRequestedNote() throws {
    let vm = NoteHunterViewModel(target: .g, targetSequence: [.g], isReview: true)
    let first = try #require(vm.submit(PianoKeyModel(pitch: Pitch(.g, octave: 4))))
    #expect(first.kind == .review)
    #expect(first.key.subjectID == "pitch-class:7")
    #expect(vm.submit(PianoKeyModel(pitch: Pitch(.g, octave: 4))) == nil)
}
