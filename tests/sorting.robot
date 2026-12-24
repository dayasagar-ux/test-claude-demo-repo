*** Settings ***
Resource          ../resources/login_keywords.robot
Resource          ../resources/shop_keywords.robot
Test Setup        Open Application
Test Teardown     Close Application

*** Test Cases ***
Products Can Be Sorted By Price Low To High
    Log In As Valid User
    ${before}=    Read Product Prices
    Sort Products By Price Low To High
    Product Prices Should Be Sorted Low To High    ${before}
