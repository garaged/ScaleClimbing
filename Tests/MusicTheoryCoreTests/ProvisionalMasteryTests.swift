import Foundation
import Testing
@testable import MusicTheoryCore

@Test func provisionalMasteryRequiresRepeatedDelayedUnassistedReviews() {
    let start = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    func event(_ id: String, kind: EvidenceKind, outcome: EvidenceOutcome = .success,
               assisted: Bool = false, day: Double) -> LearningEvidence {
        LearningEvidence(id: id, key: key, kind: kind, outcome: outcome, assisted: assisted,
                         occurredAt: start.addingTimeInterval(day * 86_400),
                         origin: EvidenceOrigin(activityID: "notes", modeID: "find",
                                                sessionID: "session", roundID: id, attempt: 1))
    }
    let a = event("a", kind: .practice, day: 0)
    let b = event("b", kind: .practice, day: 0)
    let first = event("first", kind: .review, day: 1)
    let second = event("second", kind: .review, day: 8)
    let now = start.addingTimeInterval(8 * 86_400)
    #expect(!EvidenceAssessment.hasProvisionalMastery([a, b, first], for: key, asOf: now))
    #expect(EvidenceAssessment.hasProvisionalMastery([a, b, first, second], for: key, asOf: now))
    let assisted = event("second", kind: .review, assisted: true, day: 8)
    #expect(!EvidenceAssessment.hasProvisionalMastery([a, b, first, assisted], for: key, asOf: now))
    let failure = event("failure", kind: .review, outcome: .failure, day: 8)
    #expect(!EvidenceAssessment.hasProvisionalMastery([a, b, first, second, failure], for: key, asOf: now))
    let guitar = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "pitch-class:0")
    #expect(!EvidenceAssessment.hasProvisionalMastery([a, b, first, second], for: guitar, asOf: now))
}
