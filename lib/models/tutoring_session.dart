class TutoringSession {
  final int id;
  final int enrollmentId;
  final int? paymentId;
  final DateTime scheduledAt;
  final int durationMin;
  final String? notes;

  TutoringSession({
    required this.id,
    required this.enrollmentId,
    this.paymentId,
    required this.scheduledAt,
    required this.durationMin,
    this.notes,
  });

  factory TutoringSession.fromJson(Map<String, dynamic> json) =>
      TutoringSession(
        id: json['id'] as int,
        enrollmentId: json['enrollmentId'] as int,
        paymentId: json['paymentId'] as int?,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        durationMin: json['durationMin'] as int,
        notes: json['notes'] as String?,
      );
}
