*** Settings ***
Documentation     AutomationExercise page steps: account, catalog, cart, checkout and forms.
Library           String
Resource          common_keywords.robot
Resource          ae_account_keywords.robot

*** Keywords ***
Open Store
    ${blocked}=    Set Variable    ${AE_BLOCKED_URLS}
    IF    ${AE_STEP_DELAY} > 0
        ${blocked}=    Evaluate    [url for url in $AE_BLOCKED_URLS if "get_product_picture" not in url]
    END
    Open Browser Session    headless=${HEADLESS}    timeout=${AE_TIMEOUT}    blocked_urls=${blocked}
    ...    page_load=eager    step_delay=${AE_STEP_DELAY}
    Go To Url    ${AE_BASE_URL}
    Wait For Text    ${AE_HOME_HEADING}    Features Items

Close Store And Delete Account
    Run Keywords    Close Application    AND    Delete Temporary Account

Wait For Text
    [Documentation]    Retries until the element shows the text. Upper and lower case are ignored.
    [Arguments]    ${locator}    ${expected}
    Wait Until Keyword Succeeds    ${AE_TIMEOUT}    250ms    Text Should Be    ${locator}    ${expected}

Text Should Be
    [Arguments]    ${locator}    ${expected}
    ${text}=    Read Text    ${locator}
    Should Be Equal    ${text}    ${expected}    ignore_case=True

# Account

Submit Login
    [Arguments]    ${email}    ${password}
    Click On    ${AE_LOGIN_LINK}
    Input Into    ${AE_LOGIN_EMAIL}    ${email}
    Input Into    ${AE_LOGIN_PASSWORD}    ${password}
    Click On    ${AE_LOGIN_BUTTON}

Log In With Temporary Account
    Submit Login    ${ACCOUNT}[email]    ${AE_PASSWORD}
    Wait For Text    ${AE_LOGGED_IN_NAME}    ${ACCOUNT}[name]

Submit Signup
    [Arguments]    ${name}    ${email}
    Click On    ${AE_LOGIN_LINK}
    Input Into    ${AE_SIGNUP_NAME}    ${name}
    Input Into    ${AE_SIGNUP_EMAIL}    ${email}
    Click On    ${AE_SIGNUP_BUTTON}

Complete Account Form
    [Arguments]    ${profile}
    Click On    ${AE_TITLE_MR}
    Input Into    ${AE_PASSWORD_INPUT}    ${AE_PASSWORD}
    Choose Option    ${AE_BIRTH_DAY}    ${profile}[birth_date]
    Choose Option    ${AE_BIRTH_MONTH}    ${profile}[birth_month]
    Choose Option    ${AE_BIRTH_YEAR}    ${profile}[birth_year]
    Input Into    ${AE_FIRST_NAME}    ${profile}[firstname]
    Input Into    ${AE_LAST_NAME}    ${profile}[lastname]
    Input Into    ${AE_COMPANY}    ${profile}[company]
    Input Into    ${AE_ADDRESS1}    ${profile}[address1]
    Input Into    ${AE_ADDRESS2}    ${profile}[address2]
    Choose Option    ${AE_COUNTRY}    ${profile}[country]
    Input Into    ${AE_STATE}    ${profile}[state]
    Input Into    ${AE_CITY}    ${profile}[city]
    Input Into    ${AE_ZIPCODE}    ${profile}[zipcode]
    Input Into    ${AE_MOBILE}    ${profile}[mobile_number]
    Click On    ${AE_CREATE_ACCOUNT_BUTTON}

# Catalog

Open Products Page
    Click On    ${AE_PRODUCTS_LINK}
    Wait For Text    ${AE_LIST_HEADING}    All Products

Search For Product
    [Arguments]    ${term}
    Input Into    ${AE_SEARCH_INPUT}    ${term}
    Click On    ${AE_SEARCH_BUTTON}
    Wait For Text    ${AE_LIST_HEADING}    Searched Products

Open Product Details
    [Arguments]    ${product}
    ${link}=    Format String    ${AE_VIEW_PRODUCT}    id=${product}[id]
    Click On    ${link}
    Wait For Text    ${AE_DETAIL_NAME}    ${product}[name]

# Cart

Add Product To Cart
    [Documentation]    Adds from the product page, starting on any page with the header.
    [Arguments]    ${product}    ${quantity}=1
    Click On    ${AE_PRODUCTS_LINK}
    Wait For Text    ${AE_LIST_HEADING}    All Products
    Open Product Details    ${product}
    Input Into    ${AE_QUANTITY_INPUT}    ${quantity}
    Click On    ${AE_ADD_TO_CART_BUTTON}
    Wait For Text    ${AE_ADDED_TITLE}    Added!

Open Shopping Cart
    Click On    ${AE_MODAL_VIEW_CART}

Cart Row Should Show
    [Arguments]    ${product}    ${quantity}    ${total}
    FOR    ${locator}    ${expected}    IN
    ...    ${AE_ROW_NAME}    ${product}[name]
    ...    ${AE_ROW_PRICE}    ${product}[price]
    ...    ${AE_ROW_QUANTITY}    ${quantity}
    ...    ${AE_ROW_TOTAL}    ${total}
        ${row_locator}=    Format String    ${locator}    id=${product}[id]
        Wait For Text    ${row_locator}    ${expected}
    END

Remove Product From Cart
    [Arguments]    ${product}
    ${button}=    Format String    ${AE_ROW_DELETE}    id=${product}[id]
    Click On    ${button}

# Checkout

Proceed To Checkout
    Click On    ${AE_CHECKOUT_BUTTON}

Address Should Match Profile
    [Arguments]    ${locator}    ${profile}
    ${address}=    Read Text    ${locator}
    FOR    ${field}    IN    firstname    lastname    company    address1    address2
    ...    city    state    zipcode    country    mobile_number
        Should Contain    ${address}    ${profile}[${field}]
    END

Pay With Card
    [Arguments]    ${card}
    Click On    ${AE_PLACE_ORDER}
    Input Into    ${AE_CARD_NAME}    ${card}[name]
    Input Into    ${AE_CARD_NUMBER}    ${card}[number]
    Input Into    ${AE_CARD_CVC}    ${card}[cvc]
    Input Into    ${AE_CARD_MONTH}    ${card}[month]
    Input Into    ${AE_CARD_YEAR}    ${card}[year]
    Click On    ${AE_PAY_BUTTON}
