import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseholdNode {
  const HouseholdNode({
    required this.id,
    required this.houseName,
    required this.zone,
    required this.primaryContact,
    required this.phone,
    this.verified = false,
  });

  final String id;
  final String houseName;
  final String zone;
  final String primaryContact;
  final String phone;
  final bool verified;

  HouseholdNode copyWith({bool? verified}) {
    return HouseholdNode(
      id: id,
      houseName: houseName,
      zone: zone,
      primaryContact: primaryContact,
      phone: phone,
      verified: verified ?? this.verified,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'houseName': houseName,
        'zone': zone,
        'primaryContact': primaryContact,
        'phone': phone,
        'verified': verified,
      };

  factory HouseholdNode.fromJson(Map<String, dynamic> json) {
    return HouseholdNode(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      houseName: json['houseName'] as String? ?? '',
      zone: json['zone'] as String? ?? '',
      primaryContact: json['primaryContact'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      verified: json['verified'] as bool? ?? false,
    );
  }
}

class CommunityTreeScreen extends StatefulWidget {
  const CommunityTreeScreen({super.key});

  @override
  State<CommunityTreeScreen> createState() => _CommunityTreeScreenState();
}

class _CommunityTreeScreenState extends State<CommunityTreeScreen> {
  static const _storageKey = 'community_households_v1';

  List<HouseholdNode> _households = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHouseholds();
  }

  Future<void> _loadHouseholds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<HouseholdNode> loaded = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => HouseholdNode.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (loaded.isEmpty) {
      loaded = const [
        HouseholdNode(
          id: 'hh-1',
          houseName: 'House 12 — Oak Lane',
          zone: 'Zone A',
          primaryContact: 'Anita Sharma',
          phone: '+91 98765 11111',
          verified: true,
        ),
        HouseholdNode(
          id: 'hh-2',
          houseName: 'House 14 — Oak Lane',
          zone: 'Zone A',
          primaryContact: 'Rahul Verma',
          phone: '+91 98765 22222',
          verified: false,
        ),
      ];
    }

    if (!mounted) return;
    setState(() {
      _households = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveHouseholds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_households.map((h) => h.toJson()).toList()),
    );
  }

  void _showAddHouseholdDialog() {
    final formKey = GlobalKey<FormState>();
    final houseController = TextEditingController();
    final zoneController = TextEditingController(text: 'Zone A');
    final contactController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Connect Household'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: houseController,
                  decoration: const InputDecoration(
                    labelText: 'Household / Address',
                    hintText: 'e.g., Flat 4B, Maple Court',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: zoneController,
                  decoration: const InputDecoration(
                    labelText: 'Neighborhood Zone',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: contactController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Primary Contact Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Required' : null,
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
              final node = HouseholdNode(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                houseName: houseController.text.trim(),
                zone: zoneController.text.trim(),
                primaryContact: contactController.text.trim(),
                phone: phoneController.text.trim(),
              );
              setState(() => _households = [..._households, node]);
              _saveHouseholds();
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ).then((_) {
      houseController.dispose();
      zoneController.dispose();
      contactController.dispose();
      phoneController.dispose();
    });
  }

  void _toggleVerified(HouseholdNode node) {
    setState(() {
      _households = _households
          .map((h) => h.id == node.id ? h.copyWith(verified: !h.verified) : h)
          .toList();
    });
    _saveHouseholds();
  }

  void _removeHousehold(HouseholdNode node) {
    setState(() {
      _households = _households.where((h) => h.id != node.id).toList();
    });
    _saveHouseholds();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final verifiedCount = _households.where((h) => h.verified).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Tree'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddHouseholdDialog,
        icon: const Icon(Icons.add_home_outlined),
        label: const Text('Add Household'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  Card(
                    color: colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            Icons.groups_outlined,
                            color: colorScheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${_households.length} connected household(s) • $verifiedCount checked in',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._households.map(
                    (hh) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        color: colorScheme.surfaceContainerLow,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: hh.verified
                                ? Colors.green.shade100
                                : colorScheme.secondaryContainer,
                            child: Icon(
                              hh.verified
                                  ? Icons.check_circle_outline
                                  : Icons.home_outlined,
                              color: hh.verified
                                  ? Colors.green.shade800
                                  : colorScheme.onSecondaryContainer,
                            ),
                          ),
                          title: Text(
                            hh.houseName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${hh.zone} • ${hh.primaryContact} • ${hh.phone}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: hh.verified
                                    ? 'Mark unverified'
                                    : 'Mark checked in',
                                icon: Icon(
                                  hh.verified
                                      ? Icons.verified
                                      : Icons.verified_outlined,
                                ),
                                onPressed: () => _toggleVerified(hh),
                              ),
                              IconButton(
                                tooltip: 'Remove household',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _removeHousehold(hh),
                              ),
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
