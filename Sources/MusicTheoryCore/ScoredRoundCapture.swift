import Foundation

/// Captures one scored round's first committed attempt; previews and retries do
/// not produce extra events. The caller owns session/round/event identifiers.
public struct ScoredRoundCapture: Equatable, Sendable {
    private let key: EvidenceKey
    private let origin: EvidenceOrigin
    private let eventID: String
    private let kind: EvidenceKind
    private var hasRecorded = false

    public init?(key: EvidenceKey, origin: EvidenceOrigin, eventID: String, kind: EvidenceKind) {
        guard let subjectID = key.subjectID, !subjectID.isEmpty,
              !eventID.isEmpty, !origin.activityID.isEmpty, !origin.modeID.isEmpty,
              !origin.sessionID.isEmpty, !origin.roundID.isEmpty, origin.attempt == 1,
              kind == .practice || kind == .review else { return nil }
        self.key = key
        self.origin = origin
        self.eventID = eventID
        self.kind = kind
    }

    public mutating func record(outcome: EvidenceOutcome, assisted: Bool, at date: Date) -> LearningEvidence? {
        guard !hasRecorded, kind.permits(outcome) else { return nil }
        hasRecorded = true
        return LearningEvidence(id: eventID, key: key, kind: kind, outcome: outcome,
                                assisted: assisted, occurredAt: date, origin: origin)
    }
}
