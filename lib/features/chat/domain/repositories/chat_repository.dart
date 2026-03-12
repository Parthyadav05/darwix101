import '../entities/message.dart';

abstract class ChatRepository {
  Stream<String> sendMessage(String prompt, List<Message> history);
  void cancelGeneration();
  int? get lastPromptTokens;
  int? get lastCompletionTokens;
  Future<List<Message>> getChatHistory();
  Future<void> saveMessage(Message message);
  Future<void> updateMessage(Message message);
  Future<void> clearChat();
}
