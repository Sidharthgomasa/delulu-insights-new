// lib/pages/share_and_privacy.dart
// Phase 4: Instagram Share Card + Privacy Screen (No plugins, production-ready)

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../core/models/chat_message.dart';

// -------------------- Privacy Screen --------------------
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(title: const Text('Your Privacy 🔒'), backgroundColor: Colors.transparent, elevation: 0),
      body: ListView(padding: const EdgeInsets.all(20), children: const [
        _Card(title: 'Local Analysis Only', body: 'Your chats are analyzed only on your device. Nothing is uploaded or stored on any server.'),
        _Card(title: 'No Account Required', body: 'We don’t ask for login. We don’t track you. We don’t store your data.'),
        _Card(title: 'One-Tap Delete', body: 'Close the app and your chat file is gone. No history is kept.'),
        _Card(title: 'Open Algorithms', body: 'Your insights are generated from transparent formulas. No hidden AI judgments.'),
        SizedBox(height: 16),
        Text('Delulu Insights = Privacy First, Always.', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

class _Card extends StatelessWidget {
  final String title, body;
  const _Card({required this.title, required this.body});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: Colors.white.withOpacity(.06), border: Border.all(color: Colors.white.withOpacity(.15))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: Colors.white70)),
        ]),
      );
}

// -------------------- Share Card --------------------
class ShareCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const ShareCard({super.key, required this.data});

  @override
  State<ShareCard> createState() => _ShareCardState();
}

class _ShareCardState extends State<ShareCard> {
  final _key = GlobalKey();

  Future<ui.Image> _capture() async {
    final boundary = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    return await boundary.toImage(pixelRatio: 3);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(title: const Text('Share Your Insights 📸'), backgroundColor: Colors.transparent, elevation: 0),
      body: Column(children: [
        Expanded(
          child: Center(
            child: RepaintBoundary(
              key: _key,
              child: Container(
                width: 320,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(colors: [Color(0xFF6A11CB), Color(0xFF2575FC)])),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Delulu Insights ✨', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('My Relationship Stats', style: TextStyle(color: Colors.white.withOpacity(.9))),
                  const SizedBox(height: 16),
                  _row('🤯 Delulu Index', '${d['deluluIndex']}%'),
                  _row('🔁 Reciprocity', '${d['reciprocity']}%'),
                  _row('📡 Signal Strength', '${d['signalStrength']}%'),
                  _row('💬 Messages', '${d['totalMessages']}'),
                  const SizedBox(height: 12),
                  Container(height: 1, color: Colors.white24),
                  const SizedBox(height: 10),
                  const Text('@deluluinsights', style: TextStyle(color: Colors.white70)),
                ]),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: ElevatedButton(onPressed: () async { await _capture(); /* hook to share intent later */ }, child: const Text('Export Image'))),
            const SizedBox(width: 12),
            Expanded(child: OutlinedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen())), child: const Text('Privacy'))),
          ]),
        ),
      ]),
    );
  }

  Widget _row(String t, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(t, style: const TextStyle(color: Colors.white70)),
          Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ]),
      );
}
