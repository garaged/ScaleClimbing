import Foundation
import Testing
@testable import MusicTheoryCore

@Test func relatedPracticeCanSuggestGuitarWithoutProvingGuitarProficiency() {
    let now = Date(timeIntervalSince1970: 1_728_000)
    let piano = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let guitar = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:0")
    let origin = EvidenceOrigin(activityID: "notes", modeID: "find", sessionID: "one", roundID: "one", attempt: 1)
    let observation = LearningEvidence(id: "one", key: piano, kind: .practice, outcome: .success,
                                       assisted: false, occurredAt: now, origin: origin)
    let candidate = EvidenceCandidate(id: "guitar", routeID: "fretboardFoundations", key: guitar)
    let plan = EvidenceRecommendations.make(candidates: [candidate], events: [observation], asOf: now)
    #expect(plan.count == 1)
    #expect(plan[0].state == .unproven)
    #expect(plan[0].reason == .relatedPractice(.piano))
}

@Test func recommendationOrderIsStableAndDoesNotUseUnrelatedOrAssistedEvidence() {
    let now = Date(timeIntervalSince1970: 1_728_000)
    let guitarC = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:0")
    let pianoD = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:2")
    let origin = EvidenceOrigin(activityID: "notes", modeID: "find", sessionID: "one", roundID: "one", attempt: 1)
    let observation = LearningEvidence(id: "one", key: pianoD, kind: .practice, outcome: .success,
                                       assisted: true, occurredAt: now, origin: origin)
    let later = EvidenceCandidate(id: "z", routeID: "fretboardFoundations", key: guitarC)
    let earlier = EvidenceCandidate(id: "a", routeID: "fretboardFoundations", key: guitarC)
    let plan = EvidenceRecommendations.make(candidates: [later, earlier], events: [observation], asOf: now)
    #expect(plan.map(\.id) == ["a", "z"])
    #expect(plan.allSatisfy { $0.reason == .tryActivity })
    #expect(EvidenceRecommendations.make(candidates: [later], events: [], asOf: now, limit: 0).isEmpty)
}

@Test func dueReviewPrecedesNewActivities() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    func observation(_ id: String, kind: EvidenceKind, date: Date) -> LearningEvidence {
        LearningEvidence(id: id, key: key, kind: kind, outcome: .success, assisted: false, occurredAt: date,
                         origin: EvidenceOrigin(activityID: "notes", modeID: "find", sessionID: "one", roundID: id, attempt: 1))
    }
    let reviewDate = day.addingTimeInterval(86_400)
    let events = [observation("a", kind: .practice, date: day),
                  observation("b", kind: .practice, date: day),
                  observation("c", kind: .review, date: reviewDate)]
    let due = EvidenceCandidate(id: "z-due", routeID: "noteHunter", key: key)
    let newKey = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:2")
    let fresh = EvidenceCandidate(id: "a-new", routeID: "noteHunter", key: newKey)
    let plan = EvidenceRecommendations.make(candidates: [fresh, due], events: events,
                                            asOf: reviewDate.addingTimeInterval(30 * 86_400))
    #expect(plan.map(\.id) == ["z-due", "a-new"])
    #expect(plan.first?.reason == .reviewDue)
}

@Test func assistedPracticeAloneDoesNotSuggestCrossInstrumentTransfer() {
    let now = Date(timeIntervalSince1970: 1_728_000)
    let piano = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let guitar = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:0")
    let origin = EvidenceOrigin(activityID: "notes", modeID: "find", sessionID: "one", roundID: "one", attempt: 1)
    let assisted = LearningEvidence(id: "one", key: piano, kind: .practice, outcome: .success,
                                    assisted: true, occurredAt: now, origin: origin)
    let candidate = EvidenceCandidate(id: "guitar", routeID: "fretboardFoundations", key: guitar)
    let plan = EvidenceRecommendations.make(candidates: [candidate], events: [assisted], asOf: now)
    #expect(plan.first?.state == .unproven)
    #expect(plan.first?.reason == .tryActivity)
}

@Test func firstEligibleDelayedReviewIsRecommended() {
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    func practice(_ id: String) -> LearningEvidence {
        LearningEvidence(id: id, key: key, kind: .practice, outcome: .success, assisted: false, occurredAt: day,
                         origin: EvidenceOrigin(activityID: "notes", modeID: "find", sessionID: "one", roundID: id, attempt: 1))
    }
    let candidate = EvidenceCandidate(id: "notes", routeID: "noteHunter", key: key)
    let plan = EvidenceRecommendations.make(candidates: [candidate], events: [practice("a"), practice("b")],
                                            asOf: day.addingTimeInterval(86_400))
    #expect(plan.first?.state == .practiced)
    #expect(plan.first?.reason == .reviewDue)
}

@Test func failedAttemptProducesCorrectiveRecommendationForTheSameInstrument() {
    let now = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:0")
    let origin = EvidenceOrigin(activityID: "fretboard-foundations", modeID: "noteClass",
                                sessionID: "session", roundID: "round", attempt: 1)
    let failed = LearningEvidence(id: "one", key: key, kind: .practice, outcome: .failure,
                                   assisted: false, occurredAt: now, origin: origin)
    let candidate = EvidenceCandidate(id: "guitar", routeID: "fretboardFoundations", key: key)
    let plan = EvidenceRecommendations.make(candidates: [candidate], events: [failed], asOf: now)
    #expect(plan.first?.state == .needsPractice)
    #expect(plan.first?.reason == .correctivePractice)
}
