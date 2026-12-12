# SelfAdmin2: behaviour spec

This spec describes what SelfAdmin2, the current version of SelfAdmin, does (as of 2026-12-12). The original 2011 app is described in [`SelfAdmin/SPEC.md`](SelfAdmin/SPEC.md), and [section 5](#5-differences-from-the-2011-app) lists what changed. Defect numbers such as #1 refer to the review findings in `MODERNIZATION_PLAN.md`.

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
| Click counter | Count, or the last setting used | None, Count, Count and target (section 2.5) |
| Results folder | `~/Documents/SelfAdmin Results`, or the last folder chosen | any folder, picked with **Choose…** (section 3.1) |

The PR table and the **OK** button start out disabled.

**Cancel** quits the app at any point during setup, and so does closing the setup window.

**Next >>** checks the fields. If the number of trials or the session length is out of range, or the subject ID is empty, nothing happens and no message is shown. Otherwise:

1. The values are saved, and one row per trial is created.
2. The PR table fills with one row per trial: column "Trial #" (1…N) and column "Ratio Value", filled in as described in 1.2.
3. The PR table and **OK** are enabled. The session fields, steppers, click counter and **Next >>** are disabled for good; you can't go back. **Choose…** stays available until OK.

### 1.2 PR table

- **Starting values:** the operator can edit any row.
  - If the last session that got past OK had the **same number of trials**, its Ratio Values are used again. The list is saved when OK accepts it, so it's remembered between launches (user defaults key `LastPrValues`).
  - Otherwise, the **default schedule** (section 1.4) is used. That includes the very first run, and a saved list that's damaged or out of range.
- **Editing:** clicking a row starts editing its Ratio Value. Values are whole numbers from 0 to 99999. Entering a value that differs from the old one moves editing to the next row automatically.

### 1.3 OK

1. The cell being edited is committed.
2. **Validity check**: every row needs a value from 1 to 99998. If any row is empty or out of range, an alert says "Invalid or missing data in list." with OK, and you stay on setup.
3. **Progressive check**: each value must be strictly greater than the one before it. If it isn't, an alert says "Non-increasing progressive ratio detected." with **Continue** (go on anyway) and **Cancel** (stay on setup).
4. **Results folder check**: the folder is created if it's missing. If it can't be created, for example on a drive that isn't connected, an alert says "The results folder isn't available." with the reason, and you stay on setup.
5. The Ratio Values and the click counter setting are saved for next time.
6. The setup window closes and the **Trial** window (1000 × 700) opens.

### 1.4 Default PR schedule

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

Only a button reading "Click button to begin session." is shown. The images, choice buttons, instructions, timer, click counter and trial number are hidden. The choice buttons already show Label 1 (left) and Label 2 (right), sized to fit.

Pressing the button starts the session (2.2) and shows the first choice (2.3).

### 2.2 Session timer

- When the session starts, the start time is recorded and the deadline is set to start + session length.
- Once a second, "Time Remaining: MM:SS" is updated, rounded down. Before the first tick it shows the placeholder "00:00".
- The timer keeps running through the choice and click phases; it never pauses.
- When the deadline passes, the session ends with a timeout (2.7).

### 2.3 Choice phase

Shown: two images (option 1 on the left, option 2 on the right), each option's button under its image, the instructions "Click on the left or the right option to work for either ‹Label 1› or ‹Label 2›." and the timer. The trial number and click counter are hidden.

- **Images:**
  - Option 1 shows `drug{k}.png`, where k is the number of times option 1 has been chosen so far this session, capped at 10. Option 2 works the same way with `money{k}.png`. So each image moves on by one only when its own option is chosen.
  - The images come from an `images/` folder next to the app if it has that file, otherwise from the placeholder images bundled in the app. If neither has the file, the image is left blank and no error is shown.
- **Latency** timing starts when this screen appears.
- Clicks anywhere other than the two buttons are ignored.

Pressing a choice button:

1. Latency = seconds from the screen appearing to the press, kept to fractions of a second. It is stored with the choice (1 or 2) under the current trial number.
2. **Click target**: if this is the option's *k*th choice (counting from 0), the target is the PR value in row *k+1* of the table. Each option climbs the PR list separately from the other option and from the trial number. For example, with PR values 5, 10, 20 and choices 1, 1, 2, the targets are 5, 10 and 5.
3. The click phase starts.

### 2.4 Click phase

Shown: "Trial # n" (counting from 1), the instructions "You have selected the ‹label› option. Please respond by clicking the mouse.", the timer and, depending on the setting, the click counter (2.5). The images and choice buttons are hidden.

- Each mouse-down anywhere in the window, including on the instruction text, counts one click and makes the system beep.
- When the count reaches the target, the trial ends:
  - **Rate of response** = clicks ÷ seconds from the choice to the last click (decimal).
  - **Click count** = clicks made, which equals the target.
- If trials are left, the next choice phase (2.3) starts at once. Otherwise the session ends as complete (2.7).

### 2.5 Click counter

The **Click counter** setting on the setup screen controls what the subject sees under "Time Remaining" during the click phase:

| Setting | Shown | Notes |
| --- | --- | --- |
| None | nothing | The same as the 2011 app. |
| Count (default) | `Clicks: 3` | Confirms that clicks register (each one also beeps). Says nothing about how many are needed. |
| Count and target | `Clicks: 3 of 30` | Tells the subject the requirement. |

- The counter starts at 0 when the click phase starts, goes up with every click that counts, and is hidden during the choice phase and after the session.
- The setting is remembered between launches (user defaults key `LastClickCounter`, saved when OK accepts the setup). It's written into the report (section 3), so every results file says what the subject saw.

**Why it's a setting.** Showing the target changes the task. In a progressive-ratio test the break point measures how much work the subject will do for an option.
- **During a trial:** a subject who can see "40 of 320" knows exactly how much is left, while one who can't has to persist without knowing. These can lead to different break points, especially late in a session, when giving up just means letting the timer run out.
- **Between trials:** knowing the requirements also makes each choice a more explicit cost-benefit decision.
- **What other studies do:** animal studies give no such information, and human studies vary.
- **What to check:** results collected with different settings may not be comparable, and the study's protocol may already say what participants are told.

Count is the default because it gives feedback without revealing the requirement.

### 2.6 Trial count

Every trial ends in a choice. A session has at most *N* trials (the number of trials), so neither option can run past the end of the PR list.

### 2.7 End of session

The session ends in one of three ways: the last trial is done ("Session complete."), the deadline passes ("Session timed out."), or the operator quits the app mid-session ("Session stopped early.", section 4). Once it has ended, clicks, choices and timer ticks are all ignored. Then:

1. The session timer stops, and the end time is recorded.
2. The choice buttons, trial number and click counter are hidden.
3. The report and CSV are written (section 3).
4. The instructions show the end message, then "Data written to ‹report path›" on a new line. If writing fails:
   - An alert gives the reason and offers **Save As…** (choose another place) or **Don't Save**. Cancelling Save As goes back to the alert.
   - If nothing gets saved, the second line reads "Results were NOT saved." and no file is opened.
5. Both images are shown again: option 1 shows `drug{c1}.png` and option 2 shows `money{c2}.png`, where c1 and c2 are the **choices earned** (completed trials) for each option, capped at 10. That's the image that would have come next during the session.
6. The report opens in the default app for text files (for example TextEdit). The app doesn't print; the operator can print from there.

There is no way to start a new session after this. To run another subject, quit and relaunch the app.

## 3. Results files

Each session writes **two files with the same name**: the report (`.TXT`) for people to read, and a CSV (`.csv`) for analysis. Both are **UTF-8** without a byte-order mark.

### 3.1 Folder and names

- **Folder:** the **Results folder** shown on the setup screen. The default is `~/Documents/SelfAdmin Results/`.
  - **Choose…** picks another folder, which is remembered between launches (user defaults key `ResultsFolder`). Choosing the default again forgets the setting.
  - At OK, the folder is created if it's missing (1.3).
- **Name:** `‹SubjectID›.‹MMddyyyy›.‹HHmm›.TXT` and `.csv`, using the session start time on a 24-hour clock, for example `XXX.12122026.1430.TXT`.
- **Never overwritten:** if either name is taken, `.1`, `.2`, … (up to `.999`) is added before the extension, and the two files always get the same number.
- **Subject ID in the file name** (only there) is cleaned up:
  - `/`, `:`, tabs, newlines and other control characters become `_`;
  - spaces at either end and leading dots are removed;
  - it's cut to 100 characters;
  - an ID left empty becomes `XXX`.

  The files show the ID exactly as typed.
- **If writing fails**, see 2.7. With **Save As…**, the CSV goes next to the chosen report file, under the same name.

### 3.2 Report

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

- **Header lines:**
  - The session times use the Mac's locale and time zone.
  - **Ended by:** `all trials completed`, `time ran out`, or `stopped early (the app was quit)`.
  - **Click counter:** what the subject saw while clicking: `none`, `count only` or `count and target` (2.5).
- **Rows:** one per **completed** trial (click count > 0). A trial cut short by a timeout or by quitting is left out, even if its choice was made.
- **Columns:**
  - trial number (from 1);
  - choice: the operator's label, or `1`/`2` if the label is empty; the column is as wide as the longest label;
  - click count (labelled "PR Value", equal to the target);
  - rate in clicks per second;
  - latency in seconds.

  Rate and latency have two decimals. Latency is measured precisely and only rounded for display.
- **Averages:** the two average lines are written only if at least one trial was completed. Each is the mean over completed trials.
- **Break point:** the highest click count among that option's completed trials, or 0 if the option was never completed.

### 3.3 CSV

One header row, then one row per completed trial:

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

## 4. Windows, quitting and menus

- **Trial window:**
  - It's fixed at 1000 × 700 and can be moved, but not minimized.
  - While a session is running it can't be closed (close button or ⌘W). After the session it can.
- **Closing the last window quits the app:** before a session that's the setup window, afterwards the trial window.
- **Quitting during a session** (⌘Q or the menu) asks first: "A session is in progress."
  - **Continue Session**, the default button, carries on.
  - **End Session and Quit** ends the session early and saves the results so far (completed trials only; `Ended by: stopped early (the app was quit)`). It then opens the report and quits.
- **Menus:** the menu bar has the standard Xcode template menus. None are hooked up to app-specific actions; Quit is the only one that matters.

## 5. Differences from the 2011 app

SelfAdmin2 keeps the 2011 app's setup flow, trial flow and report, apart from these changes. The 2011 behaviour and its defects are in [`SelfAdmin/SPEC.md`](SelfAdmin/SPEC.md).

**Fixes**
- The session ends for good at the timeout: later clicks and choices are ignored (#1).
- Results files are never overwritten (#2).
- Write errors are reported, with a chance to save somewhere else (#3).
- Quitting mid-session asks first and saves partial results (#5).
- The final images show choices earned, not the break point (#6).
- Latency is precise, with a true average (#7).
- The typos are fixed (#8).
- The subject can't close or minimize the trial window mid-session, and closing the last window quits (#13).

**New features**
- Default and remembered Ratio Values (1.2, 1.4).
- Optional click counter (2.5).
- A chosen results folder (3.1).
- A CSV alongside the report (3.3).
- An `Ended by:` line, and labels instead of 1/2 in the report (3.2).

**Other changes**
- No printing: the report opens in the default text app instead.
- Results are UTF-8 (2011: UTF-16) and saved to a results folder rather than next to the app.
- Placeholder images are bundled, and an `images/` folder next to the app overrides them.
- The Ratio Value column is wide enough for its header.
- Builds for macOS 13+ (Apple silicon and Intel) with ARC.
