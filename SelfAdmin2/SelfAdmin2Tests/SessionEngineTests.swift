//
//  SessionEngineTests.swift
//  SelfAdmin2Tests
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

import XCTest

final class SessionEngineTests: XCTestCase {

    // MARK: - After Finished, nothing happens (review finding 1)

    func testInputAfterFinishedIsIgnored() {
        let (engine, model, clock, recorder) = makeEngine(pr: [1])
        engine.start()
        engine.choose(.drug)
        engine.click(times: 1, clock: clock)
        XCTAssertEqual(engine.state, .finished)
        XCTAssertFalse(engine.didTimeOut)
        XCTAssertEqual(engine.endReason, .completed)
        XCTAssertEqual(model.endReason, .completed)

        let statesBefore = recorder.states
        let clicksBefore = recorder.countedClicks
        let endTime = model.sessionEndTime

        engine.click(times: 5, clock: clock)
        engine.choose(.money)
        engine.start()
        engine.stop()
        clock.advance(10_000)
        engine.tick()

        XCTAssertEqual(engine.state, .finished)
        XCTAssertEqual(recorder.states, statesBefore)
        XCTAssertEqual(recorder.countedClicks, clicksBefore)
        XCTAssertEqual(model.sessionEndTime, endTime)
        XCTAssertFalse(engine.didTimeOut)
        XCTAssertEqual(engine.endReason, .completed)
    }

    func testTimeoutWhileClickingEndsSessionAndIgnoresLaterClicks() {
        let (engine, model, clock, recorder) = makeEngine(pr: [5, 10, 20], minutes: 1)
        engine.start()
        engine.choose(.money)
        engine.click(times: 2, clock: clock)

        clock.advance(58)          // 59 s in
        engine.tick()
        XCTAssertEqual(engine.state, .responding)

        clock.advance(1)           // 60 s in: deadline
        engine.tick()
        XCTAssertEqual(engine.state, .finished)
        XCTAssertTrue(engine.didTimeOut)
        XCTAssertEqual(model.endReason, .timedOut)
        XCTAssertEqual(engine.timeRemaining, 0)

        let clicks = recorder.countedClicks
        engine.click(times: 10, clock: clock)
        XCTAssertEqual(recorder.countedClicks, clicks)
        XCTAssertEqual(recorder.count(of: .finished), 1)

        // the cut-off trial isn't a result
        XCTAssertFalse(model.trials[0].isCompleted)
        XCTAssertEqual(model.choicesEarned(for: .money), 0)
        XCTAssertEqual(model.breakPoint(for: .money), 0)
    }

    func testTimeoutWhileChoosingEndsSessionAndIgnoresChoices() {
        let (engine, model, clock, recorder) = makeEngine(pr: [1, 2], minutes: 1)
        engine.start()
        engine.choose(.drug)
        engine.click(times: 1, clock: clock)
        XCTAssertEqual(engine.state, .choosing)

        clock.advance(61)
        engine.tick()
        XCTAssertEqual(engine.state, .finished)
        XCTAssertTrue(engine.didTimeOut)

        engine.choose(.money)
        XCTAssertEqual(engine.state, .finished)
        XCTAssertEqual(recorder.count(of: .finished), 1)
        XCTAssertEqual(model.choicesEarned(for: .drug), 1)
        XCTAssertFalse(model.trials[1].isCompleted)
    }

    // MARK: - Stopping early (finding 5: quitting mid-session)

