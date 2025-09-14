import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc() : super(const TaskState()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<ToggleTask>(_onToggleTask);
    on<DeleteTask>(_onDeleteTask);
    on<ToggleTheme>(_onToggleTheme);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString("tasks");
    final bool? savedTheme = prefs.getBool("darkMode");

    List<Map<String, dynamic>> loadedTasks = [];
    if (savedData != null) {
      final List decoded = jsonDecode(savedData);
      loadedTasks = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    emit(state.copyWith(
      tasks: loadedTasks,
      isDarkMode: savedTheme ?? false,
    ));
  }

  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    final updated = List<Map<String, dynamic>>.from(state.tasks)
      ..add({"title": event.title, "completed": false});
    await _saveTasks(updated, state.isDarkMode);
    emit(state.copyWith(tasks: updated));
  }
  Future<void> _onToggleTask(ToggleTask event, Emitter<TaskState> emit) async {
    final updated = List<Map<String, dynamic>>.from(state.tasks);
    final task = updated[event.index];
    updated[event.index] = {
      ...task,
      "completed": !task["completed"],
    };

    await _saveTasks(updated, state.isDarkMode);
    emit(state.copyWith(tasks: updated));
  }


  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    final updated = List<Map<String, dynamic>>.from(state.tasks)
      ..removeAt(event.index);
    await _saveTasks(updated, state.isDarkMode);
    emit(state.copyWith(tasks: updated));
  }

  Future<void> _onToggleTheme(ToggleTheme event, Emitter<TaskState> emit) async {
    final newTheme = !state.isDarkMode;
    await _saveTasks(state.tasks, newTheme);
    emit(state.copyWith(isDarkMode: newTheme));
  }

  Future<void> _saveTasks(List<Map<String, dynamic>> tasks, bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("tasks", jsonEncode(tasks));
    await prefs.setBool("darkMode", isDarkMode);
  }
}
