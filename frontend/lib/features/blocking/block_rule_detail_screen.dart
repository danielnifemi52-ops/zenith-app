import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/features/blocking/blocking_provider.dart';
import 'package:zenith/features/blocking/blocking_service.dart';

class BlockRuleDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> rule;
  const BlockRuleDetailScreen({super.key, required this.rule});

  @override
  ConsumerState<BlockRuleDetailScreen> createState() => _BlockRuleDetailScreenState();
}

class _BlockRuleDetailScreenState extends ConsumerState<BlockRuleDetailScreen> {
  late bool _isActive;
  late Map<String, dynamic> _schedule;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isActive = widget.rule['is_active'] ?? true;
    _schedule = Map<String, dynamic>.from(widget.rule['schedule_config'] ?? {
      'type': 'always',
      'startTime': '00:00',
      'endTime': '23:59',
      'days': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    });
  }

  @override
  Widget build(BuildContext context) {
    final isApp = widget.rule['target_type'] == 'app';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rule Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildHeader(isApp),
          const SizedBox(height: 32),
          _buildActiveToggle(),
          const SizedBox(height: 32),
          _buildScheduleSection(),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: _isSaving ? null : _saveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: ZenithColors.accent,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: _isSaving 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isApp) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: ZenithColors.dim,
          child: Icon(isApp ? Icons.apps : Icons.featured_play_list, size: 40, color: ZenithColors.accent),
        ),
        const SizedBox(height: 16),
        Text(widget.rule['label'] ?? 'Unnamed Rule', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(widget.rule['target_identifier'] ?? '', style: const TextStyle(color: ZenithColors.textMuted)),
        if (!isApp)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: ZenithColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text('Feature: ${widget.rule['target_identifier_feature']}', style: const TextStyle(color: ZenithColors.accent, fontSize: 12)),
          ),
      ],
    );
  }

  Widget _buildActiveToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: ZenithColors.card, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Enable Blocking', style: TextStyle(fontWeight: FontWeight.bold)),
          Switch(
            value: _isActive,
            onChanged: (val) => setState(() => _isActive = val),
            activeThumbColor: ZenithColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleSection() {
    final isAlways = _schedule['type'] == 'always';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('SCHEDULE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: ZenithColors.textMuted, letterSpacing: 1.2)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: ZenithColors.dim, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _schedule['type'] = 'always'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isAlways ? ZenithColors.card : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Always', textAlign: TextAlign.center),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _schedule['type'] = 'scheduled'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: !isAlways ? ZenithColors.card : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Scheduled', textAlign: TextAlign.center),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isAlways) ...[
          const SizedBox(height: 24),
          _buildTimePicker('Start Time', 'startTime'),
          const SizedBox(height: 16),
          _buildTimePicker('End Time', 'endTime'),
          const SizedBox(height: 24),
          _buildDaySelector(),
        ],
      ],
    );
  }

  Widget _buildTimePicker(String label, String key) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        TextButton(
          onPressed: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: int.parse(_schedule[key].split(':')[0]),
                minute: int.parse(_schedule[key].split(':')[1]),
              ),
            );
            if (time != null) {
              setState(() => _schedule[key] = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}');
            }
          },
          child: Text(_schedule[key], style: const TextStyle(fontSize: 18, color: ZenithColors.accent, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildDaySelector() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final selectedDays = List<String>.from(_schedule['days'] ?? []);

    return Wrap(
      spacing: 8,
      children: days.map((day) {
        final isSelected = selectedDays.contains(day);
        return ChoiceChip(
          label: Text(day, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : ZenithColors.textMuted)),
          selected: isSelected,
          onSelected: (val) {
            setState(() {
              if (val) {
                selectedDays.add(day);
              } else {
                selectedDays.remove(day);
              }
              _schedule['days'] = selectedDays;
            });
          },
          selectedColor: ZenithColors.accent,
          backgroundColor: ZenithColors.dim,
        );
      }).toList(),
    );
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    try {
      await ref.read(blockingProvider.notifier).updateRule(widget.rule['id'].toString(), {
        'is_active': _isActive,
        'schedule_config': _schedule,
      });
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Rule?'),
        content: const Text('This will permanently remove the blocking rule.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(blockingProvider.notifier).deleteRule(widget.rule['id'].toString());
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close detail screen
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
