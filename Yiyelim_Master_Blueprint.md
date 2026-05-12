# Yiyelim — Master Blueprint
**Burger Yiyelim • تطبيق سلسلة برجر ييلم — بغداد**

> A SwiftUI-first, RTL-native iOS app for an Iraqi burger chain (Adhamiya · Zayouna · Iraq Mall). Single-tenant, in-memory state, ready to be wired to a real backend.

---

## 1. Product Snapshot

| Field | Value |
|---|---|
| App name | **Yiyelim** (Burger Yiyelim — برجر ييلم) |
| Bundle ID | `Yiyelim.Yiyelim` |
| Version | 1.0 |
| Platforms | iOS / iPadOS (`TARGETED_DEVICE_FAMILY = 1,2`) |
| Deployment target | iOS 26.4 |
| Language | Swift 5.0 |
| UI framework | SwiftUI (iOS 17+ `@Observable`, MapKit, SF Symbols) |
| Locale | Arabic (Iraq) — `ar_IQ` |
| Layout direction | Forced **RTL** at the root |
| Currency | IQD (د.ع) with Arabic grouping |
| Persistence | In-memory only (no DB / network yet) |

**Elevator pitch (Ar):** سلسلة برجر ييلم الأشهر في تركيا — الآن في بغداد. اطلب توصيلاً سريعاً خلال ٣٥ دقيقة، أو استلم من أقرب فرع.

---

## 2. Tech Stack & Conventions

- **SwiftUI** with `NavigationStack`, `TabView`, `.sheet`, `.searchable`, `LazyVStack`.
- **State management:** `@Observable` (iOS 17 Observation framework) — `CartStore`, `OrderStore`. Injected via `.environment(...)` at the root.
- **Concurrency:** `Task` + `MainActor`; order-status simulator uses cooperative `Task.sleep`.
- **MapKit:** `Map(position:selection:)` with `Marker` / `Annotation` / `MapPolyline`; `MKMapItem.openInMaps()` for deep-linking.
- **CoreLocation:** `CLLocationCoordinate2D`, distance-based `nearest(to:)`.
- **SF Symbols** for every icon (no bitmap glyphs).
- **Image assets** in `Assets.xcassets` (one `.imageset` per dish, named uppercase exactly like menu entries — e.g. `KASAP.BURGER`, `BBQ WINGS`).
- **Styling token:** all colors funnel through `BrandColor`; gradients live on `LinearGradient` extensions.
- **No third-party packages.** Pure first-party Apple SDKs.

---

## 3. Project Structure

```
Yiyelim/
├── YiyelimApp.swift               # @main · light scheme only
├── App/
│   ├── RootView.swift             # TabView · forces RTL · injects stores
│   └── Theme.swift                # BrandColor · LinearGradient · CurrencyFormatter
├── Stores/
│   ├── CartStore.swift            # @Observable cart (add/inc/dec/clear)
│   └── OrderStore.swift           # @Observable @MainActor orders + status simulator
├── Models/
│   ├── MenuItem.swift             # MenuCategory · ItemBadge · MenuItem · Variant · SizeOption
│   ├── CartItem.swift             # one line on the cart
│   ├── Order.swift                # OrderType · OrderStatus · Order
│   └── Branch.swift               # Branch + Equatable/Hashable by id
├── Data/
│   ├── MenuData.swift             # 100% of the menu, hardcoded (13 categories)
│   └── BranchData.swift           # 3 Baghdad branches + nearest(to:) helper
├── Components/
│   ├── ItemThumbnail.swift        # rounded tile · falls back to icon when image missing
│   ├── PriceTag.swift             # IQD formatter w/ ar_IQ grouping
│   ├── PrimaryButton.swift        # PrimaryButton + SecondaryButton
│   └── SectionHeader.swift        # title + optional subtitle + trailing slot
├── Views/
│   ├── Home/HomeView.swift        # hero · branches · categories · featured · promo
│   ├── Menu/
│   │   ├── MenuView.swift         # sticky category strip + searchable list
│   │   ├── MenuItemCard.swift     # MenuItemCard + CompactMenuCard
│   │   └── MenuItemDetailView.swift  # variants · qty · note · added-toast
│   ├── Cart/
│   │   ├── CartView.swift         # list + summary + safe-area CTA · empty state
│   │   └── CheckoutView.swift     # type · branch · customer · address · summary
│   ├── Orders/
│   │   ├── OrdersView.swift       # active vs past sections
│   │   └── OrderTrackingView.swift   # map + status card + timeline + actions
│   └── Branches/BranchesView.swift   # Map + horizontal branch cards
└── Assets.xcassets                # AppIcon + 1 imageset per menu item
```

