# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Current state

A practice project for learning Claude Code. It is a git repository with one script, `hello_world.py`, and a small set of example API and UI tests. There is no build or lint setup.

Run the script with `python hello_world.py`.

## Test setup and commands

- Set up: `python -m venv .venv`, then `.venv\Scripts\python -m pip install -r requirements.txt`.
- Run all tests: `.venv\Scripts\python -m robot --outputdir results tests`
- Watch the browser: add `--variable HEADLESS:false`.
- UI tests use the installed Chrome: `New Browser    chromium    channel=chrome`.
  No Playwright browsers are downloaded.
- When Claude runs tests, first run
  `Remove-Item Env:PYTHONIOENCODING -ErrorAction SilentlyContinue`.
  The value `utf-8:surrogateescape` in Claude's shell made Robot Framework crash.

## Test layout

- `tests\api\`: API tests against `jsonplaceholder.typicode.com`.
- `tests\ui\`: browser tests against `saucedemo.com`.
- `resources\api_client.py`: Requests code exposed as Robot keywords. API URLs
  and request handling belong here, not in the `.robot` files.

## Goal and planned stack

Building a reusable Claude Code environment for software test automation:
API testing with Python Requests and dashboard testing with Playwright
(through the Robot Framework Browser library), run by Robot Framework.
Pytest is not used.

## Working agreements

- Explain each step before executing it.
- Do not modify files without approval.
- Explain the architecture, not just the generated files.
