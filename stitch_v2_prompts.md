# Chandra Flower Shop — Stitch UI v2 Prompt Pack

> Paste **Section A** first (defines the design system), then paste each screen prompt from **Section B**
> (one at a time, in a new Stitch chat or the same session). Each prompt is fully standalone.

---

## SECTION A — Master design-system prompt (paste this first)

```
Design a premium mobile-app UI design system for "Chandra Flower Shop", a location-based
flower delivery marketplace app (Flutter, India — city: Salem). This is version 2 of the
design: keep the existing brand identity but elevate it to a polished, "show directly to
client" finish — richer depth, softer organic floral shapes, and editorial warmth.

CONTEXT & PERSONALITY
- Tagline: "Every Flower Tells a Beautiful Story."
- Family-owned, trustworthy, modern, warm, premium-but-friendly.
- Products: garlands, bouquets, loose pooja flowers (rose, jasmine, marigold, lotus),
  wedding decoration, indoor plants. Prices in ₹ (Indian Rupee).
- Order sizes are a core concept: SMALL (single use), BIG (function/wedding), BULK (wholesale).
- Products are city-filtered: customers only see flowers available in their own city.

COLOR TOKENS (keep these exact brand colors, refine their usage)
- primary: #2457D6 (royal cobalt — buttons, active nav, links)
- primary-container: #DCE1FF / on-primary-container: #00164D
- secondary: #7952C7 (violet — premium collections, curated badges)
- secondary-container: #EADDFF
- accent-orange: #FF8A35 (offers, discount tags) / container: #FFEDE5 / on: #743500
- background: #F8F9FF / surface: #FFFFFF / surface-subtle: #F0F0FB
- text primary: #20243A / secondary: #5D6172 / border: #E8EAF3
- success: #22A06B (freshness, delivered) / error: #E5484D
- v2 elevation: add ONE signature gradient (primary #2457D6 → secondary #7952C7) reserved
  for hero banners, primary CTA highlights, and the splash logo ring only.

TYPOGRAPHY (Google Fonts)
- Display/headings: Gelasio (serif, 600–700) — editorial warmth
- Body/UI: Lato (400/700) — product titles, prices, nav, buttons
- Mono: Spline Sans Mono — order IDs, OTP, timestamps
- Scale: display 28/34 mobile · headline-lg 24/30 · headline-md 20/26 ·
  title-lg 18/24 (Lato 700) · body 15/22 · label 13/18 · caption 12/16

SHAPE, DEPTH & MOTION
- Radius: cards 18px · buttons 14px · chips/badges 999px · sheets 24px top
- Shadow: soft blue-tinted shadow (0 8px 24px rgba(36,87,214,0.08)); no hard gray shadows
- Organic floral motif: subtle petal/blob shapes in background corners (opacity ≤ 6%),
  thin 1.5px line-art flower icons — never clip-art
- All cards, buttons, inputs follow consistent 16px horizontal page padding

GLOBAL COMPONENTS (define once, reuse on every screen)
1. Status bar + app bar (transparent over heroes, solid on scroll)
2. Bottom navigation: Home · Shop · Orders · Account — 4 tabs, filled icon when active,
   primary blue active, #5D6172 inactive, floating white rounded-24 bar with soft shadow
3. Primary button: filled #2457D6, white Lato 700 15px, 48px tall, radius 14,
   pressed = scale 0.98 + gradient
4. Secondary button: white surface, 1.5px #2457D6 border, blue label
5. Size-type chips: SMALL (blue tint), BIG (violet tint), BULK (orange tint) — always
   show price per unit when selected
6. Product card: 4:5 photo, heart favourite top-right, size chip overlay bottom-left of
   photo, name (Lato 700 15), ₹ price (Gelasio 700 17, primary), stock indicator
   ("Only 3 left" orange / "In stock" green), full-width Add button
7. Search field: 48px, #F0F0FB fill, leading search icon, radius 14
8. Category pill row: horizontal scroll, active = primary fill, inactive = white + border
9. Offer banner: orange-tinted gradient card with bold festival copy
10. City selector chip: location pin + city name, tappable, in every hero header
11. Status badges: pending (orange) · paid (blue) · shipped (violet) · delivered (green) ·
    cancelled (red) — pill, tinted background, dark text
12. Skeleton loaders (shimmer blue-tint), empty states (line-art flower + copy + CTA),
    error states with Retry, success toasts
13. WhatsApp float action button (green #25D366) on home/shop/product screens

SCREEN DIMENSIONS & OUTPUT RULES
- Mobile portrait 390 × 844, one self-contained HTML file per screen, inline CSS only,
  Google Fonts via <link>. Use real Unsplash flower photography URLs (direct
  images.unsplash.com links with w=800). No placeholders, no lorem ipsum — use real
  Indian flower-shop copy and ₹ prices. Label each screen clearly.

Now output the DESIGN SYSTEM DOCUMENT: front-matter (name/description), overview,
full color token table (yaml), typography scale (yaml), spacing/radius/shadow/motion
tokens, component specs with measurements, iconography & image direction, do's & don'ts.
```

