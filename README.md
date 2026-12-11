AllInOne

A single-window Windows desktop tool that combines a task reminder, a daily planner, a video idea tracker, and a scientific calculator with a built-in quiz mode. Written in AutoIt3, shipped as one `.au3` file, no installation and no external dependencies.

The interface is available in Traditional Chinese, English, and Japanese, and the language can be switched at runtime without touching any saved data.

---

## Overview

AllInOne puts four small utilities that are usually scattered across separate apps into one window with a left sidebar. Everything is stored in plain INI files next to the executable, so the whole thing is portable: copy the folder to a USB drive and your data comes with it.

Design principles:

- One source file, no DLLs, no network access, no registry writes, no administrator rights.
- All data is human-readable text; you can open the INI files in Notepad at any time.
- The interface text lives in three language tables in the source, so translating or extending a language is a data change, not a logic change.
- The reminder data file keeps the exact structure used by the earlier Reminder tool, so existing task files keep working after an upgrade.

---

## Main features

| Module | What it does |
| --- | --- |
| Tasks | Add a task with an optional `HH:MM` reminder time. A system tray notification fires when the time arrives. Status is tracked as pending, notified, or missed. |
| Planner | Record what you plan to do today, with a date, a time, and a description. Entries are sorted by date and time, and can be toggled between done and not done. |
| Videos | Keep one title record per video: the working title, a production status, and a free-form idea box describing how you thought of it and how you intend to build it. |
| Calculator | Full expression calculator with a live preview, a function keypad, a numeric keypad, degree/radian switching, and keyboard input. |
| Quiz | Generates arithmetic and function questions, grades them, and prints a per-question report. |
| Settings | Switches the interface language between Traditional Chinese, English, and Japanese. |

Other behaviour:

- Single instance: launching a second copy brings a message instead of opening a second window.
- `F11` toggles a borderless fullscreen mode.
- The tray icon tooltip shows the application name.
- On startup, tasks whose reminder time already passed earlier today (within the last 12 hours) are marked as missed instead of firing a late notification.

---

## Calculator

The calculator evaluates a full expression rather than chaining single operations, so operator precedence works the way it does in mathematics.

- Operators: `+` `-` `*` `/` `^` (power, right associative) `!` (factorial, postfix) `%` (percent, postfix).
- Grouping: parentheses, nested to any depth.
- Constants: `pi`, `e`.
- Percent behaves relatively after `+` and `-`, so `200 + 10%` gives `220`, while `200 * 10%` gives `20`.
- Unary minus and plus are supported, including before parentheses.
- A live preview updates the result area on every keystroke; pressing `=` or `Enter` commits the result.
- The `±` key wraps the whole current expression in a negation instead of flipping a single digit.
- Degree / radian mode is toggled by the `DEG` key on the function row and is reflected in the key label.
- Results are trimmed to at most ten decimal places with trailing zeros removed; integers are shown as integers.
- Errors are reported in the current interface language instead of failing silently: division by zero, unpaired parentheses, unknown characters, out-of-range values, undefined `tan` at 90 degrees, domain errors for `asin`, `acos`, `sqrt`, `ln`, `log`, invalid factorial input, and incomplete expressions.

## Function calculation

The following functions are available from the function row or by typing them directly:

| Function | Meaning | Notes |
| --- | --- | --- |
| `sin(x)` `cos(x)` `tan(x)` | Trigonometric functions | Use the current angle mode; `tan` at 90 degrees plus any multiple of 180 is rejected |
| `asin(x)` `acos(x)` | Inverse trigonometric functions | Argument must be within -1 to 1; result follows the current angle mode |
| `atan(x)` | Inverse tangent | Result follows the current angle mode |
| `sqrt(x)` | Square root | Negative arguments are rejected |
| `abs(x)` | Absolute value | |
| `ln(x)` | Natural logarithm | Argument must be greater than 0 |
| `log(x)` | Base-10 logarithm | Argument must be greater than 0 |
| `exp(x)` | e raised to the power of x | |
| `pow(a, b)` | a to the power of b | Two arguments separated by a comma |
| `fact(x)` | Factorial | Non-negative integers only, up to 170 |

