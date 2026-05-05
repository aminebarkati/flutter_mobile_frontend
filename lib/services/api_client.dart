import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/auth_response.dart';
import '../models/enrollment.dart';
import '../models/payment.dart';
import '../models/student.dart';
import '../models/tutoring_class.dart';
import '../models/tutoring_session.dart';

class ApiClient {
  ApiClient._privateConstructor();
  static final ApiClient instance = ApiClient._privateConstructor();

  // Configure this to point to your backend. For Android emulator use 10.0.2.2
  static const String baseUrl = 'http://localhost:8080';

  String? token;
  int? userId;

  Map<String, String> _defaultHeaders() => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<AuthResponse> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl/auth/login');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (resp.statusCode != 200) {
      throw Exception('Login failed: ${resp.statusCode} - ${resp.body}');
    }
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final ar = AuthResponse.fromJson(json);
    token = ar.token;
    userId = ar.userId;
    return ar;
  }

  Future<AuthResponse> register(
    String firstName,
    String lastName,
    String email,
    String password,
  ) async {
    final uri = Uri.parse('$baseUrl/auth/register');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
      }),
    );
    if (resp.statusCode != 201) {
      throw Exception('Register failed: ${resp.statusCode} - ${resp.body}');
    }
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final ar = AuthResponse.fromJson(json);
    token = ar.token;
    userId = ar.userId;
    return ar;
  }

  void logout() {
    token = null;
    userId = null;
  }

  Exception _httpException(String action, http.Response resp) {
    return Exception('$action failed: ${resp.statusCode} - ${resp.body}');
  }

  List<dynamic> _extractContent(String body) {
    final json = jsonDecode(body);
    if (json is Map<String, dynamic> && json['content'] is List<dynamic>) {
      return json['content'] as List<dynamic>;
    }
    if (json is List<dynamic>) {
      return json;
    }
    return <dynamic>[];
  }

  Future<List<Student>> getStudents({int page = 0, int size = 20}) async {
    final uri = Uri.parse('$baseUrl/students?page=$page&size=$size');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw Exception(
        'Failed to load students: ${resp.statusCode} - ${resp.body}',
      );
    }
    final content = _extractContent(resp.body);
    return content
        .map((e) => Student.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Student> getStudentById(int id) async {
    final uri = Uri.parse('$baseUrl/students/$id');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load student', resp);
    }
    return Student.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<Student> createStudent({
    required String firstName,
    required String lastName,
    String? phone,
    String? email,
  }) async {
    final uri = Uri.parse('$baseUrl/students');
    final resp = await http.post(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'email': email,
      }),
    );
    if (resp.statusCode != 201) {
      throw _httpException('Create student', resp);
    }
    return Student.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<Student> updateStudent(
    int id, {
    required String firstName,
    required String lastName,
    String? phone,
    String? email,
  }) async {
    final uri = Uri.parse('$baseUrl/students/$id');
    final resp = await http.put(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'email': email,
      }),
    );
    if (resp.statusCode != 200) {
      throw _httpException('Update student', resp);
    }
    return Student.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<void> deleteStudent(int id) async {
    final uri = Uri.parse('$baseUrl/students/$id');
    final resp = await http.delete(uri, headers: _defaultHeaders());
    if (resp.statusCode != 204) {
      throw _httpException('Delete student', resp);
    }
  }

  Future<List<TutoringClass>> getClasses({int page = 0, int size = 50}) async {
    final uri = Uri.parse('$baseUrl/tutoring-classes?page=$page&size=$size');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load classes', resp);
    }
    final content = _extractContent(resp.body);
    return content
        .map((e) => TutoringClass.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TutoringClass> getClassById(int id) async {
    final uri = Uri.parse('$baseUrl/tutoring-classes/$id');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load class', resp);
    }
    return TutoringClass.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<TutoringClass> createClass({
    required String name,
    String? subject,
    required double hourlyRate,
  }) async {
    final uri = Uri.parse('$baseUrl/tutoring-classes');
    final resp = await http.post(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({
        'name': name,
        'subject': subject,
        'hourlyRate': hourlyRate,
      }),
    );
    if (resp.statusCode != 201) {
      throw _httpException('Create class', resp);
    }
    return TutoringClass.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<TutoringClass> updateClass(
    int id, {
    required String name,
    String? subject,
    required double hourlyRate,
  }) async {
    final uri = Uri.parse('$baseUrl/tutoring-classes/$id');
    final resp = await http.put(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({
        'name': name,
        'subject': subject,
        'hourlyRate': hourlyRate,
      }),
    );
    if (resp.statusCode != 200) {
      throw _httpException('Update class', resp);
    }
    return TutoringClass.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteClass(int id) async {
    final uri = Uri.parse('$baseUrl/tutoring-classes/$id');
    final resp = await http.delete(uri, headers: _defaultHeaders());
    if (resp.statusCode != 204) {
      throw _httpException('Delete class', resp);
    }
  }

  Future<List<Enrollment>> getEnrollments({
    int page = 0,
    int size = 100,
  }) async {
    final uri = Uri.parse('$baseUrl/enrollments?page=$page&size=$size');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load enrollments', resp);
    }
    final content = _extractContent(resp.body);
    return content
        .map((e) => Enrollment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Enrollment> getEnrollmentById(int id) async {
    final uri = Uri.parse('$baseUrl/enrollments/$id');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load enrollment', resp);
    }
    return Enrollment.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<Enrollment> createEnrollment({
    required int studentId,
    required int classId,
    String? status,
    DateTime? enrolledAt,
  }) async {
    final uri = Uri.parse('$baseUrl/enrollments');
    final resp = await http.post(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({
        'studentId': studentId,
        'classId': classId,
        'status': status,
        'enrolledAt': enrolledAt?.toIso8601String().split('T').first,
      }),
    );
    if (resp.statusCode != 201) {
      throw _httpException('Create enrollment', resp);
    }
    return Enrollment.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<Enrollment> updateEnrollment(
    int id, {
    required int studentId,
    required int classId,
    String? status,
    DateTime? enrolledAt,
  }) async {
    final uri = Uri.parse('$baseUrl/enrollments/$id');
    final resp = await http.put(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({
        'studentId': studentId,
        'classId': classId,
        'status': status,
        'enrolledAt': enrolledAt?.toIso8601String().split('T').first,
      }),
    );
    if (resp.statusCode != 200) {
      throw _httpException('Update enrollment', resp);
    }
    return Enrollment.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<Enrollment> updateEnrollmentStatus(int id, String status) async {
    final uri = Uri.parse('$baseUrl/enrollments/$id/status?status=$status');
    final resp = await http.patch(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Update enrollment status', resp);
    }
    return Enrollment.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<void> deleteEnrollment(int id) async {
    final uri = Uri.parse('$baseUrl/enrollments/$id');
    final resp = await http.delete(uri, headers: _defaultHeaders());
    if (resp.statusCode != 204) {
      throw _httpException('Delete enrollment', resp);
    }
  }

  Future<List<TutoringSession>> getSessions({
    int page = 0,
    int size = 200,
  }) async {
    final uri = Uri.parse('$baseUrl/tutoring-sessions?page=$page&size=$size');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load sessions', resp);
    }
    final content = _extractContent(resp.body);
    return content
        .map((e) => TutoringSession.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TutoringSession> getSessionById(int id) async {
    final uri = Uri.parse('$baseUrl/tutoring-sessions/$id');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load session', resp);
    }
    return TutoringSession.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<TutoringSession> createSession({
    required int enrollmentId,
    required DateTime scheduledAt,
    required int durationMin,
    String? notes,
    int? paymentId,
  }) async {
    final uri = Uri.parse('$baseUrl/tutoring-sessions');
    final resp = await http.post(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({
        'enrollmentId': enrollmentId,
        'scheduledAt': scheduledAt.toIso8601String(),
        'durationMin': durationMin,
        'notes': notes,
        'paymentId': paymentId,
      }),
    );
    if (resp.statusCode != 201) {
      throw _httpException('Create session', resp);
    }
    return TutoringSession.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<TutoringSession> updateSession(
    int id, {
    required int enrollmentId,
    required DateTime scheduledAt,
    required int durationMin,
    String? notes,
    int? paymentId,
  }) async {
    final uri = Uri.parse('$baseUrl/tutoring-sessions/$id');
    final resp = await http.put(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({
        'enrollmentId': enrollmentId,
        'scheduledAt': scheduledAt.toIso8601String(),
        'durationMin': durationMin,
        'notes': notes,
        'paymentId': paymentId,
      }),
    );
    if (resp.statusCode != 200) {
      throw _httpException('Update session', resp);
    }
    return TutoringSession.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteSession(int id) async {
    final uri = Uri.parse('$baseUrl/tutoring-sessions/$id');
    final resp = await http.delete(uri, headers: _defaultHeaders());
    if (resp.statusCode != 204) {
      throw _httpException('Delete session', resp);
    }
  }

  Future<List<Payment>> getPayments({int page = 0, int size = 100}) async {
    final uri = Uri.parse('$baseUrl/payments?page=$page&size=$size');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load payments', resp);
    }
    final content = _extractContent(resp.body);
    return content
        .map((e) => Payment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Payment> getPaymentById(int id) async {
    final uri = Uri.parse('$baseUrl/payments/$id');
    final resp = await http.get(uri, headers: _defaultHeaders());
    if (resp.statusCode != 200) {
      throw _httpException('Load payment', resp);
    }
    return Payment.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<Payment> createPayment({
    required double totalAmount,
    String? notes,
  }) async {
    final uri = Uri.parse('$baseUrl/payments');
    final resp = await http.post(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({'totalAmount': totalAmount, 'notes': notes}),
    );
    if (resp.statusCode != 201) {
      throw _httpException('Create payment', resp);
    }
    return Payment.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<Payment> updatePayment(
    int id, {
    required double totalAmount,
    String? notes,
  }) async {
    final uri = Uri.parse('$baseUrl/payments/$id');
    final resp = await http.put(
      uri,
      headers: _defaultHeaders(),
      body: jsonEncode({'totalAmount': totalAmount, 'notes': notes}),
    );
    if (resp.statusCode != 200) {
      throw _httpException('Update payment', resp);
    }
    return Payment.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<void> deletePayment(int id) async {
    final uri = Uri.parse('$baseUrl/payments/$id');
    final resp = await http.delete(uri, headers: _defaultHeaders());
    if (resp.statusCode != 204) {
      throw _httpException('Delete payment', resp);
    }
  }

  Future<Payment> paySessionsAsGroup({
    required List<TutoringSession> sessions,
    String? notes,
    Map<int, Enrollment>? enrollmentsById,
    Map<int, TutoringClass>? classesById,
  }) async {
    if (sessions.isEmpty) {
      throw Exception('No sessions selected for payment.');
    }

    double totalAmount = 0;
    for (final s in sessions) {
      final enrollment = enrollmentsById?[s.enrollmentId];
      if (enrollment == null) {
        continue;
      }
      final klass = classesById?[enrollment.classId];
      if (klass == null) {
        continue;
      }
      totalAmount += (s.durationMin / 60.0) * klass.hourlyRate;
    }

    if (totalAmount <= 0) {
      throw Exception(
        'Could not compute payment amount from selected sessions.',
      );
    }

    final payment = await createPayment(totalAmount: totalAmount, notes: notes);

    for (final session in sessions) {
      await updateSession(
        session.id,
        enrollmentId: session.enrollmentId,
        scheduledAt: session.scheduledAt,
        durationMin: session.durationMin,
        notes: session.notes,
        paymentId: payment.id,
      );
    }

    return payment;
  }
}
