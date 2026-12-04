import Foundation
import Testing
@testable import MusicTheoryCore

private func testEvidence(id: String, key: EvidenceKey, kind: EvidenceKind,
                          outcome: EvidenceOutcome, assisted: Bool, occurredAt: Date) -> LearningEvidence {
    LearningEvidence(id: id, key: key, kind: kind, outcome: outcome, assisted: assisted, occurredAt: occurredAt,
                     origin: EvidenceOrigin(activityID: "test", modeID: "test", sessionID: "session",
                                            roundID: id, attempt: 1))
}

@Test func relationalEvidenceDoesNotTransferInstrumentProficiency() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let piano = EvidenceKey(concept: .chords, task: .construction, instrument: .piano, subjectID: "test-subject")
    let guitar = EvidenceKey(concept: .chords, task: .construction, instrument: .guitar, subjectID: "test-subject")
    let events = [
        testEvidence(id: "one", key: piano, kind: .practice, outcome: .success, assisted: false, occurredAt: day),
        testEvidence(id: "two", key: piano, kind: .review, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(86_400))
    ]
    #expect(EvidenceAssessment.evaluate(events, for: guitar, asOf: day.addingTimeInterval(172_800)) == .unproven)
}

@Test func retentionNeedsIndependentUnassistedSuccessAndDelayedReview() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "test-subject")
    let first = testEvidence(id: "one", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let second = testEvidence(id: "two", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let review = testEvidence(id: "three", key: key, kind: .review, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(86_400))
    #expect(EvidenceAssessment.evaluate([first, second, first], for: key, asOf: day) == .practiced)
    #expect(EvidenceAssessment.evaluate([first, second, review], for: key, asOf: day.addingTimeInterval(86_400)) == .retained)
}

@Test func assistedFailureExplorationAndFutureCannotEstablishPractice() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .intervals, task: .identification, instrument: .theory, subjectID: "test-subject")
    let events = [
        testEvidence(id: "a", key: key, kind: .practice, outcome: .success, assisted: true, occurredAt: day),
        testEvidence(id: "b", key: key, kind: .practice, outcome: .failure, assisted: false, occurredAt: day),
        testEvidence(id: "c", key: key, kind: .exploration, outcome: .unscored, assisted: false, occurredAt: day),
        testEvidence(id: "d", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(86_400))
    ]
    #expect(EvidenceAssessment.evaluate(events, for: key, asOf: day) == .needsPractice)
}

@Test func delayedReviewMustFollowBothPracticeEvents() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .navigation, instrument: .guitar, subjectID: "test-subject")
    let first = testEvidence(id: "first", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let review = testEvidence(id: "review", key: key, kind: .review, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(86_400))
    let later = testEvidence(id: "later", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day.addingTimeInterval(172_800))
    #expect(EvidenceAssessment.evaluate([later, review, first], for: key, asOf: later.occurredAt) == .practiced)
}

@Test func conflictingDuplicateIdsDoNotDependOnInputOrder() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .chords, task: .construction, instrument: .piano, subjectID: "test-subject")
    let success = testEvidence(id: "same", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let failure = testEvidence(id: "same", key: key, kind: .practice, outcome: .failure, assisted: false, occurredAt: day)
    #expect(EvidenceAssessment.evaluate([success, failure], for: key, asOf: day) == .unproven)
    #expect(EvidenceAssessment.evaluate([failure, success], for: key, asOf: day) == .unproven)
}

@Test func failedReviewRequiresFreshEvidenceBeforeRetention() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "test-subject")
    func event(_ id: String, _ kind: EvidenceKind, _ outcome: EvidenceOutcome, _ offset: TimeInterval) -> LearningEvidence {
        testEvidence(id: id, key: key, kind: kind, outcome: outcome, assisted: false,
                         occurredAt: day.addingTimeInterval(offset))
    }
    let events = [
        event("one", .practice, .success, 0),
        event("two", .practice, .success, 1),
        event("review", .review, .success, 86_400),
        event("failure", .review, .failure, 172_800)
    ]
    #expect(EvidenceAssessment.evaluate(events, for: key, asOf: day.addingTimeInterval(172_800)) == .needsPractice)
}

