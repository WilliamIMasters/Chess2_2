import 'package:chess_2/model/piece.dart';

class MoveGenerator {
  static BigInt getPiecePath(Piece piece, int piecePosition, BigInt selfboard, BigInt enemyboard) {
    switch (piece.type) {
      case PieceType.pawn:
        return pawnPath(piecePosition, selfboard, enemyboard, piece.isBlack);
      case PieceType.rook:
        return rookPath(piecePosition, selfboard, enemyboard, piece.isBlack);
      case PieceType.knight:
        return knightPath(piecePosition, selfboard, enemyboard, piece.isBlack);
      case PieceType.bishop:
        return bishopPath(piecePosition, selfboard, enemyboard, piece.isBlack);
      case PieceType.queen:
        return queenPath(piecePosition, selfboard, enemyboard, piece.isBlack);
      case PieceType.king:
        return kingPath(piecePosition, selfboard, enemyboard, piece.isBlack);
    }
  }

  static BigInt pawnPath(int piecePosition, BigInt selfboard, BigInt enemyboard, bool isBlack) {
    BigInt pawnMask = BigInt.zero;
    BigInt attackMask = BigInt.zero;
    if (isBlack) {
      if (piecePosition >= 47 && piecePosition < 56) {
        //pawnMask for black set at position 63
        pawnMask = BigInt.parse("0x80800000000000");
      } else {
        pawnMask = BigInt.parse("0x80000000000000");
      }
      pawnMask >>= 63 - piecePosition;
      //check if there is a piece blocking, if so, cancel the two step movement
      if (((selfboard | enemyboard) & (BigInt.one << (piecePosition - 8))) != BigInt.zero) {
        pawnMask = BigInt.zero;
      }
      attackMask = BigInt.parse("0xA0000000000000");
      //attackMask preset the pawn position at 62
      if (piecePosition == 63) {
        attackMask <<= 1;
      } else {
        attackMask >>= 62 - piecePosition;
      }
    } else {
      if (piecePosition >= 7 && piecePosition < 16) {
        //pawnMask for white set at position 0
        pawnMask = BigInt.from(0x10100);
      } else {
        pawnMask = BigInt.from(0x100);
      }
      attackMask = BigInt.from(0x500);
      pawnMask <<= piecePosition;
      //check if there is a piece blocking, if so, cancel the two step movement
      if (((selfboard | enemyboard) & (BigInt.one << (piecePosition + 8))) != BigInt.zero) {
        pawnMask = BigInt.zero;
      }
      //attackMask preset the pawn position at 1
      if (piecePosition == 0) {
        attackMask >>= 1;
      } else {
        attackMask <<= piecePosition - 1;
      }
    }
    if (piecePosition % 8 > 6) {
      attackMask &= ~BigInt.parse("0x303030303030303");
    }
    if (piecePosition % 8 < 1) {
      attackMask &= ~BigInt.parse("0xC0C0C0C0C0C0C0C0");
    }
    attackMask &= enemyboard;
    pawnMask ^= pawnMask & (selfboard | enemyboard);
    pawnMask |= attackMask;
    return pawnMask;
  }

  static BigInt rookPath(int piecePosition, BigInt selfboard, BigInt enemyboard, bool isBlack) {
    BigInt legalMoves = BigInt.zero;
    //calculate moves to the right
    for (int i = piecePosition + 1; i <= 63 && i % 8 != 0; i++) {
      //check if the spot is occupied and that its not an enemy
      if ((enemyboard & (BigInt.one << i)) != BigInt.zero) {
        legalMoves |= BigInt.one << i;
        break;
      }
      if ((selfboard & (BigInt.one << i)) != BigInt.zero) {
        break;
      }

      legalMoves |= BigInt.one << i;
    }
    //left
    for (int i = piecePosition - 1; i >= 0 && i % 8 != 7; i--) {
      if ((enemyboard & (BigInt.one << i)) != BigInt.zero) {
        legalMoves |= BigInt.one << i;
        break;
      }
      if ((selfboard & (BigInt.one << i)) != BigInt.zero) {
        break;
      }
      legalMoves |= BigInt.one << i;
    }
    //up
    for (int i = piecePosition + 8; i < 64; i += 8) {
      if ((enemyboard & (BigInt.one << i)) != BigInt.zero) {
        legalMoves |= BigInt.one << i;
        break;
      }
      if ((selfboard & (BigInt.one << i)) != BigInt.zero) {
        break;
      }
      legalMoves |= BigInt.one << i;
    }
    //down
    for (int i = piecePosition - 8; i >= 0; i -= 8) {
      if ((enemyboard & (BigInt.one << i)) != BigInt.zero) {
        legalMoves |= BigInt.one << i;
        break;
      }
      if ((selfboard & (BigInt.one << i)) != BigInt.zero) {
        break;
      }
      legalMoves |= BigInt.one << i;
    }
    return legalMoves;
  }

