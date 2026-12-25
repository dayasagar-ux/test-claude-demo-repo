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
    [Tags]    smoke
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
    ${response}=    Post To Products List
    API Result Should Be    ${response}    405    ${NOT_SUPPORTED}

TC_03 Brands List Has The Expected Structure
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
    ${response}=    Put To Brands List
    API Result Should Be    ${response}    405    ${NOT_SUPPORTED}

TC_05 Search Returns Matching Products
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
    ${response}=    Search Product    zzzznothing
    ${body}=    API Result Should Be    ${response}    200
    Should Be Empty    ${body}[products]

TC_07 Search Without The Parameter Is Rejected
    ${response}=    Search Product
    API Result Should Be    ${response}    400
    ...    Bad request, search_product parameter is missing in POST request.

TC_08 New Account Can Be Created
    [Tags]    smoke
    ${profile}=    New Account Profile
    ${response}=    Create Ae Account    ${profile}    ${AE_PASSWORD}
    API Result Should Be    ${response}    201    User created!

TC_09 Duplicate Account Is Refused
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Create Ae Account    ${ACCOUNT}    ${AE_PASSWORD}
    API Result Should Be    ${response}    400    Email already exists!

TC_10 Account Without Email Is Refused
    ${profile}=    Copy Dictionary    ${AE_PROFILE}
    ${response}=    Create Ae Account    ${profile}    ${AE_PASSWORD}
    API Result Should Be    ${response}    400    Bad request, email parameter is missing in POST request.

TC_11 Valid Login Is Verified
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Verify Login    ${ACCOUNT}[email]    ${AE_PASSWORD}
    API Result Should Be    ${response}    200    User exists!

TC_12 Wrong Password Is Not Verified
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Verify Login    ${ACCOUNT}[email]    wrong_password
    API Result Should Be    ${response}    404    User not found!

TC_13 Login Check Without Email Is Rejected
    ${response}=    Verify Login    password=wrong_password
    API Result Should Be    ${response}    400    ${MISSING_LOGIN_FIELD}

TC_14 Login Check Rejects Delete
    ${response}=    Delete Verify Login
    API Result Should Be    ${response}    405    This request method is not supported.

TC_15 Account Details Match What Was Sent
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
    ${email}=    New Email
    ${response}=    Get Account By Email    ${email}
    API Result Should Be    ${response}    404    Account not found with this email, try another email!

TC_17 Account Update Is Saved
    [Tags]    smoke
    [Setup]    Create Temporary Account
    Set To Dictionary    ${ACCOUNT}    city=Mysuru
    ${response}=    Update Ae Account    ${ACCOUNT}    ${AE_PASSWORD}
    API Result Should Be    ${response}    200    User updated!
    ${response}=    Get Account By Email    ${ACCOUNT}[email]
    ${body}=    API Result Should Be    ${response}    200
    Should Be Equal    ${body}[user][city]    Mysuru

TC_18 Deleted Account Cannot Log In
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Delete Ae Account    ${ACCOUNT}[email]    ${AE_PASSWORD}
    API Result Should Be    ${response}    200    Account deleted!
    ${response}=    Verify Login    ${ACCOUNT}[email]    ${AE_PASSWORD}
    API Result Should Be    ${response}    404    User not found!

TC_19 Delete With Wrong Password Keeps The Account
    [Tags]    smoke
    [Setup]    Create Temporary Account
    ${response}=    Delete Ae Account    ${ACCOUNT}[email]    wrong_password
    API Result Should Be    ${response}    404    Account not found!
    ${response}=    Verify Login    ${ACCOUNT}[email]    ${AE_PASSWORD}
    API Result Should Be    ${response}    200    User exists!
