import Foundation
import MusicTheoryCore
@testable import ScaleClimbingPresentation
import Testing

@Test func triadEvidenceKeepsScoringAndRecordsOnlyFirstCheck() throws {
    for mode in GuitarTriadMode.allCases {
        var practice = GuitarTriadEvidenceSession(mode: mode)
        let round = practice.session.round
        let firstString = round.reference.firstString
        let wrongOptions = (0...24).map { fret in
            (firstString...(firstString + 2)).map { InstrumentPosition.fret(string: $0, fret: fret) }
        }
        let wrong = try #require(wrongOptions.first { !round.accepts($0) })
        practice.clear()
        for position in wrong { practice.toggle(position) }
        let first = practice.check(assisted: true)
        let event = try #require(first.evidence)
        #expect(first.result == false)
        #expect(event.outcome == .failure)
        #expect(event.assisted)
        #expect(event.key.concept == .chords)
        #expect(event.key.instrument == .guitar)
        #expect(event.origin?.modeID == mode.rawValue)
        practice.select(mode)
        practice.clear()
        for position in round.reference.positions { practice.toggle(position) }
        let corrected = practice.check(assisted: true)
        #expect(corrected.result == true)
        #expect(corrected.evidence == nil)
        #expect(practice.session.attempts == 2)
        #expect(practice.session.correct == 1)
        practice.next()
        #expect(practice.session.lastResult == nil)
    }
}