---

## 4. App Shell & Navigation

`RootView` defines five tabs, in RTL order they appear right-to-left in the tab bar:

| Tab (`AppTab`) | Icon | Title (Ar) | Root view |
|---|---|---|---|
| `.home` | `house.fill` | الرئيسية | `HomeView` |
| `.menu` | `menucard.fill` | المنيو | `MenuView` |
| `.cart` | `cart.fill` | السلة | `CartView` (badged with `cart.itemCount`) |
| `.orders` | `bag.fill` | طلباتي | `OrdersView` |
| `.branches` | `mappin.and.ellipse` | الفروع | `BranchesView` |

Cross-tab navigation is done by mutating `selectedTab: AppTab` (passed as `@Binding` into Home / Cart / Orders). The whole tree is wrapped in `.environment(\.layoutDirection, .rightToLeft)`.

---

## 5. Domain Model

### 5.1 `MenuItem`
```
id: String                  // stable slug, e.g. "kasap-burger"
nameAr / nameEn: String
descriptionAr: String       // ingredient bullets joined by " • "
category: MenuCategory
variants: [Variant]         // 1..n size/price options
badge: ItemBadge?           // favorite / hot / new
imageName: String?          // matches Assets.xcassets entry name
basePrice: Int              // min(priceIQD across variants)
```

### 5.2 `MenuCategory` (13 cases)
`beefBurger`, `americanStyle`, `specialBeef`, `smashBurger`, `chickenBurger`, `twuster`, `chickenTender`, `chickenWings`, `macAndFries`, `dietAndSalad`, `frenchFries`, `sauces`, `kidsMeal`.

Each carries: `titleAr`, `titleEn`, `systemIcon` (SF Symbol), and a `hue: Color` used to color category circles and detail-screen hero gradients.

### 5.3 `MenuItem.SizeOption`
`sandwichOnly`, `meal`, `medium`, `large`, `sixPieces`, `twelvePieces`, `withoutSauce`, `withSauce`, `single`. Each has an Arabic label and an SF Symbol icon.

### 5.4 `ItemBadge`
`favorite` (الأكثر طلباً · yellow), `hot` (حار · red), `new` (جديد · green).

### 5.5 `CartItem`
`id: UUID · item · variant · quantity · note`. `lineTotal = variant.priceIQD * quantity`.

### 5.6 `Order`
```
id: "Y-####"  (random 1000..9999)
placedAt, statusUpdatedAt: Date
items: [CartItem]
subtotal, deliveryFee, total: Int   // delivery = 2000 IQD, pickup = 0
type: OrderType                     // .delivery | .pickup
branch: Branch
address, customerName, customerPhone: String
status: OrderStatus                 // received → preparing → grilling → packing → onTheWay → delivered
estimatedMinutes: Int               // 35 (delivery) | 18 (pickup)
```

### 5.7 `OrderStatus` (Comparable)
`received(0) · preparing(1) · grilling(2) · packing(3) · onTheWay(4) · delivered(5)`. Each has both standard and **pickup-specific** Arabic title/icon (e.g. `onTheWay` → "جاهز للاستلام" + `bag.fill.badge.plus`).

### 5.8 `Branch`
```
id, nameAr, nameEn, addressAr
phones: [String]                    // tel: deep links
coordinate: CLLocationCoordinate2D
openingHoursAr: String
```

---

## 6. State Stores

