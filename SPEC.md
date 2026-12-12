# SelfAdmin: behaviour spec

This spec was worked out from the 2011 source (`SelfAdmin/`) on 2026-12-12. It describes what the app does now, not what it should do. Where the code looks like it does something by mistake, the spec says so in [Known defects](#known-defects); the review findings in `MODERNIZATION_PLAN.md` have more detail. SelfAdmin2 behaves the same, apart from the differences listed at the end.

Words used here:

- **Option 1 / option 2**: the two things the subject can work for. The code calls them "drug" (1) and "money" (2). The operator sets the on-screen label for each.
- **PR value**: progressive-ratio value, the number of mouse clicks needed to earn a choice.
- **Break point**: for each option, the highest number of clicks the subject completed for it in one trial.

## 1. Launch and setup

At launch the app shows only the **SelfAdmin Setup** window. The trial window is hidden.

### 1.1 Session fields

| Field | Default | Allowed values |
| --- | --- | --- |
| Label 1 | `DRUG` | any text, including empty |
| Label 2 | `MONEY` | any text, including empty |
| Subject ID | `XXX` | at least 1 character |
| Session length (min) | 30 | 1–100, with a stepper |
| Number of trials | 10 | 1–100, with a stepper |
| Click counter (SelfAdmin2 only) | Count, or the last setting used | None, Count, Count and target (section 2.5) |
| Results folder (SelfAdmin2 only) | `~/Documents/SelfAdmin Results`, or the last folder chosen | any existing folder, picked with **Choose…** (section 3.2) |

The PR table and the **OK** button start out disabled.

**Cancel** quits the app at any point during setup. In SelfAdmin2, so does closing the setup window.

**Next >>** checks the fields. If the number of trials or the session length is out of range, or the subject ID is empty, nothing happens and no message is shown. Otherwise:

1. The values are saved, and one empty row per trial is created.
2. The PR table fills with one row per trial: column "Trial #" (1…N) and column "Ratio Value" (empty).
3. The PR table and **OK** are enabled. The session fields, steppers and **Next >>** are disabled for good; you can't go back.

### 1.2 PR table

- Clicking a row starts editing its Ratio Value. Values are whole numbers from 0 to 99999.
- On Mac OS X 10.5 and later, entering a value that differs from the old one moves editing to the next row automatically. On 10.4 it doesn't.
- In the 2011 app every Ratio Value starts out empty.
- **SelfAdmin2 starting values.** When Next is pressed, the table is filled in, and the operator can still edit any row:
  - If the last session that got past OK had the **same number of trials**, its Ratio Values are used again. The list is saved when OK accepts it, so it's remembered between launches.
  - Otherwise, including the very first run, or a saved list that's damaged or out of range, the **default schedule** (section 1.4) is used.
- SelfAdmin2's Ratio Value column is wide enough to show its whole header.

### 1.3 OK

1. The cell being edited is committed.
2. **Validity check**: every row needs a value from 1 to 99998. If any row is empty or out of range, an alert says "Invalid or missing data in list." with OK, and you stay on setup.
3. **Progressive check**: each value must be strictly greater than the one before it. If it isn't, an alert says "Non-increasing progressive ratio detected." with **Continue** (go on anyway) and **Cancel** (stay on setup).
4. The setup window closes and the **Trial** window (1000 × 700) opens.

### 1.4 Default PR schedule (SelfAdmin2)

The default is the exponential progressive-ratio series from Richardson & Roberts (1996, *Journal of Neuroscience Methods*), the standard series in progressive-ratio research, multiplied by 10:

> value(n) = 10 × (round(5 × e^(0.2 n)) − 5), for row n = 1, 2, 3, …

| Row | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Clicks | 10 | 20 | 40 | 60 | 90 | 120 | 150 | 200 | 250 | 320 | 400 | 500 |

Why this series, and why ×10:

- **The series** starts easy and gets harder ever faster, which is what finds a break point: the point where the subject stops being willing to work for an option.
- **The ×10** is because the unscaled series (1, 2, 4, 6, 9, …) was designed for animal lever presses. For a person clicking a mouse, the first ten steps would be trivially easy.
- **Fit with the defaults:** with 10 trials and 30 minutes, putting every choice on one option needs 10 + 20 + … + 320 = 1,260 clicks. That's tiring but possible: a fast clicker manages roughly 3–5 clicks a second, or about 5,000–9,000 in 30 minutes. It also fits the 11 images per option (0–10).
- **Long lists:** each option climbs this list separately (section 2.3), so a row is only reached once an option has been chosen that many times.
- **The limit:** past row 38 (99,860) the series would pass the 99,998 limit. The remaining rows rise in equal steps up to 99,998 (99,862, 99,864, … up to 99,984 at row 100), so every row stays valid and strictly increasing. No one reaches values like that in a session.

The values are set by `PRSchedule` (`PRScheduleScale` and `MaxPrValue` are in `Constants.m`).

## 2. Trial window

### 2.1 Start screen

Only a button reading "Click button to begin session." is shown. The images, choice buttons, instructions, timer and trial number are hidden. The choice buttons already show Label 1 (left) and Label 2 (right), sized to fit.

Pressing the button starts the session (2.2) and shows the first choice (2.3).

### 2.2 Session timer

- When the session starts, the start time is recorded and the deadline is set to start + session length.
- Once a second, "Time Remaining: MM:SS" is updated, rounded down. Before the first tick it shows the placeholder "00:00".
- The timer keeps running through the choice and click phases; it never pauses.
- When the deadline passes, the session ends with a timeout (2.7).

### 2.3 Choice phase

Shown: two images (option 1 on the left, option 2 on the right), each option's button under its image, the instructions "Click on the left or the right option to work for either ‹Label 1› or ‹Label 2›." and the timer. The trial number is hidden.

- Image for option 1: `drug{k}.png`, where k is the number of times option 1 has been chosen so far this session, capped at 10. The same goes for option 2 with `money{k}.png`. So each image moves on by one only when its own option is chosen.
- Image folder: the `images/` folder next to `SelfAdmin.app`. If a file is missing, that image is left blank and no error is shown.
- Latency timing starts when this screen appears.
- Clicks anywhere other than the two buttons are ignored.

Pressing a choice button:

1. Latency = seconds from the screen appearing to the press, rounded to the nearest whole second. It is stored with the choice (1 or 2) under the current trial number.
2. **Click target**: if this is the option's *k*th choice (counting from 0), the target is the PR value in row *k+1* of the table. Each option climbs the PR list separately from the other option and from the trial number. For example, with PR values 5, 10, 20 and choices 1, 1, 2, the targets are 5, 10 and 5.
3. The click phase starts.

### 2.4 Click phase

Shown: "Trial # n" (counting from 1), the instructions "You have selected the ‹label› option. Please respond by clicking the mouse." and the timer. The images and choice buttons are hidden. SelfAdmin2 can also show a click counter under the timer (section 2.5).

- Each mouse-down on the window's background counts one click and makes the system beep. Clicks on the instruction text count too (checked by hand, 2026-12-12).
- When the count reaches the target, the trial ends:
  - **Rate of response** = clicks ÷ seconds from the choice to the last click (decimal).
  - **Click count** = clicks made, which equals the target.
- If trials are left, the next choice phase (2.3) starts at once. Otherwise the session ends as complete (2.7).

### 2.5 Click counter (SelfAdmin2)

The **Click counter** setting on the setup screen controls what the subject sees under "Time Remaining" during the click phase:

| Setting | Shown | Notes |
| --- | --- | --- |
| None | nothing | The same as the 2011 app. |
| Count (default) | `Clicks: 3` | Confirms that clicks register (each one also beeps). Says nothing about how many are needed. |
| Count and target | `Clicks: 3 of 30` | Tells the subject the requirement. |

- The counter starts at 0 when the click phase starts, goes up with every click that counts, and is hidden during the choice phase and after the session.
- The setting is remembered between launches (saved when OK accepts the setup). It's written into the report (section 3), so every results file says what the subject saw.

**Why it's a setting.** Showing the target changes the task. In a progressive-ratio test the break point measures how much work the subject will do for an option.
- **During a trial:** a subject who can see "40 of 320" knows exactly how much is left, while one who can't has to persist without knowing. These can lead to different break points, especially late in a session, when giving up just means letting the timer run out.
- **Between trials:** knowing the requirements also makes each choice a more explicit cost-benefit decision.
- **What other studies do:** animal studies give no such information, and human studies vary.
- **What to check:** results collected with different settings may not be comparable, and the study's protocol may already say what participants are told.

Count is the default because it gives feedback without revealing the requirement.

### 2.6 Trial count

Every trial ends in a choice. A session has at most *N* trials (the number of trials), so neither option can run past the end of the PR list.

### 2.7 End of session

The session ends when the last trial is done ("Session complete.") or the deadline passes ("Session timed out."). Then:

1. The session timer stops, and the end time is recorded.
2. The report is built and written to a file (section 3).
3. The instructions show "Session complete." or "Session timed out.", then "Data written to ‹full path›" on a new line. The trial number is hidden. In SelfAdmin2, if the write fails, an alert gives the reason and offers **Save As…** (choose another place) or **Don't Save**. Cancelling Save As goes back to the alert. If nothing gets saved, the second line reads "Results were NOT saved." and no file is opened.
4. Both images are shown again: option 1 shows `drug{b1}.png` and option 2 shows `money{b2}.png`, where b1 and b2 are the break points, capped at 10. (In SelfAdmin2 the image number is the number of choices earned instead; see #6.) The choice buttons are not hidden again: after a normal end they stay hidden, but after a timeout during a choice phase they stay visible (and usable, see #1). SelfAdmin2 hides them.
5. The standard print dialog opens for the report (section 4). SelfAdmin2 opens the results file in the default app for text files instead.

There is no way to start a new session after this. To run another subject, quit and relaunch the app.

## 3. Results files

### 3.1 The 2011 app

- **Location**: the folder containing `SelfAdmin.app`.
- **Name**: `‹SubjectID›.‹MMddyyyy›.TXT`, using the session start date. An existing file with the same name is overwritten.
- **Encoding**: UTF-16 with a byte-order mark (`NSUnicodeStringEncoding`).

Contents:

```
Data Summary for subject ID ‹SubjectID›
Session start: MM/dd/yyyy hh:mm:ss AM
Session end:   MM/dd/yyyy hh:mm:ss PM

Trial #   Choice    PR Value   Rate      Latency
-------   ------    --------   ----      -------
    1       1         5        1.23         2
...

Average rate of response: 1.23
Average latency to choose: 2
[1] ‹Label 1› break point: ‹b1›
[2] ‹Label 2› break point: ‹b2›
```

- **Rows:** one per **completed** trial (click count > 0). A trial cut short by a timeout is left out, even if its choice was made.
- **Columns:** trial number (from 1), choice (`1` or `2`), click count (labelled "PR Value", equal to the target), rate (two decimals), latency (whole seconds). Column widths are `%5d %7d %9d`, 8 spaces, rate, `%9d`.
- **Averages:** the two average lines are written only if at least one trial was completed. Average rate = mean of the per-trial rates. Average latency = the sum of latencies divided by the number of trials, in **whole-number division** (the remainder is dropped).
- **Break point:** the highest click count among that option's completed trials, or 0 if the option was never completed.

### 3.2 SelfAdmin2

Each session writes **two files with the same name**: the report (`.TXT`) for people to read, and a CSV (`.csv`) for analysis. Both are **UTF-8** without a byte-order mark.

- **Folder:** the **Results folder** shown on the setup screen (section 1.1). The default is `~/Documents/SelfAdmin Results/`.
  - **Choose…** picks another folder, which is remembered between launches (user defaults key `ResultsFolder`). Choosing the default again forgets the setting.
  - When OK is pressed, the folder is created if it's missing, chosen or default. If it can't be created, for example on a drive that isn't connected, an alert says so and the session doesn't start.
- **Name:** `‹SubjectID›.‹MMddyyyy›.‹HHmm›.TXT` and `.csv`, using the session start time on a 24-hour clock, for example `XXX.12122026.1430.TXT`.
- **Never overwritten:** if either name is taken, `.1`, `.2`, … (up to `.999`) is added before the extension, and the two files always get the same number.
- **Subject ID in the file name** (only there) is cleaned up:
  - `/`, `:`, tabs, newlines and other control characters become `_`;
  - spaces at either end and leading dots are removed;
  - it's cut to 100 characters;
  - an ID left empty becomes `XXX`.

  The files show the ID exactly as typed.
- **If writing fails**, an alert gives the reason and offers **Save As…** (the CSV goes next to the chosen report file, under the same name) or **Don't Save** (section 2.7).

Report:

```
Data Summary for subject ID ‹SubjectID›
Session start: MM/dd/yyyy hh:mm:ss AM
Session end:   MM/dd/yyyy hh:mm:ss PM
Ended by:      all trials completed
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
```

- **Ended by:** `all trials completed`, `time ran out`, or `stopped early (the app was quit)` (section 5).
- **Click counter:** what the subject saw while clicking: `none`, `count only` or `count and target` (section 2.5).
- **Choice column:** shows the operator's label, or `1`/`2` if the label is empty. It's as wide as the longest label.
- **Rate and latency:** both are in seconds with two decimals. Latency is measured precisely and only rounded for display.
- **Averages:** the average latency is a true mean (no whole-number division).
- **Same as 2011:** rows (completed trials only), when the averages appear, and break points.

CSV, one header row and then one row per completed trial:

```
subject_id,session_start,trial,option,label,pr_value,rate,latency_s,click_counter
S1,2026-12-12T14:30:00-05:00,1,1,DRUG,2,1.50,1.20,count only
```

| Column | Meaning |
| --- | --- |
| `subject_id` | as typed |
| `session_start` | ISO 8601, local time with its UTC offset |
| `trial` | trial number, from 1 |
| `option` | `1` or `2` |
| `label` | the operator's label for that option (or `1`/`2` if empty) |
| `pr_value` | clicks required and made |
| `rate` | clicks per second, two decimals |
| `latency_s` | seconds to choose, two decimals |
| `click_counter` | `none`, `count only` or `count and target` |

Numbers always use a `.` decimal point, whatever the Mac's region settings. Fields with commas, quotes or line breaks are quoted (RFC 4180).

## 4. Printing

- A print dialog appears right away for the report: a bold 14 pt centred title "Self-Admin Test Results", a blank line, then the report text in Menlo 14 pt, on a page 480 points wide, scaled to fit the page width.
- Cancelling the print dialog doesn't affect the file.
- SelfAdmin2 doesn't print. It opens the results file in the default app for text files (for example TextEdit), and the operator can print from there.

## 5. Other behaviour

- The trial window is fixed at 1000 × 700 (minimum and maximum size are equal). It can be moved, minimized and closed. Closing it doesn't end the session, and the timer keeps running.
- Quitting during a session (⌘Q) quits at once: nothing is saved and nothing asks for confirmation.
- **SelfAdmin2:**
  - **Trial window:** it can't be minimized at all, and it can't be closed (close button or ⌘W) while a session is running. After the session it can be closed.
  - **Closing the last window quits the app:** before a session that's the setup window, afterwards the trial window.
  - **Quitting during a session** (⌘Q or the menu) asks first: "A session is in progress." **Continue Session**, the default, carries on. **End Session and Quit** ends the session early, saves the results so far (completed trials only; the report's `Ended by:` line says `stopped early (the app was quit)`), opens the report, and quits.
- The menu bar has the standard Xcode template menus. None are hooked up to app-specific actions; Quit is the only one that matters.

## Known defects

These describe what the app actually does; they're probably not intended. They are numbered as in the review findings in `MODERNIZATION_PLAN.md`.

- **#1. Timeout doesn't stop the click phase.** If time runs out during a click phase, clicks keep counting. Finishing the trial carries on with more trials, and the last trial triggers a second end of session: the report is appended to the first one, rewritten to the same file and printed again. Fixed in SelfAdmin2: once the session has ended, clicks, choices and timer ticks are all ignored, and the choice buttons are hidden. A timeout during a choice phase leaves the choice buttons live, with the same effect.
- **#2.** Same subject ID on the same day **overwrites** the earlier results file. The default ID `XXX` makes this likely. Fixed in SelfAdmin2 (time in the name, `.1`/`.2` suffixes, cleaned-up subject ID).
- **#3.** **Write errors are ignored**: "Data written to…" is shown even if the write failed (for example, if the app's folder is read-only). Fixed in SelfAdmin2: it saves to `~/Documents/SelfAdmin Results/` and handles write errors as described in 2.7.
- **#4.** Printing throws on 10.4/10.5, where Menlo isn't installed. Not applicable to SelfAdmin2, which no longer prints.
- **#5.** Quitting mid-session loses all data. Fixed in SelfAdmin2: it asks first, and saves partial results if you go ahead (section 5).
- **#6.** The final images use the **break point** (a click count) as the image number, so with any normal PR schedule they show image 10. **Intended** (confirmed 2026-12-12): the number of choices earned for that option, meaning its completed trials, capped at 10. That matches how the images move on during the session. A choice cut short by a timeout doesn't count. Fixed in SelfAdmin2.
- **#7.** Latency is rounded to whole seconds, and the average latency uses whole-number division. Fixed in SelfAdmin2: two decimals, and a true average (section 3.2).
- **#8.** ~~Typos in "left of the right option" and "mising".~~ Fixed in SelfAdmin2.
- **#12.** ~~Clicks on the instruction text may not be counted.~~ Not a defect: checked by hand on 2026-12-12, they count.
- **#13.** The subject can leave a running session from the keyboard: ⌘W closes the trial window with no way to get it back, while the timer keeps running; ⌘Q quits and loses the data (#5). Closing the setup window with its close button leaves the app running with no windows. (Found 2026-12-12.) Fixed in SelfAdmin2 (section 5).

## SelfAdmin2 differences (as of 2026-12-12)

- Built for macOS 13+, with ARC.
- The placeholder images in the repo's `images/` folder are bundled into the app. An `images/` folder next to the app takes priority, file by file.
- Closing the trial window doesn't release it (a fix for an ARC crash).
- The session ends for good at the timeout (#1): later clicks and choices are ignored.
- Optional click counter on the trial screen, recorded in the report (section 2.5).
- The setup screen starts with the last-used Ratio Values, or the default schedule (sections 1.2 and 1.4).
- The two typos above are fixed.
- The final images show the number of choices earned (#6).
- Results: a UTF-8 report and a CSV, named `ID.MMddyyyy.HHmm`, never overwriting (#2), in a results folder chosen on the setup screen (default `~/Documents/SelfAdmin Results/`). Write errors are reported with a chance to save somewhere else (#3). The report shows option labels, latency to two decimals and a true average (#7), and how the session ended (section 3.2).
- Quitting mid-session asks first and saves partial results (#5). The trial window can't be closed mid-session or minimized, and closing the last window quits (#13) (section 5).
- No printing: at the end, the results file opens in the default app for text files (`NSWorkspace openURL:`). `PrintView` was removed.
- Otherwise, every behaviour above is unchanged. All the known defects are fixed in SelfAdmin2 (#12 turned out not to be one).
