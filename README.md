<p align="center">
  <img src="docs/screenshots/icon.png" alt="Icône GoCitCan" width="120">
</p>

<h1 align="center">GoCitCan</h1>

<p align="center">
  <strong>Français</strong> · <a href="README.en.md">English</a>
</p>

<p align="center">
  Préparez l'examen de citoyenneté canadienne en français ou en anglais, même sans connexion.<br>
  Application Flutter (Android, iOS, Web) avec une banque de questions locale.
</p>

<p align="center">
  <a href="https://github.com/gadelain/gocitcan/releases/latest"><img alt="Dernière version" src="https://img.shields.io/badge/version-1.0.0-E3121B"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50%2B-02569B?logo=flutter&logoColor=white">
  <img alt="Plateformes" src="https://img.shields.io/badge/Android%20%7C%20iOS%20%7C%20Web-grey">
  <img alt="Hors-ligne" src="https://img.shields.io/badge/fonctionne-hors--ligne-E3121B">
</p>

## Captures d'écran

| Accueil | Choix de la série | Question | Bonne réponse | Examen blanc |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="170"> | <img src="docs/screenshots/theme-sheet.png" width="170"> | <img src="docs/screenshots/quiz.png" width="170"> | <img src="docs/screenshots/feedback.png" width="170"> | <img src="docs/screenshots/exam.png" width="170"> |

## Installer l'application (Android)

1. Téléchargez [`GoCitCan-1.0.0.apk`](https://github.com/gadelain/gocitcan/releases/latest/download/GoCitCan-1.0.0.apk) depuis la [dernière version](https://github.com/gadelain/gocitcan/releases/latest).
2. Ouvrez le fichier sur votre téléphone et autorisez l'installation depuis cette source si Android le demande.

## Fonctionnalités

- **Bilingue FR / EN** : l'interface et les questions changent de langue instantanément.
- **Adapté à votre province ou territoire** : questions nationales et questions de votre région. Les questions municipales sont exclues par défaut et activables dans les réglages.
- **Pratique par thème** : 9 thèmes, séries courtes ou longues, priorité aux questions non maîtrisées, correction immédiate avec explication.
- **Examen blanc officiel** : 20 questions, chronomètre de 45 minutes qui continue en arrière-plan, marquage de questions, réussite à 15 sur 20 (75 %), correction détaillée.
- **Statistiques et erreurs** : progression globale, maîtrise par thème, historique et graphique des examens blancs, mode « Réviser uniquement mes erreurs » accessible depuis l'accueil.
- **Signaler une question** : un drapeau à côté de la correction (et dans la révision de l'examen blanc) permet de signaler une réponse incorrecte, une explication erronée, une faute ou une information périmée. Le signalement est envoyé de façon anonyme, ou mis en attente et envoyé au prochain lancement si le téléphone est hors-ligne.

## Lancer le projet

Prérequis : Flutter 3.50+ et Dart 3.14+.

```bash
flutter pub get
flutter gen-l10n
flutter run -d chrome      # test rapide sur le web
flutter run                # appareil ou émulateur Android / iOS
```

Construire l'APK :

```bash
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```

## Tests et vérifications

```bash
flutter analyze
flutter test
```

## Structure du projet

```text
assets/                      # Police, sons, icône
docs/screenshots/            # Captures utilisées dans ce README
lib/
├── main.dart                # Point d'entrée (SharedPreferences + Riverpod)
├── app.dart                 # MaterialApp.router, l10n, thèmes
├── l10n/                    # Fichiers ARB (fr/en) et localisations générées
├── core/                    # Modèles, dépôt de questions, réglages, progression, routeur, widgets
└── features/
    ├── home/                # Accueil, onboarding, choix de la série
    ├── practice/            # Mode pratique par thème et mode erreurs
    ├── exam/                # Examen blanc chronométré et résultats
    ├── stats/               # Statistiques détaillées et révision des erreurs
    └── settings/            # Langue, province, apparence, animations, sons
test/                        # Tests unitaires, widgets et d'intégration
feedback_worker/             # Cloudflare Worker : signalements -> issues GitHub privées
```
