import 'dart:convert';
import 'package:flutter/foundation.dart';

/// ─────────────────────────────────────────────────────────────────────────────



/// AGROKSHA AI — Data Models v2



/// All entity models for the app — null-safe, API-ready



/// ─────────────────────────────────────────────────────────────────────────────







// ── Export translations & language enum for convenience ──



export '../data/translations.dart';







// ══════════════════════════════════════════════════════════════════════════════



// RISK LEVEL



// ══════════════════════════════════════════════════════════════════════════════



enum RiskLevel { none, low, medium, high }







extension RiskLevelExtension on RiskLevel {



  String get label {



    switch (this) {



      case RiskLevel.none: return 'NO RISK';



      case RiskLevel.low: return 'LOW RISK';



      case RiskLevel.medium: return 'MEDIUM RISK';



      case RiskLevel.high: return 'HIGH RISK';



    }



  }



}







// ══════════════════════════════════════════════════════════════════════════════



// SOIL TYPE



// ══════════════════════════════════════════════════════════════════════════════



enum SoilType { black, red, sandy, loamy, clay, unknown }







extension SoilTypeExtension on SoilType {



  String get displayName {



    switch (this) {



      case SoilType.black: return 'Black Soil';

      case SoilType.red: return 'Red Soil';

      case SoilType.sandy: return 'Sandy Soil';

      case SoilType.loamy: return 'Loamy Soil';

      case SoilType.clay: return 'Clay Soil';

      case SoilType.unknown: return "Don't Know";

    }

  }

  String get emoji {

    switch (this) {

      case SoilType.black: return '⚫';

      case SoilType.red: return '🔴';

      case SoilType.sandy: return '🟡';

      case SoilType.loamy: return '🟤';

      case SoilType.clay: return '🟠';

      case SoilType.unknown: return '❓';

    }

  }







  String get key => name;



}







// ══════════════════════════════════════════════════════════════════════════════



// SEASON



// ══════════════════════════════════════════════════════════════════════════════



enum Season { kharif, rabi, summer }







extension SeasonExtension on Season {



  String get displayName {



    switch (this) {



      case Season.kharif: return 'Kharif (June–Oct)';



      case Season.rabi: return 'Rabi (Nov–Mar)';



      case Season.summer: return 'Summer (Apr–Jun)';



    }



  }







  String get emoji {



    switch (this) {



      case Season.kharif: return '🌧️';



      case Season.rabi: return '❄️';



      case Season.summer: return '☀️';



    }



  }







  String get key => name;



}







// ══════════════════════════════════════════════════════════════════════════════



// CURRENT WEATHER MODEL



// ══════════════════════════════════════════════════════════════════════════════



class WeatherModel {
  final double temperature;
  final double apparentTemperature;
  final double humidity;
  final double rainChance;
  final double windSpeed;
  final double uvIndex;
  final String condition;
  final String conditionIcon;
  final String locationName;
  final String sunrise;
  final String sunset;
  final DateTime lastUpdated;
  final bool isGpsActive;
  final bool isOffline;
  final String? villageName;
  final String gpsStatus;
  final String weatherAccuracy;

