//
//  TestSupport.swift
//  SelfAdmin2Tests
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

import Foundation

/// A clock the test moves by hand.
final class FakeClock {
    var now: Date

    init(_ start: Date = Date(timeIntervalSince1970: 1_765_550_000)) {
        now = start
    }

    func advance(_ seconds: TimeInterval) {
        now = now.addingTimeInterval(seconds)
    }

    /// The engine keeps this, and with it the clock (no cycle: the clock
    /// doesn't refer back to the engine).
    var block: () -> Date {
        { self.now }
    }
}

/// Records what the engine tells its delegate.
final class EngineRecorder: NSObject, SessionEngineDelegate {
    private(set) var states: [SASessionState] = []
    private(set) var countedClicks = 0

    func sessionEngineDidChangeState(_ engine: SessionEngine) {
        states.append(engine.state)
    }

    func sessionEngineDidCountClick(_ engine: SessionEngine) {
        countedClicks += 1
    }

    func count(of state: SASessionState) -> Int {
        states.filter { $0 == state }.count
    }
}

/// A model as the setup screen leaves it: labels, ID, length, trials and PR values.
func makeModel(pr: [Int], minutes: Int = 30, subjectID: String = "S1") -> SelfAdminModel {
    let model = SelfAdminModel()
    model.label1 = "DRUG"
    model.label2 = "MONEY"
    model.subjectID = subjectID
    model.sessionLength = minutes
    model.numberOfTrials = pr.count
    model.initTrialList()
    model.prValues = pr.map { NSNumber(value: $0) }
    return model
}

/// A started engine on a fake clock, with a recorder attached.
func makeEngine(pr: [Int], minutes: Int = 30) -> (SessionEngine, SelfAdminModel, FakeClock, EngineRecorder) {
    let model = makeModel(pr: pr, minutes: minutes)
    let clock = FakeClock()
    let engine = SessionEngine(model: model, clock: clock.block)
    let recorder = EngineRecorder()
    engine.delegate = recorder
    return (engine, model, clock, recorder)
}

extension SessionEngine {
    /// Clicks `n` times, `interval` seconds apart.
    func click(times n: Int, every interval: TimeInterval = 0.5, clock: FakeClock) {
        for _ in 0..<n {
            clock.advance(interval)
            click()
        }
    }
}

/// A new, empty folder for one test, removed afterwards by the caller.
func makeTemporaryFolder() throws -> URL {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("SelfAdmin2Tests-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

extension SelfAdminModel {
    /// `trialList` with its element type (Swift sees an untyped NSMutableArray).
    var trials: [TrialData] {
        trialList.map { $0 as! TrialData }
    }
}
