from fastapi import APIRouter, Depends, Query, HTTPException
from sqlalchemy import select, func
from sqlalchemy.orm import Session

from backend.app.database import get_db
from backend.app.models import Offering, Business, Review
from backend.app.schemas import SearchResult


router = APIRouter(prefix="/offerings", tags=["Search"])


@router.get("/search", response_model=list[SearchResult])
def search_offerings(
    q: str = Query(..., min_length=1, max_length=150),
    db: Session = Depends(get_db)
):
    q = q.strip()

    if not q:
        raise HTTPException(
            status_code=422,
            detail="Search query cannot be empty."
        )

    ratings = (
        select(
            Review.business_id,
            func.avg(Review.rating).label("business_rating")
        )
        .group_by(Review.business_id)
        .subquery()
    )

    statement = (
        select(
            Offering.id,
            Offering.business_id,
            Offering.name,
            Business.name.label("business_name"),
            Offering.type,
            Offering.price,
            ratings.c.business_rating
        )
        .select_from(Offering)
        .join(Business, Offering.business_id == Business.id)
        .outerjoin(ratings, Business.id == ratings.c.business_id)
        .where(Offering.name.icontains(q, autoescape=True))
        .order_by(Offering.price.asc(), Offering.id.asc())
    )

    return db.execute(statement).mappings().all()
