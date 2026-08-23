# Student Management System

Application en ligne de commande développée entièrement en Dart pour gérer les
étudiants, les matières, les notes et les résultats d’un établissement scolaire.
Les informations sont conservées dans un fichier JSON afin de rester disponibles
après la fermeture du programme.

## Fonctionnalités

- Création et consultation des étudiants : ID, nom, prénom, email, téléphone,
	date de naissance, filière et niveau.
- Enregistrement des matières : ID, nom, code, crédits et enseignant.
- Association de plusieurs notes à un étudiant et à une matière.
- Calcul automatique de la moyenne simple et de la moyenne pondérée par les
	crédits de chaque matière.
- Statut automatique : `passed` à partir de 10/20, `failed` en dessous et
	`pending` lorsqu’aucune note n’est encore enregistrée.
- Recherche par nom, prénom ou email, filtre par filière et filtre par résultat.
- Classement décroissant selon la moyenne pondérée.
- Statistiques : meilleur étudiant, plus faible moyenne, moyenne générale,
	taux de réussite et répartition des étudiants par filière.

## Installation et lancement

Le SDK Dart 3 ou une version plus récente est requis. Depuis la racine du dépôt :

```bash
dart pub get
dart run bin/student_management.dart
```

Le programme crée automatiquement `data/students.json` lors de la première
sauvegarde. Le menu interactif permet de naviguer entre les étudiants, les
matières, les notes, les résultats et les statistiques. Les saisies de dates
utilisent le format ISO `AAAA-MM-JJ`, et les notes sont comprises entre 0 et 20.
Choisir `0` sauvegarde les données avant de quitter.

## Architecture et données

Le dossier `lib` contient les modèles `Student`, `Subject` et `Grade`, le calcul
des résultats, les filtres, les statistiques et `JsonRepository`. La CLI située
dans `bin` ne contient que l’interaction terminal et délègue la logique au
service métier. Le JSON possède trois tableaux nommés `students`, `subjects` et
`grades`, ce qui rend le fichier lisible et facilement sauvegardable.

## Tests et intégration continue

Neuf tests couvrent les moyennes, les crédits, les statuts, la recherche, les
filtres, le classement, les statistiques et la sauvegarde/relecture JSON.

```bash
dart format --output=none --set-exit-if-changed .
dart analyze
dart test
```

Le workflow GitHub Actions `.github/workflows/ci.yml` exécute ces contrôles à
chaque push et pull request avec le SDK Dart stable. Une modification ne peut
donc être intégrée sans passer le formatage, l’analyse et la suite de tests.