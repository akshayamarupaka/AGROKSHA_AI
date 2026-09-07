import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const _keyLanguage = 'agri_language';
  static const _keyDarkMode = 'agri_dark_mode';
  static const _keyState = 'agri_state';
  static const _keyDistrict = 'agri_district';
  static const _keyMandal = 'agri_mandal';
  static const _keyVillage = 'agri_village';
  static const _keyLat = 'agri_lat';
  static const _keyLon = 'agri_lon';
  static const _keyUserName = 'agri_user_name';
  static const _keyUserEmail = 'agri_user_email';
  static const _keyIsLoggedIn = 'agri_is_logged_in';
  static const _keyMuteGreetings = 'agri_mute_greetings';
  static const _keySelectedCrop = 'agri_selected_crop';
  static const _keyVoiceSpeed = 'agri_voice_speed';
  static const _keyLoginAttempts = 'agri_login_attempts';
  static const _keyLockoutTime = 'agri_lockout_time';
  static const _keyCropEntries = 'agri_crop_entries';
  static const _keyHasAcceptedTerms = 'hasAcceptedTermsLocallyV2';
  static const _keyUserModel = 'agri_user_model';
  static const _keyLastTab = 'agri_last_tab';

  final FlutterSecureStorage _secureStorage;
  final Map<String, String> _cache = {};

  StorageService._(this._secureStorage);

  static Future<StorageService> init() async {
    const secureStorage = FlutterSecureStorage();
    final service = StorageService._(secureStorage);
    await service._loadCache();
    return service;
  }

  Future<void> _loadCache() async {
    final all = await _secureStorage.readAll();
    _cache.addAll(all);
  }

  Future<void> _write(String key, String value) async {
    _cache[key] = value;
    await _secureStorage.write(key: key, value: value);
  }

  Future<void> _delete(String key) async {
    _cache.remove(key);
    await _secureStorage.delete(key: key);
  }

  // ── Language ──
  Future<void> setLanguage(String code) => _write(_keyLanguage, code);
  String getLanguage() => _cache[_keyLanguage] ?? 'en';

  // ── Dark Mode ──
  Future<void> setDarkMode(bool value) => _write(_keyDarkMode, value.toString());
  bool getDarkMode() => _cache[_keyDarkMode] == 'true';

  // ── Voice & Audio Settings ──
  Future<void> setMuteGreetings(bool value) => _write(_keyMuteGreetings, value.toString());
  bool getMuteGreetings() => _cache[_keyMuteGreetings] != 'false';
  Future<void> setVoiceSpeed(int speed) => _write(_keyVoiceSpeed, speed.toString());
  int getVoiceSpeed() => int.tryParse(_cache[_keyVoiceSpeed] ?? '1') ?? 1;

  // ── Location ──
  Future<void> saveLocation({
    required String state,
    required String district,
    required String mandal,
    String? village,
    required double lat,
    required double lon,
  }) async {
    await Future.wait([
      _write(_keyState, state),
      _write(_keyDistrict, district),
      _write(_keyMandal, mandal),
      if (village != null) _write(_keyVillage, village) else _delete(_keyVillage),
      _write(_keyLat, lat.toString()),
      _write(_keyLon, lon.toString()),
    ]);
  }

  String? getState() => _cache[_keyState];
  String? getDistrict() => _cache[_keyDistrict];
  String? getMandal() => _cache[_keyMandal];
  String? getVillage() => _cache[_keyVillage];
  double? getLat() => double.tryParse(_cache[_keyLat] ?? '');
  double? getLon() => double.tryParse(_cache[_keyLon] ?? '');

  bool get hasLocation => _cache.containsKey(_keyState) && _cache.containsKey(_keyDistrict);

  Future<void> clearLocation() async {
    await Future.wait([
      _delete(_keyState),
      _delete(_keyDistrict),
      _delete(_keyMandal),
      _delete(_keyVillage),
      _delete(_keyLat),
      _delete(_keyLon),
    ]);
  }

  // ── User Session ──
  Future<void> saveUser({required String name, required String email}) async {
    await Future.wait([
      _write(_keyUserName, name),
      _write(_keyUserEmail, email),
      _write(_keyIsLoggedIn, 'true'),
      _delete(_keyLoginAttempts),
      _delete(_keyLockoutTime),
    ]);
  }

  String getUserName() => _cache[_keyUserName] ?? 'Agroksha Farmer';
  String getUserEmail() => _cache[_keyUserEmail] ?? '';
  bool getIsLoggedIn() => _cache[_keyIsLoggedIn] == 'true';

  Future<void> clearUser() async {
    await Future.wait([
      _delete(_keyUserName),
      _delete(_keyUserEmail),
      _delete(_keyIsLoggedIn),
    ]);
  }

  // ── Login Cooldown & Rate Limiting ──
  int getLoginAttempts() => int.tryParse(_cache[_keyLoginAttempts] ?? '0') ?? 0;
  Future<void> incrementLoginAttempts() async {
    int attempts = getLoginAttempts() + 1;
    await _write(_keyLoginAttempts, attempts.toString());
  }
  
  Future<void> setLockoutTime(DateTime? time) async {
    if (time == null) {
      await _delete(_keyLockoutTime);
    } else {
      await _write(_keyLockoutTime, time.toIso8601String());
    }
  }

  // ── Crop Tracker Fallback ──
  Future<void> setCropEntries(String jsonStr) => _write(_keyCropEntries, jsonStr);
  String? getCropEntries() => _cache[_keyCropEntries];

  DateTime? getLockoutTime() {
    final val = _cache[_keyLockoutTime];
    if (val == null) return null;
    return DateTime.tryParse(val);
  }

  Future<void> resetLoginAttempts() async {
    await _delete(_keyLoginAttempts);
    await _delete(_keyLockoutTime);
  }

  // ── Terms Acceptance ──
  Future<void> setHasAcceptedTerms(bool value) async {
    await _write(_keyHasAcceptedTerms, value.toString());
  }

  bool getHasAcceptedTerms() {
    return _cache[_keyHasAcceptedTerms] == 'true';
  }

  Future<void> saveLegalAcceptance({
    required String privacyVer,
    required String termsVer,
    required String disclaimerVer,
  }) async {
    await Future.wait([
      _write('agri_privacy_ver', privacyVer),
      _write('agri_terms_ver', termsVer),
      _write('agri_disclaimer_ver', disclaimerVer),
      _write('agri_legal_accepted_at', DateTime.now().toIso8601String()),
      setHasAcceptedTerms(true),
    ]);
  }

  bool hasAcceptedCurrentLegal({
    required String reqPrivacyVer,
    required String reqTermsVer,
    required String reqDisclaimerVer,
  }) {
    final pVer = _cache['agri_privacy_ver'];
    final tVer = _cache['agri_terms_ver'];
    final dVer = _cache['agri_disclaimer_ver'];
    return pVer == reqPrivacyVer && tVer == reqTermsVer && dVer == reqDisclaimerVer;
  }

  // ── Selected Crop ──
  Future<void> setSelectedCrop(String crop) => _write(_keySelectedCrop, crop);
  String getSelectedCrop() => _cache[_keySelectedCrop] ?? 'Paddy';

  // ── UserModel Cache ──
  Future<void> setUserModel(String jsonStr) => _write(_keyUserModel, jsonStr);
  String? getUserModel() => _cache[_keyUserModel];
  Future<void> clearUserModel() => _delete(_keyUserModel);

  // ── Last Active Tab ──
  Future<void> setLastTab(int index) => _write(_keyLastTab, index.toString());
  int getLastTab() => int.tryParse(_cache[_keyLastTab] ?? '0') ?? 0;
  Future<void> clearLastTab() => _delete(_keyLastTab);

  // ── Generic Key-Value Caching ──
  Future<void> setCachedGeneric(String key, String jsonStr) => _write('cache_gen_$key', jsonStr);
  String? getCachedGeneric(String key) => _cache['cache_gen_$key'];

  // ── Weather Cache ──
  Future<void> saveWeatherCache(String jsonStr) => _write('agri_weather_cache_v2', jsonStr);
  String? getWeatherCache() => _cache['agri_weather_cache_v2'];

  Future<void> setString(String key, String value) => _write(key, value);
  String? getString(String key) => _cache[key];

  Future<void> clearAll() async {
    _cache.clear();
    await _secureStorage.deleteAll();
  }
}
