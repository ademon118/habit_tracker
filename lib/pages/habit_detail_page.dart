import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../services/habit_service.dart';
import '../services/widget_data_service.dart';

class HabitDetailPage extends StatefulWidget {
  final String initialName;
  final String initialEmoji;
  final double? initialGoalValue;
  final String? initialGoalUnit;
  /// Category/accent color (e.g. blue for water, green for exercise).
  /// Use 0xFF43A047 for green, 0xFF2196F3 for blue, etc.
  final int? initialThemeColor;
  /// Health app data type for sync: "steps", "water", "sleep".
  final String? initialHealthDataType;

  const HabitDetailPage({
    super.key,
    required this.initialName,
    required this.initialEmoji,
    this.initialGoalValue,
    this.initialGoalUnit,
    this.initialThemeColor,
    this.initialHealthDataType,
  });

  @override
  State<HabitDetailPage> createState() => _HabitDetailPageState();
}

class _HabitDetailPageState extends State<HabitDetailPage> {
  late final TextEditingController _nameController;
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();

  bool _isBuildType = true;
  bool _remindersEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 19, minute: 30);

  String _goalPeriod = 'Day-Long';
  double _goalValue = 10000;
  String _goalUnit = 'steps';
  String _taskDays = 'Every Day';

  bool _showMemoAfterCompletion = true;
  String _selectedRingtone = 'Default';

  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _noEnd = true;
  bool _isBarChart = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    if (widget.initialGoalValue != null) {
      _goalValue = widget.initialGoalValue!;
    }
    if (widget.initialGoalUnit != null) {
      _goalUnit = widget.initialGoalUnit!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (result != null) {
      setState(() {
        _reminderTime = result;
      });
    }
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (result != null) {
      setState(() {
        _startDate = result;
      });
    }
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (result != null) {
      setState(() {
        _endDate = result;
        _noEnd = false;
      });
    }
  }

  Future<void> _openGoalValueDialog() async {
    final controller = TextEditingController(
      text: _goalValue == _goalValue.roundToDouble()
          ? _goalValue.toInt().toString()
          : _goalValue.toStringAsFixed(1),
    );

    final newValue = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Goal Value'),
          content: TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Goal value',
              suffixText: _goalUnit,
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
                final value = double.tryParse(controller.text.trim());
                if (value != null && value > 0) {
                  Navigator.pop(context, value);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (newValue != null) {
      setState(() {
        _goalValue = newValue;
      });
    }
  }

  String _formatGoalValue(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }

  void _saveHabit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final habit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      createdAt: DateTime.now(),
      emoji: widget.initialEmoji,
      goalValue: _goalValue,
      goalUnit: _goalUnit,
      healthDataType: widget.initialHealthDataType,
    );

    HabitService().addHabit(habit);
    updateHabitWidgetData();
    Navigator.pop(context, true);
  }

  void _openGoalPeriodPicker() async {
    final options = ['Day-Long', 'All Day', 'Custom'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Goal Period',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Divider(height: 1),
              ...options.map(
                (e) => ListTile(
                  title: Text(e),
                  onTap: () => Navigator.pop(context, e),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _goalPeriod = selected;
      });
    }
  }

  void _openTaskDaysPicker() async {
    final options = ['Every Day', 'Weekdays', 'Weekends', 'Custom'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Task Days',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Divider(height: 1),
              ...options.map(
                (e) => ListTile(
                  title: Text(e),
                  onTap: () => Navigator.pop(context, e),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _taskDays = selected;
      });
    }
  }

  void _openRingtonePicker(Color accentColor) async {
    // NOTE: This is a simple in-app list of names.
    // To hook into real iOS / Android system ringtones,
    // you can later replace this with a platform-specific plugin.
    final options = [
      'Default',
      'Chimes',
      'Signal',
      'Waves',
      'Alarm',
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Ringtone',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Divider(height: 1),
              ...options.map(
                (e) => ListTile(
                  title: Text(e),
                  trailing: e == _selectedRingtone
                      ? Icon(Icons.check, color: accentColor)
                      : null,
                  onTap: () => Navigator.pop(context, e),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedRingtone = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Color(widget.initialThemeColor ?? 0xFF43A047);
    final themeColorLight = Color.lerp(themeColor, Colors.white, 0.92)!;
    final themeColorChip = Color.lerp(themeColor, Colors.white, 0.75)!;

    return Scaffold(
      backgroundColor: themeColorLight,
      appBar: AppBar(
        backgroundColor: themeColorLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.initialEmoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              widget.initialName,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey.shade300,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            widget.initialEmoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  labelText: 'Habit name',
                                  border: InputBorder.none,
                                ),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextField(
                                controller: _descriptionController,
                                decoration: const InputDecoration(
                                  hintText: 'Description (Optional)',
                                  border: InputBorder.none,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Color'),
                      trailing: Icon(
                        Icons.circle,
                        color: themeColor,
                      ),
                      onTap: () {
                        // Color picker could be added later.
                      },
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Group'),
                      subtitle: Text('(Optional)'),
                      trailing: Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Goal Period',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Goal Period'),
                      subtitle: Text(_goalPeriod),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openGoalPeriodPicker,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Goal Value'),
                      subtitle: Text(
                        '${_formatGoalValue(_goalValue)} $_goalUnit / Day',
                      ),
                      onTap: _openGoalValueDialog,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Task Days'),
                      subtitle: Text(_taskDays),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openTaskDaysPicker,
                    ),
                    const SizedBox(height: 4),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '*Complete goal each selected day',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Habit Type',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: themeColorChip,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          _buildSegment(
                            label: 'Build',
                            selected: _isBuildType,
                            onTap: () {
                              setState(() {
                                _isBuildType = true;
                              });
                            },
                            themeColor: themeColor,
                          ),
                          _buildSegment(
                            label: 'Quit',
                            selected: !_isBuildType,
                            onTap: () {
                              setState(() {
                                _isBuildType = false;
                              });
                            },
                            themeColor: themeColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Time Range',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      children: [
                        _Chip(label: 'Anytime', selected: true, themeColor: themeColor, themeColorLight: themeColorChip),
                        _Chip(label: 'Morning', themeColor: themeColor, themeColorLight: themeColorChip),
                        _Chip(label: 'Afternoon', themeColor: themeColor, themeColorLight: themeColorChip),
                        _Chip(label: 'Evening', themeColor: themeColor, themeColorLight: themeColorChip),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Reminders'),
                      value: _remindersEnabled,
                      onChanged: (value) {
                        setState(() {
                          _remindersEnabled = value;
                        });
                      },
                    ),
                    if (_remindersEnabled) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Time',
                            style: TextStyle(fontSize: 16),
                          ),
                          TextButton.icon(
                            onPressed: _pickTime,
                            icon: const Icon(Icons.access_time),
                            label: Text(
                              _reminderTime.format(context),
                              style: TextStyle(color: themeColor),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Ringtone'),
                        subtitle: Text(_selectedRingtone),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openRingtonePicker(themeColor),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _memoController,
                        decoration: const InputDecoration(
                          hintText: 'Reminder message',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show memo after completion'),
                      value: _showMemoAfterCompletion,
                      onChanged: (value) {
                        setState(() {
                          _showMemoAfterCompletion = value;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('HabitBar Button'),
                      subtitle: const Text('Pop up keypad'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Placeholder for future behavior options.
                      },
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Chart Type',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: themeColorChip,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                _buildSegment(
                                  label: '📊',
                                  selected: _isBarChart,
                                  onTap: () {
                                    setState(() {
                                      _isBarChart = true;
                                    });
                                  },
                                  themeColor: themeColor,
                                ),
                                _buildSegment(
                                  label: '📈',
                                  selected: !_isBarChart,
                                  onTap: () {
                                    setState(() {
                                      _isBarChart = false;
                                    });
                                  },
                                  themeColor: themeColor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    const Text(
                      'Habit Term',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Start Date',
                              style: TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 6),
                            OutlinedButton(
                              onPressed: _pickStartDate,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                '${_startDate.toIso8601String().substring(0, 10)}',
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'End Date',
                              style: TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 6),
                            OutlinedButton(
                              onPressed: () {
                                if (_noEnd) {
                                  setState(() {
                                    _noEnd = false;
                                  });
                                  _pickEndDate();
                                } else {
                                  _pickEndDate();
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                _noEnd || _endDate == null
                                    ? 'No End'
                                    : _endDate!
                                        .toIso8601String()
                                        .substring(0, 10),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _saveHabit,
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSegment({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required Color themeColor,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? themeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color themeColor;
  final Color themeColorLight;

  const _Chip({
    required this.label,
    this.selected = false,
    required this.themeColor,
    required this.themeColorLight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? themeColor : themeColorLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : Colors.black54,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

