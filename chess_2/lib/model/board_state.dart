import 'package:chess_2/extensions/piece_colour_extensions.dart';
import 'package:chess_2/model/bit_board.dart';
import 'package:chess_2/model/piece.dart';
import 'package:flutter/widgets.dart';

class BoardState extends ChangeNotifier {
  late BitBoard bitBoard;
  late List<SlotState> slots;
  //late List<Piece?> pieces;

  PieceColor playerColour = PieceColor.white;

  GameState gameState = GameState.whiteToMove;

  int? _selectedPieceIndex;

  BoardState() {
    // pieces = List.filled(64, null);
    bitBoard = BitBoard();
    slots = List.generate(64, (index) => SlotState(index, this));
    addTestData();
    gameState = GameState.whiteToMove;
  }

  void addTestData() {
    var white = PieceColor.white;

    addPiece(Piece(PieceType.rook, white), 56);
    addPiece(Piece(PieceType.knight, white), 57);
    addPiece(Piece(PieceType.bishop, white), 58);
    addPiece(Piece(PieceType.queen, white), 59);
    addPiece(Piece(PieceType.king, white), 60);
    addPiece(Piece(PieceType.bishop, white), 61);
    addPiece(Piece(PieceType.knight, white), 62);
    addPiece(Piece(PieceType.rook, white), 63);

    for (int i = 48; i < 56; i++) {
      addPiece(Piece(PieceType.pawn, white), i);
    }

    var black = PieceColor.black;
    addPiece(Piece(PieceType.rook, black), 0);
    addPiece(Piece(PieceType.knight, black), 1);
    addPiece(Piece(PieceType.bishop, black), 2);
    addPiece(Piece(PieceType.queen, black), 3);
    addPiece(Piece(PieceType.king, black), 4);
    addPiece(Piece(PieceType.bishop, black), 5);
    addPiece(Piece(PieceType.knight, black), 6);
    addPiece(Piece(PieceType.rook, black), 7);
    for (int i = 8; i < 16; i++) {
      addPiece(Piece(PieceType.pawn, black), i);
    }
  }

  void addPiece(Piece piece, int index) {
    slots[index].piece = piece;
    bitBoard.addPiece(piece, 63 - index);
  }

  void clearFilters() {
    for (var slot in slots) {
      slot.isHighlighted = false;
      slot.isSelected = false;
    }
  }

  void slotClicked(int index) {
    if (_selectedPieceIndex == null) {
      // if clicking on a slot with a piece
      if (slots[index].piece != null) {
        clearFilters();
        _selectedPieceIndex = index;
        
        var pieceColour = slots[index].piece!.color;
        // Highlight possible moves
        slots[index].isSelected = true;
        var selfboard = bitBoard.getSidesBitBoard(pieceColour);
        var enemyboard = bitBoard.getSidesBitBoard(pieceColour.opposite);
        var validMoves =
            bitBoard.getPiecePath(slots[index].piece!, index, selfboard, enemyboard);
        setSelectedFromBitMap(validMoves);
      } else {
        // Invalid move, do nothing
        return;
      }
    } else {
      if (isValidMove(_selectedPieceIndex!, index)) {
        
        movePiece(_selectedPieceIndex!, index);
      }
      clearFilters();
      _selectedPieceIndex = null;
    }
  }

  void setSelectedFromBitMap(BigInt bitMap) {
    for (int i = 0; i < 64; i++) {
      if ((bitMap & (BigInt.one << i)) != BigInt.zero) {
        slots[63 - i].isHighlighted = true;
      }
    }
  }

  bool isValidMove(int fromIndex, int toIndex) {
    var pieceColour = slots[fromIndex].piece!.color;
    // Check player moving their own piece
    if (pieceColour == PieceColor.white && gameState != GameState.whiteToMove ||
        pieceColour == PieceColor.black && gameState != GameState.blackToMove) {
      //return false;
    }

    // initial check to make sure not taking own piece
    if (slots[toIndex].piece != null) {
      if (slots[toIndex].piece!.color == slots[fromIndex].piece!.color) {
        return false;
      }
    }

    if (slots[toIndex].isHighlighted) {
      return true;
    }

    // Implement your move validation logic here
    // For now, let's just allow all moves
    return false;
  }

  void movePiece(int fromIndex, int toIndex) {
    var fromPiece = slots[fromIndex].piece;
    var toPiece = slots[toIndex].piece;

    if (fromPiece == null) {
      print("No piece at fromIndex");
      return;
    }

    if(toPiece != null) {
      // Remove the piece from the board
      bitBoard.removePiece(toPiece, 63 - toIndex);
    } 

    bitBoard.removePiece(slots[fromIndex].piece!, 63 - fromIndex);
    bitBoard.addPiece(slots[fromIndex].piece!, 63 - toIndex);

    slots[toIndex].piece = slots[fromIndex].piece;
    slots[fromIndex].piece = null;

    if(isPawnPromotion(toIndex)) {
      // Handle pawn promotion
      bitBoard.removePiece(slots[toIndex].piece!, 63 - toIndex);
      slots[toIndex].piece = Piece(PieceType.queen, fromPiece.color);
      bitBoard.addPiece(slots[toIndex].piece!, 63 - toIndex);
    } 
  }

  bool isPawnPromotion(int toIndex) {
    var piece = slots[toIndex].piece;
    if (piece == null || piece.type != PieceType.pawn) return false;

    if (piece.color == PieceColor.white && toIndex < 8) {
      return true; // White pawn reaches the last row
    } else if (piece.color == PieceColor.black && toIndex >= 56) {
      return true; // Black pawn reaches the first row
    }
    return false;
  }
}

enum GameState {
  whiteToMove,
  blackToMove,
  checkmate,
  stalemate,
}

class SlotState extends ChangeNotifier {
  final BoardState _boardState;

  final int index;
  late final bool isWhite;

  bool _isHighlighted = false;
  bool get isHighlighted => _isHighlighted;
  set isHighlighted(bool value) {
    if(value == _isHighlighted) return;
    _isHighlighted = value;
    notifyListeners();
  }

  bool _isSelected = false;
  bool get isSelected => _isSelected;
  set isSelected(bool value) {
    if(value == _isSelected) return;
    _isSelected = value;
    notifyListeners();
  }

  late Function() onTapCallback;

  Piece? piece;

  SlotState(this.index, this._boardState) {
    isWhite = (index ~/ 8 + index % 8) % 2 == 0;
    onTapCallback = () {
      _boardState.slotClicked(index);
    };
  }
}
