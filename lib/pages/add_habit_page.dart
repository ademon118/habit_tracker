import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';
import '../services/widget_data_service.dart';
import 'habit_detail_page.dart';

class AddHabitPage extends StatefulWidget {
  const AddHabitPage({super.key});

  @override
  State<AddHabitPage> createState() => _AddHabitPageState();
}

class _AddHabitPageState extends State<AddHabitPage> {
  int _selectedCategoryIndex = 0; // HOT is selected by default

  // Categories: 0=HOT, 1=Heart, 2=Run, 3=Home, 4=Time, 5=Block
  final List<Map<String, dynamic>> _popularHabits = [
    {
      'name': 'Walk',
      'emoji': '🚶',
      'categories': [0, 2],
      'goalValue': 10000.0,
      'goalUnit': 'steps',
      'themeColor': 0xFF43A047, // green - exercise
      'healthDataType': 'steps',
    },
    {
      'name': 'Sleep',
      'emoji': '🛏️',
      'categories': [1, 3],
      'goalValue': 8.0,
      'goalUnit': 'hours',
      'themeColor': 0xFF7B1FA2, // purple - rest
      'healthDataType': 'sleep',
    },
    {
      'name': 'Drink water',
      'emoji': '💧',
      'categories': [1],
      'goalValue': 8.0,
      'goalUnit': 'cups',
      'themeColor': 0xFF2196F3, // blue - water
      'healthDataType': 'water',
    },
    {
      'name': 'Meditation',
      'emoji': '🧘',
      'categories': [1, 4],
      'goalValue': 10.0,
      'goalUnit': 'minutes',
      'themeColor': 0xFF00897B, // teal - mindfulness
    },
    {
      'name': 'Run',
      'emoji': '🏃',
      'categories': [0, 2],
      'goalValue': 3.0,
      'goalUnit': 'mile',
      'themeColor': 0xFF43A047, // green - exercise
      'healthDataType': 'distance',
    },
    {
      'name': 'Stand',
      'emoji': '🧍',
      'categories': [2],
      'goalValue': 12.0,
      'goalUnit': 'times',
      'themeColor': 0xFF43A047, // green - exercise
    },
    {
      'name': 'Cycling',
      'emoji': '🚴',
      'categories': [0, 2],
      'goalValue': 5.0,
      'goalUnit': 'mile',
      'themeColor': 0xFF43A047, // green - exercise
      'healthDataType': 'distance',
    },
    {
      'name': 'Workout',
      'emoji': '💪',
      'categories': [0, 2],
      'goalValue': 30.0,
      'goalUnit': 'minutes',
      'themeColor': 0xFF43A047, // green - exercise
    },
    {
      'name': 'Active Calorie',
      'emoji': '🔥',
      'categories': [0, 2],
      'goalValue': 500.0,
      'goalUnit': 'kcal',
      'themeColor': 0xFFE65100, // orange - energy
    },
  ];

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.local_fire_department, 'label': 'HOT', 'name': 'Hot'},
    {'icon': Icons.favorite, 'label': '', 'name': 'Health'},
    {'icon': Icons.directions_run, 'label': '', 'name': 'Exercise'},
    {'icon': Icons.home, 'label': '', 'name': 'Home'},
    {'icon': Icons.access_time, 'label': '', 'name': 'Time'},
    {'icon': Icons.block, 'label': '', 'name': 'Block'},
  ];

  // Get filtered habits based on selected category
  List<Map<String, dynamic>> get _filteredHabits {
    if (_selectedCategoryIndex == 0) {
      // HOT shows all habits
      return _popularHabits;
    }
    // Filter habits that belong to the selected category
    return _popularHabits.where((habit) {
      final categories = habit['categories'] as List<int>;
      return categories.contains(_selectedCategoryIndex);
    }).toList();
  }

  void _addHabit(String habitName, String emoji,
      {double goalValue = 1, String goalUnit = 'time'}) {
    final habit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: habitName,
      createdAt: DateTime.now(),
      emoji: emoji,
      goalValue: goalValue,
      goalUnit: goalUnit,
    );
    
    HabitService().addHabit(habit);
    updateHabitWidgetData();
    Navigator.pop(context, true); // Return true to indicate habit was added
  }

  void _showCustomHabitDialog() {
    final TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Custom Habit'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter habit name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context);
                _addHabit(
                  controller.text.trim(),
                  '✨',
                  goalValue: 1,
                  goalUnit: 'time',
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'New Habit',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.more_vert,
              color: const Color(0xFF43A047),
            ),
            onPressed: () {
              // Menu action
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Selection Area
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = index == _selectedCategoryIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategoryIndex = index;
                    });
                  },
                  child: Container(
                    width: 60,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF43A047).withOpacity(0.3)
                          : const Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          category['icon'] as IconData,
                          color: const Color(0xFF43A047),
                          size: 24,
                        ),
                        if (category['label'] != null && (category['label'] as String).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              category['label'] as String,
                              style: const TextStyle(
                                color: const Color(0xFF43A047),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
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
          // Popular Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              children: [
                Text(
                  _selectedCategoryIndex == 0 
                      ? 'Popular' 
                      : _categories[_selectedCategoryIndex]['name'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _selectedCategoryIndex == 0
                      ? 'Most popular habits'
                      : 'Habits in this category',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Habit List
          Expanded(
            child: _filteredHabits.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _categories[_selectedCategoryIndex]['icon'] as IconData,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No habits in this category',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filteredHabits.length,
                    itemBuilder: (context, index) {
                      final habit = _filteredHabits[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Text(
                      habit['emoji'] as String,
                      style: const TextStyle(fontSize: 32),
                    ),
                    title: Text(
                      habit['name'] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.favorite_border,
                            color: const Color(0xFF43A047),
                            size: 20,
                          ),
                          onPressed: () {
                            // Favorite action
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.add,
                            color: const Color(0xFF43A047),
                            size: 24,
                          ),
                          onPressed: () async {
                            final result = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HabitDetailPage(
                                  initialName: habit['name'] as String,
                                  initialEmoji: habit['emoji'] as String,
                                  initialGoalValue:
                                      (habit['goalValue'] as double?) ?? 1.0,
                                  initialGoalUnit:
                                      (habit['goalUnit'] as String?) ??
                                          'time',
                                  initialThemeColor:
                                      (habit['themeColor'] as int?) ??
                                          0xFF43A047,
                                  initialHealthDataType:
                                      habit['healthDataType'] as String?,
                                ),
                              ),
                            );

                            if (result == true && mounted) {
                              Navigator.pop(context, true);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Custom Habit Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: GestureDetector(
              onTap: _showCustomHabitDialog,
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFA5D6A7),
                      Color(0xFF43A047),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Custom Habit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
