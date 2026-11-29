import Foundation
import MusicTheoryCore
import ScaleClimbingProgress
@testable import ScaleClimbingPresentation
import Testing

@MainActor
@Test func explorationPracticeTransferAndReviewsStayDistinctAcrossInstruments() throws {
    let suite = "RelationalLearningIntegrationTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let day = Date(timeIntervalSince1970: 1_728_000)
    let reviewDay = day.addingTimeInterval(86_400)
    let pianoKey = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let guitarKey = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:0")

    var atlas = MusicAtlasExposureSession()
    let exposureResult = atlas.select(.c, on: day)
    try store.append(try #require(exposureResult))
    let emptyPath = LearningPathViewModel(store: InMemoryLearningProgressStore(), today: day, evidenceStore: store)
    #expect(emptyPath.exploredNotes == [.c])
    #expect(emptyPath.noteEvidence.isEmpty)

    for _ in 0..<2 {
        let piano = NoteHunterViewModel(target: .c, targetSequence: [.c])
        let first = piano.submit(PianoKeyModel(pitch: Pitch(.c, octave: 4)), on: day)
        try store.append(try #require(first))
    }
    emptyPath.reloadEvidence()
    #expect(emptyPath.relatedPractice.contains { $0.candidate.key == guitarKey && $0.state == .unproven })

    let guitar = InstrumentMapping.standardGuitar
    for _ in 0..<2 {
        var practice = GuitarFoundationEvidenceSession()
        let round = practice.session.round
        let answer = try #require(guitar.positions.first { round.criterion.accepts([$0], on: guitar) })
        let first = practice.submit(answer, assisted: false, on: day)
        try store.append(try #require(first.evidence))
    }
    let due = LearningPathViewModel(store: InMemoryLearningProgressStore(), today: reviewDay, evidenceStore: store)
    #expect(due.duePianoReviews.contains { $0.candidate.key == pianoKey })
    #expect(due.dueGuitarReviews.contains { $0.candidate.key == guitarKey })

    let pianoReview = NoteHunterViewModel(target: .c, targetSequence: [.c], isReview: true)
    let correct = pianoReview.submit(PianoKeyModel(pitch: Pitch(.c, octave: 4)), on: reviewDay)
    try store.append(try #require(correct), asOf: reviewDay)
    #expect(EvidenceAssessment.evaluate(try store.load(), for: pianoKey, asOf: reviewDay) == .retained)
    #expect(EvidenceAssessment.evaluate(try store.load(), for: guitarKey, asOf: reviewDay) == .practiced)

    var guitarReview = GuitarFoundationEvidenceSession(reviewTarget: .c)
    let round = guitarReview.session.round
    let wrong = try #require(guitar.positions.first { !round.criterion.accepts([$0], on: guitar) })
    let incorrect = guitarReview.submit(wrong, assisted: false, on: reviewDay)
    try store.append(try #require(incorrect.evidence), asOf: reviewDay)
    due.reloadEvidence()
    #expect(EvidenceAssessment.evaluate(try store.load(), for: guitarKey, asOf: reviewDay) == .needsPractice)
    #expect(due.correctivePractice.contains { $0.candidate.key == guitarKey })
    #expect(due.exploredNotes == [.c])
}
