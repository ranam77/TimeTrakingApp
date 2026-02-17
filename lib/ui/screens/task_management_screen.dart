import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/providers/time_entry_provider.dart';
import '../../ui/widgets/add_task_dialog.dart';

class TaskManagementScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Manage Tasks'),backgroundColor: Colors.teal[800],
          foregroundColor: Colors.white),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, child) {
          if (provider.tasks.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Press + button to add yor first task.',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
          } else {
            return ListView.builder(
              itemCount: provider.tasks.length,
              itemBuilder: (context, index) {
                final tag = provider.tasks[index];
                return ListTile(
                  title: Text(tag.name),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      provider.deleteTask(tag.id);
                    },
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AddTaskDialog(
              onAdd: (newTask) {
                Provider.of<TimeEntryProvider>(
                  context,
                  listen: false,
                ).addTask(newTask);
                //Navigator.pop(context);
              },
            ),
          );
        },
        backgroundColor: Colors.yellow[800],
        child: Icon(Icons.add),
        tooltip: 'Add Task',
      ),
    );
  }
}