    func testStopWhileClickingEndsSessionKeepingCompletedTrials() {
        let (engine, model, clock, recorder) = makeEngine(pr: [2, 4, 6])
        engine.start()
        engine.choose(.drug)
        engine.click(times: 2, clock: clock)       // trial 1 done
        engine.choose(.money)
        engine.click(times: 1, clock: clock)       // trial 2 cut off
        clock.advance(5)

        engine.stop()
        XCTAssertEqual(engine.state, .finished)
        XCTAssertEqual(engine.endReason, .stopped)
        XCTAssertEqual(model.endReason, .stopped)
        XCTAssertFalse(engine.didTimeOut)
        XCTAssertEqual(model.sessionEndTime, clock.now)
        XCTAssertEqual(recorder.count(of: .finished), 1)
        XCTAssertTrue(model.trials[0].isCompleted)
        XCTAssertFalse(model.trials[1].isCompleted)

        engine.click(times: 5, clock: clock)
        XCTAssertEqual(recorder.count(of: .finished), 1)
    }

    func testStopWhileChoosingEndsSession() {
        let (engine, _, _, _) = makeEngine(pr: [2])
        engine.start()
        engine.stop()
        XCTAssertEqual(engine.state, .finished)
        XCTAssertEqual(engine.endReason, .stopped)
    }

    func testStopBeforeStartDoesNothing() {
        let (engine, model, _, recorder) = makeEngine(pr: [2])
        engine.stop()
        XCTAssertEqual(engine.state, .notStarted)
        XCTAssertEqual(engine.endReason, .none)
        XCTAssertEqual(model.endReason, .none)
        XCTAssertTrue(recorder.states.isEmpty)
        XCTAssertFalse(engine.isRunning)
    }

    // MARK: - Starting

    func testNothingHappensBeforeStart() {
        let (engine, _, clock, recorder) = makeEngine(pr: [1, 2])
        engine.choose(.drug)
        engine.click()
        clock.advance(10_000)
        engine.tick()
        XCTAssertEqual(engine.state, .notStarted)
        XCTAssertTrue(recorder.states.isEmpty)
        XCTAssertEqual(recorder.countedClicks, 0)
    }

    func testStartGoesToChoosingOnceAndSetsStartTime() {
        let (engine, model, clock, recorder) = makeEngine(pr: [1, 2], minutes: 30)
        XCTAssertEqual(engine.timeRemaining, 1800)
        engine.start()
        XCTAssertEqual(engine.state, .choosing)
        XCTAssertTrue(engine.isRunning)
        XCTAssertEqual(model.sessionStartTime, clock.now)
        XCTAssertEqual(engine.currentTrialIndex, 0)
        XCTAssertEqual(engine.currentOption, .none)

        engine.start()             // a second start is ignored
        XCTAssertEqual(recorder.states, [.choosing])
    }

    // MARK: - Choosing and clicking

    func testClicksWhileChoosingDoNotCount() {
        let (engine, _, clock, recorder) = makeEngine(pr: [3])
        engine.start()
        engine.click(times: 5, clock: clock)
        XCTAssertEqual(recorder.countedClicks, 0)
        XCTAssertEqual(engine.state, .choosing)
    }

    func testSecondChoiceWhileRespondingIsIgnored() {
        let (engine, _, _, _) = makeEngine(pr: [3, 6])
        engine.start()
        engine.choose(.drug)
        engine.choose(.money)
        XCTAssertEqual(engine.currentOption, .drug)
        XCTAssertEqual(engine.choicesMade(for: .money), 0)
    }

    func testInvalidOptionIsIgnored() {
        let (engine, _, _, _) = makeEngine(pr: [3])
        engine.start()
        engine.choose(.none)
        XCTAssertEqual(engine.state, .choosing)
    }