---

## SECTION B — Screen prompts (paste one at a time)

Each screen prompt is standalone and includes a compact token reminder.

---

### B1 — Splash

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the SPLASH screen. Centered brand mark: a minimal line-art flower emblem inside a
primary→secondary gradient ring, brand name "Chandra Flower Shop" in Gelasio 700 28px,
tagline "Every Flower Tells a Beautiful Story." in Lato 15px #5D6172. Soft organic petal
shapes at 6% opacity in the background corners. Bottom: subtle loading indicator and
"Fresh flowers, delivered same day" caption. Feel: premium, calm, alive.
```

---

### B2 — Landing / Welcome

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the LANDING / WELCOME screen (first open, pre-login). Top 55%: full-bleed hero
photo of a vibrant South-Indian flower garland arrangement with gradient overlay
(transparent → #00164D at 70%). Overlaid: Gelasio headline "Fresh flowers for every
beautiful moment", Lato subcopy "Garlands, bouquets & pooja flowers — delivered fresh
across Salem". Bottom white sheet (radius 24 top): 3 trust rows (same-day delivery ·
farm-fresh guarantee · small, big & bulk orders), primary button "Get Started", text
button "I already have an account". Page dots if you add a 2-slide carousel.
```

---

### B3 — Login / Sign up

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the LOGIN / SIGN-UP screen. Top: small flower emblem + "Welcome back" (Gelasio
24). Card with inputs: Full name (sign-up only), Email, Password with show/hide eye.
CRITICAL: a "Choose your city" dropdown field (Salem, Erode, Namakkal, Coimbatore…) with
location-pin icon — products are location-based, so city is part of auth. Primary button
"Log In" / "Create Account" (segmented tab switch at top: Log in | Sign up). Below:
divider "or continue with", Google + Phone OTP buttons, footer legal line. Input style:
#F0F0FB fill, radius 14, blue focus border.
```

---

### B4 — Home

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the HOME screen (logged in, bottom nav: Home · Shop · Orders · Account — Home
active). Contents top→bottom:
1. App bar: greeting "Good morning, Priya 👋" + subcaption "What blooms today?",
   right side: bell icon with orange dot, and a city chip "📍 Salem ▾".
2. Search field "Search roses, garlands, bouquets…".
3. Offer banner (orange gradient): "Festival Fresh — 20% off wedding garlands" with
   "Shop now" pill, real photo of marigold garland on the right.
4. Category pills: All · Garlands · Bouquets · Pooja Flowers · Plants · Wedding Decor.
5. "Size for every occasion" 3-tile row: SMALL "Daily pooja" blue tint, BIG "Functions
   & weddings" violet tint, BULK "Wholesale" orange tint — each with icon + chevron.
6. "Trending today" horizontal product cards (photo, size chip, ₹ price, stock, + Add).
7. "Fresh picks for Salem" 2-column grid of product cards.
8. Trust strip: same-day delivery · farm fresh · 100% quality — line icons.
Bottom nav floating white rounded bar. WhatsApp green FAB above it right.
```

---

