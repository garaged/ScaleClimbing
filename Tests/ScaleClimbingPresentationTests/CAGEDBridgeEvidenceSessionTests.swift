import Foundation
import MusicTheoryCore
@testable import ScaleClimbingPresentation
import Testing

@Test func bridgeEvidenceCapturesOnlyTheFirstAnswerAndPreservesCorrection() throws {
    let shapes = CAGEDShape.catalog(root: .c)
    let pair = try #require(zip(shapes, shapes.dropFirst()).first {
        !CAGEDNetwork.bridge(from: $0.0, to: $0.1, overlay: .majorScale).isEmpty
    })
    var practice = try #require(CAGEDBridgeEvidenceSession(from: pair.0, to: pair.1, overlay: .majorScale))
    let guitar = InstrumentMapping.standardGuitar
    let answers = practice.session.answers
    let wrong = try #require(guitar.positions.first { !answers.contains($0) })
    let right = try #require(answers.first)
    let invalid = practice.submit(.fret(string: 0, fret: 0), assisted: false)
    #expect(invalid.evidence == nil)
    let first = practice.submit(wrong, assisted: true)
    let event = try #require(first.evidence)
    #expect(first.result == false)
    #expect(event.outcome == .failure)
    #expect(event.assisted)
    #expect(event.key.concept == .scales)
    #expect(event.key.instrument == .guitar)
    let corrected = practice.submit(right, assisted: false)
    #expect(corrected.result == true)
    #expect(corrected.evidence == nil)
    #expect(practice.session.attempts == 2)
}

@Test func bridgeEvidenceDistinguishesOverlayAndForm() throws {
    let shapes = CAGEDShape.catalog(root: .c)
    let pair = try #require(zip(shapes, shapes.dropFirst()).first {
        !CAGEDNetwork.bridge(from: $0.0, to: $0.1, overlay: .majorScale).isEmpty &&
        !CAGEDNetwork.bridge(from: $0.0, to: $0.1, overlay: .arpeggio).isEmpty
    })
    var scale = try #require(CAGEDBridgeEvidenceSession(from: pair.0, to: pair.1, overlay: .majorScale))
    var arpeggio = try #require(CAGEDBridgeEvidenceSession(from: pair.0, to: pair.1, overlay: .arpeggio))
    let scaleAnswer = try #require(scale.session.answers.first)
    let arpeggioAnswer = try #require(arpeggio.session.answers.first)
    let scaleResult = scale.submit(scaleAnswer, assisted: false)
    let arpeggioResult = arpeggio.submit(arpeggioAnswer, assisted: false)
    let scaleEvent = try #require(scaleResult.evidence)
    let arpeggioEvent = try #require(arpeggioResult.evidence)
    #expect(scaleEvent.key.concept == .scales)
    #expect(arpeggioEvent.key.concept == .chords)
    #expect(scaleEvent.key.subjectID != arpeggioEvent.key.subjectID)
}
