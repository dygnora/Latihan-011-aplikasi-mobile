import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hello_world/game/hello_world_engine.dart';
import 'package:hello_world/screens/game_screen.dart';
import 'package:hello_world/screens/home_screen.dart';

void main() {
  runApp(const HelloWorldGameApp());
}

/// Root widget for "Hello, World! Compile Rush".
class HelloWorldGameApp extends StatefulWidget {
  const HelloWorldGameApp({super.key});

  @override
  State<HelloWorldGameApp> createState() => _HelloWorldGameAppState();
}

class _HelloWorldGameAppState extends State<HelloWorldGameApp> {
  GameMode? _activeMode;
  int _highScore = 0;
  int _bestBuilds = 0;

  void _startGame(GameMode mode) {
    setState(() {
      _activeMode = mode;
    });
  }

  void _exitToMenu() {
    setState(() {
      _activeMode = null;
    });
  }

  void _recordResult(int score, int buildsCompleted) {
    setState(() {
      _highScore = max(_highScore, score);
      _bestBuilds = max(_bestBuilds, buildsCompleted);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hello, World! Compile Rush',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF39FF14),
          brightness: Brightness.dark,
        ),
      ),
      home: _activeMode == null
          ? HomeScreen(
              highScore: _highScore,
              bestBuilds: _bestBuilds,
              onStartGame: _startGame,
            )
          : GameScreen(
              mode: _activeMode!,
              highScore: _highScore,
              onExitToMenu: _exitToMenu,
              onRecordResult: _recordResult,
            ),
    );
  }
}