### 6.1 `CartStore` (`@Observable`)
- `lines: [CartItem]`, derived `itemCount`, `subtotal`, `isEmpty`.
- `add(_:variant:quantity:note:)` **merges** if (itemID + size + note) already exists.
- `increment` / `decrement` (decrement removes when quantity hits 0).
- `remove(_:)`, `clear()`.

### 6.2 `OrderStore` (`@Observable @MainActor`)
- `orders: [Order]` (newest first).
- `activeOrders` / `pastOrders` partitioned by `status == .delivered`.
- `place(items:type:branch:address:customerName:customerPhone:)` builds an `Order`, inserts at index 0, then kicks off `startSimulation(orderId:)`.
- **Status simulator** advances through stages with these delays (nanoseconds):
  - `preparing` after 8 s
  - `grilling` after +10 s
  - `packing` after +8 s
  - `onTheWay` after +10 s
  - `delivered` after +18 s (skipped for pickup orders — they end at `onTheWay` = "جاهز للاستلام")

> Only one simulation task runs at a time (`simulationTask?.cancel()` on each new place).

---

## 7. Theme & Visual Language

### 7.1 Brand colors (`Theme.swift`)
| Token | RGB | Use |
|---|---|---|
| `primary` | `0.98 / 0.46 / 0.10` | CTAs, accents, selected chips |
| `primaryDeep` | `0.92 / 0.36 / 0.05` | gradient end, price text |
| `accentYellow` | `1.00 / 0.78 / 0.20` | promo cards, "favorite" badge |
| `accentRed` | `0.93 / 0.25 / 0.20` | driver pin, "hot" badge |
| `warmCream` | `1.00 / 0.96 / 0.92` | empty-state circle, soft surfaces |
| `darkBrown` | `0.25 / 0.15 / 0.10` | primary text |
| `cardSurface` | `systemBackground` | cards |
| `groupedBackground` | `systemGroupedBackground` | screen background |

### 7.2 Gradients
- `LinearGradient.brandHero` — `primary → primaryDeep` (CTAs, hero banners).
- `LinearGradient.brandWarm` — yellow→orange wash.
- `LinearGradient.categoryGradient(for:)` — per-category tint, used in thumbnails and detail hero.

### 7.3 Currency
```swift
CurrencyFormatter.iqd(8500)  // → "٨٬٥٠٠ د.ع" (locale ar_IQ, decimal grouping)
```

### 7.4 Component primitives
- `PrimaryButton(title:icon:isLoading:action:)` — pill, brand-gradient fill, drop shadow.
- `SecondaryButton(title:icon:action:)` — outlined.
- `PriceTag(priceIQD:compact:)` — animated `contentTransition(.numericText())`.
- `SectionHeader(titleAr:subtitle:trailing:)` — leading title + optional right slot.
- `ItemThumbnail` — uses the actual image if it exists in the catalog; otherwise renders the category icon on a gradient circle.
- `BadgeChip(badge:)` — small colored capsule with icon + label.

---

## 8. Screen-by-Screen Specification

### 8.1 Home (`HomeView`)
1. **Hero banner** — brand gradient + decorative bubbles + headline "سلسلة برجر ييلم الأشهر في تركيا" + branch teaser + "اطلب الآن" button → switches to Menu tab.
2. **Branch strip** — horizontal capsule list of branches with green "مفتوح الآن" label, tap → Branches tab.
3. **Categories grid** — horizontal scroll of every non-empty category (icon circle + name + item count); tap → Menu tab.
4. **Featured section** — `MenuData.featured` (everything that has a `badge`), rendered as `CompactMenuCard`. Tap opens detail sheet **right here** (without leaving Home).
5. **Promo card** — "توصيل سريع" cream card.

### 8.2 Menu (`MenuView`)
- Pinned sticky header with `CategoryChip` strip (auto-scrolls selected chip to center via `ScrollViewReader`).
- Body lists `MenuData.items(in: selectedCategory)` as `MenuItemCard`.
- `.searchable` overrides category and matches against `nameAr`, `nameEn`, `descriptionAr` across **all** items.
- Tap → `MenuItemDetailView` sheet with drag indicator.

