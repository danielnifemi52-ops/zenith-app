import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zenith/core/theme.dart';
import 'dart:async';

class BlockOverlayScreen extends StatefulWidget {
  final String packageName;
  final String label;

  const BlockOverlayScreen({
    super.key,
    required this.packageName,
    required this.label,
  });

  @override
  State<BlockOverlayScreen> createState() => _BlockOverlayScreenState();
}

class _BlockOverlayScreenState extends State<BlockOverlayScreen> {
  int _countdown = 0;
  Timer? _timer;

  void _startCountdown() {
    setState(() => _countdown = 5);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown == 0) {
        timer.cancel();
        // In a real app, we'd notify the native service to allow 5 mins of access
        // For now, let's just pop or minimize
        Navigator.pop(context);
      } else {
        setState(() => _countdown--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZenithColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block, size: 80, color: Colors.redAccent),
              const SizedBox(height: 32),
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'This is blocked. Stay focused.',
                style: TextStyle(color: ZenithColors.textPrimary.withOpacity(0.7)),
              ),
              const SizedBox(height: 64),
              ElevatedButton(
                onPressed: _countdown > 0 ? null : _startCountdown,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ZenithColors.dim,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(_countdown > 0 ? 'Wait $_countdown seconds...' : 'I need access'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                   // This should minimize the current blocked app or take user home
                },
                child: const Text('Back to Zenith', style: TextStyle(color: ZenithColors.accent)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
