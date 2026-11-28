import Foundation
import Testing
@testable import MusicTheoryCore

@Test func relationalEvidenceDoesNotTransferInstrumentProficiency() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let piano = EvidenceKey(concept: .chords, task: .construction, instrument: .piano)
    let guitar = EvidenceKey(concept: .chords, task: .construction, instrument: .guitar)
    let events = [
        LearningEvidence(id: "one", key: piano, kind: .practice, outcome: .success, assisted: false, occurredAt: day),
        LearningEvidence(id: "two", key: piano, kind: .review, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(86_400))
    ]
    #expect(EvidenceAssessment.evaluate(events, for: guitar, asOf: day.addingTimeInterval(172_800)) == .unproven)
}

@Test func retentionNeedsIndependentUnassistedSuccessAndDelayedReview() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar)
    let first = LearningEvidence(id: "one", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let second = LearningEvidence(id: "two", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let review = LearningEvidence(id: "three", key: key, kind: .review, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(86_400))
    #expect(EvidenceAssessment.evaluate([first, second, first], for: key, asOf: day) == .practiced)
    #expect(EvidenceAssessment.evaluate([first, second, review], for: key, asOf: day.addingTimeInterval(86_400)) == .retained)
}

@Test func assistedFailureExplorationAndFutureCannotEstablishPractice() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .intervals, task: .identification, instrument: .theory)
    let events = [
        LearningEvidence(id: "a", key: key, kind: .practice, outcome: .success, assisted: true, occurredAt: day),
        LearningEvidence(id: "b", key: key, kind: .practice, outcome: .failure, assisted: false, occurredAt: day),
        LearningEvidence(id: "c", key: key, kind: .exploration, outcome: .success, assisted: false, occurredAt: day),
        LearningEvidence(id: "d", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(86_400))
    ]
    #expect(EvidenceAssessment.evaluate(events, for: key, asOf: day) == .unproven)
}

@Test func delayedReviewMustFollowBothPracticeEvents() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .navigation, instrument: .guitar)
    let first = LearningEvidence(id: "first", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let review = LearningEvidence(id: "review", key: key, kind: .review, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(86_400))
    let later = LearningEvidence(id: "later", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(172_800))
    #expect(EvidenceAssessment.evaluate([later, review, first], for: key, asOf: later.occurredAt) == .practiced)
}

@Test func conflictingDuplicateIdsDoNotDependOnInputOrder() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .chords, task: .construction, instrument: .piano)
    let success = LearningEvidence(id: "same", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let failure = LearningEvidence(id: "same", key: key, kind: .practice, outcome: .failure, assisted: false, occurredAt: day)
    #expect(EvidenceAssessment.evaluate([success, failure], for: key, asOf: day) == .unproven)
    #expect(EvidenceAssessment.evaluate([failure, success], for: key, asOf: day) == .unproven)
}

@Test func failedReviewRequiresFreshEvidenceBeforeRetention() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar)
    func event(_ id: String, _ kind: EvidenceKind, _ outcome: EvidenceOutcome, _ offset: TimeInterval) -> LearningEvidence {
        LearningEvidence(id: id, key: key, kind: kind, outcome: outcome, assisted: false,
                         occurredAt: day.addingTimeInterval(offset))
    }
    let events = [
        event("one", .practice, .success, 0),
        event("two", .practice, .success, 1),
        event("review", .review, .success, 86_400),
        event("failure", .review, .failure, 172_800)
    ]
    #expect(EvidenceAssessment.evaluate(events, for: key, asOf: day.addingTimeInterval(172_800)) == .unproven)
}

@Test func midnightAloneDoesNotEstablishDelayedRetention() {
    let beforeMidnight = Date(timeIntervalSince1970: 1_814_340)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano)
    let first = LearningEvidence(id: "first", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: beforeMidnight)
    let second = LearningEvidence(id: "second", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: beforeMidnight)
    let review = LearningEvidence(id: "review", key: key, kind: .review, outcome: .success, assisted: false, occurredAt: beforeMidnight.addingTimeInterval(120))
    #expect(EvidenceAssessment.evaluate([first, second, review], for: key, asOf: review.occurredAt) == .practiced)
}
