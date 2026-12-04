import Combine
import Foundation
import MusicTheoryCore
import ScaleClimbingProgress

@MainActor
public final class LearningPathViewModel: ObservableObject {
    @Published public private(set) var progress: LearningProgress
    @Published public private(set) var storageUnavailable: Bool
    @Published public private(set) var evidenceUnavailable = false
    @Published public private(set) var relatedPractice: [EvidenceRecommendation] = []
    @Published public private(set) var correctivePractice: [EvidenceRecommendation] = []
    @Published public private(set) var noteEvidence: [EvidenceRecommendation] = []
    @Published public private(set) var exploredNotes: [PitchClass] = []
    @Published public private(set) var duePianoReviews: [EvidenceRecommendation] = []
    @Published public private(set) var dueGuitarReviews: [EvidenceRecommendation] = []

    private let store: LearningProgressStore
    private let evidenceStore: UserDefaultsEvidenceStore
    private let now: () -> Date

    public init(
        store: LearningProgressStore = UserDefaultsLearningProgressStore(),
        today: Date? = nil,
        evidenceStore: UserDefaultsEvidenceStore = UserDefaultsEvidenceStore()
    ) {
        self.store = store
        self.evidenceStore = evidenceStore
        if let today { self.now = { today } }
        else { self.now = { Date() } }
        self.progress = store.load()
        self.storageUnavailable = store.storageUnavailable
        reloadEvidence()
    }

    public var plan: [DailyPracticeItem] {
        DailyPracticePlan.make(progress: progress, on: now())
    }

    /// Recommend only note subjects that the destination activities can practice.
    /// A related suggestion is not evidence of target-instrument proficiency.
    public func reloadEvidence() {
        do {
            let events = try evidenceStore.load()
            evidenceUnavailable = false
            let prefix = "pitch-class:"
            let values = Set(events.compactMap { event -> Int? in
                guard event.key.concept == .notes, event.key.task == .identification,
                      let subject = event.key.subjectID, subject.hasPrefix(prefix),
                      let value = Int(subject.dropFirst(prefix.count)),
                      (0...11).contains(value), subject == prefix + String(value) else { return nil }
                return value
            })
            let exposureValues = Set(events.compactMap { event -> Int? in
                guard event.key.concept == .notes, event.key.task == .exploration,
                      event.key.instrument == .theory, let subject = event.key.subjectID,
                      subject.hasPrefix(prefix), let value = Int(subject.dropFirst(prefix.count)),
                      (0...11).contains(value), subject == prefix + String(value) else { return nil }
                return value
            })
            exploredNotes = exposureValues.sorted().compactMap { value in
                let key = EvidenceKey(concept: .notes, task: .exploration, instrument: .theory,
                                      subjectID: prefix + String(value))
                guard EvidenceAssessment.evaluate(events, for: key, asOf: now()) == .explored else { return nil }
                return PitchClass(rawValue: value)
            }
            var candidates: [EvidenceCandidate] = []
            let pianoNotes = Set([0, 2, 4, 5, 7, 9, 11])
            for value in values.sorted() {
                let subject = prefix + String(value)
                if pianoNotes.contains(value) {
                    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: subject)
                    candidates.append(EvidenceCandidate(id: "piano-" + subject, routeID: "noteHunter", key: key))
                }
                let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: subject)
                candidates.append(EvidenceCandidate(id: "guitar-" + subject, routeID: "fretboardFoundations", key: key))
            }
            let all = EvidenceRecommendations.make(candidates: candidates, events: events, asOf: now(),
                                                   limit: candidates.count)
            duePianoReviews = Array(all.filter {
                $0.reason == .reviewDue && $0.candidate.key.instrument == .piano
            }.prefix(3))
            dueGuitarReviews = Array(all.filter {
                $0.reason == .reviewDue && $0.candidate.key.instrument == .guitar
            }.prefix(3))
            noteEvidence = all.filter { $0.state != .unproven }.sorted { $0.id < $1.id }
            correctivePractice = Array(all.filter { $0.reason == .correctivePractice }.prefix(3))
            relatedPractice = Array(all.filter {
                if case .relatedPractice = $0.reason { return true }
                return false
            }.prefix(3))
        } catch {
            relatedPractice = []
            correctivePractice = []
            noteEvidence = []
            exploredNotes = []
            duePianoReviews = []
            dueGuitarReviews = []
            evidenceUnavailable = true
        }
    }

    public func markReviewed(_ skill: PracticeSkill) {
        guard !storageUnavailable else { return }
        progress = progress.recordingReview(for: skill, on: now())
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
