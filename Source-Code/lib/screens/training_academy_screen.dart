import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TrainingModule {
  const _TrainingModule({
    required this.id,
    required this.title,
    required this.duration,
    required this.icon,
    required this.summary,
    required this.keyPoints,
  });

  final String id;
  final String title;
  final String duration;
  final IconData icon;
  final String summary;
  final List<String> keyPoints;
}

class TrainingAcademyScreen extends StatefulWidget {
  const TrainingAcademyScreen({super.key});

  @override
  State<TrainingAcademyScreen> createState() => _TrainingAcademyScreenState();
}

class _TrainingAcademyScreenState extends State<TrainingAcademyScreen> {
  static const _storageKey = 'training_completed_modules_v1';

  static const _modules = <_TrainingModule>[
    _TrainingModule(
      id: 'tree_basics',
      title: '1. Building Your Communication Tree',
      duration: '3 min',
      icon: Icons.account_tree_outlined,
      summary:
          'Organize trusted contacts into clear tiers so everyone knows who to alert first during a crisis.',
      keyPoints: [
        'Place immediate family or closest responders in Tier 1.',
        'Add neighbors and backup relatives to Tier 2.',
        'Include community or organization coordinators in Tier 3.',
        'Keep separate trees for Family, Workplace, School, and Community.',
      ],
    ),
    _TrainingModule(
      id: 'redundancy',
      title: '2. Eliminating Single Points of Failure',
      duration: '2 min',
      icon: Icons.troubleshoot_outlined,
      summary:
          'Ensure no single unreachable person can interrupt your entire emergency communication chain.',
      keyPoints: [
        'Aim for at least 2 contacts in every tier.',
        'Run Bottleneck Detection after every contact update.',
        'Configure alternative backup communication paths with SMS fallback.',
      ],
    ),
    _TrainingModule(
      id: 'smart_relay',
      title: '3. Smart Relay & Confirmation',
      duration: '3 min',
      icon: Icons.sync_alt_outlined,
      summary:
          'A message is only complete when the recipient confirms both receipt and understanding.',
      keyPoints: [
        'Set clear no-response escalation timeouts (e.g., 30 seconds).',
        'Require "Received" and "Understood" confirmations.',
        'Use concise, structured templates with location and instructions.',
      ],
    ),
    _TrainingModule(
      id: 'drills',
      title: '4. Running Effective Practice Drills',
      duration: '3 min',
      icon: Icons.science_outlined,
      summary:
          'Regular simulation exercises turn your plan into confident action under pressure.',
      keyPoints: [
        'Schedule a short drill with your family every quarter.',
        'Use randomized scenarios to practice unexpected challenges.',
        'Review Drill Performance Reports to fix missed steps.',
      ],
    ),
    _TrainingModule(
      id: 'maintenance',
      title: '5. Maintaining Your Network',
      duration: '2 min',
      icon: Icons.verified_user_outlined,
      summary:
          'Keep contact details, availability, and meeting points current throughout the year.',
      keyPoints: [
        'Update phone numbers, medical notes, and blood groups on your Emergency ID Card.',
        'Review preferred communication channels and availability schedules.',
        'Complete the Emergency Readiness Checklist before major travel or storm seasons.',
      ],
    ),
  ];

  Set<String> _completedIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    final Set<String> loaded = {};
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded.addAll(decoded.map((e) => e.toString()));
      } catch (_) {
        // Ignore invalid persisted list
      }
    }
    if (!mounted) return;
    setState(() {
      _completedIds = loaded;
      _isLoading = false;
    });
  }

  Future<void> _toggleModule(String id, bool completed) async {
    setState(() {
      final next = {..._completedIds};
      if (completed) {
        next.add(id);
      } else {
        next.remove(id);
      }
      _completedIds = next;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_completedIds.toList()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progress = _completedIds.length / _modules.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Training Academy'),
        centerTitle: true,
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
                              Icon(
                                Icons.school_outlined,
                                color: colorScheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Course Progress',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${_completedIds.length} / ${_modules.length}',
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
                  ..._modules.map((module) {
                    final done = _completedIds.contains(module.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        color: colorScheme.surfaceContainerLow,
                        clipBehavior: Clip.antiAlias,
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: done
                                ? Colors.green.shade100
                                : colorScheme.primaryContainer,
                            child: Icon(
                              done ? Icons.check : module.icon,
                              color: done
                                  ? Colors.green.shade800
                                  : colorScheme.onPrimaryContainer,
                            ),
                          ),
                          title: Text(
                            module.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${module.duration} read • ${done ? 'Completed' : 'In progress'}',
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: [
                            Text(
                              module.summary,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 10),
                            ...module.keyPoints.map(
                              (point) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('• '),
                                    Expanded(child: Text(point)),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 20),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: done,
                              onChanged: (v) =>
                                  _toggleModule(module.id, v ?? false),
                              title: const Text('Mark module as completed'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
