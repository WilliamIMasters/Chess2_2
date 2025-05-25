import 'package:chess_2/components/moveGenerator.dart';
import 'package:chess_2/model/piece.dart';

class BitBoard {
  final List<BigInt> whitePieces = List.filled(6,BigInt.zero);
  final List<BigInt> blackPieces = List.filled(6,BigInt.zero);

  BigInt getSidesBitBoard(PieceColor color) {
    return color == PieceColor.white ? getWhiteBitBoard() : getBlackBitBoard(); 
  }

  BigInt getWhiteBitBoard() {
    BigInt bitBoard = BigInt.zero;
    for (int i = 0; i < 6; i++) {
      bitBoard |= whitePieces[i];
    }
    return bitBoard;
  }

  BigInt getBlackBitBoard() {
    BigInt bitBoard = BigInt.zero;
    for (int i = 0; i < 6; i++) {
      bitBoard |= blackPieces[i];
    }
    return bitBoard;
  }

  void addPiece(Piece piece, int index) {
    if (piece.isWhite) {
      whitePieces[piece.type.index] |= BigInt.from(2).pow(index);
    } else {
      blackPieces[piece.type.index] |= BigInt.from(2).pow(index);
    }
  }

  void removePiece(Piece piece, int index) {
    if (piece.isWhite) {
      whitePieces[piece.type.index] &= ~(BigInt.from(2).pow(index));
    } else {
      blackPieces[piece.type.index] &= ~(BigInt.from(2).pow(index));
    }
  }

  void clearBitBoard() {
    for (int i = 0; i < 6; i++) {
      whitePieces[i] = BigInt.zero;
      blackPieces[i] = BigInt.zero;
    }
  }

  BigInt getPiecePath(Piece piece, int piecePosition, BigInt selfboard, BigInt enemyboard) {
    return MoveGenerator.getPiecePath(piece, 63-piecePosition, selfboard, enemyboard);
  }
}