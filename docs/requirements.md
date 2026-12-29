# Momo Habits requirements v0.1

## Vision

Momo Habits is a local-first iPhone habit tracker with a habit grid, flexible rolling-window targets, sub-habits and Home Screen widgets.

The app is about building habits, not chasing records. Streaks are shown on the detail screen, but the main number is the strength score, which estimates how established a habit is. The app’s numbers should follow what happens to a habit in real life: when you stop doing it, for any reason, it gets weaker. That includes being sick, going on vacation or archiving the habit.

## Platform and technical constraints

- iPhone only for v1; iPad is not planned; an Apple Watch app is optional and only if v1 turns out well.
- Minimum iOS 26. iOS 27-only APIs such as `reorderable()` need a fallback; keep a list of those spots.
- SwiftUI app with local storage; data layer designed so iCloud sync can be added later. Stored check-ins record their source (manual, copied or Apple Health) and a per-day count, so Health import and multiple check-ins per day are easier to add later.
- Light-green “auto” days are computed from real check-ins, never stored.
- Native iOS look, following the system light and dark mode. English for now, with all text in a String Catalog so other languages can be added later.

## Habits, targets and the rolling window

Every target is “X times per N days” over a rolling window, never a calendar week. Weekday scheduling is out of scope. A habit without sub-habits has one check-in per day, so its X can’t be higher than its N.

| Target | Meaning |
| --- | --- |
| Every day | 1 per 1 day |
| Every other day | 1 per 2 days |
| X per week | X per 7 days |
| X per N days | custom window |
| X per month | X per 30 days |
| No target | open-ended log, for example journaling; no auto days and no missed state |

**Auto days (light green).** When X check-ins fall within N days, they cover the N days counted from the first of them. Covered days without a check-in are auto days, and they can turn auto retroactively. For 4 per 7 days, check-ins on Monday, Tuesday, Thursday and Saturday cover Monday to Sunday. Coverage never reaches back before the first of those check-ins, so doing half the target can’t look complete. A habit with no check-ins has no auto days, and auto days are never shown for future days.

**Streak.** The number of days in a row that are checked or auto. Today never ends it. A past empty day ends it only once no future check-ins could turn that day into an auto day. Until then that day adds nothing, but the streak keeps counting the days after it. For example, with 4 per 7 days and a streak of 10 on Monday, you skip Tuesday and check Wednesday, Thursday and Friday. The streak shows 10, 11, 12 and then 14, because Friday’s check-in turns Tuesday auto. Habits with no target have no streak. Streaks appear on the habit detail screen, not on the grid.

**Changing a target.** The app asks whether the new target applies from today or to past days too, which replaces every earlier target. Each target is saved with the date it starts, and so is “no target”, so days before a change are still judged by the target they had. A habit’s first target also covers any earlier days you fill in. The new target applies from its first day, even partway through a window, and earlier check-ins still count toward it. For example, you raise 4 per 7 days to 5 on a Friday, after running on Monday, Tuesday and Thursday, and run again on Saturday. Monday to Thursday are covered by the old target. Friday stays empty until 5 runs fall within 7 days that include it, for example if you also run on Sunday. The app doesn’t ask if the habit has no check-ins.

