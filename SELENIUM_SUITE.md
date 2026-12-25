# Selenium Suite: AutomationExercise

## Purpose

Checks the main shopping journeys of <https://automationexercise.com/>, a public practice site, in a real Chrome browser.

## Coverage

Registration, login and logout, product list and search, product details, category and brand filters, cart, checkout, payment, contact form and subscription: 20 tests, TC_20 to TC_39.

## Technology

Robot Framework (runner and assertions), Selenium WebDriver (browser), Requests (test accounts through the site's API), python-dotenv (settings).

## Architecture

```
tests/ae_ui.robot                     test cases
  resources/ae_shop_keywords.robot    page steps and checks
  resources/ae_account_keywords.robot temporary accounts, API checks
    resources/locators.py             selectors (AE_ names)
    resources/ae_settings.py          values from .env, blocked URLs
    resources/ae_test_data.py         made-up data
      libraries/BrowserLibrary.py     Selenium keywords
      libraries/ae_api_client.py      API keywords
      libraries/env.py                reads .env
```

A test calls a keyword, the keyword passes a named locator to a library, and the library drives the browser. A changed selector is edited in `locators.py` only.

## Page objects, fixtures and utilities

The project has no page object classes. `locators.py` holds what a page object would know about a page, and the keyword files hold what it would do.

Robot's setup and teardown act as fixtures. Every test runs `Open Store`, then `Close Store And Delete Account`, which saves a screenshot on failure, quits Chrome and deletes the test's account.

| Keyword | Use |
|---|---|
| `Wait For Text` | Retries until an element shows the text (case ignored) |
| `Create Temporary Account`, `Log In With Temporary Account` | Start a test signed in |
| `Add Product To Cart` | Adds a product from its details page |
| `Cart Row Should Show` | Checks name, price, quantity and total |
| `Address Should Match Profile` | Checks an address block against the account |

## Test cases

| ID | Test | Priority | Type | Expected result |
|---|---|---|---|---|
| TC_20 | Home Page Loads | P1 | Positive | Featured items, categories and brands show |
| TC_21 | New User Can Register | P1 | Positive | "Account Created!" and the user is logged in |
| TC_22 | Registered Email Cannot Sign Up Again | P2 | Negative | "Email Address already exist!" |
| TC_23 | Valid Account Can Log In To Store | P1 | Positive | Header shows the user's name |
| TC_24 | Wrong Store Password Is Rejected | P1 | Negative | "Your email or password is incorrect!" |
| TC_25 | Logged In User Can Log Out | P1 | Positive | Login page, no user name |
| TC_26 | All Products Are Listed | P2 | Positive | Card count equals the products API |
| TC_27 | Search Shows Matching Products | P1 | Positive | Includes Blue Top; count equals the search API |
| TC_28 | Search Without A Match Shows No Products | P3 | Negative | No product cards |
| TC_29 | Product Details Are Shown | P2 | Positive | Category, price, brand, availability, condition |
| TC_30 | Category Filter Shows Its Products | P2 | Positive | Women - Dress heading with products |
| TC_31 | Brand Filter Shows Its Products | P2 | Positive | Polo heading with products |
| TC_32 | Two Products Can Be Added To Cart | P1 | Positive | Two correct rows |
| TC_33 | Chosen Quantity Sets The Cart Total | P1 | Positive | Quantity 4, total Rs. 2000 |
| TC_34 | Product Can Be Removed From Cart | P1 | Positive | "Cart is empty!" |
| TC_35 | Guest Is Asked To Log In At Checkout | P2 | Negative | Prompt to register or log in |
| TC_36 | Checkout Shows The Account Address | P1 | Positive | Delivery and billing match the account |
| TC_37 | Order Can Be Paid And Confirmed | P1 | Positive | "Order Placed!" |
| TC_38 | Contact Form Can Be Sent With A File | P2 | Positive | Success message |
| TC_39 | Visitor Can Subscribe | P3 | Positive | "You have been successfully subscribed!" |

The exact steps of each test are its lines in `tests/ae_ui.robot`.

## Test data

- Profile, products, search word and card are in `resources/ae_test_data.py`. The card number is not real.
- Each test that needs an account creates one with a unique `example.com` email and deletes it in the teardown. Tests can run alone and in any order.
- TC_38 and TC_39 send a real message and subscription to the site on every run.
- TC_37 places a dummy order on the site.

## Configuration

Set these in `.env` (see `.env.example`):

| Name | Meaning |
|---|---|
| `AE_BASE_URL` | Site address |
| `AE_PASSWORD` | Password given to temporary accounts; any value |
| `HEADLESS` | `true` hides the browser |

The `UI_` values must also be set, because browser setup is shared with the saucedemo tests. The explicit wait (`AE_TIMEOUT`) is in `resources/ae_settings.py`.

The browser does not load ads or product pictures (`AE_BLOCKED_URLS`), and waits for the page structure only. The site serves pictures too slowly for reliable runs. So these tests do not detect a broken image.

## Install and run

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
```

Chrome must be installed. Selenium Manager supplies the driver.

```
robot --outputdir results tests/ae_ui.robot
robot --outputdir results --test "TC_32*" tests/ae_ui.robot
robot --outputdir results --include smoke tests/ae_ui.robot
robot --outputdir results --variable HEADLESS:true tests/ae_ui.robot
```

Tags: `ae`, `ui`, and `smoke` for the priority 1 tests.

## Watching a run

`AE_STEP_DELAY` is the pause in seconds, 2 by default. When it is above 0, each element in use is outlined in red and product pictures load. For a quicker run, set it to 1 (0 turns the pauses off):

```
robot --outputdir results --variable AE_STEP_DELAY:1 --variable HEADLESS:true tests/ae_ui.robot
```

## Test documentation and checks

Each test in `tests/ae_ui.robot` documents its purpose, data, steps and expected result, shown in `log.html`. After code changes in Claude Code, `.claude/hooks/check_project.py` checks syntax, documentation and coding standards and runs the `sanity` tests.

## Reports and logs

`results/report.html` is the summary, `results/log.html` shows every step and the failure screenshots, and `results/output.xml` is for tools. Passwords are passed as `Secret` values, which Robot does not print.

## Troubleshooting

| Symptom | Cause and action |
|---|---|
| `AE_BASE_URL is not set` | Add it to `.env` |
| Screenshot says "heavy load (queue full)" | The site is overloaded. Run again later |
| `Read timed out` | The site or browser stopped responding. Run that test again |
| `Element '...' was not ready` | Open the screenshot. If the page is right, the selector changed: fix `locators.py` |
| Robot crashes at start in some shells | Unset `PYTHONIOENCODING` |
