import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'emergency_card_screen.dart';
import 'message_templates_screen.dart';
import 'smart_relay_screen.dart';

class EmergencyActivationScreen extends StatefulWidget {
  const EmergencyActivationScreen({super.key});

  @override
  State<EmergencyActivationScreen> createState() =>
      _EmergencyActivationScreenState();
}

class _EmergencyActivationScreenState extends State<EmergencyActivationScreen> {
  static const _scenarios = <String>[
    'Medical Emergency',
    'Natural Disaster',
    'Evacuation',
    'Missing Person',
    'Family Safety',
  ];

  String _selectedScenario = _scenarios.first;
  bool _isCountingDown = false;
  int _countdown = 3;
  Timer? _timer;

  void _triggerActivation() {
    if (_isCountingDown) {
      _cancelActivation();
      return;
    }

    setState(() {
      _isCountingDown = true;
      _countdown = 3;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdown <= 1) {
        timer.cancel();
        _launchWorkflow();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _cancelActivation() {
    _timer?.cancel();
    setState(() {
      _isCountingDown = false;
      _countdown = 3;
    });
  }

  void _launchWorkflow() {
    setState(() {
      _isCountingDown = false;
      _countdown = 3;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Emergency workflow activated: $_selectedScenario',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SmartRelayScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Activation'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select Emergency Scenario',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _scenarios.map((scenario) {
                  final selected = scenario == _selectedScenario;
                  return ChoiceChip(
                    label: Text(scenario),
                    selected: selected,
                    onSelected: _isCountingDown
                        ? null
                        : (_) => setState(() => _selectedScenario = scenario),
                  );
                }).toList(),
              ),
              const Spacer(),
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _triggerActivation,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isCountingDown
                              ? colorScheme.errorContainer
                              : colorScheme.error,
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.error.withValues(alpha: 0.35),
                              blurRadius: _isCountingDown ? 28 : 18,
                              spreadRadius: _isCountingDown ? 8 : 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isCountingDown
                                  ? Icons.close
                                  : Icons.emergency_share_outlined,
                              size: 52,
                              color: _isCountingDown
                                  ? colorScheme.onErrorContainer
                                  : Colors.white,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isCountingDown ? '$_countdown' : 'ACTIVATE',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _isCountingDown
                                    ? colorScheme.onErrorContainer
                                    : Colors.white,
                              ),
                            ),
                            Text(
                              _isCountingDown
                                  ? 'Tap to cancel'
                                  : 'One-Tap SOS',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: _isCountingDown
                                    ? colorScheme.onErrorContainer
                                    : Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isCountingDown
                          ? 'Starting "$_selectedScenario" workflow in $_countdown second(s)...'
                          : 'Tap once to start your Smart Contact Relay chain.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const EmergencyCardScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.badge_outlined, size: 18),
                      label: const Text('ID Card'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const MessageTemplatesScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.message_outlined, size: 18),
                      label: const Text('Templates'),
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
}
