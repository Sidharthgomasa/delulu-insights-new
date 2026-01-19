import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:delulu_insights/core/services/whatsapp_parser.dart';
import 'package:delulu_insights/pages/delulu_insights_dashboard.dart';

class UploadScreen extends StatelessWidget {
  const UploadScreen({super.key});

  static const _channel = MethodChannel('delulu/filepicker');

  Future<void> pick(BuildContext context) async {
    final path = await _channel.invokeMethod<String>('pickFile');
    if (path == null) return;

    final messages = await WhatsAppParser.parse(path);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DeluluInsightsDashboard(messages: messages)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => pick(context),
            child: const Text('Upload Chat File'),
          ),
        ),
      );
}
