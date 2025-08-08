import 'package:flutter/material.dart';
import 'package:eventx/services/ai_service.dart';

// --- For styling, let's define our theme colors and styles here ---
// You can move this to a separate theme file if you prefer.
class AppColors {
  static const Color primary = Color(0xFF6351EC);
  static const Color secondary = Color(0xFFF0F0F8);
  static const Color darkText = Color(0xFF333333);
  static const Color lightText = Color(0xFF8A8A8E);
}

class AppTextStyles {
  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.darkText,
  );
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  final aiService = AIService();
  bool _isLoading = false;

  // --- Your core logic remains the same ---
  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'user': text});
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    // In a real app, you might get a streamed response. For now, this is fine.
    final reply = await aiService.sendMessage(text);

    setState(() {
      _isLoading = false;
      _messages.add({'bot': reply});
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    // A short delay ensures the list has time to update before scrolling.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        title: const Text('EventX AI Assistant'),
        titleTextStyle: AppTextStyles.heading2,
        centerTitle: true,
        backgroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              itemCount:
                  _messages.length +
                  (_isLoading ? 1 : 0), // Add 1 for the typing indicator
              itemBuilder: (_, index) {
                // If it's the last item and we are loading, show the typing indicator
                if (index == _messages.length && _isLoading) {
                  return const _TypingIndicator();
                }

                final entry = _messages[index];
                final isUser = entry.containsKey('user');

                // Return the new, stylish chat bubble
                return _ChatMessageBubble(
                  message: entry.values.first,
                  isUserMessage: isUser,
                );
              },
            ),
          ),
          _buildMessageInputField(),
        ],
      ),
    );
  }

  // --- A "cool" and modern text input bar ---
  Widget _buildMessageInputField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -2),
            blurRadius: 10,
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: "Ask about events, tickets...",
                  filled: true,
                  fillColor: AppColors.secondary,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 14.0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(30),
              child: InkWell(
                onTap: _isLoading ? null : _sendMessage,
                borderRadius: BorderRadius.circular(30),
                child: const SizedBox(
                  height: 50,
                  width: 50,
                  child: Icon(Icons.send_rounded, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- A "cool" and reusable chat bubble widget ---
class _ChatMessageBubble extends StatelessWidget {
  final String message;
  final bool isUserMessage;

  const _ChatMessageBubble({
    required this.message,
    required this.isUserMessage,
  });

  @override
  Widget build(BuildContext context) {
    final alignment =
        isUserMessage ? Alignment.centerRight : Alignment.centerLeft;
    final bubbleColor = isUserMessage ? AppColors.primary : Colors.white;
    final textColor = isUserMessage ? Colors.white : AppColors.darkText;

    // This gives the bubble the classic chat app look
    final borderRadius =
        isUserMessage
            ? const BorderRadius.only(
              topLeft: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              topRight: Radius.circular(18),
            )
            : const BorderRadius.only(
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              topLeft: Radius.circular(18),
            );

    return Align(
      alignment: alignment,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5.0),
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: borderRadius,
        ),
        child: Text(
          message,
          style: TextStyle(color: textColor, fontSize: 16.0, height: 1.4),
        ),
      ),
    );
  }
}

// --- A "cool" typing indicator for the bot ---
class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: _ChatMessageBubble(
        message: "...", // You can replace this with a more complex animation
        isUserMessage: false,
      ),
    );
  }
}
