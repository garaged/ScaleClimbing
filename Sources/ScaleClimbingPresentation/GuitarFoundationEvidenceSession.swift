import Foundation
import MusicTheoryCore

/// Adapts an existing scored session to independent, scoped first-attempt evidence.
public struct GuitarFoundationEvidenceSession {
    public private(set) var session: GuitarFoundationSession
    private let sessionID = UUID().uuidString
    private var capture: ScoredRoundCapture?
    public let isReview: Bool

    public init(mode: GuitarFoundationMode = .noteClass, reviewTarget: PitchClass? = nil) {
        isReview = reviewTarget != nil
        var selected = GuitarFoundationSession(mode: reviewTarget == nil ? mode : .noteClass)
        if let target = reviewTarget {
            for _ in 0..<selected.roundCount {
                if case .pitchClass(let current) = selected.round.criterion, current == target { break }
                selected.next()
            }
        }
        session = selected
    }

    public mutating func submit(_ position: InstrumentPosition, assisted: Bool, on date: Date = Date())
        -> (result: Bool?, evidence: LearningEvidence?) {
        guard let result = session.submit(position) else { return (nil, nil) }
        if capture == nil, let key = Self.key(for: session.round) {
            let origin = EvidenceOrigin(activityID: "fretboard-foundations", modeID: session.mode.rawValue,
                                        sessionID: sessionID, roundID: UUID().uuidString, attempt: 1)
            capture = ScoredRoundCapture(key: key, origin: origin, eventID: UUID().uuidString,
                                         kind: isReview ? .review : .practice)
        }
        let evidence = capture?.record(outcome: result ? .success : .failure, assisted: assisted, at: date)
        return (result, evidence)
    }

    public mutating func next() {
        guard !isReview else { return }
        session.next()
        capture = nil
    }

    public mutating func select(_ mode: GuitarFoundationMode) {
        guard !isReview, mode != session.mode else { return }
        session.select(mode)
        capture = nil
    }

    private static func key(for round: GuitarFoundationRound) -> EvidenceKey? {
        let subject: String
        switch round.criterion {
        case .pitchClass(let pitchClass):
            subject = "pitch-class:\(pitchClass.rawValue)"
        case .absolutePitch(let pitch):
            subject = "midi:\(pitch.midiNumber)"
        case .distinctUnison(let anchor):
            subject = "unison:\(positionID(anchor.position))"
        case .directedInterval(let anchor, let semitones):
            subject = "interval:\(positionID(anchor.position)):\(semitones)"
        default:
            return nil
        }
        let concept: EvidenceConcept
        let task: EvidenceTask
        switch round.mode {
        case .noteClass, .exactPitch:
            concept = .notes
            task = .identification
        case .transfer:
            concept = .notes
            task = .transfer
        case .unison, .octave, .interval:
            concept = .intervals
            task = .navigation
        }
        return EvidenceKey(concept: concept, task: task, instrument: .guitar, subjectID: subject)
    }

    private static func positionID(_ position: InstrumentPosition) -> String {
        switch position {
        case .pianoKey(let midi): return "piano:\(midi)"
        case .fret(let string, let fret): return "guitar:\(string):\(fret)"
        }
    }
}
