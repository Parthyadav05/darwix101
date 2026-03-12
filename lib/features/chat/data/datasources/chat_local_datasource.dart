import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/message.dart';
import '../../domain/enums/message_role.dart';
import '../../domain/enums/message_status.dart';

class ChatLocalDatasource {
  Box<String>? _box;

  Future<Box<String>> _getBox() async {
    _box ??= await Hive.openBox<String>(AppConstants.messagesBox);
    return _box!;
  }

  Future<List<Message>> getMessages() async {
    try {
      final box = await _getBox();
      final messages = <Message>[];
      for (final key in box.keys) {
        final json = box.get(key);
        if (json != null) {
          messages.add(_fromJson(jsonDecode(json) as Map<String, dynamic>));
        }
      }
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  Future<void> saveMessage(Message message) async {
    try {
      final box = await _getBox();
      await box.put(message.id, jsonEncode(_toJson(message)));
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  Future<void> updateMessage(Message message) async {
    await saveMessage(message);
  }

  Future<void> clearAll() async {
    try {
      final box = await _getBox();
      await box.clear();
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  Map<String, dynamic> _toJson(Message message) {
    return {
      'id': message.id,
      'role': message.role.name,
      'content': message.content,
      'timestamp': message.timestamp.toIso8601String(),
      'status': message.status.name,
      'promptTokens': message.promptTokens,
      'completionTokens': message.completionTokens,
      'errorMessage': message.errorMessage,
    };
  }

  Message _fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      role: MessageRole.values.byName(json['role'] as String),
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: MessageStatus.values.byName(json['status'] as String),
      promptTokens: json['promptTokens'] as int?,
      completionTokens: json['completionTokens'] as int?,
      errorMessage: json['errorMessage'] as String?,
    );
  }
}