@Test func midnightAloneDoesNotEstablishDelayedRetention() {
    let beforeMidnight = Date(timeIntervalSince1970: 1_814_340)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "test-subject")
    let first = testEvidence(id: "first", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: beforeMidnight)
    let second = testEvidence(id: "second", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: beforeMidnight)
    let review = testEvidence(id: "review", key: key, kind: .review, outcome: .success, assisted: false, occurredAt: beforeMidnight.addingTimeInterval(120))
    #expect(EvidenceAssessment.evaluate([first, second, review], for: key, asOf: review.occurredAt) == .practiced)
}

@Test func retriesAndAmbiguousDuplicateRoundsCannotEstablishIndependentPractice() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "test-subject")
    func observation(_ id: String, round: String, attempt: Int) -> LearningEvidence {
        LearningEvidence(id: id, key: key, kind: .practice, outcome: .success, assisted: false,
                         occurredAt: day, origin: EvidenceOrigin(activityID: "notes", modeID: "find",
                                                                 sessionID: "session", roundID: round, attempt: attempt))
    }
    let events = [observation("a", round: "round-1", attempt: 1),
                  observation("b", round: "round-1", attempt: 1),
                  observation("retry", round: "round-2", attempt: 2)]
    #expect(EvidenceAssessment.evaluate(events, for: key, asOf: day) == .unproven)
    let unknownOrigin = LearningEvidence(id: "old", key: key, kind: .practice, outcome: .success,
                                         assisted: false, occurredAt: day)
    #expect(EvidenceAssessment.evaluate([unknownOrigin], for: key, asOf: day) == .unproven)
}

@Test func practiceOnOneSubjectDoesNotProveAnotherSubject() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let c = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:c")
    let d = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:d")
    let event = testEvidence(id: "one", key: c, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    #expect(EvidenceAssessment.evaluate([event], for: c, asOf: day) == .practiced)
    #expect(EvidenceAssessment.evaluate([event], for: d, asOf: day) == .unproven)
    let broad = EvidenceKey(concept: .notes, task: .identification, instrument: .piano)
    let broadEvent = testEvidence(id: "two", key: broad, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    #expect(EvidenceAssessment.evaluate([broadEvent], for: broad, asOf: day) == .unproven)
}

@Test func oldRetentionPromptsReviewAtThirtyDays() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:c")
    let first = testEvidence(id: "a", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let second = testEvidence(id: "b", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let review = testEvidence(id: "c", key: key, kind: .review, outcome: .success, assisted: false,
                              occurredAt: day.addingTimeInterval(86_400))
    #expect(EvidenceAssessment.evaluate([first, second, review], for: key,
              asOf: review.occurredAt.addingTimeInterval(30 * 86_400 - 1)) == .retained)
    #expect(EvidenceAssessment.evaluate([first, second, review], for: key,
              asOf: review.occurredAt.addingTimeInterval(30 * 86_400)) == .reviewDue)
}

@Test func futureConflictsDoNotChangeEarlierAssessment() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:c")
    let current = testEvidence(id: "one", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let future = testEvidence(id: "one", key: key, kind: .practice, outcome: .failure, assisted: false,
                              occurredAt: day.addingTimeInterval(86_400))
    #expect(EvidenceAssessment.evaluate([current, future], for: key, asOf: day) == .practiced)
}

@Test func assistedSuccessIsDistinctFromUnassistedPractice() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let assisted = testEvidence(id: "a", key: key, kind: .practice, outcome: .success, assisted: true, occurredAt: day)
    let exploration = testEvidence(id: "b", key: key, kind: .exploration, outcome: .unscored, assisted: false, occurredAt: day)
    #expect(EvidenceAssessment.evaluate([exploration], for: key, asOf: day) == .explored)
    #expect(EvidenceAssessment.evaluate([assisted], for: key, asOf: day) == .assistedPractice)
}

@Test func firstReviewRequiresTwoIndependentSuccessesAtLeastADayEarlier() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let one = testEvidence(id: "a", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    let two = testEvidence(id: "b", key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day)
    #expect(!EvidenceAssessment.reviewEligible([one], for: key, asOf: day.addingTimeInterval(172_800)))
    #expect(!EvidenceAssessment.reviewEligible([one, two], for: key, asOf: day.addingTimeInterval(86_399)))
    #expect(EvidenceAssessment.reviewEligible([one, two], for: key, asOf: day.addingTimeInterval(86_400)))
    let failure = testEvidence(id: "failure", key: key, kind: .practice, outcome: .failure, assisted: false,
                               occurredAt: day.addingTimeInterval(86_400))
    #expect(!EvidenceAssessment.reviewEligible([one, two, failure], for: key, asOf: day.addingTimeInterval(172_800)))
}
