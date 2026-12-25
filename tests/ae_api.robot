*** Settings ***
Documentation     AutomationExercise API tests: products, brands, search, login and accounts.
...               Each test that creates an account deletes it again.
Resource          ../resources/ae_account_keywords.robot
Test Tags         api    ae
Test Teardown     Delete Temporary Account

*** Variables ***
${NOT_SUPPORTED}    This request method is not supported.
${MISSING_LOGIN_FIELD}    Bad request, email or password parameter is missing in POST request.

*** Test Cases ***
TC_00 Products List Has The Expected Structure
    [Documentation]    *Purpose:* The product catalog keeps its contract.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* No parameters
    ...
    ...    *Steps:*
    ...    - 1. Send GET /api/productsList
    ...    - 2. Check every product
    ...
    ...    *Expected result:*
    ...    - responseCode 200
    ...    - The list is not empty
    ...    - Each product has id, name, price, brand and category with usertype
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke    sanity
    ${response}=    Get Products List
    ${body}=    API Result Should Be    ${response}    200
    Should Not Be Empty    ${body}[products]
    FOR    ${product}    IN    @{body}[products]
        FOR    ${key}    IN    id    name    price    brand    category
            Dictionary Should Contain Key    ${product}    ${key}
        END
        Dictionary Should Contain Key    ${product}[category]    category
        Dictionary Should Contain Key    ${product}[category][usertype]    usertype
    END

TC_01 Products List Data Is Sound
    [Documentation]    *Purpose:* Catalog values are usable.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* No parameters
    ...
    ...    *Steps:*
    ...    - 1. Send GET /api/productsList
    ...    - 2. Check ids, price format and product 1
    ...
    ...    *Expected result:*
    ...    - responseCode 200
    ...    - Ids are unique
    ...    - Every price reads 'Rs. <number>'
    ...    - Product 1 is Blue Top
    ...
    ...    *Priority:* P2, *Type:* Positive
    ${response}=    Get Products List
    ${body}=    API Result Should Be    ${response}    200
    ${ids}=    Evaluate    [p["id"] for p in $body["products"]]
    List Should Not Contain Duplicates    ${ids}
    FOR    ${product}    IN    @{body}[products]
        Should Match Regexp    ${product}[price]    ^Rs\\. \\d+$
    END
    ${first}=    Evaluate    next(p for p in $body["products"] if p["id"] == 1)
    Should Be Equal    ${first}[name]    ${AE_PRODUCT_1}[name]

TC_02 Products List Rejects Post
    [Documentation]    *Purpose:* The product list is read-only.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* No body
    ...
    ...    *Steps:*
    ...    - 1. Send POST /api/productsList
    ...
    ...    *Expected result:*
    ...    - responseCode 405
    ...    - Message: This request method is not supported.
    ...
    ...    *Priority:* P2, *Type:* Negative
    ${response}=    Post To Products List
    API Result Should Be    ${response}    405    ${NOT_SUPPORTED}

TC_03 Brands List Has The Expected Structure
    [Documentation]    *Purpose:* The brand list keeps its contract.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* No parameters
    ...
    ...    *Steps:*
    ...    - 1. Send GET /api/brandsList
    ...    - 2. Check every brand
    ...
    ...    *Expected result:*
    ...    - responseCode 200
    ...    - Each entry has an id and a brand name
    ...    - Polo is listed
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    ${response}=    Get Brands List
    ${body}=    API Result Should Be    ${response}    200
    Should Not Be Empty    ${body}[brands]
    FOR    ${brand}    IN    @{body}[brands]
        Dictionary Should Contain Key    ${brand}    id
        Should Not Be Empty    ${brand}[brand]
    END
    ${names}=    Evaluate    [b["brand"] for b in $body["brands"]]
    List Should Contain Value    ${names}    ${AE_PRODUCT_1}[brand]

TC_04 Brands List Rejects Put
    [Documentation]    *Purpose:* The brand list is read-only.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* No body
    ...
    ...    *Steps:*
    ...    - 1. Send PUT /api/brandsList
    ...
    ...    *Expected result:*
    ...    - responseCode 405
    ...    - Message: This request method is not supported.
    ...
    ...    *Priority:* P2, *Type:* Negative
    ${response}=    Put To Brands List
    API Result Should Be    ${response}    405    ${NOT_SUPPORTED}

TC_05 Search Returns Matching Products
    [Documentation]    *Purpose:* Search finds products that exist in the catalog.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* search_product = top
    ...
    ...    *Steps:*
    ...    - 1. Send POST /api/searchProduct
    ...    - 2. Send GET /api/productsList
    ...    - 3. Compare the two results
    ...
    ...    *Expected result:*
    ...    - responseCode 200
    ...    - Blue Top is found
    ...    - Every found id is in the catalog
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    ${response}=    Search Product    ${AE_SEARCH_TERM}
    ${found}=    API Result Should Be    ${response}    200
    ${response}=    Get Products List
    ${all}=    API Result Should Be    ${response}    200
    ${found_names}=    Evaluate    [p["name"] for p in $found["products"]]
    List Should Contain Value    ${found_names}    ${AE_PRODUCT_1}[name]
    ${found_ids}=    Evaluate    [p["id"] for p in $found["products"]]
    ${all_ids}=    Evaluate    [p["id"] for p in $all["products"]]
    List Should Contain Sub List    ${all_ids}    ${found_ids}

