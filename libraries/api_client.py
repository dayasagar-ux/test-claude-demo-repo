"""Keywords for the JSONPlaceholder practice API.

Robot Framework turns each function into a keyword: get_user -> Get User.
"""

import sys
from pathlib import Path

import requests

sys.path.insert(0, str(Path(__file__).resolve().parent))

from env import require  # noqa: E402

BASE_URL = require("API_BASE_URL")
TIMEOUT = 10  # seconds; without it a request can wait forever


def get_users():
    return requests.get(f"{BASE_URL}/users", timeout=TIMEOUT)


def get_user(user_id):
    return requests.get(f"{BASE_URL}/users/{user_id}", timeout=TIMEOUT)


def create_user(name, username):
    # This practice API answers as if it saved the user, but stores nothing.
    payload = {"name": name, "username": username}
    return requests.post(f"{BASE_URL}/users", json=payload, timeout=TIMEOUT)
