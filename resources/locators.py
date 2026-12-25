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

# AutomationExercise. The AE_ prefix keeps these apart from the locators above.

# Header and footer
AE_PRODUCTS_LINK = '.navbar-nav a[href="/products"]'
AE_CART_LINK = '.navbar-nav a[href="/view_cart"]'
AE_LOGIN_LINK = '.navbar-nav a[href="/login"]'
AE_LOGOUT_LINK = '.navbar-nav a[href="/logout"]'
AE_CONTACT_LINK = '.navbar-nav a[href="/contact_us"]'
AE_LOGGED_IN_NAME = ".navbar-nav li a b"
AE_SUBSCRIBE_EMAIL = "id=susbscribe_email"  # the site's own spelling
AE_SUBSCRIBE_BUTTON = "id=subscribe"
AE_SUBSCRIBE_MESSAGE = "#success-subscribe .alert-success"

# Login and signup
AE_LOGIN_EMAIL = '[data-qa="login-email"]'
AE_LOGIN_PASSWORD = '[data-qa="login-password"]'
AE_LOGIN_BUTTON = '[data-qa="login-button"]'
AE_LOGIN_ERROR = ".login-form form p"
AE_SIGNUP_NAME = '[data-qa="signup-name"]'
AE_SIGNUP_EMAIL = '[data-qa="signup-email"]'
AE_SIGNUP_BUTTON = '[data-qa="signup-button"]'
AE_SIGNUP_ERROR = ".signup-form form p"

# Account form
AE_TITLE_MR = "id=id_gender1"
AE_PASSWORD_INPUT = '[data-qa="password"]'
AE_BIRTH_DAY = '[data-qa="days"]'
AE_BIRTH_MONTH = '[data-qa="months"]'
AE_BIRTH_YEAR = '[data-qa="years"]'
AE_FIRST_NAME = '[data-qa="first_name"]'
AE_LAST_NAME = '[data-qa="last_name"]'
AE_COMPANY = '[data-qa="company"]'
AE_ADDRESS1 = '[data-qa="address"]'
AE_ADDRESS2 = '[data-qa="address2"]'
AE_COUNTRY = '[data-qa="country"]'
AE_STATE = '[data-qa="state"]'
AE_CITY = '[data-qa="city"]'
AE_ZIPCODE = '[data-qa="zipcode"]'
AE_MOBILE = '[data-qa="mobile_number"]'
AE_CREATE_ACCOUNT_BUTTON = '[data-qa="create-account"]'
AE_ACCOUNT_CREATED = '[data-qa="account-created"]'
AE_CONTINUE_BUTTON = '[data-qa="continue-button"]'

# Catalog
AE_HOME_HEADING = ".features_items h2.title"
AE_LIST_HEADING = ".features_items h2.title"
AE_CATEGORY_PANEL = "id=accordian"  # the site's own spelling
AE_BRAND_PANEL = ".brands_products"
AE_PRODUCT_CARDS = ".features_items .product-image-wrapper"
AE_PRODUCT_NAMES = ".features_items .productinfo p"
AE_SEARCH_INPUT = "id=search_product"
AE_SEARCH_BUTTON = "id=submit_search"
AE_WOMEN_CATEGORY = '#accordian a[href="#Women"]'
AE_WOMEN_DRESS = '#accordian a[href="/category_products/1"]'
AE_POLO_BRAND = '.brands_products a[href="/brand_products/Polo"]'

# Product details
AE_VIEW_PRODUCT = '.features_items a[href="/product_details/{id}"]'
AE_DETAIL_NAME = ".product-information h2"
AE_DETAIL_PANEL = ".product-information"
AE_QUANTITY_INPUT = "id=quantity"
AE_ADD_TO_CART_BUTTON = ".product-information button.cart"
AE_ADDED_TITLE = "#cartModal .modal-title"
AE_MODAL_VIEW_CART = '#cartModal a[href="/view_cart"]'

# Cart. Fill {id} with the product number.
AE_CART_ROWS = "#cart_info_table tbody tr"
AE_ROW_NAME = "#product-{id} .cart_description h4 a"
AE_ROW_PRICE = "#product-{id} .cart_price p"
AE_ROW_QUANTITY = "#product-{id} .cart_quantity button"
AE_ROW_TOTAL = "#product-{id} .cart_total_price"
AE_ROW_DELETE = "#product-{id} .cart_quantity_delete"
AE_EMPTY_CART = "id=empty_cart"
AE_CHECKOUT_BUTTON = ".check_out"
AE_CHECKOUT_MODAL = "#checkoutModal .modal-body"

# Checkout and payment
AE_DELIVERY_ADDRESS = "id=address_delivery"
AE_BILLING_ADDRESS = "id=address_invoice"
AE_PLACE_ORDER = 'a[href="/payment"]'
AE_CARD_NAME = '[data-qa="name-on-card"]'
AE_CARD_NUMBER = '[data-qa="card-number"]'
AE_CARD_CVC = '[data-qa="cvc"]'
AE_CARD_MONTH = '[data-qa="expiry-month"]'
AE_CARD_YEAR = '[data-qa="expiry-year"]'
AE_PAY_BUTTON = '[data-qa="pay-button"]'
AE_ORDER_PLACED = '[data-qa="order-placed"]'

# Contact us
AE_CONTACT_NAME = '[data-qa="name"]'
AE_CONTACT_EMAIL = '[data-qa="email"]'
AE_CONTACT_SUBJECT = '[data-qa="subject"]'
AE_CONTACT_MESSAGE = '[data-qa="message"]'
AE_CONTACT_FILE = 'input[name="upload_file"]'
AE_CONTACT_SUBMIT = '[data-qa="submit-button"]'
AE_CONTACT_SUCCESS = ".contact-form .status.alert-success"
