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
