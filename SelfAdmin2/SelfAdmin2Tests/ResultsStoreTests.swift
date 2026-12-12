//
//  ResultsStoreTests.swift
//  SelfAdmin2Tests
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

import XCTest

final class ResultsStoreTests: XCTestCase {

    private var folder: URL!

    override func setUpWithError() throws {
        folder = try makeTemporaryFolder()
    }

    override func tearDownWithError() throws {
        // undo the read-only test's permissions before removing
        try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
        try FileManager.default.removeItem(at: folder)
    }

    // MARK: - Subject IDs in file names

    func testSafeSubjectID() {
        let cases: [(String?, String)] = [
            ("XXX", "XXX"),
            ("a/b:c", "a_b_c"),
            ("..hidden", "hidden"),
            ("  spaced out  ", "spaced out"),
            ("tab\tnew\nline", "tab_new_line"),
            ("", "XXX"),
            ("   ", "XXX"),
            ("...", "XXX"),
            (nil, "XXX"),
            ("/:", "__"),
            ("Ünïcödé", "Ünïcödé"),
        ]
        for (input, expected) in cases {
            XCTAssertEqual(ResultsStore.fileNameSafeSubjectID(input), expected, "input: \(String(describing: input))")
        }
    }

    func testLongSubjectIDIsCutWithoutSplittingCharacters() {
        let long = String(repeating: "é", count: 150)
        XCTAssertEqual(ResultsStore.fileNameSafeSubjectID(long), String(repeating: "é", count: 100))

        // 99 letters then an emoji (2 UTF-16 units): cutting at 100 would split it
        let withEmoji = String(repeating: "a", count: 99) + "👍" + "zzz"
        XCTAssertEqual(ResultsStore.fileNameSafeSubjectID(withEmoji), String(repeating: "a", count: 99))
    }

    // MARK: - File names

    private func localDate(_ y: Int, _ mo: Int, _ d: Int, _ h: Int, _ mi: Int) -> Date {
        DateComponents(calendar: Calendar.current, year: y, month: mo, day: d, hour: h, minute: mi).date!
    }

    func testFileNameUsesDateAnd24HourTime() {
        XCTAssertEqual(ResultsStore.baseName(forSubjectID: "S1", startTime: localDate(2026, 12, 12, 14, 30)),
                       "S1.12122026.1430")
        XCTAssertEqual(ResultsStore.baseName(forSubjectID: "S1", startTime: localDate(2026, 3, 5, 9, 7)),
                       "S1.03052026.0907")
        XCTAssertEqual(ResultsStore.fileName(forSubjectID: "a/b", startTime: localDate(2026, 12, 12, 14, 30)),
                       "a_b.12122026.1430.TXT")
    }

    // MARK: - Writing

    func testWritesUTF16WithByteOrderMark() throws {
        let path = try ResultsStore.writeReport("Hello\n", toFolder: folder, baseName: "S1.x")
        XCTAssertEqual((path as NSString).lastPathComponent, "S1.x.TXT")
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        XCTAssertTrue(data.starts(with: [0xFF, 0xFE]) || data.starts(with: [0xFE, 0xFF]), "no BOM")
        XCTAssertEqual(String(data: data, encoding: .utf16), "Hello\n")
    }

    func testNeverOverwritesAndAddsNumbers() throws {
        let names = try (1...3).map { i in
            (try ResultsStore.writeReport("report \(i)", toFolder: folder, baseName: "S1.x") as NSString).lastPathComponent
        }
        XCTAssertEqual(names, ["S1.x.TXT", "S1.x.1.TXT", "S1.x.2.TXT"])

        // the first file still holds the first report
        let first = try String(contentsOf: folder.appendingPathComponent("S1.x.TXT"), encoding: .utf16)
        XCTAssertEqual(first, "report 1")
    }

    func testSkipsNumbersAlreadyTaken() throws {
        for name in ["S1.x.TXT", "S1.x.1.TXT"] {
            try "old".write(to: folder.appendingPathComponent(name), atomically: true, encoding: .utf16)
        }
        let path = try ResultsStore.writeReport("new", toFolder: folder, baseName: "S1.x")
        XCTAssertEqual((path as NSString).lastPathComponent, "S1.x.2.TXT")
    }

    func testUnwritableFolderGivesAnError() throws {
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: folder.path)
        XCTAssertThrowsError(try ResultsStore.writeReport("x", toFolder: folder, baseName: "S1.x")) { error in
            let nsError = error as NSError
            XCTAssertEqual(nsError.domain, NSCocoaErrorDomain)
            XCTAssertNotEqual(nsError.code, NSFileWriteFileExistsError)
        }
    }

    func testWriteToPathReplacesFile() throws {
        let path = folder.appendingPathComponent("chosen.TXT").path
        try ResultsStore.writeReport("one", toPath: path)
        try ResultsStore.writeReport("two", toPath: path)
        XCTAssertEqual(try String(contentsOfFile: path, encoding: .utf16), "two")
    }
}
