import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:chess/chess.dart' as ch;
import 'chess_ai.dart';

enum Difficulty { easy, medium, hard }

extension DifficultyExtension on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Beginner';
      case Difficulty.medium:
        return 'Intermediate';
      case Difficulty.hard:
        return 'Master';
    }
  }

  int get depth {
    switch (this) {
      case Difficulty.easy:
        return 1;
      case Difficulty.medium:
        return 3;
      case Difficulty.hard:
        return 5;
    }
  }

  Color get color {
    switch (this) {
      case Difficulty.easy:
        return const Color(0xFF4CAF50);
      case Difficulty.medium:
        return const Color(0xFFF59E0B);
      case Difficulty.hard:
        return const Color(0xFFEF4444);
    }
  }
}

enum GameStatus { playing, check, checkmate, stalemate, draw }

enum GameResult { playerWin, aiWin, draw }

class GameController extends ChangeNotifier {
  late ch.Chess _chess;
  final Difficulty difficulty;

  // Player is always white, AI is black
  String? selectedSquare;
  Set<String> legalTargets = {};
  String? lastMoveFrom;
  String? lastMoveTo;
  bool isAiThinking = false;
  GameResult? result;

  GameController({required this.difficulty}) {
    _chess = ch.Chess();
  }

  ch.Chess get chess => _chess;

  GameStatus get status {
    if (_chess.in_checkmate) return GameStatus.checkmate;
    if (_chess.in_stalemate) return GameStatus.stalemate;
    if (_chess.in_draw) return GameStatus.draw;
    if (_chess.in_check) return GameStatus.check;
    return GameStatus.playing;
  }

  bool get isGameOver =>
      status == GameStatus.checkmate ||
      status == GameStatus.stalemate ||
      status == GameStatus.draw;

  bool get isPlayerTurn => _chess.turn == ch.Color.WHITE && !isAiThinking;

  String rowColToAlgebraic(int row, int col) {
    const files = 'abcdefgh';
    final rank = 8 - row;
    return '${files[col]}$rank';
  }

  (int, int) algebraicToRowCol(String square) {
    const files = 'abcdefgh';
    final col = files.indexOf(square[0]);
    final row = 8 - int.parse(square[1]);
    return (row, col);
  }

  ch.Piece? getPieceAt(int row, int col) {
    return _chess.get(rowColToAlgebraic(row, col));
  }

  void onSquareTapped(int row, int col) {
    if (!isPlayerTurn || isGameOver) return;

    final square = rowColToAlgebraic(row, col);
    final piece = _chess.get(square);

    // If tapping a legal target, make the move
    if (selectedSquare != null && legalTargets.contains(square)) {
      _makePlayerMove(selectedSquare!, square);
      return;
    }

    // If tapping own piece, select it
    if (piece != null && piece.color == ch.Color.WHITE) {
      selectedSquare = square;
      _computeLegalTargets(square);
      notifyListeners();
      return;
    }

    // Deselect
    selectedSquare = null;
    legalTargets = {};
    notifyListeners();
  }

  void _computeLegalTargets(String from) {
    final moves = _chess.moves({'verbose': true});
    legalTargets = moves
        .where((m) => (m as Map)['from'] == from)
        .map((m) => (m as Map)['to'] as String)
        .toSet();
  }

  void _makePlayerMove(String from, String to) {
    // Handle pawn promotion — always promote to queen
    String? promotion;
    final piece = _chess.get(from);
    if (piece != null &&
        piece.type == ch.PieceType.PAWN &&
        (to[1] == '8' || to[1] == '1')) {
      promotion = 'q';
    }

    final moveMap = {'from': from, 'to': to, if (promotion != null) 'promotion': promotion};
    final success = _chess.move(moveMap);

    if (!success) return;

    lastMoveFrom = from;
    lastMoveTo = to;
    selectedSquare = null;
    legalTargets = {};
    notifyListeners();

    if (!isGameOver) {
      _triggerAiMove();
    } else {
      _setResult();
    }
  }

  void _setResult() {
    if (status == GameStatus.checkmate) {
      result = _chess.turn == ch.Color.WHITE ? GameResult.aiWin : GameResult.playerWin;
    } else {
      result = GameResult.draw;
    }
    notifyListeners();
  }

  Future<void> _triggerAiMove() async {
    isAiThinking = true;
    notifyListeners();

    // Small delay to let UI update before compute starts
    await Future.delayed(const Duration(milliseconds: 200));

    final bestMove = await compute(computeBestMove, {
      'fen': _chess.fen,
      'depth': difficulty.depth,
    });

    if (bestMove != null) {
      final success = _chess.move(bestMove);
      if (success) {
        lastMoveFrom = bestMove['from'];
        lastMoveTo = bestMove['to'];
      }
    }

    isAiThinking = false;
    notifyListeners();

    if (isGameOver) {
      _setResult();
    }
  }

  void resign() {
    result = GameResult.aiWin;
    notifyListeners();
  }

  void newGame() {
    _chess = ch.Chess();
    selectedSquare = null;
    legalTargets = {};
    lastMoveFrom = null;
    lastMoveTo = null;
    isAiThinking = false;
    result = null;
    notifyListeners();
  }

  // Returns the move count for display
  int get moveCount => _chess.history.length;
}
