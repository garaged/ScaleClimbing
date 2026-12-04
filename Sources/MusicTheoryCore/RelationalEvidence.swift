import Foundation

/// Explicit categories describe the observation, not an inferred instrument ability.
public enum EvidenceConcept: String, Codable, Hashable, Sendable {
    case notes, intervals, chords, scales, harmony
}

public enum EvidenceTask: String, Codable, Hashable, Sendable {
    case identification, construction, navigation, listening, transfer, exploration
}

public enum EvidenceInstrument: String, Codable, Hashable, Sendable {
    case theory, piano, guitar
}

public struct EvidenceKey: Codable, Hashable, Sendable {
    public let concept: EvidenceConcept
    public let task: EvidenceTask
    public let instrument: EvidenceInstrument
    /// Stable, bounded subject identifier (for example, a specific pitch class).
    public let subjectID: String?

    public init(concept: EvidenceConcept, task: EvidenceTask, instrument: EvidenceInstrument,
                subjectID: String? = nil) {
        self.concept = concept
        self.task = task
        self.instrument = instrument
        self.subjectID = subjectID
    }
}

public enum EvidenceKind: String, Codable, Hashable, Sendable {
    case exploration, selfReportedReview, practice, review
}

public enum EvidenceOutcome: String, Codable, Hashable, Sendable {
    case success, failure, unscored
}

public extension EvidenceKind {
    func permits(_ outcome: EvidenceOutcome) -> Bool {
        switch self {
        case .practice, .review: return outcome == .success || outcome == .failure
        case .exploration, .selfReportedReview: return outcome == .unscored
        }
    }
}

/// Opaque identifiers identify an exercise mode and a single round within a session.
public struct EvidenceOrigin: Codable, Hashable, Sendable {
    public let activityID: String
    public let modeID: String
    public let sessionID: String
    public let roundID: String
    public let attempt: Int

    public init(activityID: String, modeID: String, sessionID: String, roundID: String, attempt: Int) {
        self.activityID = activityID
        self.modeID = modeID
        self.sessionID = sessionID
        self.roundID = roundID
        self.attempt = attempt
    }
}

/// An event ID must identify one completed action, including across repeated callbacks.
public struct LearningEvidence: Codable, Hashable, Sendable {
    public let id: String
    public let key: EvidenceKey
    public let kind: EvidenceKind
    public let outcome: EvidenceOutcome
    public let assisted: Bool
    public let occurredAt: Date
    public let origin: EvidenceOrigin?

    public init(id: String, key: EvidenceKey, kind: EvidenceKind, outcome: EvidenceOutcome,
                assisted: Bool, occurredAt: Date, origin: EvidenceOrigin? = nil) {
        self.id = id
        self.key = key
        self.kind = kind
        self.outcome = outcome
        self.assisted = assisted
        self.occurredAt = occurredAt
        self.origin = origin
    }
}

public enum EvidenceState: String, Codable, Hashable, Sendable {
    case unproven, explored, assistedPractice, needsPractice, practiced, retained, reviewDue
}

/// Preliminary deterministic classification. These thresholds are product heuristics,
/// not a measurement of learning effectiveness or a claim of mastery.
public enum EvidenceAssessment {
    private struct RoundIdentity: Hashable {
        let activityID: String
        let sessionID: String
        let roundID: String
    }

