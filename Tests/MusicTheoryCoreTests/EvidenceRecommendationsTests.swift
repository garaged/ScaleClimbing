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