`^` and `!` also work as operators, so `2^8` and `5!` are valid expressions.

---

## Quiz and scoring

The quiz generates a fresh set of questions each time it starts.

- Question count: 5, 10, or 20, chosen before the run.
- Question mix: about seven out of ten questions are arithmetic (addition, subtraction, exact division, multiplication combined with addition or subtraction, and parenthesised expressions); the rest are function questions such as `sin(30°)`, `√49`, `log(100)`, `5!`, or `2^8`.
- Function questions are always generated and graded in degree mode, and the question text carries a degree sign so there is no ambiguity.
- The correct answer for every question is computed by the same evaluator the calculator uses, so the question and the expected answer can never disagree.
- An answer is accepted if it is within a relative tolerance of `1e-6`, which means `0.5`, `.5`, and `1/2` are all accepted for the same question.
- Score equals the percentage of correct answers. Grade bands: 90 and above is 優 / Excellent, 75 and above is 良 / Good, 60 and above is 及格 / Pass, below 60 is 待加強 / Needs work.
- When the last question is submitted, a report is printed listing total questions, correct count, wrong count, accuracy, score, grade, and a per-question line showing the question, your answer, and the correct answer where you were wrong.
- Unanswered questions are marked as such in the report rather than counted as wrong answers with a blank value.

---

## Runtime requirements

To run the compiled executable:

- Windows 7, 8.1, 10, or 11 (32-bit or 64-bit).
- No installation, no runtime libraries, no administrator rights.
- Write permission in the folder that holds the executable, because the four INI data files are created next to it.

To run the source file directly, you additionally need AutoIt3 installed (see the next section).

---

## AutoIt3 development environment

The project is developed and tested with:

- AutoIt v3.3.18.0 (the full installer, which includes `AutoIt3.exe`, `Au3Check.exe`, and `Aut2Exe`).
- SciTE4AutoIt3 as the editor, which provides syntax highlighting, the syntax checker, and a build command.

Required includes, all part of the standard AutoIt3 installation:

```
GUIConstantsEx.au3
WindowsConstants.au3
ListViewConstants.au3
GuiListView.au3
EditConstants.au3
ButtonConstants.au3
StaticConstants.au3
FileConstants.au3
Misc.au3
WinAPISysWin.au3
WinAPISysInternals.au3
WinAPIConstants.au3
```

The script sets `Opt("MustDeclareVars", 1)`, so every variable must be declared before use. Keep that setting when editing, or subtle typos will turn into silent bugs.

Checking the source without running it:

```
"C:\Program Files (x86)\AutoIt3\Au3Check.exe" -w 4 AllInOne.au3
```

A clean result is `0 error(s), 0 warning(s)`.

---

## How to compile to exe

### From SciTE

1. Open `AllInOne.au3` in SciTE.
2. Press `F7`, or use `Tools > Build`.
3. `AllInOne.exe` appears in the same folder.

### From the command line

```
"C:\Program Files (x86)\AutoIt3\Aut2Exe\Aut2Exe.exe" /in AllInOne.au3 /out AllInOne.exe /comp 4
```

Notes:

- `/comp 4` enables maximum UPX compression. Use `/comp 0` if your antivirus is sensitive to packed executables.
- To build a 64-bit executable, use `Aut2exe_x64.exe` instead and add `/x64`.
- The output path defaults to the source folder; pass a different `/out` path if you want the build elsewhere.
- Because the data files are created next to the executable via `@ScriptDir`, keep the exe in its own folder rather than dropping it into a directory full of unrelated files.

---

## Usage instructions

The left sidebar holds five entries. The settings entry is pinned to the bottom of the sidebar.

### Tasks

1. Type the task name.
2. Optionally type a reminder time as `HH:MM` in 24-hour form. Full-width digits and full-width colons are converted automatically, so `０９：３０` is accepted. Leave it empty for a task without a reminder.
3. Click `Add task`. If the time already passed today, the task is stored as missed and no notification fires.
4. Select a row and click `Delete task` to remove it.

