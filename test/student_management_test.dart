import 'dart:io';

import 'package:student_management_system/student_management.dart';
import 'package:test/test.dart';

Student student(String id, String field) => Student(
    id: id,
    lastName: 'Doe',
    firstName: 'Jane',
    email: '$id@example.com',
    phone: '000',
    birthDate: DateTime(2000),
    field: field,
    level: 'L1');
Subject subject(String id, int credits) =>
    Subject(id: id, name: 'Maths', code: id, credits: credits, teacher: 'Prof');

void main() {
  test('calcule la moyenne simple', () {
    final result = StudentResult(student: student('1', 'Info'), grades: [
      Grade(studentId: '1', subjectId: 'a', value: 12),
      Grade(studentId: '1', subjectId: 'b', value: 16)
    ], subjects: [
      subject('a', 1),
      subject('b', 1)
    ]);
    expect(result.simpleAverage, 14);
  });
  test('calcule la moyenne pondérée', () {
    final result = StudentResult(student: student('1', 'Info'), grades: [
      Grade(studentId: '1', subjectId: 'a', value: 10),
      Grade(studentId: '1', subjectId: 'b', value: 16)
    ], subjects: [
      subject('a', 1),
      subject('b', 3)
    ]);
    expect(result.weightedAverage, 14.5);
  });
  test('détermine le statut réussi', () {
    final result = StudentResult(
        student: student('1', 'Info'),
        grades: [Grade(studentId: '1', subjectId: 'a', value: 12)],
        subjects: [subject('a', 2)]);
    expect(result.status, ResultStatus.passed);
  });
  test('détermine le statut en attente sans note', () {
    expect(
        StudentResult(student: student('1', 'Info'), grades: [], subjects: [])
            .status,
        ResultStatus.pending);
  });
  test('recherche par nom ou email', () {
    final service = StudentManagementService()
      ..students.add(student('1', 'Info'));
    expect(service.searchStudents('jane'), hasLength(1));
    expect(service.searchStudents('absent'), isEmpty);
  });
  test('filtre par filière sans tenir compte de la casse', () {
    final service = StudentManagementService()
      ..students.addAll([student('1', 'Info'), student('2', 'Droit')]);
    expect(service.filterByField('info'), hasLength(1));
  });
  test('classe les étudiants par moyenne pondérée', () {
    final service = StudentManagementService()
      ..students.addAll([student('1', 'Info'), student('2', 'Info')])
      ..subjects.add(subject('a', 1))
      ..grades.addAll([
        Grade(studentId: '1', subjectId: 'a', value: 10),
        Grade(studentId: '2', subjectId: 'a', value: 18)
      ]);
    expect(service.ranking().first.student.id, '2');
  });
  test('calcule les statistiques', () {
    final service = StudentManagementService()
      ..students.addAll([student('1', 'Info'), student('2', 'Droit')])
      ..subjects.add(subject('a', 1))
      ..grades.addAll([
        Grade(studentId: '1', subjectId: 'a', value: 12),
        Grade(studentId: '2', subjectId: 'a', value: 8)
      ]);
    final stats = service.statistics();
    expect(stats.generalAverage, 10);
    expect(stats.successRate, 50);
    expect(stats.studentsByField, {'Info': 1, 'Droit': 1});
  });
  test('sauvegarde et recharge le JSON', () async {
    final directory =
        await Directory.systemTemp.createTemp('student-management-');
    final path = '${directory.path}/data.json';
    final repository = JsonRepository(path);
    final original = StudentManagementService(repository: repository)
      ..students.add(student('1', 'Info'));
    await original.save();
    final restored = StudentManagementService(repository: repository);
    await restored.load();
    expect(restored.students.single.email, '1@example.com');
    await directory.delete(recursive: true);
  });
}
