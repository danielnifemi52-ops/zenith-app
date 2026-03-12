import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/focus/focus_provider.dart';
import 'package:zenith/shared/widgets/zenith_illustrations.dart';

// ─── Focus Mode Overlay ──────────────────────────────────────────────────────

class FocusModeOverlay extends ConsumerWidget {
  const FocusModeOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(focusTimerProvider);
    final minutes = (state.timeLeft / 60).floor().toString().padLeft(2, '0');
    final seconds = (state.timeLeft % 60).toString().padLeft(2, '0');

    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Scaffold(
        backgroundColor: ZenithColors.background,
        body: Center(
          child: Text(
            '$minutes:$seconds',
            style: const TextStyle(
              fontSize: 100,
              fontFamily: 'DM Mono',
              fontWeight: FontWeight.bold,
              color: ZenithColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Circular Progress Painter ───────────────────────────────────────────────

class TimerPainter extends CustomPainter {
  final double progress;
  final Color color;

  TimerPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 12.0;

    // Background track
    final trackPaint = Paint()
      ..color = ZenithColors.dim
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start at top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(TimerPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// ─── Main Focus Screen ───────────────────────────────────────────────────────

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  late final AudioPlayer _audioPlayer;
  late final TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _goalController = TextEditingController();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _goalController.dispose();
    super.dispose();
  }

  void _playChime() async {
    // Note: Assuming a chime.mp3 exists in assets/audio/
    // In a real scenario, we'd add this to pubspec and create the file.
    try {
      await _audioPlayer.play(AssetSource('audio/chime.mp3'));
    } catch (_) {
      // Ignore if asset missing
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(focusTimerProvider);
    final notifier = ref.read(focusTimerProvider.notifier);

    // Listen for finished session
    ref.listen(focusTimerProvider, (prev, next) {
      if (prev != null && prev.timeLeft > 0 && next.timeLeft == 0) {
        _playChime();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session complete! 🎉'),
            backgroundColor: ZenithColors.accent,
          ),
        );
      }
    });

    final minutes = (state.timeLeft / 60).floor().toString().padLeft(2, '0');
    final seconds = (state.timeLeft % 60).toString().padLeft(2, '0');

    // Calculate progress as 1.0 down to 0.0
    double totalSeconds = 25 * 60;
    if (state.mode == FocusMode.shortBreak) totalSeconds = 5 * 60;
    if (state.mode == FocusMode.longBreak) totalSeconds = 15 * 60;
    final progress = 1.0 - (state.timeLeft / totalSeconds);
    final ringColor = state.mode == FocusMode.focus
        ? ZenithColors.accent
        : ZenithColors.cyan;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ZenithColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ZenithColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.flash_on, size: 14, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      '${state.sessionCount}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const ZenithIllustration(type: IllustrationType.focus),
            const SizedBox(height: 40),
            // Mode Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildModePill('Focus', FocusMode.focus, state.mode, notifier),
                const SizedBox(width: 8),
                _buildModePill('Short Break', FocusMode.shortBreak, state.mode, notifier),
                const SizedBox(width: 8),
                _buildModePill('Long Break', FocusMode.longBreak, state.mode, notifier),
              ],
            ),
            const SizedBox(height: 60),
            // Timer Ring
            Center(
              child: SizedBox(
                width: 240,
                height: 240,
                child: CustomPaint(
                  painter: TimerPainter(progress: progress, color: ringColor),
                  child: Center(
                    child: Text(
                      '$minutes:$seconds',
                      style: const TextStyle(
                        fontSize: 48,
                        fontFamily: 'DM Mono',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
            // Goal Input
            if (!state.isRunning)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: TextField(
                  controller: _goalController,
                  textAlign: TextAlign.center,
                  onChanged: notifier.updateGoal,
                  decoration: const InputDecoration(
                    hintText: 'What are you focusing on?',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              )
            else
              Text(
                state.currentGoal.isEmpty ? 'Focus Session' : state.currentGoal,
                style: const TextStyle(color: ZenithColors.textMuted),
              ),
            const SizedBox(height: 60),
            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: notifier.stop,
                  icon: const Icon(Icons.refresh),
                  color: ZenithColors.textMuted,
                  iconSize: 28,
                ),
                const SizedBox(width: 32),
                GestureDetector(
                  onTap: state.isRunning ? notifier.pause : notifier.start,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: ZenithColors.accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: ZenithColors.accent.withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      state.isRunning ? Icons.pause : Icons.play_arrow,
                      size: 36,
                      color: ZenithColors.background,
                    ),
                  ),
                ),
                const SizedBox(width: 32),
                IconButton(
                  onPressed: () {
                    if (state.isRunning) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          fullscreenDialog: true,
                          builder: (_) => const FocusModeOverlay(),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.fullscreen),
                  color: state.isRunning ? ZenithColors.textMuted : ZenithColors.dim,
                  iconSize: 28,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModePill(
      String label, FocusMode mode, FocusMode currentMode, FocusTimerNotifier notifier) {
    final isSelected = mode == currentMode;
    return GestureDetector(
      onTap: () => notifier.setMode(mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? ZenithColors.accent : ZenithColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? ZenithColors.accent : ZenithColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? ZenithColors.background : ZenithColors.textMuted,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
