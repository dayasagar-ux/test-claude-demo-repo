*** Settings ***
Documentation     AutomationExercise UI tests: account, catalog, cart, checkout and forms.
...               The contact and subscription tests send real submissions.
Library           OperatingSystem
Resource          ../resources/ae_shop_keywords.robot
Test Tags         ui    ae
Test Setup        Open Store
Test Teardown     Close Store And Delete Account

*** Test Cases ***
TC_20 Home Page Loads
    [Tags]    smoke
    Wait For Text    ${AE_HOME_HEADING}    Features Items
    Read Text    ${AE_CATEGORY_PANEL}
    Read Text    ${AE_BRAND_PANEL}

TC_21 New User Can Register
    [Tags]    smoke
    ${profile}=    New Account Profile
    Submit Signup    ${profile}[name]    ${profile}[email]
    Complete Account Form    ${profile}
    Wait For Text    ${AE_ACCOUNT_CREATED}    Account Created!
    Click On    ${AE_CONTINUE_BUTTON}
    Wait For Text    ${AE_LOGGED_IN_NAME}    ${profile}[name]

TC_22 Registered Email Cannot Sign Up Again
    Create Temporary Account
    Submit Signup    ${ACCOUNT}[name]    ${ACCOUNT}[email]
    Wait For Text    ${AE_SIGNUP_ERROR}    Email Address already exist!

TC_23 Valid Account Can Log In To Store
    [Tags]    smoke
    Create Temporary Account
    Log In With Temporary Account

TC_24 Wrong Store Password Is Rejected
    [Tags]    smoke
    Create Temporary Account
    Submit Login    ${ACCOUNT}[email]    wrong_password
    Wait For Text    ${AE_LOGIN_ERROR}    Your email or password is incorrect!

TC_25 Logged In User Can Log Out
    [Tags]    smoke
    Create Temporary Account
    Log In With Temporary Account
    Click On    ${AE_LOGOUT_LINK}
    Read Text    ${AE_LOGIN_BUTTON}
    ${count}=    Count Elements    ${AE_LOGGED_IN_NAME}
    Should Be Equal As Integers    ${count}    0

TC_26 All Products Are Listed
    ${response}=    Get Products List
    ${body}=    API Result Should Be    ${response}    200
    Open Products Page
    ${shown}=    Count Elements    ${AE_PRODUCT_CARDS}
    Length Should Be    ${body}[products]    ${shown}

TC_27 Search Shows Matching Products
    [Tags]    smoke
    ${response}=    Search Product    ${AE_SEARCH_TERM}
    ${body}=    API Result Should Be    ${response}    200
    Open Products Page
    Search For Product    ${AE_SEARCH_TERM}
    ${names}=    Read All Texts    ${AE_PRODUCT_NAMES}
    Should Contain    ${names}    ${AE_PRODUCT_1}[name]
    Length Should Be    ${body}[products]    ${{ len($names) }}

TC_28 Search Without A Match Shows No Products
    Open Products Page
    Search For Product    zzzznothing
    ${shown}=    Count Elements    ${AE_PRODUCT_CARDS}
    Should Be Equal As Integers    ${shown}    0

TC_29 Product Details Are Shown
    Open Products Page
    Open Product Details    ${AE_PRODUCT_1}
    ${details}=    Read Text    ${AE_DETAIL_PANEL}
    FOR    ${expected}    IN    ${AE_PRODUCT_1}[category]    ${AE_PRODUCT_1}[price]
    ...    ${AE_PRODUCT_1}[brand]    Availability:    Condition:
        Should Contain    ${details}    ${expected}
    END

TC_30 Category Filter Shows Its Products
    Click On    ${AE_WOMEN_CATEGORY}
    Click On    ${AE_WOMEN_DRESS}
    Wait For Text    ${AE_LIST_HEADING}    Women - Dress Products
    ${shown}=    Count Elements    ${AE_PRODUCT_CARDS}
    Should Be True    ${shown} > 0

