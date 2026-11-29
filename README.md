# Wspace

<img width="527" height="237" alt="image" src="https://github.com/user-attachments/assets/b524cdbf-7a91-4beb-a163-b3cd7e6dcb04" />

## About the Project

**Wspace** is a mobile platform that aggregates coworking spaces, study rooms, and meeting spaces across Egypt's 27 governorates.

Designed for students, freelancers, and remote workers, Wspace simplifies finding and booking the right workspace. Users can browse contracted spaces by governorate and city, explore available room types (shared seating areas vs. private rooms), compare pricing and active offers, book sessions seamlessly, and earn loyalty points redeemable for future discounts.

Workspace listings, room availability, and promotional banners are dynamically managed through an internal companion Admin Application sharing the same cloud backend.

## Core Product Capabilities

- Governorate and city-based workspace discovery across all 27 Egyptian governorates.
- Detailed workspace profiles including amenities, working hours, Google Maps location, and room breakdowns.
- End-to-end session booking flow with unique booking confirmation codes and status tracking.
- Loyalty points accumulation and discount code redemption.
- Saved favorite workspaces and real-time in-app notifications.

## Project Architecture

Wspace is built with Flutter using a modular **Clean Architecture** (`presentation -> domain <- data`), **Firebase** as the cloud backend, and **Cubit** (`flutter_bloc`) for state management. The application is strictly Arabic-only with global Right-to-Left (`RTL`) layout directionality.

```text
lib/
├── main.dart
├── wspace_app.dart
├── firebase_options.dart
├── core/
│   ├── di/
│   ├── firebase/
│   ├── helpers/
│   ├── routing/
│   ├── theming/
│   └── widgets/
└── features/
    └── workspaces/
        ├── data/
        ├── domain/
        └── presentation/
```

## Getting Started

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd wspace
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Ensure Firebase configuration (`lib/firebase_options.dart`, `android/app/google-services.json`, and iOS config if applicable) is in place.
4. Run the application:
   ```bash
   flutter run
   ```
