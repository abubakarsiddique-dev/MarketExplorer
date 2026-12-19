from decimal import Decimal
from typing import Literal
from pydantic import BaseModel, ConfigDict, Field


# ---------------- SEARCH SCHEMAS ----------------

# Defines the JSON response returned to customers
# when they search for a product or service.
class SearchResult(BaseModel):
    id: int
    business_id: int
    name: str
    business_name: str
    type: str
    price: Decimal
    business_rating: float | None


# ---------------- AUTHENTICATION SCHEMAS ----------------

# Defines the information required from the user to log in.
class LoginRequest(BaseModel):
    email: str
    password: str


# Defines the response returned after successful authentication.
class LoginResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_id: int
    business_id: int | None


# ---------------- CATALOGUE SCHEMAS ----------------

# Validates the data received when an owner
# creates or updates a product/service.
class OfferingInput(BaseModel):

    # Removes unnecessary whitespace from strings.
    model_config = ConfigDict(str_strip_whitespace=True)

    name: str = Field(min_length=1, max_length=150)

    # Only these two offering types are accepted.
    type: Literal["product", "service"]

    # Ensures the price is non-negative and matches
    # the NUMERIC(12, 2) database column.
    price: Decimal = Field(
        ge=0, max_digits=12, decimal_places=2
    )

    description: str | None = None
    image_url: str | None = None


# Defines the information returned after retrieving,
# creating or updating an offering.
class OfferingResponse(OfferingInput):

    # Allows Pydantic to read values directly
    # from SQLAlchemy model objects.
    model_config = ConfigDict(from_attributes=True)

    id: int
    business_id: int