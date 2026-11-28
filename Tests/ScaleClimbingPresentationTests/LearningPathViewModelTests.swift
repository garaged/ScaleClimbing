import Foundation
import MusicTheoryCore
import ScaleClimbingProgress
@testable import ScaleClimbingPresentation
import Testing

@MainActor
@Test func explicitReviewPersistsAndRefreshesPlan() {
    let store = InMemoryLearningProgressStore()
    let vm = LearningPathViewModel(
        store: store,
        today: Date(timeIntervalSinceReferenceDate: 1_000)
    )
    let skill = vm.plan[0].skill

    vm.markReviewed(skill)

    #expect(store.load().record(for: skill).level == 1)
    #expect(vm.progress.record(for: skill).level == 1)
}

@MainActor
@Test func preferencesPersistThroughTheStore() {
    let store = InMemoryLearningProgressStore()
    let vm = LearningPathViewModel(
        store: store,
        today: Date(timeIntervalSinceReferenceDate: 1_000)
    )

    vm.setSimplified(true)
    vm.setLargeControls(false)

    let reloaded = LearningPathViewModel(store: store, today: Date(timeIntervalSinceReferenceDate: 1_000))
    #expect(reloaded.progress.accessibility.simplifiedExplanations)
    #expect(!reloaded.progress.accessibility.largeControls)
}

@MainActor
@Test func unavailableStoredProgressCannotBeChanged() {
    let suite = "LearningPathViewModelTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let original = Data("unreadable".utf8)
    defaults.set(original, forKey: "progress")
    let store = UserDefaultsLearningProgressStore(defaults: defaults, key: "progress")
    let vm = LearningPathViewModel(store: store, today: Date(timeIntervalSince1970: 1_000))
    #expect(vm.storageUnavailable)
    vm.markReviewed(.notes)
    vm.setSimplified(true)
    #expect(defaults.data(forKey: "progress") == original)
    #expect(vm.progress.records.isEmpty)
}
