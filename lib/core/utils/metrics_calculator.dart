// lib/core/utils/metrics_calculator.dart
// Delulu Insights – Final Metrics Engine (Phase 1) — PATCHED
// Removes DateTime.parse("yyyy-m-d") crash by using DateTime keys directly

import '../models/chat_message.dart';

class MetricsCalculator {
  static Map<String, dynamic> calculate(List<ChatMessage> messages) {
    if (messages.isEmpty) return _empty();

    final you = messages.first.sender; // assume first sender is the user
    final youMsgs = messages.where((m) => m.sender == you).toList();
    final themMsgs = messages.where((m) => m.sender != you).toList();

    final total = messages.length;
    final youCount = youMsgs.length;
    final themCount = themMsgs.length;
    final reciprocity = ((themCount / total) * 100).round();

    // Initiation: count who starts conversations (gap > 6 hours)
    int youInitiations = 0, themInitiations = 0;
    for (int i = 1; i < messages.length; i++) {
      final gap = messages[i].time.difference(messages[i - 1].time).inHours.abs();
      if (gap >= 6) {
        if (messages[i].sender == you) youInitiations++; else themInitiations++;
      }
    }

    // Reply times (in minutes)
    int youReplySum = 0, youReplyCount = 0, themReplySum = 0, themReplyCount = 0;
    for (int i = 1; i < messages.length; i++) {
      final gapMin = messages[i].time.difference(messages[i - 1].time).inMinutes.abs();
      if (messages[i].sender == you && messages[i - 1].sender != you) {
        youReplySum += gapMin; youReplyCount++;
      } else if (messages[i].sender != you && messages[i - 1].sender == you) {
        themReplySum += gapMin; themReplyCount++;
      }
    }
    final youAvgReply = youReplyCount == 0 ? 0 : (youReplySum / youReplyCount).round();
    final themAvgReply = themReplyCount == 0 ? 0 : (themReplySum / themReplyCount).round();
    final replySymmetry = themAvgReply == 0 ? 0 : ((youAvgReply / themAvgReply) * 100).round();

    // Emojis, questions, compliments, depth
    final emojiRegex = RegExp(r'[\u{1F300}-\u{1FAFF}]', unicode: true);
    int emojiCount = 0, questionCount = 0, complimentCount = 0;
    int depthSum = 0;
    const compliments = ['love', 'cute', 'pretty', 'handsome', 'sweet', 'amazing', 'beautiful', 'gorgeous'];

    for (final m in messages) {
      emojiCount += emojiRegex.allMatches(m.message).length;
      if (m.message.contains('?')) questionCount++;
      if (compliments.any((c) => m.message.toLowerCase().contains(c))) complimentCount++;
      depthSum += m.message.split(' ').length;
    }
    final questionRatio = ((questionCount / total) * 100).round();
    final conversationDepth = (depthSum / total).round();

    // Time intelligence — use DateTime keys (NO string parsing)
    final Map<DateTime, int> perDay = {};
    final List<int> hourly = List.filled(24, 0);
    final List<int> weekly = List.filled(7, 0); // Mon..Sun

    for (final m in messages) {
      final d = DateTime(m.time.year, m.time.month, m.time.day);
      perDay[d] = (perDay[d] ?? 0) + 1;
      hourly[m.time.hour]++;
      weekly[m.time.weekday - 1]++;
    }

    // Conversation streak (consecutive days) — no DateTime.parse
    final days = perDay.keys.toList()..sort();
    int streak = 1, maxStreak = 1;
    for (int i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        streak++; if (streak > maxStreak) maxStreak = streak;
      } else { streak = 1; }
    }

    // Master scores
    final signalStrength = ((reciprocity + questionRatio + (emojiCount > 0 ? 100 : 0)) / 3).round();
    final deluluIndex = ((youCount / (themCount + 1)) * 100).round().clamp(0, 100);

    return {
      'totalMessages': total,
      'youCount': youCount,
      'themCount': themCount,
      'reciprocity': reciprocity,
      'youInitiations': youInitiations,
      'themInitiations': themInitiations,
      'youAvgReplyMin': youAvgReply,
      'themAvgReplyMin': themAvgReply,
      'replySymmetry': replySymmetry,
      'emojiCount': emojiCount,
      'questionRatio': questionRatio,
      'complimentCount': complimentCount,
      'conversationDepth': conversationDepth,
      'perDay': perDay,           // Map<DateTime, int>
      'hourly': hourly,
      'weekly': weekly,
      'maxStreak': maxStreak,
      'signalStrength': signalStrength,
      'deluluIndex': deluluIndex,
    };
  }

  static Map<String, dynamic> _empty() => {
        'totalMessages': 0,
        'youCount': 0,
        'themCount': 0,
        'reciprocity': 0,
        'youInitiations': 0,
        'themInitiations': 0,
        'youAvgReplyMin': 0,
        'themAvgReplyMin': 0,
        'replySymmetry': 0,
        'emojiCount': 0,
        'questionRatio': 0,
        'complimentCount': 0,
        'conversationDepth': 0,
        'perDay': <DateTime, int>{},
        'hourly': List<int>.filled(24, 0),
        'weekly': List<int>.filled(7, 0),
        'maxStreak': 0,
        'signalStrength': 0,
        'deluluIndex': 0,
      };
}
