import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
    this.assignedContact = '',
  });

  final String id;
  final String name;
  final String phone;
  final String relation;
  final String assignedContact;

  FamilyMember copyWith({
    String? name,
    String? phone,
    String? relation,
    String? assignedContact,
  }) {
    return FamilyMember(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relation: relation ?? this.relation,
      assignedContact: assignedContact ?? this.assignedContact,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'relation': relation,
        'assignedContact': assignedContact,
      };

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      relation: json['relation'] as String? ?? '',
      assignedContact: json['assignedContact'] as String? ?? '',
    );
  }
}

class FamilyGroup {
  const FamilyGroup({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.members,
  });

  final String id;
  final String name;
  final String inviteCode;
  final List<FamilyMember> members;

  FamilyGroup copyWith({
    String? name,
    List<FamilyMember>? members,
  }) {
    return FamilyGroup(
      id: id,
      name: name ?? this.name,
      inviteCode: inviteCode,
      members: members ?? this.members,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'inviteCode': inviteCode,
        'members': members.map((m) => m.toJson()).toList(),
      };

  factory FamilyGroup.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'] as List<dynamic>? ?? const [];
    return FamilyGroup(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name'] as String? ?? '',
      inviteCode: json['inviteCode'] as String? ?? 'FAM000',
      members: rawMembers
          .map((e) => FamilyMember.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class FamilyNetworkScreen extends StatefulWidget {
  const FamilyNetworkScreen({super.key});

  @override
  State<FamilyNetworkScreen> createState() => _FamilyNetworkScreenState();
}

class _FamilyNetworkScreenState extends State<FamilyNetworkScreen> {
  static const _storageKey = 'family_groups_v1';

  List<FamilyGroup> _groups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<FamilyGroup> loaded = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => FamilyGroup.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (!mounted) return;
    setState(() {
      _groups = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_groups.map((g) => g.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  void _showCreateGroupDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create Private Family Group'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Group Name',
              hintText: 'e.g., Home Family Network',
              prefixIcon: Icon(Icons.family_restroom_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v?.trim().isEmpty ?? true) ? 'Please enter a group name' : null,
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
              final group = FamilyGroup(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                name: nameController.text.trim(),
                inviteCode: _generateInviteCode(),
                members: const [],
              );
              setState(() => _groups = [group, ..._groups]);
              _saveGroups();
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    ).then((_) => nameController.dispose());
  }

  void _showAddMemberDialog(FamilyGroup group) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final relationController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Add Member to ${group.name}'),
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
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline),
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
                    prefixIcon: Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: relationController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Relationship',
                    hintText: 'e.g., Spouse, Parent, Child',
                    prefixIcon: Icon(Icons.group_outlined),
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
              final member = FamilyMember(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                name: nameController.text.trim(),
                phone: phoneController.text.trim(),
                relation: relationController.text.trim().isEmpty
                    ? 'Family'
                    : relationController.text.trim(),
              );
              setState(() {
                _groups = _groups
                    .map(
                      (g) => g.id == group.id
                          ? g.copyWith(members: [...g.members, member])
                          : g,
                    )
                    .toList();
              });
              _saveGroups();
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ).then((_) {
      nameController.dispose();
      phoneController.dispose();
      relationController.dispose();
    });
  }

  void _deleteGroup(FamilyGroup group) {
    setState(() {
      _groups = _groups.where((g) => g.id != group.id).toList();
    });
    _saveGroups();
  }

  void _removeMember(FamilyGroup group, FamilyMember member) {
    setState(() {
      _groups = _groups
          .map(
            (g) => g.id == group.id
                ? g.copyWith(
                    members: g.members.where((m) => m.id != member.id).toList(),
                  )
                : g,
          )
          .toList();
    });
    _saveGroups();
  }

  void _showAssignContactDialog(FamilyGroup group, FamilyMember member) {
    final controller = TextEditingController(text: member.assignedContact);
    final otherMembers = group.members.where((m) => m.id != member.id).toList();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Assign Contact for ${member.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose who should reach out to ${member.name} during an emergency.',
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Assigned Person',
                  hintText: 'Enter name or pick below',
                  prefixIcon: Icon(Icons.assignment_ind_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              if (otherMembers.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: otherMembers
                      .map(
                        (other) => ActionChip(
                          avatar: const Icon(Icons.person_outline, size: 16),
                          label: Text(other.name),
                          onPressed: () {
                            controller.text = other.name;
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (member.assignedContact.isNotEmpty)
            TextButton(
              onPressed: () {
                _updateMemberAssignment(group, member, '');
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Clear'),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              _updateMemberAssignment(group, member, controller.text.trim());
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    ).then((_) => controller.dispose());
  }

  void _updateMemberAssignment(
    FamilyGroup group,
    FamilyMember member,
    String assignedContact,
  ) {
    setState(() {
      _groups = _groups
          .map(
            (g) => g.id == group.id
                ? g.copyWith(
                    members: g.members
                        .map(
                          (m) => m.id == member.id
                              ? m.copyWith(assignedContact: assignedContact)
                              : m,
                        )
                        .toList(),
                  )
                : g,
          )
          .toList();
    });
    _saveGroups();
  }

  void _contactMember(FamilyMember member, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$action ${member.name} (${member.phone})'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _alertGroup(FamilyGroup group) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Emergency alert sent to ${group.members.length} member(s) in "${group.name}"',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Network'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateGroupDialog,
        icon: const Icon(Icons.group_add_outlined),
        label: const Text('New Group'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: _groups.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.family_restroom_outlined,
                              size: 56,
                              color: colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No private family groups yet',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Create a group to connect and alert family members in an emergency.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      itemCount: _groups.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final group = _groups[index];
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
                                      backgroundColor:
                                          colorScheme.primaryContainer,
                                      child: Icon(
                                        Icons.family_restroom_outlined,
                                        color: colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            group.name,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            'Private Code: ${group.inviteCode} • ${group.members.length} member(s)',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete group',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _deleteGroup(group),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                if (group.members.isEmpty)
                                  Text(
                                    'No family members added yet.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  )
                                else
                                  ...group.members.map(
                                    (member) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(Icons.person_outline),
                                      title: Text(
                                        member.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${member.relation} • ${member.phone}',
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            member.assignedContact.isEmpty
                                                ? 'Assigned contact: Unassigned'
                                                : 'Assigned to: ${member.assignedContact}',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color:
                                                  member.assignedContact.isEmpty
                                                      ? colorScheme
                                                          .onSurfaceVariant
                                                      : colorScheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip: 'Assign contact',
                                            icon: const Icon(
                                              Icons.assignment_ind_outlined,
                                            ),
                                            onPressed: () =>
                                                _showAssignContactDialog(
                                              group,
                                              member,
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Call member',
                                            icon: const Icon(
                                              Icons.call_outlined,
                                            ),
                                            onPressed: () => _contactMember(
                                              member,
                                              'Calling',
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Message member',
                                            icon: const Icon(
                                              Icons.message_outlined,
                                            ),
                                            onPressed: () => _contactMember(
                                              member,
                                              'Alerting',
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Remove member',
                                            icon: const Icon(Icons.close),
                                            onPressed: () =>
                                                _removeMember(group, member),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _showAddMemberDialog(group),
                                        icon: const Icon(
                                          Icons.person_add_outlined,
                                        ),
                                        label: const Text('Add Member'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: group.members.isEmpty
                                            ? null
                                            : () => _alertGroup(group),
                                        icon: const Icon(
                                          Icons.campaign_outlined,
                                        ),
                                        label: const Text('Alert Group'),
                                      ),
                                    ),
                                  ],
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
