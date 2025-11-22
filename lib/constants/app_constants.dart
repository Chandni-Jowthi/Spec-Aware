class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'SpecAware';
  static const String appVersion = '1.0.0';

  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacingXxl = 48.0;

  // Border Radius
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 999.0;

  // Icon Sizes
  static const double iconSizeXs = 16.0;
  static const double iconSizeSm = 20.0;
  static const double iconSizeMd = 24.0;
  static const double iconSizeLg = 32.0;
  static const double iconSizeXl = 48.0;

  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String screeningsCollection = 'screenings';
  static const String tasksCollection = 'tasks';
  static const String doctorsCollection = 'doctors';
  static const String appointmentsCollection = 'appointments';
  static const String alertsCollection = 'alerts';
  static const String resourcesCollection = 'resources';
  static const String therapyCategoriesCollection = 'therapy_categories';

  // Storage Paths
  static const String profileImagesPath = 'profiles';
  static const String exportsPath = 'exports';

  // Risk Levels
  static const String riskLow = 'LOW';
  static const String riskMedium = 'MEDIUM';
  static const String riskHigh = 'HIGH';

  // Screening Score Thresholds
  static const int lowRiskThreshold = 30;
  static const int mediumRiskThreshold = 60;

  // Appointment Status
  static const String appointmentPending = 'PENDING';
  static const String appointmentConfirmed = 'CONFIRMED';
  static const String appointmentCompleted = 'COMPLETED';
  static const String appointmentCancelled = 'CANCELLED';

  // Task Status
  static const String taskPending = 'PENDING';
  static const String taskInProgress = 'IN_PROGRESS';
  static const String taskCompleted = 'COMPLETED';

  // Emergency Contacts
  static const String emergencyHotline = '911';
  static const String crisisTextLine = '741741';

  // Therapy Categories
  static const List<String> therapyCategories = [
    'Speech Therapy',
    'Occupational Therapy',
    'ABA Therapy',
    'Physical Therapy',
    'Social Skills Training',
    'Sensory Integration',
  ];

  // Time of Day Categories
  static const String morningRoutine = 'Morning';
  static const String afternoonRoutine = 'Afternoon';
  static const String eveningRoutine = 'Evening';
  static const String nightRoutine = 'Night';

  // Notification Channels
  static const String channelIdGeneral = 'general_notifications';
  static const String channelIdAppointments = 'appointment_notifications';
  static const String channelIdAlerts = 'alert_notifications';
  static const String channelIdReminders = 'reminder_notifications';

  // Shared Preferences Keys
  static const String keyDarkMode = 'dark_mode';
  static const String keyLanguage = 'language';
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyFcmToken = 'fcm_token';
}
