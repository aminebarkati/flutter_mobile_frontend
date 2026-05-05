class TutoringClass {
  final int id;
  final int userId;
  final String name;
  final String? subject;
  final double hourlyRate;

  TutoringClass({
    required this.id,
    required this.userId,
    required this.name,
    this.subject,
    required this.hourlyRate,
  });

  factory TutoringClass.fromJson(Map<String, dynamic> json) {
    final rate = json['hourlyRate'];
    return TutoringClass(
      id: json['id'] as int,
      userId: json['userId'] as int,
      name: json['name'] as String,
      subject: json['subject'] as String?,
      hourlyRate: rate is int ? rate.toDouble() : (rate as num).toDouble(),
    );
  }
}
