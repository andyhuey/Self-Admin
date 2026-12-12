# SelfAdmin

SelfAdmin is a small Mac app for running a progressive-ratio "self-administration" choice experiment. On each trial a subject chooses between two options (labelled by the operator) and then clicks the mouse a required number of times to "earn" that choice. The number of clicks needed for each option climbs on a progressive-ratio schedule the operator sets before the session. The session ends when all trials are done or the time limit runs out, and the results, including each option's break point (the highest click count reached), are written to a text file next to the app, which the 2011 app also prints. SelfAdmin2 writes a text report and a CSV to a results folder chosen on the setup screen (default `~/Documents/SelfAdmin Results/`) and opens the report in the default text editor. `SPEC.md` describes both versions in detail.

The original app was written in 2011 in Objective-C/Cocoa for Mac OS X 10.4 (PowerPC and Intel). A modernized version that builds with current Xcode and runs on current macOS is in progress.

## Repository map

| Path | What's in it |
| --- | --- |
| `SelfAdmin/` | The original 2011 app (Xcode 3 project, manual retain/release, 10.4/PPC target). Kept as-is for reference; it won't build with a modern Xcode. |
| `SelfAdmin2/` | The modernized app: same classes and flow, macOS 13+, ARC. Open `SelfAdmin2/SelfAdmin2.xcodeproj`. |
| `SelfAdmin2/SelfAdmin2Tests/` | Unit tests for SelfAdmin2 (XCTest, Swift). |
| `images/` | Placeholder trial images (`drug0`–`drug10.png`, `money0`–`money10.png`) bundled into SelfAdmin2. Put a folder named `images` next to the app to use your own images instead. |
| `tools/` | `make_placeholder_images.swift`, the script that generates the placeholder images. |
| `SPEC.md` | What the app does, step by step, worked out from the 2011 code, including its known defects. |
| `MODERNIZATION_PLAN.md` | The plan and status for the SelfAdmin2 work. |
| `CLAUDE.md` | Notes on the code's architecture for Claude Code. |

## Building

SelfAdmin2:

```sh
xcodebuild -project SelfAdmin2/SelfAdmin2.xcodeproj -scheme SelfAdmin2 -derivedDataPath SelfAdmin2/build build
```

Run the unit tests:

```sh
xcodebuild test -project SelfAdmin2/SelfAdmin2.xcodeproj -scheme SelfAdmin2 -destination 'platform=macOS' -derivedDataPath SelfAdmin2/build
```

The original `SelfAdmin/` project needs an old toolchain (Mac OS X 10.6 SDK, GCC 4.0); see `CLAUDE.md`.
