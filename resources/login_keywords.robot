*** Settings ***
Documentation     Login steps and login checks.
Resource          common_keywords.robot

*** Keywords ***
Log In
    [Arguments]    ${username}    ${password}
    Input Into    ${USERNAME_INPUT}    ${username}
    Input Into    ${PASSWORD_INPUT}    ${password}
    Click On    ${LOGIN_BUTTON}

Log In As Valid User
    Log In    ${UI_USERNAME}    ${UI_PASSWORD}
    Products Page Should Be Open

Products Page Should Be Open
    Page Title Should Be    Products

Login Error Should Contain
    [Arguments]    ${expected}
    ${message}=    Read Text    ${LOGIN_ERROR}
    Should Contain    ${message}    ${expected}
