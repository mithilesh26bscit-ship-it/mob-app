import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DrillSessionSummary {
  const _DrillSessionSummary({
    required this.scenario,
    required this.durationSeconds,
    required this.acknowledgedSteps,
    required this.totalSteps,
    required this.missedSteps,
  });

  final String scenario;
  final int durationSeconds;
  final int acknowledgedSteps;
  final int totalSteps;
  final List<String> missedSteps;

  double get acknowledgmentRate =>
      totalSteps == 0 ? 0 : (acknowledgedSteps / totalSteps) * 100;
}

class DrillReportScreen extends StatefulWidget {
  const DrillReportScreen({super.key});

  @override
  State<DrillReportScreen> createState() => _DrillReportScreenState();
}

class _DrillReportScreenState extends State<DrillReportScreen> {
  static const _completedCountKey = 'drills_completed_count';

  bool _isLoading = true;
  int _completedCount = 0;

  static const _sampleSessions = <_DrillSessionSummary>[
    _DrillSessionSummary(
      scenario: 'Flood Evacuation Drill',
      durationSeconds: 42,
      acknowledgedSteps: 5,
      totalSteps: 5,
      missedSteps: [],
    ),
    _DrillSessionSummary(
      scenario: 'Medical Emergency Drill',
      durationSeconds: 58,
      acknowledgedSteps: 4,
      totalSteps: 5,
      missedSteps: ['Verify backup path if primary contact is unavailable'],
    ),
    _DrillSessionSummary(
      scenario: 'Missing Member Drill',
      durationSeconds: 74,
      acknowledgedSteps: 3,
      totalSteps: 5,
      missedSteps: [
        'Confirm recipient received and understood the message',
        'Report final status to your coordinator',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _completedCount = prefs.getInt(_completedCountKey) ?? 0;
      _isLoading = false;
    });
  }

  String _formatSeconds(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    if (mins == 0) return '${secs}s';
    return '${mins}m ${secs}s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final avgSeconds = (_sampleSessions
                .map((s) => s.durationSeconds)
                .reduce((a, b) => a + b) /
            _sampleSessions.length)
        .round();
    final avgAckRate = (_sampleSessions
                .map((s) => s.acknowledgmentRate)
                .reduce((a, b) => a + b) /
            _sampleSessions.length)
        .round();
    final allMissed = _sampleSessions.expand((s) => s.missedSteps).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Drill Performance Report'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.speed_outlined,
                          label: 'Avg Speed',
                          value: _formatSeconds(avgSeconds),
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.check_circle_outline,
                          label: 'Ack Rate',
                          value: '$avgAckRate%',
                          color: Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.assignment_turned_in_outlined,
                          label: 'Drills',
                          value: '${_completedCount > 0 ? _completedCount : _sampleSessions.length}',
                          color: Colors.orange.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'MISSED COMMUNICATION STEPS',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.error,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    color: colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: allMissed
                            .map(
                              (step) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.warning_amber_rounded,
                                      size: 18,
                                      color: colorScheme.error,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(step)),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'RECENT DRILL SESSIONS',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._sampleSessions.map(
                    (session) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        color: colorScheme.surfaceContainerLow,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: session.missedSteps.isEmpty
                                ? Colors.green.shade100
                                : colorScheme.errorContainer,
                            child: Icon(
                              session.missedSteps.isEmpty
                                  ? Icons.verified_outlined
                                  : Icons.report_outlined,
                              color: session.missedSteps.isEmpty
                                  ? Colors.green.shade800
                                  : colorScheme.onErrorContainer,
                            ),
                          ),
                          title: Text(
                            session.scenario,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Speed: ${_formatSeconds(session.durationSeconds)} • Ack: ${session.acknowledgmentRate.round()}% (${session.acknowledgedSteps}/${session.totalSteps})',
                          ),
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: theme.textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
