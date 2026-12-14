# 💐 Chandra Flower Shop

*"Every Flower Tells a Beautiful Story."*

A location-based flower shop marketplace built with:

- **Frontend:** Flutter + Dart (mobile & web app)
- **Backend:** Node.js + Express REST API
- **Database:** PostgreSQL (via `pg`)

Customers can place **small**, **big** and **bulk** flower orders. Products are
location-based — a customer only sees products available in their own city
(e.g. only Salem products for Salem customers).

Admins (known credentials) get sales / revenue stats, order list and product management.

The catalog ships with **200+ products across 10 flower categories**
(Jasmine, Rose, Marigold, Chrysanthemum, Tuberose, Kanakambaram, Traditional,
Bouquet, Seasonal, Pooja) — each with a free Pexels/Unsplash image.

---

## Folder Structure

```
chandra-flower-shop/
├── backend/                # Node.js + Express + PostgreSQL
│   ├── server.js
│   ├── package.json
│   ├── .env                # DATABASE_URL, JWT_SECRET (not committed)
│   ├── src/
│   │   ├── db.js
│   │   ├── db/
│   │   │   ├── schema.sql
│   │   │   ├── seed.js     # 200-product catalog, idempotent
│   │   │   └── migrate.js  # schema + seed in one step (used by Render)
│   │   ├── middleware/
│   │   │   ├── auth.js
│   │   │   └── admin.js
│   │   └── routes/
│   │       ├── authRoutes.js
│   │       ├── productRoutes.js   # + ?category= filter, /categories
│   │       ├── orderRoutes.js
│   │       └── adminRoutes.js
│   └── .gitignore
├── flutter_app/            # Flutter + Dart mobile app
│   ├── pubspec.yaml
│   ├── android/            # Android platform (APK builds)
│   └── lib/
│       ├── main.dart
│       ├── theme/app_theme.dart      # design tokens (v2)
│       ├── models/
│       ├── screens/                  # 14 screens (see below)
│       ├── services/api_service.dart
│       ├── state/
│       └── widgets/
│           ├── ui_kit.dart           # shared components
│           └── product_card.dart
├── render.yaml             # Render.com blueprint (API + Postgres)
├── .env                    # GitHub + Render API keys (not committed)
├── AGENT.md
└── README.md
```

### Screens (design system v2 — `stitch_chandra_floral_ui_system.zip`)

| Screen | File |
|--------|------|
| Splash (gradient ring logo) | `splash_screen.dart` |
| Welcome / landing (hero + feature sheet) | `landing_page.dart` |
| Login / Sign-up (segmented tabs) | `login_screen.dart` |
| Home shell (floating 4-tab nav) | `home_screen.dart` |
| Home (banner, categories, size tiles, picks) | `home_section.dart` |
| Shop (search, size segmented, grid/list) | `shop_screen.dart` |
| Product detail (hero photo, reviews, sticky bar) | `product_detail_screen.dart` |
| Cart (coupon, summary, sticky checkout) | `cart_screen.dart` |
| Checkout (address, slots, payment) | `checkout_screen.dart` |
| Order confirmed (timeline, actions) | `order_confirmed_screen.dart` |
| My Orders (Active/Past, 4-step timeline) | `orders_screen.dart` |
| Account (gradient profile, settings sheets) | `account_screen.dart` |
| Admin Dashboard (stats, chart, tabs) | `admin_screen.dart` |

---

## 1. Backend Setup (Node.js + PostgreSQL)

### Install backend dependencies

```bash
cd backend
npm install
```

### Create PostgreSQL database

Open pgAdmin / DBeaver or run **these exact PowerShell commands**:

```powershell
$env:PGPASSWORD="postgres"
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -c "CREATE DATABASE flower_shop;"
```

> ⚠️ In PowerShell, a quoted executable path MUST be prefixed with `&` (the call operator),
> otherwise you get `Unexpected token '-U'`. And without `$env:PGPASSWORD="postgres"`,
> psql will hang on a password prompt and then fail with `password authentication failed`.

### Run database schema + seed (one command)

```powershell
npm run migrate
```

This applies `schema.sql` (idempotent) and seeds the 200-product catalog.
`npm run seed` runs the seed alone.

### Start backend server

```powershell
npm start
```

> ⚠️ **EADDRINUSE on port 5000** means the backend is already running — this is normal,
> not an error. **Only run `npm start` once.** Verify with:
>
> ```powershell
> curl.exe http://localhost:5000/api/health
> ```
>
> If you really want to restart it, first stop the existing process:
>
> ```powershell
> Get-NetTCPConnection -LocalPort 5000 -State Listen | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }
> npm start
> ```

Backend will run at: `http://localhost:5000`

---

## 2. Flutter App Setup

### Install dependencies

```bash
cd flutter_app
flutter pub get
```

### Run the app (web)

