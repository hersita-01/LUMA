import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => MoodJournalState(),
      child: const MoodJournalApp(),
    ),
  );
}

enum MoodType { bright, calm, okay, low, tense }

class Mood {
  const Mood(this.type, this.emoji, this.label, this.color, this.prompt);

  final MoodType type;
  final String emoji;
  final String label;
  final Color color;
  final String prompt;
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.mood,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final MoodType mood;
  final String note;
  final DateTime createdAt;
}

const moods = [
  Mood(
    MoodType.bright,
    '😊',
    'Bright',
    Color(0xFFFFC857),
    'Notice what gave you energy today.',
  ),
  Mood(
    MoodType.calm,
    '😌',
    'Calm',
    Color(0xFF70C1B3),
    'Capture what helped you feel grounded.',
  ),
  Mood(
    MoodType.okay,
    '🙂',
    'Okay',
    Color(0xFF8EA7E9),
    'A small detail from today is enough.',
  ),
  Mood(
    MoodType.low,
    '😔',
    'Low',
    Color(0xFF9A8C98),
    'Write one true sentence gently.',
  ),
  Mood(
    MoodType.tense,
    '😟',
    'Tense',
    Color(0xFFFF9F7A),
    'Name what feels heavy, then one next step.',
  ),
];

Mood moodOf(MoodType type) => moods.firstWhere((mood) => mood.type == type);

class MoodJournalState extends ChangeNotifier {
  bool onboardingComplete = false;
  bool darkMode = false;
  bool remindersEnabled = true;
  MoodType selectedMood = MoodType.calm;

  final List<JournalEntry> _entries = [
    JournalEntry(
      id: '5',
      mood: MoodType.calm,
      note: 'Quiet morning, less scrolling, and a focused walk before work.',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    JournalEntry(
      id: '4',
      mood: MoodType.bright,
      note:
          'Finished the feature I had been avoiding. Felt light after dinner.',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    ),
    JournalEntry(
      id: '3',
      mood: MoodType.okay,
      note: 'Normal day. Energy dipped around 4 PM, but tea helped.',
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 5)),
    ),
    JournalEntry(
      id: '2',
      mood: MoodType.tense,
      note: 'Too many tabs open in my head. Need a clearer evening routine.',
      createdAt: DateTime.now().subtract(const Duration(days: 3, hours: 1)),
    ),
    JournalEntry(
      id: '1',
      mood: MoodType.calm,
      note: 'Read before sleep and woke up feeling steadier.',
      createdAt: DateTime.now().subtract(const Duration(days: 4, hours: 4)),
    ),
  ];

  List<JournalEntry> get entries => List.unmodifiable(_entries);
  int get streakDays => 5;
  Mood get currentMood => moodOf(selectedMood);

  void completeOnboarding() {
    onboardingComplete = true;
    notifyListeners();
  }

  void chooseMood(MoodType mood) {
    selectedMood = mood;
    notifyListeners();
  }

  void addEntry(String note) {
    _entries.insert(
      0,
      JournalEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        mood: selectedMood,
        note: note.trim().isEmpty ? moodOf(selectedMood).prompt : note.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    darkMode = value;
    notifyListeners();
  }

  void toggleReminders(bool value) {
    remindersEnabled = value;
    notifyListeners();
  }
}

class AppColors {
  static const ink = Color(0xFF1C1C1E);
  static const muted = Color(0xFF6E6E73);
  static const primary = Color(0xFF6E6AE8);
  static const mint = Color(0xFF70C1B3);
  static const peach = Color(0xFFFFB199);
  static const sky = Color(0xFF9AD7F5);
  static const lightBg = Color(0xFFF7F7FA);
  static const darkBg = Color(0xFF111114);
}

class MoodJournalApp extends StatelessWidget {
  const MoodJournalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MoodJournalState>();

