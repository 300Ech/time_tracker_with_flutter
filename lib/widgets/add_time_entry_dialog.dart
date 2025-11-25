import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/providers/project_provider.dart';
import 'package:time_tracker/providers/task_provider.dart';

class AddTimeEntryDialog extends StatefulWidget {
  const AddTimeEntryDialog({super.key});

  @override
  _AddTimeEntryDialogState createState() => _AddTimeEntryDialogState();
}

class _AddTimeEntryDialogState extends State<AddTimeEntryDialog> {
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final projectProvider = Provider.of<ProjectProvider>(context);
    final taskProvider = Provider.of<TaskProvider>(context);

    final availableTasks = taskProvider.tasks;

    return AlertDialog(
      title: const Text('Add Time Entry'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedProjectId,
              decoration: const InputDecoration(labelText: 'Project'),
              items: projectProvider.projects.map((project) {
                return DropdownMenuItem<String>(
                  value: project.id,
                  child: Text(project.name),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  _selectedProjectId = value;
                });
              },
            ),
            SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _selectedTaskId,
              decoration: const InputDecoration(labelText: 'Task'),
              items: availableTasks.map((task) {
                return DropdownMenuItem<String>(
                  value: task.id,
                  child: Text(task.name),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  _selectedTaskId = value;
                });
              },
            ),
            SizedBox(height: 16),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Date'),
              subtitle: Text(
                '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
              ),
              trailing: Icon(Icons.calendar_today),
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (picked != null && picked != _selectedDate) {
                  setState(() {
                    _selectedDate = picked;
                  });
                }
              },
            ),
            SizedBox(height: 16),

            TextField(
              controller: _timeController,
              decoration: const InputDecoration(
                labelText: 'Time (hours)',
                hintText: '0.0',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            SizedBox(height: 16),

            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          child: const Text('Add'),
          onPressed: () {
            final timeText = _timeController.text;
            final note = _noteController.text;

            if (_selectedProjectId != null &&
                _selectedTaskId != null &&
                timeText.isNotEmpty) {
              double totalTime = double.tryParse(timeText) ?? 0.0;

              if (totalTime > 0) {
                Navigator.of(context).pop({
                  'projectId': _selectedProjectId,
                  'taskId': _selectedTaskId,
                  'date': _selectedDate,
                  'totalTime': totalTime,
                  'note': note,
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please enter a valid time greater than 0'),
                  ),
                );
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Please select project, task, and enter time'),
                ),
              );
            }
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    _timeController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
