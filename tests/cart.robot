*** Settings ***
Resource          ../resources/login_keywords.robot
Resource          ../resources/shop_keywords.robot
Test Setup        Open Application
Test Teardown     Close Application

*** Test Cases ***
Added Product Appears In Cart
    Log In As Valid User
    Add Backpack To Cart
    Cart Badge Should Show    1
    Open Cart
    Cart Should Contain Only    Sauce Labs Backpack
