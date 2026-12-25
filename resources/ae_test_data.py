"""Made-up test data for AutomationExercise, loaded as a Robot variable file."""

__all__ = ["AE_PROFILE", "AE_CARD", "AE_PRODUCT_1", "AE_PRODUCT_2", "AE_SEARCH_TERM"]

# Field names are the ones the createAccount API expects. The email is added per test.
AE_PROFILE = {
    "name": "Test Shopper",
    "title": "Mr",
    "birth_date": "1",
    "birth_month": "1",
    "birth_year": "1990",
    "firstname": "Test",
    "lastname": "Shopper",
    "company": "Example Company",
    "address1": "1 Test Street",
    "address2": "Unit 2",
    "country": "India",
    "zipcode": "560001",
    "state": "Karnataka",
    "city": "Bengaluru",
    "mobile_number": "0000000000",
}

# Not a real card. The practice site accepts any digits.
AE_CARD = {"name": "Test Shopper", "number": "4111111111111111",
           "cvc": "123", "month": "12", "year": "2030"}

AE_PRODUCT_1 = {"id": "1", "name": "Blue Top", "price": "Rs. 500", "brand": "Polo",
                "category": "Women > Tops"}
AE_PRODUCT_2 = {"id": "2", "name": "Men Tshirt", "price": "Rs. 400"}

AE_SEARCH_TERM = "top"
