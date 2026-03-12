import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/message.dart';
import '../../domain/enums/message_role.dart';
import '../../domain/enums/message_status.dart';
import '../../domain/repositories/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository repository;
  final _uuid = const Uuid();
  StreamSubscription<String>? _streamSubscription;

  ChatBloc({required this.repository}) : super(const ChatState()) {
    on<LoadChatHistory>(_onLoadChatHistory);
    on<SendMessageEvent>(_onSendMessage);
    on<StopGenerationEvent>(_onStopGeneration);
    on<RetryMessageEvent>(_onRetryMessage);
    on<ClearChatEvent>(_onClearChat);
    on<StreamChunkReceived>(_onStreamChunk);
    on<StreamCompleted>(_onStreamCompleted);
    on<StreamError>(_onStreamError);
  }

  Future<void> _onLoadChatHistory(
    LoadChatHistory event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(status: ChatStatus.loading));
    try {
      final messages = await repository.getChatHistory();
      int promptTokens = 0;
      int completionTokens = 0;
      for (final msg in messages) {
        promptTokens += msg.promptTokens ?? 0;
        completionTokens += msg.completionTokens ?? 0;
      }
      emit(state.copyWith(
        status: ChatStatus.loaded,
        messages: messages,
        totalPromptTokens: promptTokens,
        totalCompletionTokens: completionTokens,
      ));
    } catch (_) {
      emit(state.copyWith(status: ChatStatus.loaded, messages: []));
    }
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final userMessage = Message(
      id: _uuid.v4(),
      role: MessageRole.user,
      content: event.content,
      timestamp: DateTime.now(),
      status: MessageStatus.complete,
    );

    final assistantId = _uuid.v4();
    final updatedMessages = [...state.messages, userMessage];

    emit(state.copyWith(
      messages: updatedMessages,
      status: ChatStatus.streaming,
      streamingContent: '',
      streamingMessageId: assistantId,
    ));

    await repository.saveMessage(userMessage);

    _startStream(event.content, updatedMessages, assistantId);
  }

  void _startStream(String prompt, List<Message> currentMessages, String assistantId) {
    final historyForApi = currentMessages
        .where((m) => m.status == MessageStatus.complete)
        .toList();

    if (historyForApi.isNotEmpty) {
      historyForApi.removeLast();
    }

    try {
      final stream = repository.sendMessage(prompt, historyForApi);
      _streamSubscription?.cancel();
      _streamSubscription = stream.listen(
        (chunk) => add(StreamChunkReceived(chunk: chunk)),
        onError: (error) {
          String message;
          if (error is NetworkException) {
            message = 'No internet connection. Check your network and try again.';
          } else if (error is AppServerException) {
            message = error.message;
          } else {
            message = error.toString();
          }
          add(StreamError(errorMessage: message));
        },
        onDone: () => add(const StreamCompleted()),
      );
    } on NetworkException {
      add(const StreamError(errorMessage: 'No internet connection. Check your network and try again.'));
    } catch (e) {
      add(StreamError(errorMessage: e.toString()));
    }
  }

  void _onStreamChunk(
    StreamChunkReceived event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(
      streamingContent: state.streamingContent + event.chunk,
      status: ChatStatus.streaming,
    ));
  }

  Future<void> _onStreamCompleted(
    StreamCompleted event,
    Emitter<ChatState> emit,
  ) async {
    if (state.streamingContent.isEmpty) return;

    final assistantMessage = Message(
      id: state.streamingMessageId ?? _uuid.v4(),
      role: MessageRole.assistant,
      content: state.streamingContent,
      timestamp: DateTime.now(),
      status: MessageStatus.complete,
      promptTokens: repository.lastPromptTokens,
      completionTokens: repository.lastCompletionTokens,
    );

    final updatedMessages = [...state.messages, assistantMessage];
    await repository.saveMessage(assistantMessage);

    emit(state.copyWith(
      messages: updatedMessages,
      status: ChatStatus.loaded,
      streamingContent: '',
      streamingMessageId: null,
      totalPromptTokens: state.totalPromptTokens + (assistantMessage.promptTokens ?? 0),
      totalCompletionTokens: state.totalCompletionTokens + (assistantMessage.completionTokens ?? 0),
    ));
  }

  Future<void> _onStreamError(
    StreamError event,
    Emitter<ChatState> emit,
  ) async {
    _streamSubscription?.cancel();
    _streamSubscription = null;

    if (state.streamingContent.isNotEmpty) {
      final partialMessage = Message(
        id: state.streamingMessageId ?? _uuid.v4(),
        role: MessageRole.assistant,
        content: state.streamingContent,
        timestamp: DateTime.now(),
        status: MessageStatus.error,
        errorMessage: event.errorMessage,
      );
      final updatedMessages = [...state.messages, partialMessage];
      await repository.saveMessage(partialMessage);
      emit(state.copyWith(
        messages: updatedMessages,
        status: ChatStatus.error,
        errorMessage: event.errorMessage,
        streamingContent: '',
        streamingMessageId: null,
      ));
    } else {
      final errorMessage = Message(
        id: state.streamingMessageId ?? _uuid.v4(),
        role: MessageRole.assistant,
        content: '',
        timestamp: DateTime.now(),
        status: MessageStatus.error,
        errorMessage: event.errorMessage,
      );
      final updatedMessages = [...state.messages, errorMessage];
      emit(state.copyWith(
        messages: updatedMessages,
        status: ChatStatus.error,
        errorMessage: event.errorMessage,
        streamingContent: '',
        streamingMessageId: null,
      ));
    }
  }

  Future<void> _onStopGeneration(
    StopGenerationEvent event,
    Emitter<ChatState> emit,
  ) async {
    _streamSubscription?.cancel();
    _streamSubscription = null;
    repository.cancelGeneration();

    if (state.streamingContent.isNotEmpty) {
      final partialMessage = Message(
        id: state.streamingMessageId ?? _uuid.v4(),
        role: MessageRole.assistant,
        content: state.streamingContent,
        timestamp: DateTime.now(),
        status: MessageStatus.complete,
      );
      final updatedMessages = [...state.messages, partialMessage];
      await repository.saveMessage(partialMessage);
      emit(state.copyWith(
        messages: updatedMessages,
        status: ChatStatus.loaded,
        streamingContent: '',
        streamingMessageId: null,
      ));
    } else {
      emit(state.copyWith(
        status: ChatStatus.loaded,
        streamingContent: '',
        streamingMessageId: null,
      ));
    }
  }

  Future<void> _onRetryMessage(
    RetryMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final messageIndex = state.messages.indexWhere((m) => m.id == event.messageId);
    if (messageIndex == -1) return;

    final failedMessage = state.messages[messageIndex];
    if (failedMessage.role != MessageRole.assistant) return;

    final userMessageIndex = messageIndex - 1;
    if (userMessageIndex < 0) return;
    final userMessage = state.messages[userMessageIndex];

    final updatedMessages = state.messages.sublist(0, messageIndex);
    final assistantId = _uuid.v4();

    emit(state.copyWith(
      messages: updatedMessages,
      status: ChatStatus.streaming,
      streamingContent: '',
      streamingMessageId: assistantId,
    ));

    _startStream(userMessage.content, updatedMessages, assistantId);
  }

  Future<void> _onClearChat(
    ClearChatEvent event,
    Emitter<ChatState> emit,
  ) async {
    _streamSubscription?.cancel();
    _streamSubscription = null;
    repository.cancelGeneration();
    await repository.clearChat();
    emit(const ChatState(status: ChatStatus.loaded));
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    return super.close();
  }
}
