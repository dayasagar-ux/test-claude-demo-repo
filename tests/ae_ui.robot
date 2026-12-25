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
    [Documentation]    *Purpose:* The store is up and shows its main areas.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* None
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Read the featured items heading
    ...    - 3. Read the category and brand panels
    ...
    ...    *Expected result:*
    ...    - Featured items, categories and brands are shown
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke    sanity
    Wait For Text    ${AE_HOME_HEADING}    Features Items
    Read Text    ${AE_CATEGORY_PANEL}
    Read Text    ${AE_BRAND_PANEL}

TC_21 New User Can Register
    [Documentation]    *Purpose:* A new visitor can register.
    ...
    ...    *Preconditions:* None. The new account is deleted after the test.
    ...
    ...    *Test data:* Name Test Shopper, unique email, AE_PASSWORD, birth date 1-1-1990, address in Bengaluru, India
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Open Signup / Login
    ...    - 3. Enter name and email, click Signup
    ...    - 4. Fill title, password, birth date, name, company, address, country, state, city, zip and mobile
    ...    - 5. Click Create Account, then Continue
    ...
    ...    *Expected result:*
    ...    - 'Account Created!' is shown
    ...    - The header shows the new user's name
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    ${profile}=    New Account Profile
    Submit Signup    ${profile}[name]    ${profile}[email]
    Complete Account Form    ${profile}
    Wait For Text    ${AE_ACCOUNT_CREATED}    Account Created!
    Click On    ${AE_CONTINUE_BUTTON}
    Wait For Text    ${AE_LOGGED_IN_NAME}    ${profile}[name]

TC_22 Registered Email Cannot Sign Up Again
    [Documentation]    *Purpose:* A registered email cannot sign up again.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Name and email of the temporary account
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Create a temporary account
    ...    - 3. Open Signup / Login
    ...    - 4. Sign up with the same email
    ...
    ...    *Expected result:*
    ...    - Error: Email Address already exist!
    ...
    ...    *Priority:* P2, *Type:* Negative
    Create Temporary Account
    Submit Signup    ${ACCOUNT}[name]    ${ACCOUNT}[email]
    Wait For Text    ${AE_SIGNUP_ERROR}    Email Address already exist!

TC_23 Valid Account Can Log In To Store
    [Documentation]    *Purpose:* A registered user can log in.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Account email and AE_PASSWORD
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Create a temporary account
    ...    - 3. Open Signup / Login
    ...    - 4. Enter email and password, click Login
    ...
    ...    *Expected result:*
    ...    - The header shows 'Logged in as' with the user's name
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    Create Temporary Account
    Log In With Temporary Account

TC_24 Wrong Store Password Is Rejected
    [Documentation]    *Purpose:* A wrong password gives no access.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Account email with the password wrong_password
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Create a temporary account
    ...    - 3. Open Signup / Login
    ...    - 4. Enter a wrong password, click Login
    ...
    ...    *Expected result:*
    ...    - Error: Your email or password is incorrect!
    ...
    ...    *Priority:* P1, *Type:* Negative
    [Tags]    smoke
    Create Temporary Account
    Submit Login    ${ACCOUNT}[email]    wrong_password
    Wait For Text    ${AE_LOGIN_ERROR}    Your email or password is incorrect!

TC_25 Logged In User Can Log Out
    [Documentation]    *Purpose:* Logout ends the session.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Account email and AE_PASSWORD
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Create a temporary account and log in
    ...    - 3. Click Logout
    ...
    ...    *Expected result:*
    ...    - The login form is shown
    ...    - No user name is in the header
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    Create Temporary Account
    Log In With Temporary Account
    Click On    ${AE_LOGOUT_LINK}
    Read Text    ${AE_LOGIN_BUTTON}
    ${count}=    Count Elements    ${AE_LOGGED_IN_NAME}
    Should Be Equal As Integers    ${count}    0

TC_26 All Products Are Listed
    [Documentation]    *Purpose:* The products page lists the whole catalog.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Product count from GET /api/productsList
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Get the product count from the API
    ...    - 3. Open Products
    ...    - 4. Count the product cards
    ...
    ...    *Expected result:*
    ...    - The card count equals the API count
    ...
    ...    *Priority:* P2, *Type:* Positive
    ${response}=    Get Products List
    ${body}=    API Result Should Be    ${response}    200
    Open Products Page
    ${shown}=    Count Elements    ${AE_PRODUCT_CARDS}
    Length Should Be    ${body}[products]    ${shown}

