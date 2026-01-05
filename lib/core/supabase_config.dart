import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const supabaseUrl = 'https://kwxpjjofcpatjwgiiiis.supabase.co';
  static const anonKey = 'sb_publishable_dWB5RJtv_IY79zzTrZDi9Q_Nn3bXIqW';

  static Future init() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: anonKey,
    );
  }
  static SupabaseClient get client => Supabase.instance.client;
}
