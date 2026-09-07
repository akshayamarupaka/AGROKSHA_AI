import '../services/supabase_auth_service.dart';
import '../services/supabase_service.dart';
/// ─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€



/// ——————————————————————————————————————————————————————————————————————————————————————————————————
/// AGROKSHA AI — Main State Management (Provider)
/// Language, Theme, Mute State, User Sessions
/// ——————————————————————————————————————————————————————————————————————————————————————————————————









import 'package:flutter/material.dart';




import '../models/models.dart';
import 'logger.dart';
import '../data/translations.dart';




import '../services/storage_service.dart';




import '../services/weather_service.dart';




import '../services/market_service.dart';




import '../services/ai_service.dart';









class AppProvider extends ChangeNotifier {
  StorageService get storage => _storage;

  Future<bool> signInOrSignUpWithPhone(String phone) async {
    try {
      await SupabaseAuthService.sendOtpToPhone(phone);
      return true;
    } catch (e) {
      debugPrint("Error sending phone OTP: $e");
      return false;
    }
  }

  Future<bool> verifyPhoneOtp({String? phoneNumber, String? token, String? phone, String? otp}) async {
    try {
      final p = phoneNumber ?? phone ?? '';
      final t = token ?? otp ?? '';
      final res = await SupabaseAuthService.verifyPhoneOtp(phoneNumber: p, token: t);
      if (res.user != null) {
        _shouldShowLanguagePrompt = true;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error verifying phone OTP: $e");
      return false;
    }
  }

  Future<bool> signInWithEmail({required String email, required String password}) async {
    try {
      final res = await SupabaseAuthService.signInWithEmail(email: email, password: password);
      if (res.user != null) {
        _shouldShowLanguagePrompt = true;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error sign in email: $e");
      return false;
    }
  }

  Future<bool> signUpWithEmail({required String name, required String email, required String password, String? phone}) async {
    try {
      final res = await SupabaseAuthService.signUpWithEmail(email: email, password: password, data: {'full_name': name, if (phone != null) 'phone': phone});
      if (res.user != null) {
        _shouldShowLanguagePrompt = true;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error sign up email: $e");
      return false;
    }
  }

  Future<void> completeOnboarding() async {
    await _storage.setHasAcceptedTerms(true);
    notifyListeners();
  }






  AppProvider(this._storage) { listenToAuthChanges(); }









  final StorageService _storage;









  // ─€─€ Helper: translate using current language ─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€─€




  String t(String key) => translate(key, _language.code);









  // ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ 




  // LANGUAGE




  // ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═  




    bool _farmerMode = false;
  bool get farmerMode => _farmerMode;
AppLanguage _language = AppLanguage.english;

  bool _shouldShowLanguagePrompt = false;
  bool get shouldShowLanguagePrompt => _shouldShowLanguagePrompt;

  void triggerLanguagePrompt() {
    _shouldShowLanguagePrompt = true;
    notifyListeners();
  }

  void completeLanguagePrompt() {
    _shouldShowLanguagePrompt = false;
    notifyListeners();
  }

  void setLanguage(AppLanguage lang) {
    _language = lang;
    _storage.setLanguage(lang.code);
    notifyListeners();

    // Sync preferred language to cloud profile
    final current = _currentUser;
    if (current != null) {
      final updated = current.copyWith(preferredLanguage: lang.code);
      _currentUser = updated;
      SupabaseService.instance.syncUserProfile(updated);
    }

    // Refresh localized AI insight
    fetchAiDailyInsight();
  }









  // ——— Legacy Telugu toggle (keep for backward compat) ———




  bool get isTeluguMode => _language == AppLanguage.telugu;
  String get langCode => _language.code;

  void toggleLanguage() {




    setLanguage(isTeluguMode ? AppLanguage.english : AppLanguage.telugu);




  }









  // ══════════════════════════════════════════════════════════════════




  // THEME




  // ══════════════════════════════════════════════════════════════════




  ThemeMode _themeMode = ThemeMode.light;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;









  void toggleTheme() {




    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;




    _storage.setDarkMode(isDarkMode);




    notifyListeners();




  }









  // ══════════════════════════════════════════════════════════════════




  // VOICE & AUDIO SETTINGS




  // ══════════════════════════════════════════════════════════════════




  bool _muteGreetings = true;




  int _voiceSpeed = 1; // 0: Slow, 1: Normal, 2: Fast









  void toggleMuteGreetings() {




    _muteGreetings = !_muteGreetings;




    _storage.setMuteGreetings(_muteGreetings);




    notifyListeners();




  }









  void setVoiceSpeed(int speed) {




    if (speed >= 0 && speed <= 2) {




      _voiceSpeed = speed;




      _storage.setVoiceSpeed(speed);




      notifyListeners();




    }




  }









  // ══════════════════════════════════════════════════════════════════




  // USER

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  set currentUser(UserModel? user) {
    _currentUser = user;
    notifyListeners();
  }
  bool get isLoggedIn => _currentUser != null;

  String? _supabaseUid;
  String? get supabaseUid => _supabaseUid;

  final Map<String, String> _localizedNamesCache = {};

  String getLocalizedUserName() {
    final name = _currentUser?.name ?? 'Agroksha Farmer';
    if (_language == AppLanguage.english) return name;
    
    final cacheKey = 'trans_name_${_language.code}_$name';
    final cached = _storage.getString(cacheKey);
    if (cached != null && cached.isNotEmpty) return cached;
    
    _lazyTranslateName(name, _language);
    return name;
  }

  void _lazyTranslateName(String name, AppLanguage lang) async {
    final cacheKey = 'trans_name_${lang.code}_$name';
    if (_localizedNamesCache.containsKey(cacheKey)) return;
    _localizedNamesCache[cacheKey] = name;

    try {
      final langName = lang.displayName.split('(').first.trim();
      final prompt = "Transliterate or translate the Indian person's name '$name' into $langName script. Return ONLY the translated/transliterated name, nothing else. No english script, no explanations.";
      final res = await AIService.chat(userMessage: prompt, language: lang);
      if (res.isNotEmpty && !res.contains('AI') && !res.contains('model')) {
        await _storage.setString(cacheKey, res.trim());
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Lazy name translation failed: $e");
    }
  }

  AppLanguage get language => _language;
  bool get muteGreetings => _muteGreetings;
  int get voiceSpeed => _voiceSpeed;

  void listenToAuthChanges() {
    SupabaseAuthService.authStateChanges.listen((state) async {
      final user = state.session?.user;
      debugPrint("AppProvider: Supabase Auth state changed: ${state.event}. User: ${user?.email}");
      
      if (user != null) {
        _supabaseUid = user.id;
        // Fetch real profile from Supabase
        final cloudUser = await SupabaseService.instance.fetchUserProfile(user.id);
        if (cloudUser != null) {
          // If the name looks like a hex code or is empty, fallback to metadata name
          if (cloudUser.name.isEmpty || cloudUser.name.contains(RegExp(r'[0-9]{5,}'))) {
            _currentUser = cloudUser.copyWith(name: user.userMetadata?['full_name'] ?? 'Agroksha Farmer');
          } else {
            _currentUser = cloudUser;
          }
        } else {
          // If no profile in Supabase but user exists in Auth
          _currentUser = UserModel(
            id: user.id,
            name: user.userMetadata?['full_name'] ?? 'Agroksha Farmer',
            email: user.email ?? '',
            profileImagePath: user.userMetadata?['avatar_url'],
            role: 'farmer',
          );
          // Sync new profile to DB
          await SupabaseService.instance.syncUserProfile(_currentUser!);
        }
      } else {
        _supabaseUid = null;
        _currentUser = null;
        _storage.clearUser();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    });
  }

  Future<bool> signInWithGoogle() async {
    try {
      final success = await SupabaseAuthService.signInWithGoogle();
      if (success) {
        _shouldShowLanguagePrompt = true;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Google Sign In Error in Provider: $e");
      rethrow;
    }
  }

  Future<bool> signInAnonymously() async {
    try {
      final response = await SupabaseAuthService.signInAnonymously();
      if (response.user != null) {
        // Profile creation handled by stream
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Anonymous Sign In Error in Provider: $e");
      rethrow;
    }
  }

  Future<void> logout() async {
    await SupabaseAuthService.logout();
    _currentUser = null;
    _supabaseUid = null;
    _storage.clearUser();
    notifyListeners();
  }

  Future<void> updateProfile(UserModel user) async {
    try {
      _currentUser = user;
      await SupabaseService.instance.syncUserProfile(user);
      notifyListeners();
    } catch (e) {
      debugPrint("Error updating profile: $e");
      rethrow;
    }
  }

  // FARMER LOCATION




  // ══════════════════════════════════════════════════════════════════




  FarmerLocation? _farmerLocation;
  FarmerLocation? get farmerLocation => _farmerLocation;
  bool get hasLocation => _farmerLocation != null;









  Future<void> saveLocation(FarmerLocation loc) async {




    _farmerLocation = loc;




    await _storage.saveLocation(




      state: loc.state,




      district: loc.district,




      mandal: loc.mandal,




      village: loc.village,         // nullable — storage accepts String?




      lat: loc.lat,




      lon: loc.lon,




    );




    notifyListeners();




    // Re-fetch weather for new location




    await fetchWeather();




    await fetchCropRisks();




  }









  void _loadLocationFromStorage() {




    final state = _storage.getState();




    final district = _storage.getDistrict();




    if (state != null && district != null) {




      _farmerLocation = FarmerLocation(




        state: state,




        district: district,




        mandal: _storage.getMandal() ?? '',




        village: _storage.getVillage(), // nullable — optional




        lat: _storage.getLat() ?? 17.38,




        lon: _storage.getLon() ?? 78.48,




      );




    }




  }









  // ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ 




  // WEATHER




  // ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ 




  WeatherModel? _weather;
  WeatherModel? get weather => _weather;
  List<WeatherDay> get forecast => _forecast;
  bool get isWeatherLoading => _isWeatherLoading;
  String? get weatherError => _weatherError;




  List<WeatherDay> _forecast = [];




  bool _isWeatherLoading = false;




  String? _weatherError;









  Future<void> fetchWeather() async {
    _isWeatherLoading = true;
    _weatherError = null;
    notifyListeners();

    try {
      final locRes = await WeatherService.resolveLocation(savedLocation: _farmerLocation);
      final result = await WeatherService.fetchWeather(
        lat: locRes.lat,
        lon: locRes.lon,
        locationName: locRes.locationName,
        villageName: locRes.village,
        gpsStatus: locRes.gpsStatus,
        weatherAccuracy: locRes.weatherAccuracy,
        storage: _storage,
      );

      _weather = result.current;
      _forecast = result.forecast;
    } catch (e) {
      AppLogger.error('AppProvider: fetchWeather error', error: e, tag: 'WEATHER');
      _weatherError = t(S.weatherError);
    } finally {
      _isWeatherLoading = false;
      notifyListeners();
    }
  }








  // ══════════════════════════════════════════════════════════════════




  // CROP RISKS




  // ══════════════════════════════════════════════════════════════════




  List<CropRiskModel> _cropRisks = [];




  bool _isCropRiskLoading = false;









  List<CropRiskModel> get cropRisks => _cropRisks;
  bool get isCropRiskLoading => _isCropRiskLoading;









  Future<void> fetchCropRisks() async {
    _isCropRiskLoading = true;
    notifyListeners();

    try {
      final hum = _weather?.humidity ?? 65.0;
      final temp = _weather?.temperature ?? 28.0;
      final isHighHum = hum > 70;
      final isHighTemp = temp > 30;

      _cropRisks = [
        CropRiskModel(
          cropName: 'Rice',
          cropEmoji: '🌾',
          riskLevel: isHighHum ? RiskLevel.high : RiskLevel.medium,
          riskPercentage: isHighHum ? 82 : 45,
          description: isHighHum ? 'Blast & sheath blight risk high due to humidity' : 'Moderate fungal risk',
        ),
        CropRiskModel(
          cropName: 'Cotton',
          cropEmoji: '🌿',
          riskLevel: isHighTemp ? RiskLevel.high : RiskLevel.medium,
          riskPercentage: isHighTemp ? 75 : 50,
          description: isHighTemp ? 'Sucking pest & bollworm pressure elevated' : 'Bollworm pressure moderate',
        ),
        const CropRiskModel(
          cropName: 'Maize',
          cropEmoji: '🌽',
          riskLevel: RiskLevel.none,
          riskPercentage: 14,
          description: 'Favorable growing conditions',
        ),
        CropRiskModel(
          cropName: 'Chilli',
          cropEmoji: '🌶️',
          riskLevel: isHighHum ? RiskLevel.high : RiskLevel.medium,
          riskPercentage: isHighHum ? 78 : 52,
          description: 'Thrips and die-back fungal risk',
        ),
      ];
    } catch (e) {
      AppLogger.error('fetchCropRisks error', error: e, tag: 'PROVIDER');
    } finally {
      _isCropRiskLoading = false;
      notifyListeners();
    }
  }

  FarmerSuggestion? _todaySuggestion;
  FarmerSuggestion? get todaySuggestion => _todaySuggestion;




  String _selectedCrop = 'Paddy';
  String get selectedCrop => _selectedCrop;


  void updateProfileDetails({
    String? name, String? crop, String? farmSize, List<String>? pastCrops, String? imagePath,
    String? gender, String? dob, String? aadhaar, String? state, String? district, 
    String? mandal, String? village, String? soilType, String? irrigationType, 
    String? cropStage, int? experienceYears, List<CropHistory>? cropHistoryList
  }) {
    if (_currentUser != null) {
      _currentUser = UserModel(
        id: _currentUser!.id,
        name: name ?? _currentUser!.name,
        email: _currentUser!.email,
        mobile: _currentUser!.mobile,
        location: _currentUser!.location,
        age: _currentUser!.age,
        farmSize: farmSize ?? _currentUser!.farmSize,
        preferredCrops: _currentUser!.preferredCrops,
        profileImagePath: imagePath ?? _currentUser!.profileImagePath,
        pastCrops: pastCrops ?? _currentUser!.pastCrops,
        gender: gender ?? _currentUser!.gender,
        dob: dob ?? _currentUser!.dob,
        aadhaar: aadhaar ?? _currentUser!.aadhaar,
        state: state ?? _currentUser!.state,
        district: district ?? _currentUser!.district,
        mandal: mandal ?? _currentUser!.mandal,
        village: village ?? _currentUser!.village,
        soilType: soilType ?? _currentUser!.soilType,
        irrigationType: irrigationType ?? _currentUser!.irrigationType,
        cropStage: cropStage ?? _currentUser!.cropStage,
        experienceYears: experienceYears ?? _currentUser!.experienceYears,
        cropHistoryList: cropHistoryList ?? _currentUser!.cropHistoryList,
      );
    }
    if (crop != null && crop.isNotEmpty) {
      _selectedCrop = crop;
    }
    notifyListeners();
    // Persist to local storage (if needed) and Supabase
    SupabaseService.instance.syncUserProfile(_currentUser!);
  }


  void updateUserName(String name) {
    if (_currentUser != null) {
      _currentUser = UserModel(
        id: _currentUser!.id,
        name: name,
        email: _currentUser!.email,
      );
      notifyListeners();
    }
  }




  // Alias used by settings dialog
  void updateSelectedCrop(String crop) => setSelectedCrop(crop);

  void setSelectedCrop(String crop) {




    _selectedCrop = crop;




    notifyListeners();




  }









  // ══════════════════════════════════════════════════════════════════




  // AI DAILY INSIGHT




  // ══════════════════════════════════════════════════════════════════




  String? _aiDailyInsight;
  String? get aiDailyInsight => _aiDailyInsight;
  bool get isAiInsightLoading => _isAiInsightLoading;




  bool _isAiInsightLoading = false;


















  // ══════════════════════════════════════════════════════════════════




  // MARKET DATA — Live via MarketService (3-attempt + MSP fallback)




  // ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═ ═  




  List<MarketItem> _allMarketItems = [];
  List<MarketItem> get allMarketItems => _allMarketItems;
  bool get isMarketLoading => _isMarketLoading;
  bool get isMarketReal => _isMarketReal;
  String get marketSource => _marketSource;

  List<MarketItem> get cropMarket => _allMarketItems.where((e) => e.category == MarketCategory.crop).toList();
  List<MarketItem> get vegetableMarket => _allMarketItems.where((e) => e.category == MarketCategory.vegetable).toList();
  List<MarketItem> get fruitMarket => _allMarketItems.where((e) => e.category == MarketCategory.fruit).toList();
  List<MarketItem> get highDemandMarket => _allMarketItems.where((e) => e.trend == MarketTrend.highDemand).toList();
  List<MarketItem> get risingMarket => _allMarketItems.where((e) => e.trend == MarketTrend.rising).toList();




  bool _isMarketLoading = false;




  bool _isMarketReal = false;




  String _marketSource = '';



  Future<void> initialize() async {
    // Restore preferences
    final langCode = _storage.getLanguage();
    _language = AppLanguageExt.fromCode(langCode);
    _themeMode = _storage.getDarkMode() ? ThemeMode.dark : ThemeMode.light;

    // Restore voice settings
    _muteGreetings = _storage.getMuteGreetings();
    _voiceSpeed = _storage.getVoiceSpeed();

    // Restore basic user session instantly from Auth
    final user = SupabaseAuthService.currentUser;
    if (user != null) {
      _supabaseUid = user.id;
      final cloudUser = await SupabaseService.instance.fetchUserProfile(user.id);
      if (cloudUser != null) {
        _currentUser = cloudUser;
      } else {
        _currentUser = UserModel(
          id: user.id,
          name: user.userMetadata?['full_name'] ?? 'Agroksha Farmer',
          email: user.email ?? '',
          profileImagePath: user.userMetadata?['avatar_url'],
          role: 'farmer',
        );
      }
    }

    // Restore location
    _loadLocationFromStorage();

    // Load suggestion + daily tip
    _loadSuggestion();
    _loadDailyTip();

    notifyListeners();

    // Fetch live data in background
    fetchWeather();
    fetchCropRisks();
    fetchMarketData();
    fetchAiDailyInsight();
  }

  Future<void> initializeDashboard() async {
    if (_weather == null || _cropRisks.isEmpty) {
      await Future.wait([fetchWeather(), fetchCropRisks()]);
    }
  }



  void removeCropEntry(String id) {
    _cropEntries.removeWhere((e) => e.id == id);
    notifyListeners();
  }
  Future<void> fetchMarketData({bool forceRefresh = false}) async {
    _isMarketLoading = true;
    notifyListeners();
    try {
      final state = _farmerLocation?.state ?? 'Telangana';
      final district = _farmerLocation?.district ?? 'Hyderabad';
      final result = await MarketService.fetchLiveMarketData(
        state: state,
        district: district,
        forceRefresh: forceRefresh,
      );
      _allMarketItems = result.items;
      _isMarketReal = result.isReal;
      _marketSource = result.source;
    } catch (_) {
      _allMarketItems = [];
      _isMarketReal = false;
      _marketSource = 'Unavailable';
    }
    _isMarketLoading = false;
    notifyListeners();
  }

  final List<CropTrackerEntry> _cropEntries = [];
  List<CropTrackerEntry> get cropEntries => List.unmodifiable(_cropEntries);

  Future<void> addCropEntry(CropTrackerEntry entry) async {
    _cropEntries.insert(0, entry);
    notifyListeners();
  }



  DailyCareTip? _dailyCareTip;
  DailyCareTip? get dailyCareTip => _dailyCareTip;
  bool get isRecommendationLoading => _isRecommendationLoading;
  SoilType? get selectedSoil => _selectedSoil;
  Season? get selectedSeason => _selectedSeason;









  bool _isRecommendationLoading = false;




  SoilType? _selectedSoil;




  Season? _selectedSeason;









  List<CropRecommendation> _recommendations = [];
  List<CropRecommendation> get recommendations => _recommendations;

  _loadDailyTip() {
    _dailyCareTip = const DailyCareTip(
      emoji: '🌱',
      title: 'Field Drainage & Ventilation',
      message: 'Ensure proper water drainage channels are cleared around the plot to prevent root rot during unexpected rains.',
      category: 'Field Care',
    );
  }

  Future<void> fetchAiDailyInsight() async {
    if (_isAiInsightLoading) return;
    _isAiInsightLoading = true;
    notifyListeners();
    try {
      _aiDailyInsight = await AIService.generateDailySuggestion(
        language: _language,
        weather: _weather,
        location: _farmerLocation,
        currentCrop: _selectedCrop,
        marketData: _allMarketItems,
      );
    } catch (_) {
      _aiDailyInsight = null;
    }
    _isAiInsightLoading = false;
    notifyListeners();
  }

  Future<void> refreshDashboard() async {
    await Future.wait([fetchWeather(), fetchCropRisks(), fetchMarketData()]);
    _loadSuggestion();
    _loadDailyTip();
    fetchAiDailyInsight();
  }









  void selectSoil(SoilType soil) { _selectedSoil = soil; notifyListeners(); }




  void selectSeason(Season season) { _selectedSeason = season; notifyListeners(); }









  Future<void> analyzeRecommendations() async {
    if (_selectedSoil == null || _selectedSeason == null) return;
    _isRecommendationLoading = true;
    _recommendations = [];
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    final soil = _selectedSoil!;
    final season = _selectedSeason!;

    if (soil == SoilType.black && season == Season.kharif) {
      _recommendations = const [
        CropRecommendation(
          cropName: 'Cotton',
          cropEmoji: '🌿',
          riskLevel: RiskLevel.low,
          riskPercentage: 15,
          suitabilityNote: 'Excellent moisture retention in black soil suits Cotton in Kharif.',
          benefits: ['High Yield Potential', 'Optimal Soil Moisture', 'Good Market Price'],
        ),
        CropRecommendation(
          cropName: 'Soybean',
          cropEmoji: '🫛',
          riskLevel: RiskLevel.low,
          riskPercentage: 20,
          suitabilityNote: 'Fixes soil nitrogen naturally; highly compatible with black soil.',
          benefits: ['Low Fertilizer Cost', 'Nitrogen Fixation', 'Short Duration'],
        ),
      ];
    } else {
      _recommendations = const [
        CropRecommendation(
          cropName: 'Rice (Paddy)',
          cropEmoji: '🌾',
          riskLevel: RiskLevel.low,
          riskPercentage: 18,
          suitabilityNote: 'Well-suited for season and regional irrigation availability.',
          benefits: ['Stable MSP Price', 'High Demand', 'Proven Regional Track Record'],
        ),
        CropRecommendation(
          cropName: 'Maize',
          cropEmoji: '🌽',
          riskLevel: RiskLevel.low,
          riskPercentage: 22,
          suitabilityNote: 'Lower water requirement with consistent market demand.',
          benefits: ['Quick Cycle', 'Lower Risk', 'Poultry Feed Demand'],
        ),
      ];
    }

    _isRecommendationLoading = false;
    notifyListeners();
  }









  void clearRecommendations() {




    _recommendations = [];




    _selectedSoil = null;




    _selectedSeason = null;




    notifyListeners();




  }









  // ══════════════════════════════════════════════════════════════════




  // PULL-TO-REFRESH




  // ══════════════════════════════════════════════════════════════════


  void _loadSuggestion() {
    final crop = _selectedCrop.isNotEmpty ? _selectedCrop : 'Rice';
    _todaySuggestion = FarmerSuggestion(
      type: SuggestionType.irrigation,
      titleEn: 'Optimal irrigation schedule for ' + crop,
      titleTe: crop + ' పంటకు తగిన నీటి యాజమాన్యం సూచన',
      titleHi: crop + ' की फसल के लिए अनुकूल सिंचाई सलाह',
      descriptionEn: 'Based on current soil moisture and weather, light irrigation during early morning is recommended.',
      descriptionTe: 'ప్రస్తుత వాతావరణం మరియు నేల తేమ దృష్ట్యా, ఉదయాన్నే తేలికపాటి తడి అందించడం శ్రేయస్కరం.',
      descriptionHi: 'वर्तमान मौसम और मिट्टी की नमी को ध्यान में रखते हुए, सुबह के समय हल्की सिंचाई की सलाह दी जाती है।',
    );
  }
}
