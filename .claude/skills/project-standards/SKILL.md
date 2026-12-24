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

## Before finishing

- No duplicate logic, locators or documentation was introduced.
- The relevant tests were run and pass.
- `CLAUDE.md` still matches the project. Document only what exists.
