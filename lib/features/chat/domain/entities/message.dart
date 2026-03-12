import 'package:equatable/equatable.dart';
import '../enums/message_role.dart';
import '../enums/message_status.dart';

class Message extends Equatable {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final MessageStatus status;
  final int? promptTokens;
  final int? completionTokens;
  final String? errorMessage;

  const Message({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.status = MessageStatus.complete,
    this.promptTokens,
    this.completionTokens,
    this.errorMessage,
  });

  Message copyWith({
    String? id,
    MessageRole? role,
    String? content,
    DateTime? timestamp,
    MessageStatus? status,
    int? promptTokens,
    int? completionTokens,
    String? errorMessage,
  }) {
    return Message(
      id: id ?? this.id,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      promptTokens: promptTokens ?? this.promptTokens,
      completionTokens: completionTokens ?? this.completionTokens,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [id, role, content, timestamp, status, promptTokens, completionTokens, errorMessage];
}
