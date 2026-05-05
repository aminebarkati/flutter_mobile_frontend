class Student {
  final int id;
  final int userId;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? email;

  Student({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.email,
  });

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: json['id'] as int,
    userId: json['userId'] as int,
    firstName: json['firstName'] as String,
    lastName: json['lastName'] as String,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
  );
}
