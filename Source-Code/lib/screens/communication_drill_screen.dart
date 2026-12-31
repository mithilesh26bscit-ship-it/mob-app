import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'drill_report_screen.dart';

class CommunicationDrillScreen extends StatefulWidget {
  const CommunicationDrillScreen({super.key});

  @override
  State<CommunicationDrillScreen> createState() =>
      _CommunicationDrillScreenState();
}

class _CommunicationDrillScreenState extends State<CommunicationDrillScreen> {
  static const _completedCountKey = 'drills_completed_count';

  static const _scenarios = <String>[
    'Medical Emergency Drill',
    'Flood Evacuation Drill',
    'Missing Member Drill',
    'Power Outage Check-In Drill',
    'Earthquake Safety Drill',
    'Fire Evacuation Drill',
  ];

  static const _challenges = <String>[
    'Tier 1 contact is unreachable — activate backup path immediately.',
    'Cellular signal is weak — switch to SMS fallback channel.',
    'Coordinator is offline — escalate directly to Tier 2.',
    'High background noise — require written confirmation.',
    'Multiple contacts delayed — start Smart Contact Relay timer.',
  ];

  static const _drillSteps = <String>[
    'Acknowledge the simulated emergency alert',
    'Notify your assigned Primary (Tier 1) contact',
    'Confirm recipient received and understood the message',
    'Verify backup path if primary contact is unavailable',
    'Report final status to your coordinator',
  ];

  String _selectedScenario = _scenarios.first;
  String? _activeChallenge;
  final _random = Random();
  late List<bool> _completedSteps;
  int _elapsedSeconds = 0;
  int _totalDrillsCompleted = 0;
  bool _isRunning = false;
  bool _drillFinished = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _completedSteps = List.filled(_drillSteps.length, false);
    _loadStats();
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _totalDrillsCompleted = prefs.getInt(_completedCountKey) ?? 0;
    });
  }

  void _pickRandomScenario() {
    setState(() {
      _selectedScenario = _scenarios[_random.nextInt(_scenarios.length)];
      _activeChallenge = _challenges[_random.nextInt(_challenges.length)];
    });
  }

  void _startDrill() {
    _timer?.cancel();
    setState(() {
      _completedSteps = List.filled(_drillSteps.length, false);
      _elapsedSeconds = 0;
      _isRunning = true;
      _drillFinished = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _elapsedSeconds++);
    });
  }

  Future<void> _completeDrill() async {
    _timer?.cancel();
    final updatedCount = _totalDrillsCompleted + 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_completedCountKey, updatedCount);

    if (!mounted) return;
    setState(() {
      _isRunning = false;
      _drillFinished = true;
      _totalDrillsCompleted = updatedCount;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$_selectedScenario completed in ${_formatTime(_elapsedSeconds)}',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final doneCount = _completedSteps.where((v) => v).length;
    final allDone = doneCount == _drillSteps.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Communication Drill'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Performance Report',
            icon: const Icon(Icons.assessment_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DrillReportScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.science_outlined,
                      color: colorScheme.onTertiaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'SIMULATION MODE — No real emergency alerts will be sent. Drills completed: $_totalDrillsCompleted',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onTertiaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Choose Drill Scenario',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _isRunning ? null : _pickRandomScenario,
                  icon: const Icon(Icons.shuffle, size: 18),
                  label: const Text('Randomize'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _scenarios.map((scenario) {
                return ChoiceChip(
                  label: Text(scenario),
                  selected: _selectedScenario == scenario,
                  onSelected: _isRunning
                      ? null
                      : (_) => setState(() => _selectedScenario = scenario),
                );
              }).toList(),
            ),
            if (_activeChallenge != null) ...[
              const SizedBox(height: 12),
              Card(
                color: colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.bolt_outlined,
                        color: colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Unexpected Challenge: $_activeChallenge',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              color: colorScheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.timer_outlined, color: colorScheme.primary),
                    const SizedBox(width: 10),
                    Text(
                      'Elapsed Time: ${_formatTime(_elapsedSeconds)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$doneCount/${_drillSteps.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: colorScheme.surfaceContainerLow,
              child: Column(
                children: List.generate(_drillSteps.length, (index) {
                  return CheckboxListTile(
                    value: _completedSteps[index],
                    onChanged: _isRunning
                        ? (v) => setState(
                              () => _completedSteps[index] = v ?? false,
                            )
                        : null,
                    title: Text(_drillSteps[index]),
                    subtitle: Text('Step ${index + 1}'),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            if (!_isRunning)
              FilledButton.icon(
                onPressed: _startDrill,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: const Icon(Icons.play_arrow),
                label: Text(_drillFinished ? 'Run Another Drill' : 'Start Drill'),
              )
            else
              FilledButton.icon(
                onPressed: allDone ? _completeDrill : null,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Complete Drill'),
              ),
          ],
        ),
      ),
    );
  }
}
