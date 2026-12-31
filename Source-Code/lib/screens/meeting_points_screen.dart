import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MeetingPoint {
  const MeetingPoint({
    required this.id,
    required this.name,
    required this.address,
    required this.group,
    required this.notes,
  });

  final String id;
  final String name;
  final String address;
  final String group;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'group': group,
        'notes': notes,
      };

  factory MeetingPoint.fromJson(Map<String, dynamic> json) {
    return MeetingPoint(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      group: json['group'] as String? ?? 'Family',
      notes: json['notes'] as String? ?? '',
    );
  }
}

class MeetingPointsScreen extends StatefulWidget {
  const MeetingPointsScreen({super.key});

  @override
  State<MeetingPointsScreen> createState() => _MeetingPointsScreenState();
}

class _MeetingPointsScreenState extends State<MeetingPointsScreen> {
  static const _storageKey = 'emergency_meeting_points_v1';
  static const _groups = <String>['Family', 'Workplace', 'School', 'Community'];

  List<MeetingPoint> _points = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<MeetingPoint> loaded = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => MeetingPoint.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (loaded.isEmpty) {
      loaded = const [
        MeetingPoint(
          id: 'mp-1',
          name: 'Primary Neighborhood Park',
          address: 'Oak Lane North Entrance',
          group: 'Family',
          notes: 'Meet near the main notice board if home is inaccessible.',
        ),
        MeetingPoint(
          id: 'mp-2',
          name: 'Civic Hall Safe Shelter',
          address: 'Zone C, Main Boulevard',
          group: 'Community',
          notes: 'Equipped with backup power and first-aid desk.',
        ),
      ];
    }

    if (!mounted) return;
    setState(() {
      _points = loaded;
      _isLoading = false;
    });
  }

  Future<void> _savePoints() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_points.map((p) => p.toJson()).toList()),
    );
  }

  void _showAddPointDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final notesController = TextEditingController();
    String selectedGroup = _groups.first;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Safe Meeting Point'),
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
                      labelText: 'Location Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v?.trim().isEmpty ?? true) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'Address / Landmark',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v?.trim().isEmpty ?? true) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedGroup,
                    decoration: const InputDecoration(
                      labelText: 'Authorized Group',
                      border: OutlineInputBorder(),
                    ),
                    items: _groups
                        .map(
                          (g) => DropdownMenuItem<String>(
                            value: g,
                            child: Text(g),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedGroup = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Safety Notes',
                      border: OutlineInputBorder(),
                    ),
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
                final point = MeetingPoint(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  address: addressController.text.trim(),
                  group: selectedGroup,
                  notes: notesController.text.trim(),
                );
                setState(() => _points = [..._points, point]);
                _savePoints();
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      addressController.dispose();
      notesController.dispose();
    });
  }

  Future<void> _sharePoint(MeetingPoint point) async {
    final summary =
        'MEETING POINT (${point.group}): ${point.name}\nAddress: ${point.address}${point.notes.isNotEmpty ? '\nNotes: ${point.notes}' : ''}';
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${point.name}" copied — ready to share with ${point.group} members',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _deletePoint(MeetingPoint point) {
    setState(() {
      _points = _points.where((p) => p.id != point.id).toList();
    });
    _savePoints();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Meeting Points'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddPointDialog,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add Point'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: _points.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final point = _points[index];
                  return Card(
                    color: colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: colorScheme.primaryContainer,
                                child: Icon(
                                  Icons.location_on_outlined,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      point.name,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${point.group} • ${point.address}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete meeting point',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _deletePoint(point),
                              ),
                            ],
                          ),
                          if (point.notes.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(point.notes),
                          ],
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: () => _sharePoint(point),
                              icon: const Icon(Icons.share_outlined, size: 18),
                              label: const Text('Share with Group'),
                            ),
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
