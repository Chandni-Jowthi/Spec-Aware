import 'package:flutter/material.dart';
import '../screens/onboarding/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/home/main_navigation.dart';
import '../screens/screening/screening_screen.dart';
import '../screens/screening/screening_result_screen.dart';
import '../screens/doctor/doctor_list_screen.dart';
import '../screens/doctor/doctor_detail_screen.dart';
import '../screens/doctor/book_appointment_screen.dart';
import '../screens/emergency/emergency_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/child_info_screen.dart';
import '../screens/therapy/therapy_detail_screen.dart';
import '../screens/tasks/daily_routine_screen.dart';
import '../models/doctor_model.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String main = '/main';
  static const String screening = '/screening';
  static const String screeningResult = '/screening-result';
  static const String doctorList = '/doctor-list';
  static const String doctorDetail = '/doctor-detail';
  static const String bookAppointment = '/book-appointment';
  static const String emergency = '/emergency';
  static const String editProfile = '/edit-profile';
  static const String childInfo = '/child-info';
  static const String therapyDetail = '/therapy-detail';
  static const String dailyRoutine = '/daily-routine';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      onboarding: (context) => const OnboardingScreen(),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      main: (context) => const MainNavigation(),
      screening: (context) => const ScreeningScreen(),
      screeningResult: (context) => const ScreeningResultScreen(),
      doctorList: (context) => const DoctorListScreen(),
      // Note: doctorDetail and bookAppointment use Navigator.push with arguments
      // See doctor_list_screen.dart and doctor_detail_screen.dart
      emergency: (context) => const EmergencyScreen(),
      editProfile: (context) => const EditProfileScreen(),
      childInfo: (context) => const ChildInfoScreen(),
      therapyDetail: (context) => const TherapyDetailScreen(),
      dailyRoutine: (context) => const DailyRoutineScreen(),
    };
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    // Handle dynamic routes with arguments here
    switch (settings.name) {
      case doctorDetail:
        final doctor = settings.arguments as DoctorModel?;
        if (doctor != null) {
          return MaterialPageRoute(
            builder: (context) => DoctorDetailScreen(doctor: doctor),
          );
        }
        break;
      case bookAppointment:
        final doctor = settings.arguments as DoctorModel?;
        if (doctor != null) {
          return MaterialPageRoute(
            builder: (context) => BookAppointmentScreen(doctor: doctor),
          );
        }
        break;
    }
    return null;
  }
}
