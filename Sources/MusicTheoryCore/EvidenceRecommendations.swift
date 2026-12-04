import Foundation

/// A route is supplied by the product catalog; the engine does not create activities.
public struct EvidenceCandidate: Hashable, Sendable, Identifiable {
    public let id: String
    public let routeID: String
    public let key: EvidenceKey

    public init(id: String, routeID: String, key: EvidenceKey) {
        self.id = id
        self.routeID = routeID
        self.key = key
    }
}

public enum EvidenceRecommendationReason: Hashable, Sendable {
    case reviewDue
    case correctivePractice
    case relatedPractice(EvidenceInstrument)
    case continuePractice
    case tryActivity
    case recentlyReviewed
}

public struct EvidenceRecommendation: Hashable, Sendable, Identifiable {
    public let candidate: EvidenceCandidate
    public let state: EvidenceState
    public let reason: EvidenceRecommendationReason
    public var id: String { candidate.id }
}

/// Small transparent ordering rules; related practice explains a suggestion but
/// never changes the target instrument's state.
public enum EvidenceRecommendations {
    public static func make(candidates: [EvidenceCandidate], events: [LearningEvidence],
                            asOf date: Date, limit: Int = 3) -> [EvidenceRecommendation] {
        let items = candidates.map { candidate in
            let state = EvidenceAssessment.evaluate(events, for: candidate.key, asOf: date)
            let reason: EvidenceRecommendationReason
            switch state {
            case .reviewDue:
                reason = .reviewDue
            case .needsPractice:
                reason = .correctivePractice
            case .practiced:
                reason = EvidenceAssessment.reviewEligible(events, for: candidate.key, asOf: date)
                    ? .reviewDue : .continuePractice
            case .assistedPractice:
                reason = .continuePractice
            case .retained:
                reason = .recentlyReviewed
            case .explored, .unproven:
                if let other = relatedInstrument(for: candidate.key, events: events, asOf: date) {
                    reason = .relatedPractice(other)
                } else {
                    reason = .tryActivity
                }
            }
            return EvidenceRecommendation(candidate: candidate, state: state, reason: reason)
        }
        return Array(items.sorted {
            let first = priority($0.reason)
            let second = priority($1.reason)
            return first == second ? $0.id < $1.id : first < second
        }.prefix(max(0, limit)))
    }

    private static func relatedInstrument(for key: EvidenceKey, events: [LearningEvidence],
                                          asOf date: Date) -> EvidenceInstrument? {
        guard key.instrument != .theory, let subject = key.subjectID, !subject.isEmpty else { return nil }
        for other in [EvidenceInstrument.piano, .guitar] where other != key.instrument {
            let related = EvidenceKey(concept: key.concept, task: key.task, instrument: other, subjectID: subject)
            switch EvidenceAssessment.evaluate(events, for: related, asOf: date) {
            case .practiced, .retained, .reviewDue: return other
            case .unproven, .explored, .assistedPractice, .needsPractice: continue
            }
        }
        return nil
    }

    private static func priority(_ reason: EvidenceRecommendationReason) -> Int {
        switch reason {
        case .correctivePractice: return 0
        case .reviewDue: return 1
        case .relatedPractice: return 2
        case .continuePractice: return 3
        case .tryActivity: return 4
        case .recentlyReviewed: return 5
        }
    }
}
