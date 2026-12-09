# Dragging Elements Basic (Flutter)

A minimal Flutter app where you drag a box into a target zone and trigger an event on a successful drop, using the built-in `Draggable` and `DragTarget` widgets.

## What it demonstrates

- Making a widget draggable
- Defining a drop zone
- Passing data from the draggable to the target
- Visual feedback while hovering and after dropping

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
| `Draggable` | Makes a widget movable and carries `data` |
| `feedback` | The widget shown under the finger while dragging |
| `childWhenDragging` | The widget left behind in the original spot |
| `DragTarget` | The zone that accepts a dropped item |
| `onAcceptWithDetails` | Runs when a matching item is dropped |
| `candidateData` | Non-empty while an item hovers over the target |

## Project structure

```
lib/
└── main.dart   # App entry point and drag-and-drop demo
```

## Things to try

- Change the data type (for example `Draggable<int>` and `DragTarget<int>`)
- Add a second draggable with different data
- Change the colors shown when hovering and after dropping
- Add a counter that increases on every drop