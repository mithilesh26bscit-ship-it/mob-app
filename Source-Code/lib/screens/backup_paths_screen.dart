import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackupPath {
  const BackupPath({
    required this.id,
    required this.name,
    required this.primaryTarget,
    required this.backupTarget,
    required this.channel,
    this.enabled = true,
  });

  final String id;
  final String name;
  final String primaryTarget;
  final String backupTarget;
  final String channel;
  final bool enabled;

  BackupPath copyWith({bool? enabled}) {
    return BackupPath(
      id: id,
      name: name,
      primaryTarget: primaryTarget,
      backupTarget: backupTarget,
      channel: channel,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'primaryTarget': primaryTarget,
        'backupTarget': backupTarget,
        'channel': channel,
        'enabled': enabled,
      };

  factory BackupPath.fromJson(Map<String, dynamic> json) {
    return BackupPath(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name'] as String? ?? '',
      primaryTarget: json['primaryTarget'] as String? ?? '',
      backupTarget: json['backupTarget'] as String? ?? '',
      channel: json['channel'] as String? ?? 'SMS',
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}

class BackupPathsScreen extends StatefulWidget {
  const BackupPathsScreen({super.key});

  @override
  State<BackupPathsScreen> createState() => _BackupPathsScreenState();
}

class _BackupPathsScreenState extends State<BackupPathsScreen> {
  static const _storageKey = 'backup_comm_paths_v1';
  static const _channels = <String>['SMS', 'Phone Call', 'WhatsApp', 'Email'];

  List<BackupPath> _paths = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPaths();
  }

  Future<void> _loadPaths() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<BackupPath> loaded = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => BackupPath.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (loaded.isEmpty) {
      loaded = const [
        BackupPath(
          id: 'default-path-1',
          name: 'Primary Family Fallback',
          primaryTarget: 'Primary Family Contact',
          backupTarget: 'Trusted Neighbor (+91 91234 56789)',
          channel: 'SMS',
        ),
      ];
    }

    if (!mounted) return;
    setState(() {
      _paths = loaded;
      _isLoading = false;
    });
  }

  Future<void> _savePaths() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_paths.map((p) => p.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  void _showAddPathDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final primaryController = TextEditingController();
    final backupController = TextEditingController();
    String selectedChannel = _channels.first;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New Backup Route'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Route Name',
                      hintText: 'e.g., School Pickup Fallback',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v?.trim().isEmpty ?? true) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: primaryController,
                    decoration: const InputDecoration(
                      labelText: 'If Unreachable (Primary)',
                      hintText: 'e.g., Parent / Tier 1',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v?.trim().isEmpty ?? true) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: backupController,
                    decoration: const InputDecoration(
                      labelText: 'Route To (Backup Contact)',
                      hintText: 'e.g., Aunt / Community Admin',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v?.trim().isEmpty ?? true) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedChannel,
                    decoration: const InputDecoration(
                      labelText: 'Fallback Channel',
                      border: OutlineInputBorder(),
                    ),
                    items: _channels
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setDialogState(() => selectedChannel = v);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final path = BackupPath(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  primaryTarget: primaryController.text.trim(),
                  backupTarget: backupController.text.trim(),
                  channel: selectedChannel,
                );
                setState(() => _paths = [path, ..._paths]);
                _savePaths();
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      primaryController.dispose();
      backupController.dispose();
    });
  }

  void _togglePath(BackupPath path, bool enabled) {
    setState(() {
      _paths = _paths
          .map((p) => p.id == path.id ? p.copyWith(enabled: enabled) : p)
          .toList();
    });
    _savePaths();
  }

  void _deletePath(BackupPath path) {
    setState(() {
      _paths = _paths.where((p) => p.id != path.id).toList();
    });
    _savePaths();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup Communication Paths'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddPathDialog,
        icon: const Icon(Icons.add_road_outlined),
        label: const Text('Add Route'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: _paths.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No backup communication paths configured yet.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      itemCount: _paths.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final path = _paths[index];
                        return Card(
                          color: colorScheme.surfaceContainerLow,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.alt_route,
                                      color: path.enabled
                                          ? colorScheme.primary
                                          : colorScheme.outline,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        path.name,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Switch(
                                      value: path.enabled,
                                      onChanged: (v) => _togglePath(path, v),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete route',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _deletePath(path),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${path.primaryTarget}  →  ${path.backupTarget}',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text('Via ${path.channel}'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
