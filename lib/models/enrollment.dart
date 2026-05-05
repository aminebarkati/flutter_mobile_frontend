class Enrollment {
  final int id;
  final int studentId;
  final int classId;
  final DateTime? enrolledAt;
  final String? status;

  Enrollment({
    required this.id,
    required this.studentId,
    required this.classId,
    this.enrolledAt,
    this.status,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) => Enrollment(
    id: json['id'] as int,
    studentId: json['studentId'] as int,
    classId: json['classId'] as int,
    enrolledAt: json['enrolledAt'] != null
        ? DateTime.parse(json['enrolledAt'] as String)
        : null,
    status: json['status'] as String?,
  );
}
