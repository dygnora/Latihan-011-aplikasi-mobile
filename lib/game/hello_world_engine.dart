import 'dart:math';
import 'package:flutter/material.dart';

/// Available game modes for Hello World: Compile Rush.
enum GameMode {
  arcade,
  zen,
}

/// Types of falling tokens in the playfield.
enum TokenKind {
  letter,
  bug,
  bonus,
}

/// Represents a programming language snippet shown during compilation.
class LanguageSnippet {
  const LanguageSnippet({
    required this.language,
    required this.prefix,
    required this.suffix,
    required this.accentColor,
  });

  final String language;
  final String prefix;
  final String suffix;
  final Color accentColor;
}

/// A single falling token inside the normalized [0..1] playfield.
class FallingToken {
  FallingToken({
    required this.id,
    required this.kind,
    required this.label,
    required this.x,
    required this.y,
    required this.speed,
    required this.radius,
    required this.driftPhase,
    required this.driftAmp,
  });

  final int id;
  final TokenKind kind;
  final String label;

  /// Normalized horizontal position in [0.10, 0.90].
  double x;

  /// Normalized vertical position in [-0.08, 1.10].
  double y;

  /// Vertical speed in normalized screen heights per second.
  final double speed;

  /// Visual radius in logical pixels.
  final double radius;

  /// Horizontal sine-wave wobble phase & amplitude.
  final double driftPhase;
  final double driftAmp;
}

/// Visual burst particle spawned when tapping a token or completing a build.
class SparkParticle {
  SparkParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    required this.life,
    required this.maxLife,
  });

  double x;
  double y;
  double vx;
  double vy;
  final Color color;
  final double size;
  double life;
  final double maxLife;

  double get progress => (life / maxLife).clamp(0.0, 1.0);
}

/// Floating text feedback shown briefly at a tap location.
class FloatingFeedback {
  FloatingFeedback({
    required this.x,
    required this.y,
    required this.text,
    required this.color,
    required this.life,
    required this.maxLife,
  });

  double x;
  double y;
  final String text;
  final Color color;
  double life;
  final double maxLife;

  double get progress => (life / maxLife).clamp(0.0, 1.0);
}

/// Outcome returned when a player taps on the playfield.
enum TapOutcome {
  none,
  correctLetter,
  completedBuild,
  wrongLetter,
  hitBug,
  collectedBonus,
}

/// Core game engine for "Hello, World! Compile Rush".
///
/// Keeps all game state, spawning, collision/hit-testing, scoring,
/// and progression independent of Flutter widgets for easy testing.
class HelloWorldEngine {
  HelloWorldEngine({
    this.mode = GameMode.arcade,
    Random? random,
  }) : _random = random ?? Random() {
    reset(mode: mode);
  }

  static const String targetWord = 'HELLOWORLD!';
  static const int maxLives = 3;
  static const double initialTimeSeconds = 45.0;
  static const double maxTimeSeconds = 60.0;

  static const List<LanguageSnippet> snippets = [
    LanguageSnippet(
      language: 'Python',
      prefix: 'print("',
      suffix: '")',
      accentColor: Color(0xFF58A6FF),
    ),
    LanguageSnippet(
      language: 'Dart',
      prefix: "print('",
      suffix: "');",
      accentColor: Color(0xFF39D353),
    ),
    LanguageSnippet(
      language: 'JavaScript',
      prefix: 'console.log("',
      suffix: '");',
      accentColor: Color(0xFFF2CC60),
    ),
    LanguageSnippet(
      language: 'C',
      prefix: 'printf("',
      suffix: '\\n");',
      accentColor: Color(0xFF79C0FF),
    ),
    LanguageSnippet(
      language: 'Rust',
      prefix: 'println!("',
      suffix: '");',
      accentColor: Color(0xFFFF7B72),
    ),
    LanguageSnippet(
      language: 'Java',
      prefix: 'System.out.println("',
      suffix: '");',
      accentColor: Color(0xFFD2A8FF),
    ),
    LanguageSnippet(
      language: 'Go',
      prefix: 'fmt.Println("',
      suffix: '")',
      accentColor: Color(0xFF56D4DD),
    ),
    LanguageSnippet(
      language: 'Kotlin',
      prefix: 'println("',
      suffix: '")',
      accentColor: Color(0xFFA5D6FF),
    ),
  ];

