# Momo Habits

The words this project uses for habits and how they are tracked.

## Language

**Check-in**:
A record that a habit was done on a given day.
_Avoid_: Completion, entry, log

**Check** / **Uncheck**:
To add or remove a **Check-in** for a day.
_Avoid_: Complete, tick, undo

**Target**:
How often a habit should be done, written as X times per N days.
_Avoid_: Goal, frequency

**Window**:
The N days in a **Target**. It can start on any day and never follows the calendar week.
_Avoid_: Period, week

**Checked day**:
A day with a **Check-in**. For a **Parent**, a check-in on one of its **Sub-habits** counts too.
_Avoid_: Completed day, done day

**Covered**:
Said of a day that counts as on track. When X check-ins fall within one **Window**, they cover the N days starting at the first of them. A **Parent** whose target is the sum of its **Sub-habits**' targets is also covered on a day when every sub-habit with a target is.
_Avoid_: Satisfied, credited

**Auto day**:
A **Covered** day that isn't a **Checked day**, shown in light green.
_Avoid_: Free day, implied check

**Empty day**:
A day that is neither a **Checked day** nor an **Auto day**. It may still turn into an auto day after later check-ins.
_Avoid_: Blank, failed day

**Streak**:
The number of days in a row that are each a **Checked day** or an **Auto day**.
_Avoid_: Chain, run

**Strength score**:
A number from 0 to 100 that estimates how established a habit is.
_Avoid_: Habit strength, percentage, rating

**Due**:
Still needed today: the habit isn't checked today and its target isn't met yet. A **Parent** is never due; its **Sub-habits** can be.
_Avoid_: Overdue, pending

**Archive**:
To take a habit off the grid while keeping its history.
_Avoid_: Hide, remove, delete

**Parent**:
A habit that has one or more **Sub-habits** linked to it.
_Avoid_: Group, category

**Sub-habit**:
A full habit linked to one **Parent**. "Child" is fine as a short form.
_Avoid_: Subtask

**Direct check**:
A **Check-in** made on a **Parent** itself, not through a **Sub-habit**.
_Avoid_: Generic check, own check

**Copied check-in**:
A **Check-in** saved on a **Parent** to keep the history of a **Sub-habit** that was deleted.
_Avoid_: Moved check-in, inherited check-in
