class GroupTeacherModel {
  int id;
  String? courseName;
  String? image;
  String? teachername;
  int postStatus;
  int commentStatus;
  int needApprove;

  GroupTeacherModel({
    required this.id,
    required this.courseName,
    required this.image,
    required this.teachername,
    this.postStatus = 1,
    this.commentStatus = 1,
    this.needApprove = 0,
  });

  factory GroupTeacherModel.fromJson(dynamic json) {
    return GroupTeacherModel(
      teachername: json['teacher_name'],
      courseName: json['course_name'],
      id: json['id'],
      image: json['image'],
      postStatus: json['post_status'] ?? 0,
      commentStatus: json['comment_status'] ?? 0,
      needApprove: json['need_approve'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teacher_name': teachername,
      'course_name': courseName,
      'image': image,
      'post_status': postStatus,
      'comment_status': commentStatus,
      'need_approve': needApprove,
    };
  }
}
