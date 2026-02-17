import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:timetrackingapp/ui/widgets/add_task_dialog.dart';
import '../../data/models/time_entry.dart';
import '../../data/providers/time_entry_provider.dart';
import '../widgets/add_project_dialog.dart';


class AddTimeEntryScreen extends StatefulWidget {
  TimeEntry? initialEntry;

  AddTimeEntryScreen({Key? key, this.initialEntry }) : super(key: key);

  @override
  _AddTimeEntryScreenState createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  DateTime _selectedDate = DateTime.now();
  final _formKey = GlobalKey<FormState>();
  String  _selectedprojectId = 'New';
  String  _selectedtasktId = 'New';
  double totalTime  = 0.0 ;
  String notes = '' ;
  String id = '' ;
  @override
  void initState() {
    super.initState();
    if(widget.initialEntry != null) {
      id = widget.initialEntry!.id;
      _selectedDate = widget.initialEntry!.date;
      totalTime = widget.initialEntry!.totalTime;
      notes = widget.initialEntry!.notes;
      _selectedprojectId = widget.initialEntry!.projectId;
      _selectedtasktId = widget.initialEntry!.taskId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timesProvider = Provider.of<TimeEntryProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text( id == '' ? 'Add Time Entry' : 'Edit Time Entry'),
        backgroundColor:   Colors.teal[800],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: buildProjectsDropdown(timesProvider),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: buildTasksDropdown(timesProvider),
              ),
              buildDateField(_selectedDate),
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TextFormField(
                  decoration: InputDecoration(labelText: 'Total Time (hours)'),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter total time';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    return null;
                  },
                  onSaved: (value) => totalTime = double.parse(value!),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TextFormField(
                  decoration: InputDecoration(labelText: 'Notes'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter some notes';
                    }
                    return null;
                  },
                  onSaved: (value) => notes = value!,
                ),
              ),

            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              if(_selectedtasktId!= 'New' && _selectedprojectId != 'New') {
                _formKey.currentState!.save();
                if (id == '') {
                  id = DateTime.now().toString();
                }
                Provider.of<TimeEntryProvider>(context, listen: false)
                    .addEditTimeEntry(TimeEntry(
                  id: id,
                  projectId: _selectedprojectId,
                  taskId: _selectedtasktId,
                  totalTime: totalTime,
                  date: _selectedDate,
                  notes: notes,
                ));
                Navigator.pop(context);
              }else
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Please select a project and task!')));
                }
            }else
              {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please fill in all required fields!')));
              }
          },
          child: Text('Save'),
        ),
      ),
    );
  }

  Widget buildProjectsDropdown(TimeEntryProvider provider) {
    return DropdownButtonFormField<String>(
      value: _selectedprojectId,
      onChanged: (newValue) {
        if (newValue == 'New') {
          showDialog(
            context: context,
            builder: (context) =>
                AddProjectDialog(onAdd: (newProject) {
                  setState(() {
                    _selectedprojectId = newProject.id;
                    provider.addProject(newProject);
                  });
                }),
          );
        } else {
          setState(() => _selectedprojectId = newValue!);
        }
      },
      items: provider.projects.map<DropdownMenuItem<String>>((pro) {
        return DropdownMenuItem<String>(
          value: pro.id,
          child: Text(pro.name),
        );
      }).toList()
        ..add(DropdownMenuItem(
          value: "New",
          child: Text("Add New Project"),
        )),
      decoration: InputDecoration(
        labelText: 'Project',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget buildTextField(TextEditingController controller, String label,
      TextInputType type,  String? Function(String?)? validator) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter some notes';
          }
          return null;
        },
        onSaved: (value) => notes = value!,
        decoration: InputDecoration(
          labelText: label, border: OutlineInputBorder(),),
        keyboardType: type ,
      ),
    );
  }

  Widget buildDateField(DateTime selectedDate) {
    return ListTile(
      title: Text("Date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}"),
      trailing: Icon(Icons.calendar_today),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null && picked != selectedDate) {
          setState(() {_selectedDate = picked;
          });
        }
      },
    );
  }

  Widget buildTasksDropdown(TimeEntryProvider provider) {
    return DropdownButtonFormField<String>(
      value: _selectedtasktId,
      onChanged: (newValue) {
        if (newValue == 'New') {
          showDialog(
            context: context,
            builder: (context) =>
                AddTaskDialog(onAdd: (newtask) {
                  setState(() {
                    _selectedtasktId = newtask.id;
                    provider.addTask(newtask);
                  });
                }),
          );
        } else {
          setState(() => _selectedtasktId = newValue!);
        }
      },
      items: provider.tasks.map<DropdownMenuItem<String>>((pro) {
        return DropdownMenuItem<String>(
          value: pro.id,
          child: Text(pro.name),
        );
      }).toList()
        ..add(DropdownMenuItem(
          value: "New",
          child: Text("Add New Task"),
        )),
      decoration: InputDecoration(
        labelText: 'Task',
        border: OutlineInputBorder(),
      ),
    );
  }
}


