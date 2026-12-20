# MarketExplorer

**Search first, travel second.**

MarketExplorer is a hyper-local marketplace app. Business owners publish the products and services they sell, with prices. Customers search for an item and compare prices across businesses before they go anywhere.

This is a BSSE Final Year Project at the Institute of Computing, Kohat University of Science and Technology (KUST).

- **Team:** Abu Bakar Siddique (Flutter mobile app), Muhammad Mubashir (FastAPI backend and PostgreSQL database)
- **Supervisor:** Dr. Muhammad Ali Zeb

## Mid-defense scope

Two modules are implemented end to end (mobile app, REST API and database):

| Module | What works |
|---|---|
| **Catalogue management** (business owners) | Log in, view own catalogue, add, edit and delete products or services, price in PKR |
| **Search and price comparison** (customers) | Search items across businesses, filter Products / Services, cheapest result highlighted, business rating shown |

Also included: JWT login, role-based UI (customer vs business owner), profile screens, light/dark/system theme with live switching, and responsive scaling.

## Tech stack

| Layer | Technology |
|---|---|
| Mobile app | Flutter (Dart), Riverpod 3, Dio, flutter_secure_storage, shared_preferences |
| Backend | Python, FastAPI, SQLAlchemy 2, Alembic, Pydantic, JWT (PyJWT), Argon2 password hashing |
| Database | PostgreSQL |

## Repository layout

```
MarketExplorer/
├── mobile/            Flutter app
│   ├── lib/
│   │   ├── core/      API client, token storage, theme, responsive helper, providers
│   │   └── features/  auth, catalogue, search, profile, settings, shell
│   │       └── <feature>/{domain,data,presentation}
│   └── test/          unit and widget tests
└── basho.backend/     FastAPI backend
    ├── backend/app/   routers, models, schemas, seed script
    └── migrations/    Alembic migrations
```

### How the app is structured

- **Feature-first folders**, each split into `domain` (models), `data` (repositories) and `presentation` (screens and controllers).
- **Repository pattern.** Screens talk to repository interfaces. `core/providers.dart` is the single place that decides which implementation is used (real API or mock data).
- **Riverpod** for state management and dependency injection.
- **Role detection:** the login response carries `business_id`. A `null` value means a customer account; any other value means a business owner. Each role gets its own navigation shell.

## Getting started

### Prerequisites

- Flutter SDK (stable channel) and an Android emulator or device
- Python 3 with `venv`
- PostgreSQL (with pgAdmin or `psql` to create a database)

### 1. Backend

Run these from the repository root (PowerShell shown; use the equivalent `source .venv/bin/activate` on macOS or Linux).

```powershell
cd basho.backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

Create an empty PostgreSQL database named `marketexplorer`, then create your environment file:

```powershell
copy .env.example .env
```

Open `.env` and set your own database password and a random JWT secret. A secret can be generated with:

```powershell
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

> **Never commit `.env`.** It is listed in the backend `.gitignore`.

Create the tables, load the demo data and start the server:

```powershell
python -m alembic upgrade head
python -m backend.app.seed
python -m uvicorn backend.app.main:app --reload
```

The seed script asks you to choose a password for the demo accounts. Interactive API documentation is at <http://127.0.0.1:8000/docs>.

### 2. Mobile app

```powershell
cd mobile
flutter pub get
flutter run
```

The app expects the backend at `http://10.0.2.2:8000`, which is how the Android emulator reaches the host machine's localhost.

For a **physical device** on the same Wi-Fi network:

1. Start the backend on all interfaces: `python -m uvicorn backend.app.main:app --reload --host 0.0.0.0`
2. Run the app with your computer's LAN IP:
   ```powershell
   flutter run --dart-define=API_BASE_URL=http://<YOUR-LAN-IP>:8000
   ```

> The Android manifest allows plain HTTP for local development only. Remove that setting and use HTTPS for any real deployment.

### Demo accounts

| Account | Role |
|---|---|
| `owner1@example.com` | Business owner |
| `owner2@example.com` | Business owner |
| `customer@example.com` | Customer |

The password is the one you chose when running the seed script.

## API overview

Base URL: `http://127.0.0.1:8000` (full schema at `/docs`).

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| POST | `/auth/login` | No | Returns `access_token`, `user_id`, `business_id` |
| GET | `/offerings/search?q=` | No | Search offerings across businesses (`q` is 1 to 150 characters) |
| GET | `/owner/offerings` | Bearer token | List the logged-in owner's offerings |
| POST | `/owner/offerings` | Bearer token | Create an offering |
| PUT | `/owner/offerings/{id}` | Bearer token | Update one of your offerings |
| DELETE | `/owner/offerings/{id}` | Bearer token | Delete one of your offerings |

Prices are returned as strings with two decimals, for example `"350.00"`. Owners can only change their own offerings.

## Tests

```powershell
cd mobile
flutter analyze
flutter test
```

The suite covers models, API repositories (with a fake HTTP adapter), the auth controller, the role-based shells, theme contrast and live theme switching, and the responsive helper.

## Roadmap

Planned after the mid-defense, following the project proposal:

- Business registration and a complete business profile
- Business detail screen and map view (OpenStreetMap)
- Reviews and ratings
- Image upload for offerings
- Token expiry handling
- Deployment

## Known limitations

- Demo data only; there is no self-registration endpoint yet.
- Plain HTTP is enabled for local development.
- Business name, category, address and opening hours are shown as "Coming soon" on the business profile.
