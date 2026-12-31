import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'communication_tree_screen.dart';

enum RelayStatus {
  pending('Pending', Icons.hourglass_empty),
  active('Contacting Now', Icons.ring_volume_outlined),
  confirmed('Confirmed (Received & Understood)', Icons.check_circle_outline),
  unreachable('Unreachable — Relayed', Icons.forward_to_inbox_outlined);

  const RelayStatus(this.label, this.icon);

  final String label;
  final IconData icon;
}

class SmartRelayScreen extends StatefulWidget {
  const SmartRelayScreen({super.key});

  @override
  State<SmartRelayScreen> createState() => _SmartRelayScreenState();
}

class _SmartRelayScreenState extends State<SmartRelayScreen> {
  static const _defaultTreeKey = 'comm_tree_nodes_v1_family';
  static const int _autoRelaySeconds = 15;

  List<TreeContactNode> _chain = [];
  List<RelayStatus> _statuses = [];
  final List<String> _relayLog = [];

  int _activeIndex = -1;
  int _secondsLeft = _autoRelaySeconds;
  bool _isLoading = true;
  bool _isRunning = false;
  bool _isCompleted = false;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _loadChain();
  }

  Future<void> _loadChain() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_defaultTreeKey);
    List<TreeContactNode> nodes = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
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
          id: 'relay-1',
          name: 'Primary Family Contact',
          phone: '+91 98765 43210',
          relation: 'Family',
          tier: 1,
        ),
        TreeContactNode(
          id: 'relay-2',
          name: 'Secondary Backup Contact',
          phone: '+91 91234 56789',
          relation: 'Neighbor',
          tier: 2,
        ),
        TreeContactNode(
          id: 'relay-3',
          name: 'Community Coordinator',
          phone: '+91 90000 11111',
          relation: 'Community',
          tier: 3,
        ),
      ];
    }

    nodes.sort((a, b) => a.tier.compareTo(b.tier));

    if (!mounted) return;
    setState(() {
      _chain = nodes;
      _statuses = List.filled(nodes.length, RelayStatus.pending);
      _isLoading = false;
    });
  }

  void _startRelay() {
    if (_chain.isEmpty) return;
    _countdownTimer?.cancel();
    setState(() {
      _statuses = List.filled(_chain.length, RelayStatus.pending);
      _relayLog.clear();
      _activeIndex = 0;
      _statuses[0] = RelayStatus.active;
      _isRunning = true;
      _isCompleted = false;
      _secondsLeft = _autoRelaySeconds;
      _addLog('Relay started — contacting ${_chain[0].name} (Tier ${_chain[0].tier}).');
    });
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        _escalateToNext(autoTriggered: true);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _confirmActiveContact() {
    if (!_isRunning || _activeIndex < 0) return;
    final contact = _chain[_activeIndex];
    bool received = true;
    bool understood = false;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          icon: const Icon(Icons.mark_email_read_outlined),
          title: Text('Confirm for ${contact.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: received,
                onChanged: (v) => setDialogState(() => received = v ?? false),
                title: const Text('Received emergency message'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: understood,
                onChanged: (v) => setDialogState(() => understood = v ?? false),
                title: const Text('Understood message & next steps'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: (received && understood)
                  ? () {
                      Navigator.of(dialogContext).pop();
                      _countdownTimer?.cancel();
                      setState(() {
                        _statuses[_activeIndex] = RelayStatus.confirmed;
                        _isRunning = false;
                        _isCompleted = true;
                        _addLog(
                          'Confirmed: ${contact.name} received and understood the emergency message.',
                        );
                      });
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${contact.name} confirmed message received & understood',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  : null,
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
  }

  void _escalateToNext({bool autoTriggered = false}) {
    if (!_isRunning || _activeIndex < 0) return;
    _countdownTimer?.cancel();

    final current = _chain[_activeIndex];
    final reason =
        autoTriggered ? 'No confirmation in time' : 'Marked unreachable';

    setState(() {
      _statuses[_activeIndex] = RelayStatus.unreachable;
      _addLog('$reason for ${current.name}.');

      if (_activeIndex + 1 < _chain.length) {
        _activeIndex++;
        _statuses[_activeIndex] = RelayStatus.active;
        _secondsLeft = _autoRelaySeconds;
        final next = _chain[_activeIndex];
        _addLog(
          'Auto-relaying to ${next.name} (Tier ${next.tier}) — ${next.phone}.',
        );
        _startTimer();
      } else {
        _isRunning = false;
        _isCompleted = true;
        _addLog('All contacts in the relay chain were notified.');
      }
    });
  }

  void _resetRelay() {
    _countdownTimer?.cancel();
    setState(() {
      _statuses = List.filled(_chain.length, RelayStatus.pending);
      _relayLog.clear();
      _activeIndex = -1;
      _secondsLeft = _autoRelaySeconds;
      _isRunning = false;
      _isCompleted = false;
    });
  }

  void _addLog(String message) {
    final now = TimeOfDay.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _relayLog.insert(0, '[$hh:$mm] $message');
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Contact Relay'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: _isRunning
                        ? colorScheme.errorContainer
                        : colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _isRunning
                                    ? Icons.timer_outlined
                                    : Icons.sync_alt_outlined,
                                color: _isRunning
                                    ? colorScheme.onErrorContainer
                                    : colorScheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _isRunning
                                      ? 'Auto-relay in ${_secondsLeft}s if unconfirmed'
                                      : _isCompleted
                                          ? 'Relay chain finished'
                                          : 'Smart Contact Relay Ready',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _isRunning
                                        ? colorScheme.onErrorContainer
                                        : colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'If the active contact cannot confirm communication, the app automatically guides the next assigned contact in your hierarchy.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: _isRunning
                                  ? colorScheme.onErrorContainer
                                  : colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (!_isRunning)
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: _startRelay,
                                    icon: const Icon(Icons.play_arrow),
                                    label: Text(
                                      _isCompleted
                                          ? 'Restart Relay'
                                          : 'Start Relay',
                                    ),
                                  ),
                                ),
                              if (_isRunning || _isCompleted) ...[
                                if (!_isRunning) const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: _resetRelay,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Reset'),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'RELAY CHAIN',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(_chain.length, (index) {
                    final node = _chain[index];
                    final status = _statuses[index];
                    final isActive = status == RelayStatus.active;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        color: isActive
                            ? colorScheme.secondaryContainer
                            : colorScheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: isActive
                              ? BorderSide(
                                  color: colorScheme.primary,
                                  width: 2,
                                )
                              : BorderSide.none,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: status ==
                                            RelayStatus.confirmed
                                        ? Colors.green.shade100
                                        : status == RelayStatus.unreachable
                                            ? colorScheme.errorContainer
                                            : colorScheme.primaryContainer,
                                    child: Icon(
                                      status.icon,
                                      size: 20,
                                      color: status == RelayStatus.confirmed
                                          ? Colors.green.shade800
                                          : status == RelayStatus.unreachable
                                              ? colorScheme.onErrorContainer
                                              : colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          node.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Tier ${node.tier} • ${node.relation} • ${node.phone}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          status.label,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: isActive
                                                ? colorScheme.primary
                                                : colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (isActive) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: _confirmActiveContact,
                                        icon: const Icon(
                                          Icons.check_circle_outline,
                                        ),
                                        label: const Text('Confirm'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _escalateToNext(),
                                        icon: const Icon(Icons.skip_next),
                                        label: const Text('Relay Next'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (_relayLog.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'RELAY LOG',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      color: colorScheme.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _relayLog
                              .map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text(
                                    entry,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                              )
                              .toList(),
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
