import 'dart:convert';
import 'dart:io';

enum ResultStatus { passed, failed, pending }

class Student {
  Student(
      {required this.id,
      required this.lastName,
      required this.firstName,
      required this.email,
      required this.phone,
      required this.birthDate,
      required this.field,
      required this.level});
  final String id;
  final String lastName;
  final String firstName;
  final String email;
  final String phone;
  final DateTime birthDate;
  final String field;
  final String level;
  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => {
        'id': id,
        'lastName': lastName,
        'firstName': firstName,
        'email': email,
        'phone': phone,
        'birthDate': birthDate.toIso8601String(),
        'field': field,
        'level': level
      };
  factory Student.fromJson(Map<String, dynamic> json) => Student(
      id: json['id'] as String,
      lastName: json['lastName'] as String,
      firstName: json['firstName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      birthDate: DateTime.parse(json['birthDate'] as String),
      field: json['field'] as String,
      level: json['level'] as String);
}

class Subject {
  Subject(
      {required this.id,
      required this.name,
      required this.code,
      required this.credits,
      required this.teacher});
  final String id;
  final String name;
  final String code;
  final int credits;
  final String teacher;
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'credits': credits,
        'teacher': teacher
      };
  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      credits: json['credits'] as int,
      teacher: json['teacher'] as String);
}

class Grade {
  Grade(
      {required this.studentId, required this.subjectId, required this.value});
  final String studentId;
  final String subjectId;
  final double value;
  Map<String, dynamic> toJson() =>
      {'studentId': studentId, 'subjectId': subjectId, 'value': value};
  factory Grade.fromJson(Map<String, dynamic> json) => Grade(
      studentId: json['studentId'] as String,
      subjectId: json['subjectId'] as String,
      value: (json['value'] as num).toDouble());
}

class StudentResult {
  StudentResult(
      {required this.student, required this.grades, required this.subjects});
  final Student student;
  final List<Grade> grades;
  final List<Subject> subjects;
  double get simpleAverage => grades.isEmpty
      ? 0
      : grades.map((grade) => grade.value).reduce((a, b) => a + b) /
          grades.length;
  double get weightedAverage {
    if (grades.isEmpty) return 0;
    final subjectById = {for (final subject in subjects) subject.id: subject};
    var total = 0.0;
    var credits = 0;
    for (final grade in grades) {
      final credit = subjectById[grade.subjectId]?.credits ?? 1;
      total += grade.value * credit;
      credits += credit;
    }
    return credits == 0 ? 0 : total / credits;
  }

  ResultStatus get status => grades.isEmpty
      ? ResultStatus.pending
      : weightedAverage >= 10
          ? ResultStatus.passed
          : ResultStatus.failed;
}

class Statistics {
  Statistics(
      {required this.bestStudent,
      required this.lowestStudent,
      required this.generalAverage,
      required this.successRate,
      required this.studentsByField});
  final StudentResult? bestStudent;
  final StudentResult? lowestStudent;
  final double generalAverage;
  final double successRate;
  final Map<String, int> studentsByField;
}

class JsonRepository {
  JsonRepository(this.filePath);
  final String filePath;
  Future<Map<String, dynamic>> load() async {
    final file = File(filePath);
    if (!await file.exists())
      return {'students': [], 'subjects': [], 'grades': []};
    final content = await file.readAsString();
    return content.trim().isEmpty
        ? {'students': [], 'subjects': [], 'grades': []}
        : jsonDecode(content) as Map<String, dynamic>;
  }

  Future<void> save(
      {required List<Student> students,
      required List<Subject> subjects,
      required List<Grade> grades}) async {
    final file = File(filePath);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode({
      'students': students.map((student) => student.toJson()).toList(),
      'subjects': subjects.map((subject) => subject.toJson()).toList(),
      'grades': grades.map((grade) => grade.toJson()).toList()
    }));
  }
}

class StudentManagementService {
  StudentManagementService({this.repository});
  final JsonRepository? repository;
  final students = <Student>[];
  final subjects = <Subject>[];
  final grades = <Grade>[];
  Future<void> load() async {
    if (repository == null) return;
    final data = await repository!.load();
    students
      ..clear()
      ..addAll((data['students'] as List)
          .map((item) => Student.fromJson(item as Map<String, dynamic>)));
    subjects
      ..clear()
      ..addAll((data['subjects'] as List)
          .map((item) => Subject.fromJson(item as Map<String, dynamic>)));
    grades
      ..clear()
      ..addAll((data['grades'] as List)
          .map((item) => Grade.fromJson(item as Map<String, dynamic>)));
  }

  Future<void> save() async =>
      repository?.save(students: students, subjects: subjects, grades: grades);
  List<Student> searchStudents(String query) => students
      .where((student) =>
          '${student.firstName} ${student.lastName} ${student.email}'
              .toLowerCase()
              .contains(query.toLowerCase()))
      .toList();
  List<Student> filterByField(String field) => students
      .where((student) => student.field.toLowerCase() == field.toLowerCase())
      .toList();
  List<StudentResult> results() => students.map(resultFor).toList();
  StudentResult resultFor(Student student) => StudentResult(
      student: student,
      grades: grades.where((grade) => grade.studentId == student.id).toList(),
      subjects: subjects);
  List<StudentResult> ranking() =>
      results()..sort((a, b) => b.weightedAverage.compareTo(a.weightedAverage));
  List<StudentResult> filterByStatus(ResultStatus status) =>
      results().where((result) => result.status == status).toList();
  Statistics statistics() {
    final allResults = results();
    final graded =
        allResults.where((result) => result.grades.isNotEmpty).toList();
    final average = graded.isEmpty
        ? 0.0
        : graded
                .map((result) => result.weightedAverage)
                .reduce((a, b) => a + b) /
            graded.length;
    final passed =
        graded.where((result) => result.status == ResultStatus.passed).length;
    final byField = <String, int>{};
    for (final student in students)
      byField[student.field] = (byField[student.field] ?? 0) + 1;
    final sorted = [...graded]
      ..sort((a, b) => b.weightedAverage.compareTo(a.weightedAverage));
    return Statistics(
        bestStudent: sorted.isEmpty ? null : sorted.first,
        lowestStudent: sorted.isEmpty ? null : sorted.last,
        generalAverage: average,
        successRate: graded.isEmpty ? 0 : passed * 100 / graded.length,
        studentsByField: byField);
  }
}
