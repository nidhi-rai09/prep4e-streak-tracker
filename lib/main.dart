import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const Prep4EApp());
}

class Prep4EApp extends StatelessWidget {
  const Prep4EApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Prep4E Streak Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
        ),
        useMaterial3: true,
      ),
      home: const StreakHomePage(),
    );
  }
}

class StreakHomePage extends StatefulWidget {
  const StreakHomePage({super.key});

  @override
  State<StreakHomePage> createState() => _StreakHomePageState();
}

class _StreakHomePageState extends State<StreakHomePage> {
  final Set<String> practiceDates = {};

  int bestStreak = 0;

  bool isLoading = true;
  bool isSaving = false;

  // Convert date into a consistent format.
  String dateKey(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Check whether the student practised on a particular date.
  bool practicedOn(DateTime date) {
    return practiceDates.contains(dateKey(date));
  }

  // Load saved practice history.
  @override
  void initState() {
    super.initState();
    loadPracticeHistory();
  }

  Future<void> loadPracticeHistory() async {
    final prefs = await SharedPreferences.getInstance();

    practiceDates.addAll(
      prefs.getStringList('practiceDates') ?? [],
    );

    updateBestStreak();

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  // Calculate current streak.
  int calculateCurrentStreak() {
    final today = DateTime.now();

    final yesterday = today.subtract(
      const Duration(days: 1),
    );

    DateTime checkDate;

    if (practicedOn(today)) {
      checkDate = today;
    } else if (practicedOn(yesterday)) {
      checkDate = yesterday;
    } else {
      return 0;
    }

    int streak = 0;

    while (practicedOn(checkDate)) {
      streak++;

      checkDate = checkDate.subtract(
        const Duration(days: 1),
      );
    }

    return streak;
  }

  // Calculate best streak from all saved dates.
  void updateBestStreak() {
    final dates = practiceDates.toList()..sort();

    int streak = 0;
    int maximum = 0;

    DateTime? previousDate;

    for (final dateString in dates) {
      final currentDate = DateTime.parse(dateString);

      if (previousDate == null) {
        streak = 1;
      } else {
        final difference = currentDate
            .difference(previousDate)
            .inDays;

        if (difference == 1) {
          streak++;
        } else if (difference > 1) {
          streak = 1;
        }
      }

      if (streak > maximum) {
        maximum = streak;
      }

      previousDate = currentDate;
    }

    bestStreak = maximum;
  }

  // Record practice only once per day.
  Future<void> practiceToday() async {
    final today = DateTime.now();

    if (isLoading || isSaving || practicedOn(today)) {
      return;
    }

    setState(() {
      isSaving = true;

      practiceDates.add(dateKey(today));

      updateBestStreak();
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setStringList(
        'practiceDates',
        practiceDates.toList()..sort(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Great job! Your practice is recorded.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        practiceDates.remove(dateKey(today));
        updateBestStreak();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save practice. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    final currentStreak = calculateCurrentStreak();

    final alreadyPractised = practicedOn(today);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text(
          'Prep4E',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Hello, Student! 👋',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Keep practising every day and build your streak!',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // CURRENT STREAK CARD

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),

                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Colors.deepOrange,
                          Colors.orange,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Column(
                      children: [
                        const Icon(
                          Icons.local_fire_department,
                          color: Colors.white,
                          size: 55,
                        ),

                        const SizedBox(height: 10),

                        Text(
                          '$currentStreak',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 55,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Text(
                          'CURRENT STREAK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Consecutive days of practice',
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // BEST STREAK CARD

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),

                    child: Row(
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: Colors.orange,
                          size: 40,
                        ),

                        const SizedBox(width: 15),

                        const Expanded(
                          child: Text(
                            'Your Best Streak',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        Text(
                          '$bestStreak days',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepOrange,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // LAST 7 DAYS

                  const Text(
                    'Your Last 7 Days',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,

                    children: List.generate(7, (index) {
                      final date = today.subtract(
                        Duration(days: 6 - index),
                      );

                      final completed = practicedOn(date);

                      const weekdays = [
                        'M',
                        'T',
                        'W',
                        'T',
                        'F',
                        'S',
                        'S',
                      ];

                      return Column(
                        children: [
                          Text(
                            weekdays[date.weekday - 1],
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          const SizedBox(height: 10),

                          CircleAvatar(
                            radius: 19,

                            backgroundColor: completed
                                ? Colors.green
                                : Colors.grey.shade300,

                            child: Icon(
                              completed
                                  ? Icons.check
                                  : Icons.remove,

                              color: completed
                                  ? Colors.white
                                  : Colors.grey,

                              size: 18,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),

                  const SizedBox(height: 30),

                  // DAILY PRACTICE BUTTON

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton.icon(
                      onPressed:
                          (alreadyPractised || isSaving)
                              ? null
                              : practiceToday,

                      icon: const Icon(
                        Icons.check_circle,
                      ),

                      label: Text(
                        alreadyPractised
                            ? 'Practised Today ✓'
                            : isSaving
                                ? 'Saving...'
                                : 'I Practised Today',

                        style: const TextStyle(
                          fontSize: 16,
                        ),
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,

                        disabledBackgroundColor: Colors.green,
                        disabledForegroundColor: Colors.white,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Center(
                    child: Text(
                      'Small steps every day lead to big achievements!',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}