### 8.3 Item Detail (`MenuItemDetailView`)
- 460 pt hero with category gradient + dish image (or hierarchical SF Symbol fallback).
- Title (Ar), subtitle (En), description bullets.
- **Variant picker** as a 2-column grid (only shown when `variants.count > 1`).
- **Quantity stepper** 1–20.
- **Note** TextField ("مثلاً: بدون مخلل") with vertical growth.
- Sticky footer: live `PriceTag(selectedVariant.priceIQD * quantity)` + "أضف للسلة" PrimaryButton.
- On add: green toast "تمت الإضافة إلى السلة", auto-dismiss after 1.4 s.

### 8.4 Cart (`CartView`)
- **Empty state:** cream circle + "سلتك فارغة" + CTA "تصفح المنيو".
- **List:** `CartLineRow` (thumbnail · name · size · note · `+ qty –`/trash) + summary card.
- **Safe-area inset** bottom bar with subtotal + "متابعة الطلب" → `CheckoutView` sheet.

### 8.5 Checkout (`CheckoutView`)
- **Type picker:** Delivery (`scooter`) vs Pickup (`bag.fill`) — large cards.
- **Branch picker:** radio rows for the 3 branches.
- **Customer info:** name (`person.fill`) + phone (`phone.fill`, `.phonePad`).
- **Address** (delivery only): multi-line text "المنطقة، الشارع، أقرب نقطة دالة".
- **Live summary card:** per-line items, subtotal, delivery fee (or "مجاني"), grand total.
- **Validation (`canPlace`):** name non-empty AND phone ≥ 10 chars AND (pickup OR address non-empty).
- **Submit:** disables button → 1 s artificial delay → `OrderStore.place(...)` → clear cart → `onPlaced()` switches to Orders tab.

### 8.6 Orders (`OrdersView`)
- Empty: bag icon + "لا توجد طلبات بعد" + "اطلب الآن" CTA.
- Two `SectionHeader` sections: **قيد التحضير** (accent) and **الطلبات السابقة** (gray).
- Each row: order id, status title, branch, item count, total, and (for active) a `ProgressView` of `status.rawValue / (5 or 4)`.

### 8.7 Order Tracking (`OrderTrackingView`)
- **Map (280 pt):**
  - Branch pin (brand gradient, fork.knife)
  - Destination pin (dark brown, house.fill) — fabricated offset of `(+0.018, +0.022)` from branch (placeholder — replace with real address geocode).
  - Driver pin (pulsing red scooter) — only shown when `status >= .onTheWay`.
  - Dashed `MapPolyline` from branch → destination.
  - Top-leading chip showing order type.
- **Status card:** big pulsing icon (`symbolEffect(.pulse, options: .repeating)`) + ProgressView + "X دقيقة تقريباً" (`max(1, estimatedMinutes - elapsedMinutes)`).
- **Timeline:** vertical, one row per stage (pickup skips `delivered`), highlighting current stage and "جاري الآن".
- **Summary:** per-line items + total.
- **Actions:** `tel://` link to branch + "افتح الفرع في الخرائط" via `MKMapItem.openInMaps()`.
- **Driver animation:** local task increments `driverProgress` by `0.025` every 0.5 s while `status == .onTheWay`.

### 8.8 Branches (`BranchesView`)
- Full-screen `Map` with markers for all branches.
- Bottom translucent sheet with horizontal `BranchCard`s. Tap a card → animated `cameraPosition` zoom to that branch.
- Per card: icon, name, address, opening hours (green clock), and two CTAs:
  - **اتصل** — `tel://` link to first phone.
  - **اتجاهات** — opens Apple Maps with branch coordinate.

---

## 9. Menu Inventory (Hardcoded in `MenuData.swift`)

All prices in IQD. **6 Beef · 3 American · 3 Special Beef · 6 Smash · 6 Chicken · 2 Twuster · 4 Tenders · 4 Wings · 3 Mac/Fries · 2 Diet/Salad · 4 Fries · 5 Sauces · 1 Kids = 49 items.**

