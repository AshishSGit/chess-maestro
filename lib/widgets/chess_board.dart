import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:chess/chess.dart' as ch;
import '../game/game_controller.dart';
import '../theme/app_theme.dart';
import 'piece_svgs.dart';

class ChessBoardWidget extends StatelessWidget {
  final GameController controller;

  const ChessBoardWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.boardBorder, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryGold.withOpacity(0.25),
              blurRadius: 16,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final squareSize = constraints.maxWidth;
            return Stack(
              alignment: Alignment.center,
              children: [
                // Legal move indicator — empty square (proportional dot)
                if (isLegalTarget && piece == null)
                  Container(
                    width: squareSize * 0.32,
                    height: squareSize * 0.32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.legalMoveEmpty.withOpacity(0.5),
                    ),
                  ),
                // Legal move indicator — capture (corner triangles)
                if (isLegalTarget && piece != null)
                  CustomPaint(
                    size: Size(squareSize, squareSize),
                    painter: _CornerTrianglePainter(
                      color: AppTheme.legalMoveCapture.withOpacity(0.65),
                    ),
                  ),
                // Piece (SVG)
                if (piece != null)
                  AnimatedScale(
                    scale: isSelected ? 1.12 : 1.0,
                    duration: const Duration(milliseconds: 150),
                    child: SizedBox(
                      width: squareSize * 0.82,
                      height: squareSize * 0.82,
                      child: SvgPicture.string(
                        getSvgForPiece(piece.type, piece.color),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                // Rank labels (left edge)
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
                // File labels (bottom edge)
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
            );
          },
        ),
      ),
    );
  }
}

/// Paints four small triangles in each corner of a square (capture indicator).
class _CornerTrianglePainter extends CustomPainter {
  final Color color;

  _CornerTrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final s = size.width;
    final t = s * 0.22; // triangle leg size

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(t, 0)
        ..lineTo(0, t)
        ..close(),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(s, 0)
        ..lineTo(s - t, 0)
        ..lineTo(s, t)
        ..close(),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, s)
        ..lineTo(t, s)
        ..lineTo(0, s - t)
        ..close(),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(s, s)
        ..lineTo(s - t, s)
        ..lineTo(s, s - t)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerTrianglePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
