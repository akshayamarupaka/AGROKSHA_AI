import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import '../services/supabase_auth_service.dart';
import '../services/supabase_service.dart';
import '../services/storage_service.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/basic_details_screen.dart';
import '../screens/legal_acceptance_screen.dart';
import '../screens/preferences_screen.dart';
import '../utils/logger.dart';

enum AppRouteState {
  unauthenticated,
  needsLanguage,
  needsLegalAcceptance,
  needsProfileCompletion,
  authenticatedAndComplete,
}

class AuthOnboardingManager {
  static final AuthOnboardingManager instance = AuthOnboardingManager._internal();
  AuthOnboardingManager._internal();

  /// Determine target screen deterministically based on current session & profile.
  Future<Widget> determineInitialScreen({
    required StorageService storage,
    UserModel? currentUser,
  }) async {
    final supaUser = SupabaseAuthService.currentUser;
    if (supaUser == null) {
      AppLogger.info('AuthOnboardingManager: No active session. Routing to LoginScreen.', tag: 'AUTH');
      return const LoginScreen();
    }

    AppLogger.info('AuthOnboardingManager: Active session found for user ID ${supaUser.id}.', tag: 'AUTH');

    // Load or refresh user profile from Supabase if needed
    UserModel? user = currentUser;
    if (user == null || user.id != supaUser.id) {
      try {
        user = await SupabaseService.instance.fetchUserProfile(supaUser.id);
      } catch (e) {
        AppLogger.error('AuthOnboardingManager: Error fetching profile for ${supaUser.id}', error: e, tag: 'AUTH');
      }
    }

    user ??= UserModel(
      id: supaUser.id,
      name: supaUser.userMetadata?['full_name'] ?? 'Agroksha Farmer',
      email: supaUser.email ?? '',
      profileImagePath: supaUser.userMetadata?['avatar_url'],
      role: 'farmer',
    );

    // 1. Language check
    final hasLanguage = (user.preferredLanguage != null && user.preferredLanguage!.isNotEmpty) || storage.getLanguage().isNotEmpty;
    if (!hasLanguage) {
      AppLogger.info('AuthOnboardingManager: Language not selected. Routing to PreferencesScreen.', tag: 'AUTH');
      return const PreferencesScreen(isOnboarding: true);
    }

    // 2. Legal Acceptance check
    final acceptedLegal = storage.hasAcceptedCurrentLegal(
      reqPrivacyVer: LegalAcceptanceScreen.currentPrivacyVersion,
      reqTermsVer: LegalAcceptanceScreen.currentTermsVersion,
      reqDisclaimerVer: LegalAcceptanceScreen.currentDisclaimerVersion,
    );
    if (!acceptedLegal) {
      AppLogger.info('AuthOnboardingManager: Legal terms not accepted. Routing to LegalAcceptanceScreen.', tag: 'AUTH');
      return const LegalAcceptanceScreen();
    }

    // 3. Onboarding completion check
    if (user.isFullyOnboarded) {
      AppLogger.info('AuthOnboardingManager: User fully onboarded. Routing to HomeScreen.', tag: 'AUTH');
      return HomeScreen();
    } else {
      AppLogger.info('AuthOnboardingManager: User incomplete onboarding. Routing to BasicDetailsScreen.', tag: 'AUTH');
      return BasicDetailsScreen(requiresMobile: user.mobile == null || user.mobile!.isEmpty);
    }
  }
}