  static const List<String> _decoyPool = [
    'H',
    'E',
    'L',
    'O',
    'W',
    'R',
    'D',
    '!',
    ';',
    '{',
    '}',
    '0',
    '1',
    'A',
    'C',
    'X',
  ];

  static const List<String> _bugLabels = [
    'BUG',
    'ERR',
    '404',
    'NaN',
  ];

  final Random _random;

  GameMode mode;
  int score = 0;
  int combo = 0;
  int maxCombo = 0;
  int lives = maxLives;
  int level = 1;
  int buildsCompleted = 0;
  int progress = 0;
  double timeRemaining = initialTimeSeconds;
  bool isPaused = false;
  bool isGameOver = false;

  /// Remaining duration (seconds) for the "BUILD SUCCEEDED!" banner.
  double buildBannerTimer = 0.0;

  /// Remaining duration (seconds) for damage/error screen flash.
  double errorFlashTimer = 0.0;

  final List<FallingToken> tokens = [];
  final List<SparkParticle> particles = [];
  final List<FloatingFeedback> feedbacks = [];

  int _nextTokenId = 1;
  double _spawnAccumulator = 0.0;
  double _elapsed = 0.0;

  /// Current character expected next in `HELLOWORLD!`.
  String get nextExpectedChar => targetWord[progress];

  /// Current programming language snippet for this build level.
  LanguageSnippet get currentSnippet =>
      snippets[(level - 1) % snippets.length];

  /// Progress string compiled so far, including the space between HELLO and WORLD!.
  String get compiledDisplayText {
    final buffer = StringBuffer();
    for (int i = 0; i < progress; i++) {
      if (i == 5) buffer.write(' ');
      buffer.write(targetWord[i]);
    }
    return buffer.toString();
  }

  /// Resets the engine to start a fresh run.
  void reset({GameMode? mode}) {
    if (mode != null) {
      this.mode = mode;
    }
    score = 0;
    combo = 0;
    maxCombo = 0;
    lives = maxLives;
    level = 1;
    buildsCompleted = 0;
    progress = 0;
    timeRemaining = initialTimeSeconds;
    isPaused = false;
    isGameOver = false;
    buildBannerTimer = 0.0;
    errorFlashTimer = 0.0;
    tokens.clear();
    particles.clear();
    feedbacks.clear();
    _nextTokenId = 1;
    _spawnAccumulator = 0.5;
    _elapsed = 0.0;
  }

  /// Advances simulation by [dt] seconds.
  void update(double dt) {
    if (isPaused || isGameOver) return;

    final clampedDt = dt.clamp(0.0, 0.05);
    _elapsed += clampedDt;

    if (buildBannerTimer > 0) {
      buildBannerTimer = max(0.0, buildBannerTimer - clampedDt);
    }
    if (errorFlashTimer > 0) {
      errorFlashTimer = max(0.0, errorFlashTimer - clampedDt);
    }

    if (mode == GameMode.arcade) {
      timeRemaining = max(0.0, timeRemaining - clampedDt);
      if (timeRemaining <= 0.0) {
        isGameOver = true;
        return;
      }
    }

    // Spawn interval speeds up smoothly as level increases.
    final spawnInterval = max(0.36, 0.85 - (level - 1) * 0.06);
    _spawnAccumulator += clampedDt;
    while (_spawnAccumulator >= spawnInterval) {
      _spawnAccumulator -= spawnInterval;
      if (tokens.length < 16) {
        _spawnToken();
      }
    }

    // Move tokens downward with gentle sine wobble.
    for (final token in tokens) {
      token.y += token.speed * clampedDt;
      if (token.driftAmp > 0) {
        token.x = (token.x +
                sin(_elapsed * 2.4 + token.driftPhase) * token.driftAmp * clampedDt)
            .clamp(0.10, 0.90);
      }
    }
    tokens.removeWhere((t) => t.y > 1.12);

    // Update particles.
    for (final p in particles) {
      p.x += p.vx * clampedDt;
      p.y += p.vy * clampedDt;
      p.vy += 0.35 * clampedDt; // subtle gravity
      p.life -= clampedDt;
    }
    particles.removeWhere((p) => p.life <= 0);

    // Update floating feedback texts.
    for (final f in feedbacks) {
      f.y -= 0.08 * clampedDt;
      f.life -= clampedDt;
    }
    feedbacks.removeWhere((f) => f.life <= 0);
  }