### 9.1 بيف برجر / Beef Burger (sandwich · meal)
| Item | Ar | Sandwich | Meal | Badge |
|---|---|---:|---:|---|
| `classic-burger` | كلاسيك برجر | 5,500 | 8,000 | — |
| `grill-burger` | كريل برجر | 6,000 | 8,500 | — |
| `double-cheese-burger` | دبل تشيز برجر | 6,500 | 9,000 | — |
| `kasap-burger` | قصاب برجر | 7,500 | 10,000 | ⭐ favorite |
| `mexicano-burger` | مكسيكانو برجر | 7,000 | 9,500 | 🌶 hot |
| `yiyelim-burger` | ييلم برجر | 7,500 | 10,000 | — |

### 9.2 أمريكي برجر / American Style
`bbq-burger` 7,000/9,500 · `smoky-burger` 7,000/9,500 · `texas-briscet-burger` 7,000/9,500.

### 9.3 سبيشل بيف / Special Beef
`steak-burger` 9,000/11,500 · `dublex-burger` 8,500/11,000 · `triplex-burger` 9,500/12,000.

### 9.4 سماش برجر / Smash Burger
`smash-burger` 5,500/8,000 · `dublex-smash` 7,000/9,500 · `triplex-smash` 8,500/11,000 · `smash-mushroom` 7,000/9,500 ✨new · `dublex-smash-mushroom` 9,000/11,500 ✨new · `dublex-smash-jalapeno` 8,500/11,000 🌶hot.

### 9.5 برجر دجاج / Chicken Burger
`smoky-chicken-burger` 7,000/9,500 · `rab-chicken` 6,000/8,500 · `strips-burger` 6,000/8,500 · `sweet-mayo-burger` 6,500/9,000 · `coleslaw-burger` 6,500/9,000 · `buffalo-chicken-burger` 6,500/9,000 🌶hot.

### 9.6 تويستر / Twuster
`sweet-chili-twuster` 6,000/8,500 · `classic-twuster` 5,000/7,500.

### 9.7 تندر / Chicken Tenders (medium · large)
`honey-mustard-tenders` 6,500/9,500 · `bbq-tenders` 6,500/9,500 · `parmesan-tenders` 6,500/9,500 · `buffalo-tenders` 6,500/9,500 🌶.

### 9.8 وينقز / Chicken Wings (6 pcs · 12 pcs)
`parmesan-wings` 6,000/9,500 · `buffalo-wings` 6,000/9,500 🌶 · `honey-mustard-wings` 6,000/9,500 · `bbq-wings` 6,000/9,500.

### 9.9 معكرونة وبطاطا / Mac & Fries (single)
`mac-and-cheese` 6,000 · `american-fries-meat` 6,000 · `chicken-bomb` 6,000 ✨new.

### 9.10 السلطة والدايت / Diet & Salad
`sesar-salad` 5,000 · `diet-chicken-meal` 6,500.

### 9.11 البطاطا / French Fries (without · with sauce)
`sauce-fries-family` 3,500/4,500 · `sauce-fries` 2,000/2,500 · `onion-rings` 4,000 · `cheese-stick` 4,000.

### 9.12 الصوصات / Sauces (single — 750 each)
`buffalo-sauce`, `ranch-sauce`, `bbq-sauce`, `honey-mustard-sauce`, `jalapeno-strips`.

### 9.13 وجبة الأطفال / Kids Meal
`kids-meal` 6,000 — "ستربس دجاج ٢ • عصير • خبز • بطاطا".

---

## 10. Branches (Hardcoded in `BranchData.swift`)

| id | Name (Ar) | Address | Phones | Coordinate | Hours |
|---|---|---|---|---|---|
| `adhamiya` | فرع الأعظمية | بغداد • الأعظمية | 0777 231 6909 · 0787 105 0005 | 33.3833, 44.3667 | ١١ ص – ٢ ص |
| `zayouna` | فرع زيونة | بغداد • زيونة | 0771 350 7098 · 0787 305 0006 | 33.3219, 44.4631 | ١١ ص – ٢ ص |
| `iraq-mall` | فرع مول العراق | بغداد • مول العراق | 0770 000 0000 | 33.2654, 44.3833 | ١٠ ص – ١٢ م |

