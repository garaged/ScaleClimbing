import Foundation
import Testing
@testable import MusicTheoryCore

@Test func aScoredRoundCapturesOnlyItsFirstCommittedAttempt() throws {
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "test-subject")
    let origin = EvidenceOrigin(activityID: "note-hunter", modeID: "find",
                                sessionID: "session-1", roundID: "round-1", attempt: 1)
    var capture = try #require(ScoredRoundCapture(key: key, origin: origin, eventID: "event-1", kind: .practice))
    let now = Date(timeIntervalSince1970: 1_000)
    let firstResult = capture.record(outcome: .failure, assisted: true, at: now)
    let first = try #require(firstResult)
    #expect(first.key == key)
    #expect(first.origin == origin)
    #expect(first.outcome == .failure)
    #expect(first.assisted)
    let retryResult = capture.record(outcome: .success, assisted: false, at: now)
    #expect(retryResult == nil)
}

@Test func aRoundCaptureRequiresValidScoredContext() {
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .guitar, subjectID: "test-subject")
    let valid = EvidenceOrigin(activityID: "guitar", modeID: "find",
                               sessionID: "session", roundID: "round", attempt: 1)
    let retry = EvidenceOrigin(activityID: "guitar", modeID: "find",
                               sessionID: "session", roundID: "round", attempt: 2)
    #expect(ScoredRoundCapture(key: key, origin: valid, eventID: "", kind: .practice) == nil)
    #expect(ScoredRoundCapture(key: key, origin: retry, eventID: "event", kind: .practice) == nil)
    #expect(ScoredRoundCapture(key: key, origin: valid, eventID: "event", kind: .exploration) == nil)
}

@Test func unscoredOutcomeCannotConsumeAScoredRound() throws {
    let key = EvidenceKey(concept: .notes, task: .identification, instrument: .piano, subjectID: "pitch-class:0")
    let origin = EvidenceOrigin(activityID: "notes", modeID: "find", sessionID: "session", roundID: "round", attempt: 1)
    var capture = try #require(ScoredRoundCapture(key: key, origin: origin, eventID: "one", kind: .practice))
    let invalid = capture.record(outcome: .unscored, assisted: false, at: Date())
    #expect(invalid == nil)
    let valid = capture.record(outcome: .success, assisted: false, at: Date())
    #expect(valid?.outcome == .success)
}
