import 'package:equatable/equatable.dart';

class TaskState extends Equatable {
  final List<Map<String, dynamic>> tasks;
  final bool isDarkMode;

  const TaskState({
    this.tasks = const [],
    this.isDarkMode = false,
  });

  TaskState copyWith({
    List<Map<String, dynamic>>? tasks,
    bool? isDarkMode,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  @override
  List<Object?> get props => [tasks, isDarkMode];
}
