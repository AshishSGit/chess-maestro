import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chess/chess.dart' as ch;
import '../game/game_controller.dart';
import '../theme/app_theme.dart';

class ChessBoardWidget extends StatelessWidget {
  final GameController controller;

  const ChessBoardWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryGold.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 2,
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Column(
            children: List.generate(8, (row) {
              return Expanded(
                child: Row(
                  children: List.generate(8, (col) {
                    return Expanded(child: _buildSquare(context, row, col));
                  }),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildSquare(BuildContext context, int row, int col) {
    final isLight = (row + col) % 2 == 0;
    final square = controller.rowColToAlgebraic(row, col);
    final piece = controller.getPieceAt(row, col);
    final isSelected = controller.selectedSquare == square;
    final isLegalTarget = controller.legalTargets.contains(square);
    final isLastMoveFrom = controller.lastMoveFrom == square;
    final isLastMoveTo = controller.lastMoveTo == square;
    final isKingInCheck = controller.status == GameStatus.check &&
        piece != null &&
        piece.type == ch.PieceType.KING &&
        piece.color == controller.chess.turn;

    Color squareColor;
    if (isKingInCheck) {
      squareColor = AppTheme.checkSquare.withOpacity(0.8);
    } else if (isSelected) {
      squareColor = AppTheme.selectedSquare.withOpacity(0.7);
    } else if (isLastMoveFrom || isLastMoveTo) {
      squareColor = AppTheme.lastMoveHighlight.withOpacity(0.45);
    } else {
      squareColor = isLight ? AppTheme.lightSquare : AppTheme.darkSquare;
    }

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        controller.onSquareTapped(row, col);
      },
      child: Container(
        color: squareColor,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Legal move indicator
            if (isLegalTarget && piece == null)
              Container(
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.center,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.legalMoveEmpty.withOpacity(0.55),
                  ),
                ),
              ),
            if (isLegalTarget && piece != null)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.legalMoveCapture.withOpacity(0.7),
                    width: 3,
                  ),
                ),
              ),
            // Piece
            if (piece != null)
              AnimatedScale(
                scale: isSelected ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: _PieceWidget(piece: piece),
              ),
            // Rank/file labels on edges
            if (col == 0)
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Text(
                    '${8 - row}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isLight
                          ? AppTheme.darkSquare
                          : AppTheme.lightSquare,
                    ),
                  ),
                ),
              ),
            if (row == 7)
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Text(
                    'abcdefgh'[col],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isLight
                          ? AppTheme.darkSquare
                          : AppTheme.lightSquare,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PieceWidget extends StatelessWidget {
  final ch.Piece piece;

  const _PieceWidget({required this.piece});

  String get symbol {
    if (piece.color == ch.Color.WHITE) {
      switch (piece.type) {
        case ch.PieceType.KING:
          return '♔';
        case ch.PieceType.QUEEN:
          return '♕';
        case ch.PieceType.ROOK:
          return '♖';
        case ch.PieceType.BISHOP:
          return '♗';
        case ch.PieceType.KNIGHT:
          return '♘';
        case ch.PieceType.PAWN:
          return '♙';
        default:
          return '';
      }
    } else {
      switch (piece.type) {
        case ch.PieceType.KING:
          return '♚';
        case ch.PieceType.QUEEN:
          return '♛';
        case ch.PieceType.ROOK:
          return '♜';
        case ch.PieceType.BISHOP:
          return '♝';
        case ch.PieceType.KNIGHT:
          return '♞';
        case ch.PieceType.PAWN:
          return '♟';
        default:
          return '';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth * 0.78;
        return Stack(
          alignment: Alignment.center,
          children: [
            // Shadow for depth
            Text(
              symbol,
              style: TextStyle(
                fontSize: size,
                color: Colors.black.withOpacity(0.35),
                height: 1.05,
              ),
            ),
            Text(
              symbol,
              style: TextStyle(
                fontSize: size,
                color: piece.color == ch.Color.WHITE
                    ? Colors.white
                    : const Color(0xFF1A1A1A),
                shadows: piece.color == ch.Color.WHITE
                    ? [
                        const Shadow(
                          color: Color(0xFF888888),
                          blurRadius: 1,
                          offset: Offset(0.5, 1),
                        )
                      ]
                    : [
                        const Shadow(
                          color: Colors.white24,
                          blurRadius: 1,
                          offset: Offset(0.5, 1),
                        )
                      ],
              ),
            ),
          ],
        );
      },
    );
  }
}
