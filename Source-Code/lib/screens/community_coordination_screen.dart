import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'community_tree_screen.dart';
import 'meeting_points_screen.dart';
import 'organization_network_screen.dart';
import 'school_network_screen.dart';

enum AlertPriority {
  critical('Critical', Color(0xFFC62828), Icons.priority_high),
  high('High', Color(0xFFEF6C00), Icons.warning_amber_rounded),
  advisory('Advisory', Color(0xFF0277BD), Icons.info_outline);

  const AlertPriority(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;
}

class _CoordinationItem {
  const _CoordinationItem({
    required this.title,
    required this.zone,
    required this.priority,
    required this.detail,
  });

  final String title;
  final String zone;
  final AlertPriority priority;
  final String detail;
}

class CommunityCoordinationScreen extends StatefulWidget {
  const CommunityCoordinationScreen({super.key});

  @override
  State<CommunityCoordinationScreen> createState() =>
      _CommunityCoordinationScreenState();
}

class _CommunityCoordinationScreenState
    extends State<CommunityCoordinationScreen> {
  static const _volunteerKey = 'community_volunteer_available';

  bool _volunteerAvailable = false;
  AlertPriority? _filterPriority;

  static const _items = <_CoordinationItem>[
    _CoordinationItem(
      title: 'Medical Aid Needed — Elderly Resident',
      zone: 'Sector A • Block 2',
      priority: AlertPriority.critical,
      detail: 'Primary contact unconfirmed. Secondary responder en route.',
    ),
    _CoordinationItem(
      title: 'Waterlogging on Main Access Road',
      zone: 'Sector B • Gate 3',
      priority: AlertPriority.high,
      detail: 'Use alternate north route for evacuation and supply delivery.',
    ),
    _CoordinationItem(
      title: 'Community Shelter Open',
      zone: 'Civic Hall • Zone C',
      priority: AlertPriority.advisory,
      detail: 'Backup power, drinking water, and charging station available.',
    ),
    _CoordinationItem(
      title: 'Charging & Radio Check-in Point',
      zone: 'School Auditorium • Zone A',
      priority: AlertPriority.advisory,
      detail: 'Hourly status roll-call for family coordinators.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _volunteerAvailable = prefs.getBool(_volunteerKey) ?? false;
    });
  }

  Future<void> _toggleVolunteer(bool value) async {
    setState(() => _volunteerAvailable = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_volunteerKey, value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'You are now listed as an available community responder.'
              : 'Community responder status set to unavailable.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final filtered = _items
        .where((i) => _filterPriority == null || i.priority == _filterPriority)
        .toList()
      ..sort((a, b) => a.priority.index.compareTo(b.priority.index));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Coordination'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: _volunteerAvailable
                  ? Colors.green.shade50
                  : colorScheme.surfaceContainerLow,
              child: SwitchListTile(
                value: _volunteerAvailable,
                onChanged: _toggleVolunteer,
                secondary: Icon(
                  Icons.volunteer_activism_outlined,
                  color: _volunteerAvailable
                      ? Colors.green.shade700
                      : colorScheme.primary,
                ),
                title: const Text(
                  'Available as Community Responder',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  _volunteerAvailable
                      ? 'Coordinators can assign you to nearby check-ins.'
                      : 'Toggle on to assist your neighborhood during alerts.',
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CommunityTreeScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.groups_outlined),
              label: const Text('Manage Community Household Tree'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SchoolNetworkScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.school_outlined),
              label: const Text('School Emergency Network'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const OrganizationNetworkScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.corporate_fare_outlined),
              label: const Text('Organization Emergency Network'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MeetingPointsScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.location_on_outlined),
              label: const Text('Emergency Meeting Points'),
            ),
            const SizedBox(height: 16),
            Text(
              'PRIORITY FEED',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: _filterPriority == null,
                      onSelected: (_) =>
                          setState(() => _filterPriority = null),
                    ),
                  ),
                  ...AlertPriority.values.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: Icon(p.icon, size: 16, color: p.color),
                        label: Text(p.label),
                        selected: _filterPriority == p,
                        onSelected: (selected) => setState(
                          () => _filterPriority = selected ? p : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...filtered.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: colorScheme.surfaceContainerLow,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          item.priority.color.withValues(alpha: 0.14),
                      child: Icon(
                        item.priority.icon,
                        color: item.priority.color,
                      ),
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          '${item.priority.label} • ${item.zone}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: item.priority.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(item.detail),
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
