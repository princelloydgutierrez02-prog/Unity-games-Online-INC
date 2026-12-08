import 'dart:math';
import 'package:flutter/material.dart';

class GameCenterScreen extends StatelessWidget {
  const GameCenterScreen({super.key});

  static const games = <_GameInfo>[
    _GameInfo('⭕', 'Tic-Tac-Toe', 'Two players • Local turn-based', 'tic'),
    _GameInfo('🏀', 'Basketball Shooting', 'Swipe to shoot • Practice mode', 'basketball'),
    _GameInfo('🎲', 'Ludo Dice Demo', 'Roll the dice • Turn demo', 'ludo'),
    _GameInfo('♟️', 'Chess', 'Board module planned', 'planned'),
    _GameInfo('🔴', 'Checkers', 'Board module planned', 'planned'),
    _GameInfo('🀄', 'Dominoes', 'Table module planned', 'planned'),
    _GameInfo('🏸', 'Badminton 2v2', 'Online court module planned', 'planned'),
    _GameInfo('🎾', 'Tennis 2v2', 'Online court module planned', 'planned'),
    _GameInfo('🏹', 'Archery', 'Target module planned', 'planned'),
    _GameInfo('🎳', 'Bowling', 'Lane module planned', 'planned'),
    _GameInfo('⛳', 'Golf', 'Course module planned', 'planned'),
    _GameInfo('➗', 'Math Games', 'Quiz module planned', 'planned'),
    _GameInfo('🔬', 'Science Games', 'Quiz module planned', 'planned'),
    _GameInfo('📚', 'English Games', 'Quiz module planned', 'planned'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF08734E), Color(0xFF064B37)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('UNITY GAMES', style: TextStyle(color: Color(0xFFFFD978), fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                SizedBox(height: 6),
                Text('Choose a game and enjoy friendly competition!', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('Local practice games are playable. Online rooms will be enabled after multiplayer setup.', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Available games', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: games.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 1.25, crossAxisSpacing: 10, mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final game = games[index];
              final playable = game.kind != 'planned';
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    if (!playable) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${game.name} is listed for a future game module.')),
                      );
                      return;
                    }
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => _GameRoomScreen(game: game),
                    ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(game.emoji, style: const TextStyle(fontSize: 32)),
                        const SizedBox(height: 7),
                        Text(game.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(game.description, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                        if (playable) const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Text('PLAY', style: TextStyle(color: Color(0xFF08734E), fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GameInfo {
  final String emoji, name, description, kind;
  const _GameInfo(this.emoji, this.name, this.description, this.kind);
}

class _GameRoomScreen extends StatefulWidget {
  final _GameInfo game;
  const _GameRoomScreen({required this.game});

  @override
  State<_GameRoomScreen> createState() => _GameRoomScreenState();
}

class _GameRoomScreenState extends State<_GameRoomScreen> {
  int minutes = 5;
  String monitor = 'No commentator';
  bool bigScreen = false;

  @override
  Widget build(BuildContext context) {
    Widget game;
    switch (widget.game.kind) {
      case 'tic':
        game = const _TicTacToeGame();
        break;
      case 'basketball':
        game = const _BasketballGame();
        break;
      default:
        game = const _LudoDemo();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.game.name),
        actions: [
          IconButton(
            tooltip: bigScreen ? 'Exit presentation mode' : 'Presentation mode',
            onPressed: () => setState(() => bigScreen = !bigScreen),
            icon: Icon(bigScreen ? Icons.fullscreen_exit : Icons.fullscreen),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(bigScreen ? 8 : 16),
          children: [
            if (!bigScreen) Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Game settings', style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        const Text('Timer'),
                        const SizedBox(width: 12),
                        DropdownButton<int>(
                          value: minutes,
                          items: [1, 3, 5, 10, 15, 20].map((m) => DropdownMenuItem(value: m, child: Text('$m minutes'))).toList(),
                          onChanged: (v) => setState(() => minutes = v ?? 5),
                        ),
                        const Spacer(),
                        const Text('Demo setting', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    DropdownButtonFormField<String>(
                      value: monitor,
                      decoration: const InputDecoration(labelText: 'Commentator / monitor'),
                      items: const [
                        DropdownMenuItem(value: 'No commentator', child: Text('No commentator')),
                        DropdownMenuItem(value: 'Moderator 1', child: Text('Moderator 1')),
                        DropdownMenuItem(value: 'Moderator 2', child: Text('Moderator 2')),
                      ],
                      onChanged: (v) => setState(() => monitor = v ?? 'No commentator'),
                    ),
                  ],
                ),
              ),
            ),
            if (!bigScreen)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Practice room • Timer setting: $minutes min • $monitor', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ),
            game,
            if (!bigScreen)
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Text('Presentation mode enlarges the game area for a shared screen. These controls are local demo settings, not a live tournament system.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey)),
              ),
          ],
        ),
      ),
    );
  }
}

class _TicTacToeGame extends StatefulWidget {
  const _TicTacToeGame();
  @override
  State<_TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<_TicTacToeGame> {
  List<String> cells = List.filled(9, '');
  String turn = 'X';
  String? winner;
  bool draw = false;

  void play(int i) {
    if (cells[i].isNotEmpty || winner != null || draw) return;
    setState(() {
      cells[i] = turn;
      const lines = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]];
      for (final line in lines) {
        if (cells[line[0]].isNotEmpty && cells[line[0]] == cells[line[1]] && cells[line[1]] == cells[line[2]]) {
          winner = turn;
        }
      }
      if (winner == null && cells.every((c) => c.isNotEmpty)) draw = true;
      if (winner == null && !draw) turn = turn == 'X' ? 'O' : 'X';
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = winner != null ? 'Player $winner wins!' : draw ? 'It is a draw!' : 'Player $turn turn';
    return Column(
      children: [
        const SizedBox(height: 18),
        Text(status, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 9,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 7, mainAxisSpacing: 7),
            itemBuilder: (_, i) => InkWell(
              onTap: () => play(i),
              child: Container(
                decoration: BoxDecoration(color: const Color(0xFFE5F0E9), borderRadius: BorderRadius.circular(14)),
                child: Center(child: Text(cells[i], style: TextStyle(fontSize: 54, fontWeight: FontWeight.bold, color: cells[i] == 'X' ? const Color(0xFF08734E) : const Color(0xFFB58A2A)))),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(onPressed: () => setState(() { cells = List.filled(9, ''); turn = 'X'; winner = null; draw = false; }), icon: const Icon(Icons.refresh), label: const Text('Restart game')),
      ],
    );
  }
}

class _BasketballGame extends StatefulWidget {
  const _BasketballGame();
  @override
  State<_BasketballGame> createState() => _BasketballGameState();
}

class _BasketballGameState extends State<_BasketballGame> {
  int score = 0, attempts = 0;
  double drag = 0;
  void shoot() {
    setState(() {
      attempts++;
      if (drag > 65 && drag < 260) score += 2;
      drag = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Text('Score: $score  •  Shots: $attempts', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        GestureDetector(
          onVerticalDragUpdate: (d) => setState(() => drag += d.delta.dy.abs()),
          onVerticalDragEnd: (_) => shoot(),
          child: Container(
            height: 330,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFDDECF5), Color(0xFFE8D6B4)]),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(top: 22, child: Container(width: 130, height: 90, decoration: BoxDecoration(color: Colors.white70, border: Border.all(color: Colors.brown, width: 4), borderRadius: BorderRadius.circular(8)))),
                const Positioned(top: 116, child: Icon(Icons.sports_basketball, size: 52, color: Colors.deepOrange)),
                const Positioned(bottom: 24, child: Text('SWIPE UP TO SHOOT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2))),
                if (drag > 0) Positioned(bottom: 58, child: Text('Swipe power: ${drag.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Practice control: swipe upward across the court. A shot in the target swipe range scores 2 points.', textAlign: TextAlign.center),
        TextButton(onPressed: () => setState(() { score = 0; attempts = 0; drag = 0; }), child: const Text('Reset score')),
      ],
    );
  }
}

class _LudoDemo extends StatefulWidget {
  const _LudoDemo();
  @override
  State<_LudoDemo> createState() => _LudoDemoState();
}

class _LudoDemoState extends State<_LudoDemo> {
  final random = Random();
  int dice = 1, turns = 0;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24),
        const Text('Ludo Dice Practice', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 22),
        Container(
          width: 150, height: 150,
          decoration: BoxDecoration(color: const Color(0xFFE5F0E9), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF08734E), width: 3)),
          child: Center(child: Text('$dice', style: const TextStyle(fontSize: 90, fontWeight: FontWeight.bold, color: Color(0xFF08734E)))),
        ),
        const SizedBox(height: 14),
        Text('Rolls: $turns'),
        const SizedBox(height: 12),
        ElevatedButton.icon(onPressed: () => setState(() { dice = random.nextInt(6) + 1; turns++; }), icon: const Icon(Icons.casino), label: const Text('Roll dice')),
        const SizedBox(height: 8),
        const Text('This is a dice-only demo. Full Ludo board movement and online play are future modules.', textAlign: TextAlign.center),
      ],
    );
  }
}
