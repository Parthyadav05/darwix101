import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/message.dart';
import '../../domain/enums/message_role.dart';

class NvidiaRemoteDatasource {
  final String apiKey;
  http.Client? _activeClient;
  int? lastPromptTokens;
  int? lastCompletionTokens;

  NvidiaRemoteDatasource({required this.apiKey});

  Stream<String> streamMessage(String prompt, List<Message> history) {
    final controller = StreamController<String>();

    final messages = <Map<String, String>>[];
    for (final msg in history) {
      final role = msg.role == MessageRole.user ? 'user' : 'assistant';
      messages.add({'role': role, 'content': msg.content});
    }
    messages.add({'role': 'user', 'content': prompt});

    _sendStream(messages, controller);

    return controller.stream;
  }

  Future<void> _sendStream(
    List<Map<String, String>> messages,
    StreamController<String> controller,
  ) async {
    try {
      final client = http.Client();
      _activeClient = client;

      final request = http.Request(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}/chat/completions'),
      );
      request.headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      });
      request.body = jsonEncode({
        'model': ApiConstants.model,
        'messages': messages,
        'stream': true,
      });

      final response = await client.send(request).timeout(
        ApiConstants.requestTimeout,
      );

      if (response.statusCode != 200) {
        final body = await response.stream.bytesToString();
        String errorMsg;
        try {
          final json = jsonDecode(body) as Map<String, dynamic>;
          errorMsg = (json['error'] as Map<String, dynamic>?)?['message'] as String? ??
              'API error: ${response.statusCode}';
        } catch (_) {
          errorMsg = 'API error: ${response.statusCode}';
        }
        controller.addError(AppServerException(message: errorMsg));
        controller.close();
        client.close();
        _activeClient = null;
        return;
      }

      final stream = response.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      final subscription = stream.listen(
        (line) {
          if (line.startsWith('data: ')) {
            final data = line.substring(6).trim();
            if (data == '[DONE]') return;

            try {
              final json = jsonDecode(data) as Map<String, dynamic>;
              final choices = json['choices'] as List<dynamic>?;
              if (choices != null && choices.isNotEmpty) {
                final delta = (choices[0] as Map<String, dynamic>)['delta'] as Map<String, dynamic>?;
                final content = delta?['content'] as String?;
                if (content != null && content.isNotEmpty) {
                  controller.add(content);
                }
              }
              final usage = json['usage'] as Map<String, dynamic>?;
              if (usage != null) {
                lastPromptTokens = usage['prompt_tokens'] as int?;
                lastCompletionTokens = usage['completion_tokens'] as int?;
              }
            } catch (_) {}
          }
        },
        onError: (error) {
          controller.addError(AppServerException(message: error.toString()));
          controller.close();
          client.close();
          _activeClient = null;
        },
        onDone: () {
          controller.close();
          client.close();
          _activeClient = null;
        },
      );

      controller.onCancel = () {
        subscription.cancel();
        client.close();
        _activeClient = null;
      };
    } on TimeoutException {
      controller.addError(const AppServerException(message: 'Request timed out'));
      controller.close();
      _activeClient = null;
    } catch (e) {
      controller.addError(AppServerException(message: e.toString()));
      controller.close();
      _activeClient = null;
    }
  }

  void cancelGeneration() {
    _activeClient?.close();
    _activeClient = null;
  }
}
