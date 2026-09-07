import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:agrokshaai/config/env.dart';
import 'theme/app_theme.dart';
import 'utils/app_provider.dart';
import 'services/storage_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/basic_details_screen.dart';
import 'screens/farm_id_screen.dart';
import 'screens/legal_acceptance_screen.dart';
import 'screens/preferences_screen.dart';
import 'config/env_config.dart';
import 'services/connectivity_service.dart';
import 'firebase_options.dart';
import 'services/auth_onboarding_manager.dart';
import 'utils/logger.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Suppress Flutter framework errors in release mode
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kReleaseMode) {
      FlutterError.dumpErrorToConsole(details, forceReport: false);
    } else {
      FlutterError.presentError(details);
    }
  };

  // Catch all uncaught async errors
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught Platform Error', error: error, stackTrace: stack, tag: 'CRASH');
    return true; // handled — prevents app crash
  };

  // Replace default red error screen with branded fallback
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: Container(
        color: AppColors.darkBackground,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🌾', style: TextStyle(fontSize: 48)),
              SizedBox(height: 12),
              Text('AGROKSHA AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 20)),
              SizedBox(height: 8),
              Text('Something went wrong.\nPlease restart the app.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  };

  // Lock to portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar for immersive UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  runApp(const AgroKshaApp());
}

class AgroKshaApp extends StatelessWidget {
  const AgroKshaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppInitializer();
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  static bool _isAppInitialized = false;
  static AppProvider? _cachedProvider;

  bool _initialized = false;
  late AppProvider _provider;
  Widget? _initialScreen;

  @override
  void initState() {
    super.initState();
    if (_isAppInitialized && _cachedProvider != null) {
      _provider = _cachedProvider!;
      _initialized = true;
    } else {
      _initApp();
    }
  }

  Future<void> _initApp() async {
    final storage = await StorageService.init();
    await EnvConfig.init();

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      AppLogger.info('Firebase initialized successfully', tag: 'INIT');
    } catch (e) {
      AppLogger.error('Firebase Initialization Error', error: e, tag: 'INIT');
    }

    try {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        anonKey: Env.supabaseAnonKey,
      );
      AppLogger.info('Supabase initialized successfully', tag: 'INIT');
    } catch (e) {
      AppLogger.error('Supabase Initialization Error', error: e, tag: 'INIT');
    }

    ConnectivityService.instance.init();

    final provider = AppProvider(storage);
    await provider.initialize();

    _initialScreen = await AuthOnboardingManager.instance.determineInitialScreen(
      storage: storage,
      currentUser: provider.currentUser,
    );

    _cachedProvider = provider;
    _isAppInitialized = true;

    if (mounted) {
      setState(() {
        _provider = provider;
        _initialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Scaffold(
          backgroundColor: const Color(0xFF050E07),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/agroksha_logo.png',
                  width: 110,
                  height: 110,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.eco, color: Colors.white, size: 80),
                ),
                const SizedBox(height: 32),
                const SizedBox(
                  width: 120,
                  height: 3,
                  child: LinearProgressIndicator(
                    color: Color(0xFF2E9659),
                    backgroundColor: Color(0xFF1A3020),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<AppProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'AGROKSHA AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: provider.themeMode,
            home: _initialScreen ?? _buildHome(provider),
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.0),
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHome(AppProvider provider) {
    final supaUser = provider.currentUser;
    if (supaUser == null) {
      return const LoginScreen();
    }
    if (!supaUser.isFullyOnboarded) {
      return BasicDetailsScreen(requiresMobile: supaUser.mobile == null || supaUser.mobile!.isEmpty);
    }
    return HomeScreen();
  }
}
