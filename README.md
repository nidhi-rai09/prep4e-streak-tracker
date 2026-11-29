# Prep4E – Daily Practice Streak Tracker 🔥

A Flutter-based daily practice streak tracker developed as part of the **Prep4E EdTech Product Development Intern Screening Task**.

## 📌 Project Overview

The Prep4E Streak Tracker encourages students to practise regularly by tracking their daily learning activity. It helps students build consistent study habits through streak tracking and visual progress.

## ✨ Features

- **Current Streak:** Displays the number of consecutive days a student has practised.
- **Best Streak:** Tracks the highest number of consecutive practice days achieved.
- **Last 7 Days:** Shows a visual history of the student's practice activity.
- **Daily Practice Button:** Allows students to record their daily practice.
- **Once-per-Day Restriction:** Prevents students from recording practice more than once per day.
- **Local Data Storage:** Saves practice history using SharedPreferences, so it remains available after refreshing the app.

## 🛠️ Technology Stack

- Flutter
- Dart
- Material UI
- SharedPreferences

## 📂 Project Structure

```text
prep4e_streak/
├── lib/
│   └── main.dart
├── test/
│   └── widget_test.dart
├── web/
├── android/
├── pubspec.yaml
└── README.md
```

## 🚀 How to Run the Project

1. Clone the repository:

```bash
git clone https://github.com/nidhi-rai09/prep4e-streak-tracker.git
```

2. Open the project folder:

```bash
cd prep4e-streak-tracker
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run -d edge
```

## 🧪 Testing

Run the following commands:

```bash
flutter analyze
flutter test
```

The project passes Flutter analysis and its widget test.

## 💾 Data Storage

The application uses SharedPreferences to store practice dates locally. This implementation uses fake data and does not connect to Firebase or any backend service.

## 🎯 Objective

To encourage consistent learning habits among students by making daily practice measurable, simple, and motivating.

## 👩‍💻 Developed By

**Nidhi Rai**

B.Tech – Artificial Intelligence and Machine Learning
