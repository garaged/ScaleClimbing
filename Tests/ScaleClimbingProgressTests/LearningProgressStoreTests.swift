import Foundation
import Testing
import MusicTheoryCore
@testable import ScaleClimbingProgress

@Test func inMemoryStoreRestoresExplicitReviewAndPreferences() {
    let store = InMemoryLearningProgressStore()
    let day = Date(timeIntervalSinceReferenceDate: 1_000_000)
    var progress = store.load().recordingReview(for: .scales, on: day)
    progress.accessibility.simplifiedExplanations = true
    store.save(progress)

    #expect(store.load().record(for: .scales).level == 1)
    #expect(store.load().accessibility.simplifiedExplanations)
}

@Test func userDefaultsStoreRestoresProgress() {
    let suite = "ScaleClimbingProgressTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let store = UserDefaultsLearningProgressStore(defaults: defaults, key: "progress")
    let day = Date(timeIntervalSinceReferenceDate: 1_000_000)
    store.save(LearningProgress().recordingReview(for: .notation, on: day))

    #expect(store.load().record(for: .notation).level == 1)
}

@Test func unreadableLegacyProgressIsNotOverwrittenBySettingsChanges() {
    let suite = "ScaleClimbingProgressTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let original = Data("not a supported progress payload".utf8)
    defaults.set(original, forKey: "progress")
    let store = UserDefaultsLearningProgressStore(defaults: defaults, key: "progress")

    var fallback = store.load()
    #expect(store.storageUnavailable)
    fallback.accessibility.simplifiedExplanations = true
    store.save(fallback)

    #expect(defaults.data(forKey: "progress") == original)
    #expect(store.storageUnavailable)
}

@Test func legacyProgressWithUnknownNestedFieldsIsNotOverwritten() throws {
    let suite = "ScaleClimbingProgressTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let valid = try JSONEncoder().encode(LearningProgress().recordingReview(for: .notes, on: Date()))
    var json = try #require(JSONSerialization.jsonObject(with: valid) as? [String: Any])
    var settings = try #require(json["accessibility"] as? [String: Any])
    settings["futurePreference"] = true
    json["accessibility"] = settings
    let original = try JSONSerialization.data(withJSONObject: json, options: [.sortedKeys])
    defaults.set(original, forKey: "progress")
    let store = UserDefaultsLearningProgressStore(defaults: defaults, key: "progress")
    store.save(store.load())
    #expect(defaults.data(forKey: "progress") == original)
}
