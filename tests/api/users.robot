*** Settings ***
Library    ../../resources/api_client.py

*** Test Cases ***
All Users Are Listed
    ${response}=    Get Users
    Should Be Equal As Integers    ${response.status_code}    200
    Length Should Be    ${response.json()}    10

One User Has The Expected Username
    ${response}=    Get User    1
    Should Be Equal As Integers    ${response.status_code}    200
    Should Be Equal    ${response.json()}[username]    Bret

Unknown User Returns Not Found
    ${response}=    Get User    9999
    Should Be Equal As Integers    ${response.status_code}    404

New User Is Accepted
    ${response}=    Create User    Test Person    tester
    Should Be Equal As Integers    ${response.status_code}    201
    Should Be Equal    ${response.json()}[username]    tester
