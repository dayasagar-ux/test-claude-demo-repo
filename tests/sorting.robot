*** Settings ***
Resource          ../resources/login_keywords.robot
Resource          ../resources/shop_keywords.robot
Test Setup        Open Application
Test Teardown     Close Application

*** Test Cases ***
Products Can Be Sorted By Price Low To High
    [Documentation]    *Purpose:* Price sorting orders the whole product list.
    ...
    ...    *Preconditions:* Valid saucedemo account from .env.
    ...
    ...    *Test data:* Sort option: price low to high
    ...
    ...    *Steps:*
    ...    - 1. Log in as the valid user
    ...    - 2. Read all product prices
    ...    - 3. Sort by price, low to high
    ...    - 4. Read the prices again
    ...
    ...    *Expected result:*
    ...    - Prices equal the first list sorted ascending
    ...
    ...    *Priority:* P2, *Type:* Positive
    Log In As Valid User
    ${before}=    Read Product Prices
    Sort Products By Price Low To High
    Product Prices Should Be Sorted Low To High    ${before}
