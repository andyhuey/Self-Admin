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

    private func names() throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted()
    }

    func testWritesReportAndCSVAsUTF8WithoutBOM() throws {
        let path = try ResultsStore.writeReport("Hello Ü\n", csv: "a,b\n", toFolder: folder, baseName: "S1.x")
        XCTAssertEqual((path as NSString).lastPathComponent, "S1.x.TXT")
        XCTAssertEqual(try names(), ["S1.x.TXT", "S1.x.csv"])

        let report = try Data(contentsOf: URL(fileURLWithPath: path))
        XCTAssertFalse(report.starts(with: [0xEF, 0xBB, 0xBF]), "unexpected BOM")
        XCTAssertEqual(String(data: report, encoding: .utf8), "Hello Ü\n")
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("S1.x.csv"), encoding: .utf8), "a,b\n")
    }

    func testNeverOverwritesAndNumbersTheFilesAsAPair() throws {
        let reportNames = try (1...3).map { i in
            (try ResultsStore.writeReport("report \(i)", csv: "csv \(i)", toFolder: folder, baseName: "S1.x") as NSString).lastPathComponent
        }
        XCTAssertEqual(reportNames, ["S1.x.TXT", "S1.x.1.TXT", "S1.x.2.TXT"])
        XCTAssertEqual(try names(), ["S1.x.1.TXT", "S1.x.1.csv", "S1.x.2.TXT", "S1.x.2.csv", "S1.x.TXT", "S1.x.csv"])

        // the first files still hold the first session
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("S1.x.TXT"), encoding: .utf8), "report 1")
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("S1.x.csv"), encoding: .utf8), "csv 1")
    }

    func testSkipsANumberWhenEitherFileIsTaken() throws {
        // .TXT taken for 0; only the .csv taken for 1
        for name in ["S1.x.TXT", "S1.x.1.csv"] {
            try "old".write(to: folder.appendingPathComponent(name), atomically: true, encoding: .utf8)
        }
        let path = try ResultsStore.writeReport("new", csv: "new", toFolder: folder, baseName: "S1.x")
        XCTAssertEqual((path as NSString).lastPathComponent, "S1.x.2.TXT")
        // no half-written pair left behind at 1
        XCTAssertEqual(try names(), ["S1.x.1.csv", "S1.x.2.TXT", "S1.x.2.csv", "S1.x.TXT"])
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("S1.x.1.csv"), encoding: .utf8), "old")
    }

    func testUnwritableFolderGivesAnError() throws {
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: folder.path)
        XCTAssertThrowsError(try ResultsStore.writeReport("x", csv: "x", toFolder: folder, baseName: "S1.x")) { error in
            let nsError = error as NSError
            XCTAssertEqual(nsError.domain, NSCocoaErrorDomain)
            XCTAssertNotEqual(nsError.code, NSFileWriteFileExistsError)
        }
    }

    func testWriteToPathReplacesFilesAndPutsCSVAlongside() throws {
        let path = folder.appendingPathComponent("chosen.TXT").path
        try ResultsStore.writeReport("one", csv: "c1", toPath: path)
        try ResultsStore.writeReport("two", csv: "c2", toPath: path)
        XCTAssertEqual(try String(contentsOfFile: path, encoding: .utf8), "two")
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("chosen.csv"), encoding: .utf8), "c2")
    }

    // MARK: - The results folder

    func testDefaultFolderIsInDocuments() {
        let url = ResultsStore.defaultFolderURL()
        XCTAssertEqual(url.lastPathComponent, "SelfAdmin Results")
        XCTAssertEqual(url.deletingLastPathComponent().lastPathComponent, "Documents")
    }

    func testChosenFolderIsRememberedAndCanBeForgotten() {
        let suite = "SelfAdmin2Tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        XCTAssertEqual(ResultsStore.folderURL(in: defaults).path, ResultsStore.defaultFolderURL().path)
        ResultsStore.saveFolderURL(folder, to: defaults)
        XCTAssertEqual(ResultsStore.folderURL(in: defaults).path, folder.path)
        ResultsStore.saveFolderURL(nil, to: defaults)
        XCTAssertEqual(ResultsStore.folderURL(in: defaults).path, ResultsStore.defaultFolderURL().path)
    }

    func testPrepareAcceptsAnExistingFolder() throws {
        XCTAssertNoThrow(try ResultsStore.prepareFolder(folder))
    }

    func testPrepareCreatesAMissingFolder() throws {
        let missing = folder.appendingPathComponent("new/nested", isDirectory: true)
        try ResultsStore.prepareFolder(missing)
        var isDir: ObjCBool = false
        XCTAssertTrue(FileManager.default.fileExists(atPath: missing.path, isDirectory: &isDir))
        XCTAssertTrue(isDir.boolValue)
    }

    /// A folder on a drive that isn't connected can't be created.
    func testPrepareFailsForADisconnectedDrive() {
        let offline = URL(fileURLWithPath: "/Volumes/SelfAdmin2Tests-\(UUID().uuidString)/Results", isDirectory: true)
        XCTAssertThrowsError(try ResultsStore.prepareFolder(offline))
        XCTAssertFalse(FileManager.default.fileExists(atPath: offline.deletingLastPathComponent().path))
    }
}