### B5 — Categories / Shop

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the SHOP / CATEGORIES screen (bottom nav: Shop active). Top app bar "Shop" with
city chip "📍 Salem ▾" and filter icon (badge "2"). Search field. Filter row:
- Size segmented control: All | SMALL | BIG | BULK (active = tinted per size: blue/
  violet/orange).
- Sort dropdown: Popular | Price low→high | Price high→low.
- Result count "124 fresh items" + grid/list toggle.
Then a 2-column product grid: 4:5 flower photos (real Unsplash), heart favourite,
size-type chip on photo, name Lato 700 15, ₹ price Gelasio 700 17 primary, stock line
("Only 3 left" orange / "In stock" green), full-width "+ Add" button. Show 6 products
with real Indian flower names and ₹ prices (e.g. Rose Garland 5ft ₹349, Jasmine
Malli Poo 100g ₹120, Marigold Bulk 1kg ₹260). Include one sold-out card (grayscale
photo + "Sold out" badge).
```

---

### B6 — Product Detail

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the PRODUCT DETAIL screen. Top: full-width photo carousel (3 dots) of a rose
garland with transparent app bar (back, share, heart) and "20% OFF" orange badge.
Content card overlapping photo (radius 24 top, bg #F8F9FF):
- Size-type chips row: SMALL ₹349 · BIG ₹899 · BULK ₹1,299/kg (selected = tinted fill;
  BULK selected shows "min 5 kg" hint).
- Title "Fresh Rose Garland — 5 ft" (Gelasio 24), subtitle "Hand-tied same morning ·
  Salem".
- Price row: ₹349 Gelasio 700 28 primary + struck ₹439 + orange "Save ₹90" pill.
- Freshness badge row: ✅ Farm fresh ✅ Same-day delivery ✅ 100% quality — green tint.
- Stock line: "Only 3 left — order before 6 PM for today's delivery" (orange).
- Quantity stepper (− 2 +) + "Today, 4–6 PM" delivery slot chip.
- Description paragraph (Lato 15, real copy about garland preparation).
- Accordion rows: Delivery & Returns · Care instructions.
- Reviews card: 4.9 ★ · 128 ratings with 2 real short reviews.
Sticky bottom bar: WhatsApp outline button + primary "Add to Cart · ₹349".
```

---

### B7 — Shopping Cart

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the SHOPPING CART screen. App bar "My Cart" + "3 items" caption. Delivery note
strip: green tint "📍 Delivering to Salem · Today, 4–6 PM" with Change link. Cart line
items (cards): photo 80×100, name, size chip (SMALL/BIG/BULK), unit price ₹, quantity
stepper, delete icon, line total right. Between items: orange bulk-suggestion banner
"Buying for an event? Add 5 kg marigold and save 15% →". Summary card: Subtotal ₹1,247,
Delivery ₹0 (green "FREE"), "Festival discount −₹120" (orange), Total ₹1,127 big Gelasio
primary. Coupon field "Apply coupon" + chip "FRESH20 applied ✓". Sticky bottom: total +
primary "Proceed to Checkout". Empty state variant note at bottom: line-art wilting
flower + "Your cart is empty" + "Browse fresh flowers" button.
```

---

### B8 — Checkout & Payment

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the CHECKOUT screen with 3-step progress indicator (Delivery → Payment → Confirm,
active primary, done ✓). Sections as white cards on #F8F9FF:
1. Delivery address card: name, phone, full Salem address, "Change" link, + Add address.
2. Delivery slot card: two selectable slots — "Today, 4–6 PM" (selected, blue border,
   green "On time" tag) and "Tomorrow, 8–10 AM".
3. Order summary mini: 2 item rows + "View all 3 items".
4. Payment methods (radio list): UPI / Google Pay (recommended, blue tint + logo text),
   Card, Cash on Delivery (+₹0 note). Selected = primary border.
5. Bill details card: Subtotal, Delivery FREE (green), Festival discount −₹120 (orange),
   Total ₹1,127 (Gelasio 700 22).
Sticky bottom: "Pay ₹1.127 securely" primary button with lock icon + caption
"100% secure payment".
```

---

