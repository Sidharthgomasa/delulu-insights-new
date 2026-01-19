import '../models/chat_message.dart';
import '../utils/metrics_calculator.dart';


class ChatAnalyzer {
static Map<String, dynamic> analyze(List<ChatMessage> messages) {
return MetricsCalculator.calculate(messages);
}
}