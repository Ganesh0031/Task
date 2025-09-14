import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../controller/task_bloc.dart';
import '../controller/task_event.dart';
import '../controller/task_state.dart';


class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasks());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        final theme = state.isDarkMode ? ThemeData.dark() : ThemeData.light();

        return Theme(
          data: theme,
          child: Scaffold(
            appBar: AppBar(
              title: const Text("Tasks"),
              backgroundColor: state.isDarkMode ? Colors.grey[900] : Colors.yellow,
              actions: [
                IconButton(
                  icon: Icon(
                      state.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                  onPressed: () =>
                      context.read<TaskBloc>().add(ToggleTheme()),
                ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              context.read<TaskBloc>().add(AddTask(value));
                              _controller.clear();
                            }
                          },
                          decoration: InputDecoration(
                            hintText: "Enter a new task",
                            border: const OutlineInputBorder(),
                            isDense: true,
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.yellow, width: 2), // Yellow border
                              borderRadius: BorderRadius.circular(4), // optional rounded corners
                            ),
                          ),

                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          if (_controller.text.isNotEmpty) {
                            context.read<TaskBloc>().add(AddTask(_controller.text));
                            _controller.clear();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // optional
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8), // optional rounded corners
                          ),
                        ),
                        child: const Text("Add"),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: state.tasks.isEmpty
                      ? const Center(child: Text("No tasks yet — add one!"))
                      : ListView.builder(
                    itemCount: state.tasks.length,
                    itemBuilder: (context, index) {
                      final task = state.tasks[index];
                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: task["completed"],
                            onChanged: (_) => context
                                .read<TaskBloc>()
                                .add(ToggleTask(index)),
                          ),
                          title: Text(
                            task["title"],
                            style: TextStyle(
                              decoration: task["completed"]
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task["completed"]
                                  ? Colors.grey
                                  : (state.isDarkMode
                                  ? Colors.white
                                  : Colors.black),
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => context
                                .read<TaskBloc>()
                                .add(DeleteTask(index)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
