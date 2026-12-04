import Foundation
import MusicTheoryCore

public enum EvidenceStoreError: Error, Equatable {
    case unreadableData
    case unsupportedVersion(Int)
    case invalidIdentifier
    case invalidOutcome
    case conflictingIdentifier
    case encodingFailure
    case reviewNotEligible
}

/// A separate, additive store: legacy self-reported review bytes are never rewritten.
/// The lock serializes read-modify-write operations among instances in this process.
public final class UserDefaultsEvidenceStore {
    private struct Header: Decodable {
        let version: Int
    }

    private struct Envelope: Codable {
        let version: Int
        var events: [LearningEvidence]
    }

    private static let lock = NSLock()
    private static let currentVersion = 1
    private let defaults: UserDefaults
    private let key: String

    public init(defaults: UserDefaults = .standard,
                key: String = "org.garaged.ScaleClimbing.learningEvidence") {
        self.defaults = defaults
        self.key = key
    }

    /// Returns the original stored bytes without decoding or modifying them.
    /// Unsupported non-data values are reported rather than replaced.
    public func preservedData() throws -> Data? {
        Self.lock.lock()
        defer { Self.lock.unlock() }
        guard let value = defaults.object(forKey: key) else { return nil }
        guard let data = value as? Data else { throw EvidenceStoreError.unreadableData }
        return data
    }

    public func load() throws -> [LearningEvidence] {
        Self.lock.lock()
        defer { Self.lock.unlock() }
        return try read().events
    }

    public func append(_ event: LearningEvidence, asOf date: Date = Date()) throws {
        guard !event.id.isEmpty else { throw EvidenceStoreError.invalidIdentifier }
        guard event.kind.permits(event.outcome) else { throw EvidenceStoreError.invalidOutcome }
        Self.lock.lock()
        defer { Self.lock.unlock() }
        var envelope = try read()
        if let existing = envelope.events.first(where: { $0.id == event.id }) {
            guard existing == event else { throw EvidenceStoreError.conflictingIdentifier }
            return
        }
        if event.kind == .review {
            guard event.occurredAt <= date,
                  let subject = event.key.subjectID, !subject.isEmpty,
                  let origin = event.origin, !origin.activityID.isEmpty, !origin.modeID.isEmpty,
                  !origin.sessionID.isEmpty, !origin.roundID.isEmpty, origin.attempt == 1,
                  !envelope.events.contains(where: { existing in
                      guard let previous = existing.origin else { return false }
                      return previous.activityID == origin.activityID && previous.sessionID == origin.sessionID &&
                          previous.roundID == origin.roundID
                  }),
                  EvidenceAssessment.reviewEligible(envelope.events, for: event.key, asOf: event.occurredAt)
            else { throw EvidenceStoreError.reviewNotEligible }
        }
        envelope.events.append(event)
        guard let encoded = try? JSONEncoder().encode(envelope) else {
            throw EvidenceStoreError.encodingFailure
        }
        defaults.set(encoded, forKey: key)
    }

    private func read() throws -> Envelope {
        guard let object = defaults.object(forKey: key) else {
            return Envelope(version: Self.currentVersion, events: [])
        }
        guard let data = object as? Data,
              let header = try? JSONDecoder().decode(Header.self, from: data) else {
            throw EvidenceStoreError.unreadableData
        }
        guard header.version == Self.currentVersion else {
            throw EvidenceStoreError.unsupportedVersion(header.version)
        }
        guard hasKnownFields(data),
              let envelope = try? JSONDecoder().decode(Envelope.self, from: data),
              envelope.events.allSatisfy({ !$0.id.isEmpty }),
              Set(envelope.events.map(\.id)).count == envelope.events.count else {
            throw EvidenceStoreError.unreadableData
        }
        return envelope
    }
    /// Codable ignores unknown keys, so validate the schema before allowing a
    /// read-modify-write to avoid deleting fields from a newer payload.
    private func hasKnownFields(_ data: Data) -> Bool {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              Set(root.keys) == Set(["version", "events"]),
              let events = root["events"] as? [[String: Any]] else { return false }
        let requiredEvent = Set(["id", "key", "kind", "outcome", "assisted", "occurredAt"])
        let allowedEvent = requiredEvent.union(["origin"])
        let requiredKey = Set(["concept", "task", "instrument"])
        let allowedKey = requiredKey.union(["subjectID"])
        return events.allSatisfy { event in
            let eventKeys = Set(event.keys)
            guard requiredEvent.isSubset(of: eventKeys), eventKeys.isSubset(of: allowedEvent),
                  let key = event["key"] as? [String: Any] else { return false }
            let keyFields = Set(key.keys)
            guard requiredKey.isSubset(of: keyFields), keyFields.isSubset(of: allowedKey) else { return false }
            guard let origin = event["origin"], !(origin is NSNull) else { return true }
            guard let fields = origin as? [String: Any] else { return false }
            return Set(fields.keys) == Set(["activityID", "modeID", "sessionID", "roundID", "attempt"])
        }
    }

}
