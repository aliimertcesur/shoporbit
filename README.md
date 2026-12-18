# ShopOrbit

<p>
  <img src="https://github.com/aliimertcesur/shoporbit/actions/workflows/ci.yml/badge.svg?branch=main" alt="Flutter CI" />
  <a href="https://aliimertcesur.github.io/shoporbit/"><img src="https://img.shields.io/badge/Live_Demo-GitHub_Pages-6366F1?logo=flutter&logoColor=white" alt="Live Demo" /></a>
  <img src="https://img.shields.io/badge/Flutter-Material_3-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="MIT License" />
</p>

**ShopOrbit** is a dark-mode **e-commerce storefront, smart promo cart, and Cloud Firestore-ready order architecture** built with **Flutter**, **Riverpod**, and **Material 3** under Feature-First Clean Architecture.

**Live Browser Demo:** [https://aliimertcesur.github.io/shoporbit/](https://aliimertcesur.github.io/shoporbit/)

## Storefront Preview

| Discover & Category Filters | Smart Cart & Promo Engine | Orders & Firestore Schema |
| :---: | :---: | :---: |
| <img src="docs/screenshots/discover.png" width="290" alt="Discover Storefront" /> | <img src="docs/screenshots/cart.png" width="290" alt="Smart Cart" /> | <img src="docs/screenshots/orders.png" width="290" alt="Orders & Firestore JSON" /> |

## Key Engineering Highlights

- **Minor-Unit E-Commerce Pricing (`priceInCents`)**: Eliminates IEEE-754 floating-point drift across line subtotals, percentage promo codes (`SAVE15`, `ORBIT20`), and `$100.00` free-shipping threshold progress calculations.
- **Cloud Firestore Document Adapter**: Domain entities (`ShopProduct`, `ShopOrder`) expose deterministic `toFirestoreMap()` / `fromFirestoreMap()` serialization contracts with live JSON document inspection in the Orders tab.
- **Feature-First Riverpod `Notifier` State**: Isolates `catalog`, `cart`, and `orders` state graphs with reactive multi-criteria filtering (category, SKU/keyword query, and saved favorites).
- **Automated CI & Web CD**: Verified via `flutter analyze`, unit tests, and end-to-end checkout widget tests on Ubuntu CI, with automated GitHub Pages deployment.

## Quick Start

    flutter pub get
    flutter analyze
    flutter test
    flutter run -d chrome

## License

Released under the [MIT License](LICENSE).