  static BigInt knightPath(int piecePosition, BigInt selfboard, BigInt enemyboard, bool isBlack) {
    BigInt knightMask = BigInt.from(43234889994);
    int shiftAmount = piecePosition - 18;
    if (shiftAmount >= 0) {
      knightMask <<= shiftAmount;
    } else {
      knightMask >>= -shiftAmount;
    }
    if (piecePosition % 8 > 5) {
      knightMask &= ~BigInt.parse("0x303030303030303"); //0x303030303030303UL;
    }
    if (piecePosition % 8 < 2) {
      knightMask &= ~BigInt.parse("0xC0C0C0C0C0C0C0C0"); //0xC0C0C0C0C0C0C0C0UL;
    }
    knightMask ^= selfboard & knightMask;
    return knightMask;
  }

  static BigInt bishopPath(int piecePosition, BigInt selfboard, BigInt enemyboard, bool isBlack) {
    BigInt legalMoves = BigInt.zero;
    //calculate moves to the top left
    for (int i = piecePosition + 9; i <= 63 && i % 8 != 0; i += 9) {
      //check if the spot is occupied and that its not an enemy
      if ((enemyboard & (BigInt.one << i)) != BigInt.zero) {
        legalMoves |= BigInt.one << i;
        break;
      }
      if ((selfboard & (BigInt.one << i)) != BigInt.zero) {
        break;
      }
      legalMoves |= BigInt.one << i;
    }
    //top right
    for (int i = piecePosition + 7; i <= 63 && i % 8 != 7; i += 7) {
      if ((enemyboard & (BigInt.one << i)) != BigInt.zero) {
        legalMoves |= BigInt.one << i;
        break;
      }
      if ((selfboard & (BigInt.one << i)) != BigInt.zero) {
        break;
      }
      legalMoves |= BigInt.one << i;
    }
    //bot left
    for (int i = piecePosition - 7; i >= 0 && i % 8 != 0; i -= 7) {
      if ((enemyboard & (BigInt.one << i)) != BigInt.zero) {
        legalMoves |= BigInt.one << i;
        break;
      }
      if ((selfboard & (BigInt.one << i)) != BigInt.zero) {
        break;
      }
      legalMoves |= BigInt.one << i;
    }
    //bot right
    for (int i = piecePosition - 9; i >= 0 && i % 8 != 7; i -= 9) {
      if ((enemyboard & (BigInt.one << i)) != BigInt.zero) {
        legalMoves |= BigInt.one << i;
        break;
      }
      if ((selfboard & (BigInt.one << i)) != BigInt.zero) {
        break;
      }
      legalMoves |= BigInt.one << i;
    }
    return legalMoves;
  }

  static BigInt queenPath(int piecePosition, BigInt selfboard, BigInt enemyboard, bool isBlack) {
    BigInt legalMoves = BigInt.zero;
    legalMoves = bishopPath(piecePosition, selfboard, enemyboard, isBlack) |
        rookPath(piecePosition, selfboard, enemyboard, isBlack);
    return legalMoves;
  }

  static BigInt kingPath(int piecePosition, BigInt selfboard, BigInt enemyboard, bool isBlack) {
    BigInt kingMask = BigInt.from(460039);
    int shiftAmount = piecePosition - 9;
    if (shiftAmount >= 0) {
      kingMask <<= shiftAmount;
    } else {
      kingMask >>= -shiftAmount;
    }
    if (piecePosition % 8 > 6) {
      kingMask &= ~BigInt.parse("0x303030303030303");
    }
    if (piecePosition % 8 < 1) {
      kingMask &= ~BigInt.parse("0xC0C0C0C0C0C0C0C0");
    }
    kingMask ^= selfboard & kingMask;
    return kingMask;
  }
}
