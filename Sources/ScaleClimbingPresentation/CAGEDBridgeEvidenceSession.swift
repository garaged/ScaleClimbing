import Foundation
import MusicTheoryCore

/// Keeps bridge scoring unchanged while capturing one attributable first attempt.
public struct CAGEDBridgeEvidenceSession {
    public private(set) var session: CAGEDBridgeSession
    private var capture: ScoredRoundCapture

    public init?(from: CAGEDShape, to: CAGEDShape, overlay: CAGEDOverlay) {
        let session = CAGEDBridgeSession(from: from, to: to, overlay: overlay)
        guard !session.answers.isEmpty else { return nil }
        let concept: EvidenceConcept = overlay == .arpeggio ? .chords : .scales
        let subject = "caged-bridge:v1:\(from.root.rawValue):\(from.form.rawValue):\(from.offset):\(to.form.rawValue):\(to.offset):\(overlay.rawValue)"
        let key = EvidenceKey(concept: concept, task: .navigation, instrument: .guitar, subjectID: subject)
        let origin = EvidenceOrigin(activityID: "scale-network", modeID: overlay.rawValue,
                                    sessionID: UUID().uuidString, roundID: UUID().uuidString, attempt: 1)
        guard let capture = ScoredRoundCapture(key: key, origin: origin, eventID: UUID().uuidString, kind: .practice)
        else { return nil }
        self.session = session
        self.capture = capture
    }

    public mutating func submit(_ position: InstrumentPosition, assisted: Bool, on date: Date = Date())
        -> (result: Bool?, evidence: LearningEvidence?) {
        guard let result = session.submit(position) else { return (nil, nil) }
        let event = capture.record(outcome: result ? .success : .failure, assisted: assisted, at: date)
        return (result, event)
    }

}
