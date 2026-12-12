//
//  ModelTests.swift
//  SelfAdmin2Tests
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

import XCTest

final class ModelTests: XCTestCase {

    // MARK: - PR list validation (setup screen OK)

    func testValidList() {
        XCTAssertTrue(makeModel(pr: [1, 2, 3]).isPrArrayValid())
        XCTAssertTrue(makeModel(pr: [Int(MaxPrValue)]).isPrArrayValid())
    }

    func testListWithEmptyZeroOrTooLargeValueIsInvalid() {
        XCTAssertFalse(makeModel(pr: [1, -1, 3]).isPrArrayValid())     // -1 = empty
        XCTAssertFalse(makeModel(pr: [1, 0, 3]).isPrArrayValid())
        XCTAssertFalse(makeModel(pr: [1, Int(MaxPrValue) + 1]).isPrArrayValid())
    }

    func testNewTrialListIsEmptyAndInvalid() {
        let model = SelfAdminModel()
        model.numberOfTrials = 3
        model.initTrialList()
        XCTAssertEqual(model.prValues, [-1, -1, -1])
        XCTAssertFalse(model.isPrArrayValid())
    }

    func testProgressiveMeansStrictlyIncreasing() {
        XCTAssertTrue(makeModel(pr: [1, 2, 3]).isPrArrayProgressive())
        XCTAssertFalse(makeModel(pr: [1, 2, 2]).isPrArrayProgressive())
        XCTAssertFalse(makeModel(pr: [3, 2, 4]).isPrArrayProgressive())
    }

    func testPrValuesRoundTrip() {
        let model = makeModel(pr: [10, 20, 40])
        XCTAssertEqual(model.prValues, [10, 20, 40])
        XCTAssertEqual(model.trials.map(\.prValue), [10, 20, 40])
    }

    // MARK: - Results from completed trials

    /// Fills in trial results directly, the way the engine would.
    private func modelWithResults() -> SelfAdminModel {
        let model = makeModel(pr: [2, 4, 6, 8])
        let results: [(SAOption, Int)] = [(.drug, 2), (.drug, 4), (.money, 2), (.money, -1)]
        for (trial, (option, clicks)) in zip(model.trials, results) {
            trial.option = option
            trial.clickCount = clicks
        }
        return model
    }

    func testBreakPointIsHighestCompletedClickCount() {
        let model = modelWithResults()
        XCTAssertEqual(model.breakPoint(for: .drug), 4)
        XCTAssertEqual(model.breakPoint(for: .money), 2)   // the cut-off trial doesn't count
    }

    func testChoicesEarnedCountsCompletedTrialsOnly() {
        let model = modelWithResults()
        XCTAssertEqual(model.choicesEarned(for: .drug), 2)
        XCTAssertEqual(model.choicesEarned(for: .money), 1)
    }

    func testNoResultsMeansZero() {
        let model = makeModel(pr: [1, 2])
        XCTAssertEqual(model.breakPoint(for: .drug), 0)
        XCTAssertEqual(model.choicesEarned(for: .money), 0)
    }

    func testTrialCompletedOnlyWithPositiveClickCount() {
        let trial = TrialData(index: 0)!
        XCTAssertFalse(trial.isCompleted)
        trial.clickCount = 0
        XCTAssertFalse(trial.isCompleted)
        trial.clickCount = 1
        XCTAssertTrue(trial.isCompleted)
    }

    func testClickCounterDefaultsToCount() {
        XCTAssertEqual(SelfAdminModel().clickCounter, .count)
    }
}
