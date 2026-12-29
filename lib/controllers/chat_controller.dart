import 'dart:collection';
import 'dart:developer' as developer;

import 'package:get/get.dart';

import '../models/chat_message.dart';
import '../services/api_constants.dart';
import '../services/api_service.dart';

void _log(String message) {
  developer.log('ChatController: $message', name: 'EmoWell');
}

class _PendingSend {
  final String text;
  final ChatMessage optimistic;

  _PendingSend(this.text, this.optimistic);
}

class ChatController extends GetxController {
  ChatController({required this.userId});

  final String userId;
  final ApiService _api = ApiService.instance;

  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  final Queue<_PendingSend> _sendQueue = Queue<_PendingSend>();
  bool _processing = false;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      _log('loadHistory: GET /chat/$userId');
      messages.assignAll(await _fetchHistory());
      _log('loadHistory: loaded ${messages.length} messages');
    } on ApiException catch (e) {
      _log('loadHistory: ApiException(${e.statusCode}): ${e.message}');
      errorMessage.value = e.message;
    } catch (e) {
      _log('loadHistory: unexpected error: $e');
      errorMessage.value = 'Something went wrong while loading chat history.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetches the chat history without touching the reactive `messages` list.
  Future<List<ChatMessage>> _fetchHistory() async {
    final data = await _api.get(ApiConstants.chatHistory(userId));
    if (data is List) {
      return data
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    _log('_fetchHistory: unexpected response type ${data.runtimeType}');
    return const [];
  }

  /// Queues a message to send. You can send as many messages as you want
  /// without waiting for a reply — each one appears instantly and is sent
  /// in order. After each send the server history is refreshed so the bot
  /// reply lands right under the message that triggered it. No messages are
  /// hidden or deduplicated.
  void sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final optimistic = ChatMessage(
      id: -DateTime.now().millisecondsSinceEpoch,
      sender: 'user',
      message: trimmed,
      createdAt: DateTime.now(),
    );
    _log('sendMessage: queued "${_preview(trimmed)}"');
    messages.add(optimistic);
    _sendQueue.add(_PendingSend(trimmed, optimistic));
    _processQueue();
  }

  Future<void> _processQueue() async {
    if (_processing) return;
    _processing = true;
    while (_sendQueue.isNotEmpty) {
      final pending = _sendQueue.removeFirst();
      try {
        _log('sendMessage: POST /chat (message="${_preview(pending.text)}")');
        await _api.post(ApiConstants.chat, {
          'firebase_uid': userId,
          'message': pending.text,
        });
        final history = await _fetchHistory();
        _log('sendMessage: refreshed, ${history.length} messages from server');
        _mergeHistory(history);
      } on ApiException catch (e) {
        messages.remove(pending.optimistic);
        _log('sendMessage: ApiException(${e.statusCode}): ${e.message}');
        errorMessage.value = e.message;
      } catch (e) {
        messages.remove(pending.optimistic);
        _log('sendMessage: unexpected error: $e');
        errorMessage.value = 'Something went wrong while sending your message.';
      }
    }
    _processing = false;
  }

  /// Shows the full server history in order, then re-appends the optimistic
  /// bubbles of messages still waiting to be sent so they stay visible.
  void _mergeHistory(List<ChatMessage> history) {
    final historyIds = history.map((m) => m.id).toSet();
    final pendingOptimistic = _sendQueue
        .map((p) => p.optimistic)
        .where((m) => !historyIds.contains(m.id))
        .toList();
    messages.assignAll([...history, ...pendingOptimistic]);
  }

  String _preview(String text) {
    const maxLen = 40;
    if (text.length <= maxLen) return text;
    return '${text.substring(0, maxLen)}...';
  }
}
