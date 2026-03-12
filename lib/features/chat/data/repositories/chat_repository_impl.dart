import 'dart:async';
import 'dart:io';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_datasource.dart';
import '../datasources/nvidia_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final NvidiaRemoteDatasource remoteDatasource;
  final ChatLocalDatasource localDatasource;
  final NetworkInfo networkInfo;

  ChatRepositoryImpl({
    required this.remoteDatasource,
    required this.localDatasource,
    required this.networkInfo,
  });

  @override
  Stream<String> sendMessage(String prompt, List<Message> history) async* {
    final isConnected = await networkInfo.isConnected;
    if (!isConnected) {
      throw const NetworkException();
    }

    try {
      yield* remoteDatasource.streamMessage(prompt, history);
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const AppServerException(message: 'Request timed out');
    }
  }

  @override
  void cancelGeneration() {
    remoteDatasource.cancelGeneration();
  }

  @override
  int? get lastPromptTokens => remoteDatasource.lastPromptTokens;

  @override
  int? get lastCompletionTokens => remoteDatasource.lastCompletionTokens;

  @override
  Future<List<Message>> getChatHistory() async {
    return localDatasource.getMessages();
  }

  @override
  Future<void> saveMessage(Message message) async {
    await localDatasource.saveMessage(message);
  }

  @override
  Future<void> updateMessage(Message message) async {
    await localDatasource.updateMessage(message);
  }

  @override
  Future<void> clearChat() async {
    await localDatasource.clearAll();
  }
}
