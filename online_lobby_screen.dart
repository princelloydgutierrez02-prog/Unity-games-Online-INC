import 'package:flutter/material.dart';
import '../services/multiplayer_service.dart';

class OnlineLobbyScreen extends StatefulWidget {
  const OnlineLobbyScreen({super.key});
  @override
  State<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends State<OnlineLobbyScreen> {
  final _roomName = TextEditingController(text: 'Unity Friends Room');
  final _inviteCode = TextEditingController();
  String _gameType = 'tic_tac_toe';
  int _maxPlayers = 2;
  bool _private = false;
  bool _loading = false;
  List<Map<String, dynamic>> _rooms = [];
  String? _notice;

  @override
  void dispose() {
    _roomName.dispose();
    _inviteCode.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() { _loading = true; _notice = null; });
    try {
      final rooms = await MultiplayerService.publicRooms();
      if (mounted) setState(() => _rooms = rooms);
    } catch (e) {
      if (mounted) setState(() => _notice = 'Could not load rooms. Check your Supabase setup and sign-in.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _create() async {
    setState(() { _loading = true; _notice = null; });
    try {
      final room = await MultiplayerService.createRoom(
        gameType: _gameType, roomName: _roomName.text.trim(),
        maxPlayers: _maxPlayers, isPrivate: _private,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Room created'),
          content: SelectableText('Share this invite code with your friends:\n\n${room['invite_code']}'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))],
        ),
      );
      await _refresh();
    } catch (e) {
      if (mounted) setState(() => _notice = 'Room creation failed. Sign in and apply the Phase 3 SQL setup first.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _joinPublic(String roomId) async {
    setState(() { _loading = true; _notice = null; });
    try {
      final room = await MultiplayerService.joinPublicRoom(roomId);
      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(builder: (_) => OnlineRoomScreen(room: room)));
      await _refresh();
    } catch (e) {
      if (mounted) setState(() => _notice = 'Unable to join this public room. It may be full or already started.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _join(String code) async {
    if (code.trim().isEmpty) return;
    setState(() { _loading = true; _notice = null; });
    try {
      final room = await MultiplayerService.joinRoom(code);
      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => OnlineRoomScreen(room: room),
      ));
      await _refresh();
    } catch (e) {
      if (mounted) setState(() => _notice = 'Unable to join. The code may be invalid, the room may be full, or the room may have started.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Online Game Lobby'), actions: [
        IconButton(onPressed: _loading ? null : _refresh, icon: const Icon(Icons.refresh)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(colors: [Color(0xFF08734E), Color(0xFF064B37)]),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('PLAY TOGETHER', style: TextStyle(color: Color(0xFFFFD978), fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('Create a room or enter a friend’s invite code.', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('Online rooms require a configured Supabase project and signed-in account.', style: TextStyle(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 18),
        const Text('Create a room', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(controller: _roomName, decoration: const InputDecoration(labelText: 'Room name')),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _gameType,
          decoration: const InputDecoration(labelText: 'Game'),
          items: const [
            DropdownMenuItem(value: 'tic_tac_toe', child: Text('Tic-Tac-Toe')),
            DropdownMenuItem(value: 'chess', child: Text('Chess')),
            DropdownMenuItem(value: 'ludo', child: Text('Ludo')),
            DropdownMenuItem(value: 'checkers', child: Text('Checkers')),
            DropdownMenuItem(value: 'basketball_2v2', child: Text('Basketball 2v2')),
            DropdownMenuItem(value: 'badminton_2v2', child: Text('Badminton 2v2')),
            DropdownMenuItem(value: 'tennis_2v2', child: Text('Tennis 2v2')),
          ],
          onChanged: (v) => setState(() => _gameType = v ?? 'tic_tac_toe'),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<int>(
          value: _maxPlayers,
          decoration: const InputDecoration(labelText: 'Maximum players'),
          items: [2, 4].map((n) => DropdownMenuItem(value: n, child: Text('$n players'))).toList(),
          onChanged: (v) => setState(() => _maxPlayers = v ?? 2),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Private room'),
          subtitle: const Text('Only people with the invite code can join'),
          value: _private,
          onChanged: (v) => setState(() => _private = v),
        ),
        ElevatedButton(onPressed: _loading ? null : _create, child: const Text('Create online room')),
        const Divider(height: 30),
        const Text('Join with invite code', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: TextField(controller: _inviteCode, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: '6-character code'))),
          const SizedBox(width: 8),
          ElevatedButton(onPressed: _loading ? null : () => _join(_inviteCode.text), child: const Text('Join')),
        ]),
        const Divider(height: 30),
        Row(children: [
          const Expanded(child: Text('Public rooms', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold))),
          TextButton(onPressed: _loading ? null : _refresh, child: const Text('Refresh')),
        ]),
        if (_loading) const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
        if (_notice != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(_notice!, style: const TextStyle(color: Colors.red))),
        if (!_loading && _rooms.isEmpty) const Text('No public waiting rooms found yet. Create one and invite a friend.'),
        ..._rooms.map((r) => Card(child: ListTile(
          title: Text(r['room_name']?.toString() ?? 'Game room'),
          subtitle: Text('${r['game_type']} • max ${r['max_players']} players'),
          trailing: TextButton(onPressed: _loading ? null : () => _joinPublic(r['id'].toString()), child: const Text('Join')),
        ))),
      ]),
    );
  }
}

class OnlineRoomScreen extends StatelessWidget {
  final Map<String, dynamic> room;
  const OnlineRoomScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final roomId = room['room_id']?.toString() ?? room['id']?.toString() ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(room['room_name']?.toString() ?? 'Online Room')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Game: ${room['game_type'] ?? 'Unknown'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Invite code: ${room['invite_code'] ?? '—'}'),
          const SizedBox(height: 18),
          const Text('Players in room', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(
            child: roomId.isEmpty
                ? const Center(child: Text('Room created/joined. Player list will appear when realtime is enabled.'))
                : StreamBuilder<List<Map<String, dynamic>>>(
                    stream: MultiplayerService.watchRoomPlayers(roomId),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return const Center(child: Text('Could not load player list.'));
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                      return ListView(children: snapshot.data!.map((p) => ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(p['display_name']?.toString() ?? 'Player'),
                        subtitle: Text(p['role']?.toString() ?? 'player'),
                      )).toList());
                    },
                  ),
          ),
          const Text('This room supports joining and presence. Live game moves and synchronized match rules are the next implementation step.', style: TextStyle(color: Colors.grey)),
        ]),
      ),
    );
  }
}
