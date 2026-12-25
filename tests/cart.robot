*** Settings ***
Resource          ../resources/login_keywords.robot
Resource          ../resources/shop_keywords.robot
Test Setup        Open Application
Test Teardown     Close Application

*** Test Cases ***
Added Product Appears In Cart
    [Documentation]    *Purpose:* A product added from the list is the one in the cart.
    ...
    ...    *Preconditions:* Valid saucedemo account from .env.
    ...
    ...    *Test data:* Sauce Labs Backpack
    ...
    ...    *Steps:*
    ...    - 1. Log in as the valid user
    ...    - 2. Add Sauce Labs Backpack to the cart
    ...    - 3. Check the cart badge
    ...    - 4. Open the cart
    ...
    ...    *Expected result:*
    ...    - Badge shows 1
    ...    - The cart holds only Sauce Labs Backpack
    ...
    ...    *Priority:* P1, *Type:* Positive
    Log In As Valid User
    Add Backpack To Cart
    Cart Badge Should Show    1
    Open Cart
    Cart Should Contain Only    Sauce Labs Backpack
