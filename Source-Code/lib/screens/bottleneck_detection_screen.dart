import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'communication_tree_screen.dart';

enum BottleneckSeverity {
  critical('Critical — Single Point of Failure', Color(0xFFC62828)),
  warning('Warning — Empty Tier', Color(0xFFEF6C00)),
  healthy('Healthy — Redundant', Color(0xFF2E7D32));

  const BottleneckSeverity(this.label, this.color);

  final String label;
  final Color color;
}

class BottleneckFinding {
  const BottleneckFinding({
    required this.category,
    required this.tier,
    required this.severity,
    required this.title,
    required this.detail,
  });

  final TreeCategory category;
  final int tier;
  final BottleneckSeverity severity;
  final String title;
  final String detail;
}

class BottleneckDetectionScreen extends StatefulWidget {
  const BottleneckDetectionScreen({super.key});

  @override
  State<BottleneckDetectionScreen> createState() =>
      _BottleneckDetectionScreenState();
}

class _BottleneckDetectionScreenState extends State<BottleneckDetectionScreen> {
  bool _isLoading = true;
  List<BottleneckFinding> _findings = [];
  int _resilienceScore = 100;

  @override
  void initState() {
    super.initState();
    _analyzeTrees();
  }

  Future<void> _analyzeTrees() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final List<BottleneckFinding> results = [];
    int totalTiers = 0;
    int healthyTiers = 0;

    for (final category in TreeCategory.values) {
      final raw = prefs.getString(category.storageKey);
      List<TreeContactNode> nodes = [];

      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw) as List<dynamic>;
          nodes = decoded
              .map((e) => TreeContactNode.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (_) {
          nodes = [];
        }
      }

      for (final tier in [1, 2, 3]) {
        totalTiers++;
        final tierNodes = nodes.where((n) => n.tier == tier).toList();
        if (tierNodes.isEmpty) {
          results.add(
            BottleneckFinding(
              category: category,
              tier: tier,
              severity: BottleneckSeverity.warning,
              title: '${category.label} • Tier $tier has no contacts',
              detail:
                  'Alerts cannot propagate through Tier $tier. Add at least two contacts to restore continuity.',
            ),
          );
        } else if (tierNodes.length == 1) {
          final sole = tierNodes.first;
          results.add(
            BottleneckFinding(
              category: category,
              tier: tier,
              severity: BottleneckSeverity.critical,
              title: '${sole.name} (${category.label} • Tier $tier)',
              detail:
                  'Sole contact in Tier $tier. If ${sole.name} is unavailable, the communication chain may be interrupted.',
            ),
          );
        } else {
          healthyTiers++;
        }
      }
    }

    final score =
        totalTiers == 0 ? 100 : ((healthyTiers / totalTiers) * 100).round();

    if (!mounted) return;
    setState(() {
      _findings = results;
      _resilienceScore = score;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final criticalCount = _findings
        .where((f) => f.severity == BottleneckSeverity.critical)
        .length;
    final warningCount = _findings
        .where((f) => f.severity == BottleneckSeverity.warning)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bottleneck Detection'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Re-scan network',
            icon: const Icon(Icons.refresh),
            onPressed: _analyzeTrees,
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
                    color: _resilienceScore >= 70
                        ? colorScheme.primaryContainer
                        : colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,
                            child: Text(
                              '$_resilienceScore%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _resilienceScore >= 70
                                    ? colorScheme.primary
                                    : colorScheme.error,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Network Resilience Score',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$criticalCount single point(s) of failure • $warningCount empty tier(s)',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_findings.isEmpty)
                    Card(
                      color: colorScheme.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              size: 48,
                              color: Colors.green.shade700,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No bottlenecks detected',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Every tier across your communication trees has backup coverage.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._findings.map(
                      (finding) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          color: colorScheme.surfaceContainerLow,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  finding.severity.color.withValues(alpha: 0.14),
                              child: Icon(
                                finding.severity == BottleneckSeverity.critical
                                    ? Icons.warning_amber_rounded
                                    : Icons.info_outline,
                                color: finding.severity.color,
                              ),
                            ),
                            title: Text(
                              finding.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  finding.severity.label,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: finding.severity.color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(finding.detail),
                              ],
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
