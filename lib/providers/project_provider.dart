import 'package:flutter/foundation.dart';
import '../models/project_model.dart';
import 'package:localstorage/localstorage.dart';
import 'dart:convert';

class ProjectProvider with ChangeNotifier {
  final LocalStorage storage;
  List<Project> _projects = [];

  List<Project> get projects => _projects;

  ProjectProvider(this.storage) {
    _loadProjectsFromStorage();
  }

  Future<void> _loadProjectsFromStorage() async {
    var storedProjects = storage.getItem('projects');
    if (storedProjects != null) {
      _projects = List<Project>.from(
        (storedProjects as List).map((item) => Project.fromJson(item)),
      );
      notifyListeners();
    }
  }

  void _saveProjectsToStorage() {
    storage.setItem(
      'projects',
      jsonEncode(_projects.map((p) => p.toJson()).toList()),
    );
  }

  // Add a project
  void addProject(Project project) {
    _projects.add(project);
    _saveProjectsToStorage();
    notifyListeners();
  }

  // Delete a project by index
  void deleteProject(int index) {
    if (index >= 0 && index < _projects.length) {
      _projects.removeAt(index);
      _saveProjectsToStorage();
      notifyListeners();
    }
  }

  // Delete a project by id
  void deleteProjectById(String id) {
    _projects.removeWhere((project) => project.id == id);
    _saveProjectsToStorage();
    notifyListeners();
  }

  // Update a project
  void updateProject(String id, Project updatedProject) {
    int index = _projects.indexWhere((p) => p.id == id);
    if (index != -1) {
      _projects[index] = updatedProject;
      _saveProjectsToStorage();
      notifyListeners();
    }
  }

  // Get project by id
  Project? getProjectById(String id) {
    try {
      return _projects.firstWhere((project) => project.id == id);
    } catch (e) {
      return null;
    }
  }
}
