import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BroadcastRecord {
  const BroadcastRecord({
    required this.message,
    required this.groups,
    required this.sentAt,
    required this.senderRole,
  });

  final String message;
  final List<String> groups;
  final String sentAt;
  final String senderRole;

  Map<String, dynamic> toJson() => {
        'message': message,
        'groups': groups,
        'sentAt': sentAt,
        'senderRole': senderRole,
      };

  factory BroadcastRecord.fromJson(Map<String, dynamic> json) {
    final rawGroups = json['groups'] as List<dynamic>? ?? const [];
    return BroadcastRecord(
      message: json['message'] as String? ?? '',
      groups: rawGroups.map((e) => e.toString()).toList(),
      sentAt: json['sentAt'] as String? ?? '',
      senderRole: json['senderRole'] as String? ?? 'Coordinator',
    );
  }
}

class EmergencyBroadcastScreen extends StatefulWidget {
  const EmergencyBroadcastScreen({super.key});

  @override
  State<EmergencyBroadcastScreen> createState() =>
      _EmergencyBroadcastScreenState();
}

class _EmergencyBroadcastScreenState extends State<EmergencyBroadcastScreen> {
  static const _savedRoleKey = 'auth_saved_role';
  static const _historyKey = 'broadcast_history_v1';

  static const _groupOptions = <String>[
    'Family',
    'Workplace',
    'School',
    'Community',
  ];

  static const _authorizedRoles = <String>{
    'Family Coordinator',
    'Community',
    'Organization Administration',
  };

  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  final _locationController = TextEditingController();
  final _incidentController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _safetyUpdateController = TextEditingController();

  String _role = 'Individual';
  Set<String> _selectedGroups = {'Family'};
  List<BroadcastRecord> _history = [];
  bool _isLoading = true;
  bool _isSending = false;

  bool get _isAuthorized => _authorizedRoles.contains(_role);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString(_savedRoleKey) ?? 'Family Coordinator';
    final rawHistory = prefs.getString(_historyKey);
    List<BroadcastRecord> records = [];

    if (rawHistory != null && rawHistory.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawHistory) as List<dynamic>;
        records = decoded
            .map((e) => BroadcastRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        records = [];
      }
    }

    if (!mounted) return;
    setState(() {
      _role = role;
      _history = records;
      _isLoading = false;
    });
  }

  Future<void> _sendBroadcast() async {
    if (!_isAuthorized) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGroups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one communication group'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSending = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final now = TimeOfDay.now();
    final timestamp =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final record = BroadcastRecord(
      message: _messageController.text.trim(),
      groups: _selectedGroups.toList(),
      sentAt: timestamp,
      senderRole: _role,
    );

    final updated = [record, ..._history];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyKey,
      jsonEncode(updated.map((r) => r.toJson()).toList()),
    );

    if (!mounted) return;
    setState(() {
      _history = updated;
      _isSending = false;
      _messageController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Broadcast sent to ${record.groups.join(', ')}',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _composeCustomMessage() {
    final sections = <String>[];
    final location = _locationController.text.trim();
    final incident = _incidentController.text.trim();
    final instructions = _instructionsController.text.trim();
    final safety = _safetyUpdateController.text.trim();

    if (incident.isNotEmpty) sections.add('INCIDENT: $incident');
    if (location.isNotEmpty) sections.add('LOCATION: $location');
    if (instructions.isNotEmpty) sections.add('INSTRUCTIONS: $instructions');
    if (safety.isNotEmpty) sections.add('SAFETY UPDATE: $safety');

    if (sections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fill in at least one customization field first'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _messageController.text = sections.join('\n');
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _locationController.dispose();
    _incidentController.dispose();
    _instructionsController.dispose();
    _safetyUpdateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Broadcast'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: _isAuthorized
                        ? colorScheme.primaryContainer
                        : colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            _isAuthorized
                                ? Icons.verified_user_outlined
                                : Icons.lock_outline,
                            color: _isAuthorized
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _isAuthorized
                                  ? 'Authorized as $_role — you can broadcast to selected groups.'
                                  : 'Role "$_role" is view-only. Only coordinators can send broadcasts.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: _isAuthorized
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    child: Card(
                      color: colorScheme.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Select Communication Groups',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _groupOptions.map((group) {
                                final selected =
                                    _selectedGroups.contains(group);
                                return FilterChip(
                                  label: Text(group),
                                  selected: selected,
                                  onSelected: !_isAuthorized
                                      ? null
                                      : (isSelected) {
                                          setState(() {
                                            if (isSelected) {
                                              _selectedGroups.add(group);
                                            } else {
                                              _selectedGroups.remove(group);
                                            }
                                          });
                                        },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Customize Message Details',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _locationController,
                              enabled: _isAuthorized,
                              decoration: const InputDecoration(
                                labelText: 'Location Details',
                                hintText: 'e.g., Block A, 2nd Floor / Landmark',
                                prefixIcon: Icon(Icons.location_on_outlined),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _incidentController,
                              enabled: _isAuthorized,
                              decoration: const InputDecoration(
                                labelText: 'Incident Description',
                                hintText: 'e.g., Heavy flooding near main gate',
                                prefixIcon: Icon(Icons.report_problem_outlined),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _instructionsController,
                              enabled: _isAuthorized,
                              decoration: const InputDecoration(
                                labelText: 'Instructions',
                                hintText: 'e.g., Move to upper floor and stay calm',
                                prefixIcon: Icon(Icons.checklist_outlined),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _safetyUpdateController,
                              enabled: _isAuthorized,
                              decoration: const InputDecoration(
                                labelText: 'Safety Updates',
                                hintText: 'e.g., Power is off; backup team en route',
                                prefixIcon: Icon(Icons.verified_user_outlined),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: _isAuthorized
                                    ? _composeCustomMessage
                                    : null,
                                icon: const Icon(Icons.auto_fix_high_outlined),
                                label: const Text('Build Message'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _messageController,
                              enabled: _isAuthorized,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                labelText: 'Broadcast Message',
                                hintText:
                                    'Enter a clear emergency alert for all selected groups...',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v?.trim().isEmpty ?? true)
                                  ? 'Please enter a broadcast message'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: (_isAuthorized && !_isSending)
                                  ? _sendBroadcast
                                  : null,
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                              ),
                              icon: _isSending
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.campaign_outlined),
                              label: const Text('Send Broadcast'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_history.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'RECENT BROADCASTS',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._history.map(
                      (record) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          color: colorScheme.surfaceContainerLow,
                          child: ListTile(
                            leading: Icon(
                              Icons.campaign,
                              color: colorScheme.primary,
                            ),
                            title: Text(record.message),
                            subtitle: Text(
                              '${record.groups.join(', ')} • ${record.sentAt} • ${record.senderRole}',
                            ),
                          ),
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
