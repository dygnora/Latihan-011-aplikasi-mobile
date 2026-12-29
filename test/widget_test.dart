import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/game/hello_world_engine.dart';
import 'package:hello_world/main.dart';

void main() {
  group('HelloWorldEngine unit tests', () {
    test('initializes with HELLOWORLD! target and Python snippet', () {
      final engine = HelloWorldEngine(random: Random(42));

      expect(engine.nextExpectedChar, 'H');
      expect(engine.progress, 0);
      expect(engine.lives, HelloWorldEngine.maxLives);
      expect(engine.level, 1);
      expect(engine.currentSnippet.language, 'Python');
      expect(engine.isGameOver, isFalse);
    });

    test('completing HELLOWORLD! increments build, level, and rotates language', () {
      final engine = HelloWorldEngine(random: Random(1));
      const target = HelloWorldEngine.targetWord;

      for (int i = 0; i < target.length; i++) {
        engine.tokens.clear();
        engine.tokens.add(
          FallingToken(
            id: i + 1,
            kind: TokenKind.letter,
            label: target[i],
            x: 0.5,
            y: 0.5,
            speed: 0.2,
            radius: 28,
            driftPhase: 0,
            driftAmp: 0,
          ),
        );

        final outcome = engine.handleTap(
          normX: 0.5,
          normY: 0.5,
          playfieldWidth: 400,
          playfieldHeight: 600,
        );

        if (i < target.length - 1) {
          expect(outcome, TapOutcome.correctLetter);
        } else {
          expect(outcome, TapOutcome.completedBuild);
        }
      }

      expect(engine.buildsCompleted, 1);
      expect(engine.level, 2);
      expect(engine.progress, 0);
      expect(engine.currentSnippet.language, 'Dart');
      expect(engine.score, greaterThan(200));
    });

    test('hitting bugs reduces lives and triggers game over in arcade mode', () {
      final engine = HelloWorldEngine(mode: GameMode.arcade, random: Random(2));

      for (int hit = 0; hit < HelloWorldEngine.maxLives; hit++) {
        engine.tokens.add(
          FallingToken(
            id: hit + 10,
            kind: TokenKind.bug,
            label: 'BUG',
            x: 0.5,
            y: 0.5,
            speed: 0.2,
            radius: 26,
            driftPhase: 0,
            driftAmp: 0,
          ),
        );

        final outcome = engine.handleTap(
          normX: 0.5,
          normY: 0.5,
          playfieldWidth: 400,
          playfieldHeight: 600,
        );

        expect(outcome, TapOutcome.hitBug);
      }

      expect(engine.lives, 0);
      expect(engine.isGameOver, isTrue);
    });

    test('zen mode never ends on timer or bug taps', () {
      final engine = HelloWorldEngine(mode: GameMode.zen, random: Random(3));
      engine.tokens.add(
        FallingToken(
          id: 99,
          kind: TokenKind.bug,
          label: 'ERR',
          x: 0.5,
          y: 0.5,
          speed: 0.2,
          radius: 26,
          driftPhase: 0,
          driftAmp: 0,
        ),
      );

      final outcome = engine.handleTap(
        normX: 0.5,
        normY: 0.5,
        playfieldWidth: 400,
        playfieldHeight: 600,
      );
      expect(outcome, TapOutcome.hitBug);
      expect(engine.isGameOver, isFalse);

      for (int i = 0; i < 2000; i++) {
        engine.update(0.05);
      }
      expect(engine.isGameOver, isFalse);
    });

    test('collecting bonus adds score and time', () {
      final engine = HelloWorldEngine(mode: GameMode.arcade, random: Random(4));
      engine.timeRemaining = 20.0;
      engine.tokens.add(
        FallingToken(
          id: 50,
          kind: TokenKind.bonus,
          label: '☕',
          x: 0.4,
          y: 0.4,
          speed: 0.2,
          radius: 28,
          driftPhase: 0,
          driftAmp: 0,
        ),
      );

      final outcome = engine.handleTap(
        normX: 0.4,
        normY: 0.4,
        playfieldWidth: 400,
        playfieldHeight: 600,
      );

      expect(outcome, TapOutcome.collectedBonus);
      expect(engine.score, 50);
      expect(engine.timeRemaining, 24.0);
    });

    test('wrong letter resets combo and subtracts 1.5s in arcade mode', () {
      final engine = HelloWorldEngine(mode: GameMode.arcade, random: Random(5));
      engine.combo = 4;
      final before = engine.timeRemaining;

      engine.tokens.add(
        FallingToken(
          id: 77,
          kind: TokenKind.letter,
          label: 'Z',
          x: 0.3,
          y: 0.3,
          speed: 0.2,
          radius: 28,
          driftPhase: 0,
          driftAmp: 0,
        ),
      );

      final outcome = engine.handleTap(
        normX: 0.3,
        normY: 0.3,
        playfieldWidth: 400,
        playfieldHeight: 600,
      );

      expect(outcome, TapOutcome.wrongLetter);
      expect(engine.combo, 0);
      expect(engine.timeRemaining, closeTo(before - 1.5, 0.001));
    });
  });

  group('HelloWorldGameApp widget tests', () {
    testWidgets('renders home screen, opens rules, starts & pauses game', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const HelloWorldGameApp());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('HELLO, WORLD!'), findsOneWidget);
      expect(find.text('MULAI KOMPILASI'), findsOneWidget);
      expect(find.text('Arcade'), findsOneWidget);
      expect(find.text('Mode Santai'), findsOneWidget);

      // Open "Cara Main" dialog
      await tester.tap(find.text('Cara Main'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Siap!'), findsOneWidget);

      await tester.tap(find.text('Siap!'));
      await tester.pump(const Duration(milliseconds: 200));

      // Start Arcade game
      await tester.tap(find.text('MULAI KOMPILASI'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('SCORE'), findsOneWidget);
      expect(find.text('Python • Build v1.0'), findsOneWidget);

      // Pause game
      await tester.tap(find.byIcon(Icons.pause_rounded));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('KOMPILASI DIJEDA'), findsOneWidget);

      // Exit back to menu
      await tester.tap(find.text('KEMBALI KE MENU'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('MULAI KOMPILASI'), findsOneWidget);
    });
  });
}
