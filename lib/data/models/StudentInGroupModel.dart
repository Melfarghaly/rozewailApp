class StudentInGroupModel {
  final int stId;
  final String stName;
  final String? stMobile;
  final String? stEmail;
  final String? groupDays;
  final String? groupName;
  final bool enablePost;
  final bool enableComment;

  StudentInGroupModel({
    required this.stId,
    required this.stName,
    this.stMobile,
    this.stEmail,
    this.groupDays,
    this.groupName,
    this.enablePost = true,
    this.enableComment = true,
  });

  factory StudentInGroupModel.fromJson(Map<String, dynamic> json) {
    return StudentInGroupModel(
      stId: json['st_id'],
      stName: json['st_name'] ?? '',
      stMobile: json['st_mobile'],
      stEmail: json['st_email'],
      groupDays: json['group_days'],
      groupName: json['group_name'],
      enablePost: (json['enable_post'] ?? 1) == 1,
      enableComment: (json['enable_comment'] ?? 1) == 1,
    );
  }
}
