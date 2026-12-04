import XCTest

final class EarTrainingUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testBlindPromptAnswerAndNextRound() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.earTraining")

        let prompt = app.staticTexts["ear.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertTrue(prompt.label.contains("Listen"))
        XCTAssertFalse(prompt.label.contains("Major Triad"))
        XCTAssertTrue(app.buttons["ear.play"].exists)

        app.buttons["ear.play"].tap()
        XCTAssertTrue(prompt.label.contains("Listen"))
        XCTAssertTrue(app.staticTexts["ear.score"].label.contains("0/0"))

        app.buttons["ear.major"].tap()
        XCTAssertTrue(app.staticTexts["ear.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["ear.prompt"].label.contains("C Major Triad"))
        XCTAssertTrue(app.staticTexts["ear.score"].label.contains("1/1"))
        XCTAssertFalse(app.buttons["ear.major"].isEnabled)

        app.buttons["ear.next"].tap()
        XCTAssertTrue(app.staticTexts["ear.round"].label.contains("Round 2"))
        XCTAssertTrue(app.staticTexts["ear.prompt"].label.contains("Listen"))
        XCTAssertFalse(app.staticTexts["ear.prompt"].label.contains("A Minor"))
        app.buttons["ear.minor"].tap()
        XCTAssertTrue(app.staticTexts["ear.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["ear.score"].label.contains("2/2"))
    }
    @MainActor
    func testExistingNoteHunterAndChordForgeRoutesStillOpen() {
        let app = XCUIApplication()
        app.launch()

        openRoute(in: app, identifier: "home.route.noteHunter")
        XCTAssertTrue(app.buttons["Next note"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "octave 4")).firstMatch.exists)

        // Restart to navigate from a fresh home screen rather than relying on OS back-button labels.
        app.terminate()
        app.launch()
        openRoute(in: app, identifier: "home.route.chordForge")
        XCTAssertTrue(app.buttons["Hear chord"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["Check chord"].exists)
        XCTAssertTrue(app.buttons["Replay attempt"].exists)
        XCTAssertTrue(app.buttons["Clear"].exists)
        XCTAssertTrue(app.buttons["Next chord"].exists)
        XCTAssertTrue(app.buttons["Clear"].isHittable)
        XCTAssertTrue(app.buttons["Next chord"].isHittable)
        XCTAssertFalse(app.buttons["Check chord"].isEnabled)
        XCTAssertFalse(app.buttons["Replay attempt"].isEnabled)
    }

    @MainActor
    func testChordForgeAuditoryAttemptCanBeReplayedAndRetried() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.chordForge")
        let keyboardKeys = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "in octave 4"))
        XCTAssertTrue(keyboardKeys.firstMatch.waitForExistence(timeout: 10))
        let c = app.buttons["C in octave 4"]
        XCTAssertTrue(c.exists)
        c.tap()
        XCTAssertTrue(app.buttons["Check chord"].isEnabled)
        app.buttons["Check chord"].tap()
        XCTAssertTrue(app.buttons["Replay attempt"].isEnabled)
        XCTAssertTrue(app.buttons["Replay attempt"].isHittable)
        app.buttons["Replay attempt"].tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Not yet")).firstMatch.exists)
        XCTAssertTrue(app.buttons["Hear chord"].isHittable)
    }
    @MainActor
    func testIntervalTrailBlindPlaybackAndProgression() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.intervalTrail")

        let prompt = app.staticTexts["interval.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertTrue(prompt.label.contains("second note"))
        XCTAssertFalse(prompt.label.contains("C4"))
        XCTAssertTrue(app.staticTexts["interval.score"].label.contains("0/0"))

        app.buttons["interval.play"].tap()
        XCTAssertTrue(app.staticTexts["interval.score"].label.contains("0/0"))
        XCTAssertFalse(app.buttons["interval.next"].isEnabled)

        app.buttons["interval.answer.Up"].tap()
        XCTAssertTrue(app.staticTexts["interval.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["interval.feedback"].label.contains("C4 to D4"))
        XCTAssertFalse(app.buttons["interval.answer.Up"].isEnabled)
        XCTAssertTrue(app.staticTexts["interval.score"].label.contains("1/1"))

        app.buttons["interval.next"].tap()
        XCTAssertTrue(app.staticTexts["interval.round"].label.contains("Round 2"))
        XCTAssertFalse(app.staticTexts["interval.feedback"].label.contains("G4"))
        app.buttons["interval.answer.Down"].tap()
        XCTAssertTrue(app.staticTexts["interval.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["interval.score"].label.contains("2/2"))
    }

    @MainActor
    func testVoicingLabExactPitchesAndRetryNavigation() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.voicingLab")
        let target = app.staticTexts["voicing.target"]
        XCTAssertTrue(target.waitForExistence(timeout: 10))
        XCTAssertTrue(target.label.contains("Root position"))
        XCTAssertTrue(app.staticTexts["voicing.progress"].label.contains("Round 1 of 12"))
        XCTAssertFalse(app.buttons["voicing.check"].isEnabled)
        XCTAssertFalse(app.buttons["voicing.replay"].isEnabled)

        let c4 = app.buttons["C in octave 4"]
        XCTAssertTrue(c4.waitForExistence(timeout: 10))
        c4.tap()
        XCTAssertTrue(app.buttons["voicing.check"].isEnabled)
        app.buttons["voicing.check"].tap()
        XCTAssertTrue(app.buttons["voicing.replay"].isEnabled)
        XCTAssertTrue(app.staticTexts["voicing.feedback"].label.contains("Not quite"))
        app.buttons["voicing.replay"].tap()

        app.buttons["voicing.next"].tap()
        XCTAssertTrue(app.staticTexts["voicing.target"].label.contains("First inversion"))
        XCTAssertFalse(app.buttons["voicing.replay"].isEnabled)
        XCTAssertTrue(app.staticTexts["voicing.progress"].label.contains("Round 2"))
    }

    @MainActor
    func testChordAtlasListeningAnswersAndFamilySwitch() {
        let app = XCUIApplication()
        app.launch()
        openChordAtlas(in: app)
        let prompt = app.staticTexts["atlas.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertTrue(prompt.label.contains("Which quality"))
        XCTAssertFalse(prompt.label.contains("Major Triad"))
        XCTAssertTrue(app.staticTexts["atlas.progress"].label.contains("0/0"))
        app.buttons["atlas.hear"].tap()
        XCTAssertTrue(app.staticTexts["atlas.progress"].label.contains("0/0"))

        app.buttons["atlas.quality.major-triad"].tap()
        XCTAssertTrue(app.staticTexts["atlas.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["atlas.feedback"].label.contains("Semitones"))
        XCTAssertTrue(app.staticTexts["atlas.progress"].label.contains("1/1"))
        XCTAssertFalse(app.buttons["atlas.quality.major-triad"].isEnabled)
        app.buttons["atlas.next"].tap()
        XCTAssertTrue(app.staticTexts["atlas.prompt"].label.contains("Which quality"))
        XCTAssertTrue(app.staticTexts["atlas.progress"].label.contains("1/1"))
    }

    @MainActor
    func testChordAtlasConstructionCanReplayWrongAttempt() {
        let app = XCUIApplication()
        app.launch()
        openChordAtlas(in: app)
        app.segmentedControls["atlas.mode"].buttons["Build"].tap()
        XCTAssertTrue(app.staticTexts["atlas.prompt"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["atlas.prompt"].label.contains("Build C Major Triad"))
        XCTAssertFalse(app.buttons["atlas.check"].isEnabled)
        let c = app.buttons["C in octave 4"]
        XCTAssertTrue(c.waitForExistence(timeout: 10))
        c.tap()
        XCTAssertTrue(app.buttons["atlas.check"].isEnabled)
        app.buttons["atlas.check"].tap()
        XCTAssertTrue(app.buttons["atlas.replay"].isEnabled)
        XCTAssertTrue(app.staticTexts["atlas.feedback"].label.contains("Not yet"))
        app.buttons["atlas.replay"].tap()
        app.buttons["atlas.clear"].tap()
        XCTAssertFalse(app.buttons["atlas.replay"].isEnabled)
    }

    /// SwiftUI List only materializes visible rows. Chord Atlas is the sixth route,
    /// typically below the fold on iPhone 17; scroll before relying on its identity.
    /// Match the combined accessible row label instead of its underlying UIKit type.
    @MainActor
    private func openChordAtlas(in app: XCUIApplication) {
        let route = app.descendants(matching: .any)
            .matching(NSPredicate(
                format: "identifier == %@ OR label BEGINSWITH %@",
                "home.route.chordAtlas", "Chord Atlas, "
            ))
            .firstMatch

        for _ in 0..<6 {
            if route.exists && route.isHittable {
                route.tap()
                XCTAssertTrue(
                    app.staticTexts["atlas.prompt"].waitForExistence(timeout: 10),
                    "Chord Atlas navigation did not open"
                )
                return
            }
            app.swipeUp()
        }
        XCTFail("Could not find a hittable Chord Atlas row after scrolling the home list")
    }


    @MainActor
    func testScaleExplorerExploreListenAndBuildRetry() {
        let app = XCUIApplication()
        app.launch()
        openScaleExplorer(in: app)

        let prompt = app.staticTexts["scale.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertTrue(prompt.label.contains("C Major scale"))
        XCTAssertTrue(app.staticTexts["scale.intervals"].label.contains("0, 2, 4, 5, 7, 9, 11"))
        XCTAssertTrue(app.staticTexts["scale.key-context"].label.contains("C major"))
        app.buttons["scale.hear"].tap()

        app.segmentedControls["scale.mode"].buttons["Listen"].tap()
        XCTAssertTrue(prompt.label.contains("Which C scale"))
        XCTAssertFalse(prompt.label.contains("Major"))
        app.buttons["scale.hear"].tap()
        app.buttons["scale.answer.major"].tap()
        XCTAssertTrue(app.staticTexts["scale.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["scale.progress"].label.contains("1/1"))
        XCTAssertFalse(app.buttons["scale.answer.major"].isEnabled)

        app.segmentedControls["scale.mode"].buttons["Build"].tap()
        XCTAssertFalse(app.buttons["scale.check"].isEnabled)
        let c = app.buttons["C in octave 4"]
        XCTAssertTrue(c.waitForExistence(timeout: 10))
        c.tap()
        XCTAssertTrue(app.buttons["scale.check"].isEnabled)
        app.buttons["scale.check"].tap()
        XCTAssertTrue(app.staticTexts["scale.feedback"].label.contains("Not yet"))
        XCTAssertTrue(app.buttons["scale.replay"].isEnabled)
        app.buttons["scale.replay"].tap()
        app.buttons["scale.clear"].tap()
        XCTAssertFalse(app.buttons["scale.replay"].isEnabled)
    }

    @MainActor
    private func openScaleExplorer(in app: XCUIApplication) {
        let route = app.descendants(matching: .any)
            .matching(NSPredicate(
                format: "identifier == %@ OR label BEGINSWITH %@",
                "home.route.scaleExplorer", "Scale Explorer, "
            ))
            .firstMatch

        for _ in 0..<7 {
            if route.exists && route.isHittable {
                route.tap()
                XCTAssertTrue(
                    app.staticTexts["scale.prompt"].waitForExistence(timeout: 10),
                    "Scale Explorer navigation did not open"
                )
                return
            }
            app.swipeUp()
        }
        XCTFail("Could not find a hittable Scale Explorer row after scrolling the home list")
    }


    @MainActor
    func testHarmonyPathExploreListenAndBuildRetry() {
        let app = XCUIApplication()
        app.launch()
        openHarmonyPath(in: app)
        let prompt = app.staticTexts["harmony.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertTrue(prompt.label.contains("C major harmony"))
        XCTAssertTrue(app.staticTexts["harmony.diatonic"].label.contains("I: C Major Triad"))
        XCTAssertTrue(app.staticTexts["harmony.target"].label.contains("V–I"))
        app.buttons["harmony.hear"].tap()
        app.segmentedControls["harmony.mode"].buttons["Listen"].tap()
        XCTAssertTrue(prompt.label.contains("Which cadence"))
        app.buttons["harmony.answer.authentic"].tap()
        XCTAssertTrue(app.staticTexts["harmony.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["harmony.score"].label.contains("1/1"))
        app.segmentedControls["harmony.mode"].buttons["Build"].tap()
        app.buttons["harmony.roman.I"].tap()
        app.buttons["harmony.roman.V"].tap()
        app.buttons["harmony.check"].tap()
        XCTAssertTrue(app.staticTexts["harmony.feedback"].label.contains("Not yet"))
        XCTAssertTrue(app.buttons["harmony.replay"].isEnabled)
        app.buttons["harmony.clear"].tap()
        app.buttons["harmony.roman.V"].tap()
        app.buttons["harmony.roman.I"].tap()
        app.buttons["harmony.check"].tap()
        XCTAssertTrue(app.staticTexts["harmony.feedback"].label.contains("Correct"))
    }

    @MainActor
    private func openHarmonyPath(in app: XCUIApplication) {
        let route = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@ OR label BEGINSWITH %@", "home.route.harmonyPath", "Harmony Path, ")).firstMatch
        for _ in 0..<8 {
            if route.exists && route.isHittable {
                route.tap()
                XCTAssertTrue(app.staticTexts["harmony.prompt"].waitForExistence(timeout: 10))
                return
            }
            app.swipeUp()
        }
        XCTFail("Could not find a hittable Harmony Path row after scrolling the home list")
    }


    @MainActor
    func testRhythmTrailExploreListenAndTapRetry() {
        let app = XCUIApplication(); app.launch(); openRhythmTrail(in: app)
        XCTAssertTrue(app.staticTexts["rhythm.prompt"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["rhythm.prompt"].label.contains("4/4"))
        let tempoControl = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", "rhythm.tempo"))
            .firstMatch
        XCTAssertTrue(tempoControl.waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["rhythm.tempo.detail"].label.contains("108 BPM"))
        app.segmentedControls["rhythm.mode"].buttons["Listen"].tap()
        XCTAssertTrue(app.staticTexts["rhythm.prompt"].label.contains("Which meter"))
        app.buttons["rhythm.answer.4-4"].tap()
        XCTAssertTrue(app.staticTexts["rhythm.feedback"].label.contains("Correct"))
        app.segmentedControls["rhythm.mode"].buttons["Tap"].tap()
        app.buttons["rhythm.tap"].tap(); app.buttons["rhythm.tap"].tap(); app.buttons["rhythm.tap"].tap()
        app.buttons["rhythm.check"].tap()
        XCTAssertTrue(app.staticTexts["rhythm.feedback"].label.contains("Not yet"))
        app.buttons["rhythm.tap"].tap(); app.buttons["rhythm.check"].tap()
        XCTAssertTrue(app.staticTexts["rhythm.feedback"].label.contains("Correct"))
    }

    @MainActor
    private func openRhythmTrail(in app: XCUIApplication) {
        let route = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@ OR label BEGINSWITH %@", "home.route.rhythmTrail", "Rhythm Trail, ")).firstMatch
        for _ in 0..<9 { if route.exists && route.isHittable { route.tap(); XCTAssertTrue(app.staticTexts["rhythm.prompt"].waitForExistence(timeout: 10)); return }; app.swipeUp() }
        XCTFail("Could not find Rhythm Trail")
    }

    @MainActor
    func testTimbreLabExploreListenAndBuildRetry() {
        let app = XCUIApplication()
        app.launch()
        openTimbreLab(in: app)

        let prompt = app.staticTexts["timbre.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertTrue(prompt.label.contains("A3"))
        XCTAssertTrue(prompt.label.contains("Bright"))
        XCTAssertTrue(app.buttons["timbre.hear"].exists)
        XCTAssertTrue(app.staticTexts["timbre.series"].label.contains("1: 220 Hz"))
        XCTAssertTrue(app.buttons["timbre.octave"].isHittable)
        XCTAssertTrue(app.buttons["timbre.equal-fifth"].isHittable)
        XCTAssertTrue(app.buttons["timbre.just-fifth"].isHittable)
        XCTAssertTrue(app.buttons["timbre.beating"].isHittable)

        app.segmentedControls["timbre.mode"].buttons["Listen"].tap()
        XCTAssertTrue(prompt.label.contains("Which spectrum"))
        XCTAssertFalse(prompt.label.contains("Bright"))
        app.buttons["timbre.answer.bright"].tap()
        XCTAssertTrue(app.staticTexts["timbre.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["timbre.score"].label.contains("1/1"))

        app.segmentedControls["timbre.mode"].buttons["Build"].tap()
        XCTAssertTrue(app.staticTexts["timbre.selected"].label.contains("1"))
        app.buttons["timbre.check"].tap()
        XCTAssertTrue(app.staticTexts["timbre.feedback"].label.contains("Not yet"))
        for harmonic in 2...6 {
            app.buttons["timbre.partial.\(harmonic)"].tap()
        }
        XCTAssertTrue(app.buttons["timbre.hear-attempt"].isEnabled)
        app.buttons["timbre.hear-attempt"].tap()
        app.buttons["timbre.check"].tap()
        XCTAssertTrue(app.staticTexts["timbre.feedback"].label.contains("Correct"))
    }

    @MainActor
    private func openTimbreLab(in app: XCUIApplication) {
        let route = app.descendants(matching: .any).matching(
            NSPredicate(
                format: "identifier == %@ OR label BEGINSWITH %@",
                "home.route.timbreLab",
                "Timbre Lab, "
            )
        ).firstMatch

        for _ in 0..<11 {
            if route.exists && route.isHittable {
                route.tap()
                XCTAssertTrue(
                    app.staticTexts["timbre.prompt"].waitForExistence(timeout: 10)
                )
                return
            }
            app.swipeUp()
        }
        XCTFail("Could not find Timbre Lab")
    }

    @MainActor
    func testNotationTrailExploreReadAndDictateRetry() {
        let app = XCUIApplication()
        app.launch()
        openNotationTrail(in: app)

        let prompt = app.staticTexts["notation.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertTrue(prompt.label.contains("Treble"))
        XCTAssertTrue(prompt.label.contains("F#4"))
        XCTAssertTrue(app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier == %@", "notation.staff")
        ).firstMatch.exists)
        XCTAssertTrue(app.buttons["notation.hear-note"].isHittable)
        XCTAssertTrue(app.staticTexts["notation.chord.C7"].label.contains("dominant"))

        app.segmentedControls["notation.mode"].buttons["Read"].tap()
        XCTAssertTrue(prompt.label.contains("Name this"))
        XCTAssertFalse(prompt.label.contains("F#4"))
        app.buttons["notation.answer.F#"].tap()
        XCTAssertTrue(app.staticTexts["notation.feedback"].label.contains("Correct"))
        XCTAssertTrue(app.staticTexts["notation.score"].label.contains("1/1"))

        app.segmentedControls["notation.mode"].buttons["Dictate"].tap()
        XCTAssertTrue(app.buttons["notation.hear-melody"].isHittable)
        app.buttons["notation.degree.do"].tap()
        app.buttons["notation.degree.mi"].tap()
        app.buttons["notation.check"].tap()
        XCTAssertTrue(app.staticTexts["notation.feedback"].label.contains("Not yet"))
        app.buttons["notation.clear"].tap()
        app.buttons["notation.degree.do"].tap()
        app.buttons["notation.degree.re"].tap()
        app.buttons["notation.degree.mi"].tap()
        app.buttons["notation.check"].tap()
        XCTAssertTrue(app.staticTexts["notation.feedback"].label.contains("Correct"))
    }

    @MainActor
    private func openNotationTrail(in app: XCUIApplication) {
        let route = app.descendants(matching: .any).matching(
            NSPredicate(
                format: "identifier == %@ OR label BEGINSWITH %@",
                "home.route.notationTrail",
                "Notation Trail, "
            )
        ).firstMatch

        for _ in 0..<12 {
            if route.exists && route.isHittable {
                route.tap()
                XCTAssertTrue(
                    app.staticTexts["notation.prompt"].waitForExistence(timeout: 10)
                )
                return
            }
            app.swipeUp()
        }
        XCTFail("Could not find Notation Trail")
    }


    @MainActor
    func testLearningPathShowsLocalPreferencesAndExplicitReview() {
        let app = XCUIApplication()
        app.launch()
        openLearningPath(in: app)

        XCTAssertTrue(app.staticTexts["path.title"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.switches["path.simple"].exists)
        XCTAssertTrue(app.switches["path.large"].exists)

        let review = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "path.review.")
        ).firstMatch
        XCTAssertTrue(review.waitForExistence(timeout: 10))
        review.tap()
        XCTAssertTrue(app.staticTexts["path.title"].exists)
    }

    @MainActor
    private func openLearningPath(in app: XCUIApplication) {
        let route = app.descendants(matching: .any).matching(
            NSPredicate(
                format: "identifier == %@ OR label BEGINSWITH %@",
                "home.route.learningPath",
                "Learning Path, "
            )
        ).firstMatch

        for _ in 0..<14 {
            if route.exists && route.isHittable {
                route.tap()
                return
            }
            app.swipeUp()
        }
        XCTFail("Could not find Learning Path")
    }


    @MainActor
    func testHomeFeaturesLearningPathAndGroupedPractice() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Learn music by doing"].waitForExistence(timeout: 10))
        XCTAssertTrue(
            app.descendants(matching: .any)
                .matching(NSPredicate(format: "identifier == %@", "home.route.learningPath"))
                .firstMatch
                .exists
        )
        XCTAssertTrue(app.staticTexts["Start with the basics"].exists)
    }


    @MainActor
    private func openRoute(in app: XCUIApplication, identifier: String) {
        let route = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", identifier))
            .firstMatch

        for _ in 0..<14 {
            if route.exists && route.isHittable {
                route.tap()
                return
            }
            app.swipeUp()
        }
        XCTFail("Could not find a hittable route for \(identifier)")
    }


    @MainActor
    func testAboutAndSpanishHomeLanguage() {
        let spanish = XCUIApplication()
        spanish.launchArguments += ["-AppleLanguages", "(es-MX)", "-AppleLocale", "es_MX"]
        spanish.launch()
        XCTAssertTrue(spanish.staticTexts["Aprende música practicando"].waitForExistence(timeout: 10))
        XCTAssertTrue(spanish.staticTexts["Empieza con lo básico"].exists)

        spanish.buttons["home.about"].tap()
        XCTAssertTrue(spanish.navigationBars["Acerca de y ayuda"].waitForExistence(timeout: 10))
        XCTAssertTrue(spanish.staticTexts["Privacidad"].exists)
    }

    @MainActor
    func testPracticeAssistanceSelectionPersistsAcrossRelaunch() {
        let app = XCUIApplication()
        app.launch()
        let settings = app.buttons["home.practiceSettings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 10))
        settings.tap()

        let assistance = app.segmentedControls["settings.assistance"]
        XCTAssertTrue(assistance.waitForExistence(timeout: 10))
        assistance.buttons["Novice"].tap()
        XCTAssertTrue(assistance.buttons["Novice"].isSelected)

        app.terminate()
        app.launch()
        app.buttons["home.practiceSettings"].tap()
        let restored = app.segmentedControls["settings.assistance"]
        XCTAssertTrue(restored.waitForExistence(timeout: 10))
        XCTAssertTrue(restored.buttons["Novice"].isSelected)

        // Restore the default for subsequent independent UI tests.
        restored.buttons["Standard"].tap()
    }

    @MainActor
    func testChordBuilderKeyTapsStillToggleSelectionWithoutChangingScoring() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.chordForge")

        let c4 = app.buttons["C in octave 4"]
        XCTAssertTrue(c4.waitForExistence(timeout: 10))
        c4.tap()
        XCTAssertTrue(app.buttons["Check chord"].isEnabled)
        c4.tap()
        XCTAssertFalse(app.buttons["Check chord"].isEnabled)

        app.terminate()
        app.launch()
        openChordAtlas(in: app)
        app.segmentedControls["atlas.mode"].buttons["Build"].tap()
        let atlasC4 = app.buttons["C in octave 4"]
        XCTAssertTrue(atlasC4.waitForExistence(timeout: 10))
        atlasC4.tap()
        XCTAssertTrue(app.buttons["atlas.check"].isEnabled)
        atlasC4.tap()
        XCTAssertFalse(app.buttons["atlas.check"].isEnabled)
    }

    @MainActor
    func testFreeKeyboardOpensFromHomeAndKeepsControlsAcrossRelaunch() {
        let app = XCUIApplication()
        app.launch()
        let route = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", "home.route.freeKeyboard"))
            .firstMatch
        XCTAssertTrue(route.waitForExistence(timeout: 10))
        route.tap()

        XCTAssertTrue(app.staticTexts["playground.range"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.switches["playground.noteNames"].exists)
        XCTAssertTrue(app.buttons["playground.lower"].exists)
        XCTAssertTrue(app.buttons["playground.higher"].exists)
        XCTAssertTrue(app.staticTexts["playground.help"].exists)

        let originalRange = app.staticTexts["playground.range"].label
        let higher = app.buttons["playground.higher"]
        if higher.isEnabled {
            higher.tap()
            XCTAssertNotEqual(app.staticTexts["playground.range"].label, originalRange)
            app.buttons["playground.lower"].tap()
            XCTAssertEqual(app.staticTexts["playground.range"].label, originalRange)
        }

        app.switches["playground.noteNames"].tap()
        let currentState = app.switches["playground.noteNames"].value as? String
        app.terminate()
        app.launch()
        let restoredRoute = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@", "home.route.freeKeyboard"))
            .firstMatch
        XCTAssertTrue(restoredRoute.waitForExistence(timeout: 10))
        restoredRoute.tap()
        XCTAssertEqual(app.switches["playground.noteNames"].value as? String, currentState)
        app.switches["playground.noteNames"].tap() // Restore initial visible labels.
    }

    @MainActor
    func testFreeFretboardOpensAndPagesThroughLastFret() {
        let app = XCUIApplication()
        app.launch()
        let route = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", "home.route.freeFretboard")).firstMatch
        XCTAssertTrue(route.waitForExistence(timeout: 10))
        if !route.isHittable { app.swipeUp() }
        route.tap()
        let range = app.staticTexts["fretboard.range"]
        XCTAssertTrue(range.waitForExistence(timeout: 10))
        XCTAssertTrue(app.switches["fretboard.noteNames"].exists)
        let higher = app.buttons["fretboard.higher"]
        let lower = app.buttons["fretboard.lower"]
        XCTAssertFalse(lower.isEnabled)
        for _ in 0..<25 { if higher.isEnabled { higher.tap() } }
        XCTAssertFalse(higher.isEnabled)
        XCTAssertTrue(range.label.contains("24"))
        XCTAssertTrue(app.buttons["fretboard.position.1.24"].exists)
        app.buttons["fretboard.position.1.24"].tap()
        for _ in 0..<25 { if lower.isEnabled { lower.tap() } }
        XCTAssertFalse(lower.isEnabled)
        XCTAssertTrue(app.buttons["fretboard.position.6.0"].exists)
    }

    @MainActor
    func testFretboardFoundationsScoresAndLocksCorrectAnswer() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.fretboardFoundations")
        let prompt = app.staticTexts["fretPractice.prompt"]
        XCTAssertTrue(prompt.waitForExistence(timeout: 10))
        XCTAssertTrue(prompt.label.contains("C"))
        let wrong = app.buttons["fretPractice.position.1.0"]
        let correct = app.buttons["fretPractice.position.2.1"]
        XCTAssertTrue(wrong.waitForExistence(timeout: 10))
        if !wrong.isHittable { app.swipeUp() }
        wrong.tap()
        XCTAssertTrue(app.staticTexts["fretPractice.score"].label.contains("0/1"))
        if !correct.isHittable { app.swipeUp() }
        correct.tap()
        XCTAssertTrue(app.staticTexts["fretPractice.score"].label.contains("1/2"))
        XCTAssertFalse(correct.isEnabled)
        let next = app.buttons["fretPractice.next"]
        if !next.isHittable { app.swipeUp() }
        next.tap()
        XCTAssertTrue(app.staticTexts["fretPractice.prompt"].label.contains("C#"))
    }

    @MainActor
    func testGuitarTriadsRouteConstructionControls() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.guitarTriads")
        XCTAssertTrue(app.staticTexts["guitarTriad.prompt"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["guitarTriad.prompt"].label.contains("C"))
        XCTAssertFalse(app.buttons["guitarTriad.check"].isEnabled)
        XCTAssertTrue(app.buttons["guitarTriad.position.1.0"].exists || app.buttons["guitarTriad.position.1.3"].exists)
    }

    @MainActor
    func testScaleNetworkShowsAdjacentShapesAndBridge() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.scaleNetwork")
        let shape = app.staticTexts["scaleNetwork.shape"]
        XCTAssertTrue(shape.waitForExistence(timeout: 10))
        XCTAssertTrue(shape.label.contains("C"))
        let next = app.buttons["scaleNetwork.nextShape"]
        let original = shape.label
        next.tap()
        XCTAssertNotEqual(shape.label, original)
        let bridge = app.buttons["scaleNetwork.bridge"]
        for _ in 0..<5 { if !bridge.isHittable { app.swipeUp() } }
        XCTAssertTrue(bridge.isEnabled)
        bridge.tap()
        let prompt = app.staticTexts["scaleNetwork.bridgePrompt"]
        for _ in 0..<5 { if !prompt.isHittable { app.swipeDown() } }
        XCTAssertTrue(prompt.exists)
    }

    @MainActor
    func testMusicAtlasShowsExactMatchesAndPitchClassMode() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.musicAtlas")
        let focus = app.staticTexts["atlas.focus"]
        XCTAssertTrue(focus.waitForExistence(timeout: 10))
        XCTAssertTrue(focus.label.contains("C4"))
        let count = app.staticTexts["atlas.matchCount"]
        XCTAssertTrue(count.label.contains("5"))
        let pitchClass = app.buttons["Pitch class"]
        if !pitchClass.isHittable { app.swipeUp() }
        XCTAssertTrue(pitchClass.exists)
        pitchClass.tap()
        XCTAssertNotEqual(count.label, "Guitar matches: 5")
    }

    @MainActor
    func testMusicAtlasHeldPianoSelectionAndFretSelection() {
        let app = XCUIApplication()
        app.launch()
        openRoute(in: app, identifier: "home.route.musicAtlas")
        let focus = app.staticTexts["atlas.focus"]
        XCTAssertTrue(focus.waitForExistence(timeout: 10))
        let e = app.buttons["E in octave 4"]
        if !e.isHittable { app.swipeUp() }
        XCTAssertTrue(e.waitForExistence(timeout: 10))
        e.press(forDuration: 0.6)
        let changed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in focus.label.contains("E4") }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [changed], timeout: 5), .completed)
        // XCUITest checks selection, not the audible onset. Physical listening
        // remains required for the press-before-release timing.
        let lower = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "atlas.position.")).firstMatch
        for _ in 0..<3 {
            if lower.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(lower.exists)
        XCTAssertTrue(lower.isHittable)
        lower.press(forDuration: 0.6)
        XCTAssertTrue(focus.exists)
    }

    @MainActor
    func testFreeInstrumentSlidesDoNotNavigateBack() {
        let app = XCUIApplication()
        let device = XCUIDevice.shared
        device.orientation = .portrait
        defer { app.terminate(); device.orientation = .portrait }
        app.launch()
        let back = app.buttons["playground.back"]

        for guitar in [false, true] {
            device.orientation = .portrait
            openRoute(in: app, identifier: guitar ? "home.route.freeFretboard" : "home.route.freeKeyboard")
            let range = app.staticTexts[guitar ? "fretboard.range" : "playground.range"]
            XCTAssertTrue(range.waitForExistence(timeout: 10))
            XCTAssertTrue(back.waitForExistence(timeout: 10))

            for orientation: UIDeviceOrientation in [.portrait, .landscapeLeft] {
                device.orientation = orientation
                let rotated = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
                    orientation == .portrait ? app.frame.height > app.frame.width : app.frame.width > app.frame.height
                }, object: nil)
                XCTAssertEqual(XCTWaiter.wait(for: [rotated], timeout: 10), .completed)

                let predicate = guitar
                    ? NSPredicate(format: "identifier BEGINSWITH %@", "fretboard.position.3.")
                    : NSPredicate(format: "identifier BEGINSWITH %@ AND label MATCHES %@", "playground.key.", "[A-G] in octave [2-6]")
                let positions = app.buttons.matching(predicate).allElementsBoundByIndex
                    .filter { $0.isHittable }.sorted { $0.frame.midX < $1.frame.midX }
                guard positions.count >= 3, let first = positions.first, let last = positions.last else {
                    XCTFail("Playable instrument positions unavailable")
                    return
                }
                let middle = positions[positions.count / 2]
                let y: CGFloat = guitar ? 0.5 : 0.85
                let start = first.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y))
                let mid = middle.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y))
                let end = last.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y))
                start.press(forDuration: 0.10, thenDragTo: end)
                XCTAssertTrue(range.isHittable, "Leading-key slide must not navigate")
                mid.press(forDuration: 0.10, thenDragTo: end)
                XCTAssertTrue(range.isHittable, "Interior rightward slide must not navigate")
                end.press(forDuration: 0.10, thenDragTo: start)
                XCTAssertTrue(range.isHittable, "Reverse slide must not navigate")
                let edgeY = (first.frame.minY + first.frame.height * y - app.frame.minY) / app.frame.height
                let edge = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: edgeY))
                edge.press(forDuration: 0.10, thenDragTo: end)
                XCTAssertTrue(range.isHittable, "Screen-edge drag must not dismiss workspace")
            }
            XCTAssertTrue(back.isHittable)
            back.tap()
            let closed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in !back.exists }, object: nil)
            XCTAssertEqual(XCTWaiter.wait(for: [closed], timeout: 10), .completed)
        }
    }

    @MainActor
    func testPlaygroundLandscapeKeepsControlsTogetherAndPlayableCanvas() {
        let device = XCUIDevice.shared
        let app = XCUIApplication()
        device.orientation = .portrait
        defer {
            app.terminate()
            device.orientation = .portrait
        }

        func expectToggleChange(_ toggle: XCUIElement) {
            let previous = toggle.value as? String
            // SwiftUI may expose the full labeled row as the switch element;
            // tapping its center is not necessarily tapping the actual control.
            toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
            let changed = XCTNSPredicateExpectation(
                predicate: NSPredicate { _, _ in (toggle.value as? String) != previous },
                object: nil
            )
            XCTAssertEqual(XCTWaiter.wait(for: [changed], timeout: 5), .completed)
        }

        app.launch()
        openRoute(in: app, identifier: "home.route.freeKeyboard")
        let pianoRange = app.staticTexts["playground.range"]
        XCTAssertTrue(pianoRange.waitForExistence(timeout: 10))
        device.orientation = .landscapeLeft
        let landscape = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in app.frame.width > app.frame.height },
            object: nil
        )
        XCTAssertEqual(XCTWaiter.wait(for: [landscape], timeout: 10), .completed)
        let pianoToggle = app.switches["playground.noteNames"]
        let pianoLower = app.buttons["playground.lower"]
        let pianoHigher = app.buttons["playground.higher"]
        XCTAssertTrue(pianoToggle.waitForExistence(timeout: 10))
        XCTAssertTrue(pianoToggle.isHittable)
        XCTAssertTrue(pianoLower.exists)
        XCTAssertTrue(pianoHigher.exists)
        XCTAssertLessThan(abs(pianoToggle.frame.midY - pianoRange.frame.midY), 25)
        XCTAssertLessThan(abs(pianoToggle.frame.midY - pianoHigher.frame.midY), 25)
        let whiteKey = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label BEGINSWITH %@", "playground.key.", "C in octave")).firstMatch
        XCTAssertTrue(whiteKey.waitForExistence(timeout: 10))
        XCTAssertGreaterThan(whiteKey.frame.height, app.frame.height * 0.40)
        XCTAssertGreaterThanOrEqual(whiteKey.frame.minY, pianoHigher.frame.maxY - 2)
        let naturalKeys = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label MATCHES %@", "playground.key.", "[A-G] in octave [2-6]"))
        XCTAssertGreaterThanOrEqual(naturalKeys.count, 10)
        XCTAssertGreaterThanOrEqual(whiteKey.frame.width, 40)
        XCTAssertLessThanOrEqual(whiteKey.frame.width, 60)
        XCTAssertFalse(app.staticTexts["playground.help"].exists)
        expectToggleChange(pianoToggle)
        expectToggleChange(pianoToggle)

        app.terminate()
        device.orientation = .portrait
        app.launch()
        openRoute(in: app, identifier: "home.route.freeFretboard")
        let fretRange = app.staticTexts["fretboard.range"]
        XCTAssertTrue(fretRange.waitForExistence(timeout: 10))
        device.orientation = .landscapeLeft
        let guitarLandscape = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in app.frame.width > app.frame.height },
            object: nil
        )
        XCTAssertEqual(XCTWaiter.wait(for: [guitarLandscape], timeout: 10), .completed)
        let fretToggle = app.switches["fretboard.noteNames"]
        let fretHigher = app.buttons["fretboard.higher"]
        XCTAssertTrue(fretToggle.waitForExistence(timeout: 10))
        XCTAssertTrue(fretToggle.isHittable)
        XCTAssertLessThan(abs(fretToggle.frame.midY - fretRange.frame.midY), 25)
        XCTAssertLessThan(abs(fretToggle.frame.midY - fretHigher.frame.midY), 25)
        let firstString = app.buttons["fretboard.position.1.0"]
        let lastString = app.buttons["fretboard.position.6.0"]
        XCTAssertTrue(firstString.waitForExistence(timeout: 10))
        XCTAssertTrue(lastString.exists)
        XCTAssertGreaterThan(lastString.frame.maxY - firstString.frame.minY, app.frame.height * 0.35)
        XCTAssertGreaterThanOrEqual(firstString.frame.minY, fretHigher.frame.maxY - 2)
        XCTAssertFalse(app.staticTexts["fretboard.help"].exists)
        expectToggleChange(fretToggle)
        expectToggleChange(fretToggle)
        firstString.tap()
    }

    @MainActor
    func testPositionAssessmentSettingPersists() {
        let app = XCUIApplication()
        app.launch()
        let settings = app.buttons["home.practiceSettings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 10))
        settings.tap()
        let toggle = app.switches["settings.positionAssessment"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        let previous = toggle.value as? String
        toggle.tap()
        let changed = toggle.value as? String
        XCTAssertNotEqual(previous, changed)
        app.terminate()
        app.launch()
        app.buttons["home.practiceSettings"].tap()
        XCTAssertEqual(app.switches["settings.positionAssessment"].value as? String, changed)
        app.switches["settings.positionAssessment"].tap()
    }

    @MainActor
    func testPositionAssessmentUsesCoordinatesInNoteHunter() {
        let app = XCUIApplication()
        app.launchArguments += ["-positionAssessment", "YES", "-learningAssistanceLevel", "standard"]
        app.launch()
        openRoute(in: app, identifier: "home.route.noteHunter")
        let key = app.buttons["White key position 40"]
        XCTAssertTrue(key.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["C in octave 4"].exists)
        key.tap()
        XCTAssertTrue(app.buttons["Next note"].exists)
    }

    @MainActor
    func testPositionAssessmentUsesStringAndFretWithoutPitch() {
        let app = XCUIApplication()
        app.launchArguments += ["-positionAssessment", "YES", "-learningAssistanceLevel", "standard"]
        app.launch()
        openRoute(in: app, identifier: "home.route.fretboardFoundations")
        let position = app.buttons["fretPractice.position.1.0"]
        XCTAssertTrue(position.waitForExistence(timeout: 10))
        XCTAssertEqual(position.label, "String 1, fret 0")
    }

}