TC_31 Brand Filter Shows Its Products
    Click On    ${AE_POLO_BRAND}
    Wait For Text    ${AE_LIST_HEADING}    Brand - Polo Products
    ${shown}=    Count Elements    ${AE_PRODUCT_CARDS}
    Should Be True    ${shown} > 0

TC_32 Two Products Can Be Added To Cart
    [Tags]    smoke
    Add Product To Cart    ${AE_PRODUCT_1}
    Click On    ${AE_MODAL_VIEW_CART}
    Add Product To Cart    ${AE_PRODUCT_2}
    Open Shopping Cart
    Cart Row Should Show    ${AE_PRODUCT_1}    1    ${AE_PRODUCT_1}[price]
    Cart Row Should Show    ${AE_PRODUCT_2}    1    ${AE_PRODUCT_2}[price]
    ${rows}=    Count Elements    ${AE_CART_ROWS}
    Should Be Equal As Integers    ${rows}    2

TC_33 Chosen Quantity Sets The Cart Total
    [Tags]    smoke
    Add Product To Cart    ${AE_PRODUCT_1}    quantity=4
    Open Shopping Cart
    Cart Row Should Show    ${AE_PRODUCT_1}    4    Rs. 2000

TC_34 Product Can Be Removed From Cart
    [Tags]    smoke
    Add Product To Cart    ${AE_PRODUCT_1}
    Open Shopping Cart
    Remove Product From Cart    ${AE_PRODUCT_1}
    ${message}=    Read Text    ${AE_EMPTY_CART}
    Should Contain    ${message}    Cart is empty!

TC_35 Guest Is Asked To Log In At Checkout
    Add Product To Cart    ${AE_PRODUCT_1}
    Open Shopping Cart
    Proceed To Checkout
    ${message}=    Read Text    ${AE_CHECKOUT_MODAL}
    Should Contain    ${message}    Register / Login

TC_36 Checkout Shows The Account Address
    [Tags]    smoke
    Create Temporary Account
    Log In With Temporary Account
    Add Product To Cart    ${AE_PRODUCT_1}
    Open Shopping Cart
    Proceed To Checkout
    Address Should Match Profile    ${AE_DELIVERY_ADDRESS}    ${ACCOUNT}
    Address Should Match Profile    ${AE_BILLING_ADDRESS}    ${ACCOUNT}

TC_37 Order Can Be Paid And Confirmed
    [Tags]    smoke
    Create Temporary Account
    Log In With Temporary Account
    Add Product To Cart    ${AE_PRODUCT_1}
    Open Shopping Cart
    Proceed To Checkout
    Pay With Card    ${AE_CARD}
    Wait For Text    ${AE_ORDER_PLACED}    Order Placed!

TC_38 Contact Form Can Be Sent With A File
    ${file}=    Set Variable    ${OUTPUT_DIR}${/}contact-attachment.txt
    Create File    ${file}    Automated test attachment.
    ${email}=    New Email
    Click On    ${AE_CONTACT_LINK}
    Input Into    ${AE_CONTACT_NAME}    ${AE_PROFILE}[name]
    Input Into    ${AE_CONTACT_EMAIL}    ${email}
    Input Into    ${AE_CONTACT_SUBJECT}    Automated test
    Input Into    ${AE_CONTACT_MESSAGE}    Sent by an automated test. No reply is needed.
    Upload File    ${AE_CONTACT_FILE}    ${file}
    Click On    ${AE_CONTACT_SUBMIT}
    Accept Alert
    Wait For Text    ${AE_CONTACT_SUCCESS}    Success! Your details have been submitted successfully.

TC_39 Visitor Can Subscribe
    ${email}=    New Email
    Input Into    ${AE_SUBSCRIBE_EMAIL}    ${email}
    Click On    ${AE_SUBSCRIBE_BUTTON}
    Wait For Text    ${AE_SUBSCRIBE_MESSAGE}    You have been successfully subscribed!
