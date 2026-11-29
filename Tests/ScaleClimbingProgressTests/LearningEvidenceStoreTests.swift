import Foundation
import Testing
import MusicTheoryCore
@testable import ScaleClimbingProgress

private func sampleEvidence(_ id: String, success: Bool = true) -> LearningEvidence {
    LearningEvidence(
        id: id,
        key: EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "test-subject"),
        kind: .practice, outcome: success ? .success : .failure, assisted: false,
        occurredAt: Date(timeIntervalSince1970: 1_728_000)
    )
}

@Test func evidenceStorePreservesLegacyAndRestoresIdempotently() throws {
    let suite = "EvidenceStoreTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let legacy = LearningProgress(records: [.notes: MasteryRecord(level: 3, nextReviewDate: Date(timeIntervalSince1970: 100))],
                                  accessibility: LearningAccessibilitySettings(simplifiedExplanations: true, largeControls: false))
    let legacyBytes = try JSONEncoder().encode(legacy)
    defaults.set(legacyBytes, forKey: "legacy")
    let first = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let second = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")

    try first.append(sampleEvidence("one"))
    try second.append(sampleEvidence("one"))
    try second.append(sampleEvidence("two"))
    #expect(try first.load() == [sampleEvidence("one"), sampleEvidence("two")])
    #expect(defaults.data(forKey: "legacy") == legacyBytes)
    #expect(try JSONDecoder().decode(LearningProgress.self, from: legacyBytes) == legacy)
}

@Test func evidenceStoreRefusesToOverwriteMalformedAndFuturePayloads() throws {
    let suite = "EvidenceStoreTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    for text in ["not JSON", "{\"version\":999,\"events\":[]}"] {
        let original = Data(text.utf8)
        defaults.set(original, forKey: "evidence")
        #expect(throws: EvidenceStoreError.self) { try store.append(sampleEvidence("one")) }
        #expect(defaults.data(forKey: "evidence") == original)
    }
}

@Test func evidenceStoreRejectsConflictingAndEmptyIdentifiers() throws {
    let suite = "EvidenceStoreTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    try store.append(sampleEvidence("one"))
    #expect(throws: EvidenceStoreError.self) { try store.append(sampleEvidence("one", success: false)) }
    #expect(throws: EvidenceStoreError.self) { try store.append(sampleEvidence("")) }
    #expect(try store.load() == [sampleEvidence("one")])
}

@Test func scoredReviewIsRejectedUntilEligibleAndCannotBeBackdatedOrFutureDated() throws {
    let suite = "EvidenceStoreTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let day = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    func event(_ id: String, kind: EvidenceKind, time: Date, outcome: EvidenceOutcome = .success) -> LearningEvidence {
        LearningEvidence(id: id, key: key, kind: kind, outcome: outcome, assisted: false, occurredAt: time,
                         origin: EvidenceOrigin(activityID: "notes", modeID: "find", sessionID: "session",
                                                roundID: id, attempt: 1))
    }
    let first = event("one", kind: .practice, time: day)
    let second = event("two", kind: .practice, time: day)
    let reviewTime = day.addingTimeInterval(86_400)
    let early = event("early", kind: .review, time: day.addingTimeInterval(86_399))
    let valid = event("review", kind: .review, time: reviewTime)
    try store.append(first)
    try store.append(second)
    #expect(throws: EvidenceStoreError.reviewNotEligible) { try store.append(early, asOf: reviewTime) }
    #expect(throws: EvidenceStoreError.reviewNotEligible) { try store.append(valid, asOf: day) }
    try store.append(valid, asOf: reviewTime)
    try store.append(valid, asOf: reviewTime)
    #expect(try store.load() == [first, second, valid])
    #expect(EvidenceAssessment.evaluate(try store.load(), for: key, asOf: reviewTime) == .retained)
}

@Test func scoredReviewRequiresQualifiedContextAndPreservesDataOnRejection() throws {
    let suite = "EvidenceStoreTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let time = Date(timeIntervalSince1970: 1_728_000)
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let event = LearningEvidence(id: "review", key: key, kind: .review, outcome: .success,
                                 assisted: false, occurredAt: time)
    #expect(throws: EvidenceStoreError.reviewNotEligible) { try store.append(event, asOf: time) }
    #expect(try store.load().isEmpty)
}

@Test func evidenceStorePreservesUnknownNestedFields() throws {
    let suite = "EvidenceStoreTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    try store.append(sampleEvidence("one"))
    let encoded = try #require(defaults.data(forKey: "evidence"))
    var root = try #require(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
    var events = try #require(root["events"] as? [[String: Any]])
    var key = try #require(events[0]["key"] as? [String: Any])
    key["futureField"] = "preserve"
    events[0]["key"] = key
    root["events"] = events
    let original = try JSONSerialization.data(withJSONObject: root, options: [.sortedKeys])
    defaults.set(original, forKey: "evidence")
    #expect(throws: EvidenceStoreError.unreadableData) { try store.append(sampleEvidence("two")) }
    #expect(defaults.data(forKey: "evidence") == original)
}

@Test func evidenceStoreRejectsScoredExplorationAndUnscoredPractice() throws {
    let suite = "EvidenceStoreTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    let key = EvidenceKey(concept: .notes, task: .exploration, instrument: .theory, subjectID: "pitch-class:0")
    let invalid = LearningEvidence(id: "one", key: key, kind: .exploration, outcome: .success,
                                   assisted: false, occurredAt: Date())
    #expect(throws: EvidenceStoreError.invalidOutcome) { try store.append(invalid) }
    #expect(try store.load().isEmpty)
}
