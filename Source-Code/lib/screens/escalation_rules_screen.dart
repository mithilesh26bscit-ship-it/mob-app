import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EscalationRulesScreen extends StatefulWidget {
  const EscalationRulesScreen({super.key});

  @override
  State<EscalationRulesScreen> createState() => _EscalationRulesScreenState();
}

class _EscalationRulesScreenState extends State<EscalationRulesScreen> {
  static const _enabledKey = 'escalation_enabled';
  static const _timeoutSecondsKey = 'escalation_timeout_seconds';
  static const _maxRetriesKey = 'escalation_max_retries';
  static const _strategyKey = 'escalation_strategy';
  static const _smsFallbackKey = 'escalation_sms_fallback';

  static const _timeoutOptions = <int>[15, 30, 60, 120, 300];
  static const _strategyOptions = <String>[
    'Escalate to Next Tier (1 → 2 → 3)',
    'Notify Backup & Community Simultaneously',
    'Alert Family Coordinator Immediately',
  ];

  bool _isLoading = true;
  bool _enabled = true;
  int _timeoutSeconds = 30;
  int _maxRetries = 2;
  String _strategy = _strategyOptions.first;
  bool _smsFallback = true;

  @override
  void initState() {
    super.initState();
    _loadRules();
  }

  Future<void> _loadRules() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _enabled = prefs.getBool(_enabledKey) ?? true;
      _timeoutSeconds = prefs.getInt(_timeoutSecondsKey) ?? 30;
      _maxRetries = (prefs.getInt(_maxRetriesKey) ?? 2).clamp(1, 3);
      _strategy = prefs.getString(_strategyKey) ?? _strategyOptions.first;
      _smsFallback = prefs.getBool(_smsFallbackKey) ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveRules() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, _enabled);
    await prefs.setInt(_timeoutSecondsKey, _timeoutSeconds);
    await prefs.setInt(_maxRetriesKey, _maxRetries);
    await prefs.setString(_strategyKey, _strategy);
    await prefs.setBool(_smsFallbackKey, _smsFallback);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No-response escalation rules saved'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatTimeout(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    return '${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Escalation Rules'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: colorScheme.surfaceContainerLow,
                    child: SwitchListTile(
                      value: _enabled,
                      onChanged: (v) => setState(() => _enabled = v),
                      secondary: Icon(
                        Icons.notification_important_outlined,
                        color: _enabled
                            ? colorScheme.primary
                            : colorScheme.outline,
                      ),
                      title: const Text(
                        'Enable Auto-Escalation',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text(
                        'Automatically escalate when an assigned contact fails to acknowledge.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Response Timeout',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Time to wait before escalating to the next contact.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _timeoutOptions.map((seconds) {
                              return ChoiceChip(
                                label: Text(_formatTimeout(seconds)),
                                selected: _timeoutSeconds == seconds,
                                onSelected: _enabled
                                    ? (_) => setState(
                                          () => _timeoutSeconds = seconds,
                                        )
                                    : null,
                              );
                            }).toList(),
                          ),
                          const Divider(height: 28),
                          Text(
                            'Max Retry Attempts: $_maxRetries',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Slider(
                            value: _maxRetries.toDouble(),
                            min: 1,
                            max: 3,
                            divisions: 2,
                            label: '$_maxRetries',
                            onChanged: _enabled
                                ? (v) => setState(() => _maxRetries = v.round())
                                : null,
                          ),
                          const Divider(height: 24),
                          DropdownButtonFormField<String>(
                            initialValue: _strategy,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Escalation Strategy',
                              prefixIcon: Icon(Icons.alt_route_outlined),
                              border: OutlineInputBorder(),
                            ),
                            items: _strategyOptions
                                .map(
                                  (option) => DropdownMenuItem<String>(
                                    value: option,
                                    child: Text(option),
                                  ),
                                )
                                .toList(),
                            onChanged: _enabled
                                ? (v) {
                                    if (v != null) {
                                      setState(() => _strategy = v);
                                    }
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: colorScheme.surfaceContainerLow,
                    child: SwitchListTile(
                      value: _smsFallback,
                      onChanged: _enabled
                          ? (v) => setState(() => _smsFallback = v)
                          : null,
                      secondary: const Icon(Icons.sms_outlined),
                      title: const Text('SMS Channel Fallback'),
                      subtitle: const Text(
                        'Send an SMS alert if the in-app notification is not acknowledged.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saveRules,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Escalation Rules'),
                  ),
                ],
              ),
            ),
    );
  }
}
