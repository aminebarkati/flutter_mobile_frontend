import 'package:flutter/material.dart';

import '../models/enrollment.dart';
import '../models/payment.dart';
import '../models/student.dart';
import '../models/tutoring_class.dart';
import '../models/tutoring_session.dart';
import '../services/api_client.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tutoring Manager'),
          actions: [
            IconButton(
              onPressed: () {
                ApiClient.instance.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Students'),
              Tab(text: 'Classes'),
              Tab(text: 'Enrollments'),
              Tab(text: 'Sessions'),
              Tab(text: 'Payments'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            StudentsTab(),
            ClassesTab(),
            EnrollmentsTab(),
            SessionsTab(),
            PaymentsTab(),
          ],
        ),
      ),
    );
  }
}

String _fmtDate(DateTime? dt) {
  if (dt == null) return '-';
  return dt.toIso8601String().replaceFirst('T', ' ').split('.').first;
}

DateTime? _parseDateOnly(String value) {
  if (value.trim().isEmpty) return null;
  return DateTime.parse(value.trim());
}

DateTime _parseDateTime(String value) {
  final normalized = value.trim().replaceAll(' ', 'T');
  return DateTime.parse(normalized);
}

class StudentsTab extends StatefulWidget {
  const StudentsTab({super.key});

  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab> {
  bool _loading = true;
  String? _error;
  List<Student> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await ApiClient.instance.getStudents();
      setState(() => _items = items);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _showForm({Student? current}) async {
    final fnCtrl = TextEditingController(text: current?.firstName ?? '');
    final lnCtrl = TextEditingController(text: current?.lastName ?? '');
    final phCtrl = TextEditingController(text: current?.phone ?? '');
    final emCtrl = TextEditingController(text: current?.email ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(current == null ? 'Add Student' : 'Edit Student'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: fnCtrl,
                decoration: const InputDecoration(labelText: 'First name'),
              ),
              TextField(
                controller: lnCtrl,
                decoration: const InputDecoration(labelText: 'Last name'),
              ),
              TextField(
                controller: phCtrl,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              TextField(
                controller: emCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      if (current == null) {
        await ApiClient.instance.createStudent(
          firstName: fnCtrl.text.trim(),
          lastName: lnCtrl.text.trim(),
          phone: phCtrl.text.trim().isEmpty ? null : phCtrl.text.trim(),
          email: emCtrl.text.trim().isEmpty ? null : emCtrl.text.trim(),
        );
      } else {
        await ApiClient.instance.updateStudent(
          current.id,
          firstName: fnCtrl.text.trim(),
          lastName: lnCtrl.text.trim(),
          phone: phCtrl.text.trim().isEmpty ? null : phCtrl.text.trim(),
          email: emCtrl.text.trim().isEmpty ? null : emCtrl.text.trim(),
        );
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _delete(Student s) async {
    try {
      await ApiClient.instance.deleteStudent(s.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => _showForm(),
                icon: const Icon(Icons.add),
                label: const Text('Add student'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: _load, child: const Text('Refresh')),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (_, i) {
              final s = _items[i];
              return ListTile(
                title: Text('${s.firstName} ${s.lastName}'),
                subtitle: Text(
                  [
                    s.email,
                    s.phone,
                  ].whereType<String>().where((v) => v.isNotEmpty).join(' | '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _showForm(current: s),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => _delete(s),
                      icon: const Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class ClassesTab extends StatefulWidget {
  const ClassesTab({super.key});

  @override
  State<ClassesTab> createState() => _ClassesTabState();
}

class _ClassesTabState extends State<ClassesTab> {
  bool _loading = true;
  String? _error;
  List<TutoringClass> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await ApiClient.instance.getClasses();
      setState(() => _items = items);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _showForm({TutoringClass? current}) async {
    final nameCtrl = TextEditingController(text: current?.name ?? '');
    final subjectCtrl = TextEditingController(text: current?.subject ?? '');
    final rateCtrl = TextEditingController(
      text: current?.hourlyRate.toString() ?? '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(current == null ? 'Add Class' : 'Edit Class'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(labelText: 'Subject'),
              ),
              TextField(
                controller: rateCtrl,
                decoration: const InputDecoration(labelText: 'Hourly rate'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final rate = double.tryParse(rateCtrl.text.trim()) ?? 0;
    try {
      if (current == null) {
        await ApiClient.instance.createClass(
          name: nameCtrl.text.trim(),
          subject: subjectCtrl.text.trim().isEmpty
              ? null
              : subjectCtrl.text.trim(),
          hourlyRate: rate,
        );
      } else {
        await ApiClient.instance.updateClass(
          current.id,
          name: nameCtrl.text.trim(),
          subject: subjectCtrl.text.trim().isEmpty
              ? null
              : subjectCtrl.text.trim(),
          hourlyRate: rate,
        );
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _delete(TutoringClass c) async {
    try {
      await ApiClient.instance.deleteClass(c.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => _showForm(),
                icon: const Icon(Icons.add),
                label: const Text('Add class'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: _load, child: const Text('Refresh')),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (_, i) {
              final c = _items[i];
              return ListTile(
                title: Text(c.name),
                subtitle: Text(
                  '${c.subject ?? '-'} | ${c.hourlyRate.toStringAsFixed(2)} / h',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _showForm(current: c),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => _delete(c),
                      icon: const Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class EnrollmentsTab extends StatefulWidget {
  const EnrollmentsTab({super.key});

  @override
  State<EnrollmentsTab> createState() => _EnrollmentsTabState();
}

class _EnrollmentsTabState extends State<EnrollmentsTab> {
  bool _loading = true;
  String? _error;
  List<Enrollment> _items = [];
  List<Student> _students = [];
  List<TutoringClass> _classes = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiClient.instance.getEnrollments(),
        ApiClient.instance.getStudents(),
        ApiClient.instance.getClasses(),
      ]);
      setState(() {
        _items = results[0] as List<Enrollment>;
        _students = results[1] as List<Student>;
        _classes = results[2] as List<TutoringClass>;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _showForm({Enrollment? current}) async {
    int? selectedStudentId =
        current?.studentId ??
        (_students.isNotEmpty ? _students.first.id : null);
    int? selectedClassId =
        current?.classId ?? (_classes.isNotEmpty ? _classes.first.id : null);
    final statusCtrl = TextEditingController(text: current?.status ?? 'active');
    final dateCtrl = TextEditingController(
      text: current?.enrolledAt?.toIso8601String().split('T').first ?? '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: Text(current == null ? 'Add Enrollment' : 'Edit Enrollment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedStudentId,
                  items: _students
                      .map(
                        (s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Text('${s.firstName} ${s.lastName}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDState(() => selectedStudentId = v),
                  decoration: const InputDecoration(labelText: 'Student'),
                ),
                DropdownButtonFormField<int>(
                  initialValue: selectedClassId,
                  items: _classes
                      .map(
                        (c) => DropdownMenuItem<int>(
                          value: c.id,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDState(() => selectedClassId = v),
                  decoration: const InputDecoration(labelText: 'Class'),
                ),
                TextField(
                  controller: statusCtrl,
                  decoration: const InputDecoration(labelText: 'Status'),
                ),
                TextField(
                  controller: dateCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Enrolled at (YYYY-MM-DD)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || selectedStudentId == null || selectedClassId == null)
      return;

    try {
      if (current == null) {
        await ApiClient.instance.createEnrollment(
          studentId: selectedStudentId!,
          classId: selectedClassId!,
          status: statusCtrl.text.trim(),
          enrolledAt: _parseDateOnly(dateCtrl.text),
        );
      } else {
        await ApiClient.instance.updateEnrollment(
          current.id,
          studentId: selectedStudentId!,
          classId: selectedClassId!,
          status: statusCtrl.text.trim(),
          enrolledAt: _parseDateOnly(dateCtrl.text),
        );
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _delete(Enrollment e) async {
    try {
      await ApiClient.instance.deleteEnrollment(e.id);
      await _load();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(err.toString())));
    }
  }

  Future<void> _toggleStatus(Enrollment e) async {
    final next = (e.status ?? '').toLowerCase() == 'active'
        ? 'cancelled'
        : 'active';
    try {
      await ApiClient.instance.updateEnrollmentStatus(e.id, next);
      await _load();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(err.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));

    final studentsById = {for (final s in _students) s.id: s};
    final classesById = {for (final c in _classes) c.id: c};

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => _showForm(),
                icon: const Icon(Icons.add),
                label: const Text('Add enrollment'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: _load, child: const Text('Refresh')),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (_, i) {
              final e = _items[i];
              final s = studentsById[e.studentId];
              final c = classesById[e.classId];
              return ListTile(
                title: Text(
                  '${s?.firstName ?? '?'} ${s?.lastName ?? ''} -> ${c?.name ?? '?'}',
                ),
                subtitle: Text(
                  'status=${e.status ?? '-'} | enrolled=${_fmtDate(e.enrolledAt)}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _toggleStatus(e),
                      icon: const Icon(Icons.swap_horiz),
                    ),
                    IconButton(
                      onPressed: () => _showForm(current: e),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => _delete(e),
                      icon: const Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class SessionsTab extends StatefulWidget {
  const SessionsTab({super.key});

  @override
  State<SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends State<SessionsTab> {
  bool _loading = true;
  String? _error;
  List<TutoringSession> _items = [];
  List<Enrollment> _enrollments = [];
  List<Student> _students = [];
  List<TutoringClass> _classes = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiClient.instance.getSessions(),
        ApiClient.instance.getEnrollments(),
        ApiClient.instance.getStudents(),
        ApiClient.instance.getClasses(),
      ]);
      setState(() {
        _items = results[0] as List<TutoringSession>;
        _enrollments = results[1] as List<Enrollment>;
        _students = results[2] as List<Student>;
        _classes = results[3] as List<TutoringClass>;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _showForm({TutoringSession? current}) async {
    int? selectedEnrollmentId =
        current?.enrollmentId ??
        (_enrollments.isNotEmpty ? _enrollments.first.id : null);
    final dtCtrl = TextEditingController(
      text: current != null
          ? _fmtDate(current.scheduledAt)
          : DateTime.now()
                .toIso8601String()
                .substring(0, 16)
                .replaceFirst('T', ' '),
    );
    final durationCtrl = TextEditingController(
      text: (current?.durationMin ?? 60).toString(),
    );
    final notesCtrl = TextEditingController(text: current?.notes ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: Text(current == null ? 'Add Session' : 'Edit Session'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedEnrollmentId,
                  items: _enrollments
                      .map(
                        (e) => DropdownMenuItem<int>(
                          value: e.id,
                          child: Text('Enrollment #${e.id}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDState(() => selectedEnrollmentId = v),
                  decoration: const InputDecoration(labelText: 'Enrollment'),
                ),
                TextField(
                  controller: dtCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Scheduled (YYYY-MM-DD HH:MM:SS)',
                  ),
                ),
                TextField(
                  controller: durationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Duration minutes',
                  ),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || selectedEnrollmentId == null) return;
    try {
      final scheduledAt = _parseDateTime(dtCtrl.text);
      final duration = int.tryParse(durationCtrl.text.trim()) ?? 60;
      if (current == null) {
        await ApiClient.instance.createSession(
          enrollmentId: selectedEnrollmentId!,
          scheduledAt: scheduledAt,
          durationMin: duration,
          notes: notesCtrl.text.trim(),
        );
      } else {
        await ApiClient.instance.updateSession(
          current.id,
          enrollmentId: selectedEnrollmentId!,
          scheduledAt: scheduledAt,
          durationMin: duration,
          notes: notesCtrl.text.trim(),
          paymentId: current.paymentId,
        );
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _delete(TutoringSession s) async {
    try {
      await ApiClient.instance.deleteSession(s.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));

    final enrollmentsById = {for (final e in _enrollments) e.id: e};
    final studentsById = {for (final s in _students) s.id: s};
    final classesById = {for (final c in _classes) c.id: c};

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => _showForm(),
                icon: const Icon(Icons.add),
                label: const Text('Add session'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: _load, child: const Text('Refresh')),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (_, i) {
              final s = _items[i];
              final enrollment = enrollmentsById[s.enrollmentId];
              final student = enrollment != null
                  ? studentsById[enrollment.studentId]
                  : null;
              final klass = enrollment != null
                  ? classesById[enrollment.classId]
                  : null;
              return ListTile(
                title: Text(
                  '${student?.firstName ?? '?'} ${student?.lastName ?? ''} | ${klass?.name ?? '?'}',
                ),
                subtitle: Text(
                  '${_fmtDate(s.scheduledAt)} | ${s.durationMin} min | paymentId=${s.paymentId ?? '-'}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _showForm(current: s),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => _delete(s),
                      icon: const Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class PaymentsTab extends StatefulWidget {
  const PaymentsTab({super.key});

  @override
  State<PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends State<PaymentsTab> {
  bool _loading = true;
  String? _error;
  List<Payment> _payments = [];
  List<TutoringSession> _sessions = [];
  List<Enrollment> _enrollments = [];
  List<TutoringClass> _classes = [];
  List<Student> _students = [];
  final Set<int> _selectedSessionIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiClient.instance.getPayments(),
        ApiClient.instance.getSessions(),
        ApiClient.instance.getEnrollments(),
        ApiClient.instance.getClasses(),
        ApiClient.instance.getStudents(),
      ]);
      setState(() {
        _payments = results[0] as List<Payment>;
        _sessions = results[1] as List<TutoringSession>;
        _enrollments = results[2] as List<Enrollment>;
        _classes = results[3] as List<TutoringClass>;
        _students = results[4] as List<Student>;
        _selectedSessionIds.removeWhere(
          (id) => !_sessions.any((s) => s.id == id),
        );
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  double _estimateTotal(List<TutoringSession> selected) {
    final enrollmentsById = {for (final e in _enrollments) e.id: e};
    final classesById = {for (final c in _classes) c.id: c};
    double total = 0;
    for (final s in selected) {
      final e = enrollmentsById[s.enrollmentId];
      if (e == null) continue;
      final c = classesById[e.classId];
      if (c == null) continue;
      total += (s.durationMin / 60.0) * c.hourlyRate;
    }
    return total;
  }

  Future<void> _paySelected() async {
    final selected = _sessions
        .where((s) => s.paymentId == null && _selectedSessionIds.contains(s.id))
        .toList();
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one unpaid session.')),
      );
      return;
    }

    final estimated = _estimateTotal(selected);
    final notesCtrl = TextEditingController(
      text: 'Grouped payment for ${selected.length} sessions',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm grouped payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Selected sessions: ${selected.length}'),
            Text('Estimated amount: ${estimated.toStringAsFixed(2)}'),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Pay now'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      final enrollmentsById = {for (final e in _enrollments) e.id: e};
      final classesById = {for (final c in _classes) c.id: c};
      await ApiClient.instance.paySessionsAsGroup(
        sessions: selected,
        notes: notesCtrl.text.trim(),
        enrollmentsById: enrollmentsById,
        classesById: classesById,
      );
      _selectedSessionIds.clear();
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));

    final enrollmentsById = {for (final e in _enrollments) e.id: e};
    final studentsById = {for (final s in _students) s.id: s};
    final classesById = {for (final c in _classes) c.id: c};

    final unpaid = _sessions.where((s) => s.paymentId == null).toList();
    final selected = unpaid
        .where((s) => _selectedSessionIds.contains(s.id))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _paySelected,
              icon: const Icon(Icons.payments),
              label: const Text('Pay selected sessions'),
            ),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: _load, child: const Text('Refresh')),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Selected total estimate: ${_estimateTotal(selected).toStringAsFixed(2)}',
        ),
        const SizedBox(height: 8),
        const Text(
          'Unpaid sessions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        ...unpaid.map((s) {
          final enrollment = enrollmentsById[s.enrollmentId];
          final student = enrollment != null
              ? studentsById[enrollment.studentId]
              : null;
          final klass = enrollment != null
              ? classesById[enrollment.classId]
              : null;
          return CheckboxListTile(
            value: _selectedSessionIds.contains(s.id),
            onChanged: (v) => setState(() {
              if (v == true) {
                _selectedSessionIds.add(s.id);
              } else {
                _selectedSessionIds.remove(s.id);
              }
            }),
            title: Text(
              '${student?.firstName ?? '?'} ${student?.lastName ?? ''} | ${klass?.name ?? '?'}',
            ),
            subtitle: Text('${_fmtDate(s.scheduledAt)} | ${s.durationMin} min'),
          );
        }),
        const Divider(height: 24),
        const Text('Payments', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        ..._payments.map(
          (p) => ListTile(
            leading: const Icon(Icons.receipt_long),
            title: Text('Amount: ${p.totalAmount.toStringAsFixed(2)}'),
            subtitle: Text('${_fmtDate(p.paidAt)} | ${p.notes ?? ''}'),
          ),
        ),
      ],
    );
  }
}