    public static func evaluate(_ events: [LearningEvidence], for key: EvidenceKey, asOf date: Date) -> EvidenceState {
        guard let subjectID = key.subjectID, !subjectID.isEmpty else { return .unproven }
        let (qualified, independent) = qualifiedEvents(events, asOf: date)
        let observations = qualified.filter {
            $0.key == key && $0.occurredAt <= date && ($0.kind == .practice || $0.kind == .review)
        }
        // A later failure invalidates previous success evidence. Even a failure in
        // an ambiguous round is conservative evidence against older retention.
        let lastFailure = observations.filter { $0.outcome == .failure }.map(\.occurredAt).max()
        let relevant = independent.filter {
            $0.key == key && $0.occurredAt <= date && ($0.kind == .practice || $0.kind == .review) &&
            !$0.assisted && $0.outcome == .success &&
                (lastFailure == nil || $0.occurredAt > lastFailure!)
        }
        let practice = relevant.filter { $0.kind == .practice }
        guard !practice.isEmpty else {
            let assisted = independent.contains {
                $0.key == key && $0.kind == .practice && $0.occurredAt <= date &&
                    $0.assisted && $0.outcome == .success &&
                    (lastFailure == nil || $0.occurredAt > lastFailure!)
            }
            if assisted { return .assistedPractice }
            if lastFailure != nil { return .needsPractice }
            let explored = independent.contains {
                $0.key == key && $0.kind == .exploration && $0.occurredAt <= date
            }
            return explored ? .explored : .unproven
        }

        // A UTC calendar day keeps evaluation independent of device locale/time zone.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let qualifyingReviews = relevant.filter { review in
            guard review.kind == .review else { return false }
            return practice.filter {
                calendar.startOfDay(for: $0.occurredAt) < calendar.startOfDay(for: review.occurredAt) &&
                    review.occurredAt.timeIntervalSince($0.occurredAt) >= 86_400
            }.count >= 2
        }
        guard let latestReview = qualifyingReviews.map(\.occurredAt).max() else { return .practiced }
        // Scheduling heuristic, not a scientific prediction or a mastery percentage.
        return date.timeIntervalSince(latestReview) >= 30 * 86_400 ? .reviewDue : .retained
    }
    /// A deliberately conservative product heuristic for one exact subject, task
    /// and instrument. It is not a validated measure of learning effectiveness.
    public static func hasProvisionalMastery(_ events: [LearningEvidence], for key: EvidenceKey, asOf date: Date) -> Bool {
        guard evaluate(events, for: key, asOf: date) == .retained else { return false }
        let (qualified, independent) = qualifiedEvents(events, asOf: date)
        let failure = qualified.filter {
            $0.key == key && ($0.kind == .practice || $0.kind == .review) && $0.outcome == .failure
        }.map(\.occurredAt).max()
        let successes = independent.filter {
            $0.key == key && !$0.assisted && $0.outcome == .success &&
                (failure == nil || $0.occurredAt > failure!)
        }
        let practice = successes.filter { $0.kind == .practice }
        let reviews = successes.filter { review in
            review.kind == .review && practice.filter {
                review.occurredAt.timeIntervalSince($0.occurredAt) >= 86_400
            }.count >= 2
        }.map(\.occurredAt).sorted()
        guard let first = reviews.first, let last = reviews.last, reviews.count >= 2 else { return false }
        return last.timeIntervalSince(first) >= 7 * 86_400
    }

    /// Review is offered only after two independent unassisted successes have
    /// aged at least a day, or when a previously retained subject is due again.
    public static func reviewEligible(_ events: [LearningEvidence], for key: EvidenceKey, asOf date: Date) -> Bool {
        let state = evaluate(events, for: key, asOf: date)
        if state == .reviewDue { return true }
        guard state == .practiced else { return false }
        let (qualified, independent) = qualifiedEvents(events, asOf: date)
        let failures = qualified.filter {
            $0.key == key && ($0.kind == .practice || $0.kind == .review) && $0.outcome == .failure
        }
        let lastFailure = failures.map(\.occurredAt).max()
        let successes = independent.filter {
            $0.key == key && $0.kind == .practice && $0.outcome == .success && !$0.assisted &&
                (lastFailure == nil || $0.occurredAt > lastFailure!)
        }.map(\.occurredAt).sorted()
        return successes.count >= 2 && date.timeIntervalSince(successes[1]) >= 86_400
    }

    private static func qualifiedEvents(_ events: [LearningEvidence], asOf date: Date)
        -> (qualified: [LearningEvidence], independent: [LearningEvidence]) {
        // Reject ambiguous identifiers altogether; choosing either conflicting value
        // would let event order change the result.
        let groups = Dictionary(grouping: events.filter { !$0.id.isEmpty && $0.occurredAt <= date }, by: \.id)
        let unique = groups.values.compactMap { group -> LearningEvidence? in
            guard let first = group.first, group.allSatisfy({ $0 == first }) else { return nil }
            return first
        }
        // Observations lacking provenance or representing retries cannot establish
        // independent performance. Ambiguous duplicate round records are discarded.
        let qualified = unique.filter { event in
            guard event.kind.permits(event.outcome), let origin = event.origin else { return false }
            return !origin.activityID.isEmpty && !origin.modeID.isEmpty &&
                !origin.sessionID.isEmpty && !origin.roundID.isEmpty && origin.attempt == 1
        }
        let rounds = Dictionary(grouping: qualified) { event in
            let origin = event.origin!
            return RoundIdentity(activityID: origin.activityID, sessionID: origin.sessionID, roundID: origin.roundID)
        }
        let independent = rounds.values.compactMap { $0.count == 1 ? $0.first : nil }
        return (qualified, independent)
    }

}
