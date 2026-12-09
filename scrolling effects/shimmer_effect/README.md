# Shimmer Effect Basic (Flutter)

A minimal Flutter app that shows a shimmer loading placeholder for 3 seconds, then reveals the real content, using the `shimmer` package.

## What it demonstrates

- Animated skeleton placeholder while content loads
- Switching between loading and loaded states with `setState`
- Simulating a network delay with `Future.delayed`

## Setup

1. Add the package

   ```bash
   flutter pub add shimmer
   ```

2. Install dependencies

   ```bash
   flutter pub get
   ```

3. Run the app

   ```bash
   flutter run -d chrome
   ```

## Key options (`Shimmer.fromColors`)

| Option | What it does |
|---|---|
| `baseColor` | The resting gray of the placeholder |
| `highlightColor` | The lighter band that sweeps across |
| `period` | How long one sweep takes (default 1500 ms) |
| `child` | The placeholder shapes the shimmer paints over |

## Project structure

```
lib/
└── main.dart   # App entry point and shimmer demo
```

## Things to try

- Change the colors of `baseColor` and `highlightColor`
- Set `period: const Duration(milliseconds: 500)` for a faster sweep
- Add more placeholder bars or circles
- Press the refresh button to replay the loading state