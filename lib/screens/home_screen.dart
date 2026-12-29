import 'package:flutter/material.dart';
import 'package:hello_world/game/hello_world_engine.dart';
import 'package:hello_world/widgets/terminal_background.dart';

/// Main menu screen for Hello, World! Compile Rush.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.highScore,
    required this.bestBuilds,
    required this.onStartGame,
  });

  final int highScore;
  final int bestBuilds;
  final ValueChanged<GameMode> onStartGame;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  GameMode _selectedMode = GameMode.arcade;
  late final AnimationController _cursorController;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _cursorController.dispose();
    super.dispose();
  }

  void _showHowToPlay() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF141B29),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF283548)),
        ),
        title: const Row(
          children: [
            Icon(Icons.terminal_rounded, color: Color(0xFF39FF14)),
            SizedBox(width: 10),
            Text(
              'Cara Main',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RuleRow(
              badge: 'H',
              badgeColor: Color(0xFF39FF14),
              text:
                  'Ketuk huruf yang sesuai urutan "HELLO WORLD!" yang sedang aktif.',
            ),
            SizedBox(height: 12),
            _RuleRow(
              badge: 'BUG',
              badgeColor: Color(0xFFFF5555),
              text:
                  'Jangan ketuk token merah (BUG/ERR/404)! Mengetuknya mengurangi 1 nyawa.',
            ),
            SizedBox(height: 12),
            _RuleRow(
              badge: '☕',
              badgeColor: Color(0xFFF2CC60),
              text:
                  'Tangkap kopi untuk +50 poin dan tambahan +4 detik waktu kompilasi.',
            ),
            SizedBox(height: 12),
            _RuleRow(
              badge: 'v2',
              badgeColor: Color(0xFF58A6FF),
              text:
                  'Selesaikan satu string untuk naik level, menambah waktu, & membuka bahasa baru!',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Siap!',
              style: TextStyle(
                color: Color(0xFF39FF14),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TerminalBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Terminal window header badge
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121824).withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF283548)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF39FF14).withValues(alpha: 0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              _WindowDot(color: Color(0xFFFF5F56)),
                              SizedBox(width: 6),
                              _WindowDot(color: Color(0xFFFFBD2E)),
                              SizedBox(width: 6),
                              _WindowDot(color: Color(0xFF27C93F)),
                              Spacer(),
                              Text(
                                'hello_world.exe',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            '> print("',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 15,
                              color: Color(0xFF58A6FF),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  'HELLO, WORLD!',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.4,
                                    color: Color(0xFF39FF14),
                                  ),
                                ),
                              ),
                              FadeTransition(
                                opacity: _cursorController,
                                child: Container(
                                  width: 12,
                                  height: 28,
                                  margin: const EdgeInsets.only(left: 4),
                                  color: const Color(0xFF39FF14),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '") // Compile Rush Arcade',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 14,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Stats row
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.emoji_events_rounded,
                            iconColor: const Color(0xFFF2CC60),
                            label: 'Skor Tertinggi',
                            value: '${widget.highScore}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.layers_rounded,
                            iconColor: const Color(0xFF58A6FF),
                            label: 'Build Terbaik',
                            value: '${widget.bestBuilds}x',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Mode selection
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121824),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF283548)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ModeChip(
                              title: 'Arcade',
                              subtitle: '45s • 3 Nyawa',
                              selected: _selectedMode == GameMode.arcade,
                              onTap: () => setState(
                                () => _selectedMode = GameMode.arcade,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _ModeChip(
                              title: 'Mode Santai',
                              subtitle: 'Tanpa Timer',
                              selected: _selectedMode == GameMode.zen,
                              onTap: () => setState(
                                () => _selectedMode = GameMode.zen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Start button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () => widget.onStartGame(_selectedMode),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF39FF14),
                          foregroundColor: const Color(0xFF07110B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 28),
                        label: const Text(
                          'MULAI KOMPILASI',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // How to play button
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: _showHowToPlay,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFCBD5E1),
                          side: const BorderSide(color: Color(0xFF283548)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.help_outline_rounded, size: 20),
                        label: const Text(
                          'Cara Main',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121824),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF283548)),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF58A6FF).withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? const Color(0xFF58A6FF)
                : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: selected ? Colors.white : const Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: selected
                    ? const Color(0xFF79C0FF)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.badge,
    required this.badgeColor,
    required this.text,
  });

  final String badge;
  final Color badgeColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: badgeColor),
          ),
          child: Text(
            badge,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              height: 1.35,
              color: Color(0xFFCBD5E1),
            ),
          ),
        ),
      ],
    );
  }
}
