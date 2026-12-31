import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ContactCategory {
  family('Family', Icons.family_restroom_outlined),
  medical('Medical', Icons.local_hospital_outlined),
  neighbor('Neighbor', Icons.home_outlined),
  community('Community', Icons.groups_outlined),
  services('Emergency Services', Icons.emergency_outlined);

  const ContactCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static ContactCategory fromName(String? name) {
    return ContactCategory.values.firstWhere(
      (c) => c.name == name,
      orElse: () => ContactCategory.family,
    );
  }
}

enum CommunicationResponsibility {
  unassigned('Unassigned', Icons.remove_circle_outline),
  primary('Primary', Icons.looks_one_outlined),
  secondary('Secondary', Icons.looks_two_outlined),
  backup('Backup', Icons.looks_3_outlined);

  const CommunicationResponsibility(this.label, this.icon);

  final String label;
  final IconData icon;

  static CommunicationResponsibility fromName(String? name) {
    return CommunicationResponsibility.values.firstWhere(
      (r) => r.name == name,
      orElse: () => CommunicationResponsibility.unassigned,
    );
  }
}

class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
    required this.category,
    this.responsibility = CommunicationResponsibility.unassigned,
  });

  final String id;
  final String name;
  final String phone;
  final String relation;
  final ContactCategory category;
  final CommunicationResponsibility responsibility;

  EmergencyContact copyWith({
    String? name,
    String? phone,
    String? relation,
    ContactCategory? category,
    CommunicationResponsibility? responsibility,
  }) {
    return EmergencyContact(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relation: relation ?? this.relation,
      category: category ?? this.category,
      responsibility: responsibility ?? this.responsibility,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'relation': relation,
        'category': category.name,
        'responsibility': responsibility.name,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      relation: json['relation'] as String? ?? '',
      category: ContactCategory.fromName(json['category'] as String?),
      responsibility: CommunicationResponsibility.fromName(
        json['responsibility'] as String?,
      ),
    );
  }
}

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  static const _storageKey = 'emergency_contacts_v1';

  final _searchController = TextEditingController();
  List<EmergencyContact> _contacts = [];
  ContactCategory? _selectedCategory;
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    List<EmergencyContact> loaded = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => EmergencyContact.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (!mounted) return;
    setState(() {
      _contacts = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_contacts.map((c) => c.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  List<EmergencyContact> get _filteredContacts {
    final q = _searchQuery.trim().toLowerCase();
    return _contacts.where((c) {
      final matchesCategory =
          _selectedCategory == null || c.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.relation.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _showContactFormDialog({EmergencyContact? existing}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final phoneController = TextEditingController(text: existing?.phone ?? '');
    final relationController =
        TextEditingController(text: existing?.relation ?? '');
    ContactCategory category = existing?.category ?? ContactCategory.family;
    CommunicationResponsibility responsibility =
        existing?.responsibility ?? CommunicationResponsibility.unassigned;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Contact' : 'Edit Contact'),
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
                    validator: (v) {
                      final cleaned =
                          v?.trim().replaceAll(RegExp(r'[\s\-()]'), '') ?? '';
                      if (cleaned.isEmpty) return 'Required';
                      if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(cleaned)) {
                        return 'Enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: relationController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Relationship / Note',
                      hintText: 'e.g., Mother, Family Doctor',
                      prefixIcon: Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ContactCategory>(
                    initialValue: category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: ContactCategory.values
                        .map(
                          (cat) => DropdownMenuItem<ContactCategory>(
                            value: cat,
                            child: Row(
                              children: [
                                Icon(cat.icon, size: 18),
                                const SizedBox(width: 8),
                                Text(cat.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => category = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<CommunicationResponsibility>(
                    initialValue: responsibility,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Communication Responsibility',
                      prefixIcon: Icon(Icons.account_tree_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: CommunicationResponsibility.values
                        .map(
                          (resp) => DropdownMenuItem<CommunicationResponsibility>(
                            value: resp,
                            child: Row(
                              children: [
                                Icon(resp.icon, size: 18),
                                const SizedBox(width: 8),
                                Text(resp.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => responsibility = value);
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
                if (existing == null) {
                  final newContact = EmergencyContact(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                    relation: relationController.text.trim(),
                    category: category,
                    responsibility: responsibility,
                  );
                  setState(() => _contacts = [newContact, ..._contacts]);
                } else {
                  final updated = existing.copyWith(
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                    relation: relationController.text.trim(),
                    category: category,
                    responsibility: responsibility,
                  );
                  setState(() {
                    _contacts = _contacts
                        .map((c) => c.id == existing.id ? updated : c)
                        .toList();
                  });
                }
                _saveContacts();
                Navigator.of(dialogContext).pop();
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      phoneController.dispose();
      relationController.dispose();
    });
  }

  void _deleteContact(EmergencyContact contact) {
    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index == -1) return;

    setState(() {
      _contacts = _contacts.where((c) => c.id != contact.id).toList();
    });
    _saveContacts();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed ${contact.name}'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              final restored = [..._contacts];
              restored.insert(index.clamp(0, restored.length), contact);
              _contacts = restored;
            });
            _saveContacts();
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filteredContacts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showContactFormDialog(),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Contact'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Search contacts...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchQuery.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              ),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('All'),
                            selected: _selectedCategory == null,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = null),
                          ),
                        ),
                        ...ContactCategory.values.map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(cat.icon, size: 16),
                              label: Text(cat.label),
                              selected: _selectedCategory == cat,
                              onSelected: (selected) => setState(
                                () => _selectedCategory = selected ? cat : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.contacts_outlined,
                                    size: 56,
                                    color: colorScheme.outline,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _contacts.isEmpty
                                        ? 'No emergency contacts yet'
                                        : 'No contacts match your filter',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tap "Add Contact" to save trusted numbers.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final contact = filtered[index];
                              return Card(
                                color: colorScheme.surfaceContainerLow,
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                    child: Icon(
                                      contact.category.icon,
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  title: Text(
                                    contact.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        [
                                          contact.category.label,
                                          if (contact.relation.isNotEmpty)
                                            contact.relation,
                                          contact.phone,
                                        ].join(' • '),
                                      ),
                                      if (contact.responsibility !=
                                          CommunicationResponsibility
                                              .unassigned) ...[
                                        const SizedBox(height: 6),
                                        Chip(
                                          visualDensity: VisualDensity.compact,
                                          avatar: Icon(
                                            contact.responsibility.icon,
                                            size: 16,
                                          ),
                                          label: Text(
                                            contact.responsibility.label,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Edit contact',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () => _showContactFormDialog(
                                          existing: contact,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete contact',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () =>
                                            _deleteContact(contact),
                                      ),
                                    ],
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
