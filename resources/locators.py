"""Every page locator, grouped by page. Loaded by Robot Framework as a variable file.

Write a locator as "id=<value>" or as a CSS selector.
"""

# Login page
USERNAME_INPUT = "id=user-name"
PASSWORD_INPUT = "id=password"
LOGIN_BUTTON = "id=login-button"
LOGIN_ERROR = '[data-test="error"]'

# Shared by the pages shown after login
PAGE_TITLE = ".title"

# Products page
ADD_BACKPACK_BUTTON = "id=add-to-cart-sauce-labs-backpack"
SORT_DROPDOWN = '[data-test="product-sort-container"]'
PRODUCT_PRICES = ".inventory_item_price"
CART_BADGE = ".shopping_cart_badge"
CART_LINK = ".shopping_cart_link"

# Cart page
CART_ITEM_NAMES = ".inventory_item_name"