**Strength score.** A number from 0 to 100, calculated from every check-in since the first one and never stored. It rises quickly at first and slows as it nears 100, which matches how habits form in [Lally et al. (2010)](https://onlinelibrary.wiley.com/doi/abs/10.1002/ejsp.674). The formula is adapted from the habit model in [Zhang et al.](https://arxiv.org/pdf/2101.01637)

With the score `s` from 0 to 1, a target of X per N days, and `boost = sqrt(N / X)`:

- **Day with a check-in:** `s = 1 - (1 - s) * (1 - 0.045)^boost`, once per day, even when a parent has several check-ins that day
- **Auto day:** no change
- **Empty day:** `s = s * (1 - 0.0225)^(boost * X / N)`, applied only once the day is over and can no longer turn auto, the same as for streaks

A perfect daily habit reaches 80 in about 5 weeks and 95 in about two months. The boost makes each check-in count for more when a habit is done less often, so a weekly habit reaches 80 in about 3 months. There is no per-habit speed setting. The two rates and the boost are our own choices, not values from the research, and we can tune them with real data.

Habits with no target have no score. The grid shows their total number of check-ins instead. When such a habit gets a target, the same question decides what happens to its past. With “past days too”, all its check-ins are judged by the new target. With “from today”, the streak and score start at 0 that day, and earlier check-ins stay on the grid and in the total. Recent ones still count toward the first window.

**Tapping a cell** checks it, and tapping again unchecks it. Past days can be edited. A new day starts at midnight in the phone’s current time zone. A check-in saves the calendar date, not a moment in time, so it stays on the same day when you travel.

**Habit properties:** name, color (fixed palette), emoji icon (system emoji keyboard), target. A reminder time is added in phase 5.

**Archive and delete.** Archiving takes a habit off the grid and keeps its history, and it can be brought back. The days it spent in the archive count like any other days, so days without a check-in lower the score and can end the streak. For example, a daily habit with a score of 80 comes back at about 40 after 30 days in the archive, by the strength score formula above. After bringing it back, you can still check those days if you did the habit. Deleting is only possible from the archived list, after a warning that says how many check-ins will be lost and that it can’t be undone. If the habit counted toward a parent, the app asks whether to keep those check-ins in the parent or delete them everywhere.

**Check-ins per day:** one per day in v1; the data model stores a count so a per-habit multiple-per-day setting can be added later. v1 habits are yes/no; numeric and duration habits (miles, minutes) come later.

**Due today:** a habit is due when today isn’t checked and the last N days, including today, hold fewer than X check-ins. Habits with no target are never due. A parent is never due: once a habit has sub-habits, only the sub-habits can be due, because they are what you plan to do. The to-do widget and reminders both use this rule.

## Sub-habits

A sub-habit is a full habit with its own history, streaks, strength score and detail screen, linked to a parent. Detaching it ends the link, and the sub-habit always keeps its own history.

- One level of nesting only: habits and sub-habits.
- No AND/OR rules. A parent’s target is either the sum of its children’s targets (Running 4 + Strength 2 = Fitness 6 per 7 days) or its own number. Every child uses the parent’s window.
- When a habit that already has a target gets its first child with a target, the app asks whether to use the sum or keep its own target. The choice can be changed later when editing the parent. A parent whose children have no targets uses its own.
- The sum for any day uses the children linked on that day and the targets they had then. Adding a child from today doesn’t change how the parent’s past is judged.
- When a parent uses the sum, a day is also covered if every child with a target is covered that day. Without this, a parent’s streak could end while all its children are on track, because each child’s days are counted from a different check-in. A parent with its own higher number doesn’t get this, because it needs the extra check-ins.
- A parent’s own target can be higher than the sum, but not lower. Higher leaves room for activities without their own sub-habit: with Running 4, Strength 2 and Fitness 8, cycling can count through direct checks on Fitness. If the sum grows past it, the parent uses the sum and the app says so. The chosen number is remembered and applies again if the sum drops back below it.
- Parent progress = the parent’s direct checks + each child’s check-ins from the days it was linked + any copied check-ins from deleted children. Two children on the same day count as two.
- A child’s check-ins are stored once, on the child. The parent’s cell is calculated: it shows as checked when that day has a direct check, a copied check-in or a check-in from a child linked on that day. Unchecking a child clears the parent’s cell unless something else still marks it.
- On a day when no child is checked, tapping the parent’s cell works like any other habit. The check is a direct check and counts toward the target.
- On a day when a child is checked, tapping the parent’s cell opens a menu that says which children marked it. It offers to add another activity (a direct check), or remove it if already added, and to uncheck each checked child. Nothing is unchecked without choosing it.
- A parent’s cell shows one plain check, even when the day has several check-ins. All of them still count toward the target.
- A parent can have direct checks, check-ins from its children, or both. Children without targets of their own are allowed.
- Drag and drop moves a sub-habit out to become independent, or onto a parent to become its child.
- A sub-habit can leave its parent by being moved out, archived or deleted. Its target and new check-ins stop counting there, and the app asks what happens to the parent’s past: keep the sub-habit’s check-ins or remove them.
- When the last sub-habit leaves, the parent becomes a habit with one check-in per day, so the app asks for a new target. It suggests the old number, but never more than one per day: 8 per 7 days becomes 7 per 7 days, and a sum of 6 stays 6. “No target” is also a choice.
- Each link saves its start and end dates. Keeping sets the end date, so later corrections to those days still reach the parent. Only when a sub-habit is deleted for good does keeping save copied check-ins on the parent.
- If a habit’s window differs from its new parent’s, the app asks for a new target in the parent’s window, with a suggested number filled in (10 per 30 days becomes 2 per 7 days).
- Moving a habit in asks whether to include its past check-ins or start from today. Starting from today means the parent ignores the child’s check-ins before the link’s start date. The app doesn’t ask if the habit has no check-ins.
- If a former child returns, it gets a new link. A check-in never counts twice for the same parent, even if links overlap.
- Archiving a parent asks each time whether to promote the children to top level or take them along.
- A parent’s detail charts show everything combined (direct checks plus children). Each child’s own screen shows its own numbers.

## Screens

**Main grid (home).** One row per habit, with as many day columns as fit the screen width plus today, and swipe for older days. Each row shows the emoji and name, then the day cells, then the strength score at the end. A habit with no target shows its total number of check-ins there instead, such as 40×. Sub-habit rows sit indented under their parent, expanded by default, with an arrow to collapse. Rows are reordered by drag and drop. Checked, auto and empty days differ by more than color (check, lighter check, blank).

**Habit detail.** A scrolling screen of cards: strength score line chart, history calendar (month grid), streaks, weekly and monthly totals as bar charts, day-of-week pattern, and overview numbers (score, change over the month and year, total check-ins).

**First run.** A short 2 or 3 screen tour that can be skipped, then a blank screen with an Add habit button. The app never suggests habits.

**Feel.** Haptics and a small animation on check. Reduce Motion is respected.

**Accessibility.** Baseline: native components, Dynamic Type, good contrast, state not conveyed by color alone.

## Widgets

Added in phase 4, after v1. Home Screen only and display-only: tapping opens the app. Interactivity (App Intents) can come later. Lock Screen, StandBy and Control Center are out for now.

- **Habit detail widget:** 3 or 4 of the detail charts for one habit, chosen per widget.
- **To-do widget:** a mini list of habits still due today.
- **Today dashboard widget:** all of today’s habits, with checked ones shown as done.

## Reminders

Added in phase 5, after v1. Smart reminders: a reminder is not sent when the habit is already done or covered for its window.

- A reminder time per habit, plus an optional daily digest listing what is still due.
- Notification actions: Done and Remind me later (snooze).
- iOS limits how many local notifications can be pending, so a small scheduler must recalculate them.

## Data, privacy and tips

- **Storage:** local only on the device for v1, covered by normal iPhone backups. iCloud sync is a later phase.
- **Export and import:** a JSON export and import (CSV optional) is part of the polish phase.
- **Telemetry:** no analytics and no network calls. Crash reports come only from Apple’s built-in tools, which need TestFlight or App Store builds; local debugging uses Xcode and device logs.
- **Apple Health (later):** both weekly mileage-style charts and auto-checking a habit (for example a run checks Running). Health data adds App Store privacy requirements.
- **Pricing:** the app is free with every feature. An optional in-app tip jar (small StoreKit purchases) arrives in a late phase; a Buy Me a Coffee link goes only in the GitHub README.

## Quality

- **Quality tooling:** unit tests for all logic, above all the habit logic (rolling window, auto days, sub-habit sums, score), integration tests for saving, loading and calculating together, a regression test with every bug fix, SwiftLint and a formatter, and GitHub Actions running build and tests on every push.

## Out of scope for v1

- iPad and Apple Watch
- Weekday scheduling
- Skipping a day
- Day notes
- A celebration when a target is met
- Numeric and duration habits, and multiple check-ins per day
- iCloud sync and Apple Health
- Widgets
- Reminders
- Export and import
- The first-run tour
- Custom day-rollover time

## Roadmap phases

Each phase leaves something usable. v1 is phases 1 to 3.

1. **Core:** adding, editing, archiving and deleting yes/no habits, targets, the rolling window and auto days, the strength score, the main grid.
2. **Details:** streaks and the habit detail screen with all charts.
3. **Sub-habits:** nesting, summed targets, drag and drop.
4. **Widgets:** the three Home Screen widgets.
5. **Polish:** smart reminders, export and import, the first-run tour, accessibility pass.
6. **Later:** tip jar (StoreKit), Apple Health charts and auto-check, multiple check-ins per day and numeric habits, interactive widgets, iCloud sync, optional Apple Watch.

## Open items

- [ ] Choose the detail-screen cards before designing phase 2.
- [ ] Confirm exact iOS 27 API details in Apple’s docs before relying on them (some came from third-party posts).