    return MaterialApp(
      title: 'Luma Mood',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: appState.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: appState.onboardingComplete
            ? const AppShell()
            : const OnboardingScreen(),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final surface = dark ? const Color(0xFF1C1C20) : Colors.white;
    final text = dark ? Colors.white : AppColors.ink;
    final muted = dark ? const Color(0xFFA1A1AA) : AppColors.muted;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: dark ? AppColors.darkBg : AppColors.lightBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
        surface: surface,
        primary: AppColors.primary,
      ),
      fontFamily: '.SF Pro Text',
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 34,
          height: 1.08,
          fontWeight: FontWeight.w800,
          color: text,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          height: 1.15,
          fontWeight: FontWeight.w700,
          color: text,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: text,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: text),
        bodyMedium: TextStyle(fontSize: 14, height: 1.35, color: muted),
        labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: dark ? AppColors.darkBg : AppColors.lightBg,
        foregroundColor: text,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  final screens = const [
    HomeScreen(),
    MoodScreen(),
    HistoryScreen(),
    InsightsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: (value) => setState(() => index = value),
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: AppMark(size: 48),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(CupertinoIcons.house),
                  selectedIcon: Icon(CupertinoIcons.house_fill),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(CupertinoIcons.smiley),
                  label: Text('Mood'),
                ),
                NavigationRailDestination(
                  icon: Icon(CupertinoIcons.calendar),
                  selectedIcon: Icon(CupertinoIcons.calendar_today),
                  label: Text('History'),
                ),
                NavigationRailDestination(
                  icon: Icon(CupertinoIcons.sparkles),
                  label: Text('AI'),
                ),
                NavigationRailDestination(
                  icon: Icon(CupertinoIcons.person),
                  selectedIcon: Icon(CupertinoIcons.person_fill),
                  label: Text('Profile'),
                ),
              ],
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: screens[index],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: screens[index],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        height: 70,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(CupertinoIcons.house),
            selectedIcon: Icon(CupertinoIcons.house_fill),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(CupertinoIcons.smiley),
            label: 'Mood',
          ),
          NavigationDestination(
            icon: Icon(CupertinoIcons.calendar),
            selectedIcon: Icon(CupertinoIcons.calendar_today),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(CupertinoIcons.sparkles),
            label: 'AI',
          ),
          NavigationDestination(
            icon: Icon(CupertinoIcons.person),
            selectedIcon: Icon(CupertinoIcons.person_fill),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          const SizedBox(height: 24),
          Row(
            children: [
              const AppMark(size: 48),
              const SizedBox(width: 12),
              Text('Luma Mood', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 34),
          PremiumCard(
            translucent: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: moods.map((mood) => MoodChip(mood: mood)).toList(),
                ),
                const SizedBox(height: 32),
                Text(
                  'Understand your emotional rhythm.',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 14),
                Text(
                  'A quiet mood journal for quick check-ins, reflective notes, gentle AI insights, streaks, and mindful reminders.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 650 ? 3 : 1;
              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: columns == 1 ? 4.2 : 1.2,
                children: const [
                  FeatureTile(
                    icon: CupertinoIcons.pencil_ellipsis_rectangle,
                    title: 'Short entries',
                    text: 'Write what matters without clutter.',
                  ),
                  FeatureTile(
                    icon: CupertinoIcons.chart_bar,
                    title: 'Mood history',
                    text: 'See patterns through a soft timeline.',
                  ),
                  FeatureTile(
                    icon: CupertinoIcons.sparkles,
                    title: 'AI guidance',
                    text: 'Receive calm, practical suggestions.',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Begin journaling',
            icon: CupertinoIcons.arrow_right,
            onPressed: context.read<MoodJournalState>().completeOnboarding,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MoodJournalState>();
    final latest = state.entries.first;
    final mood = moodOf(latest.mood);

    return PageScaffold(
      title: 'Today',
      subtitle: 'Good morning, Alex',
      actions: const [AppMark(size: 42)],
      child: ResponsiveColumns(
        left: Column(
          children: [
            PremiumCard(
              translucent: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MoodOrb(mood: mood, selected: true, size: 72),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Current mood',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${mood.label} ${mood.emoji}',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    latest.note,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: MiniMetric(
                          label: 'Daily streak',
                          value: '${state.streakDays}',
                          icon: CupertinoIcons.flame,
                          color: AppColors.peach,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MiniMetric(
                          label: 'Entries',
                          value: '${state.entries.length}',
                          icon: CupertinoIcons.book,
                          color: AppColors.sky,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Quick check-in',
                    action: CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text('Write'),
                      onPressed: () => Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) => const AddEntryScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  MoodSelector(
                    selectedMood: state.selectedMood,
                    onSelected: state.chooseMood,
                  ),
                ],
              ),
            ),
          ],
        ),
        right: Column(
          children: [
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'AI nudge'),
                  const SizedBox(height: 10),
                  Text(
                    'Your calmer entries often mention walking or reading. Try protecting 20 quiet minutes tonight.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  const SoftPill(
                    icon: CupertinoIcons.moon_stars,
                    label: 'Suggested wind-down: 9:30 PM',
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Recent entries'),
                  const SizedBox(height: 14),
                  ...state.entries
                      .take(3)
                      .map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: EntryRow(entry: entry),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MoodScreen extends StatelessWidget {
  const MoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MoodJournalState>();
    final mood = state.currentMood;

    return PageScaffold(
      title: 'Mood',
      subtitle: 'Choose what feels closest',
      child: Column(
        children: [
          PremiumCard(
            translucent: true,
            child: Column(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: Text(
                    mood.emoji,
                    key: ValueKey(mood.emoji),
                    style: const TextStyle(fontSize: 72),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  mood.label,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  mood.prompt,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                MoodSelector(
                  selectedMood: state.selectedMood,
                  onSelected: state.chooseMood,
                  large: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Continue to journal',
            icon: CupertinoIcons.pencil,
            onPressed: () => Navigator.of(
              context,
            ).push(CupertinoPageRoute(builder: (_) => const AddEntryScreen())),
          ),
          const SizedBox(height: 18),
          const DesignSystemCard(),
        ],
      ),
    );
  }
}

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MoodJournalState>();
    final mood = state.currentMood;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New entry'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.xmark),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          CupertinoButton(
            child: const Text('Save'),
            onPressed: () {
              state.addEntry(controller.text);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ScreenFrame(
        maxWidth: 720,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [
            PremiumCard(
              child: Row(
                children: [
                  MoodOrb(mood: mood, selected: true, size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Writing with ${mood.label.toLowerCase()} energy',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mood.prompt,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 10,
              minLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'What is on your mind today?',
                suffixIcon: Icon(CupertinoIcons.sparkles, color: mood.color),
              ),
            ),
            const SizedBox(height: 16),
            const PremiumCard(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SoftPill(
                    icon: CupertinoIcons.heart,
                    label: 'What helped?',
                    color: AppColors.mint,
                  ),
                  SoftPill(
                    icon: CupertinoIcons.bolt,
                    label: 'What drained you?',
                    color: AppColors.peach,
                  ),
                  SoftPill(
                    icon: CupertinoIcons.leaf_arrow_circlepath,
                    label: 'One reset step',
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<MoodJournalState>().entries;

    return PageScaffold(
      title: 'History',
      subtitle: 'Your emotional timeline',
      child: Column(
        children: [
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'This week'),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: moods
                      .map(
                        (mood) => Expanded(
                          child: MoodBar(
                            mood: mood,
                            count: entries
                                .where((entry) => entry.mood == mood.type)
                                .length,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...entries.map((entry) => TimelineCard(entry: entry)),
        ],
      ),
    );
  }
}

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'AI Insights',
      subtitle: 'Soft patterns, practical suggestions',
      child: ResponsiveColumns(
        left: PremiumCard(
          translucent: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SoftPill(
                icon: CupertinoIcons.sparkles,
                label: 'Weekly reflection',
                color: AppColors.primary,
              ),
              const SizedBox(height: 18),
              Text(
                'You logged more steady moods after slower mornings. Your tense entry also pointed to task overload, not lack of motivation.',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 18),
              Text(
                'Suggestion: choose tomorrow\'s top three tasks tonight and leave one open block after lunch.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        right: const Column(
          children: [
            InsightCard(
              icon: CupertinoIcons.sun_max,
              title: 'Morning clarity',
              text: 'Calm or bright entries cluster before 11 AM.',
              color: AppColors.sky,
            ),
            SizedBox(height: 14),
            InsightCard(
              icon: CupertinoIcons.book,
              title: 'Reading helps',
              text: 'Notes mentioning reading trend toward calmer evenings.',
              color: AppColors.mint,
            ),
            SizedBox(height: 14),
            InsightCard(
              icon: CupertinoIcons.bell,
              title: 'Reminder timing',
              text: 'A gentle 8:45 PM reminder fits your current streak.',
              color: AppColors.peach,
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MoodJournalState>();

    return PageScaffold(
      title: 'Profile',
      subtitle: 'Settings and preferences',
      child: Column(
        children: [
          PremiumCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                  child: Text(
                    'A',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alex Carter',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${state.streakDays}-day streak • Joined May 2026',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PremiumCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsRow(
                  icon: CupertinoIcons.bell,
                  title: 'Daily reminder notifications',
                  trailing: CupertinoSwitch(
                    value: state.remindersEnabled,
                    activeTrackColor: AppColors.primary,
                    onChanged: state.toggleReminders,
                  ),
                ),
                const Divider(height: 1),
                SettingsRow(
                  icon: CupertinoIcons.moon,
                  title: 'Dark mode support',
                  trailing: CupertinoSwitch(
                    value: state.darkMode,
                    activeTrackColor: AppColors.primary,
                    onChanged: state.toggleDarkMode,
                  ),
                ),
                const Divider(height: 1),
                const SettingsRow(
                  icon: CupertinoIcons.lock_shield,
                  title: 'Privacy-first local journal',
                  trailing: Icon(CupertinoIcons.chevron_right, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const DesignSystemCard(),
        ],
      ),
    );
  }
}

class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                  ],
                ),
              ),
              ...actions,
            ],
          ),
          const SizedBox(height: 22),
          child,
          const SizedBox(height: 34),
        ],
      ),
    );
  }
}

class ScreenFrame extends StatelessWidget {
  const ScreenFrame({super.key, required this.child, this.maxWidth = 1180});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width < 420 ? 18 : 24),
            child: child,
          ),
        ),
      ),
    );
  }
}

class ResponsiveColumns extends StatelessWidget {
  const ResponsiveColumns({super.key, required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Column(children: [left, const SizedBox(height: 16), right]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: left),
            const SizedBox(width: 18),
            Expanded(flex: 5, child: right),
          ],
        );
      },
    );
  }
}

class PremiumCard extends StatelessWidget {
  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.translucent = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool translucent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.surface.withValues(
          alpha: translucent ? (dark ? 0.74 : 0.86) : 1,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.07)
              : Colors.white.withValues(alpha: 0.72),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.22 : 0.06),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AppMark extends StatelessWidget {
  const AppMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Icon(
        CupertinoIcons.moon_stars_fill,
        color: Colors.white,
        size: size * 0.54,
      ),
    );
  }
}

class MoodChip extends StatelessWidget {
  const MoodChip({super.key, required this.mood});
  final Mood mood;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: mood.color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        '${mood.emoji} ${mood.label}',
        style: Theme.of(context).textTheme.labelLarge,
      ),
    );
  }
}

