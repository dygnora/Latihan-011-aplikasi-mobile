import 'package:flutter/material.dart';
import 'package:hello_world/game/hello_world_engine.dart';

/// Displays the active language code snippet and the letter-by-letter
/// `HELLO WORLD!` compilation slots.
class CodePreviewCard extends StatelessWidget {
  const CodePreviewCard({
    super.key,
    required this.snippet,
    required this.progress,
    required this.level,
  });

  final LanguageSnippet snippet;
  final int progress;
  final int level;

  @override
  Widget build(BuildContext context) {
    const target = HelloWorldEngine.targetWord;
    final compiled = _compiledPortion();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121824).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: snippet.accentColor.withValues(alpha: 0.45),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: snippet.accentColor.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: snippet.accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: snippet.accentColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  '${snippet.language} • Build v$level.0',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: snippet.accentColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                      children: [
                        TextSpan(text: snippet.prefix),
                        TextSpan(
                          text: compiled,
                          style: const TextStyle(
                            color: Color(0xFF39FF14),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const TextSpan(
                          text: '_',
                          style: TextStyle(
                            color: Color(0xFF58A6FF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(text: snippet.suffix),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < target.length; i++) ...[
                  if (i == 5) const SizedBox(width: 10),
                  _LetterSlot(
                    char: target[i],
                    isFilled: i < progress,
                    isCurrent: i == progress,
                  ),
                  if (i != target.length - 1 && i != 4)
                    const SizedBox(width: 4),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _compiledPortion() {
    final buf = StringBuffer();
    for (int i = 0; i < progress; i++) {
      if (i == 5) buf.write(' ');
      buf.write(HelloWorldEngine.targetWord[i]);
    }
    return buf.toString();
  }
}

class _LetterSlot extends StatelessWidget {
  const _LetterSlot({
    required this.char,
    required this.isFilled,
    required this.isCurrent,
  });

  final String char;
  final bool isFilled;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final Color borderColor;
    final Color bgColor;
    final Color textColor;

    if (isFilled) {
      borderColor = const Color(0xFF39FF14);
      bgColor = const Color(0xFF39FF14).withValues(alpha: 0.18);
      textColor = const Color(0xFF39FF14);
    } else if (isCurrent) {
      borderColor = const Color(0xFF58A6FF);
      bgColor = const Color(0xFF58A6FF).withValues(alpha: 0.22);
      textColor = Colors.white;
    } else {
      borderColor = const Color(0xFF283548);
      bgColor = const Color(0xFF0E1420);
      textColor = const Color(0xFF475569);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 28,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor,
          width: isCurrent ? 2.0 : 1.1,
        ),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: const Color(0xFF58A6FF).withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: Text(
        char,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}
