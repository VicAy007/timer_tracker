import 'package:material_ui/material_ui.dart';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

class TimeEntryProvider with ChangeNotifier {
  static const String _entriesKey = 'time_entries_v1';
  static const String _projectsKey = 'projects_v1';
  static const String _tasksKey = 'tasks_v1';

  List<TimeEntry> _entries = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];

  List<TimeEntry> get entries => List.unmodifiable(_entries);
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);

  Map<String, List<TimeEntry>> get entriesGroupedByProject =>
      groupBy(_entries, (entry) => entry.projectId);

  TimeEntryProvider() {
    loadFromStorage();
  }

  void loadFromStorage() {
    final rawEntries = localStorage.getItem(_entriesKey);
    final rawProjects = localStorage.getItem(_projectsKey);
    final rawTasks = localStorage.getItem(_tasksKey);

    if (rawEntries != null) {
      final decoded = jsonDecode(rawEntries) as List<dynamic>;
      _entries = decoded
          .map((item) => TimeEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (rawProjects != null) {
      final decoded = jsonDecode(rawProjects) as List<dynamic>;
      _projects = decoded
          .map((item) => Project.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      _projects = const [
        Project(id: 'proj-1', name: 'Project 1'),
        Project(id: 'proj-2', name: 'Project 2'),
        Project(id: 'proj-3', name: 'Project 3'),
      ];
      _saveProjects();
    }

    if (rawTasks != null) {
      final decoded = jsonDecode(rawTasks) as List<dynamic>;
      _tasks = decoded
          .map((item) => Task.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      _tasks = const [
        Task(id: 'task-1', name: 'Task 1'),
        Task(id: 'task-2', name: 'Task 2'),
        Task(id: 'task-3', name: 'Task 3'),
      ];
      _saveTasks();
    }

    notifyListeners();
  }

  void _saveEntries() {
    localStorage.setItem(
      _entriesKey,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  void _saveProjects() {
    localStorage.setItem(
      _projectsKey,
      jsonEncode(_projects.map((p) => p.toJson()).toList()),
    );
  }

  void _saveTasks() {
    localStorage.setItem(
      _tasksKey,
      jsonEncode(_tasks.map((t) => t.toJson()).toList()),
    );
  }

  void addTimeEntry(TimeEntry entry) {
    _entries.add(entry);
    _saveEntries();
    notifyListeners();
  }

  void deleteTimeEntry(String id) {
    _entries.removeWhere((entry) => entry.id == id);
    _saveEntries();
    notifyListeners();
  }

  void addProject(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _projects.add(
      Project(id: DateTime.now().microsecondsSinceEpoch.toString(), name: trimmed),
    );
    _saveProjects();
    notifyListeners();
  }

  void deleteProject(String id) {
    _projects.removeWhere((project) => project.id == id);
    _saveProjects();
    notifyListeners();
  }

  void addTask(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _tasks.add(
      Task(id: DateTime.now().microsecondsSinceEpoch.toString(), name: trimmed),
    );
    _saveTasks();
    notifyListeners();
  }

void deleteTask(String id) {
  _tasks = _tasks.where((task) => task.id != id).toList();
  _saveTasks();
  notifyListeners();
}


  String projectNameById(String id) =>
      _projects.firstWhereOrNull((p) => p.id == id)?.name ?? id;

  String taskNameById(String id) =>
      _tasks.firstWhereOrNull((t) => t.id == id)?.name ?? id;
}
