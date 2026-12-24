"""UI settings, loaded by Robot Framework as a variable file.

Only the names in __all__ become Robot variables.
"""

import os
import sys
from pathlib import Path

from robot.api.types import Secret

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "libraries"))

from env import require  # noqa: E402

__all__ = [
    "UI_BASE_URL",
    "UI_USERNAME",
    "UI_LOCKED_USERNAME",
    "UI_PASSWORD",
    "HEADLESS",
    "TIMEOUT",
]

UI_BASE_URL = require("UI_BASE_URL")
UI_USERNAME = require("UI_USERNAME")
UI_LOCKED_USERNAME = require("UI_LOCKED_USERNAME")
# Secret keeps the value out of Robot's logs, even at TRACE level.
UI_PASSWORD = Secret(require("UI_PASSWORD"))
HEADLESS = os.getenv("HEADLESS", "false").strip().lower() == "true"
TIMEOUT = 10  # seconds for each explicit wait
