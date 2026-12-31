import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ChecklistSection {
  const _ChecklistSection({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<({String id, String label})> items;
}

class ReadinessChecklistScreen extends StatefulWidget {
  const ReadinessChecklistScreen({super.key});

  @override
  State<ReadinessChecklistScreen> createState() =>
      _ReadinessChecklistScreenState();
}

class _ReadinessChecklistScreenState extends State<ReadinessChecklistScreen> {
  static const _storageKey = 'readiness_checklist_v1';

  static const _sections = <_ChecklistSection>[
    _ChecklistSection(
      title: 'Contact Details',
      icon: Icons.contacts_outlined,
      items: [
        (id: 'contact_personal', label: 'Personal mobile number & email are up to date'),
        (id: 'contact_emergency', label: 'Primary emergency contact saved with phone number'),
        (id: 'contact_medical', label: 'Blood group & medical notes reviewed (optional)'),
      ],
    ),
    _ChecklistSection(
      title: 'Communication Methods',
      icon: Icons.forum_outlined,
      items: [
        (id: 'method_channels', label: 'Preferred communication channels selected'),
        (id: 'method_availability', label: 'General availability schedule updated'),
        (id: 'method_templates', label: 'Emergency message templates reviewed'),
      ],
    ),
    _ChecklistSection(
      title: 'Backup Arrangements',
      icon: Icons.add_road_outlined,
      items: [
        (id: 'backup_tiers', label: 'Tier 2 & Tier 3 contacts added to communication tree'),
        (id: 'backup_paths', label: 'At least one backup communication path enabled'),
        (id: 'backup_escalation', label: 'No-response escalation timeout configured'),
      ],
    ),
    _ChecklistSection(
      title: 'Meeting Points',
      icon: Icons.location_on_outlined,
      items: [
        (id: 'meeting_primary', label: 'Primary neighborhood meeting point agreed upon'),
        (id: 'meeting_secondary', label: 'Secondary evacuation location shared with family'),
        (id: 'meeting_out_of_area', label: 'Out-of-area check-in contact designated'),
      ],
    ),
  ];

  Map<String, bool> _checked = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    final Map<String, bool> loaded = {};
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          loaded[key] = value == true;
        });
      } catch (_) {
        // Ignore invalid persisted map
      }
    }
    if (!mounted) return;
    setState(() {
      _checked = loaded;
      _isLoading = false;
    });
  }

  Future<void> _toggleItem(String id, bool value) async {
    setState(() {
      _checked = {..._checked, id: value};
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_checked));
  }

  Future<void> _resetChecklist() async {
    setState(() => _checked = {});
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final totalItems =
        _sections.fold<int>(0, (sum, section) => sum + section.items.length);
    final completedItems = _sections
        .expand((s) => s.items)
        .where((item) => _checked[item.id] == true)
        .length;
    final progress = totalItems == 0 ? 0.0 : completedItems / totalItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Readiness Checklist'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Reset checklist',
            icon: const Icon(Icons.refresh),
            onPressed: _resetChecklist,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Checklist Progress',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '$completedItems / $totalItems',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._sections.map(
                    (section) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        color: colorScheme.surfaceContainerLow,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                              child: Row(
                                children: [
                                  Icon(
                                    section.icon,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    section.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...section.items.map(
                              (item) => CheckboxListTile(
                                value: _checked[item.id] ?? false,
                                onChanged: (v) =>
                                    _toggleItem(item.id, v ?? false),
                                title: Text(item.label),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
