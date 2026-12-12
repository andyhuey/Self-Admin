# Plan: Modernize SelfAdmin for current Macs

Status (2026-12-12; plan written 2026-12-07): Phases 1–4 done. Next: Phase 5 (optional Swift port), or the manual test run under Verification.

## Context

SelfAdmin is a 2011 Objective-C/Cocoa app (~1,400 lines) built for PPC + Mac OS X 10.4. It cannot be built with current Xcode as configured (PPC/i386 archs, 10.6 SDK, GCC 4.0), uses manual retain/release, and a code review found data-integrity bugs (see "Review findings" below). Goal: a new version that builds in current Xcode and runs on current macOS, fixes those bugs and has unit tests, then a gradual move to Swift.

Decisions:
- **Leave the old version untouched in `SelfAdmin/`.** The new version lives in a new folder, **`SelfAdmin2/`**.
- Drop old Macs for the new version; require a recent macOS (deployment target macOS 13).
- Staged language path: modernize in Objective-C first, write tests in Swift, then port class by class.
- The results file format may be improved.

Verified: Xcode 27 reads the existing project (`xcodebuild -list` works) and compiles the 2011 `MainMenu.xib` cleanly, so the UI can be reused.

## Phase 1: Create SelfAdmin2 and get it building (no behaviour change) — done
Done 2026-12-12. Differences from the steps below: the xib was converted to the current format (`ibtool --upgrade`), the Trial window no longer releases itself when closed (ARC crash), and the repo's `images/` are bundled into the app, with an `images/` folder next to the app taking priority (pulled forward from Phase 4).
- Create a fresh macOS App project (Objective-C, xib-based, no SwiftUI) in `SelfAdmin2/` with current Xcode, rather than upgrading the 2011 project file. Copy in the `.h`/`.m` sources, `Constants`, and `English.lproj/MainMenu.xib` from `SelfAdmin/`.
- Settings: standard archs (arm64 + x86_64), macOS SDK, deployment target 13.0, ARC on.
- `.gitignore`: add `SelfAdmin2/build/`, `xcuserdata/`, `DerivedData/`.
- Fix ARC conversion issues. ARC removes the `dealloc` over-release bugs in `SelfAdminModel.m` and the leaks in `PrintView.m`/`SelfAdminModel.m`.
- Replace hand-written accessors with `@property` (`SelfAdminModel`, `TrialData`, `TrialController`, `SelfAdminAppDelegate`).
- Replace deprecated APIs: `NSRunAlertPanel` → `NSAlert` (`SetupController`); drop `isThisLeopard`/`Gestalt`; `NSCenterTextAlignment` → `NSTextAlignmentCenter`; `NSFitPagination` → `NSPrintingPaginationModeFit`; fix `%d`/`NSInteger` format warnings.
- Rename `getImageFilePathForTrial::` → `imagePathForOption:index:`; options 1/2 → an `NS_ENUM`.
- Goal: zero warnings, app launches and runs one session the same way the old one did.

