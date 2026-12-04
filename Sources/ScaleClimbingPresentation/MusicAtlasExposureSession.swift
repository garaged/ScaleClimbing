import Foundation
import MusicTheoryCore

/// Records an explicitly selected Atlas note once per screen session, as unscored exploration.
public struct MusicAtlasExposureSession {
    private let sessionID = UUID().uuidString
    private var recorded: Set<PitchClass> = []

    public init() {}

    public mutating func allowRetry(for note: PitchClass) { recorded.remove(note) }

    public mutating func select(_ note: PitchClass, on date: Date = Date()) -> LearningEvidence? {
        guard recorded.insert(note).inserted else { return nil }
        let key = EvidenceKey(concept: .notes, task: .exploration, instrument: .theory,
                              subjectID: "pitch-class:\(note.rawValue)")
        let origin = EvidenceOrigin(activityID: "music-atlas", modeID: "note-focus",
                                    sessionID: sessionID, roundID: UUID().uuidString, attempt: 1)
        return LearningEvidence(id: UUID().uuidString, key: key, kind: .exploration,
                                outcome: .unscored, assisted: false, occurredAt: date, origin: origin)
    }
}