    func testTrialCompletesAtTargetAndRecordsResults() {
        let (engine, model, clock, recorder) = makeEngine(pr: [4, 8])
        engine.start()
        clock.advance(2.6)
        engine.choose(.drug)
        XCTAssertEqual(engine.state, .responding)
        XCTAssertEqual(engine.targetClicks, 4)
        XCTAssertEqual(engine.clickCount, 0)

        engine.click(times: 3, clock: clock)
        XCTAssertEqual(engine.state, .responding)
        XCTAssertEqual(engine.clickCount, 3)

        engine.click(times: 1, clock: clock)   // 4 clicks in 2 s
        XCTAssertEqual(engine.state, .choosing)
        XCTAssertEqual(engine.currentTrialIndex, 1)
        XCTAssertEqual(recorder.countedClicks, 4)

        let trial = model.trials[0]
        XCTAssertTrue(trial.isCompleted)
        XCTAssertEqual(trial.option, .drug)
        XCTAssertEqual(trial.clickCount, 4)
        XCTAssertEqual(trial.latency, 2.6, accuracy: 0.0001)
        XCTAssertEqual(trial.rateOfResponse.doubleValue, 2.0, accuracy: 0.001)
        XCTAssertEqual(recorder.states, [.choosing, .responding, .choosing])
    }

    /// Finding 7: latency is kept to fractions of a second, not rounded.
    func testLatencyIsNotRounded() {
        let (engine, model, clock, _) = makeEngine(pr: [1, 2, 3])
        engine.start()
        clock.advance(0.4)
        engine.choose(.drug)
        engine.click(times: 1, clock: clock)
        clock.advance(1.537)
        engine.choose(.drug)
        XCTAssertEqual(model.trials[0].latency, 0.4, accuracy: 0.0001)
        XCTAssertEqual(model.trials[1].latency, 1.537, accuracy: 0.0001)
    }

    /// Each option climbs the shared PR list on its own (SPEC 2.3).
    func testEachOptionClimbsThePRListSeparately() {
        let (engine, model, clock, _) = makeEngine(pr: [5, 10, 20, 40])
        engine.start()

        var targets: [Int] = []
        for option in [SAOption.drug, .drug, .money, .drug] {
            engine.choose(option)
            targets.append(engine.targetClicks)
            engine.click(times: engine.targetClicks, clock: clock)
        }

        XCTAssertEqual(targets, [5, 10, 5, 20])
        XCTAssertEqual(engine.state, .finished)
        XCTAssertFalse(engine.didTimeOut)
        XCTAssertEqual(engine.choicesMade(for: .drug), 3)
        XCTAssertEqual(engine.choicesMade(for: .money), 1)
        XCTAssertEqual(model.breakPoint(for: .drug), 20)
        XCTAssertEqual(model.breakPoint(for: .money), 5)
        XCTAssertEqual(model.choicesEarned(for: .drug), 3)
        XCTAssertEqual(model.choicesEarned(for: .money), 1)
        XCTAssertNotNil(model.sessionEndTime)
    }

    func testChoicesMadeIncludesAChoiceStillInProgress() {
        let (engine, model, _, _) = makeEngine(pr: [5, 10])
        engine.start()
        engine.choose(.money)
        XCTAssertEqual(engine.choicesMade(for: .money), 1)
        XCTAssertEqual(model.choicesEarned(for: .money), 0)
    }

    // MARK: - Timer

    func testTimeRemainingCountsDownAndNeverGoesNegative() {
        let (engine, _, clock, _) = makeEngine(pr: [1], minutes: 2)
        engine.start()
        clock.advance(30)
        XCTAssertEqual(engine.timeRemaining, 90, accuracy: 0.001)
        clock.advance(500)
        XCTAssertEqual(engine.timeRemaining, 0)
    }

    func testTickBeforeDeadlineDoesNothing() {
        let (engine, _, clock, recorder) = makeEngine(pr: [1], minutes: 1)
        engine.start()
        for _ in 0..<59 {
            clock.advance(1)
            engine.tick()
        }
        XCTAssertEqual(engine.state, .choosing)
        XCTAssertEqual(recorder.states, [.choosing])
    }

    func testFinishSetsEndTime() {
        let (engine, model, clock, _) = makeEngine(pr: [1], minutes: 1)
        engine.start()
        clock.advance(75)
        engine.tick()
        XCTAssertEqual(model.sessionEndTime, clock.now)
        XCTAssertEqual(model.sessionStartTime, clock.now.addingTimeInterval(-75))
    }
}
