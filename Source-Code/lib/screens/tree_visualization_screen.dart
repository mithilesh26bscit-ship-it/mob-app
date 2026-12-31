import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'communication_tree_screen.dart';

class TreeVisualizationScreen extends StatefulWidget {
  const TreeVisualizationScreen({
    super.key,
    this.storageKey = 'comm_tree_nodes_v1_family',
    this.title = 'Network Tree Diagram',
  });

  final String storageKey;
  final String title;

  @override
  State<TreeVisualizationScreen> createState() =>
      _TreeVisualizationScreenState();
}

class _TreeVisualizationScreenState extends State<TreeVisualizationScreen> {
  List<TreeContactNode> _nodes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNodes();
  }

  Future<void> _loadNodes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(widget.storageKey);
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

  void _showNodeDetails(TreeContactNode node) {
    final colorScheme = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: node.tier == 1
                        ? colorScheme.errorContainer
                        : colorScheme.primaryContainer,
                    child: Icon(
                      Icons.person_outline,
                      color: node.tier == 1
                          ? colorScheme.onErrorContainer
                          : colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          node.name,
                          style: Theme.of(sheetContext)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Tier ${node.tier} • ${node.relation}',
                          style: Theme.of(sheetContext).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Phone: ${node.phone}',
                style: Theme.of(sheetContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Calling ${node.name} (${node.phone})'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.call_outlined),
                      label: const Text('Call'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Alert sent to ${node.name} (Tier ${node.tier})',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.campaign_outlined),
                      label: const Text('Send Alert'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final tier1 = _nodes.where((n) => n.tier == 1).toList();
    final tier2 = _nodes.where((n) => n.tier == 2).toList();
    final tier3 = _nodes.where((n) => n.tier == 3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'Pinch to zoom, drag to pan, and tap any node for actions.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: InteractiveViewer(
                    constrained: false,
                    boundaryMargin: const EdgeInsets.all(120),
                    minScale: 0.5,
                    maxScale: 2.5,
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          _buildRootNode(theme, colorScheme),
                          _buildBranchConnector(
                            childCount: tier1.isEmpty ? 1 : tier1.length,
                            colorScheme: colorScheme,
                          ),
                          _buildTierRow(
                            label: 'Tier 1 — Primary',
                            nodes: tier1,
                            colorScheme: colorScheme,
                            theme: theme,
                            isPrimary: true,
                          ),
                          _buildBranchConnector(
                            childCount: tier2.isEmpty ? 1 : tier2.length,
                            colorScheme: colorScheme,
                          ),
                          _buildTierRow(
                            label: 'Tier 2 — Backup',
                            nodes: tier2,
                            colorScheme: colorScheme,
                            theme: theme,
                          ),
                          _buildBranchConnector(
                            childCount: tier3.isEmpty ? 1 : tier3.length,
                            colorScheme: colorScheme,
                          ),
                          _buildTierRow(
                            label: 'Tier 3 — Community',
                            nodes: tier3,
                            colorScheme: colorScheme,
                            theme: theme,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildRootNode(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person, color: colorScheme.onPrimary),
          const SizedBox(width: 8),
          Text(
            'YOU (Alert Origin)',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchConnector({
    required int childCount,
    required ColorScheme colorScheme,
  }) {
    final width = (childCount * 176.0).clamp(180.0, 900.0);
    return SizedBox(
      width: width,
      height: 44,
      child: CustomPaint(
        painter: _BranchLinePainter(
          childCount: childCount,
          color: colorScheme.outlineVariant,
        ),
      ),
    );
  }

  Widget _buildTierRow({
    required String label,
    required List<TreeContactNode> nodes,
    required ColorScheme colorScheme,
    required ThemeData theme,
    bool isPrimary = false,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isPrimary ? colorScheme.error : colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (nodes.isEmpty)
          Container(
            width: 160,
            padding: const EdgeInsets.all(12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Text(
              'No contacts',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: nodes
                .map(
                  (node) => InkWell(
                    onTap: () => _showNodeDetails(node),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 160,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isPrimary
                            ? colorScheme.errorContainer
                            : colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isPrimary
                              ? colorScheme.error
                              : colorScheme.outlineVariant,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 22,
                            color: isPrimary
                                ? colorScheme.onErrorContainer
                                : colorScheme.primary,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            node.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isPrimary
                                  ? colorScheme.onErrorContainer
                                  : colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            node.relation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isPrimary
                                  ? colorScheme.onErrorContainer
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _BranchLinePainter extends CustomPainter {
  const _BranchLinePainter({
    required this.childCount,
    required this.color,
  });

  final int childCount;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final centerX = size.width / 2;
    final midY = size.height / 2;

    // Vertical stem from parent
    canvas.drawLine(Offset(centerX, 0), Offset(centerX, midY), paint);

    if (childCount <= 1) {
      canvas.drawLine(Offset(centerX, midY), Offset(centerX, size.height), paint);
      return;
    }

    final step = size.width / childCount;
    final firstX = step / 2;
    final lastX = size.width - step / 2;

    // Horizontal branch bar
    canvas.drawLine(Offset(firstX, midY), Offset(lastX, midY), paint);

    // Drops to each child node
    for (var i = 0; i < childCount; i++) {
      final x = firstX + (i * step);
      canvas.drawLine(Offset(x, midY), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BranchLinePainter oldDelegate) {
    return oldDelegate.childCount != childCount || oldDelegate.color != color;
  }
}
