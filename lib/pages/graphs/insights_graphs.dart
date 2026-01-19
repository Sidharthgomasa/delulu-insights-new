// lib/pages/graphs/insights_graphs.dart
// FIX: Accept Map<DateTime, int> instead of Map<String, int>

import 'dart:math';
import 'package:flutter/material.dart';

class InsightsGraphs extends StatelessWidget {
  final Map<DateTime, int> perDay;   // <-- FIXED TYPE
  final List<int> hourly;            // 0..23
  final int deluluIndex;
  final int youAvgReplyMin;
  final int themAvgReplyMin;

  const InsightsGraphs({
    super.key,
    required this.perDay,
    required this.hourly,
    required this.deluluIndex,
    required this.youAvgReplyMin,
    required this.themAvgReplyMin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _card(title: '📊 Messages per Day', child: MessagesPerDay(perDay: perDay)),
      const SizedBox(height: 16),
      _card(title: '📈 Delulu Timeline', child: DeluluTimeline(perDay: perDay, delulu: deluluIndex)),
      const SizedBox(height: 16),
      _card(title: '⏱️ Reply Speed Trend', child: ReplySpeedTrend(you: youAvgReplyMin, them: themAvgReplyMin)),
      const SizedBox(height: 16),
      _card(title: '🔥 Hourly Activity', child: HourlyBars(hourly: hourly)),
    ]);
  }

  Widget _card({required String title, required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withOpacity(.06),
          border: Border.all(color: Colors.white.withOpacity(.15)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class MessagesPerDay extends StatelessWidget {
  final Map<DateTime, int> perDay;   // <-- FIXED TYPE
  const MessagesPerDay({super.key, required this.perDay});

  @override
  Widget build(BuildContext context) {
    if (perDay.isEmpty) return const Text('No data', style: TextStyle(color: Colors.white70));
    final entries = perDay.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    final values = entries.map((e) => e.value).toList();
    final maxV = max(1, values.reduce(max));

    return SizedBox(height: 180, child: CustomPaint(painter: LineBarsPainter(values: values, maxV: maxV)));
  }
}

class DeluluTimeline extends StatelessWidget {
  final Map<DateTime, int> perDay;   // <-- FIXED TYPE
  final int delulu;
  const DeluluTimeline({super.key, required this.perDay, required this.delulu});

  @override
  Widget build(BuildContext context) {
    final days = perDay.length;
    final points = List<int>.generate(max(5, days), (i) => (delulu * (i + 1) / max(5, days)).round());
    return SizedBox(height: 160, child: CustomPaint(painter: SparklinePainter(points: points)));
  }
}

class ReplySpeedTrend extends StatelessWidget {
  final int you, them;
  const ReplySpeedTrend({super.key, required this.you, required this.them});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _pill('😎 You', you, Colors.pink), const SizedBox(width: 12), _pill('💜 Them', them, Colors.purple),
    ]);
  }

  Widget _pill(String t, int v, Color c) => Expanded(child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: c.withOpacity(.15)),
        child: Column(children: [
          Text('$v min', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4), Text(t, style: const TextStyle(color: Colors.white70)),
        ]),
      ));
}

class HourlyBars extends StatelessWidget {
  final List<int> hourly;
  const HourlyBars({super.key, required this.hourly});

  @override
  Widget build(BuildContext context) {
    final maxV = max(1, hourly.reduce(max));
    return SizedBox(
      height: 140,
      child: Row(children: List.generate(24, (i) => Expanded(child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: Color.lerp(Colors.white10, Colors.pink, hourly[i] / maxV)),
          )))),
    );
  }
}

class LineBarsPainter extends CustomPainter {
  final List<int> values; final int maxV;
  LineBarsPainter({required this.values, required this.maxV});
  @override
  void paint(Canvas c, Size s) {
    final barPaint = Paint()..color = Colors.white.withOpacity(.2);
    final linePaint = Paint()..color = Colors.pink..strokeWidth = 3..style = PaintingStyle.stroke;
    final w = s.width / max(1, values.length);
    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = i * w + w / 2;
      final y = s.height * (1 - values[i] / maxV);
      c.drawRect(Rect.fromLTWH(i * w + w * .2, y, w * .6, s.height - y), barPaint);
      if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
    }
    c.drawPath(path, linePaint);
  }
  @override bool shouldRepaint(covariant CustomPainter old) => true;
}

class SparklinePainter extends CustomPainter {
  final List<int> points;
  SparklinePainter({required this.points});
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = Colors.purple..strokeWidth = 3..style = PaintingStyle.stroke;
    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final x = s.width * (i / max(1, points.length - 1));
      final y = s.height * (1 - points[i] / 100);
      if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
    }
    c.drawPath(path, p);
  }
  @override bool shouldRepaint(covariant CustomPainter old) => true;
}
