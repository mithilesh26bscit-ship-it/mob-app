import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SchoolRole {
  administrator('Administrator', Icons.admin_panel_settings_outlined),
  teacher('Teacher', Icons.school_outlined),
  parent('Parent', Icons.family_restroom_outlined),
  authorizedContact('Authorized Contact', Icons.verified_user_outlined);

  const SchoolRole(this.label, this.icon);

  final String label;
  final IconData icon;

  static SchoolRole fromName(String? name) {
    return SchoolRole.values.firstWhere(
      (r) => r.name == name,
      orElse: () => SchoolRole.parent,
    );
  }
}

class SchoolMember {
  const SchoolMember({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.group,
  });

  final String id;
  final String name;
  final String phone;
  final SchoolRole role;
  final String group;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'role': role.name,
        'group': group,
      };

  factory SchoolMember.fromJson(Map<String, dynamic> json) {
    return SchoolMember(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      role: SchoolRole.fromName(json['role'] as String?),
      group: json['group'] as String? ?? '',
    );
  }
}

class SchoolNetworkScreen extends StatefulWidget {
  const SchoolNetworkScreen({super.key});

  @override
  State<SchoolNetworkScreen> createState() => _SchoolNetworkScreenState();
}

class _SchoolNetworkScreenState extends State<SchoolNetworkScreen> {
  static const _storageKey = 'school_network_members_v1';

  List<SchoolMember> _members = [];
  SchoolRole? _filterRole;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<SchoolMember> loaded = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => SchoolMember.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (loaded.isEmpty) {
      loaded = const [
        SchoolMember(
          id: 'sch-1',
          name: 'Principal Office',
          phone: '+91 90000 00001',
          role: SchoolRole.administrator,
          group: 'Main Campus',
        ),
        SchoolMember(
          id: 'sch-2',
          name: 'Class Teacher — Grade 5A',
          phone: '+91 90000 00002',
          role: SchoolRole.teacher,
          group: 'Grade 5A',
        ),
        SchoolMember(
          id: 'sch-3',
          name: 'Parent Representative',
          phone: '+91 90000 00003',
          role: SchoolRole.parent,
          group: 'Grade 5A',
        ),
        SchoolMember(
          id: 'sch-4',
          name: 'Campus Nurse',
          phone: '+91 90000 00004',
          role: SchoolRole.authorizedContact,
          group: 'Medical Desk',
        ),
      ];
    }

    if (!mounted) return;
    setState(() {
      _members = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveMembers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_members.map((m) => m.toJson()).toList()),
    );
  }

  void _showAddMemberDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final groupController = TextEditingController();
    SchoolRole selectedRole = SchoolRole.parent;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add School Contact'),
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
                      labelText: 'Name',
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
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: groupController,
                    decoration: const InputDecoration(
                      labelText: 'Class / Department',
                      hintText: 'e.g., Grade 5A, Main Office',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<SchoolRole>(
                    initialValue: selectedRole,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Role',
                      border: OutlineInputBorder(),
                    ),
                    items: SchoolRole.values
                        .map(
                          (r) => DropdownMenuItem<SchoolRole>(
                            value: r,
                            child: Text(r.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedRole = v);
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
                final member = SchoolMember(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  phone: phoneController.text.trim(),
                  role: selectedRole,
                  group: groupController.text.trim().isEmpty
                      ? 'General'
                      : groupController.text.trim(),
                );
                setState(() => _members = [..._members, member]);
                _saveMembers();
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      phoneController.dispose();
      groupController.dispose();
    });
  }

  void _deleteMember(SchoolMember member) {
    setState(() {
      _members = _members.where((m) => m.id != member.id).toList();
    });
    _saveMembers();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _members
        .where((m) => _filterRole == null || m.role == _filterRole)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('School Emergency Network'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMemberDialog,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Member'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: 52,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('All'),
                            selected: _filterRole == null,
                            onSelected: (_) =>
                                setState(() => _filterRole = null),
                          ),
                        ),
                        ...SchoolRole.values.map(
                          (role) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(role.icon, size: 16),
                              label: Text(role.label),
                              selected: _filterRole == role,
                              onSelected: (selected) => setState(
                                () => _filterRole = selected ? role : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final member = filtered[index];
                        return Card(
                          color: colorScheme.surfaceContainerLow,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: colorScheme.primaryContainer,
                              child: Icon(
                                member.role.icon,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            title: Text(
                              member.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${member.role.label} • ${member.group} • ${member.phone}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Remove member',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _deleteMember(member),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
