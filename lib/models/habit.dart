class Habit {
  final String id;
  final String name;
  final DateTime createdAt;
  final String emoji;
  final double goalValue;
  final String goalUnit;
  /// Optional Health app data type for sync: "steps", "water", "sleep".
  /// When set, home page shows value from Health (e.g. 2500/10000 steps).
  final String? healthDataType;
  List<DateTime> completeDays;

  Habit({
    required this.id,
    required this.name,
    required this.createdAt,
    this.emoji = '',
    this.goalValue = 1,
    this.goalUnit = 'time',
    this.healthDataType,
    List<DateTime>? completeDays,
  }) : completeDays = completeDays ?? [];

  void toggleCompletion(DateTime date) {
    final existingIndex = completeDays.indexWhere((d) =>
        d.year == date.year &&
        d.month == date.month &&
        d.day == date.day);
    
    if (existingIndex >= 0) {
      completeDays.removeAt(existingIndex);
    } else {
      completeDays.add(DateTime(date.year, date.month, date.day));
    }
  }

  bool isCompletedOn(DateTime date) {
    return completeDays.any((d) =>
        d.year == date.year &&
        d.month == date.month &&
        d.day == date.day);
  }
}
