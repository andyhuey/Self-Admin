# SelfAdmin

SelfAdmin is a small Mac app for running a progressive-ratio "self-administration" choice experiment. On each trial a subject chooses between two options, labelled by the operator, and then clicks the mouse a required number of times to "earn" that choice. The number of clicks needed for each option climbs on a progressive-ratio schedule the operator sets before the session. The session ends when all trials are done or the time limit runs out. Each option's break point (the highest click count reached) and the per-trial results are saved as a text report and a CSV.

The current version is **SelfAdmin2**, in `SelfAdmin2/`. It runs on macOS 13 or later.

## History

SelfAdmin was written in 2011 in Objective-C/Cocoa for Mac OS X 10.4 Tiger, on PowerPC and Intel Macs. It was kept in Mercurial and later converted to git. That original app is preserved, unchanged, in [`SelfAdmin/`](SelfAdmin/README.md). It won't build with a current Xcode.

In 2026 it was modernized as SelfAdmin2, following [`MODERNIZATION_PLAN.md`](MODERNIZATION_PLAN.md):
- a new Xcode project for current macOS, using ARC;
- the session logic moved into a UI-free engine, with unit tests;
- every defect found in a review of the 2011 code fixed;
- a few additions: default and remembered PR values, an optional click counter, a CSV, and a choice of results folder.

## Using SelfAdmin2

1. **Setup screen:** enter the two option labels, the subject ID, the session length and the number of trials. Pick the click counter setting and the results folder, then press **Next >>**.
2. **Ratio Values:** check the values, one per trial. They start with the last list used, or a default schedule. Then press **OK**.
3. **Session:** the subject presses the begin button and works through the trials.
4. **Results:** at the end, the report and CSV are saved to the results folder (default `~/Documents/SelfAdmin Results/`), and the report opens. To run another subject, quit and relaunch.

The app bundles placeholder images (`drug0`–`drug10.png`, `money0`–`money10.png`). To use your own, put a folder named `images` with those files next to `SelfAdmin2.app`.

[`SPEC.md`](SPEC.md) describes everything the app does in detail, including the file formats.

## Building and testing

Build with Xcode (open `SelfAdmin2/SelfAdmin2.xcodeproj`) or from the command line:

```sh
xcodebuild -project SelfAdmin2/SelfAdmin2.xcodeproj -scheme SelfAdmin2 -derivedDataPath SelfAdmin2/build build
```

The app is in `SelfAdmin2/build/Build/Products/Debug/SelfAdmin2.app`.

Run the unit tests (⌘U in Xcode, or):

```sh
xcodebuild test -project SelfAdmin2/SelfAdmin2.xcodeproj -scheme SelfAdmin2 -destination 'platform=macOS' -derivedDataPath SelfAdmin2/build
```

## Repository map

| Path | What's in it |
| --- | --- |
| `SelfAdmin2/SelfAdmin2/` | The app's source (Objective-C) and its UI (`MainMenu.xib`). |
| `SelfAdmin2/SelfAdmin2Tests/` | Unit tests (XCTest, Swift). |
| `images/` | Placeholder trial images, bundled into SelfAdmin2. |
| `docs/` | Images for the docs (the screenshot below). |
| `tools/` | `make_placeholder_images.swift`, which generates the placeholder images. |
| `SPEC.md` | What SelfAdmin2 does, step by step. |
| `MODERNIZATION_PLAN.md` | The plan and status of the modernization, and the review findings. |
| `LICENSE` | The MIT License. |
| `CLAUDE.md` | Notes on the code's architecture for Claude Code. |
| `SelfAdmin/` | The original 2011 app, with its own [README](SelfAdmin/README.md) and [spec](SelfAdmin/SPEC.md). |

## License

MIT; see [`LICENSE`](LICENSE).

## Screenshot

The trial window during the choice phase, with the placeholder images:

![SelfAdmin2's trial window: a red "DRUG 0" image and a green "MONEY 0" image, each with its choice button below, the instructions and the time remaining](docs/trial-window.png)
