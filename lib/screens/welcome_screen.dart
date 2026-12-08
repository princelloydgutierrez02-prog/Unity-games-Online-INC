import 'package:flutter/material.dart';
import 'registration_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF064B37), Color(0xFF08734E), Color(0xFFB28A35)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Icon(Icons.emoji_events, color: Color(0xFFE7C879), size: 76),
                const SizedBox(height: 20),
                const Text('UNITY GAMES\nONLINE',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900, height: 1.1)),
                const SizedBox(height: 10),
                const Text('For Iglesia Ni Cristo', textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFF5E6BD), fontSize: 16)),
                const SizedBox(height: 8),
                const Text('Play together. Grow together.', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70)),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE7C879), foregroundColor: const Color(0xFF26321F)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrationScreen())),
                  child: const Text('REGISTER / MAG-REGISTER'),
                ),
                const SizedBox(height: 14),
                const Text('Independent community project • Not an official INC application',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 10)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
