import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../game/game_controller.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'game_screen.dart';

class ResultScreen extends StatefulWidget {
  final GameResult result;
  final Difficulty difficulty;

  const ResultScreen(
      {super.key, required this.result, required this.difficulty});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnim;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _scaleAnim = CurvedAnimation(
        parent: _scaleController, curve: Curves.elasticOut);

    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);

    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 300),
        () => _fadeController.forward());

    // Haptic feedback based on result
    if (widget.result == GameResult.playerWin) {
      HapticFeedback.heavyImpact();
    } else if (widget.result == GameResult.aiWin) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Result icon
              ScaleTransition(
                scale: _scaleAnim,
                child: Text(
                  config.icon,
                  style: TextStyle(
                    fontSize: 90,
                    shadows: [
                      Shadow(
                        color: config.color.withOpacity(0.6),
                        blurRadius: 40,
                        offset: const Offset(0, 0),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    Text(
                      config.title,
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: config.color,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      config.subtitle,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.textSecondary,
                        letterSpacing: 1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: widget.difficulty.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: widget.difficulty.color.withOpacity(0.4)),
                      ),
                      child: Text(
                        'vs ${widget.difficulty.label} AI',
                        style: TextStyle(
                            fontSize: 13,
                            color: widget.difficulty.color,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1),
                      ),
                    ),
                    const SizedBox(height: 56),

                    // Play Again
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            PageRouteBuilder(
                              transitionDuration:
                                  const Duration(milliseconds: 500),
                              pageBuilder: (_, animation, __) =>
                                  GameScreen(difficulty: widget.difficulty),
                              transitionsBuilder: (_, animation, __, child) =>
                                  FadeTransition(
                                      opacity: animation, child: child),
                            ),
                          );
                        },
                        child: const Text('PLAY AGAIN',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 3)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Home
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            PageRouteBuilder(
                              transitionDuration:
                                  const Duration(milliseconds: 500),
                              pageBuilder: (_, animation, __) =>
                                  const HomeScreen(),
                              transitionsBuilder: (_, animation, __, child) =>
                                  FadeTransition(
                                      opacity: animation, child: child),
                            ),
                          );
                        },
                        child: const Text('MAIN MENU',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _ResultConfig _getConfig() {
    switch (widget.result) {
      case GameResult.playerWin:
        return _ResultConfig(
          icon: '🏆',
          title: 'VICTORY!',
          subtitle: 'Outstanding play! You defeated the AI.',
          color: AppTheme.primaryGold,
        );
      case GameResult.aiWin:
        return _ResultConfig(
          icon: '♟',
          title: 'DEFEATED',
          subtitle: 'The AI won this round.\nStudy your mistakes and try again!',
          color: AppTheme.checkSquare,
        );
      case GameResult.draw:
        return _ResultConfig(
          icon: '🤝',
          title: 'DRAW',
          subtitle:
              'A well-matched game!\nNeither side could claim victory.',
          color: AppTheme.textSecondary,
        );
    }
  }
}

class _ResultConfig {
  final String icon;
  final String title;
  final String subtitle;
  final Color color;

  _ResultConfig(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.color});
}
