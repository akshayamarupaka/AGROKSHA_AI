import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env', obfuscate: true)
abstract class Env {
  @EnviedField(varName: 'GROQ_API_KEY')
  static final String groqApiKey = _Env.groqApiKey;

  @EnviedField(varName: 'DATA_GOV_IN_API_KEY')
  static final String dataGovInApiKey = _Env.dataGovInApiKey;

  @EnviedField(varName: 'SUPABASE_URL', defaultValue: '')
  static final String supabaseUrl = _Env.supabaseUrl;

  @EnviedField(varName: 'SUPABASE_ANON_KEY', defaultValue: '')
  static final String supabaseAnonKey = _Env.supabaseAnonKey;

  @EnviedField(varName: 'GOOGLE_WEB_CLIENT_ID', defaultValue: '')
  static final String googleWebClientId = _Env.googleWebClientId;

  @EnviedField(varName: 'FAST2SMS_API_KEY', defaultValue: '')
  static final String fast2smsApiKey = _Env.fast2smsApiKey;

  @EnviedField(varName: 'GEMINI_API_KEY', defaultValue: '')
  static final String geminiApiKey = _Env.geminiApiKey;
}



// triggered rebuild
