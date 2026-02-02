import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitCompletionPage extends StatefulWidget {
  final Habit habit;
  final DateTime date;

  const HabitCompletionPage({
    super.key,
    required this.habit,
    required this.date,
  });

  @override
  State<HabitCompletionPage> createState() => _HabitCompletionPageState();
}

class _HabitCompletionPageState extends State<HabitCompletionPage> {
  late int _count;
  final int _goal = 1;

  @override
  void initState() {
    super.initState();
    _count = widget.habit.isCompletedOn(widget.date) ? 1 : 0;
  }

  void _updateCompletionFromCount() {
    final isCurrentlyCompleted = widget.habit.isCompletedOn(widget.date);
    final shouldBeCompleted = _count >= _goal;
    if (isCurrentlyCompleted != shouldBeCompleted) {
      setState(() {
        widget.habit.toggleCompletion(widget.date);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.green.shade600;

    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        backgroundColor: Colors.green.shade50,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.habit.emoji.isEmpty ? '✅' : widget.habit.emoji),
            const SizedBox(width: 8),
            Text(
              widget.habit.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    themeColor,
                    themeColor.withOpacity(0.3),
                    themeColor,
                  ],
                ),
              ),
              child: Center(
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.habit.emoji.isEmpty
                            ? '✅'
                            : widget.habit.emoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () {
                              setState(() {
                                if (_count > 0) _count--;
                              });
                              _updateCompletionFromCount();
                            },
                            icon: const Icon(Icons.remove),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              '$_count',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                if (_count < _goal) _count++;
                              });
                              _updateCompletionFromCount();
                            },
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '/$_goal',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton.small(
                  heroTag: 'reset',
                  backgroundColor: Colors.green.shade100,
                  onPressed: () {
                    setState(() {
                      _count = 0;
                    });
                    _updateCompletionFromCount();
                  },
                  child: Icon(Icons.refresh, color: themeColor),
                ),
                const SizedBox(width: 32),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
                  ),
                  onPressed: () {
                    _updateCompletionFromCount();
                    Navigator.pop(context, true);
                  },
                  child: const Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 32),
                FloatingActionButton.small(
                  heroTag: 'confirm',
                  backgroundColor: Colors.green.shade100,
                  onPressed: () {
                    setState(() {
                      _count = _goal;
                    });
                    _updateCompletionFromCount();
                    Navigator.pop(context, true);
                  },
                  child: Icon(Icons.check, color: themeColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

