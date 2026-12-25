"""AutomationExercise settings, loaded by Robot Framework as a variable file.

HEADLESS comes from settings.py, so both UI suites share one switch.
"""

import os
import sys
from pathlib import Path

from robot.api.types import Secret

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "libraries"))

from env import require  # noqa: E402

__all__ = ["AE_BASE_URL", "AE_PASSWORD", "AE_TIMEOUT", "AE_BLOCKED_URLS", "AE_STEP_DELAY"]

AE_BASE_URL = require("AE_BASE_URL")
AE_PASSWORD = Secret(require("AE_PASSWORD"))
AE_TIMEOUT = 20  # seconds; this public site is slower than saucedemo
# Above 0, the UI tests pause at each step and load product pictures, for watching.
# Set AE_STEP_DELAY to 1 for a quicker run that can still be watched.
AE_STEP_DELAY = float(os.getenv("AE_STEP_DELAY", "2"))
# Not loaded by the UI tests: ads can cover elements, and the site serves product
# pictures so slowly that page loads time out. No test checks images.
AE_BLOCKED_URLS = [
    "*googlesyndication.com*",
    "*doubleclick.net*",
    "*googleadservices.com*",
    "*adtrafficquality.google*",
    "*/get_product_picture/*",
]
