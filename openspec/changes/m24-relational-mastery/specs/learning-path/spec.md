# M24 — Relational learning evidence

## ADDED Requirements

### Requirement: Evidence preserves the nature and context of learning

The system SHALL distinguish exploration, self-reported review and observed practice; each observed practice event SHALL identify its concept, specific subject, task, instrument context, assistance, outcome and occurrence time. A broad or missing subject SHALL NOT establish proficiency over an entire concept. Event producers SHALL only record completed evaluable actions, once per action. An independently counted first attempt SHALL carry a nonempty activity, mode, session and round identifier; missing provenance, retries and conflicting records for the same round SHALL NOT count as independent evidence.

#### Scenario: Atlas exploration
- **GIVEN** a learner explores an interval in Music Atlas
- **WHEN** the learner opens or plays its instrument mappings
- **THEN** the system SHALL NOT record a scored success, retention or demonstrated mastery.

#### Scenario: repeated callback
- **GIVEN** an exercise action already recorded with an event identifier
- **WHEN** the same completion callback is received again
- **THEN** it SHALL NOT count as another independent success.

### Requirement: Instrument proficiency requires instrument-specific evidence

The system SHALL maintain instrument-specific performance separately from theory evidence. Cross-instrument evidence MAY inform an explicitly explained recommendation but SHALL NOT count as successful target-instrument practice, retention or mastery.

#### Scenario: transfer from piano
- **GIVEN** successful piano chord practice and no guitar performance evidence
- **WHEN** guitar proficiency is evaluated
- **THEN** it SHALL remain unproven
- **AND** a recommendation MAY explain that related piano practice makes guitar a useful next activity.

### Requirement: Retention requires a delayed successful review

The system SHALL distinguish observed practice from retention and provisional demonstrated mastery. Any mastery rule SHALL require independent unassisted successes and successful review on a later UTC day at least 24 hours after both qualifying practice events, and SHALL expose its reason and limits. Failure, exploration and self-report alone SHALL NOT confer mastery.

#### Scenario: successes on one day
- **GIVEN** repeated independent unassisted successes within one day
- **WHEN** mastery is evaluated
- **THEN** the system SHALL NOT describe retention or mastery as demonstrated.

#### Scenario: assisted or failed answer
- **GIVEN** an assisted success or failed answer
- **WHEN** progress is evaluated
- **THEN** that event SHALL NOT count as an unassisted success.

### Requirement: Preserve historical progress

The system SHALL preserve existing review records, dates and accessibility settings through deterministic, repeatable migration. Historical self-reported review SHALL remain identified as such; migration SHALL NOT invent observed performance. Unreadable or unsupported future data SHALL NOT be silently overwritten.

#### Scenario: legacy progress survives
- **GIVEN** a valid M13 progress payload with review records and preferences
- **WHEN** it is loaded and saved repeatedly
- **THEN** its original records and preferences SHALL remain available
- **AND** no measured mastery evidence SHALL be inferred.

#### Scenario: unsupported payload
- **GIVEN** a payload with a newer unsupported schema or malformed bytes
- **WHEN** the application loads and attempts to save progress
- **THEN** it SHALL preserve those bytes and report an actionable storage failure.

### Requirement: Recommendations are transparent and optional

Recommendations SHALL provide a specific evidence-based reason and route to a suitable activity. Prerequisites SHALL guide rather than lock access. Atlas MAY be recommended as an exploratory resource, clearly identified as unscored. Existing activity scoring and manual review shall remain available; self-report SHALL NOT be misrepresented as measured mastery.

#### Scenario: due review
- **GIVEN** a review is due and its evidence is available
- **WHEN** the plan is constructed
- **THEN** the learner SHALL see why it is suggested and be able to open the activity.

### Requirement: Accessibility, privacy and instrument regressions

The feature SHALL operate offline with local data, English and es-MX, VoiceOver and Dynamic Type on supported devices. It SHALL NOT require microphone permission or modify accepted M23 audio and touch behavior.

#### Scenario: recommendation explanation
- **GIVEN** VoiceOver or large text is enabled
- **WHEN** a learner navigates a recommendation
- **THEN** its activity and reason SHALL remain accessible without relying solely on color.

#### Scenario: older review suggests another review
- **GIVEN** an eligible successful delayed review was recorded thirty days ago
- **WHEN** evidence is assessed
- **THEN** the system SHALL mark review due rather than implying retention has been freshly demonstrated.

#### Scenario: related instrument practice
- **GIVEN** unassisted, independently recorded practice on one instrument for a specific subject and task
- **AND** no qualifying practice on another instrument for that same subject and task
- **WHEN** the other instrument is suggested
- **THEN** its reason MAY identify the related prior practice
- **AND** its own proficiency SHALL remain unproven.

