import 'package:flutter/foundation.dart';
import '../models/time_entry_model.dart';
import 'package:localstorage/localstorage.dart';
import 'dart:convert';

class TimeEntryProvider with ChangeNotifier {
  final LocalStorage storage;
  List<TimeEntry> _entries = [];

  List<TimeEntry> get entries => _entries;

  TimeEntryProvider(this.storage) {
    _loadEntriesFromStorage();
  }

  Future<void> _loadEntriesFromStorage() async {
    var storedEntries = storage.getItem('time_entries');
    if (storedEntries != null) {
      _entries = List<TimeEntry>.from(
        (storedEntries as List).map((item) => TimeEntry.fromJson(item)),
      );
      notifyListeners();
    }
  }

  void _saveEntriesToStorage() {
    storage.setItem(
      'time_entries',
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  // Add a time entry
  void addEntry(TimeEntry entry) {
    _entries.add(entry);
    _saveEntriesToStorage();
    notifyListeners();
  }

  // Delete a time entry by index
  void deleteEntry(int index) {
    if (index >= 0 && index < _entries.length) {
      _entries.removeAt(index);
      _saveEntriesToStorage();
      notifyListeners();
    }
  }

  // Delete a time entry by id
  void deleteEntryById(String id) {
    _entries.removeWhere((entry) => entry.id == id);
    _saveEntriesToStorage();
    notifyListeners();
  }

  // Update a time entry
  void updateEntry(String id, TimeEntry updatedEntry) {
    int index = _entries.indexWhere((e) => e.id == id);
    if (index != -1) {
      _entries[index] = updatedEntry;
      _saveEntriesToStorage();
      notifyListeners();
    }
  }

  // Get entry by id
  TimeEntry? getEntryById(String id) {
    try {
      return _entries.firstWhere((entry) => entry.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get entries by project id
  List<TimeEntry> getEntriesByProjectId(String projectId) {
    return _entries.where((entry) => entry.projectId == projectId).toList();
  }

  // Get entries by task id
  List<TimeEntry> getEntriesByTaskId(String taskId) {
    return _entries.where((entry) => entry.taskId == taskId).toList();
  }

  // Get entries grouped by project
  Map<String, List<TimeEntry>> getEntriesGroupedByProject() {
    Map<String, List<TimeEntry>> grouped = {};
    for (var entry in _entries) {
      if (!grouped.containsKey(entry.projectId)) {
        grouped[entry.projectId] = [];
      }
      grouped[entry.projectId]!.add(entry);
    }
    return grouped;
  }

  // Get total time for a project
  double getTotalTimeForProject(String projectId) {
    return _entries
        .where((entry) => entry.projectId == projectId)
        .fold(0.0, (sum, entry) => sum + entry.totalTime);
  }

  // Get total time for a task
  double getTotalTimeForTask(String taskId) {
    return _entries
        .where((entry) => entry.taskId == taskId)
        .fold(0.0, (sum, entry) => sum + entry.totalTime);
  }
}
