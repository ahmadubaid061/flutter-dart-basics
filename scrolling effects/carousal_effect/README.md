# Carousel Basic (Flutter)

A minimal Flutter app that shows a swipeable, auto-playing carousel using the `carousel_slider` package.

## What it demonstrates

- Horizontal swiping through multiple items
- Auto-play (slides advance on their own)
- Enlarged center slide
- Peek of the neighboring slides

## Setup

1. Add the package to `pubspec.yaml` under `dependencies:`

   ```yaml
   carousel_slider: ^5.0.0
   ```

2. Install dependencies

   ```bash
   flutter pub get
   ```

3. Run the app

   ```bash
   flutter run
   ```

## Key options (`CarouselOptions`)

| Option | What it does |
|---|---|
| `height` | Height of the carousel |
| `autoPlay` | Slides advance automatically |
| `enlargeCenterPage` | Makes the center slide bigger |
| `viewportFraction` | Share of screen width each slide takes (0.8 = 80%) |

## Project structure

```
lib/
└── main.dart   # App entry point and carousel widget
```

## Things to try

- Set `viewportFraction: 1.0` and `enlargeCenterPage: false`
- Set `autoPlay: false` and swipe manually
- Replace the colored boxes with images using `Image.network(url)`