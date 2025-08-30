import 'dart:ffi'; // Not required in this file unless you're using FFI (can be removed)

import 'package:cloud_firestore/cloud_firestore.dart'; // For Firestore database
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // State management
import 'package:table_calendar/table_calendar.dart'; // Calendar widget
import 'package:myapp/models/tasks.dart'; // Task model
import 'package:myapp/services/task_service.dart'; // Service for handling tasks (Firestore etc.)
import 'package:myapp/providers/task_provider.dart'; // Provider class for managing tasks

// Main Home Page Widget
class Home_Page extends StatefulWidget {
  const Home_Page({super.key});

  @override
  State<Home_Page> createState() => _Home_PageState();
}

class _Home_PageState extends State<Home_Page> {
  // Controller to capture text input for new tasks
  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load tasks from provider after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Top navigation bar
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // App logo
            Expanded(child: Image.asset('assets/rdplogo.png', height: 80)),
            // App title
            const Text(
              'Daily Planner',
              style: TextStyle(
                fontFamily: 'Caveat',
                fontSize: 32,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),

      // Body section
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Calendar widget
                  TableCalendar(
                    calendarFormat: CalendarFormat.week, // Show week view
                    focusedDay: DateTime.now(),
                    firstDay: DateTime(2025),
                    lastDay: DateTime(2026),
                  ),

                  // Consumer listens to TaskProvider for tasks list
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      return Flexible(
                        child: buildTaskItem(
                          taskProvider.tasks,
                          taskProvider.removeTask,
                          taskProvider.updateTask,
                        ),
                      );
                    },
                  ),

                  // Consumer for adding new tasks
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      return buildAddTaskSection(nameController, () async {
                        await taskProvider.addTask(nameController.text); // Add task
                        nameController.clear(); // Clear input field
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Side drawer (empty for now)
      drawer: Drawer(),
    );
  }
}

// Widget for adding tasks (TextField + Button)
Widget buildAddTaskSection(nameController, addTask) {
  return Container(
    decoration: BoxDecoration(color: Colors.white),
    child: Row(
      children: [
        // Input field for new task
        Expanded(
          child: Container(
            child: TextField(
              maxLength: 32,
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Add Task',
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ),
        // Add button
        ElevatedButton(onPressed: addTask, child: Text('Add Task')),
      ],
    ),
  );
}

// Widget that displays the list of tasks
Widget buildTaskItem(
  List<Task> tasks,
  Function(int) removeTasks, // Function to delete task
  Function(int, bool) updateTask, // Function to update (check/uncheck) task
) {
  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(), // Disable internal scrolling
    itemCount: tasks.length,
    itemBuilder: (context, index) {
      final task = tasks[index];
      final isEven = index % 2 == 0; // Alternate row color

      return Padding(
        padding: EdgeInsets.all(1.0),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          tileColor: isEven ? Colors.blue : Colors.green, // Row color
          leading: Icon(
            task.completed ? Icons.check_circle : Icons.circle_outlined, // Status icon
          ),
          title: Text(
            task.name,
            style: TextStyle(
              // Strike-through if task completed
              decoration: task.completed ? TextDecoration.lineThrough : null,
              fontSize: 22,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Checkbox to mark task complete/incomplete
              Checkbox(
                value: task.completed,
                onChanged: (value) => {updateTask(index, value!)},
              ),
              // Delete button
              IconButton(
                icon: Icon(Icons.delete),
                onPressed: () => removeTasks(index),
              ),
            ],
          ),
        ),
      );
    },
  );
}
