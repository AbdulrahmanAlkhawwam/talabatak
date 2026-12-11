# Talabatak — Third-Year Project Report

> **Talabatak (طلباتك, "your orders")**: a bilingual food delivery app for Android and iOS, with
> its own backend API.

| | |
|---|---|
| **Project type** | Third-year university project (Programming Languages course project, academic year 2024–2025) |
| **University / faculty** | _to fill in_ |
| **Supervisor** | _to fill in_ |
| **Team** | Abdulrahman Alkhawwam, Diaa Almasri, Muneer Alkanafani |
| **Timeline** | First version: 18 November 2024 to 14 March 2025. Redesign, demo API and deployment: December 2026 |
| **App repository** | [AbdulrahmanAlkhawwam/talabatak](https://github.com/AbdulrahmanAlkhawwam/talabatak) |
| **API repository** | [AbdulrahmanAlkhawwam/talabatak-api](https://github.com/AbdulrahmanAlkhawwam/talabatak-api) |
| **Live API** | https://talabatak-api.vercel.app/api — docs at [/api/docs](https://talabatak-api.vercel.app/api/docs) |

## Contents

1. [Abstract](#1-abstract)
2. [Problem and objectives](#2-problem-and-objectives)
3. [Requirements](#3-requirements)
4. [System architecture](#4-system-architecture)
5. [Technologies](#5-technologies)
6. [Mobile app design](#6-mobile-app-design)
7. [Backend API](#7-backend-api)
8. [User interface](#8-user-interface)
9. [Testing](#9-testing)
10. [Deployment](#10-deployment)
11. [Challenges and solutions](#11-challenges-and-solutions)
12. [Future work](#12-future-work)
13. [How to run](#13-how-to-run)

---

## 1. Abstract

Talabatak is a mobile app for ordering food from local shops. A customer creates an account with
a phone number and a verification code, browses shops by type (fast food, sweets, sushi…), opens
a shop's menu, adds dishes to a cart, places the order and follows its status. Dishes can be
saved as favourites, and the delivery location is picked on a map.

The app is written in **Flutter** (Dart) following **clean architecture**, with **BLoC** for state
management. It works fully in **Arabic and English**, including right-to-left layout, and in light
and dark themes. Its backend is a **NestJS** (TypeScript) REST API that stores its data in
**PostgreSQL**, is documented with **Swagger**, is covered by automated end-to-end tests and is
deployed on **Vercel**.

## 2. Problem and objectives

Many small restaurants still take orders through phone calls and chat messages. Orders get lost,
prices are unclear, and customers can't see what a shop offers or whether it is open.

**Objectives**

1. Let customers browse shops and menus with clear prices and opening status.
2. Make ordering fast: a cart that remembers its contents, and ordering in one tap.
3. Let customers follow and cancel their orders.
4. Serve Arabic and English speakers equally well, including right-to-left layout.
5. Build the code so it is easy to test, change and extend (clean architecture).
6. Run the whole system online, with documentation and automated tests.

## 3. Requirements

### Functional requirements

| # | Requirement |
|---|---|
| F1 | Sign up with first name, last name, phone number and password |
| F2 | Verify the phone number with a 6-digit code, and request a new code |
| F3 | Log in and log out; delete the account |
| F4 | Show shop types, all shops, and the shops of one type |
| F5 | Show a shop's details and its dishes, grouped by category |
| F6 | Search shops and dishes by name |
| F7 | Add dishes to a cart, change amounts, remove dishes, see the total |
| F8 | Place an order from the cart |
| F9 | List orders, filter them by status, see details, cancel a pending order |
| F10 | Add and remove favourite dishes |
| F11 | Edit the profile and pick the delivery location on a map |
| F12 | Switch language (Arabic / English) and theme (system / light / dark) |

### Non-functional requirements

| # | Requirement |
|---|---|
| N1 | Usability: every screen has loading, empty and error states, with a way to retry |
| N2 | Localisation: full Arabic and English, right-to-left layout for Arabic |
| N3 | Security: passwords are hashed; requests are authorised with signed tokens that are revoked on logout |
| N4 | Maintainability: layered architecture, dependency injection, no business logic in widgets |
| N5 | Reliability: automated tests run on every change and against the live server |
| N6 | Availability: the API runs on a serverless platform with a managed database |

## 4. System architecture

```mermaid
flowchart LR
  subgraph Phone["Flutter app"]
    UI["Presentation<br/>screens + BLoC/Cubit"] --> UC["Domain<br/>use cases + entities"]
    UC --> Repo["Data<br/>repositories"]
    Repo --> Remote["Remote data sources<br/>(HTTP)"]
    Repo --> Local["Local data sources<br/>(SQLite, shared preferences)"]
  end
  Remote -- "HTTPS + JSON<br/>Bearer token" --> API
  subgraph Vercel
    API["NestJS API<br/>/api/*"] --> DB[("Neon PostgreSQL")]
    Static["Static pictures<br/>/api/images/*"]
  end
  Remote --> Static
```

The app follows **clean architecture**, split into three layers inside each feature
(`auth`, `shop`, `product`, `cart`, `order`, `favorite`, `home`, `settings`):

- **Presentation:** screens, widgets and their BLoCs/Cubits. Widgets only show state and send
  events.
- **Domain:** entities (`Shop`, `Product`, `Order`…), repository interfaces and use cases. Pure Dart,
  with no Flutter or HTTP code.
- **Data:** models that parse JSON, remote and local data sources, and the repository
  implementations. Errors are turned into typed `Failure` values (`Either<Failure, T>` from
  `dartz`), so the UI never sees raw exceptions.

Dependencies are wired with **get_it** (service locator) in `lib/src/core/service_locator/`.

```
lib/src/
├── core/                shared code: theme, HTTP helper, errors, widgets, localisation keys
└── features/<feature>/
    ├── data/            models, data sources, repository implementations
    ├── domain/          entities, repository interfaces, use cases
    └── presentation/    bloc/, pages/, widgets/
```

## 5. Technologies

| Area | Technology | Why |
|---|---|---|
| Mobile app | Flutter 3, Dart 3 | One code base for Android and iOS |
| State management | flutter_bloc (BLoC and Cubit) | Predictable, testable state changes |
| Dependency injection | get_it | Simple service locator for layers and tests |
| Functional errors | dartz (`Either`) | Failures are values, handled explicitly |
| Localisation | easy_localization | Arabic and English JSON files, plurals, RTL |
| Local storage | sqflite, shared_preferences | Cart on the phone; token and settings |
| Maps | flutter_osm_plugin (OpenStreetMap) | Picking the delivery location |
| Verification code input | pinput | Six-box code field |
| Fonts and icons | Poppins and Cairo (bundled), Lucide icons | Clean Latin and Arabic type, modern icons |
| Backend | NestJS 11, TypeScript | Structured REST API with guards and interceptors |
| Database | PostgreSQL on Neon (serverless) | Managed, free tier, works with Vercel |
| API docs | Swagger / OpenAPI | Interactive documentation at `/api/docs` |
| Hosting | Vercel | Serverless functions and static files, deploys on every push |
| CI | GitHub Actions | Runs the tests on every push and against production |

## 6. Mobile app design

**Navigation.** After the launch screen, a new user sees the onboarding screen once, then logs in
or signs up. Signed-in users land on a four-tab layout: **Home**, **Shops**, **Orders** and
**Cart**, plus a side menu for Profile, Favourites, Settings and Sign out. An auth gate
(`lib/src/app.dart`) always brings the right screen to the front when the login state changes.

**State management examples**

- `CatalogCubit` loads shop types, dish categories and shops at the same time. When the user picks a
  type it loads only that type's shops, ignores answers for a type that is no longer selected,
  and keeps the full list for Home.
- `SearchCubit` waits until the user stops typing before searching (debounce), and searches shops
  and dishes together.
- `OrderBloc` lists, places and cancels orders, and refreshes the list after each change.

**Offline and errors.** The cart is stored in SQLite, so it survives restarts. Network,
server, authorisation and parsing errors each map to a clear, translated message. If the server
cannot serve a picture, the app shows its own bundled copy.

## 7. Backend API

The demo API in [talabatak-api](https://github.com/AbdulrahmanAlkhawwam/talabatak-api) was built to
give the app a backend that anyone can run or deploy.

| Group | Endpoints |
|---|---|
| Auth | `POST /login`, `POST /register`, `POST /register/otp`, `POST /register/resend`, `POST /logout` |
| Profile | `GET /profile`, `PUT /profile`, `DELETE /profile` |
| Shops and dishes | `GET /type`, `GET /category`, `GET /store`, `GET /store/:id`, `GET /store/:typeId/type`, `GET /type/:shopId/store`, `GET /product/:shopId/store`, `POST /store/search`, `POST /product/search` |
| Orders | `GET /order`, `POST /order`, `DELETE /order/cancelled/:id` |
| Favourites | `GET /favorite`, `GET /favorite/isFavorite/:id`, `POST /favorite/:id`, `DELETE /favorite/:id` |
| Health | `GET /` (reports whether shared storage is in use and which commit is deployed) |

- **Authentication:** a global guard checks an HMAC-signed bearer token; routes marked public skip
  it. Logout revokes the token. Passwords are stored as salted hashes.
- **Verification codes:** a real random 6-digit code is created on sign-up. Because the demo sends
  no SMS, it returns the code so the app can show it (`SHOW_OTP=false` turns that off).
- **Storage:** a small storage interface with three implementations: PostgreSQL (Neon) when
  `DATABASE_URL` is set, Redis, or a JSON file for local development. Data is loaded before each
  request and saved after it.

## 8. User interface

The visual design follows the team's Figma file: a red brand colour (`#EF2E29`), the delivery
helmet as the logo, and large food pictures. Every screen, the design system (colours, type,
icons, spacing) and the animations are documented with screenshots in
**[SCREENS.md](SCREENS.md)**.

| Home | Shop | Cart | Arabic |
|---|---|---|---|
| ![Home](screenshots/home.png) | ![Shop](screenshots/shop.png) | ![Cart](screenshots/cart.png) | ![Home in Arabic](screenshots/home-arabic.png) |

UX details:

- The Home search bar grows into the search screen.
- Search switches to the tab that has results.
- Status chips filter the orders.
- Prices and totals are shown on the buttons themselves, e.g. "Add to cart · $3.25".
- Cancelling an order asks for confirmation first.

## 9. Testing

| Level | What | Where |
|---|---|---|
| Unit (app) | Shop filter logic: filtering, loading state, late answers, failures and retry, Home keeping every shop | `test/catalog_filter_test.dart` (9 tests, `flutter test`) |
| End to end (API) | Login, wrong password, every catalogue route, pictures, docs, the whole sign-up with codes, orders, favourites, profile, logout and account deletion | `talabatak-api/test/api.test.mjs` (13 tests) |
| Production | The same 13 tests against the live Vercel deployment | `npm run test:live` |
| Manual | Every screen on an Android phone (A059P) against the live API, in both languages and themes | [SCREENS.md](SCREENS.md) |

GitHub Actions runs the API tests on every push. After a push to `main` it waits until Vercel serves
that commit, then runs them against production; it also checks production every day.

## 10. Deployment

```mermaid
flowchart LR
  Dev["git push"] --> GH["GitHub<br/>talabatak-api"]
  GH --> CI["GitHub Actions<br/>local tests"]
  GH --> V["Vercel build<br/>+ deploy"]
  V --> Prod["talabatak-api.vercel.app"]
  CI --> Live["Live tests once<br/>the commit is live"]
  Prod --> Live
  Prod --> Neon[("Neon PostgreSQL")]
```

- The API is a Vercel serverless function; pictures are served as static files.
- Secrets (`TOKEN_SECRET`, `DATABASE_URL`) are Vercel environment variables, never in the code.
- The app is built with its server address from `.env`:
  `flutter run --dart-define-from-file=.env`.

## 11. Challenges and solutions

| Challenge | Solution |
|---|---|
| A serverless API has no lasting disk, and requests may run on different instances | A storage interface with a PostgreSQL implementation (Neon), so every instance shares the data |
| No SMS service for verification codes | The demo server returns the code and the app shows it with a **Fill in** button |
| Poppins has no Arabic letters | Arabic uses Cairo; both fonts are bundled and loaded before the first screen |
| Arabic chip labels were cut off after switching language | Caused by the font loading late; fixed by bundling and preloading the fonts |
| Picking a shop type changed the Home screen too | The catalogue state keeps the full list for Home and a filtered list for the Shops tab |
| Old Android build setup no longer built with current tools | Upgraded Gradle, the Android Gradle Plugin, Kotlin and Java targets |
| Swagger UI files are not bundled on Vercel | The docs page loads Swagger UI from a CDN |

## 12. Future work

- Real SMS delivery for verification codes.
- Online payment and delivery-fee calculation.
- A shop-owner app to accept orders and update their status, with push notifications.
- Live delivery tracking on the map.
- Ratings and reviews for shops and dishes.
- Widget and integration tests for the main flows in the app.
- Publishing to Google Play and the App Store (with a release signing key and a distinct brand
  name).

## 13. How to run

**App**

```bash
git clone https://github.com/AbdulrahmanAlkhawwam/talabatak.git
cd talabatak
flutter pub get
flutter run --dart-define-from-file=.env
```

Demo account: phone `0912345678`, password `password123`.

**API (local)**

```bash
git clone https://github.com/AbdulrahmanAlkhawwam/talabatak-api.git
cd talabatak-api
npm install
npm run start:dev
npm test
```

To use the local API from a phone, set `HOST` in the app's `.env` to the computer's address on the
same network, e.g. `HOST=192.168.1.20:8000`.