## Phase 2: Architecture: extract a UI-free session engine — done
Done 2026-12-12, as described below. `SessionEngine`, `ReportWriter` (report text, unchanged byte for byte) and `ResultsStore` (folder, file names, never-overwrite writes) are new; `SelfAdminModel` lost the report and file code and computes break points and choices earned from completed trials (`TrialData.isCompleted`); the model classes import Foundation only. The engine's start/end times go into the model. When the session finishes, the trial window also hides the choice buttons (the UI half of #1). Checked with a throwaway harness (fake clock: normal run, timeout while choosing, timeout while clicking, input after `Finished`) and an old-vs-new report comparison; not yet run by hand.
- New `SessionEngine` class owning the trial progression now spread across `TrialController` (`startSession`, `endTrialChoice:`, `handleMouseClick`, `endCurrentTrial`, `sessionTimerMethod`, `endOfSession`). Explicit states: `notStarted → choosing → responding → finished`; every input (choose, click, tick) is ignored once `finished`. Injectable clock so tests don't need real time. Reports state changes via a delegate.
- The `finished` state fixes review finding 1 (timeout doesn't stop the session) as part of the design. Make "input after `finished` is ignored" the first test in Phase 3.
- Expose whether a session is running, so the app can guard ⌘W/⌘Q during a session (Phase 4, finding 13).
- `TrialController` becomes a thin view controller: forwards button/click/timer events to the engine and shows its state.
- Move report generation out of `SelfAdminModel writeResultsToFile` into a `ReportWriter` that returns the text; file I/O kept separate.
- Keep `SetupController`, the xib and the two-window flow.

## Quality-of-life changes (before Phase 3) — done 2026-12-12
- Setup screen fills in the Ratio Values: the last-used list (saved in user defaults when OK accepts it) if the number of trials matches, otherwise the default schedule, Richardson & Roberts × 10 (`PRSchedule`; see `SPEC.md` 1.4).
- The Ratio Value column is wide enough for its header.
- Optional click counter on the trial screen, below Time Remaining: None / Count ("Clicks: 3", default) / Count and target ("Clicks: 3 of 30"). Set on the setup screen, remembered (user defaults `LastClickCounter`), and recorded in the report header (`Click counter: …`). See `SPEC.md` 2.5 for why it's a setting.

## Phase 3: Unit tests (XCTest, in Swift) — done
Done 2026-12-12: 46 tests in `SelfAdmin2/SelfAdmin2Tests/`, all passing. The target is a logic-test bundle: the Foundation-only classes (`Constants`, `TrialData`, `SelfAdminModel`, `SessionEngine`, `ReportWriter`, `ResultsStore`, `PRSchedule`) are compiled into it directly and seen through `SelfAdmin2Tests-Bridging-Header.h`, so running the tests never launches the app. It targets macOS 14 because XCTest requires it; the app stays at 13. Tests use a fake clock, temporary folders and a throwaway user-defaults suite, so they never touch `~/Documents` or the app's preferences (`PRSchedule` gained `…defaults:` variants for this). Checked that the tests catch bug #1: removing the engine's "ignore input once finished" guards makes 6 tests fail.
- Add a `SelfAdmin2Tests` target with a bridging header to the ObjC classes.
- Cover: progressive-ratio list validation; per-option PR indexing (each option climbs the same list independently); click counting and trial completion; timeout while choosing and while clicking ends the session and ignores later input; break-point calculation; report contents; file naming and collision handling; the default PR schedule (valid and increasing for 1–100 trials) and last-used list handling.
- Run: `xcodebuild test -project SelfAdmin2/SelfAdmin2.xcodeproj -scheme SelfAdmin2 -destination 'platform=macOS'` (prefix with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` unless `xcode-select` points at Xcode).

## Phase 4: Fix the review findings (test-first, on top of the engine)
Done (2026-12-12; covered by the Phase 3 tests):
- **#1.** Session stops at timeout: the engine ignores all input once `Finished` (Phase 2), and the trial window hides the choice buttons.
- **#2 and #3.** Results files: saved to `~/Documents/SelfAdmin Results/` (created if needed) as `ID.MMddyyyy.HHmm.TXT`, adding `.1`, `.2`… instead of overwriting; the subject ID is cleaned up for the file name; a write error shows an alert with Save As… / Don't Save.
- **#4.** Printing: dropped. The app opens the results file in the default app for text files instead; `PrintView` was removed.
- **#6.** Final images: use choices earned (completed trials per option), not click count.
- **#8.** Typos fixed ("left or the right option", "missing").
- **#12.** Not a defect: clicks on the instruction text do count (checked by hand, 2026-12-12).
- **#9, #10, #11.** Gone with ARC and the Phase 1 clean-up.
- Images: the repo's `images/` are bundled in the app, and an `images/` folder next to the app overrides them (done in Phase 1).

Done later on 2026-12-12 (test-first; 60 tests):
- **#5.** Quit mid-session: `applicationShouldTerminate:` asks (Continue Session / End Session and Quit); ending stops the engine (`SessionEngine stop`, end reason `Stopped`), saves partial results and quits.
- **#7.** Latency kept unrounded (`TrialData.latency` is an `NSTimeInterval`); report and CSV show two decimals; the average is a true mean.
- **#13.** The trial window refuses to close while a session runs (`windowShouldClose:`) and can't be minimized; the app quits when its last window closes (so closing the setup window quits).
- Results folder: chosen on the setup screen (Choose…), remembered (user defaults `ResultsFolder`), checked at OK and created if missing (a folder on a disconnected drive can't be created, so that still fails with an alert).
- Format: report and CSV in UTF-8; the report's Choice column shows labels, and a new `Ended by:` line says how the session ended; a per-trial CSV is written next to the report with the same name and number.

Phase 4 is complete.

## Phase 5: Gradual Swift port (later, optional)
- Port leaf classes first (`TrialData`, `ReportWriter`, `SessionEngine`), then the controllers, keeping the xib. The Phase 3 tests stay unchanged and must pass after each class.

## Open questions
- ~~Where are the `drug0–10.png` / `money0–10.png` images?~~ The originals are lost. Placeholder images (450×350, "DRUG 0"…"MONEY 10") are in `images/`, made by `swift tools/make_placeholder_images.swift`. To use them with the old app, copy `images/` next to `SelfAdmin.app`.
- ~~What should the final images show (review finding 6)?~~ The number of choices earned (completed trials per option), capped at 10. Decided 2026-12-12.
- Distribution: only this Mac, or other lab Macs (then signing and notarization)?

## Review findings (2026-12-07, against the 2011 code)
1. Session doesn't stop at timeout; can continue and write/print a duplicated report. Fixed in SelfAdmin2 (Phase 2 engine).
2. Same subject ID on the same day silently overwrites the results file (default ID `XXX`). Fixed in SelfAdmin2.
3. Write errors ignored; "Data written to…" shown even on failure; file saved next to the app. Fixed in SelfAdmin2.
4. Printing throws on 10.4/10.5 (Menlo font missing). Moot in SelfAdmin2: printing removed.
5. Quitting mid-session loses all data. Fixed in SelfAdmin2.
6. Final images indexed by click count rather than choices, so they nearly always show image 10. Fixed in SelfAdmin2.
7. Latency rounded to whole seconds; average uses integer division. Fixed in SelfAdmin2.
8. Subject-facing typo "left of the right option"; "mising". Fixed in SelfAdmin2.
9. Latent over-release in `SelfAdminModel dealloc`; `setRptData:` makes the buffer immutable. Gone in SelfAdmin2 (ARC).
10. Minor leaks (`PrintView` global, `fmtDT`, `saModel`). Gone in SelfAdmin2 (ARC; `PrintView` removed).
11. `%d` used with `NSInteger`. Fixed in SelfAdmin2 (Phase 1).
12. Clicks on the instruction text may not be counted (untested). Not a defect: checked by hand 2026-12-12, they count.

Added 2026-12-12 (found reviewing SelfAdmin2):

13. The subject can leave a running session from the keyboard: ⌘W closes the trial window with no way back while the timer keeps running; ⌘Q quits and loses the data (see 5). Closing the setup window with its close button leaves the app running with no windows. Fixed in SelfAdmin2.

## Verification
- Each phase: clean `xcodebuild build` with zero warnings; `xcodebuild test` passing from Phase 3 on.
- Manual run of a short session (1-minute length, 3 trials, small PR values) covering normal completion, timeout while choosing, timeout while clicking, quit mid-session, ⌘W during a session, two sessions with the same ID in the same minute, an awkward subject ID (e.g. `a/b:c`), and an unwritable output folder; check the report and CSV, that the results file opens, choosing a results folder (and one on a drive that's been unplugged), ⌘Q during a session (both buttons), and that the trial window can't be closed or minimized mid-session.
