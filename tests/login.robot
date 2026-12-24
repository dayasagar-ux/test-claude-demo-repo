*** Settings ***
Resource          ../resources/login_keywords.robot
Test Setup        Open Application
Test Teardown     Close Application

*** Test Cases ***
Valid User Can Log In
    # The keyword also checks that the Products page opened.
    Log In As Valid User

Wrong Password Is Rejected
    Log In    ${UI_USERNAME}    wrong_password
    Login Error Should Contain    Username and password do not match

Locked Out User Is Rejected
    Log In    ${UI_LOCKED_USERNAME}    ${UI_PASSWORD}
    Login Error Should Contain    locked out
