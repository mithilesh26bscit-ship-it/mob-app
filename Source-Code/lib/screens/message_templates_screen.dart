import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class EmergencyTemplate {
  const EmergencyTemplate({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.message,
  });

  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final String message;

  EmergencyTemplate copyWith({String? message}) {
    return EmergencyTemplate(
      id: id,
      title: title,
      icon: icon,
      color: color,
      message: message ?? this.message,
    );
  }
}

class MessageTemplatesScreen extends StatefulWidget {
  const MessageTemplatesScreen({super.key});

  @override
  State<MessageTemplatesScreen> createState() => _MessageTemplatesScreenState();
}

class _MessageTemplatesScreenState extends State<MessageTemplatesScreen> {
  List<EmergencyTemplate> _templates = const [
    EmergencyTemplate(
      id: 'medical',
      title: 'Medical Emergency',
      icon: Icons.local_hospital_outlined,
      color: Color(0xFFC62828),
      message:
          'MEDICAL EMERGENCY: I need immediate medical assistance. Please contact emergency services and reach me as soon as possible. Reply to confirm you received this message.',
    ),
    EmergencyTemplate(
      id: 'disaster',
      title: 'Natural Disaster',
      icon: Icons.thunderstorm_outlined,
      color: Color(0xFFEF6C00),
      message:
          'NATURAL DISASTER ALERT: Severe weather/disaster is affecting my area. I am following safety instructions. Please confirm your safety and stay in touch via this communication chain.',
    ),
    EmergencyTemplate(
      id: 'evacuation',
      title: 'Evacuation',
      icon: Icons.directions_run_outlined,
      color: Color(0xFF5E35B1),
      message:
          'EVACUATION NOTICE: We are evacuating our current location for safety. I will share our destination and next update shortly. Please acknowledge this message.',
    ),
    EmergencyTemplate(
      id: 'missing',
      title: 'Missing Person',
      icon: Icons.person_search_outlined,
      color: Color(0xFF0277BD),
      message:
          'MISSING PERSON ALERT: A family/group member cannot be reached at their expected location. Please check if you have heard from them and contact the primary coordinator immediately.',
    ),
    EmergencyTemplate(
      id: 'safety',
      title: 'Family Safety',
      icon: Icons.verified_user_outlined,
      color: Color(0xFF2E7D32),
      message:
          'FAMILY SAFETY CHECK-IN: I am safe and accounted for. Please reply with your current status and confirm that you received and understood this message.',
    ),
  ];

  Future<void> _copyMessage(EmergencyTemplate template) async {
    await Clipboard.setData(ClipboardData(text: template.message));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${template.title}" template copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _sendAlert(EmergencyTemplate template) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sent "${template.title}" alert to your active chain'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _editTemplate(EmergencyTemplate template) {
    final controller = TextEditingController(text: template.message);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Edit ${template.title}'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Message Text',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final updated = controller.text.trim();
              if (updated.isNotEmpty) {
                setState(() {
                  _templates = _templates
                      .map(
                        (t) => t.id == template.id
                            ? t.copyWith(message: updated)
                            : t,
                      )
                      .toList();
                });
              }
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).then((_) => controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Templates'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _templates.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final template = _templates[index];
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
                              template.color.withValues(alpha: 0.14),
                          child: Icon(template.icon, color: template.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            template.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit template',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _editTemplate(template),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      template.message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _copyMessage(template),
                            icon: const Icon(Icons.copy_outlined, size: 18),
                            label: const Text('Copy'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _sendAlert(template),
                            icon: const Icon(Icons.send_outlined, size: 18),
                            label: const Text('Use Template'),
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
