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

- Backend: all JS files pass `node --check`; health OK; login OK; 46 products seeded across small/big/bulk with image URLs. Order history endpoints now include `imageUrl` for each item (verified via live order: `imageUrl: https://images.unsplash.com/...`).
- Flutter: `flutter analyze` → No issues found; `flutter build web` → Built successfully.
- Shop page: auto-advancing 4-banner carousel, search, Small/Big/Bulk filters, staggered animated grid; product cards now have hover-scale, entrance slide/fade, image loading indicator, name/price overlay and floating quick-add button.
- Product detail: real image with Hero shared-element animation (unique hero tags from shop/home lists), animated add-to-cart.
- Cart: animated item entrances, animated total, animated checkout success dialog, product thumbnails.
- Account: checkout/order history now shows product images with animated cards.
- Home page: auto-advancing flower banner carousel, order-type cards, stats strip, "Why Choose Us", "Shop by Occasion", Intro/About cards, Featured and Best Sellers horizontal image lists — all with staggered fade/slide entrance animations.
- Last verification after these changes: `flutter analyze` → No issues found; `flutter build web` → √ Built build\web.
- Images: 13 verified working free Unsplash flower photo URLs in `backend/src/db/seed.js` (all HTTP 200 image/jpeg), assigned round-robin to all 44 products — DB confirmed 13 distinct URLs, 44/44 products with images. Shop/Home banner URLs also replaced with verified ones. `seed.js` refreshes image URLs via UPDATE (does not delete products/orders).
- Design system applied: Primary Blue `#2457D6`, Secondary Violet `#7952C7`, Accent Orange `#FF8A35`, background `#F8F9FF`, surface `#FFFFFF`. `google_fonts` package added for Gelasio (headings) and Lato (body). All red colors replaced with new palette.
- API base URL in app: `http://localhost:5000/api` (change to `10.0.2.2` for Android emulator, LAN IP for physical device).
