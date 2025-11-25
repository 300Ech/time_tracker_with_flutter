import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/providers/time_entry_provider.dart';
import '/providers/project_provider.dart';
import '/providers/task_provider.dart';
import '/widgets/add_time_entry_dialog.dart';
import '/models/time_entry_model.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Time Tracking"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: "All Entries"),
            Tab(text: "Grouped by Projects"),
          ],
        ),
      ),
      drawer: _buildDrawer(context),
      body: TabBarView(
        controller: _tabController,
        children: [AllEntriesScreen(), GroupedByProjectsScreen()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddTimeEntryDialog(context);
        },
        tooltip: 'Add Time Entry',
        backgroundColor: Colors.amber,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddTimeEntryDialog(BuildContext context) {
    final projectProvider = Provider.of<ProjectProvider>(
      context,
      listen: false,
    );
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    if (projectProvider.projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please create a project first!'),
          action: SnackBarAction(
            label: 'Go to Projects',
            onPressed: () {
              Navigator.pushNamed(context, '/projects');
            },
          ),
        ),
      );
      return;
    }

    if (taskProvider.tasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please create a task first!'),
          action: SnackBarAction(
            label: 'Go to Tasks',
            onPressed: () {
              Navigator.pushNamed(context, '/tasks');
            },
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AddTimeEntryDialog();
      },
    ).then((entryData) {
      if (entryData != null && entryData is Map<String, dynamic>) {
        final entry = TimeEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          projectId: entryData['projectId'],
          taskId: entryData['taskId'],
          date: entryData['date'],
          totalTime: entryData['totalTime'],
          note: entryData['note'] ?? '',
        );
        Provider.of<TimeEntryProvider>(context, listen: false).addEntry(entry);
      }
    });
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 43, 145, 72),
            ),
            child: Center(
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.folder, color: Colors.black),
            title: Text('Projects'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/projects');
            },
          ),
          ListTile(
            leading: Icon(Icons.note, color: Colors.black),
            title: Text('Tasks'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/tasks');
            },
          ),
        ],
      ),
    );
  }
}

class AllEntriesScreen extends StatelessWidget {
  const AllEntriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer3<TimeEntryProvider, ProjectProvider, TaskProvider>(
      builder: (context, entryProvider, projectProvider, taskProvider, child) {
        if (entryProvider.entries.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 20),
                Icon(Icons.hourglass_empty, size: 64, color: Colors.grey),
                SizedBox(height: 20),
                Text(
                  "No time entries yet!",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  "Tap the + button to add your first entry.",
                  style: TextStyle(color: Colors.grey[600], fontSize: 18),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: entryProvider.entries.length,
          itemBuilder: (context, index) {
            final entry = entryProvider.entries[index];
            final project = projectProvider.projects.firstWhere(
              (p) => p.id == entry.projectId,
              orElse: () => projectProvider.projects.first,
            );
            final task = taskProvider.tasks.firstWhere(
              (t) => t.id == entry.taskId,
              orElse: () => taskProvider.tasks.first,
            );

            return Card(
              margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: ListTile(
                title: Text(task.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Project: ${project.name}'),
                    Text(
                      'Date: ${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')}',
                    ),
                    Text('Time: ${entry.totalTime.toStringAsFixed(1)}h'),
                    if (entry.note.isNotEmpty) Text('Note: ${entry.note}'),
                  ],
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    entryProvider.deleteEntry(index);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class GroupedByProjectsScreen extends StatelessWidget {
  const GroupedByProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<TimeEntryProvider, ProjectProvider, TaskProvider>(
      builder: (context, entryProvider, projectProvider, taskProvider, child) {
        if (entryProvider.entries.isEmpty) {
          return Center(
            child: Text(
              'No time entries yet!',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        final groupedEntries = entryProvider.getEntriesGroupedByProject();

        return ListView(
          children: groupedEntries.entries.map((entry) {
            final projectId = entry.key;
            final entries = entry.value;
            final project = projectProvider.projects.firstWhere(
              (p) => p.id == projectId,
              orElse: () => projectProvider.projects.first,
            );
            final totalTime = entryProvider.getTotalTimeForProject(projectId);

            return ExpansionTile(
              title: Text(
                project.name,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Total: ${totalTime.toStringAsFixed(1)}h • ${entries.length} entries',
              ),
              children: entries.map((entry) {
                final task = taskProvider.tasks.firstWhere(
                  (t) => t.id == entry.taskId,
                  orElse: () => taskProvider.tasks.first,
                );
                return ListTile(
                  title: Text(task.name),
                  subtitle: Text(
                    '${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')} • ${entry.totalTime.toStringAsFixed(1)}h',
                  ),
                );
              }).toList(),
            );
          }).toList(),
        );
      },
    );
  }
}
