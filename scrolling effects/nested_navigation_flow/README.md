# Nested Navigation Basic (Flutter)

A minimal Flutter app with a bottom navigation bar where each tab has its own Navigator, so each tab keeps an independent page history.

## What it demonstrates

- Multiple Navigator stacks in one app
- A bottom bar that stays visible while navigating inside a tab
- Keeping tab state alive with `IndexedStack`
- Using `Navigator.of(context)` to push pages inside the nearest navigator

## Setup

1. Install dependencies

   ```bash
   flutter pub get
   ```

2. Run the app

   ```bash
   flutter run -d chrome
   ```

## Key parts

| Part | What it does |
|---|---|
| `Navigator` | Creates a page stack (one per tab here) |
| `onGenerateRoute` | Defines the first page of a navigator |
| `IndexedStack` | Shows one tab and keeps the others alive |
| `BottomNavigationBar` | Switches between tabs |
| `Navigator.of(context)` | Finds the nearest navigator to push or pop pages |

## Project structure

```
lib/
└── main.dart   # App entry point, tab shell, and pages
```

## Things to try

- Open several pages in one tab, switch tabs, and come back
- Add a third tab
- Replace `Navigator.of(context)` with `Navigator.of(context, rootNavigator: true)` and see the page cover the bottom bar
- Add a "Go back" button using `Navigator.of(context).pop()`