# SelfAdmin (2011)

This folder holds the original SelfAdmin app, written in 2011 in Objective-C/Cocoa for Mac OS X 10.4 Tiger, on both PowerPC and Intel Macs. It's kept as it was, for reference. The current version is SelfAdmin2; see the [README at the top of the repository](../README.md).

[`SPEC.md`](SPEC.md) describes in detail what this version does, including its known defects (all fixed in SelfAdmin2).

## Building

- **Project:** `SelfAdmin.xcodeproj`, in the old Xcode 3 format. It includes the original developer's Xcode user files (`andrew.pbxuser`, `andrew.mode1v3`).
- **Old Macs on purpose:** the build settings target the Mac OS X 10.6 SDK, a 10.4 deployment target, GCC 4.0 and PowerPC + 32-bit Intel. The last changes in 2011 were made to get it running on PowerPC Macs with 10.4.
- **Modern Xcode won't build it:** as configured, it needs an old enough Xcode and SDK. With one:

```sh
xcodebuild -project SelfAdmin/SelfAdmin.xcodeproj -configuration Release
```

The build goes to `SelfAdmin/build/`, which git ignores.

The code uses manual retain/release (no ARC), hand-written accessors rather than `@property`, and only APIs available in 10.4. Newer features are checked for at run time: `SetupController isThisLeopard` turns on the PR table's move-to-next-row editing only on 10.5 and later.

## Running

The app expects its files next to `SelfAdmin.app`, not inside it:

- **Images:** an `images/` folder holding `drug0.png`–`drug10.png` and `money0.png`–`money10.png`. The original images are lost. To try the app, copy the repository's placeholder `images/` folder next to the app.
- **Results:** each session writes `‹SubjectID›.‹MMddyyyy›.TXT` (UTF-16) to the same folder, overwriting any earlier file with that name, then opens the print dialog.

## License

MIT; see [`LICENSE`](../LICENSE).

## Source files

| File | What it does |
| --- | --- |
| `English.lproj/MainMenu.xib` | All the UI: the setup and trial windows, and the controller objects, with their outlets and actions. |
| `SetupController` | The setup window: session fields, the PR table (as its data source), validation. Creates the model. |
| `TrialController` | The trial window: the session timer, choices, latency, click counting, end of session. |
| `TrialWindowView` | The trial window's content view; passes every mouse click to `TrialController`. |
| `SelfAdminModel` | Session settings, the trial list, image paths, and building and writing the report. |
| `TrialData` | One trial: its PR value and its results. |
| `PrintView` | An `NSDocument` subclass used only to print the report. |
| `Constants` | Defaults, limits, option numbers and on-screen message formats. |