TC_06 Search Without A Match Returns No Products
    [Documentation]    *Purpose:* A search with no match is not an error.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* search_product = zzzznothing
    ...
    ...    *Steps:*
    ...    - 1. Send POST /api/searchProduct
    ...
    ...    *Expected result:*
    ...    - responseCode 200
    ...    - Empty product list
    ...
    ...    *Priority:* P3, *Type:* Negative
    ${response}=    Search Product    zzzznothing
    ${body}=    API Result Should Be    ${response}    200
    Should Be Empty    ${body}[products]

TC_07 Search Without The Parameter Is Rejected
    [Documentation]    *Purpose:* The search word is mandatory.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* No body
    ...
    ...    *Steps:*
    ...    - 1. Send POST /api/searchProduct without search_product
    ...
    ...    *Expected result:*
    ...    - responseCode 400
    ...    - Message says search_product is missing
    ...
    ...    *Priority:* P2, *Type:* Negative
    ${response}=    Search Product
    API Result Should Be    ${response}    400
    ...    Bad request, search_product parameter is missing in POST request.

TC_08 New Account Can Be Created
    [Documentation]    *Purpose:* A user can register through the API.
    ...
    ...    *Preconditions:* None. The new account is deleted after the test.
    ...
    ...    *Test data:* Full profile from ae_test_data.py, unique email, AE_PASSWORD
    ...
    ...    *Steps:*
    ...    - 1. Build a profile with a unique email
    ...    - 2. Send POST /api/createAccount
    ...
    ...    *Expected result:*
    ...    - responseCode 201
    ...    - Message: User created!
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    ${profile}=    New Account Profile
    ${response}=    Create Ae Account    ${profile}    ${AE_PASSWORD}
    API Result Should Be    ${response}    201    User created!

TC_09 Duplicate Account Is Refused
    [Documentation]    *Purpose:* One email cannot register twice.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* The same profile again
    ...
    ...    *Steps:*
    ...    - 1. Create a temporary account
    ...    - 2. Send POST /api/createAccount with the same email
    ...
    ...    *Expected result:*
    ...    - responseCode 400
    ...    - Message: Email already exists!
    ...
    ...    *Priority:* P1, *Type:* Negative
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Create Ae Account    ${ACCOUNT}    ${AE_PASSWORD}
    API Result Should Be    ${response}    400    Email already exists!

TC_10 Account Without Email Is Refused
    [Documentation]    *Purpose:* Email is mandatory for registration.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* Full profile without email
    ...
    ...    *Steps:*
    ...    - 1. Send POST /api/createAccount
    ...
    ...    *Expected result:*
    ...    - responseCode 400
    ...    - Message says email is missing
    ...
    ...    *Priority:* P2, *Type:* Negative
    ${profile}=    Copy Dictionary    ${AE_PROFILE}
    ${response}=    Create Ae Account    ${profile}    ${AE_PASSWORD}
    API Result Should Be    ${response}    400    Bad request, email parameter is missing in POST request.

TC_11 Valid Login Is Verified
    [Documentation]    *Purpose:* Correct credentials are confirmed.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Account email and AE_PASSWORD
    ...
    ...    *Steps:*
    ...    - 1. Create a temporary account
    ...    - 2. Send POST /api/verifyLogin
    ...
    ...    *Expected result:*
    ...    - responseCode 200
    ...    - Message: User exists!
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Verify Login    ${ACCOUNT}[email]    ${AE_PASSWORD}
    API Result Should Be    ${response}    200    User exists!

TC_12 Wrong Password Is Not Verified
    [Documentation]    *Purpose:* A wrong password is refused.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Account email with the password wrong_password
    ...
    ...    *Steps:*
    ...    - 1. Create a temporary account
    ...    - 2. Send POST /api/verifyLogin
    ...
    ...    *Expected result:*
    ...    - responseCode 404
    ...    - Message: User not found!
    ...
    ...    *Priority:* P1, *Type:* Negative
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Verify Login    ${ACCOUNT}[email]    wrong_password
    API Result Should Be    ${response}    404    User not found!

TC_13 Login Check Without Email Is Rejected
    [Documentation]    *Purpose:* Login check needs both fields.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* password only
    ...
    ...    *Steps:*
    ...    - 1. Send POST /api/verifyLogin without email
    ...
    ...    *Expected result:*
    ...    - responseCode 400
    ...    - Message says email or password is missing
    ...
    ...    *Priority:* P2, *Type:* Negative
    ${response}=    Verify Login    password=wrong_password
    API Result Should Be    ${response}    400    ${MISSING_LOGIN_FIELD}

