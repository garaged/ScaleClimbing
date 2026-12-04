import Foundation
import MusicTheoryCore
import ScaleClimbingProgress
@testable import ScaleClimbingPresentation
import Testing

@MainActor
@Test func explicitReviewPersistsAndRefreshesPlan() {
    let store = InMemoryLearningProgressStore()
    let vm = LearningPathViewModel(
        store: store,
        today: Date(timeIntervalSinceReferenceDate: 1_000)
    )
    let skill = vm.plan[0].skill

    vm.markReviewed(skill)

    #expect(store.load().record(for: skill).level == 1)
    #expect(vm.progress.record(for: skill).level == 1)
}

@MainActor
@Test func preferencesPersistThroughTheStore() {
    let store = InMemoryLearningProgressStore()
    let vm = LearningPathViewModel(
        store: store,
        today: Date(timeIntervalSinceReferenceDate: 1_000)
    )

    vm.setSimplified(true)
    vm.setLargeControls(false)

    let reloaded = LearningPathViewModel(store: store, today: Date(timeIntervalSinceReferenceDate: 1_000))
    #expect(reloaded.progress.accessibility.simplifiedExplanations)
    #expect(!reloaded.progress.accessibility.largeControls)
}

@MainActor
@Test func unavailableStoredProgressCannotBeChanged() {
    let suite = "LearningPathViewModelTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let original = Data("unreadable".utf8)
    defaults.set(original, forKey: "progress")
    let store = UserDefaultsLearningProgressStore(defaults: defaults, key: "progress")
    let vm = LearningPathViewModel(store: store, today: Date(timeIntervalSince1970: 1_000))
    #expect(vm.storageUnavailable)
    vm.markReviewed(.notes)
    vm.setSimplified(true)
    #expect(defaults.data(forKey: "progress") == original)
    #expect(vm.progress.records.isEmpty)
}

@MainActor
@Test func learningPathSuggestsRelatedGuitarPracticeWithoutClaimingProficiency() throws {
    let suite = "LearningPathEvidenceTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let evidenceStore = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let origin = EvidenceOrigin(activityID: "note-hunter", modeID: "find-note",
                                sessionID: "session", roundID: "round", attempt: 1)
    let evidence = LearningEvidence(id: "one", key: key, kind: .practice, outcome: .success,
                                    assisted: false, occurredAt: day, origin: origin)
    try evidenceStore.append(evidence)
    let vm = LearningPathViewModel(store: InMemoryLearningProgressStore(), today: day, evidenceStore: evidenceStore)
    let suggestion = try #require(vm.relatedPractice.first)
    #expect(suggestion.candidate.key.instrument == .guitar)
    #expect(suggestion.candidate.routeID == "fretboardFoundations")
    #expect(suggestion.state == .unproven)
    #expect(suggestion.reason == .relatedPractice(.piano))
}

@MainActor
@Test func unreadableEvidenceDoesNotHideLegacyProgressOrOverwriteData() {
    let suite = "LearningPathEvidenceTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let bytes = Data("unreadable".utf8)
    defaults.set(bytes, forKey: "evidence")
    let evidenceStore = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let vm = LearningPathViewModel(store: InMemoryLearningProgressStore(), evidenceStore: evidenceStore)
    #expect(vm.evidenceUnavailable)
    #expect(!vm.storageUnavailable)
    #expect(!vm.plan.isEmpty)
    #expect(defaults.data(forKey: "evidence") == bytes)
}

@MainActor
@Test func learningPathOffersPianoReviewOnlyWhenEligible() throws {
    let suite = "LearningPathReviewTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let evidenceStore = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    for id in ["a", "b"] {
        let origin = EvidenceOrigin(activityID: "note-hunter", modeID: "find-note",
                                    sessionID: "session", roundID: id, attempt: 1)
        try evidenceStore.append(LearningEvidence(id: id, key: key, kind: .practice, outcome: .success,
                                                  assisted: false, occurredAt: day, origin: origin))
    }
    let early = LearningPathViewModel(store: InMemoryLearningProgressStore(),
                                      today: day.addingTimeInterval(86_399), evidenceStore: evidenceStore)
    #expect(early.duePianoReviews.isEmpty)
    let eligible = LearningPathViewModel(store: InMemoryLearningProgressStore(),
                                         today: day.addingTimeInterval(86_400), evidenceStore: evidenceStore)
    let review = try #require(eligible.duePianoReviews.first)
    #expect(review.state == .practiced)
    #expect(review.reason == .reviewDue)
    #expect(review.candidate.key == key)
}

