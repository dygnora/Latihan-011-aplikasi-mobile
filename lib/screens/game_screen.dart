import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:hello_world/game/hello_world_engine.dart';
import 'package:hello_world/widgets/code_preview_card.dart';
import 'package:hello_world/widgets/terminal_background.dart';

/// Active gameplay screen running a 60fps Ticker loop over [HelloWorldEngine].
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    required this.highScore,
    required this.onExitToMenu,
    required this.onRecordResult,
  });

  final GameMode mode;
  final int highScore;
  final VoidCallback onExitToMenu;
  final void Function(int score, int buildsCompleted) onRecordResult;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final HelloWorldEngine _engine;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  bool _reportedGameOver = false;

  @override
  void initState() {
    super.initState();
    _engine = HelloWorldEngine(mode: widget.mode);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 0.016
        : (elapsed - _lastTick).inMicroseconds / 1000000.0;
    _lastTick = elapsed;

    final wasGameOver = _engine.isGameOver;
    _engine.update(dt);

    if (!wasGameOver && _engine.isGameOver && !_reportedGameOver) {
      _reportedGameOver = true;
      widget.onRecordResult(_engine.score, _engine.buildsCompleted);
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _handlePlayfieldTap(TapDownDetails details, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    if (width <= 0 || height <= 0) return;

    final outcome = _engine.handleTap(
      normX: details.localPosition.dx / width,
      normY: details.localPosition.dy / height,
      playfieldWidth: width,
      playfieldHeight: height,
    );

    if (outcome == TapOutcome.correctLetter ||
        outcome == TapOutcome.completedBuild ||
        outcome == TapOutcome.collectedBonus) {
      HapticFeedback.lightImpact();
    } else if (outcome == TapOutcome.hitBug) {
      HapticFeedback.heavyImpact();
      if (_engine.isGameOver && !_reportedGameOver) {
        _reportedGameOver = true;
        widget.onRecordResult(_engine.score, _engine.buildsCompleted);
      }
    }

    if (outcome != TapOutcome.none) {
      setState(() {});
    }
  }

  void _restartGame() {
    setState(() {
      _reportedGameOver = false;
      _engine.reset(mode: widget.mode);
    });
  }

  void _togglePause() {
    if (_engine.isGameOver) return;
    setState(() {
      _engine.isPaused = !_engine.isPaused;
    });
  }

  void _exitWithSave() {
    widget.onRecordResult(_engine.score, _engine.buildsCompleted);
    widget.onExitToMenu();
  }

  @override
  Widget build(BuildContext context) {
    final errorFlash = (_engine.errorFlashTimer / 0.28).clamp(0.0, 1.0);

    return Scaffold(
      body: TerminalBackground(
        errorFlash: errorFlash,
        child: SafeArea(
          child: Column(
            children: [
              // Top HUD bar
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Row(
                  children: [
                    // Back / Pause button
                    _HudIconButton(
                      icon: _engine.isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      tooltip: _engine.isPaused ? 'Lanjut' : 'Jeda',
                      onTap: _togglePause,
                    ),
                    const SizedBox(width: 8),

                    // Score + Combo
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF121824),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF283548)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'SCORE',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                Text(
                                  '${_engine.score}',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            if (_engine.combo >= 2)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF39FF14)
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFF39FF14),
                                  ),
                                ),
                                child: Text(
                                  'x${min(_engine.combo, 10)}',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF39FF14),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Lives (Arcade) or Zen badge
                    if (widget.mode == GameMode.arcade)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF121824),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF283548)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < HelloWorldEngine.maxLives; i++)
                              Padding(
                                padding: EdgeInsets.only(
                                  left: i == 0 ? 0 : 3,
                                ),
                                child: Icon(
                                  i < _engine.lives
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 18,
                                  color: i < _engine.lives
                                      ? const Color(0xFFFF5555)
                                      : const Color(0xFF475569),
                                ),
                              ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF121824),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF58A6FF).withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Text(
                          'SANTAI',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF58A6FF),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Arcade Time Progress Bar
              if (widget.mode == GameMode.arcade)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            minHeight: 7,
                            value: (_engine.timeRemaining /
                                    HelloWorldEngine.maxTimeSeconds)
                                .clamp(0.0, 1.0),
                            backgroundColor: const Color(0xFF1E293B),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _engine.timeRemaining <= 10.0
                                  ? const Color(0xFFFF5555)
                                  : const Color(0xFF39FF14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '${_engine.timeRemaining.ceil()}s',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _engine.timeRemaining <= 10.0
                                ? const Color(0xFFFF6B6B)
                                : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Target Code Preview Card
              CodePreviewCard(
                snippet: _engine.currentSnippet,
                progress: _engine.progress,
                level: _engine.level,
              ),

              const SizedBox(height: 6),

              // Interactive Playfield
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (d) => _handlePlayfieldTap(d, constraints),
                          child: CustomPaint(
                            painter: _PlayfieldPainter(
                              tokens: _engine.tokens,
                              particles: _engine.particles,
                              feedbacks: _engine.feedbacks,
                              nextExpectedChar: _engine.nextExpectedChar,
                            ),
                          ),
                        ),

                        // Build succeeded celebration banner
                        if (_engine.buildBannerTimer > 0 && !_engine.isGameOver)
                          Positioned(
                            top: 14,
                            left: 24,
                            right: 24,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0E2318)
                                        .withValues(alpha: 0.94),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF39FF14),
                                    ),
                                  ),
                                  child: Text(
                                    'BUILD v${_engine.level - 1}.0 SUCCEEDED!',
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF39FF14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Pause overlay
                        if (_engine.isPaused && !_engine.isGameOver)
                          _OverlayCard(
                            title: 'KOMPILASI DIJEDA',
                            subtitle:
                                'Build v${_engine.level}.0 • Skor: ${_engine.score}',
                            primaryLabel: 'LANJUTKAN',
                            onPrimary: _togglePause,
                            secondaryLabel: 'KEMBALI KE MENU',
                            onSecondary: _exitWithSave,
                          ),

                        // Game Over overlay
                        if (_engine.isGameOver)
                          _OverlayCard(
                            title: _engine.lives <= 0
                                ? 'FATAL ERROR!'
                                : 'WAKTU HABIS!',
                            subtitle:
                                'Skor Akhir: ${_engine.score}\nBuild Selesai: ${_engine.buildsCompleted}x • Max Combo: ${_engine.maxCombo}x\nRekor Terbaik: ${max(widget.highScore, _engine.score)}',
                            accentColor: const Color(0xFFFF5555),
                            primaryLabel: 'MAIN LAGI',
                            onPrimary: _restartGame,
                            secondaryLabel: 'MENU UTAMA',
                            onSecondary: widget.onExitToMenu,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HudIconButton extends StatelessWidget {
  const _HudIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF121824),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF283548)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _OverlayCard extends StatelessWidget {
  const _OverlayCard({
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    this.accentColor = const Color(0xFF58A6FF),
  });

  final String title;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF070A10).withValues(alpha: 0.78),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF121824),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accentColor.withValues(alpha: 0.7)),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.16),
                blurRadius: 24,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFFCBD5E1),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onPrimary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF39FF14),
                    foregroundColor: const Color(0xFF07110B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    primaryLabel,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: onSecondary,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFCBD5E1),
                    side: const BorderSide(color: Color(0xFF283548)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    secondaryLabel,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayfieldPainter extends CustomPainter {
  _PlayfieldPainter({
    required this.tokens,
    required this.particles,
    required this.feedbacks,
    required this.nextExpectedChar,
  });

  final List<FallingToken> tokens;
  final List<SparkParticle> particles;
  final List<FloatingFeedback> feedbacks;
  final String nextExpectedChar;

  @override
  void paint(Canvas canvas, Size size) {
    // Draw particles behind tokens.
    for (final p in particles) {
      final alpha = p.progress;
      final paint = Paint()
        ..color = p.color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.size * (0.5 + 0.5 * alpha),
        paint,
      );
    }

    // Draw falling tokens.
    for (final token in tokens) {
      final center = Offset(token.x * size.width, token.y * size.height);
      final r = token.radius;
      final isTarget =
          token.kind == TokenKind.letter && token.label == nextExpectedChar;

      Color fillColor;
      Color borderColor;
      Color textColor;

      switch (token.kind) {
        case TokenKind.bug:
          fillColor = const Color(0xFF2B1216);
          borderColor = const Color(0xFFFF5555);
          textColor = const Color(0xFFFF8585);
        case TokenKind.bonus:
          fillColor = const Color(0xFF2A210D);
          borderColor = const Color(0xFFF2CC60);
          textColor = const Color(0xFFF2CC60);
        case TokenKind.letter:
          if (isTarget) {
            fillColor = const Color(0xFF0E291A);
            borderColor = const Color(0xFF39FF14);
            textColor = const Color(0xFF39FF14);
          } else {
            fillColor = const Color(0xFF151E2E);
            borderColor = const Color(0xFF334155);
            textColor = const Color(0xFFCBD5E1);
          }
      }

      if (isTarget || token.kind == TokenKind.bonus) {
        canvas.drawCircle(
          center,
          r + 5,
          Paint()
            ..color = borderColor.withValues(alpha: 0.22)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }

      final rect = RRect.fromRectAndRadius(
        Rect.fromCircle(center: center, radius: r),
        Radius.circular(token.kind == TokenKind.bug ? 12 : 16),
      );

      canvas.drawRRect(rect, Paint()..color = fillColor);
      canvas.drawRRect(
        rect,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = isTarget ? 2.4 : 1.6,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: token.label,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: token.kind == TokenKind.bug ? 13 : 22,
            fontWeight: FontWeight.w900,
            color: textColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        center - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }

    // Draw floating feedback labels on top.
    for (final f in feedbacks) {
      final tp = TextPainter(
        text: TextSpan(
          text: f.text,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: f.color.withValues(alpha: f.progress),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(
        canvas,
        Offset(
          f.x * size.width - tp.width / 2,
          f.y * size.height - tp.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PlayfieldPainter oldDelegate) => true;
}
