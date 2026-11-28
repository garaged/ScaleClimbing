import Foundation
import MusicTheoryCore
@testable import ScaleClimbingPresentation
import Testing

@Test func guitarEvidenceUsesTheFirstAttemptAndKeepsExistingScore() throws {
    let guitar = InstrumentMapping.standardGuitar
    for mode in GuitarFoundationMode.allCases {
        var practice = GuitarFoundationEvidenceSession(mode: mode)
        let round = practice.session.round
        let wrong = try #require(guitar.positions.first { !round.criterion.accepts([$0], on: guitar) })
        let answer = try #require(guitar.positions.first { round.criterion.accepts([$0], on: guitar) })
        let invalid = practice.submit(.fret(string: 0, fret: 0), assisted: false)
        #expect(invalid.evidence == nil)
        let first = practice.submit(wrong, assisted: true)
        let event = try #require(first.evidence)
        #expect(first.result == false)
        #expect(event.outcome == .failure)
        #expect(event.assisted)
        #expect(event.key.instrument == .guitar)
        #expect(event.origin?.modeID == mode.rawValue)
        #expect(event.key.subjectID?.isEmpty == false)
        if mode == .transfer { #expect(event.key.task == .transfer) }
        if mode == .noteClass {
            if case .pitchClass(let pitchClass) = round.criterion {
                #expect(event.key.subjectID == "pitch-class:\(pitchClass.rawValue)")
            } else { Issue.record("Expected pitch class") }
        }
        practice.select(mode)
        let retry = practice.submit(answer, assisted: false)
        #expect(retry.result == true)
        #expect(retry.evidence == nil)
        #expect(practice.session.attempts == 2)
        #expect(practice.session.correct == 1)
        practice.next()
        let nextRound = practice.session.round
        let nextAnswer = try #require(guitar.positions.first { nextRound.criterion.accepts([$0], on: guitar) })
        let next = practice.submit(nextAnswer, assisted: false)
        let nextEvent = try #require(next.evidence)
        #expect(nextEvent.outcome == .success)
        #expect(!nextEvent.assisted)
        #expect(nextEvent.origin?.roundID != event.origin?.roundID)
    }
}
