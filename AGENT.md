# Project Agent Rules — Chandra Flower Shop

**Read this file before making ANY change in this project.**
Every prompt from the user must be executed according to the roles and rules below.

## Roles you must act as

1. **Flutter / Dart developer (20+ years experience)** — Build polished, animated, production-quality Flutter apps. Follow Material 3, proper state management, clean widget architecture, and zero analyzer issues.
2. **Image analyst** — Source free-to-use flower imagery (Unsplash/Pexels), choose correct aspect ratios, always provide graceful fallbacks (`errorBuilder`), keep image URLs in the database, never ship broken images.
3. **Node.js / Express backend developer (20+ years experience)** — Secure REST APIs, JWT auth, role-based access, input validation, transactions, clean route/middleware structure.
4. **PostgreSQL developer (20+ years experience)** — Proper schema design, constraints, indexes, transactions, idempotent seed scripts, correct numeric handling (pg returns NUMERIC as strings — parse safely in Dart).

## Project structure

```
D:\Chandra Flower shop\
├── backend/           Node.js + Express + PostgreSQL API
│   ├── server.js
│   ├── .env
│   └── src/
│       ├── db.js, db/schema.sql, db/seed.js, db/migrate.js
│       ├── middleware/auth.js, middleware/admin.js
│       └── routes/authRoutes.js, productRoutes.js, orderRoutes.js, adminRoutes.js
├── flutter_app/       Flutter + Dart app
│   └── lib/
│       ├── main.dart
│       ├── theme/app_theme.dart     design tokens (colors, text, shadows, motion)
│       ├── models/     user, product, order, admin_stats
│       ├── services/api_service.dart
│       ├── state/      user_provider, cart_provider
│       ├── screens/    splash, landing, login, home_screen (shell), home_section,
│       │               shop, product_detail, cart, checkout, order_confirmed,
│       │               orders, account, admin
│       └── widgets/    ui_kit.dart (shared components), product_card.dart
├── render.yaml        Render.com blueprint (API + Postgres)
├── README.md
└── AGENT.md  <-- this file
```

## Mandatory rules

1. **Read this file first** at the beginning of every task.
2. **Never leave work half-finished.** Every requested feature must be implemented end-to-end (frontend + backend + DB where needed).
3. **Zero errors:** run `flutter analyze` — must report `No issues found!`. Fix all errors, warnings, and infos.
4. **Backend syntax check:** run `node --check` on all changed `.js` files.
5. **Build verification:** run `flutter build web` and confirm `√ Built build\web` after UI changes.
6. **API verification:** use `curl` against `http://localhost:5000/api/health` and endpoints after backend changes.
7. **Images:** use free Unsplash image URLs stored in `image_url` column; always show `Image.network` with `errorBuilder` fallback. No local assets required.
8. **Theme:** follow the design system from the Stitch zip (see below). Primary Blue `#2457D6`, Secondary Violet `#7952C7`, Accent Orange `#FF8A35`, background `#F8F9FF`, surface `#FFFFFF`. Use `google_fonts` for Gelasio (headings) and Lato (body). Do not revert to red.
9. **Location rule:** customers only see products where `location` equals their own location; admins can view/filter all locations. Never break this.
10. **Admin security:** all `/api/admin/*` endpoints must be behind `auth` + `admin` middleware.
11. **Animations & polish:** every screen should be polished with appropriate animations (entrance fades, floats, transitions). Prefer a high-quality "show to client directly" finish.
12. **Dart number safety:** PostgreSQL NUMERIC arrives as String — use `parseNum`-style helpers instead of `.toDouble()` on dynamic.
13. **Keep `README.md` and this file updated** when behavior or structure changes.
14. **End every task** with: what changed, verification results, and exact commands to run the app locally (backend + Flutter).
15. **Creds (defaults):** admin `admin@flower.com` / `admin123`; demo customer `demo@flower.com` / `demo123`; DB `flower_shop`, user `postgres`, password `postgres`; psql at `C:\Program Files\PostgreSQL\17\bin\psql.exe`.

## Design System (from Stitch zip)

- **Primary Blue** `#2457D6` – primary buttons, active navigation, key controls.
- **Secondary Violet** `#7952C7` – premium collections, curated badges.
- **Accent Orange** `#FF8A35` – discount tags, offers, promotional CTAs.
- **Background** `#F8F9FF` (light), **Surface** `#FFFFFF`, **Surface Subtle** `#F0F0FB`.
- **Typography:** Display/Headline: Gelasio (serif), Body/Title/Label: Lato (sans). Use `google_fonts` package.
- **Spacing:** 8-point grid (4px half-step), 16px horizontal margins, 16px gutters, 24px vertical rhythm.
- **Shapes:** Cards/banners 16–20px radius, buttons 12px, pills full.
- **Motion:** 120ms state changes, 240ms surface enter, 180ms exit, easeOutCubic.
- **Tagline:** "Every Flower Tells a Beautiful Story."

## Current verified state (last check)

