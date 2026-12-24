*** Settings ***
Documentation     Steps and checks for the products and cart pages.
Resource          common_keywords.robot

*** Keywords ***
Add Backpack To Cart
    Click On    ${ADD_BACKPACK_BUTTON}

Cart Badge Should Show
    [Arguments]    ${expected}
    ${count}=    Read Text    ${CART_BADGE}
    Should Be Equal    ${count}    ${expected}

Open Cart
    Click On    ${CART_LINK}
    # Waiting for the cart title avoids reading the product list page.
    Wait Until Keyword Succeeds    ${TIMEOUT}    200ms    Page Title Should Be    Your Cart

Cart Should Contain Only
    [Arguments]    ${product}
    ${names}=    Read All Texts    ${CART_ITEM_NAMES}
    Length Should Be    ${names}    1
    Should Be Equal    ${names}[0]    ${product}

Read Product Prices
    ${texts}=    Read All Texts    ${PRODUCT_PRICES}
    ${prices}=    Evaluate    [float(text.lstrip("$")) for text in $texts]
    RETURN    ${prices}

Sort Products By Price Low To High
    Choose Option    ${SORT_DROPDOWN}    lohi

Product Prices Should Be Sorted Low To High
    [Arguments]    ${prices_before_sorting}
    ${actual}=    Read Product Prices
    ${expected}=    Evaluate    sorted($prices_before_sorting)
    Should Be Equal    ${actual}    ${expected}
