import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmergencyCardScreen extends StatefulWidget {
  const EmergencyCardScreen({super.key});

  @override
  State<EmergencyCardScreen> createState() => _EmergencyCardScreenState();
}

class _EmergencyCardScreenState extends State<EmergencyCardScreen> {
  static const _savedNameKey = 'auth_saved_name';
  static const _savedEmailKey = 'auth_saved_email';
  static const _savedMobileKey = 'auth_saved_mobile';
  static const _savedRoleKey = 'auth_saved_role';
  static const _emergencyNameKey = 'profile_emergency_name';
  static const _emergencyPhoneKey = 'profile_emergency_phone';
  static const _emergencyRelationKey = 'profile_emergency_relation';
  static const _bloodGroupKey = 'profile_blood_group';
  static const _medicalNotesKey = 'profile_medical_notes';

  bool _isLoading = true;
  String _name = '';
  String _email = '';
  String _mobile = '';
  String _role = 'Individual';
  String _emergencyName = '';
  String _emergencyPhone = '';
  String _emergencyRelation = '';
  String? _bloodGroup;
  String _medicalNotes = '';

  @override
  void initState() {
    super.initState();
    _loadCardData();
  }

  Future<void> _loadCardData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name = prefs.getString(_savedNameKey)?.trim() ?? '';
      _email = prefs.getString(_savedEmailKey)?.trim() ?? '';
      _mobile = prefs.getString(_savedMobileKey)?.trim() ?? '';
      _role = prefs.getString(_savedRoleKey)?.trim() ?? 'Individual';
      _emergencyName = prefs.getString(_emergencyNameKey)?.trim() ?? '';
      _emergencyPhone = prefs.getString(_emergencyPhoneKey)?.trim() ?? '';
      _emergencyRelation = prefs.getString(_emergencyRelationKey)?.trim() ?? '';
      _bloodGroup = prefs.getString(_bloodGroupKey)?.trim();
      _medicalNotes = prefs.getString(_medicalNotesKey)?.trim() ?? '';
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency ID Card'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide(
                          color: colorScheme.error.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Emergency Header Banner
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            color: colorScheme.error,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.medical_services_outlined,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'EMERGENCY IDENTITY CARD',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.1,
                                        ),
                                      ),
                                      Text(
                                        'RainWater Safety Profile',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_bloodGroup != null &&
                                    _bloodGroup!.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _bloodGroup!,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        color: colorScheme.error,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // Card Body
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _name.isEmpty ? 'Name not set' : _name,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Chip(
                                  avatar: const Icon(
                                    Icons.badge_outlined,
                                    size: 16,
                                  ),
                                  label: Text(_role),
                                ),
                                const Divider(height: 28),

                                Text(
                                  'EMERGENCY CONTACT',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.error,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _InfoRow(
                                  icon: Icons.contact_emergency_outlined,
                                  label: 'Contact Name',
                                  value: _emergencyName.isEmpty
                                      ? 'Not provided'
                                      : _emergencyRelation.isEmpty
                                          ? _emergencyName
                                          : '$_emergencyName ($_emergencyRelation)',
                                ),
                                const SizedBox(height: 10),
                                _InfoRow(
                                  icon: Icons.phone_in_talk_outlined,
                                  label: 'Emergency Phone',
                                  value: _emergencyPhone.isEmpty
                                      ? 'Not provided'
                                      : _emergencyPhone,
                                ),
                                const Divider(height: 28),

                                Text(
                                  'ESSENTIAL INFORMATION',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _InfoRow(
                                  icon: Icons.phone_outlined,
                                  label: 'Personal Mobile',
                                  value: _mobile.isEmpty
                                      ? 'Not provided'
                                      : _mobile,
                                ),
                                const SizedBox(height: 10),
                                _InfoRow(
                                  icon: Icons.email_outlined,
                                  label: 'Email',
                                  value:
                                      _email.isEmpty ? 'Not provided' : _email,
                                ),
                                if (_bloodGroup != null &&
                                    _bloodGroup!.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  _InfoRow(
                                    icon: Icons.bloodtype_outlined,
                                    label: 'Blood Group',
                                    value: _bloodGroup!,
                                  ),
                                ],
                                const SizedBox(height: 10),
                                _InfoRow(
                                  icon: Icons.medical_information_outlined,
                                  label: 'Medical Notes / Allergies',
                                  value: _medicalNotes.isEmpty
                                      ? 'None listed'
                                      : _medicalNotes,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