class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(text, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onSelected,
    this.large = false,
  });

  final MoodType selectedMood;
  final ValueChanged<MoodType> onSelected;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: moods
          .map(
            (mood) => GestureDetector(
              onTap: () => onSelected(mood.type),
              child: MoodOrb(
                mood: mood,
                selected: selectedMood == mood.type,
                size: large ? 78 : 62,
              ),
            ),
          )
          .toList(),
    );
  }
}

class MoodOrb extends StatelessWidget {
  const MoodOrb({
    super.key,
    required this.mood,
    required this.selected,
    required this.size,
  });

  final Mood mood;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: mood.color.withValues(alpha: selected ? 0.28 : 0.12),
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? mood.color : mood.color.withValues(alpha: 0.16),
          width: selected ? 2 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: mood.color.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ]
            : [],
      ),
      child: Center(
        child: Text(mood.emoji, style: TextStyle(fontSize: size * 0.44)),
      ),
    );
  }
}

class MiniMetric extends StatelessWidget {
  const MiniMetric({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ?action,
      ],
    );
  }
}

class EntryRow extends StatelessWidget {
  const EntryRow({super.key, required this.entry});
  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final mood = moodOf(entry.mood);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoodOrb(mood: mood, selected: false, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${mood.label} • ${DateFormat('h:mm a').format(entry.createdAt)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(entry.note, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class TimelineCard extends StatelessWidget {
  const TimelineCard({super.key, required this.entry});
  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final mood = moodOf(entry.mood);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              MoodOrb(mood: mood, selected: true, size: 52),
              Container(
                width: 2,
                height: 64,
                color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: PremiumCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          mood.label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        DateFormat('EEE, MMM d').format(entry.createdAt),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.note,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MoodBar extends StatelessWidget {
  const MoodBar({super.key, required this.mood, required this.count});
  final Mood mood;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 360),
          height: (42 + count * 20).clamp(42, 132).toDouble(),
          width: 34,
          decoration: BoxDecoration(
            color: mood.color.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        const SizedBox(height: 10),
        Text(mood.emoji, style: const TextStyle(fontSize: 22)),
      ],
    );
  }
}

class InsightCard extends StatelessWidget {
  const InsightCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
  });
  final IconData icon;
  final String title;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 5),
                Text(text, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.trailing,
  });
  final IconData icon;
  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          trailing,
        ],
      ),
    );
  }
}

class SoftPill extends StatelessWidget {
  const SoftPill({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}

class DesignSystemCard extends StatelessWidget {
  const DesignSystemCard({super.key});

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Design system', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(
            'Palette: #6E6AE8, #70C1B3, #FFB199, #9AD7F5, #F7F7FA, #1C1C1E. Spacing uses an 8px rhythm with 18-24px page gutters. Cards use 22px padding, 28px radius, soft shadows, and only subtle translucency. Buttons are 56px high with rounded 18px corners. Icons use Cupertino line icons for a quiet iOS-inspired feel.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
