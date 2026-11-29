# M24 activity and evidence audit

This is a design inventory, not a claim that event capture is implemented. A successful answer establishes only the explicitly tested task in that context; it does not establish unrestricted knowledge of an entire concept or instrument.

| Surface | Existing observable boundary | Candidate attribution and limitations |
|---|---|---|
| Note Hunter | `NoteHunterViewModel.submit` evaluates every key activation; next prompt advances independently | Piano note identification. Capture at most the first committed answer to each prompt for independent evidence; record novice note-name assistance. Preview is audio only. Repeated taps and retries must not become independent successes. |
| Fretboard Foundations | `GuitarFoundationSession.submit` returns an optional answer; nil means no scored submission | Guitar note-class/exact-pitch identification, unison/octave/interval navigation, or piano-to-guitar mapping according to mode. Record actual assistance and first committed result per round; piano reference playback does not prove piano performance. |
| Guitar Triads | `GuitarTriadSession.check` returns nil until an evaluable three-position selection exists | Guitar chord construction, inversion or transformation. Name visibility and displayed reference/source positions constrain any claim of unaided recall. Selection, previews, reference replay and clearing are not scored completions. |
| Scale Network | `CAGEDBridgeSession.submit` evaluates a position only during a bridge | Guitar scale/shape bridge navigation; novice mode reveals answers and must be marked assisted. Ordinary shape and overlay exploration is unscored. First submission per bridge is the independent observation; retries provide corrective practice. |
| Music Atlas | Root, structure, instrument mapping and audio exploration | Exploration resource only. A committed note selection records unscored, instrument-independent exposure; a visit or playback never creates practice success, delayed review or mastery. |
| Free Keyboard / Free Fretboard | Native touch and audio callbacks | Free play only. Touches and audio callbacks do not prove completion of an evaluable practice task. |

## Integration constraints

`LearningEvidence` now includes activity, mode, session, round, attempt and subject identifiers. These are preliminary: before connecting a producer, define a stable bounded subject vocabulary and map each mode and the actual assistance shown, including accessibility labels. A correctly identified C does not prove identification of every note. Set a fresh random session ID per session, not a user identity; never use note audio or finger coordinates as identifiers. An explicit, eligible review context must be propagated from the recommendation into a scored activity; opening a route or pressing the legacy self-report button alone is not a scored review.

A correct answer after a failed attempt can be shown as a successful correction, but it must not count as a new independent first-attempt success. Repeating a single prompted round cannot manufacture retention. Atlas exploration must not advance evidence state. Failure and assistance rules must be tested across mode switches and navigations, not only in the pure model.

The UserDefaults sidecar protects the old record bytes and rejects unreadable evidence, but it does not yet provide user-visible errors, cross-process transactions or confirmed durable-write acknowledgements. The legacy save guard rejects unknown top-level, settings and record fields and Learning Path presents a blocking recovery message, but this is not yet a complete migration or recovery strategy. Note Hunter, Fretboard Foundations, Guitar Triads and Scale Network bridge challenges now write scoped first-attempt evidence and report a save failure. Guitar Triads always shows note names and records assisted practice. Learning Path offers eligible scored piano and guitar note reviews, rechecking eligibility on write; reviews for other activity families and broader evidence classifications remain outstanding. Other producer integrations remain blocked on the same attribution and recovery requirements.

M20–M22 activities must each be connected and tested with their real scoring semantics. M18 is the shared relational domain, M19 is unscored free play, and M23 is exploration. Existing piano and listening activities also need a separate mode-by-mode audit so that hearing a synthesized piano is not automatically recorded as piano playing.

## Accessibility caveat

Piano key accessibility labels expose note names to VoiceOver even when visual names are hidden in Standard mode. Event producers must account for information actually available to the learner, including accessibility output, without preventing use of assistive technology. The Note Hunter, Fretboard Foundations and Scale Network bridge producers conservatively mark VoiceOver and Switch Control answers assisted, even when the Standard setting hides visual labels; physical accessibility acceptance is still required.