@MainActor
@Test func eligiblePianoReviewFlowsFromRecommendationToStoredRetention() throws {
    let suite = "LearningPathReviewTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let start = Date(timeIntervalSince1970: 1_728_000)
    let reviewDate = start.addingTimeInterval(86_400)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    for id in ["one", "two"] {
        let origin = EvidenceOrigin(activityID: "note-hunter", modeID: "find-note",
                                    sessionID: "practice", roundID: id, attempt: 1)
        try store.append(LearningEvidence(id: id, key: key, kind: .practice, outcome: .success,
                                          assisted: false, occurredAt: start, origin: origin))
    }
    let path = LearningPathViewModel(store: InMemoryLearningProgressStore(), today: reviewDate, evidenceStore: store)
    #expect(path.duePianoReviews.count == 1)
    let activity = NoteHunterViewModel(target: .c, targetSequence: [.c], isReview: true)
    let review = try #require(activity.submit(PianoKeyModel(pitch: Pitch(.c, octave: 4)), on: reviewDate))
    try store.append(review, asOf: reviewDate)
    path.reloadEvidence()
    #expect(path.duePianoReviews.isEmpty)
    #expect(EvidenceAssessment.evaluate(try store.load(), for: key, asOf: reviewDate) == .retained)
}

@MainActor
@Test func learningPathOffersEligibleGuitarNoteReview() throws {
    let suite = "LearningPathGuitarReviewTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:7")
    for id in ["one", "two"] {
        let origin = EvidenceOrigin(activityID: "fretboard-foundations", modeID: "noteClass",
                                    sessionID: "practice", roundID: id, attempt: 1)
        try store.append(LearningEvidence(id: id, key: key, kind: .practice, outcome: .success,
                                          assisted: false, occurredAt: day, origin: origin))
    }
    let path = LearningPathViewModel(store: InMemoryLearningProgressStore(),
                                     today: day.addingTimeInterval(86_400), evidenceStore: store)
    let review = try #require(path.dueGuitarReviews.first)
    #expect(review.candidate.key == key)
    #expect(review.reason == .reviewDue)
    #expect(path.duePianoReviews.isEmpty)
}

@MainActor
@Test func learningPathSuggestsCorrectionAfterFailedNoteAttempt() throws {
    let suite = "LearningPathCorrectionTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let now = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:0")
    let origin = EvidenceOrigin(activityID: "fretboard-foundations", modeID: "noteClass",
                                sessionID: "session", roundID: "round", attempt: 1)
    try store.append(LearningEvidence(id: "one", key: key, kind: .practice, outcome: .failure,
                                       assisted: false, occurredAt: now, origin: origin))
    let path = LearningPathViewModel(store: InMemoryLearningProgressStore(), today: now, evidenceStore: store)
    let suggestion = try #require(path.correctivePractice.first)
    #expect(suggestion.candidate.key == key)
    #expect(suggestion.reason == .correctivePractice)
}

@MainActor
@Test func noteEvidenceSeparatesInstrumentAndAssistedPractice() throws {
    let suite = "LearningPathEvidenceSummaryTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let origin = EvidenceOrigin(activityID: "note-hunter", modeID: "find-note",
                                sessionID: "session", roundID: "round", attempt: 1)
    try store.append(LearningEvidence(id: "one", key: key, kind: .practice, outcome: .success,
                                      assisted: true, occurredAt: day, origin: origin))
    let path = LearningPathViewModel(store: InMemoryLearningProgressStore(), today: day, evidenceStore: store)
    #expect(path.noteEvidence.count == 1)
    #expect(path.noteEvidence.first?.candidate.key == key)
    #expect(path.noteEvidence.first?.state == .assistedPractice)
    #expect(path.relatedPractice.isEmpty)
}

@MainActor
@Test func atlasExposureAppearsAsUnscoredTheoryAndNeverAsInstrumentProficiency() throws {
    let suite = "AtlasExposureTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let now = Date(timeIntervalSince1970: 1_728_000)
    var session = MusicAtlasExposureSession()
    let first = session.select(.c, on: now)
    let exposure = try #require(first)
    try store.append(exposure)
    let repeated = session.select(.c, on: now)
    #expect(repeated == nil)
    #expect(exposure.kind == .exploration)
    #expect(exposure.outcome == .unscored)
    let path = LearningPathViewModel(store: InMemoryLearningProgressStore(), today: now, evidenceStore: store)
    #expect(path.exploredNotes == [.c])
    #expect(path.noteEvidence.isEmpty)
    #expect(path.relatedPractice.isEmpty)
    #expect(path.duePianoReviews.isEmpty)
    #expect(path.dueGuitarReviews.isEmpty)
}
