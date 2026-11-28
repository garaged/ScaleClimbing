# M24 — Relational mastery and adaptive learning

Base: main merge 8a60dd6e1abf4d47ee43afb087e9bd8d8bbef3b1 (release 0.4.0 (2)). The owner reports the build submitted; App Store review outcome is unknown. No Apple account action or version change is included in M24.

## Intent

Give learners honest, actionable guidance based on what they actually did, while keeping their existing local progress and allowing them to choose any activity. Separate exploring, self-reported review, observed practice, delayed recall, and provisional demonstrated mastery. A recommendation explains its specific evidence and limitation. Do not present heuristic thresholds as validated learning science or as a percentage.

## Baseline and gaps

- M13's `MasteryRecord` is a level and next-review date advanced by the learner pressing Mark reviewed; it is not measured exercise performance. Its due-first planner already offers deterministic scheduling, but the button can advance repeatedly without observed success.
- Progress is a Codable `LearningProgress` value in UserDefaults, with records and accessibility preferences. The current store returns empty progress on decode failure and saves silently; adding required fields without custom decoding could erase visible progress on next save. Migration must preserve the original payload, fail safely, and be repeatable.
- Practice routes have their own scoring/session state. Guitar foundations, triads and network bridge exercises expose outcomes within sessions; they do not currently publish durable, qualified learning events. M21/M22 cannot honestly be treated as covered merely by M20's single guitarFoundations skill.
- MusicTheoryCore already owns musical relations, guitar positions, chord, scale, CAGED and atlas models; presentation owns routes and local interaction, and the progress module owns its UserDefaults adapter. M23 Atlas and the free instruments are exploratory; opening or playing them cannot constitute demonstrated mastery.
- Harmony Path already introduces diatonic functions and cadences; M26 should reuse it alongside M18 relations, M21 voicings and M23 common-tone exploration. M25 remains an independent offline feasibility project and must not gate M24 or M26.

## Scope and decisions

1. Keep the portable core and existing scoring/audio/touch behavior. Add a small typed evidence model keyed by concept, task and instrument context; use explicit stable identifiers and a bounded catalog, not an invented generic graph framework.
2. Track provenance: legacy self-report, exploration, scored attempt and deliberate delayed review are distinct. Include result, assistance, occurrence time, activity and applicable instrument; do not retain audio or answers beyond what recommendation reasoning needs. Deduplicate events at the session/round boundary and do not infer performance from route visits.
3. Theoretical evidence may inform a suggestion on another instrument, explicitly labelled as related prior practice; it MUST NOT elevate the target instrument proficiency. Instrument-independent listening/recognition is identified by the actual task rather than automatically attributed to piano. Exploration is context only.
4. Define deterministic, named, configurable evidence rules with no claim of scientific validation. Exclude assisted successes from unassisted mastery. Require multiple independent successful attempts and at least one successful delayed review on a later day before a provisional mastery label; failures and stale evidence should trigger practice or review, not silently increase confidence. Deterministic handling of time zones, same-round retries, future timestamps and out-of-order events needs explicit tests and specification before integration.
5. Retain legacy schedule, levels and preferences intact; display legacy status accurately as self-reported, never translate it into observed events, skill transfer or mastery. New evidence should coexist in an additive, versioned representation with tested legacy decoding, atomic writes and recovery behavior; unknown newer schemas or malformed data must not be overwritten by an empty default.
6. Deliver in reviewable slices: specifications and baseline fixtures; pure evidence/recommendation engine with controlled clocks and tests; safe persistence and migration; integrate a representative vertical slice in piano and guitar and Atlas resource; expand to remaining M18–M23 scored activities using their actual modes; accessible and localized explanations; full regression and manual acceptance. No PR merge before owner acceptance.

## Acceptance criteria

- Legacy progress fixture retains every record, review date and accessibility setting after repeated load/save and restart; no invented evidence. A corrupt or unsupported future payload is preserved and cannot be overwritten silently. Record storage errors without exposing sensitive data.
- A scored attempt creates exactly one correctly attributed event for a completed evaluable action, with the actual assistance and outcome. Opening routes, previewing notes, Atlas exploration, cancellation, and duplicate callbacks do not create successful practice or mastery.
- Piano-only practice cannot make guitar proficiency practiced, retained or mastered. Related theoretical practice can be explained as a reason to try a guitar activity, and vice versa. Listening is not automatically classified as instrument performance.
- Repeated independent unassisted successes alone cannot establish retention; a successful eligible review on a later day is required. An incorrect attempt cannot advance mastery. Assisted, exploratory and self-reported activity cannot alone establish mastery.
- Recommendations have stable ordering and an understandable reason linked to evidence (new, due, difficulty or related theory); avoid permanently locking activities. Explain prerequisites as suggestions; provide meaningful correction and a route to practice. Atlas links explain its exploratory purpose.
- Tests exercise representative M20 modes, M21 chord construction/inversion and M22 bridge scoring as well as piano, shared theory, local migration, clock edge cases, accessibility and es-MX. Test activity event boundaries rather than only a synthetic scoring model. Protect M23 audio, gestures, free-instrument cleanup and existing score behavior with existing suites and physical acceptance.
- On-device progress stays offline; no microphone, network, accounts, analytics, new runtime dependencies or audio retention. iPhone/iPad, portrait/landscape, light/dark, VoiceOver, Dynamic Type, standard/novice and English/es-MX remain supported.
- CI and local validation results must cite the exact tested commit. A real-device acceptance checklist must remain open until the owner reports results.

## Testing and review

Before implementation, add executable tests for legacy serialized data and evidence attribution, then record observed red/green results where the environment supports them. Cover deterministic ordering, retries, assisted versus unassisted attempts, later-day retention, incorrect answers, malformed and newer storage, migration idempotence and restart. Exercise both app integration and local storage, with simulator UI navigation and VoiceOver/localization checks. Run `make check`, relevant simulator and release builds in CI; do not equate simulator or package tests to physical audio/touch acceptance.

Review for missing evidence producers, overclaims, invalid persistence, simultaneous view models overwriting each other, accessibility and M23 regressions before asking for owner acceptance. Run physical regression on real iPhone and iPad including quick notes, held notes, glissando and navigation in both orientations.

## M25 / M26 and release sequencing

M25 discovery should benchmark autocorrelation, YIN, McLeod and spectral approaches against deterministic signals and measured real guitar recordings without enabling production microphone access. Define range, cents error, octave errors, attack and repeated-note latency, noise/silence false positives and device CPU/memory/energy budgets before drawing conclusions. Monophonic pitch cannot identify a string or fret. Any capture integration requires a separate explicit privacy, lifecycle, audio-session and Apple permission decision.

M26 starts with a small progression-to-common-tone/chord-tone vertical slice on virtual instruments; expand into voice leading and guided improvisation only after the basic educational loop works. Neither microphone recognition nor M25 approval is a prerequisite. Release 0.5.0 provisionally when a coherent stable M24 slice has passed acceptance; M25 experiments and later M26 work can ship separately. Release preparation, metadata, privacy review, physical checks and Apple submission remain a separate owner-controlled milestone.
