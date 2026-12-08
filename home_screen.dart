import 'package:flutter/material.dart';
import 'game_center_screen.dart';
import 'online_lobby_screen.dart';

class HomeScreen extends StatelessWidget {
  final String fullName, accountType, approvalStatus;
  final String? referenceCode;
  const HomeScreen({super.key, required this.fullName, required this.accountType,
    required this.approvalStatus, this.referenceCode});

  @override
  Widget build(BuildContext context) {
    final isMember = accountType == 'Member';
    final approved = approvalStatus == 'approved';
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: const Text('Unity Games Online'), bottom: const TabBar(tabs: [
          Tab(icon: Icon(Icons.sports_esports), text: 'Games'),
          Tab(icon: Icon(Icons.people), text: 'Community'),
          Tab(icon: Icon(Icons.person), text: 'Profile'),
        ])),
        body: TabBarView(children: [
          ListView(padding: const EdgeInsets.all(16), children: [
            Text('Welcome, $fullName!', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            if (isMember && !approved) Card(color: Colors.amber.shade100, child: const Padding(
              padding: EdgeInsets.all(14),
              child: Text('Member verification pending. Your member-only games and INC reference code will be available after Lokal administrator approval.'),
            )),
            if (isMember && approved && referenceCode != null) Card(child: ListTile(title: const Text('INC Reference Code'), subtitle: Text(referenceCode!))),
            if (isMember && approved) const ListTile(leading: Icon(Icons.quiz), title: Text('Tagisan ng Talino – PNK Edition'), subtitle: Text('Member exclusive')),
            Card(
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFFE5F0E9), child: Icon(Icons.sports_esports, color: Color(0xFF08734E))),
                title: const Text('Open Game Center', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Play Tic-Tac-Toe, Basketball Shooting and Ludo dice practice'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GameCenterScreen())),
              ),
            ),
            Card(
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFFFFF1D1), child: Icon(Icons.public, color: Color(0xFF9A711F))),
                title: const Text('Online Multiplayer Lobby', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Create a room or join using a friend’s code'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnlineLobbyScreen())),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Online Unity Games', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Online matchmaking, friend invites and live 2v2 rooms will be connected in a later backend phase.'),
          ]),
          ListView(padding: const EdgeInsets.all(16), children: [
            const Text('Community / Komunidad', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            const ListTile(leading: Icon(Icons.chat), title: Text('Friends and messages'), subtitle: Text('Requires account and community backend')),
            if (isMember) ...const [
              ListTile(leading: Icon(Icons.account_balance), title: Text('Lokal and Distrito'), subtitle: Text('Available after member approval')),
              ListTile(leading: Icon(Icons.groups), title: Text('Purok-Grupo'), subtitle: Text('Group directory and group chat')),
              ListTile(leading: Icon(Icons.campaign), title: Text('Bulletin / Tagubilin'), subtitle: Text('Authorized announcements')),
            ],
          ]),
          ListView(padding: const EdgeInsets.all(16), children: [
            const CircleAvatar(radius: 38, child: Icon(Icons.person, size: 42)),
            const SizedBox(height: 12),
            Text(fullName, style: Theme.of(context).textTheme.titleLarge),
            Text('$accountType • ${isMember ? approvalStatus : 'registered'}'),
            const SizedBox(height: 16),
            const Text('Profile photo and background image upload will be connected to secure file storage in a later phase.'),
          ]),
        ]),
      ),
    );
  }
}
