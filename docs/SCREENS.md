# Talabatak screen designs

Every screen of the app as it looks on a phone (1080 × 2400), with what each one is for and how
it behaves. The screenshots were taken on an Android phone against the live demo API. Most are in
English with the dark theme; the last section shows Arabic with the light theme.

The visual direction comes from the team's Figma file: a red brand colour, the delivery helmet as
the logo, and large food pictures.

## Design system

| | |
|---|---|
| **Brand colour** | Red `#EF2E29` (buttons, selected chips, prices, the onboarding and launch screens) |
| **Status colours** | Green `#30C68D` (open, delivered), amber `#E59A1A` (pending), red (cancelled) |
| **Surfaces** | Light: warm paper `#F2F0EF` with white cards. Dark: near-black with grey cards |
| **Type** | Poppins for English, Cairo for Arabic, both bundled with the app (weights 400 to 800) |
| **Icons** | [Lucide](https://lucide.dev) outline icons; the selected tab uses a bolder stroke |
| **Shapes** | Pill-shaped buttons, chips and search bar; 12 px rounded cards |
| **Spacing** | 4, 8, 12, 16, 24 and 32 px steps; 20 px side margin on every screen |
| **Direction** | Arabic is right-to-left: the layout, the tab order and the back arrow all flip |

Every list has a loading skeleton, an empty state and an error state with a **Try again** button.

## First run and accounts

| Launch | Onboarding | Login | Sign up | Verification code |
|---|---|---|---|---|
| ![Launch screen](screenshots/splash.png) | ![Onboarding](screenshots/welcome.png) | ![Login](screenshots/login.png) | ![Sign up](screenshots/register.png) | ![Verification code](screenshots/verification.png) |

- **Launch:** the helmet on red, with no box around it, continuing straight from the phone's own
  launch screen. The helmet pops in and gently bobs like it's riding while the saved login is
  checked, and the app name slides up under it.
- **Onboarding** (first run only): "FOOD FOR EVERYONE" over the delivery rider. The rider drives
  in from the side (from the right in Arabic) and stops with a small bounce, then idles; the title
  drops in and the **Get started** button rises after it.
- **Login and sign up:** a big centred red title over a faded dish, plain filled fields and one
  pill button. The demo login is shown under the fields.
- **Verification code:** six boxes for the code. The demo server sends no SMS, so the code appears
  in a message at the bottom with a **Fill in** button, and **Send a new code** gets another one.
  (This screenshot is from before the switch to Lucide icons.)

## Browsing

| Home | Search | Shops | Shops: Sweets |
|---|---|---|---|
| ![Home](screenshots/home.png) | ![Search](screenshots/search.png) | ![All shops](screenshots/shops.png) | ![Shops filtered to Sweets](screenshots/shops-filtered.png) |

- **Home:** a greeting, the search bar, shop types as round icons, popular shops as large cards
  with an **Open** badge, and a red banner that opens the Shops tab. Home always shows every shop,
  whatever filter the Shops tab has.
- **Search:** tapping the search bar on Home grows it into the Search screen's bar (the same
  component on both screens) while the page fades in; the keyboard opens once it lands. Results
  for shops and dishes come in as you type, split into two tabs, and if the open tab has nothing
  but the other one has results, the app switches to it (above: "pizza" finds one dish and no
  shops).
- **Shops:** every shop, with type chips to filter. Tapping a type on Home opens this tab already
  filtered. A thin bar shows while the filtered list loads; if loading fails the list is cleared
  and a **Try again** button appears.

## Ordering

| Shop | Dish | Cart |
|---|---|---|
| ![Shop page](screenshots/shop.png) | ![Dish page](screenshots/product.png) | ![Cart](screenshots/cart.png) |

- **Shop:** a picture header, the address and opening status, the description, then the menu with
  category chips (All, Desserts, Drinks…). Hearts add dishes to favourites.
- **Dish:** a large picture, price, category, description and an amount stepper. The button shows
  the total: "Add to cart · $3.25". A short message confirms it, with **View cart**.
- **Cart:** each dish with a stepper (swipe to remove), an order summary and **Order now** with the
  total. The cart lives on the phone; the tab badge shows how many items are in it.

## Orders

| Orders | Order details |
|---|---|
| ![Orders](screenshots/orders.png) | ![Order details](screenshots/order.png) |

- **Orders:** newest first, with status chips (All, Pending, Delivered, Cancelled), each order's
  dishes as small pictures, the item count and the total.
- **Order details:** status, time, every dish with amount and price, and the total. A pending
  order has a **Cancel order** button, which asks for confirmation first.

## Account

| Menu | Profile | Favourites | Settings |
|---|---|---|---|
| ![Menu](screenshots/drawer.png) | ![Profile](screenshots/profile.png) | ![Favourites](screenshots/favorites.png) | ![Settings](screenshots/settings.png) |

- **Menu:** opened from the button at the top of Home: the user's initials and name, Profile,
  Favourites, Settings and Sign out.
- **Profile:** name, phone and delivery location (a map picture, or the coordinates when the map
  service is not available), **Log out** and **Delete account**. The pencil edits the name and
  location.
- **Favourites:** every hearted dish; tapping the heart removes it.
- **Settings:** language (العربية or English) and theme (system, light or dark), applied at once.

## Arabic, light theme

| Home | Orders | Settings |
|---|---|---|
| ![Home in Arabic](screenshots/home-arabic.png) | ![Orders in Arabic](screenshots/orders-ar-light.png) | ![Settings in Arabic](screenshots/settings-ar-light.png) |

The whole layout mirrors: the menu button and back arrow swap sides, tabs run right to left, and
the rider on the onboarding screen drives in from the right. Item counts use proper Arabic plurals
(عنصر واحد، عنصران، 3 عناصر).
