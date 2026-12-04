# M24 manual acceptance — draft

Do not treat this checklist as completed until the owner records the tested branch, full SHA, device, OS, language, appearance and result. Complete automation and code review before asking for final physical acceptance. Use devices and app data suitable for development testing; preserve existing progress.

## Existing progress and privacy

1. Upgrade a test installation that already has legacy Learning Path reviews and both accessibility preferences. Check that the same records, schedules and preferences remain after launch and relaunch. Manual reviews must be described as self-reported rather than measured mastery.
2. With no network, practice and reopen Learning Path. Confirm the workflow remains usable, no sign-in or microphone permission appears, and progress persists locally.
3. The unreadable/unsupported payload recovery case requires a controlled test fixture in a simulator or dedicated test installation; do not damage real progress. Confirm the data is preserved and the localized recovery message blocks changes. Full recovery and durable-write behavior remain open engineering items.

## Piano and guitar evidence

4. In Standard assistance, practice a natural note correctly as the first answer in Note Hunter. Retry the same prompt and confirm the existing score behaves as before. Open Learning Path and check that a related guitar suggestion states the note and its piano source; it must not say guitar proficiency was demonstrated.
5. In Fretboard Foundations, select a note with a first wrong answer followed by a correct retry; confirm feedback and score remain correct. Exercise all six modes, including piano-to-guitar and an interval. Reopen the same note in a new round/session to practice independently.
6. Repeat with Novice assistance. Visible answer labels must not create an unassisted practice or retention claim. Check the actual accessible label behavior with VoiceOver and Switch Control; the accessibility design decision is still pending.
7. In Guitar Triads, check a complete wrong chord, correct it, and exercise construction, inversion and transformation. Sound, score and correction must remain correct. Because labels are visible, the activity describes its evidence as assisted.
8. In Scale Network, freely explore notes and overlays, then start a bridge challenge. Confirm exploration alone does not create scored progress, while the first bridge answer and correction behave normally. Repeat a bridge in Novice mode.

## Reviews and explanation

9. For an individual natural note on each instrument, produce two independent unassisted first-answer successes. Before 24 hours have elapsed, no scored review for that subject should be offered. After at least 24 real hours, reopen Learning Path and verify the eligible piano and guitar reviews appear with a reason. Do not change the system clock to manufacture acceptance evidence.
10. Open each scored review and check the target note, instrument sound and Back navigation. The first answer is the review attempt; a failed answer must not demonstrate retention. Use a separate eligible subject to verify a successful unassisted answer, then relaunch and confirm the review is no longer immediately due.
11. Repeat with an eligible review while note labels or a supported accessibility aid are active. The app must explain that assisted success does not establish unassisted retention. The full accessible-assessment design is a separate open decision.
12. Follow a related-practice card to Music Atlas. The link must explain exploration is unscored. Select a note, return to Learning Path, and confirm it appears as unscored exploration with no new scored success or mastery implied.

## Regression and presentation

13. On iPhone and iPad, check portrait/landscape, light/dark, Dynamic Type and VoiceOver; repeat core flow in English and es-MX. Verify review, assistance and storage messages are readable and localized.
14. Protect M23: exercise immediate note previews; piano and guitar held-note decay, release and rapid retrigger; independent chords; free-instrument multi-touch and slides in both directions; full-screen Back controls; exit/background cleanup. Compare with the accepted 0.4.0 behavior.
15. Record CPU/battery observations during sustained ordinary use and check for excessive delay while opening Learning Path as history grows. Performance benchmarks and the remaining M24 work must be complete before release approval.

## Open before requesting final acceptance

- Complete outstanding review, mastery, corrective-feedback, activity-coverage, persistence/recovery, accessibility and UI-test work in the M24 task list.
- Pass exact-head CI, conduct gap review and publish the tested SHA. No milestone merge without owner acceptance.
