# Accessible position-based assessment

Owner decision: offer an optional position-based test mode for VoiceOver users. Existing note-name accessibility labels remain available for exploration and ordinary practice.

## Intent and requirements

- The learner explicitly opts in to position-based assessment; do not silently change VoiceOver labels or require disabling assistive technology.
- In eligible note-identification practice and scored reviews, piano keys are announced by a stable, localized physical position and key color, without revealing the requested pitch class. Guitar positions are announced by string and fret without announcing their pitch. Provide an accessible explanation of the position scheme before use.
- Visual note-name assistance, answer-revealing accessibility labels, or other hints still classify an answer as assisted. Position-only accessibility labels do not automatically make an answer assisted; record the actual help available when the first answer is submitted.
- Scope this mode to exercises where position labels are meaningful. Do not change free instruments, Music Atlas, audio callbacks, scoring, or existing navigation.
- The setting is optional and persists locally. English and es-MX labels, VoiceOver navigation, Dynamic Type, iPhone and iPad, and meaningful accessible Back controls remain supported.

## Acceptance and verification

- With the mode off, existing accessible note names remain unchanged.
- With the mode on in a note-identification assessment, VoiceOver labels distinguish every selectable position and do not contain the answer's note name, including selected-state values and hints.
- The first committed answer is attributed according to actual assistance, and retries do not create independent evidence. Turning on Novice labels still records assisted practice.
- Test piano partial ranges and accidentals, guitar strings and frets, practice and scored review, persistence across relaunch, both languages, and mode changes. Verify on physical devices with VoiceOver before owner acceptance.
- Confirm no audio, preview, gesture, scoring, or exploration regressions. The precise piano position vocabulary must remain stable as the visible range changes and should be evaluated by the owner for usability.
