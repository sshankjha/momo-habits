# Momo Habits

An iPhone habit tracker where small habits add up to bigger goals.

*In planning. Screenshots and build steps will come with the first version.*

## Why

**Big goals are made of smaller habits.** "Get fit" isn't one habit. It might be running and strength training. In Momo Habits, each one is a sub-habit with its own history, and every check-in also counts toward the parent goal:

```text
Fitness         6 times per 7 days
├── Running     4 times
└── Strength    2 times
```

**Many habits aren't daily.** If your goal is to run 4 times a week, a rest day shouldn't look like a failure. Momo Habits looks at a rolling 7 days, so you stay on track as long as you run often enough.

## What it will do

- Group sub-habits under a parent goal, and track both
- Support flexible targets like "4 times per 7 days"
- Show all your habits on one grid
- Show progress on your Home Screen with widgets
- Keep your data on your iPhone, with no account or tracking

## Planned technology

Swift, SwiftUI and SwiftData. It will require iOS 26 or later.

## How changes are reviewed

Three Claude reviewers [check every pull request](.github/workflows/review.yml) that isn't a draft:

- **First impression** reads the front page as a new visitor.
- **Engineering** looks for bugs, missing tests, needless complexity, private information and security problems, and checks that the code reaches the pull request's goal and matches its description.
- **Docs in sync** checks that the documents and the code agree.

To run them on your own changes first, use `/run-pr-agents` in Claude Code.

## More

- [Requirements and roadmap](docs/requirements.md)
- [Glossary](GLOSSARY.md)
- Questions or ideas? [Open an issue](https://github.com/sshankjha/momo-habits/issues).

## Credits

Made by [@sshankjha](https://github.com/sshankjha). Inspired by [Loop Habit Tracker](https://github.com/iSoron/uhabits) and [published habit research](docs/adr/0002-repetition-based-strength-score.md), with our own ideas and assumptions added.

Licensed under [Apache 2.0](LICENSE).
