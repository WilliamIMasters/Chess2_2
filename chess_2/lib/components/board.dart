import 'package:chess_2/components/slot.dart';
import 'package:chess_2/model/board_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Board extends StatelessWidget {
  const Board({super.key});

  // @override
  // Widget build(BuildContext context) {
  //   const boardWidth = 8;
  //   const boardHeight = 8;
  //   return GridView.count(crossAxisCount: boardWidth, children: List.generate(boardWidth * boardHeight, (index) {

  //     return BoardSlot(slotState: boardState.slots![index]);
  //   }));
  // }

  @override
  Widget build(BuildContext context) {
    var slotSize = 64.0;
    return Consumer<BoardState>(
      builder: (context, boardState, child) => Stack(
        children: [
          for (var slot in boardState.slots)
            Positioned(
              left: (slot.index % 8) * slotSize,
              top: (slot.index ~/ 8) * slotSize,
              width: slotSize,
              height: slotSize,
              child: Slot(index: slot.index),
            ),
        ],
      ),
    );
  }
}
