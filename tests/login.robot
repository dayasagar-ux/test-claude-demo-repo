*** Settings ***
Resource          ../resources/login_keywords.robot
Test Setup        Open Application
Test Teardown     Close Application

*** Test Cases ***
Valid User Can Log In
    [Documentation]    *Purpose:* A valid account reaches the shop.
    ...
    ...    *Preconditions:* Valid saucedemo account from .env.
    ...
    ...    *Test data:* UI_USERNAME and UI_PASSWORD
    ...
    ...    *Steps:*
    ...    - 1. Open the login page
    ...    - 2. Enter username and password
    ...    - 3. Click Login
    ...
    ...    *Expected result:*
    ...    - The Products page opens
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    sanity
    # The keyword also checks that the Products page opened.
    Log In As Valid User

Wrong Password Is Rejected
    [Documentation]    *Purpose:* A wrong password gives no access.
    ...
    ...    *Preconditions:* Valid saucedemo account from .env.
    ...
    ...    *Test data:* UI_USERNAME with the password wrong_password
    ...
    ...    *Steps:*
    ...    - 1. Open the login page
    ...    - 2. Enter the username and a wrong password
    ...    - 3. Click Login
    ...
    ...    *Expected result:*
    ...    - Error says the username and password do not match
    ...
    ...    *Priority:* P1, *Type:* Negative
    Log In    ${UI_USERNAME}    wrong_password
    Login Error Should Contain    Username and password do not match

Locked Out User Is Rejected
    [Documentation]    *Purpose:* A locked account cannot log in.
    ...
    ...    *Preconditions:* Locked-out saucedemo account from .env.
    ...
    ...    *Test data:* UI_LOCKED_USERNAME and UI_PASSWORD
    ...
    ...    *Steps:*
    ...    - 1. Open the login page
    ...    - 2. Enter the locked account
    ...    - 3. Click Login
    ...
    ...    *Expected result:*
    ...    - Error says the user is locked out
    ...
    ...    *Priority:* P1, *Type:* Negative
    Log In    ${UI_LOCKED_USERNAME}    ${UI_PASSWORD}
    Login Error Should Contain    locked out
