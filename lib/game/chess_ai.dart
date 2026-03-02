import 'package:chess/chess.dart' as ch;

// Piece-square tables (from white's perspective, row 0 = rank 8, row 7 = rank 1)
const List<int> _pawnTable = [
   0,  0,  0,  0,  0,  0,  0,  0,
  50, 50, 50, 50, 50, 50, 50, 50,
  10, 10, 20, 30, 30, 20, 10, 10,
   5,  5, 10, 25, 25, 10,  5,  5,
   0,  0,  0, 20, 20,  0,  0,  0,
   5, -5,-10,  0,  0,-10, -5,  5,
   5, 10, 10,-20,-20, 10, 10,  5,
   0,  0,  0,  0,  0,  0,  0,  0,
];

const List<int> _knightTable = [
  -50,-40,-30,-30,-30,-30,-40,-50,
  -40,-20,  0,  0,  0,  0,-20,-40,
  -30,  0, 10, 15, 15, 10,  0,-30,
  -30,  5, 15, 20, 20, 15,  5,-30,
  -30,  0, 15, 20, 20, 15,  0,-30,
  -30,  5, 10, 15, 15, 10,  5,-30,
  -40,-20,  0,  5,  5,  0,-20,-40,
  -50,-40,-30,-30,-30,-30,-40,-50,
];

const List<int> _bishopTable = [
  -20,-10,-10,-10,-10,-10,-10,-20,
  -10,  0,  0,  0,  0,  0,  0,-10,
  -10,  0,  5, 10, 10,  5,  0,-10,
  -10,  5,  5, 10, 10,  5,  5,-10,
  -10,  0, 10, 10, 10, 10,  0,-10,
  -10, 10, 10, 10, 10, 10, 10,-10,
  -10,  5,  0,  0,  0,  0,  5,-10,
  -20,-10,-10,-10,-10,-10,-10,-20,
];

const List<int> _rookTable = [
   0,  0,  0,  0,  0,  0,  0,  0,
   5, 10, 10, 10, 10, 10, 10,  5,
  -5,  0,  0,  0,  0,  0,  0, -5,
  -5,  0,  0,  0,  0,  0,  0, -5,
  -5,  0,  0,  0,  0,  0,  0, -5,
  -5,  0,  0,  0,  0,  0,  0, -5,
  -5,  0,  0,  0,  0,  0,  0, -5,
   0,  0,  0,  5,  5,  0,  0,  0,
];

const List<int> _queenTable = [
  -20,-10,-10, -5, -5,-10,-10,-20,
  -10,  0,  0,  0,  0,  0,  0,-10,
  -10,  0,  5,  5,  5,  5,  0,-10,
   -5,  0,  5,  5,  5,  5,  0, -5,
    0,  0,  5,  5,  5,  5,  0, -5,
  -10,  5,  5,  5,  5,  5,  0,-10,
  -10,  0,  5,  0,  0,  0,  0,-10,
  -20,-10,-10, -5, -5,-10,-10,-20,
];

const List<int> _kingTable = [
  -30,-40,-40,-50,-50,-40,-40,-30,
  -30,-40,-40,-50,-50,-40,-40,-30,
  -30,-40,-40,-50,-50,-40,-40,-30,
  -30,-40,-40,-50,-50,-40,-40,-30,
  -20,-30,-30,-40,-40,-30,-30,-20,
  -10,-20,-20,-20,-20,-20,-20,-10,
   20, 20,  0,  0,  0,  0, 20, 20,
   20, 30, 10,  0,  0, 10, 30, 20,
];

int _pieceValue(ch.PieceType type) {
  switch (type) {
    case ch.PieceType.PAWN:
      return 100;
    case ch.PieceType.KNIGHT:
      return 320;
    case ch.PieceType.BISHOP:
      return 330;
    case ch.PieceType.ROOK:
      return 500;
    case ch.PieceType.QUEEN:
      return 900;
    case ch.PieceType.KING:
      return 20000;
    default:
      return 0;
  }
}

List<int> _tableForPiece(ch.PieceType type) {
  switch (type) {
    case ch.PieceType.PAWN:
      return _pawnTable;
    case ch.PieceType.KNIGHT:
      return _knightTable;
    case ch.PieceType.BISHOP:
      return _bishopTable;
    case ch.PieceType.ROOK:
      return _rookTable;
    case ch.PieceType.QUEEN:
      return _queenTable;
    case ch.PieceType.KING:
      return _kingTable;
    default:
      return List.filled(64, 0);
  }
}

String _rowColToAlgebraic(int row, int col) {
  const files = 'abcdefgh';
  final rank = 8 - row;
  return '${files[col]}$rank';
}

int _evaluate(ch.Chess game) {
  if (game.in_checkmate) {
    return game.turn == ch.Color.WHITE ? -99000 : 99000;
  }
  if (game.in_stalemate ||
      game.in_threefold_repetition ||
      game.insufficient_material) {
    return 0;
  }

  int score = 0;
  for (int row = 0; row < 8; row++) {
    for (int col = 0; col < 8; col++) {
      final piece = game.get(_rowColToAlgebraic(row, col));
      if (piece != null) {
        final val = _pieceValue(piece.type);
        final table = _tableForPiece(piece.type);
        int tableIdx;
        if (piece.color == ch.Color.WHITE) {
          tableIdx = row * 8 + col;
          score += val + table[tableIdx];
        } else {
          // Mirror table for black
          tableIdx = (7 - row) * 8 + col;
          score -= val + table[tableIdx];
        }
      }
    }
  }
  return score;
}

int _minimax(
    ch.Chess game, int depth, int alpha, int beta, bool isMaximizing) {
  if (depth == 0 || game.game_over) {
    return _evaluate(game);
  }

  final moves = game.moves({'verbose': true});
  if (moves.isEmpty) return _evaluate(game);

  if (isMaximizing) {
    int maxScore = -999999;
    for (final move in moves) {
      final copy = ch.Chess.fromFEN(game.fen);
      copy.move(move);
      final score = _minimax(copy, depth - 1, alpha, beta, false);
      if (score > maxScore) maxScore = score;
      if (score > alpha) alpha = score;
      if (beta <= alpha) break;
    }
    return maxScore;
  } else {
    int minScore = 999999;
    for (final move in moves) {
      final copy = ch.Chess.fromFEN(game.fen);
      copy.move(move);
      final score = _minimax(copy, depth - 1, alpha, beta, true);
      if (score < minScore) minScore = score;
      if (score < beta) beta = score;
      if (beta <= alpha) break;
    }
    return minScore;
  }
}

// Top-level function for Flutter compute() isolate
Map<String, String>? computeBestMove(Map<String, dynamic> params) {
  final fen = params['fen'] as String;
  final depth = params['depth'] as int;

  final game = ch.Chess.fromFEN(fen);
  final moves = game.moves({'verbose': true});
  if (moves.isEmpty) return null;

  final isMaximizing = game.turn == ch.Color.WHITE;
  int bestScore = isMaximizing ? -999999 : 999999;
  Map<String, String>? bestMove;

  for (final move in moves) {
    final copy = ch.Chess.fromFEN(fen);
    copy.move(move);
    final score = _minimax(copy, depth - 1, -999999, 999999, !isMaximizing);

    if (isMaximizing ? score > bestScore : score < bestScore) {
      bestScore = score;
      final m = move as Map;
      bestMove = {
        'from': m['from'] as String,
        'to': m['to'] as String,
        if (m['promotion'] != null) 'promotion': m['promotion'] as String,
      };
    }
  }

  return bestMove;
}
