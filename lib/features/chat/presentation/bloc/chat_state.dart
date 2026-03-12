import 'package:equatable/equatable.dart';
import '../../domain/entities/message.dart';

enum ChatStatus { initial, loading, loaded, streaming, error }

class ChatState extends Equatable {
  final List<Message> messages;
  final ChatStatus status;
  final String? errorMessage;
  final String streamingContent;
  final String? streamingMessageId;
  final int totalPromptTokens;
  final int totalCompletionTokens;

  const ChatState({
    this.messages = const [],
    this.status = ChatStatus.initial,
    this.errorMessage,
    this.streamingContent = '',
    this.streamingMessageId,
    this.totalPromptTokens = 0,
    this.totalCompletionTokens = 0,
  });

  bool get isStreaming => status == ChatStatus.streaming;

  ChatState copyWith({
    List<Message>? messages,
    ChatStatus? status,
    String? errorMessage,
    String? streamingContent,
    String? streamingMessageId,
    int? totalPromptTokens,
    int? totalCompletionTokens,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      errorMessage: errorMessage,
      streamingContent: streamingContent ?? this.streamingContent,
      streamingMessageId: streamingMessageId ?? this.streamingMessageId,
      totalPromptTokens: totalPromptTokens ?? this.totalPromptTokens,
      totalCompletionTokens: totalCompletionTokens ?? this.totalCompletionTokens,
    );
  }

  @override
  List<Object?> get props => [
        messages,
        status,
        errorMessage,
        streamingContent,
        streamingMessageId,
        totalPromptTokens,
        totalCompletionTokens,
      ];
}
