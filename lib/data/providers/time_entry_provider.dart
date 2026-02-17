import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import '../../data/models/project.dart';
import '../../data/models/task.dart';
import '../../data/models/time_entry.dart';

class TimeEntryProvider with ChangeNotifier {
  final LocalStorage storage;
  List<TimeEntry> _entries = [];
  List<TimeEntry> get entries => _entries;
  List<Task> _tasks = [];
  List<Task> get tasks => _tasks;
  List<Project> _projects = [];
  List<Project> get projects => _projects;

  TimeEntryProvider(this.storage) {
    _loadAllFromStorage();
    _loadprojects();
    _loadTasks();
  }
  void _loadAllFromStorage() async {
    var data = storage.getItem('timeentries');
    if (data != null) {
      _entries = List<TimeEntry>.from(
        (data as List).map((item) => TimeEntry.fromJson(item)),
      );
      notifyListeners();
    }
  }

  void addEditTimeEntry(TimeEntry entry) {
    var index = _entries.indexWhere((element) => element.id == entry.id);
    if (index != -1) {
      _entries[index] = entry;
      _saveEntryToStorage();
      notifyListeners();
    } else {
      _entries.add(entry);
      _saveEntryToStorage();
      notifyListeners();
    }
  }


  void _loadprojects() async {
    var data = storage.getItem('projects');
    if (data != null) {
      _projects = List<Project>.from(
        (data as List).map((item) => Project.fromJson(item)),
      );
      notifyListeners();
    }
  }
  void addProject(Project project) {
    if (!_projects.any((p) => p.name == project.name)) {
      _projects.add(project);
      _saveProjectToStorage();
      notifyListeners();
    }else
      {
        notifyListeners();
      }
  }

  void deleteProject(String id) {
    _projects.removeWhere((project) => project.id == id);
    _saveProjectToStorage();
    notifyListeners();
  }
  void _saveProjectToStorage() {
    storage.setItem( 'projects', jsonEncode(_projects.map((e) => e.toJson()).toList()));
  }
  void _loadTasks() async {
    var data = storage.getItem('tasks');
    if (data != null) {
      _tasks = List<Task>.from(
        (data as List).map((item) => Task.fromJson(item)),
      );
      notifyListeners();
    }
  }
  void addTask(Task task) {
    if (!_tasks.any((t) => t.name == task.name)) {
      _tasks.add(task);
      _saveTaskToStorage();
      notifyListeners();
    }else
    {
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _saveTaskToStorage();
    notifyListeners();
  }
  void _saveTaskToStorage() {
    storage.setItem( 'tasks', jsonEncode(_tasks.map((e) => e.toJson()).toList()));
  }
  String getprojectname(String projectId) {
    String project_name =  projects.firstWhere((project) => project.id == projectId).name;
    return project_name;
  }

  String gettaskname(String taskId) {
    String task_name =  tasks.firstWhere((t) => t.id == taskId).name;
    return task_name;
  }
  void deleteEntry(String id) {
    _entries.removeWhere((t) => t.id == id);
    _saveEntryToStorage();
    notifyListeners();
  }
  void _saveEntryToStorage() {
    storage.setItem('timeentries', jsonEncode(_entries.map((e) => e.toJson()).toList()));
  }
  List<TimeEntry> getEntriesByProjectId(String projectId) {
    return _entries.where((entry) => entry.projectId == projectId).toList();
  }
}
