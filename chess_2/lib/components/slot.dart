import 'package:chess_2/extensions/piece_extensions.dart';
import 'package:chess_2/model/board_state.dart';
import 'package:chess_2/model/piece.dart';
import 'package:chess_2/themeData.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Slot extends StatelessWidget {

  final int index;

  const Slot({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final board = Provider.of<BoardState>(context);
    
    return ChangeNotifierProvider.value(
        value: board.slots[index],
        child: Consumer<SlotState>(
          builder: (context, value, child) => SlotInner(slotState: value),
      ),
    );
  }
}

class SlotInner extends StatelessWidget {

  final SlotState slotState;

  const SlotInner({super.key, required this.slotState});

  @override
  Widget build(BuildContext context) {
    var colour = getColour();
    Piece? piece = slotState.piece;

    return GestureDetector(
      onTap: () => slotState.onTapCallback(),
      child: Container(
        color: colour,
        child: piece != null ? PiceRender(piece: piece) : null,
      ),
    );
  }

  Color getColour() {
    var isHighlighted = slotState.isHighlighted;
    var isSelected = slotState.isSelected;
    var baseColour = slotState.isWhite ? BoardThemeData.whiteColor : BoardThemeData.blackColor;

    var colour = isHighlighted ? Color.alphaBlend(BoardThemeData.highlightColor, baseColour) : baseColour;
    if (isSelected) {
      colour = Color.alphaBlend(BoardThemeData.selectedColor, baseColour);
    }

    return colour;
  }
}

class PiceRender extends StatelessWidget {
  const PiceRender({super.key, required this.piece});
  final Piece piece;

  @override
  Widget build(BuildContext context) {
    return Image(image: AssetImage(piece.assetPath));
  }
}
