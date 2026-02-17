import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timetrackingapp/ui/widgets/add_project_dialog.dart';
import '../../data/providers/time_entry_provider.dart';

class ProjectManagementScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Projects'),backgroundColor: Colors.teal[800],
          foregroundColor: Colors.white
      ),
      body: Consumer<TimeEntryProvider>(
        builder: (context, provider, child) {
          if (provider.projects.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Press + button to add yor first project.',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
          }else {
            return ListView.builder(
              itemCount: provider.projects.length,
              itemBuilder: (context, index) {
                final tag = provider.projects[index];
                return ListTile(
                  title: Text(tag.name),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      provider.deleteProject(tag.id);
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
            builder: (context) => AddProjectDialog(
              onAdd: (newproject) {
                Provider.of<TimeEntryProvider>(context, listen: false).addProject(newproject);
               // Navigator.pop(context);
              },
            ),
          );
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.yellow[800],
        tooltip: 'Add Project',
      ),
    );
  }
}