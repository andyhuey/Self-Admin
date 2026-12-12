//
//  ReportWriterTests.swift
//  SelfAdmin2Tests
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

import XCTest

final class ReportWriterTests: XCTestCase {

    private let start = Date(timeIntervalSince1970: 1_765_550_000)

    /// Four trials: three completed, the last cut off by the timeout.
    private func finishedModel() -> SelfAdminModel {
        let model = makeModel(pr: [2, 4, 6, 8])
        let results: [(SAOption, Int, Int, Float)] = [
            (.drug, 1, 2, 1.5),
            (.drug, 3, 4, 2.25),
            (.money, 2, 2, 0.333),
            (.money, -1, -1, -1),
        ]
        for (trial, (option, latency, clicks, rate)) in zip(model.trials, results) {
            trial.option = option
            trial.latency = latency
            trial.clickCount = clicks
            trial.rateOfResponse = NSNumber(value: rate)
        }
        model.sessionStartTime = start
        model.sessionEndTime = start.addingTimeInterval(60)
        return model
    }

    /// The session times use the user's locale and time zone, as in 2011.
    private func formatted(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yyyy hh:mm:ss a"
        return formatter.string(from: date)
    }

    func testFullReport() {
        let expected = """
            Data Summary for subject ID S1
            Session start: \(formatted(start))
            Session end:   \(formatted(start.addingTimeInterval(60)))
            Click counter: count only

            Trial #   Choice    PR Value   Rate      Latency
            -------   ------    --------   ----      -------
                1       1         2        1.50         1
                2       1         4        2.25         3
                3       2         2        0.33         2

            Average rate of response: 1.36
            Average latency to choose: 2
            [1] DRUG break point: 4
            [2] MONEY break point: 2

            """
        XCTAssertEqual(ReportWriter.report(for: finishedModel()), expected)
    }

    func testClickCounterSettingIsRecorded() {
        let model = finishedModel()
        model.clickCounter = .none
        XCTAssertTrue(ReportWriter.report(for: model).contains("\nClick counter: none\n"))
        model.clickCounter = .countAndTarget
        XCTAssertTrue(ReportWriter.report(for: model).contains("\nClick counter: count and target\n"))
    }

    func testNoCompletedTrialsMeansNoAveragesAndZeroBreakPoints() {
        let model = makeModel(pr: [5])
        model.sessionStartTime = start
        model.sessionEndTime = start
        let report = ReportWriter.report(for: model)
        XCTAssertFalse(report.contains("Average"))
        XCTAssertTrue(report.contains("[1] DRUG break point: 0\n"))
        XCTAssertTrue(report.contains("[2] MONEY break point: 0\n"))
    }

    /// Finding 7, kept as-is for now: the average latency drops the remainder.
    func testAverageLatencyUsesWholeNumberDivision() {
        let model = finishedModel()
        model.trials[2].latency = 3                     // 1 + 3 + 3 = 7, / 3 = 2.33
        XCTAssertTrue(ReportWriter.report(for: model).contains("Average latency to choose: 2\n"))
    }

    func testSubjectIDIsShownAsTyped() {
        let model = finishedModel()
        model.subjectID = "a/b:c"
        XCTAssertTrue(ReportWriter.report(for: model).hasPrefix("Data Summary for subject ID a/b:c\n"))
    }
}
