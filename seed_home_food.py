"""Seed selected home-based food business menu offerings."""
from decimal import Decimal, InvalidOperation
from getpass import getpass

from pwdlib import PasswordHash
from sqlalchemy import func, select

from backend.app.database import SessionLocal
from backend.app.models import Business, Category, Offering, Plaza, User


BUSINESSES = [
    {
        "name": "Ana Homemade Bakes",
        "email": "ana-demo@example.com",
        "location": "Defence Colony (area)",
        "address": "Defence Colony, Kohat",
        "description": "Home-based food business offering freshly prepared momos, pizza and donuts.",
        "hours": "Not listed",
        "items": [
            ("Chicken Momos (6 pcs)", 399, "6 pieces"),
            ("Pizza (Small)", 649, "Listed flavours: seekh kabab, malai boti and chicken tikka"),
            ("Pizza (Medium)", 849, "Listed flavours: seekh kabab, malai boti and chicken tikka"),
            ("Pizza (Large)", 1299, "Listed flavours: seekh kabab, malai boti and chicken tikka"),
            ("Donuts (6 pcs)", 599, "6 pieces"),
        ],
        "source": "Supplied menu; date not printed",
    },
    {
        "name": "BK Bakers",
        "email": "bkbakers-demo@example.com",
        "location": "College Town Plaza",
        "address": "College Town Plaza, Kohat",
        "description": "Small food and bakery business. Menu lists College Town Plaza, 1st Floor, Shop #37.",
        "hours": "12:00 PM - 11:00 PM",
        "items": [
            ("Steam Momos", 250, "Portion size not specified"),
            ("Momos", 300, "Portion size not specified"),
            ("Mini Pizza", 300, "Mini size"),
            ("Donut", 80, "Listed as donut on menu"),
        ],
        "source": "Menu photographed 18 December 2026",
    },
]


def read_coordinates(name):
    """Read numerically valid prototype coordinates."""
    while True:
        try:
            lat, lon = (Decimal(v.strip()) for v in input(
                f"{name} coordinates (latitude, longitude): "
            ).split(","))
            # Enforce the same numerical bounds as the database.
            if not (lat.is_finite() and lon.is_finite()
                    and -90 <= lat <= 90 and -180 <= lon <= 180):
                raise ValueError
            return lat.quantize(Decimal("0.000001")), lon.quantize(Decimal("0.000001"))
        except (ValueError, InvalidOperation):
            print("Invalid coordinates. Latitude must be -90 to 90; longitude must be -180 to 180.")


def main():
    with SessionLocal() as db:
        for entry in BUSINESSES:
            existing = db.scalar(select(Business).where(
                func.lower(Business.name) == entry["name"].lower()
            ))
            existing_user = db.scalar(select(User).where(User.email == entry["email"]))
            if existing is not None or existing_user is not None:
                print(f"{entry['name']} already exists. No records added.")
                return

    pins = {entry["name"]: read_coordinates(entry["name"]) for entry in BUSINESSES}
    password = getpass("Demo-owner password: ")
    if len(password) < 8:
        print("Password must be at least 8 characters. No records added.")
        return

    hasher = PasswordHash.recommended()

    # One transaction preserves consistency if any insertion fails.
    with SessionLocal.begin() as db:
        category = db.scalar(select(Category).where(
            func.lower(Category.name) == "fast food"
        ))
        if category is None:
            category = Category(name="Fast Food")
            db.add(category)
            db.flush()

        for entry in BUSINESSES:
            # The existing schema requires a location reference for every business.
            # Defence Colony is a locality entry, not a physical plaza.
            plaza = db.scalar(select(Plaza).where(
                func.lower(Plaza.name) == entry["location"].lower()
            ))
            if plaza is None:
                plaza = Plaza(name=entry["location"], address=entry["address"])
                db.add(plaza)
                db.flush()

            owner = User(
                name=f"{entry['name']} Demo Owner",
                email=entry["email"],
                password_hash=hasher.hash(password),
            )
            db.add(owner)
            db.flush()

            lat, lon = pins[entry["name"]]
            business = Business(
                owner_id=owner.id,
                category_id=category.id,
                plaza_id=plaza.id,
                name=entry["name"],
                description=f"{entry['description']} Map coordinates are unverified prototype data.",
                opening_hours=entry["hours"],
                latitude=lat,
                longitude=lon,
            )
            db.add(business)
            db.flush()

            for name, price, details in entry["items"]:
                db.add(Offering(
                    business_id=business.id,
                    name=name,
                    type="product",
                    price=Decimal(price),
                    description=f"{details}. {entry['source']}. Current price not verified.",
                ))

            print(f"Prepared {entry['name']}: {len(entry['items'])} offerings.")

    print("Food catalogues inserted successfully.")
    print("Source: supplied menus. Prices and exact locations are not independently verified.")


if __name__ == "__main__":
    main()
