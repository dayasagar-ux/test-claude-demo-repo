*** Settings ***
Library           Browser
Suite Setup       New Browser    chromium    headless=${HEADLESS}    channel=chrome
Suite Teardown    Close Browser
Test Setup        Open Login Page
Test Teardown     Close Context

*** Variables ***
${HEADLESS}    true
${URL}         https://www.saucedemo.com
# Public demo account, printed on the site's own login page.
${PASSWORD}    secret_sauce

*** Test Cases ***
Valid User Can Log In
    Log In    standard_user    ${PASSWORD}
    Get Text    .title    ==    Products

Wrong Password Is Rejected
    Log In    standard_user    wrong_password
    Get Text    [data-test="error"]    contains    Username and password do not match

Locked Out User Is Rejected
    Log In    locked_out_user    ${PASSWORD}
    Get Text    [data-test="error"]    contains    locked out

*** Keywords ***
Open Login Page
    New Context
    New Page    ${URL}

Log In
    [Arguments]    ${username}    ${password}
    Fill Text    id=user-name    ${username}
    Fill Text    id=password    ${password}
    Click    id=login-button
