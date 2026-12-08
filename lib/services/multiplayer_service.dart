
import 'package:supabase_flutter/supabase_flutter.dart';

class MultiplayerService {
  static SupabaseClient get _client => Supabase.instance.client;

  static bool get isConfigured {
    try {
      _client.auth.currentUser;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> createRoom({
    required String gameType,
    required String roomName,
    required int maxPlayers,
    required bool isPrivate,
  }) async {
    final result = await _client.rpc('create_game_room', params: {
      'p_game_type': gameType,
      'p_room_name': roomName,
      'p_max_players': maxPlayers,
      'p_is_private': isPrivate,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  static Future<Map<String, dynamic>> joinRoom(String inviteCode) async {
    final result = await _client.rpc('join_game_room', params: {
      'p_invite_code': inviteCode.trim().toUpperCase(),
    });
    return Map<String, dynamic>.from(result as Map);
  }

  static Future<Map<String, dynamic>> joinPublicRoom(String roomId) async {
    final result = await _client.rpc('join_public_game_room', params: {
      'p_room_id': roomId,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  static Future<void> leaveRoom(String roomId) async {
    await _client.rpc('leave_game_room', params: {'p_room_id': roomId});
  }

  static Future<List<Map<String, dynamic>>> publicRooms() async {
    final rows = await _client
        .from('game_rooms')
        .select('id, room_name, game_type, max_players, status, created_at')
        .eq('is_private', false)
        .eq('status', 'waiting')
        .order('created_at', ascending: false)
        .limit(30);
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  static Stream<List<Map<String, dynamic>>> watchRoomPlayers(String roomId) {
    return _client
        .from('game_room_players')
        .stream(primaryKey: ['id'])
        .eq('room_id', roomId)
        .order('joined_at')
        .map((rows) => rows.map((row) => Map<String, dynamic>.from(row)).toList());
  }
}
