# SpecAware

**A caring companion for tracking child development, therapy, and caregiver support**

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" />
  <img src="https://img.shields.io/badge/Material%203-6200EA?style=for-the-badge&logo=material-design&logoColor=white" />
</p>

## Overview

SpecAware is a comprehensive Flutter mobile application designed to help parents and caregivers screen, guide, and track the daily development and therapy of children in a calm, friendly, and supportive environment.

### Key Features

- **📋 Developmental Screening**: Question-based assessments with progress tracking and risk level analysis
- **📅 Task Management**: Daily routines and therapy tasks with reminders and completion tracking
- **👨‍⚕️ Doctor Booking**: Find and book appointments with specialized healthcare providers
- **📚 Therapy Resources**: Access articles, videos, and expert guidance
- **🚨 Emergency Help**: Quick access to emergency contacts and calming resources
- **📊 Progress Tracking**: Visual dashboards showing child development over time
- **☁️ Cloud Sync**: All data securely stored and synced via Firebase
- **📱 Offline Support**: Continue using the app even without internet connection

## Tech Stack

- **Framework**: Flutter (latest stable version)
- **Backend**: Firebase
  - Authentication
  - Cloud Firestore
  - Cloud Storage
  - Cloud Functions
  - Cloud Messaging
- **State Management**: Provider
- **Design**: Material 3
- **Architecture**: Clean Architecture with separation of concerns

## Project Structure

```
lib/
├── constants/          # App-wide constants (colors, themes, etc.)
├── models/            # Data models
├── providers/         # State management providers
├── routes/            # App routing
├── screens/           # UI screens
├── services/          # Firebase and API services
├── utils/            # Helper functions
├── widgets/          # Reusable widgets
└── main.dart         # Entry point
```

## Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- Firebase account
- Firebase CLI

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd specaware
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Firebase**
   - Follow the detailed guide in `FIREBASE_SETUP.md`
   - Configure Firebase for your project
   - Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)

4. **Run the app**
   ```bash
   flutter run
   ```

## Configuration

### Firebase Setup

See `FIREBASE_SETUP.md` for detailed Firebase configuration instructions including:
- Creating a Firebase project
- Enabling Authentication, Firestore, Storage, and Messaging
- Setting up security rules
- Configuring Cloud Functions
- Adding sample data

### Development Guide

See `DEVELOPMENT.md` for:
- Development workflow
- Code organization patterns
- Styling guidelines
- Testing strategies
- Common issues and solutions

## Features Status

### ✅ Completed
- [x] Project setup and architecture
- [x] Firebase integration
- [x] Authentication flow (Login, Register, Forgot Password)
- [x] Splash screen and onboarding
- [x] Main navigation with bottom nav bar
- [x] Home dashboard
- [x] Profile management base
- [x] State management with Provider
- [x] Material 3 design system
- [x] Emergency help screen

### 🚧 In Progress / To Do
- [ ] Complete screening flow implementation
- [ ] Task management and daily routines
- [ ] Doctor listing and booking system
- [ ] Therapy resources section
- [ ] Push notifications
- [ ] PDF export functionality
- [ ] Data export/import
- [ ] Offline mode enhancement
- [ ] Analytics dashboard

## Design Philosophy

### Color Palette

- **Primary**: Teal `#2CBFB1` - Calm and supportive
- **Accent**: Coral `#FF6B61` - Warm and inviting
- **Background**: Off-white `#FAFBFB` - Clean and comfortable
- **Text**: Dark Gray `#0E1726` and Muted Gray `#6B7280` - Easy to read

### UX Principles

1. **Simplicity**: Clean, uncluttered interface
2. **Calmness**: Soft colors and smooth animations
3. **Supportive**: Encouraging language and positive feedback
4. **Accessible**: High contrast, readable fonts, screen reader support
5. **Privacy-first**: Secure data handling with user control

## Data Model

### Core Collections

- `users`: User profiles and settings
- `screenings`: Screening assessments and results
- `tasks`: Daily routines and therapy tasks
- `doctors`: Healthcare provider information
- `appointments`: Booking and scheduling data
- `alerts`: Important notifications and reminders
- `resources`: Therapy articles and educational content

## Security & Privacy

- **Authentication**: Firebase Authentication with email/password
- **Data Encryption**: All data encrypted in transit and at rest
- **Privacy Controls**: Users can export or delete their data
- **Firestore Rules**: Strict security rules preventing unauthorized access
- **HIPAA Compliance**: App designed with healthcare data protection in mind

> ⚠️ **Important**: If deploying in production, ensure compliance with local healthcare data regulations (HIPAA, GDPR, etc.)

## Testing

```bash
# Run unit tests
flutter test

# Run widget tests
flutter test test/widget_test.dart

# Run integration tests
flutter test integration_test/

# Code analysis
flutter analyze
```

## Building for Production

### Android
```bash
# APK
flutter build apk --release

# App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Code Style

- Follow the [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable and function names
- Add comments for complex logic
- Write tests for new features

## Roadmap

### Version 1.0 (MVP)
- [x] Core authentication
- [x] Basic navigation
- [ ] Complete screening flow
- [ ] Task management
- [ ] Doctor booking

### Version 1.1
- [ ] Push notifications
- [ ] Offline mode
- [ ] PDF exports
- [ ] Enhanced analytics

### Version 2.0
- [ ] Multi-language support
- [ ] Video consultations
- [ ] Community features
- [ ] AI-powered insights

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend infrastructure
- Material Design team for the design system
- All contributors and testers

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact: [your-email@example.com]
- Documentation: See `FIREBASE_SETUP.md` and `DEVELOPMENT.md`

## Disclaimer

⚠️ **Medical Disclaimer**: This app is designed as a supportive tool for caregivers and is not a substitute for professional medical advice, diagnosis, or treatment. Always seek the advice of qualified health providers with questions regarding medical conditions.

---

**Made with ❤️ for caregivers and families**
