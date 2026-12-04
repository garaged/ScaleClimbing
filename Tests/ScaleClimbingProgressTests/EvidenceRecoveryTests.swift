import Foundation
import Testing
@testable import ScaleClimbingProgress

@Test func unreadableEvidenceCanBeRetrievedWithoutChangingIt() throws {
    let suite = "EvidenceRecoveryTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let original = Data("{\"version\":999,\"events\":[]}".utf8)
    defaults.set(original, forKey: "evidence")
    let store = UserDefaultsEvidenceStore(defaults: defaults, key: "evidence")
    #expect(try store.preservedData() == original)
    #expect(defaults.data(forKey: "evidence") == original)
}
