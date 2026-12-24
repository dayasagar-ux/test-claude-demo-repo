*** Settings ***
Documentation     Browser setup, teardown and checks shared by all UI tests.
Library           ../libraries/BrowserLibrary.py
Variables         settings.py
Variables         locators.py

*** Keywords ***
Open Application
    Open Browser Session    headless=${HEADLESS}    timeout=${TIMEOUT}
    Go To Url    ${UI_BASE_URL}

Close Application
    Run Keyword If Test Failed    Save Screenshot
    [Teardown]    Close Browser Session

Page Title Should Be
    [Arguments]    ${expected}
    ${title}=    Read Text    ${PAGE_TITLE}
    Should Be Equal    ${title}    ${expected}
