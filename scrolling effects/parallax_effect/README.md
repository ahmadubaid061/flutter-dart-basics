# Parallax Effect Basic (Flutter)

A minimal Flutter app where a background moves slower than the foreground list as you scroll, using `ScrollController` and `Transform.translate`.

## What it demonstrates

- Reading the scroll position with `ScrollController`
- Reacting to scrolling with `addListener` and `setState`
- Moving a widget with `Transform.translate`
- Creating depth by using different speeds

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
| `ScrollController` | Tracks how far the list is scrolled |
| `controller.offset` | Scroll distance in pixels |
| `Transform.translate` | Shifts a widget by a given offset |
| `offset * 0.5` | Background speed factor (smaller = slower, feels farther) |
| `Stack` | Layers background behind foreground |

## Project structure

```
lib/
└── main.dart   # App entry point and parallax demo
```

## Things to try

- Change the speed factor (`0.5`) to `0.2` or `1.0`
- Replace the gradient with an image using `Image.network(url)`
- Add a second background layer that moves at a different speed