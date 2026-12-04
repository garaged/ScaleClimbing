import Foundation
import MusicTheoryCore

/// Adapts existing triad scoring without counting selection or playback as evidence.
public struct GuitarTriadEvidenceSession {
    public private(set) var session: GuitarTriadSession
    private let sessionID = UUID().uuidString
    private var capture: ScoredRoundCapture?

    public init(mode: GuitarTriadMode = .construction) {
        session = GuitarTriadSession(mode: mode)
    }

    public mutating func toggle(_ position: InstrumentPosition) { session.toggle(position) }
    public mutating func clear() { session.clear() }

    public mutating func check(assisted: Bool, on date: Date = Date())
        -> (result: Bool?, evidence: LearningEvidence?) {
        guard let result = session.check() else { return (nil, nil) }
        if capture == nil {
            let round = session.round
            let subject = Self.subjectID(for: round)
            let key = EvidenceKey(concept: .chords, task: .construction, instrument: .guitar, subjectID: subject)
            let origin = EvidenceOrigin(activityID: "guitar-triads", modeID: session.mode.rawValue,
                                        sessionID: sessionID, roundID: UUID().uuidString, attempt: 1)
            capture = ScoredRoundCapture(key: key, origin: origin, eventID: UUID().uuidString, kind: .practice)
        }
        let evidence = capture?.record(outcome: result ? .success : .failure, assisted: assisted, at: date)
        return (result, evidence)
    }

    public mutating func next() { session.next(); capture = nil }
    public mutating func select(_ mode: GuitarTriadMode) {
        guard mode != session.mode else { return }
        session.select(mode)
        capture = nil
    }

    private static func subjectID(for round: GuitarTriadRound) -> String {
        let chord = round.chord
        let base = "guitar-triad:v1:\(round.mode.rawValue):\(chord.root.rawValue):\(chord.definition.id):\(round.reference.firstString)"
        switch round.mode {
        case .construction: return base
        case .inversion: return base + ":inversion:\(round.reference.inversion.rawValue)"
        case .transformation:
            let positions = (round.source?.positions ?? []).map { position -> String in
                switch position {
                case .fret(let string, let fret): return "\(string)-\(fret)"
                case .pianoKey(let midi): return "piano-\(midi)"
                }
            }.joined(separator: ",")
            return base + ":source:" + positions
        }
    }
}
