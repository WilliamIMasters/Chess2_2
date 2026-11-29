# Chess 2

A chess game built with [Flutter](https://flutter.dev), using a bitboard-based move generator. Chess 2 is an early work in progress: you can move pieces around the board with legal piece movement, but many of the full rules of chess are not in place yet.

## Features

- An 8×8 board drawn with Flutter widgets, with piece artwork for both sides
- Tap a piece to select it, and its possible moves are highlighted
- Move generation for every piece type, using 64-bit bitboards
- Captures, and pawn promotion (pawns always promote to a queen)
- Builds for Android, iOS, web, Windows, macOS and Linux (standard Flutter targets)

### Not yet implemented

- Turn order (either colour can move at any time)
- Check, checkmate and stalemate detection; the king can move into check
- Castling and en passant
- Choosing which piece a pawn promotes to
- Move history, undo, and a game-over screen
- An AI opponent or online play

## Getting started

### Requirements

- Flutter SDK with Dart `^3.6.0` (see [Install Flutter](https://docs.flutter.dev/get-started/install))
- The toolchain for any platform you want to build for (for example, Android Studio for Android, Xcode for iOS and macOS)

### Running the app

The Flutter project lives in the `chess_2/` directory.

```bash
cd chess_2
```

```bash
flutter pub get
```

```bash
flutter run
```

To pick a specific target, pass a device, for example `flutter run -d chrome` for the web or `flutter run -d windows` for a Windows desktop build. `flutter devices` lists the targets available on your machine.

### How to play

1. Tap one of your pieces. Its square is tinted green and the squares it can move to are tinted blue.
2. Tap a highlighted square to move there, capturing any enemy piece on it.
3. Tapping any other square cancels the selection.

## Project structure

```
chess_2/
├── assets/images/            Piece artwork (e.g. Knight_White.png)
├── lib/
│   ├── main.dart             App entry point; sets up the BoardState provider
│   ├── themeData.dart        Board square and highlight colours
│   ├── components/
│   │   ├── board.dart        Lays out the 64 squares
│   │   ├── slot.dart         A single square and the piece drawn on it
│   │   └── moveGenerator.dart  Bitboard move generation for each piece type
│   ├── model/
│   │   ├── board_state.dart  Game state: pieces, selection, moving, promotion
│   │   ├── bit_board.dart    Per-piece bitboards for white and black
│   │   └── piece.dart        Piece, PieceType and PieceColor
│   └── extensions/           Small helpers (asset paths, opposite colour, capitalise)
├── test/                     Widget tests
└── android/ ios/ web/ windows/ macos/ linux/   Platform runners
```

## How it works

- **State management.** [`provider`](https://pub.dev/packages/provider) supplies one `BoardState` (a `ChangeNotifier`) to the widget tree. Each of the 64 squares has its own `SlotState`, so selecting a piece only rebuilds the squares whose highlight changes.
- **Board indexing.** Squares are numbered 0–63 from the top-left (a8) to the bottom-right (h1). In the bitboards, square `i` is stored at bit `63 - i`.
- **Bitboards.** `BitBoard` keeps one 64-bit mask per piece type and colour (stored as `BigInt`, so the code also runs on the web). The union of a side's masks gives that side's occupancy.
- **Move generation.** `MoveGenerator` turns a piece, its position and the occupancy of both sides into a mask of reachable squares: precomputed masks shifted into place for pawns, knights and kings, and ray walks that stop at the first blocker for rooks, bishops and queens. Queens combine the rook and bishop rays.

## Testing

```bash
cd chess_2
```

```bash
flutter test
```

Note that `test/widget_test.dart` is still the default Flutter counter test and does not match this app yet, so it fails until it is replaced with tests for the board.

## Dependencies

- [`provider`](https://pub.dev/packages/provider): state management
- [`fixnum`](https://pub.dev/packages/fixnum): fixed-width integers
- [`cupertino_icons`](https://pub.dev/packages/cupertino_icons): iOS-style icons
- [`flutter_lints`](https://pub.dev/packages/flutter_lints) (dev): recommended lint rules