  /// Handles a tap at normalized coordinates ([normX], [normY]) inside a
  /// playfield of size ([playfieldWidth], [playfieldHeight]).
  TapOutcome handleTap({
    required double normX,
    required double normY,
    required double playfieldWidth,
    required double playfieldHeight,
  }) {
    if (isPaused || isGameOver || playfieldWidth <= 0 || playfieldHeight <= 0) {
      return TapOutcome.none;
    }

    final tapPxX = normX * playfieldWidth;
    final tapPxY = normY * playfieldHeight;

    // Check topmost (newest) tokens first.
    for (int i = tokens.length - 1; i >= 0; i--) {
      final token = tokens[i];
      final tokenPxX = token.x * playfieldWidth;
      final tokenPxY = token.y * playfieldHeight;
      final hitRadius = max(34.0, token.radius + 10.0);

      final dx = tapPxX - tokenPxX;
      final dy = tapPxY - tokenPxY;
      if (dx * dx + dy * dy <= hitRadius * hitRadius) {
        tokens.removeAt(i);
        return _resolveTokenTap(token);
      }
    }

    return TapOutcome.none;
  }

  TapOutcome _resolveTokenTap(FallingToken token) {
    switch (token.kind) {
      case TokenKind.bug:
        combo = 0;
        errorFlashTimer = 0.28;
        if (mode == GameMode.arcade) {
          lives = max(0, lives - 1);
          if (lives == 0) {
            isGameOver = true;
          }
        }
        _spawnBurst(token.x, token.y, const Color(0xFFFF5555), count: 14);
        _addFeedback(
          token.x,
          token.y,
          mode == GameMode.arcade ? 'SYNTAX ERR! -1 ❤️' : 'BUG SQUASHED!',
          const Color(0xFFFF6B6B),
        );
        return TapOutcome.hitBug;

      case TokenKind.bonus:
        score += 50;
        if (mode == GameMode.arcade) {
          timeRemaining = min(maxTimeSeconds, timeRemaining + 4.0);
        }
        _spawnBurst(token.x, token.y, const Color(0xFFF2CC60), count: 14);
        _addFeedback(
          token.x,
          token.y,
          mode == GameMode.arcade ? '+50  +4s ☕' : '+50 ☕',
          const Color(0xFFF2CC60),
        );
        return TapOutcome.collectedBonus;

      case TokenKind.letter:
        if (token.label == nextExpectedChar) {
          combo += 1;
          if (combo > maxCombo) maxCombo = combo;
          final multiplier = min(combo, 10);
          final points = 10 * multiplier;
          score += points;
          if (mode == GameMode.arcade) {
            timeRemaining = min(maxTimeSeconds, timeRemaining + 1.2);
          }
          progress += 1;

          _spawnBurst(token.x, token.y, const Color(0xFF39FF14), count: 12);

          if (progress >= targetWord.length) {
            buildsCompleted += 1;
            final compileBonus = 200 * level;
            score += compileBonus;
            level += 1;
            progress = 0;
            buildBannerTimer = 1.8;

            if (mode == GameMode.arcade) {
              timeRemaining = min(maxTimeSeconds, timeRemaining + 15.0);
              lives = min(maxLives, lives + 1);
            }

            _spawnBurst(0.5, 0.25, const Color(0xFF58A6FF), count: 24);
            _addFeedback(
              token.x,
              token.y,
              'BUILD OK! +$compileBonus',
              const Color(0xFF58A6FF),
            );
            return TapOutcome.completedBuild;
          }

          final comboTag = combo >= 3 ? ' x$multiplier' : '';
          _addFeedback(
            token.x,
            token.y,
            '+$points$comboTag',
            const Color(0xFF39FF14),
          );
          return TapOutcome.correctLetter;
        } else {
          combo = 0;
          errorFlashTimer = 0.16;
          if (mode == GameMode.arcade) {
            timeRemaining = max(0.0, timeRemaining - 1.5);
            if (timeRemaining <= 0.0) {
              isGameOver = true;
            }
          }
          _spawnBurst(token.x, token.y, const Color(0xFFFFA657), count: 8);
          _addFeedback(
            token.x,
            token.y,
            mode == GameMode.arcade ? 'WRONG! -1.5s' : 'BUTUH "$nextExpectedChar"',
            const Color(0xFFFFA657),
          );
          return TapOutcome.wrongLetter;
        }
    }
  }