  const WeatherModel({
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.rainChance,
    required this.windSpeed,
    this.uvIndex = 3.5,
    required this.condition,
    required this.conditionIcon,
    required this.locationName,
    required this.sunrise,
    required this.sunset,
    required this.lastUpdated,
    this.isGpsActive = true,
    this.isOffline = false,
    this.villageName,
    this.gpsStatus = 'High Accuracy GPS',
    this.weatherAccuracy = '98% High Accuracy',
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) => WeatherModel(
        temperature: (json['temperature'] as num).toDouble(),
        apparentTemperature: (json['apparentTemperature'] as num? ?? json['temperature'] as num).toDouble(),
        humidity: (json['humidity'] as num).toDouble(),
        rainChance: (json['rainChance'] as num).toDouble(),
        windSpeed: (json['windSpeed'] as num).toDouble(),
        uvIndex: (json['uvIndex'] as num? ?? 3.5).toDouble(),
        condition: json['condition'] as String,
        conditionIcon: json['conditionIcon'] as String,
        locationName: json['locationName'] as String,
        sunrise: json['sunrise'] as String? ?? '06:00',
        sunset: json['sunset'] as String? ?? '18:30',
        lastUpdated: json['lastUpdated'] != null ? DateTime.parse(json['lastUpdated'] as String) : DateTime.now(),
        isGpsActive: json['isGpsActive'] as bool? ?? true,
        isOffline: json['isOffline'] as bool? ?? false,
        villageName: json['villageName'] as String?,
        gpsStatus: json['gpsStatus'] as String? ?? 'High Accuracy GPS',
        weatherAccuracy: json['weatherAccuracy'] as String? ?? '98% High Accuracy',
      );

  Map<String, dynamic> toJson() => {
        'temperature': temperature,
        'apparentTemperature': apparentTemperature,
        'humidity': humidity,
        'rainChance': rainChance,
        'windSpeed': windSpeed,
        'uvIndex': uvIndex,
        'condition': condition,
        'conditionIcon': conditionIcon,
        'locationName': locationName,
        'sunrise': sunrise,
        'sunset': sunset,
        'lastUpdated': lastUpdated.toIso8601String(),
        'isGpsActive': isGpsActive,
        'isOffline': isOffline,
        'villageName': villageName,
        'gpsStatus': gpsStatus,
        'weatherAccuracy': weatherAccuracy,
      };

  WeatherModel copyWith({
    double? temperature,
    double? apparentTemperature,
    double? humidity,
    double? rainChance,
    double? windSpeed,
    double? uvIndex,
    String? condition,
    String? conditionIcon,
    String? locationName,
    String? sunrise,
    String? sunset,
    DateTime? lastUpdated,
    bool? isGpsActive,
    bool? isOffline,
  }) {
    return WeatherModel(
      temperature: temperature ?? this.temperature,
      apparentTemperature: apparentTemperature ?? this.apparentTemperature,
      humidity: humidity ?? this.humidity,
      rainChance: rainChance ?? this.rainChance,
      windSpeed: windSpeed ?? this.windSpeed,
      uvIndex: uvIndex ?? this.uvIndex,
      condition: condition ?? this.condition,
      conditionIcon: conditionIcon ?? this.conditionIcon,
      locationName: locationName ?? this.locationName,
      sunrise: sunrise ?? this.sunrise,
      sunset: sunset ?? this.sunset,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isGpsActive: isGpsActive ?? this.isGpsActive,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}

class FarmerAdvisory {
  final String title;
  final String subtitle;
  final String status;
  final String icon;

  const FarmerAdvisory({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.icon,
  });
}







// ══════════════════════════════════════════════════════════════════════════════



// 7-DAY WEATHER FORECAST MODEL



// ══════════════════════════════════════════════════════════════════════════════



class WeatherDay {



  final String date;



  final String dayLabel;



  final String emoji;



  final String condition;



  final double maxTemp;



  final double minTemp;



  final double rainChance;







  const WeatherDay({



    required this.date,



    required this.dayLabel,



    required this.emoji,



    required this.condition,



    required this.maxTemp,



    required this.minTemp,



    required this.rainChance,



  });



}







// ══════════════════════════════════════════════════════════════════════════════



// CROP RISK MODEL



// ══════════════════════════════════════════════════════════════════════════════



class CropRiskModel {



  final String cropName;



  final String cropEmoji;



  final RiskLevel riskLevel;



  final double riskPercentage;



  final String? description;







  const CropRiskModel({



    required this.cropName,



    required this.cropEmoji,



    required this.riskLevel,



    required this.riskPercentage,



    this.description,



  });







  factory CropRiskModel.fromJson(Map<String, dynamic> json) => CropRiskModel(



        cropName: json['cropName'] as String,



        cropEmoji: json['cropEmoji'] as String,



        riskLevel: RiskLevel.values.firstWhere(



          (e) => e.name == json['riskLevel'],



          orElse: () => RiskLevel.none,



        ),



        riskPercentage: (json['riskPercentage'] as num).toDouble(),



        description: json['description'] as String?,



      );



}







// ══════════════════════════════════════════════════════════════════════════════



// CROP RECOMMENDATION MODEL



// ══════════════════════════════════════════════════════════════════════════════



class CropRecommendation {



  final String cropName;



  final String cropEmoji;



  final RiskLevel riskLevel;



  final double riskPercentage;



  final String suitabilityNote;



  final List<String> benefits;







  const CropRecommendation({



    required this.cropName,



    required this.cropEmoji,



    required this.riskLevel,



    required this.riskPercentage,



    required this.suitabilityNote,



    required this.benefits,



  });



}







// ══════════════════════════════════════════════════════════════════════════════



// FARMER LOCATION MODEL



// ══════════════════════════════════════════════════════════════════════════════



class FarmerLocation {



  final String state;



  final String district;



  final String mandal;



  final String? village;   // optional — farmer can skip



  final double lat;



  final double lon;







  const FarmerLocation({



    required this.state,



    required this.district,



    required this.mandal,



    this.village,



    required this.lat,



    required this.lon,



  });







  String get displayShort => village != null ? '$village, $district' : '$mandal, $district';



  String get displayFull {



    final parts = [if (village != null) village!, mandal, district, state];



    return parts.join(', ');



  }



}







// ══════════════════════════════════════════════════════════════════════════════



// FARMER SUGGESTION MODEL



// ══════════════════════════════════════════════════════════════════════════════



enum SuggestionType { irrigation, pesticide, market, weather, sowing, harvest }







extension SuggestionTypeExt on SuggestionType {



  String get emoji {



    switch (this) {



      case SuggestionType.irrigation: return '💧';



      case SuggestionType.pesticide: return '🌿';



      case SuggestionType.market: return '📊';



      case SuggestionType.weather: return '🌦️';



      case SuggestionType.sowing: return '🌱';



      case SuggestionType.harvest: return '🌾';



    }



  }



}







class FarmerSuggestion {



  final String titleEn;



  final String titleTe;



  final String titleHi;



  final String descriptionEn;



  final String descriptionTe;



  final String descriptionHi;



  final SuggestionType type;







  const FarmerSuggestion({



    required this.titleEn,



    required this.titleTe,



    required this.titleHi,



    required this.descriptionEn,



    required this.descriptionTe,



    required this.descriptionHi,



    required this.type,



  });







  String title(String langCode) {



    switch (langCode) {



      case 'te': return titleTe;



      case 'hi': return titleHi;



      default: return titleEn;



    }



  }







  String description(String langCode) {



    switch (langCode) {



      case 'te': return descriptionTe;



      case 'hi': return descriptionHi;



      default: return descriptionEn;



    }



  }



}







// ══════════════════════════════════════════════════════════════════════════════



// MARKET ITEM MODEL



// ══════════════════════════════════════════════════════════════════════════════



enum MarketTrend { rising, falling, stable, highDemand }



enum MarketCategory { crop, vegetable, fruit }







extension MarketTrendExt on MarketTrend {



  String get emoji {



    switch (this) {



      case MarketTrend.rising: return '📈';



      case MarketTrend.falling: return '📉';



      case MarketTrend.stable: return '➡️';



      case MarketTrend.highDemand: return '🔥';



    }



  }



}







class MarketItem {



  final String cropName;



  final String cropEmoji;



  final int pricePerQuintal;



  final int changeAmount;



  final MarketTrend trend;



  final String note;



  final MarketCategory category;







  const MarketItem({



    required this.cropName,



    required this.cropEmoji,



    required this.pricePerQuintal,



    required this.changeAmount,



    required this.trend,



    required this.note,



    this.category = MarketCategory.crop,



  });







  bool get isRising => changeAmount > 0;



}







// ══════════════════════════════════════════════════════════════════════════════



// USER MODEL



// ══════════════════════════════════════════════════════════════════════════════




class CropHistory {
  final String year;
  final String cropName;
  final String? yieldStr;
  final String? season;
  final String? secondaryCrop;

  const CropHistory({
    required this.year,
    required this.cropName,
    this.yieldStr,
    this.season,
    this.secondaryCrop,
  });

  factory CropHistory.fromJson(Map<String, dynamic> json) => CropHistory(
        year: json['year']?.toString() ?? '',
        cropName: json['cropName']?.toString() ?? '',
        yieldStr: json['yieldStr']?.toString(),
        season: json['season']?.toString(),
        secondaryCrop: json['secondaryCrop']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'year': year,
        'cropName': cropName,
        'yieldStr': yieldStr,
        'season': season,
        'secondaryCrop': secondaryCrop,
      };
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? mobile;
  final String? location; // Keep for legacy
  final int? age; // Keep for legacy
  final String? farmSize; // e.g. '2 acres' — legacy
  final List<String> preferredCrops;
  final String? profileImagePath;
  final List<String> pastCrops; // Legacy string list

  // Premium Profile Fields
  final String? gender;
  final String? dob;
  final String? aadhaar;
  final String? state;
  final String? district;
  final String? mandal;
  final String? village;
  final String? soilType;
  final String? irrigationType;
  final String? cropStage;
  final int? experienceYears;
  final List<CropHistory> cropHistoryList;
  final String role; // 'farmer', 'field_assistant', 'admin'
  final String? sessionToken;

  // Registration Wizard Fields
  final String? primaryCrop;
  final String? secondaryCrop;
  final String? farmSizeAcres; // e.g. '3.5'
  final double? latitude;
  final double? longitude;
  final bool termsAccepted;
  final bool privacyPolicyAccepted;
  final bool aiDisclaimerAccepted;
  final String? acceptedAt;
  final String? farmerId; // AGS-DIST-YEAR-HASH
  final String? registrationDate;
  final bool onboardingComplete;
  final String? preferredLanguage;
  final String? qrData;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.mobile,
    this.location,
    this.age,
    this.farmSize,
    this.preferredCrops = const [],
    this.profileImagePath,
    this.pastCrops = const [],
    this.gender,
    this.dob,
    this.aadhaar,
    this.state,
    this.district,
    this.mandal,
    this.village,
    this.soilType,
    this.irrigationType,
    this.cropStage,
    this.experienceYears,
    this.cropHistoryList = const [],
    this.role = 'farmer',
    this.sessionToken,
    this.primaryCrop,
    this.secondaryCrop,
    this.farmSizeAcres,
    this.latitude,
    this.longitude,
    this.termsAccepted = false,
    this.privacyPolicyAccepted = false,
    this.aiDisclaimerAccepted = false,
    this.acceptedAt,
    this.farmerId,
    this.registrationDate,
    this.onboardingComplete = false,
    this.preferredLanguage,
    this.qrData,
  });

  bool get isProfileComplete => mobile != null && mobile!.isNotEmpty && age != null;

  /// True when the full 7-step onboarding wizard has been completed
  bool get isFullyOnboarded => onboardingComplete;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    int? parsedExpYears;
    final expValue = json['experienceYears'];
    if (expValue != null) {
      if (expValue is int) {
        parsedExpYears = expValue;
      } else if (expValue is String) {
        parsedExpYears = int.tryParse(expValue);
      }
    }

    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobile: json['mobile'] as String?,
      location: json['location'] as String?,
      age: json['age'] as int?,
      farmSize: json['farmSize'] as String?,
      preferredCrops: List<String>.from(json['preferredCrops'] as List? ?? []),
      profileImagePath: json['profileImagePath'] as String?,
      pastCrops: List<String>.from(json['pastCrops'] as List? ?? []),
      gender: json['gender'] as String?,
      dob: json['dob'] as String?,
      aadhaar: json['aadhaar'] as String?,
      state: json['state'] as String?,
      district: json['district'] as String?,
      mandal: json['mandal'] as String?,
      village: json['village'] as String?,
      soilType: json['soilType'] as String?,
      irrigationType: json['irrigationType'] as String?,
      cropStage: json['cropStage'] as String?,
      experienceYears: parsedExpYears,
      cropHistoryList: json['cropHistoryList'] != null
          ? (json['cropHistoryList'] as List).map((i) => CropHistory.fromJson(i as Map<String, dynamic>)).toList()
          : [],
      role: json['role'] as String? ?? 'farmer',
      sessionToken: json['sessionToken'] as String?,
      primaryCrop: json['primaryCrop'] as String?,
      secondaryCrop: json['secondaryCrop'] as String?,
      farmSizeAcres: json['farmSizeAcres'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      termsAccepted: json['termsAccepted'] as bool? ?? false,
      privacyPolicyAccepted: json['privacyPolicyAccepted'] as bool? ?? false,
      aiDisclaimerAccepted: json['aiDisclaimerAccepted'] as bool? ?? false,
      acceptedAt: json['acceptedAt'] as String?,
      farmerId: json['farmerId'] as String?,
      registrationDate: json['registrationDate'] as String?,
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      preferredLanguage: json['preferredLanguage'] as String?,
      qrData: json['qrData'] as String?,
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? mobile,
    String? location,
    int? age,
    String? farmSize,
    List<String>? preferredCrops,
    String? profileImagePath,
    List<String>? pastCrops,
    String? gender,
    String? dob,
    String? aadhaar,
    String? state,
    String? district,
    String? mandal,
    String? village,
    String? soilType,
    String? irrigationType,
    String? cropStage,
    int? experienceYears,
    List<CropHistory>? cropHistoryList,
    String? role,
    String? sessionToken,
    String? primaryCrop,
    String? secondaryCrop,
    String? farmSizeAcres,
    double? latitude,
    double? longitude,
    bool? termsAccepted,
    bool? privacyPolicyAccepted,
    bool? aiDisclaimerAccepted,
    String? acceptedAt,
    String? farmerId,
    String? registrationDate,
    bool? onboardingComplete,
    String? preferredLanguage,
    String? qrData,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      location: location ?? this.location,
      age: age ?? this.age,
      farmSize: farmSize ?? this.farmSize,
      preferredCrops: preferredCrops ?? this.preferredCrops,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      pastCrops: pastCrops ?? this.pastCrops,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      aadhaar: aadhaar ?? this.aadhaar,
      state: state ?? this.state,
      district: district ?? this.district,
      mandal: mandal ?? this.mandal,
      village: village ?? this.village,
      soilType: soilType ?? this.soilType,
      irrigationType: irrigationType ?? this.irrigationType,
      cropStage: cropStage ?? this.cropStage,
      experienceYears: experienceYears ?? this.experienceYears,
      cropHistoryList: cropHistoryList ?? this.cropHistoryList,
      role: role ?? this.role,
      sessionToken: sessionToken ?? this.sessionToken,
      primaryCrop: primaryCrop ?? this.primaryCrop,
      secondaryCrop: secondaryCrop ?? this.secondaryCrop,
      farmSizeAcres: farmSizeAcres ?? this.farmSizeAcres,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      privacyPolicyAccepted: privacyPolicyAccepted ?? this.privacyPolicyAccepted,
      aiDisclaimerAccepted: aiDisclaimerAccepted ?? this.aiDisclaimerAccepted,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      farmerId: farmerId ?? this.farmerId,
      registrationDate: registrationDate ?? this.registrationDate,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      qrData: qrData ?? this.qrData,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'onboardingComplete': onboardingComplete,
      'preferredLanguage': preferredLanguage,
      'termsAccepted': termsAccepted,
      'privacyPolicyAccepted': privacyPolicyAccepted,
      'aiDisclaimerAccepted': aiDisclaimerAccepted,
    };
    if (mobile != null) map['mobile'] = mobile;
    if (location != null) map['location'] = location;
    if (age != null) map['age'] = age;
    if (farmSize != null) map['farmSize'] = farmSize;
    if (farmSizeAcres != null) map['farmSizeAcres'] = farmSizeAcres;
    if (profileImagePath != null) map['profileImagePath'] = profileImagePath;
    if (gender != null) map['gender'] = gender;
    if (dob != null) map['dob'] = dob;
    if (aadhaar != null) map['aadhaar'] = aadhaar;
    if (state != null) map['state'] = state;
    if (district != null) map['district'] = district;
    if (mandal != null) map['mandal'] = mandal;
    if (village != null) map['village'] = village;
    if (soilType != null) map['soilType'] = soilType;
    if (irrigationType != null) map['irrigationType'] = irrigationType;
    if (cropStage != null) map['cropStage'] = cropStage;
    if (experienceYears != null) map['experienceYears'] = experienceYears;
    if (primaryCrop != null) map['primaryCrop'] = primaryCrop;
    if (secondaryCrop != null) map['secondaryCrop'] = secondaryCrop;
    if (latitude != null) map['latitude'] = latitude;
    if (longitude != null) map['longitude'] = longitude;
    if (farmerId != null) map['farmerId'] = farmerId;
    if (registrationDate != null) map['registrationDate'] = registrationDate;
    if (qrData != null) map['qrData'] = qrData;
    if (preferredCrops.isNotEmpty) map['preferredCrops'] = preferredCrops;
    if (pastCrops.isNotEmpty) map['pastCrops'] = pastCrops;
    if (cropHistoryList.isNotEmpty) {
      map['cropHistoryList'] = cropHistoryList.map((e) => e.toJson()).toList();
    }
    return map;
  }
}

class CropTrackerEntry {
  final String id;
  final String cropName;
  final String cropEmoji;
  final DateTime sowingDate;
  final String? fieldNote;

  const CropTrackerEntry({
    required this.id,
    required this.cropName,
    required this.cropEmoji,
    required this.sowingDate,
    this.fieldNote,
  });

  int get ageInDays => DateTime.now().difference(sowingDate).inDays;

  Map<String, dynamic> toJson() => {
        'id': id,
        'cropName': cropName,
        'cropEmoji': cropEmoji,
        'sowingDate': sowingDate.toIso8601String(),
        'fieldNote': fieldNote,
      };

  factory CropTrackerEntry.fromJson(Map<String, dynamic> json) => CropTrackerEntry(
        id: json['id'] as String,
        cropName: json['cropName'] as String,
        cropEmoji: json['cropEmoji'] as String,
        sowingDate: DateTime.parse(json['sowingDate'] as String),
        fieldNote: json['fieldNote'] as String?,
      );
}

class DailyCareTip {
  final String emoji;
  final String title;
  final String message;
  final String category;

  const DailyCareTip({
    required this.emoji,
    required this.title,
    required this.message,
    required this.category,
  });
}





