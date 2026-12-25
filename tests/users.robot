*** Settings ***
Library    ../libraries/api_client.py

*** Test Cases ***
All Users Are Listed
    [Documentation]    *Purpose:* The user list is returned in full.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* No parameters
    ...
    ...    *Steps:*
    ...    - 1. Send GET /users
    ...
    ...    *Expected result:*
    ...    - HTTP 200
    ...    - 10 users
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    sanity
    ${response}=    Get Users
    Should Be Equal As Integers    ${response.status_code}    200
    Length Should Be    ${response.json()}    10

One User Has The Expected Username
    [Documentation]    *Purpose:* A single user can be read by id.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* User id 1
    ...
    ...    *Steps:*
    ...    - 1. Send GET /users/1
    ...
    ...    *Expected result:*
    ...    - HTTP 200
    ...    - Username is Bret
    ...
    ...    *Priority:* P1, *Type:* Positive
    ${response}=    Get User    1
    Should Be Equal As Integers    ${response.status_code}    200
    Should Be Equal    ${response.json()}[username]    Bret

Unknown User Returns Not Found
    [Documentation]    *Purpose:* An unknown id is reported as missing.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* User id 9999
    ...
    ...    *Steps:*
    ...    - 1. Send GET /users/9999
    ...
    ...    *Expected result:*
    ...    - HTTP 404
    ...
    ...    *Priority:* P2, *Type:* Negative
    ${response}=    Get User    9999
    Should Be Equal As Integers    ${response.status_code}    404

New User Is Accepted
    [Documentation]    *Purpose:* A new user request is accepted. The practice API stores nothing.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* name Test Person, username tester
    ...
    ...    *Steps:*
    ...    - 1. Send POST /users
    ...
    ...    *Expected result:*
    ...    - HTTP 201
    ...    - Response username is tester
    ...
    ...    *Priority:* P1, *Type:* Positive
    ${response}=    Create User    Test Person    tester
    Should Be Equal As Integers    ${response.status_code}    201
    Should Be Equal    ${response.json()}[username]    tester
