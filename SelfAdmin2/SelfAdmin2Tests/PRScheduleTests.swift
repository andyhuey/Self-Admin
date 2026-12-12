//
//  PRScheduleTests.swift
//  SelfAdmin2Tests
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

import XCTest

final class PRScheduleTests: XCTestCase {

    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        // a throwaway defaults domain, so the app's real preferences are never touched
        suiteName = "SelfAdmin2Tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func ints(_ values: [NSNumber]) -> [Int] {
        values.map(\.intValue)
    }

    // MARK: - Default schedule (SPEC 1.4)

    func testDefaultIsRichardsonRobertsTimesTen() {
        XCTAssertEqual(ints(PRSchedule.defaultValues(forCount: 12)),
                       [10, 20, 40, 60, 90, 120, 150, 200, 250, 320, 400, 500])
    }

    func testDefaultIsValidAndIncreasingForEveryTrialCount() {
        for count in 0...Int(MaxNumOfTrials) {
            let values = ints(PRSchedule.defaultValues(forCount: count))
            XCTAssertEqual(values.count, count)
            XCTAssertTrue(values.allSatisfy { $0 >= 1 && $0 <= Int(MaxPrValue) }, "count \(count)")
            XCTAssertEqual(values, values.sorted(), "count \(count)")
            XCTAssertEqual(Set(values).count, values.count, "count \(count)")
        }
    }

    func testDefaultPastTheLimitClimbsInEqualSteps() {
        let values = ints(PRSchedule.defaultValues(forCount: 100))
        XCTAssertEqual(values[37], 99_860)          // row 38, the last series value under the limit
        XCTAssertEqual(Array(values[38...40]), [99_862, 99_864, 99_866])
        XCTAssertEqual(values[99], 99_984)
    }

    func testDefaultListPassesTheModelChecks() {
        let model = makeModel(pr: ints(PRSchedule.defaultValues(forCount: 100)))
        XCTAssertTrue(model.isPrArrayValid())
        XCTAssertTrue(model.isPrArrayProgressive())
    }

    // MARK: - Last-used list

    func testNothingSavedGivesDefault() {
        XCTAssertNil(PRSchedule.lastUsedValues(in: defaults))
        XCTAssertEqual(PRSchedule.initialValues(forCount: 5, defaults: defaults),
                       PRSchedule.defaultValues(forCount: 5))
    }

    func testSavedListIsUsedWhenTrialCountMatches() {
        PRSchedule.saveLastUsedValues([5, 7, 9], to: defaults)
        XCTAssertEqual(ints(PRSchedule.initialValues(forCount: 3, defaults: defaults)), [5, 7, 9])
    }

    func testDifferentTrialCountGivesDefault() {
        PRSchedule.saveLastUsedValues([5, 7, 9], to: defaults)
        XCTAssertEqual(PRSchedule.initialValues(forCount: 4, defaults: defaults),
                       PRSchedule.defaultValues(forCount: 4))
    }

    func testDamagedSavedListIsIgnored() {
        for bad: Any in [[5, 0, 9], [5, Int(MaxPrValue) + 1], ["5", "7"], "junk", 42] {
            defaults.set(bad, forKey: "LastPrValues")
            XCTAssertNil(PRSchedule.lastUsedValues(in: defaults), "\(bad)")
        }
    }
}
