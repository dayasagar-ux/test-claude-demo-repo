# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 1. Overview

A practice project for building a reusable test automation environment:

- **Robot Framework** is the only test runner.
- **Python Selenium WebDriver** drives the browser for UI tests against `saucedemo.com`.
- **Python Requests** drives API tests against `jsonplaceholder.typicode.com`.
- A second target, `automationexercise.com`, has its own UI and API suites (`SELENIUM_SUITE.md`, `API_SUITE.md`).

Pytest and Playwright are not used. Do not add them. There is no build or lint setup.

## 2. Architecture

Tests call keywords, keywords pass named locators to the libraries, and the libraries talk to the browser or API. Settings come from `.env`. A changed selector is edited in `resources/locators.py` only.

Three folders, without sub-folders. Do not add one unless the project outgrows this.

```
tests/users.robot                API tests
tests/login.robot                valid login, wrong password, locked-out user
tests/cart.robot                 add a product to the cart
tests/sorting.robot              sort products by price
resources/common_keywords.robot  browser setup and teardown, page title check
resources/login_keywords.robot   login steps and login checks
resources/shop_keywords.robot    products and cart steps and checks
resources/locators.py            every page locator
resources/settings.py            Robot variable file for UI settings
libraries/BrowserLibrary.py      Selenium keywords; the only file that imports Selenium
libraries/api_client.py          Requests keywords
libraries/env.py                 loads .env; require() fails clearly on a missing value

AutomationExercise
tests/ae_api.robot                        API tests, TC_00 to TC_19
tests/ae_ui.robot                         UI tests, TC_20 to TC_39
resources/ae_account_keywords.robot       response checks and temporary accounts
resources/ae_shop_keywords.robot          page steps and checks
resources/ae_settings.py                  Robot variable file, including blocked URLs
resources/ae_test_data.py                 made-up test data
libraries/ae_api_client.py                Requests keywords
SELENIUM_SUITE.md, API_SUITE.md           suite documentation
```

New AutomationExercise files take an `ae_` prefix and new locators an `AE_` prefix. A repeated name in `locators.py` silently overwrites the earlier one.

## 3. Setup

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
```

Then fill in `.env`:

| Name | Meaning |
|---|---|
| `UI_BASE_URL` | Login page URL |
| `UI_USERNAME` | Valid account |
| `UI_LOCKED_USERNAME` | Locked-out account |
| `UI_PASSWORD` | Password for both accounts |
| `API_BASE_URL` | API root, without a trailing slash |
| `AE_BASE_URL` | AutomationExercise site address |
| `AE_PASSWORD` | Password given to temporary accounts; any value |
| `HEADLESS` | `true` hides the browser; default is `false` |

A variable already set in the shell wins over `.env`. The `UI_` prefix matters: Windows already defines `USERNAME`.

## 4. Running tests

```
robot --outputdir results tests
robot --outputdir results tests/login.robot
robot --outputdir results --test "Valid User Can Log In" tests
robot --outputdir results --include smoke tests
robot --outputdir results --include api tests
```

The `ae`, `ui`, `api` and `smoke` tags are on AutomationExercise tests only. A full run includes them: it creates and deletes accounts, places a dummy order, and sends a real contact message and subscription to the public site.

Without `--outputdir`, reports are written to the current folder.

The browser is visible by default. To hide it, use any one of:

- `HEADLESS=true` in `.env`
- `$env:HEADLESS = 'true'` in PowerShell
- `robot --variable HEADLESS:true tests/`

Claude may run tests headless. Set it for that run only and leave `.env` as it is.

## 5. Browser behavior

- `Open Browser Session` starts Chrome. Selenium Manager finds or downloads a matching ChromeDriver, and Chrome's password popups are switched off.
- Selenium 4 has no `options.headless` property. Headless mode is the `--headless=new` argument.
- `BrowserLibrary` has `ROBOT_LIBRARY_SCOPE = "GLOBAL"` and holds one WebDriver. Opening a second session raises an error.
- Every action and read uses an explicit wait (`TIMEOUT` in `resources/settings.py`). Do not add `sleep`; the only exception is the viewing pause below. A timeout fails with the locator and the current URL.
- AutomationExercise UI tests pause 2 seconds per step, outline the element in use and load product pictures, so a person can watch (`AE_STEP_DELAY`, default 2). Set `AE_STEP_DELAY` to 1 for a quicker run; the Stop hook uses 1.
- AutomationExercise tests never load ads and use `page_load=eager`. With the delay at 0 they also skip product pictures (`AE_BLOCKED_URLS`), because the site serves them too slowly, so fast runs do not detect broken images.
- Each UI test gets a new browser and does its own login where it needs one, so any test can run alone. The teardown saves a screenshot on failure and quits Chrome even if the screenshot fails.

## 6. Coding standards

- Put assertions in `.robot` files, using Robot's `Should ...` keywords. Libraries only act and read.
- Test files hold test cases only. Keywords go in `resources/`.
- Locators are `id=<value>` or a CSS selector, and live only in `resources/locators.py`.
- Add new Selenium actions to `BrowserLibrary.py`. Its public methods become keywords (`input_into` -> `Input Into`); names starting with `_` are hidden. The class name must match the file name.
- API requests and URL handling belong in `libraries/api_client.py`, or `libraries/ae_api_client.py` for AutomationExercise.
- AutomationExercise answers HTTP 200 even for errors: check `responseCode` with `API Result Should Be`.
- A test that creates an account deletes it in its teardown (`Delete Temporary Account`).
- Never write URLs or accounts in tests or code; add them to `.env` and `.env.example`.
- Pass passwords as `Secret` values (see `resources/settings.py`). Keep the `selenium` logger at `INFO`, or `--loglevel DEBUG` writes typed passwords into `output.xml`.

## Test documentation and checks

- Every test case has a `[Documentation]` block. The required format is in `.claude/skills/project-standards/SKILL.md`.
- `.claude/hooks/check_project.py` is a Stop hook (registered in `.claude/settings.json`). When code has changed, it checks syntax, test documentation and coding standards, then runs the `sanity` tests headless.
- Run it by hand: `.venv\Scripts\python.exe .claude\hooks\check_project.py --force`

## Notes for Claude

- Before running tests, clear the variable with `$env:PYTHONIOENCODING = $null` (PowerShell) or `unset PYTHONIOENCODING` (Bash).
  The value `utf-8:surrogateescape` in Claude's shell made Robot Framework crash.

## Working agreements

- Explain each step before executing it.
- Do not modify files without approval.
- `git add`, `git commit` and `git push` are the user's job. Claude does not run them, directly or through a script such as `push_to_github.ps1`.
- Claude does not delete files with `rm`, `del` or `Remove-Item`. `.claude/settings.local.json` denies these and the Git commands above.
- Explain the architecture, not just the generated files.
