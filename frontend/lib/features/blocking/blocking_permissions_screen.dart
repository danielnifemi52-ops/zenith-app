import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/blocking/blocking_provider.dart';
import 'package:zenith/features/blocking/blocking_service.dart';
import 'dart:io';

class BlockingPermissionsScreen extends ConsumerWidget {
  const BlockingPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blockingAsync = ref.watch(blockingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Setup Blocking')),
      body: blockingAsync.when(
        data: (state) {
          final isReady = Platform.isWindows || (state.hasUsageStats && state.hasAccessibility);
          if (isReady) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.go('/tabs/blocking');
            });
          }
          return _buildContent(context, state);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, BlockingState state) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.security, size: 64, color: ZenithColors.accent),
        const SizedBox(height: 24),
        const Text(
          'Zenith needs permissions to help you stay focused.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const Text(
          'To block distracting apps and features, Zenith must be able to monitor which apps are in use and detect restricted UI elements.',
          textAlign: TextAlign.center,
          style: TextStyle(color: ZenithColors.textMuted),
        ),
        const SizedBox(height: 40),
        if (Platform.isAndroid) ...[
          _PermissionCard(
            title: 'Usage Stats Access',
            description: 'Allows Zenith to detect when a blocked app is opened.',
            isGranted: state.hasUsageStats,
            onAction: () => BlockingService.instance.requestUsageStatsPermission(),
          ),
          const SizedBox(height: 16),
          _PermissionCard(
            title: 'Accessibility Service',
            description: 'Essential for blocking specific features like Reels/Shorts.',
            isGranted: state.hasAccessibility,
            onAction: () => BlockingService.instance.requestAccessibilityPermission(),
          ),
        ] else if (Platform.isWindows)
          const _PermissionCard(
            title: 'Background Monitoring',
            description: 'Win32 process monitoring is active.',
            isGranted: true,
            onAction: null,
          ),
      ],
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final String title;
  final String description;
  final bool isGranted;
  final VoidCallback? onAction;

  const _PermissionCard({
    required this.title,
    required this.description,
    required this.isGranted,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ZenithColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isGranted ? Colors.green.withOpacity(0.3) : ZenithColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 12, color: ZenithColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          if (isGranted)
            const Icon(Icons.check_circle, color: Colors.green)
          else
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: ZenithColors.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Grant'),
            ),
        ],
      ),
    );
  }
}
