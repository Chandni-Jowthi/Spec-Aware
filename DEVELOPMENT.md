# SpecAware - Development Guide

## Project Structure

```
lib/
├── constants/          # App-wide constants (colors, themes, text styles)
├── models/            # Data models (User, Screening, Task, etc.)
├── providers/         # State management (Provider pattern)
├── routes/            # App routing configuration
├── screens/           # All UI screens
│   ├── auth/         # Authentication screens
│   ├── doctor/       # Doctor-related screens
│   ├── emergency/    # Emergency help screen
│   ├── home/         # Home dashboard and navigation
│   ├── onboarding/   # Splash and onboarding
│   ├── profile/      # User profile screens
│   ├── screening/    # Screening flow
│   ├── tasks/        # Task management
│   └── therapy/      # Therapy resources
├── services/          # Firebase and external services
├── utils/            # Utility functions and helpers
├── widgets/          # Reusable custom widgets
└── main.dart         # App entry point
```

## Key Features Implemented

### ✅ Completed
- Project structure and folder organization
- Firebase integration setup (Auth, Firestore, Storage, Messaging)
- State management with Provider
- Material 3 design system with custom theme
- Authentication flow (Login, Register, Forgot Password)
- Splash screen and onboarding
- Main navigation with bottom nav bar
- Home dashboard with user greeting and quick actions
- Profile screen with settings
- Emergency help screen
- Base screens for all major features

### 🚧 To Be Implemented
The following features have placeholder screens and need full implementation:

1. **Screening Flow**
   - Dynamic question rendering
   - Progress tracking
   - Score calculation
   - Result visualization with risk level
   - PDF export of results

2. **Tasks & Daily Routines**
   - Task creation and management
   - Daily routine checklist
   - Time-based task organization
   - Completion tracking and statistics
   - Reminder notifications

3. **Therapy & Resources**
   - Resource categories grid
   - Article/video content display
   - Search and filter functionality
   - Bookmarking system

4. **Doctor Booking**
   - Doctor listing with filters
   - Doctor profile details
   - Appointment slot selection
   - Booking confirmation
   - Appointment management

5. **Profile Management**
   - Edit user profile
   - Profile photo upload
   - Child information management
   - Data export functionality
   - Account deletion

6. **Notifications**
   - Push notification handling
   - In-app notification center
   - Notification preferences

## Development Workflow

### 1. Set Up Environment

```bash
# Install dependencies
flutter pub get

# Configure Firebase
flutterfire configure

# Run the app
flutter run
```

### 2. Adding New Screens

When adding a new screen:

1. Create the screen file in appropriate directory under `screens/`
2. Add route in `routes/app_routes.dart`
3. Implement the screen UI
4. Connect to providers for state management
5. Add navigation from other screens

Example:
```dart
// 1. Create screen
class NewFeatureScreen extends StatelessWidget {
  const NewFeatureScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Feature')),
      body: Container(),
    );
  }
}

// 2. Add to routes
static const String newFeature = '/new-feature';

// 3. Add to route map
newFeature: (context) => const NewFeatureScreen(),
```

### 3. Adding New Models

1. Create model file in `models/` directory
2. Implement `toMap()` and `fromMap()` methods
3. Add Firestore serialization
4. Update service layer to handle the model

### 4. State Management Pattern

The app uses Provider for state management:

```dart
// 1. Create provider
class FeatureProvider with ChangeNotifier {
  // State variables
  bool _isLoading = false;
  
  // Getters
  bool get isLoading => _isLoading;
  
  // Methods
  Future<void> doSomething() async {
    _isLoading = true;
    notifyListeners();
    
    // Do work
    
    _isLoading = false;
    notifyListeners();
  }
}

// 2. Register in main.dart
ChangeNotifierProvider(create: (_) => FeatureProvider()),

// 3. Use in widgets
final provider = Provider.of<FeatureProvider>(context);
// or
Consumer<FeatureProvider>(
  builder: (context, provider, _) {
    return Widget();
  },
)
```

### 5. Firebase Service Pattern

All Firebase operations go through service classes:

