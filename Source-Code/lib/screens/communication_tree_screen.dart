import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tree_visualization_screen.dart';

enum TreeCategory {
  family('Family', Icons.family_restroom_outlined),
  workplace('Workplace', Icons.work_outline),
  school('School', Icons.school_outlined),
  community('Community', Icons.groups_outlined);

  const TreeCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  String get storageKey => 'comm_tree_nodes_v1_$name';
}

class TreeContactNode {
  const TreeContactNode({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
    required this.tier,
  });

  final String id;
  final String name;
  final String phone;
  final String relation;
  final int tier; // 1 = Primary, 2 = Backup, 3 = Community

  TreeContactNode copyWith({
    String? name,
    String? phone,
    String? relation,
    int? tier,
  }) {
    return TreeContactNode(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relation: relation ?? this.relation,
      tier: tier ?? this.tier,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'relation': relation,
        'tier': tier,
      };

  factory TreeContactNode.fromJson(Map<String, dynamic> json) {
    return TreeContactNode(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      relation: json['relation'] as String? ?? '',
      tier: (json['tier'] as int?)?.clamp(1, 3) ?? 1,
    );
  }
}

class CommunicationTreeScreen extends StatefulWidget {
  const CommunicationTreeScreen({super.key});

  @override
  State<CommunicationTreeScreen> createState() =>
      _CommunicationTreeScreenState();
}

class _CommunicationTreeScreenState extends State<CommunicationTreeScreen> {
  TreeCategory _selectedCategory = TreeCategory.family;
  List<TreeContactNode> _nodes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNodes();
  }

  Future<void> _loadNodes() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_selectedCategory.storageKey);
    List<TreeContactNode> loaded = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => TreeContactNode.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (loaded.isEmpty) {
      loaded = const [
        TreeContactNode(
          id: 'sample-1',
          name: 'Primary Family Contact',
          phone: '+91 98765 43210',
          relation: 'Family',
          tier: 1,
        ),
        TreeContactNode(
          id: 'sample-2',
          name: 'Trusted Neighbor',
          phone: '+91 91234 56789',
          relation: 'Neighbor',
          tier: 2,
        ),
        TreeContactNode(
          id: 'sample-3',
          name: 'Community Coordinator',
          phone: '+91 90000 11111',
          relation: 'Community',
          tier: 3,
        ),
      ];
    }

    if (!mounted) return;
    setState(() {
      _nodes = loaded;
      _isLoading = false;
    });
  }

  static const _tierMeta = <int, ({String title, String subtitle, IconData icon})>{
    1: (
      title: 'Tier 1 — Primary Contacts',
      subtitle: 'Notified immediately first',
      icon: Icons.priority_high,
    ),
    2: (
      title: 'Tier 2 — Backup Contacts',
      subtitle: 'Notified if Tier 1 is unreachable',
      icon: Icons.support_agent_outlined,
    ),
    3: (
      title: 'Tier 3 — Community / Organization',
      subtitle: 'Escalated for broader assistance',
      icon: Icons.groups_outlined,
    ),
  };

  Future<void> _saveNodes() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_nodes.map((n) => n.toJson()).toList());
    await prefs.setString(_selectedCategory.storageKey, encoded);
  }

  void _moveNodeToTier(TreeContactNode node, int newTier) {
    if (node.tier == newTier) return;
    setState(() {
      _nodes = _nodes
          .map((n) => n.id == node.id ? n.copyWith(tier: newTier) : n)
          .toList();
    });
    _saveNodes();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Moved ${node.name} to Tier $newTier'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteNode(TreeContactNode node) {
    setState(() {
      _nodes = _nodes.where((n) => n.id != node.id).toList();
    });
    _saveNodes();
  }

  void _showAddContactDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final relationController = TextEditingController();
    int selectedTier = 1;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Contact Node'),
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
                      labelText: 'Contact Name',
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
                      labelText: 'Relationship / Role',
                      hintText: 'e.g., Parent, Neighbor',
                      prefixIcon: Icon(Icons.group_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedTier,
                    decoration: const InputDecoration(
                      labelText: 'Communication Tier',
                      prefixIcon: Icon(Icons.account_tree_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Tier 1 — Primary')),
                      DropdownMenuItem(value: 2, child: Text('Tier 2 — Backup')),
                      DropdownMenuItem(
                        value: 3,
                        child: Text('Tier 3 — Community'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedTier = value);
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
                final newNode = TreeContactNode(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  phone: phoneController.text.trim(),
                  relation: relationController.text.trim().isEmpty
                      ? 'Contact'
                      : relationController.text.trim(),
                  tier: selectedTier,
                );
                setState(() => _nodes = [..._nodes, newNode]);
                _saveNodes();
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
      relationController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Communication Tree'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Interactive Tree Diagram',
            icon: const Icon(Icons.account_tree),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TreeVisualizationScreen(
                    storageKey: _selectedCategory.storageKey,
                    title: '${_selectedCategory.label} Tree Diagram',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddContactDialog,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Contact'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: TreeCategory.values.map((category) {
                        final isSelected = category == _selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            avatar: Icon(category.icon, size: 18),
                            label: Text(category.label),
                            selected: isSelected,
                            onSelected: (_) {
                              if (isSelected) return;
                              setState(() => _selectedCategory = category);
                              _loadNodes();
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    color: colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            Icons.drag_indicator,
                            color: colorScheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Drag and drop contact cards between tiers to customize your emergency alert order.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Root Node
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person, color: colorScheme.onPrimary),
                          const SizedBox(width: 8),
                          Text(
                            'YOU (Alert Origin)',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  for (final tier in [1, 2, 3]) ...[
                    _buildConnector(colorScheme),
                    _buildTierDropZone(tier, theme, colorScheme),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildConnector(ColorScheme colorScheme) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 2,
            height: 16,
            color: colorScheme.outlineVariant,
          ),
          Icon(
            Icons.arrow_drop_down,
            color: colorScheme.outline,
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildTierDropZone(
    int tier,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final meta = _tierMeta[tier]!;
    final tierNodes = _nodes.where((n) => n.tier == tier).toList();

    return DragTarget<TreeContactNode>(
      onAcceptWithDetails: (details) => _moveNodeToTier(details.data, tier),
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: isHovered
                ? colorScheme.primaryContainer.withValues(alpha: 0.55)
                : colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isHovered
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
              width: isHovered ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: tier == 1
                        ? colorScheme.errorContainer
                        : colorScheme.secondaryContainer,
                    child: Icon(
                      meta.icon,
                      size: 18,
                      color: tier == 1
                          ? colorScheme.onErrorContainer
                          : colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meta.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          meta.subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${tierNodes.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (tierNodes.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Text(
                    isHovered ? 'Drop contact here' : 'Drop contacts into Tier $tier',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ...tierNodes.map(
                  (node) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildDraggableNode(node, theme, colorScheme),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDraggableNode(
    TreeContactNode node,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final cardContent = Material(
      elevation: 1,
      borderRadius: BorderRadius.circular(14),
      color: colorScheme.surface,
      child: ListTile(
        leading: const Icon(Icons.drag_indicator),
        title: Text(
          node.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${node.relation} • ${node.phone}'),
        trailing: IconButton(
          tooltip: 'Remove contact',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _deleteNode(node),
        ),
      ),
    );

    return Draggable<TreeContactNode>(
      data: node,
      feedback: SizedBox(
        width: 300,
        child: Opacity(opacity: 0.9, child: cardContent),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: cardContent),
      child: cardContent,
    );
  }
}
