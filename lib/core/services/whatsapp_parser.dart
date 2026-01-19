// lib/core/services/whatsapp_parser.dart
// UNIVERSAL MULTI-FORMAT WhatsApp Parser (Android + iOS + India/US/EU + 12h/24h)
// Fixes "Invalid date format" by safely parsing and skipping bad lines

import 'dart:io';
import '../models/chat_message.dart';

class WhatsAppParser {
  static Future<List<ChatMessage>> parse(String path) async {
    final lines = await File(path).readAsLines();
    final List<ChatMessage> out = [];

    // Supported headers:
    // 11/01/2026, 11:57 am - Name: Msg
    // 11/01/2026, 23:57 - Name: Msg
    // 01-11-26, 11:57 PM - Name: Msg
    final patterns = <RegExp>[
      RegExp(r'^(\d{1,2}[/-]\d{1,2}[/-]\d{2,4}),\s*(\d{1,2}:\d{2})\s*([AaPp][Mm])\s*-\s*(.*?):\s*(.*)$'), // 12h
      RegExp(r'^(\d{1,2}[/-]\d{1,2}[/-]\d{2,4}),\s*(\d{1,2}:\d{2})\s*-\s*(.*?):\s*(.*)$'), // 24h
    ];

    String? curSender;
    DateTime? curTime;
    final buffer = StringBuffer();

    void flush() {
      if (curSender != null && curTime != null) {
        out.add(ChatMessage(sender: curSender!, message: buffer.toString().trim(), time: curTime!));
      }
      curSender = null; curTime = null; buffer.clear();
    }

    for (final raw in lines) {
      final line = raw.replaceAll('\u202F',' ').replaceAll('\u00A0',' ').trim();
      RegExpMatch? m;
      for (final p in patterns) { m = p.firstMatch(line); if (m != null) break; }

      if (m != null) {
        flush();
        try {
          final date = m!.group(1)!;
          final time = m.group(2)!;
          final mer  = m.groupCount >= 3 ? m.group(3) : null; // am/pm or null
          final sender = m.group(m.groupCount - 1)!.trim();
          final msg = m.group(m.groupCount)!.trim();

          curSender = sender;
          buffer.write(msg);
          curTime = _safeDateTime(date, time, mer);
        } catch (_) {
          // skip malformed header
          curSender = null; curTime = null; buffer.clear();
        }
      } else if (curSender != null) {
        buffer.writeln(raw); // multiline continuation
      }
    }
    flush();
    return out;
  }

  static DateTime _safeDateTime(String d, String t, String? mer) {
    // sanitize
    final sep = d.contains('/') ? '/' : '-';
    final p = d.split(sep).map((x)=>x.replaceAll(RegExp(r'\D'), '')).toList();
    if (p.length < 3) throw FormatException('Bad date');

    int a = int.parse(p[0]);
    int b = int.parse(p[1]);
    int y = int.parse(p[2].length==2 ? '20${p[2]}' : p[2]);

    // decide day/month
    int day, month;
    if (a > 12) { day = a; month = b; }
    else if (b > 12) { day = b; month = a; }
    else { day = a; month = b; }

    final tp = t.split(':').map((x)=>x.replaceAll(RegExp(r'\D'), '')).toList();
    if (tp.length < 2) throw FormatException('Bad time');
    int hour = int.parse(tp[0]);
    int min  = int.parse(tp[1]);

    if (mer != null) {
      final m = mer.toLowerCase();
      if (m == 'pm' && hour < 12) hour += 12;
      if (m == 'am' && hour == 12) hour = 0;
    }

    // clamp to avoid invalid date crashes
    month = month.clamp(1,12);
    day   = day.clamp(1,31);
    hour  = hour.clamp(0,23);
    min   = min.clamp(0,59);

    return DateTime(y, month, day, hour, min);
  }
}
