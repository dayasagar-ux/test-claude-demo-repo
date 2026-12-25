"""Keywords for the AutomationExercise API (https://automationexercise.com/api_list).

The server answers HTTP 200 even for errors. The real result is "responseCode"
in the JSON body. Request bodies are form encoded.
"""

import sys
from pathlib import Path

import requests
from robot.api.types import Secret

sys.path.insert(0, str(Path(__file__).resolve().parent))

from env import require  # noqa: E402

BASE_URL = require("AE_BASE_URL").rstrip("/") + "/api"
TIMEOUT = 30  # seconds


# Products and brands

def get_products_list():
    return _send("GET", "productsList")


def post_to_products_list():
    return _send("POST", "productsList")


def get_brands_list():
    return _send("GET", "brandsList")


def put_to_brands_list():
    return _send("PUT", "brandsList")


def search_product(term: str | None = None):
    """Without a term, the search_product parameter is left out."""
    return _send("POST", "searchProduct", data={"search_product": term})


# Login

def verify_login(email: str | None = None, password: str | Secret | None = None):
    """An argument that is not given is left out of the request."""
    return _send("POST", "verifyLogin", data={"email": email, "password": password})


def delete_verify_login():
    return _send("DELETE", "verifyLogin")


# Accounts

def create_ae_account(profile: dict, password: str | Secret):
    return _send("POST", "createAccount", data={**profile, "password": password})


def update_ae_account(profile: dict, password: str | Secret):
    return _send("PUT", "updateAccount", data={**profile, "password": password})


def delete_ae_account(email: str, password: str | Secret):
    return _send("DELETE", "deleteAccount", data={"email": email, "password": password})


def get_account_by_email(email: str):
    return _send("GET", "getUserDetailByEmail", params={"email": email})


def _send(method, path, data=None, params=None):
    if data is not None:
        # requests leaves out fields whose value is None.
        data = {k: v.value if isinstance(v, Secret) else v for k, v in data.items()}
    return requests.request(
        method, f"{BASE_URL}/{path}", data=data, params=params, timeout=TIMEOUT
    )
