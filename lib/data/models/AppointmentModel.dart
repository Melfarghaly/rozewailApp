class AppointmentModel {
  final String groupDays;
  final String groupName;
  final String fromHour;
  final String toHour;
  final String courseName;
  final String teacherName;

  const AppointmentModel({
    required this.groupDays,
    required this.groupName,
    required this.fromHour,
    required this.toHour,
    required this.courseName,
    required this.teacherName,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      groupDays: json['group_days'] ?? '',
      groupName: json['group_name'] ?? '',
      fromHour: json['from_hour'] ?? '',
      toHour: json['to_hour'] ?? '',
      courseName: json['course_name'] ?? '',
      teacherName: json['teacher_name'] ?? '',
    );
  }

  List<String> get days => groupDays
      .split(',')
      .map((d) => d.trim())
      .where((d) => d.isNotEmpty)
      .toList();

  bool get hasTime => fromHour.isNotEmpty && fromHour != '00:00:00';
}
