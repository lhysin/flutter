import 'package:flutter/material.dart';
import '../../../domain/entity/habit_entity.dart';

class HabitItemWidget extends StatelessWidget {
  const HabitItemWidget({
    required this.habit,
    required this.onToggle,
    super.key,
  });

  final HabitEntity habit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        leading: Checkbox(
          value: habit.isCompleted,
          onChanged: (_) => onToggle(),
          shape: const CircleBorder(),
        ),
        title: Text(
          habit.title,
          style: TextStyle(
            decoration: habit.isCompleted ? TextDecoration.lineThrough : null,
            color: habit.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Text(habit.description),
      ),
    );
  }
}