TC_27 Search Shows Matching Products
    [Documentation]    *Purpose:* Search shows matching products.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Search word: top
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Open Products
    ...    - 3. Search for top
    ...    - 4. Read the result names
    ...
    ...    *Expected result:*
    ...    - Blue Top is listed
    ...    - The result count equals the search API
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    ${response}=    Search Product    ${AE_SEARCH_TERM}
    ${body}=    API Result Should Be    ${response}    200
    Open Products Page
    Search For Product    ${AE_SEARCH_TERM}
    ${names}=    Read All Texts    ${AE_PRODUCT_NAMES}
    Should Contain    ${names}    ${AE_PRODUCT_1}[name]
    Length Should Be    ${body}[products]    ${{ len($names) }}

TC_28 Search Without A Match Shows No Products
    [Documentation]    *Purpose:* A search with no match shows nothing.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Search word: zzzznothing
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Open Products
    ...    - 3. Search for zzzznothing
    ...
    ...    *Expected result:*
    ...    - 'Searched Products' with no product cards
    ...
    ...    *Priority:* P3, *Type:* Negative
    Open Products Page
    Search For Product    zzzznothing
    ${shown}=    Count Elements    ${AE_PRODUCT_CARDS}
    Should Be Equal As Integers    ${shown}    0

TC_29 Product Details Are Shown
    [Documentation]    *Purpose:* A product page gives the buying information.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Product 1: Blue Top, Rs. 500
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Open Products
    ...    - 3. Click View Product on Blue Top
    ...
    ...    *Expected result:*
    ...    - Name Blue Top
    ...    - Category Women > Tops, price Rs. 500, brand Polo
    ...    - Availability and condition are shown
    ...
    ...    *Priority:* P2, *Type:* Positive
    Open Products Page
    Open Product Details    ${AE_PRODUCT_1}
    ${details}=    Read Text    ${AE_DETAIL_PANEL}
    FOR    ${expected}    IN    ${AE_PRODUCT_1}[category]    ${AE_PRODUCT_1}[price]
    ...    ${AE_PRODUCT_1}[brand]    Availability:    Condition:
        Should Contain    ${details}    ${expected}
    END

TC_30 Category Filter Shows Its Products
    [Documentation]    *Purpose:* Category navigation filters the products.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Category Women, sub-category Dress
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Open the Women category
    ...    - 3. Click Dress
    ...
    ...    *Expected result:*
    ...    - Heading 'Women - Dress Products'
    ...    - At least one product
    ...
    ...    *Priority:* P2, *Type:* Positive
    Click On    ${AE_WOMEN_CATEGORY}
    Click On    ${AE_WOMEN_DRESS}
    Wait For Text    ${AE_LIST_HEADING}    Women - Dress Products
    ${shown}=    Count Elements    ${AE_PRODUCT_CARDS}
    Should Be True    ${shown} > 0

TC_31 Brand Filter Shows Its Products
    [Documentation]    *Purpose:* Brand navigation filters the products.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Brand Polo
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Click Polo in the brand panel
    ...
    ...    *Expected result:*
    ...    - Heading 'Brand - Polo Products'
    ...    - At least one product
    ...
    ...    *Priority:* P2, *Type:* Positive
    Click On    ${AE_POLO_BRAND}
    Wait For Text    ${AE_LIST_HEADING}    Brand - Polo Products
    ${shown}=    Count Elements    ${AE_PRODUCT_CARDS}
    Should Be True    ${shown} > 0

TC_32 Two Products Can Be Added To Cart
    [Documentation]    *Purpose:* Several products can be bought together.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Product 1: Blue Top, Rs. 500. Product 2: Men Tshirt, Rs. 400. Quantity 1 each
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Open Products and view product 1, Blue Top
    ...    - 3. Click Add to cart, then View Cart
    ...    - 4. Open Products and view product 2, Men Tshirt
    ...    - 5. Click Add to cart, then View Cart
    ...
    ...    *Expected result:*
    ...    - The cart has 2 rows
    ...    - Blue Top: Rs. 500, quantity 1, total Rs. 500
    ...    - Men Tshirt: Rs. 400, quantity 1, total Rs. 400
    ...
    ...    *Priority:* P1, *Type:* Positive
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
    [Documentation]    *Purpose:* The chosen quantity is priced correctly.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Product 1: Blue Top, Rs. 500. Quantity 4
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Open Products and view Blue Top
    ...    - 3. Set quantity to 4
    ...    - 4. Click Add to cart, then View Cart
    ...
    ...    *Expected result:*
    ...    - Quantity 4
    ...    - Total Rs. 2000
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    Add Product To Cart    ${AE_PRODUCT_1}    quantity=4
    Open Shopping Cart
    Cart Row Should Show    ${AE_PRODUCT_1}    4    Rs. 2000