  void _spawnToken() {
    final neededOnScreen = tokens.any(
      (t) => t.kind == TokenKind.letter && t.label == nextExpectedChar,
    );

    final double roll = _random.nextDouble();
    final bugChance = min(0.30, 0.14 + (level - 1) * 0.025);
    const bonusChance = 0.07;

    TokenKind kind;
    String label;

    if (!neededOnScreen || roll < 0.44) {
      kind = TokenKind.letter;
      label = nextExpectedChar;
    } else if (roll < 0.44 + bugChance) {
      kind = TokenKind.bug;
      label = _bugLabels[_random.nextInt(_bugLabels.length)];
    } else if (roll < 0.44 + bugChance + bonusChance) {
      kind = TokenKind.bonus;
      label = '☕';
    } else {
      kind = TokenKind.letter;
      String decoy = _decoyPool[_random.nextInt(_decoyPool.length)];
      if (decoy == nextExpectedChar) {
        decoy = nextExpectedChar == 'X' ? 'Z' : 'X';
      }
      label = decoy;
    }

    final baseSpeed = 0.17 + min(0.20, (level - 1) * 0.024);
    final speedJitter = _random.nextDouble() * 0.08;

    tokens.add(
      FallingToken(
        id: _nextTokenId++,
        kind: kind,
        label: label,
        x: 0.12 + _random.nextDouble() * 0.76,
        y: -0.06,
        speed: baseSpeed + speedJitter,
        radius: kind == TokenKind.bug ? 26.0 : 28.0,
        driftPhase: _random.nextDouble() * pi * 2,
        driftAmp: level >= 3 ? 0.035 : 0.015,
      ),
    );
  }

  void _spawnBurst(double x, double y, Color color, {int count = 10}) {
    for (int i = 0; i < count; i++) {
      final angle = _random.nextDouble() * pi * 2;
      final mag = 0.08 + _random.nextDouble() * 0.24;
      particles.add(
        SparkParticle(
          x: x,
          y: y,
          vx: cos(angle) * mag,
          vy: sin(angle) * mag - 0.08,
          color: color,
          size: 2.5 + _random.nextDouble() * 3.5,
          life: 0.42 + _random.nextDouble() * 0.22,
          maxLife: 0.64,
        ),
      );
    }
  }

  void _addFeedback(double x, double y, String text, Color color) {
    feedbacks.add(
      FloatingFeedback(
        x: x.clamp(0.15, 0.85),
        y: y.clamp(0.10, 0.90),
        text: text,
        color: color,
        life: 0.75,
        maxLife: 0.75,
      ),
    );
  }
}
