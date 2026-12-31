import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'communication_tree_screen.dart';

enum ContactDeliveryStatus {
  pending('Pending', Icons.hourglass_empty, Color(0xFF757575)),
  delivered('Delivered', Icons.done_all, Color(0xFF0277BD)),
  acknowledged('Acknowledged', Icons.check_circle_outline, Color(0xFF2E7D32)),
  unreachable('Unreachable', Icons.signal_wifi_off, Color(0xFFC62828)),
  notified('Notified', Icons.notifications_active_outlined, Color(0xFFEF6C00));

  const ContactDeliveryStatus(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static ContactDeliveryStatus fromName(String? name) {
    return ContactDeliveryStatus.values.firstWhere(
      (s) => s.name == name,
      orElse: () => ContactDeliveryStatus.pending,
    );
  }
}

class CommunicationStatusScreen extends StatefulWidget {
  const CommunicationStatusScreen({super.key});

  @override
  State<CommunicationStatusScreen> createState() =>
      _CommunicationStatusScreenState();
}

class _CommunicationStatusScreenState extends State<CommunicationStatusScreen> {
  static const _treeKey = 'comm_tree_nodes_v1_family';
  static const _statusMapKey = 'comm_status_map_v1';

  List<TreeContactNode> _contacts = [];
  Map<String, ContactDeliveryStatus> _statusMap = {};
  ContactDeliveryStatus? _filterStatus;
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
          id: 'status-1',
          name: 'Primary Family Contact',
          phone: '+91 98765 43210',
          relation: 'Family',
          tier: 1,
        ),
        TreeContactNode(
          id: 'status-2',
          name: 'Secondary Backup Contact',
          phone: '+91 91234 56789',
          relation: 'Neighbor',
          tier: 2,
        ),
        TreeContactNode(
          id: 'status-3',
          name: 'Community Coordinator',
          phone: '+91 90000 11111',
          relation: 'Community',
          tier: 3,
        ),
      ];
    }

    final rawStatus = prefs.getString(_statusMapKey);
    final Map<String, ContactDeliveryStatus> statuses = {};
    if (rawStatus != null && rawStatus.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawStatus) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          statuses[key] = ContactDeliveryStatus.fromName(value as String?);
        });
      } catch (_) {
        // Ignore invalid persisted map
      }
    }

    for (var i = 0; i < nodes.length; i++) {
      statuses.putIfAbsent(
        nodes[i].id,
        () => ContactDeliveryStatus.values[i % ContactDeliveryStatus.values.length],
      );
    }

    if (!mounted) return;
    setState(() {
      _contacts = nodes;
      _statusMap = statuses;
      _isLoading = false;
    });
  }

  Future<void> _updateStatus(
    TreeContactNode node,
    ContactDeliveryStatus status,
  ) async {
    setState(() {
      _statusMap = {..._statusMap, node.id: status};
    });
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      _statusMap.map((key, value) => MapEntry(key, value.name)),
    );
    await prefs.setString(_statusMapKey, encoded);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final filtered = _contacts.where((c) {
      if (_filterStatus == null) return true;
      return (_statusMap[c.id] ?? ContactDeliveryStatus.pending) ==
          _filterStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Communication Status'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: 92,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      children: ContactDeliveryStatus.values.map((status) {
                        final count = _contacts
                            .where(
                              (c) =>
                                  (_statusMap[c.id] ??
                                      ContactDeliveryStatus.pending) ==
                                  status,
                            )
                            .length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _filterStatus =
                                    _filterStatus == status ? null : status;
                              });
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: 112,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _filterStatus == status
                                    ? status.color.withValues(alpha: 0.16)
                                    : colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _filterStatus == status
                                      ? status.color
                                      : colorScheme.outlineVariant,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$count',
                                    style:
                                        theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: status.color,
                                    ),
                                  ),
                                  Text(
                                    status.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('All'),
                            selected: _filterStatus == null,
                            onSelected: (_) =>
                                setState(() => _filterStatus = null),
                          ),
                        ),
                        ...ContactDeliveryStatus.values.map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(
                                status.icon,
                                size: 16,
                                color: status.color,
                              ),
                              label: Text(status.label),
                              selected: _filterStatus == status,
                              onSelected: (selected) => setState(
                                () => _filterStatus = selected ? status : null,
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
                            child: Text(
                              'No contacts with status "${_filterStatus?.label ?? ''}"',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final node = filtered[index];
                              final status = _statusMap[node.id] ??
                                  ContactDeliveryStatus.pending;
                              return Card(
                                color: colorScheme.surfaceContainerLow,
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        status.color.withValues(alpha: 0.14),
                                    child: Icon(
                                      status.icon,
                                      color: status.color,
                                    ),
                                  ),
                                  title: Text(
                                    node.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tier ${node.tier} • ${node.relation} • ${node.phone}',
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        status.label,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: status.color,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing:
                                      PopupMenuButton<ContactDeliveryStatus>(
                                    tooltip: 'Update status',
                                    icon: const Icon(Icons.more_vert),
                                    onSelected: (value) =>
                                        _updateStatus(node, value),
                                    itemBuilder: (_) => ContactDeliveryStatus
                                        .values
                                        .map(
                                          (s) => PopupMenuItem(
                                            value: s,
                                            child: Row(
                                              children: [
                                                Icon(
                                                  s.icon,
                                                  size: 18,
                                                  color: s.color,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(s.label),
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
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
