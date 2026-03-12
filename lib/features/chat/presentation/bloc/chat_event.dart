import 'package:equatable/equatable.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadChatHistory extends ChatEvent {
  const LoadChatHistory();
}

class SendMessageEvent extends ChatEvent {
  final String content;

  const SendMessageEvent({required this.content});

  @override
  List<Object?> get props => [content];
}

class StopGenerationEvent extends ChatEvent {
  const StopGenerationEvent();
}

class RetryMessageEvent extends ChatEvent {
  final String messageId;

  const RetryMessageEvent({required this.messageId});

  @override
  List<Object?> get props => [messageId];
}

class ClearChatEvent extends ChatEvent {
  const ClearChatEvent();
}

class StreamChunkReceived extends ChatEvent {
  final String chunk;

  const StreamChunkReceived({required this.chunk});

  @override
  List<Object?> get props => [chunk];
}

class StreamCompleted extends ChatEvent {
  const StreamCompleted();
}

class StreamError extends ChatEvent {
  final String errorMessage;

  const StreamError({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}
