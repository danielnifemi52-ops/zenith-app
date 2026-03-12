import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/blocking/blocking_service.dart';
import 'package:zenith/features/blocking/blocking_provider.dart';
import 'package:zenith/services/api_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddBlockRuleSheet extends ConsumerStatefulWidget {
  const AddBlockRuleSheet({super.key});

  @override
  ConsumerState<AddBlockRuleSheet> createState() => _AddBlockRuleSheetState();
}

class _AddBlockRuleSheetState extends ConsumerState<AddBlockRuleSheet> {
  bool _blockEntireApp = true;
  Map<String, dynamic>? _selectedApp;
  final _labelController = TextEditingController();
  final _keywordController = TextEditingController();
  List<Map<String, dynamic>> _installedApps = [];
  bool _isLoadingApps = true;

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  Future<void> _loadApps() async {
    final apps = await BlockingService.instance.getInstalledApps();
    if (mounted) {
      setState(() {
        _installedApps = apps;
        _isLoadingApps = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: ZenithColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('New Blocking Rule', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilterChip(
                  label: const Text('Entire App'),
                  selected: _blockEntireApp,
                  onSelected: (val) => setState(() => _blockEntireApp = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilterChip(
                  label: const Text('Specific Feature'),
                  selected: !_blockEntireApp,
                  onSelected: (val) => setState(() => _blockEntireApp = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_selectedApp == null)
            Expanded(
              child: _isLoadingApps 
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _installedApps.length,
                    itemBuilder: (context, index) {
                      final app = _installedApps[index];
                      return ListTile(
                        title: Text(app['label'] ?? ''),
                        subtitle: Text(app['packageName'] ?? ''),
                        onTap: () => setState(() => _selectedApp = app),
                      );
                    },
                  )
            )
          else
            Column(
              children: [
                ListTile(
                  title: Text(_selectedApp!['label'] ?? ''),
                  subtitle: const Text('Selected App'),
                  trailing: TextButton(onPressed: () => setState(() => _selectedApp = null), child: const Text('Change')),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _labelController,
                  decoration: const InputDecoration(hintText: 'Rule Label (e.g. No Reels)'),
                ),
                if (!_blockEntireApp) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _keywordController,
                    decoration: const InputDecoration(hintText: 'Feature keyword to detect (e.g. Reels)'),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Reels', 'Shorts', 'For You', 'Explore', 'Stories', 'Feed', 'Trending'].map((kw) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          label: Text(kw, style: const TextStyle(fontSize: 12)),
                          onPressed: () => setState(() => _keywordController.text = kw),
                        ),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildAccessibilityInfo(),
                ],
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _saveRule,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ZenithColors.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save Rule'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAccessibilityInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ZenithColors.dim,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ZenithColors.border),
      ),
      child: ExpansionTile(
        title: const Text('How this works', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        tilePadding: EdgeInsets.zero,
        leading: const Icon(Icons.info_outline, color: ZenithColors.accent, size: 20),
        children: const [
          Text(
            'Zenith uses the Accessibility Service to watch for the keyword you enter appearing in the current window title or UI elements. When detected, the block screen is shown.',
            style: TextStyle(fontSize: 12, color: ZenithColors.textMuted),
          ),
        ],
      ),
    );
  }

  Future<void> _saveRule() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null || _selectedApp == null) return;

    await ApiService.instance.createBlockRule({
      'user_id': userId,
      'target_type': _blockEntireApp ? 'app' : 'feature',
      'target_identifier': _selectedApp!['packageName'],
      'target_identifier_feature': _blockEntireApp ? null : _keywordController.text,
      'label': _labelController.text,
      'is_active': true,
      'platform': 'android',
    });
    
    ref.invalidate(blockingProvider);
    if (mounted) Navigator.pop(context);
  }
}
