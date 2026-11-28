import Combine
import Foundation
import MusicTheoryCore
import ScaleClimbingProgress

@MainActor
public final class LearningPathViewModel: ObservableObject {
    @Published public private(set) var progress: LearningProgress
    @Published public private(set) var storageUnavailable: Bool

    private let store: LearningProgressStore
    private let today: Date

    public init(
        store: LearningProgressStore = UserDefaultsLearningProgressStore(),
        today: Date = Date()
    ) {
        self.store = store
        self.today = today
        self.progress = store.load()
        self.storageUnavailable = store.storageUnavailable
    }

    public var plan: [DailyPracticeItem] {
        DailyPracticePlan.make(progress: progress, on: today)
    }

    public func markReviewed(_ skill: PracticeSkill) {
        guard !storageUnavailable else { return }
        progress = progress.recordingReview(for: skill, on: today)
        store.save(progress)
        storageUnavailable = store.storageUnavailable
    }

    public func setSimplified(_ value: Bool) {
        guard !storageUnavailable else { return }
        progress.accessibility.simplifiedExplanations = value
        store.save(progress)
        storageUnavailable = store.storageUnavailable
    }

    public func setLargeControls(_ value: Bool) {
        guard !storageUnavailable else { return }
        progress.accessibility.largeControls = value
        store.save(progress)
        storageUnavailable = store.storageUnavailable
    }
}
