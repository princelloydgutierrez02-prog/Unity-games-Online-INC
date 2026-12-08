import 'package:supabase_flutter/supabase_flutter.dart';

class AdminService {
  static SupabaseClient get _db => Supabase.instance.client;

  /// Returns true only when the signed-in account has a server-issued admin role.
  static Future<bool> isAuthorizedAdmin() async {
    final rows = await _db
        .from('admin_roles')
        .select('id')
        .eq('user_id', _db.auth.currentUser!.id)
        .eq('active', true)
        .limit(1);
    return rows.isNotEmpty;
  }

  /// Lists pending member applications visible to the current authorized admin.
  static Future<List<Map<String, dynamic>>> pendingApplications() async {
    final rows = await _db
        .from('profiles')
        .select('id, full_name, age, lokal, district, purok_group, kapisanan, destinado_name, created_at')
        .eq('account_type', 'member')
        .eq('approval_status', 'pending')
        .order('created_at');
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Calls a protected server-side function. The server verifies admin role
  /// and Lokal scope before changing membership status or issuing a code.
  static Future<String> approveMember(String profileId) async {
    final result = await _db.rpc('approve_member_application', params: {
      'p_profile_id': profileId,
    });
    return result as String;
  }

  static Future<void> rejectMember(String profileId, {String? reason}) async {
    await _db.rpc('reject_member_application', params: {
      'p_profile_id': profileId,
      'p_reason': reason,
    });
  }
}
