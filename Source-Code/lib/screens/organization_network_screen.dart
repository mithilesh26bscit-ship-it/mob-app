import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrgDepartment {
  const OrgDepartment({
    required this.id,
    required this.name,
    required this.coordinator,
    required this.phone,
    required this.memberCount,
  });

  final String id;
  final String name;
  final String coordinator;
  final String phone;
  final int memberCount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'coordinator': coordinator,
        'phone': phone,
        'memberCount': memberCount,
      };

  factory OrgDepartment.fromJson(Map<String, dynamic> json) {
    return OrgDepartment(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name'] as String? ?? '',
      coordinator: json['coordinator'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      memberCount: json['memberCount'] as int? ?? 1,
    );
  }
}

class OrganizationNetworkScreen extends StatefulWidget {
  const OrganizationNetworkScreen({super.key});

  @override
  State<OrganizationNetworkScreen> createState() =>
      _OrganizationNetworkScreenState();
}

class _OrganizationNetworkScreenState extends State<OrganizationNetworkScreen> {
  static const _storageKey = 'org_departments_v1';

  List<OrgDepartment> _departments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<OrgDepartment> loaded = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => OrgDepartment.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (loaded.isEmpty) {
      loaded = const [
        OrgDepartment(
          id: 'dept-1',
          name: 'Operations & Facilities',
          coordinator: 'Suresh Nair',
          phone: '+91 98000 10001',
          memberCount: 18,
        ),
        OrgDepartment(
          id: 'dept-2',
          name: 'IT & Communications',
          coordinator: 'Priya Menon',
          phone: '+91 98000 10002',
          memberCount: 12,
        ),
        OrgDepartment(
          id: 'dept-3',
          name: 'Human Resources & Safety',
          coordinator: 'Kavitha Rao',
          phone: '+91 98000 10003',
          memberCount: 9,
        ),
      ];
    }

    if (!mounted) return;
    setState(() {
      _departments = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveDepartments() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_departments.map((d) => d.toJson()).toList()),
    );
  }

  void _showAddDepartmentDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final coordController = TextEditingController();
    final phoneController = TextEditingController();
    final countController = TextEditingController(text: '10');

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Department Tree'),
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
                    labelText: 'Department Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: coordController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Designated Coordinator',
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
                    labelText: 'Coordinator Phone',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: countController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Team Size',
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
              final count = int.tryParse(countController.text.trim()) ?? 1;
              final dept = OrgDepartment(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                name: nameController.text.trim(),
                coordinator: coordController.text.trim(),
                phone: phoneController.text.trim(),
                memberCount: count < 1 ? 1 : count,
              );
              setState(() => _departments = [..._departments, dept]);
              _saveDepartments();
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ).then((_) {
      nameController.dispose();
      coordController.dispose();
      phoneController.dispose();
      countController.dispose();
    });
  }

  void _deleteDepartment(OrgDepartment dept) {
    setState(() {
      _departments = _departments.where((d) => d.id != dept.id).toList();
    });
    _saveDepartments();
  }

  void _alertDepartment(OrgDepartment dept) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Alert sent to ${dept.name} via coordinator ${dept.coordinator}',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalMembers =
        _departments.fold<int>(0, (sum, d) => sum + d.memberCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Organization Network'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDepartmentDialog,
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('Add Department'),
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
                            Icons.corporate_fare_outlined,
                            color: colorScheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${_departments.length} department(s) • $totalMembers member(s) covered',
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
                  ..._departments.map(
                    (dept) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        color: colorScheme.surfaceContainerLow,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colorScheme.secondaryContainer,
                            child: Icon(
                              Icons.apartment_outlined,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                          title: Text(
                            dept.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Coordinator: ${dept.coordinator} • ${dept.phone}\n${dept.memberCount} member(s)',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Alert department',
                                icon: const Icon(Icons.campaign_outlined),
                                onPressed: () => _alertDepartment(dept),
                              ),
                              IconButton(
                                tooltip: 'Remove department',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _deleteDepartment(dept),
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
