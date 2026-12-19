from decimal import Decimal
from getpass import getpass

from pwdlib import PasswordHash
from sqlalchemy import select

from backend.app.database import SessionLocal
from backend.app.models import (
    User, Category, Plaza, Business, Offering, Review
)


password_hasher = PasswordHash.recommended()


def seed_database():
    with SessionLocal.begin() as db:

        # Prevent duplicate demo data
        existing = db.scalar(
            select(User).where(
                User.email == "owner1@example.com"
            )
        )

        if existing:
            print("Demo data already exists.")
            return

        password = getpass("Create a demo account password: ")

        if len(password) < 8:
            raise ValueError("Use at least 8 characters.")

        # Business categories
        categories = {}

        for name in [
            "Restaurant", "Fast Food", "Karahi/BBQ",
            "Ice Cream", "Hotel", "Laboratory"
        ]:
            category = Category(name=name)
            db.add(category)
            categories[name] = category

        # Demo plaza
        plaza = Plaza(
            name="Demo Plaza",
            address="Kohat - demonstration location"
        )
        db.add(plaza)

        # Demo accounts
        owner1 = User(
            name="Demo Owner A",
            email="owner1@example.com",
            password_hash=password_hasher.hash(password)
        )

        owner2 = User(
            name="Demo Owner B",
            email="owner2@example.com",
            password_hash=password_hasher.hash(password)
        )

        customer = User(
            name="Demo Customer",
            email="customer@example.com",
            password_hash=password_hasher.hash(password)
        )

        db.add_all([owner1, owner2, customer])
        db.flush()

        # Demo businesses
        shop1 = Business(
            owner_id=owner1.id,
            category_id=categories["Fast Food"].id,
            plaza_id=plaza.id,
            name="Demo Shop A",
            opening_hours="10 AM - 10 PM",
            latitude=Decimal("33.580000"),
            longitude=Decimal("71.440000")
        )

        shop2 = Business(
            owner_id=owner2.id,
            category_id=categories["Fast Food"].id,
            plaza_id=plaza.id,
            name="Demo Shop B",
            opening_hours="11 AM - 11 PM",
            latitude=Decimal("33.581000"),
            longitude=Decimal("71.441000")
        )

        db.add_all([shop1, shop2])
        db.flush()

        # Products
        db.add_all([
            Offering(
                business_id=shop1.id,
                name="Chicken Burger",
                type="product",
                price=Decimal("350.00")
            ),
            Offering(
                business_id=shop2.id,
                name="Chicken Burger",
                type="product",
                price=Decimal("420.00")
            ),
            Offering(
                business_id=shop1.id,
                name="French Fries",
                type="product",
                price=Decimal("180.00")
            ),
            Offering(
                business_id=shop2.id,
                name="French Fries",
                type="product",
                price=Decimal("150.00")
            )
        ])

        # Sample reviews
        db.add_all([
            Review(
                user_id=customer.id,
                business_id=shop1.id,
                rating=4,
                comment="Good food."
            ),
            Review(
                user_id=customer.id,
                business_id=shop2.id,
                rating=5,
                comment="Excellent service."
            )
        ])

    print("Demo data inserted successfully!")


if __name__ == "__main__":
    seed_database()