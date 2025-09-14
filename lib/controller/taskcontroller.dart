import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc() : super(const TaskState(tasks: [], isDarkMode: false)) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<ToggleTask>(_onToggleTask);
    on<DeleteTask>(_onDeleteTask);
    on<ToggleTheme>(_onToggleTheme);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString("tasks");
    List<Map<String, dynamic>> loadedTasks = [];

    if (savedData != null) {
      final List<dynamic> decoded = jsonDecode(savedData);
      loadedTasks = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    emit(state.copyWith(tasks: loadedTasks));
  }

  Future<void> _saveTasks(List<Map<String, dynamic>> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("tasks", jsonEncode(tasks));
  }

  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    final updatedTasks = List<Map<String, dynamic>>.from(state.tasks)
      ..add({"title": event.title, "completed": false});

    await _saveTasks(updatedTasks);
    emit(state.copyWith(tasks: updatedTasks));
  }

  Future<void> _onToggleTask(ToggleTask event, Emitter<TaskState> emit) async {
    final updatedTasks = List<Map<String, dynamic>>.from(state.tasks);
    updatedTasks[event.index]["completed"] =
    !updatedTasks[event.index]["completed"];

    await _saveTasks(updatedTasks);
    emit(state.copyWith(tasks: updatedTasks));
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    final updatedTasks = List<Map<String, dynamic>>.from(state.tasks)
      ..removeAt(event.index);

    await _saveTasks(updatedTasks);
    emit(state.copyWith(tasks: updatedTasks));
  }

  void _onToggleTheme(ToggleTheme event, Emitter<TaskState> emit) {
    emit(state.copyWith(isDarkMode: !state.isDarkMode));
  }
}
