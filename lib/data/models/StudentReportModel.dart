class StudentReportModel {
  final List<ExamMarkModel> marks;
  final List<AttendanceRecordModel> centerAttends;
  final List<AttendanceRecordModel> centerAbsence;
  final List<VideoRecordModel> onlineVideos;

  const StudentReportModel({
    required this.marks,
    required this.centerAttends,
    required this.centerAbsence,
    required this.onlineVideos,
  });

  factory StudentReportModel.fromJson(Map<String, dynamic> json) {
    return StudentReportModel(
      marks: (json['marks'] as List? ?? [])
          .map((e) => ExamMarkModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      centerAttends: (json['center_attends'] as List? ?? [])
          .map((e) =>
              AttendanceRecordModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      centerAbsence: (json['center_absence'] as List? ?? [])
          .map((e) =>
              AttendanceRecordModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      onlineVideos: (json['online_videos'] as List? ?? [])
          .map((e) => VideoRecordModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  int get totalAttendance => centerAttends.length;
  int get totalAbsence => centerAbsence.length;

  double get attendanceRate {
    final total = totalAttendance + totalAbsence;
    return total == 0 ? 0 : (totalAttendance / total) * 100;
  }

  double get avgPercentage {
    if (marks.isEmpty) return 0;
    return marks.fold<double>(0, (s, m) => s + m.percentage) /
        marks.length;
  }
}

// ── Exam Mark ─────────────────────────────────────────────────────────────────

class ExamMarkModel {
  final int id;
  final double percentage;
  final int marks;
  final int? fullMark;
  final String title;
  final String courseName;
  final String teacherName;
  final String createdAt;

  const ExamMarkModel({
    required this.id,
    required this.percentage,
    required this.marks,
    this.fullMark,
    required this.title,
    required this.courseName,
    required this.teacherName,
    required this.createdAt,
  });

  factory ExamMarkModel.fromJson(Map<String, dynamic> json) {
    return ExamMarkModel(
      id: json['id'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
      marks: json['marks'] ?? 0,
      fullMark: json['full_mark'],
      title: json['title'] ?? '',
      courseName: json['c_name'] ?? '',
      teacherName: json['t_name'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  String get scoreText =>
      fullMark != null ? '$marks / $fullMark' : '$marks';
}

// ── Attendance Record ─────────────────────────────────────────────────────────

class AttendanceRecordModel {
  final int id;
  final String? groupName;
  final String? courseName;
  final String? teacherName;
  final String status;
  final String createdAt;

  const AttendanceRecordModel({
    required this.id,
    this.groupName,
    this.courseName,
    this.teacherName,
    required this.status,
    required this.createdAt,
  });

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    return AttendanceRecordModel(
      id: json['id'] ?? 0,
      groupName: json['group_name'],
      courseName: json['c_name'],
      teacherName: json['t_name'],
      status: json['status'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

// ── Video Record ──────────────────────────────────────────────────────────────

class VideoRecordModel {
  final int id;
  final String? title;
  final String? groupName;
  final String? courseName;
  final String? teacherName;
  final String createdAt;

  const VideoRecordModel({
    required this.id,
    this.title,
    this.groupName,
    this.courseName,
    this.teacherName,
    required this.createdAt,
  });

  factory VideoRecordModel.fromJson(Map<String, dynamic> json) {
    return VideoRecordModel(
      id: json['id'] ?? 0,
      title: json['title'],
      groupName: json['group_name'],
      courseName: json['c_name'],
      teacherName: json['t_name'],
      createdAt: json['created_at'] ?? '',
    );
  }

  String get displayTitle =>
      (title?.isNotEmpty == true ? title! : null) ??
      (groupName?.isNotEmpty == true ? groupName! : 'فيديو');
}