TC_34 Product Can Be Removed From Cart
    [Documentation]    *Purpose:* A product can be removed from the cart.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Product 1: Blue Top, Rs. 500
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Add Blue Top to the cart
    ...    - 3. View Cart
    ...    - 4. Click the delete (X) button on the row
    ...
    ...    *Expected result:*
    ...    - 'Cart is empty!' is shown
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    Add Product To Cart    ${AE_PRODUCT_1}
    Open Shopping Cart
    Remove Product From Cart    ${AE_PRODUCT_1}
    ${message}=    Read Text    ${AE_EMPTY_CART}
    Should Contain    ${message}    Cart is empty!

TC_35 Guest Is Asked To Log In At Checkout
    [Documentation]    *Purpose:* A guest cannot check out.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Product 1: Blue Top, Rs. 500
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Add Blue Top to the cart
    ...    - 3. View Cart
    ...    - 4. Click Proceed To Checkout
    ...
    ...    *Expected result:*
    ...    - A prompt asks to Register / Login
    ...
    ...    *Priority:* P2, *Type:* Negative
    Add Product To Cart    ${AE_PRODUCT_1}
    Open Shopping Cart
    Proceed To Checkout
    ${message}=    Read Text    ${AE_CHECKOUT_MODAL}
    Should Contain    ${message}    Register / Login

TC_36 Checkout Shows The Account Address
    [Documentation]    *Purpose:* Checkout uses the registered address.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Product 1: Blue Top, Rs. 500. Address from the account profile
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Create a temporary account and log in
    ...    - 3. Add Blue Top to the cart
    ...    - 4. View Cart and proceed to checkout
    ...    - 5. Read the delivery and billing addresses
    ...
    ...    *Expected result:*
    ...    - Both addresses show name, company, street, city, state, zip, country and mobile from the account
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    Create Temporary Account
    Log In With Temporary Account
    Add Product To Cart    ${AE_PRODUCT_1}
    Open Shopping Cart
    Proceed To Checkout
    Address Should Match Profile    ${AE_DELIVERY_ADDRESS}    ${ACCOUNT}
    Address Should Match Profile    ${AE_BILLING_ADDRESS}    ${ACCOUNT}

TC_37 Order Can Be Paid And Confirmed
    [Documentation]    *Purpose:* A logged-in user can pay for an order.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Product 1: Blue Top, Rs. 500. Dummy card 4111111111111111, CVC 123, expiry 12/2030
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Create a temporary account and log in
    ...    - 3. Add Blue Top to the cart
    ...    - 4. View Cart and proceed to checkout
    ...    - 5. Click Place Order
    ...    - 6. Enter the card details
    ...    - 7. Click Pay and Confirm Order
    ...
    ...    *Expected result:*
    ...    - 'Order Placed!' is shown
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    Create Temporary Account
    Log In With Temporary Account
    Add Product To Cart    ${AE_PRODUCT_1}
    Open Shopping Cart
    Proceed To Checkout
    Pay With Card    ${AE_CARD}
    Wait For Text    ${AE_ORDER_PLACED}    Order Placed!

TC_38 Contact Form Can Be Sent With A File
    [Documentation]    *Purpose:* A visitor can contact the shop with a file. Sends a real message.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* Name Test Shopper, unique email, subject Automated test, a small text file
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Open Contact us
    ...    - 3. Enter name, email, subject and message
    ...    - 4. Attach the file
    ...    - 5. Click Submit and accept the dialog
    ...
    ...    *Expected result:*
    ...    - A success message is shown
    ...
    ...    *Priority:* P2, *Type:* Positive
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
    [Documentation]    *Purpose:* A visitor can subscribe. Sends a real subscription.
    ...
    ...    *Preconditions:* None. A new browser session.
    ...
    ...    *Test data:* A unique email
    ...
    ...    *Steps:*
    ...    - 1. Open the store home page
    ...    - 2. Scroll to the footer
    ...    - 3. Enter the email and click the arrow button
    ...
    ...    *Expected result:*
    ...    - 'You have been successfully subscribed!' is shown
    ...
    ...    *Priority:* P3, *Type:* Positive
    ${email}=    New Email
    Input Into    ${AE_SUBSCRIBE_EMAIL}    ${email}
    Click On    ${AE_SUBSCRIBE_BUTTON}
    Wait For Text    ${AE_SUBSCRIBE_MESSAGE}    You have been successfully subscribed!
