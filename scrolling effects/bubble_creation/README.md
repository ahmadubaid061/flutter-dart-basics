# Bubbles Basic (Flutter)

A minimal Flutter app that shows bubbles floating upward over a gradient background, using only built-in Flutter animation widgets (no packages).

## What it demonstrates

- `AnimationController` driving a repeating animation
- `AnimatedBuilder` rebuilding widgets on every frame
- Positioning many widgets with `Stack` and `Positioned`
- Random sizes, speeds, and positions with `Random`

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
| `AnimationController` | Counts 0.0 to 1.0 repeatedly (the animation clock) |
| `AnimatedBuilder` | Rebuilds the bubbles on every tick |
| `Bubble` class | Stores size, speed, position, and offset of one bubble |
| `Stack` + `Positioned` | Places each bubble at an exact spot |
| `LayoutBuilder` | Provides screen width and height |

## Project structure

```
lib/
└── main.dart   # App entry point and bubble animation
```

## Things to try

- Change the number of bubbles (`List.generate(20, ...)`)
- Change the duration to make bubbles faster or slower
- Change the bubble color or border
- Remove the `sway` line to make bubbles rise in straight lines