Helpers: `BranchData.primary` (Adhamiya) and `BranchData.nearest(to:)` via Haversine through `CLLocation.distance(from:)`.

---

## 11. Key User Flows

**Order placement (delivery)**
1. Home/Menu → tap an item → detail sheet.
2. Pick variant, qty, optional note → "أضف للسلة" → toast → sheet dismisses.
3. Cart tab badge updates live (`itemCount`).
4. Cart → "متابعة الطلب" → Checkout.
5. Choose Delivery + branch, fill name + phone + address → "تأكيد الطلب" (button title shows live total).
6. 1 s spinner → `OrderStore.place(...)` → cart cleared → tab switches to Orders.
7. Order is in "قيد التحضير" with progress bar; tap it → Tracking with live map.
8. Status auto-advances through 5 stages → final "تم التسليم".

**Order placement (pickup)** is identical except: no address field, delivery fee = 0, terminal stage is "جاهز للاستلام" (`onTheWay` mapped to pickup wording — never advances to `delivered`).

---

## 12. Design Decisions Worth Knowing

- **RTL is forced globally** — `Environment(\.layoutDirection, .rightToLeft)` is on `TabView`. Don't rely on device locale.
- **Light mode only** — `.preferredColorScheme(.light)` on the WindowGroup. Brand palette assumes a light canvas.
- **Image-name = catalog-name** (case- and dot- and space-sensitive). Misspelling silently falls back to category icon. Verify with `UIImage(named:)` before claiming an asset is missing.
- **Order IDs are random ints** — collisions possible at scale; replace before backend integration.
- **Destination coordinate is fake** — `OrderTrackingView.destinationCoordinate` just offsets the branch by `(+0.018, +0.022)`. Plug in real geocoding when ready.
- **No persistence** — quitting the app loses cart and orders. SwiftData / a backend is the next logical step.
- **No analytics, auth, payments, push notifications** — intentionally out of scope at v1.0.

---

## 13. Roadmap (Suggested Next Steps)

1. **Persistence:** SwiftData for cart drafts and order history; revisit `Order.id` to be UUID-backed.
2. **Backend wiring:** replace `MenuData` static arrays with a fetch + cache layer; same for branches.
3. **Auth & profiles:** Sign in with Apple / phone OTP; saved addresses; reorder.
4. **Geocoding:** real "deliver to" coordinate from typed address (MapKit `MKLocalSearch` or Apple Geocoder), replacing the fake offset in `OrderTrackingView`.
5. **Payment:** Apple Pay / card / cash-on-delivery selector inside Checkout.
6. **Push notifications:** server-driven status transitions instead of the in-app timer.
7. **Localization:** the English strings are already on each model — expose a `Locale` switch in Settings.
8. **Promotions & loyalty:** coupon codes, points, "اطلب مجدداً" from past orders.
9. **Accessibility pass:** Dynamic Type audit, VoiceOver labels on every custom button, contrast on overlay text.
10. **Testing:** snapshot tests for major screens, unit tests for `CartStore` merge logic and `OrderStore` advancement.

---

## 14. Quick-Reference Cheat Sheet

- **Add a new menu item:** drop image into `Assets.xcassets` with the exact `imageName`, then add a `MenuItem.init(...)` to the right array in `MenuData.swift`. No other change needed — Home + Menu update automatically.
- **Add a new category:** add a case to `MenuCategory` with `titleAr/En`, `systemIcon`, `hue`, then create the static array in `MenuData` and append it inside `allItems` builder.
- **Add a new branch:** append to `BranchData.all` — Home strip, Checkout picker, Branches map all pick it up.
- **Tweak brand color:** change `BrandColor.primary` / `primaryDeep` — every gradient and CTA follows.
- **Change delivery fee:** `OrderStore.place` literal `2000`. Same value is duplicated in `CheckoutView.deliveryFee` (consider centralizing).
- **Speed up the demo simulation:** edit the `stages` array in `OrderStore.startSimulation`.

---

*Last reviewed: 2026-05-12 · Repo HEAD: `dd0969d` (Initial Commit).*
