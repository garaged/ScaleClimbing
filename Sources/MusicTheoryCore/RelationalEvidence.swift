import Foundation

/// Explicit categories describe the observation, not an inferred instrument ability.
public enum EvidenceConcept: String, Codable, Hashable, Sendable {
    case notes, intervals, chords, scales, harmony
}

public enum EvidenceTask: String, Codable, Hashable, Sendable {
    case identification, construction, navigation, listening
}

public enum EvidenceInstrument: String, Codable, Hashable, Sendable {
    case theory, piano, guitar
}

public struct EvidenceKey: Codable, Hashable, Sendable {
    public let concept: EvidenceConcept
    public let task: EvidenceTask
    public let instrument: EvidenceInstrument

    public init(concept: EvidenceConcept, task: EvidenceTask, instrument: EvidenceInstrument) {
        self.concept = concept
        self.task = task
        self.instrument = instrument
    }
}

public enum EvidenceKind: String, Codable, Hashable, Sendable {
    case exploration, selfReportedReview, practice, review
}

public enum EvidenceOutcome: String, Codable, Hashable, Sendable {
    case success, failure
}

/// An event ID must identify one completed action, including across repeated callbacks.
public struct LearningEvidence: Codable, Hashable, Sendable {
    public let id: String
    public let key: EvidenceKey
    public let kind: EvidenceKind
    public let outcome: EvidenceOutcome
    public let assisted: Bool
    public let occurredAt: Date

    public init(id: String, key: EvidenceKey, kind: EvidenceKind, outcome: EvidenceOutcome,
                assisted: Bool, occurredAt: Date) {
        self.id = id
        self.key = key
        self.kind = kind
        self.outcome = outcome
        self.assisted = assisted
        self.occurredAt = occurredAt
    }
}

public enum EvidenceState: String, Codable, Hashable, Sendable {
    case unproven, practiced, retained
}

/// Preliminary deterministic classification. These thresholds are product heuristics,
/// not a measurement of learning effectiveness or a claim of mastery.
public enum EvidenceAssessment {
    public static func evaluate(_ events: [LearningEvidence], for key: EvidenceKey, asOf date: Date) -> EvidenceState {
        // Reject ambiguous identifiers altogether; choosing either conflicting value
        // would let event order change the result.
        let groups = Dictionary(grouping: events.filter { !$0.id.isEmpty }, by: \.id)
        let unique = groups.values.compactMap { group -> LearningEvidence? in
            guard let first = group.first, group.allSatisfy({ $0 == first }) else { return nil }
            return first
        }
        let observations = unique.filter {
            $0.key == key && $0.occurredAt <= date && ($0.kind == .practice || $0.kind == .review)
        }
        // A later failure invalidates previous success evidence. At equal timestamps,
        // failure wins so ordering cannot grant retained status.
        let lastFailure = observations.filter { $0.outcome == .failure }.map(\.occurredAt).max()
        let relevant = observations.filter {
            !$0.assisted && $0.outcome == .success &&
                (lastFailure == nil || $0.occurredAt > lastFailure!)
        }
        let practice = relevant.filter { $0.kind == .practice }
        guard !practice.isEmpty else { return .unproven }

        // A UTC calendar day keeps evaluation independent of device locale/time zone.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let hasDelayedReview = relevant.contains { review in
            guard review.kind == .review else { return false }
            return practice.filter {
                calendar.startOfDay(for: $0.occurredAt) < calendar.startOfDay(for: review.occurredAt) &&
                    review.occurredAt.timeIntervalSince($0.occurredAt) >= 86_400
            }.count >= 2
        }
        return hasDelayedReview ? .retained : .practiced
    }
}
