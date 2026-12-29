# Decision: save the dates when targets and sub-habits change

## Background

In Momo Habits, each habit can have a target, such as "run 4 times per 7 days". A habit can also be a sub-habit of a bigger one, such as Running inside Fitness.

The app saves check-ins, the days you did a habit. It doesn't save streaks or scores. It calculates them from the check-ins and the target each time.

## Problem

Targets and sub-habits change over time, and a calculation that only knows the latest values gets the past wrong.

For example, you run 4 times a week for a year, then raise your target to 5. The app would now judge the whole year against 5, and your year-long streak would disappear. In the same way, moving Running out of Fitness would remove a year of runs from Fitness's history.

## Decision

We save the dates along with each change:

- **Targets:** the date each target started. For example, 4 per 7 days from January 1, then 5 per 7 days from December 29.
- **Sub-habits:** the dates a sub-habit joined and left its parent. For example, Running was in Fitness from January 1 to June 30.

Each day is then judged by the target and sub-habits it had at the time. The user can still choose to apply a change to the past.

## Other options we considered

- **Save only the latest values.** This is simpler, but it causes the problem above, and dates we don't save can't be recovered later.
- **Copy Running's check-ins into Fitness when it leaves.** Each check-in would then exist twice, and correcting one wouldn't correct the other. We do this only when Running is deleted for good, because then there is no original left.

## Cost

The calculations are more complex, because they have to look up the right target and sub-habits for each day.
