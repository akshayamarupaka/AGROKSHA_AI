import 'env.dart';

class EnvConfig {
  static Future<void> init() async {}

  static String get groqApiKey {
    return Env.groqApiKey;
  }

  static String get geminiApiKey {
    return Env.geminiApiKey;
  }

  static String get dataGovInApiKey {
    return Env.dataGovInApiKey;
  }

  static String get googleWebClientId {
    return Env.googleWebClientId;
  }
}