```dart
// In services/firestore_service.dart
Future<String> createDocument(Model model) async {
  try {
    final docRef = await _firestore
        .collection('collection_name')
        .add(model.toMap());
    return docRef.id;
  } catch (e) {
    throw Exception('Failed to create: $e');
  }
}
```

## Styling Guidelines

### Colors
Use predefined colors from `AppColors`:
```dart
// Primary
AppColors.primary
AppColors.accent

// Text
AppColors.textPrimary
AppColors.textSecondary

// Status
AppColors.success
AppColors.warning
AppColors.error
```

### Text Styles
Use predefined styles from `AppTextStyles`:
```dart
Text('Heading', style: AppTextStyles.headlineLarge)
Text('Body', style: AppTextStyles.bodyMedium)
Text('Label', style: AppTextStyles.labelSmall)
```

### Spacing
Use constants from `AppConstants`:
```dart
SizedBox(height: AppConstants.spacingMd)  // 16px
Padding(padding: EdgeInsets.all(AppConstants.spacingLg))  // 24px
```

### Border Radius
```dart
BorderRadius.circular(AppConstants.radiusMd)  // 12px
BorderRadius.circular(AppConstants.radiusLg)  // 16px
```

## Testing

### Unit Tests
```bash
flutter test
```

### Widget Tests
Create test files in `test/` directory:
```dart
testWidgets('Screen renders correctly', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.text('Expected Text'), findsOneWidget);
});
```

### Integration Tests
```bash
flutter test integration_test/
```

## Building for Production

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Performance Optimization

1. **Use const constructors** where possible
2. **Lazy load** images and heavy widgets
3. **Cache** network images with `cached_network_image`
4. **Optimize Firestore queries** with indexes
5. **Enable offline persistence** for Firestore
6. **Use pagination** for large lists

## Security Best Practices

1. **Never commit** sensitive files:
   - `google-services.json`
   - `GoogleService-Info.plist`
   - `.env` files with API keys

2. **Validate input** on both client and server
3. **Use Security Rules** in Firestore and Storage
4. **Implement proper authentication** checks
5. **Sanitize user data** before storage
6. **Use HTTPS** for all network calls

## Accessibility

1. Add **semantic labels** to icons and images
2. Use proper **contrast ratios** (already in theme)
3. Support **screen readers**
4. Provide **alternative text** for images
5. Ensure **touch targets** are at least 48x48 dp

## Common Issues & Solutions

### Firebase Not Initialized
**Error:** `[core/no-app] No Firebase App '[DEFAULT]' has been created`

**Solution:**
- Ensure `Firebase.initializeApp()` is called in `main()`
- Verify `google-services.json` is in correct location
- Run `flutter clean` and rebuild

### Provider Not Found
**Error:** `ProviderNotFoundException`

**Solution:**
- Ensure provider is registered in `main.dart`
- Check you're using correct `BuildContext`
- Use `Provider.of<T>(context, listen: false)` for non-reactive access

### Firestore Permission Denied
**Error:** `PERMISSION_DENIED`

**Solution:**
- Check Firestore Security Rules
- Verify user is authenticated
- Ensure rule matches your query structure

## Next Development Steps

### Priority 1: Core Functionality
1. Implement complete screening flow
2. Build task management system
3. Create doctor booking flow
4. Add PDF export functionality

### Priority 2: Enhanced Features
1. Implement push notifications
2. Add offline support
3. Create analytics dashboard
4. Build export/import data

### Priority 3: Polish
1. Add loading states and skeletons
2. Implement error boundaries
3. Add animations and transitions
4. Create onboarding tutorials

## Useful Commands

```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Run on specific device
flutter run -d <device_id>

# Build runner (if using code generation)
flutter packages pub run build_runner build

# Analyze code
flutter analyze

# Format code
flutter format lib/

# Check for updates
flutter pub outdated
```

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Flutter](https://firebase.flutter.dev/)
- [Material Design 3](https://m3.material.io/)
- [Provider Package](https://pub.dev/packages/provider)

## Support & Contribution

For questions or contributions:
1. Check existing issues
2. Follow coding standards
3. Write tests for new features
4. Update documentation

---

**Happy Coding! 🚀**
