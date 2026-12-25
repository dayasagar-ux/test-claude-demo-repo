# API Suite: AutomationExercise

## Purpose

Checks the APIs published at <https://automationexercise.com/api_list> without a browser.

## Coverage

Products, brands, search, login check and the account lifecycle: 20 tests, TC_00 to TC_19.

| Endpoint (under `/api`) | Methods used |
|---|---|
| `productsList` | GET, POST (refused) |
| `brandsList` | GET, PUT (refused) |
| `searchProduct` | POST |
| `verifyLogin` | POST, DELETE (refused) |
| `createAccount` | POST |
| `updateAccount` | PUT |
| `deleteAccount` | DELETE |
| `getUserDetailByEmail` | GET |

## Technology

Robot Framework, Requests, python-dotenv.

## Architecture

```
tests/ae_api.robot                    test cases
  resources/ae_account_keywords.robot response checks, temporary accounts
    resources/ae_settings.py          values from .env
    resources/ae_test_data.py         made-up data
      libraries/ae_api_client.py      one function per operation
      libraries/env.py                reads .env
```

`ae_api_client.py` has one private `_send` function and one public function per operation. Robot turns each public function into a keyword. To add an endpoint, add one function.

## Validation strategy

The server answers **HTTP 200 even for errors**, with content type `text/html`. The real result is `responseCode` in the JSON body. `API Result Should Be` checks:

1. HTTP status 200.
2. `responseCode`.
3. `message`, when one is given.

It returns the body, and the test then checks structure or data.

No custom headers are sent. Request bodies are form encoded.

## Test cases

| ID | Test | Request | Priority | Type | `responseCode` and checks |
|---|---|---|---|---|---|
| TC_00 | Products List Has The Expected Structure | GET productsList | P1 | Positive | 200; each product has id, name, price, brand, category |
| TC_01 | Products List Data Is Sound | GET productsList | P2 | Positive | 200; unique ids, `Rs. N` prices, product 1 is Blue Top |
| TC_02 | Products List Rejects Post | POST productsList | P2 | Negative | 405, method not supported |
| TC_03 | Brands List Has The Expected Structure | GET brandsList | P1 | Positive | 200; ids and names, includes Polo |
| TC_04 | Brands List Rejects Put | PUT brandsList | P2 | Negative | 405, method not supported |
| TC_05 | Search Returns Matching Products | POST searchProduct `top` | P1 | Positive | 200; includes Blue Top, all from the catalog |
| TC_06 | Search Without A Match Returns No Products | POST searchProduct | P3 | Negative | 200; empty list |
| TC_07 | Search Without The Parameter Is Rejected | POST searchProduct, no body | P2 | Negative | 400, parameter missing |
| TC_08 | New Account Can Be Created | POST createAccount | P1 | Positive | 201, "User created!" |
| TC_09 | Duplicate Account Is Refused | POST createAccount | P1 | Negative | 400, "Email already exists!" |
| TC_10 | Account Without Email Is Refused | POST createAccount | P2 | Negative | 400, email missing |
| TC_11 | Valid Login Is Verified | POST verifyLogin | P1 | Positive | 200, "User exists!" |
| TC_12 | Wrong Password Is Not Verified | POST verifyLogin | P1 | Negative | 404, "User not found!" |
| TC_13 | Login Check Without Email Is Rejected | POST verifyLogin | P2 | Negative | 400, parameter missing |
| TC_14 | Login Check Rejects Delete | DELETE verifyLogin | P3 | Negative | 405, method not supported |
| TC_15 | Account Details Match What Was Sent | GET getUserDetailByEmail | P1 | Positive | 200; fields match |
| TC_16 | Unknown Account Has No Details | GET getUserDetailByEmail | P2 | Negative | 404, account not found |
| TC_17 | Account Update Is Saved | PUT updateAccount | P1 | Positive | 200; the new city is returned |
| TC_18 | Deleted Account Cannot Log In | DELETE deleteAccount | P1 | Positive | 200, then login gives 404 |
| TC_19 | Delete With Wrong Password Keeps The Account | DELETE deleteAccount | P1 | Negative | 404, then login still works |

The details response renames `birth_date`, `firstname` and `lastname` to `birth_day`, `first_name` and `last_name`, and omits `mobile_number`.

## Test data

The profile is in `resources/ae_test_data.py`. Each account gets a unique `example.com` email, and the teardown deletes it, also when the test fails.

## Configuration

Set `AE_BASE_URL` (site address, without `/api`) and `AE_PASSWORD` in `.env`. The request timeout is in `libraries/ae_api_client.py`.

## Install and run

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env

robot --outputdir results tests/ae_api.robot
robot --outputdir results --test "TC_11*" tests/ae_api.robot
robot --outputdir results --include smoke tests/ae_api.robot
```

Tags: `ae`, `api`, and `smoke` for the priority 1 tests.

## Reports and logs

See `results/report.html` and `results/log.html`. Passwords are passed as `Secret` values, which Robot does not print.

## Troubleshooting

| Symptom | Cause and action |
|---|---|
| `AE_BASE_URL is not set` | Add it to `.env` |
| `JSONDecodeError` | The site sent an HTML page, for example when overloaded. Run again later |
| A request times out | The site is slow. Run again later |
| `Account ... was not deleted` | Delete it by hand with the `deleteAccount` API |
