import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_paths_screen.dart';
import 'bottleneck_detection_screen.dart';
import 'communication_drill_screen.dart';
import 'communication_status_screen.dart';
import 'community_coordination_screen.dart';
import 'communication_tree_screen.dart';
import 'contacts_screen.dart';
import 'emergency_activation_screen.dart';
import 'emergency_broadcast_screen.dart';
import 'emergency_card_screen.dart';
import 'emergency_quiz_screen.dart';
import 'escalation_rules_screen.dart';
import 'family_network_screen.dart';
import 'message_templates_screen.dart';
import 'readiness_checklist_screen.dart';
import 'readiness_score_screen.dart';
import 'smart_relay_screen.dart';
import 'training_academy_screen.dart';
import 'unreachable_simulator_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _savedNameKey = 'auth_saved_name';
  static const _savedEmailKey = 'auth_saved_email';
  static const _savedMobileKey = 'auth_saved_mobile';
  static const _savedRoleKey = 'auth_saved_role';
  static const _avatarIndexKey = 'profile_avatar_index';
  static const _emergencyNameKey = 'profile_emergency_name';
  static const _emergencyPhoneKey = 'profile_emergency_phone';
  static const _emergencyRelationKey = 'profile_emergency_relation';
  static const _bloodGroupKey = 'profile_blood_group';
  static const _medicalNotesKey = 'profile_medical_notes';
  static const _preferredChannelsKey = 'profile_preferred_channels';
  static const _availabilityKey = 'profile_availability';
  static const _availabilityNoteKey = 'profile_availability_note';

  static const _channelOptions = <({String id, String label, IconData icon})>[
    (id: 'call', label: 'Phone Call', icon: Icons.call_outlined),
    (id: 'sms', label: 'SMS', icon: Icons.sms_outlined),
    (id: 'email', label: 'Email', icon: Icons.email_outlined),
    (id: 'whatsapp', label: 'WhatsApp', icon: Icons.chat_outlined),
    (id: 'app', label: 'In-App Alert', icon: Icons.notifications_outlined),
  ];

  static const _availabilityOptions = <String>[
    'Available 24/7',
    'Daytime (8 AM – 8 PM)',
    'Work Hours (9 AM – 5 PM)',
    'Evenings & Weekends',
    'Emergencies Only',
  ];

  static const _avatarOptions = <({IconData icon, Color color, String label})>[
    (icon: Icons.person, color: Color(0xFF177B86), label: 'Teal'),
    (icon: Icons.water_drop, color: Color(0xFF0277BD), label: 'Ocean'),
    (icon: Icons.eco, color: Color(0xFF2E7D32), label: 'Forest'),
    (icon: Icons.wb_sunny, color: Color(0xFFEF6C00), label: 'Amber'),
    (icon: Icons.shield, color: Color(0xFF5E35B1), label: 'Indigo'),
    (icon: Icons.favorite, color: Color(0xFFC62828), label: 'Coral'),
  ];

  static const _bloodGroups = <String>[
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _emergencyRelationController = TextEditingController();
  final _medicalNotesController = TextEditingController();
  final _availabilityNoteController = TextEditingController();

  String _role = 'Individual';
  int _avatarIndex = 0;
  String? _bloodGroup;
  Set<String> _preferredChannels = {'call', 'sms'};
  String _availability = 'Available 24/7';
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameController.text = prefs.getString(_savedNameKey) ?? '';
      _emailController.text = prefs.getString(_savedEmailKey) ?? '';
      _mobileController.text = prefs.getString(_savedMobileKey) ?? '';
      _role = prefs.getString(_savedRoleKey) ?? 'Individual';
      _avatarIndex = (prefs.getInt(_avatarIndexKey) ?? 0)
          .clamp(0, _avatarOptions.length - 1);
      _emergencyNameController.text =
          prefs.getString(_emergencyNameKey) ?? '';
      _emergencyPhoneController.text =
          prefs.getString(_emergencyPhoneKey) ?? '';
      _emergencyRelationController.text =
          prefs.getString(_emergencyRelationKey) ?? '';
      _bloodGroup = prefs.getString(_bloodGroupKey);
      _medicalNotesController.text = prefs.getString(_medicalNotesKey) ?? '';
      final savedChannels = prefs.getStringList(_preferredChannelsKey);
      if (savedChannels != null && savedChannels.isNotEmpty) {
        _preferredChannels = savedChannels.toSet();
      }
      _availability =
          prefs.getString(_availabilityKey) ?? _availabilityOptions.first;
      _availabilityNoteController.text =
          prefs.getString(_availabilityNoteKey) ?? '';
      _isLoading = false;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedNameKey, _nameController.text.trim());
    await prefs.setString(_savedEmailKey, _emailController.text.trim());
    await prefs.setString(_savedMobileKey, _mobileController.text.trim());
    await prefs.setInt(_avatarIndexKey, _avatarIndex);
    await prefs.setString(
      _emergencyNameKey,
      _emergencyNameController.text.trim(),
    );
    await prefs.setString(
      _emergencyPhoneKey,
      _emergencyPhoneController.text.trim(),
    );
    await prefs.setString(
      _emergencyRelationKey,
      _emergencyRelationController.text.trim(),
    );
    if (_bloodGroup != null) {
      await prefs.setString(_bloodGroupKey, _bloodGroup!);
    } else {
      await prefs.remove(_bloodGroupKey);
    }
    await prefs.setString(
      _medicalNotesKey,
      _medicalNotesController.text.trim(),
    );
    await prefs.setStringList(
      _preferredChannelsKey,
      _preferredChannels.toList(),
    );
    await prefs.setString(_availabilityKey, _availability);
    await prefs.setString(
      _availabilityNoteKey,
      _availabilityNoteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAvatarPicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose Profile Picture',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: List.generate(_avatarOptions.length, (index) {
                    final option = _avatarOptions[index];
                    final isSelected = index == _avatarIndex;
                    return InkWell(
                      onTap: () {
                        setState(() => _avatarIndex = index);
                        Navigator.of(sheetContext).pop();
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 72,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(sheetContext).colorScheme.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: option.color,
                              child: Icon(option.icon, color: Colors.white),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              option.label,
                              style: Theme.of(sheetContext).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Please enter your email address';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value, {bool required = false}) {
    final mobile = value?.trim().replaceAll(RegExp(r'[\s\-()]'), '') ?? '';
    if (mobile.isEmpty) {
      return required ? 'Please enter your mobile number' : null;
    }
    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(mobile)) {
      return 'Enter a valid number (10-15 digits)';
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _emergencyRelationController.dispose();
    _medicalNotesController.dispose();
    _availabilityNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final avatar = _avatarOptions[_avatarIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Profile Header Card
                      Card(
                        color: colorScheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  CircleAvatar(
                                    radius: 44,
                                    backgroundColor: avatar.color,
                                    child: Icon(
                                      avatar.icon,
                                      size: 44,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Material(
                                    color: colorScheme.primary,
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: _showAvatarPicker,
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Icon(
                                          Icons.camera_alt_outlined,
                                          size: 18,
                                          color: colorScheme.onPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _nameController.text.trim().isEmpty
                                    ? 'Your Name'
                                    : _nameController.text.trim(),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Chip(
                                avatar: const Icon(
                                  Icons.badge_outlined,
                                  size: 16,
                                ),
                                label: Text(_role),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Personal Details Card
                      Card(
                        color: colorScheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Personal Details',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Full Name',
                                  prefixIcon: Icon(Icons.person_outline),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if ((value?.trim() ?? '').isEmpty) {
                                    return 'Please enter your full name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Email Address',
                                  prefixIcon: Icon(Icons.email_outlined),
                                  border: OutlineInputBorder(),
                                ),
                                validator: _validateEmail,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _mobileController,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Mobile Number',
                                  prefixIcon: Icon(Icons.phone_outlined),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) =>
                                    _validatePhone(value, required: true),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Emergency Information Card
                      Card(
                        color: colorScheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.emergency_outlined,
                                    color: colorScheme.error,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Emergency Information',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _emergencyNameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Emergency Contact Name',
                                  prefixIcon: Icon(Icons.contact_emergency_outlined),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _emergencyPhoneController,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Emergency Contact Phone',
                                  prefixIcon: Icon(Icons.phone_in_talk_outlined),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) => _validatePhone(value),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _emergencyRelationController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Relationship',
                                  hintText: 'e.g., Spouse, Parent, Sibling',
                                  prefixIcon: Icon(Icons.group_outlined),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                initialValue: _bloodGroup,
                                decoration: const InputDecoration(
                                  labelText: 'Blood Group',
                                  prefixIcon: Icon(Icons.bloodtype_outlined),
                                  border: OutlineInputBorder(),
                                ),
                                items: _bloodGroups
                                    .map(
                                      (group) => DropdownMenuItem<String>(
                                        value: group,
                                        child: Text(group),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  setState(() => _bloodGroup = value);
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _medicalNotesController,
                                maxLines: 3,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Medical Notes / Allergies',
                                  hintText:
                                      'Optional notes for emergency responders',
                                  prefixIcon:
                                      Icon(Icons.medical_information_outlined),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Contact Availability Card
                      Card(
                        color: colorScheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_outlined,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Contact Availability',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Preferred Communication Channels',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: _channelOptions.map((channel) {
                                  final selected =
                                      _preferredChannels.contains(channel.id);
                                  return FilterChip(
                                    avatar: Icon(channel.icon, size: 16),
                                    label: Text(channel.label),
                                    selected: selected,
                                    onSelected: (isSelected) {
                                      setState(() {
                                        if (isSelected) {
                                          _preferredChannels.add(channel.id);
                                        } else {
                                          _preferredChannels.remove(channel.id);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                initialValue: _availability,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'General Availability',
                                  prefixIcon: Icon(Icons.access_time_outlined),
                                  border: OutlineInputBorder(),
                                ),
                                items: _availabilityOptions
                                    .map(
                                      (option) => DropdownMenuItem<String>(
                                        value: option,
                                        child: Text(option),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _availability = value);
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _availabilityNoteController,
                                maxLines: 2,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Availability Note (Optional)',
                                  hintText:
                                      'e.g., Text preferred during meetings',
                                  prefixIcon: Icon(Icons.note_outlined),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _isSaving ? null : _saveProfile,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: const Text('Save Changes'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const EmergencyCardScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.badge_outlined),
                        label: const Text('View Emergency ID Card'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CommunicationTreeScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.account_tree_outlined),
                        label: const Text('Communication Tree Builder'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ContactsScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.contacts_outlined),
                        label: const Text('Manage Emergency Contacts'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const FamilyNetworkScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.family_restroom_outlined),
                        label: const Text('Family Network'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SmartRelayScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.sync_alt_outlined),
                        label: const Text('Smart Contact Relay'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CommunicationStatusScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.dashboard_outlined),
                        label: const Text('Communication Status Dashboard'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const MessageTemplatesScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.message_outlined),
                        label: const Text('Emergency Message Templates'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const EmergencyBroadcastScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.campaign_outlined),
                        label: const Text('Emergency Broadcast'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const EscalationRulesScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.alt_route_outlined),
                        label: const Text('No-Response Escalation Rules'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const BottleneckDetectionScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.troubleshoot_outlined),
                        label: const Text('Bottleneck Detection'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const BackupPathsScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.add_road_outlined),
                        label: const Text('Backup Communication Paths'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CommunicationDrillScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.science_outlined),
                        label: const Text('Communication Drill Practice'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ReadinessScoreScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.shield_outlined),
                        label: const Text('Family Readiness Score'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ReadinessChecklistScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.checklist_outlined),
                        label: const Text('Emergency Readiness Checklist'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const UnreachableSimulatorScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.signal_wifi_off_outlined),
                        label: const Text('Unreachable Contact Simulator'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const EmergencyQuizScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.quiz_outlined),
                        label: const Text('Emergency Knowledge Quiz'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const TrainingAcademyScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.school_outlined),
                        label: const Text('Communication Training Academy'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const CommunityCoordinationScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.hub_outlined),
                        label: const Text('Community Coordination Hub'),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const EmergencyActivationScreen(),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: colorScheme.error,
                          foregroundColor: colorScheme.onError,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        icon: const Icon(Icons.emergency_share_outlined),
                        label: const Text('One-Tap Emergency Activation'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
