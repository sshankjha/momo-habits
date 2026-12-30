# Momo Habits

Local-first iPhone habit tracker. SwiftUI and SwiftData, iOS 26 minimum, iPhone only.

Read `docs/requirements.md` before changing how habits behave. If it is unclear or conflicts with the task, ask instead of guessing.

## Code rules

- Follow Apple's Human Interface Guidelines. Use system components, fonts and colors first.
- Avoid force-unwraps.
- Put all user-facing text in the String Catalog.
- Never show state by color alone. Support Dynamic Type and Reduce Motion.

## Habit logic

- Compute auto days from real check-ins. Never store them.

## Tests

- Cover every new or changed line of logic with unit tests, including edge cases. View layout is the exception.
- Add integration tests when a change affects how parts work together, such as saving, loading and calculating.
- Add a regression test with every bug fix. It must fail without the fix.

## Docs

- Code must match `docs/requirements.md` and `docs/adr/`. In a review, report any conflict and say which side looks wrong.
- When a change alters behavior, update the docs in the same pull request.
- Use the words in `GLOSSARY.md` for names in code and for text in the app.

## Pull requests

- Run `/run-pr-agents` before opening a pull request, and fix what blocks.
- Fill in every part of `.github/pull_request_template.md`. The engineering reviewer checks the code against it.
- Mention every important change in the description. It becomes the commit message on `main`.

## Licensing

- Never copy code from Loop Habit Tracker. It is GPL-3.0 and this repo is Apache 2.0.
