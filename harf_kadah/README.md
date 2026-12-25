# Harf Kadah • حرف کدہ

A Flutter demo of an online Urdu novel bookstore serving readers in Islamabad and Peshawar. Built to practise layouts, navigation and state management.

## Features

- **Book grid:** novels with English and Urdu titles, author and price, in a grid that adapts to screen width
- **Cart:** tap a book to add it; a badge shows the item count and the cart dialog shows the total
- **Bottom navigation:** Home, About and Profile tabs that keep their state (`IndexedStack`)
- **Edit profile:** passes the current name to a named route and returns the new one
- **Dialogs:** cart, notifications, privacy and logout confirmation
- **Custom theme:** one place for app colours and component styles
- **Image fallback:** a placeholder icon appears if a book, banner or logo image is missing

## Project structure

```
lib/
├── main.dart          # App entry point and routes
├── data/              # Book model and sample data
├── screens/           # Main, Home, About, Profile, Edit Profile
├── theme/             # Colours and theme
└── widgets/           # Reusable image widget
```

## Getting started

You need the Flutter SDK with Dart 3.14.2 or later.

```bash
git clone https://github.com/ahmadubaid061/flutter-dart-basics.git
cd flutter-dart-basics/harf_kadah
flutter pub get
flutter run -d chrome
```



**Ubaid Ahmad** — [GitHub](https://github.com/ahmadubaid061) • [Portfolio](https://ahmadubaid.vercel.app)