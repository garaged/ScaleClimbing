import Foundation
import MusicTheoryCore

public enum EvidenceStoreError: Error, Equatable {
    case unreadableData
    case unsupportedVersion(Int)
    case invalidIdentifier
    case conflictingIdentifier
    case encodingFailure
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

    public func load() throws -> [LearningEvidence] {
        Self.lock.lock()
        defer { Self.lock.unlock() }
        return try read().events
    }

    public func append(_ event: LearningEvidence) throws {
        guard !event.id.isEmpty else { throw EvidenceStoreError.invalidIdentifier }
        Self.lock.lock()
        defer { Self.lock.unlock() }
        var envelope = try read()
        if let existing = envelope.events.first(where: { $0.id == event.id }) {
            guard existing == event else { throw EvidenceStoreError.conflictingIdentifier }
            return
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
        guard let envelope = try? JSONDecoder().decode(Envelope.self, from: data),
              envelope.events.allSatisfy({ !$0.id.isEmpty }),
              Set(envelope.events.map(\.id)).count == envelope.events.count else {
            throw EvidenceStoreError.unreadableData
        }
        return envelope
    }
}
