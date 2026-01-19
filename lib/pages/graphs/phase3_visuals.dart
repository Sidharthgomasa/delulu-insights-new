// lib/pages/graphs/phase3_visuals.dart
// Phase 3: Heatmaps (Hourly + Weekly), Timeline, Radar Chart (No plugins)

import 'dart:math';
import 'package:flutter/material.dart';

class Phase3Visuals extends StatelessWidget {
  final List<int> hourly;            // 0..23 buckets
  final List<int> weekly;            // Mon..Sun (7)
  final Map<String, int> perDay;     // yyyy-m-d -> count
  final int reciprocity;
  final int signalStrength;
  final int replySymmetry;
  final int deluluIndex;

  const Phase3Visuals({
    super.key,
    required this.hourly,
    required this.weekly,
    required this.perDay,
    required this.reciprocity,
    required this.signalStrength,
    required this.replySymmetry,
    required this.deluluIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _card(title: '🔥 Heatmap – Hourly', child: _HourlyHeatmap(hourly: hourly)),
      const SizedBox(height: 16),
      _card(title: '📅 Heatmap – Weekly', child: _WeeklyHeatmap(weekly: weekly)),
      const SizedBox(height: 16),
      _card(title: '📈 Timeline – Messages Per Day', child: _Timeline(perDay: perDay)),
      const SizedBox(height: 16),
      _card(title: '🛞 Radar – Relationship Balance', child: _Radar(reciprocity: reciprocity, signal: signalStrength, symmetry: replySymmetry, delulu: deluluIndex)),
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
          const SizedBox(height: 12), child,
        ]),
      );
}

// ---------- Hourly Heatmap ----------
class _HourlyHeatmap extends StatelessWidget {
  final List<int> hourly; const _HourlyHeatmap({required this.hourly});
  @override
  Widget build(BuildContext context) {
    final maxV = max(1, hourly.reduce(max));
    return SizedBox(
      height: 160,
      child: Row(children: List.generate(24, (i) => Expanded(child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: Color.lerp(Colors.white10, Colors.pink, hourly[i] / maxV)),
            child: Center(child: Text('$i', style: const TextStyle(color: Colors.white54, fontSize: 10))),
          )))),
    );
  }
}

// ---------- Weekly Heatmap ----------
class _WeeklyHeatmap extends StatelessWidget {
  final List<int> weekly; const _WeeklyHeatmap({required this.weekly});
  static const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
  @override
  Widget build(BuildContext context) {
    final maxV = max(1, weekly.reduce(max));
    return Row(children: List.generate(7, (i) => Expanded(child: Container(
          height: 90,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Color.lerp(Colors.white10, Colors.purple, weekly[i] / maxV)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(days[i], style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 6),
            Text('${weekly[i]}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ]),
        ))));
  }
}

// ---------- Timeline ----------
class _Timeline extends StatelessWidget {
  final Map<String, int> perDay; const _Timeline({required this.perDay});
  @override
  Widget build(BuildContext context) {
    final entries = perDay.entries.toList()..sort((a,b)=>a.key.compareTo(b.key));
    if (entries.isEmpty) return const Text('No data', style: TextStyle(color: Colors.white70));
    final values = entries.map((e)=>e.value).toList(); final maxV = max(1, values.reduce(max));
    return SizedBox(height: 180, child: CustomPaint(painter: _TimelinePainter(values: values, maxV: maxV)));
  }
}

class _TimelinePainter extends CustomPainter {
  final List<int> values; final int maxV; _TimelinePainter({required this.values, required this.maxV});
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = Colors.pink..strokeWidth = 3..style = PaintingStyle.stroke;
    final path = Path();
    for (int i=0;i<values.length;i++){
      final x = s.width * (i/(values.length-1));
      final y = s.height * (1 - values[i]/maxV);
      if (i==0) path.moveTo(x,y); else path.lineTo(x,y);
    }
    c.drawPath(path,p);
  }
  @override bool shouldRepaint(covariant CustomPainter old)=>true;
}

// ---------- Radar ----------
class _Radar extends StatelessWidget {
  final int reciprocity, signal, symmetry, delulu; const _Radar({required this.reciprocity, required this.signal, required this.symmetry, required this.delulu});
  @override
  Widget build(BuildContext context) => SizedBox(height: 220, child: CustomPaint(painter: _RadarPainter(reciprocity: reciprocity, signal: signal, symmetry: symmetry, delulu: delulu)));
}

class _RadarPainter extends CustomPainter {
  final int reciprocity, signal, symmetry, delulu;
  _RadarPainter({required this.reciprocity, required this.signal, required this.symmetry, required this.delulu});
  @override
  void paint(Canvas c, Size s) {
    final center = s.center(Offset.zero); final r = min(s.width, s.height)/2 - 10;
    final grid = Paint()..color = Colors.white.withOpacity(.15)..style = PaintingStyle.stroke;
    for(int i=1;i<=4;i++){ c.drawCircle(center, r*i/4, grid);} // grid
    final pts = [reciprocity, signal, symmetry, delulu];
    final poly = Path();
    for(int i=0;i<4;i++){
      final a = -pi/2 + i*(2*pi/4);
      final rr = r * (pts[i]/100);
      final p = Offset(center.dx + rr*cos(a), center.dy + rr*sin(a));
      if(i==0) poly.moveTo(p.dx,p.dy); else poly.lineTo(p.dx,p.dy);
    }
    poly.close();
    final fill = Paint()..color = Colors.purple.withOpacity(.35);
    final stroke = Paint()..color = Colors.purple..strokeWidth = 3..style = PaintingStyle.stroke;
    c.drawPath(poly, fill); c.drawPath(poly, stroke);
  }
  @override bool shouldRepaint(covariant CustomPainter old)=>true;
}
