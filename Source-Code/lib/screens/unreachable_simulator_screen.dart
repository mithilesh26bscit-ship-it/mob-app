import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_paths_screen.dart';
import 'communication_tree_screen.dart';

class UnreachableSimulatorScreen extends StatefulWidget {
  const UnreachableSimulatorScreen({super.key});

  @override
  State<UnreachableSimulatorScreen> createState() =>
      _UnreachableSimulatorScreenState();
}

class _UnreachableSimulatorScreenState
    extends State<UnreachableSimulatorScreen> {
  static const _treeKey = 'comm_tree_nodes_v1_family';
  static const _backupPathsKey = 'backup_comm_paths_v1';

  List<TreeContactNode> _contacts = [];
  List<BackupPath> _backupPaths = [];
  final Set<String> _unreachableIds = {};
  List<String> _simulationResults = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final rawTree = prefs.getString(_treeKey);
    List<TreeContactNode> nodes = [];
    if (rawTree != null && rawTree.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTree) as List<dynamic>;
        nodes = decoded
            .map((e) => TreeContactNode.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        nodes = [];
      }
    }

    if (nodes.isEmpty) {
      nodes = const [
        TreeContactNode(
          id: 'sim-1',
          name: 'Primary Family Contact',
          phone: '+91 98765 43210',
          relation: 'Family',
          tier: 1,
        ),
        TreeContactNode(
          id: 'sim-2',
          name: 'Secondary Backup Contact',
          phone: '+91 91234 56789',
          relation: 'Neighbor',
          tier: 2,
        ),
        TreeContactNode(
          id: 'sim-3',
          name: 'Community Coordinator',
          phone: '+91 90000 11111',
          relation: 'Community',
          tier: 3,
        ),
      ];
    }

    final rawPaths = prefs.getString(_backupPathsKey);
    List<BackupPath> paths = [];
    if (rawPaths != null && rawPaths.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPaths) as List<dynamic>;
        paths = decoded
            .map((e) => BackupPath.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        paths = [];
      }
    }

    if (!mounted) return;
    setState(() {
      _contacts = nodes;
      _backupPaths = paths.where((p) => p.enabled).toList();
      _isLoading = false;
    });
  }

  void _runSimulation() {
    final results = <String>[];
    final unreachable =
        _contacts.where((c) => _unreachableIds.contains(c.id)).toList();

    if (unreachable.isEmpty) {
      results.add('All contacts are currently available. Mark one or more as unreachable to test fallback routes.');
    } else {
      results.add('${unreachable.length} contact(s) simulated as unreachable.');
      for (final contact in unreachable) {
        final matchingPath = _backupPaths.where(
          (p) => p.primaryTarget
              .toLowerCase()
              .contains(contact.name.toLowerCase()),
        );
        if (matchingPath.isNotEmpty) {
          final path = matchingPath.first;
          results.add(
            '${contact.name} → Fallback route active: "${path.backupTarget}" via ${path.channel}.',
          );
        } else if (_backupPaths.isNotEmpty) {
          final fallback = _backupPaths.first;
          results.add(
            '${contact.name} → Using general backup route: "${fallback.backupTarget}" via ${fallback.channel}.',
          );
        } else {
          results.add(
            '${contact.name} → No enabled backup route found. Add a backup path to restore coverage.',
          );
        }
      }
    }

    final remaining = _contacts.length - unreachable.length;
    results.add('Reachable contacts remaining in tree: $remaining / ${_contacts.length}.');

    setState(() => _simulationResults = results);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unreachable Simulator'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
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
                            Icons.signal_wifi_off_outlined,
                            color: colorScheme.onTertiaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Toggle contacts as unreachable to simulate outages and test your alternative communication paths.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onTertiaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'SELECT UNAVAILABLE CONTACTS',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._contacts.map((contact) {
                    final isUnreachable = _unreachableIds.contains(contact.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        color: isUnreachable
                            ? colorScheme.errorContainer
                            : colorScheme.surfaceContainerLow,
                        child: SwitchListTile(
                          value: isUnreachable,
                          onChanged: (value) {
                            setState(() {
                              if (value) {
                                _unreachableIds.add(contact.id);
                              } else {
                                _unreachableIds.remove(contact.id);
                              }
                            });
                          },
                          title: Text(
                            contact.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            isUnreachable
                                ? 'Simulated: Unreachable (Tier ${contact.tier})'
                                : 'Available (Tier ${contact.tier} • ${contact.relation})',
                          ),
                          secondary: Icon(
                            isUnreachable
                                ? Icons.phone_disabled_outlined
                                : Icons.phone_enabled_outlined,
                            color: isUnreachable
                                ? colorScheme.error
                                : colorScheme.primary,
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _runSimulation,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Test Alternative Paths'),
                  ),
                  if (_simulationResults.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'SIMULATION RESULTS',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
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
                          children: _simulationResults
                              .map(
                                (line) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.alt_route,
                                        size: 18,
                                        color: colorScheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(line)),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
