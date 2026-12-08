import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

class RegistrationService {
  static Future<Map<String, dynamic>> register({
    required String email, required String password, required String fullName,
    required int age, required String lokal, required String accountType,
    String? district, String? purokGroup, String? kapisanan, String? destinado,
    String? nagakay, required String language,
  }) async {
    if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
      // Allows the UI to be explored before backend credentials are configured.
      return {
        'approval_status': accountType == 'Member' ? 'pending' : 'not_applicable',
        'reference_code': null,
      };
    }
    final client = Supabase.instance.client;
    final auth = await client.auth.signUp(email: email, password: password);
    final uid = auth.user?.id;
    if (uid == null) throw Exception('Account creation did not return a user ID.');
    await client.from('profiles').insert({
      'id': uid, 'full_name': fullName, 'age': age, 'lokal': lokal,
      'account_type': accountType.toLowerCase(),
      'district': district, 'purok_group': purokGroup,
      'kapisanan': kapisanan, 'destinado_name': destinado,
      'nagakay': nagakay, 'language': language.toLowerCase(),
      'approval_status': accountType == 'Member' ? 'pending' : 'not_applicable',
    });
    return {'approval_status': accountType == 'Member' ? 'pending' : 'not_applicable', 'reference_code': null};
  }
}
