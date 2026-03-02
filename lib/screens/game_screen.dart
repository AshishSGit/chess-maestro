import 'package:flutter/material.dart';
import '../game/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/chess_board.dart';
import 'home_screen.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GameController(difficulty: widget.difficulty);
    _controller.addListener(_onGameChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onGameChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onGameChanged() {
    if (mounted) {
      setState(() {});
      if (_controller.isGameOver && _controller.result != null) {
        // Brief delay so user sees final board state
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 600),
                pageBuilder: (_, animation, __) => ResultScreen(
                  result: _controller.result!,
                  difficulty: widget.difficulty,
                ),
                transitionsBuilder: (_, animation, __, child) =>
                    FadeTransition(opacity: animation, child: child),
              ),
            );
          }
        });
      }
    }
  }

  void _confirmResign() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Resign?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
            'Are you sure you want to resign this game?',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _controller.resign();
            },
            child: const Text('Resign',
                style: TextStyle(
                    color: AppTheme.checkSquare,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusText = _getStatusText();
    final statusColor = _getStatusColor();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios,
                        color: AppTheme.textSecondary, size: 20),
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                          builder: (_) => const HomeScreen()),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'CHESS MAESTRO',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.primaryGold,
                            letterSpacing: 3,
                          ),
                        ),
                        Text(
                          widget.difficulty.label,
                          style: TextStyle(
                              fontSize: 11,
                              color: widget.difficulty.color,
                              letterSpacing: 1),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.flag_outlined,
                        color: AppTheme.textSecondary, size: 20),
                    onPressed: _confirmResign,
                  ),
                ],
              ),
            ),

            // AI side info
            _PlayerBar(
              label: 'AI',
              icon: '♚',
              color: AppTheme.textSecondary,
              isThinking: _controller.isAiThinking,
              isCurrentTurn: !_controller.isPlayerTurn,
            ),

            const SizedBox(height: 4),

            // Chess board — constrained to fit viewport
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ChessBoardWidget(controller: _controller),
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Player side info
            _PlayerBar(
              label: 'You',
              icon: '♔',
              color: Colors.white,
              isThinking: false,
              isCurrentTurn: _controller.isPlayerTurn,
            ),

            const SizedBox(height: 12),

            // Status bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: statusColor.withOpacity(0.4), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_controller.isAiThinking) ...[
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryGold,
                        strokeWidth: 2,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  String _getStatusText() {
    if (_controller.isAiThinking) return 'AI is thinking...';
    switch (_controller.status) {
      case GameStatus.check:
        return _controller.chess.turn.name == 'WHITE'
            ? '⚠️  Your king is in check!'
            : '⚠️  AI king is in check!';
      case GameStatus.checkmate:
        return 'Checkmate!';
      case GameStatus.stalemate:
        return 'Stalemate — Draw!';
      case GameStatus.draw:
        return 'Draw!';
      default:
        return _controller.isPlayerTurn
            ? 'Your move (White)'
            : 'AI is ready...';
    }
  }

  Color _getStatusColor() {
    if (_controller.status == GameStatus.check) return AppTheme.checkSquare;
    if (_controller.status == GameStatus.checkmate) return AppTheme.checkSquare;
    if (_controller.isPlayerTurn) return AppTheme.primaryGold;
    return AppTheme.textSecondary;
  }
}

class _PlayerBar extends StatelessWidget {
  final String label;
  final String icon;
  final Color color;
  final bool isThinking;
  final bool isCurrentTurn;

  const _PlayerBar({
    required this.label,
    required this.icon,
    required this.color,
    required this.isThinking,
    required this.isCurrentTurn,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isCurrentTurn
                  ? AppTheme.primaryGold.withOpacity(0.15)
                  : AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrentTurn
                    ? AppTheme.primaryGold
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(icon,
                  style: TextStyle(fontSize: 24, color: color)),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: isCurrentTurn ? Colors.white : AppTheme.textSecondary,
              fontWeight:
                  isCurrentTurn ? FontWeight.bold : FontWeight.normal,
              fontSize: 16,
            ),
          ),
          if (isThinking) ...[
            const SizedBox(width: 8),
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                  color: AppTheme.primaryGold, strokeWidth: 2),
            ),
          ],
          const Spacer(),
          if (isCurrentTurn)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'TURN',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.primaryGold,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