```bash
flutter run -d chrome
```

### Build an APK

```bash
flutter build apk --release --dart-define=API_BASE=https://chandra-flower-shop-api.onrender.com/api
```

Output: `flutter_app/build/app/outputs/flutter-apk/app-release.apk`

> Without `--dart-define`, native builds default to the Render API automatically;
> web dev builds default to `http://localhost:5000/api`.

---

## 3. Default Credentials

### Customer

- Email: `demo@flower.com`
- Password: `demo123`
- Location: `salem`

### Admin (only known people)

- Email: `admin@flower.com`
- Password: `admin123`

---

## 4. Features Checklist

- ✅ Login / Sign-up with segmented tabs (email + password; Google/Phone OTP coming soon)
- ✅ Welcome screen with hero image + feature sheet
- ✅ Home: festival banner, category pills, size tiles, trending row, fresh picks grid, trust strip
- ✅ Shop: search, **SMALL / BIG / BULK** segmented filter, category filter, sort, grid/list toggle
- ✅ Product detail: hero photo, size chips, freshness strip, qty stepper, reviews, sticky add-to-cart
- ✅ Cart → Checkout (address, delivery slot, UPI/Card/COD) → Order confirmed with timeline
- ✅ My Orders: Active/Past tabs, 4-step order timeline, rider row
- ✅ Account: gradient profile card, edit profile / change password sheets, logout
- ✅ Admin: 2×2 stats, weekly revenue chart, orders to fulfil, stock alerts, product CRUD
- ✅ Floating bottom nav (Home · Shop · Orders · Account) + WhatsApp FAB
- ✅ Location-wise products (Salem products only visible to Salem users)
- ✅ 10-category flower catalog with free Pexels/Unsplash images

---

## 4.1 Design System (v2 — `stitch_chandra_floral_ui_system.zip`)

- **Primary Blue** `#2457D6` – primary buttons, active navigation, key controls.
- **Secondary Violet** `#7952C7` – premium collections, curated badges.
- **Accent Orange** `#FF8A35` – discount tags, offers, promotional CTAs.
- **Success** `#22A06B`, **Error** `#E5484D`, **WhatsApp** `#25D366`.
- **Background** `#F8F9FF`, **Surface** `#FFFFFF`, **Surface Subtle** `#F0F0FB`.
- **Typography:** Display/Headline/Price: Gelasio (serif), Body/Label: Lato (sans),
  Order IDs/mono: Spline Sans Mono — via `google_fonts`.
- **Shadows:** blue-tinted only (`0x142457D6`) — never neutral gray.
- **Shapes:** cards 18px, sheets/nav 24px, buttons 14px, pills full.
- **Motion:** 120ms state, 90ms press scale, 240ms surface enter.
- **Tagline:** "Every Flower Tells a Beautiful Story."

All tokens live in `flutter_app/lib/theme/app_theme.dart`;
shared components in `flutter_app/lib/widgets/ui_kit.dart`.

---

## 5. Deployment

### GitHub

Repository: **https://github.com/SunilAIDS/chandra-flower-shop**

```powershell
git add .
git commit -m "Chandra Flower Shop"
git push origin main
```

`.env` files and design zips are git-ignored (never pushed).

### Render (backend + managed Postgres)

- Blueprint: `render.yaml` at the repo root (API service + free Postgres).
- On every deploy, `npm run migrate` runs first (schema + 200-product seed).
- Health check: `GET /api/health`

API URL: `https://chandra-flower-shop-api.onrender.com`

Set the same `DATABASE_URL` / `JWT_SECRET` in the Render dashboard if you
create the service manually instead of from the blueprint.

---

## 6. Final Run Commands (All Together)

Open **two terminals**:

**Terminal 1 — Backend:**

```bash
cd backend
npm install
npm run migrate
npm run dev
```

**Terminal 2 — Flutter:**

```bash
cd flutter_app
flutter pub get
flutter run -d chrome
```

---

## 7. API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/auth/register | Register new customer |
| POST | /api/auth/login | Login (customer / admin) |
| GET | /api/auth/me | Get current user |
| PUT | /api/auth/profile | Update profile |
| PUT | /api/auth/password | Change password |
| GET | /api/products | Get products (`?size=` `?category=` `?location=`) |
| GET | /api/products/categories | Distinct categories + counts |
| GET | /api/products/:id | Get single product |
| GET | /api/orders | Get my orders |
| POST | /api/orders | Place order |
| GET | /api/admin/stats | Sales & revenue stats |
| GET | /api/admin/orders | All orders |
| GET | /api/admin/products | All products |
| POST | /api/admin/products | Add product |
| PUT | /api/admin/products/:id | Update product |
| DELETE | /api/admin/products/:id | Delete product |

> Auth: send `Authorization: Bearer <token>` (from login).
> Admin endpoints additionally require the `admin` role.
