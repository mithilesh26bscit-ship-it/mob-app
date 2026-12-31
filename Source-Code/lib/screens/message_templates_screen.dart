import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum MessageLanguage {
  english('English'),
  tamil('தமிழ் (Tamil)'),
  hindi('हिन्दी (Hindi)'),
  spanish('Español (Spanish)');

  const MessageLanguage(this.label);

  final String label;
}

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
  MessageLanguage _selectedLanguage = MessageLanguage.english;

  static const _localizedMessages = <MessageLanguage, Map<String, String>>{
    MessageLanguage.tamil: {
      'medical':
          'மருத்துவ அவசரநிலை: எனக்கு உடனடி மருத்துவ உதவி தேவை. தயவுசெய்து அவசர சேவைகளைத் தொடர்பு கொண்டு இந்தச் செய்தியைப் பெற்றதை உறுதிப்படுத்தவும்.',
      'disaster':
          'இயற்கை பேரிடர் எச்சரிக்கை: எனது பகுதியில் கடுமையான வானிலை/பேரிடர் நிலவுகிறது. நான் பாதுகாப்பு வழிமுறைகளைப் பின்பற்றுகிறேன்.',
      'evacuation':
          'வெளியேற்ற அறிவிப்பு: பாதுகாப்பிற்காக நாங்கள் தற்போதுள்ள இடத்தை விட்டு வெளியேறுகிறோம். தயவுசெய்து இதை உறுதிப்படுத்தவும்.',
      'missing':
          'காணாமல் போன நபர் எச்சரிக்கை: குடும்ப/குழு உறுப்பினரை தொடர்பு கொள்ள முடியவில்லை. தகவல் தெரிந்தால் உடனடியாகத் தெரிவிக்கவும்.',
      'safety':
          'குடும்ப பாதுகாப்பு தகவல்: நான் பாதுகாப்பாக உள்ளேன். உங்கள் நிலையை உறுதிப்படுத்திப் பதில் அனுப்பவும்.',
    },
    MessageLanguage.hindi: {
      'medical':
          'चिकित्सा आपातकाल: मुझे तुरंत चिकित्सा सहायता की आवश्यकता है। कृपया आपातकालीन सेवाओं से संपर्क करें और इस संदेश की पुष्टि करें।',
      'disaster':
          'प्राकृतिक आपदा चेतावनी: मेरे क्षेत्र में गंभीर मौसम/आपदा है। मैं सुरक्षा निर्देशों का पालन कर रहा/रही हूँ।',
      'evacuation':
          'निकासी सूचना: हम सुरक्षा के लिए वर्तमान स्थान से निकल रहे हैं। कृपया इस संदेश को स्वीकार करें।',
      'missing':
          'लापता व्यक्ति चेतावनी: एक सदस्य से संपर्क नहीं हो पा रहा है। कोई जानकारी मिलने पर तुरंत सूचित करें।',
      'safety':
          'परिवार सुरक्षा जांच: मैं सुरक्षित हूँ। कृपया अपनी स्थिति बताकर इस संदेश की पुष्टि करें।',
    },
    MessageLanguage.spanish: {
      'medical':
          'EMERGENCIA MÉDICA: Necesito asistencia médica inmediata. Por favor contacte a los servicios de emergencia y confirme este mensaje.',
      'disaster':
          'ALERTA DE DESASTRE NATURAL: Condiciones severas afectan mi área. Estoy siguiendo las instrucciones de seguridad.',
      'evacuation':
          'AVISO DE EVACUACIÓN: Estamos evacuando nuestra ubicación actual por seguridad. Por favor confirme este mensaje.',
      'missing':
          'ALERTA DE PERSONA DESAPARECIDA: No podemos localizar a un miembro del grupo. Avise de inmediato si tiene información.',
      'safety':
          'VERIFICACIÓN DE SEGURIDAD FAMILIAR: Estoy a salvo. Por favor responda confirmando que recibió y entendió este mensaje.',
    },
  };

  String _messageFor(EmergencyTemplate template) {
    if (_selectedLanguage == MessageLanguage.english) {
      return template.message;
    }
    return _localizedMessages[_selectedLanguage]?[template.id] ??
        template.message;
  }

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
    await Clipboard.setData(ClipboardData(text: _messageFor(template)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${template.title}" (${_selectedLanguage.label}) copied to clipboard',
        ),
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
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                children: MessageLanguage.values.map((lang) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(lang.label),
                      selected: _selectedLanguage == lang,
                      onSelected: (_) =>
                          setState(() => _selectedLanguage = lang),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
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
                                child:
                                    Icon(template.icon, color: template.color),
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
                            _messageFor(template),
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
                                  icon:
                                      const Icon(Icons.copy_outlined, size: 18),
                                  label: const Text('Copy'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () => _sendAlert(template),
                                  icon:
                                      const Icon(Icons.send_outlined, size: 18),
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
          ],
        ),
      ),
    );
  }
}
