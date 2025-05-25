import 'package:chess_2/extensions/string_extensions.dart';
import 'package:chess_2/model/piece.dart';

extension PieceAssetMapping on Piece {
  String get assetPath {
    return "assets/images/${type.name.capitalize()}_${color.name.capitalize()}.png";
  }
}