TC_14 Login Check Rejects Delete
    [Documentation]    *Purpose:* Login check rejects DELETE.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* No body
    ...
    ...    *Steps:*
    ...    - 1. Send DELETE /api/verifyLogin
    ...
    ...    *Expected result:*
    ...    - responseCode 405
    ...    - Message: This request method is not supported.
    ...
    ...    *Priority:* P3, *Type:* Negative
    ${response}=    Delete Verify Login
    API Result Should Be    ${response}    405    This request method is not supported.

TC_15 Account Details Match What Was Sent
    [Documentation]    *Purpose:* Stored details match the registration.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Account email
    ...
    ...    *Steps:*
    ...    - 1. Create a temporary account
    ...    - 2. Send GET /api/getUserDetailByEmail
    ...    - 3. Compare each field except mobile_number, which is not returned
    ...
    ...    *Expected result:*
    ...    - responseCode 200
    ...    - All returned fields match what was sent
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Get Account By Email    ${ACCOUNT}[email]
    ${body}=    API Result Should Be    ${response}    200
    # The response renames some of the request fields.
    &{response_names}=    Create Dictionary
    ...    birth_date=birth_day    firstname=first_name    lastname=last_name
    FOR    ${field}    ${value}    IN    &{ACCOUNT}
        IF    $field == "mobile_number"    CONTINUE
        ${key}=    Get From Dictionary    ${response_names}    ${field}    ${field}
        Should Be Equal    ${body}[user][${key}]    ${value}
    END

TC_16 Unknown Account Has No Details
    [Documentation]    *Purpose:* An unknown account has no details.
    ...
    ...    *Preconditions:* None.
    ...
    ...    *Test data:* An unused email
    ...
    ...    *Steps:*
    ...    - 1. Send GET /api/getUserDetailByEmail
    ...
    ...    *Expected result:*
    ...    - responseCode 404
    ...    - Message: Account not found with this email, try another email!
    ...
    ...    *Priority:* P2, *Type:* Negative
    ${email}=    New Email
    ${response}=    Get Account By Email    ${email}
    API Result Should Be    ${response}    404    Account not found with this email, try another email!

TC_17 Account Update Is Saved
    [Documentation]    *Purpose:* An update is saved.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* City changed to Mysuru
    ...
    ...    *Steps:*
    ...    - 1. Create a temporary account
    ...    - 2. Send PUT /api/updateAccount with the new city
    ...    - 3. Read the account back
    ...
    ...    *Expected result:*
    ...    - responseCode 200, User updated!
    ...    - The city is Mysuru
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    [Setup]    Create Temporary Account
    Set To Dictionary    ${ACCOUNT}    city=Mysuru
    ${response}=    Update Ae Account    ${ACCOUNT}    ${AE_PASSWORD}
    API Result Should Be    ${response}    200    User updated!
    ${response}=    Get Account By Email    ${ACCOUNT}[email]
    ${body}=    API Result Should Be    ${response}    200
    Should Be Equal    ${body}[user][city]    Mysuru

TC_18 Deleted Account Cannot Log In
    [Documentation]    *Purpose:* A deleted account is really gone.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Account email and AE_PASSWORD
    ...
    ...    *Steps:*
    ...    - 1. Create a temporary account
    ...    - 2. Send DELETE /api/deleteAccount
    ...    - 3. Send POST /api/verifyLogin
    ...
    ...    *Expected result:*
    ...    - Delete gives responseCode 200, Account deleted!
    ...    - Login then gives 404
    ...
    ...    *Priority:* P1, *Type:* Positive
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Delete Ae Account    ${ACCOUNT}[email]    ${AE_PASSWORD}
    API Result Should Be    ${response}    200    Account deleted!
    ${response}=    Verify Login    ${ACCOUNT}[email]    ${AE_PASSWORD}
    API Result Should Be    ${response}    404    User not found!

TC_19 Delete With Wrong Password Keeps The Account
    [Documentation]    *Purpose:* Only the right password can delete an account.
    ...
    ...    *Preconditions:* A temporary account, created through the API with a unique email. Deleted after the test.
    ...
    ...    *Test data:* Account email with the password wrong_password
    ...
    ...    *Steps:*
    ...    - 1. Create a temporary account
    ...    - 2. Send DELETE /api/deleteAccount with a wrong password
    ...    - 3. Send POST /api/verifyLogin with the right one
    ...
    ...    *Expected result:*
    ...    - Delete gives responseCode 404
    ...    - The account still logs in
    ...
    ...    *Priority:* P1, *Type:* Negative
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Delete Ae Account    ${ACCOUNT}[email]    wrong_password
    API Result Should Be    ${response}    404    Account not found!
    ${response}=    Verify Login    ${ACCOUNT}[email]    ${AE_PASSWORD}
    API Result Should Be    ${response}    200    User exists!
