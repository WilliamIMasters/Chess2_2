
import 'package:chess_2/model/piece.dart';

extension BasicExtensions on PieceColor {
  PieceColor get opposite {
    return this == PieceColor.white ? PieceColor.black : PieceColor.white;
  }
}