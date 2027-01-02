# CASE EventHub

An event management app built with Flutter. Users discover events, register with one tap and revisit memories of past events.

## Features

- Browse upcoming and past events without an account
- Sign up, log in and edit your profile
- One-tap registration with Pending and Approved status
- Request host access; admins approve or reject
- Hosts create, edit, delete and complete events (one active event per host)
- Event banners, plus photo and video memories
- Admin dashboard for host requests and admins
- Featured events and WhatsApp contact

## Tools

Flutter (Dart), Firebase Authentication, Cloud Firestore, Cloudinary, `image_picker`, `http`, `url_launcher`, `video_player`, `material_ui`.

## Setup

1. Install Flutter, then run `flutter pub get` in the project folder.
2. **Firebase:** the project includes an existing configuration. To use your own, create a Firebase project and run `flutterfire configure`.
3. Enable **Email/Password** sign-in and create a **Firestore** database.
4. Publish the security rules from `firestore.rules` under Firestore Database, Rules.
5. **Cloudinary:** create an unsigned upload preset and set the cloud name and preset in `lib/services/cloudinary_service.dart`. Never add the API secret.
6. **WhatsApp:** set the number in `lib/screens/home_screen.dart`.
7. Run `flutter run`.

## First admin

Sign up in the app. In Firestore, open your document in `users`, set `role` to `admin` and add a boolean field `isMainAdmin` with the value `true`.

## Folder structure

```
lib/
  main.dart
  screens/    app pages
  services/   Firebase and Cloudinary logic
  theme/      colours and styling
```

## Known limitations

- No pagination or automated tests
- Event capacity is checked by the app only
- Media uploads use an unsigned Cloudinary preset