# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

SelfAdmin is a small Cocoa (Objective-C) Mac app from 2011 that runs a progressive-ratio "self-administration" choice experiment: a subject repeatedly chooses between two options (internally "drug" = option 1 and "money" = option 2; the on-screen labels are set by the operator), then clicks the mouse a required number of times to "earn" that choice. Results are written to a text file and printed.

The repo was converted from Mercurial. SelfAdmin2 has unit tests (XCTest, Swift, in `SelfAdmin2/SelfAdmin2Tests/`); run them with `xcodebuild test -project SelfAdmin2/SelfAdmin2.xcodeproj -scheme SelfAdmin2 -destination 'platform=macOS' -derivedDataPath SelfAdmin2/build`. The test bundle compiles the Foundation-only classes directly (it doesn't load the app), so a new class under test must be added to the SelfAdmin2Tests target's Sources and to `SelfAdmin2Tests-Bridging-Header.h`. Tests must not touch `~/Documents` or the real user defaults: use temporary folders and a throwaway `UserDefaults(suiteName:)`. There's no lint setup; `README.md` has a short description and a map of the folders.

## Two versions

- `SelfAdmin/` is the original 2011 app. Leave its code and project untouched (its `README.md` and `SPEC.md` are documentation and can be edited); everything below about build settings, manual retain/release and the 10.4 target applies only to it.
- `SelfAdmin2/` is the modernized version (see `MODERNIZATION_PLAN.md`; its behaviour is in the root `SPEC.md`, whose section 5 lists the differences from the 2011 app, described in `SelfAdmin/SPEC.md`. `MODERNIZATION_PLAN.md` refers to `SPEC.md` sections 1.4 and 2.5 by number, so keep those numbers stable): `SelfAdmin2/SelfAdmin2.xcodeproj`, macOS 13+, ARC, `@property`, Objective-C for now. Same setup flow and xib as described under Architecture, but the session logic lives in a UI-free `SessionEngine` (states `NotStarted → Choosing → Responding → Finished`, injectable clock; all input is ignored once `Finished`), and `TrialController` only forwards button presses, clicks and a 1-second tick to it and redraws when its delegate is told the state changed. `ReportWriter` builds the report text, and `ResultsStore` picks the results folder (setup screen, user defaults key `ResultsFolder`) and names and writes the two results files (UTF-8 `.TXT` report and `.csv`, never overwriting). `SelfAdminAppDelegate` asks before quitting mid-session and then calls `TrialController stopSession`. `PRSchedule` supplies the setup screen's starting Ratio Values: the last-used list (user defaults key `LastPrValues`, saved on OK) when the trial count matches, else Richardson & Roberts × 10. The setup screen's Click counter setting (`SAClickCounter`, user defaults key `LastClickCounter`) controls the trial window's click counter and is recorded in the report. `SelfAdminModel` keeps the setup values, `trialList`, the session times, and break points and choices earned (computed from completed trials). `SessionEngine`, `ReportWriter`, `ResultsStore`, `SelfAdminModel`, `TrialData` and `Constants` use Foundation only; keep AppKit out of them. Build: `xcodebuild -project SelfAdmin2/SelfAdmin2.xcodeproj -scheme SelfAdmin2 -derivedDataPath SelfAdmin2/build build`. It bundles the repo's `images/` folder (placeholders made by `tools/make_placeholder_images.swift`); an `images/` folder next to the app overrides them.

## Build (SelfAdmin, 2011)

- The Xcode project is `SelfAdmin/SelfAdmin.xcodeproj` (old Xcode 3 format, with `andrew.pbxuser` / `.mode1v3` user files).
- Build settings target legacy systems on purpose: `SDKROOT = macosx10.6`, `MACOSX_DEPLOYMENT_TARGET = 10.4`, `GCC_VERSION = 4.0`, `ARCHS = ppc + 32-bit Intel`. The last commits were about getting it to run on PPC / Mac OS X 10.4 Tiger. A modern Xcode will not build it as configured; ask before "modernizing" these settings, since 10.4/PPC support was deliberate.
- Command-line build (where an old enough toolchain exists): `xcodebuild -project SelfAdmin/SelfAdmin.xcodeproj -configuration Release`. Output goes to `SelfAdmin/build/` (gitignored).

## Code constraints that follow from the 10.4 target

- Manual retain/release (no ARC, no GC). Accessors are hand-written getters/setters with retain/copy/release; keep new code in the same style and balance every alloc/retain.
- No `@property`/`@synthesize` in use (dot syntax is used on hand-written accessors). Avoid APIs newer than 10.4, or guard them at runtime: `SetupController isThisLeopard` uses `Gestalt` to enable the auto-advance table editing only on 10.5+.
- `NSDateFormatter`s explicitly set `NSDateFormatterBehavior10_4`.

## Architecture

Everything lives in `SelfAdmin/`. UI is in `English.lproj/MainMenu.xib`, which instantiates the controllers and wires all `IBOutlet`s and `IBAction`s; there is no programmatic window creation.

Flow:

1. **`SetupController`** (setup window) creates the single `SelfAdminModel` in `awakeFromNib`. The operator enters the two labels, subject ID, session length (minutes) and number of trials, then presses Next, which builds `trialList` (one `TrialData` per trial) and enables an `NSTableView` (this controller is its data source) to enter the progressive-ratio (PR) value for each trial. OK validates the PR values (`isPrArrayValid`, `isPrArrayProgressive`), hands the model to `TrialController` (`trialCtrl.saModel = saModel`) and hides the setup window.
2. **`TrialController`** (trial window) runs the session: a 1-second `NSTimer` counts down the session length; each trial shows two images and two choice buttons, records choice latency, then counts mouse clicks until the target is reached. The session ends when all trials are done or the timer runs out (`endOfSession`).
3. **`TrialWindowView`** is the trial window's content view; its `mouseDown:` forwards every click to `TrialController handleMouseClick`, which only counts while `countClicks` is set.
4. At the end, `SelfAdminModel writeResultsToFile` builds the report in `rptData`, computes each option's break point (the highest click count reached), and writes the file. **`PrintView`** (an `NSDocument` subclass used only for printing) prints the same report. SelfAdmin2 has no `PrintView`; it opens the results file with `NSWorkspace` instead.

Things that aren't obvious from a single file:

- **Shared PR schedule per option.** `trialList[i]` stores both the results of trial *i* and the PR value for row *i*. The click target for a choice is taken from `trialList[drugIndex]` or `trialList[moneyIndex]`, so each option climbs the same PR list on its own, separate from the overall trial number.
- **External files sit next to the .app, not inside it.** Images are loaded from `<folder containing SelfAdmin.app>/images/drug{N}.png` and `money{N}.png`, N = 0–10 (`NumberOfImages`, capped). The results file is written to the same folder as `<SubjectID>.<MMddyyyy>.TXT` (UTF-16, via `NSUnicodeStringEncoding`). The images are not in the repo. (SelfAdmin2 writes `<SafeID>.<MMddyyyy>.<HHmm>[.N].TXT` and `.csv`, UTF-8, to the results folder chosen on the setup screen, default `~/Documents/SelfAdmin Results/`, never overwriting; see `SPEC.md` section 3.)
- Trials with `clickCount <= 0` (never completed, e.g. after a timeout) are left out of the report. At the end, each option's break point is also used as the index of the final image shown.
- Defaults, limits, option IDs and on-screen message formats are in `Constants.h`/`.m`.
