// lib/pages/delulu_insights_dashboard.dart
// FINAL: Gen-Z Relationship Intelligence Dashboard (Phase 1–4 Integrated)

import 'dart:math';
import 'package:flutter/material.dart';
import '../core/models/chat_message.dart';
import '../core/services/chat_analyzer.dart';
import 'graphs/insights_graphs.dart';
import 'graphs/phase3_visuals.dart';
import 'share_and_privacy.dart';

class DeluluInsightsDashboard extends StatefulWidget {
  final List<ChatMessage> messages;
  const DeluluInsightsDashboard({super.key, required this.messages});

  @override
  State<DeluluInsightsDashboard> createState() => _DeluluInsightsDashboardState();
}

class _DeluluInsightsDashboardState extends State<DeluluInsightsDashboard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final data = ChatAnalyzer.analyze(widget.messages);
    final delulu = (data['deluluIndex'] as int).clamp(0, 100);
    final reciprocity = (data['reciprocity'] as int).clamp(0, 100);
    final signal = (data['signalStrength'] as int).clamp(0, 100);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Delulu Insights ✨'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen())),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _glass(child: _bitmojiRow(delulu, reciprocity)),
        const SizedBox(height: 16),
        _glass(child: _kpis(delulu, reciprocity, signal)),
        const SizedBox(height: 16),
        InsightsGraphs(
          perDay: data['perDay'],
          hourly: data['hourly'],
          deluluIndex: delulu,
          youAvgReplyMin: data['youAvgReplyMin'],
          themAvgReplyMin: data['themAvgReplyMin'],
        ),
        const SizedBox(height: 16),
        Phase3Visuals(
          hourly: data['hourly'],
          weekly: data['weekly'],
          perDay: data['perDay'],
          reciprocity: reciprocity,
          signalStrength: signal,
          replySymmetry: data['replySymmetry'],
          deluluIndex: delulu,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShareCard(data: data))),
            icon: const Icon(Icons.share),
            label: const Text('Share My Insights'),
          ),
        ),
        const SizedBox(height: 16),
        const Text('🔒 We analyze locally. Your data is never stored.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
      ]),
    );
  }

  // ---------- Animated Bitmoji Avatars ----------
  Widget _bitmojiRow(int delulu, int reciprocity) => Row(children: [
        Expanded(child: _bitmoji('You', '😎', Colors.pink, delulu)),
        const SizedBox(width: 12),
        Expanded(child: _bitmoji('Them', '💜', Colors.purple, reciprocity)),
      ]);

  Widget _bitmoji(String label, String emoji, Color c, int value) => Column(children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) => Transform.scale(
            scale: 1 + (_pulse.value * .06),
            child: Container(
              height: 120, width: 120,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [c.withOpacity(.9), c.withOpacity(.5)])),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 56))),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white70)),
        Text('$value%', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
      ]);

  // ---------- Emoji KPI Strip ----------
  Widget _kpis(int d, int r, int s) => Row(children: [
        _kpi('🤯 Delulu', '$d%'), _kpi('🔁 Reciprocity', '$r%'), _kpi('📡 Signal', '$s%'), _kpi('💬 Total', '${widget.messages.length}'),
      ]);

  Widget _kpi(String t, String v) => Expanded(child: Column(children: [
        Text(v, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4), Text(t, style: const TextStyle(color: Colors.white70)),
      ]));

  // ---------- Helpers ----------
  Widget _glass({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: Colors.white.withOpacity(.06), border: Border.all(color: Colors.white.withOpacity(.15))),
        child: child,
      );
}
