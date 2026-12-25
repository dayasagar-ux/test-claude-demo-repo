---
name: project-standards
description: Enforces reusable code, consistent naming conventions, clean architecture, and maintainability across Robot Framework and Python Selenium automation. Use whenever creating, modifying, reviewing, or refactoring project code.
---

# Project Standards

The layout, architecture and coding standards are in `CLAUDE.md`. Follow them; this skill adds how to work and how to name things.

## Before changing code

- Search the existing keywords, methods and resource files, and reuse or extend them.
- Check what depends on the code you are changing.
- Make the smallest change that works. Do not rewrite working code without a clear reason.
- Do not add classes, methods, abstractions or folders that are not needed.

## Naming

- Python follows PEP 8. A Robot Framework library class is the exception for module names: the file is named like the class (`BrowserLibrary.py`).
- Locator constants: `UPPER_SNAKE_CASE`, grouped by page.
- Resource files: descriptive `snake_case`.
- Keywords and test cases: meaningful Title Case that describes the step or scenario. No abbreviations.

## Test case documentation

Every test case in `tests/*.robot`, new or changed, has a `[Documentation]` with these sections in this order. Robot shows it in `log.html` and `report.html`.

```
    [Documentation]    *Purpose:* What the test proves, in one sentence.
    ...
    ...    *Preconditions:* Accounts or state needed, and how they are cleaned up.
    ...
    ...    *Test data:* Actual values: product names, prices, quantities, search words.
    ...
    ...    *Steps:*
    ...    - 1. First user action or request
    ...    - 2. Next one
    ...
    ...    *Expected result:*
    ...    - What is checked, with the exact message or value
    ...
    ...    *Priority:* P1, *Type:* Positive
```

- Write for a reader who has not seen the code: name what is created, selected, added and checked.
- The documentation must match the keywords. Change both together.
- AutomationExercise tests are named `TC_<number> <Title>`; use the next free number.
- Add the `sanity` tag only to quick tests that create no data.

## Before finishing

- No duplicate logic, locators or documentation was introduced.
- The relevant tests were run and pass.
- `python .claude/hooks/check_project.py --force` passes.
- `CLAUDE.md` still matches the project. Document only what exists.
