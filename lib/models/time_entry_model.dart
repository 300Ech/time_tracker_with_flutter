class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final DateTime date;
  final double totalTime;
  final String note;

  TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.date,
    required this.totalTime,
    required this.note,
  });

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      id: json['id'],
      projectId: json['project_id'],
      taskId: json['task_id'],
      date: DateTime.parse(json['date']),
      totalTime: json['total_time'],
      note: json['note'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'task_id': taskId,
      'date': date.toIso8601String(),
      'total_time': totalTime,
      'note': note,
    };
  }
}
