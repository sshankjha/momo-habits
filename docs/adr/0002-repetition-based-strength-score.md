# Decision: base the strength score on repetitions

## Background

Each habit with a target has a strength score from 0 to 100. It estimates how established the habit is. The app calculates it from the habit's check-ins, the days you did it.

## Problem

There is no standard way to calculate such a score. A simple percentage of days on target is easy to explain, but it doesn't match how habits form. Research finds that early repetitions strengthen a habit the most, and later ones add less ([Lally et al., 2010](https://onlinelibrary.wiley.com/doi/abs/10.1002/ejsp.674)).

## Decision

The score goes up on each day with a check-in and down on each missed day:

- **Day with a check-in:** closes part of the gap to 100, so the score rises quickly at first and then slows down. A parent with two check-ins on one day still goes up once, because the score is about showing up regularly.
- **Rest day covered by the target:** no change.
- **Missed day:** the score drops a little. Missing a whole window costs about half of what meeting the target gains, spread over the days of the window.

Check-ins count for more on habits done less often. Otherwise a weekly habit would need about 8 months to reach 80, instead of about 3.

The formula is in the [requirements](../requirements.md). Its shape is adapted from the habit model in [Zhang et al.](https://arxiv.org/pdf/2101.01637) The speeds and the boost for less frequent habits are our own.

## Other options we considered

- **Percentage of days on target in the last 30 days.** It ignores how habits grow, and it jumps when an old day drops out of the 30.
- **Running average of days on target.** It is too harsh on partial effort. We simulated someone who plans 4 runs a week and always does 3. At the same speed, this option settles near 43, and the chosen formula near 73.
- **S-curve.** Early days would count the least, which is the opposite of the research.
- **Difficulty setting for each habit.** It is closer to real life, but it relies on a guess and makes scores hard to compare. It can be added later.

## Cost

The score is an estimate, not a measurement. We set the speed so a perfect daily habit reaches 95 in about 66 days, a typical figure in the research. Studies disagree on how fast habits fade, so dropping at half the speed is our own choice.
