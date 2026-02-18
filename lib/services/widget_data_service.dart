import 'dart:convert';
import 'dart:io';

import 'package:home_widget/home_widget.dart';

import '../models/habit.dart';
import 'habit_service.dart';

/// App Group for iOS widget (must match Xcode and widget extension).
const String _iosAppGroupId = 'group.com.aungkokonaing.habitTracker.HabitWidget';

/// iOS widget kind for reloadTimelines.
const String _widgetKind = 'HabitWidget';

/// Call once at app startup (e.g. from main) so widget can read shared data.
Future<void> initWidgetData() async {
  if (!Platform.isIOS) return;
  await HomeWidget.setAppGroupId(_iosAppGroupId);
  await updateHabitWidgetData();
}

/// Compute today's progress and habit list, write to App Group, and refresh the widget.
/// Call after habits or completions change.
Future<void> updateHabitWidgetData() async {
  if (!Platform.isIOS) return;
  final habits = HabitService().habits;
  final today = DateTime.now();
  final todayNormalized = DateTime(today.year, today.month, today.day);

  int completed = 0;
  final list = <Map<String, dynamic>>[];

  for (final habit in habits) {
    final done = habit.isCompletedOn(todayNormalized);
    if (done) completed++;
    list.add({
      'name': habit.name,
      'emoji': habit.emoji,
      'completed': done,
    });
  }

  final total = habits.length;

  await HomeWidget.saveWidgetData<int>('completed', completed);
  await HomeWidget.saveWidgetData<int>('total', total);
  await HomeWidget.saveWidgetData<String>(
    'habitList',
    list.isEmpty ? '[]' : jsonEncode(list),
  );

  await HomeWidget.updateWidget(iOSName: _widgetKind);
}
