import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _QuizQuestion {
  const _QuizQuestion({
    required this.topic,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String topic;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class EmergencyQuizScreen extends StatefulWidget {
  const EmergencyQuizScreen({super.key});

  @override
  State<EmergencyQuizScreen> createState() => _EmergencyQuizScreenState();
}

class _EmergencyQuizScreenState extends State<EmergencyQuizScreen> {
  static const _bestScoreKey = 'quiz_best_score_pct';

  static const _questions = <_QuizQuestion>[
    _QuizQuestion(
      topic: 'Communication Protocol',
      question:
          'What should you do if a Tier 1 primary contact does not acknowledge an emergency alert in time?',
      options: [
        'Wait indefinitely for a reply',
        'Escalate automatically to the next backup contact',
        'Delete the alert from the log',
        'Disable notifications',
      ],
      correctIndex: 1,
      explanation:
          'Smart Contact Relay escalates to the next assigned contact so the chain is never broken.',
    ),
    _QuizQuestion(
      topic: 'Communication Protocol',
      question:
          'Which two confirmations make an emergency message acknowledgement complete?',
      options: [
        'Opened and Liked',
        'Received and Understood',
        'Forwarded and Archived',
        'Saved and Printed',
      ],
      correctIndex: 1,
      explanation:
          'Confirming both receipt and understanding ensures the recipient knows what action to take.',
    ),
    _QuizQuestion(
      topic: 'Emergency Coordination',
      question:
          'Who should distribute a common emergency broadcast to multiple selected groups?',
      options: [
        'Any unregistered guest',
        'An authorized coordinator',
        'Only automated spam filters',
        'Nobody during an emergency',
      ],
      correctIndex: 1,
      explanation:
          'Restricting broadcasts to authorized coordinators prevents conflicting or inaccurate instructions.',
    ),
    _QuizQuestion(
      topic: 'Emergency Coordination',
      question:
          'What indicates a single point of failure in a communication tree tier?',
      options: [
        'Having 3 backup contacts',
        'Having only 1 contact in that tier',
        'Having SMS fallback enabled',
        'Completing a practice drill',
      ],
      correctIndex: 1,
      explanation:
          'A tier with only one contact can interrupt the entire chain if that person is unavailable.',
    ),
    _QuizQuestion(
      topic: 'Preparedness Practice',
      question:
          'Which information is most useful on a digital Emergency Identity Card?',
      options: [
        'Favorite movies',
        'Name, optional blood group, emergency contact & medical notes',
        'Old passwords',
        'Social media follower count',
      ],
      correctIndex: 1,
      explanation:
          'Essential identity and contact details help responders act quickly in an emergency.',
    ),
    _QuizQuestion(
      topic: 'Preparedness Practice',
      question:
          'Why should families run randomized communication drills?',
      options: [
        'To test handling unexpected challenges like unreachable contacts',
        'To use more battery power',
        'To permanently erase backup contacts',
        'To avoid setting meeting points',
      ],
      correctIndex: 0,
      explanation:
          'Randomized drills prepare everyone to adapt when primary channels or contacts fail.',
    ),
  ];

  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  int _bestScorePct = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadBestScore();
  }

  Future<void> _loadBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _bestScorePct = prefs.getInt(_bestScoreKey) ?? 0;
    });
  }

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    setState(() {
      _selectedOption = index;
      if (index == _questions[_currentIndex].correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
    } else {
      final pct = ((_score / _questions.length) * 100).round();
      final prefs = await SharedPreferences.getInstance();
      final newBest = pct > _bestScorePct ? pct : _bestScorePct;
      await prefs.setInt(_bestScoreKey, newBest);
      if (!mounted) return;
      setState(() {
        _bestScorePct = newBest;
        _finished = true;
      });
    }
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _score = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Knowledge Quiz'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _finished
            ? _buildSummary(theme, colorScheme)
            : _buildQuestionView(theme, colorScheme),
      ),
    );
  }

  Widget _buildQuestionView(ThemeData theme, ColorScheme colorScheme) {
    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${_questions.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Chip(
              visualDensity: VisualDensity.compact,
              label: Text(question.topic),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 20),
        Card(
          color: colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              question.question,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(question.options.length, (index) {
          final isSelected = _selectedOption == index;
          final isCorrect = index == question.correctIndex;
          Color? bgColor;
          if (_selectedOption != null) {
            if (isCorrect) {
              bgColor = Colors.green.shade100;
            } else if (isSelected && !isCorrect) {
              bgColor = colorScheme.errorContainer;
            }
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              color: bgColor ?? colorScheme.surfaceContainerLow,
              child: ListTile(
                onTap: () => _selectOption(index),
                leading: CircleAvatar(
                  radius: 14,
                  child: Text(String.fromCharCode(65 + index)),
                ),
                title: Text(question.options[index]),
              ),
            ),
          );
        }),
        if (_selectedOption != null) ...[
          const SizedBox(height: 8),
          Card(
            color: colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                question.explanation,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _nextQuestion,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              _currentIndex + 1 < _questions.length
                  ? 'Next Question'
                  : 'See Results',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummary(ThemeData theme, ColorScheme colorScheme) {
    final pct = ((_score / _questions.length) * 100).round();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          color: colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 56,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Quiz Complete!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Score: $_score / ${_questions.length} ($pct%)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Best Score: $_bestScorePct%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _restartQuiz,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retake Quiz'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
