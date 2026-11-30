// ignore_for_file: constant_identifier_names

import 'package:flutter/foundation.dart';

/// Application-wide constants for EventPass.
class AppConstants {
  AppConstants._();

  // ---------------------------------------------------------------------------
  // API
  // ---------------------------------------------------------------------------

  /// Dynamic Base URL:
  /// - Overridden via --dart-define=API_BASE_URL=... at build/run time.
  /// - Automatically uses http://localhost:5000/api/v1 for Web and Desktop.
  /// - Automatically uses http://10.0.2.2:5000/api/v1 for Android Emulator.
  static String get apiBaseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return 'http://localhost:5000/api/v1';
    }
    return 'http://10.0.2.2:5000/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // ---------------------------------------------------------------------------
  // SecureStorage keys
  // ---------------------------------------------------------------------------
  static const String kAccessToken = 'access_token';
  static const String kRefreshToken = 'refresh_token';
  static const String kUserRole = 'user_role';
  static const String kUserId = 'user_id';

  // ---------------------------------------------------------------------------
  // Route paths
  // ---------------------------------------------------------------------------
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeEvents = '/events';
  static const String routeTickets = '/tickets';
  static const String routeProfile = '/profile';

  // ---------------------------------------------------------------------------
  // User roles
  // ---------------------------------------------------------------------------
  static const String roleAttendee = 'attendee';
  static const String roleOrganizer = 'organizer';
  static const String roleDoorStaff = 'door_staff';
  static const String roleAdmin = 'admin';
}
