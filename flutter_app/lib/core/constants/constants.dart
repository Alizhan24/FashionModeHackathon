import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  static final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  static final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static final String fastApiBaseUrl = dotenv.env['FASTAPI_BASE_URL'] ?? 'http://127.0.0.1:8000/api/v1';

  static const String supabaseRealtimeChannel = 'custom-all-channel';
}
