# streak-buddy 🔥

A social habit tracking app built with Flutter & Firebase. Stay accountable by tracking habits together with a partner.

## Features

- ✅ **Habit tracking** — Create habits and mark them complete daily
- 🔐 **Firebase auth** — Email/password sign up and login
- 🤝 **Partner system** — Link with a friend and follow each other's progress

## Requirements

- Flutter 3.x+
- Firebase project (Firestore + Authentication enabled)

## Setup

```bash
git clone https://github.com/UmutB0606/streak-buddy.git
cd streak-buddy/streak_buddy
flutter pub get
```

Configure Firebase:

```bash
flutterfire configure --project=your-firebase-project-id
```

Then run:

```bash
flutter run
```

> ⚠️ Make sure your project path contains no non-ASCII characters (e.g. avoid putting it inside a folder named "Masaüstü" on Windows — Gradle will fail).

## Tech Stack

- **Flutter** — UI & app logic
- **Firebase Auth** — User authentication
- **Cloud Firestore** — Real-time habit & user data
- **Riverpod** — State management
