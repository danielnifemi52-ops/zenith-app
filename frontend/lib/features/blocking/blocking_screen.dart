import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/blocking/blocking_provider.dart';
import 'package:zenith/features/blocking/blocking_service.dart';
import 'package:zenith/features/blocking/add_block_rule_sheet.dart';
import 'package:zenith/shared/widgets/shimmer_widgets.dart';
import 'package:zenith/shared/widgets/zenith_illustrations.dart';

class BlockingScreen extends ConsumerWidget {
  const BlockingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blockingAsync = ref.watch(blockingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blocking'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(blockingProvider.notifier).refreshPermissions(),
          ),
        ],
      ),
      body: blockingAsync.when(
        data: (state) => Column(
          children: [
            _buildPermissionBanner(context, ref, state),
            _buildSummaryStats(state),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildSectionHeader('Blocked Apps', state.rules.where((r) => r['target_type'] == 'app').length),
                  ...state.rules.where((r) => r['target_type'] == 'app').map((r) => _RuleCard(rule: r)),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Blocked Features', state.rules.where((r) => r['target_type'] == 'feature').length),
                  ...state.rules.where((r) => r['target_type'] == 'feature').map((r) => _RuleCard(rule: r)),
                  if (state.rules.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: Center(
                        child: Column(
                          children: [
                            ZenithIllustration(type: IllustrationType.blocking, size: 100),
                            SizedBox(height: 16),
                            Text('No blocking rules set yet.', style: TextStyle(color: ZenithColors.textMuted)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        loading: () => ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            ShimmerCard(height: 100, borderRadius: 20), // Stats summary
            SizedBox(height: 24),
            ShimmerList(itemCount: 4, itemHeight: 80, padding: EdgeInsets.zero),
          ],
        ),
        error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.redAccent))),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRuleSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummaryStats(BlockingState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [ZenithColors.accent, ZenithColors.accent.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: ZenithColors.accent.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(value: '${state.blocksToday}', label: 'Blocks Today'),
          Container(width: 1, height: 40, color: Colors.white24),
          _StatItem(value: '${state.rules.where((r) => r['is_active'] == true).length}', label: 'Active Rules'),
        ],
      ),
    );
  }

  Widget _buildPermissionBanner(BuildContext context, WidgetRef ref, BlockingState state) {
    if (state.hasUsageStats && state.hasAccessibility) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orangeAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orangeAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
              SizedBox(width: 8),
              Text('Permissions Required', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orangeAccent)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('To block apps and features, Zenith needs Usage and Accessibility access.', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 16),
          Row(
            children: [
              if (!state.hasUsageStats)
                Expanded(
                  child: TextButton(
                    onPressed: () => BlockingService.instance.requestUsageStatsPermission(),
                    child: const Text('Usage Stats', style: TextStyle(fontSize: 12)),
                  ),
                ),
              if (!state.hasAccessibility)
                Expanded(
                  child: TextButton(
                    onPressed: () => BlockingService.instance.requestAccessibilityPermission(),
                    child: const Text('Accessibility', style: TextStyle(fontSize: 12)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: ZenithColors.dim, borderRadius: BorderRadius.circular(10)),
            child: Text(count.toString(), style: const TextStyle(fontSize: 12, color: ZenithColors.accent)),
          ),
        ],
      ),
    );
  }

  void _showAddRuleSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddBlockRuleSheet(),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }
}

class _RuleCard extends ConsumerWidget {
  final Map<String, dynamic> rule;
  const _RuleCard({required this.rule});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isApp = rule['target_type'] == 'app';
    final isActive = rule['is_active'] ?? true;

    return GestureDetector(
      onTap: () => context.push('/blocking/detail', extra: rule),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ZenithColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ZenithColors.border),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: ZenithColors.dim,
              child: Icon(
                isApp ? Icons.phone_android : Icons.featured_play_list,
                color: ZenithColors.accent,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rule['label'] ?? 'Unknown App', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    isApp ? rule['target_identifier'] : 'Feature: ${rule['target_identifier_feature']}',
                    style: const TextStyle(fontSize: 12, color: ZenithColors.textMuted),
                  ),
                ],
              ),
            ),
            Switch(
              value: isActive,
              onChanged: (val) {
                ref.read(blockingProvider.notifier).updateRule(rule['id'].toString(), {'is_active': val});
              },
              activeThumbColor: ZenithColors.accent,
            ),
          ],
        ),
      ),
    );
  }
}
