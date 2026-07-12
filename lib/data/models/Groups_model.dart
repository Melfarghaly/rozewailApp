class GroupModel {
  int id;
  String? name;
  String? image;
  String? teachername;
  int postStatus;
  int commentStatus;
  int needApprove;

  GroupModel({
    required this.id,
    required this.name,
    required this.image,
    required this.teachername,
    this.postStatus = 0,
    this.commentStatus = 0,
    this.needApprove = 0,
  });

  factory GroupModel.fromJson(dynamic json) {
    return GroupModel(
      id: json['id'],
      name: json['course_name'],
      teachername: json['teacher_name'],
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
      'course_name': name,
      'image': image,
      'post_status': postStatus,
      'comment_status': commentStatus,
      'need_approve': needApprove,
    };
  }
}
