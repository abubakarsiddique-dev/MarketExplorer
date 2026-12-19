from fastapi import APIRouter, Depends, HTTPException, Response
from sqlalchemy import select
from sqlalchemy.orm import Session

from backend.app.database import get_db
from backend.app.models import User, Business, Offering
from backend.app.schemas import OfferingInput, OfferingResponse
from backend.app.routers.auth import get_current_user


# Groups all catalogue-related API endpoints.
router = APIRouter(
    prefix="/owner/offerings",
    tags=["Catalogue Management"]
)


# ---------------- AUTHORIZATION ----------------

# Identifies the business owned by the authenticated user.
# This prevents customers and other owners from accessing
# a business's private catalogue management operations.
def get_my_business(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    business = db.scalar(
        select(Business).where(Business.owner_id == user.id)
    )

    # A user without a business cannot manage a catalogue.
    if business is None:
        raise HTTPException(
            status_code=403,
            detail="You do not own a business"
        )

    return business


# Retrieves an offering only if it belongs
# to the authenticated owner's business.
def get_owned_offering(offering_id, business_id, db):

    offering = db.scalar(
        select(Offering).where(
            Offering.id == offering_id,
            Offering.business_id == business_id
        )
    )

    # Prevents an owner from modifying another business's offering.
    if offering is None:
        raise HTTPException(
            status_code=404,
            detail="Offering not found"
        )

    return offering


# ---------------- READ ----------------

# Returns all products and services belonging
# to the authenticated owner's business.
@router.get("", response_model=list[OfferingResponse])
def list_offerings(
    business: Business = Depends(get_my_business),
    db: Session = Depends(get_db)
):
    statement = (
        select(Offering)
        .where(Offering.business_id == business.id)
        .order_by(Offering.id)
    )

    # Execute the query and return matching Offering objects.
    return db.scalars(statement).all()


# ---------------- CREATE ----------------

# Creates a new product or service in the owner's catalogue.
# HTTP 201 means a new resource was successfully created.
@router.post("", response_model=OfferingResponse, status_code=201)
def create_offering(
    data: OfferingInput,
    business: Business = Depends(get_my_business),
    db: Session = Depends(get_db)
):
    # Convert validated Pydantic data into a SQLAlchemy object.
    # The business ID comes from authentication, not the client.
    offering = Offering(
        business_id=business.id,
        **data.model_dump()
    )

    db.add(offering)       # Prepare the new database record.
    db.commit()            # Permanently save the record.
    db.refresh(offering)   # Retrieve generated database values.

    return offering


# ---------------- UPDATE ----------------

# Updates an existing offering after verifying its ownership.
@router.put("/{offering_id}", response_model=OfferingResponse)
def update_offering(
    offering_id: int,
    data: OfferingInput,
    business: Business = Depends(get_my_business),
    db: Session = Depends(get_db)
):
    offering = get_owned_offering(
        offering_id, business.id, db
    )

    # Apply each validated input field to the existing object.
    for field, value in data.model_dump().items():
        setattr(offering, field, value)

    db.commit()
    db.refresh(offering)

    return offering


# ---------------- DELETE ----------------

# Removes an offering after verifying its ownership.
@router.delete("/{offering_id}", status_code=204)
def delete_offering(
    offering_id: int,
    business: Business = Depends(get_my_business),
    db: Session = Depends(get_db)
):
    offering = get_owned_offering(
        offering_id, business.id, db
    )

    db.delete(offering)
    db.commit()

    # HTTP 204 means success with no response body.
    return Response(status_code=204)