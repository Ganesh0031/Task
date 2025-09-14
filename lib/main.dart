import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task/screen/taskscreen.dart';
import 'controller/task_bloc.dart';
import 'controller/task_event.dart';


void main() {
  runApp(
    BlocProvider(
      create: (_) => TaskBloc()..add(LoadTasks()), // load tasks at startup
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TaskScreen(),
    );
  }
}