The list refreshes from the data file, so it always reflects what is actually stored. When a reminder time arrives, a tray notification appears in the lower-right corner; if several tasks fall due in the same check, they are merged into one notification instead of stacking up.

### Planner

1. Type a date as `YYYY-MM-DD`, `YYYY/MM/DD`, or `YYYYMMDD`. Leave it empty to use today.
2. Type a time as `HH:MM`.
3. Type what you plan to do.
4. Click `Add plan`. Rows are inserted in date and time order.
5. Select a row and use `Toggle done / not done`, or `Delete`.

### Videos

1. Type the video title.
2. Pick a status: idea, in production, finished, or published.
3. Write the idea box: how you thought of it, what you intend to do. Line breaks are preserved.
4. Click `Add title record`.
5. Select a row to read the full idea in the detail pane below the list.

### Calculator

1. Press the on-screen keys, or type on the keyboard. Digits, operators, parentheses, `pi`, and `e` are all accepted from the keyboard.
2. The result updates live as you type.
3. Press `=` or `Enter` to commit the result.
4. Press `C` to clear, the backspace key to delete one character, and `±` to negate the whole expression.
5. Press `DEG` to switch between degrees and radians; the key label changes to show the active mode.

Keyboard input only applies while the calculator view is active and the window has focus, so typing elsewhere on your desktop will not leak into the calculator.

### Quiz

1. Switch to the quiz sub-view with the `Quiz` button at the top of the calculator view.
2. Choose 5, 10, or 20 questions.
3. Click `Start quiz`.
4. Type your answer and press `Enter` or click `Submit`. Any expression the calculator understands is accepted, so `1/2` works as well as `0.5`.
5. After the last question, the report appears in the lower pane. Click `Start again` to generate a new set.

### Settings

Pick one of the three languages. The interface updates immediately and the choice is saved to `語言設定.ini`. Saved tasks, plans, and video records are not modified by a language change.

---

## File structure

File names are shown exactly as they appear on disk, which is why the four data files keep Chinese names; the description beside each one explains what it holds.

```
AllInOne/
├─ AllInOne.au3      Main source file (single file, all modules)
├─ AllInOne.exe      Compiled executable (produced by Aut2Exe)
├─ README.md         This document
├─ LICENSE           MIT license text
├─ 目標資料.ini      Task records (created automatically on first run)
├─ 行程資料.ini      Planner records (created automatically on first run)
├─ 視頻資料.ini      Video title records (created automatically on first run)
└─ 語言設定.ini      Interface language (created automatically on first run)
```

Data file layouts, for anyone who wants to edit them by hand or process them with another script:

`目標資料.ini` keeps the structure of the original Reminder tool and must not be restructured if you want old files to stay readable.

```
[設定]
NextID=4
[Task_1]
Name=Buy groceries
Time=09:30
Status=待提醒
```

`Status` takes one of `待提醒`, `已提醒`, `已錯過`.

`行程資料.ini`:

```
[設定]
NextID=2
[Plan_1]
Date=2026-12-10
Time=09:00
Name=Team meeting
Done=0
```

`Done` is `0` or `1`.

`視頻資料.ini`:

```
[設定]
NextID=2
[Video_1]
Title=First episode
Status=0
Date=2026-12-10
Idea=line one\nline two
```

`Status` is stored as an index from `0` to `3` so the record survives a language switch; `0` is idea, `1` in production, `2` finished, `3` published. Line breaks inside `Idea` are escaped as `\n`.

`語言設定.ini` is plain ASCII and holds only:

```
[設定]
Language=zh-TW
```

Accepted values are `zh-TW`, `en`, and `ja`. A missing file, unreadable file, or unknown value falls back to `zh-TW`.

The data INI files are written in the system ANSI code page, matching the original Reminder tool. Do not convert them to UTF-8 by hand; the program will not read them correctly.

---

## License

Released under the MIT License. See the `LICENSE` file for the full text.

Copyright (c) 2026 <copyright holder>

