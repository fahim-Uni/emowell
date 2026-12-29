import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/chat_controller.dart';
import '../models/chat_message.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  late final ChatController _controller;
  late final Worker _messagesWorker;
  late final Worker _errorWorker;

  @override
  void initState() {
    super.initState();
    final alreadyRegistered = Get.isRegistered<ChatController>();
    _controller = alreadyRegistered
        ? Get.find<ChatController>()
        : Get.put(
            ChatController(userId: AuthService.instance.currentUser!.uid),
          );
    // Re-entering the chat tab refreshes history so the latest messages
    // (including the bot's last reply) are always shown.
    if (alreadyRegistered) {
      _controller.loadHistory();
    }
    _messagesWorker = ever(_controller.messages, (_) => _scrollToBottom());
    _errorWorker = ever(_controller.errorMessage, (msg) {
      if (msg.isNotEmpty) {
        Get.snackbar(
          'Something went wrong',
          msg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.circleDark,
          colorText: Colors.white,
        );
        _controller.errorMessage.value = '';
      }
    });
    // Jump straight to the last message on entry, without waiting for the
    // background history refresh.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom(animated: false);
    });
  }

  @override
  void dispose() {
    _messagesWorker.dispose();
    _errorWorker.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _messageController.clear();
    _controller.sendMessage(trimmed);
  }

  void _scrollToBottom({bool animated = true}) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (!position.hasContentDimensions) return;
      final target = position.maxScrollExtent;
      if (target <= 0) return;
      if (animated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  void _onInputTapped() {
    // Let the keyboard / viewport settle first, otherwise the last messages
    // get pushed out of view (the list appears to scroll up).
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      _scrollToBottom();
    });
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _controller.errorMessage.value = 'Could not open the link.';
      }
    } catch (_) {
      _controller.errorMessage.value = 'Could not open the link.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(child: _buildMessages()),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          if (canPop)
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.title,
                  size: 20,
                ),
              ),
            )
          else
            const Icon(
              Icons.chat_bubble_outline,
              color: AppColors.buttonBg,
              size: 26,
            ),
          const Expanded(
            child: Center(
              child: Text(
                'Chat Bot',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.title,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessages() {
    return Obx(() {
      if (_controller.isLoading.value && _controller.messages.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.buttonBg),
        );
      }
      if (_controller.messages.isEmpty) {
        return _buildEmptyState();
      }
      return ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: _controller.messages.length,
        itemBuilder: (context, index) {
          return _buildMessageBubble(_controller.messages[index]);
        },
      );
    });
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      children: [
        _botText(
          '🖊️ Talk to me — Share how you\'re feeling, what\'s taking space, '
          'what\'s making you smile. I\'ll listen.',
        ),
        _botText(
          '📋 Witness your day — Plan each day with intention, and find '
          'insights in how it went. I\'ll be with you through both.',
        ),
        _botText(
          '🧰 Learn with tools — When something feels off, I\'ll pull a tool '
          'from the self-care library to help you work through it with '
          'structure.',
        ),
        _botText('Want to chat, or look around first?'),
        const SizedBox(height: 12),
        Row(
          children: [
            _actionChip("Let's talk", () => _sendMessage("Let's talk")),
            const SizedBox(width: 12),
            _actionChip(
              "I'll explore first",
              () => _sendMessage("I'll explore first"),
            ),
          ],
        ),
      ],
    );
  }

  Widget _botText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.title,
          fontSize: 18,
          height: 1.55,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    if (msg.isUser) {
      final baseStyle = const TextStyle(
        color: Colors.white,
        fontSize: 15,
        height: 1.4,
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.72,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.buttonBg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: SelectionArea(
              child: Text.rich(
                TextSpan(
                  style: baseStyle,
                  children: _linkified(
                    msg.message,
                    baseStyle,
                    Colors.amberAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final baseStyle = const TextStyle(
      color: AppColors.title,
      fontSize: 18,
      height: 1.55,
      fontWeight: FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Align(
        alignment: Alignment.centerLeft,
        child: SelectionArea(
          child: Text.rich(
            TextSpan(
              style: baseStyle,
              children: _linkified(
                msg.message,
                baseStyle,
                Colors.blue.shade800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<TextSpan> _linkified(String text, TextStyle style, Color linkColor) {
    final spans = <TextSpan>[];
    final regex = RegExp(r'(?:(?:https?|ftp)://|www\.)[^\s<>"{}|\\^`\[\]]+');
    var lastIndex = 0;
    for (final match in regex.allMatches(text)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(text: text.substring(lastIndex, match.start)));
      }
      final full = match.group(0)!;
      var url = full;
      while (url.isNotEmpty && '.,!?;:()'.contains(url[url.length - 1])) {
        url = url.substring(0, url.length - 1);
      }
      if (url.isNotEmpty) {
        final href = url.startsWith('www.') ? 'https://$url' : url;
        spans.add(
          TextSpan(
            text: url,
            style: style.copyWith(
              color: linkColor,
              decoration: TextDecoration.underline,
              decorationColor: linkColor,
            ),
            recognizer: TapGestureRecognizer()..onTap = () => _openUrl(href),
          ),
        );
      }
      if (full.length > url.length) {
        spans.add(TextSpan(text: full.substring(url.length)));
      }
      lastIndex = match.end;
    }
    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex)));
    }
    return spans;
  }

  Widget _actionChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.buttonBg,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.buttonBg, width: 1),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.circleBg,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: AppColors.circleDark.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _messageController,
                style: const TextStyle(color: AppColors.title, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Send a message',
                  hintStyle: TextStyle(color: AppColors.subtitle, fontSize: 15),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                ),
                onTap: _onInputTapped,
                onSubmitted: _sendMessage,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _sendMessage(_messageController.text),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.buttonBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
