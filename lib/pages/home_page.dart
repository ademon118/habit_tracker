import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'add_habit_page.dart';
import 'audio_listener_page.dart';
import 'habit_completion_page.dart';
import 'settings_page.dart';
import '../services/habit_service.dart';
import '../services/health_service.dart';
import '../services/face_id_service.dart';
import '../services/widget_data_service.dart';
import '../models/habit.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late int _selectedDateIndex;
  final Map<String, double?> _healthValues = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateSelectedDateIndex();
    _loadHealthData();
    updateHabitWidgetData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadHealthData();
      updateHabitWidgetData();
    }
  }

  /// Effective health type for a habit (from field or inferred from goalUnit/name).
  String? _effectiveHealthType(Habit habit) {
    if (habit.healthDataType != null && habit.healthDataType!.isNotEmpty) {
      return habit.healthDataType;
    }
    final unit = habit.goalUnit.toLowerCase();
    final name = habit.name.toLowerCase();
    if (unit == 'steps' || unit.contains('step')) return 'steps';
    if (unit.contains('cup') || unit.contains('oz') || name.contains('water')) return 'water';
    if (unit.contains('hour') && (name.contains('sleep') || name.contains('rest'))) return 'sleep';
    if (unit.contains('mile') || unit.contains('km')) return 'distance';
    return null;
  }

  Future<void> _loadHealthData() async {
    final habits = HabitService().habits;
    final updates = <String, double?>{};
    for (final habit in habits) {
      final healthType = _effectiveHealthType(habit);
      if (healthType == null) continue;
      // Always try to fetch; don't rely on hasReadPermission (can be false after user grants on iOS).
      final value = await HealthService().getTodayValue(healthType);
      updates[habit.id] = value;
    }
    if (!mounted) return;
    setState(() {
      _healthValues.addAll(updates);
    });
  }

  /// Requests HealthKit permission via the native system dialog, then refreshes health data.
  Future<void> _openHealthAccess() async {
    final granted = await HealthService().requestAuthorizationAll();
    if (granted && mounted) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) await _loadHealthData();
    }
  }

  String _formatHealthForDisplay(
      String? healthType, double? value, String goalUnit) {
    if (value == null) return '0';
    if (healthType == null) return value >= 1 ? value.toInt().toString() : value.toStringAsFixed(1);
    switch (healthType) {
      case 'steps':
        return value.toInt().toString();
      case 'water':
        if (goalUnit.toLowerCase().contains('cup')) return (value / 0.236).round().toString();
        if (goalUnit.toLowerCase().contains('oz')) return (value / 0.0295735).round().toString();
        return value.toStringAsFixed(1);
      case 'sleep':
        if (goalUnit.toLowerCase().contains('hour')) return (value / 60).toStringAsFixed(1);
        return value.toInt().toString();
      case 'distance':
        if (goalUnit.toLowerCase().contains('mile')) {
          return (value / 1609.34).toStringAsFixed(1);
        }
        if (goalUnit.toLowerCase().contains('km')) {
          return (value / 1000).toStringAsFixed(1);
        }
        return value.toStringAsFixed(0);
      default:
        return value.toInt().toString();
    }
  }

  // Generate dates for the week (starting from Friday to show the pattern from image)
  List<DateTime> get _weekDates {
    final now = DateTime.now();
    // Find the most recent Friday (weekday 5)
    int daysFromFriday = (now.weekday - 5) % 7;
    if (daysFromFriday < 0) daysFromFriday += 7;
    final friday = now.subtract(Duration(days: daysFromFriday));
    return List.generate(7, (index) => friday.add(Duration(days: index)));
  }

  void _updateSelectedDateIndex() {
    final now = DateTime.now();
    final weekDates = _weekDates;
    for (int i = 0; i < weekDates.length; i++) {
      if (weekDates[i].day == now.day &&
          weekDates[i].month == now.month &&
          weekDates[i].year == now.year) {
        _selectedDateIndex = i;
        return;
      }
    }
    // Default to index 3 (Thursday) if today is not in the week
    _selectedDateIndex = 3;
  }

  String _getDayAbbreviation(int weekday) {
    // Convert weekday (1=Monday, 7=Sunday) to our array index
    const days = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    final index = (weekday - 1) % 7;
    return days[index];
  }

  Widget _buildContent() {
    final habits = HabitService().habits;
    
    if (habits.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Rocket Illustration
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9).withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Rocket
                  CustomPaint(
                    size: const Size(120, 120),
                    painter: RocketPainter(),
                  ),
                  // Decorative dots
                  ...List.generate(8, (index) {
                    final angle = (index * 45) * math.pi / 180;
                    final radius = 80.0;
                    final center = 100.0;
                    return Positioned(
                      left: center + radius * math.cos(angle) - 4,
                      top: center + radius * math.sin(angle) - 4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFF43A047).withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'No Habits',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Tap '+' to add your first habit.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    // Display habits list
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: habits.length,
      itemBuilder: (context, index) {
        final habit = habits[index];
        final selectedDate = _weekDates[_selectedDateIndex];
        final isCompleted = habit.isCompletedOn(selectedDate);
        final healthType = _effectiveHealthType(habit);
        final currentHealth = healthType != null ? _healthValues[habit.id] : null;
        final goalInHealthUnit = healthType != null
            ? HealthService().normalizeToHealthUnit(
                healthType, habit.goalValue, habit.goalUnit)
            : null;
        final healthGoalMet = healthType != null &&
            currentHealth != null &&
            goalInHealthUnit != null &&
            currentHealth >= goalInHealthUnit;
        final displayCurrent = _formatHealthForDisplay(
          healthType, currentHealth, habit.goalUnit,
        );
        final displayGoal = habit.goalValue == habit.goalValue.roundToDouble()
            ? habit.goalValue.toInt().toString()
            : habit.goalValue.toStringAsFixed(1);

        final baseColor = (isCompleted || healthGoalMet)
            ? const Color(0xFFA5E6A1)
            : const Color(0xFFB3FFB3);
        final accentColor = (isCompleted || healthGoalMet)
            ? const Color(0xFF2E7D32)
            : const Color(0xFF43A047);

        return GestureDetector(
          onTap: () async {
            final changed = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => HabitCompletionPage(
                  habit: habit,
                  date: selectedDate,
                ),
              ),
            );
            if (changed == true && mounted) {
              setState(() {});
            }
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    habit.emoji.isEmpty ? '✅' : habit.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$displayCurrent / $displayGoal ${habit.goalUnit}',
                              style: TextStyle(
                                fontSize: 12,
                                color: accentColor,
                              ),
                            ),
                            if (healthType != null &&
                                _healthValues[habit.id] == null) ...[
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: _openHealthAccess,
                                child: Text(
                                  'Sync',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.blue.shade700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      habit.toggleCompletion(selectedDate);
                    });
                    final today = DateTime.now();
                    if (selectedDate.year == today.year &&
                        selectedDate.month == today.month &&
                        selectedDate.day == today.day) {
                      updateHabitWidgetData();
                    }
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCompleted ? Icons.check : Icons.add,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // "All" filter button
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'All',
                          style: TextStyle(
                            color: const Color(0xFF43A047),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: const Color(0xFF43A047),
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                  // "Today" title
                  const Text(
                    'Today',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Health Access (sync with Health app)
                  GestureDetector(
                    onTap: _openHealthAccess,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.favorite,
                        size: 18,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Emoji icon
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text(
                        '✓',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Date/Day Selector
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _weekDates.length,
                itemBuilder: (context, index) {
                  final date = _weekDates[index];
                  final isSelected = index == _selectedDateIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDateIndex = index;
                      });
                    },
                    child: Container(
                      width: 60,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _getDayAbbreviation(date.weekday),
                            style: TextStyle(
                              fontSize: 14,
                              color: isSelected
                                  ? const Color(0xFF43A047)
                                  : Colors.grey.shade600,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFE8F5E9)
                                  : Colors.grey.shade100,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: const Color(0xFF43A047),
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                '${date.day}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? const Color(0xFF43A047)
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Main Content Area - Habits List or Empty State
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Add button (pink circle with plus)
                GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddHabitPage(),
                      ),
                    );
                    // Refresh the page if a habit was added; show Health Access if health habit added and no permission
                    if (result == true) {
                      setState(() {});
                      await _loadHealthData();
                      if (mounted) {
                        final hasHealthHabits = HabitService()
                            .habits
                            .any((h) => _effectiveHealthType(h) != null);
                        final anyHasValue = _healthValues.values.any((v) => v != null);
                        if (hasHealthHabits && !anyHasValue) _openHealthAccess();
                      }
                    }
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: Color(0xFF43A047),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                // Listen / Audio (Control Center & Dynamic Island when backgrounded)
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AudioListenerPage(),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.headphones,
                    size: 28,
                    color: Colors.grey.shade600,
                  ),
                ),
                // People/Community icon
                Icon(
                  Icons.people_outline,
                  size: 28,
                  color: Colors.grey.shade600,
                ),
                // Checklist icon
                Icon(
                  Icons.checklist,
                  size: 28,
                  color: Colors.grey.shade600,
                ),
                // Settings icon (Face ID required on iOS)
                GestureDetector(
                  onTap: () async {
                    final authenticated = await FaceIdService.authenticate(
                      reason: 'Authenticate to open Settings',
                    );
                    if (!mounted) return;
                    if (authenticated) {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsPage(),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            'Authentication required to open Settings',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Icon(
                    Icons.settings_outlined,
                    size: 28,
                    color: Colors.grey.shade600,
                  ),
                ),
                // Completion/summary button
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      '✓+',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom painter for the rocket illustration
class RocketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF43A047)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // Rocket body (triangle)
    final path = Path();
    path.moveTo(centerX, centerY - 40);
    path.lineTo(centerX - 20, centerY + 20);
    path.lineTo(centerX + 20, centerY + 20);
    path.close();

    canvas.drawPath(path, paint);

    // Rocket window (circle)
    canvas.drawCircle(
      Offset(centerX, centerY - 5),
      8,
      paint,
    );

    // Rocket fins
    canvas.drawLine(
      Offset(centerX - 20, centerY + 20),
      Offset(centerX - 30, centerY + 35),
      paint,
    );
    canvas.drawLine(
      Offset(centerX + 20, centerY + 20),
      Offset(centerX + 30, centerY + 35),
      paint,
    );

    // Propulsion lines
    canvas.drawLine(
      Offset(centerX - 8, centerY + 20),
      Offset(centerX - 8, centerY + 40),
      paint,
    );
    canvas.drawLine(
      Offset(centerX, centerY + 20),
      Offset(centerX, centerY + 40),
      paint,
    );
    canvas.drawLine(
      Offset(centerX + 8, centerY + 20),
      Offset(centerX + 8, centerY + 40),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

