*** Settings ***
Documentation     AutomationExercise API checks and temporary accounts, shared by both suites.
Library           Collections
Library           ../libraries/ae_api_client.py
Variables         ae_settings.py
Variables         ae_test_data.py

*** Keywords ***
API Result Should Be
    [Documentation]    Checks HTTP 200, the responseCode and, if given, the message. Returns the body.
    [Arguments]    ${response}    ${code}    ${message}=${None}
    Should Be Equal As Integers    ${response.status_code}    200
    ${body}=    Set Variable    ${response.json()}
    Should Be Equal As Integers    ${body}[responseCode]    ${code}
    IF    $message is not None    Should Be Equal    ${body}[message]    ${message}
    RETURN    ${body}

New Email
    ${email}=    Evaluate    f"qa.{uuid.uuid4().hex[:12]}@example.com"
    RETURN    ${email}

New Account Profile
    [Documentation]    A profile with a unique email. It is remembered, so the teardown can delete it.
    ${email}=    New Email
    ${profile}=    Copy Dictionary    ${AE_PROFILE}
    Set To Dictionary    ${profile}    email=${email}
    Set Test Variable    ${ACCOUNT}    ${profile}
    RETURN    ${profile}

Create Temporary Account
    ${profile}=    New Account Profile
    ${response}=    Create Ae Account    ${profile}    ${AE_PASSWORD}
    API Result Should Be    ${response}    201    User created!

Delete Temporary Account
    [Documentation]    Safe to call when the account was never created or is already gone.
    ${account}=    Get Variable Value    ${ACCOUNT}
    IF    $account is None    RETURN
    ${response}=    Delete Ae Account    ${account}[email]    ${AE_PASSWORD}
    ${code}=    Set Variable    ${response.json()}[responseCode]
    Should Be True    ${code} in (200, 404)    Account ${account}[email] was not deleted.
