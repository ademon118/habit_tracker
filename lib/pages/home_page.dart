import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'add_habit_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _selectedDateIndex;

  @override
  void initState() {
    super.initState();
    _updateSelectedDateIndex();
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
                      color: const Color(0xFFFFE5E5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'All',
                          style: TextStyle(
                            color: Color(0xFFFF6B9D),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: const Color(0xFFFF6B9D),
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
                                  ? const Color(0xFFFF6B9D)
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
                                  ? const Color(0xFFFFE5E5)
                                  : Colors.grey.shade100,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: const Color(0xFFFF6B9D),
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
                                      ? const Color(0xFFFF6B9D)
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
            // Main Content Area - Empty State
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Rocket Illustration
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE5E5).withOpacity(0.3),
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
                                  color: const Color(0xFFFF6B9D).withOpacity(0.6),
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
              ),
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
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddHabitPage(),
                      ),
                    );
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6B9D),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                // Document/List icon
                Icon(
                  Icons.description_outlined,
                  size: 28,
                  color: Colors.grey.shade600,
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
                // Settings icon
                Icon(
                  Icons.settings_outlined,
                  size: 28,
                  color: Colors.grey.shade600,
                ),
                // Yellow emoji with plus
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.yellow.shade100,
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
      ..color = const Color(0xFFFF6B9D)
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

