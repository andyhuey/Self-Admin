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
        let results: [(SAOption, TimeInterval, Int, Float)] = [
            (.drug, 1.2, 2, 1.5),
            (.drug, 3.25, 4, 2.25),
            (.money, 2.0, 2, 0.333),
            (.money, 4.0, -1, -1),
        ]
        for (trial, (option, latency, clicks, rate)) in zip(model.trials, results) {
            trial.option = option
            trial.latency = latency
            trial.clickCount = clicks
            trial.rateOfResponse = NSNumber(value: rate)
        }
        model.sessionStartTime = start
        model.sessionEndTime = start.addingTimeInterval(60)
        model.endReason = .timedOut
        return model
    }

    /// The session times use the user's locale and time zone, as in 2011.
    private func formatted(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yyyy hh:mm:ss a"
        return formatter.string(from: date)
    }

    // MARK: - Text report

    func testFullReport() {
        let expected = """
            Data Summary for subject ID S1
            Session start: \(formatted(start))
            Session end:   \(formatted(start.addingTimeInterval(60)))
            Ended by:      time ran out
            Click counter: count only

            Trial #   Choice   PR Value      Rate   Latency
            -------   ------   --------   -------   -------
                  1   DRUG            2      1.50      1.20
                  2   DRUG            4      2.25      3.25
                  3   MONEY           2      0.33      2.00

            Average rate of response: 1.36
            Average latency to choose: 2.15
            [1] DRUG break point: 4
            [2] MONEY break point: 2

            """
        XCTAssertEqual(ReportWriter.report(for: finishedModel()), expected)
    }

    func testEndReasonIsRecorded() {
        let model = finishedModel()
        model.endReason = .completed
        XCTAssertTrue(ReportWriter.report(for: model).contains("\nEnded by:      all trials completed\n"))
        model.endReason = .stopped
        XCTAssertTrue(ReportWriter.report(for: model).contains("\nEnded by:      stopped early (the app was quit)\n"))
        model.endReason = .none
        XCTAssertFalse(ReportWriter.report(for: model).contains("Ended by"))
    }

    func testClickCounterSettingIsRecorded() {
        let model = finishedModel()
        model.clickCounter = .none
        XCTAssertTrue(ReportWriter.report(for: model).contains("\nClick counter: none\n"))
        model.clickCounter = .countAndTarget
        XCTAssertTrue(ReportWriter.report(for: model).contains("\nClick counter: count and target\n"))
    }

    func testChoiceColumnWidensForLongLabels() {
        let model = finishedModel()
        model.label1 = "Something long"
        let report = ReportWriter.report(for: model)
        XCTAssertTrue(report.contains("Trial #   Choice           PR Value"))
        XCTAssertTrue(report.contains("-------   --------------   --------"))
        XCTAssertTrue(report.contains("      1   Something long          2      1.50      1.20\n"))
        XCTAssertTrue(report.contains("      3   MONEY                   2      0.33      2.00\n"))
    }

    func testEmptyLabelShowsOptionNumber() {
        let model = finishedModel()
        model.label1 = ""
        XCTAssertTrue(ReportWriter.report(for: model).contains("      1   1               2"))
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

    /// Finding 7: the average latency keeps its fraction.
    func testAverageLatencyIsNotWholeNumberDivision() {
        let model = finishedModel()
        model.trials[0].latency = 1
        model.trials[1].latency = 3
        model.trials[2].latency = 3                     // 7 / 3 = 2.33
        XCTAssertTrue(ReportWriter.report(for: model).contains("Average latency to choose: 2.33\n"))
    }

    func testSubjectIDIsShownAsTyped() {
        let model = finishedModel()
        model.subjectID = "a/b:c"
        XCTAssertTrue(ReportWriter.report(for: model).hasPrefix("Data Summary for subject ID a/b:c\n"))
    }

    // MARK: - CSV

    private func isoStart() -> String {
        let iso = ISO8601DateFormatter()
        iso.timeZone = .current
        return iso.string(from: start)
    }

    func testCSV() {
        let s = isoStart()
        let expected = """
            subject_id,session_start,trial,option,label,pr_value,rate,latency_s,click_counter
            S1,\(s),1,1,DRUG,2,1.50,1.20,count only
            S1,\(s),2,1,DRUG,4,2.25,3.25,count only
            S1,\(s),3,2,MONEY,2,0.33,2.00,count only

            """
        XCTAssertEqual(ReportWriter.csv(for: finishedModel()), expected)
    }

    func testCSVQuotesFieldsWithCommasAndQuotes() {
        let model = finishedModel()
        model.subjectID = "S,1"
        model.label1 = "Big \"prize\""
        let line = ReportWriter.csv(for: model).components(separatedBy: "\n")[1]
        XCTAssertEqual(line, "\"S,1\",\(isoStart()),1,1,\"Big \"\"prize\"\"\",2,1.50,1.20,count only")
    }

    func testCSVWithNoCompletedTrialsHasOnlyTheHeader() {
        let model = makeModel(pr: [5])
        model.sessionStartTime = start
        XCTAssertEqual(ReportWriter.csv(for: model),
                       "subject_id,session_start,trial,option,label,pr_value,rate,latency_s,click_counter\n")
    }

    func testDisplayLabel() {
        let model = makeModel(pr: [1])
        XCTAssertEqual(model.displayLabel(for: .drug), "DRUG")
        model.label2 = ""
        XCTAssertEqual(model.displayLabel(for: .money), "2")
    }
}