### B9 — Order Confirmation

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the ORDER CONFIRMATION screen. Celebration moment: large success circle (green
#22A06B tint bg, check icon) with subtle confetti petals around it, "Order placed
successfully!" (Gelasio 24), subcopy "Your flowers are being hand-tied with care". White
card: Order ID in Spline Sans Mono (#ORD-2481), ETA chip "Arriving today, 4–6 PM" green,
item mini-list (2 rows), Total ₹1,127. Timeline preview (3 dots connected): Order placed
✓ (green) → Being prepared (primary, pulsing) → Out for delivery (gray). Actions:
primary "Track Order", secondary "WhatsApp us", text "Continue shopping". Caption:
"Freshness guaranteed or full refund."
```

---

### B10 — Orders / Tracking

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the MY ORDERS / TRACKING screen (bottom nav: Orders active). Segmented tabs:
Active | Past. Active tab selected, showing:
- Featured active order card: status badge "SHIPPED" violet pill, Order ID mono
  #ORD-2481, mini product photo, "3 items · ₹1,127", vertical timeline with 4 steps:
    Order placed ✓ green (Mon 9:12 AM, Spline Sans Mono timestamp)
    Being prepared ✓ green (Mon 10:40 AM — "Garlands hand-tied")
    Out for delivery ● primary pulsing (current — "Ravi is 2 km away" + rider row:
    avatar, name, call + WhatsApp icons)
    Delivered ○ gray (expected today, 6 PM)
  Action row: primary "View invoice", outline "Reorder".
- Second card below: past order, badge "DELIVERED" green, "Order again" button.
Empty state for Past tab: line-art flower + "No past orders yet".
```

---

### B11 — Account / Profile

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the ACCOUNT screen (bottom nav: Account active). Top: gradient
(primary→secondary) header card with avatar circle (initials "PS"), "Priya S.",
"priya@email.com", "📍 Salem" edit pencil. Stats row inside header: 12 Orders · 3
Favourites · ₹8.4k Saved (white text, divider lines). White cards below with grouped
list rows (icon in tinted circle, label, chevron): Profile details · Saved addresses
(2) · Payment methods · Notifications (toggle on) · Favourites; then Help group:
Contact support (WhatsApp) · FAQ · About Chandra Flower Shop · Rate the app; then a
red-text "Log out" row. Version caption "v2.0.0" centered. All rows 56px, Lato 15.
```

---

### B12 — Admin Dashboard

```
Using this design system for "Chandra Flower Shop" (flower delivery app, mobile 390×844,
self-contained HTML, Google Fonts Gelasio + Lato, colors: primary #2457D6, secondary
#7952C7, accent #FF8A35, bg #F8F9FF, surface #FFFFFF, text #20243A, success #22A06B):

Design the ADMIN DASHBOARD screen (for store admin, city: Salem). App bar "Admin
Dashboard" + city filter chip "📍 Salem ▾" + refresh icon. Contents:
1. Stat cards 2×2 grid: Revenue today ₹18,420 (green +12%), Orders today 46 (blue),
   Pending 8 (orange), Low stock 3 (red) — each with icon and delta caption.
2. Revenue mini bar-chart card: 7 bars (Mon–Sun), primary bars, today's bar gradient,
   y-labels ₹k.
3. "Orders to fulfil" list card: 3 rows — order ID mono, customer name, ₹ total,
   status pill (pending orange / paid blue / shipped violet), quick actions: Mark paid ✓,
   Ship → (chips), tap for more.
4. "Stock alerts" card: product rows with red "Low: 2 left" and "Restock" button.
5. "Add product" primary button card: opens form — name, description, price, stock,
   size-type chips (SMALL/BIG/BULK), city select, image URL.
Bottom tab bar variant: Dashboard · Orders · Products · Settings (Dashboard active).
```

---

## After Stitch generates

1. Download each screen's HTML + the design system `.md` from Stitch.
2. Hand them over for porting: the shopping screens map 1:1 to the Flutter app
   (`flutter_app/lib/screens/`), following AGENT.md rules (Gelasio/Lato via
   `google_fonts`, exact tokens above, `flutter analyze` → *No issues found*).
