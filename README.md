# MyShop

[![Flutter CI](https://github.com/pujanrasaili/mini-ecommerce-flutter/actions/workflows/flutter-ci.yml/badge.svg?branch=main)](https://github.com/pujanrasaili/mini-ecommerce-flutter/actions)

MyShop is a Flutter shopping application featuring backend authentication, product browsing, search, shopping cart management and shared product favourites.

Originally developed as a Flutter classroom practical, it has been extended into a portfolio project with backend authentication, shopping state management and automated testing. The original implementation is preserved under the coursework-baseline tag.

## Features

### Authentication

- Backend registration and login using Express and MongoDB.
- Access token and refresh token session management.
- Protected refresh token storage using Flutter Secure Storage.
- Session restoration when the application starts.
- Backend logout and local session clearing.
- Form validation aligned with backend requirements.

### Shopping

- 12 sample products across six categories.
- Product search, category browsing and product details.
- Promotional banner carousel.
- Functional shopping cart with quantity controls and removal.
- Automatic subtotal calculations using integer currency units.
- Shared favourites with synchronized heart icons.
- Session-based cart and favourites isolation.

## Technology stack

| Component | Technology |
| --- | --- |
| Mobile application | Flutter 3.47.2 |
| Programming language | Dart 3.13.2 |
| UI | Material Design |
| HTTP communication | http |
| Session storage | flutter_secure_storage |
| Backend | Node.js, Express |
| Database | MongoDB |
| Testing | flutter_test |
| CI | GitHub Actions |

## Application architecture

    lib/
      config/       API configuration
      data/         Local product catalog
      models/       Product and category models
      screens/      Authentication and shopping screens
      services/     API, session, cart and favourite services
      theme/        Application styling
      utils/        Form validation helpers
      widgets/      Reusable interface components

    test/
      config/       API configuration tests
      services/     Service and state management tests
      utils/        Validation tests
      widgets/      Shopping interface tests

The application separates presentation, network communication, session management and shopping state. Services can be tested independently from the interface.

## Getting started

### Requirements

- Flutter 3.47.2 and compatible Dart SDK.
- Android Studio with the Android SDK and an emulator.
- Node.js 24 or newer for the companion backend.
- MongoDB running locally or an appropriately configured database.

### Backend setup

Use the companion mini-ecommerce-backend project:

https://github.com/pujanrasaili/mini-ecommerce-backend

Follow its setup instructions and install its dependencies:

    npm ci

Configure the backend's local .env file with:

- NODE_ENV=development
- PORT=8000
- MONGODB_URI pointing to your development database
- JWT_SECRET containing a securely generated signing secret
- JWT_REFRESH_SECRET containing a different securely generated secret

Never commit real credentials or signing secrets.

Start the server:

    npm start

Check that the health and readiness endpoints return successful responses:

    http://127.0.0.1:8000/health
    http://127.0.0.1:8000/ready

### Flutter setup

Clone the repository:

    git clone https://github.com/pujanrasaili/mini-ecommerce-flutter.git
    cd mini-ecommerce-flutter

Install the locked dependencies:

    flutter pub get --enforce-lockfile

Start an Android emulator and check its device ID:

    flutter devices

Run the application:

    flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8000

Replace emulator-5554 with your actual emulator ID if necessary.

The Android emulator uses 10.0.2.2 to reach the backend running on the host computer. Local HTTP is supported only in debug configurations. Non-debug API connections require HTTPS.

The Android debug application uses a separate portfolio package suffix to avoid replacing the original coursework installation.

## Testing

Run static analysis:

    flutter analyze --fatal-infos --fatal-warnings

Run all automated tests:

    flutter test

The current implementation has 79 passing automated tests covering:

- Authentication API communication.
- UTF-8 JSON and validation error handling.
- Session restoration and logout.
- Protected session storage and API configuration.
- Shopping cart state and currency calculations.
- Favourites management.
- Cart and favourites widget interactions.
- Authentication input validation.

GitHub Actions is configured to execute strict analysis and tests on Windows and Linux. The workflow has passed on both Windows and Linux.

## Screenshots

The following screenshots show the original application design before the portfolio improvements.

<img src="screenshots/home.png" width="220" alt="Home screen"> <img src="screenshots/category.png" width="220" alt="Category screen"> <img src="screenshots/details.png" width="220" alt="Product details screen">

<img src="screenshots/search.png" width="220" alt="Search screen"> <img src="screenshots/all_products.png" width="220" alt="All products screen"> <img src="screenshots/login.png" width="220" alt="Original login screen">

## Current limitations

- Product catalog data is bundled locally.
- Cart and favourites are stored in memory for the signed-in session.
- No checkout, payment processing or order fulfillment.
- Session refresh is performed during restoration rather than automatically for every expired access token.
- Email verification delivery requires backend SMTP configuration.
- The new shopping screens have automated widget coverage, but final Android device verification is pending.
- This is a portfolio demonstration, not a production e-commerce platform.

## Author

Pujan Rasaili

Software Engineering student, University of Bedfordshire.

GitHub: [pujanrasaili](https://github.com/pujanrasaili)
