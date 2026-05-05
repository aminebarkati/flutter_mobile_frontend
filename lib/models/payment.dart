class Payment {
  final int id;
  final int userId;
  final double totalAmount;
  final DateTime? paidAt;
  final String? notes;

  Payment({
    required this.id,
    required this.userId,
    required this.totalAmount,
    this.paidAt,
    this.notes,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    final amount = json['totalAmount'];
    return Payment(
      id: json['id'] as int,
      userId: json['userId'] as int,
      totalAmount: amount is int
          ? amount.toDouble()
          : (amount as num).toDouble(),
      paidAt: json['paidAt'] != null
          ? DateTime.parse(json['paidAt'] as String)
          : null,
      notes: json['notes'] as String?,
    );
  }
}
