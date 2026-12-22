"""Seed historical restaurant menu data into MarketExplorer."""
from decimal import Decimal, InvalidOperation
from getpass import getpass

from pwdlib import PasswordHash
from sqlalchemy import func, select

from backend.app.database import SessionLocal
from backend.app.models import Business, Category, Offering, Plaza, User


# A missing price means the size is not listed.
STAR_SIZES = ("Small", "Medium", "Large", "Party")
BROADWAY_SIZES = ("6 inch", "9 inch", "11 inch", "14 inch")

STAR_MENU = [
    ("Chicken Tikka Star Pizza", (750, 1400, 1900, 3100)),
    ("Fajita Chicken Star Pizza", (750, 1400, 1900, 3100)),
    ("Chicken Lover Star Pizza", (750, 1400, 1900, 3100)),
    ("Chicken Tandoori Star Pizza", (750, 1400, 1900, 3100)),
    ("Hot N Spicy Star Pizza", (750, 1400, 1900, 3100)),
    ("Euro Star Pizza", (750, 1400, 1900, 3100)),
    ("Chicken Supreme Star Pizza", (850, 1600, 2200, 3300)),
    ("Black Pepper Tikka Pizza", (850, 1600, 2200, 3300)),
    ("Cheese Lover Pizza", (850, 1600, 2200, 3300)),
    ("Chicken Mushroom Pizza", (850, 1600, 2200, 3300)),
    ("Cheezi Special Pizza", (1100, 1800, 2200, 3400)),
    ("Chicken Extreme Pizza", (1100, 1800, 2200, 3400)),
    ("Star Crown Crust Pizza", (1100, 1800, 2200, 3400)),
    ("Stuff Crust Pizza", (1100, 1800, 2200, 3400)),
]

BROADWAY_MENU = [
    ("Chicken Supreme Pizza", (None, 1550, 2150, 2700)),
    ("Crown Crust Special Pizza", (None, None, 2200, 2800)),
    ("Chef Special Pizza", (None, 1550, 2050, 2550)),
    ("Broadway Loaded Pizza", (750, 1550, 2200, 2600)),
    ("Broadway Pizza", (750, 1550, 2100, 2550)),
    ("Chicken BBQ Pizza", (750, 1550, 2100, 2550)),
    ("Crispy Chicken Pizza", (750, 1550, 2100, 2550)),
    ("Chicken Mushroom Pizza", (750, 1550, 2100, 2550)),
    ("Chicken Fajita Pizza", (750, 1550, 2100, 2550)),
    ("Peri Peri Pizza", (750, 1550, 2100, 2550)),
    ("Achari Pizza", (750, 1500, 2050, 2500)),
    ("Vegetable Pizza", (750, 1450, 2050, 2450)),
    ("Cheese Gold Pizza", (750, 1450, 2050, 2450)),
    ("Chicken Cheese Lover Pizza", (750, 1500, 2050, 2500)),
]

RESTAURANTS = [
    {
        "name": "Star Bites",
        "email": "starbites-demo@example.com",
        "plaza": "Noor Arcade",
        "address": "Noor Arcade, Commercial Market, Sector 9, near Allied Bank, KDA Kohat",
        "hours": "10:00 AM - 4:00 AM (as printed on menu)",
        "date": "30 January 2026",
        "sizes": STAR_SIZES,
        "menu": STAR_MENU,
    },
    {
        "name": "Broadway Eatery",
        "email": "broadway-demo@example.com",
        "plaza": "Al-Falah Extension Plaza",
        "address": "Al-Falah Extension Plaza, opposite Broadway Sweets & Bakers, Kohat Cantt",
        "hours": "Not recorded on source menu",
        "date": "4 January 2026",
        "sizes": BROADWAY_SIZES,
        "menu": BROADWAY_MENU,
    },
]


def read_coordinates(name):
    """Read and validate business coordinates."""
    while True:
        value = input(f"{name} coordinates (latitude, longitude): ").strip()
        try:
            lat, lon = (Decimal(x.strip()) for x in value.split(","))
            if not (lat.is_finite() and lon.is_finite()):
                raise ValueError
            if not (-90 <= lat <= 90 and -180 <= lon <= 180):
                raise ValueError
            if lat == 0 and lon == 0:
                raise ValueError
            return lat.quantize(Decimal("0.000001")), lon.quantize(Decimal("0.000001"))
        except (ValueError, InvalidOperation):
            print("Enter two valid map coordinates separated by a comma.")


def main():
    # Guard against duplicate businesses and demo accounts.
    with SessionLocal() as db:
        for restaurant in RESTAURANTS:
            business = db.scalar(select(Business).where(
                func.lower(Business.name) == restaurant["name"].lower()
            ))
            user = db.scalar(select(User).where(User.email == restaurant["email"]))
            if business is not None or user is not None:
                print(f"{restaurant['name']} or its demo user already exists. Nothing added.")
                return

    coordinates = {r["name"]: read_coordinates(r["name"]) for r in RESTAURANTS}

    # Local prototype accounts; not verified restaurant owners.
    password = getpass("Demo-owner password: ")
    if len(password) < 8:
        print("Password must be at least 8 characters. Nothing added.")
        return

    hasher = PasswordHash.recommended()
    # Insert all records in one atomic transaction.
    with SessionLocal.begin() as db:
        category = db.scalar(select(Category).where(
            func.lower(Category.name) == "fast food"
        ))
        if category is None:
            category = Category(name="Fast Food")
            db.add(category)
            db.flush()

        for restaurant in RESTAURANTS:
            plaza = db.scalar(select(Plaza).where(
                func.lower(Plaza.name) == restaurant["plaza"].lower()
            ))
            if plaza is None:
                plaza = Plaza(name=restaurant["plaza"], address=restaurant["address"])
                db.add(plaza)
                db.flush()

            owner = User(
                name=f"{restaurant['name']} Demo Owner",
                email=restaurant["email"],
                password_hash=hasher.hash(password),
            )
            db.add(owner)
            db.flush()

            lat, lon = coordinates[restaurant["name"]]
            business = Business(
                owner_id=owner.id,
                category_id=category.id,
                plaza_id=plaza.id,
                name=restaurant["name"],
                description=(
                    f"Local demonstration listing using menu photographed "
                    f"{restaurant['date']}. Prices are historical; current prices "
                    f"and ownership are not verified."
                ),
                opening_hours=restaurant["hours"],
                latitude=lat,
                longitude=lon,
            )
            db.add(business)
            db.flush()

            count = 0
            for pizza_name, prices in restaurant["menu"]:
                for size, price in zip(restaurant["sizes"], prices, strict=True):
                    if price is None:
                        continue
                    db.add(Offering(
                        business_id=business.id,
                        name=f"{pizza_name} ({size})",
                        type="product",
                        price=Decimal(price),
                        description=(
                            f"Printed size: {size}. Source menu: "
                            f"{restaurant['date']}; price not verified current."
                        ),
                    ))
                    count += 1
            print(f"Prepared {restaurant['name']}: {count} offerings.")

    print("Pizza catalogues inserted successfully.")
    print("Data source: January 2026 menus. Current prices not verified.")


if __name__ == "__main__":
    main()
