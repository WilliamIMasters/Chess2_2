class Piece {
  final PieceType type;
  final PieceColor color;
  Piece(this.type, this.color);

  @override
  String toString() {
    return 'Piece(type: $type, color: $color)';
  }

  bool get isWhite => color == PieceColor.white;
  bool get isBlack => color == PieceColor.black;
}

enum PieceType {
  pawn,
  rook,
  knight,
  bishop,
  queen,
  king,
}
enum PieceColor {
  white,
  black,
}