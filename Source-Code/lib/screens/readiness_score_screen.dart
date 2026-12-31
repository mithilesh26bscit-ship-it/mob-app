import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReadinessScoreScreen extends StatefulWidget {
  const ReadinessScoreScreen({super.key});

  @override
  State<ReadinessScoreScreen> createState() => _ReadinessScoreScreenState();
}

class _ReadinessScoreScreenState extends State<ReadinessScoreScreen> {
  static const _preferredChannelsKey = 'profile_preferred_channels';
  static const _availabilityKey = 'profile_availability';
  static const _emergencyNameKey = 'profile_emergency_name';
  static const _backupPathsKey = 'backup_comm_paths_v1';
  static const _completedDrillsKey = 'drills_completed_count';

  bool _isLoading = true;
  int _availabilityScore = 0; // out of 30
  int _backupScore = 0; // out of 40
  int _drillScore = 0; // out of 30
  int _drillsCompleted = 0;
  int _backupRoutesCount = 0;
  int _channelsCount = 0;

  @override
  void initState() {
    super.initState();
    _calculateScore();
  }

  Future<void> _calculateScore() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();

    final channels = prefs.getStringList(_preferredChannelsKey) ?? const [];
    final availability = prefs.getString(_availabilityKey) ?? '';
    int availPts = 0;
    if (channels.isNotEmpty) availPts += 15;
    if (availability.isNotEmpty) availPts += 15;

    final emergencyName = prefs.getString(_emergencyNameKey)?.trim() ?? '';
    final rawPaths = prefs.getString(_backupPathsKey);
    int routesCount = 0;
    if (rawPaths != null && rawPaths.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPaths) as List<dynamic>;
        routesCount = decoded.length;
      } catch (_) {
        routesCount = 0;
      }
    }
    int backupPts = 0;
    if (emergencyName.isNotEmpty) backupPts += 20;
    if (routesCount > 0) backupPts += 20;

    final drills = prefs.getInt(_completedDrillsKey) ?? 0;
    final drillPts = (drills * 10).clamp(0, 30);

    if (!mounted) return;
    setState(() {
      _channelsCount = channels.length;
      _availabilityScore = availPts;
      _backupRoutesCount = routesCount;
      _backupScore = backupPts;
      _drillsCompleted = drills;
      _drillScore = drillPts;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalScore = _availabilityScore + _backupScore + _drillScore;

    final statusLabel = totalScore >= 80
        ? 'Well Prepared'
        : totalScore >= 50
            ? 'Getting Ready'
            : 'Needs Attention';
    final statusColor = totalScore >= 80
        ? Colors.green.shade700
        : totalScore >= 50
            ? Colors.orange.shade800
            : colorScheme.error;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Readiness Score'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Recalculate score',
            icon: const Icon(Icons.refresh),
            onPressed: _calculateScore,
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
                    color: statusColor.withValues(alpha: 0.12),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            '$totalScore%',
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            statusLabel,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Based on contact availability, backup assignments, and completed practice drills.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _PillarCard(
                    icon: Icons.schedule_outlined,
                    title: 'Contact Availability',
                    score: _availabilityScore,
                    maxScore: 30,
                    detail:
                        '$_channelsCount preferred channel(s) configured.',
                  ),
                  const SizedBox(height: 12),
                  _PillarCard(
                    icon: Icons.add_road_outlined,
                    title: 'Backup Assignment',
                    score: _backupScore,
                    maxScore: 40,
                    detail:
                        '$_backupRoutesCount backup route(s) configured.',
                  ),
                  const SizedBox(height: 12),
                  _PillarCard(
                    icon: Icons.science_outlined,
                    title: 'Completed Practice Drills',
                    score: _drillScore,
                    maxScore: 30,
                    detail:
                        '$_drillsCompleted drill(s) completed (3 for full score).',
                  ),
                ],
              ),
            ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({
    required this.icon,
    required this.title,
    required this.score,
    required this.maxScore,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final int score;
  final int maxScore;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progress = maxScore == 0 ? 0.0 : score / maxScore;

    return Card(
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '$score / $maxScore pts',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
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
            const SizedBox(height: 8),
            Text(
              detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