#### Scenario: due review ranks first
- **GIVEN** a due review and an otherwise eligible new activity
- **WHEN** the recommendations are ordered
- **THEN** the due review SHALL appear first and ties SHALL have a stable order.

#### Scenario: assisted success and exploration
- **GIVEN** an exploratory event or a successful assisted practice event for a specific subject
- **WHEN** evidence is assessed
- **THEN** the system SHALL distinguish exploration from assisted practice
- **AND** SHALL NOT treat either alone as unassisted practice, retention, or cross-instrument proficiency.

#### Scenario: first delayed review becomes eligible
- **GIVEN** two independent unassisted successes for the same subject, task and instrument
- **WHEN** at least 24 hours have elapsed since the second success
- **THEN** a scored review MAY be recommended
- **AND** retention SHALL remain undemonstrated until a qualifying review succeeds.

#### Scenario: ineligible review cannot be recorded
- **GIVEN** fewer than two qualifying successes, a review less than 24 hours later, missing review provenance, or a future-dated attempt
- **WHEN** a scored review is saved
- **THEN** the evidence store SHALL reject it without changing existing progress.

#### Scenario: eligible piano note review
- **GIVEN** a piano note qualifies for its first delayed review or a subsequent review is due
- **WHEN** the learner opens the scored review from Learning Path and answers
- **THEN** the existing Note Hunter sounds and scoring SHALL be available
- **AND** only the first committed answer SHALL be eligible for review evidence
- **AND** the store SHALL recheck eligibility at the time of recording.

#### Scenario: eligible guitar note review
- **GIVEN** a guitar note qualifies for a scored review
- **WHEN** the learner opens it from Learning Path
- **THEN** Fretboard Foundations SHALL present that note using its existing guitar audio and scoring
- **AND** only the first committed answer SHALL be eligible for review evidence
- **AND** the store SHALL recheck eligibility at the time of recording.

#### Scenario: bridge attempt and exploration
- **GIVEN** a learner is exploring a CAGED shape outside a bridge challenge
- **WHEN** they select a fret
- **THEN** no scored practice evidence SHALL be recorded.
- **WHEN** they submit the first position in an active bridge challenge
- **THEN** the scored outcome SHALL be recorded for that guitar bridge and overlay
- **AND** answer-revealing assistance SHALL be identified.

#### Scenario: guitar triad check with visible labels
- **GIVEN** Guitar Triads displays note names
- **WHEN** the learner checks a complete selection
- **THEN** only the first evaluated check for that round SHALL produce evidence
- **AND** it SHALL be recorded as assisted practice for the specific construction, inversion or transformation task.

#### Scenario: explore a related note
- **GIVEN** a related-note recommendation
- **WHEN** the learner opens Music Atlas from that recommendation
- **THEN** the interface SHALL describe exploration as unscored
- **AND** opening or playing in Atlas SHALL NOT create successful practice or mastery evidence.

#### Scenario: correction after an incorrect attempt
- **GIVEN** the most recent qualifying scored note attempt for an instrument was incorrect
- **WHEN** Learning Path is generated
- **THEN** it SHALL offer practice of that note on that same instrument with a reason
- **AND** it SHALL NOT claim retention or mastery from the failed attempt.

#### Scenario: explain note evidence
- **GIVEN** recorded note evidence for an instrument
- **WHEN** the learner expands the note evidence section
- **THEN** the interface SHALL distinguish assisted practice, an incorrect attempt, independent practice, retention and a due review
- **AND** SHALL identify the specific note and instrument without a mastery percentage.

#### Scenario: Atlas note exposure is unscored
- **GIVEN** a learner selects a note in Music Atlas
- **WHEN** the selection is committed
- **THEN** a subject-scoped, instrument-independent exploration event MAY be retained locally
- **AND** it SHALL appear as exploration rather than a scored success or instrument proficiency.

### Requirement: provisional mastery is narrow and explainable

A provisional mastery indicator SHALL apply only to the exact recorded subject, task and instrument. It SHALL require at least two independent unassisted practice successes, two independent unassisted successful reviews at least seven days apart, and a recent successful review; later failure or stale evidence SHALL remove the indication. These thresholds are product heuristics and SHALL NOT be described as scientifically validated.

#### Scenario: another instrument remains unproven
- **GIVEN** a piano note satisfies the provisional criteria and there is no guitar evidence
- **WHEN** the same note is evaluated for guitar
- **THEN** guitar proficiency SHALL remain unproven.
