# 💜 UPI Pay — Premium UPI Payment App

A production-grade UPI payment application built with Flutter & Clean Architecture. Features a premium Gen-Z dark theme with glassmorphism, smooth animations, and complete payment flow simulation.

![Flutter](https://img.shields.io/badge/Flutter-3.4+-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.4+-0175C2?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

---

## ✨ Features

| Feature | Description |
|---|---|
| 🔐 **Auth Flow** | Phone + OTP login with mock verification (OTP: `123456`) |
| 💸 **Send Money** | UPI ID / Phone / Contacts with custom numpad |
| 📷 **Scan & Pay** | QR code scanner with UPI deep link parser |
| 📊 **Transaction History** | Searchable, filterable, infinite scroll pagination |
| 💰 **Digital Wallet** | Add money, withdraw, balance tracking |
| 👤 **Profile** | Dark/Light theme toggle, KYC status, linked accounts |
| 🎉 **Confetti** | Celebratory animation on successful payments |
| 🔒 **Security** | FLAG_SECURE, session timeout, idempotency keys |
| 📄 **PDF Receipts** | Generate and share payment receipts |

---

## 🎨 Design System

- **Theme**: Dark-first with purple (#7C6EF5) + teal (#00D2A0) gradient
- **Typography**: Inter font family
- **Animations**: Staggered entrance, shake on error, confetti on success
- **Glass**: Glassmorphism cards with subtle blur

---

## 🏗️ Architecture

```
Clean Architecture (Domain → Data → Presentation)
├── Domain     (Entities, Repository Interfaces, Use Cases)
├── Data       (Models, Mock Data Sources, Repository Impls)
├── Providers  (Riverpod StateNotifiers)
└── Presentation (Screens, Widgets)
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.4+
- Dart 3.4+

### Run Locally
```bash
# Clone
git clone https://github.com/YOUR_USERNAME/upi-pay-app.git
cd upi-pay-app

# Install dependencies
flutter pub get

# Run on Chrome (web)
flutter run -d chrome

# Run on Android
flutter run

# Run tests
flutter test
```

### Test Credentials
| Field | Value |
|---|---|
| Phone | Any valid 10-digit Indian number |
| OTP | `123456` |
| UPI PIN | `123456` |

---

## 📂 Project Structure

```
lib/
├── core/          → Colors, constants, strings, router, theme, validators, formatters
├── data/          → Models, mock data sources, repository implementations
├── domain/        → Entities, repository interfaces, use cases
├── presentation/  → Screens (auth, home, payment, transactions, wallet, profile)
├── providers/     → Riverpod state management (auth, payment, transaction, wallet, theme)
└── main.dart      → App entry with session timeout
```

---

## 📦 Key Packages

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `go_router` | Declarative routing |
| `dartz` | Functional error handling (Either) |
| `confetti` | Success celebration animation |
| `qr_flutter` | QR code generation |
| `mobile_scanner` | QR code scanning |
| `pdf` + `printing` | Receipt PDF generation |
| `shimmer` | Loading skeleton animations |
| `equatable` | Value equality for entities |

---

## 🧪 Testing

```bash
flutter test
# 40/40 tests passing ✅
# Covers: Validators, Formatters, UPI Parser
```

---

## 📱 Build

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Play Store Bundle
flutter build appbundle --release
```

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

---

## 🙏 Credits

Built with ❤️ using Flutter & Clean Architecture.
