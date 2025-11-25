import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/widgets/add_project_dialog.dart';
import 'package:time_tracker/providers/project_provider.dart';
import 'package:time_tracker/models/project_model.dart';

class ProjectManagementScreen extends StatelessWidget {
  const ProjectManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Projects'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ProjectProvider>(
        builder: (context, projectProvider, child) {
          return ListView.builder(
            itemCount: projectProvider.projects.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(projectProvider.projects[index].name),
                trailing: IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () {
                    _showDeleteConfirmation(context, projectProvider, index);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddProjectDialog(context);
        },
        tooltip: 'Add Project',
        backgroundColor: Colors.amber,
        child: Icon(Icons.add),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    ProjectProvider projectProvider,
    int index,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Project'),
        content: Text('Are you sure you want to delete this project?'),
        actions: [
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () {
              projectProvider.deleteProject(index);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _showAddProjectDialog(BuildContext context) {
    final projectProvider = Provider.of<ProjectProvider>(
      context,
      listen: false,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AddProjectDialog();
      },
    ).then((projectName) {
      if (projectName != null && projectName.isNotEmpty) {
        final project = Project(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: projectName,
        );
        projectProvider.addProject(project);
      }
    });
  }
}