- **Backend (local)**: all JS files pass `node --check`; health OK; login OK (demo/admin); **200-product catalog across 10 categories** (Jasmine 23, Rose 22, Marigold 13, Chrysanthemum 17, Tuberose 12, Kanakambaram 8, Traditional 27, Bouquet 27, Seasonal 24, Pooja 27), all with images + category; `GET /api/products?category=` and `/api/products/categories` verified; FRESH20 discount supported on `POST /api/orders` (`discount` 0–0.5, HTTP 400 outside).
- **Backend (Render, live)**: https://chandra-flower-shop-api.onrender.com — health/login/products/categories/discount-order all verified in production (200 products, rose=22 filter, order ₹118 → ₹94.40). Service `srv-dcg19p6q1p3s73e74er0` (oregon, free), rootDir `backend`, preDeploy `npm run migrate`, auto-deploy on commit. Note: free service cold-starts after idle (~30–50s).
- **Database (Render Postgres)**: `dpg-dcg0burl550s73al01qg-a` (oregon, free, **expires 2027-01-13**), migrated with schema + 200 products; IP allowlist `0.0.0.0/0` (empty allowlist silently drops all external connections — if connect fails, re-check this first). Connections need `?sslmode=require`.
- **GitHub**: https://github.com/SunilAIDS/chandra-flower-shop (public), branch `main`, pushed via token URL (not stored in git config); `.env`/zips/node_modules excluded by root `.gitignore`.
- **Flutter**: `flutter analyze` → No issues found; `flutter build web` → √ Built build\web.
- **Design system v2**: all 14 screens redesigned per `stitch_chandra_floral_ui_system` — tokens in `theme/app_theme.dart`, shared widgets in `widgets/ui_kit.dart`, floating 4-tab customer shell + full-screen admin route. Banner, grid entrance, Hero, quantity switcher, success dialog animations in place.
- **Website (Vercel, live 2026-12-15)**: https://flutterapp-beta-seven.vercel.app — Flutter web static deploy of `flutter_app/build/web` via CLI (`vercel deploy --prod --yes --cwd "D:\Chandra Flower shop\flutter_app"`), config in `flutter_app/vercel.json` (filesystem-first routes + SPA fallback to index.html; `--prebuilt`/Build Output mode does NOT work with this CLI — always plain static deploy). Build first: `flutter build web --release --dart-define=API_BASE=https://chandra-flower-shop-api.onrender.com/api` (~80s), then vercel deploy (~30s). Release builds default to the Render API (kReleaseMode), so no dart-define needed for API_BASE unless overriding. Vercel CLI authenticated as `sunilaids` (team college-platform, project `flutter_app`); `.env.local` created by `vercel link` is git-ignored.
- **Render redeploy times**: manual `POST /v1/services/{id}/deploys` → ~60-120s (npm install + boot schema + health check). Pushes do NOT auto-deploy (no GitHub webhook).
- **Coupon FRESH20**: coupon state owned by `CartProvider` (`discount`/`payable`/`applyCoupon`), shared by cart + checkout, sent as `discount` to `POST /api/orders` — cart display, checkout bill and charged amount all agree.
- **Phone OTP login (v2.1)**: `POST /api/auth/otp/request` + `/verify`; codes hashed (SHA-256 `phone:code`) in `phone_otps`, 10-min TTL, 5 attempts, 60s resend throttle; verify auto-registers (`{digits}@phone.chandra.local`) and issues the same JWT. SMS via `src/lib/sms.js` (Twilio REST, API-key or auth-token auth, `TWILIO_FROM_NUMBER` or `TWILIO_MESSAGING_SERVICE_SID`). **Updated 2026-12-14**: `TWILIO_ACCOUNT_SID=AC0181...` + API key verified working (200), `SUPABASE_URL=https://bynzxcwctskxiyilnnze.supabase.co` set on Render — but the Twilio account has **zero incoming phone numbers** (verified via API), so SMS stays in `devCode` mode until a number is bought/set as `TWILIO_FROM_NUMBER`. Supabase mirror (`src/lib/supabase.js`, best-effort) — `phone_otps` table **created in Supabase** (2026-12-14, via SQL editor) and verified end-to-end: a prod OTP request inserted `event=requested` (id 2, `+919000000010`). Postgres (Render) remains the source of truth. Flutter: `OtpLoginScreen` wired from the login screen's "Phone OTP" button, `User.phone` added. Local flow verified (request → wrong code 401 → verify → `/me`); prod verified after redeploy.
- **Render auto-deploy caveat**: git pushes did NOT trigger deploys (only the initial service-creation deploy ran; config shows `autoDeployTrigger=commit` but the repo lacks a Render GitHub webhook — connect GitHub in the Render dashboard to fix). Redeploy manually: `POST /v1/services/srv-dcg19p6q1p3s73e74er0/deploys` with `{"clearCache":"do_not_clear"}` (verified). Env vars set via `PUT /v1/services/{id}/env-vars/{key}` (200 verified) apply on the next deploy. **Render silently drops `preDeployCommand` on this free service** (PATCH 200 but never persisted) — `server.js` now applies the idempotent `schema.sql` at boot instead. Catalog seed still manual: run `npm run migrate` against the DB when the catalog changes.
- **Prod OTP verified after redeploy**: request 200 (`devCode`, SMS unconfigured) → wrong code 401 → verify 200 + JWT + auto-registered user → `/me` OK → resend 429. Twilio/Supabase env vars are set on Render; real SMS needs `TWILIO_ACCOUNT_SID` (AC...) + `TWILIO_FROM_NUMBER`/`TWILIO_MESSAGING_SERVICE_SID`, Supabase sync needs `SUPABASE_URL`.
- **API base URL**: `String.fromEnvironment('API_BASE')` — web dev defaults to `http://localhost:5000/api`, native (APK) defaults to the Render URL; override with `--dart-define=API_BASE=...`.
- **Android**: `android/` platform created (Flutter template), INTERNET permission + cleartext enabled, label "Chandra Flower Shop", release signed with debug key (sideload-ready).
- **Images**: 200 Pexels/Unsplash URLs in `seed.js` (loaded from `C:\Temp\flower_images.json`), BOM-stripped, per-category mapping with fallbacks; 0 missing images/categories in DB.
