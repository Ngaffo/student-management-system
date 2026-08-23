import 'dart:io';

import 'package:student_management_system/student_management.dart';

void main() async {
  final service = StudentManagementService(
      repository: JsonRepository('data/students.json'));
  await service.load();
  print('Student Management System');
  print('Données chargées: ${service.students.length} étudiant(s).');
  while (true) {
    print(
        '\n1. Étudiants  2. Matières  3. Note  4. Résultats  5. Statistiques  0. Quitter');
    stdout.write('Choix: ');
    final choice = stdin.readLineSync();
    switch (choice) {
      case '1':
        _studentsMenu(service);
      case '2':
        _subjectsMenu(service);
      case '3':
        _addGrade(service);
      case '4':
        _showResults(service);
      case '5':
        _showStatistics(service);
      case '0':
        await service.save();
        print('Données sauvegardées. À bientôt.');
        return;
      default:
        print('Choix invalide.');
    }
  }
}

void _studentsMenu(StudentManagementService service) {
  print('\n1. Ajouter  2. Lister  3. Rechercher  4. Filtrer par filière');
  final choice = stdin.readLineSync();
  if (choice == '1') {
    final student = Student(
      id: _ask('ID'),
      lastName: _ask('Nom'),
      firstName: _ask('Prénom'),
      email: _ask('Email'),
      phone: _ask('Téléphone'),
      birthDate: DateTime.parse(_ask('Date de naissance (AAAA-MM-JJ)')),
      field: _ask('Filière'),
      level: _ask('Niveau'),
    );
    service.students.add(student);
    print('Étudiant ajouté.');
  } else if (choice == '2') {
    for (final student in service.students)
      print(
          '${student.id} - ${student.fullName} | ${student.field} | ${student.level}');
  } else if (choice == '3') {
    for (final student in service.searchStudents(_ask('Recherche')))
      print('${student.id} - ${student.fullName}');
  } else if (choice == '4') {
    for (final student in service.filterByField(_ask('Filière')))
      print('${student.id} - ${student.fullName}');
  }
}

void _subjectsMenu(StudentManagementService service) {
  print('\n1. Ajouter  2. Lister');
  if (stdin.readLineSync() == '2') {
    for (final subject in service.subjects)
      print(
          '${subject.code} - ${subject.name} | ${subject.credits} crédit(s) | ${subject.teacher}');
    return;
  }
  final subject = Subject(
      id: _ask('ID'),
      name: _ask('Nom'),
      code: _ask('Code'),
      credits: int.parse(_ask('Crédits')),
      teacher: _ask('Enseignant'));
  service.subjects.add(subject);
  print('Matière ajoutée.');
}

void _addGrade(StudentManagementService service) {
  final value = double.parse(_ask('Note sur 20'));
  if (value < 0 || value > 20) {
    print('Une note doit être comprise entre 0 et 20.');
    return;
  }
  service.grades.add(Grade(
      studentId: _ask('ID étudiant'),
      subjectId: _ask('ID matière'),
      value: value));
  print('Note ajoutée.');
}

void _showResults(StudentManagementService service) {
  stdout.write('Statut (all, passed, failed, pending): ');
  final status = stdin.readLineSync() ?? 'all';
  final listed = status == 'all'
      ? service.ranking()
      : service.filterByStatus(ResultStatus.values.byName(status));
  print('Classement:');
  for (var index = 0; index < listed.length; index++) {
    final result = listed[index];
    print(
        '${index + 1}. ${result.student.fullName}: simple ${result.simpleAverage.toStringAsFixed(2)}, pondérée ${result.weightedAverage.toStringAsFixed(2)} (${result.status.name})');
  }
}

void _showStatistics(StudentManagementService service) {
  final stats = service.statistics();
  print('Moyenne générale: ${stats.generalAverage.toStringAsFixed(2)}');
  print('Taux de réussite: ${stats.successRate.toStringAsFixed(2)}%');
  print('Meilleur étudiant: ${stats.bestStudent?.student.fullName ?? "N/A"}');
  print(
      'Plus faible moyenne: ${stats.lowestStudent?.student.fullName ?? "N/A"}');
  print('Étudiants par filière: ${stats.studentsByField}');
}

String _ask(String label) {
  stdout.write('$label: ');
  return stdin.readLineSync() ?? '';
}
