# Talabatak

![Talabatak: order food in Arabic or English](docs/github-card.png)

A food delivery app built with Flutter. Its name, Talabatak (طلباتك), means "your orders". Browse shops by type, open a shop's menu, add dishes to
the cart, place and track orders, and keep a list of favourites. The app is fully bilingual
(Arabic and English, with right-to-left layout) and has light and dark themes.

The backend is a small NestJS API in its own repository,
[talabatak-api](https://github.com/AbdulrahmanAlkhawwam/talabatak-api), ready to deploy on Vercel.

| Welcome | Home | Shop | Search |
|---|---|---|---|
| ![Welcome](docs/screenshots/welcome.png) | ![Home](docs/screenshots/home.png) | ![Shop](docs/screenshots/shop.png) | ![Search](docs/screenshots/search.png) |

| Login | Verification | Arabic |
|---|---|---|
| ![Login](docs/screenshots/login.png) | ![Verification code with the demo code](docs/screenshots/verification.png) | ![Home in Arabic](docs/screenshots/home-arabic.png) |

Every screen, with how it works and the design system (colours, type, icons): **[docs/SCREENS.md](docs/SCREENS.md)**.

The full third-year project report (objectives, requirements, architecture, API, testing, deployment): **[docs/PROJECT.md](docs/PROJECT.md)**.

## Features

- **Onboarding:** a first-run screen, shown once.
- **Accounts:** sign up with a phone number and a 6-digit verification code, log in, edit your
  name and delivery location on a map, log out or delete the account.
- **Shops:** filter by type, see which shops are open, browse each shop's dishes by category.
- **Search:** shops and dishes at once, as you type; the Home search bar grows into the search screen.
- **Cart:** stored on the phone, with amounts and a running total; place the order in one tap.
- **Orders:** filter by status, see the details, cancel a pending order.
- **Favourites:** heart any dish; the list stays in sync with the server.
- **Settings:** Arabic or English, light, dark or system theme.
- Loading skeletons, empty states and clear error messages with a retry button on every screen.

**Built with** Flutter and Dart, `flutter_bloc` for state, `get_it` for dependency injection,
`dartz` for results, `easy_localization` for Arabic and English, `sqflite` for the cart,
`flutter_osm_plugin` (OpenStreetMap) for picking a location, and Google Fonts (Poppins, and
Cairo for Arabic).

## Running it

You need a recent Flutter (tested with 3.47) and the API: either your Vercel deployment of
[talabatak-api](https://github.com/AbdulrahmanAlkhawwam/talabatak-api), or a copy running
locally (`backend/` in this repository holds the same code; see its README).

The app reads its settings at build time from `.env`:

| Key | Meaning |
|---|---|
| `HOST` | API address: `https://<project>.vercel.app` for the Vercel deployment, or `10.0.2.2:8000` for a local server from the Android emulator |
| `MAP` | TomTom API key, for the small map preview on the profile |
| `DEMO` | `true` shows the demo account and code hints on the login screens |

```bash
flutter pub get
flutter run --dart-define-from-file=.env
```

**On a real phone over USB**, forward the port and use `localhost`:

```bash
adb reverse tcp:8000 tcp:8000
flutter run --dart-define HOST=localhost:8000 --dart-define DEMO=true
```

Demo account: phone `0912345678`, password `password123`. The demo server sends no text
messages: after signing up, the code appears at the bottom of the screen with a **Fill in**
button, and **Send a new code** gets another one.

If the server can't serve a picture, the app shows its own copy of the demo pictures.

## Project structure

```
lib/
  main.dart, src/app.dart      start-up, theme, language and the signed-in session
  src/core/                    theme, HTTP client, errors, database, shared widgets, DI
  src/features/<feature>/
    data/                      remote and local data sources, models, repositories
    domain/                    entities, repository contracts, use cases
    presentation/              blocs/cubits, pages and widgets
backend/                       the demo API (also published as talabatak-api)
tool/make_app_art.py           draws the home banner art and the dishes on the login screens
tool/make_app_icons.py         builds the Android and iOS icons from assets/images/helmet.png
```

State is handled with `flutter_bloc`; dependencies are registered with `get_it`.
Translations live in `assets/locales/` and their keys are generated with:

```bash
dart run easy_localization:generate -S assets/locales -f keys -o keys.g.dart -O lib/src/core/localization
```

## Team

Built by Abdulrahman Alkhawwam, Diaa Almasri and Muneer Alkanafani. The visual design (colours,
onboarding rider and helmet logo) follows the team's Figma design.
